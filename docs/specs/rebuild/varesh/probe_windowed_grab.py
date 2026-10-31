"""Disposable, windowed-session probe; never loads or writes a game asset."""
import bpy
import traceback

def run_probe():
    try:
        area = next(a for a in bpy.context.screen.areas if a.type == "VIEW_3D")
        region = next(r for r in area.regions if r.type == "WINDOW")
        view = area.spaces.active.region_3d
        view.view_perspective = "ORTHO"
        view.view_distance = 5.0
        view.view_rotation = (1, 0, 0, 0)
        with bpy.context.temp_override(area=area, region=region):
            bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32)
            obj = bpy.context.object
            baseline = [v.co.copy() for v in obj.data.vertices]
            bpy.ops.object.mode_set(mode="SCULPT")
            bpy.ops.brush.asset_activate(asset_library_type="ESSENTIALS", relative_asset_identifier="brushes/essentials_brushes-mesh_sculpt.blend/Brush/Grab")
            bpy.context.tool_settings.sculpt.brush.strength = 0.5
            samples = []
            for i in range(20):
                x, y = region.width / 2 + i * 6, region.height / 2
                samples.append({"name": "stroke", "mouse": (x, y), "mouse_event": (int(x), int(y)),
                                "is_start": i == 0, "location": (i * 0.01, 0, 1), "pressure": 1.0,
                                "time": i * 0.05, "size": 100, "x_tilt": 0, "y_tilt": 0})
            print("OPERATOR", bpy.ops.sculpt.brush_stroke(stroke=samples, override_location=True), flush=True)
        bpy.ops.object.mode_set(mode="OBJECT")
        distance = max((v.co - original).length for v, original in zip(obj.data.vertices, baseline))
        print("MAX_DISPLACEMENT", distance, flush=True)
        print("DONE" if distance > 0.0001 else "FAILED_NO_DEFORMATION", flush=True)
    except Exception:
        traceback.print_exc()
    finally:
        bpy.ops.wm.quit_blender()
    return None

bpy.app.timers.register(run_probe, first_interval=3.0)
