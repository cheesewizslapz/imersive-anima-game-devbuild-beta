"""Read-only object inventory of the current Blender handoff."""
import bpy
from mathutils import Vector

for obj in bpy.data.objects:
    if obj.type != "MESH":
        continue
    corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    bounds = [(round(min(v[i] for v in corners), 4), round(max(v[i] for v in corners), 4)) for i in range(3)]
    print("VARESH_OBJECT", obj.name, "vertices", len(obj.data.vertices), "polygons", len(obj.data.polygons), "bounds", bounds, "hidden", obj.hide_get(), flush=True)
print("DONE", flush=True)
