"""Art track 1-40, family 1: crafting materials and resource items (material bands 1-4 = levels 1-40).
Run through pipeline.py, or: blender -b --python gen_materials.py -- <runtime_art_dir> <source_blend> [ids] [raw_icon_dir]
Writes PRP_<ITEM_ID>.gltf/.bin into <runtime_art_dir>/materials (shared textures in <runtime_art_dir>/_textures),
raw icon renders (post-processed by icon_post.py), report_materials.json beside the source .blend.
Building pieces (category 'building') are family 3 and are skipped here.
"""
import bpy, sys, os, math, json, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_lib as A
from palette import *
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]; SRC = argv[1]
ONLY = set(argv[2].split(",")) if len(argv) > 2 and argv[2] and not argv[2].startswith("band:") else None
BANDS = set(int(x) for x in argv[2][5:].split(",")) if len(argv) > 2 and argv[2].startswith("band:") else None
RAW = argv[3] if len(argv) > 3 else os.path.join(os.path.dirname(SRC), "_icon_raw")

A.reset_scene()
ROOTC = A.collection("Materials_1_40")
ROT_X90 = Matrix.Rotation(math.radians(90), 4, "Y")  # lay a Z-built item along X
T = Matrix.Translation
def RZ(d): return Matrix.Rotation(math.radians(d), 4, "Z")
def RX(d): return Matrix.Rotation(math.radians(d), 4, "X")
def RY(d): return Matrix.Rotation(math.radians(d), 4, "Y")
def S(x, y, z): return Matrix.Diagonal((x, y, z, 1.0))

# ---------------------------------------------------------------- small shared parts
def tie_loop(P, x, ry, rz, zc, r=0.006, m=None):
    """Fibre cord loop around a bundle lying along X, in the YZ plane at x."""
    pts = [Vector((x + 0.004 * math.sin(i), ry * math.cos(2 * math.pi * i / 16), zc + rz * math.sin(2 * math.pi * i / 16))) for i in range(17)]
    A.tube(P, pts, r, m or A.ty_fiber(), seg=5, uv_len=8)

def sack(P, m, h=0.16, r=0.075, tie=True, M=None, open_top=False):
    prof = [(0.0, 0), (r * 0.8, 0.005), (r, h * 0.25), (r * 1.02, h * 0.55), (r * 0.7, h * 0.78), (r * 0.32, h * 0.86)]
    if open_top:
        prof += [(r * 0.45, h * 0.95), (r * 0.55, h)]
    else:
        prof += [(r * 0.38, h * 0.95), (r * 0.22, h * 1.02), (0.0, h * 1.03)]
    A.lathe(P, prof, m, seg=12, M=M, jitter=0.04, seed=int(h * 1000), cap_top=False, cap_bottom=False)
    if tie:
        A.lathe(P, [(r * 0.34, h * 0.82), (r * 0.4, h * 0.85), (r * 0.34, h * 0.88)], A.ty_fiber(), seg=10, M=M, cap_bottom=False, cap_top=False)

def bottle(P, glass, liquid, cork, h=0.16, r=0.05, shape="round", M=None, fill=0.6):
    if shape == "round":
        prof = [(0.0, 0), (r * 0.6, 0.002), (r, r * 0.8), (r * 0.95, r * 1.4), (r * 0.35, r * 1.9), (r * 0.25, h * 0.85), (r * 0.3, h * 0.9)]
    elif shape == "tall":
        prof = [(0.0, 0), (r * 0.8, 0.002), (r * 0.8, h * 0.6), (r * 0.5, h * 0.72), (r * 0.22, h * 0.8), (r * 0.26, h * 0.86)]
    else:  # flat flask
        prof = [(0.0, 0), (r, 0.002), (r * 1.05, h * 0.35), (r * 0.7, h * 0.6), (r * 0.25, h * 0.72), (r * 0.3, h * 0.78)]
    A.lathe(P, prof, glass, seg=12, M=M, cap_top=False, cap_bottom=False)
    # liquid core inside
    lp = [(p[0] * 0.88, p[1] * 1.0) for p in prof if p[1] <= prof[-1][1] * fill] + []
    if len(lp) >= 2:
        lp[-1] = (lp[-1][0], lp[-1][1])
        A.lathe(P, [(0.0, 0.003)] + lp[1:], liquid, seg=10, M=M, cap_bottom=False)
    top = prof[-1][1]
    A.lathe(P, [(prof[-1][0] * 0.95, top - 0.012), (prof[-1][0] * 1.05, top + 0.01), (prof[-1][0] * 0.85, top + 0.022)], cork, seg=8, M=M, cap_bottom=False)
    A.lathe(P, [(prof[-2][0] * 1.05, prof[-2][1] - 0.004), (prof[-2][0] * 1.2, prof[-2][1]), (prof[-2][0] * 1.05, prof[-2][1] + 0.004)], A.ty_fiber(), seg=8, M=M, cap_bottom=False, cap_top=False)

def cork_m(): return A.mat("M_Cork", "T_WoodGrain_D", (0.7, 0.55, 0.38), 0.9)
def bowl(P, m, r=0.09, h=0.05, M=None, inner=None):
    prof = [(0.0, 0), (r * 0.55, 0.0), (r * 0.6, 0.008), (r * 0.9, h * 0.6), (r, h), (r * 0.93, h * 1.02), (r * 0.82, h * 0.55), (r * 0.5, h * 0.25), (0.0, h * 0.22)]
    A.lathe(P, prof, m, seg=14, M=M, cap_bottom=False, cap_top=False)
    if inner:
        A.lathe(P, [(0.0, h * 0.78), (r * 0.86, h * 0.78)], inner, seg=14, M=M, cap_bottom=False, cap_top=False)

def leaf_wrap(P, m, size=0.12, M=None, n=4, seed=0):
    rnd = random.Random(seed)
    for k in range(n):
        a = k * 360 / n + rnd.uniform(-10, 10)
        Ml = (M or Matrix()) @ RZ(a) @ T((0, 0.0, 0.01)) @ RX(-78) @ T((0, 0, -size * 0.1))
        A.leaf(P, size, size * 0.6, m, M=Ml, fold=0.2, tip_curl=0.1)

def crystal(P, m, h, r, M=None, seg=6):
    A.lathe(P, [(r * 0.85, 0), (r, h * 0.12), (r, h * 0.7), (0.0, h)], m, seg=seg, M=M, smooth=False, cap_top=False)

def cut_gem(P, m, r, kind="heart", M=None):
    if kind == "heart":  # brilliant-ish
        prof = [(0.0, 0), (r, r * 0.75), (r * 0.96, r * 0.85), (r * 0.55, r * 1.12), (0.0, r * 1.12)]; seg = 8
    elif kind == "edge":  # long point
        prof = [(0.0, 0), (r * 0.6, r * 0.5), (r * 0.6, r * 1.8), (0.0, r * 2.6)]; seg = 6
    elif kind == "veil":  # thin table
        prof = [(0.0, 0), (r * 1.1, r * 0.2), (r * 1.1, r * 0.32), (r * 0.8, r * 0.45), (0.0, r * 0.45)]; seg = 10
    else:  # lens: cabochon dome
        prof = [(0.0, 0), (r, 0.002), (r * 0.98, r * 0.15), (r * 0.8, r * 0.5), (r * 0.45, r * 0.72), (0.0, r * 0.78)]; seg = 12
    A.lathe(P, prof, m, seg=seg, M=M, smooth=(kind == "lens"), cap_bottom=False, cap_top=False)

def ring_tube(P, R, r, m, M=None, seg=20):
    pts = [(M or Matrix()) @ Vector((R * math.cos(2 * math.pi * i / seg), R * math.sin(2 * math.pi * i / seg), 0)) for i in range(seg + 1)]
    A.tube(P, pts, r, m, seg=6)

def glyph(P, col, name, M, size=0.03, seed=0):
    """Raised glowing rune mark: a few branching strokes (lens plates) on a face."""
    gm = A.mat(name, None, col, 0.3, emit=col, emit_strength=0.7)
    ring_tube(P, size * 0.9, size * 0.06, gm, M=M @ RX(90), seg=16)
    rnd = random.Random(seed)
    for k in range(3):
        a = rnd.uniform(0, 180)
        A.lens_shape(P, [(-size * 0.12, -size), (size * 0.12, -size), (size * 0.15, size), (-size * 0.15, size)], 0.002, 0.004, gm, M=M @ RY(a))
    A.lens_shape(P, [(-size * 0.25, -size * 0.25), (size * 0.25, -size * 0.25), (size * 0.25, size * 0.25), (-size * 0.25, size * 0.25)], 0.002, 0.005, gm, M=M)

# ---------------------------------------------------------------- raw resources
def b_timber(P, it, b):
    bark = m_bark(b); node = m_bark(b, True); end = m_end(b)
    rnd = random.Random(b * 101); L = 0.56; R = 0.075
    if b == 2:  # Oruvai: bundled stems that split into light structural ribs, folded sail-shaped leaf
        for k, (ox, oy) in enumerate(((0, 0), (0.05, 0.03), (-0.05, 0.03), (0.0, 0.065), (0.05, -0.035), (-0.045, -0.035))):
            prof = [(0.03 * (1 + (0.15 if i in (2, 5) else 0)), L * i / 7) for i in range(8)]
            A.lathe(P, prof, bark, seg=8, M=ROT_X90 @ T((ox, oy, rnd.uniform(-0.03, 0.03))), cap_bottom=end, cap_top=end, seed=k)
        tie_loop(P, 0.13, 0.085, 0.085, 0.01); tie_loop(P, 0.43, 0.085, 0.085, 0.01)
        A.leaf(P, 0.22, 0.13, m_leafb(b), M=T((0.3, 0.02, 0.09)) @ RY(-30) @ RX(-15), fold=0.7, tip_curl=0.2)
        return
    segs = 4; SL = 0.14
    for s_ in range(segs):
        z0 = s_ * SL; r = R * (1 - 0.035 * s_)
        A.lathe(P, [(r * 1.03, z0), (r * 0.98, z0 + 0.03), (r * 0.97, z0 + 0.1)], bark, seg=12, M=ROT_X90,
                cap_bottom=end if s_ == 0 else False, cap_top=False, jitter=0.02 if b != 3 else 0.0, seed=b * 10 + s_, vscale=0.6)
        A.lathe(P, [(r * 0.97, z0 + 0.1), (r * 1.07, z0 + 0.118), (r * 1.06, z0 + 0.128), (r * 0.995, z0 + SL)], node, seg=12, M=ROT_X90,
                cap_bottom=False, cap_top=end if s_ == segs - 1 else False, seed=b * 10 + s_ + 5)
    if b == 3:  # Kharven: interlocking shell ridges over a dark close-grained core
        for k in range(12):
            a = k / 12 * 2 * math.pi + (k % 2) * 0.3; z0 = 0.03 + (k % 3) * 0.16
            Mr = ROT_X90 @ T((math.cos(a) * R * 0.95, math.sin(a) * R * 0.95, z0)) @ RZ(math.degrees(a) + 90)
            A.lens_shape(P, [(-0.026, 0), (0.026, 0), (0.03, 0.1), (0, 0.17), (-0.03, 0.1)], 0.004, 0.02, node, M=Mr)
    base = Vector((0.33, 0, R * 0.85)); tip = base + Vector((0.03, 0.0, 0.05))
    A.tube(P, [base, base + Vector((0.015, 0, 0.03)), tip], [0.014, 0.011, 0.008], node, seg=6)
    lm = m_leafb(b) if b != 4 else A.mat("M_LeafCup_Lysari", "T_Leaf2_Color", (0.8, 1.0, 1.0), 0.3, alpha=0.8, double=True, emit=(0.05, 0.25, 0.3), emit_strength=0.5)
    for k in range(5):
        a = -70 + k * 35
        Ml = T(tip) @ RZ(-20) @ RY(a) @ RX(-25 - 8 * (k % 2))
        A.leaf(P, 0.15 + 0.03 * (k % 2), 0.1 if b != 4 else 0.08, lm, M=Ml, fold=0.25 if b != 4 else 0.9, tip_curl=0.3)

def b_ore(P, it, b, rough_gem=False):
    rk = m_rock(b); sm = m_seam(b) if not rough_gem else m_gem(b, 1.0)
    A.rock(P, 0.13, rk, stretch=(1.15, 0.95, 0.72), subdiv=1, rough=0.55, seed=b * 3 + 1 + (50 if rough_gem else 0))
    A.rock(P, 0.075, rk, center=(0.1, -0.04, 0.02), stretch=(1.0, 1.0, 0.9), subdiv=1, rough=0.5, seed=b * 3 + 2)
    rnd = random.Random(b * 7)
    if rough_gem:  # crystal cluster growing out of matrix rock
        for k in range(5 + b):
            a = math.radians(-100 + k * 40 + rnd.uniform(-10, 10)); tilt = rnd.uniform(10, 40)
            pos = Vector((math.sin(a) * 0.05, -math.cos(a) * 0.04, 0.07))
            M = T(pos) @ RZ(math.degrees(a)) @ RX(-tilt)
            crystal(P, sm, rnd.uniform(0.08, 0.15), rnd.uniform(0.016, 0.028), M=M)
        return
    for k in range(4 + b // 2):
        a = math.radians(-120 + k * 75 + rnd.uniform(-20, 20))
        start = Vector((math.sin(a) * 0.15, -math.cos(a) * 0.15, 0.16))
        A.surface_vein(P, start, Vector((rnd.uniform(-1, 1), rnd.uniform(-1, 1), -0.8)), 0.24, 0.011, sm, steps=10, seed=b * 31 + k, branch=1, out=0.002)
    for k in range(1 + b // 2):
        a = math.radians(-60 + k * 50)
        pos = Vector((math.sin(a) * 0.06, -math.cos(a) * 0.05, 0.07))
        rot = (pos.normalized() + Vector((0, 0, 1.3))).to_track_quat("Z", "Y").to_matrix().to_4x4()
        A.lathe(P, [(0.015, 0), (0.017, 0.028), (0.0, 0.06)], sm, seg=5, M=T(pos) @ rot, smooth=False, cap_top=False)

def b_stock(P, it, b):
    mt = m_metal(b)
    for z, rz in ((0.0, 0.0), (0.042, 14.0)):
        A.lathe(P, [(0.11, 0), (0.1, 0.035), (0.084, 0.044)], mt, seg=4, M=T((0, 0, z)) @ RZ(rz) @ S(1.0, 0.42, 1.0) @ RZ(45), smooth=False)
    loop = [Vector((0.02, 0.05 * math.cos(2 * math.pi * i / 16), 0.044 + 0.05 * math.sin(2 * math.pi * i / 16))) for i in range(17)]
    A.tube(P, loop, 0.006, A.ty_fiber(), seg=5, uv_len=8)
    A.dangle(P, (0.02, -0.05, 0.03), 0.07, None)
    A.lens_shape(P, [(-0.014, -0.014), (0.014, -0.014), (0.019, 0.0), (0.0, 0.021), (-0.019, 0.0)], 0.002, 0.005, m_seam(b), M=T((-0.04, 0, 0.088)) @ RZ(14) @ RX(90))

def b_fish(P, it, b):
    """Native aquatic catch (canon: bespoke silhouette, not an Earth fish): frilled crest, two-lobed tail, glow spots."""
    f = FISH[b]
    body = A.mat(f"M_FishBody_B{b}", "T_Metal_D", f["body"], 0.35, normal="T_Leather_N", nstrength=0.3)
    fin = A.mat(f"M_FishFin_B{b}", "T_Leaf2_Color", f["fin"], 0.4, double=True, emit=tuple(c * 0.2 for c in f["fin"]), emit_strength=0.6)
    L = 0.3 + b * 0.02
    prof = [(0.0, 0), (0.022, 0.012), (0.045, 0.05), (0.056, 0.1), (0.05, 0.17), (0.03, 0.23), (0.012, L * 0.9), (0.014, L)]
    A.lathe(P, prof, body, seg=10, M=RY(-90), scale_xy=(1.0, 0.42), cap_bottom=False, cap_top=False)
    for d_ in (25, -25):  # two-lobed tail
        A.leaf(P, 0.11, 0.07, fin, M=T((-L + 0.01, 0, 0)) @ RY(-90 + d_), fold=0.04, tip_curl=0.05)
    for k in range(4):  # frilled crest
        A.leaf(P, 0.07 + 0.025 * (k % 2), 0.045, fin, M=T((-0.06 - k * 0.04, 0, 0.045 - k * 0.006)) @ RY(-35 - 6 * k), fold=0.04, tip_curl=0.1)
    A.leaf(P, 0.06, 0.04, fin, M=T((-0.15, 0, -0.04)) @ RY(-150), fold=0.04)
    for sd in (1, -1):
        A.leaf(P, 0.06, 0.035, fin, M=T((-0.06, sd * 0.02, -0.01)) @ RZ(sd * 25) @ RY(-120), fold=0.1)
    gl = A.mat(f"M_FishGlow_B{b}", None, f["fin"], 0.3, emit=f["fin"], emit_strength=1.0)
    eye = A.mat("M_Eye", None, (0.03, 0.03, 0.04), 0.1)
    for sd in (1, -1):
        for k in range(5):
            A.bead(P, (-0.08 - k * 0.035, sd * 0.42 * (0.05 - k * 0.004), 0.012 - k * 0.002), 0.005, gl, seg=5)
        A.bead(P, (-0.04, sd * 0.019, 0.016), 0.008, eye, seg=6)

def b_herb(P, it, b, dew=True):
    hm = m_herb(b); stem = A.mat(f"M_HerbStem_B{b}", None, tuple(c * 0.55 for c in HERB[b]), 0.6)
    rnd = random.Random(b * 13)
    for k in range(7):
        a = -40 + k * 13 + rnd.uniform(-5, 5)
        base = Vector((0, 0, 0.01))
        M = T(base) @ RZ(rnd.uniform(-20, 20)) @ RY(90 + a * 0.9) @ RX(-8)
        A.tube(P, [M @ Vector((0, 0, -0.08)), M @ Vector((0, 0, 0.05))], 0.004, stem, seg=4)
        lshape = (0.15, 0.07) if b in (1, 3) else (0.17, 0.05)
        A.leaf(P, lshape[0], lshape[1] * (1.3 if b == 4 else 1.0), hm, M=M @ T((0, 0, 0.04)), fold=0.35, tip_curl=0.15)
    tie_loop(P, -0.07, 0.016, 0.016, 0.012, r=0.005)
    if dew and b == 1:  # Dewleaf heritage: a few dew drops
        dw = A.mat("M_Dew", None, (0.3, 0.6, 0.65), 0.02, emit=(0.05, 0.2, 0.2), emit_strength=0.5)
        for k in range(4):
            A.bead(P, (0.02 + k * 0.03, 0.01 * (-1) ** k, 0.025 + 0.006 * k), 0.006, dw, seg=6)

def b_produce(P, it, b, seed_mode=False):
    col = {1: (0.85, 0.82, 0.35), 2: (1.0, 0.55, 0.2), 3: (0.6, 0.3, 0.75), 4: (0.85, 0.95, 1.0)}[b]
    pm = m_organic(col, f"M_Produce_B{b}"); stem = A.mat("M_ProduceStem", None, (0.3, 0.45, 0.2), 0.6)
    if seed_mode:  # seed pouch with a few spilled seeds
        sack(P, m_cloth(1), h=0.1, r=0.05)
        sm = m_organic(tuple(c * 0.7 for c in col), f"M_Seed_B{b}")
        for k in range(6):
            a = k * 1.1
            A.bead(P, (0.06 + 0.03 * math.cos(a), 0.03 * math.sin(a), 0.006), 0.008, sm, seg=6, M=S(1.0, 0.7, 0.6))
        return
    rnd = random.Random(b)
    if b == 1:  # Nerali: pod cluster (cultivated native food)
        for k in range(4):
            M = T((k * 0.028 - 0.04, rnd.uniform(-0.02, 0.02), 0.02)) @ RZ(rnd.uniform(-20, 20)) @ RY(80 + k * 5)
            A.lathe(P, [(0.0, 0), (0.018, 0.03), (0.021, 0.09), (0.016, 0.14), (0.0, 0.17)], pm, seg=8, M=M, scale_xy=(1.0, 0.7), cap_bottom=False, cap_top=False)
    elif b == 2:  # Kelovar: ribbed gourd
        A.lathe(P, [(0.0, 0), (0.05, 0.01), (0.075, 0.05), (0.07, 0.09), (0.03, 0.13), (0.012, 0.15)], pm, seg=10, jitter=0.08, seed=3, cap_bottom=False, cap_top=False)
    elif b == 3:  # Vashori: bulbs
        for k in range(3):
            A.lathe(P, [(0.0, 0), (0.035, 0.02), (0.04, 0.05), (0.02, 0.08), (0.006, 0.11)], pm, seg=10, M=T((k * 0.05 - 0.05, 0.02 * (k % 2), 0)), cap_bottom=False, cap_top=False)
    else:  # Ilyren: pale glowing pods
        gm = A.mat("M_Produce_B4_Glow", "T_Organic_D", col, 0.3, emit=(0.2, 0.35, 0.45), emit_strength=0.8)
        for k in range(5):
            A.lathe(P, [(0.0, 0), (0.025, 0.02), (0.028, 0.06), (0.0, 0.1)], gm, seg=8, M=T((math.cos(k) * 0.04, math.sin(k) * 0.04, 0)) @ RY(rnd.uniform(-25, 25)), cap_bottom=False, cap_top=False)
    A.leaf(P, 0.12, 0.07, m_herb(1), M=T((0.0, 0.03, 0.03)) @ RY(-60) @ RZ(30), fold=0.3)
    A.tube(P, [(0, 0, 0.1), (0.0, 0.0, 0.15), (0.02, 0, 0.17)], 0.005, stem, seg=4)

def b_hide(P, it, b):
    hm = m_hide(b); inner = A.mat(f"M_HideInner_B{b}", "T_Leather_D", tuple(min(1, c * 1.15) for c in CRAFT[1]["cloth"]), 0.8)
    # rolled pelt: fur outside, leather inner spiral edge, two fibre ties
    A.lathe(P, [(0.07, 0), (0.075, 0.05), (0.075, 0.3), (0.07, 0.35)], hm, seg=12, M=ROT_X90 @ T((0, 0, -0.17)), cap_bottom=inner, cap_top=inner, jitter=0.05, seed=b)
    # flap
    A.lens_shape(P, [(-0.12, 0), (0.12, 0), (0.14, 0.08), (0.05, 0.14), (-0.06, 0.13), (-0.14, 0.07)], 0.004, 0.008, hm, M=T((0, -0.074, 0.05)) @ RX(-15))
    tie_loop(P, -0.1, 0.08, 0.08, 0.0); tie_loop(P, 0.1, 0.08, 0.08, 0.0)

def b_fuel(P, it, b):
    if b == 1:  # Thaelun kindling: split sticks tied
        bark = m_bark(1); end = m_end(1); rnd = random.Random(5)
        for k in range(9):
            a = k * 40; rr = 0.025 * (k > 0)
            A.lathe(P, [(0.012, 0), (0.011, 0.3)], bark, seg=5, M=ROT_X90 @ T((rr * math.cos(math.radians(a)), rr * math.sin(math.radians(a)), rnd.uniform(-0.03, 0.03))) @ RZ(rnd.uniform(0, 60)), cap_bottom=end, cap_top=end, smooth=False)
        tie_loop(P, 0.08, 0.042, 0.042, 0.0); tie_loop(P, 0.22, 0.042, 0.042, 0.0)
        return
    cm = {2: A.mat("M_Char_Oruvai", "T_Ore_D", (0.22, 0.2, 0.18), 0.95, normal="T_Ore_N"),
          3: A.mat("M_Charcoal_Kharven", "T_Ore_D", (0.12, 0.11, 0.11), 0.85, normal="T_Ore_N"),
          4: A.mat("M_KilnFuel_Lysari", "T_Ceramic_D", (0.3, 0.32, 0.38), 0.8, normal="T_Ceramic_N")}[b]
    ember = A.mat("M_Ember", None, (1.0, 0.4, 0.1), 0.5, emit=(1.0, 0.35, 0.05), emit_strength=1.5)
    if b == 4:  # pressed kiln fuel briquettes
        for k in range(5):
            A.box(P, (0.07, 0.045, 0.04), cm, center=((k % 3) * 0.075 - 0.075, (k // 3) * 0.05, 0.02 + (k // 3) * 0.04), bevel=0.008)
        return
    for k in range(5 + b):
        A.rock(P, 0.035 + 0.01 * (k % 2), cm, center=(math.cos(k * 1.3) * 0.06 * (k > 0), math.sin(k * 1.3) * 0.05 * (k > 0), 0.02 + 0.02 * (k == 0)), stretch=(1.4 if b == 3 else 1.0, 0.8, 0.7), subdiv=1, rough=0.4, seed=k + b * 20)
    A.bead(P, (0.0, -0.03, 0.05), 0.008, ember, seg=5)

def b_stone(P, it, b):
    sm = m_stone(b)
    A.box(P, (0.24, 0.14, 0.12), sm, center=(0, 0, 0.06), bevel=0.015, uvscale=3)
    A.box(P, (0.14, 0.12, 0.08), sm, center=(0.05, -0.02, 0.16), M=RZ(20), bevel=0.012, uvscale=3)

def b_clay(P, it, b):
    A.rock(P, 0.09, m_clay(b), stretch=(1.1, 1.0, 0.6), subdiv=2, rough=0.2, seed=b + 70, facet=False)
    leaf_wrap(P, m_herb(1), size=0.12, n=5, seed=b)

def b_sand(P, it, b):
    gm = A.mat(f"M_Grit_B{b}", "T_Stone_D", tuple(min(1, c * 1.2) for c in STONE[b]), 0.95)
    sack(P, m_cloth(1), h=0.15, r=0.07, open_top=True)
    A.lathe(P, [(0.0, 0.135), (0.05, 0.13), (0.02, 0.15), (0.0, 0.155)], gm, seg=10, cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.0, 0.0), (0.06, 0.0), (0.0, 0.025)], gm, seg=10, M=T((0.09, -0.02, 0)), cap_bottom=False, cap_top=False, jitter=0.2, seed=2)

def b_protein(P, it, b):
    meat = m_organic({1: (0.85, 0.42, 0.38), 2: (0.8, 0.5, 0.42), 3: (0.62, 0.3, 0.28), 4: (0.9, 0.62, 0.6)}[b], f"M_FieldCut_B{b}")
    fat = m_organic((1.0, 0.92, 0.82), "M_Fat")
    leaf_wrap(P, m_herb(1), size=0.14, n=5, seed=9)
    A.rock(P, 0.07, meat, center=(0, 0, 0.035), stretch=(1.4, 1.0, 0.55), subdiv=2, rough=0.15, seed=b + 90, facet=False)
    A.tube(P, [(-0.08, -0.03, 0.05), (0.0, -0.045, 0.058), (0.08, -0.03, 0.05)], 0.01, fat, seg=5)
    tie_loop(P, 0.0, 0.055, 0.045, 0.035, r=0.005)

def b_board(P, it, b):
    g = m_grain(b); end = m_end(b)
    for k in range(3):
        A.box(P, (0.42, 0.09, 0.022), g, center=(0.01 * k, (k - 1) * 0.004, 0.011 + k * 0.023), M=RZ((k - 1) * 4), bevel=0.003, uvscale=2)
    tie_loop(P, -0.13, 0.055, 0.045, 0.036); tie_loop(P, 0.13, 0.055, 0.045, 0.036)

def b_grip(P, it, b):
    g = m_grain(b); lea = m_leather(b)
    A.lathe(P, [(0.017, 0), (0.019, 0.02), (0.016, 0.1), (0.018, 0.2), (0.02, 0.24), (0.024, 0.26), (0.0, 0.265)], g, seg=10, M=ROT_X90 @ T((0, 0, -0.13)))
    A.helix_wrap(P, -0.08, 0.06, 0.017, 9, 0.004, A.ty_fiber(), M=ROT_X90)
    A.dangle(P, (0.12, 0.0, -0.02), 0.06, None)

def b_blank(P, it, b):
    mt = m_metal(b)
    A.lens_shape(P, [(-0.03, 0.0), (0.03, 0.0), (0.034, 0.2), (0.0, 0.27), (-0.034, 0.2)], 0.003, 0.012, mt, M=T((0.0, 0, 0.012)) @ RX(90) @ T((0, 0, -0.1)))
    A.box(P, (0.012, 0.09, 0.008), mt, center=(0, -0.1 - 0.045, 0.006), bevel=0.002)
    A.box(P, (0.1, 0.022, 0.014), mt, center=(0, -0.1, 0.008), bevel=0.003)

def b_plate(P, it, b):
    mt = m_metal(b)
    for k in range(2):
        M = T((k * 0.03, k * 0.02, 0.01 + k * 0.03)) @ RZ(k * 12) @ RX(90) @ RY(0)
        A.lens_shape(P, [(-0.11, -0.08), (0.11, -0.08), (0.12, 0.06), (0.0, 0.09), (-0.12, 0.06)], 0.006, 0.014, mt, M=T((0, 0, 0.0)) @ RX(-90) @ M @ RX(0), inner=0.7)
    for x in (-0.08, 0.08):
        A.bead(P, (x, -0.05, 0.022), 0.008, m_seam(b), seg=6)

def b_fitting(P, it, b):
    mt = m_metal(b)
    ring_tube(P, 0.06, 0.006, A.ty_fiber(), M=T((0, 0, 0.07)) @ RX(90))
    for k in range(6):
        a = -60 + k * 24
        M = T((0.06 * math.sin(math.radians(a)), 0, 0.07 - 0.06 * math.cos(math.radians(a)))) @ RY(a + 180)
        A.lathe(P, [(0.004, -0.04), (0.004, 0.0), (0.012, 0.0), (0.011, 0.006), (0.0, 0.01)], mt, seg=6, M=M, smooth=False)
    A.box(P, (0.06, 0.04, 0.012), mt, center=(0.0, 0.0, 0.006), bevel=0.003)

def b_ceramic(P, it, b):
    cm = m_clay(b, True)
    for k in range(3):
        A.box(P, (0.16, 0.08, 0.05), cm, center=(0 if k < 2 else 0.0, (k - 0.5) * 0.085 if k < 2 else 0.0, 0.025 if k < 2 else 0.075), M=RZ(0 if k < 2 else 90), bevel=0.006, uvscale=3)

def b_glass(P, it, b):
    gl = m_glass((0.75, 0.9, 1.0) if b != 3 else (1.0, 0.85, 0.7), f"M_Pane_B{b}")
    fr = m_grain(b)
    M = T((0, 0, 0.13)) @ RX(78)
    A.box(P, (0.2, 0.26, 0.008), gl, M=M)
    for x, y, sx, sy in ((0, 0.13, 0.22, 0.02), (0, -0.13, 0.22, 0.02), (0.1, 0, 0.02, 0.26), (-0.1, 0, 0.02, 0.26)):
        A.box(P, (sx, sy, 0.016), fr, center=(x, y, 0), M=M, bevel=0.003)

def b_vessel(P, it, b):
    cm = m_clay(b, True)
    A.lathe(P, [(0.0, 0), (0.05, 0.0), (0.065, 0.04), (0.07, 0.08), (0.05, 0.13), (0.03, 0.15), (0.035, 0.17), (0.03, 0.172), (0.0, 0.17)], cm, seg=14, cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.025, 0.165), (0.03, 0.18), (0.022, 0.195), (0.0, 0.198)], cork_m(), seg=8, cap_bottom=False)
    A.lathe(P, [(0.052, 0.127), (0.058, 0.132), (0.051, 0.137)], A.ty_fiber(), seg=12, cap_bottom=False, cap_top=False)
    A.dangle(P, (0.055, 0, 0.13), 0.06, None)

def b_extract(P, it, b):
    col = HERB[b]
    bottle(P, m_glass(), m_liquid(tuple(c * c for c in col), f"M_Extract_B{b}", 0.8), cork_m(), h=0.12, r=0.028, shape="tall", fill=0.8)

def b_ink(P, it, b):
    cm = m_clay(b, True)
    A.lathe(P, [(0.0, 0), (0.05, 0.0), (0.055, 0.04), (0.04, 0.06), (0.022, 0.07), (0.025, 0.08), (0.018, 0.08), (0.015, 0.06), (0.0, 0.06)], cm, seg=14, cap_bottom=False, cap_top=False)
    ink = A.mat(f"M_Ink_B{b}", None, (0.05, 0.08, 0.12), 0.05, emit=tuple(c * 0.4 for c in HERB[b]), emit_strength=0.8)
    A.lathe(P, [(0.0, 0.074), (0.017, 0.074)], ink, seg=10, cap_bottom=False, cap_top=False)
    A.tube(P, [(0.0, 0.0, 0.06), (0.03, -0.01, 0.2)], [0.004, 0.003], m_bark(1, True), seg=5)
    A.leaf(P, 0.1, 0.035, m_herb(b), M=T((0.024, -0.008, 0.16)) @ RY(-14) @ RZ(90), fold=0.05)

def b_brew(P, it, b):
    i = it["id"]
    if "WARD" in i: col, shape = (0.45, 0.75, 1.0), "flat"
    elif "RECOVERY" in i: col, shape = (1.0, 0.45, 0.55), "round"
    else:
        col, shape = {1: ((1.0, 0.4, 0.45), "round"), 2: ((0.5, 0.95, 1.0), "tall"), 3: ((0.95, 0.8, 0.4), "flat"), 4: ((0.82, 0.85, 1.0), "round")}[b]
    bottle(P, m_glass(), m_liquid(col, f"M_Brew_{i}", 0.9), cork_m(), h=0.16, r=0.05, shape=shape, fill=0.7)
    A.dangle(P, (0.03, -0.015, 0.11), 0.05, [A.ty_bone(), A.ty_glow()])

def b_meal(P, it, b):
    i = it["id"]
    wood = m_grain(1); cer = m_clay(1, True)
    stew = m_organic({1: (0.75, 0.5, 0.3), 2: (0.65, 0.7, 0.35), 3: (0.6, 0.35, 0.25), 4: (0.85, 0.8, 0.6)}[b], f"M_Stew_B{b}")
    bits = [m_organic((0.95, 0.75, 0.4), "M_FoodBitA"), m_organic((0.5, 0.75, 0.35), "M_FoodBitB"), m_organic((0.9, 0.5, 0.35), "M_FoodBitC")]
    def bits_on(z, r, n=6, seed=0):
        rnd = random.Random(seed)
        for k in range(n):
            a = rnd.uniform(0, 6.28); d = rnd.uniform(0, r)
            A.bead(P, (math.cos(a) * d, math.sin(a) * d, z), rnd.uniform(0.008, 0.014), bits[k % 3], seg=6)
    if "COOKING" in i and b == 1 or "FEAST" in i:  # stew bowl / sharing pot
        if "FEAST" in i:
            A.lathe(P, [(0.0, 0), (0.07, 0.0), (0.1, 0.05), (0.1, 0.1), (0.085, 0.13), (0.09, 0.14), (0.08, 0.14), (0.0, 0.12)], cer, seg=14, cap_bottom=False, cap_top=False)
            A.lathe(P, [(0.0, 0.125), (0.08, 0.125)], stew, seg=14, cap_bottom=False, cap_top=False)
            bits_on(0.13, 0.06, 8, b)
            for s_ in (1, -1):
                A.tube(P, [(s_ * 0.095, 0, 0.12), (s_ * 0.12, 0, 0.13), (s_ * 0.12, 0, 0.1), (s_ * 0.1, 0, 0.09)], 0.006, cer, seg=5)
        else:
            bowl(P, wood, r=0.09, h=0.05, inner=stew); bits_on(0.042, 0.06, 7, b)
            A.tube(P, [(0.03, 0.02, 0.03), (0.13, 0.06, 0.09)], [0.006, 0.005], wood, seg=5)
    elif "COOKING" in i and b == 2 or "TRAIL" in i:  # leaf wrap / trail parcel
        A.lathe(P, [(0.0, 0), (0.04, 0.0), (0.05, 0.1), (0.045, 0.2), (0.0, 0.21)], A.mat("M_WrapLeaf", "T_Leaf2_Color", (0.75, 1.0, 0.6), 0.5, double=True), seg=8, M=ROT_X90 @ T((0, 0, -0.1)) @ S(1, 0.8, 1), cap_bottom=False, cap_top=False)
        tie_loop(P, -0.04, 0.042, 0.035, 0.0, r=0.004); tie_loop(P, 0.05, 0.042, 0.035, 0.0, r=0.004)
    elif "COOKING" in i and b == 3:  # travel pot with lid
        A.lathe(P, [(0.0, 0), (0.07, 0.0), (0.085, 0.05), (0.08, 0.1), (0.07, 0.11)], m_metal(1), seg=14, cap_bottom=False)
        A.lathe(P, [(0.075, 0.108), (0.06, 0.125), (0.02, 0.13), (0.015, 0.145), (0.0, 0.148)], m_metal(1), seg=14, cap_bottom=False)
        A.tube(P, [(-0.075, 0, 0.1), (-0.04, 0, 0.18), (0.04, 0, 0.18), (0.075, 0, 0.1)], 0.004, A.ty_fiber(), seg=5)
    elif "GARDEN" in i:  # plate with greens
        A.lathe(P, [(0.0, 0), (0.08, 0.0), (0.11, 0.02), (0.1, 0.022), (0.0, 0.01)], cer, seg=16, cap_bottom=False, cap_top=False)
        rnd = random.Random(b)
        for k in range(6):
            A.leaf(P, 0.06, 0.04, m_herb(b), M=T((0, 0, 0.015)) @ RZ(k * 60) @ T((0.02, 0, 0)) @ RY(70), fold=0.4)
        bits_on(0.03, 0.04, 4, b + 3)
    else:  # broth cup
        A.lathe(P, [(0.0, 0), (0.04, 0.0), (0.055, 0.06), (0.06, 0.09), (0.055, 0.09), (0.0, 0.07)], cer, seg=14, cap_bottom=False, cap_top=False)
        A.lathe(P, [(0.0, 0.078), (0.055, 0.078)], stew, seg=14, cap_bottom=False, cap_top=False)
        A.tube(P, [(0.055, 0, 0.07), (0.08, 0, 0.065), (0.08, 0, 0.03), (0.05, 0, 0.025)], 0.007, cer, seg=5)

def b_assembly(P, it, b):
    cl = m_cloth(b); g = m_grain(b); mt = m_metal(b)
    A.box(P, (0.2, 0.14, 0.08), cl, center=(0, 0, 0.04), bevel=0.02, smooth=True)
    tie_loop(P, 0.0, 0.08, 0.05, 0.04);
    for k in range(3):
        A.lathe(P, [(0.008, 0), (0.009, 0.14), (0.0, 0.15)], g, seg=6, M=T((-0.05 + k * 0.03, 0.04, 0.06)) @ RY(70 + k * 6) @ RX(-10))
    for k in range(3):
        A.bead(P, (0.06 + 0.015 * k, -0.05, 0.085), 0.009, mt, seg=6)
    A.dangle(P, (0.1, -0.05, 0.06), 0.05, None)

def b_relic(P, it, b):
    mt = A.mat(f"M_OldMetal_B{b}", "T_Metal_D", (0.55, 0.48, 0.35), 0.55, metal=0.4, normal="T_Metal_N")
    patina = A.mat("M_Patina", "T_Stone_D", (0.35, 0.6, 0.52), 0.8)
    if b == 1:  # Wayfarer Fitting: old bracket ring
        ring_tube(P, 0.05, 0.01, mt, M=T((0, 0, 0.06)) @ RX(90))
        A.box(P, (0.1, 0.03, 0.012), mt, center=(0.0, 0.0, 0.006), bevel=0.004)
        A.bead(P, (0.03, 0, 0.016), 0.008, patina, seg=6); A.bead(P, (-0.03, 0, 0.016), 0.008, patina, seg=6)
    elif b == 2:  # Boundary Token: inscribed coin
        A.lathe(P, [(0.0, 0), (0.05, 0.0), (0.055, 0.006), (0.05, 0.012), (0.0, 0.012)], mt, seg=16, cap_bottom=False, cap_top=False)
        glyph(P, (0.4, 0.9, 0.8), "M_GlyphRelic", T((0, 0, 0.012)) @ RX(90), size=0.025, seed=2)
    elif b == 3:  # Survey Lens
        ring_tube(P, 0.045, 0.008, mt, M=T((0, 0, 0.055)) @ RX(80))
        A.lathe(P, [(0.0, -0.004), (0.042, 0.0), (0.0, 0.004)], m_glass((0.8, 0.95, 1.0), "M_LensGlass"), seg=16, M=T((0, 0, 0.055)) @ RX(80), cap_bottom=False, cap_top=False)
        A.tube(P, [(0.0, 0, 0.012), (0.0, 0.0, -0.05)], 0.007, mt, seg=6) if False else A.box(P, (0.016, 0.016, 0.03), mt, center=(0, 0, 0.012))
    else:  # Watchtower Plate: engraved
        A.box(P, (0.2, 0.14, 0.012), mt, center=(0, 0, 0.006), bevel=0.004)
        glyph(P, (0.9, 0.75, 0.4), "M_GlyphWatch", T((0, 0, 0.012)) @ RX(90), size=0.04, seed=4)
        for x in (-0.085, 0.085):
            for y in (-0.055, 0.055):
                A.bead(P, (x, y, 0.012), 0.006, patina, seg=5)

def b_conductor(P, it, b):
    glow = A.mat("M_AnimaGlow", None, (0.2, 0.9, 0.85), 0.3, emit=(0.1, 0.9, 0.8), emit_strength=2.2)
    mt = m_metal(1)
    if b == 1:  # Oruvai Wick: coiled reed wick glowing at the tip
        pts = [Vector((0.05 * math.cos(t * 0.5), 0.05 * math.sin(t * 0.5), 0.012 + t * 0.006)) for t in [i * 0.4 for i in range(40)]]
        A.tube(P, pts, 0.008, m_bark(2), seg=5)
        A.bead(P, tuple(pts[-1]), 0.012, glow, seg=6)
    elif b == 2:  # Flow Baffle: perforated plate
        A.lathe(P, [(0.0, 0), (0.07, 0), (0.075, 0.012), (0.07, 0.02), (0.0, 0.02)], mt, seg=16, cap_bottom=False, cap_top=False)
        for k in range(6):
            a = k * 60
            A.lathe(P, [(0.0, 0.021), (0.011, 0.021)], glow, seg=8, M=T((0.042 * math.cos(math.radians(a)), 0.042 * math.sin(math.radians(a)), 0)), cap_bottom=False, cap_top=False)
    elif b == 3:  # Veyrite Regulator: valve body + wheel
        A.lathe(P, [(0.025, 0), (0.025, 0.14), (0.0, 0.14)], mt, seg=10, M=ROT_X90 @ T((0, 0, -0.07)))
        A.lathe(P, [(0.0, 0), (0.035, 0.0), (0.04, 0.03), (0.02, 0.06), (0.0, 0.06)], mt, seg=10, M=T((0, 0, 0.0)))
        ring_tube(P, 0.04, 0.006, A.mat("M_ValveWheel", None, (0.6, 0.25, 0.2), 0.5), M=T((0, 0, 0.09)))
        A.bead(P, (0.0, 0.0, 0.065), 0.012, glow, seg=6)
    else:  # Mist Condenser: glass bulb with glowing coil
        A.lathe(P, [(0.0, 0), (0.04, 0.0), (0.04, 0.02), (0.0, 0.02)], mt, seg=12)
        A.lathe(P, [(0.035, 0.02), (0.055, 0.07), (0.05, 0.12), (0.02, 0.15), (0.015, 0.17)], m_glass(), seg=12, cap_bottom=False, cap_top=False)
        A.tube(P, [Vector((0.025 * math.cos(t), 0.025 * math.sin(t), 0.03 + t * 0.006)) for t in [i * 0.5 for i in range(30)]], 0.004, glow, seg=4)

def b_carekit(P, it, b):
    if b in (1, 2):  # feed sacks with spill
        sack(P, m_cloth(b), h=0.18, r=0.08)
        fm = m_organic((0.9, 0.82, 0.4) if b == 1 else (1.0, 0.6, 0.25), f"M_Feed_B{b}")
        for k in range(7):
            A.bead(P, (0.1 + 0.02 * math.cos(k), 0.03 * math.sin(k * 2), 0.006), 0.009, fm, seg=5)
    elif b == 3:  # Trail Harness: strap loops with a buckle
        lea = m_leather(3)
        for k in range(2):
            ring_tube(P, 0.07 - k * 0.012, 0.009, lea, M=T((k * 0.02, 0, 0.012 + k * 0.018)) @ S(1, 0.7, 1))
        ring_tube(P, 0.02, 0.005, m_metal(2), M=T((0.07, 0, 0.02)) @ RY(90))
    else:  # Mist Comfort Kit: blanket roll + small bottle
        A.lathe(P, [(0.05, 0), (0.055, 0.02), (0.055, 0.2), (0.05, 0.22)], m_cloth(4), seg=12, M=ROT_X90 @ T((0, 0, -0.11)), jitter=0.04)
        tie_loop(P, -0.06, 0.06, 0.06, 0.0); tie_loop(P, 0.06, 0.06, 0.06, 0.0)
        bottle(P, m_glass(), m_liquid((0.75, 0.85, 1.0), "M_MistDraught", 0.6), cork_m(), h=0.1, r=0.025, shape="tall", M=T((0.0, -0.08, 0.0)))

def b_rune(P, it, b):
    sm = m_stone(b if b != 1 else 1)
    A.box(P, (0.14, 0.18, 0.03), sm, center=(0, 0, 0.015), bevel=0.01, uvscale=4)
    col = {1: (0.25, 0.95, 0.85), 2: (0.45, 0.75, 1.0), 3: (0.95, 0.65, 0.3), 4: (0.8, 0.6, 1.0)}[b]
    glyph(P, col, f"M_Glyph_B{b}", T((0, 0, 0.031)) @ RX(90), size=0.05, seed=b * 5)

def b_gem(P, it, b, kind=None):
    gm = m_gem(b, 0.8)
    kind = kind or {1: "heart", 2: "lens", 3: "edge", 4: "veil"}[b]
    M = T((0, 0, 0.0)) if kind != "edge" else T((0, 0, 0.02)) @ RY(80)
    cut_gem(P, gm, 0.05, kind, M=M)

def b_enh(P, it, b):
    i = it["id"]
    if i.startswith("GEM_"):
        kind = i.split("_")[-1].lower()
        b_gem(P, it, b, {"heart": "heart", "edge": "edge", "veil": "veil", "lens": "lens"}[kind])
        A.lathe(P, [(0.0, -0.004), (0.035, -0.004), (0.04, 0.0)], m_metal(b), seg=12, cap_bottom=False, cap_top=False) if kind in ("lens", "veil") else None
    elif i.startswith("RUNE_"):
        el = i.split("_")[-1]
        A.lathe(P, [(0.0, 0), (0.05, 0.0), (0.055, 0.008), (0.05, 0.016), (0.0, 0.016)], m_stone(b), seg=10, cap_bottom=False, cap_top=False)
        glyph(P, ELEMENT[el], f"M_Element_{el}", T((0, 0, 0.016)) @ RX(90), size=0.03, seed=sum(map(ord, el)))
    else:  # DECO
        kind = i.split("_", 2)[2]
        acc = m_accent(b)
        if kind == "TRAIL_BELL":
            A.lathe(P, [(0.0, 0.08), (0.012, 0.078), (0.02, 0.06), (0.028, 0.02), (0.036, 0.0), (0.03, 0.002), (0.0, 0.02)], m_metal(b), seg=12, cap_bottom=False, cap_top=False)
            A.tube(P, [(0, 0, 0.078), (0, 0, 0.13)], 0.003, A.ty_fiber(), seg=4); A.bead(P, (0, 0, 0.01), 0.008, A.ty_glow(), seg=6)
        elif kind == "RESCUE_CORD":
            for k in range(4):
                ring_tube(P, 0.06 - k * 0.004, 0.006, A.ty_fiber(), M=T((0, 0, 0.006 + k * 0.011)) @ RZ(k * 20))
            A.lathe(P, [(0.006, 0), (0.006, 0.06), (0.0, 0.065)], m_metal(b), seg=6, M=T((0.06, 0, 0.03)) @ RY(80))
        elif kind == "SURVEY_WING":
            for s_ in (1, -1):
                A.leaf(P, 0.12, 0.07, A.mat(f"M_Wing_B{b}", "T_Leaf2_Color", CRAFT[b]["accent"], 0.4, double=True, emit=tuple(c * 0.3 for c in CRAFT[b]["accent"]), emit_strength=0.8), M=T((0, 0, 0.02)) @ RZ(s_ * 35) @ RY(80), fold=0.15)
            A.bead(P, (0, 0, 0.02), 0.012, m_metal(b), seg=6)
        else:  # STEADY_GRIP: grip wrap
            A.lathe(P, [(0.02, 0), (0.02, 0.12), (0.0, 0.12)], m_leather(b), seg=10, M=ROT_X90 @ T((0, 0, -0.06)))
            A.helix_wrap(P, -0.05, 0.05, 0.02, 6, 0.004, acc, M=ROT_X90)

def b_boss(P, it, b):
    i = it["id"]
    if "TOKEN" in i:  # Working Claim: crest token
        mt = m_metal(b)
        A.lathe(P, [(0.0, 0), (0.06, 0.0), (0.066, 0.008), (0.06, 0.016), (0.0, 0.016)], mt, seg=6, cap_bottom=False, cap_top=False)
        glyph(P, METAL[b]["glow"], f"M_ClaimGlyph_B{b}", T((0, 0, 0.016)) @ RX(90), size=0.035, seed=b)
        A.dangle(P, (0.06, 0, 0.012), 0.06, None)
    else:  # Regional Working Component: crystal core in a metal cage
        crystal(P, m_gem(b, 1.5), 0.14, 0.03, M=T((0, 0, 0.0)))
        for k in range(4):
            a = k * 90 + 45
            A.tube(P, [(0.04 * math.cos(math.radians(a)), 0.04 * math.sin(math.radians(a)), 0.0), (0.045 * math.cos(math.radians(a)), 0.045 * math.sin(math.radians(a)), 0.07), (0.0, 0.0, 0.15)], 0.005, m_metal(b), seg=5)

def b_fiber(P, it, b):
    fm = A.mat(f"M_FiberSkein_B{b}", "T_Fiber_Color", tuple(min(1, c * 1.1) for c in CRAFT[b]["cloth"]), 0.9, normal="T_Fiber_Normal")
    pts = []
    for i in range(140):
        t = i / 139 * 2 * math.pi * 7
        pts.append(Vector((0.08 * math.cos(t / 7), 0.05 * math.sin(t / 7), 0.03)) + Vector((0.012 * math.cos(t), 0.012 * math.sin(t), 0.012 * math.sin(t * 0.5))))
    A.tube(P, pts, 0.007, fm, seg=5, uv_len=6)
    tie_loop(P, 0.0, 0.07, 0.02, 0.03, r=0.004, m=m_accent(b))

def b_cloth(P, it, b):
    cl = m_cloth(b); ac = m_accent(b)
    for k in range(3):
        A.box(P, (0.24, 0.17, 0.028), cl, center=(0.004 * k, 0.003 * k, 0.014 + k * 0.03), bevel=0.012, smooth=True, uvscale=4)
    A.box(P, (0.04, 0.18, 0.1), ac, center=(-0.04, 0, 0.045), bevel=0.004)

def b_leather(P, it, b):
    lea = m_leather(b)
    A.lathe(P, [(0.04, 0), (0.045, 0.01), (0.045, 0.22), (0.04, 0.23)], lea, seg=12, M=ROT_X90 @ T((0, 0, -0.115)), cap_bottom=A.mat(f"M_LeatherEdge_B{b}", "T_EndGrain_D", CRAFT[b]["leather"], 0.8), cap_top=A.mat(f"M_LeatherEdge_B{b}", "T_EndGrain_D", CRAFT[b]["leather"], 0.8))
    A.lens_shape(P, [(-0.11, 0), (0.11, 0), (0.11, 0.06), (-0.11, 0.06)], 0.003, 0.005, lea, M=T((0, -0.046, 0.04)) @ RX(-30))
    tie_loop(P, 0.0, 0.05, 0.05, 0.0, m=m_accent(b))

def b_arrows(P, it, b):
    sh = m_grain(b); hd = m_metal(b)
    fl = A.mat(f"M_Fletch_B{b}", "T_Leaf2_Color", CRAFT[b]["accent"], 0.5, double=True)
    tip = A.mat(f"M_ArrowCharge_B{b}", None, (0.6, 0.9, 1.0), 0.3, emit=(0.3, 0.7, 1.0), emit_strength=1.5)
    for k in range(5):
        a = k * 72; r = 0.012 * (k > 0)
        off = Vector((0, r * math.cos(math.radians(a)), 0.02 + r * math.sin(math.radians(a))))
        A.tube(P, [off + Vector((-0.24, 0, 0)), off + Vector((0.22, 0, 0))], 0.004, sh, seg=5)
        A.lens_shape(P, [(-0.012, 0), (0.012, 0), (0.0, 0.04)], 0.002, 0.007, hd, M=T(off + Vector((0.22, 0, 0))) @ RY(90) @ RZ(a))
        A.bead(P, tuple(off + Vector((0.235, 0, 0))), 0.005, tip, seg=4)
        for f_ in range(2):
            A.leaf(P, 0.06, 0.025, fl, M=T(off + Vector((-0.24, 0, 0))) @ RX(a + f_ * 180) @ RY(90) @ RX(10), fold=0.0, tip_curl=0.0)
    tie_loop(P, -0.05, 0.022, 0.022, 0.02, r=0.004)

# dispatch by canon category (and band for a few)
BUILD = {
    "timber": b_timber, "ore": b_ore, "metal": b_stock, "fish": b_fish, "herb": b_herb,
    "produce": b_produce, "seed": lambda P, it, b: b_produce(P, it, b, seed_mode=True),
    "hide": b_hide, "rough gem": lambda P, it, b: b_ore(P, it, b, rough_gem=True), "gem": b_gem,
    "fuel": b_fuel, "relic": b_relic, "conductor": b_conductor, "care kit": b_carekit, "rune": b_rune,
    "meal": b_meal, "brew": b_brew, "assembly": b_assembly, "boss claim": b_boss, "upgrade component": b_boss,
    "fiber": b_fiber, "cloth": b_cloth, "leather": b_leather, "special ammunition": b_arrows,
    "stone": b_stone, "clay": b_clay, "sand": b_sand, "protein": b_protein, "board": b_board, "grip": b_grip,
    "forged blank": b_blank, "plate": b_plate, "fastening": b_fitting, "ceramic": b_ceramic, "glass": b_glass,
    "vessel": b_vessel, "extract": b_extract, "ink": b_ink, "enhancement": b_enh,
}

# ---------------------------------------------------------------- run
CAT = json.load(open(os.path.join(OUT, "..", "..", "data", "campaign", "catalog", "items_campaign.json"), encoding="utf-8"))
items = [i for i in CAT["items"] if i["category"] == "materials" and i["material_band"] <= 4 and i["canon_category"] != "building"]
cam = A.icon_setup(512)
os.makedirs(RAW, exist_ok=True)
REPORT = {}
for it in items:
    if ONLY and it["id"] not in ONLY: continue
    if BANDS and it["material_band"] not in BANDS: continue
    cc = it["canon_category"]; b = it["material_band"]
    if cc not in BUILD:
        print("WARN no builder", it["id"], cc); continue
    P = A.Part("PRP_" + it["id"])
    BUILD[cc](P, it, b)
    ob = P.to_object()
    coll = A.collection(it["id"], ROOTC)
    ob = A.finish([ob], "PRP_" + it["id"], coll, origin="feet")
    tris = A.tri_count(ob)
    A.export_gltf(ob, os.path.join(OUT, "materials", "PRP_" + it["id"] + ".gltf"), "../_textures")
    A.icon_render(ob, cam, os.path.join(RAW, it["id"] + ".png"))
    coll.hide_render = True
    REPORT[it["id"]] = {"name": it["name"], "band": b, "canon_category": cc, "tris": tris,
                        "dims_m": [round(x, 3) for x in ob.dimensions], "materials": [m.name for m in ob.data.materials]}
    print("ITEM", it["id"], tris, REPORT[it["id"]]["dims_m"])

os.makedirs(os.path.dirname(SRC), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=SRC, relative_remap=True)
rp = os.path.join(os.path.dirname(SRC), "report_materials.json")
old = json.load(open(rp)) if os.path.exists(rp) else {}
old.update(REPORT); json.dump(old, open(rp, "w"), indent=1)
print("GEN_MATERIALS_DONE", len(REPORT))
