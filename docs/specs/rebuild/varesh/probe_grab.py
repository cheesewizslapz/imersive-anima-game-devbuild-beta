"""Historical crash reproducer; do not run unless deliberately debugging on a disposable scene."""
import os
if os.environ.get("VARESH_RUN_CRASH_PROBE") != "1":
    raise RuntimeError("Disabled: this probe crashed Blender in background mode")
import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32)
obj = bpy.context.object
bpy.ops.object.mode_set(mode="SCULPT")
area = next((a for a in bpy.context.screen.areas if a.type == "VIEW_3D"), None)
if area is None:
    raise RuntimeError("No VIEW_3D area available in background mode")
region = next(r for r in area.regions if r.type == "WINDOW")
view = area.spaces.active.region_3d
view.view_perspective = "ORTHO"
view.view_distance = 5
view.view_rotation = (1, 0, 0, 0)
print("VIEW_SIZE", region.width, region.height, flush=True)
before = [v.co.copy() for v in obj.data.vertices]
with bpy.context.temp_override(area=area, region=region):
    bpy.ops.brush.asset_activate(asset_library_type="ESSENTIALS", relative_asset_identifier="brushes/essentials_brushes-mesh_sculpt.blend/Brush/Grab")
    bpy.context.tool_settings.sculpt.brush.strength = 0.5
    points = []
    for i in range(12):
        x = region.width / 2 + i * 8
        y = region.height / 2
        points.append({"name": "stroke", "mouse": (x, y), "mouse_event": (int(x), int(y)),
                       "is_start": i == 0, "location": (i * 0.02, 0, 1), "pressure": 1.0,
                       "time": i * 0.05, "size": 50, "x_tilt": 0, "y_tilt": 0})
    result = bpy.ops.sculpt.brush_stroke(stroke=points, override_location=True)
    print("GRAB_OPERATOR", result, flush=True)
displacement = max((v.co - original).length for v, original in zip(obj.data.vertices, before))
print("GRAB_MAX_DISPLACEMENT", round(displacement, 6), flush=True)
if displacement < 0.0001:
    raise RuntimeError("Grab test produced no measurable deformation")
print("DONE", flush=True)
