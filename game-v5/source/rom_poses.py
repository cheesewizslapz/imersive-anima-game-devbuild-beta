"""Range-of-motion poses for the grey mannequin, shared by rom_weights.py (area measure) and bake_rom_action.py
(the ROM_Test clip for Godot). Poses are placed by geometry (two-bone solves toward world targets, rotations about
world axes), never by eye. Call init(rig) first."""
import math

import bpy
from mathutils import Matrix, Vector

rig = None
PB = None


def init(r):
    global rig, PB
    rig = r
    PB = r.pose.bones


# ---------- pose helpers (geometry only) ----------
def upd():
    bpy.context.view_layer.update()


def clear():
    if rig.animation_data:
        rig.animation_data.action = None
    for pb in PB:
        pb.matrix_basis = Matrix.Identity(4)
    upd()


def wp(v):
    return rig.matrix_world @ v


def aim(name, target):
    pb = PB[name]
    upd()
    m = pb.matrix.copy()
    head = m.translation
    y = (m.to_3x3() @ Vector((0, 1, 0))).normalized()
    t = (rig.matrix_world.inverted() @ Vector(target)) - head
    q = y.rotation_difference(t.normalized())
    pb.matrix = Matrix.Translation(head) @ q.to_matrix().to_4x4() @ Matrix.Translation(-head) @ m
    upd()


def two_bone(up, lo, target, pole):
    upd()
    S = wp(PB[up].head)
    a = (wp(PB[up].tail) - S).length
    b = (wp(PB[lo].tail) - wp(PB[lo].head)).length
    T = Vector(target)
    d = T - S
    L = min(d.length, a + b - 1e-4)
    dn = d.normalized()
    x = (a * a - b * b + L * L) / (2 * L)
    r = math.sqrt(max(a * a - x * x, 0.0))
    p = Vector(pole)
    p = (p - dn * p.dot(dn)).normalized()
    E = S + dn * x + p * r
    aim(up, E)
    aim(lo, S + dn * L)


def rot_world(name, axis, deg):
    pb = PB[name]
    upd()
    m = pb.matrix.copy()
    h = m.translation
    pb.matrix = Matrix.Translation(h) @ Matrix.Rotation(math.radians(deg), 4, axis) @ Matrix.Translation(-h) @ m
    upd()


def move(name, delta):
    pb = PB[name]
    upd()
    pb.matrix = Matrix.Translation(rig.matrix_world.inverted().to_3x3() @ Vector(delta)) @ pb.matrix
    upd()


def J(name):
    return wp(PB[name].head)


SX = {"l": 1, "r": -1}
POSES = {}
for s in ("l", "r"):
    sx = SX[s]
    POSES[f"arm_overhead_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J(f"upperarm_{s}") + Vector((0.08 * sx, -0.03, 0.62)), (0.3 * sx, 0.1, 0))
    POSES[f"arm_forward_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J(f"upperarm_{s}") + Vector((0.0, -0.62, 0.0)), (0.3 * sx, 0, -0.5))
    POSES[f"arm_across_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J(f"upperarm_{'r' if s == 'l' else 'l'}") + Vector((0.0, -0.18, -0.05)), (0.2 * sx, 0, -0.8))
    POSES[f"arm_behind_head_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J("Head") + Vector((-0.05 * sx, 0.14, 0.10)), (0.6 * sx, 0.2, 0.4))
    POSES[f"arm_down_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J(f"upperarm_{s}") + Vector((0.08 * sx, 0.0, -0.60)), (0.2 * sx, 0.5, 0))
    POSES[f"elbow_flex_{s}"] = lambda s=s, sx=sx: two_bone(f"upperarm_{s}", f"lowerarm_{s}", J(f"upperarm_{s}") + Vector((0.03 * sx, -0.10, -0.02)), (0.1 * sx, 0.2, -1))
    POSES[f"shrug_{s}"] = lambda s=s: aim(f"clavicle_{s}", wp(PB[f"clavicle_{s}"].tail) + Vector((0, 0, 0.07)))
    POSES[f"thigh_lift_{s}"] = lambda s=s: two_bone(f"thigh_{s}", f"calf_{s}", J(f"thigh_{s}") + Vector((0.0, -0.30, -0.05)), (0, -1, 0.3))
    POSES[f"leg_back_{s}"] = lambda s=s: two_bone(f"thigh_{s}", f"calf_{s}", J(f"thigh_{s}") + Vector((0.0, 0.40, -0.70)), (0, -0.3, 0))
    POSES[f"leg_out_{s}"] = lambda s=s, sx=sx: two_bone(f"thigh_{s}", f"calf_{s}", J(f"thigh_{s}") + Vector((0.55 * sx, 0.0, -0.62)), (0, -1, 0))


def hunch():
    for n in ("spine_01", "spine_02", "spine_03"):
        rot_world(n, "X", 14)
    rot_world("neck_01", "X", 18)


def back_bend():
    for n in ("spine_01", "spine_02", "spine_03"):
        rot_world(n, "X", -10)


def side_bend():
    for n in ("spine_01", "spine_02", "spine_03"):
        rot_world(n, "Y", 10)


def twist():
    for n in ("spine_01", "spine_02", "spine_03"):
        rot_world(n, "Z", 15)


def deep_squat():
    feet = {s: J(f"foot_{s}") for s in ("l", "r")}
    move("pelvis", (0, 0.10, -0.42))
    for s in ("l", "r"):
        two_bone(f"thigh_{s}", f"calf_{s}", feet[s], (0, -1, 0.2))
    for n in ("spine_01", "spine_02"):
        rot_world(n, "X", 15)


POSES.update({"hunch": hunch, "back_bend": back_bend, "side_bend": side_bend, "twist": twist,
              "head_nod": lambda: rot_world("Head", "X", 30), "head_turn": lambda: (rot_world("neck_01", "Z", 35), rot_world("Head", "Z", 35)),
              "deep_squat": deep_squat})


