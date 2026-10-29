"""Limb widths in head units for the grey mannequin (research 2026-10-28 round 2, plan step 1). Read-only.
Run: blender -b --factory-startup --python source/measure_limbs.py -- <file.blend> <out.json> [<silhouette.png>]
Rest pose (T-pose). H = head height (top of head to chin, profile rule from measure_landmarks.py).
Legs: front-view width (x extent) of left-leg vertices in a 1 cm z-slice at: thigh widest (scan crotch..knee),
knee joint, calf widest (scan knee..ankle), ankle joint. Arms (horizontal in T-pose): vertical extent (z) in a 1 cm
x-slice at: upper-arm belly (widest, scan shoulder..elbow), forearm widest, wrist. Hand length: wrist joint to the
farthest finger vertex; knuckle width: z extent at the knuckles. Foot length: heel to toe (y extent).
Also renders a black front silhouette when a png path is given. Ranges compared in the report are the research's
INFERRED starting ranges (thigh 0.80-0.85 H, calf 0.55-0.60 H, hand 0.85-0.90 H, foot 1.10-1.20 H).
"""
import json
import sys

import bpy
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
bpy.ops.wm.open_mainfile(filepath=args[0])
out = args[1]
sil = args[2] if len(args) > 2 else None
rig = bpy.data.objects["Mannequin_Rig"]
body = bpy.data.objects["Mannequin"]
if rig.animation_data:
    rig.animation_data.action = None
for pb in rig.pose.bones:
    pb.matrix_basis.identity()
bpy.context.view_layer.update()
V = [body.matrix_world @ v.co for v in body.evaluated_get(bpy.context.evaluated_depsgraph_get()).data.vertices]


def J(n, tail=False):
    b = rig.data.bones[n]
    return rig.matrix_world @ (b.tail_local if tail else b.head_local)


# head height (same rule as measure_landmarks.py)
top = max(p.z for p in V)
hj, nj = J("Head"), J("neck_01")
def band(z):
    b = [p for p in V if abs(p.x) < 0.006 and abs(p.z - z) < 0.006 and p.y < 0.05]
    return (min(p.y for p in b), b) if b else (None, [])
z, prev, chin = hj.z + 0.06, band(hj.z + 0.06), None
while z > nj.z:
    cur = band(z - 0.01)
    if prev[0] is not None and cur[0] is not None and cur[0] - prev[0] > 0.025:
        chin = min(p.z for p in prev[1])
        break
    prev, z = cur, z - 0.01
H = top - chin

# left leg: vertices with x > 0.02 (exclude the midline), below the crotch
crotch = min(p.z for p in V if abs(p.x) < 0.0025 and J("calf_l").z < p.z < J("thigh_l").z + 0.05)
legs = [p for p in V if p.x > 0.02 and p.z < crotch + 0.02]
def zwidth(z, pts, tol=0.005):
    s = [p.x for p in pts if abs(p.z - z) < tol]
    return (max(s) - min(s)) if len(s) > 2 else 0.0
def scan_max(z0, z1, pts, step=0.01):
    best = (0.0, z0)
    z = z0
    while z > z1:
        w = zwidth(z, pts)
        if w > best[0]:
            best = (w, z)
        z -= step
    return best
knee, ankle = J("calf_l"), J("foot_l")
thigh = scan_max(crotch - 0.03, knee.z + 0.08, legs)
calf = scan_max(knee.z - 0.05, ankle.z + 0.08, legs)
knee_w = max(zwidth(knee.z + dz, legs, 0.008) for dz in (-0.02, -0.01, 0.0, 0.01, 0.02))
# ankle girth line: one slice 6 cm above the foot joint, 1 cm thick (a min over thin slices picked near-empty ones)
ankle_w = zwidth(ankle.z + 0.06, legs, 0.01)

# left arm (T-pose: along +x)
sh, el, wr = J("upperarm_l"), J("lowerarm_l"), J("hand_l")
arm = [p for p in V if p.x > sh.x + 0.03]
def xheight(x, pts):
    s = [p.z for p in pts if abs(p.x - x) < 0.005]
    return (max(s) - min(s)) if len(s) > 2 else 0.0
def scan_x(x0, x1, pts, step=0.01):
    best = (0.0, x0)
    x = x0
    while x < x1:
        h = xheight(x, pts)
        if h > best[0]:
            best = (h, x)
        x += step
    return best
upper = scan_x(sh.x + 0.06, el.x - 0.03, arm)
fore = scan_x(el.x + 0.03, wr.x - 0.03, arm)
wrist_w = xheight(wr.x, arm)
hand_pts = [p for p in V if p.x > wr.x]
hand_len = max(p.x for p in hand_pts) - wr.x
ix, px_ = J("index_01_l"), J("pinky_01_l")
row = [p for p in V if abs(p.x - (ix.x + px_.x) / 2) < 0.006 and min(ix.y, px_.y) - 0.02 < p.y < max(ix.y, px_.y) + 0.02 and abs(p.z - ix.z) < 0.03]
knuckle_w = (max(p.y for p in row) - min(p.y for p in row)) if row else 0.0
foot_pts = [p for p in V if p.x > 0.02 and p.z < 0.12]
foot_len = max(p.y for p in foot_pts) - min(p.y for p in foot_pts)

def hu(m):
    return round(m / H, 3)
rep = {"H_m": round(H, 4),
       "thigh_widest": {"m": round(thigh[0], 4), "H": hu(thigh[0]), "z": round(thigh[1], 3), "range": "0.80-0.85 (INFERRED)"},
       "knee": {"m": round(knee_w, 4), "H": hu(knee_w)},
       "calf_widest": {"m": round(calf[0], 4), "H": hu(calf[0]), "z": round(calf[1], 3), "range": "0.55-0.60 (INFERRED)"},
       "ankle": {"m": round(ankle_w, 4), "H": hu(ankle_w)},
       "upper_arm_belly": {"m": round(upper[0], 4), "H": hu(upper[0])},
       "forearm_widest": {"m": round(fore[0], 4), "H": hu(fore[0])},
       "wrist": {"m": round(wrist_w, 4), "H": hu(wrist_w)},
       "hand_length": {"m": round(hand_len, 4), "H": hu(hand_len), "range": "0.85-0.90 (INFERRED)"},
       "knuckle_width": {"m": round(knuckle_w, 4), "H": hu(knuckle_w)},
       "foot_length": {"m": round(foot_len, 4), "H": hu(foot_len), "range": "1.10-1.20 (INFERRED)"}}
json.dump(rep, open(out, "w"), indent=1)
print("LIMBS", json.dumps(rep))

if sil:
    scene = bpy.context.scene
    blk = bpy.data.materials.new("Sil")
    blk.use_nodes = True
    p = next(n for n in blk.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    p.inputs["Base Color"].default_value = (0, 0, 0, 1)
    p.inputs["Roughness"].default_value = 1.0
    for o in rig.children:
        if o.type == "MESH":
            o.data.materials.clear()
            o.data.materials.append(blk)
    w = bpy.data.worlds.new("White")
    w.use_nodes = True
    next(n for n in w.node_tree.nodes if n.type == "BACKGROUND").inputs["Color"].default_value = (1, 1, 1, 1)
    scene.world = w
    for o in scene.objects:
        if o.type == "LIGHT":
            o.hide_render = True
    cd = bpy.data.cameras.new("SilCam")
    cd.type = "ORTHO"
    cd.ortho_scale = 2.0
    cam = bpy.data.objects.new("SilCam", cd)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.location = Vector((0, -6, 0.9))
    cam.rotation_euler = (Vector((0, 0, 0.9)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    scene.render.resolution_x, scene.render.resolution_y = 600, 640
    scene.render.filepath = sil
    bpy.ops.render.render(write_still=True)
    print("SILHOUETTE", sil)
