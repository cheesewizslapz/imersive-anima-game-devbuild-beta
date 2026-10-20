"""Art track: woodland set-dressing kit (homestead/woodland first), original procedural pieces + LOD1.
Look intent (canon ch31/ch11 + Tyler 2026-10-20 "more creative"): immersive layered growth at several heights, giant
light-transmitting leaves, green and violet together, hanging greenery, deliberate rock shapes with moss caps,
Anima as branching teal light. Original shapes; no third-party content.
blender -b --python gen_env.py -- <runtime_art_dir> <source_blend> [ids] [raw_dir]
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
ROOTC = A.collection("Env_Woodland")
T = Matrix.Translation
def RZ(d): return Matrix.Rotation(math.radians(d), 4, "Z")
def RX(d): return Matrix.Rotation(math.radians(d), 4, "X")
def RY(d): return Matrix.Rotation(math.radians(d), 4, "Y")

def leafm(name, tint, emit=0.0):
    return A.mat(name, "T_LeafAtlas_D", tint, 0.55, double=True, cut=True,
                 emit_tex="T_LeafAtlas_E" if emit else None, emit_strength=emit)
BARK_PALE = lambda: A.mat("M_Env_BarkThaelun", "T_BarkLight_D", (0.56, 0.53, 0.46), 0.85, normal="T_BarkLight_N", nstrength=0.8)
BARK_PALE_NODE = lambda: A.mat("M_Env_BarkThaelunNode", "T_BarkLight_D", (0.32, 0.3, 0.26), 0.85, normal="T_BarkLight_N")
BARK_DARK = lambda: A.mat("M_Env_BarkDark", "T_Bark_Color", (0.6, 0.52, 0.5), 0.9)
MOSS = lambda: A.mat("M_Env_Moss", "T_Moss2_Color", (1.0, 1.0, 1.0), 0.95, normal="T_Moss2_Normal")
GLOW = lambda: A.mat("M_Env_AnimaGlow", None, (0.25, 0.95, 0.85), 0.3, emit=(0.1, 0.9, 0.8), emit_strength=3.0)
ROCK = lambda: A.mat("M_Env_Rock", "T_Stone_D", (0.46, 0.46, 0.5), 0.9, normal="T_Stone_N", nstrength=1.0)

def trunk(P, base, top, r0, r1, m, node_m=None, segs=8, ring_every=0, seed=0, lean=(0, 0)):
    rnd = random.Random(seed)
    pts = []; rad = []
    for i in range(segs + 1):
        t = i / segs
        p = Vector(base).lerp(Vector(top), t) + Vector((lean[0] * math.sin(t * 3.0), lean[1] * math.sin(t * 2.2), 0))
        pts.append(p); rad.append(r0 + (r1 - r0) * t ** 0.8)
    A.tube(P, pts, rad, m, seg=10, uv_len=0.6)
    if ring_every and node_m:
        z = ring_every
        while z < (top[2] - base[2]) * 0.92:
            t = z / (top[2] - base[2]); i = min(segs - 1, int(t * segs))
            p = pts[i].lerp(pts[i + 1], t * segs - i); r = r0 + (r1 - r0) * t ** 0.8
            ring = [p + Vector((math.cos(a / 12 * 6.283), math.sin(a / 12 * 6.283), 0)) * r * 1.0 for a in range(13)]
            A.tube(P, ring, r * 0.07, node_m, seg=5)
            z += ring_every * rnd.uniform(0.85, 1.15)
    return pts, rad

def roots(P, base, r, n, m, spread=2.2, seed=0):
    rnd = random.Random(seed)
    for k in range(n):
        a = k / n * 6.283 + rnd.uniform(-0.2, 0.2)
        d = Vector((math.cos(a), math.sin(a), 0))
        pts = [Vector(base) + d * r * 0.6 + Vector((0, 0, r * 1.6)), Vector(base) + d * r * 1.3 + Vector((0, 0, r * 0.5)),
               Vector(base) + d * spread * 0.6 + Vector((0, 0, 0.05)), Vector(base) + d * spread + Vector((0, 0, -0.15))]
        A.tube(P, pts, [r * 0.42, r * 0.32, r * 0.16, r * 0.06], m, seg=6, uv_len=0.8)

def leaf_cluster(P, center, radius, n, m, cell, size, seed=0, droop=0.3, upward=True):
    rnd = random.Random(seed)
    for k in range(n):
        a = rnd.uniform(0, 360); el = rnd.uniform(-10, 50 if upward else 10)
        c = Vector(center) + Vector((math.cos(math.radians(a)), math.sin(math.radians(a)), 0)) * radius * rnd.uniform(0.2, 1.0)
        c.z += rnd.uniform(-radius * 0.25, radius * 0.25)
        s = size * rnd.uniform(0.75, 1.2)
        A.card(P, s, s, m, cell, M=T(c) @ RZ(a + 90) @ RX(90 - el - 60), bend=droop)

def hang(P, top, length, m, seed=0, count=6, spread=1.0):
    rnd = random.Random(seed)
    for k in range(count):
        p = Vector(top) + Vector((rnd.uniform(-spread, spread), rnd.uniform(-spread, spread), 0))
        L = length * rnd.uniform(0.6, 1.2)
        A.card(P, L * 0.28, L, m, 3, M=T(p) @ RZ(rnd.uniform(0, 180)), anchor="top", segs=3)

# ------------------------------------------------------------------ pieces
def e_tall_vinepillar(P):
    """Tall canopy tree (16 m): pale segmented Thaelun-family giant with buttress roots, layered fan crown,
    long hanging vine curtains (canon v02: denser overhead growth and hanging greenery)."""
    bark = BARK_PALE(); node = BARK_PALE_NODE()
    pts, rad = trunk(P, (0, 0, -0.3), (0.4, 0.2, 15.5), 0.75, 0.32, bark, node, segs=10, ring_every=1.6, seed=1, lean=(0.5, 0.3))
    roots(P, (0, 0, 0), 0.75, 6, bark, spread=3.2, seed=1)
    fan = leafm("M_Env_LeafFan_Green", (0.28, 0.55, 0.24))
    fan_v = leafm("M_Env_LeafFan_Violet", (0.42, 0.26, 0.62))
    vine = leafm("M_Env_Vine", (0.26, 0.5, 0.24))
    rnd = random.Random(3)
    for k, z in enumerate((10.0, 11.8, 13.4, 15.0)):  # branches with layered fan pads
        for j in range(3):
            a = math.radians(j * 120 + k * 47)
            st = pts[min(10, int(z / 15.5 * 10))]
            end = st + Vector((math.cos(a) * (3.4 - k * 0.5), math.sin(a) * (3.4 - k * 0.5), 1.0))
            A.tube(P, [st, st.lerp(end, 0.5) + Vector((0, 0, 0.5)), end], [0.22 - k * 0.03, 0.14, 0.07], bark, seg=6)
            leaf_cluster(P, end + Vector((0, 0, 0.2)), 1.6, 9, fan if (j + k) % 3 else fan_v, 0, 2.2, seed=k * 10 + j, droop=0.25)
            hang(P, end + Vector((0, 0, -0.1)), 4.5 + rnd.uniform(0, 2.5), vine, seed=k * 7 + j, count=3, spread=0.8)
    # Anima vein: thin glowing strand climbing the trunk
    vp = [pts[i] + Vector((math.cos(i * 0.9) * rad[i] * 1.02, math.sin(i * 0.9) * rad[i] * 1.02, 0)) for i in range(0, 8)]
    A.tube(P, vp, 0.035, GLOW(), seg=4)

def e_mid_umbrella(P):
    """Mid-canopy tree (7 m): dark twisting trunk with flat stacked umbrella pads of violet-backed heart leaves."""
    bark = BARK_DARK()
    pts, rad = trunk(P, (0, 0, -0.2), (0.6, -0.3, 6.6), 0.32, 0.12, bark, segs=8, seed=2, lean=(0.6, -0.4))
    roots(P, (0, 0, 0), 0.32, 4, bark, spread=1.3, seed=2)
    heart_g = leafm("M_Env_Heart_Green", (0.25, 0.58, 0.32), emit=0.8)
    heart_v = leafm("M_Env_Heart_Violet", (0.5, 0.28, 0.66), emit=0.8)
    for k, (z, r) in enumerate(((4.4, 2.0), (5.5, 1.6), (6.5, 1.1))):
        c = pts[min(8, int(z / 6.6 * 8))]
        for j in range(10 + 2 * (2 - k)):
            a = j / (10 + 2 * (2 - k)) * 360 + k * 13
            p = c + Vector((math.cos(math.radians(a)) * r * 0.55, math.sin(math.radians(a)) * r * 0.55, 0))
            A.card(P, r * 0.85, r * 0.9, heart_v if (j + k) % 2 else heart_g, 1, M=T(p) @ RZ(a - 90) @ RX(-80), bend=0.15)
    vp = [pts[i] + Vector((0.2, 0, 0)) for i in range(2, 7)]
    for k in range(5):
        A.bead(P, tuple(pts[2 + k] + Vector((rad[2 + k] * 0.9, 0, 0))), 0.06, GLOW(), seg=6)

def e_fiddlefern(P):
    """Understory (2.2 m): giant curled fiddleheads among teal-green fronds."""
    stem = A.mat("M_Env_FernStem", "T_BarkLight_D", (0.35, 0.55, 0.35), 0.7)
    frond = leafm("M_Env_Frond_Teal", (0.2, 0.55, 0.45))
    rnd = random.Random(4)
    for k in range(9):
        a = k * 40 + rnd.uniform(-10, 10)
        A.card(P, 0.8, 2.1 * rnd.uniform(0.75, 1.0), frond, 2, M=RZ(a) @ RX(-20 - rnd.uniform(0, 25)), bend=0.35, segs=3)
    for k in range(3):  # fiddleheads: a rising stalk ending in a tight spiral
        a = math.radians(k * 120 + 20)
        base = Vector((math.cos(a) * 0.15, math.sin(a) * 0.15, 0))
        pts = [base + Vector((0, 0, z)) for z in (0, 0.5, 1.0, 1.3)]
        for i in range(14):
            t = i / 13; ang = t * 4.5; r = 0.22 * (1 - t) + 0.02
            pts.append(base + Vector((math.cos(a) * (0.22 - r * math.cos(ang)), math.sin(a) * (0.22 - r * math.cos(ang)), 1.3 + 0.22 + r * math.sin(ang - 1.57))))
        A.tube(P, pts, [0.045] * 4 + [0.045 * (1 - i / 14) + 0.01 for i in range(14)], stem, seg=6)
    A.bead(P, (0.0, 0.0, 0.05), 0.12, MOSS(), seg=6)

def e_giant_heart(P):
    """Understory (1.8 m): giant light-transmitting heart leaves on stalks; magenta-violet with glowing vein tips."""
    stalk = A.mat("M_Env_Stalk", "T_BarkLight_D", (0.55, 0.42, 0.62), 0.7)
    lv = leafm("M_Env_GiantHeart", (0.62, 0.3, 0.68), emit=1.2)
    lg = leafm("M_Env_GiantHeart_G", (0.3, 0.6, 0.34), emit=1.2)
    rnd = random.Random(5)
    for k in range(6):
        a = k * 60 + rnd.uniform(-15, 15); h = rnd.uniform(0.6, 1.2)
        tip = Vector((math.cos(math.radians(a)) * 0.35, math.sin(math.radians(a)) * 0.35, h))
        A.tube(P, [(0, 0, 0), tip * 0.5 + Vector((0, 0, 0.1)), tip], [0.03, 0.025, 0.02], stalk, seg=5)
        s = rnd.uniform(0.9, 1.3)
        A.card(P, s, s * 1.1, lv if k % 2 else lg, 1, M=T(tip) @ RZ(a - 90) @ RX(-35 - rnd.uniform(0, 20)), bend=0.2)

def e_glowcaps(P):
    """Ground detail (0.35 m): cluster of small mushrooms with teal glowing caps (Anima), shadow casting not needed."""
    stem = A.mat("M_Env_CapStem", "T_Organic_D", (0.62, 0.58, 0.5), 0.6)
    cap = A.mat("M_Env_GlowCap", "T_Organic_D", (0.35, 0.85, 0.8), 0.4, emit=(0.08, 0.6, 0.55), emit_strength=1.5)
    rnd = random.Random(6)
    for k in range(7):
        a = rnd.uniform(0, 6.28); d = rnd.uniform(0, 0.22); h = rnd.uniform(0.05, 0.17); r = rnd.uniform(0.04, 0.09)
        M = T((math.cos(a) * d, math.sin(a) * d, 0)) @ RX(rnd.uniform(-12, 12))
        A.lathe(P, [(0.015, 0), (0.012, h * 0.6), (0.014, h)], stem, seg=6, M=M, cap_bottom=False)
        A.lathe(P, [(0.012, h), (r, h + r * 0.15), (r * 0.8, h + r * 0.55), (0.0, h + r * 0.7)], cap, seg=10, M=M, cap_bottom=False)

def e_bellflower(P):
    """Ground detail (0.7 m): drooping violet bells with a glowing Anima seed inside."""
    stem = A.mat("M_Env_BellStem", None, (0.3, 0.55, 0.3), 0.6)
    bell = A.mat("M_Env_Bell", "T_Organic_D", (0.75, 0.45, 0.95), 0.45, emit=(0.15, 0.05, 0.25), emit_strength=1.0)
    rnd = random.Random(7)
    for k in range(5):
        a = k * 72 + rnd.uniform(-20, 20); h = rnd.uniform(0.45, 0.7)
        tip = Vector((math.cos(math.radians(a)) * 0.18, math.sin(math.radians(a)) * 0.18, h))
        A.tube(P, [(0, 0, 0), (tip.x * 0.3, tip.y * 0.3, h * 0.8), (tip.x, tip.y, h + 0.05), tip], 0.008, stem, seg=4)
        A.lathe(P, [(0.0, 0.0), (0.03, -0.01), (0.05, -0.06), (0.07, -0.1), (0.055, -0.095)], bell, seg=8, M=T(tip), cap_bottom=False, cap_top=False)
        A.bead(P, tuple(tip + Vector((0, 0, -0.08))), 0.014, GLOW(), seg=5)
    A.card(P, 0.4, 0.35, leafm("M_Env_LeafFan_Green", (0.28, 0.55, 0.24)), 0, M=RZ(30) @ RX(-55), bend=0.1)

def e_rock_outcrop(P):
    """Rock (4 m): stacked slab outcrop with moss caps, deliberate large shapes (canon ch31)."""
    rm = ROCK(); mm = MOSS()
    faces = []
    for k, (c, r, st, sd) in enumerate((((0, 0, 0.6), 1.6, (1.3, 1.0, 0.45), 11), ((0.5, 0.3, 1.45), 1.2, (1.2, 0.95, 0.4), 12),
                                       ((-0.2, -0.2, 2.15), 0.85, (1.25, 0.9, 0.42), 13), ((1.6, -0.6, 0.3), 0.7, (1.0, 1.0, 0.6), 14))):
        faces += A.rock(P, r, rm, center=c, stretch=st, subdiv=2, rough=0.35, seed=sd, uvscale=0.7)
    mi = P.mi(mm)
    for f in faces:
        if f.is_valid and f.normal.z > 0.72:
            f.material_index = mi
    # a few fern cards growing from the crevices
    fr = leafm("M_Env_Frond_Teal", (0.2, 0.55, 0.45))
    for k, p in enumerate(((1.0, -0.6, 1.0), (-1.2, 0.5, 1.4), (0.2, 0.9, 1.9))):
        A.card(P, 0.5, 0.9, fr, 2, M=T(p) @ RZ(k * 100) @ RX(-30), bend=0.3)

def e_path_edge(P):
    """Path edging (1.2 m strip): three flat-topped stones, moss on top, small fan sprout."""
    rm = ROCK(); mm = MOSS()
    faces = []
    for k in range(3):
        faces += A.rock(P, 0.22, rm, center=(k * 0.42 - 0.42, 0.03 * (k % 2), 0.08), stretch=(1.2, 0.9, 0.55), subdiv=1, rough=0.3, seed=20 + k, uvscale=2)
    mi = P.mi(mm)
    for f in faces:
        if f.is_valid and f.normal.z > 0.75:
            f.material_index = mi
    A.card(P, 0.35, 0.3, leafm("M_Env_LeafFan_Green", (0.28, 0.55, 0.24)), 0, M=T((0.2, 0.15, 0.05)) @ RX(-40), bend=0.1)

def e_root_arch(P):
    """Root arch (3.5 m span): a buttress root arching over a path, moss on its back, sprouts and one Anima vein."""
    bark = BARK_PALE()
    pts = [Vector((-1.8, 0, -0.2)), Vector((-1.4, 0.1, 1.1)), Vector((-0.4, 0.0, 2.2)), Vector((0.6, -0.1, 2.3)), Vector((1.5, 0.0, 1.2)), Vector((1.9, 0.1, -0.2))]
    A.tube(P, pts, [0.42, 0.36, 0.3, 0.28, 0.32, 0.4], bark, seg=10, uv_len=0.8)
    A.tube(P, [p + Vector((0, 0, 0.24)) for p in pts[1:5]], [0.16, 0.14, 0.13, 0.15], MOSS(), seg=6)
    A.tube(P, [p + Vector((0, -0.3, 0.05)) for p in pts], 0.03, GLOW(), seg=4)
    fan = leafm("M_Env_LeafFan_Green", (0.28, 0.55, 0.24))
    for k, p in enumerate(pts[1:5]):
        A.card(P, 0.7, 0.6, fan, 0, M=T(p + Vector((0, 0, 0.3))) @ RZ(k * 70) @ RX(-30), bend=0.1)
    hang(P, pts[2] + Vector((0, 0, -0.2)), 1.6, leafm("M_Env_Vine", (0.26, 0.5, 0.24)), seed=9, count=4, spread=0.5)

def e_fallen_log(P):
    """Fallen log (4.5 m): segmented pale trunk on its side with shelf fungi and moss."""
    bark = BARK_PALE(); node = BARK_PALE_NODE(); end = A.mat("M_Env_EndGrain", "T_EndGrain_D", (0.85, 0.78, 0.62), 0.8)
    prof = []
    for s in range(6):
        prof += [(0.42 * (1 - s * 0.04), s * 0.75), (0.45 * (1 - s * 0.04), s * 0.75 + 0.68)]
    A.lathe(P, prof, bark, seg=12, M=T((-2.2, 0, 0.36)) @ RY(90), cap_bottom=end, cap_top=end, jitter=0.03, seed=3, vscale=4)
    shelf = A.mat("M_Env_ShelfFungus", "T_Organic_D", (1.0, 0.7, 0.35), 0.5, emit=(0.3, 0.12, 0.0), emit_strength=0.5)
    rnd = random.Random(8)
    for k in range(7):
        x = rnd.uniform(-1.8, 1.8)
        A.lathe(P, [(0.0, 0), (0.18, 0.0), (0.2, 0.02), (0.0, 0.05)], shelf, seg=8, M=T((x, -0.43, 0.36 + rnd.uniform(-0.1, 0.25))) @ RX(-8), scale_xy=(1.0, 0.6), cap_bottom=False, cap_top=False)
    A.rock(P, 0.45, MOSS(), center=(0.4, 0.05, 0.72), stretch=(3.2, 0.9, 0.25), subdiv=2, rough=0.2, seed=4, facet=False, uvscale=0.5)

PIECES = {
    "ENV_WL_TallVinePillar": (e_tall_vinepillar, "tall canopy tree", True),
    "ENV_WL_MidUmbrella": (e_mid_umbrella, "mid canopy tree", True),
    "ENV_WL_FiddleFern": (e_fiddlefern, "understory", False),
    "ENV_WL_GiantHeartLeaf": (e_giant_heart, "understory", False),
    "ENV_WL_GlowcapCluster": (e_glowcaps, "ground detail", False),
    "ENV_WL_BellFlower": (e_bellflower, "ground detail", False),
    "ENV_WL_RockOutcrop": (e_rock_outcrop, "rock outcrop", True),
    "ENV_WL_PathEdgeStones": (e_path_edge, "path edge", False),
    "ENV_WL_RootArch": (e_root_arch, "root arch / sightline break", True),
    "ENV_WL_FallenLog": (e_fallen_log, "fallen log / cover", True),
}

cam = A.icon_setup(512)
os.makedirs(RAW, exist_ok=True)
REPORT = {}
for pid, (fn, role, lod) in PIECES.items():
    if ONLY and pid not in ONLY: continue
    P = A.Part(pid); fn(P)
    ob = P.to_object(); coll = A.collection(pid, ROOTC)
    ob = A.finish([ob], pid, coll, origin="keep")
    tris = A.tri_count(ob)
    A.export_gltf(ob, os.path.join(OUT, "env", pid + ".gltf"), "../_textures")
    lod_tris = None
    if lod:
        lo = ob.copy(); lo.data = ob.data.copy(); lo.name = pid + "_LOD1"; coll.objects.link(lo)
        d = lo.modifiers.new("dec", "DECIMATE"); d.ratio = 0.4
        bpy.context.view_layer.update()
        dg = bpy.context.evaluated_depsgraph_get(); me = lo.evaluated_get(dg).to_mesh(); me.calc_loop_triangles(); lod_tris = len(me.loop_triangles); lo.evaluated_get(dg).to_mesh_clear()
        A.export_gltf(lo, os.path.join(OUT, "env", pid + "_LOD1.gltf"), "../_textures")
        lo.hide_render = True
    A.icon_render(ob, cam, os.path.join(RAW, pid + ".png"), az=-30, el=14, margin=1.08)
    coll.hide_render = True
    REPORT[pid] = {"role": role, "tris": tris, "lod1_tris": lod_tris, "dims_m": [round(x, 2) for x in ob.dimensions]}
    print("ITEM", pid, tris, lod_tris, REPORT[pid]["dims_m"])
os.makedirs(os.path.dirname(SRC), exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=SRC, relative_remap=True)
rp = os.path.join(os.path.dirname(SRC), "report_env.json")
old = json.load(open(rp)) if os.path.exists(rp) else {}
old.update(REPORT); json.dump(old, open(rp, "w"), indent=1)
print("GEN_ENV_DONE", len(REPORT))
