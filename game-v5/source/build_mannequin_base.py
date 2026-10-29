"""Grey test mannequin from the researched base body (Tyler 2026-10-28; docs/research/2026-10-28-base-body-mannequin-sources.md).

Run headless:  blender -b --factory-startup --python source/build_mannequin_base.py -- <out_dir>
- Base: Quaternius Universal Base Characters Superhero_Male (CC0, %LOCALAPPDATA%-independent path under
  C:/LocalStudio/Assets/THIRDPARTY), with its own 65-bone humanoid rig and weights. Scaled to 1.80 m.
- Grey material only (no textures). Eyes kept, darker grey.
- Motions: every clip from Universal Animation Library 1 and 2 (CC0, same bone names), loaded as actions.
- Bend test: renders real clip frames (chop, crouch, sit, roll, kneel, sword combo...) instead of invented joint
  rotations, so deformation is judged on poses the rig was made for.
- Writes mannequin_grey.glb (all clips) to <out_dir>; mannequin_grey.blend, bendtest_*.png and mannequin_report.json
  to <out_dir>/review (Godot-ignored).
Untested in Godot until the import job passes.

FULL BUILD ORDER (2026-10-28, every step measured; see review/rom_*.json):
1) this script (body, 8 heads by head shrink k=0.971, clips, GLB)
2) rom_weights.py -- <out> elbowfix "fix:elbow_l,elbow_r" save   (elbow stretch 1.48 -> 1.05)
3) rom_weights.py -- <out> final save                             (measure + export GLB)
4) review_mannequin.py -- <out>; python -I mannequin_sheet.py <out>; python -I tests/run_suite.py --tier core
Tried and NOT kept (measured): shoulder/hip/knee smoothing (rom_pass1/2.json); shoulder helper bones v1 and v2 and the
armpit gradient (no gain in Blender area or Godot renders: review/godot_helper_compare.jpg). Scripts in source/_unused/.
"""
import json
import os
import sys

import bpy
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.getcwd()
os.makedirs(OUT, exist_ok=True)
# Godot imports everything under assets/: only the GLB stays there. The .blend (Godot cannot import .blend headless)
# and the review renders go to review/, which has a .gdignore.
REVIEW = os.path.join(OUT, "review")
os.makedirs(REVIEW, exist_ok=True)
open(os.path.join(REVIEW, ".gdignore"), "a").close()
Q = "C:/LocalStudio/Assets/THIRDPARTY/quaternius"
BODY = f"{Q}/universalbasecharacters/Base Characters/Godot - UE/Superhero_Male_FullBody.gltf"
LIBS = [f"{Q}/universalanimationlibrary/Unreal-Godot/UAL1_Standard.glb",
        f"{Q}/universalanimationlibrary2/Unreal-Godot/UAL2_Standard.glb"]
HEIGHT = 1.80
HEADS = 8.0          # Tyler 2026-10-29: 8 heads, reached by shrinking the head (body already in 8-head proportion)

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene


def import_new(path):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    return [o for o in bpy.data.objects if o not in before]


# ---------- body ----------
objs = import_new(BODY)
rig = next(o for o in objs if o.type == "ARMATURE")
for o in objs:
    if o.type == "MESH" and o.parent is None:          # bone-shape helper sphere
        bpy.data.objects.remove(o, do_unlink=True)
meshes = [o for o in rig.children if o.type == "MESH"]
body = next(o for o in meshes if o.name.startswith("SuperHero_Male"))
rig.name, body.name = "Mannequin_Rig", "Mannequin"

# grey materials (no textures)
def grey(name, v, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (v, v, v + 0.01, 1)
    p.inputs["Roughness"].default_value = rough
    return m
g_body, g_eye = grey("Mannequin_Grey", 0.42, 0.55), grey("Mannequin_EyeGrey", 0.18, 0.35)
for o in meshes:
    o.data.materials.clear()
    o.data.materials.append(g_eye if o.name.startswith(("Eyes", "Eyebrows")) else g_body)

# ---------- pre-checks (research 2026-10-29, step 3) ----------
for o in meshes:
    assert o.data.shape_keys is None, f"{o.name} has shape keys: the pose-bake would break them"
def weight_stats(o):
    tot, mx = 0.0, 0
    for v in o.data.vertices:
        gs = [g for g in v.groups if g.weight > 0]
        tot += sum(g.weight for g in gs)
        mx = max(mx, len(gs))
    return len(o.vertex_groups), round(tot, 3), mx
W_BEFORE = {o.name: weight_stats(o) for o in meshes}
print("WEIGHTS before", W_BEFORE)


def select_all_rig():
    bpy.ops.object.select_all(action="DESELECT")
    for o in [rig] + meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = rig


def scale_to_height():
    """Uniform scale so the body is exactly HEIGHT tall, then put the lowest foot vertex on z = 0."""
    bpy.context.view_layer.update()
    zs = [(body.matrix_world @ v.co).z for v in body.data.vertices]
    s = HEIGHT / (max(zs) - min(zs))
    rig.scale = (s, s, s)
    select_all_rig()
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    bpy.context.view_layer.update()
    lift = -min((body.matrix_world @ v.co).z for v in body.data.vertices)
    rig.location.z += lift
    select_all_rig()
    bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
    bpy.context.view_layer.update()
    return s, lift


def chin_z():
    """Chin from the front midline profile: the last 1 cm band before the profile steps back > 2.5 cm (jaw underside).
    Same rule as source/measure_landmarks.py (measured, not assumed)."""
    V = [body.matrix_world @ v.co for v in body.data.vertices]
    hz = (rig.matrix_world @ rig.data.bones["Head"].head_local).z
    nz = (rig.matrix_world @ rig.data.bones["neck_01"].head_local).z
    def band(z):
        b = [p for p in V if abs(p.x) < 0.006 and abs(p.z - z) < 0.006 and p.y < 0.05]
        return (min(p.y for p in b), b) if b else (None, [])
    z, prev = hz + 0.06, band(hz + 0.06)
    while z > nz:
        cur = band(z - 0.01)
        if prev[0] is not None and cur[0] is not None and cur[0] - prev[0] > 0.025:
            return min(p.z for p in prev[1])
        prev, z = cur, z - 0.01
    raise SystemExit("chin step not found")


s, lift = scale_to_height()

# ---------- 8 heads: shrink the head about the neck joint (Tyler 2026-10-29) ----------
# k solves (zp - floor + (top - zp) k) / (h k) = HEADS for a head scaled by k about its pivot zp, before the rescale.
V0 = [(body.matrix_world @ v.co).z for v in body.data.vertices]
top0, floor0 = max(V0), min(V0)
zp = (rig.matrix_world @ rig.data.bones["Head"].head_local).z
h0 = top0 - chin_z()
k = (zp - floor0) / (HEADS * h0 - (top0 - zp))
print(f"HEAD before: {(top0 - floor0) / h0:.3f} heads, head {h0:.4f} m, pivot z {zp:.3f}, k = {k:.4f}")
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode="POSE")
rig.pose.bones["Head"].scale = (k, k, k)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.view_layer.update()
# pose-bake: apply each mesh's Armature modifier (first in the stack), keep a fresh copy, then Pose as Rest Pose
for o in meshes:
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active = o
    o.select_set(True)
    arm_mods = [m for m in o.modifiers if m.type == "ARMATURE"]
    assert len(arm_mods) == 1 and o.modifiers[0] == arm_mods[0], f"{o.name}: Armature must be the only/first modifier"
    name = arm_mods[0].name
    bpy.ops.object.modifier_copy(modifier=name)
    bpy.ops.object.modifier_apply(modifier=name)
    o.modifiers[0].name = name
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode="POSE")
bpy.ops.pose.armature_apply(selected=False)
bpy.ops.object.mode_set(mode="OBJECT")
s2, lift2 = scale_to_height()
W_AFTER = {o.name: weight_stats(o) for o in meshes}
print("WEIGHTS after", W_AFTER)
assert all(W_BEFORE[n][0] == W_AFTER[n][0] and abs(W_BEFORE[n][1] - W_AFTER[n][1]) < 0.01 and W_AFTER[n][2] <= 4 for n in W_BEFORE), "weights changed"

zs = [(body.matrix_world @ v.co).z for v in body.data.vertices]
height = max(zs) - min(zs)
head_h = max(zs) - chin_z()
heads = height / head_h
print(f"HEAD after: {heads:.3f} heads, head {head_h:.4f} m, height {height:.4f} m, floor {min(zs):+.4f}")

# ---------- clips ----------
acts = []
for lib in LIBS:
    before = set(bpy.data.actions)
    new = import_new(lib)
    for a in bpy.data.actions:
        if a not in before:
            a.use_fake_user = True
            acts.append(a)
    for o in new:
        bpy.data.objects.remove(o, do_unlink=True)
names = sorted({a.name.split(".")[0] for a in acts})
by_name = {a.name: a for a in acts}

if rig.animation_data is None:
    rig.animation_data_create()


def use_action(a):
    rig.animation_data.action = a
    if hasattr(rig.animation_data, "action_slot") and getattr(a, "slots", None):
        rig.animation_data.action_slot = a.slots[0]


# ---------- render setup ----------
w = bpy.data.worlds.new("W")
w.use_nodes = True
next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs["Color"].default_value = (0.05, 0.055, 0.06, 1)
scene.world = w
lights = []
for name, d, e in (("Key", Vector((2.5, -3, 3.5)), 900), ("Rim", Vector((-2.5, 3, 2.5)), 500), ("Fill", Vector((-3, -2, 1.2)), 220)):
    ld = bpy.data.lights.new(name, "AREA")
    ld.size, ld.energy = 2.5, e
    lo = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(lo)
    lights.append((lo, d))
cd = bpy.data.cameras.new("Cam")
cd.type = "ORTHO"
cam = bpy.data.objects.new("Cam", cd)
scene.collection.objects.link(cam)
scene.camera = cam
eng = [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items]
scene.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in eng else eng[0]
scene.render.resolution_x, scene.render.resolution_y = 600, 700


def shoot(path, view):
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = body.evaluated_get(dg)
    pts = [body.matrix_world @ v.co for v in ev.data.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (lo + hi) / 2
    cd.ortho_scale = max(hi - lo) * 1.15
    d = {"front": Vector((0, -1, 0)), "side": Vector((1, 0, 0)), "threequarter": Vector((0.7, -0.7, 0.1)).normalized()}[view]
    cam.location = ctr + d * 6
    cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
    for lo_, dd in lights:
        lo_.location = ctr + dd
        lo_.rotation_euler = (ctr - lo_.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


# rest pose (no action)
rig.animation_data.action = None
for v in ("front", "side", "threequarter"):
    shoot(os.path.join(REVIEW, f"rest_{v}.png"), v)

# bend test: (clip, fraction of the clip, label) - real poses from the libraries
POSES = [("TreeChopping_Loop", 0.25, "chop wind-up"), ("TreeChopping_Loop", 0.55, "chop contact"),
         ("Crouch_Idle_Loop", 0.0, "crouch"), ("Sitting_Idle_Loop", 0.0, "sit"),
         ("Fixing_Kneeling", 0.5, "kneel"), ("Roll", 0.45, "roll"),
         ("Sword_Heavy_Combo", 0.3, "sword heavy A"), ("Sword_Heavy_Combo", 0.65, "sword heavy B"),
         ("Farm_Harvest", 0.5, "harvest"), ("Punch_Cross", 0.5, "punch"),
         ("Sword_Block", 0.5, "block"), ("Jump_Start", 0.9, "jump start")]
shots = []
for clip, frac, label in POSES:
    a = by_name.get(clip)
    if a is None:
        print("MISSING clip", clip)
        continue
    use_action(a)
    f0, f1 = a.frame_range
    f = round(f0 + (f1 - f0) * frac)
    scene.frame_set(int(f))
    for v in ("front", "threequarter"):
        fn = f"bendtest_{clip}_{int(frac*100):02d}_{v}.png"
        shoot(os.path.join(REVIEW, fn), v)
        shots.append({"clip": clip, "frame": int(f), "label": label, "view": v, "file": fn})
rig.animation_data.action = None
scene.frame_set(1)

# ---------- outputs ----------
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(REVIEW, "mannequin_grey.blend"))
bpy.ops.object.select_all(action="DESELECT")
for o in [rig] + meshes:
    o.select_set(True)
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "mannequin_grey.glb"), export_format="GLB",
                          use_selection=True, export_animations=True, export_animation_mode="ACTIONS",
                          export_def_bones=False, export_yup=True)
report = {"source": BODY, "licence": "CC0 1.0 (Quaternius, logged in Assets/ASSET_LICENSES.csv)",
          "height_m": round(height, 3), "scale_applied": round(s, 4), "head_scale_k": round(k, 4), "floor_lift_m": round(lift, 4), "weights_before": W_BEFORE, "weights_after": W_AFTER, "head_height_m": round(head_h, 3) if head_h else None,
          "heads_tall": round(heads, 2) if heads else None, "bones": len(rig.data.bones),
          "tris": sum(sum(len(p.vertices) - 2 for p in o.data.polygons) for o in meshes),
          "max_weights_per_vertex": max(len([g for g in v.groups if g.weight > 0]) for v in body.data.vertices),
          "clips": len(acts), "clip_names": names, "bend_test": shots, "blender": bpy.app.version_string}
json.dump(report, open(os.path.join(REVIEW, "mannequin_report.json"), "w"), indent=1)
print("REPORT", json.dumps({k: v for k, v in report.items() if k not in ("clip_names", "bend_test")}))
