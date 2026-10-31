"""Test a researched mouth-seam operation on a flat patch, not creature anatomy.

Run with installed Blender --background --factory-startup --python this_file.
Sources and limits are recorded in the free workflow manual research note.
The output is isolated technique evidence; it never opens a Varesh source.
"""
import json
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

OUT = Path(__file__).parent / "evidence" / "2026-10-31" / "mouth-topology-proof"
if not bpy.app.background or bpy.data.filepath:
    raise RuntimeError("Run only in a fresh background Blender process, without a source file.")
if OUT.exists():
    raise RuntimeError("Evidence already exists; preserve it rather than overwrite.")
OUT.mkdir(parents=True)
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

# Neutral grid: no anatomical dimensions or proportions are implied.
vertices = [(x, 0, z) for z in (-1, 0, 1) for x in (-2, -1, 0, 1, 2)]
faces = [(r * 5 + c, r * 5 + c + 1, (r + 1) * 5 + c + 1, (r + 1) * 5 + c)
         for r in range(2) for c in range(4)]
mesh = bpy.data.meshes.new("TEST_Patch")
mesh.from_pydata(vertices, [], faces)
obj = bpy.data.objects.new("TEST_MouthTopology_NOT_AN_ASSET", mesh)
bpy.context.collection.objects.link(obj)
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
obj.color = (.56, .61, .65, 1)

scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.render.resolution_x = 960
scene.render.resolution_y = 640
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.world.color = (.075, .075, .075)
scene.display.shading.light = "STUDIO"
scene.display.shading.color_type = "OBJECT"
scene.display.shading.show_shadows = False
scene.display.shading.show_cavity = True
scene.display.shading.cavity_type = "BOTH"
scene.display.shading.background_type = "WORLD"
cam_data = bpy.data.cameras.new("TEST_Camera")
camera = bpy.data.objects.new("TEST_Camera", cam_data)
scene.collection.objects.link(camera)
camera.location = (3, -8, 3)
camera.rotation_euler = (Vector((0, 0, 0)) - camera.location).to_track_quat("-Z", "Y").to_euler()
cam_data.type = "ORTHO"
cam_data.ortho_scale = 5.3
scene.camera = camera
metrics = {"purpose": "local topology operation only; no anatomical or game acceptance",
           "blender": bpy.app.version_string, "stages": []}


def is_seam(edge):
    return all(abs(v.co.y) < 1e-5 and abs(v.co.z) < 1e-5 and abs(v.co.x) <= 1.00001
               for v in edge.verts)


def edit_mesh():
    if obj.mode != "EDIT":
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
    return bmesh.from_edit_mesh(mesh)


def select_seam():
    bm = edit_mesh()
    bpy.ops.mesh.select_mode(type="EDGE")
    bpy.ops.mesh.select_all(action="DESELECT")
    selected = [e for e in bm.edges if is_seam(e)]
    assert len(selected) == 2, f"Expected two original edges, found {len(selected)}"
    for edge in selected:
        edge.select_set(True)
    bmesh.update_edit_mesh(mesh)
    return bm, selected


def record(name):
    if obj.mode == "EDIT":
        bpy.ops.object.mode_set(mode="OBJECT")
    bm = bmesh.new()
    bm.from_mesh(mesh)
    boundary = sorted(tuple(round(c, 6) for c in v.co) for v in bm.verts if v.is_boundary)
    info = {"name": name, "vertices": len(bm.verts), "edges": len(bm.edges),
            "faces": len(bm.faces), "boundary": boundary,
            "wire_edges": sum(e.is_wire for e in bm.edges),
            "overconnected_edges": sum(len(e.link_faces) > 2 for e in bm.edges),
            "min_face_area": min(f.calc_area() for f in bm.faces),
            "depth": max(v.co.y for v in bm.verts)}
    if metrics["stages"]:
        assert boundary == metrics["stages"][0]["boundary"], "Outside boundary moved"
    assert info["wire_edges"] == 0 and info["overconnected_edges"] == 0
    assert info["min_face_area"] > 1e-8, "Degenerate face"
    metrics["stages"].append(info)
    # Render actual mesh edges as temporary curves for legible connectivity.
    wires = bpy.data.curves.new("TEST_Wire", "CURVE")
    wires.dimensions = "3D"
    wires.bevel_depth = .008
    wires.bevel_resolution = 0
    for edge in bm.edges:
        spline = wires.splines.new("POLY")
        spline.points.add(1)
        for point, vertex in zip(spline.points, edge.verts):
            point.co = (*vertex.co, 1)
    wire_obj = bpy.data.objects.new("TEST_Wire", wires)
    scene.collection.objects.link(wire_obj)
    wire_obj.color = (.025, .025, .025, 1)
    scene.render.filepath = str(OUT / (name + ".png"))
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(wire_obj, do_unlink=True)
    bpy.data.curves.remove(wires)
    bm.free()


record("01-original-patch")
select_seam()
result = bpy.ops.mesh.offset_edge_loops_slide(
    MESH_OT_offset_edge_loops={"use_cap_endpoint": True},
    TRANSFORM_OT_edge_slide={"value": .22, "use_clamp": True})
assert result == {"FINISHED"}, result
record("02-support-edges")

# Offset selects the added edges. Reselect the preserved original seam explicitly.
bm, seam = select_seam()
for vertex in {v for edge in seam for v in edge.verts}:
    vertex.co.y += .3
bmesh.update_edit_mesh(mesh)
result = bpy.ops.mesh.bevel(offset=.055, segments=1, affect="EDGES")
assert result == {"FINISHED"}, result
# The resulting band is already recessed. Do not invent a full mouth extrusion
# or claim that a simple patch establishes lips, oral volume or jaw anatomy.
record("03-recessed-beveled-seam")
assert metrics["stages"][1]["vertices"] > metrics["stages"][0]["vertices"]
assert metrics["stages"][2]["depth"] > .2
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "technique-only.blend"))
(OUT / "metrics.json").write_text(json.dumps(metrics, indent=2) + "\n", encoding="utf-8")
print(json.dumps(metrics))
print("DONE: topology operation verified; anatomy and full mouth construction UNTESTED")
