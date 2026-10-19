"""Fix the town kit roofs (village fixer, Oct 14 2026).
The kit GLBs (kit_hut, kit_stall) were exported from a Blender script that is no longer on disk. In both files every
roof board and roof shingle was tilted with the wrong sign: the rows step down the roof correctly, but each board leans
the other way (rising toward the eave instead of falling), so the roof reads as a staircase of boards sticking up off
the walls. This tool fixes the GLB itself, so every village and every house using the kit is fixed at once:
  1. finds each roof part (a separate piece of the thatch mesh, tilted about the ridge axis, above the walls),
  2. turns it about its own centre so it lies along the roof slope (mirror of the old tilt),
  3. laps the rows (each row up the roof sits a little proud of the row below, so faces never overlap and flicker),
  4. lowers or raises the whole roof (boards, shingles, ridge beam) so the eave rests on the corner-post caps.
Usage: python3 fix_kit_roofs.py <in.glb> <out.glb> [--report]
Only POSITION and NORMAL data change; triangles, materials and node names stay the same. Re-running on a fixed file
does nothing (already-correct boards are skipped)."""
import json, struct, sys, math
import numpy as np

LAP_M = 0.035          # how far each roof row sits above the row below it (along the roof normal)


def read_glb(path):
    b = open(path, 'rb').read()
    jl = struct.unpack('<I', b[12:16])[0]
    g = json.loads(b[20:20 + jl])
    off = 20 + jl
    bl = struct.unpack('<I', b[off:off + 4])[0]
    return g, bytearray(b[off + 8:off + 8 + bl])


def write_glb(path, g, binbuf):
    js = json.dumps(g, separators=(',', ':')).encode()
    js += b' ' * ((4 - len(js) % 4) % 4)
    binbuf = bytes(binbuf) + b'\0' * ((4 - len(binbuf) % 4) % 4)
    total = 12 + 8 + len(js) + 8 + len(binbuf)
    out = struct.pack('<III', 0x46546C67, 2, total) + struct.pack('<II', len(js), 0x4E4F534A) + js
    out += struct.pack('<II', len(binbuf), 0x004E4942) + binbuf
    open(path, 'wb').write(out)


def view(g, binbuf, ai, dtype, n):
    a = g['accessors'][ai]
    bv = g['bufferViews'][a['bufferView']]
    assert bv.get('byteStride') in (None, np.dtype(dtype).itemsize * n), 'interleaved buffers not supported'
    o = bv.get('byteOffset', 0) + a.get('byteOffset', 0)
    arr = np.frombuffer(binbuf, dtype=dtype, count=a['count'] * n, offset=o)
    return (arr.reshape(a['count'], n) if n > 1 else arr), o


def components(P, I):
    """Split a mesh into separate pieces (vertices joined by triangles, welded by position)."""
    key = {}
    vid = np.array([key.setdefault(tuple(np.round(p, 4)), len(key)) for p in P])
    par = list(range(len(key)))

    def f(x):
        while par[x] != x:
            par[x] = par[par[x]]
            x = par[x]
        return x
    for a, b, c in vid[I.reshape(-1, 3)]:
        ra = f(a)
        par[f(b)] = ra
        par[f(c)] = ra
    groups = {}
    for i in range(len(P)):
        groups.setdefault(f(vid[i]), []).append(i)
    return [np.array(v) for v in groups.values()]


def rot_x(theta):
    c, s = math.cos(theta), math.sin(theta)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]], dtype=np.float64)


def fix(path_in, path_out, report=False):
    g, buf = read_glb(path_in)
    if g['asset'].get('extras', {}).get('anima_roof_fixed'):
        print('%s: already fixed, nothing to do' % path_in.split('/')[-1]); write_glb(path_out, g, buf); return
    names = [n.get('name', '') for n in g['nodes']]
    meshes = {}   # name -> (P view, N view, I)
    for ni, n in enumerate(g['nodes']):
        if 'mesh' not in n:
            continue
        pr = g['meshes'][n['mesh']]['primitives'][0]
        P, _ = view(g, buf, pr['attributes']['POSITION'], '<f4', 3)
        N, _ = view(g, buf, pr['attributes']['NORMAL'], '<f4', 3)
        ic = g['accessors'][pr['indices']]['componentType']
        I, _ = view(g, buf, pr['indices'], {5123: '<u2', 5125: '<u4'}[ic], 1)
        meshes[n['name']] = (P, N, I.astype(int), pr)
    thatch = [k for k in meshes if k.endswith('_thatch')]
    if not thatch:
        print('no thatch mesh, nothing to do'); write_glb(path_out, g, buf); return
    P, N, I, pr = meshes[thatch[0]]
    P = P.astype(np.float64).copy()
    N = N.astype(np.float64).copy()
    # wall top = top of the vertical (untilted) thatch pieces = the log walls
    comps = components(P, I)
    roof = []
    wall_top = 0.0
    for c in comps:
        pts = P[c]
        cen = pts.mean(0)
        u, s, vt = np.linalg.svd(pts - cen, full_matrices=False)
        nrm = vt[2]
        tilt = math.degrees(math.acos(min(1.0, abs(nrm[1]))))   # 0 = flat, 90 = vertical
        if abs(nrm[0]) < 0.05 and 20 < tilt < 70 and abs(cen[2]) > 0.02:
            roof.append((c, cen))
        else:
            wall_top = max(wall_top, pts[:, 1].max())
    if not roof:
        print('no roof parts found'); write_glb(path_out, g, buf); return
    fixed = 0
    for c, cen in roof:
        pts = P[c]
        u, s, vt = np.linalg.svd(pts - cen, full_matrices=False)
        # the in-plane direction across x (the slope direction of this board)
        d = vt[0] if abs(vt[0][0]) < 0.3 else vt[1]
        d = d * (1 if d[2] * np.sign(cen[2]) > 0 else -1)      # point it outward (toward the eave)
        if d[1] < 0:            # already falls toward the eave: correct
            continue
        psi = math.atan2(d[1], abs(d[2]))                       # current (wrong) rise toward the eave
        theta = 2 * psi * np.sign(cen[2])                       # turn it to fall at the same angle
        R = rot_x(theta)
        P[c] = (pts - cen) @ R.T + cen
        N[c] = N[c] @ R.T
        fixed += 1
    # lap the rows: rank roof parts by distance from the eave on each side
    for side in (1, -1):
        sp = [(c, cen) for c, cen in roof if np.sign(cen[2]) == side]
        rows = sorted({round(abs(cen[2]), 2) for _, cen in sp}, reverse=True)   # eave first
        # roof slope on this side, from the row centres
        zs = np.array([abs(cen[2]) for _, cen in sp]); ys = np.array([cen[1] for _, cen in sp])
        slope = np.polyfit(zs, ys, 1)[0]                        # dy per metre outward (negative)
        out_n = np.array([0.0, 1.0, -slope * side]); out_n /= np.linalg.norm(out_n)
        if out_n[1] < 0:
            out_n = -out_n
        for c, cen in sp:
            k = min(range(len(rows)), key=lambda i: abs(rows[i] - round(abs(cen[2]), 2)))
            P[c] += out_n * (LAP_M * k)
    # rest the roof on the posts: the highest support piece (post caps; not the ridge beam) and the roof underside above it
    cap_top = wall_top
    cap_z = None
    for k, (Pm, Nm, Im, _) in meshes.items():
        if k == thatch[0]:
            continue
        for c in components(Pm.astype(np.float64), Im):
            pts = Pm[c]
            is_ridge = np.ptp(pts[:, 0]) > 2.0 and pts[:, 1].min() > 2.8
            if not is_ridge and pts[:, 1].max() > cap_top:
                cap_top = float(pts[:, 1].max())
                cap_z = float(np.abs(pts[:, 2]).mean())
    roof_idx = np.concatenate([c for c, _ in roof])
    RP = P[roof_idx]
    near = RP[np.abs(np.abs(RP[:, 2]) - (cap_z or 0)) < 0.08]
    underside = float(near[:, 1].min()) if len(near) else float(RP[:, 1].min())
    dy = cap_top - underside
    P[roof_idx, 1] += dy
    # ridge beam: the high horizontal piece in the wood mesh; sit it on the new roof peak
    ridge_dy = 0.0
    for k, (Pm, Nm, Im, prm) in meshes.items():
        if not k.endswith('_wood'):
            continue
        Pw = Pm.astype(np.float64).copy()
        for c in components(Pw, Im):
            pts = Pw[c]
            if pts[:, 1].min() > wall_top + 0.5 and np.ptp(pts[:, 0]) > 2.0:
                peak = float(P[roof_idx][:, 1].max())       # top edge of the highest roof rows
                ridge_dy = (peak - 0.08) - float(pts[:, 1].min())   # beam sits over the joint, covering it
                Pw[c, 1] += ridge_dy
        Pm_view, o = view(g, buf, prm['attributes']['POSITION'], '<f4', 3)
        buf[o:o + Pw.size * 4] = Pw.astype('<f4').tobytes()
        a = g['accessors'][prm['attributes']['POSITION']]
        a['min'] = Pw.min(0).tolist(); a['max'] = Pw.max(0).tolist()
    # write thatch back
    _, o = view(g, buf, pr['attributes']['POSITION'], '<f4', 3)
    buf[o:o + P.size * 4] = P.astype('<f4').tobytes()
    _, o = view(g, buf, pr['attributes']['NORMAL'], '<f4', 3)
    N /= np.linalg.norm(N, axis=1, keepdims=True)
    buf[o:o + N.size * 4] = N.astype('<f4').tobytes()
    a = g['accessors'][pr['attributes']['POSITION']]
    a['min'] = P.min(0).tolist(); a['max'] = P.max(0).tolist()
    g['asset'].setdefault('extras', {})['anima_roof_fixed'] = 'tools/villages/fix_kit_roofs.py, Oct 14 2026'
    write_glb(path_out, g, buf)
    print('%s: roof parts %d, turned %d, wall top %.2f, cap top %.2f at |z| %.2f, roof moved %.3f m, ridge moved %.3f m'
          % (path_in.split('/')[-1], len(roof), fixed, wall_top, cap_top, cap_z or 0, dy, ridge_dy))


if __name__ == '__main__':
    fix(sys.argv[1], sys.argv[2], '--report' in sys.argv)
