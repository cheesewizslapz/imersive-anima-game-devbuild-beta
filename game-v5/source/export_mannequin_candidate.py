"""Export a round-2 mannequin CANDIDATE GLB (never over mannequin_grey.glb; Tyler approves before it replaces anything).
Bakes the current shape-key mix (e.g. Bulk_v4 at 1.0) into the mesh for export only (the .blend is not saved), then
exports rig + meshes + all actions with the same options as build_mannequin_base.py. Constraint-driven helper bones
(knee helpers) are baked into every clip by the exporter (research 2026-10-28 section 2).
Run: blender -b --factory-startup --python source/export_mannequin_candidate.py -- <in.blend> <out.glb>
Prints CANDIDATE DONE with bones, clips, tris.
"""
import sys

import bpy

SRC, OUT = sys.argv[sys.argv.index("--") + 1:][:2]
assert not OUT.replace("\\", "/").endswith("/mannequin_grey.glb"), "never overwrite the approved mannequin"
bpy.ops.wm.open_mainfile(filepath=SRC)
rig = bpy.data.objects["Mannequin_Rig"]
meshes = [c for c in rig.children if c.type == "MESH"]
if rig.animation_data:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.matrix_basis.identity()
for o in meshes:
    if o.data.shape_keys:
        bpy.ops.object.select_all(action="DESELECT")
        bpy.context.view_layer.objects.active = o
        o.select_set(True)
        bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
bpy.ops.object.select_all(action="DESELECT")
for o in [rig] + meshes:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT, export_format="GLB", use_selection=True, export_animations=True,
                          export_animation_mode="ACTIONS", export_def_bones=False, export_yup=True)
tris = sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in meshes)
print("CANDIDATE DONE bones", len(rig.data.bones), "clips", len(bpy.data.actions), "tris", tris, "out", OUT)
