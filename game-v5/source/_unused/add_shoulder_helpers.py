"""Add the two shoulder (deltoid) helper bones Tyler approved on 2026-10-29, then save the .blend.
Run: blender -b --factory-startup --python source/add_shoulder_helpers.py -- <mannequin folder> <transfer>
Sources (docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md + tech-artists.org/t/4529):
- a deltoid helper runs "from a bit above the distal end of the collar bone to 1/3rd down the humerus";
- duplicate the shoulder joint so it follows the arm (Maya rigging wiki, biped arm rig); game-safe without bone scaling.
Design v2 (Tyler 2026-10-28, after the council: "strengthen per the source"): deltoid_helper_<s> runs from 2 cm above
the clavicle's outer end ("a bit above the distal end of the collar bone") to 1/3 down the upper arm ("to 1/3rd down
the humerus"), parented to clavicle_<s>, deform ON, with a Damped Track constraint aiming it at that point on the upper
arm (head_tail = 1/3), so it swings with the arm but never rolls with it. The exporter bakes it into every clip
(Tyler: all clips are made in Blender), so no Godot driver is used.
Weights: in the deltoid-cap region (upper arm + clavicle/spine_03 weights, within 9 cm of the helper's segment),
<transfer> (a starting value, measured afterwards with rom_weights.py) of the upper-arm weight moves to the helper,
fading to 0 at 9 cm. Then Clean / Limit Total 4 / Normalize All.
"""
import os
import sys

import bpy
from mathutils import Vector
from mathutils.geometry import intersect_point_line

args = sys.argv[sys.argv.index("--") + 1:]
D = args[0]
TRANSFER = float(args[1]) if len(args) > 1 else 0.5
R = os.path.join(D, "review")
bpy.ops.wm.open_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
meshes = [c for c in rig.children if c.type == "MESH"]
if rig.animation_data:
    rig.animation_data.action = None
assert "deltoid_helper_l" not in rig.data.bones, "helpers already added (start from the 8-head + elbow-fix .blend)"

bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
eb = rig.data.edit_bones
for s in ("l", "r"):
    up = eb[f"upperarm_{s}"]
    h = eb.new(f"deltoid_helper_{s}")
    cl = eb[f"clavicle_{s}"]
    h.head = cl.tail + Vector((0, 0, 0.02))
    h.tail = up.head + (up.tail - up.head) / 3.0
    h.roll = 0.0
    h.parent = eb[f"clavicle_{s}"]
    h.use_connect = False
    h.use_deform = True
SEG = {s: (rig.matrix_world @ eb[f"deltoid_helper_{s}"].head, rig.matrix_world @ eb[f"deltoid_helper_{s}"].tail) for s in ("l", "r")}
bpy.ops.object.mode_set(mode="POSE")
for s in ("l", "r"):
    pb = rig.pose.bones[f"deltoid_helper_{s}"]
    c = pb.constraints.new("DAMPED_TRACK")
    c.name = "aim_third_down_upperarm"
    c.target = rig
    c.subtarget = f"upperarm_{s}"
    c.head_tail = 1.0 / 3.0
    c.track_axis = "TRACK_Y"
bpy.ops.object.mode_set(mode="OBJECT")

# ---------- weights: move part of the upper-arm weight in the deltoid cap onto the helper ----------
RADIUS = 0.09
for o in meshes:
    for s in ("l", "r"):
        o.vertex_groups.new(name=f"deltoid_helper_{s}")
GI = {g.name: g.index for g in body.vertex_groups}
moved = {"l": 0, "r": 0}
for v in body.data.vertices:
    for s in ("l", "r"):
        gi_up = GI[f"upperarm_{s}"]
        w_up = next((g.weight for g in v.groups if g.group == gi_up), 0.0)
        if w_up <= 0:
            continue
        w_cap = sum(g.weight for g in v.groups if g.group in (GI[f"clavicle_{s}"], GI["spine_03"]))
        if w_cap <= 0.05:
            continue
        p = body.matrix_world @ v.co
        a, b = SEG[s]
        q, t = intersect_point_line(p, a, b)
        t = min(max(t, 0.0), 1.0)
        dist = (p - (a + (b - a) * t)).length
        if dist >= RADIUS:
            continue
        share = TRANSFER * w_up * (1.0 - dist / RADIUS)
        body.vertex_groups[f"upperarm_{s}"].add([v.index], w_up - share, "REPLACE")
        body.vertex_groups[f"deltoid_helper_{s}"].add([v.index], share, "ADD")
        moved[s] += 1
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.01, keep_single=True)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
print("HELPERS added; vertices sharing weight with the helper:", moved, "transfer", TRANSFER, "bones", len(rig.data.bones))
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
print("HELPERS SAVED")
