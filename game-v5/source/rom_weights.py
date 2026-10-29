"""Range-of-motion weight check (and optional fix) for the grey mannequin.
Research: docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md (ROM test, worst-frame review, blend the shoulder cap,
neckline and glute fold across 2-3 bones, then Clean / Limit Total 4 / Normalize All).

Run:  blender -b --factory-startup --python source/rom_weights.py -- <mannequin folder> <tag> [fix:<region,...>] [save]
- Poses are placed by geometry (two-bone solves toward world targets, rotations about world axes), never by eye.
- Defect measure per joint region: skin surface area in the pose / area at rest. Collapse < 0.80, stretch/bulge > 1.25.
- fix:<regions> runs one smoothing pass on those regions' vertices (Blender's Smooth weights tool, all deform groups),
  then Clean (0.01), Limit Total 4 and Normalize All. 'save' writes the .blend and re-exports the GLB.
Writes review/rom_<tag>.json and renders the worst pose per region as review/rom_<tag>_<region>.png.
"""
import json
import math
import os
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
D, TAG = args[0], args[1]
FIX = next((a[4:].split(",") for a in args[2:] if a.startswith("fix:")), [])
SAVE = "save" in args[2:]
# per-region smoothing strength: strength:<region>=<factor>/<repeat>,... (default 0.5/4)
STRENGTH = {}
for a in args[2:]:
    if a.startswith("strength:"):
        for item in a[9:].split(","):
            r_, fr = item.split("=")
            f_, n_ = fr.split("/")
            STRENGTH[r_] = (float(f_), int(n_))
R = os.path.join(D, "review")
BLEND = next((a[6:] for a in args[2:] if a.startswith("blend=")), os.path.join(R, "mannequin_grey.blend"))
bpy.ops.wm.open_mainfile(filepath=BLEND)
scene = bpy.context.scene
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
PB = rig.pose.bones
me = body.data
GI = {g.name: g.index for g in body.vertex_groups}


def W(v, name):
    gi = GI.get(name)
    w = next((g.weight for g in v.groups if g.group == gi), 0.0)
    # region membership stays comparable after the shoulder helpers: their weight was taken from the upper arm
    if name.startswith("upperarm_") and f"deltoid_helper_{name[-1]}" in GI:
        hi = GI[f"deltoid_helper_{name[-1]}"]
        w += next((g.weight for g in v.groups if g.group == hi), 0.0)
    # round 2 (2026-10-28): knee and glute helpers took weight half from each neighbour, so give half back here
    for prefix, helper in (("thigh_", "knee_helper_"), ("calf_", "knee_helper_"), ("thigh_", "glute_helper_"), ("pelvis", "glute_helper_")):
        if name.startswith(prefix):
            for s in (("l", "r") if prefix == "pelvis" else (name[-1],)):
                if f"{helper}{s}" in GI:
                    hi = GI[f"{helper}{s}"]
                    w += 0.5 * next((g.weight for g in v.groups if g.group == hi), 0.0)
    return w


# ---------- regions (by weights; mirrored) ----------
def region(pred):
    return {v.index for v in me.vertices if pred(v)}


REG = {}
for s in ("l", "r"):
    REG[f"shoulder_{s}"] = region(lambda v, s=s: W(v, f"upperarm_{s}") > 0.1 and (W(v, f"clavicle_{s}") + W(v, "spine_03")) > 0.05)
    REG[f"elbow_{s}"] = region(lambda v, s=s: W(v, f"upperarm_{s}") > 0.1 and W(v, f"lowerarm_{s}") > 0.1)
    REG[f"hip_{s}"] = region(lambda v, s=s: W(v, f"thigh_{s}") > 0.1 and W(v, "pelvis") > 0.05)
    REG[f"knee_{s}"] = region(lambda v, s=s: W(v, f"thigh_{s}") > 0.1 and W(v, f"calf_{s}") > 0.1)
REG["neck"] = region(lambda v: W(v, "neck_01") > 0.1 or (W(v, "Head") > 0.05 and W(v, "spine_03") > 0.05))
# bones each region's weights are blended across (research: 2-3 bones)
BLEND = {"shoulder": ["clavicle_{s}", "upperarm_{s}", "spine_03"], "elbow": ["upperarm_{s}", "lowerarm_{s}"],
         "hip": ["pelvis", "thigh_{s}"], "knee": ["thigh_{s}", "calf_{s}"], "neck": ["spine_03", "neck_01", "Head"]}


# ---------- poses (shared module) ----------
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rom_poses
rom_poses.init(rig)
from rom_poses import POSES, clear, upd, J  # noqa: E402

# ---------- measure ----------
def poly_sets():
    return {k: [p.index for p in me.polygons if all(vi in vs for vi in p.vertices)] for k, vs in REG.items()}


PS = poly_sets()


def areas():
    upd()
    ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    em = ev.to_mesh()
    a = [p.area for p in em.polygons]
    ev.to_mesh_clear()
    return {k: sum(a[i] for i in ids) for k, ids in PS.items()}


def measure():
    clear()
    rest = areas()
    res = {}
    for pname, fn in POSES.items():
        clear()
        fn()
        a = areas()
        res[pname] = {k: round(a[k] / rest[k], 3) for k in rest if rest[k] > 0}
    clear()
    worst = {}
    for k in REG:
        vals = [(res[p][k], p) for p in res if k in res[p]]
        lo = min(vals)
        hi = max(vals)
        worst[k] = {"min": lo[0], "min_pose": lo[1], "max": hi[0], "max_pose": hi[1],
                    "flag": ("collapse" if lo[0] < 0.80 else "") + (" stretch" if hi[0] > 1.25 else "")}
    return res, worst


# ---------- fix: one smoothing pass on the named regions ----------
def smooth_regions(names):
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = body
    body.select_set(True)
    for name in names:
        side = name.split("_")[-1] if name.split("_")[-1] in ("l", "r") else None
        kind = name.split("_")[0]
        verts = REG[name]
        groups = [g.format(s=side) for g in BLEND[kind]]
        bpy.ops.object.mode_set(mode="EDIT")
        bm = bmesh.from_edit_mesh(me)
        for v in bm.verts:
            v.select = v.index in verts
        bmesh.update_edit_mesh(me)
        for g in groups:
            body.vertex_groups.active_index = GI[g]
            f_, n_ = STRENGTH.get(name, (0.5, 4))
            bpy.ops.object.vertex_group_smooth(group_select_mode="ACTIVE", factor=f_, repeat=n_, expand=0.0)
        bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.mode_set(mode="EDIT")
    bm = bmesh.from_edit_mesh(me)
    for v in bm.verts:
        v.select = True
    bmesh.update_edit_mesh(me)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.vertex_group_clean(group_select_mode="ALL", limit=0.01, keep_single=True)
    bpy.ops.object.vertex_group_limit_total(group_select_mode="ALL", limit=4)
    bpy.ops.object.vertex_group_normalize_all(group_select_mode="ALL", lock_active=False)


def check_weights():
    bad = 0
    mx = 0
    for v in me.vertices:
        gs = [g for g in v.groups if g.weight > 0]
        mx = max(mx, len(gs))
        if not (1 <= len(gs) <= 4) or abs(sum(g.weight for g in gs) - 1.0) > 0.001:
            bad += 1
    return {"max_influences": mx, "verts_not_1_to_4_or_not_summing_to_1": bad}


before = None
if FIX:
    before = measure()[1]
    smooth_regions(FIX)
res, worst = measure()
wcheck = check_weights()
print("WCHECK", wcheck)
for k, v in worst.items():
    print("WORST", k, v)

# render the worst pose per flagged region (or every region on the baseline)
cam = scene.camera
scene.render.resolution_x, scene.render.resolution_y = 500, 560
shots = {}
for k, v in worst.items():
    for which in ("min_pose", "max_pose"):
        p = v[which]
        key = f"{k}_{which[:3]}"
        clear()
        POSES[p]()
        upd()
        ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
        joint = {"shoulder": "upperarm", "elbow": "lowerarm", "hip": "thigh", "knee": "calf"}.get(k.split("_")[0])
        side = k.split("_")[-1]
        c = J(f"{joint}_{side}") if joint else J("neck_01")
        cam.data.ortho_scale = 0.75
        d = Vector((0.75, -0.6, 0.25)).normalized() if side != "r" else Vector((-0.75, -0.6, 0.25)).normalized()
        cam.location = c + d * 6
        cam.rotation_euler = (c - cam.location).to_track_quat("-Z", "Y").to_euler()
        fn = f"rom_{TAG}_{key}.png"
        scene.render.filepath = os.path.join(R, fn)
        bpy.ops.render.render(write_still=True)
        shots[key] = {"pose": p, "ratio": v[which.replace("_pose", "")], "file": fn}
clear()
json.dump({"tag": TAG, "fix": FIX, "strength": STRENGTH, "worst_before_fix": before, "worst": worst, "per_pose": res, "weights": wcheck, "shots": shots},
          open(os.path.join(R, f"rom_{TAG}.json"), "w"), indent=1)
if SAVE:
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
    bpy.ops.object.select_all(action="DESELECT")
    for o in [rig] + [c for c in rig.children if c.type == "MESH"]:
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(D, "mannequin_grey.glb"), export_format="GLB", use_selection=True,
                              export_animations=True, export_animation_mode="ACTIONS", export_def_bones=False, export_yup=True)
    print("SAVED blend + glb")
print("ROM DONE", TAG)
