"""One visually planned Grab stroke on a disposable Varesh copy, never the source.

Run in a windowed Blender session (can be hidden) with sculpt5 loaded. The
viewport uses a side view; the original .blend is never saved over.
"""
import bpy
import os
import traceback
from mathutils import Vector
from bpy_extras.view3d_utils import location_3d_to_region_2d

OUT = os.path.join(os.environ["TEMP"], "varesh-guided-sculpt-retry")
os.makedirs(OUT, exist_ok=True)
if os.path.exists(os.path.join(OUT, "guided_sculpt_retry.blend")):
    raise RuntimeError("Review copy already exists; preserve it before rerunning")

def setup_view():
    try:
        area = next(a for a in bpy.context.screen.areas if a.type == "VIEW_3D")
        region = next(r for r in area.regions if r.type == "WINDOW")
        obj = bpy.data.objects["SK_Varesh_Sculpt"]
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        for other in bpy.context.selected_objects:
            if other != obj:
                other.select_set(False)
        view = area.spaces.active.region_3d
        view.view_perspective = "ORTHO"
        view.view_location = (0, 0.53, 0.45)
        view.view_distance = 0.8
        view.view_rotation = Vector((1, 0, 0)).to_track_quat("-Z", "Y")
        bpy.app.timers.register(run_stroke, first_interval=2.0)
    except Exception:
        traceback.print_exc()
        bpy.ops.wm.quit_blender()
    return None

def run_stroke():
    try:
        area = next(a for a in bpy.context.screen.areas if a.type == "VIEW_3D")
        region = next(r for r in area.regions if r.type == "WINDOW")
        view = area.spaces.active.region_3d
        obj = bpy.data.objects["SK_Varesh_Sculpt"]
        # Restrict movement to the head and fade at its connection to the neck.
        mask = obj.data.attributes.get(".sculpt_mask") or obj.data.attributes.new(".sculpt_mask", "FLOAT", "POINT")
        for vertex in obj.data.vertices:
            mask.data[vertex.index].value = max(0.0, min(1.0, (0.49 - vertex.co.y) / 0.07))
        candidates = [v for v in obj.data.vertices if abs(v.co.y - 0.69) < 0.008 and abs(v.co.z - 0.38) < 0.012]
        if not candidates:
            raise RuntimeError("Muzzle landmark not found; no sculpt performed")
        hit = obj.matrix_world @ min(candidates, key=lambda v: v.co.x).co
        # Reference-guided first step: pull the short, blunt muzzle forward.
        dest = hit + Vector((0, 0.035, 0))
        screen_start = location_3d_to_region_2d(region, view, hit)
        screen_end = location_3d_to_region_2d(region, view, dest)
        if screen_start is None or screen_end is None:
            raise RuntimeError("Viewport projection failed; no sculpt performed")
        print("STROKE", tuple(hit), tuple(screen_start), tuple(screen_end), flush=True)
        before = [v.co.copy() for v in obj.data.vertices]
        with bpy.context.temp_override(area=area, region=region):
            bpy.ops.object.mode_set(mode="SCULPT")
            bpy.context.tool_settings.sculpt.use_symmetry_x = True
            bpy.ops.brush.asset_activate(asset_library_type="ESSENTIALS", relative_asset_identifier="brushes/essentials_brushes-mesh_sculpt.blend/Brush/Grab 2D")
            brush = bpy.context.tool_settings.sculpt.brush
            brush.strength = 0.35
            brush.size = 220
            samples = []
            for i in range(12):
                t = i / 11
                xy = screen_start.lerp(screen_end, t)
                pos = hit.lerp(dest, t)
                samples.append({"name": "stroke", "mouse": tuple(xy), "mouse_event": (int(xy.x), int(xy.y)),
                                "is_start": i == 0, "location": tuple(pos), "pressure": 1.0,
                                "time": i * 0.05, "size": 220, "x_tilt": 0, "y_tilt": 0})
            print("OPERATOR", bpy.ops.sculpt.brush_stroke(stroke=samples, override_location=True), flush=True)
            bpy.ops.object.mode_set(mode="OBJECT")
        movement = max((v.co - original).length for v, original in zip(obj.data.vertices, before))
        print("MAX_DISPLACEMENT", movement, flush=True)
        if movement < 0.0001 or movement > 0.08:
            raise RuntimeError("Stroke displacement outside safe review range; copy will not be saved")
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "guided_sculpt_retry.blend"), compress=True)
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.wm.ply_export(filepath=os.path.join(OUT, "guided_preview_retry.ply"), export_selected_objects=True)
        print("DONE", flush=True)
    except Exception:
        traceback.print_exc()
    finally:
        bpy.ops.wm.quit_blender()
    return None

bpy.app.timers.register(setup_view, first_interval=3.0)
