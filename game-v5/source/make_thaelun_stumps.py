"""Depleted-tree stumps made from the real young Thaelun trunks (2026-10-29, gathering visuals step 2).

Research: docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md section 3 (Blender Bisect: Clear Outer + Fill).
For every variant that data/starter_resources.json really uses for a gather tree (item M_WOODCUTTING_01):
  1. import assets/adapted/thaelun_young_0N.glb (the exact mesh the game shows), keep only the bark mesh;
  2. cut it with a horizontal plane at CUT = TARGET_GAME_HEIGHT / entry.scale (model space), so the game stump is
     TARGET_GAME_HEIGHT tall above the node origin; everything above is removed (Clear Outer); branches go with it;
  3. fill the cut with ONE cap over the union of the trunk section and the five root-flare sections (the flares are
     separate closed tubes that rise inside the trunk to z~0.55 and poke out of it at the cut);
  4. the fill is its own object "Thaelun_StumpCap_Young_0N" with material "StumpCap" (no "Bark" in the name), built as
     concentric loops with vertex colours that draw a dark cambium edge, three growth rings and a darker pith;
  5. the bark side keeps the bark material and its exact vertex positions (the game's bark shader is model-space
     triplanar, so the pattern matches the standing tree; the source mesh has no UVs to keep);
  6. export assets/adapted/thaelun_young_0N_stump.glb and re-import it to check names, counts and that it is closed.
Run: blender -b --factory-startup --python source/make_thaelun_stumps.py
"""
from pathlib import Path
import bpy, bmesh, json, math
from mathutils import Vector

root = Path(__file__).resolve().parents[1]
SIMPLIFY = 0.0001          # outline points closer than this to the line through their neighbours are dropped
TARGET_GAME_HEIGHT = 0.34   # slightly taller than the previous 0.30 m stump; within 0.28-0.35 m
CAP_COLOUR = (0.55, 0.37, 0.22)  # warm brown inner wood; the game sets the same tone on a StandardMaterial3D
# (fraction of the way from the centre to the bark edge, vertex colour multiplier): edge -> centre
RINGS = [(1.00, .70), (.93, 1.0), (.78, 1.0), (.74, .82), (.70, 1.0), (.52, 1.0), (.48, .82), (.44, 1.0),
         (.28, 1.0), (.24, .82), (.20, 1.0), (.06, .90)]
PITH = .76

catalog = json.loads((root / 'data/starter_resources.json').read_text())
used = {}
for e in catalog['nodes']:
    if e['item'] == 'M_WOODCUTTING_01':
        used.setdefault(int(e['variant']), []).append(float(e['scale']))


def parts_of(bm):
    seen = {}
    parts = []
    for v in bm.verts:
        if v in seen:
            continue
        comp = [v]; seen[v] = len(parts); stack = [v]
        while stack:
            x = stack.pop()
            for ed in x.link_edges:
                y = ed.other_vert(x)
                if y not in seen:
                    seen[y] = len(parts); comp.append(y); stack.append(y)
        parts.append(comp)
    return parts


def loops_from(edges):
    adj = {}
    for e in edges:
        a, b = e.verts
        adj.setdefault(a, []).append(b); adj.setdefault(b, []).append(a)
    loops = []; used_v = set()
    for start in adj:
        if start in used_v:
            continue
        loop = [start]; used_v.add(start); prev = None; cur = start
        while True:
            nxt = [n for n in adj[cur] if n is not prev and n not in used_v]
            if not nxt:
                break
            prev, cur = cur, nxt[0]; loop.append(cur); used_v.add(cur)
        closed = start in adj[loop[-1]] and len(loop) > 2
        loops.append((loop, closed, all(len(adj[v]) == 2 for v in loop)))
    return loops


def cap_rings(points, verts, faces, cols, rings=RINGS):
    """points: ordered closed loop on the plane. Appends a ringed fan to verts/faces/cols (corner colours)."""
    area = sum(points[i].x * points[(i + 1) % len(points)].y - points[(i + 1) % len(points)].x * points[i].y
               for i in range(len(points)))
    if area < 0:
        points = list(reversed(points))
    c = sum(points, Vector()) / len(points)
    n = len(points); base = len(verts); vcol = []
    for frac, col in rings:
        for p in points:
            verts.append(c.lerp(p, frac) if frac < 1 else p.copy()); vcol.append(col)
    centre = len(verts); verts.append(c.copy()); vcol.append(PITH)
    for k in range(len(rings) - 1):
        o, i = base + k * n, base + (k + 1) * n
        for j in range(n):
            faces.append((o + j, o + (j + 1) % n, i + (j + 1) % n, i + j))  # CCW seen from above: normal +Z
    last = base + (len(rings) - 1) * n
    for j in range(n):
        faces.append((last + j, last + (j + 1) % n, centre))
    return vcol, area


report = []
for variant in sorted(used):
    scales = used[variant]
    scale = sum(scales) / len(scales)
    cut = TARGET_GAME_HEIGHT / scale
    src = root / ('assets/adapted/thaelun_young_%02d.glb' % variant)
    out = root / ('assets/adapted/thaelun_young_%02d_stump.glb' % variant)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(src))
    bark = None
    for o in list(bpy.context.scene.objects):
        if o.type == 'MESH' and 'Bark' in o.name:
            bark = o
        else:
            bpy.data.objects.remove(o, do_unlink=True)
    me = bark.data
    before_v, before_t = len(me.vertices), sum(len(p.vertices) - 2 for p in me.polygons)
    # original smooth normals, keyed by rounded position, to measure what the cut changes on the kept bark
    me_normals = {}
    for li, lp in enumerate(me.loops):
        key = tuple(round(x, 5) for x in me.vertices[lp.vertex_index].co)
        me_normals.setdefault(key, Vector()); me_normals[key] += me.corner_normals[li].vector
    bm = bmesh.new(); bm.from_mesh(me)
    parts = parts_of(bm)
    trunk = max(parts, key=lambda comp: max(v.co.z for v in comp))
    cap_v, cap_f, cap_c = [], [], []
    loops_info = []
    removed = 0
    polys = []
    for comp in parts:
        zmin = min(v.co.z for v in comp); zmax = max(v.co.z for v in comp)
        if zmin >= cut:
            faces = {f for v in comp for f in v.link_faces}
            bmesh.ops.delete(bm, geom=list(faces) + comp, context='VERTS'); removed += 1
            continue
        if zmax <= cut:
            continue
        faces = list({f for v in comp for f in v.link_faces}); edges = list({e for v in comp for e in v.link_edges})
        res = bmesh.ops.bisect_plane(bm, geom=comp + edges + faces, dist=1e-6, plane_co=(0, 0, cut), plane_no=(0, 0, 1),
                                     clear_outer=True, clear_inner=False)
        cut_edges = [e for e in res['geom_cut'] if isinstance(e, bmesh.types.BMEdge) and e.is_valid
                     and all(abs(v.co.z - cut) < 1e-5 for v in e.verts)]
        for loop, closed, simple in loops_from(cut_edges):
            pts = [v.co.to_2d() for v in loop]
            polys.append(pts)
            loops_info.append({'part': 'trunk' if comp is trunk else 'root', 'verts': len(loop), 'closed': closed, 'simple': simple})
    # One cap over the UNION of the trunk and root-flare sections at the cut plane (first try capped the roots
    # separately 6 mm lower: they read as pale petals around the trunk, evidence/stump_compare_v02_close.png run
    # 20261029-203316). The union is star-shaped from the trunk centre, so its outline is the farthest crossing of
    # each ray; rays go through every section vertex and 360 even angles, so the outline follows the real bark edge.
    tl = [p for p, info in zip(polys, loops_info) if info['part'] == 'trunk'][0]
    centre = sum(tl, Vector((0, 0))) / len(tl)
    def crossings(ang):
        d = Vector((math.cos(ang), math.sin(ang))); hits = []
        for poly in polys:
            ts = []
            for i in range(len(poly)):
                a = poly[i] - centre; b = poly[(i + 1) % len(poly)] - centre; e = b - a
                den = d.x * e.y - d.y * e.x
                if abs(den) < 1e-12:
                    continue
                t = (a.x * e.y - a.y * e.x) / den; u = (a.x * d.y - a.y * d.x) / den
                if t > 0 and -1e-9 <= u <= 1 + 1e-9:
                    ts.append(t)
            ts.sort(); hits.append(ts)
        return hits
    def outer(ang):
        return max(max(ts) for ts in crossings(ang) if ts)
    angles = {round(i * math.tau / 360, 6) for i in range(360)}
    for poly in polys:
        for p in poly:
            q = p - centre; angles.add(round(math.atan2(q.y, q.x) % math.tau, 6))
    angles = sorted(angles)
    gaps = 0
    outline = []
    for ang in angles:
        hits = crossings(ang); r = max(max(ts) for ts in hits if ts)
        # contiguity: the union along the ray must cover [0, r] (trunk from 0, each root interval overlapping it)
        ivals = []
        for ts in hits:
            if len(ts) % 2 == 1:
                ivals.append((0.0, ts[0])); ts = ts[1:]
            ivals += [(ts[i], ts[i + 1]) for i in range(0, len(ts) - 1, 2)]
        reach = 0.0
        for a0, a1 in sorted(ivals):
            if a0 > reach + 1e-4:
                break
            reach = max(reach, a1)
        if reach < r - 1e-4:
            gaps += 1
        outline.append((centre + Vector((math.cos(ang), math.sin(ang))) * r).to_3d())
    for p in outline:
        p.z = cut
    # drop points that lie on a straight bark edge between their neighbours (within SIMPLIFY m): fewer cap triangles
    changed = True
    while changed:
        changed = False; keep_pts = []
        for i, p in enumerate(outline):
            a = outline[i - 1]; b = outline[(i + 1) % len(outline)]
            ab = (b - a).to_2d(); ap = (p - a).to_2d()
            dev = abs(ab.x * ap.y - ab.y * ap.x) / max(ab.length, 1e-9)
            if i % 2 == 1 and i != len(outline) - 1 and dev < SIMPLIFY:  # odd points only: both neighbours stay this pass
                changed = True; continue
            keep_pts.append(p)
        outline = keep_pts
    sag = 0.0
    for i in range(len(outline)):
        m = (outline[i] + outline[(i + 1) % len(outline)]) / 2; q = m.to_2d() - centre
        sag = max(sag, outer(math.atan2(q.y, q.x)) - q.length)
    vcol, area = cap_rings(outline, cap_v, cap_f, cap_c, RINGS)
    cap_c.extend(vcol)
    union_info = {'outline_verts': len(outline), 'rays_not_contiguous': gaps, 'max_outline_gap_m': round(sag, 6),
                  'union_area_m2': round(abs(area) / 2, 4), 'trunk_section_area_m2': round(abs(sum(
                      tl[i].x * tl[(i + 1) % len(tl)].y - tl[(i + 1) % len(tl)].x * tl[i].y for i in range(len(tl)))) / 2, 4)}
    bm.to_mesh(me); bm.free()
    if 'custom_normal' in me.attributes:
        me.attributes.remove(me.attributes['custom_normal'])
    for p in me.polygons:
        p.use_smooth = True
    me.update()
    worst = 0.0; compared = 0
    for li, lp in enumerate(me.loops):
        key = tuple(round(x, 5) for x in me.vertices[lp.vertex_index].co)
        if key in me_normals and abs(me.vertices[lp.vertex_index].co.z - cut) > .05:
            a = me_normals[key].normalized(); b = me.corner_normals[li].vector.normalized()
            worst = max(worst, math.degrees(a.angle(b, 0.0))); compared += 1
    bark.name = 'Thaelun_Bark_Stump_%02d' % variant; me.name = bark.name
    # cap object
    cme = bpy.data.meshes.new('Thaelun_StumpCap_Young_%02d' % variant)
    cme.from_pydata([tuple(v) for v in cap_v], [], cap_f); cme.validate(); cme.update()
    for p in cme.polygons:
        p.use_smooth = False
    attr = cme.color_attributes.new('Col', 'BYTE_COLOR', 'CORNER')
    for li, lp in enumerate(cme.loops):
        g = cap_c[lp.vertex_index]; attr.data[li].color = (g, g, g, 1.0)
    cme.color_attributes.active_color = attr
    uv = cme.uv_layers.new(name='UVMap')
    for li, lp in enumerate(cme.loops):
        co = cme.vertices[lp.vertex_index].co; uv.data[li].uv = (co.x * 2 + .5, co.y * 2 + .5)
    mat = bpy.data.materials.new('StumpCap'); mat.use_nodes = True
    bsdf = next(nd for nd in mat.node_tree.nodes if nd.type == 'BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value = (*CAP_COLOUR, 1); bsdf.inputs['Roughness'].default_value = .85
    cme.materials.append(mat)
    cap = bpy.data.objects.new(cme.name, cme); bpy.context.scene.collection.objects.link(cap)
    up = sum(1 for p in cme.polygons if p.normal.z > .99)
    bpy.ops.object.select_all(action='DESELECT'); bark.select_set(True); cap.select_set(True)
    bpy.context.view_layer.objects.active = bark
    bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_yup=True, use_selection=True,
                              export_vertex_color='ACTIVE', export_all_vertex_colors=True)
    # re-import the export: names, materials, counts, top height and whether bark + cap together are closed
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(out))
    objs = [o for o in bpy.context.scene.objects if o.type == 'MESH']
    back = {o.name: {'verts': len(o.data.vertices), 'tris': sum(len(p.vertices) - 2 for p in o.data.polygons),
                     'materials': [m.name for m in o.data.materials if m], 'colour_attrs': [a.name for a in o.data.color_attributes],
                     'zmax': round(max(v.co.z for v in o.data.vertices), 4), 'zmin': round(min(v.co.z for v in o.data.vertices), 4)}
            for o in objs}
    bm = bmesh.new()
    for o in objs:
        tmp = o.data.copy(); bm.from_mesh(tmp); bpy.data.meshes.remove(tmp)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    open_edges = sum(1 for e in bm.edges if e.is_boundary)
    open_above = sum(1 for e in bm.edges if e.is_boundary and min(v.co.z for v in e.verts) > cut - .05)
    bm.free()
    rec = {'variant': variant, 'entry_scales': scales, 'scale_used': round(scale, 4),
           'cut_model_m': round(cut, 4), 'stump_game_m': round(cut * scale, 4),
           'bark_before': {'verts': before_v, 'tris': before_t}, 'branch_parts_removed': removed,
           'cut_loops': loops_info, 'union_cap': union_info, 'cap_faces_facing_up': up, 'cap_faces': len(cap_f),
           'kept_bark_normal_change_max_deg': round(worst, 3), 'kept_bark_corners_compared': compared,
           'export': str(out.relative_to(root)).replace('\\', '/'), 'reimported': back,
           'open_edges_after_merge': open_edges, 'open_edges_near_cut': open_above}
    report.append(rec)
    print('STUMP', json.dumps(rec))
(root / 'source/thaelun-stumps.json').write_text(json.dumps({'made_by': 'source/make_thaelun_stumps.py', 'date': '2026-10-29',
    'target_game_height_m': TARGET_GAME_HEIGHT, 'cap_colour': CAP_COLOUR,
    'records': report}, indent=2))
print('STUMPS DONE', len(report))
