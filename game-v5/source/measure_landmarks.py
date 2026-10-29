"""Measure the mannequin's landmarks in head units (research: docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md).
Run: blender -b --factory-startup --python source/measure_landmarks.py -- <file.blend> [<out.json>]
Read-only. Rest pose (no action). Front = -Y, up = +Z, midline = x near 0.
Targets at 8 heads (heads down from the top of the head): chin 1, nipples 2, navel 3, crotch 4, knee about 6;
deltoid width 2.25-2.33 heads; hip width 1.5 heads. Heuristic landmarks are labelled as approximate.
"""
import json
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=args[0])
out = args[1] if len(args) > 1 else None
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
if rig.animation_data:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.matrix_basis.identity()
bpy.context.view_layer.update()
ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
V = [body.matrix_world @ v.co for v in ev.data.vertices]
def joint(name, tail=False):
    b = rig.data.bones[name]
    return rig.matrix_world @ (b.tail_local if tail else b.head_local)

top = max(p.z for p in V)
foot = min(p.z for p in V)
height = top - foot
MID = 0.0025                                      # midline band (m)
head_j = joint("Head")
# chin: read off the front midline profile (1 cm bands, |x| < 6 mm). Going down from the face, the chin is the
# last band before the profile steps back by more than 2.5 cm (the underside of the jaw). Measured, not assumed:
# the 2026-10-29 profile showed the chin at about 1.56 m and the jaw underside stepping back 4 cm below it.
neck = joint("neck_01")
def front_y(z):
    band = [p for p in V if abs(p.x) < 0.006 and abs(p.z - z) < 0.006 and p.y < 0.05]
    return (min(p.y for p in band), band) if band else (None, [])
chin = None
z = head_j.z + 0.06
prev = front_y(z)
while z > neck.z:
    z2 = z - 0.01
    cur = front_y(z2)
    if prev[0] is not None and cur[0] is not None and cur[0] - prev[0] > 0.025:
        chin = min(prev[1], key=lambda p: p.z)          # bottom of the last chin band
        break
    prev, z = cur, z2
if chin is None:
    raise SystemExit("chin step not found in the front profile")
head_h = top - chin.z
heads = height / head_h
def hu(z):
    return round((top - z) / head_h, 2)

# nipples (approximate): most forward chest point, 7-13 cm off the midline, between the arm joint and 25 cm below it
sh = joint("upperarm_l")
nip_c = [p for p in V if 0.07 < abs(p.x) < 0.13 and sh.z - 0.25 < p.z < sh.z]
nip = min(nip_c, key=lambda p: p.y)
# navel (approximate, if modelled): deepest midline front point between the crotch and 20 cm below the nipples
crotch_c = [p for p in V if abs(p.x) < MID and p.z < joint("thigh_l").z + 0.05 and p.z > joint("calf_l").z]
crotch = min(crotch_c, key=lambda p: p.z)
nav_c = [p for p in V if abs(p.x) < MID and p.y < 0 and crotch.z + 0.08 < p.z < nip.z - 0.12]
navel = max(nav_c, key=lambda p: p.y) if nav_c else None
knee = joint("calf_l")
# deltoid width (approximate): outermost point within 12 cm of the shoulder joint and +/-6 cm of its height
del_c = [p for p in V if (p - sh).length < 0.12 and abs(p.z - sh.z) < 0.06 and p.x > 0]
delt_w = 2 * max(p.x for p in del_c)
# hip width at the thigh-joint height (+/-3 cm), excluding the hands
hip_z = joint("thigh_l").z
hip_c = [p for p in V if abs(p.z - hip_z) < 0.03 and abs(p.x) < 0.30]
hip_w = max(p.x for p in hip_c) - min(p.x for p in hip_c)

lm = {
    "height_m": round(height, 4), "head_height_m": round(head_h, 4), "heads_tall": round(heads, 3),
    "chin": {"z": round(chin.z, 4), "heads_down": hu(chin.z), "target": 1.0},
    "nipples_approx": {"z": round(nip.z, 4), "heads_down": hu(nip.z), "target": 2.0},
    "navel_approx": ({"z": round(navel.z, 4), "heads_down": hu(navel.z), "target": 3.0} if navel else None),
    "crotch": {"z": round(crotch.z, 4), "heads_down": hu(crotch.z), "target": 4.0},
    "knee_joint": {"z": round(knee.z, 4), "heads_down": hu(knee.z), "target": 6.0},
    "deltoid_width_approx": {"m": round(delt_w, 4), "heads": round(delt_w / head_h, 2), "target": "2.25-2.33"},
    "hip_width": {"m": round(hip_w, 4), "heads": round(hip_w / head_h, 2), "target": 1.5},
    "legs_share": round((crotch.z - foot) / height, 3),
}
# where is the gap? compare segment lengths with the 8-head ideal (in head units of an 8-head figure)
h8 = height / 8
lm["segments_vs_8head_ideal"] = {
    "head_top_to_chin": [round(head_h / h8, 2), 1.0],
    "chin_to_crotch_torso": [round((chin.z - crotch.z) / h8, 2), 3.0],
    "crotch_to_floor_legs": [round((crotch.z - foot) / h8, 2), 4.0],
}
print("LANDMARKS", json.dumps(lm))
if out:
    json.dump(lm, open(out, "w"), indent=1)
