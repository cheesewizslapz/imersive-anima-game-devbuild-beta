"""Art track 1-40, family 2: profession tools, 12 canon families x material bands 1-4 (TOOL_01..04_*).
Style benchmark: Tyler's woodland hatchet/pickaxe (dark gnarled haft, fibre lashings, creeping vine with leaves,
bead dangle with a teal glow bead, Anima veins in the working head). Proportions follow his set (hatchet ~0.9 m).
Axis rule PROVISIONAL (OQ 20, oq20-provisional-1): origin = Grip_Main (main-hand grip centre); Blender +Z up the haft
(Godot +Y); Blender -Y toward the edge/working face (Godot +Z). Marker empties are parented directly to the item root.
Run through pipeline.py tools [ids|band:n].
"""
import bpy, sys, os, math, json, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_lib as A
from palette import *
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]; SRC = argv[1]
FILTER = argv[2] if len(argv) > 2 else ""
RAW = argv[3] if len(argv) > 3 else os.path.join(os.path.dirname(SRC), "_icon_raw")
ONLY = set(FILTER.split(",")) if FILTER and not FILTER.startswith("band:") else None
BANDS = set(int(x) for x in FILTER[5:].split(",")) if FILTER.startswith("band:") else None

A.reset_scene()
ROOTC = A.collection("Tools_1_40")
T = Matrix.Translation
def RZ(d): return Matrix.Rotation(math.radians(d), 4, "Z")
def RX(d): return Matrix.Rotation(math.radians(d), 4, "X")
def RY(d): return Matrix.Rotation(math.radians(d), 4, "Y")
def S(x, y, z): return Matrix.Diagonal((x, y, z, 1.0))

HAFT_TINT = {1: (0.55, 0.5, 0.48), 2: (0.5, 0.55, 0.42), 3: (0.36, 0.3, 0.28), 4: (0.66, 0.68, 0.74)}
def m_haft(b): return A.mat(f"M_ToolHaft_B{b}", "T_Bark_Color", HAFT_TINT[b], 0.9)
def m_head(b):
    mm = METAL[b]
    return A.mat(f"M_ToolHead_{mm['name']}", "T_Metal_D", mm["metal"], 0.35, metal=0.45, normal="T_Metal_N", nstrength=0.5,
                 emit_tex="T_AnimaVein_E", emit_strength=0.9 + 0.35 * b)
def m_edge(b):  # bright honed edge strip
    mm = METAL[b]; c = tuple(min(1.0, x * 1.6 + 0.15) for x in mm["metal"])
    return A.mat(f"M_ToolEdge_{mm['name']}", "T_Metal_D", c, 0.25, metal=0.6)

def gnarled_haft(P, b, z0, z1, r, seed=0, vine=True, lash=((-0.07, 0.07),), dangle_at=None, knots=1):
    """Tyler-style haft: slightly bent, uneven radius, knot, fibre lashings, creeping vine with small leaves."""
    rnd = random.Random(seed * 13 + b)
    n = 12; pts = []; rad = []
    for i in range(n + 1):
        t = i / n; z = z0 + (z1 - z0) * t
        pts.append(Vector((0.006 * math.sin(t * 5 + seed), 0.005 * math.cos(t * 4 + seed), z)))
        rad.append(r * (1.12 if i in (0, n) else 1.0) * (1 + rnd.uniform(-0.06, 0.06)))
    A.tube(P, pts, rad, m_haft(b), seg=8, uv_len=2.0)
    for k in range(knots):
        z = z0 + (z1 - z0) * rnd.uniform(0.35, 0.6)
        A.bead(P, (r * 0.8, 0.0, z), r * 0.55, m_haft(b), seg=6)
    for (a, c) in lash:
        A.helix_wrap(P, a, c, r * 1.02, max(3, (c - a) / 0.016), 0.0055, A.ty_fiber(), seg=5, steps_per_turn=10)
    if vine:
        vp = []
        for i in range(28):
            t = i / 27; z = z0 + 0.08 + (z1 - z0 - 0.2) * t
            a = t * 2.6 * 2 * math.pi + seed
            vp.append(Vector((math.cos(a) * r * 1.15, math.sin(a) * r * 1.15, z)))
        A.tube(P, vp, 0.0035, A.ty_vine(), seg=4)
        for k in range(5):
            p = vp[3 + k * 5]; a = math.atan2(p.y, p.x)
            A.leaf(P, 0.04, 0.022, A.ty_leaf(), M=T(p) @ RZ(math.degrees(a) - 90) @ RX(-60), fold=0.3, tip_curl=0.2)
    if dangle_at is not None:
        A.dangle(P, dangle_at, 0.09, None)

# ------------------------------------------------------------------ heads per family
def t_axe(P, b):
    gnarled_haft(P, b, -0.16, 0.66, 0.02, seed=1, lash=((-0.08, 0.08), (0.46, 0.6)), dangle_at=(0.022, 0, -0.1))
    hz = 0.53
    outlines = {
        1: [(0.0, -0.06), (-0.07, -0.08), (-0.17, -0.11), (-0.2, 0.0), (-0.17, 0.1), (-0.07, 0.08), (0.0, 0.06)],
        2: [(0.0, -0.05), (-0.08, -0.06), (-0.16, -0.13), (-0.21, -0.02), (-0.2, 0.08), (-0.12, 0.1), (0.0, 0.05)],
        3: [(0.0, -0.06), (-0.06, -0.08), (-0.12, -0.17), (-0.22, -0.12), (-0.21, 0.07), (-0.1, 0.09), (0.0, 0.06)],
        4: [(0.0, -0.05), (-0.09, -0.04), (-0.2, -0.15), (-0.2, -0.03), (-0.23, 0.08), (-0.16, 0.14), (-0.08, 0.06), (0.0, 0.05)],
    }[b]
    A.lens_shape(P, outlines, 0.004, 0.034, m_head(b), M=T((0, 0, hz)) @ RZ(90), inner=0.5)
    # honed edge strip along the cutting side
    ed = [p for p in outlines if p[0] <= -0.15]
    A.tube(P, [Vector((0, x * 1.005, hz + z)) for x, z in ed], 0.0035, m_edge(b), seg=4)
    # back poll / socket collar
    A.lathe(P, [(0.027, -0.05), (0.03, -0.03), (0.03, 0.04), (0.026, 0.06)], m_head(b), seg=8, M=T((0, 0, hz)))
    if b >= 3:
        A.lathe(P, [(0.02, 0), (0.012, 0.04), (0.0, 0.06)], m_head(b), seg=5, M=T((0, 0.028, hz)) @ RX(-90), smooth=False)
    return {"Edge": (0, -0.2, hz), "Trail_Start": (0, -0.12, hz), "Trail_End": (0, -0.21, hz), "Head_Top": (0, 0, 0.66), "Butt": (0, 0, -0.16)}

def t_pick(P, b):
    gnarled_haft(P, b, -0.18, 0.72, 0.021, seed=2, lash=((-0.08, 0.08), (0.52, 0.66)), dangle_at=(0.023, 0, -0.12))
    hz = 0.6
    reach = {1: 0.24, 2: 0.26, 3: 0.25, 4: 0.28}[b]
    for side, ln in ((-1, reach), (1, reach * (0.75 if b != 4 else 1.0))):
        pts = []; rad = []
        for i in range(9):
            t = i / 8
            pts.append(Vector((0, side * ln * t, hz + 0.03 - 0.1 * t * t)))
            rad.append(0.028 * (1 - t) ** 0.8 + 0.003)
        A.tube(P, pts, rad, m_head(b), seg=6)
    A.lathe(P, [(0.03, -0.05), (0.034, -0.03), (0.034, 0.05), (0.029, 0.07)], m_head(b), seg=8, M=T((0, 0, hz)))
    if b in (2, 4):  # spurs along the top
        for k in range(3):
            A.lathe(P, [(0.008, 0), (0.0, 0.035)], m_edge(b), seg=4, M=T((0, -0.04 - k * 0.05, hz + 0.05 - k * 0.012)) @ RX(15), smooth=False)
    return {"Tip": (0, -reach, hz - 0.07), "Trail_Start": (0, -reach * 0.6, hz), "Trail_End": (0, -reach, hz - 0.07), "Head_Top": (0, 0, 0.72), "Butt": (0, 0, -0.18)}

def t_rod(P, b):
    L = 1.75
    pts = [Vector((0, 0, -0.32 + (L + 0.32) * i / 14)) + Vector((0, 0.03 * (i / 14) ** 3, 0)) for i in range(15)]
    rad = [0.018 * (1 - i / 14) + 0.003 for i in range(15)]
    A.tube(P, pts, rad, m_haft(b), seg=6, uv_len=2.0)
    A.helix_wrap(P, -0.28, 0.1, 0.019, 22, 0.005, A.ty_fiber(), seg=4, steps_per_turn=8)
    for z in (0.5, 0.9, 1.25, 1.55):  # line guides hanging down (-Y side = working side per table: reel/guides hang down)
        i = min(14, int((z + 0.32) / (L + 0.32) * 14))
        A.lathe(P, [(0.0, 0), (0.0, 0)], m_head(b), seg=3) if False else None
        Mg = T((0, -0.02, z)) @ RX(90)
        ring = [Mg @ Vector((0.008 * math.cos(a / 8 * 6.283), 0.008 * math.sin(a / 8 * 6.283), 0)) for a in range(9)]
        A.tube(P, ring, 0.0018, m_head(b), seg=3)
    # reel under the grip (hangs toward -Y)
    A.lathe(P, [(0.0, -0.016), (0.035, -0.016), (0.038, -0.012), (0.038, 0.012), (0.035, 0.016), (0.0, 0.016)], m_head(b), seg=14, M=T((0, -0.05, 0.04)) @ RY(90))
    A.box(P, (0.01, 0.04, 0.02), m_head(b), center=(0, -0.025, 0.04))
    A.tube(P, [(0.018, -0.05, 0.04), (0.04, -0.05, 0.04), (0.04, -0.065, 0.055)], 0.003, m_edge(b), seg=4)
    # line + bobber (a native glow float)
    tip = pts[-1]
    A.tube(P, [tip, tip + Vector((0, -0.05, -0.25))], 0.0008, A.ty_fiber(), seg=3)
    A.bead(P, tuple(tip + Vector((0, -0.05, -0.27))), 0.016, A.ty_glow(), seg=8)
    A.dangle(P, (0.02, 0.0, -0.3), 0.08, None)
    return {"Tip": tuple(tip), "Reel_Handle": (0.04, -0.065, 0.055), "Head_Top": tuple(tip), "Butt": (0, 0, -0.32)}

def t_knife(P, b):
    gnarled_haft(P, b, -0.07, 0.07, 0.016, seed=3, vine=False, lash=((-0.05, 0.05),))
    A.lathe(P, [(0.022, 0), (0.024, 0.008), (0.018, 0.016)], m_head(b), seg=8, M=T((0, 0, 0.068)))
    outline = [(0.008, 0.0), (0.008, 0.14), (0.0, 0.17), (-0.01, 0.16), (-0.03, 0.11), (-0.032, 0.02), (-0.02, 0.0)]
    if b == 3: outline = [(0.008, 0.0), (0.01, 0.12), (0.0, 0.18), (-0.02, 0.15), (-0.036, 0.09), (-0.03, 0.0)]
    if b == 4: outline = [(0.008, 0.0), (0.004, 0.1), (0.012, 0.15), (-0.004, 0.18), (-0.024, 0.13), (-0.034, 0.05), (-0.022, 0.0)]
    A.lens_shape(P, outline, 0.002, 0.007, m_head(b), M=T((0, 0, 0.08)) @ RZ(90), inner=0.55)
    A.dangle(P, (0.0, 0, -0.07), 0.06, None)
    return {"Edge_Mid": (0, -0.03, 0.16), "Tip": (0, -0.0, 0.25), "Butt": (0, 0, -0.07)}

def t_shears(P, b):
    hm = m_haft(b)
    for side in (1, -1):  # two handles (wood with fibre wrap) and crossing blades
        A.tube(P, [(side * 0.016, 0, -0.08), (side * 0.012, 0, 0.0), (side * 0.004, 0, 0.06)], [0.012, 0.011, 0.009], hm, seg=6)
        A.helix_wrap(P, -0.06, -0.0, 0.011, 4, 0.004, A.ty_fiber(), seg=4, steps_per_turn=8, center=(side * 0.014, 0))
        bl = [(0.0, 0.0), (0.012, 0.0), (0.006 * side, 0.09), (-0.004 * side, 0.12), (-0.01, 0.05)]
        A.lens_shape(P, bl, 0.0015, 0.005, m_head(b) if side > 0 else m_edge(b), M=T((side * 0.002, side * 0.003, 0.06)) @ RY(side * 8) @ RZ(90))
    A.lathe(P, [(0.0, -0.008), (0.009, -0.008), (0.009, 0.008), (0.0, 0.008)], m_edge(b), seg=8, M=T((0, 0, 0.068)) @ RY(90))
    A.tube(P, [(0.012, 0, -0.03), (0.0, 0, -0.045), (-0.012, 0, -0.03)], 0.0025, m_edge(b), seg=4)  # spring
    A.dangle(P, (0.0, 0, -0.085), 0.05, None)
    return {"Cut_Point": (0, -0.004, 0.09), "Tip": (0, 0, 0.18), "Butt": (0, 0, -0.08)}

def t_brush(P, b):
    gnarled_haft(P, b, -0.08, 0.13, 0.012, seed=4, vine=False, lash=((-0.04, 0.03),))
    A.box(P, (0.06, 0.016, 0.03), m_head(b), center=(0, 0, 0.14), bevel=0.003)
    bm = A.mat(f"M_Bristle_B{b}", "T_Fiber_Color", (0.95, 0.85, 0.6), 0.9)
    A.lens_shape(P, [(-0.03, 0), (0.03, 0), (0.034, 0.05), (-0.034, 0.05)], 0.012, 0.016, bm, M=T((0, 0, 0.155)) @ RX(0), inner=0.8)
    A.dangle(P, (0.0, 0, -0.08), 0.05, None)
    return {"Bristle_Tip": (0, 0, 0.205), "Butt": (0, 0, -0.08)}

def t_gauge(P, b):
    # grip on the dial body; +Z (Blender) toward the threaded connector; dial face toward -Y
    A.lathe(P, [(0.0, -0.018), (0.04, -0.018), (0.045, -0.012), (0.045, 0.012), (0.04, 0.018), (0.0, 0.018)], m_head(b), seg=16, M=RX(90))
    face = A.mat("M_GaugeFace", "T_Ceramic_D", (0.95, 0.92, 0.82), 0.6)
    A.lathe(P, [(0.0, 0.0), (0.037, 0.0)], face, seg=16, M=T((0, -0.0185, 0)) @ RX(90), cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.0, 0.0), (0.037, 0.0)], m_glass(), seg=16, M=T((0, -0.024, 0)) @ RX(90), cap_bottom=False, cap_top=False)
    A.lens_shape(P, [(-0.002, 0), (0.002, 0), (0.0, 0.03)], 0.001, 0.002, A.ty_glow(), M=T((0, -0.02, 0)) @ RY(30))
    for k in range(8):
        a = math.radians(-135 + k * 270 / 7)
        A.box(P, (0.003, 0.002, 0.008), A.mat("M_Ink", None, (0.05, 0.05, 0.06), 0.5), center=(0.03 * math.sin(a), -0.019, 0.03 * math.cos(a)))
    A.lathe(P, [(0.01, 0.04), (0.012, 0.05), (0.012, 0.075), (0.008, 0.08)], m_edge(b), seg=8)
    A.lathe(P, [(0.006, 0.0), (0.008, 0.04)], m_head(b), seg=6, cap_bottom=False)
    A.dangle(P, (0.045, 0, 0.0), 0.05, None)
    return {"Tip": (0, 0, 0.08), "Face_Centre": (0, -0.024, 0)}

def t_trowel(P, b):
    gnarled_haft(P, b, -0.07, 0.07, 0.016, seed=5, vine=False, lash=((-0.05, 0.05),))
    A.tube(P, [(0, 0, 0.07), (0, 0.0, 0.1), (0, -0.01, 0.12)], 0.006, m_head(b), seg=6)
    bl = {1: [(-0.035, 0), (0.035, 0), (0.04, 0.07), (0.0, 0.14), (-0.04, 0.07)],
          2: [(-0.03, 0), (0.03, 0), (0.036, 0.1), (0.0, 0.15), (-0.036, 0.1)],
          3: [(-0.04, 0), (0.04, 0), (0.04, 0.09), (0.02, 0.13), (0.0, 0.11), (-0.02, 0.13), (-0.04, 0.09)],
          4: [(-0.032, 0), (0.032, 0), (0.045, 0.08), (0.0, 0.16), (-0.045, 0.08)]}[b]
    A.lens_shape(P, bl, 0.002, 0.006, m_head(b), M=T((0, -0.01, 0.115)) @ RX(-12), inner=0.6)
    A.dangle(P, (0.0, 0, -0.07), 0.05, None)
    return {"Tip": (0, -0.04, 0.26), "Butt": (0, 0, -0.07)}

def t_firekit(P, b):
    # main: ferro rod with antler/wood handle; off: striker on a cord (child node Off_Striker)
    gnarled_haft(P, b, -0.05, 0.04, 0.014, seed=6, vine=False, lash=((-0.03, 0.03),))
    rodm = A.mat(f"M_Ferro_B{b}", "T_Metal_D", (0.3, 0.3, 0.32), 0.6, metal=0.3)
    A.lathe(P, [(0.007, 0.04), (0.007, 0.18), (0.0, 0.185)], rodm, seg=8)
    A.bead(P, (0, 0, 0.19), 0.006, A.mat("M_Spark", None, (1.0, 0.6, 0.2), 0.4, emit=(1.0, 0.5, 0.1), emit_strength=2.0), seg=5)
    A.tube(P, [(0, 0.014, -0.04), (0.04, 0.03, -0.08), (0.08, 0.02, -0.05)], 0.002, A.ty_fiber(), seg=3)
    return {"Spark_Point": (0, 0, 0.185), "Butt": (0, 0, -0.05)}

def off_striker(P, b):
    A.lens_shape(P, [(-0.03, 0), (0.03, 0), (0.035, 0.03), (-0.035, 0.03)], 0.002, 0.005, m_head(b), M=RZ(90) @ T((0, 0, -0.015)))
    A.helix_wrap(P, -0.012, 0.012, 0.006, 3, 0.003, A.ty_fiber(), seg=4, steps_per_turn=8, M=RY(90))
    return {"Grip_Off": (0, 0, 0), "Edge": (0, -0.035, 0)}

def t_cookkit(P, b):
    # main: pan, handle grip at origin, +Z toward pan centre, cooking surface facing -Y
    gnarled_haft(P, b, -0.06, 0.08, 0.014, seed=7, vine=False, lash=((-0.04, 0.04),))
    pm = A.mat(f"M_Pan_{METAL[b]['name']}", "T_Metal_D", tuple(c * 0.35 for c in METAL[b]["metal"]), 0.55, metal=0.3)
    A.lathe(P, [(0.0, 0.0), (0.095, 0.0), (0.11, 0.03), (0.105, 0.032), (0.088, 0.006), (0.0, 0.006)], pm, seg=18, M=T((0, 0, 0.19)) @ RX(90))
    A.tube(P, [(0, 0, 0.07), (0, 0.0, 0.09)], 0.008, pm, seg=6)
    return {"Pan_Centre": (0, -0.006, 0.19), "Butt": (0, 0, -0.06)}

def off_ladle(P, b):
    gnarled_haft(P, b, -0.08, 0.12, 0.007, seed=8, vine=False, lash=())
    A.lathe(P, [(0.0, 0.0), (0.035, 0.012), (0.04, 0.03), (0.036, 0.032), (0.0, 0.016)], m_grain(b), seg=10, M=T((0, -0.02, 0.15)) @ RX(110))
    return {"Grip_Off": (0, 0, 0), "Tip": (0, -0.03, 0.16)}

def t_lapidary(P, b):
    # main: loupe, origin at the finger loop, +Z toward the lens, viewing axis along -Y
    lm = m_head(b)
    A.tube(P, [Vector((0.012 * math.cos(a / 10 * 6.283), 0, 0.012 * math.sin(a / 10 * 6.283))) for a in range(11)], 0.0035, lm, seg=4)
    A.lathe(P, [(0.017, -0.008), (0.02, -0.006), (0.02, 0.006), (0.017, 0.008)], lm, seg=12, M=T((0, 0, 0.035)) @ RX(90), cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.0, -0.004), (0.017, 0.0), (0.0, 0.004)], m_glass((0.85, 0.95, 1.0), "M_LoupeGlass"), seg=12, M=T((0, 0, 0.035)) @ RX(90), cap_bottom=False, cap_top=False)
    A.tube(P, [(0, 0, 0.012), (0, 0, 0.017)], 0.004, lm, seg=4)
    A.dangle(P, (0.0, 0, -0.012), 0.05, None)
    return {"Lens": (0, -0.006, 0.035)}

def off_dop(P, b):
    A.lathe(P, [(0.005, -0.06), (0.006, 0.0), (0.004, 0.03), (0.0, 0.032)], m_grain(b), seg=6)
    A.lathe(P, [(0.0, 0.03), (0.007, 0.036), (0.0, 0.045)], m_gem(b, 1.0), seg=6, smooth=False)
    return {"Grip_Off": (0, 0, 0), "Tip": (0, 0, 0.045)}

def t_inscription(P, b):
    # main: stylus brush, origin at the fingertip grip point, +Z toward the nib
    gnarled_haft(P, b, -0.11, 0.05, 0.006, seed=9, vine=True, lash=((-0.02, 0.02),))
    A.lathe(P, [(0.006, 0.05), (0.004, 0.075), (0.0, 0.095)], m_head(b), seg=6, smooth=False)
    A.leaf(P, 0.05, 0.02, A.ty_leaf(), M=T((0, 0, -0.11)) @ RX(180), fold=0.2)
    return {"Nib": (0, 0, 0.095), "Butt": (0, 0, -0.11)}

def off_inkpot(P, b):
    cm = m_clay(b, True)
    A.lathe(P, [(0.0, -0.02), (0.03, -0.02), (0.034, 0.005), (0.018, 0.02), (0.02, 0.026), (0.0, 0.02)], cm, seg=12)
    return {"Grip_Off": (0, 0, 0)}

FAMILY = {"AXE": (t_axe, None, "one_hand", "Woodcutting"), "PICK": (t_pick, None, "one_hand", "Mining"),
          "FISHING_ROD": (t_rod, None, "two_hand", "Fishing"), "FIELD_KNIFE": (t_knife, None, "one_hand", "Crafting, Hunting"),
          "FORAGE_SHEARS": (t_shears, None, "one_hand", "Foraging"), "SURVEY_BRUSH": (t_brush, None, "one_hand", "Relic Recovery"),
          "TENDING_GAUGE": (t_gauge, None, "one_hand", "Anima Tending"), "FARMING_TROWEL": (t_trowel, None, "one_hand", "Farming"),
          "FIRE_KIT": (t_firekit, off_striker, "one_hand", "Smithing, Firemaking"), "COOKING_KIT": (t_cookkit, off_ladle, "one_hand", "Cooking, Alchemy"),
          "LAPIDARY_KIT": (t_lapidary, off_dop, "one_hand", "Gemcutting"), "INSCRIPTION_KIT": (t_inscription, off_inkpot, "one_hand", "Runecraft")}

def to_godot(p):  # Blender (x, y, z) -> glTF/Godot (x, z, -y)
    return [round(p[0], 4), round(p[2], 4), round(-p[1], 4)]

CAT = json.load(open(os.path.join(OUT, "..", "..", "data", "campaign", "catalog", "items_campaign.json"), encoding="utf-8"))
items = [i for i in CAT["items"] if i.get("canon_category") == "tool" and i["material_band"] <= 4]
cam = A.icon_setup(512)
os.makedirs(RAW, exist_ok=True)
REPORT = {}; MARK = []
for it in items:
    if ONLY and it["id"] not in ONLY: continue
    b = it["material_band"]
    if BANDS and b not in BANDS: continue
    fam = it["id"].split("_", 2)[2]
    mainf, offf, hold, skills = FAMILY[fam]
    P = A.Part("PRP_" + it["id"])
    marks = mainf(P, b)
    ob = P.to_object()
    coll = A.collection(it["id"], ROOTC)
    marks = dict(marks); marks["Grip_Main"] = (0, 0, 0)
    ob = A.finish([ob], "PRP_" + it["id"], coll, origin="keep", markers=marks)
    child_rec = None
    if offf:
        P2 = A.Part("Off_" + fam.title().replace("_", ""))
        cm = offf(P2, b)
        ob2 = P2.to_object(coll)
        off_pos = {"FIRE_KIT": (0.09, 0.02, -0.06), "COOKING_KIT": (0.16, 0.0, 0.0), "LAPIDARY_KIT": (0.07, 0, 0.0), "INSCRIPTION_KIT": (0.08, 0, -0.05)}[fam]
        ob2.parent = ob; ob2.location = off_pos
        for mk, pos in cm.items():
            e = bpy.data.objects.new(mk + "_" + ("Off" if mk != "Grip_Off" else "")[:3] if False else mk, None)
            e.parent = ob; e.location = Vector(pos) + Vector(off_pos); coll.objects.link(e)
            e.name = mk if mk == "Grip_Off" else mk + "_Off"
        child_rec = {"node_name": ob2.name, "offset_m_godot": to_godot(off_pos),
                     "markers": [{"name": (mk if mk == "Grip_Off" else mk + "_Off"), "position_m": to_godot(Vector(pos) + Vector(off_pos))} for mk, pos in cm.items()]}
    tris = A.tri_count(ob) + (A.tri_count(ob2) if offf else 0)
    dotted = [c.name for c in ob.children if "." in c.name]
    if dotted:
        raise RuntimeError(f"marker names not clean for {it['id']}: {dotted}")
    A.export_gltf(ob, os.path.join(OUT, "tools", "PRP_" + it["id"] + ".gltf"), "../_textures")
    # icon: classic diagonal presentation (rotate a copy of the transform only for the render)
    if fam in ("AXE", "PICK", "FIELD_KNIFE", "FORAGE_SHEARS", "FISHING_ROD"):  # edge toward -Y: show the profile from +X
        ob.rotation_euler = (math.radians(40 if fam != "FISHING_ROD" else 45), 0, 0)
        A.icon_render(ob, cam, os.path.join(RAW, it["id"] + ".png"), az=95, el=10, margin=1.1)
    else:  # working face toward -Y: show the face
        ob.rotation_euler = (0, math.radians(-38), 0)
        A.icon_render(ob, cam, os.path.join(RAW, it["id"] + ".png"), az=-12, el=10, margin=1.12)
    ob.rotation_euler = (0, 0, 0)
    coll.hide_render = True
    # Blender names are scene-unique: once exported, give this item's markers and off-part unique names so the next
    # item's markers get the exact spec names (no '.001' suffix; the format forbids dots).
    for c in list(ob.children):
        c.name = c.name.split(".")[0] + "__" + it["id"]
    bad = [c.name for c in ob.children if "." in c.name]
    dims = [round(x, 3) for x in ob.dimensions]
    REPORT[it["id"]] = {"name": it["name"], "band": b, "family": fam, "tris": tris, "dims_m": dims, "hold_class": hold, "skills": skills}
    MARK.append({"item_id": it["id"], "kind": "tool", "form": fam.lower(), "hold_class": hold, "hand": "main",
                 "asset": {"path": f"res://assets/art/tools/PRP_{it['id']}.gltf", "frame": "rule"},
                 "markers": [{"name": k, "position_m": to_godot(v), "source": "authored"} for k, v in marks.items()],
                 "off_part": child_rec, "status": "untested"})
    print("ITEM", it["id"], tris, dims)

json.dump({"format": "anima.item_markers", "format_version": "0.1.0", "status": "untested",
           "axis_rule": {"id": "oq20-provisional-1", "origin": "Grip_Main", "up_axis": "+Y", "edge_axis": "+Z", "status": "PROVISIONAL (OQ 20)"},
           "units": {"length": "m", "angle": "deg"},
           "notes": ["Written by the art track generator gen_tools.py from the Blender marker empties (positions converted to the glTF/Godot frame).",
                     "Kits carry an off-hand part as a child mesh node named Off_<Family> with a Grip_Off marker; per the socket spec the off hand is an IK/validator target, not parented.",
                     "Not schema-validated against docs/specs/data/weapon-socket-format.schema.json yet; dimensions/display_scale/validator blocks are omitted."],
           "items": MARK}, open(os.path.join(OUT, "tools", "item_markers_tools_partial.json" if (ONLY or BANDS) else "item_markers_tools.json"), "w"), indent=1)
os.makedirs(os.path.dirname(SRC), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=SRC, relative_remap=True)
rp = os.path.join(os.path.dirname(SRC), "report_tools.json")
old = json.load(open(rp)) if os.path.exists(rp) else {}
old.update(REPORT); json.dump(old, open(rp, "w"), indent=1)
print("GEN_TOOLS_DONE", len(REPORT))
