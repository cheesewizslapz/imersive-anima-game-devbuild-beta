# Sparring Grounds models (sparring helper, Oct 11, 2026): standing stones, crystal posts, weapon rack, sign board,
# torch, bench, training dummy (post + wobbling body) and the crystal sparring construct (loose pieces that shatter).
# usage: python3 -I tools/sparring/make_models.py <proj>      (Blender 5.2 as a Python module)
# Writes assets/sparring/<piece>.glb and tools/sparring/src/<piece>.blend. Flat colours only; the toon look comes
# from the game's import rules (look="toon" tags). Blender: Z up, front faces -Y, origin at the base centre.
import sys, math, random, os
sys.path.insert(0, "/tmp/claude-0/-home-claude-anima-hub/34fa1130-0b7f-5ff9-884a-94a70e995f3e/scratchpad/build/common/tools")
import bpy, bmesh
from mathutils import Vector, Matrix
import anima_bpy as A

PROJ = sys.argv[1] if len(sys.argv) > 1 else "."
OUT = os.path.join(PROJ, "assets/sparring")
SRC = os.path.join(PROJ, "tools/sparring/src")
os.makedirs(OUT, exist_ok=True)
os.makedirs(SRC, exist_ok=True)
report = []


def new_scene():
    A.reset()
    A._mats.clear()


def mats():
    return dict(
        stone=A.mat("stone_moss_grey", "#7b8985"), stone_dk=A.mat("stone_dark", "#55626a"),
        moss=A.mat("moss_green", "#5aa53c"), moss_dk=A.mat("moss_deep", "#3d7d33"),
        wood=A.mat("wood_warm", "#9a6238"), wood_dk=A.mat("wood_dark", "#6b4129"),
        bone=A.mat("bone_cream", "#eadfc4"), twine=A.mat("twine_tan", "#c2945a"),
        teal=A.mat("glow_teal", "#3ff0d8", emit=3.5), violet=A.mat("glow_violet", "#b45cff", emit=3.5),
        cyan=A.mat("crystal_cyan", "#55e8ff", emit=1.6), lilac=A.mat("crystal_violet", "#a466ff", emit=1.6),
        flame=A.mat("flame_gold", "#ffb43c", emit=5.0), flame_core=A.mat("flame_core", "#fff1b0", emit=6.0),
        metal=A.mat("metal_worn", "#8f9ea3", metal=0.3), cloth=A.mat("cloth_magenta", "#d23c8c"),
        board=A.mat("board_wood", "#b07a46"),
    )


def bake(ob):
    """Apply modifiers and the object transform into the mesh (so joins and origins are exact)."""
    A.apply_modifiers(ob)
    ob.data.transform(ob.matrix_world)
    ob.matrix_world = Matrix.Identity(4)
    return ob


def merge(objs, name, origin=(0, 0, 0)):
    objs = [bake(o) for o in objs]
    ob = A.join(objs, name) if len(objs) > 1 else objs[0]
    ob.name = name
    ob.data.transform(Matrix.Translation(-Vector(origin)))
    ob.location = origin
    bpy.context.view_layer.update()   # refresh matrix_world now (parenting reads it)
    return ob


def tapered_block(name, w, d, h, top=0.7, at=(0, 0, 0), material=None, bevel=0.06, lean=(0, 0), twist=0.0):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    for v in bm.verts:
        z = v.co.z + 0.5
        s = 1.0 + (top - 1.0) * z
        v.co.x *= w * s
        v.co.y *= d * s
        v.co.z = z * h
        v.co.x += lean[0] * z * h
        v.co.y += lean[1] * z * h
        if twist:
            a = twist * z
            x, y = v.co.x, v.co.y
            v.co.x, v.co.y = x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    A.link(ob)
    if material:
        me.materials.append(material)
    ob.location = at
    if bevel:
        A.add_bevel(ob, bevel, 2)
    return ob


def crystal(name, r, h, at=(0, 0, 0), material=None, sides=6, tip=0.35, base_tip=0.0, rot=(0, 0, 0)):
    """A faceted crystal: a prism with a pointed top (and optionally a pointed bottom)."""
    bm = bmesh.new()
    ring_lo, ring_hi = [], []
    zlo = h * base_tip
    zhi = h * (1.0 - tip)
    for i in range(sides):
        a = 2 * math.pi * i / sides
        ring_lo.append(bm.verts.new((r * math.cos(a), r * math.sin(a), zlo)))
        ring_hi.append(bm.verts.new((r * 0.92 * math.cos(a), r * 0.92 * math.sin(a), zhi)))
    top = bm.verts.new((0, 0, h))
    bot = bm.verts.new((0, 0, 0))
    for i in range(sides):
        j = (i + 1) % sides
        bm.faces.new((ring_lo[i], ring_lo[j], ring_hi[j], ring_hi[i]))
        bm.faces.new((ring_hi[i], ring_hi[j], top))
        if base_tip > 0:
            bm.faces.new((ring_lo[j], ring_lo[i], bot))
    if base_tip <= 0:
        bm.verts.remove(bot)
        bm.faces.new(list(reversed(ring_lo)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    A.link(ob)
    if material:
        me.materials.append(material)
    ob.location = at
    ob.rotation_euler = [math.radians(x) for x in rot]
    return ob


def save(name, objs=None):
    path = os.path.join(OUT, name + ".glb")
    st = A.stats(objs)
    A.export_glb(path, objects=objs)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SRC, name + ".blend"))
    report.append((name, st["tris"], st["size"]))
    print("MODEL", name, st)


# ------------------------------------------------------------------ standing stones (two shapes)
def standing_stone(name, w, d, h, lean, seed):
    new_scene()
    M = mats()
    rnd = random.Random(seed)
    parts = [tapered_block(name + "_rock", w, d, h, top=0.62, material=M["stone"], bevel=0.09, lean=lean, twist=0.12)]
    # a chipped shoulder and a foot stone so the silhouette is not a plain slab
    parts.append(tapered_block("chip", w * 0.55, d * 0.9, h * 0.32, top=0.6, at=(w * 0.38, 0.05, 0), material=M["stone_dk"], bevel=0.06))
    parts.append(tapered_block("foot", w * 1.25, d * 1.3, 0.28, top=0.8, at=(0, 0, -0.06), material=M["stone_dk"], bevel=0.07))
    rock = merge(parts, name + "_stone")
    A.tag(rock, look="toon", outline_normals="centre")
    # moss: a cap on top and drips down the back and sides
    moss = []
    tx, ty = lean[0] * h, lean[1] * h
    moss.append(A.sphere("cap", w * 0.42, at=(tx, ty, h - 0.02), material=M["moss"], segments=14, rings=7, scale=(1.0, d / w * 1.25, 0.42)))
    for i in range(5):
        a = rnd.uniform(0.6, 2.6) if i % 2 else rnd.uniform(3.6, 5.6)
        zz = rnd.uniform(0.35, 0.8) * h
        s = 1.0 + (0.62 - 1.0) * zz / h
        rr = rnd.uniform(0.15, 0.24)
        moss.append(A.sphere("drip%d" % i, rr, at=(math.cos(a) * w * 0.5 * s + lean[0] * zz, math.sin(a) * d * 0.5 * s + lean[1] * zz, zz),
                             material=M["moss_dk"] if i % 2 else M["moss"], segments=10, rings=6, scale=(1.0, 1.0, 1.6)))
    moss.append(A.sphere("ground_moss", w * 0.8, at=(0, 0, 0.0), material=M["moss_dk"], segments=14, rings=6, scale=(1.0, 0.9, 0.22)))
    mo = merge(moss, name + "_moss")
    A.tag(mo, look="toon")
    # a glowing rune strip on the front (-Y) face
    zr = h * 0.55
    s = 1.0 + (0.62 - 1.0) * 0.55
    rune = [A.box("rune_v", (0.06, 0.03, h * 0.32), at=(lean[0] * zr, -d * 0.5 * s - 0.005 + lean[1] * zr, zr), material=M["teal"]),
            A.box("rune_h", (w * 0.32, 0.03, 0.05), at=(lean[0] * zr, -d * 0.5 * s - 0.005 + lean[1] * zr, zr + h * 0.08), material=M["teal"]),
            A.sphere("rune_dot", 0.055, at=(lean[0] * zr, -d * 0.5 * s - 0.01 + lean[1] * zr, zr - h * 0.12), material=M["violet"], segments=8, rings=4)]
    ru = merge(rune, name + "_rune")
    A.tag(ru, look="toon", outline=0, shadow="off")
    save(name)


standing_stone("standing_stone_a", 1.15, 0.72, 3.0, (0.02, 0.03), 3)
standing_stone("standing_stone_b", 1.35, 0.85, 2.3, (-0.05, 0.02), 7)


# ------------------------------------------------------------------ crystal post
new_scene()
M = mats()
base = [A.cylinder("plinth", 0.42, 0.42, at=(0, 0, 0.21), material=M["stone_dk"], segments=6, radius2=0.34, bevel=0.03),
        A.cylinder("plinth_top", 0.3, 0.16, at=(0, 0, 0.5), material=M["stone"], segments=6, radius2=0.26, bevel=0.02)]
pb = merge(base, "crystal_post_base")
A.tag(pb, look="toon", outline_normals="centre")
cr = [crystal("c_main", 0.17, 1.75, at=(0, 0, 0.5), material=M["cyan"], rot=(0, 0, 0)),
      crystal("c_side1", 0.11, 1.0, at=(0.12, 0.05, 0.52), material=M["lilac"], rot=(0, 18, 20)),
      crystal("c_side2", 0.09, 0.8, at=(-0.13, -0.03, 0.52), material=M["cyan"], rot=(10, -22, -40)),
      crystal("c_side3", 0.07, 0.55, at=(0.0, -0.14, 0.52), material=M["lilac"], rot=(-25, 0, 0))]
pc = merge(cr, "crystal_post_crystals")
A.tag(pc, look="toon", outline=1, shadow="off")
mo = merge([A.sphere("m1", 0.2, at=(0.25, 0.1, 0.42), material=M["moss"], segments=10, rings=5, scale=(1, 1, 0.5)),
            A.sphere("m2", 0.16, at=(-0.22, 0.2, 0.36), material=M["moss_dk"], segments=10, rings=5, scale=(1, 1, 0.5))], "crystal_post_moss")
A.tag(mo, look="toon")
save("crystal_post")


# ------------------------------------------------------------------ weapon rack with practice weapons
new_scene()
M = mats()
wood = [A.box("post_l", (0.14, 0.14, 1.7), at=(-1.15, 0, 0.85), material=M["wood_dk"], bevel=0.02),
        A.box("post_r", (0.14, 0.14, 1.7), at=(1.15, 0, 0.85), material=M["wood_dk"], bevel=0.02),
        A.box("bar_top", (2.6, 0.16, 0.12), at=(0, 0, 1.55), material=M["wood"], bevel=0.02),
        A.box("bar_low", (2.4, 0.5, 0.08), at=(0, 0.0, 0.35), material=M["wood"], bevel=0.015),
        A.box("foot_l", (0.22, 0.7, 0.1), at=(-1.15, 0, 0.05), material=M["wood_dk"], bevel=0.02),
        A.box("foot_r", (0.22, 0.7, 0.1), at=(1.15, 0, 0.05), material=M["wood_dk"], bevel=0.02),
        A.cylinder("cap_l", 0.1, 0.08, at=(-1.15, 0, 1.74), material=M["metal"], segments=8),
        A.cylinder("cap_r", 0.1, 0.08, at=(1.15, 0, 1.74), material=M["metal"], segments=8)]
for i, x in enumerate([-0.85, -0.3, 0.3, 0.85]):
    wood.append(A.cylinder("peg%d" % i, 0.03, 0.22, at=(x, -0.12, 1.45), material=M["wood_dk"], segments=6, rot=(90, 0, 0)))
rack = merge(wood, "weapon_rack_frame")
A.tag(rack, look="toon", outline_normals="centre")
wp = []
# two wooden practice swords, a staff, a bone club, an axe; they lean on the top bar, feet on the low shelf
def lean_item(parts, x, ang):
    item = merge(parts, "item_%d" % len(wp), origin=(0, 0, 0))   # one object, origin at its foot
    item.rotation_euler = (math.radians(-8), math.radians(ang), 0)
    item.location = (x, -0.24, 0.39)   # foot on the front of the shelf, top leaning back onto the top bar
    return [item]
sw = [A.box("blade", (0.09, 0.03, 1.0), at=(0, 0, 0.95), material=M["board"], bevel=0.01),
      A.box("guard", (0.3, 0.06, 0.05), at=(0, 0, 0.43), material=M["wood_dk"], bevel=0.01),
      A.cylinder("grip", 0.03, 0.3, at=(0, 0, 0.27), material=M["cloth"], segments=6)]
wp += lean_item(sw, -0.85, 4)
sw2 = [A.box("blade2", (0.08, 0.03, 0.85), at=(0, 0, 0.9), material=M["board"], bevel=0.01),
       A.box("guard2", (0.26, 0.06, 0.05), at=(0, 0, 0.45), material=M["metal"], bevel=0.01),
       A.cylinder("grip2", 0.03, 0.3, at=(0, 0, 0.28), material=M["twine"], segments=6)]
wp += lean_item(sw2, -0.3, -3)
wp += lean_item([A.cylinder("staff", 0.035, 1.6, at=(0, 0, 0.95), material=M["wood"], segments=6),
                 A.sphere("staff_gem", 0.07, at=(0, 0, 1.78), material=M["teal"], segments=8, rings=5)], 0.3, 3)
wp += lean_item([A.cylinder("axe_h", 0.035, 1.25, at=(0, 0, 0.8), material=M["wood_dk"], segments=6),
                 A.box("axe_head", (0.34, 0.05, 0.22), at=(0.12, 0, 1.3), material=M["bone"], bevel=0.02)], 0.85, -4)
weapons = merge(wp, "weapon_rack_weapons")
A.tag(weapons, look="toon")
save("weapon_rack")


# ------------------------------------------------------------------ sign board (the words are a Label3D in the game)
new_scene()
M = mats()
sg = [A.box("post_l", (0.16, 0.16, 2.6), at=(-1.45, 0, 1.3), material=M["wood_dk"], bevel=0.02),
      A.box("post_r", (0.16, 0.16, 2.6), at=(1.45, 0, 1.3), material=M["wood_dk"], bevel=0.02),
      A.box("board", (2.9, 0.1, 0.95), at=(0, 0, 1.85), material=M["board"], bevel=0.025),
      A.box("trim_top", (3.2, 0.2, 0.1), at=(0, 0, 2.38), material=M["wood_dk"], bevel=0.02),
      A.box("trim_low", (3.0, 0.16, 0.08), at=(0, 0, 1.33), material=M["wood_dk"], bevel=0.02),
      A.cylinder("bolt_l", 0.05, 0.04, at=(-1.3, -0.06, 1.85), material=M["metal"], segments=8, rot=(90, 0, 0)),
      A.cylinder("bolt_r", 0.05, 0.04, at=(1.3, -0.06, 1.85), material=M["metal"], segments=8, rot=(90, 0, 0))]
board = merge(sg, "sign_board_frame")
A.tag(board, look="toon", outline_normals="centre")
bits = [A.sphere("moss_l", 0.24, at=(-1.4, 0.02, 2.45), material=M["moss"], segments=10, rings=5, scale=(1.2, 1, 0.45)),
        A.sphere("moss_r", 0.2, at=(1.2, 0.02, 2.45), material=M["moss_dk"], segments=10, rings=5, scale=(1.3, 1, 0.4)),
        A.sphere("skull", 0.17, at=(0, -0.02, 2.55), material=M["bone"], segments=12, rings=7, scale=(1.1, 0.9, 0.9))]
bits.append(A.tube_along("horn_l", [(-0.12, 0, 2.6), (-0.3, 0, 2.72), (-0.36, 0, 2.9)], 0.035, material=M["bone"], sides=6))
bits.append(A.tube_along("horn_r", [(0.12, 0, 2.6), (0.3, 0, 2.72), (0.36, 0, 2.9)], 0.035, material=M["bone"], sides=6))
bb = merge(bits, "sign_board_bits")
A.tag(bb, look="toon")
eyes = merge([A.sphere("eye_l", 0.035, at=(-0.06, -0.16, 2.57), material=M["teal"], segments=6, rings=4),
              A.sphere("eye_r", 0.035, at=(0.06, -0.16, 2.57), material=M["teal"], segments=6, rings=4)], "sign_board_eyes")
A.tag(eyes, look="toon", outline=0, shadow="off")
save("sign_board")


# ------------------------------------------------------------------ torch (flame is its own object so it can flicker)
new_scene()
M = mats()
tp = [A.cylinder("pole", 0.07, 1.7, at=(0, 0, 0.85), material=M["wood_dk"], segments=7, radius2=0.055),
      A.cylinder("foot", 0.22, 0.18, at=(0, 0, 0.09), material=M["stone_dk"], segments=7, radius2=0.16, bevel=0.02),
      A.cylinder("bowl", 0.2, 0.18, at=(0, 0, 1.78), material=M["metal"], segments=8, radius2=0.12, bevel=0.015),
      A.torus("wrap1", 0.075, 0.022, at=(0, 0, 1.35), material=M["twine"], seg=10, ring=5),
      A.torus("wrap2", 0.072, 0.022, at=(0, 0, 1.2), material=M["twine"], seg=10, ring=5)]
tb = merge(tp, "torch_pole")
A.tag(tb, look="toon")
ring = merge([A.torus("ring", 0.21, 0.025, at=(0, 0, 1.87), material=M["violet"], seg=14, ring=5)], "torch_ring")
A.tag(ring, look="toon", outline=0, shadow="off")
fl = merge([crystal("f1", 0.13, 0.5, at=(0, 0, 1.84), material=M["flame"], sides=5, tip=0.6),
            crystal("f2", 0.08, 0.36, at=(0.07, 0.03, 1.84), material=M["flame_core"], sides=5, tip=0.6, rot=(0, 15, 0)),
            crystal("f3", 0.07, 0.3, at=(-0.07, -0.02, 1.84), material=M["flame"], sides=5, tip=0.6, rot=(0, -18, 30))],
           "torch_flame", origin=(0, 0, 1.84))
A.tag(fl, look="toon", outline=0, shadow="off", gi="off")
save("torch")


# ------------------------------------------------------------------ bench (two stone blocks and a split log)
new_scene()
M = mats()
bn = [tapered_block("leg_l", 0.42, 0.5, 0.36, top=0.85, at=(-0.8, 0, 0), material=M["stone"], bevel=0.05),
      tapered_block("leg_r", 0.42, 0.5, 0.36, top=0.85, at=(0.8, 0, 0), material=M["stone"], bevel=0.05)]
stone = merge(bn, "bench_stones")
A.tag(stone, look="toon", outline_normals="centre")
log = A.cylinder("log", 0.24, 2.3, at=(0, 0, 0.36), material=M["wood"], segments=12, rot=(0, 90, 0))
lg = merge([log, A.cylinder("ring_l", 0.2, 0.02, at=(-1.16, 0, 0.36), material=M["wood_dk"], segments=12, rot=(0, 90, 0)),
            A.cylinder("ring_r", 0.2, 0.02, at=(1.16, 0, 0.36), material=M["wood_dk"], segments=12, rot=(0, 90, 0))], "bench_log")
# flatten the top of the log into a seat
for v in lg.data.vertices:
    if v.co.z > 0.5:
        v.co.z = 0.5
A.tag(lg, look="toon")
mo = merge([A.sphere("m", 0.2, at=(0.95, 0.15, 0.33), material=M["moss"], segments=10, rings=5, scale=(1.2, 1, 0.5))], "bench_moss")
A.tag(mo, look="toon")
save("bench")


# ------------------------------------------------------------------ training dummy: post (static) + body (wobbles)
new_scene()
M = mats()
PIV = 0.95
post = [A.cylinder("stake", 0.13, PIV + 0.1, at=(0, 0, (PIV + 0.1) / 2), material=M["wood_dk"], segments=8, radius2=0.11),
        A.cylinder("foot", 0.45, 0.24, at=(0, 0, 0.12), material=M["stone_dk"], segments=8, radius2=0.36, bevel=0.03),
        A.torus("spring", 0.12, 0.03, at=(0, 0, PIV - 0.05), material=M["metal"], seg=12, ring=5),
        A.torus("spring2", 0.12, 0.03, at=(0, 0, PIV - 0.13), material=M["metal"], seg=12, ring=5)]
for i in range(3):
    a = i * 2.1 + 0.4
    post.append(A.tube_along("root%d" % i, [(math.cos(a) * 0.3, math.sin(a) * 0.3, 0.2), (math.cos(a) * 0.55, math.sin(a) * 0.55, 0.08),
                                             (math.cos(a) * 0.75, math.sin(a) * 0.75, -0.02)], 0.05, material=M["wood_dk"], sides=6))
dp = merge(post, "dummy_post")
A.tag(dp, look="toon")
P0 = Vector((0, 0, PIV))
def at(x, y, z):
    return (x, y, PIV + z)
body = [A.cylinder("spine", 0.07, 1.15, at=at(0, 0, 0.55), material=M["bone"], segments=8),
        A.cylinder("arms", 0.06, 1.35, at=at(0, 0, 0.78), material=M["bone"], segments=8, rot=(0, 90, 0)),
        A.sphere("knob_l", 0.1, at=at(-0.7, 0, 0.78), material=M["bone"], segments=10, rings=6),
        A.sphere("knob_r", 0.1, at=at(0.7, 0, 0.78), material=M["bone"], segments=10, rings=6)]
bones = merge(body, "dummy_bones")
moss = [A.sphere("torso", 0.36, at=at(0, 0, 0.5), material=M["moss"], segments=16, rings=9, scale=(1.0, 0.8, 1.3)),
        A.sphere("tuft1", 0.16, at=at(0.25, -0.12, 0.85), material=M["moss_dk"], segments=10, rings=6),
        A.sphere("tuft2", 0.14, at=at(-0.24, -0.1, 0.82), material=M["moss_dk"], segments=10, rings=6),
        A.sphere("tuft3", 0.13, at=at(0.05, 0.2, 0.2), material=M["moss_dk"], segments=10, rings=6)]
for i in range(5):
    a = math.radians(-140 + i * 70)
    moss.append(A.cylinder("strand%d" % i, 0.05, 0.42, at=at(math.cos(a) * 0.27, math.sin(a) * 0.22, 0.05), material=M["moss_dk"], segments=5, radius2=0.015))
mb = merge(moss, "dummy_moss")
wr = [A.torus("wrap_lo", 0.33, 0.03, at=at(0, 0, 0.3), material=M["twine"], seg=16, ring=5),
      A.torus("wrap_hi", 0.33, 0.03, at=at(0, 0, 0.66), material=M["twine"], seg=16, ring=5)]
for i in range(3):   # ribs over the chest (front, -Y)
    z = 0.42 + i * 0.12
    wr.append(A.tube_along("rib%d" % i, [(-0.3, -0.18, PIV + z), (-0.15, -0.3, PIV + z + 0.03), (0, -0.33, PIV + z + 0.04),
                                         (0.15, -0.3, PIV + z + 0.03), (0.3, -0.18, PIV + z)], 0.025, material=M["bone"], sides=6))
wraps = merge(wr, "dummy_wraps")
head = [A.sphere("skull", 0.22, at=at(0, -0.02, 1.25), material=M["bone"], segments=14, rings=8, scale=(1.0, 1.1, 0.92)),
        A.box("jaw", (0.26, 0.2, 0.08), at=at(0, -0.12, 1.08), material=M["bone"], bevel=0.03)]
head.append(A.tube_along("horn_l", [(-0.15, 0, PIV + 1.35), (-0.36, 0.05, PIV + 1.45), (-0.44, 0.12, PIV + 1.65)], 0.045, material=M["bone"], sides=6))
head.append(A.tube_along("horn_r", [(0.15, 0, PIV + 1.35), (0.36, 0.05, PIV + 1.45), (0.44, 0.12, PIV + 1.65)], 0.045, material=M["bone"], sides=6))
hd = merge(head, "dummy_head")
glow = [A.sphere("eye_l", 0.045, at=at(-0.09, -0.24, 1.28), material=M["teal"], segments=8, rings=5),
        A.sphere("eye_r", 0.045, at=at(0.09, -0.24, 1.28), material=M["teal"], segments=8, rings=5),
        A.sphere("eye_m", 0.035, at=at(0, -0.24, 1.37), material=M["teal"], segments=8, rings=5),
        A.torus("heart", 0.09, 0.022, at=at(0, -0.31, 0.62), material=M["violet"], seg=12, ring=5, rot=(90, 0, 0))]
gl = merge(glow, "dummy_glow")
# one wobbling body: join the parts so the body is one node, origin at the spring (the wobble pivot)
dbody = merge([bones, mb, wraps, hd], "dummy_body", origin=(0, 0, PIV))
A.tag(dbody, look="toon", gi="off")
gl.data.transform(Matrix.Translation(-P0))
gl.location = P0
A.parent(gl, dbody)
A.tag(gl, look="toon", outline=0, shadow="off", gi="off")
save("training_dummy")


# ------------------------------------------------------------------ crystal sparring construct (pieces fly apart and reform)
new_scene()
M = mats()
HOV = 1.0      # height of the core's base above the ground
def piece(obj_list, name, centre, tags):
    ob = merge(obj_list, name, origin=centre)
    A.tag(ob, **tags)
    return ob
glow_tags = dict(look="toon", outline=1, gi="off", shadow="off")
solid_tags = dict(look="toon", gi="off")
piece([crystal("core", 0.42, 1.25, at=(0, 0, HOV + 0.15), material=M["cyan"], sides=6, tip=0.35, base_tip=0.3)], "construct_core", (0, 0, HOV + 0.75), glow_tags)
piece([crystal("head", 0.22, 0.55, at=(0, 0, HOV + 1.55), material=M["lilac"], sides=5, tip=0.4, base_tip=0.3)], "construct_head", (0, 0, HOV + 1.82), glow_tags)
piece([A.sphere("eye_l", 0.04, at=(-0.07, -0.19, HOV + 1.84), material=M["teal"], segments=6, rings=4),
       A.sphere("eye_r", 0.04, at=(0.07, -0.19, HOV + 1.84), material=M["teal"], segments=6, rings=4)], "construct_eyes", (0, -0.19, HOV + 1.84),
      dict(look="toon", outline=0, gi="off", shadow="off"))
for s, side in ((-1, "l"), (1, "r")):
    piece([tapered_block("plate", 0.5, 0.42, 0.3, top=0.7, at=(s * 0.55, 0, HOV + 1.2), material=M["stone_dk"], bevel=0.04),
           A.sphere("pmoss", 0.16, at=(s * 0.6, 0.05, HOV + 1.5), material=M["moss"], segments=8, rings=5, scale=(1.2, 1, 0.45))],
          "construct_shoulder_" + side, (s * 0.55, 0, HOV + 1.35), solid_tags)
    piece([crystal("fist", 0.17, 0.75, at=(s * 0.9, -0.05, HOV + 1.1), material=M["cyan"], sides=5, tip=0.35, base_tip=0.0, rot=(180, 0, 0))],
          "construct_arm_" + side, (s * 0.9, -0.05, HOV + 0.75), glow_tags)
for i in range(5):
    a = 2 * math.pi * i / 5 + 0.3
    c = (math.cos(a) * 0.72, math.sin(a) * 0.72, HOV + 0.35 + (i % 2) * 0.35)
    piece([crystal("shard%d" % i, 0.07, 0.3, at=(c[0], c[1], c[2] - 0.15), material=M["lilac"] if i % 2 else M["cyan"], sides=4, tip=0.4, base_tip=0.3)],
          "construct_shard_%02d" % (i + 1), c, glow_tags)
piece([A.torus("halo", 0.48, 0.03, at=(0, 0, HOV - 0.05), material=M["violet"], seg=24, ring=5)], "construct_halo", (0, 0, HOV - 0.05),
      dict(look="toon", outline=0, gi="off", shadow="off"))
save("crystal_construct")

print("REPORT", report)
