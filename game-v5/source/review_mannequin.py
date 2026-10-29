"""Review renders for the grey mannequin (council fix list, 2026-10-28). Read-only on the .blend (never saved).

Run: blender -b --factory-startup --python source/review_mannequin.py -- <mannequin folder>
Writes to <folder>/review/: rest_* (with a 1.80 m ruler and head-unit ticks), clip_* (real library frames, front and 3/4),
rom_* (range-of-motion poses) and hand_* close-ups, plus review_poses.json.
No joint angle is eyeballed: arm poses use exact two-bone geometry toward world targets (elbows aimed down/out),
twists rotate about the world vertical through the bone head, wrist twist is about the bone's own axis (Blender bones
always run along local Y), and the fist and grip come from real clip frames.
"""
import json
import math
import os
import sys

import bpy
from mathutils import Matrix, Quaternion, Vector

D = sys.argv[sys.argv.index("--") + 1]
R = os.path.join(D, "review")
bpy.ops.wm.open_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
scene = bpy.context.scene
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
PB = rig.pose.bones
print("BONES", [b.name for b in rig.data.bones if not b.name.endswith("leaf_l") and "leaf" not in b.name][:30])

# ---------- quality: softer shadows, more samples ----------
try:
    scene.eevee.taa_render_samples = 96
except AttributeError:
    pass
for o in scene.objects:
    if o.type == "LIGHT":
        o.data.shadow_soft_size = 1.5
        o.data.size = 3.0
scene.render.resolution_x, scene.render.resolution_y = 600, 700
cam = scene.camera
HEIGHT = 1.80
rep = json.load(open(os.path.join(R, "mannequin_report.json")))
head_h = rep.get("head_height_m") or HEIGHT / 8

# ---------- 1.80 m ruler with head-unit ticks (render-only objects) ----------
ruler_mat = bpy.data.materials.new("Ruler")
ruler_mat.use_nodes = True
rp = next(n for n in ruler_mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
rp.inputs["Base Color"].default_value = (0.95, 0.6, 0.18, 1)
rp.inputs["Emission Color"].default_value = (0.95, 0.6, 0.18, 1)
rp.inputs["Emission Strength"].default_value = 2.0
ruler = []
bpy.ops.mesh.primitive_cube_add(size=1, location=(-0.62, 0, HEIGHT / 2))
post = bpy.context.active_object
post.scale = (0.012, 0.012, HEIGHT)
ruler.append(post)
n_ticks = int(HEIGHT / head_h) + 1
for i in range(n_ticks + 1):
    z = min(i * head_h, HEIGHT)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(-0.585 + 0.0, 0, z))
    t = bpy.context.active_object
    t.scale = (0.07 if i % 1 == 0 else 0.04, 0.008, 0.006)
    ruler.append(t)
for o in ruler:
    o.data.materials.append(ruler_mat)


def show_ruler(on):
    for o in ruler:
        o.hide_render = not on


# ---------- helpers ----------
def clear_pose():
    rig.animation_data.action = None
    for pb in PB:
        pb.matrix_basis = Matrix.Identity(4)
    bpy.context.view_layer.update()


def use_clip(prefix, frac):
    a = next(a for a in bpy.data.actions if a.name.startswith(prefix))
    rig.animation_data.action = a
    if hasattr(rig.animation_data, "action_slot") and getattr(a, "slots", None):
        rig.animation_data.action_slot = a.slots[0]
    f0, f1 = a.frame_range
    f = int(round(f0 + (f1 - f0) * frac))
    scene.frame_set(f)
    return f


def world(v):
    return rig.matrix_world @ v


def aim(name, target_world):
    """Rotate pose bone so its axis (local Y) points at target_world. Pure geometry."""
    pb = PB[name]
    bpy.context.view_layer.update()
    m = pb.matrix.copy()                      # armature space
    head = m.translation
    y = (m.to_3x3() @ Vector((0, 1, 0))).normalized()
    tgt = (rig.matrix_world.inverted() @ target_world) - head
    q = y.rotation_difference(tgt.normalized())
    pb.matrix = Matrix.Translation(head) @ q.to_matrix().to_4x4() @ Matrix.Translation(-head) @ m
    bpy.context.view_layer.update()


def two_bone(side, hand_target, pole_dir):
    """Exact two-bone solve: elbow placed in the plane of shoulder, target and pole direction."""
    up, lo = PB[f"upperarm_{side}"], PB[f"lowerarm_{side}"]
    bpy.context.view_layer.update()
    S = world(up.head)
    a = (world(up.tail) - S).length
    b = (world(lo.tail) - world(lo.head)).length
    T = Vector(hand_target)
    d = T - S
    L = min(d.length, a + b - 1e-4)
    dn = d.normalized()
    x = (a * a - b * b + L * L) / (2 * L)
    r = math.sqrt(max(a * a - x * x, 0.0))
    p = Vector(pole_dir)
    p = (p - dn * p.dot(dn)).normalized()
    E = S + dn * x + p * r
    aim(f"upperarm_{side}", E)
    aim(f"lowerarm_{side}", S + dn * L)


def spin_world_z(name, deg):
    pb = PB[name]
    bpy.context.view_layer.update()
    m = pb.matrix.copy()
    head = m.translation
    rz = Matrix.Rotation(math.radians(deg), 4, "Z")
    pb.matrix = Matrix.Translation(head) @ rz @ Matrix.Translation(-head) @ m
    bpy.context.view_layer.update()


def twist_own_axis(name, deg):
    pb = PB[name]
    pb.rotation_mode = "QUATERNION"
    pb.rotation_quaternion = pb.rotation_quaternion @ Quaternion((0, 1, 0), math.radians(deg))
    bpy.context.view_layer.update()


def frame_on(objs_pts, view, zoom=1.18):
    lo = Vector((min(p.x for p in objs_pts), min(p.y for p in objs_pts), min(p.z for p in objs_pts)))
    hi = Vector((max(p.x for p in objs_pts), max(p.y for p in objs_pts), max(p.z for p in objs_pts)))
    ctr = (lo + hi) / 2
    cam.data.ortho_scale = max(hi - lo) * zoom
    d = {"front": Vector((0, -1, 0)), "side": Vector((1, 0, 0)),
         "threequarter": Vector((0.7, -0.7, 0.1)).normalized()}[view]
    cam.location = ctr + d * 6
    cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
    for o in scene.objects:
        if o.type == "LIGHT":
            pass


def body_points():
    bpy.context.view_layer.update()
    ev = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    return [body.matrix_world @ v.co for v in ev.data.vertices]


def shoot(fn, view, pts=None, zoom=1.18):
    frame_on(pts or body_points(), view, zoom)
    scene.render.filepath = os.path.join(R, fn)
    bpy.ops.render.render(write_still=True)
    return fn


log = {"rest": [], "clip": [], "rom": [], "hand": []}

# ---------- rest with ruler ----------
clear_pose()
show_ruler(True)
for v in ("front", "side", "threequarter"):
    pts = body_points() + [post.matrix_world @ Vector(c) for c in post.bound_box]
    log["rest"].append(shoot(f"rest_{v}.png", v, pts, 1.12))
show_ruler(False)

# ---------- real clip frames, front and 3/4 ----------
CLIPS = [("TreeChopping", 0.25, "library chop, wind-up (unarmed, one-handed)"),
         ("TreeChopping", 0.55, "library chop, swing (unarmed, one-handed)"),
         ("Crouch_Idle", 0.0, "crouch"), ("Sitting_Idle", 0.0, "sit"), ("Fixing_Kneeling", 0.5, "kneel"),
         ("Roll", 0.45, "roll"), ("Sword_Heavy_Combo", 0.3, "sword heavy A"), ("Sword_Heavy_Combo", 0.65, "sword heavy B"),
         ("Farm_Harvest", 0.5, "harvest"), ("Punch_Cross", 0.5, "punch"), ("Sword_Block", 0.5, "block"), ("Jump_Start", 0.9, "jump start")]
for clip, frac, label in CLIPS:
    clear_pose()
    f = use_clip(clip, frac)
    for v in ("front", "threequarter"):
        fn = shoot(f"clip_{clip}_{int(frac*100):02d}_{v}.png", v)
        log["clip"].append({"clip": clip, "frame": f, "label": label, "view": v, "file": fn})

# ---------- range of motion (geometry, not eyeballed) ----------
def chest_point():
    return world(PB["spine_03"].tail) if "spine_03" in PB else Vector((0, 0, 1.35))


def rom(name, label, build, views=("front", "threequarter")):
    clear_pose()
    build()
    for v in views:
        fn = shoot(f"rom_{name}_{v}.png", v)
        log["rom"].append({"pose": name, "label": label, "view": v, "file": fn})


def overhead():
    for side, sx in (("l", 1), ("r", -1)):
        S = world(PB[f"upperarm_{side}"].head)
        two_bone(side, S + Vector((0.08 * sx, -0.05, 0.62)), (0.3 * sx, 0.1, 0))


def two_hand_grip():
    # an axe handle held across the body: right hand above left, 0.12 m apart, in front of the belly
    c = Vector((0.0, -0.36, 1.05))
    two_bone("r", c + Vector((-0.03, 0, 0.06)), (-0.6, 0.2, -0.8))
    two_bone("l", c + Vector((0.03, 0, -0.06)), (0.6, 0.2, -0.8))


def grip_overhead():
    # wind-up of a two-handed overhead chop: hands together above and behind the right shoulder
    c = world(PB["upperarm_r"].head) + Vector((0.05, 0.12, 0.30))
    two_bone("r", c + Vector((0, 0, 0.05)), (-0.7, 0.3, -0.6))
    two_bone("l", c + Vector((0.04, 0.0, -0.06)), (0.2, 0.4, -0.9))


def torso_twist(deg):
    def f():
        for n in ("spine_01", "spine_02", "spine_03"):
            if n in PB:
                spin_world_z(n, deg / 3)
    return f


def head_turn(deg):
    def f():
        for n in ("neck_01", "Head"):
            if n in PB:
                spin_world_z(n, deg / 2)
    return f


def wrist_twist():
    for side in ("l", "r"):
        twist_own_axis(f"hand_{side}", 80)
        twist_own_axis(f"lowerarm_{side}", 30)


rom("overhead", "both arms overhead", overhead)
rom("twohand", "two hands on one handle (belly)", two_hand_grip)
rom("twohand_windup", "two hands together, over right shoulder", grip_overhead)
rom("twist_l", "torso twist 45 deg left", torso_twist(45))
rom("twist_r", "torso twist 45 deg right", torso_twist(-45))
rom("head_l", "head turn 70 deg left", head_turn(70), ("front",))
rom("head_r", "head turn 70 deg right", head_turn(-70), ("front",))
rom("wrist", "wrist twist 80 deg + forearm 30 deg", wrist_twist, ("front",))

# ---------- hand close-ups: open (rest), fist (Punch_Cross), grip (Sword_Idle) ----------
def hand_pts(side="r"):
    bpy.context.view_layer.update()
    names = [b.name for b in rig.data.bones if b.name.endswith(f"_{side}") and any(k in b.name for k in ("hand", "thumb", "index", "middle", "ring", "pinky"))]
    pts = []
    for n in names:
        pts += [world(PB[n].head), world(PB[n].tail)]
    return pts


for label, setup in (("open", lambda: clear_pose()), ("fist", lambda: (clear_pose(), use_clip("Punch_Cross", 0.5))),
                     ("grip", lambda: (clear_pose(), use_clip("Sword_Idle", 0.0)))):
    setup()
    for v in ("front", "threequarter"):
        fn = shoot(f"hand_{label}_{v}.png", v, hand_pts(), 2.2)
        log["hand"].append({"hand": label, "view": v, "file": fn})

json.dump(log, open(os.path.join(R, "review_poses.json"), "w"), indent=1)
print("REVIEW DONE", {k: len(v) for k, v in log.items()})
