"""Fix town kit pieces that hang in the air (village fixer, Oct 14 2026).
  kit_awning:       the canopy's front beam had no posts under it (only the back pair stood on stones), so the front of
                    the frame floated about 1.4 m up. Adds two front posts on stones, copied from the back posts and cut
                    to the front beam's height.
  kit_lantern_post: the lantern frame hung 4 cm below its hook rope. Stretches the hook rope down into the frame top.
Usage: python3 fix_kit_supports.py <in.glb> <out.glb>
Re-running on a fixed file does nothing (a marker goes in the file's asset extras)."""
import json, struct, sys
import numpy as np
sys.path.insert(0, __import__('os').path.dirname(__file__))
from fix_kit_roofs import read_glb, write_glb, components

TYPES = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4}
DT = {5126: '<f4', 5123: '<u2', 5125: '<u4', 5121: 'u1', 5122: '<i2', 5120: 'i1'}


def load_all(g, buf):
    """Every accessor as its own numpy array (copied)."""
    out = []
    for a in g['accessors']:
        bv = g['bufferViews'][a['bufferView']]
        n = TYPES[a['type']]
        dt = np.dtype(DT[a['componentType']])
        assert bv.get('byteStride') in (None, dt.itemsize * n)
        o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
        arr = np.frombuffer(buf, dtype=dt, count=a['count'] * n, offset=o).copy()
        out.append(arr.reshape(a['count'], n) if n > 1 else arr)
    return out


def repack(g, buf, arrs):
    """New binary: one buffer view per accessor (others, e.g. images, copied as they were)."""
    used = {a['bufferView'] for a in g['accessors']}
    new_buf = bytearray()
    new_views = []
    remap = {}
    for vi, bv in enumerate(g['bufferViews']):
        if vi in used:
            continue
        o = bv.get('byteOffset', 0)
        while len(new_buf) % 4:
            new_buf += b'\0'
        nb = dict(bv); nb['byteOffset'] = len(new_buf)
        new_buf += buf[o:o + bv['byteLength']]
        remap[vi] = len(new_views); new_views.append(nb)
    for ai, a in enumerate(g['accessors']):
        old = g['bufferViews'][a['bufferView']]
        data = arrs[ai].astype(DT[a['componentType']]).tobytes()
        while len(new_buf) % 4:
            new_buf += b'\0'
        nb = {'buffer': 0, 'byteOffset': len(new_buf), 'byteLength': len(data)}
        if 'target' in old:
            nb['target'] = old['target']
        new_buf += data
        a['bufferView'] = len(new_views); a.pop('byteOffset', None)
        a['count'] = int(arrs[ai].shape[0])
        if a['type'] == 'VEC3' and a['componentType'] == 5126 and 'min' in a:
            a['min'] = arrs[ai].min(0).tolist(); a['max'] = arrs[ai].max(0).tolist()
        new_views.append(nb)
    for im in g.get('images', []):
        if 'bufferView' in im:
            im['bufferView'] = remap[im['bufferView']]
    g['bufferViews'] = new_views
    g['buffers'] = [{'byteLength': len(new_buf)}]
    return new_buf


def prim(g, node_name):
    for n in g['nodes']:
        if n.get('name') == node_name:
            return g['meshes'][n['mesh']]['primitives'][0]
    return None


def own_indices(g, arrs, pr):
    """Give pr its own index list if another mesh shares it (Blender shares identical index lists between meshes)."""
    shared = sum(1 for m in g['meshes'] for q in m['primitives'] if q.get('indices') == pr['indices'])
    if shared > 1:
        g['accessors'].append(dict(g['accessors'][pr['indices']]))
        arrs.append(arrs[pr['indices']].copy())
        pr['indices'] = len(g['accessors']) - 1


def add_copy(g, arrs, pr, idx, shift, y_top=None, y_base=0.15):
    """Append a copy of the vertices idx (and their triangles) to primitive pr, moved by shift, optionally cut to y_top."""
    own_indices(g, arrs, pr)
    P = arrs[pr['attributes']['POSITION']]; N = arrs[pr['attributes']['NORMAL']]; I = arrs[pr['indices']]
    sel = set(idx.tolist())
    tris = I.reshape(-1, 3)
    tris = tris[[all(int(v) in sel for v in t) for t in tris]]
    m = {int(v): i for i, v in enumerate(idx)}
    newP = P[idx].astype(np.float64) + shift
    if y_top is not None:
        y0 = P[idx][:, 1].max()
        newP[:, 1] = y_base + (newP[:, 1] - y_base) * (y_top - y_base) / (y0 - y_base)
    base = P.shape[0]
    arrs[pr['attributes']['POSITION']] = np.vstack([P, newP.astype('<f4')])
    arrs[pr['attributes']['NORMAL']] = np.vstack([N, N[idx]])
    for k in pr['attributes']:
        if k not in ('POSITION', 'NORMAL'):
            A = arrs[pr['attributes'][k]]
            arrs[pr['attributes'][k]] = np.concatenate([A, A[idx]])
    newI = np.array([[m[int(v)] + base for v in t] for t in tris], dtype=I.dtype).reshape(-1)
    arrs[pr['indices']] = np.concatenate([I, newI])


def fix(path_in, path_out):
    g, buf = read_glb(path_in)
    if g['asset'].get('extras', {}).get('anima_supports_fixed'):
        print('%s: already fixed' % path_in); write_glb(path_out, g, buf); return
    root = [n['name'] for n in g['nodes'] if 'children' in n][0]
    arrs = load_all(g, buf)
    note = 'nothing to do'
    if root == 'kit_awning':
        made = 0
        for part, need in (('wood', 'post'), ('stone', 'stone'), ('teal', 'band')):
            pr = prim(g, 'kit_awning_' + part)
            P = arrs[pr['attributes']['POSITION']]; I = arrs[pr['indices']].astype(int)
            front_beam_y = 1.43
            for c in components(P.astype(np.float64), I):
                pts = P[c]
                back = pts[:, 2].max() < -0.6 and np.ptp(pts[:, 0]) < 0.6
                if not back:
                    continue
                dz = 1.8   # back posts sit at z -0.9; front beam is at z +0.9
                if part == 'wood' and np.ptp(pts[:, 1]) > 1.5:
                    add_copy(g, arrs, pr, c, np.array([0, 0, dz]), y_top=front_beam_y); made += 1
                elif part == 'stone':
                    add_copy(g, arrs, pr, c, np.array([0, 0, dz])); made += 1
                elif part == 'teal' and pts[:, 1].max() < 1.2:     # lower band only (the top cap would float)
                    add_copy(g, arrs, pr, c, np.array([0, 0, dz])); made += 1
        note = 'front posts added (%d parts)' % made
    elif root == 'kit_lantern_post':
        pr = prim(g, 'kit_lantern_post_rope')
        P = arrs[pr['attributes']['POSITION']]
        lamp_top = 2.11   # top bar of the lantern frame (wood 2.05..2.11)
        hook = (P[:, 0] > 0.7) & (P[:, 1] < 2.2) & (P[:, 1] > 2.1)
        P[hook, 1] = lamp_top - 0.01
        note = 'hook rope stretched to the frame (%d verts)' % int(hook.sum())
    nb = repack(g, buf, arrs)
    g['asset'].setdefault('extras', {})['anima_supports_fixed'] = 'tools/villages/fix_kit_supports.py, Oct 14 2026'
    write_glb(path_out, g, nb)
    print('%s: %s' % (path_in.split('/')[-1], note))


if __name__ == '__main__':
    fix(sys.argv[1], sys.argv[2])
