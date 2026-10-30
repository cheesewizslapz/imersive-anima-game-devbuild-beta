"""Camp logs cut from the real young Thaelun trunk (2026-10-30, camp route switch after two failed prop tries).

Same proven method as the stump and the wood chips: a real piece of the game's trunk mesh, bark outside, cut wood
on the filled ends (material "StumpCap"). Each log is a horizontal trunk section between two cut planes, then laid
on its side with its origin at the middle of its underside, so it sits on the ground.
  LOG_SEAT_*   ~1.2-1.5 m (model space x tree scale in game) seats around the fire
  LOG_SPLIT_*  short sections halved lengthwise for the woodpile
Output: assets/adapted/thaelun_logs.glb (one object per log).
Run: blender -b --factory-startup --python source/make_thaelun_logs.py
"""
from pathlib import Path
import bpy, bmesh, math
from mathutils import Vector, Matrix

root = Path(__file__).resolve().parents[1]
SRC = root / 'assets/adapted/thaelun_young_01.glb'
OUT = root / 'assets/adapted/thaelun_logs.glb'
# name, bottom z, top z (model space), split lengthwise
LOGS = [('LOG_SEAT_1', 0.45, 1.85, False), ('LOG_SEAT_2', 0.60, 1.75, False), ('LOG_SEAT_3', 0.50, 2.00, False),
        ('LOG_SPLIT_1', 0.55, 1.05, True), ('LOG_SPLIT_2', 1.10, 1.60, True), ('LOG_SPLIT_3', 0.70, 1.20, True)]

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(SRC))
bark = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and 'Bark' in o.name)
for o in list(bpy.context.scene.objects):
    if o is not bark:
        bpy.data.objects.remove(o, do_unlink=True)
bark_mat = bark.data.materials[0]
cap_mat = bpy.data.materials.new('StumpCap')
src = bmesh.new(); src.from_mesh(bark.data)
seen = set(); parts = []
for v in src.verts:
    if v in seen:
        continue
    comp = []; stack = [v]; seen.add(v)
    while stack:
        x = stack.pop(); comp.append(x)
        for e in x.link_edges:
            y = e.other_vert(x)
            if y not in seen:
                seen.add(y); stack.append(y)
    parts.append(comp)
trunk = set(max(parts, key=lambda c: max(v.co.z for v in c)))
bmesh.ops.delete(src, geom=[v for v in src.verts if v not in trunk], context='VERTS')


# Growth rings on every cut face, like the stump cap (source/make_thaelun_stumps.py RINGS): concentric insets with
# vertex colours (dark cambium edge, alternating ring bands, darker pith). Tyler saw flat plastic-looking log ends.
RINGS = [(1.00, .70), (.93, 1.0), (.78, 1.0), (.74, .84), (.70, 1.0), (.52, 1.0), (.48, .84), (.44, 1.0),
         (.28, 1.0), (.24, .84), (.20, 1.0), (.06, .90)]  # (fraction centre->bark edge, colour): same as the stump
PITH = .78


def ring_caps(bm, faces):
    """Replace each flat cut face with concentric loops lerped toward its centre (the stump's cap_rings method:
    no insets, so it can never overshoot), with vertex colours for the rings and a darker pith."""
    col = bm.loops.layers.color.get('Col')
    for f in faces:
        if not f.is_valid:
            continue
        ring = [v.co.copy() for v in f.verts]; normal = f.normal.copy()
        c = sum(ring, Vector()) / len(ring)
        bmesh.ops.delete(bm, geom=[f], context='FACES_ONLY')
        outer = list(f.verts) if f.is_valid else None
        loops = []
        for frac, val in RINGS:
            loops.append(([bm.verts.new(c.lerp(p, frac)) for p in ring], val))
        centre = bm.verts.new(c)
        def face(vs, val):
            try:
                nf = bm.faces.new(vs)
            except ValueError:
                return
            nf.material_index = 1
            if nf.normal.dot(normal) < 0:
                nf.normal_flip()
            for l in nf.loops:
                l[col] = (val, val, val, 1)
        n = len(ring)
        for k in range(len(loops) - 1):
            a, va = loops[k]; b, vb = loops[k + 1]
            for j in range(n):
                face([a[j], a[(j + 1) % n], b[(j + 1) % n], b[j]], vb)
        last, vl = loops[-1]
        for j in range(n):
            face([last[j], last[(j + 1) % n], centre], PITH)
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)

def cut(bm, co, no, rings=True):
    geom = list(bm.verts) + list(bm.edges) + list(bm.faces)
    res = bmesh.ops.bisect_plane(bm, geom=geom, dist=1e-6, plane_co=co, plane_no=no, clear_inner=True)
    edges = [e for e in res['geom_cut'] if isinstance(e, bmesh.types.BMEdge) and e.is_valid]
    if edges:
        filled = bmesh.ops.holes_fill(bm, edges=edges, sides=0)['faces']
        for f in filled:
            f.material_index = 1
        if rings:
            ring_caps(bm, filled)


for i, (name, z0, z1, split) in enumerate(LOGS):
    bm = src.copy()
    col = bm.loops.layers.color.new('Col')
    for f in bm.faces:
        f.material_index = 0
        for l in f.loops:
            l[col] = (1, 1, 1, 1)
    cut(bm, (0, 0, z0), (0, 0, 1)); cut(bm, (0, 0, z1), (0, 0, -1))
    centre = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
    if split:
        cut(bm, (centre.x, centre.y, 0), (1, 0, 0), rings=False)  # split face shows grain, not rings
    # lay it down: trunk axis (z) -> x, then put the underside on z = 0 at the middle
    bmesh.ops.rotate(bm, verts=bm.verts, cent=centre, matrix=Matrix.Rotation(math.radians(90), 3, 'Y'))
    if split:  # flat split face down
        bmesh.ops.rotate(bm, verts=bm.verts, cent=centre, matrix=Matrix.Rotation(math.radians(90), 3, 'X'))
    c = sum((v.co for v in bm.verts), Vector()) / len(bm.verts); zmin = min(v.co.z for v in bm.verts)
    for v in bm.verts:
        v.co -= Vector((c.x, c.y, zmin))
    bm.normal_update()
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for a in [a for a in me.color_attributes if a.name != 'Col']:  # the source trunk's own colour layer would export as COLOR_0
        me.color_attributes.remove(a)
    if me.color_attributes.get('Col'):
        me.color_attributes.active_color = me.color_attributes['Col']
        me.color_attributes.active_color_name = 'Col'; me.color_attributes.default_color_name = 'Col'
    me.materials.append(bark_mat); me.materials.append(cap_mat)
    ob = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(ob); ob.location = (0, i * 0.6, 0)
    d = ob.dimensions
    print('COLATTR', name, [(a.name, a.domain, a.data_type) for a in me.color_attributes], 'active', me.color_attributes.active_color_name)
    print('LOG %s size %.2f x %.2f x %.2f (model space) faces %d' % (name, d.x, d.y, d.z, len(me.polygons)))
bpy.data.objects.remove(bark, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=str(OUT), export_format='GLB', export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_active_vertex_color_when_no_material=True)  # ring layer must land in COLOR_0 (Godot reads COLOR_0)  # rings, as the stump
print('LOGS DONE', OUT, OUT.stat().st_size)
