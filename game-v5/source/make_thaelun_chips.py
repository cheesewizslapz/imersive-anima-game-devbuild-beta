"""Wood chips cut from the real young Thaelun trunk (2026-10-30; replaces the box chips Tyler rejected:
"the wood chips look nothing like the tree and are square blocks").

Axe chips are flat slivers knocked out of the trunk: a bark strip on the outside edge and fresh wood on the cut
faces. So each chip is a real piece of the game's trunk mesh, like the stump (source/make_thaelun_stumps.py):
  1. import assets/adapted/thaelun_young_01.glb, keep the trunk part of the bark mesh;
  2. cut a thin horizontal slab (THICK) out of it at a few heights, keep a narrow angular wedge (WEDGE degrees)
     and only the outer DEPTH metres of it, so it is a sliver with bark on one side;
  3. fill every cut with one face in material "StumpCap" (the game shades it with the stump's cut-wood tone);
  4. centre each chip on its own origin, flat on the ground, and export three variants as separate objects to
     assets/adapted/thaelun_chips.glb.
Run: blender -b --factory-startup --python source/make_thaelun_chips.py
"""
from pathlib import Path
import bpy, bmesh, math
from mathutils import Vector, Matrix

root = Path(__file__).resolve().parents[1]
SRC = root / 'assets/adapted/thaelun_young_01.glb'
OUT = root / 'assets/adapted/thaelun_chips.glb'
# (slab bottom height in model space, wedge start angle deg, wedge width deg, thickness, depth from the bark)
CHIPS = [(0.55, 10, 34, 0.012, 0.06), (0.70, 140, 26, 0.010, 0.05), (0.85, 255, 40, 0.014, 0.065)]  # thin flakes (Tyler: no blocks)

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(SRC))
bark = next(o for o in bpy.context.scene.objects if o.type == 'MESH' and 'Bark' in o.name)
for o in list(bpy.context.scene.objects):
    if o is not bark:
        bpy.data.objects.remove(o, do_unlink=True)
bark_mat = bark.data.materials[0]
cap_mat = bpy.data.materials.new('StumpCap')

src_bm = bmesh.new(); src_bm.from_mesh(bark.data)
# trunk = the connected part that reaches highest (branches and root flares are separate parts)
seen = set(); parts = []
for v in src_bm.verts:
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
trunk = max(parts, key=lambda c: max(v.co.z for v in c))
keep = set(trunk)
bmesh.ops.delete(src_bm, geom=[v for v in src_bm.verts if v not in keep], context='VERTS')


def cut(bm, co, no):
    """Keep the side the normal points to, and fill the opening with one face per loop (material 1 = cap)."""
    geom = list(bm.verts) + list(bm.edges) + list(bm.faces)
    res = bmesh.ops.bisect_plane(bm, geom=geom, dist=1e-6, plane_co=co, plane_no=no, clear_inner=True)
    edges = [e for e in res['geom_cut'] if isinstance(e, bmesh.types.BMEdge) and e.is_valid]
    if edges:
        filled = bmesh.ops.holes_fill(bm, edges=edges, sides=0)
        for f in filled['faces']:
            f.material_index = 1


made = []
for i, (z0, a0, width, thick, depth) in enumerate(CHIPS):
    bm = src_bm.copy()
    for f in bm.faces:
        f.material_index = 0
    cut(bm, (0, 0, z0), (0, 0, 1))
    cut(bm, (0, 0, z0 + thick), (0, 0, -1))
    a, b = math.radians(a0), math.radians(a0 + width)
    cut(bm, (0, 0, 0), (-math.sin(a), math.cos(a), 0))      # keep counter-clockwise of the start ray
    cut(bm, (0, 0, 0), (math.sin(b), -math.cos(b), 0))      # keep clockwise of the end ray
    mid = (a + b) / 2; d = Vector((math.cos(mid), math.sin(mid), 0))
    rmax = max((v.co.to_2d().dot(d.to_2d()) for v in bm.verts), default=0)
    cut(bm, d * (rmax - depth), d)                           # keep only the outer sliver with the bark
    if not bm.verts:
        raise SystemExit('chip %d came out empty' % i)
    centre = sum((v.co for v in bm.verts), Vector()) / len(bm.verts)
    zmin = min(v.co.z for v in bm.verts)
    for v in bm.verts:
        v.co -= Vector((centre.x, centre.y, zmin))
    bm.normal_update()
    me = bpy.data.meshes.new('Thaelun_Chip_%d' % (i + 1))
    bm.to_mesh(me); bm.free()
    me.materials.append(bark_mat); me.materials.append(cap_mat)
    ob = bpy.data.objects.new(me.name, me); bpy.context.scene.collection.objects.link(ob)
    ob.location = (i * 0.3, 0, 0)
    dims = ob.dimensions
    made.append(ob)
    print('CHIP %d verts %d faces %d size %.3f x %.3f x %.3f (model space)' % (i + 1, len(me.vertices), len(me.polygons), dims.x, dims.y, dims.z))
bpy.data.objects.remove(bark, do_unlink=True)
bpy.ops.export_scene.gltf(filepath=str(OUT), export_format='GLB')
print('CHIPS DONE', OUT, OUT.stat().st_size)
