"""Find library clips where both hands stay together (candidate two-handed motions). Read-only on the .blend.
Run: blender -b --factory-startup --python source/scan_two_hand_clips.py -- <mannequin folder>
Writes review/two_hand_scan.json: per clip, the share of frames with hands closer than 0.20 m, min/median gap."""
import json, os, statistics, sys
import bpy

D = sys.argv[sys.argv.index("--") + 1]
R = os.path.join(D, "review")
bpy.ops.wm.open_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
scene = bpy.context.scene
rig = bpy.data.objects["Mannequin_Rig"]
out = []
for a in sorted(bpy.data.actions, key=lambda a: a.name):
    rig.animation_data.action = a
    if hasattr(rig.animation_data, "action_slot") and getattr(a, "slots", None):
        rig.animation_data.action_slot = a.slots[0]
    f0, f1 = (int(x) for x in a.frame_range)
    gaps = []
    for f in range(f0, f1 + 1):
        scene.frame_set(f)
        l = rig.matrix_world @ rig.pose.bones["hand_l"].head
        r = rig.matrix_world @ rig.pose.bones["hand_r"].head
        gaps.append((l - r).length)
    close = sum(1 for g in gaps if g < 0.20) / len(gaps)
    out.append({"clip": a.name, "frames": f1 - f0 + 1, "share_close": round(close, 2),
                "min_gap": round(min(gaps), 3), "median_gap": round(statistics.median(gaps), 3)})
out.sort(key=lambda r: -r["share_close"])
json.dump(out, open(os.path.join(R, "two_hand_scan.json"), "w"), indent=1)
for r in out[:15]:
    print("SCAN", r)
