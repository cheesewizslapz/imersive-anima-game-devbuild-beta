# Quick blockout concepts: six-legged medium fibre/silk farm animal, 3 variants, next to a 1.8 m person.
# Rough shapes only, for picking a direction. Run: blender -b --factory-startup --python this.py -- <outdir>
import bpy, math, sys, random
from mathutils import Vector

out = sys.argv[sys.argv.index("--") + 1]
random.seed(7)
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene

def mat(name, rgb, rough=0.8, sss=0.0, trans=0.0, emit=None):
    m = bpy.data.materials.new(name); m.use_nodes = True
    b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    b.inputs["Base Color"].default_value = (*rgb, 1)
    b.inputs["Roughness"].default_value = rough
    for key in ("Subsurface Weight", "Subsurface"):
        if key in b.inputs: b.inputs[key].default_value = sss; break
    for key in ("Transmission Weight", "Transmission"):
        if key in b.inputs: b.inputs[key].default_value = trans; break
    if emit:
        for key in ("Emission Color", "Emission"):
            if key in b.inputs: b.inputs[key].default_value = (*emit, 1); break
        if "Emission Strength" in b.inputs: b.inputs["Emission Strength"].default_value = 0.6
    return m

def add(prim, loc, scale, m, rot=(0, 0, 0), smooth=True, **kw):
    getattr(bpy.ops.mesh, prim)(location=loc, rotation=rot, **kw)
    o = bpy.context.active_object
    o.scale = scale
    o.data.materials.append(m)
    if smooth: bpy.ops.object.shade_smooth()
    return o

def fluff(o, strength, size):
    tex = bpy.data.textures.new(o.name + "_n", "CLOUDS"); tex.noise_scale = size
    sub = o.modifiers.new("sub", "SUBSURF"); sub.levels = 2; sub.render_levels = 2
    d = o.modifiers.new("fluff", "DISPLACE"); d.texture = tex; d.strength = strength

def legs(x0, length, ys, height, thick, m, splay=0.0):
    for side in (-1, 1):
        for i, x in enumerate(ys):
            add("primitive_cylinder_add", (x0 + x, side * (length + splay), height / 2), (thick, thick, height / 2), m, vertices=12)
            add("primitive_uv_sphere_add", (x0 + x, side * (length + splay), 0.03), (thick * 1.4, thick * 1.6, 0.04), m)

# ground
g = add("primitive_plane_add", (0, 0, 0), (14, 8, 1), mat("ground", (0.10, 0.16, 0.08), 1.0), smooth=False)

# 1.8 m reference person (grey mannequin)
grey = mat("ref", (0.55, 0.55, 0.58), 0.6)
px = -4.2
add("primitive_cylinder_add", (px, 0, 0.45), (0.09, 0.09, 0.45), grey)          # legs block
add("primitive_cylinder_add", (px, 0, 1.18), (0.19, 0.12, 0.30), grey)          # torso
add("primitive_uv_sphere_add", (px, 0, 1.64), (0.11, 0.11, 0.13), grey)         # head, top at ~1.77
add("primitive_cylinder_add", (px, 0, 1.79), (0.005, 0.005, 0.01), grey)        # crown marker at 1.8 m

# --- A: Woolly herd grazer (round fleece, long neck, droopy ears) ---
ax = -1.9
wool = mat("A_wool", (0.86, 0.80, 0.90), 1.0, sss=0.1)
skinA = mat("A_skin", (0.32, 0.24, 0.38), 0.6)
b = add("primitive_uv_sphere_add", (ax, 0, 0.78), (0.62, 0.42, 0.38), wool); fluff(b, 0.10, 0.12)
legs(ax, 0.22, (-0.40, 0.0, 0.40), 0.48, 0.045, skinA)
add("primitive_cylinder_add", (ax + 0.62, 0, 1.02), (0.09, 0.09, 0.26), wool, rot=(0, math.radians(35), 0))
add("primitive_uv_sphere_add", (ax + 0.80, 0, 1.22), (0.15, 0.10, 0.10), skinA)
for s in (-1, 1):
    add("primitive_uv_sphere_add", (ax + 0.74, s * 0.13, 1.16), (0.04, 0.03, 0.14), skinA, rot=(s * math.radians(25), 0, 0))

# --- B: Silk spinner (slim, long body, hanging silk strands, glowing spinnerets) ---
bx = 0.6
silkB = mat("B_skin", (0.20, 0.36, 0.30), 0.45, sss=0.2)
strand = mat("B_silk", (0.92, 0.95, 1.0), 0.2, trans=0.6)
glow = mat("B_glow", (0.7, 0.5, 1.0), 0.3, emit=(0.6, 0.3, 1.0))
b = add("primitive_uv_sphere_add", (bx, 0, 0.82), (0.72, 0.26, 0.24), silkB)
legs(bx, 0.17, (-0.50, 0.0, 0.50), 0.62, 0.032, silkB, splay=0.06)
add("primitive_uv_sphere_add", (bx + 0.82, 0, 0.98), (0.17, 0.11, 0.12), silkB)
add("primitive_cone_add", (bx + 1.00, 0, 0.96), (0.05, 0.05, 0.10), silkB, rot=(0, math.radians(90), 0))
for i in range(22):
    x = bx + random.uniform(-0.6, 0.5); y = random.choice((-1, 1)) * random.uniform(0.22, 0.27); ln = random.uniform(0.18, 0.42)
    add("primitive_cone_add", (x, y, 0.80 - ln / 2), (0.012, 0.012, ln / 2), strand, rot=(math.pi, 0, 0), vertices=6)
for s in (-1, 1):
    add("primitive_uv_sphere_add", (bx - 0.70, s * 0.07, 0.80), (0.05, 0.05, 0.05), glow)

# --- C: Moss-fleece (low, wide, shaggy layered fleece, translucent fan ears) ---
cx = 3.4
fleece = mat("C_fleece", (0.42, 0.52, 0.30), 1.0)
patch = mat("C_patch", (0.78, 0.70, 0.52), 1.0)
skinC = mat("C_skin", (0.25, 0.20, 0.16), 0.7)
ear = mat("C_ear", (0.85, 0.45, 0.65), 0.4, sss=0.5, trans=0.4)
b = add("primitive_uv_sphere_add", (cx, 0, 0.62), (0.60, 0.48, 0.32), fleece); fluff(b, 0.16, 0.2)
add("primitive_uv_sphere_add", (cx - 0.15, 0.10, 0.80), (0.30, 0.26, 0.14), patch)
legs(cx, 0.30, (-0.38, 0.0, 0.38), 0.34, 0.06, skinC)
add("primitive_uv_sphere_add", (cx + 0.66, 0, 0.72), (0.20, 0.17, 0.15), skinC)
for s in (-1, 1):
    add("primitive_uv_sphere_add", (cx + 0.58, s * 0.24, 0.92), (0.03, 0.16, 0.12), ear, rot=(s * math.radians(-30), 0, 0))
for i in range(30):
    a = random.uniform(0, 2 * math.pi); r = random.uniform(0.3, 0.5)
    add("primitive_cone_add", (cx + math.cos(a) * 0.5, math.sin(a) * r, 0.40), (0.035, 0.035, 0.14), fleece, rot=(math.pi, 0, 0), vertices=6)

# labels
for txt, x in (("1.8 m", px), ("A", ax), ("B", bx + 0.2), ("C", cx)):
    bpy.ops.object.text_add(location=(x - 0.15, -1.3, 0.01)); t = bpy.context.active_object
    t.data.body = txt; t.data.size = 0.35; t.data.materials.append(mat("lbl" + txt, (1, 1, 1), 0.5))

# light and world
bpy.ops.object.light_add(type="SUN", rotation=(math.radians(50), 0, math.radians(30))); bpy.context.active_object.data.energy = 3.5
w = sc.world or bpy.data.worlds.new("w"); sc.world = w; w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND"); bg.inputs[0].default_value = (0.35, 0.42, 0.5, 1); bg.inputs[1].default_value = 0.8

try:
    sc.render.engine = "BLENDER_EEVEE_NEXT"
except TypeError:
    sc.render.engine = "BLENDER_EEVEE"
sc.render.resolution_x, sc.render.resolution_y = 1600, 800
sc.render.image_settings.file_format = "PNG"

bpy.ops.object.camera_add(); cam = bpy.context.active_object; sc.camera = cam
def shot(name, target, dist, h, lens=50, aspect=(1600, 800)):
    sc.render.resolution_x, sc.render.resolution_y = aspect
    cam.data.lens = lens
    cam.location = Vector(target) + Vector((dist * 0.55, -dist, h))
    d = Vector(target) - cam.location
    cam.rotation_euler = d.to_track_quat("-Z", "Y").to_euler()
    sc.render.filepath = f"{out}/{name}.png"
    bpy.ops.render.render(write_still=True)

shot("lineup", (0.0, 0, 0.7), 9.5, 1.8, lens=35)
shot("A_closeup", (ax + 0.2, 0, 0.75), 3.0, 0.6, aspect=(1000, 800))
shot("B_closeup", (bx + 0.2, 0, 0.75), 3.2, 0.6, aspect=(1000, 800))
shot("C_closeup", (cx + 0.1, 0, 0.6), 3.0, 0.6, aspect=(1000, 800))
print("DONE", out)
