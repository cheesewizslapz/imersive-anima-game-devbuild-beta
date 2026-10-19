# The M map pictures and places for the hub and the three regions (map helper, Oct 11, 2026).
#   python3 -I tools/map/make_maps.py <project folder> [hub|nile|skyspine|hollowmaw ...]
# Writes data/map/<id>_map.jpg (+ hub_map_near.jpg, the clearing up close) and data/map/<id>_places.json
# (travel places with a type and a zoom tier, area names, the picture's frame). Grown from make_hub_map_v1.py.
# Coordinates are Godot world (x east, z south). Places are moved onto dry, gentle ground with the real heights.
import json, math, os, sys, time
import numpy as np
import cv2
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import map_paint as mp

PROJ = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else ".")
B = os.environ.get("ANIMA_BUILD_DIR") or os.path.abspath(os.path.join(PROJ, "..", ".."))   # the build folder (wk_map/proj -> build)
OUT = os.path.join(PROJ, "data", "map")
os.makedirs(OUT, exist_ok=True)
T0 = time.time()


def log(*a):
    print("[%5.1fs]" % (time.time() - T0), *a, flush=True)


# ------------------------------------------------------------------------------------------------ region data
class Region:
    def __init__(self, rid, maps_dir, h_scale, h_offset, origin_xz, water_cols, contour, ex):
        self.id = rid
        self.dir = maps_dir
        self.meta = json.load(open(os.path.join(maps_dir, "region_meta.json")))
        self.h = mp.load_height(os.path.join(maps_dir, "region_height_4096.r16"), h_scale, h_offset)
        self.col, self.glow = mp.load_rgb(os.path.join(maps_dir, "region_colour_4096.png"))
        self.wm = mp.load_u8(os.path.join(maps_dir, "region_water_mask_4096.png"))
        wl = mp.load_u16(os.path.join(maps_dir, "region_water_level_4096.png"))
        self.wl = np.where(wl > 0, wl * h_scale + h_offset, -1e4).astype(np.float32)
        self.biome = mp.load_u8(os.path.join(maps_dir, "region_biome_4096.png"))
        self.ox, self.oz = origin_xz          # Godot (x, z) of pixel (0, 0)
        self.water_cols = water_cols          # water mask id -> (shallow, deep, depth_full)
        self.contour = contour                # (step, index every n)
        self.ex = ex
        self.plants = []                      # (kind, x, z, scale)
        self.extras = []                      # callables(painter, box) drawn last

    def ij(self, x, z):
        return int(round(x - self.ox)), int(round(z - self.oz))

    def H(self, x, z):
        i, j = self.ij(x, z)
        return float(self.h[min(4095, max(0, j)), min(4095, max(0, i))])

    def wet(self, x, z, r=3):
        i, j = self.ij(x, z)
        return bool(self.wm[max(0, j - r):j + r + 1, max(0, i - r):i + r + 1].max() > 0)

    def steep(self, x, z, lim=1.6):
        i, j = self.ij(x, z)
        p = self.h[max(0, j - 2):j + 3, max(0, i - 2):i + 3]
        return float(p.max() - p.min()) > lim

    def dry_near(self, x, z, maxr=60, lim=1.6):
        if not self.wet(x, z) and not self.steep(x, z, lim):
            return x, z
        for r in range(2, maxr, 2):
            best = None
            for k in range(0, 360, 15):
                a = math.radians(k)
                xx, zz = x + r * math.cos(a), z + r * math.sin(a)
                if not self.wet(xx, zz) and not self.steep(xx, zz, lim):
                    best = (xx, zz)
                    break
            if best:
                return best
        return x, z


PLANT_STYLE = {
    # kind: (layer, base radius m, colour RGB, glow colour or None)
    "tree_titan_buttress": ("tree", 6.5, (34, 102, 74), None),
    "tree_fan_palm": ("tree", 3.8, (74, 156, 78), None),
    "tree_lantern_twist": ("tree", 3.8, (36, 150, 140), (1.0, 0.78, 0.35)),
    "tree_giant_mushroom": ("tree", 4.8, (156, 92, 206), (0.75, 0.45, 1.0)),
    "tree_crystal_leaf": ("tree", 3.4, (110, 212, 232), (0.45, 0.95, 1.0)),
    "tree_tube_coral": ("tree", 2.6, (232, 122, 162), (1.0, 0.5, 0.7)),
    "tree_palm": ("tree", 3.4, (88, 160, 82), None),
    "tree_needle": ("tree", 2.4, (40, 96, 92), None),
    "tree_rim": ("tree", 2.6, (110, 140, 70), None),
    "under_fern": ("under", 1.5, (58, 128, 72), None),
    "under_fern_blue": ("under", 1.5, (58, 118, 140), None),
    "under_shrub": ("under", 1.3, (66, 140, 70), None),
    "under_shrub_teal": ("under", 1.3, (52, 140, 128), None),
    "under_broadleaf": ("under", 1.1, (82, 152, 74), None),
    "rock": ("rock", 1.6, (150, 146, 168), None),
    "rock_big": ("rock", 3.0, (140, 134, 160), None),
    "glow_shroom": ("glow", 2.0, None, (0.78, 0.42, 1.0)),
    "glow_crystal": ("glow", 2.4, None, (0.35, 0.95, 1.0)),
    "glow_crystal_magenta": ("glow", 2.4, None, (1.0, 0.4, 0.85)),
    "glow_flower": ("glow", 1.6, None, (1.0, 0.85, 0.4)),
    "lily": ("small", 0.7, (96, 170, 96), None),
    "reed": ("small", 0.6, (150, 160, 80), None),
    "path_stone": ("small", 0.55, (226, 214, 190), None),
    "root": ("small", 0.9, (120, 82, 60), None),
}


def flora_kind(species):
    s = species
    for k in ("titan_buttress", "fan_palm", "lantern_twist", "giant_mushroom", "crystal_leaf", "tube_coral"):
        if k in s:
            return "tree_" + k
    if "fern_giant_blue" in s: return "under_fern_blue"
    if "fern" in s: return "under_fern"
    if "shrub_jungle_teal" in s: return "under_shrub_teal"
    if "shrub" in s: return "under_shrub"
    if "broadleaf" in s: return "under_broadleaf"
    if "rock_medium" in s: return "rock_big"
    if "boulder" in s and "pebbles" not in s: return "rock"
    if "shroom" in s: return "glow_shroom"
    if "crystal_cluster_magenta" in s: return "glow_crystal_magenta"
    if "crystal" in s: return "glow_crystal"
    if "flower" in s: return "glow_flower"
    if "lily" in s: return "lily"
    if "reeds" in s: return "reed"
    if "path_stone" in s or "polish_stones" in s: return "path_stone"
    if "root_surface" in s: return "root"
    return None


def load_flora(folder):
    out = []
    counts = {}
    for f in sorted(os.listdir(folder)):
        if not f.endswith(".json"):
            continue
        d = json.load(open(os.path.join(folder, f)))
        kind = flora_kind(f)
        if kind is None:
            continue
        ox, oz = d.get("origin", [0.0, 26.0])
        for key, rows in d["chunks"].items():
            size, ij = key.split(":")
            ci, cj = (int(v) for v in ij.split(","))
            cx, cz = ox + ci * float(size), oz + cj * float(size)
            for r in rows:
                out.append((kind, cx + r[0], cz + r[2], float(r[4])))
        counts[kind] = counts.get(kind, 0) + sum(len(v) for v in d["chunks"].values())
    log("flora", len(out), counts)
    return out


# ------------------------------------------------------------------------------------------------ painting
def paint_box(R, x0, z0, size_m, n, near=False):
    """Paint the square of size_m metres whose north-west corner is Godot (x0, z0) at n x n pixels."""
    i0, j0 = int(round(x0 - R.ox)), int(round(z0 - R.oz))
    s = int(size_m)
    sl = (slice(j0, j0 + s), slice(i0, i0 + s))
    interp = cv2.INTER_CUBIC if n > s else cv2.INTER_AREA
    rs = lambda a: cv2.resize(np.ascontiguousarray(a), (n, n), interpolation=interp)
    rn = lambda a: cv2.resize(np.ascontiguousarray(a), (n, n), interpolation=cv2.INTER_NEAREST)
    mpp = size_m / n
    h = rs(R.h[sl])
    col = rs(R.col[sl])
    if n > s:   # up close the 1 m terrain data gets a light blur so its pixels do not show
        h = cv2.GaussianBlur(h, (0, 0), n / s * 0.6)
        col = cv2.GaussianBlur(col, (0, 0), n / s * 0.5)
    wm = rn(R.wm[sl])
    wl = rn(R.wl[sl])
    bio = rn(R.biome[sl])
    band, gx, gz = mp.hillshade(h, mpp, R.ex)
    slope = np.sqrt(gx * gx + gz * gz)
    ao = mp.relief_ao(h, mpp, 40.0, 0.004 if R.id != "hub" else 0.012)
    img = col * band[..., None] * ao[..., None] * 1.06
    # glowing ground (skyspine's colour alpha)
    if R.glow is not None:
        g = rs(R.glow[sl])
        img = mp.screen(img, g[..., None] * np.array([0.25, 0.55, 0.65], np.float32))
    # cliffs: ink wash on very steep ground, a crisp line along the top edge
    cliff = np.clip((slope - 0.9) / 0.8, 0.0, 1.0)
    img = mp.blend(img, (0.16, 0.12, 0.2), cliff * 0.28)
    cm = (slope > 1.1).astype(np.uint8)
    edge = cm - cv2.erode(cm, np.ones((3, 3), np.uint8))
    top = edge.astype(np.float32) * (cv2.GaussianBlur(h, (0, 0), 3) < h + 0.5)
    img = mp.blend(img, (0.1, 0.07, 0.14), top * 0.35)
    # contours (thin ink every step, a stronger index line)
    step, idx = R.contour
    if near:
        step, idx = 2.0, 5
    c1 = mp.contour_mask(h, step, mpp, slope)
    c5 = mp.contour_mask(h, step * idx, mpp, slope, 1.2)
    dry = (wm == 0).astype(np.float32)
    img = mp.blend(img, (0.12, 0.09, 0.16), c1 * 0.2 * dry)
    img = mp.blend(img, (0.12, 0.09, 0.16), c5 * 0.42 * dry)
    # sand bars and beaches: a stipple edge
    for sid in R.sand_ids:
        sm = (bio == sid).astype(np.uint8)
        e = cv2.dilate(sm, np.ones((3, 3), np.uint8)) - sm
        img = mp.blend(img, (0.55, 0.42, 0.3), e.astype(np.float32) * 0.5)
    # water
    for wid, (sh, dp, full) in R.water_cols.items():
        m = wm == wid
        if not m.any():
            continue
        depth = np.where(m, np.maximum(wl - h, 0.0), 0.0)
        img = mp.water_paint(img, m, depth, sh, dp, full)
    pic = mp.to_u8(img)
    P = mp.Painter(pic, (x0, z0), mpp)
    # trails (under the canopy, which hangs over them a little)
    for pts, w in R.trails:
        P.line(pts, (64, 40, 30), max(2.0, (w + 2.4) / mpp))
        P.line(pts, (240, 214, 160), max(1.2, w / mpp))
    # plants: undergrowth, rocks, trees (big ones last so they sit on top), small things
    inb = lambda x, z, r: x0 - r <= x <= x0 + size_m + r and z0 - r <= z <= z0 + size_m + r
    glows = {}
    order = {"under": 0, "small": 1, "rock": 2, "tree": 3}
    items = sorted((p for p in R.plants if inb(p[1], p[2], 12)), key=lambda p: (order.get(PLANT_STYLE[p[0]][0], 9), PLANT_STYLE[p[0]][1] * p[3]))
    min_r = mpp * 0.45
    for kind, x, z, sc in items:
        layer, br, c, gc = PLANT_STYLE[kind]
        r = br * sc
        if layer == "under":
            if r < min_r:
                continue
            P.circle(x + r * 0.25, z + r * 0.25, r, mp.shade(c, 0.6))
            P.circle(x, z, r, c)
        elif layer == "small":
            if mpp > 0.6 and kind != "lily":
                continue
            if kind == "root":
                P.line([(x - r * 1.6, z), (x + r * 1.6, z + r * 0.3)], c, max(1.0, r / mpp))
            else:
                P.circle(x, z, max(r, mpp * 0.5), c)
        elif layer == "rock":
            P.rock(x, z, r)
        elif layer == "tree":
            P.crown(x, z, r, c)
        if gc is not None:
            glows.setdefault(gc, []).append((x, z, 0.5 if layer != "tree" else 0.35))
    log(R.id, "box", (x0, z0, size_m, n), "plants drawn", len(items))
    for f in R.extras:
        f(P, near)
    img = P.a.astype(np.float32) / 255.0
    for gc, pts in glows.items():
        img = mp.screen(img, mp.glow_layer(n, pts, (x0, z0), mpp, gc, max(2.0, 2.0 * mpp), 0.3 if mpp > 0.6 else 0.45))
    for gc, pts, rad, k in R.extra_glows:
        img = mp.screen(img, mp.glow_layer(n, pts, (x0, z0), mpp, gc, rad, k))
    pic = mp.to_u8(img)
    # a soft vignette on the outer 3 % so the map's edge reads as paper, not a cut
    if not near:
        yy, xx = np.mgrid[0:n, 0:n].astype(np.float32) / n
        d = np.minimum(np.minimum(xx, 1 - xx), np.minimum(yy, 1 - yy))
        v = np.clip(d / 0.03, 0, 1)[..., None]
        pic = (pic * (0.75 + 0.25 * v)).astype(np.uint8)
    return pic


def save_jpg(pic, name, q=88):
    Image.fromarray(pic).save(os.path.join(OUT, name), quality=q, optimize=True)
    log("wrote", name, pic.shape, "%.1f MB" % (os.path.getsize(os.path.join(OUT, name)) / 1e6))


# ------------------------------------------------------------------------------------------------ places
def finish_place(R, p, lim=1.6):
    if p.get("interior"):
        return p
    x, z = R.dry_near(p["x"], p["z"], lim=lim)
    p["x"], p["z"] = round(float(x), 1), round(float(z), 1)
    p["ground_y"] = round(R.H(x, z), 2)
    return p


def write_places(R, title, subtitle, image_name, n, size_m, places, labels, extra=None):
    out = {
        "about": "M map for %s (map helper, Oct 11, 2026). Godot world coordinates. type = icon; tier 0 shows always, "
                 "1 when zoomed in, 2 up close. Outdoor places take their height from Terrain3D when you arrive." % title,
        "region": R.id, "title": title, "subtitle": subtitle,
        "map_image": "res://data/map/" + image_name, "map_px": n, "map_size_m": size_m,
        "map_origin_godot": [float(R.ox), float(R.oz)], "meters_per_pixel": size_m / n,
        "places": places, "labels": labels,
    }
    if extra:
        out.update(extra)
    fn = os.path.join(OUT, "%s_places.json" % R.id)
    json.dump(out, open(fn, "w"), indent=1)
    log("wrote", os.path.basename(fn), len(places), "places", len(labels), "labels")
    for p in places:
        log("  ", p["id"], p["type"], p["tier"], p["x"], p["z"], p.get("ground_y"), "wet" if R.wet(p["x"], p["z"]) and not p.get("interior") else "")


def L(text, x, z, kind="area", tier=0, size=1.0):
    return {"text": text, "x": round(float(x), 1), "z": round(float(z), 1), "kind": kind, "tier": tier, "size": size}


def densest(R, kinds, cell=256, k=2, min_sep=700, box=None):
    """Centres of the k densest cells for some plant kinds (for naming districts)."""
    g = {}
    for kind, x, z, s in R.plants:
        if kind in kinds:
            key = (int((x + 2048) // cell), int((z + 2048) // cell))
            g[key] = g.get(key, 0) + 1
    best = []
    for key, c in sorted(g.items(), key=lambda kv: -kv[1]):
        cx, cz = key[0] * cell - 2048 + cell / 2, key[1] * cell - 2048 + cell / 2
        if box and not (box[0] < cx < box[2] and box[1] < cz < box[3]):
            continue
        if all(math.hypot(cx - bx, cz - bz) > min_sep for bx, bz, _ in best):
            best.append((cx, cz, c))
        if len(best) >= k:
            break
    return best


# ------------------------------------------------------------------------------------------------ hub
GZ = (-16.0, 38.0, 126.87)   # gazebo v2 (Oct 12): centre x, z and rot_y (front stair toward the clearing centre)


def make_hub():
    R = Region("hub", os.path.join(B, "world_data", "out", "region_hub"), 0.01, -60.0, (-2048.0, -2022.0),
               {1: ((0.36, 0.72, 0.78), (0.16, 0.44, 0.66), 8.0)}, (10.0, 5), 1.9)
    # every water class shares mask value 1 in the hub, so the biome tells the oxbow (algae green) apart
    R.wm = R.wm.copy()
    R.wm[(R.wm > 0) & (R.biome == 1)] = 2
    R.wm[(R.wm > 0) & (R.biome == 2)] = 3
    R.water_cols = {1: ((0.36, 0.74, 0.8), (0.14, 0.42, 0.66), 8.0),
                    2: ((0.42, 0.8, 0.66), (0.18, 0.55, 0.52), 6.0),
                    3: ((0.5, 0.9, 0.92), (0.22, 0.62, 0.8), 4.0)}
    R.sand_ids = [3]
    m = R.meta
    R.trails = [([(p[0], p[1] + 26.0) for p in t["points"]], float(t["width_m"])) for t in m["trails"].values()]
    R.plants = load_flora(os.path.join(PROJ, "data", "flora"))
    wf = m["waterfall"]
    lip = (wf["lip"][0], wf["lip"][1] + 26)
    base = (wf["cliff_base_end_of_chute"][0], wf["cliff_base_end_of_chute"][1] + 26)
    pool = (wf["pool_centre"][0], wf["pool_centre"][1] + 26)
    R.extra_glows = [((0.7, 0.95, 1.0), [(pool[0], pool[1], 6.0), (base[0], base[1], 4.0)], 14.0, 0.6),
                     ((0.25, 0.94, 0.85), [(GZ[0], GZ[1], 1.0)], 2.5, 0.7)]

    def structures(P, near):
        # waterfall chute: white water down the cliff, a spray ring round the plunge pool
        P.line([lip, ((lip[0] + base[0]) / 2 + 1.5, (lip[1] + base[1]) / 2), base], (120, 200, 230), 9.0 / P.mpp)
        P.line([lip, base], (236, 252, 255), 4.5 / P.mpp)
        for k in range(10):
            a = k / 10 * math.tau
            P.circle(pool[0] + math.cos(a) * 19, pool[1] + math.sin(a) * 19, 3.0, (230, 248, 255))
        # the garage under its moss mound: mound, roof, skylight strip, the big door facing the clearing
        P.poly([(math.cos(a) * 25 + 0.0, math.sin(a) * 23 - 1.5) for a in np.linspace(0, math.tau, 48)], (60, 112, 66))
        P.poly([(math.cos(a) * 21.5, math.sin(a) * 19.5 - 2.5) for a in np.linspace(0, math.tau, 48)], (86, 146, 78))
        P.poly([(math.cos(a) * 15.5 - 3.0, math.sin(a) * 13.0 - 6.0) for a in np.linspace(math.pi * 0.9, math.pi * 1.6, 12)] + [(-2.0, -4.0)], (118, 176, 96))
        roof = [(-14.8, -13.7), (14.8, -13.7), (14.8, 13.7), (-14.8, 13.7)]
        P.poly([(x + 1.2, z + 1.2) for x, z in roof], (34, 50, 40))
        P.poly(roof, (98, 150, 92))
        for k in range(-3, 4):   # moss shingles on the roof
            P.line([(-14.0, k * 3.6), (14.0, k * 3.6)], (78, 126, 76), 0.5 / P.mpp)
        P.poly(roof, (40, 46, 60), True, 0.6 / P.mpp)
        P.poly([(-9.0, -5.0), (9.0, -5.0), (9.0, 3.0), (-9.0, 3.0)], (150, 226, 230))
        P.poly([(-9.0, -5.0), (9.0, -5.0), (9.0, 3.0), (-9.0, 3.0)], (40, 70, 90), True, 0.35 / P.mpp)
        P.line([(-5.5, 14.2), (5.5, 14.2)], (255, 200, 110), 1.2 / P.mpp)
        # gazebo (v2, Oct 12): the two-tier octagon roof (corners 7.8 m out), the cupola and the glowing orb,
        # the front stair toward the clearing centre
        def gzp(lx, ly):     # the model's Blender (x, y) -> Godot world (x, z)
            gx, gz_ = lx, -ly
            a = math.radians(GZ[2])
            return (GZ[0] + gx * math.cos(a) + gz_ * math.sin(a), GZ[1] - gx * math.sin(a) + gz_ * math.cos(a))
        stair = [gzp(-2.0, -6.0), gzp(2.0, -6.0), gzp(2.0, -7.2), gzp(-2.0, -7.2)]
        P.poly(stair, (150, 104, 66))
        oc = [gzp(math.cos(a) * 7.8, math.sin(a) * 7.8) for a in np.linspace(0, math.tau, 9)[:-1] + math.pi / 8]
        up = [gzp(math.cos(a) * 4.4, math.sin(a) * 4.4) for a in np.linspace(0, math.tau, 9)[:-1] + math.pi / 8]
        P.poly([(x + 0.9, z + 0.9) for x, z in oc], (60, 40, 32))
        P.poly(oc, (196, 132, 82))
        for x, z in oc:
            P.line([(GZ[0], GZ[1]), (x, z)], (150, 96, 60), max(1.0, 0.25 / P.mpp))
        P.poly(up, (214, 156, 96))
        P.poly(up, (150, 96, 60), True, max(1.0, 0.25 / P.mpp))
        P.circle(GZ[0], GZ[1], 1.6, (214, 156, 96))
        P.circle(GZ[0], GZ[1], 1.0, (90, 240, 220))
        # root arches over the path (two big ones near the clearing)
        for (x, z) in R.arches:
            P.line([(x - 4, z + 1), (x - 2, z - 1.5), (x + 2, z - 1.5), (x + 4, z + 1)], (70, 44, 32), 2.2 / P.mpp)
            P.line([(x - 4, z + 1), (x - 2, z - 1.5), (x + 2, z - 1.5), (x + 4, z + 1)], (150, 104, 70), 1.2 / P.mpp)

    R.arches = []
    arch_file = os.path.join(PROJ, "data", "flora", "near_root_surface_arch.json")
    if os.path.exists(arch_file):
        d = json.load(open(arch_file))
        for key, rows in d["chunks"].items():
            size, ij = key.split(":")
            ci, cj = (int(v) for v in ij.split(","))
            for r in rows:
                R.arches.append((ci * float(size) + r[0], 26.0 + cj * float(size) + r[2]))
    R.extras = [structures]
    t = time.time()
    save_jpg(paint_box(R, -2048.0, -2022.0, 4096, 4096), "hub_map.jpg", 86)
    save_jpg(paint_box(R, -128.0, -118.0, 256, 2048, near=True), "hub_map_near.jpg", 88)
    log("hub painted in %.0f s" % (time.time() - t))

    lake = m["oxbow_lakes"][0]
    lc = (lake["centre"][0], lake["centre"][1] + 26)
    r0 = lake["radius_m"] + 24
    dv = np.array([0 - lc[0], 26 - lc[1]]); dv = dv / np.linalg.norm(dv)
    te = m["trails"]["trail_east"]["points"][-1]
    tw = m["trails"]["trail_west"]["points"]
    P = [
        {"id": "garage", "name": "Garage", "note": "inside the big door", "type": "home", "tier": 0, "x": 0.0, "y": 0.05, "z": 10.6, "look": [0, 1, 0], "interior": True},
        {"id": "loft", "name": "Loft lounge", "note": "up the spiral stair", "type": "home", "tier": 1, "x": -2.6, "y": 4.05, "z": -7.6, "look": [-9.2, 4.5, -11.2], "interior": True},
        {"id": "clearing", "name": "Clearing", "note": "in front of the garage", "type": "plaza", "tier": 0, "x": 2.0, "z": 40.0, "look": [-1, 4.4, 8]},
        {"id": "gazebo", "name": "Gazebo & holotable", "note": "E at the table: travel the planet", "type": "pad", "tier": 1, "x": -8.476, "z": 32.357, "look": [-16.0, 2.0, 38.0]},
        {"id": "glade", "name": "Giant's glade", "note": "the mossback lives here", "type": "creature", "tier": 1, "x": 28.0, "z": 31.0, "look": [40, 3, 28]},
        {"id": "root_arches", "name": "Root arches", "note": "roots arching out of the ground by the glade", "type": "landmark", "tier": 2, "x": -40.0, "z": 64.0, "look": [-120, 0, 60]},
        {"id": "river", "name": "River bank", "note": "the Lumen River, the alien Amazon", "type": "water", "tier": 0, "x": -540.0, "z": 590.0, "look": [-660, -38, 800]},
        {"id": "sandbar", "name": "Peach sandbar", "note": "a beach on the river's inner bend", "type": "view", "tier": 1, "x": 0.0, "z": 0.0, "look": [0, -38, 0]},
        {"id": "waterfall", "name": "Waterfall", "note": "plunge pool view", "type": "falls", "tier": 0, "x": 700.0, "z": -770.0, "look": [707, 45, -905]},
        {"id": "falls_top", "name": "Top of the falls", "note": "plateau above the cliff", "type": "view", "tier": 0, "x": lip[0] - 40.0, "z": lip[1] - 30.0, "look": [0, 0, 26]},
        {"id": "east_trail", "name": "East trail end", "note": "1.2 km trail to the falls", "type": "trail", "tier": 1, "x": te[0], "z": te[1] + 26 + 20, "look": [pool[0], 0, pool[1]]},
        {"id": "lake", "name": "Oxbow lake", "note": "far west", "type": "water", "tier": 0, "x": float(lc[0] + dv[0] * r0), "z": float(lc[1] + dv[1] * r0), "look": [lc[0], -37, lc[1]]},
        {"id": "west_trail", "name": "West trail end", "note": "1.6 km trail from the clearing", "type": "trail", "tier": 1, "x": -1518.3, "z": 545.0, "look": [0, 0, 26]},
    ]
    # the sandbar: the biggest sand patch near the river's nearest point to the clearing
    sand = np.argwhere(R.biome == 3)
    near_pt = np.array([-646.3 + 2048, 748.9 + 2048])
    if len(sand):
        dd = np.hypot(sand[:, 1] - near_pt[0], sand[:, 0] - near_pt[1])
        j, i = sand[int(np.argmin(dd + (dd < 60) * 1e4))]
        P[7]["x"], P[7]["z"] = float(i - 2048), float(j - 2048 + 26)
    # the root arches: the real arch nearest the clearing
    if R.arches:
        ax, az = min(R.arches, key=lambda a: math.hypot(a[0], a[1] - 26))
        P[5]["x"], P[5]["z"] = ax + 3.0, az + 4.0
    P = [finish_place(R, p) for p in P]
    river_c = m["river"]["centreline"]
    rc = river_c[len(river_c) // 2]
    labels = [
        L("GLOWCANOPY JUNGLE", 0, -260, "region", 0, 1.6),
        L("Lumen River", -200, 860, "water", 0, 1.3),
        L("Lumen River", -1450, 1100, "water", 1, 1.1),
        L("Mirrorgreen Oxbow", lc[0], lc[1] - 150, "water", 0, 1.0),
        L("Veilstep Plateau", 760, -1350, "area", 0, 1.3),
        L("Shimmerfall", pool[0] + 40, pool[1] + 20, "feature", 1, 0.9),
        L("Plunge pool", pool[0] - 10, pool[1] + 40, "feature", 2, 0.75),
        L("the cliff", lip[0] - 180, lip[1] + 10, "feature", 2, 0.75),
        L("Anima Garage", 0, -22, "feature", 1, 0.9),
        L("Gazebo", -16.0, 48.5, "feature", 2, 0.75),
        L("stone path", 3, 54, "feature", 2, 0.7),
        L("East trail", 340, -420, "feature", 1, 0.8),
        L("West trail", -800, 120, "feature", 1, 0.8),
    ]
    named = [("Titanroot Deeps", ["tree_titan_buttress"]), ("Lanternwood", ["tree_lantern_twist"]),
             ("Fanpalm Reach", ["tree_fan_palm"]), ("Mushveil Hollow", ["tree_giant_mushroom", "glow_shroom"]),
             ("Crystalfrond Grove", ["tree_crystal_leaf"])]
    used = []
    for nm, kinds in named:
        for cx, cz, c in densest(R, kinds, 256, 3, 500):
            if all(math.hypot(cx - ux, cz - uz) > 500 for ux, uz in used) and math.hypot(cx, cz - 26) > 220:
                labels.append(L(nm, cx, cz + 26 - 26, "district", 1, 1.0))
                used.append((cx, cz))
                break
    write_places(R, "ANIMA HUB", "Glowcanopy Jungle  ·  4 km x 4 km", "hub_map.jpg", 4096, 4096, P, labels,
                 {"near_image": "res://data/map/hub_map_near.jpg", "near_origin_godot": [-128.0, -118.0], "near_size_m": 256})


# ------------------------------------------------------------------------------------------------ regions
def scatter_trees(R, kind, per_cell, limit, chan=0, file="region_scatter_2048.png", seed=3):
    rng = np.random.default_rng(seed)
    a = mp.load_u8(os.path.join(R.dir, file))
    d = a[..., chan] if a.ndim == 3 else a
    tot = d.astype(np.float64).sum() / 255.0 * per_cell
    k = min(1.0, limit / max(tot, 1.0))
    pts = mp.scatter_points(d, 2.0, rng, per_cell * k)
    for x, z, s in pts:
        R.plants.append((kind, x, z, 0.75 + 0.5 * rng.random()))
    return len(pts)


def ring(P, x, z, r, col, w):
    P.circle(x, z, r, col, max(1, int(round(w / P.mpp))))


def make_nile():
    R = Region("nile", os.path.join(B, "region_nile", "out", "maps"), 0.01, -112.0, (-2048.0, -2048.0),
               {1: ((0.36, 0.76, 0.8), (0.12, 0.42, 0.64), 8.0), 2: ((0.4, 0.8, 0.84), (0.2, 0.55, 0.72), 4.0),
                3: ((0.46, 0.84, 0.86), (0.3, 0.66, 0.78), 2.0)}, (5.0, 5), 2.2)
    R.sand_ids = [3]
    m = R.meta
    R.trails = [([tuple(p) for p in m["causeway"]["points_xz"]], 9.0),
                ([tuple(p) for p in m["processional_road"]["line_xz"]], 8.0)]
    if "wadi" in m:
        pass
    n = scatter_trees(R, "tree_palm", 0.35, 50000, 0)
    n2 = scatter_trees(R, "glow_crystal", 0.08, 3000, 0, "region_scatter_crystal_2048.png", 5)
    rk = scatter_trees(R, "rock", 0.06, 8000, 2, seed=7)
    log("nile plants", n, n2, rk)
    R.extra_glows = []

    def stuff(P, near):
        a = m["markers"]["arrival_point"]
        ring(P, a["x"], a["z"], 16, (40, 240, 220), 2.0)
        for s in m["spires"]:
            x, z = s.get("x", s.get("world", [0, 0, 0])[0]), s.get("z", s.get("world", [0, 0, 0])[-1])
            P.circle(x, z, max(3.0, float(s.get("r", s.get("radius_m", 4)))), (236, 140, 170))
        lp = m["markers"]["landmark_plateau"]
        # the pyramid on the plateau: a four-sided toon pyramid seen from above
        cx, cz, hw = lp["x"], lp["z"], 70.0
        c = [(cx - hw, cz - hw), (cx + hw, cz - hw), (cx + hw, cz + hw), (cx - hw, cz + hw)]
        P.poly([c[0], c[1], (cx, cz)], (250, 226, 178)); P.poly([c[1], c[2], (cx, cz)], (214, 180, 132))
        P.poly([c[2], c[3], (cx, cz)], (180, 146, 106)); P.poly([c[3], c[0], (cx, cz)], (236, 206, 156))
        P.poly(c, (90, 60, 50), True, 1.2)

    R.extras = [stuff]
    save_jpg(paint_box(R, -2048.0, -2048.0, 4096, 2048), "nile_map.jpg", 88)
    vp = {v["name"]: v for v in m["viewpoints"]}
    sp = {"travellers_landing": (-575.0, -48.0), "settlement_plaza": (0.0, 0.0)}
    P = [
        {"id": "landing", "name": "Traveller's Landing", "note": "the travel pad on the causeway", "type": "pad", "tier": 0, "x": -575.0, "z": -48.0, "look": [-1150, 38, -170]},
        {"id": "plaza", "name": "Main plaza", "note": "heart of Sefarrun", "type": "plaza", "tier": 0, "x": 0.0, "z": 0.0, "look": [212, -5, -27]},
        {"id": "citadel", "name": "Citadel terrace", "note": "top terrace over the harbour", "type": "landmark", "tier": 1, "x": -285.7, "z": 36.2, "look": [150, -8, 97]},
        {"id": "quay", "name": "River quay", "note": "the processional road's foot", "type": "plaza", "tier": 1, "x": 212.9, "z": -26.7, "look": [600, -8, -40]},
        {"id": "mole", "name": "Harbour mole head", "note": "across the river", "type": "view", "tier": 1, "x": 217.7, "z": 50.0, "look": [900, 0, 0]},
        {"id": "plateau", "name": "Pyramid plateau rim", "note": "over the causeway and the city", "type": "view", "tier": 0, "x": -949.0, "z": -145.0, "look": [0, 0, 0]},
        {"id": "escarpment", "name": "Escarpment rim", "note": "sunset view west", "type": "view", "tier": 0, "x": 1741.9, "z": -120.0, "look": [-600, 0, -100]},
        {"id": "island", "name": "Island beach", "note": "sand tip of the river island", "type": "water", "tier": 1, "x": 545.1, "z": -910.5, "look": [0, 0, 0]},
        {"id": "dunes", "name": "Dune crest", "note": "highest dune of the south-west field", "type": "view", "tier": 1, "x": -1140.0, "z": 906.0, "look": [-1150, 0, -170]},
    ]
    P = [finish_place(R, p, 2.4) for p in P]
    rv = m["river"]["centreline_xz_every_8m"]
    labels = [L("SEFARRUN", 0, -120, "region", 0, 1.5), L("Lumen River", rv[150][0] + 40, rv[150][1], "water", 0, 1.3),
              L("Coral Salt Dunes", -1150, 1250, "area", 0, 1.2), L("Pyramid Plateau", -1150, -320, "area", 0, 1.1),
              L("Rose Escarpment", 1650, -420, "area", 0, 1.0), L("Harbour", 150, 140, "feature", 1, 0.9),
              L("Causeway", -760, -70, "feature", 1, 0.8), L("Processional road", -60, 20, "feature", 2, 0.75)]
    for sc in m["spire_clusters"]:
        labels.append(L("Spire field", sc["x"], sc["z"], "district", 1, 0.85))
    if "wadi" in m:
        w = m["wadi"]["line_xz"]
        labels.append(L("the Wadi", w[len(w) // 2][0], w[len(w) // 2][1], "feature", 1, 0.85))
    write_places(R, "SEFARRUN", "on the Lumen River  ·  Coral Salt Dunes", "nile_map.jpg", 2048, 4096, P, labels)


def make_skyspine():
    R = Region("skyspine", os.path.join(B, "region_skyspine", "out", "maps"), 0.04, -400.0, (-2048.0, -2048.0),
               {1: ((0.84, 0.94, 0.98), (0.62, 0.82, 0.94), 20.0), 2: ((0.3, 0.86, 0.86), (0.12, 0.5, 0.66), 10.0),
                3: ((0.5, 0.86, 0.92), (0.3, 0.7, 0.86), 2.0)}, (25.0, 4), 1.0)
    R.sand_ids = []
    m = R.meta
    R.trails = [([tuple(p) for p in t["points_xz_every_8m"]], float(t["half_width_m"]) * 2) for t in m["trails"]]
    n = scatter_trees(R, "tree_needle", 0.3, 40000, 0)
    n2 = scatter_trees(R, "glow_crystal", 0.08, 4000, 0, "region_scatter_crystal_2048.png", 5)
    log("skyspine plants", n, n2)
    R.extra_glows = [((0.8, 0.9, 1.0), [(s["x"] if "x" in s else s[0], s["z"] if "z" in s else s[2], 1.0) for s in
                      [sp if isinstance(sp, dict) else {"x": sp[0], "z": sp[2]} for sp in m["summit_spires"]]], 30.0, 0.5)]

    def stuff(P, near):
        ring(P, -540.0, 900.0, 16, (40, 240, 220), 2.0)
        for t in m["terraces"]:
            if "outline_xz" in t:
                P.poly([tuple(p) for p in t["outline_xz"]], (210, 180, 150)); P.poly([tuple(p) for p in t["outline_xz"]], (90, 60, 50), True, 1.2)
        fw = m["frozen_waterfall"]
        P.line([(fw["lip"][0], fw["lip"][2]), (m["markers"]["frozen_waterfall_base"]["world"][0], m["markers"]["frozen_waterfall_base"]["world"][2])], (230, 250, 255), 10.0 / P.mpp)

    R.extras = [stuff]
    save_jpg(paint_box(R, -2048.0, -2048.0, 4096, 2048), "skyspine_map.jpg", 88)
    P = []
    names = {"monastery_pad": ("The Landing", "the monastery's travel pad", "pad", 0),
             "village_square": ("Village square", "monastery-village terrace", "plaza", 0),
             "lake_south_shore": ("Stillglass Tarn shore", "the frozen lake's south shore", "water", 0),
             "lake_ice": ("On the ice", "middle of the frozen tarn", "water", 1),
             "moraine_crest": ("Moraine crest", "above the glacier's snout", "view", 1),
             "falls_alcove": ("Frozen falls alcove", "under the ice curtain", "falls", 0),
             "hanging_valley": ("Hanging valley", "above the frozen waterfall", "view", 1),
             "west_ridge_knife": ("West knife ridge", "up the crest to the summit", "view", 0),
             "gorge_rim": ("Gorge rim", "the slot gorge and the cloud sea", "view", 1)}
    for sid, s in TRAVEL_SPAWNS["skyspine"].items():
        if sid in names:
            nm, note, ty, tier = names[sid]
            P.append({"id": sid, "name": nm, "note": note, "type": ty, "tier": tier, "x": s[0], "z": s[2], "look": [260, 1600, -1640]})
            if sid == "lake_ice":   # the ice is a floor of its own at y = 0 over the lake bed: never snap to the terrain under it
                P[-1].update({"y": 0.05, "interior": True})
    P = [finish_place(R, p, 2.6) for p in P]
    lake = m["lake"]["centre_xz"]
    labels = [L("THE SKYSPINE", 260, -1500, "region", 0, 1.5), L("Stillglass Tarn", lake[0] + 240, lake[1], "water", 0, 1.2),
              L("Pearl Spire Peaks", -900, -1300, "area", 0, 1.1), L("Glacier", 120, -560, "feature", 0, 1.0),
              L("Icefall", 200, -700, "feature", 1, 0.85), L("Monastery village", -680, 960, "feature", 0, 0.95),
              L("Slot gorge", -150, 1500, "feature", 1, 0.85), L("Summit", 260, -1700, "feature", 1, 0.9)]
    for t in m["trails"]:
        pts = t["points_xz_every_8m"]
        labels.append(L(t["name"].replace("_", " ").title(), pts[len(pts) // 2][0], pts[len(pts) // 2][1], "trail", 1, 0.75))
    write_places(R, "SKYSPINE", "above Stillglass Tarn  ·  Pearl Spire Peaks", "skyspine_map.jpg", 2048, 4096, P, labels)


def make_hollowmaw():
    R = Region("hollowmaw", os.path.join(B, "region_hollowmaw", "out", "maps"), 0.02, -197.0, (-2048.0, -2048.0),
               {1: ((0.36, 0.72, 0.66), (0.16, 0.46, 0.5), 6.0), 2: ((0.4, 0.86, 0.84), (0.2, 0.6, 0.7), 3.0),
                3: ((0.46, 0.86, 0.84), (0.3, 0.7, 0.72), 1.0), 4: ((0.8, 0.95, 1.0), (0.5, 0.8, 0.9), 2.0)}, (20.0, 5), 1.0)
    R.sand_ids = [3]
    m = R.meta
    tr = m["trail"]["points_xzy"]
    R.trails = [([(p[0], p[1]) for p in tr], 3.2)]
    n = scatter_trees(R, "tree_rim", 0.3, 30000, 0)
    n2 = scatter_trees(R, "glow_crystal", 0.08, 4000, 0, "region_scatter_crystal_2048.png", 5)
    log("hollowmaw plants", n, n2)
    R.extra_glows = [((0.4, 0.95, 1.0), [(361.75, -524.94, 2.0)], 12.0, 0.7),
                     ((0.85, 0.5, 1.0), [(s["x"], s["z"], 1.0) for s in m["floating_shards"] if isinstance(s, dict) and "x" in s], 10.0, 0.6)]

    def stuff(P, near):
        ring(P, 40.0, 872.0, 12, (40, 240, 220), 2.0)
        wf = m["waterfall"]
        P.line([tuple(wf["lip_xz"]), (287.58, -173.32)], (240, 252, 255), 6.0 / P.mpp)
        for a in m["arches"]:
            x, z, sp = a["x"], a["z"], a["span_m"] / 2
            yaw = math.radians(a["yaw_deg"])
            dx, dz = math.cos(yaw) * sp, -math.sin(yaw) * sp
            P.line([(x - dx, z - dz), (x + dx, z + dz)], (90, 50, 40), 7.0 / P.mpp)
            P.line([(x - dx, z - dz), (x + dx, z + dz)], (230, 150, 100), 4.0 / P.mpp)

    R.extras = [stuff]
    save_jpg(paint_box(R, -2048.0, -2048.0, 4096, 2048), "hollowmaw_map.jpg", 88)
    names = {"maws_edge_lookout": ("Maw's Edge lookout", "the travel pad on the south rim", "pad", 0),
             "north_rim_point": ("North rim point", "back across the whole canyon", "view", 0),
             "tealshale_overlook": ("Tealshale overlook", "the river 210 m straight down", "view", 1),
             "ripple_beach": ("Ripple Beach", "where the trail meets the river", "water", 0),
             "glimmerfall_pool": ("Glimmerfall pool", "facing the waterfall", "falls", 0),
             "travertine_terraces": ("Travertine terraces", "pools above the fall", "landmark", 1),
             "lantern_butte_top": ("Lantern Butte", "crystal field on the butte top", "landmark", 1),
             "east_rim_edge": ("East rim", "down the canyon to the lookout", "view", 1)}
    P = []
    for sid, s in TRAVEL_SPAWNS["hollowmaw"].items():
        if sid in names:
            nm, note, ty, tier = names[sid]
            P.append({"id": sid, "name": nm, "note": note, "type": ty, "tier": tier, "x": s[0], "z": s[2], "look": [288, 40, -178]})
    P = [finish_place(R, p, 2.6) for p in P]
    labels = [L("THE HOLLOWMAW", 0, 1250, "region", 0, 1.5), L("Saffron Whisper Steppe", -1100, 1500, "area", 0, 1.0),
              L("Spiral Stair Trail", 70, 640, "trail", 1, 0.8), L("Glimmerfall", 330, -170, "feature", 0, 0.95),
              L("the river", -900, -20, "water", 0, 1.0), L("North rim", -400, -1450, "area", 0, 1.0)]
    for b in m["buttes"]:
        if isinstance(b, dict) and "name" in b and not b["name"].startswith("tonto"):
            nm = b["name"].replace("_a", "").replace("_b", "").replace("_c", "").replace("_", " ").title()
            if any(l["text"] == nm for l in labels):
                continue
            labels.append(L(nm, b["top_xz"][0], b["top_xz"][1] - 40, "landmark", 1, 0.8))
    for a in m["arches"]:
        labels.append(L(a["name"].replace("_", " ").title(), a["x"], a["z"] - 26, "feature", 2, 0.72))
    write_places(R, "HOLLOWMAW", "Saffron Whisper Steppe  ·  the great canyon", "hollowmaw_map.jpg", 2048, 4096, P, labels)


# spawn points from planet_view/travel_points.gd (x, y, z), read from the script text so they stay in step
def read_spawns():
    src = open(os.path.join(PROJ, "planet_view", "travel_points.gd")).read()
    import re
    out = {}
    for rid in ("hub", "nile", "skyspine", "hollowmaw"):
        i = src.find('"%s": {' % rid)
        j = src.find('"spawn_points"', i)
        k = src.find("},\n\t\t}", j)
        block = src[j:k]
        out[rid] = {mm.group(1): (float(mm.group(2)), float(mm.group(3)), float(mm.group(4)))
                    for mm in re.finditer(r'"(\w+)": \{"position": Vector3\(([-\d.]+), ([-\d.]+), ([-\d.]+)\)', block)}
    return out


TRAVEL_SPAWNS = read_spawns()

if __name__ == "__main__":
    which = sys.argv[2:] or ["hub", "nile", "skyspine", "hollowmaw"]
    for w in which:
        {"hub": make_hub, "nile": make_nile, "skyspine": make_skyspine, "hollowmaw": make_hollowmaw}[w]()
    log("done")
