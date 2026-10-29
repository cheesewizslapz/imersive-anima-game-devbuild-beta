"""Mannequin round 2, steps 5-6: knee and glute helper bones (research docs/research/2026-10-28-mannequin-bends-mass-style.md
sections 2-3).
Knee recipe (Blender Artists, opened for the research): "The knee bone is a child of the upper leg and has a Copy Rotation
constraint on it targeting the lower leg ... local space, influence at 0.5." The glute helper is the same pattern at the
hip (weak source, by analogy): child of the pelvis, copying half of the thigh's rotation.
Godot trap (research section 3): position tracks of non-profile bones are removed on import, so helpers ROTATE ONLY.
The glTF exporter bakes constraint-driven deform bones into every clip.

Weights: in each joint band (vertices weighted to both neighbours), the helper takes
  share = transfer * (w_a + w_b) * 4 * w_a * w_b / (w_a + w_b)^2      (largest where the split is 50/50)
taken from the two neighbours in proportion. Then Clean / Limit Total 4 / Normalize All.
Run: blender -b --factory-startup --python source/add_knee_glute_helpers.py -- <in.blend> <out.blend> [knee=0.5] [glute=0.5]
Prints HELPERS DONE. Never overwrites <in.blend>.
"""
import sys

import bpy

args = sys.argv[sys.argv.index("--") + 1:]
SRC, OUT = args[0], args[1]
P = {k: float(v) for k, v in (a.split("=") for a in args[2:] if "=" in a)}
KNEE, GLUTE = P.get("knee", 0.5), P.get("glute", 0.5)
assert SRC != OUT, "never overwrite the input"
bpy.ops.wm.open_mainfile(filepath=SRC)
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
if rig.animation_data:
    rig.animation_data.action = None
assert "knee_helper_l" not in rig.data.bones, "helpers already present"
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
eb = rig.data.edit_bones
SPEC = []   # (helper, parent, copy-from, band A, band B, transfer)
for s in ("l", "r"):
    calf, thigh, pelvis = eb[f"calf_{s}"], eb[f"thigh_{s}"], eb["pelvis"]
    k = eb.new(f"knee_helper_{s}")
    k.head = calf.head.copy()
    k.tail = calf.head + (calf.tail - calf.head).normalized() * 0.08
    k.roll = calf.roll
    k.parent = thigh
    k.use_connect = False
    k.use_deform = True
    SPEC.append((f"knee_helper_{s}", f"calf_{s}", f"thigh_{s}", f"calf_{s}", KNEE))
    if GLUTE <= 0:
        continue                                     # 2026-10-28: two passes, no hip gain -> glute helper dropped
    g = eb.new(f"glute_helper_{s}")
    g.head = thigh.head.copy()
    g.tail = thigh.head + (thigh.tail - thigh.head).normalized() * 0.08
    g.roll = thigh.roll
    g.parent = pelvis
    g.use_connect = False
    g.use_deform = True
    SPEC.append((f"glute_helper_{s}", f"thigh_{s}", "pelvis", f"thigh_{s}", GLUTE))
bpy.ops.object.mode_set(mode="POSE")
for helper, src, a, b, _ in SPEC:
    c = rig.pose.bones[helper].constraints.new("COPY_ROTATION")
    c.name = "half_of_" + src
    c.target = rig
    c.subtarget = src
    c.target_space = "LOCAL"
    c.owner_space = "LOCAL"
    c.mix_mode = "REPLACE"
    c.influence = 0.5
bpy.ops.object.mode_set(mode="OBJECT")
for helper, *_ in SPEC:
    body.vertex_groups.new(name=helper)
GI = {g.name: g.index for g in body.vertex_groups}
count = {}
for v in body.data.vertices:
    ws = {g.group: g.weight for g in v.groups}
    for helper, src, a, b, tr in SPEC:
        wa, wb = ws.get(GI[a], 0.0), ws.get(GI[b], 0.0)
        tot = wa + wb
        if wa <= 0.02 or wb <= 0.02:
            continue
        share = tr * tot * 4 * wa * wb / (tot * tot)
        body.vertex_groups[a].add([v.index], wa - share * wa / tot, "REPLACE")
        body.vertex_groups[b].add([v.index], wb - share * wb / tot, "REPLACE")
        body.vertex_groups[helper].add([v.index], share, "ADD")
        ws[GI[a]], ws[GI[b]] = wa - share * wa / tot, wb - share * wb / tot
        count[helper] = count.get(helper, 0) + 1
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.01, keep_single=True)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
bpy.ops.wm.save_as_mainfile(filepath=OUT)
print("HELPERS DONE", count, "knee", KNEE, "glute", GLUTE, "bones", len(rig.data.bones), "out", OUT)
