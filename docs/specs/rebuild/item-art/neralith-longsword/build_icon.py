"""Neralith Longsword: icon baseline (Tyler 2026-10-28, DECISION-LOG).

Run headless:  blender -b --factory-startup --python build_icon.py -- <out_dir>
Builds the sword to the longsword data card (docs/research/2026-10-19-weapon-skill-tool-handling-data.md, card 1):
origin at the fist centre, +Y to the tip, +Z toward the long edge; total 0.95 m, blade ~0.73 m, grip 0.11 m,
guard width ~0.20 m. Icon quality only; the game-ready asset (PLAYBOOK section 17) is a later step.
Renders a 1024 px transparent icon: diagonal, tip up-right, warm key top-left, cool rim behind.
"""
import math
import os
import random
import sys

import bmesh
import bpy
from mathutils import Vector

OUT = sys.argv[sys.argv.index("--") + 1] if "--" in sys.argv else os.getcwd()
random.seed(7)

# ---------- clean scene ----------
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.unit_settings.system = "METRIC"


def principled(mat):
    return next(n for n in mat.node_tree.nodes if n.type == "BSDF_PRINCIPLED")


def new_mat(name, color, metallic, rough):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = principled(m)
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Metallic"].default_value = metallic
    b.inputs["Roughness"].default_value = rough
    return m


def srgb(h):
    h = h.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return tuple(((x + 0.055) / 1.055) ** 2.4 if x > 0.04045 else x / 12.92 for x in c)


# ---------- materials ----------
# Neralith: cool blue-grey metal with darker stone veins (readable at 64 px).
# Veins = Voronoi distance-to-edge on the blade face (object Y/Z), warped by noise; vein lines are dull dark stone
# (low metallic, high roughness), so they read against the reflections.
m_ner = new_mat("Neralith", srgb("#3f516c"), 1.0, 0.32)
nt = m_ner.node_tree
b = principled(m_ner)
tc = nt.nodes.new("ShaderNodeTexCoord")
nz = nt.nodes.new("ShaderNodeTexNoise")
nz.inputs["Scale"].default_value = 14.0
nz.inputs["Detail"].default_value = 4.0
warp = nt.nodes.new("ShaderNodeVectorMath")
warp.operation = "MULTIPLY_ADD"
warp.inputs[1].default_value = (0.02, 0.06, 0.02)
vor = nt.nodes.new("ShaderNodeTexVoronoi")
vor.feature = "DISTANCE_TO_EDGE"
vor.inputs["Scale"].default_value = 4.6
mask = nt.nodes.new("ShaderNodeMapRange")          # 1 on a vein, 0 elsewhere
mask.inputs["From Min"].default_value = 0.0
mask.inputs["From Max"].default_value = 0.07
mask.inputs["To Min"].default_value = 1.0
mask.inputs["To Max"].default_value = 0.0
mix = nt.nodes.new("ShaderNodeMix")
mix.data_type = "RGBA"
mix.inputs["A"].default_value = (*srgb("#3f516c"), 1)
mix.inputs["B"].default_value = (*srgb("#07090c"), 1)
met = nt.nodes.new("ShaderNodeMapRange")
met.inputs["To Min"].default_value = 1.0
met.inputs["To Max"].default_value = 0.05
rgh = nt.nodes.new("ShaderNodeMapRange")
rgh.inputs["To Min"].default_value = 0.32
rgh.inputs["To Max"].default_value = 0.92
nt.links.new(tc.outputs["Object"], nz.inputs["Vector"])
nt.links.new(nz.outputs["Color"], warp.inputs[0])
nt.links.new(tc.outputs["Object"], warp.inputs[2])
nt.links.new(warp.outputs["Vector"], vor.inputs["Vector"])
nt.links.new(vor.outputs["Distance"], mask.inputs["Value"])
nt.links.new(mask.outputs["Result"], mix.inputs["Factor"])
nt.links.new(mix.outputs["Result"], b.inputs["Base Color"])
nt.links.new(mask.outputs["Result"], met.inputs["Value"])
nt.links.new(met.outputs["Result"], b.inputs["Metallic"])
nt.links.new(mask.outputs["Result"], rgh.inputs["Value"])
nt.links.new(rgh.outputs["Result"], b.inputs["Roughness"])

m_edge = new_mat("NeralithEdge", srgb("#d3e0ee"), 1.0, 0.10)   # polished bevel, light use
m_bronze = new_mat("Hilt_WarmMetal", srgb("#b8823e"), 1.0, 0.30)
m_bronze_dk = new_mat("Hilt_WarmMetalDark", srgb("#2a1808"), 0.6, 0.65)
m_wood = new_mat("Grip_DarkWood", srgb("#2e1f12"), 0.0, 0.55)
m_cord = new_mat("Grip_FibreCord", srgb("#8a6c40"), 0.0, 0.88)

# wood grain along the grip
wn = m_wood.node_tree
wb = principled(m_wood)
wtc = wn.nodes.new("ShaderNodeTexCoord")
wmp = wn.nodes.new("ShaderNodeMapping")
wmp.inputs["Scale"].default_value = (60, 4, 60)
wnz = wn.nodes.new("ShaderNodeTexNoise")
wnz.inputs["Scale"].default_value = 4.0
wnz.inputs["Detail"].default_value = 8.0
wrp = wn.nodes.new("ShaderNodeValToRGB")
wrp.color_ramp.elements[0].color = (*srgb("#160e07"), 1)
wrp.color_ramp.elements[1].color = (*srgb("#4d321c"), 1)
wn.links.new(wtc.outputs["Object"], wmp.inputs["Vector"])
wn.links.new(wmp.outputs["Vector"], wnz.inputs["Vector"])
wn.links.new(wnz.outputs["Fac"], wrp.inputs["Fac"])
wn.links.new(wrp.outputs["Color"], wb.inputs["Base Color"])

root = bpy.data.objects.new("NeralithLongsword", None)
scene.collection.objects.link(root)


def link(obj):
    if obj.name not in scene.collection.objects:   # primitives are already linked
        scene.collection.objects.link(obj)
    obj.parent = root
    return obj


# ---------- blade: hexagonal section, flat centre (veined) + polished bevels ----------
GUARD_TOP, TIP = 0.074, 0.80
ys = [GUARD_TOP + i * (0.70 - GUARD_TOP) / 11 for i in range(12)]


def width(y):
    t = (y - GUARD_TOP) / (0.70 - GUARD_TOP)
    return 0.052 - 0.013 * t


bm = bmesh.new()
rings = []
for i, y in enumerate(ys):
    w = width(y)
    th = 0.0085 * (1 - 0.35 * (y - GUARD_TOP) / (TIP - GUARD_TOP))
    edge = w / 2
    # light use: a few tiny nicks on the edges
    nick_p = -0.0016 if i in (4, 8) else 0.0
    nick_n = -0.0014 if i in (6,) else 0.0
    pts = [(0, y, edge + nick_p), (th / 2, y, w * 0.27), (th / 2, y, -w * 0.27),
           (0, y, -edge - nick_n), (-th / 2, y, -w * 0.27), (-th / 2, y, w * 0.27)]
    rings.append([bm.verts.new(p) for p in pts])
tip = bm.verts.new((0, TIP, 0))
for a, c in zip(rings[:-1], rings[1:]):
    for k in range(6):
        bm.faces.new((a[k], a[(k + 1) % 6], c[(k + 1) % 6], c[k]))
for k in range(6):
    bm.faces.new((rings[-1][k], rings[-1][(k + 1) % 6], tip))
bm.faces.new(list(reversed(rings[0])))
bm.normal_update()
me = bpy.data.meshes.new("Blade")
bm.to_mesh(me)
bm.free()
blade = link(bpy.data.objects.new("Blade", me))
blade.data.materials.append(m_ner)
blade.data.materials.append(m_edge)
# faces touching an edge vertex (index 0 or 3 in each ring, or the tip) = polished bevel
for p in blade.data.polygons:
    vs = list(p.vertices)
    zs = [abs(blade.data.vertices[v].co.z) for v in vs]
    ws = [width(max(blade.data.vertices[v].co.y, GUARD_TOP)) / 2 for v in vs]
    touches_edge = any(abs(z - w) < 0.004 for z, w in zip(zs, ws)) and len(vs) == 4
    p.material_index = 1 if touches_edge else 0
    p.use_smooth = True
bpy.context.view_layer.objects.active = blade
blade.select_set(True)
bpy.ops.object.shade_smooth_by_angle(angle=math.radians(28))
blade.select_set(False)

# ---------- guard: bronze collar + three swept fan leaves each side ----------
bpy.ops.mesh.primitive_uv_sphere_add(segments=10, ring_count=6, radius=1, location=(0, 0.062, 0))
collar = bpy.context.active_object
collar.name = "Guard_LeafBoss"
collar.scale = (0.017, 0.016, 0.026)
collar.data.materials.append(m_bronze)
link(collar)

for side in (1, -1):
    for li, (ang, ln, wd) in enumerate(((14, 0.094, 0.042), (36, 0.078, 0.035), (58, 0.060, 0.028))):
        tag = ("R" if side > 0 else "L") + str(li)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=12, radius=1)
        lf = bpy.context.active_object
        lf.name = "Guard_Leaf_" + tag
        for v in lf.data.vertices:          # pointed lens outline instead of a round ellipsoid
            z = max(min(v.co.z, 1.0), -1.0)
            cur = math.sqrt(max(1 - z * z, 1e-6))
            tgt = (1 - abs(z)) ** 0.55
            v.co.x *= tgt / cur
            v.co.y *= tgt / cur
        lf.scale = (0.006, wd / 2, ln / 2)       # thin in X, narrow in Y, long in Z
        a = math.radians(ang)
        # leaf points out along +/-Z and sweeps up toward the tip
        lf.rotation_euler = (side * -a, 0, 0)
        cz = side * (0.012 + math.cos(a) * ln / 2)
        cy = 0.062 + math.sin(a) * ln / 2
        lf.location = (0, cy, cz)
        bpy.ops.object.shade_smooth()
        lf.data.materials.append(m_bronze)
        link(lf)
        # midrib
        bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=0.0024, depth=ln * 0.86)
        rib = bpy.context.active_object
        rib.name = "Guard_LeafVein_" + tag
        rib.rotation_euler = (side * -a, 0, 0)   # same axis as its leaf
        rib.location = (0.0062, cy, cz)
        rib.data.materials.append(m_bronze_dk)
        link(rib)

# ---------- grip: dark wood + tan fibre cord helix ----------
bpy.ops.mesh.primitive_cylinder_add(vertices=16, radius=0.0158, depth=0.11, location=(0, 0, 0), rotation=(math.pi / 2, 0, 0))
grip = bpy.context.active_object
grip.name = "Grip_Wood"
bpy.ops.object.shade_smooth()
grip.data.materials.append(m_wood)
link(grip)

cd = bpy.data.curves.new("Cord", "CURVE")
cd.dimensions = "3D"
cd.bevel_depth = 0.0019
cd.bevel_resolution = 3
# cross-wrap: two opposite helices with 4 turns each, so the dark wood shows in diamonds between the cords
for direction in (1, -1):
    sp = cd.splines.new("POLY")
    turns, n = 5, 5 * 32
    sp.points.add(n)
    for i in range(n + 1):
        t = i / n
        th = direction * t * turns * 2 * math.pi
        r = 0.0168 + (0.0003 if (i // 16) % 3 == 0 else 0)  # slight unevenness, hand-wrapped
        sp.points[i].co = (r * math.cos(th), -0.050 + t * 0.100, r * math.sin(th), 1)
cord = bpy.data.objects.new("Grip_Cord", cd)
cord.data.materials.append(m_cord)
link(cord)

# ---------- pommel: bronze neck ring + seed pod ----------
bpy.ops.mesh.primitive_torus_add(major_radius=0.0165, minor_radius=0.0045, location=(0, -0.058, 0), rotation=(math.pi / 2, 0, 0))
ring = bpy.context.active_object
ring.name = "Pommel_NeckRing"
bpy.ops.object.shade_smooth()
ring.data.materials.append(m_bronze)
link(ring)
bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=1, location=(0, -0.096, 0))
pod = bpy.context.active_object
pod.name = "Pommel_SeedPod"
for v in pod.data.vertices:              # teardrop + 6 deep ribs
    ang = math.atan2(v.co.z, v.co.x)
    k = 1 + 0.17 * math.cos(6 * ang)
    taper = 1.0 if v.co.y >= 0 else (1 + v.co.y) ** 0.7 + 0.05   # narrows to a point toward -Y
    v.co.x *= k * taper
    v.co.z *= k * taper
pod.scale = (0.022, 0.036, 0.022)
bpy.ops.object.shade_smooth()
pod.data.materials.append(m_bronze)
link(pod)
bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=0.0055, radius2=0.002, depth=0.010, location=(0, -0.134, 0), rotation=(math.pi / 2, 0, 0))
nub = bpy.context.active_object
nub.name = "Pommel_Stem"
nub.data.materials.append(m_bronze_dk)
link(nub)
for si in range(5):
    phi = si * 2 * math.pi / 5
    bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=10, radius=1)
    sep = bpy.context.active_object
    sep.name = f"Pommel_Sepal_{si}"
    for v in sep.data.vertices:
        z = max(min(v.co.z, 1.0), -1.0)
        cur = math.sqrt(max(1 - z * z, 1e-6))
        tgt = (1 - abs(z)) ** 0.6
        v.co.x *= tgt / cur
        v.co.y *= tgt / cur
    sep.scale = (0.0035, 0.009, 0.016)          # thin, leaf-wide, long (local Z)
    # point down over the pod (-Y) and flare outward at angle phi around the grip axis
    sep.rotation_mode = "XYZ"
    sep.rotation_euler = (math.radians(52), 0, 0)   # local Z -> (0, -0.79, +0.62): down over the pod, flaring out
    sep.location = (0, -0.072, 0.0)
    bpy.context.view_layer.update()
    rot = bpy.data.objects.new(f"SepalPivot_{si}", None)
    scene.collection.objects.link(rot)
    sep.parent = rot
    rot.location = (0, -0.072, 0)
    sep.location = (0, -0.0126, 0.024)
    rot.rotation_euler = (0, phi, 0)
    rot.parent = root
    sep.data.materials.append(m_bronze)


# measured, not hard-coded: true model length along +Y (before the icon pose)
bpy.context.view_layer.update()
_ys = [(o.matrix_world @ Vector(c)).y for o in root.children if o.type in ("MESH", "CURVE") for c in o.bound_box]
MODEL_LEN = max(_ys) - min(_ys)
print(f"SWORD_TOTAL_LENGTH_M={MODEL_LEN:.3f}")
assert abs(MODEL_LEN - 0.95) / 0.95 <= 0.03, "length outside the data card (0.95 m +/-3%)"

# ---------- pose for the icon: tip up-right, small roll so a bevel catches the key ----------
# Icon-only exaggeration: at 64/48 px a true 1:19 blade is a hairline, so the ICON render widens the sword 1.4x
# across (X and Z). The model itself stays true to the data card; set ICON_WIDEN = 1.0 for a true-proportion render.
ICON_WIDEN = 1.4
root.scale = (ICON_WIDEN, 1.0, ICON_WIDEN)
root.rotation_mode = "YXZ"   # roll about the blade axis (+Y) first, then tilt the tip up-right
root.rotation_euler = (math.radians(45), math.radians(18), 0)
bpy.context.view_layer.update()

pts = []
for o in root.children:
    if o.type in ("MESH", "CURVE"):
        for c in o.bound_box:
            pts.append(o.matrix_world @ Vector(c))
lo = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
hi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
ctr = (lo + hi) / 2          # midpoint of the box, not the mean of the parts
bb_y = hi.y - lo.y
bb_z = hi.z - lo.z
print(f"ICON_BBOX y={bb_y:.3f} z={bb_z:.3f} centre={tuple(round(v,3) for v in ctr)}")

# ---------- camera: orthographic, looking along -X (image right = +Y, up = +Z) ----------
cam_d = bpy.data.cameras.new("IconCam")
cam_d.type = "ORTHO"
cam_d.ortho_scale = max(bb_y, bb_z) * 1.15   # transparent margin (~4 px at 64)
cam = bpy.data.objects.new("IconCam", cam_d)
scene.collection.objects.link(cam)
cam.location = (2.0, ctr.y, ctr.z)
cam.rotation_euler = (math.radians(90), 0, math.radians(90))
scene.camera = cam

scene.render.resolution_x = scene.render.resolution_y = 1024   # square before projecting anchors
# glint anchors for the finish pass: tip and guard boss, projected to the image (0..1, y down)
import json
from bpy_extras.object_utils import world_to_camera_view
bpy.context.view_layer.update()
anchors = {}
for key, local in (("tip", (0, 0.785, 0)), ("guard", (0.012, 0.064, 0.0)), ("pommel", (0.012, -0.090, 0.0))):
    v = world_to_camera_view(scene, cam, root.matrix_world @ Vector(local))
    anchors[key] = [round(v.x, 4), round(1 - v.y, 4)]
with open(os.path.join(OUT, "anchors.json"), "w") as f:
    json.dump({"anchors": anchors, "icon_widen": ICON_WIDEN, "model_length_m": round(MODEL_LEN, 3),
               "blender": bpy.app.version_string}, f, indent=1)

# ---------- lights: warm key top-left (soft box), cool rim behind, low fill ----------
def area(name, loc, size, energy, color, target):
    ld = bpy.data.lights.new(name, "AREA")
    ld.size = size
    ld.energy = energy
    ld.color = color
    lo = bpy.data.objects.new(name, ld)
    scene.collection.objects.link(lo)
    lo.location = loc
    d = Vector(target) - Vector(loc)
    lo.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    return lo


area("KeyWarm", (1.6, ctr.y - 0.9, ctr.z + 1.1), 0.9, 60, (1.0, 0.78, 0.55), ctr)
area("RimCool", (-1.2, ctr.y + 0.6, ctr.z + 0.9), 0.7, 700, (0.45, 0.66, 1.0), ctr)
area("FillLow", (1.4, ctr.y + 0.8, ctr.z - 0.9), 1.5, 15, (0.85, 0.88, 1.0), ctr)
strip = area("StripSpec", (1.8, ctr.y - 0.25, ctr.z + 0.55), 1.0, 45, (1.0, 0.95, 0.88), ctr)
strip.data.shape = "RECTANGLE"
strip.data.size = 1.6
strip.data.size_y = 0.03

world = bpy.data.worlds.new("IconWorld")
world.use_nodes = True
bg = next(n for n in world.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs["Color"].default_value = (0.03, 0.045, 0.07, 1)
bg.inputs["Strength"].default_value = 1.0
scene.world = world

# ---------- render ----------
try:
    scene.render.engine = "CYCLES"
except TypeError as e:
    print("ENGINE", e)
scene.cycles.samples = 160
scene.cycles.use_denoising = True
prefs = bpy.context.preferences.addons.get("cycles")
if prefs:
    cp = prefs.preferences
    for dt in ("OPTIX", "CUDA"):
        try:
            cp.compute_device_type = dt
            cp.get_devices()
            if any(d.type == dt for d in cp.devices):
                for d in cp.devices:
                    d.use = d.type == dt
                scene.cycles.device = "GPU"
                print("DEVICE", dt)
                break
        except TypeError:
            continue
scene.render.film_transparent = True
scene.cycles.filter_width = 1.0
scene.render.resolution_x = scene.render.resolution_y = 1024
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
try:
    scene.view_settings.view_transform = "AgX"
    looks = [i.identifier for i in bpy.types.ColorManagedViewSettings.bl_rna.properties["look"].enum_items]
    punchy = next((l for l in looks if "Punchy" in l), None)
    if punchy:
        scene.view_settings.look = punchy
except TypeError as e:
    print("VIEW", e)
scene.render.filepath = os.path.join(OUT, "neralith_longsword_render_1024.png")
bpy.ops.render.render(write_still=True)
root.scale = (1.0, 1.0, 1.0)   # save the data-card-true model
root.rotation_euler = (0, 0, 0)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "neralith_longsword_icon.blend"))
print("DONE", scene.render.filepath)
