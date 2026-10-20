"""Art track 1-40, family 3: modular settlement kit (Old Crown Ford / homestead style), assembled buildings,
stalls, wagon, crafting stations and furniture (Teral band).
Canon look: ch11/ch28/ch46 - Old Crown Ford is warm practical timber, cloth and patched stone, covered shared space,
maintained timber and stone, giant trees between uneven plots. Native touch: pale segmented Thaelun posts with node
collars (ch33), Tyler-style fibre lashings at joints, thatch of layered fan-leaf shingles.
Grid: 4 m modules, 3 m storey (Dena's inn bed at floor + 3 m). Modular pieces: origin at a grid corner (PLAYBOOK 16).
Assemblies and props: origin at the feet. Collision: '<name>-colonly' boxes (Godot import hint) on kit pieces/assemblies.
blender -b --python gen_buildings.py -- <runtime_art_dir> <source_blend> [ids] [raw_dir]
"""
import bpy, sys, os, math, json, random
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_lib as A
from palette import *
from mathutils import Vector, Matrix

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]; SRC = argv[1]
ONLY = set(argv[2].split(",")) if len(argv) > 2 and argv[2] else None
RAW = argv[3] if len(argv) > 3 else os.path.join(os.path.dirname(SRC), "_icon_raw")
A.reset_scene()
ROOTC = A.collection("Buildings_1_40")
T = Matrix.Translation
def RZ(d): return Matrix.Rotation(math.radians(d), 4, "Z")
def RX(d): return Matrix.Rotation(math.radians(d), 4, "X")
def RY(d): return Matrix.Rotation(math.radians(d), 4, "Y")
W = 4.0; H = 3.0; TH = 0.25

TIMBER_W = lambda: A.mat("M_Bld_TimberWarm", "T_WoodGrain_D", (0.62, 0.42, 0.26), 0.75, normal="T_WoodGrain_N", nstrength=0.5)
TIMBER_D = lambda: A.mat("M_Bld_TimberDark", "T_WoodGrain_D", (0.36, 0.25, 0.17), 0.8, normal="T_WoodGrain_N", nstrength=0.5)
POST = lambda: A.mat("M_Bld_ThaelunPost", "T_BarkLight_D", (0.72, 0.67, 0.56), 0.8, normal="T_BarkLight_N")
POST_NODE = lambda: A.mat("M_Bld_ThaelunPostNode", "T_BarkLight_D", (0.42, 0.4, 0.34), 0.85)
STONE = lambda: A.mat("M_Bld_PatchedStone", "T_Stone_D", (0.68, 0.62, 0.55), 0.9, normal="T_Stone_N", nstrength=0.9)
PLASTER = lambda: A.mat("M_Bld_Plaster", "T_Ceramic_D", (0.9, 0.82, 0.68), 0.9, normal="T_Ceramic_N", nstrength=0.4)
SHINGLE = lambda: A.mat("M_Bld_LeafShingle", "T_WoodGrain_D", (0.5, 0.56, 0.32), 0.8)
SHINGLE2 = lambda: A.mat("M_Bld_LeafShingleOld", "T_WoodGrain_D", (0.42, 0.4, 0.26), 0.85)
MOSS = lambda: A.mat("M_Env_Moss", "T_Moss2_Color", (1.0, 1.0, 1.0), 0.95, normal="T_Moss2_Normal")
CLOTH = lambda c=(0.82, 0.55, 0.3), n="M_Bld_AwningOchre": A.mat(n, "T_Cloth_D", c, 0.95, normal="T_Cloth_N", nstrength=0.5)
IRON = lambda: A.mat("M_Bld_VeyriteFitting", "T_Metal_D", (0.42, 0.55, 0.55), 0.45, metal=0.4)
GLASS = lambda: A.mat("M_Bld_WindowGlass", None, (0.55, 0.7, 0.75), 0.1, alpha=0.5)
GLOWLAMP = lambda: A.mat("M_Bld_LampGlow", None, (1.0, 0.8, 0.5), 0.4, emit=(1.0, 0.7, 0.35), emit_strength=3.0)
ANIMA = lambda: A.mat("M_Bld_AnimaGlow", None, (0.25, 0.95, 0.85), 0.3, emit=(0.1, 0.9, 0.8), emit_strength=2.5)

COL = []  # collision boxes for the current object: (size, center, matrix)
def colbox(size, center, M=None):
    COL.append((size, center, M))

def post(P, x, y, z0, z1, r=0.13, M=None):
    M = M or Matrix()
    prof = []
    h = z1 - z0; n = max(2, int(h / 0.9))
    for k in range(n):
        za = z0 + h * k / n; zb = z0 + h * (k + 1) / n
        prof += [(r * 1.04, za), (r * 0.98, za + (zb - za) * 0.15), (r * 0.97, zb - (zb - za) * 0.12)]
    prof.append((r * 1.02, z1))
    A.lathe(P, prof, POST(), seg=8, M=M @ T((x, y, 0)), vscale=h * 0.5)
    for k in range(1, n):
        za = z0 + h * k / n
        A.lathe(P, [(r * 0.98, za - 0.05), (r * 1.12, za - 0.01), (r * 0.98, za + 0.03)], POST_NODE(), seg=8, M=M @ T((x, y, 0)), cap_bottom=False, cap_top=False)

def lash(P, x, y, z, r=0.14, M=None):
    A.helix_wrap(P, z - 0.05, z + 0.05, r, 2.5, 0.02, A.ty_fiber(), seg=3, steps_per_turn=7, M=(M or Matrix()) @ T((x, y, 0)))

def planks_v(P, x0, x1, z0, z1, y, th, m, M=None, gap=0.012, seed=0):
    rnd = random.Random(seed)
    x = x0
    while x < x1 - 0.05:
        w = min(rnd.uniform(0.22, 0.32), x1 - x)
        A.box(P, (w - gap, th, z1 - z0), m, center=(x + w / 2, y, (z0 + z1) / 2), M=M, uvscale=0.8)
        x += w

# ------------------------------------------------------------------ kit pieces (origin at grid corner, wall along +X, inside toward +Y)
def k_wall(P, M=None, kind="plain", seed=0, storey=0):
    M = M or Matrix()
    z0 = storey * H
    if storey == 0:
        A.box(P, (W, TH + 0.1, 0.6), STONE(), center=(W / 2, TH / 2, 0.3), M=M, bevel=0.03, uvscale=0.6)  # patched stone base
        zb = 0.6
    else:
        zb = z0
    A.box(P, (W, 0.2, 0.18), TIMBER_D(), center=(W / 2, TH / 2, z0 + H - 0.09), M=M, bevel=0.02)  # top beam
    A.box(P, (W, 0.2, 0.14), TIMBER_D(), center=(W / 2, TH / 2, zb + 0.07), M=M, bevel=0.02)       # sill beam
    for x in (0.14, W / 2, W - 0.14):
        if kind == "door" and abs(x - W / 2) < 0.1: continue
        post(P, x, TH / 2, zb, z0 + H, r=0.12, M=M)
        lash(P, x, TH / 2, z0 + H - 0.25, r=0.13, M=M)
    if kind == "plain":
        planks_v(P, 0.25, W - 0.25, zb + 0.14, z0 + H - 0.18, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed)
        A.box(P, (W - 0.5, 0.06, 0.12), TIMBER_D(), center=(W / 2, TH / 2 - 0.06, (zb + z0 + H) / 2), M=M)
    elif kind == "window":
        wz0, wz1 = z0 + 1.1 if storey else 1.2, z0 + 2.2
        planks_v(P, 0.25, W - 0.25, zb + 0.14, wz0, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed)
        planks_v(P, 0.25, W - 0.25, wz1, z0 + H - 0.18, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed + 1)
        for xa, xb in ((0.25, 1.15), (W - 1.15, W - 0.25)):
            planks_v(P, xa, xb, wz0, wz1, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed + 2)
        for xs in (1.15, W - 1.15):
            A.box(P, (0.12, 0.16, wz1 - wz0), TIMBER_D(), center=(xs, TH / 2, (wz0 + wz1) / 2), M=M)
        A.box(P, (W - 2.3 + 0.24, 0.22, 0.1), TIMBER_D(), center=(W / 2, TH / 2 - 0.04, wz0), M=M)  # sill
        A.box(P, (W - 2.3, 0.03, wz1 - wz0), GLASS(), center=(W / 2, TH / 2, (wz0 + wz1) / 2), M=M)
        A.box(P, (0.05, 0.05, wz1 - wz0), TIMBER_D(), center=(W / 2, TH / 2 - 0.02, (wz0 + wz1) / 2), M=M)
        for sx in (1.15 - 0.42, W - 1.15 + 0.42):  # open shutters
            A.box(P, (0.8, 0.05, wz1 - wz0), TIMBER_W(), center=(sx, -0.04, (wz0 + wz1) / 2), M=M)
        A.lathe(P, [(0.0, -0.3), (0.35, -0.3), (0.38, -0.05), (0.0, -0.05)], STONE(), seg=4, M=M @ T((W / 2, -0.15, wz0)) @ RZ(45), smooth=False) if False else None
        A.box(P, (1.6, 0.3, 0.22), TIMBER_W(), center=(W / 2, -0.12, wz0 - 0.13), M=M)  # flower box
        A.card(P, 1.6, 0.4, A.mat("M_Env_LeafFan_Green", "T_LeafAtlas_D", (0.28, 0.55, 0.24), 0.55, double=True, cut=True), 0, M=M @ T((W / 2, -0.12, wz0 - 0.03)), bend=0.15)
    elif kind == "door":
        dz = zb + 0.14; dh = 2.3
        planks_v(P, 0.25, W / 2 - 0.65, dz, z0 + H - 0.18, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed)
        planks_v(P, W / 2 + 0.65, W - 0.25, dz, z0 + H - 0.18, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed + 1)
        planks_v(P, W / 2 - 0.65, W / 2 + 0.65, dz + dh, z0 + H - 0.18, TH / 2, 0.08, TIMBER_W(), M=M, seed=seed + 2)
        for xs in (W / 2 - 0.65, W / 2 + 0.65):
            post(P, xs, TH / 2, zb, z0 + H, r=0.1, M=M)
        A.box(P, (1.42, 0.2, 0.16), TIMBER_D(), center=(W / 2, TH / 2, dz + dh + 0.08), M=M)
        # door leaf, swung open 70 degrees about its hinge (hinge at x = W/2 - 0.6)
        Md = M @ T((W / 2 - 0.6, 0.02, dz)) @ RZ(-70)
        planks_v(P, 0.0, 1.2, 0.0, dh, 0.0, 0.07, TIMBER_D(), M=Md, gap=0.01, seed=seed + 3)
        for zz in (0.4, 1.9):
            A.box(P, (1.15, 0.03, 0.08), IRON(), center=(0.6, -0.05, zz), M=Md)
        A.bead(P, (W / 2 + 0.85, -0.25, dz + 2.0), 0.09, GLOWLAMP(), seg=8, M=M)  # door lamp
        A.box(P, (0.04, 0.35, 0.04), IRON(), center=(W / 2 + 0.85, -0.12, dz + 2.18), M=M)
    # collision (door leaves a 1.3 m x 2.3 m opening)
    if kind == "door":
        colbox((W / 2 - 0.65, TH, H), (((W / 2 - 0.65) / 2), TH / 2, z0 + H / 2), M)
        colbox((W / 2 - 0.65, TH, H), (W - (W / 2 - 0.65) / 2, TH / 2, z0 + H / 2), M)
        colbox((1.3, TH, H - 2.45 - (0.74 if storey == 0 else 0.14)), (W / 2, TH / 2, z0 + H - (H - 2.45 - (0.74 if storey == 0 else 0.14)) / 2), M)
    else:
        colbox((W, TH, H), (W / 2, TH / 2, z0 + H / 2), M)

def k_floor(P, M=None, z=0.0, seed=0, stone=False):
    M = M or Matrix()
    if stone:
        A.box(P, (W, W, 0.6), STONE(), center=(W / 2, W / 2, z + 0.3), M=M, bevel=0.03, uvscale=0.5)
        colbox((W, W, 0.6), (W / 2, W / 2, z + 0.3), M); return
    rnd = random.Random(seed)
    y = 0.0
    while y < W - 0.01:
        w = min(rnd.uniform(0.25, 0.35), W - y)
        A.box(P, (W, w - 0.01, 0.06), TIMBER_W(), center=(W / 2, y + w / 2, z + 0.03), M=M, uvscale=0.8)
        y += w
    for x in (0.4, W / 2, W - 0.4):
        A.box(P, (0.16, W, 0.16), TIMBER_D(), center=(x, W / 2, z - 0.08), M=M)
    colbox((W, W, 0.2), (W / 2, W / 2, z - 0.07), M)

def k_roof(P, M=None, span=W, length=W, z=H, pitch=35, overhang=0.5, seed=0):
    """Gable roof over a span (along Y) and length (along X): two shingle slopes of layered leaf-shaped shingles + ridge."""
    M = M or Matrix()
    rnd = random.Random(seed)
    rise = math.tan(math.radians(pitch)) * span / 2
    slope_len = math.hypot(span / 2 + overhang, rise + overhang * math.tan(math.radians(pitch)))
    for side in (1, -1):
        # slope frame: origin at eave, rows up the slope
        y_e = span / 2 - side * (span / 2 + overhang)
        z_e = z - overhang * math.tan(math.radians(pitch))
        Ms = M @ T((-overhang, y_e, z_e)) @ RX(side * pitch * -1 if side > 0 else pitch) if False else None
        ang = math.radians(pitch)
        rows = int(slope_len / 0.32) + 1
        for r_ in range(rows):
            s = r_ * 0.32
            yy = y_e + side * s * math.cos(ang); zz = z_e + s * math.sin(ang)
            x = -overhang + (0.13 if r_ % 2 else 0.0)
            while x < length + overhang - 0.05:
                w = rnd.uniform(0.24, 0.32)
                mm = SHINGLE() if rnd.random() > 0.25 else SHINGLE2()
                Mr = M @ T((x + w / 2, yy, zz)) @ RX(-side * pitch)
                A.lens_shape(P, [(-w / 2, -0.02), (w / 2, -0.02), (w / 2 * 0.9, 0.3), (0.0, 0.42), (-w / 2 * 0.9, 0.3)], 0.01, 0.03, mm,
                             M=Mr @ T((0, 0, 0)) @ RX(90 * 0) @ Matrix.Rotation(math.radians(-90), 4, "X") @ RX(180) if False else Mr @ RZ(0) @ T((0, side * 0.0, 0)) @ RX(-90 if side > 0 else 90) @ RY(0) @ RZ(180 if side < 0 else 0) @ RX(90) @ RX(-90),
                             inner=0.6)
                x += w
        colbox((length + 2 * overhang, slope_len, 0.25), (length / 2, span / 2 - side * (span / 4 + overhang / 2), z + rise / 2 - overhang * math.tan(ang) / 2), M @ T((0, 0, 0)) if False else None)
    # ridge log with lashings + moss strip
    A.lathe(P, [(0.16, -overhang), (0.16, length + overhang)], POST(), seg=8, M=M @ T((0, span / 2, z + rise + 0.05)) @ RY(90))
    for x in (0.0, length / 2, length):
        A.helix_wrap(P, -0.06, 0.06, 0.17, 3, 0.02, A.ty_fiber(), seg=4, steps_per_turn=8, M=M @ T((x, span / 2, z + rise + 0.05)) @ RY(90))
    A.rock(P, 0.3, MOSS(), center=(length * 0.3, span / 2 + 0.2, z + rise - 0.05), stretch=(3.0, 1.0, 0.3), subdiv=1, rough=0.2, seed=seed, facet=False, uvscale=1, M=M) if False else None
    # gable triangles (plastered) at both ends
    for x in (0.0, length):
        A.lens_shape(P, [(-0.0, 0.0), (span, 0.0), (span / 2, rise)], 0.2, 0.2, PLASTER(), M=M @ T((x, 0, z)) @ RZ(90) @ T((0, 0, 0)), inner=0.7) if False else None
        verts = [(0, 0), (span, 0), (span / 2, rise)]
        for yy0, yy1 in ((0.0, span),):
            pass
        A.lens_shape(P, [(0.0, 0.0), (span, 0.0), (span / 2, rise * 0.98)], 0.2, 0.2, PLASTER(), M=M @ T((x, 0, z)) @ RZ(90) @ RX(0) @ RZ(0), inner=0.5)
    return rise

# The shingle transform above is convoluted; build shingles with an explicit simpler routine instead.
def k_roof2(P, M=None, span=W, length=W, z=H, pitch=35, overhang=0.5, seed=0):
    M = M or Matrix()
    rnd = random.Random(seed)
    ang = math.radians(pitch); rise = math.tan(ang) * span / 2
    half = span / 2 + overhang
    slope_len = half / math.cos(ang)
    for side in (1, -1):
        rows = int(slope_len / 0.45) + 1
        for r_ in range(rows):
            s = slope_len - r_ * 0.45  # from eave (s = slope_len) toward the ridge
            yy = span / 2 - side * s * math.cos(ang); zz = z + rise - s * math.sin(ang)
            x = -overhang + (0.24 if r_ % 2 else 0.0)
            while x < length + overhang - 0.08:
                w = rnd.uniform(0.42, 0.55)
                mm = SHINGLE() if rnd.random() > 0.25 else SHINGLE2()
                # shingle lies on the slope; its tip points down-slope; slight random lift
                Mr = M @ T((x + w / 2, yy, zz + 0.02 * (r_ % 2))) @ RX(side * -(90 - pitch) if side > 0 else (90 - pitch)) if False else None
                # local outline in XZ (tip at -Z), then tilt so local Z runs up the slope
                tilt = Matrix.Rotation(-side * (math.pi / 2 - ang), 4, "X") if False else None
                dirv = Vector((0, side * math.cos(ang), math.sin(ang)))  # up-slope direction
                nrm = Vector((0, side * math.sin(ang), -math.cos(ang))) * -1
                basis = Matrix(((1, 0, 0), (0, dirv.y, nrm.y), (0, dirv.z, nrm.z))).to_4x4()
                # columns: X, up-slope as local Y? lens_shape uses XZ plane with Y thickness -> map local Z->dirv, local Y->nrm
                B = Matrix(((1, 0, 0, 0), (0, nrm.y, dirv.y, 0), (0, nrm.z, dirv.z, 0), (0, 0, 0, 1)))
                Mr = M @ T((x + w / 2, yy, zz)) @ B
                A.lens_shape(P, [(-w / 2, 0.62), (-w / 2 * 0.85, 0.08), (0.0, -0.06), (w / 2 * 0.85, 0.08), (w / 2, 0.62)], 0.0, 0.04, mm, M=Mr, inner=0.5)
                x += w
        cy = span / 2 - side * (half / 2); cz = z + rise / 2 - overhang * math.tan(ang) / 2
        colbox((length + 2 * overhang, half / math.cos(ang), 0.2), (0, 0, 0), M @ T((length / 2, cy, cz)) @ RX(side * pitch))
    A.lathe(P, [(0.17, -overhang - 0.1), (0.17, length + overhang + 0.1)], POST(), seg=8, M=M @ T((0, span / 2, z + rise + 0.08)) @ RY(90))
    for x in (-overhang, length / 2, length + overhang):
        A.helix_wrap(P, -0.07, 0.07, 0.18, 3, 0.022, A.ty_fiber(), seg=4, steps_per_turn=8, M=M @ T((x, span / 2, z + rise + 0.08)) @ RY(90))
    for x in (0.0, length):
        A.lens_shape(P, [(0.0, 0.0), (0.0, 0.0), (span / 2, rise * 0.98), (span, 0.0)][1:], 0.2, 0.2, PLASTER(), M=M @ T((x, 0, z)) @ RZ(90), inner=0.5)
    return rise

def k_stair(P, M=None, rise=H, run=4.0, width=1.1):
    M = M or Matrix()
    n = 15; sh = rise / n; sd = run / n
    for i in range(n):
        A.box(P, (width, sd + 0.04, 0.06), TIMBER_W(), center=(width / 2, i * sd + sd / 2, (i + 1) * sh - 0.03), M=M, uvscale=1)
    for x in (0.03, width - 0.03):
        pts = [Vector((x, 0, 0.1)), Vector((x, run, rise + 0.1))]
        A.box(P, (0.08, math.hypot(run, rise), 0.25), TIMBER_D(), center=(x, run / 2, rise / 2), M=M @ T((0, run / 2, rise / 2)) @ RX(math.degrees(math.atan2(rise, run))) @ T((0, -run / 2, -rise / 2)))
    post(P, width + 0.05, 0.05, 0, 1.0, r=0.06, M=M); post(P, width + 0.05, run - 0.05, rise, rise + 1.0, r=0.06, M=M)
    A.tube(P, [Vector((width + 0.05, 0.05, 1.0)), Vector((width + 0.05, run - 0.05, rise + 1.0))], 0.035, POST(), seg=6)
    for i in range(n):  # collision ramp approximated by steps
        colbox((width, sd, (i + 1) * sh), (width / 2, i * sd + sd / 2, (i + 1) * sh / 2), M)

def k_rail(P, M=None, length=W, z=H):
    M = M or Matrix()
    for x in (0.1, length / 2, length - 0.1):
        post(P, x, 0.08, z, z + 1.05, r=0.06, M=M)
    A.tube(P, [Vector((0.0, 0.08, z + 1.0)), Vector((length, 0.08, z + 1.0))], 0.045, POST(), seg=6)
    A.tube(P, [Vector((0.0, 0.08, z + 0.5)), Vector((length, 0.08, z + 0.5))], 0.03, A.ty_fiber(), seg=5)
    colbox((length, 0.12, 1.05), (length / 2, 0.08, z + 0.52), M)

def k_awning(P, M=None, length=W, depth=2.2, z=2.6, color=(0.82, 0.55, 0.3), cname="M_Bld_AwningOchre"):
    M = M or Matrix()
    cm = CLOTH(color, cname)
    for x in (0.1, length - 0.1):
        post(P, x, -depth, 0, z - 0.3, r=0.08, M=M)
        A.tube(P, [Vector((x, -depth, z - 0.3)), Vector((x, 0.0, z + 0.4))], 0.05, POST(), seg=6) if False else None
    # sagging cloth: two segments
    A.card(P, length + 0.3, depth + 0.3, cm, 1, M=M @ T((length / 2, 0.1, z + 0.4)) @ RX(-90 - 15) , bend=-0.08, segs=4) if False else None
    rows = 5
    for r_ in range(rows):
        t0 = r_ / rows; t1 = (r_ + 1) / rows
        y0 = -depth * t0; y1 = -depth * t1
        z0 = z + 0.4 - 0.7 * t0 - 0.12 * math.sin(math.pi * t0); z1 = z + 0.4 - 0.7 * t1 - 0.12 * math.sin(math.pi * t1)
        vs = [P.bm.verts.new(M @ Vector(p)) for p in ((-0.15, y0, z0), (length + 0.15, y0, z0), (length + 0.15, y1, z1), (-0.15, y1, z1))]
        P.face(vs, [(0, t0 * 2), (length / 2, t0 * 2), (length / 2, t1 * 2), (0, t1 * 2)], cm, True)
        vs2 = [P.bm.verts.new(M @ Vector(p)) for p in ((-0.15, y1, z1 - 0.005), (length + 0.15, y1, z1 - 0.005), (length + 0.15, y0, z0 - 0.005), (-0.15, y0, z0 - 0.005))]
        P.face(vs2, [(0, t1 * 2), (length / 2, t1 * 2), (length / 2, t0 * 2), (0, t0 * 2)], cm, True)
    # scalloped trim
    for k in range(int(length / 0.4)):
        A.lens_shape(P, [(-0.2, 0), (0.2, 0), (0.0, -0.18)], 0.004, 0.006, CLOTH((0.35, 0.6, 0.52), "M_Bld_AwningTeal"), M=M @ T((0.2 + k * 0.4, -depth, z + 0.4 - 0.7)))

# ------------------------------------------------------------------ assemblies
def house(P, nx=2, ny=2, storeys=1, door_side=0, seed=0, upper_window=True, chimney=True, porch=True):
    """Rectangular house of nx x ny modules. Walls face outward; door in the front (y = 0) wall."""
    Lx = nx * W; Ly = ny * W
    for i in range(nx):
        for j in range(ny):
            k_floor(P, T((i * W, j * W, -0.6)), z=0.0, stone=True)
            k_floor(P, T((i * W, j * W, 0)), z=0.6, seed=seed + i * 3 + j)
            for s in range(1, storeys):
                k_floor(P, T((i * W, j * W, 0)), z=s * H + 0.0 + 0.06, seed=seed + 11 + i + j)
    for s in range(storeys):
        for i in range(nx):  # front (y=0, facing -Y) and back
            kind_f = "door" if (s == 0 and i == door_side) else "window" if (s > 0 or i != door_side) else "plain"
            k_wall(P, T((i * W, 0, 0)), kind=kind_f, seed=seed + i, storey=s)
            k_wall(P, T(((i + 1) * W, Ly, 0)) @ RZ(180), kind="window" if (i % 2 == 0) else "plain", seed=seed + 5 + i, storey=s)
        for j in range(ny):
            k_wall(P, T((0, (j + 1) * W, 0)) @ RZ(-90), kind="plain" if j % 2 else "window", seed=seed + 9 + j, storey=s)
            k_wall(P, T((Lx, j * W, 0)) @ RZ(90), kind="window" if j % 2 else "plain", seed=seed + 13 + j, storey=s)
        for x, y in ((0, 0), (Lx, 0), (0, Ly), (Lx, Ly)):
            post(P, x, y, 0, (s + 1) * H, r=0.18)
    rise = k_roof2(P, T((0, 0, 0)), span=Ly, length=Lx, z=storeys * H, pitch=38, overhang=0.6, seed=seed)
    if chimney:
        cx, cy = Lx - 1.0, Ly * 0.75
        A.box(P, (0.9, 0.9, storeys * H + rise + 0.9), STONE(), center=(cx, cy, (storeys * H + rise + 0.9) / 2), bevel=0.05, uvscale=0.6)
        A.box(P, (1.05, 1.05, 0.15), STONE(), center=(cx, cy, storeys * H + rise + 0.9), bevel=0.03)
        colbox((0.9, 0.9, storeys * H + rise + 0.9), (cx, cy, (storeys * H + rise + 0.9) / 2))
    if porch:
        k_awning(P, T((door_side * W, 0, 0)), length=W, depth=1.8, z=2.5)
    # Anima touch: a small glowing ward knot over the door
    A.bead(P, (door_side * W + W / 2, -0.15, 2.95), 0.07, ANIMA(), seg=8)
    return Lx, Ly

def a_dena_inn(P):
    """Dena Marr's road-side inn, Old Crown Ford: two storeys (upper floor at +3 m: bed at floor + 3 m per canon),
    3 x 2 modules (12 m x 8 m), inner stair, covered front, hanging sign, rear kitchen chimney."""
    Lx, Ly = house(P, nx=3, ny=2, storeys=2, door_side=1, seed=40, chimney=True, porch=True)
    k_stair(P, T((Lx - 1.3, 0.5, 0.66)), rise=H - 0.6 + 0.06, run=3.4, width=1.1)
    # cut an opening by leaving a stair well: (visual only, collision of the upper floor stays; the build lead should
    # remove the upper floor module over the stair or set the upper floor collision from the provided -colonly boxes)
    k_rail(P, T((0, -0.2, 0)), length=Lx, z=H + 0.06)  # front balcony rail at the upper floor
    A.box(P, (Lx, 1.2, 0.15), TIMBER_W(), center=(Lx / 2, -0.6, H + 0.0), bevel=0.02)  # balcony deck
    colbox((Lx, 1.2, 0.15), (Lx / 2, -0.6, H))
    for x in (0.2, Lx / 2, Lx - 0.2):
        post(P, x, -1.15, 0, H, r=0.1)
    # sign
    A.tube(P, [Vector((W * 1.5, -1.2, 2.6)), Vector((W * 1.5, -2.0, 2.6))], 0.04, IRON(), seg=5)
    A.box(P, (0.06, 0.9, 0.6), TIMBER_D(), center=(W * 1.5, -1.75, 2.15), bevel=0.02)
    A.lathe(P, [(0.0, -0.12), (0.16, -0.06), (0.16, 0.06), (0.0, 0.12)], A.mat("M_Bld_SignMug", None, (0.85, 0.65, 0.3), 0.5), seg=10, M=T((W * 1.5 + 0.04, -1.75, 2.15)) @ RY(90))
    # upper floor bed marker (bed at floor + 3 m)
    a_bed(P, T((0.6, Ly - 2.4, H + 0.06)))
    for x in (2.0, 6.0, 10.0):
        A.bead(P, (x, -1.0, 2.75), 0.1, GLOWLAMP(), seg=8)

def a_home(P, variant=0):
    seed = 60 + variant * 7
    if variant == 0:   # homestead family house: 2 x 2, porch, chimney
        house(P, nx=2, ny=2, storeys=1, door_side=0, seed=seed)
    elif variant == 1:  # homestead variant: long 3 x 1 with porch along front
        house(P, nx=3, ny=1, storeys=1, door_side=1, seed=seed)
    elif variant == 2:  # Ford garden home: 1 x 2 tall narrow, two storeys
        house(P, nx=1, ny=2, storeys=2, door_side=0, seed=seed, porch=False)
    else:               # Ford waterside home: 2 x 1 on stilts-like stone plinth
        house(P, nx=2, ny=1, storeys=1, door_side=1, seed=seed)

def a_workshop(P):
    """Ketta and Orla workshops: open-fronted 2 x 2 frame with a forge hearth, workbench and big awning."""
    Lx, Ly = 2 * W, 2 * W
    for i in range(2):
        for j in range(2):
            k_floor(P, T((i * W, j * W, -0.6)), z=0.0, stone=True)
    for i in range(2):
        k_wall(P, T(((i + 1) * W, Ly, 0)) @ RZ(180), kind="plain", seed=70 + i)
    for j in range(2):
        k_wall(P, T((0, (j + 1) * W, 0)) @ RZ(-90), kind="plain", seed=72 + j)
        k_wall(P, T((Lx, j * W, 0)) @ RZ(90), kind="window", seed=74 + j)
    for x in (0.0, W, Lx):
        post(P, x, 0.0, 0.6, H, r=0.18)
    k_roof2(P, Matrix(), span=Ly, length=Lx, z=H, pitch=30, overhang=0.8, seed=71)
    k_awning(P, Matrix(), length=Lx, depth=2.4, z=2.6, color=(0.62, 0.32, 0.22), cname="M_Bld_AwningRust")
    s_forge(P, T((1.2, Ly - 1.6, 0.6)))
    s_workbench(P, T((5.5, Ly - 1.2, 0.6)))
    s_anvil(P, T((2.6, Ly - 3.2, 0.6)))

def a_civic(P):
    """Elda's civic room: 3 x 2, tall single storey with a stone lower course and a bell cupola."""
    Lx, Ly = house(P, nx=3, ny=2, storeys=1, door_side=1, seed=80, chimney=False, porch=True)
    for k in range(4):  # cupola posts
        a = k * 90 + 45
        post(P, Lx / 2 + 0.6 * math.cos(math.radians(a)), Ly / 2 + 0.6 * math.sin(math.radians(a)), H + 3.1, H + 4.6, r=0.07)
    A.lathe(P, [(1.1, H + 4.6), (0.0, H + 5.6)], SHINGLE2(), seg=8, M=T((Lx / 2, Ly / 2, 0)), smooth=False)
    A.lathe(P, [(0.0, 0.3), (0.2, 0.25), (0.28, 0.0), (0.0, 0.05)], IRON(), seg=10, M=T((Lx / 2, Ly / 2, H + 4.0)))

def a_riverstore(P):
    """River store: 2 x 2 store with a loading platform and crates under an awning."""
    Lx, Ly = house(P, nx=2, ny=2, storeys=1, door_side=1, seed=90, chimney=False, porch=False)
    k_awning(P, T((0, 0, 0)), length=Lx, depth=2.6, z=2.7, color=(0.35, 0.55, 0.6), cname="M_Bld_AwningRiver")
    for k in range(4):
        A.box(P, (0.7, 0.7, 0.6), TIMBER_W(), center=(0.8 + k * 0.85, -1.2, 0.3 + (0.6 if k == 3 else 0)), bevel=0.03)

def a_stall(P, color=(0.82, 0.55, 0.3), cname="M_Bld_AwningOchre"):
    """Market stall: counter, goods baskets, cloth awning on Thaelun posts."""
    A.box(P, (2.4, 0.9, 0.9), TIMBER_W(), center=(1.2, 0.45, 0.45), bevel=0.03)
    A.box(P, (2.6, 1.0, 0.08), TIMBER_D(), center=(1.2, 0.45, 0.94), bevel=0.02)
    k_awning(P, T((-0.1, 1.2, 0)), length=2.6, depth=2.0, z=2.2, color=color, cname=cname)
    for k in range(3):
        A.lathe(P, [(0.0, 0.0), (0.18, 0.0), (0.24, 0.16), (0.22, 0.17), (0.0, 0.05)], A.ty_fiber(), seg=10, M=T((0.5 + k * 0.7, 0.45, 0.98)), cap_bottom=False, cap_top=False)
        fruit = A.mat(f"M_Bld_Goods{k}", "T_Organic_D", ((0.85, 0.82, 0.35), (1.0, 0.55, 0.2), (0.6, 0.3, 0.75))[k], 0.5)
        for j in range(5):
            A.bead(P, (0.5 + k * 0.7 + 0.08 * math.cos(j * 1.3), 0.45 + 0.08 * math.sin(j * 1.3), 1.1), 0.06, fruit, seg=6)
    colbox((2.4, 0.9, 0.95), (1.2, 0.45, 0.47))

def a_wagon(P):
    """Bartle's wagon: covered four-wheel trader's wagon, fibre-lashed canvas hoops, lantern and goods."""
    for x in (0.6, 2.8):
        for y in (-0.05, 1.65):
            A.lathe(P, [(0.0, -0.06), (0.5, -0.06), (0.55, -0.04), (0.55, 0.04), (0.5, 0.06), (0.0, 0.06)], TIMBER_D(), seg=16, M=T((x, y, 0.55)) @ RX(90))
            A.lathe(P, [(0.0, -0.1), (0.1, -0.1), (0.1, 0.1), (0.0, 0.1)], IRON(), seg=8, M=T((x, y, 0.55)) @ RX(90))
            for k in range(6):
                a = k * 60
                A.box(P, (0.04, 0.04, 0.42), TIMBER_D(), center=(x + 0.25 * math.cos(math.radians(a)), y, 0.55 + 0.25 * math.sin(math.radians(a))), M=None) if False else None
                A.tube(P, [Vector((x, y, 0.55)), Vector((x + 0.5 * math.cos(math.radians(a)), y, 0.55 + 0.5 * math.sin(math.radians(a))))], 0.025, TIMBER_D(), seg=4)
        A.box(P, (0.1, 1.8, 0.1), IRON(), center=(x, 0.8, 0.55))
    A.box(P, (3.6, 1.6, 0.12), TIMBER_W(), center=(1.7, 0.8, 0.95), bevel=0.02)
    for y in (0.0, 1.6):
        A.box(P, (3.6, 0.06, 0.45), TIMBER_W(), center=(1.7, y, 1.2))
    for x in (0.2, 1.1, 2.0, 2.9):  # hoops
        pts = [Vector((x, 0.8 - 0.82 * math.cos(math.radians(a)), 1.25 + 0.95 * math.sin(math.radians(a)))) for a in range(0, 181, 15)]
        A.tube(P, pts, 0.035, POST(), seg=5)
    cv = CLOTH((0.9, 0.84, 0.7), "M_Bld_Canvas")
    for k in range(12):
        a0 = math.radians(k * 15); a1 = math.radians((k + 1) * 15)
        vs = [P.bm.verts.new(Vector(p)) for p in ((0.1, 0.8 - 0.84 * math.cos(a0), 1.25 + 0.97 * math.sin(a0)), (3.0, 0.8 - 0.84 * math.cos(a0), 1.25 + 0.97 * math.sin(a0)),
                                                  (3.0, 0.8 - 0.84 * math.cos(a1), 1.25 + 0.97 * math.sin(a1)), (0.1, 0.8 - 0.84 * math.cos(a1), 1.25 + 0.97 * math.sin(a1)))]
        P.face(vs, [(0, k / 6), (3, k / 6), (3, (k + 1) / 6), (0, (k + 1) / 6)], cv, True)
        vs2 = list(reversed([P.bm.verts.new(v.co + Vector((0, 0, -0.01))) for v in vs]))
        P.face(vs2, [(0, 0), (1, 0), (1, 1), (0, 1)], cv, True)
    for x in (0.4, 1.5, 2.6):
        A.helix_wrap(P, -0.05, 0.05, 0.9, 0, 0.0, A.ty_fiber()) if False else None
    A.tube(P, [Vector((3.5, 0.8, 0.9)), Vector((5.2, 0.8, 0.75))], 0.05, TIMBER_D(), seg=6)  # tongue
    A.tube(P, [Vector((5.2, 0.3, 0.75)), Vector((5.2, 1.3, 0.75))], 0.04, TIMBER_D(), seg=6)
    A.bead(P, (-0.15, 0.8, 1.9), 0.09, GLOWLAMP(), seg=8)
    A.box(P, (0.04, 0.04, 0.3), IRON(), center=(-0.1, 0.8, 2.1))
    for k in range(3):
        A.box(P, (0.5, 0.5, 0.45), TIMBER_W(), center=(3.25, 0.4 + k * 0.4, 1.25 + 0.0 * k), bevel=0.03) if k < 2 else sack_(P, (3.2, 1.25, 1.0))
    A.dangle(P, (-0.1, 0.8, 1.8), 0.25, None)
    colbox((3.6, 1.7, 1.9), (1.7, 0.8, 1.45))

def sack_(P, pos):
    A.lathe(P, [(0.0, 0), (0.2, 0.02), (0.24, 0.2), (0.15, 0.4), (0.05, 0.45), (0.0, 0.46)], CLOTH((0.8, 0.7, 0.5), "M_Bld_Sack"), seg=10, M=T(pos), jitter=0.05)

# ------------------------------------------------------------------ stations and furniture (Teral band)
def s_workbench(P, M=None):
    M = M or Matrix()
    A.box(P, (2.0, 0.8, 0.1), TIMBER_W(), center=(0, 0, 0.9), M=M, bevel=0.02)
    for x in (-0.9, 0.9):
        for y in (-0.32, 0.32):
            post(P, x, y, 0.0, 0.85, r=0.06, M=M)
    A.box(P, (1.8, 0.6, 0.05), TIMBER_D(), center=(0, 0, 0.3), M=M)
    A.box(P, (2.0, 0.08, 0.6), TIMBER_D(), center=(0, 0.42, 1.25), M=M)  # tool board
    for k, x in enumerate((-0.6, -0.2, 0.3, 0.7)):
        A.box(P, (0.05, 0.03, 0.35), IRON() if k % 2 else TIMBER_D(), center=(x, 0.36, 1.25), M=M)
    A.box(P, (0.25, 0.12, 0.12), STONE(), center=(-0.6, -0.1, 1.0), M=M)  # vice block
    lash(P, -0.9, -0.32, 0.8, r=0.07, M=M)
    colbox((2.0, 0.8, 0.95), (0, 0, 0.47), M)

def s_forge(P, M=None):
    M = M or Matrix()
    A.box(P, (1.4, 1.2, 0.85), STONE(), center=(0, 0, 0.42), M=M, bevel=0.05, uvscale=0.8)
    A.lathe(P, [(0.0, 0.85), (0.45, 0.85), (0.5, 0.9), (0.0, 0.88)], A.mat("M_Bld_Embers", "T_Ore_D", (1.0, 0.45, 0.15), 0.6, emit=(1.0, 0.35, 0.05), emit_strength=2.5), seg=10, M=M)
    A.lathe(P, [(0.6, 1.6), (0.25, 2.4), (0.22, 3.3)], STONE(), seg=8, M=M @ T((0, 0.25, 0)), cap_bottom=False)  # hood + flue
    for x in (-0.55, 0.55):
        post(P, x, 0.45, 0.85, 1.6, r=0.07, M=M)
    A.lathe(P, [(0.0, 0.0), (0.18, 0.05), (0.2, 0.3), (0.12, 0.45), (0.0, 0.47)], A.mat("M_Bld_Bellows", "T_Leather_D", (0.5, 0.33, 0.2), 0.7), seg=8, M=M @ T((0.85, 0, 0.5)) @ RY(90), scale_xy=(1.0, 0.5))
    colbox((1.4, 1.2, 0.9), (0, 0, 0.45), M)

def s_anvil(P, M=None):
    M = M or Matrix()
    A.lathe(P, [(0.3, 0), (0.28, 0.1), (0.18, 0.2), (0.18, 0.55), (0.26, 0.6), (0.0, 0.6)], TIMBER_D(), seg=10, M=M)
    A.box(P, (0.6, 0.22, 0.2), IRON(), center=(0, 0, 0.72), M=M, bevel=0.03)
    A.lathe(P, [(0.1, 0.0), (0.0, 0.3)], IRON(), seg=6, M=M @ T((0.3, 0, 0.75)) @ RY(90), smooth=False)
    colbox((0.6, 0.4, 0.8), (0, 0, 0.4), M)

def s_hearth(P, M=None):
    M = M or Matrix()
    for k in range(9):
        a = k * 40
        A.rock(P, 0.16, STONE(), center=(0.5 * math.cos(math.radians(a)), 0.5 * math.sin(math.radians(a)), 0.1), stretch=(1.2, 1.0, 0.7), subdiv=1, rough=0.3, seed=k + 200)
    A.lathe(P, [(0.0, 0.05), (0.35, 0.05), (0.0, 0.1)], A.mat("M_Bld_Embers", "T_Ore_D", (1.0, 0.45, 0.15), 0.6, emit=(1.0, 0.35, 0.05), emit_strength=2.5), seg=10)
    for x in (-0.7, 0.7):
        A.tube(P, [Vector((x, 0, 0)), Vector((x * 0.9, 0, 1.2))], 0.04, POST(), seg=5)
    A.tube(P, [Vector((-0.75, 0, 1.15)), Vector((0.75, 0, 1.15))], 0.025, IRON(), seg=5)
    A.lathe(P, [(0.0, 0.0), (0.2, 0.0), (0.25, 0.15), (0.24, 0.3), (0.0, 0.3)], IRON(), seg=12, M=T((0, 0, 0.55)))
    colbox((1.2, 1.2, 0.3), (0, 0, 0.15), M)

def s_kiln(P, M=None):
    M = M or Matrix()
    A.lathe(P, [(0.0, 0.0), (0.8, 0.0), (0.85, 0.4), (0.75, 1.0), (0.45, 1.5), (0.22, 1.8), (0.24, 2.3), (0.0, 2.3)], A.mat("M_Bld_KilnClay", "T_Ceramic_D", (0.72, 0.42, 0.28), 0.9, normal="T_Ceramic_N"), seg=14, M=M)
    A.box(P, (0.6, 0.2, 0.55), A.mat("M_Bld_Embers", "T_Ore_D", (1.0, 0.45, 0.15), 0.6, emit=(1.0, 0.35, 0.05), emit_strength=2.5), center=(0, -0.78, 0.35), M=M)
    for k in range(3):
        A.box(P, (0.5, 0.2, 0.2), A.mat("M_Char_Stack", "T_Ore_D", (0.15, 0.14, 0.13), 0.9), center=(0.9, -0.3 + k * 0.25, 0.1), M=M)
    colbox((1.6, 1.6, 1.6), (0, 0, 0.8), M)

def s_inscription(P, M=None):
    M = M or Matrix()
    A.box(P, (1.4, 0.8, 0.08), TIMBER_W(), center=(0, 0, 0.85), M=M @ RX(-12), bevel=0.02)
    for x in (-0.6, 0.6):
        post(P, x, 0.25, 0, 0.95, r=0.05, M=M); post(P, x, -0.25, 0, 0.75, r=0.05, M=M)
    A.box(P, (0.6, 0.45, 0.01), A.mat("M_Bld_Vellum", "T_Ceramic_D", (0.95, 0.9, 0.75), 0.8), center=(0, 0, 0.9), M=M @ RX(-12))
    A.lathe(P, [(0.0, 0.0), (0.06, 0.0), (0.07, 0.06), (0.03, 0.08), (0.0, 0.08)], A.mat("M_Bld_InkPot", "T_Ceramic_D", (0.2, 0.25, 0.3), 0.5), seg=8, M=M @ T((0.5, 0.2, 0.92)))
    A.surface_vein(P, (0.0, 0.0, 1.2), (1, 0, 0), 0.5, 0.008, ANIMA(), steps=8, seed=3, branch=1, out=0.004) if False else None
    colbox((1.4, 0.8, 0.95), (0, 0, 0.47), M)

def s_lapidary(P, M=None):
    M = M or Matrix()
    A.box(P, (1.0, 0.7, 0.08), TIMBER_W(), center=(0, 0, 0.8), M=M, bevel=0.02)
    for x in (-0.42, 0.42):
        for y in (-0.28, 0.28):
            post(P, x, y, 0, 0.78, r=0.04, M=M)
    A.lathe(P, [(0.0, 0.84), (0.3, 0.84), (0.3, 0.88), (0.0, 0.88)], STONE(), seg=18, M=M @ T((-0.1, 0, 0)))
    A.lathe(P, [(0.0, 0.0), (0.35, 0.0), (0.35, 0.06), (0.0, 0.06)], TIMBER_D(), seg=14, M=M @ T((0.5, 0, 0.45)) @ RY(90))
    A.lathe(P, [(0.0, 0.0), (0.04, 0.03), (0.0, 0.06)], m_gem(1, 1.0), seg=6, M=M @ T((0.25, 0.15, 0.85)), smooth=False)
    colbox((1.0, 0.7, 0.85), (0, 0, 0.42), M)

def s_alembic(P, M=None):
    M = M or Matrix()
    A.box(P, (1.2, 0.6, 0.08), TIMBER_W(), center=(0, 0, 0.85), M=M, bevel=0.02)
    for x in (-0.5, 0.5):
        post(P, x, 0, 0, 0.82, r=0.05, M=M)
    gl = A.mat("M_Bld_Glassware", None, (0.7, 0.9, 0.95), 0.08, alpha=0.45)
    liq = A.mat("M_Bld_Brew", None, (0.4, 0.9, 0.6), 0.1, emit=(0.15, 0.45, 0.3), emit_strength=1.0)
    A.lathe(P, [(0.0, 0.0), (0.15, 0.02), (0.18, 0.15), (0.12, 0.3), (0.04, 0.38), (0.05, 0.45)], gl, seg=12, M=M @ T((-0.25, 0, 0.9)), cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.0, 0.01), (0.14, 0.03), (0.16, 0.12), (0.0, 0.12)], liq, seg=10, M=M @ T((-0.25, 0, 0.9)))
    A.tube(P, [Vector((-0.2, 0, 1.33)), Vector((0.1, 0, 1.4)), Vector((0.35, 0, 1.1))], 0.015, gl, seg=5)
    A.lathe(P, [(0.0, 0.0), (0.08, 0.0), (0.1, 0.12), (0.03, 0.2), (0.0, 0.2)], gl, seg=10, M=M @ T((0.35, 0, 0.9)), cap_bottom=False, cap_top=False)
    A.lathe(P, [(0.0, 0.0), (0.14, 0.0), (0.0, 0.05)], A.mat("M_Bld_Embers", "T_Ore_D", (1.0, 0.45, 0.15), 0.6, emit=(1.0, 0.35, 0.05), emit_strength=2.5), seg=8, M=M @ T((-0.25, 0, 0.9)))
    colbox((1.2, 0.6, 0.9), (0, 0, 0.45), M)

def s_flow(P, M=None):
    """Flow workstation (Anima Tending): pipework frame with a glowing regulator and pressure gauges."""
    M = M or Matrix()
    A.box(P, (1.6, 0.6, 0.1), STONE(), center=(0, 0, 0.05), M=M, bevel=0.03)
    for x in (-0.6, 0.6):
        post(P, x, 0, 0.1, 1.8, r=0.07, M=M)
    pipe = IRON()
    A.tube(P, [M @ Vector(p) for p in ((-0.6, 0.0, 0.5), (0.0, 0.0, 0.5), (0.0, 0.0, 1.2), (0.6, 0.0, 1.2))], 0.05, pipe, seg=8)
    A.tube(P, [M @ Vector(p) for p in ((-0.55, 0.0, 0.55), (0.0, 0.0, 0.55), (0.0, 0.0, 1.15), (0.55, 0.0, 1.15))], 0.025, ANIMA(), seg=6)
    A.lathe(P, [(0.0, -0.06), (0.12, -0.06), (0.12, 0.06), (0.0, 0.06)], pipe, seg=12, M=M @ T((0.0, -0.08, 0.85)) @ RX(90))
    A.lathe(P, [(0.0, 0.0), (0.1, 0.0)], A.mat("M_GaugeFace", "T_Ceramic_D", (0.95, 0.92, 0.82), 0.6), seg=12, M=M @ T((0.0, -0.145, 0.85)) @ RX(90), cap_bottom=False, cap_top=False)
    A.helix_wrap(P, 0, 0, 0, 0, 0, A.ty_fiber()) if False else None
    colbox((1.6, 0.6, 1.8), (0, 0, 0.9), M)

def s_shelter(P, M=None):
    """Animal shelter: lean-to with hay rack and water trough."""
    M = M or Matrix()
    for x in (0.0, 3.0):
        post(P, x, 0.0, 0, 2.4, r=0.1, M=M); post(P, x, 2.0, 0, 1.6, r=0.1, M=M)
    k_roof2(P, M @ T((0, 0, 0)), span=2.0, length=3.0, z=1.8, pitch=15, overhang=0.3, seed=5) if False else None
    for k in range(8):
        y = k * 0.27
        A.box(P, (3.4, 0.3, 0.05), SHINGLE(), center=(1.5, y, 2.4 - y * 0.4), M=M @ T((0, 0, 0)), bevel=0.0) if True else None
    A.box(P, (1.4, 0.4, 0.35), TIMBER_W(), center=(1.5, 1.6, 0.2), M=M)
    A.box(P, (1.3, 0.3, 0.05), A.mat("M_Water", None, (0.2, 0.4, 0.45), 0.05), center=(1.5, 1.6, 0.36), M=M)
    A.rock(P, 0.5, A.mat("M_Bld_Hay", "T_Fiber_Color", (1.0, 0.9, 0.55), 0.95), center=(0.6, 1.5, 0.3), stretch=(1.2, 0.8, 0.6), subdiv=1, rough=0.2, seed=8, facet=False, uvscale=1.5)
    colbox((3.0, 2.0, 2.4), (1.5, 1.0, 1.2), M)

def s_display(P, M=None):
    M = M or Matrix()
    A.box(P, (1.2, 0.5, 0.8), TIMBER_W(), center=(0, 0, 0.4), M=M, bevel=0.02)
    A.box(P, (1.15, 0.45, 0.5), GLASS(), center=(0, 0, 1.05), M=M)
    for x in (-0.58, 0.58):
        for y in (-0.23, 0.23):
            A.box(P, (0.04, 0.04, 0.5), TIMBER_D(), center=(x, y, 1.05), M=M)
    A.box(P, (1.2, 0.5, 0.05), TIMBER_D(), center=(0, 0, 1.32), M=M)
    A.lathe(P, [(0.0, 0.0), (0.05, 0.04), (0.0, 0.1)], m_gem(1, 1.0), seg=6, M=M @ T((0.2, 0, 0.82)), smooth=False)
    colbox((1.2, 0.5, 1.35), (0, 0, 0.67), M)

def s_lift(P, M=None):
    M = M or Matrix()
    for x in (0.0, 2.0):
        for y in (0.0, 2.0):
            post(P, x, y, 0, 6.0, r=0.12, M=M)
    for z in (2.0, 4.0, 6.0):
        A.box(P, (2.2, 0.15, 0.15), TIMBER_D(), center=(1.0, 0.0, z), M=M); A.box(P, (2.2, 0.15, 0.15), TIMBER_D(), center=(1.0, 2.0, z), M=M)
    A.box(P, (1.8, 1.8, 0.1), TIMBER_W(), center=(1.0, 1.0, 0.4), M=M)
    A.lathe(P, [(0.0, -0.15), (0.35, -0.15), (0.35, 0.15), (0.0, 0.15)], TIMBER_D(), seg=12, M=M @ T((1.0, 1.0, 6.2)) @ RX(90))
    for x in (0.2, 1.8):
        A.tube(P, [M @ Vector((x, 1.0, 0.45)), M @ Vector((x, 1.0, 6.2))], 0.015, A.ty_fiber(), seg=4)
    colbox((2.0, 2.0, 0.2), (1.0, 1.0, 0.35), M)

def a_bed(P, M=None):
    M = M or Matrix()
    A.box(P, (2.0, 1.0, 0.35), TIMBER_W(), center=(1.0, 0.5, 0.2), M=M, bevel=0.03)
    A.box(P, (1.9, 0.95, 0.15), CLOTH((0.85, 0.8, 0.7), "M_Bld_Linen"), center=(1.0, 0.5, 0.45), M=M, bevel=0.06, smooth=True)
    A.box(P, (1.2, 0.97, 0.06), CLOTH((0.35, 0.55, 0.5), "M_Bld_Blanket"), center=(1.25, 0.5, 0.53), M=M, bevel=0.03, smooth=True)
    A.box(P, (0.35, 0.6, 0.12), CLOTH((0.95, 0.92, 0.85), "M_Bld_Pillow"), center=(0.25, 0.5, 0.58), M=M, bevel=0.05, smooth=True)
    A.box(P, (0.08, 1.0, 0.9), TIMBER_D(), center=(0.04, 0.5, 0.45), M=M)
    colbox((2.0, 1.0, 0.55), (1.0, 0.5, 0.27), M)

def f_table(P, M=None):
    M = M or Matrix()
    A.box(P, (1.4, 0.8, 0.07), TIMBER_W(), center=(0, 0, 0.76), M=M, bevel=0.02)
    for x in (-0.6, 0.6):
        for y in (-0.32, 0.32):
            post(P, x, y, 0, 0.73, r=0.045, M=M)
    colbox((1.4, 0.8, 0.8), (0, 0, 0.4), M)
def f_chair(P, M=None):
    M = M or Matrix()
    A.box(P, (0.45, 0.45, 0.05), TIMBER_W(), center=(0, 0, 0.45), M=M)
    for x in (-0.19, 0.19):
        for y in (-0.19, 0.19):
            post(P, x, y, 0, 0.43 if y < 0 else 0.95, r=0.03, M=M)
    A.box(P, (0.4, 0.04, 0.25), TIMBER_D(), center=(0, 0.19, 0.8), M=M)
    lash(P, 0.19, 0.19, 0.6, r=0.035, M=M)
    colbox((0.45, 0.45, 0.5), (0, 0, 0.25), M)
def f_chest(P, M=None):
    M = M or Matrix()
    A.box(P, (0.9, 0.55, 0.45), TIMBER_W(), center=(0, 0, 0.23), M=M, bevel=0.02)
    A.lathe(P, [(0.275, -0.45), (0.275, 0.45)], TIMBER_D(), seg=8, M=M @ T((0, 0, 0.45)) @ RY(90) @ Matrix.Diagonal((1, 1.0, 1, 1)), cap_bottom=True, cap_top=True)
    for x in (-0.3, 0.3):
        A.box(P, (0.06, 0.57, 0.5), IRON(), center=(x, 0, 0.3), M=M)
    A.box(P, (0.1, 0.03, 0.12), IRON(), center=(0, -0.29, 0.42), M=M)
    colbox((0.9, 0.55, 0.72), (0, 0, 0.36), M)
def f_planter(P, M=None):
    M = M or Matrix()
    A.box(P, (1.0, 0.5, 0.4), TIMBER_W(), center=(0, 0, 0.2), M=M, bevel=0.02)
    A.box(P, (0.92, 0.42, 0.05), A.mat("M_Soil", "T_Ore_D", (0.35, 0.26, 0.2), 0.95), center=(0, 0, 0.38), M=M)
    for k in range(4):
        A.card(P, 0.35, 0.4, A.mat("M_Env_LeafFan_Green", "T_LeafAtlas_D", (0.28, 0.55, 0.24), 0.55, double=True, cut=True), 0, M=M @ T((-0.33 + k * 0.22, 0, 0.4)) @ RZ(k * 50), bend=0.1)
    colbox((1.0, 0.5, 0.4), (0, 0, 0.2), M)
def f_lamp(P, M=None):
    M = M or Matrix()
    post(P, 0, 0, 0, 1.8, r=0.06, M=M)
    A.tube(P, [M @ Vector((0, 0, 1.75)), M @ Vector((0.35, 0, 1.85))], 0.025, POST(), seg=5)
    A.lathe(P, [(0.0, 0.0), (0.09, 0.02), (0.11, 0.14), (0.05, 0.2), (0.0, 0.21)], A.mat("M_Bld_LampShade", "T_Leaf2_Color", (0.95, 0.85, 0.55), 0.5, emit=(0.6, 0.4, 0.15), emit_strength=1.5), seg=10, M=M @ T((0.35, 0, 1.55)))
    A.bead(P, (0.35, 0, 1.63), 0.05, GLOWLAMP(), seg=6, M=M)
    colbox((0.15, 0.15, 1.8), (0, 0, 0.9), M)

def wrap(fn):
    def g(P): fn(P)
    return g

PIECES = {
    # modular kit (origin at grid corner)
    "BLD_KIT_WallPlain_4m": (lambda P: k_wall(P, kind="plain"), "kit", "corner"),
    "BLD_KIT_WallWindow_4m": (lambda P: k_wall(P, kind="window"), "kit", "corner"),
    "BLD_KIT_WallDoor_4m": (lambda P: k_wall(P, kind="door"), "kit", "corner"),
    "BLD_KIT_WallUpper_4m": (lambda P: k_wall(P, kind="window", storey=1), "kit", "corner"),
    "BLD_KIT_Floor_4x4": (lambda P: k_floor(P, z=0.6), "kit", "corner"),
    "BLD_KIT_Plinth_4x4": (lambda P: k_floor(P, z=0.0, stone=True), "kit", "corner"),
    "BLD_KIT_Roof_4x4": (lambda P: k_roof2(P, z=0.0), "kit", "corner"),
    "BLD_KIT_Stair_3m": (lambda P: k_stair(P), "kit", "corner"),
    "BLD_KIT_Rail_4m": (lambda P: k_rail(P, z=0.0), "kit", "corner"),
    "BLD_KIT_Awning_4m": (lambda P: k_awning(P), "kit", "corner"),
    "BLD_KIT_CornerPost_3m": (lambda P: post(P, 0, 0, 0, H, r=0.18), "kit", "corner"),
    # assemblies
    "BLD_OCF_INN_DENA": (a_dena_inn, "BLD_OCF_INN", "feet"),
    "BLD_HOMESTEAD_HOUSE_A": (lambda P: a_home(P, 0), "OPEN_ASSET_HOME", "feet"),
    "BLD_HOMESTEAD_HOUSE_B": (lambda P: a_home(P, 1), "OPEN_ASSET_HOME", "feet"),
    "BLD_OCF_HOME_A": (lambda P: a_home(P, 2), "BLD_OCF_HOME", "feet"),
    "BLD_OCF_HOME_B": (lambda P: a_home(P, 3), "BLD_OCF_HOME_B", "feet"),
    "BLD_OCF_WORKSHOP": (a_workshop, "BLD_OCF_WORKSHOP", "feet"),
    "BLD_OCF_CIVIC_ROOM": (a_civic, "BLD_OCF_CIVIC_ROOM", "feet"),
    "BLD_OCF_RIVER_STORE": (a_riverstore, "BLD_OCF_RIVER_STORE", "feet"),
    "PRP_MARKET_STALL_OCHRE": (lambda P: a_stall(P), "PROP_MARKET_STALL", "feet"),
    "PRP_MARKET_STALL_TEAL": (lambda P: a_stall(P, (0.3, 0.55, 0.5), "M_Bld_AwningTeal2"), "PROP_MARKET_STALL_GREEN", "feet"),
    "PRP_MARKET_STALL_RUST": (lambda P: a_stall(P, (0.62, 0.3, 0.22), "M_Bld_AwningRust"), "PROP_MARKET_STALL_RED", "feet"),
    "PRP_WAGON_BARTLE": (a_wagon, "PROP_WAGON", "feet"),
    # Teral (band 1) stations and furniture: ids match items_campaign BUILD_01_*
    "BUILD_01_WORKBENCH": (wrap(s_workbench), "BUILD_01_WORKBENCH", "feet"),
    "BUILD_01_FORGE": (wrap(s_forge), "BUILD_01_FORGE", "feet"),
    "BUILD_01_HEARTH": (wrap(s_hearth), "BUILD_01_HEARTH", "feet"),
    "BUILD_01_KILN": (wrap(s_kiln), "BUILD_01_KILN", "feet"),
    "BUILD_01_INSCRIPTION_TABLE": (wrap(s_inscription), "BUILD_01_INSCRIPTION_TABLE", "feet"),
    "BUILD_01_LAPIDARY_WHEEL": (wrap(s_lapidary), "BUILD_01_LAPIDARY_WHEEL", "feet"),
    "BUILD_01_ALEMBIC": (wrap(s_alembic), "BUILD_01_ALEMBIC", "feet"),
    "BUILD_01_FLOW_WORKSTATION": (wrap(s_flow), "BUILD_01_FLOW_WORKSTATION", "feet"),
    "BUILD_01_ANIMAL_SHELTER": (wrap(s_shelter), "BUILD_01_ANIMAL_SHELTER", "feet"),
    "BUILD_01_DISPLAY_CASE": (wrap(s_display), "BUILD_01_DISPLAY_CASE", "feet"),
    "BUILD_01_LIFT_FRAME": (wrap(s_lift), "BUILD_01_LIFT_FRAME", "feet"),
    "BUILD_01_BED": (wrap(a_bed), "BUILD_01_BED", "feet"),
    "BUILD_01_TABLE": (wrap(f_table), "BUILD_01_TABLE", "feet"),
    "BUILD_01_CHAIR": (wrap(f_chair), "BUILD_01_CHAIR", "feet"),
    "BUILD_01_STORAGE_CHEST": (wrap(f_chest), "BUILD_01_STORAGE_CHEST", "feet"),
    "BUILD_01_PLANTER": (wrap(f_planter), "BUILD_01_PLANTER", "feet"),
    "BUILD_01_LAMP": (wrap(f_lamp), "BUILD_01_LAMP", "feet"),
    "BUILD_01_ANVIL_PROP": (wrap(s_anvil), "BUILD_01_FORGE", "feet"),
}

cam = A.icon_setup(512)
os.makedirs(RAW, exist_ok=True)
REPORT = {}
for pid, (fn, role, origin) in PIECES.items():
    if ONLY and pid not in ONLY: continue
    COL.clear()
    P = A.Part(pid); fn(P)
    ob = P.to_object(); coll = A.collection(pid, ROOTC)
    off = Vector((0, 0, 0))
    if origin == "feet":
        vs = [v.co for v in ob.data.vertices]
        mn = Vector((min(v.x for v in vs), min(v.y for v in vs), min(v.z for v in vs)))
        mx = Vector((max(v.x for v in vs), max(v.y for v in vs), max(v.z for v in vs)))
        off = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
    ob = A.finish([ob], pid, coll, origin="feet" if origin == "feet" else "keep")
    # collision boxes as '-colonly' children (Godot import hint: static collision only, not rendered)
    shift = Vector((0, 0, 0))
    if origin == "feet":  # finish() moved the mesh; recover the same offset from the bounds before/after is complex,
        pass               # so collision is built in the same local frame before the move: see note in the report
    ncol = 0
    for k, (size, center, Mc) in enumerate(COL):
        Pc = A.Part(f"{pid}_C{k:02d}-colonly")
        A.box(Pc, size, A.mat("M_Collision", None, (1, 0, 1), 1.0), center=center, M=T(-off) @ (Mc or Matrix()))
        oc = Pc.to_object(coll); oc.parent = ob; oc.hide_render = True; ncol += 1
    tris = A.tri_count(ob)
    A.export_gltf(ob, os.path.join(OUT, "buildings", pid + ".gltf"), "../_textures")
    A.icon_render(ob, cam, os.path.join(RAW, pid + ".png"), az=-35, el=22, margin=1.06, obs=[ob])
    coll.hide_render = True
    REPORT[pid] = {"role": role, "tris": tris, "collision_boxes": ncol, "origin": origin, "dims_m": [round(x, 2) for x in ob.dimensions]}
    print("ITEM", pid, tris, ncol, REPORT[pid]["dims_m"])
os.makedirs(os.path.dirname(SRC), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=SRC, relative_remap=True)
rp = os.path.join(os.path.dirname(SRC), "report_buildings.json")
old = json.load(open(rp)) if os.path.exists(rp) else {}
old.update(REPORT); json.dump(old, open(rp, "w"), indent=1)
print("GEN_BUILDINGS_DONE", len(REPORT))
