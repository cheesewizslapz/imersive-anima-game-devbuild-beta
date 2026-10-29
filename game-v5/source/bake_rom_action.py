"""Bake the range-of-motion poses into a clip 'ROM_Test' and export a GLB (research 2026-10-29: a ROM test clip, checked in
the engine). Run: blender -b --factory-startup --python source/bake_rom_action.py -- <blend> <out.glb>
Frame 1 = rest, then one pose every 10 frames in the order of rom_poses.POSES; the frame list is written next to the GLB
as <out>.frames.json. Read-only on the .blend (never saved). Constraints (the shoulder helpers) are baked by the exporter.
"""
import json
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rom_poses  # noqa: E402

blend, out = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.open_mainfile(filepath=blend)
rig = bpy.data.objects["Mannequin_Rig"]
rom_poses.init(rig)
# Blender 5.2 has no Action.fcurves (slotted actions), so set the interpolation for NEW keys before keying
# (council 2026-10-28: the old fcurves loop silently did nothing and Godot blended between poses).
bpy.context.preferences.edit.keyframe_new_interpolation_type = "CONSTANT"
act = bpy.data.actions.new("ROM_Test")
act.use_fake_user = True
rig.animation_data_create()
frames = {}
probes = {}


def key_all(frame):
    for pb in rig.pose.bones:
        pb.rotation_mode = "QUATERNION"
        pb.keyframe_insert("location", frame=frame)
        pb.keyframe_insert("rotation_quaternion", frame=frame)
        pb.keyframe_insert("scale", frame=frame)


def capture():
    """Compute nothing here: just store each bone's local (basis) transform after a pose was built with no action."""
    return {pb.name: pb.matrix_basis.copy() for pb in rig.pose.bones}


def write_and_key(stored, frame):
    # the action stays assigned while writing, and no depsgraph update runs before keying, so nothing overwrites it
    rig.animation_data.action = act
    for pb in rig.pose.bones:
        pb.matrix_basis = stored[pb.name]
    key_all(frame)


poses = [("rest", None)] + list(rom_poses.POSES.items())
f = 1
for name, fn in poses:
    rom_poses.clear()                      # action None, rest pose
    if fn:
        fn()
    stored = capture()
    bpy.context.view_layer.update()
    pr = {}
    for a_, b_ in (("upperarm_l", "lowerarm_l"), ("lowerarm_l", "hand_l"), ("thigh_l", "calf_l"), ("upperarm_r", "lowerarm_r")):
        d = (rig.matrix_world @ rig.pose.bones[b_].head) - (rig.matrix_world @ rig.pose.bones[a_].head)
        d = d.normalized()
        pr[f"{a_}>{b_}"] = [round(d.x, 4), round(d.z, 4), round(-d.y, 4)]
    probes[name] = pr
    write_and_key(stored, f)
    frames[name] = f
    f = 10 if f == 1 else f + 10
# verify: every key is CONSTANT (read through the action's channelbag; fail loudly otherwise)
from bpy_extras import anim_utils  # noqa: E402
cb = anim_utils.action_get_channelbag_for_slot(act, rig.animation_data.action_slot)
for fc in cb.fcurves:                      # the preference above does not apply to Python keyframe_insert: set directly
    for kp in fc.keyframe_points:
        kp.interpolation = "CONSTANT"
n_keys = sum(len(fc.keyframe_points) for fc in cb.fcurves)
n_const = sum(1 for fc in cb.fcurves for kp in fc.keyframe_points if kp.interpolation == "CONSTANT")
assert n_keys > 0 and n_const == n_keys, f"interpolation not constant: {n_const}/{n_keys}"
print("ROMBAKE constant keys", n_const, "of", n_keys)
bpy.context.scene.frame_start, bpy.context.scene.frame_end = 1, max(frames.values())
rig.animation_data.action = act
# round 2: bake any shape-key mix (the bulk) into the mesh for this test export only (the .blend is never saved)
for o in [c for c in rig.children if c.type == "MESH" and c.data.shape_keys]:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
bpy.ops.object.select_all(action="DESELECT")
for o in [rig] + [c for c in rig.children if c.type == "MESH"]:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_animations=True,
                          export_animation_mode="ACTIONS", export_def_bones=False, export_yup=True)
json.dump({"fps": bpy.context.scene.render.fps, "frames": frames, "probe_dirs_godot_axes": probes}, open(out + ".frames.json", "w"), indent=1)
print("ROMBAKE", out, len(frames), "poses")
