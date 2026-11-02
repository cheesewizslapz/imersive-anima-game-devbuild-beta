"""Experimental non-destructive head fit; creates an isolated review copy only.

This is not a finished sculpt: seams are deliberately left visible for review.
"""
import bpy
import bmesh
import math
import os
from mathutils import Vector, Matrix

scene = bpy.context.scene
out = os.path.join(os.environ["TEMP"], "varesh-fit-preview-02")
os.makedirs(out, exist_ok=True)
for obj in bpy.data.objects:
    if obj.type == "MESH":
        obj.hide_render = True

def extracted(name, sources, plane_co, plane_no, clear_inner, clear_outer):
    combined = bmesh.new()
    for source in sources:
        part = bmesh.new()
        part.from_mesh(source.data)
        bmesh.ops.transform(part, matrix=source.matrix_world, verts=part.verts)
        bmesh.ops.bisect_plane(part, geom=list(part.verts) + list(part.edges) + list(part.faces),
                               dist=0.00001, plane_co=plane_co, plane_no=plane_no,
                               clear_inner=clear_inner, clear_outer=clear_outer)
        if name == "PREVIEW_Head":
            # The first review exposed source forelegs in the head selection.
            # A second plane removes lower-body geometry before fitting.
            bmesh.ops.bisect_plane(part, geom=list(part.verts) + list(part.edges) + list(part.faces),
                                   dist=0.00001, plane_co=Vector((0, 0, 0.05)),
                                   plane_no=Vector((0, 0, 1)), clear_inner=True, clear_outer=False)
        mesh = bpy.data.meshes.new(name + "_part")
        part.to_mesh(mesh)
        part.free()
        combined.from_mesh(mesh)
        bpy.data.meshes.remove(mesh)
    mesh = bpy.data.meshes.new(name)
    combined.to_mesh(mesh)
    combined.free()
    obj = bpy.data.objects.new(name, mesh)
    scene.collection.objects.link(obj)
    for face in mesh.polygons:
        face.use_smooth = True
    return obj

body = extracted("PREVIEW_Body", [bpy.data.objects["SK_Varesh_Sculpt"]],
                 Vector((0, 0.44, 0)), Vector((0, 1, 0)), False, True)
direction = Vector((0.65, -0.76, 0)).normalized()
head = extracted("PREVIEW_Head", [bpy.data.objects[n] for n in ("Object_5", "Object_6", "Object_7")],
                 Vector((0.31, -0.11, 0)), direction, True, False)
rotation = Matrix.Rotation(math.atan2(direction.x, direction.y), 4, "Z")
for vert in head.data.vertices:
    vert.co = rotation @ vert.co
coords = [v.co for v in head.data.vertices]
if not coords:
    raise RuntimeError("Head extraction produced no vertices")
length = max(v.y for v in coords) - min(v.y for v in coords)
factor = 0.27 / length
for vert in head.data.vertices:
    vert.co *= factor
coords = [v.co for v in head.data.vertices]
offset = Vector((-(max(v.x for v in coords) + min(v.x for v in coords)) / 2,
                 0.70 - max(v.y for v in coords), 0.56 - max(v.z for v in coords)))
for vert in head.data.vertices:
    vert.co += offset
print("FIT_HEAD", "vertices", len(coords), "source_length", round(length, 4), "scale", round(factor, 4), flush=True)

scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "SINGLE"
scene.display.shading.single_color = (0.6, 0.6, 0.6)
scene.display.shading.show_cavity = True
scene.render.resolution_x, scene.render.resolution_y = 1200, 800
scene.render.resolution_percentage = 100
scene.timeline_markers.clear()
camera_data = bpy.data.cameras.new("FitCamera")
camera = bpy.data.objects.new("FitCamera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera
camera_data.type = "ORTHO"
for name, position, target, scale in [
    ("side", (-3, 0, 0.4), (0, 0, 0.4), 1.85),
    ("three_quarter", (-1.6, 1.9, 1.0), (0, 0.05, 0.36), 1.85),
    ("head", (-1.1, 1.8, 0.8), (0, 0.52, 0.45), 0.65),
]:
    camera.location = position
    camera.rotation_euler = (Vector(target) - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera_data.ortho_scale = scale
    scene.render.filepath = os.path.join(out, name + ".png")
    bpy.ops.render.render(write_still=True)
    print("FIT_RENDER", scene.render.filepath, flush=True)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(out, "varesh_fit_preview.blend"), compress=True)
print("DONE", flush=True)
