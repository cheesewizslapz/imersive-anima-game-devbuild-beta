"""Review the original licensed head from measured, uncropped views."""
import bpy
import os
from mathutils import Vector

scene = bpy.context.scene
for obj in bpy.data.objects:
    if obj.type == "MESH":
        obj.hide_render = obj.name != "SK_Varesh_Sculpt"
scene.timeline_markers.clear()
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "SINGLE"
scene.display.shading.single_color = (0.6, 0.6, 0.6)
scene.display.shading.show_cavity = True
scene.render.resolution_x, scene.render.resolution_y = 1200, 900
scene.render.resolution_percentage = 100
data = bpy.data.cameras.new("OriginalHeadCamera")
camera = bpy.data.objects.new("OriginalHeadCamera", data)
scene.collection.objects.link(camera)
scene.camera = camera
data.type = "ORTHO"
data.ortho_scale = 0.52
out = os.path.join(os.environ["TEMP"], "varesh-original-head-views-" + os.environ.get("VARESH_VIEW_LABEL", "reference"))
os.makedirs(out, exist_ok=True)
for name, loc, target in [
    ("side", (-2, 0.53, 0.62), (0, 0.53, 0.62)),
    ("front", (0, 3, 0.62), (0, 0.53, 0.62)),
    ("top", (0, 0.53, 3), (0, 0.53, 0)),
    ("oblique", (-2, 2, 1.2), (0, 0.53, 0.62)),
]:
    camera.location = loc
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = os.path.join(out, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("HEAD_VIEW", scene.render.filepath, flush=True)
print("DONE", flush=True)
