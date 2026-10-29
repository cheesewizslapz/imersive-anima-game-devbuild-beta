"""Mannequin round 2, step 3: bulk and style as a shape key (girth only, no joint moves; research
docs/research/2026-10-28-mannequin-bends-mass-style.md sections 7-8; targets HOUSE-STYLE.md section 3, Tyler 2026-10-28:
"try my numbers first" = thigh about 0.75 H per leg capped by the hips, hands wider and thicker, not longer).

Method (no hand sculpting): every vertex is pushed away from the axis of the bone it is weighted to, in proportion to
its distance from that axis (so the existing shape is kept, only fuller), times the vertex weight, a smooth profile
along the bone and a direction bias (outer/front quad, back glute and calf, less on the inner thigh). Weights, bones
and clips are untouched; the result is shape key "Bulk_v1" at value 1 (NOT applied to Basis until Tyler approves).

Run: blender -b --factory-startup --python source/bulk_mannequin.py -- <mannequin folder> <out.blend> [thigh=0.16] [render]
Prints BULK DONE. With 'render', writes review/bulk_<view>_{base,bulk}.png (same camera, same light) for a side-by-side.
"""
import math
import os
import sys

import bpy
from mathutils import Matrix, Vector

args = sys.argv[sys.argv.index("--") + 1:]
D, OUT = os.path.abspath(args[0]), os.path.abspath(args[1])
P = {k: float(v) for k, v in (a.split("=") for a in args[2:] if "=" in a)}
RENDER = "render" in args[2:]
A = {"thigh": P.get("thigh", 0.16), "calf": P.get("calf", 0.06), "fore": P.get("fore", 0.06),
     "hand": P.get("hand", 0.12), "finger": P.get("finger", 0.14), "neck": P.get("neck", 0.10)}
R = os.path.join(D, "review")
bpy.ops.wm.open_mainfile(filepath=os.path.join(R, "mannequin_grey.blend"))
scene = bpy.context.scene
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
if rig.animation_data:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.matrix_basis = Matrix.Identity(4)
bpy.context.view_layer.update()
me = body.data
assert not me.shape_keys or "Bulk_v1" not in me.shape_keys.key_blocks, "Bulk_v1 already exists"
GI = {g.name: g.index for g in body.vertex_groups}
MW, MWI = body.matrix_world, body.matrix_world.inverted()


def seg(name):
    b = rig.data.bones[name]
    return rig.matrix_world @ b.head_local, rig.matrix_world @ b.tail_local


def smooth(e0, e1, x):
    t = max(0.0, min(1.0, (x - e0) / (e1 - e0)))
    return t * t * (3 - 2 * t)


def bump(t, rise0, peak0, peak1, fall1):
    """0 before rise0, 1 between peak0 and peak1, 0 after fall1 (smooth)."""
    return smooth(rise0, peak0, t) * (1.0 - smooth(peak1, fall1, t))


FRONT, BACK, UP = Vector((0, -1, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
FINGERS = [b.name for b in rig.data.bones if any(b.name.startswith(f) for f in ("index_", "middle_", "ring_", "pinky_", "thumb_"))]


def region_specs(side):
    sx = 1.0 if side == "l" else -1.0
    outer, inner = Vector((sx, 0, 0)), Vector((-sx, 0, 0))
    specs = []

    # v2 (2026-10-28 review of v1: mass sat at the hip top and flared the hips into a pear shape). Anatomy (research
    # section 7): widest at the outer quad sweep in the upper-middle thigh, a medial "teardrop" just above the inner knee,
    # narrow hips for the V-taper, a slim knee.
    # v3 (v2 bulged like a balloon at mid-thigh). Life Drawing Academy (opened 2026-10-28): "The outer outline of the
    # upper leg points towards the knee" and "The inside outline of the upper leg should not look as straight as the
    # outer outline." So: the outer push is largest just below the hip and fades in a straight taper to the knee; the
    # curve lives on the inside (quad mass, teardrop above the inner knee).
    def thigh_bias(rh, t):
        tear = bump(t, 0.55, 0.72, 0.84, 0.95)
        b = 1.0 + 0.45 * max(0.0, rh.dot(outer)) + 0.35 * max(0.0, rh.dot(FRONT))
        b += (0.8 * tear - 0.5 * (1.0 - tear)) * max(0.0, rh.dot(inner))
        b += 0.5 * max(0.0, rh.dot(BACK)) * (1.0 - smooth(0.12, 0.35, t))       # some glute mass at the top back
        return max(b, 0.15)
    specs.append((f"thigh_{side}", A["thigh"],
                  lambda t: (0.45 + 0.55 * smooth(0.0, 0.12, t)) * (1.0 - 0.85 * smooth(0.12, 0.97, t)), thigh_bias))
    specs.append((f"calf_{side}", A["calf"], lambda t: bump(t, 0.02, 0.2, 0.35, 0.7),
                  lambda rh, t: max(0.2, 1.0 + 0.8 * max(0.0, rh.dot(BACK)) + 0.3 * max(0.0, rh.dot(outer)) - 0.4 * max(0.0, rh.dot(FRONT)))))
    specs.append((f"lowerarm_{side}", A["fore"], lambda t: bump(t, 0.0, 0.12, 0.35, 0.85), lambda rh, t: 1.0))
    specs.append((f"hand_{side}", A["hand"], lambda t: 1.0, lambda rh, t: 1.0))
    for f in FINGERS:
        if f.endswith("_" + side):
            specs.append((f, A["finger"], lambda t: 1.0, lambda rh, t: 1.0))
    return specs


SPECS = region_specs("l") + region_specs("r") + [("neck_01", A["neck"], lambda t: 1.0, lambda rh, t: 1.0)]
co = [MW @ v.co for v in me.vertices]
offset = [Vector((0, 0, 0)) for _ in co]
touched = 0
for bone, amp, profile, bias in SPECS:
    if bone not in GI or bone not in rig.data.bones:
        print("SKIP", bone)
        continue
    gi = GI[bone]
    h, tl = seg(bone)
    axis = tl - h
    L2 = axis.length_squared
    for v in me.vertices:
        w = next((g.weight for g in v.groups if g.group == gi), 0.0)
        if w <= 0.0:
            continue
        p = co[v.index]
        t = max(0.0, min(1.0, (p - h).dot(axis) / L2))
        r = p - (h + axis * t)
        if r.length < 1e-6:
            continue
        rh = r.normalized()
        offset[v.index] += r * (amp * w * profile(t) * bias(rh, t))
        touched += 1
if not me.shape_keys:
    body.shape_key_add(name="Basis", from_mix=False)
sk = body.shape_key_add(name="Bulk_v1", from_mix=False)
for i, v in enumerate(me.vertices):
    sk.data[i].co = MWI @ (co[i] + offset[i])
sk.value = 1.0
moved = [o.length for o in offset]
# hip-flare check: full-body front width (x extent) of 1 cm slices, before vs after
hz = seg("thigh_l")[0].z
kz = seg("calf_l")[0].z
for label, z in (("hip_joint", hz), ("upper_thigh", hz - 0.25 * (hz - kz)), ("mid_thigh", hz - 0.5 * (hz - kz)), ("above_knee", hz - 0.8 * (hz - kz))):
    sl = [i for i, p in enumerate(co) if abs(p.z - z) < 0.01 and abs(p.x) < 0.45]
    if len(sl) < 10:
        print(f"BULK WIDTH {label}: slice empty")
        continue
    w0 = max(co[i].x for i in sl) - min(co[i].x for i in sl)
    w1 = max((co[i] + offset[i]).x for i in sl) - min((co[i] + offset[i]).x for i in sl)
    print(f"BULK WIDTH {label}: {w0:.3f} -> {w1:.3f} m")
print(f"BULK DONE amps={A} touched={touched} max_move_m={max(moved):.4f} out={OUT}")
bpy.ops.wm.save_as_mainfile(filepath=OUT)

if RENDER:
    cam = scene.camera
    scene.render.resolution_x, scene.render.resolution_y = 600, 700
    pts = [MW @ v.co for v in me.vertices]
    lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    ctr = (lo + hi) / 2
    for view, d in (("front", Vector((0, -1, 0))), ("side", Vector((1, 0, 0))), ("back", Vector((0, 1, 0))),
                    ("threequarter", Vector((0.7, -0.7, 0.1)).normalized())):
        cam.data.ortho_scale = max(hi - lo) * 1.12
        cam.location = ctr + d * 6
        cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
        for tag, val in (("base", 0.0), ("bulk", 1.0)):
            sk.value = val
            scene.render.filepath = os.path.join(R, f"bulk_{view}_{tag}.png")
            bpy.ops.render.render(write_still=True)
    sk.value = 1.0
    print("BULK RENDERS DONE")
