"""Render only the imported head-base meshes for an honest source inspection."""
import bpy
import os
from mathutils import Vector

scene = bpy.context.scene
for obj in bpy.data.objects:
    if obj.type in {"MESH", "CURVE", "SURFACE", "META", "FONT"}:
        obj.hide_render = obj.name not in {"Object_5", "Object_6", "Object_7"}
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "SINGLE"
scene.display.shading.single_color = (0.62, 0.62, 0.62)
scene.display.shading.show_cavity = True
scene.render.resolution_x = 1000
scene.render.resolution_y = 700
scene.render.resolution_percentage = 100
camera_data = bpy.data.cameras.new("InspectionCamera")
camera = bpy.data.objects.new("InspectionCamera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera
scene.timeline_markers.clear()
camera_data.type = "ORTHO"
camera_data.ortho_scale = 2.15
output = os.path.join(os.environ["TEMP"], "varesh-source-inspection")
os.makedirs(output, exist_ok=True)
for name, position in [("side_x", (-4, 0, 0.3)), ("side_y", (0, 4, 0.3)), ("top", (0, 0, 4))]:
    camera.location = position
    camera.rotation_euler = (Vector((0, 0, 0)) - camera.location).to_track_quat("-Z", "Y").to_euler()
    print("CAMERA_AXES", name, "right", tuple(round(n, 3) for n in camera.rotation_euler.to_quaternion() @ Vector((1, 0, 0))), "up", tuple(round(n, 3) for n in camera.rotation_euler.to_quaternion() @ Vector((0, 1, 0))), flush=True)
    scene.render.filepath = os.path.join(output, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("SOURCE_RENDER", scene.render.filepath, flush=True)
print("DONE", flush=True)
