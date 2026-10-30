"""Read-only Blender check of the exported floor opening (not a playability test)."""
import bpy
from mathutils import Vector
from mathutils.geometry import intersect_point_tri_2d
from pathlib import Path

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
path = Path(__file__).resolve().parents[1] / 'assets/adapted/ford/bld_ocf_inn_dena.glb'
bpy.ops.import_scene.gltf(filepath=str(path))
triangles = []
triangle_count = 0
for obj in bpy.context.scene.objects:
    if obj.type != 'MESH':
        continue
    obj.data.calc_loop_triangles()
    triangle_count += len(obj.data.loop_triangles)
    for tri in obj.data.loop_triangles:
        pts = [obj.matrix_world @ obj.data.vertices[i].co for i in tri.vertices]
        if all(abs(v.z - 3.72) < 0.015 for v in pts):
            triangles.append([Vector((v.x, v.y)) for v in pts])

def covered(x, y):
    p = Vector((x, y))
    return any(intersect_point_tri_2d(p, *t) for t in triangles)

inside = [(x, y) for x in (4.55, 4.9, 5.3, 5.6) for y in (-2.7, -1.7, -0.7, 0.3, 1.0)]
outside = [(x, y) for x in (3.5, 4.0) for y in (-2.7, -1.7, -0.7, 0.3, 1.0)]
blocked = [(x, y) for x, y in inside if covered(x, y)]
missing = [(x, y) for x, y in outside if not covered(x, y)]
print('INN CUT CHECK blocked=', blocked, 'outside missing=', missing, 'triangles=', triangle_count)
if blocked or missing:
    raise RuntimeError('Exported stairwell failed floor coverage check')
