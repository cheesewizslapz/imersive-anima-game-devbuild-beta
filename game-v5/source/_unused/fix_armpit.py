"""Clear upper-arm weight out of the side chest and lats with a gradient. Source: the research synthesis plan
(workflow output, plan step 9, not a quote from the saved research doc): "clear upperarm weight out of the side chest and
lat with a radial Gradient, then Mirror". The fade values are INFERRED starting values. Saves the .blend.
Run: blender -b --factory-startup --python source/fix_armpit.py -- <mannequin folder> <fade_m>
Rest pose is a T-pose, so torso vertices sit inside the shoulder joints (|x| < joint x) and arm vertices outside.
For torso-side vertices below the armpit (z < joint z - 3 cm): the upper-arm (and deltoid-helper) weight is scaled by
g = clamp(1 - drop / fade, 0, 1), drop = (joint z - 3 cm) - z; the removed weight goes to spine_03 (or spine_02 below
the spine_03 head). Both sides are done the same way (mirror). Then Clean / Limit Total 4 / Normalize All.
"""
import os
import sys

import bpy

args = sys.argv[sys.argv.index("--") + 1:]
D = args[0]
FADE = float(args[1]) if len(args) > 1 else 0.10
R = os.path.join(D, "review")
bpy.ops.wm.open_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
if rig.animation_data:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.matrix_basis.identity()
bpy.context.view_layer.update()
GI = {g.name: g.index for g in body.vertex_groups}
VG = body.vertex_groups
s3z = (rig.matrix_world @ rig.data.bones["spine_03"].head_local).z
changed = {"l": 0, "r": 0}
for v in body.data.vertices:
    p = body.matrix_world @ v.co
    for s, sx in (("l", 1), ("r", -1)):
        j = rig.matrix_world @ rig.data.bones[f"upperarm_{s}"].head_local
        if not (p.x * sx > 0 and abs(p.x) < abs(j.x) and p.z < j.z - 0.03):
            continue
        drop = (j.z - 0.03) - p.z
        g = max(0.0, min(1.0, 1.0 - drop / FADE))
        removed = 0.0
        for name in (f"upperarm_{s}", f"deltoid_helper_{s}"):
            if name not in GI:
                continue
            w = next((x.weight for x in v.groups if x.group == GI[name]), 0.0)
            if w > 0:
                VG[name].add([v.index], w * g, "REPLACE")
                removed += w * (1 - g)
        if removed > 0:
            VG["spine_03" if p.z >= s3z else "spine_02"].add([v.index], removed, "ADD")
            changed[s] += 1
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.01, keep_single=True)
bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
print("ARMPIT fixed; vertices changed:", changed, "fade", FADE)
