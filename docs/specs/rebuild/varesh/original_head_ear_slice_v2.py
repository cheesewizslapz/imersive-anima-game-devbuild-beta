"""Test sculpt isolation on the already-licensed original, preserving its face.

The original is never saved over. Based on measured source coordinates and the
previously documented Mask Slice method; result requires visual review.
"""
import bpy
import bmesh
import os
import traceback

OUT = os.path.join(os.environ["TEMP"], "varesh-original-face-02")
os.makedirs(OUT, exist_ok=True)
if os.path.exists(os.path.join(OUT, "original_face_02.blend")):
    raise RuntimeError("Review copy already exists; preserve it before rerunning")

def run():
    try:
        area = next(a for a in bpy.context.screen.areas if a.type == "VIEW_3D")
        region = next(r for r in area.regions if r.type == "WINDOW")
        obj = bpy.data.objects["SK_Varesh_Sculpt"]
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        attr = obj.data.attributes.get(".sculpt_mask") or obj.data.attributes.new(".sculpt_mask", "FLOAT", "POINT")
        masked = 0
        for vertex in obj.data.vertices:
            p = vertex.co
            selected = 0.47 < p.y < 0.58 and p.z > 0.59 and abs(p.x) > 0.083
            attr.data[vertex.index].value = 1.0 if selected else 0.0
            masked += int(selected)
        print("MASKED_VERTICES", masked, flush=True)
        if masked < 100:
            raise RuntimeError("Unexpected mask size")
        with bpy.context.temp_override(area=area, region=region):
            bpy.ops.object.mode_set(mode="SCULPT")
            print("SLICE", bpy.ops.sculpt.paint_mask_slice(mask_threshold=0.5, fill_holes=True, new_object=False), flush=True)
            bpy.ops.object.mode_set(mode="OBJECT")
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        print("NONMANIFOLD_EDGES", sum(not e.is_manifold for e in bm.edges), "POLYGONS", len(bm.faces), flush=True)
        bm.free()
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "original_face_02.blend"), compress=True)
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.wm.ply_export(filepath=os.path.join(OUT, "original_face_02.ply"), export_selected_objects=True)
        print("DONE", flush=True)
    except Exception:
        traceback.print_exc()
    finally:
        bpy.ops.wm.quit_blender()
    return None

bpy.app.timers.register(run, first_interval=3.0)
