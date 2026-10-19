"""Bakes the hub region's habitat map for the ambient life spawner (life_v3, Claude, Oct 11, 2026).

Reads the region's source maps (world_data/source/: water mask, water level, biome, scatter, meta) and the
height map (world_data's region_height_4096.r16, outside the project; pass its path) and writes:
  data/life/habitat.json   a 4 m grid (1024 x 1024 cells) of habitat codes, flags and water depth, packed
                           (zlib + base64), plus the fixed spots: camps, trail stretches, monster zones,
                           the night valley; all positions in Godot coordinates (world = region + (0, -60, 26)).
  data/life/flora_v3.json  extra plants only where the world is bare (far lake shores, far river banks,
                           far trail sides), by 128 m chunk.
Run (from the project folder):  python3 -I tools/life_v3/bake_habitat.py <path to region_height_4096.r16>
"""
import base64, json, math, os, sys, zlib
import numpy as np
from PIL import Image

PROJ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SRC = os.path.join(PROJ, "world_data", "source")
OUT = os.path.join(PROJ, "data", "life")
N = 4096
CELL = 4
NC = N // CELL
Z_OFF = 26.0
Y_OFF = -60.0
CLEAR = (0.0, 26.0)        # clearing centre, Godot x, z
GARAGE = (0.0, 0.0)

# habitat codes (one byte per cell)
WATER_CODES = {1: "river", 2: "lake", 3: "stream", 4: "pool"}
DRY_BASE = 10              # dry cell = 10 + biome id (0..14)
# flags (one byte per cell)
F_FISH, F_DEEP, F_SHORE, F_TRAIL, F_STEEP, F_OPEN, F_FLAT = 1, 2, 4, 8, 16, 32, 64

rng = np.random.default_rng(1112)


def load():
    mask = np.array(Image.open(os.path.join(SRC, "region_water_mask_4096.png")))
    biome = np.array(Image.open(os.path.join(SRC, "region_biome_4096.png")))
    level = np.array(Image.open(os.path.join(SRC, "region_water_level_4096.png"))).astype(np.float32) * 0.01
    scatter = np.array(Image.open(os.path.join(SRC, "region_scatter_2048.png")).convert("RGB"))
    meta = json.load(open(os.path.join(SRC, "region_meta.json")))
    hpath = sys.argv[1] if len(sys.argv) > 1 else ""
    height = np.fromfile(hpath, dtype="<u2").reshape(N, N).astype(np.float32) * 0.01
    return mask, biome, level, scatter, meta, height


def cells(a, fn):
    return fn(a.reshape(NC, CELL, NC, CELL), axis=(1, 3))


def dilate(m, n):
    out = m.copy()
    for _ in range(n):
        o = out.copy()
        o[1:, :] |= out[:-1, :]; o[:-1, :] |= out[1:, :]; o[:, 1:] |= out[:, :-1]; o[:, :-1] |= out[:, 1:]
        out = o
    return out


def minfilt(a, r):
    out = a.copy()
    for dj in range(-r, r + 1):
        for di in range(-r, r + 1):
            out = np.minimum(out, np.roll(np.roll(a, dj, 0), di, 1))
    return out


def maxfilt(a, r):
    out = a.copy()
    for dj in range(-r, r + 1):
        for di in range(-r, r + 1):
            out = np.maximum(out, np.roll(np.roll(a, dj, 0), di, 1))
    return out


def godot(i, j, h):
    """pixel (column i, row j) and height in metres -> Godot [x, y, z]"""
    return [round(float(i) - 2048.0, 2), round(float(h) + Y_OFF, 2), round(float(j) - 2048.0 + Z_OFF, 2)]


def pack(a):
    return base64.b64encode(zlib.compress(a.astype(np.uint8).tobytes(), 9)).decode("ascii")


def trail_godot(meta):
    out = {}
    for name, t in meta["trails"].items():
        pts = [[p[0], p[2] + Y_OFF, p[1] + Z_OFF] for p in t["points"]]
        s = [0.0]
        for a, b in zip(pts, pts[1:]):
            s.append(s[-1] + math.hypot(b[0] - a[0], b[2] - a[2]))
        out[name] = {"points": [[round(v, 2) for v in p] for p in pts], "s": [round(v, 1) for v in s], "width_m": t["width_m"]}
    return out


def at_s(tr, s):
    """point and direction on a trail at arc length s"""
    S = tr["s"]; P = tr["points"]
    k = max(1, min(len(S) - 1, int(np.searchsorted(S, s))))
    a, b = P[k - 1], P[k]
    f = (s - S[k - 1]) / max(S[k] - S[k - 1], 1e-3)
    f = min(max(f, 0.0), 1.0)
    p = [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f, a[2] + (b[2] - a[2]) * f]
    d = [b[0] - a[0], b[2] - a[2]]
    L = math.hypot(*d) or 1.0
    return p, [d[0] / L, d[1] / L]


def hpix(height, x, z):
    i = int(round(x + 2048.0)); j = int(round(z - Z_OFF + 2048.0))
    i = min(max(i, 0), N - 1); j = min(max(j, 0), N - 1)
    return float(height[j, i])


def main():
    mask, biome, level, scatter, meta, height = load()
    print("loaded", mask.shape, biome.shape, level.shape, scatter.shape, height.shape)
    for t in (1, 2, 3, 4):
        lv = level[mask == t]
        print("water", WATER_CODES[t], "pixels", lv.size, "level min/max %.2f %.2f" % (lv.min(), lv.max()))
    depth = np.where(mask > 0, np.maximum(level - height, 0.0), 0.0).astype(np.float32)
    # slope (rise per metre)
    gy, gx = np.gradient(height)
    slope = np.hypot(gx, gy).astype(np.float32)
    del gx, gy

    # --- per cell -------------------------------------------------------------------------------------
    code = np.zeros((NC, NC), np.uint8)
    flags = np.zeros((NC, NC), np.uint8)
    water_any = cells(mask > 0, np.mean)
    for t in (1, 2, 3, 4):
        frac = cells(mask == t, np.mean)
        code[frac >= 0.5] = t
    dry = code == 0
    # majority biome of a dry cell: the biome at the cell centre pixel is good enough at 4 m
    bc = biome[2::CELL, 2::CELL]
    code[dry] = (DRY_BASE + bc[dry]).astype(np.uint8)
    all_wet = cells(mask > 0, np.min) > 0
    dmin = cells(np.where(mask > 0, depth, 0.0), np.min)
    dctr = depth[2::CELL, 2::CELL]
    fish_body = np.isin(code, (1, 2, 4)) & all_wet
    dmin_masked = np.where(fish_body, dmin, 0.0)
    fish = fish_body & (minfilt(dmin_masked, 1) >= 1.2)
    deep = fish_body & (minfilt(dmin_masked, 2) >= 2.5)
    flags[fish] |= F_FISH
    flags[deep] |= F_DEEP
    smax = cells(slope, np.max)
    hmean = cells(height, np.mean)
    flags[smax > 0.7] |= F_STEEP
    flags[smax < 0.25] |= F_FLAT
    trees = np.array(Image.fromarray(scatter[..., 0]).resize((NC, NC), Image.BILINEAR))
    under = np.array(Image.fromarray(scatter[..., 1]).resize((NC, NC), Image.BILINEAR))
    flags[(trees < 70) & dry] |= F_OPEN
    # shore: dry cells within ~12 m of fishable water and at most 3.5 m above its level
    body = np.isin(code, (1, 2, 4))
    near_body = dilate(body, 3) & dry
    lvl_c = cells(np.where(np.isin(mask, (1, 2, 4)), level, 0.0), np.max)
    lvl_near = maxfilt(lvl_c, 3)
    shore = near_body & (hmean - lvl_near <= 3.5) & (smax < 0.7)
    flags[shore] |= F_SHORE
    # trails
    trails = trail_godot(meta)
    tmask = np.zeros((NC, NC), bool)
    for tr in trails.values():
        P = tr["points"]
        for a, b in zip(P, P[1:]):
            L = math.hypot(b[0] - a[0], b[2] - a[2])
            for k in range(int(L) + 1):
                f = k / max(L, 1e-3)
                x = a[0] + (b[0] - a[0]) * f; z = a[2] + (b[2] - a[2]) * f
                ci = int((x + 2048.0) // CELL); cj = int((z - Z_OFF + 2048.0) // CELL)
                tmask[max(cj - 1, 0):cj + 2, max(ci - 1, 0):ci + 2] = True
    flags[tmask] |= F_TRAIL
    print("cells: fish %d deep %d shore %d trail %d open %d steep %d" % (fish.sum(), deep.sum(), shore.sum(), tmask.sum(), ((flags & F_OPEN) > 0).sum(), ((flags & F_STEEP) > 0).sum()))
    depth_dm = np.clip(dctr * 10.0, 0, 255).astype(np.uint8)

    # cell centres in Godot coords
    cj_idx, ci_idx = np.mgrid[0:NC, 0:NC]
    gx = ci_idx * CELL + 2.0 - 2048.0
    gz = cj_idx * CELL + 2.0 - 2048.0 + Z_OFF
    dist_garage = np.hypot(gx - GARAGE[0], gz - GARAGE[1])
    dist_clear = np.hypot(gx - CLEAR[0], gz - CLEAR[1])

    # --- camps --------------------------------------------------------------------------------------------
    camps = []
    west, east = trails["trail_west"], trails["trail_east"]
    # 1) fisher: a flat shore cell close to the far end of the west trail (lake or river)
    end = west["points"][-1]
    cand = shore & ((flags & F_FLAT) > 0) & (dist_clear > 900)
    d_end = np.hypot(gx - end[0], gz - end[2])
    d_end = np.where(cand, d_end, 1e9)
    k = np.unravel_index(np.argmin(d_end), d_end.shape)
    fx, fz = float(gx[k]), float(gz[k])
    # face the nearest fishable water
    wj, wi = np.nonzero(fish[max(k[0] - 12, 0):k[0] + 13, max(k[1] - 12, 0):k[1] + 13])
    face = [0.0, 1.0]
    body_name = "river"
    if wj.size:
        wx = (wi + max(k[1] - 12, 0)) * CELL + 2.0 - 2048.0; wz = (wj + max(k[0] - 12, 0)) * CELL + 2.0 - 2048.0 + Z_OFF
        q = np.argmin(np.hypot(wx - fx, wz - fz))
        face = [float(wx[q] - fx), float(wz[q] - fz)]
        L = math.hypot(*face) or 1.0
        face = [round(face[0] / L, 3), round(face[1] / L, 3)]
        body_name = WATER_CODES[int(code[wj[q] + max(k[0] - 12, 0), wi[q] + max(k[1] - 12, 0)])]
    camps.append({"id": "fisher_camp", "kind": "fisher", "pos": [round(fx, 1), round(hpix(height, fx, fz) + Y_OFF, 2), round(fz, 1)],
                  "face": face, "body": body_name,
                  "note": "on the bank nearest the west trail's far end, facing the water"})
    # 2) traveller's fire: a flat, open spot 7-11 m beside the west trail, 550-800 m along it
    best = None
    for s in np.arange(550.0, 800.0, 10.0):
        p, d = at_s(west, s)
        for side in (1.0, -1.0):
            for off in (7.0, 9.0, 11.0):
                x = p[0] - d[1] * off * side; z = p[2] + d[0] * off * side
                ci = int((x + 2048.0) // CELL); cj = int((z - Z_OFF + 2048.0) // CELL)
                f = int(flags[cj, ci])
                if code[cj, ci] < DRY_BASE or (f & F_STEEP) or not (f & F_FLAT):
                    continue
                score = (2.0 if f & F_OPEN else 0.0) - float(smax[cj, ci]) * 4.0
                if best is None or score > best[0]:
                    best = (score, x, z, p)
    _, x, z, p = best
    camps.append({"id": "traveller_fire", "kind": "traveller", "pos": [round(x, 1), round(hpix(height, x, z) + Y_OFF, 2), round(z, 1)],
                  "face": [round((p[0] - x) / max(math.hypot(p[0] - x, p[2] - z), 1e-3), 3), round((p[2] - z) / max(math.hypot(p[0] - x, p[2] - z), 1e-3), 3)],
                  "fire": True, "note": "a small fire beside the west trail, about 600-800 m out"})
    # 3) scout's lookout: the most prominent flat-ish knoll (higher than the ground 60 m around it) within
    #    40-140 m of the east trail, 350-1000 m along it, away from the plunge pool
    pool = meta["waterfall"]["pool_centre"]
    best = None
    for s in np.arange(350.0, 1000.0, 15.0):
        p, d = at_s(east, s)
        for a in np.linspace(0, 2 * math.pi, 16, endpoint=False):
            for r in (40.0, 65.0, 90.0, 115.0, 140.0):
                x = p[0] + math.cos(a) * r; z = p[2] + math.sin(a) * r
                ci = int((x + 2048.0) // CELL); cj = int((z - Z_OFF + 2048.0) // CELL)
                if code[cj, ci] < DRY_BASE or smax[cj, ci] > 0.45 or math.hypot(x - pool[0], z - pool[1] - Z_OFF) < 120.0:
                    continue
                h = float(hmean[cj, ci])
                ring = [float(hmean[min(max(cj + int(math.sin(b) * 15), 0), NC - 1), min(max(ci + int(math.cos(b) * 15), 0), NC - 1)]) for b in np.linspace(0, 2 * math.pi, 12, endpoint=False)]
                prom = h - float(np.mean(ring))
                if best is None or prom > best[0]:
                    best = (prom, x, z)
    print("lookout prominence %.1f m" % best[0])
    _, x, z = best
    fp = [pool[0] - x, pool[1] + Z_OFF - z]
    L = math.hypot(*fp) or 1.0
    camps.append({"id": "scout_lookout", "kind": "scout", "pos": [round(x, 1), round(hpix(height, x, z) + Y_OFF, 2), round(z, 1)],
                  "face": [round(fp[0] / L, 3), round(fp[1] / L, 3)], "note": "high ground by the east trail, looking toward the waterfall"})
    for c in camps:
        print("camp", c["id"], c["pos"], "from clearing %.0f m" % math.hypot(c["pos"][0] - CLEAR[0], c["pos"][2] - CLEAR[1]))

    # --- trail stretches for walkers (arc lengths in metres) ------------------------------------------------
    stretches = [
        {"id": "west_near", "trail": "trail_west", "from_s": 260.0, "to_s": 520.0, "kind": "trail_walker"},
        {"id": "west_far", "trail": "trail_west", "from_s": 900.0, "to_s": 1250.0, "kind": "trail_walker"},
        {"id": "east_mid", "trail": "trail_east", "from_s": 300.0, "to_s": 620.0, "kind": "trail_walker"},
    ]

    # --- monster zones: far (>= 450 m from the garage), >= 230 m from camps, on walkable jungle/plateau ----
    ok = (code >= DRY_BASE) & ((flags & F_STEEP) == 0) & (dist_garage >= 450)
    for c in camps:
        ok &= np.hypot(gx - c["pos"][0], gz - c["pos"][2]) >= 230
    # prefer places a trail walker reaches: within 60-260 m of a trail
    near_trail = dilate(tmask, 65) & ~dilate(tmask, 15)
    zones = []
    taken = []
    plateau = (code == DRY_BASE + 14)
    for zid, want, bias in (("west_jungle", "trail_west", None), ("east_jungle", "trail_east", None), ("plateau_rim", None, plateau), ("south_floodplain", None, None)):
        m = ok.copy()
        if want:
            tm = np.zeros((NC, NC), bool)
            for pt in trails[want]["points"]:
                ci = int((pt[0] + 2048.0) // CELL); cj = int((pt[2] - Z_OFF + 2048.0) // CELL)
                tm[cj, ci] = True
            m &= dilate(tm, 65) & ~dilate(tm, 15)
        if bias is not None:
            m &= bias
        if zid == "south_floodplain":
            m &= (code == DRY_BASE + 5) & ~shore & (dist_garage < 1300)
        for t in taken:
            m &= np.hypot(gx - t[0], gz - t[1]) >= 450
        js, is_ = np.nonzero(m)
        if js.size == 0:
            print("zone", zid, "no cells")
            continue
        # most walkable: count of flat neighbours around a random sample of candidates
        pick = rng.choice(js.size, size=min(400, js.size), replace=False)
        flat = ((flags & F_FLAT) > 0).astype(np.float32)
        best = None
        for q in pick:
            j, i = js[q], is_[q]
            sc = flat[max(j - 12, 0):j + 13, max(i - 12, 0):i + 13].mean() - (dist_garage[j, i] - 700.0) ** 2 * 1e-7
            if best is None or sc > best[0]:
                best = (sc, j, i)
        _, j, i = best
        x, z = float(gx[j, i]), float(gz[j, i])
        taken.append((x, z))
        zones.append({"id": zid, "centre": [round(x, 1), round(hpix(height, x, z) + Y_OFF, 2), round(z, 1)], "radius": 110.0,
                      "from_garage_m": round(float(dist_garage[j, i])), "biome": int(code[j, i]) - DRY_BASE})
        print("zone", zid, zones[-1]["centre"], "from garage %.0f m" % dist_garage[j, i])

    # --- the night valley (Tyler's screenshot): open, flat floor, hills both sides, near a trail -----------------
    cand = (code >= DRY_BASE) & ((flags & F_OPEN) > 0) & ((flags & F_FLAT) > 0) & dilate(tmask, 12) & (dist_clear > 140) & (dist_clear < 800)
    js, is_ = np.nonzero(cand)
    best = None
    for q in rng.choice(js.size, size=min(1500, js.size), replace=False):
        j, i = js[q], is_[q]
        h0 = hmean[j, i]
        ring = []
        for a in np.linspace(0, 2 * math.pi, 12, endpoint=False):
            jj = int(j + math.sin(a) * 12); ii = int(i + math.cos(a) * 12)
            if 0 <= jj < NC and 0 <= ii < NC:
                ring.append(hmean[jj, ii] - h0)
        ring = np.array(ring)
        if ring.size < 12:
            continue
        # a valley: two opposite sides high, the axis low
        side = np.array([min(ring[k], ring[(k + 6) % 12]) for k in range(6)])
        axis = int(np.argmin(side)); across = (axis + 3) % 6
        score = side[across] - max(side[axis], 0.0) * 0.6 + float(under[j, i] < 90) * 1.0
        if best is None or score > best[0]:
            best = (score, j, i, axis)
    _, j, i, axis = best
    a = axis * (2 * math.pi / 12)
    vx, vz = float(gx[j, i]), float(gz[j, i])
    valley = {"pos": [round(vx, 1), round(hpix(height, vx, vz) + Y_OFF, 2), round(vz, 1)], "look": [round(math.cos(a), 3), round(math.sin(a), 3)],
              "note": "open grassy valley floor near a trail with hills both sides (like Tyler's Oct 11 night screenshot)"}
    print("valley", valley, "score %.1f" % best[0])

    hab = {
        "about": "Habitat grid of the hub region for the ambient life spawner (life_v3, Oct 11, 2026). Made by tools/life_v3/bake_habitat.py from world_data's maps. Cell (ci, cj) covers Godot x in [ci*4-2048, ci*4-2044), z in [cj*4-2022, cj*4-2018). Arrays are row-major (cj*1024+ci), zlib-compressed, base64.",
        "cell_m": CELL, "cells": NC, "x0": -2048.0, "z0": -2048.0 + Z_OFF,
        "codes": {"0": "none", "1": "river", "2": "lake", "3": "stream", "4": "pool", "10+b": "dry land of biome b (region_biome_legend.json)"},
        "flags": {"fish": F_FISH, "deep": F_DEEP, "shore": F_SHORE, "trail": F_TRAIL, "steep": F_STEEP, "open": F_OPEN, "flat": F_FLAT},
        "water_y": {"river": -38.0, "lake": -37.0, "pool": 23.5},
        "code_b64": pack(code), "flags_b64": pack(flags), "depth_dm_b64": pack(depth_dm),
        "camps": camps, "trails": trails, "stretches": stretches, "zones": zones, "valley": valley,
        "lakes": [{"centre": [l["centre"][0], -37.0, l["centre"][1] + Z_OFF], "radius": l["radius_m"]} for l in meta["oxbow_lakes"]],
        "pool": {"centre": [pool[0], 23.5, pool[1] + Z_OFF], "radius": meta["waterfall"]["pool_radius_m"]},
    }
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "habitat.json"), "w") as f:
        json.dump(hab, f, separators=(",", ":"))
    print("habitat.json %.0f KB" % (os.path.getsize(os.path.join(OUT, "habitat.json")) / 1024))

    flora(mask, level, height, depth, under, code, flags, gx, gz, dist_clear, trails)


def flora(mask, level, height, depth, under, code, flags, gx, gz, dist_clear, trails):
    """Extra plants where the world is bare: lake shores and far river banks beyond the polish bank flora's
    reach (1300 m from the clearing), and the far trail sides where the undergrowth is thin."""
    REACH = 1300.0
    rows = {}

    def add(sp, x, y, z, rot, sc):
        key = "%d_%d" % (math.floor(x / 128.0), math.floor(z / 128.0))
        rows.setdefault(sp, {}).setdefault(key, []).append([round(x, 2), round(y, 2), round(z, 2), round(rot, 1), round(sc, 3)])

    wet = np.isin(mask, (1, 2, 4))
    # shore pixels at 1 m: dry, next to water, at most 0.9 m above the water
    near = wet.copy()
    for _ in range(3):
        n2 = near.copy()
        n2[1:, :] |= near[:-1, :]; n2[:-1, :] |= near[1:, :]; n2[:, 1:] |= near[:, :-1]; n2[:, :-1] |= near[:, 1:]
        near = n2
    lvl = level.copy()
    for _ in range(3):
        l2 = lvl.copy()
        l2[1:, :] = np.maximum(l2[1:, :], lvl[:-1, :]); l2[:-1, :] = np.maximum(l2[:-1, :], lvl[1:, :])
        l2[:, 1:] = np.maximum(l2[:, 1:], lvl[:, :-1]); l2[:, :-1] = np.maximum(l2[:, :-1], lvl[:, 1:])
        lvl = l2
    shore_px = near & ~wet & (height - lvl <= 0.9) & (height - lvl >= -0.2)
    js, is_ = np.nonzero(shore_px)
    xs = is_ - 2048.0; zs = js - 2048.0 + Z_OFF
    far = np.hypot(xs - CLEAR[0], zs - CLEAR[1]) > REACH
    js, is_, xs, zs = js[far], is_[far], xs[far], zs[far]
    # thin out: one cluster seed per ~16 m of shore (a little extra, not a wall of reeds)
    keep = rng.random(js.size) < (1.0 / 16.0)
    n_reed = 0
    for j, i, x, z in zip(js[keep], is_[keep], xs[keep], zs[keep]):
        for _ in range(int(rng.integers(1, 4))):
            a = rng.uniform(0, 2 * math.pi); r = rng.uniform(0.0, 1.6)
            px, pz = x + math.cos(a) * r, z + math.sin(a) * r
            ii, jj = int(round(px + 2048.0)), int(round(pz - Z_OFF + 2048.0))
            if not (0 <= ii < N and 0 <= jj < N) or wet[jj, ii]:
                continue
            add("polish_reeds", px, float(height[jj, ii]) + Y_OFF - 0.05, pz, rng.uniform(0, 360), rng.uniform(0.75, 1.3))
            n_reed += 1
        if rng.random() < 0.12:
            add("flower_spiral", x + rng.uniform(-2, 2), float(height[j, i]) + Y_OFF, z + rng.uniform(-2, 2), rng.uniform(0, 360), rng.uniform(0.7, 1.1))
    # lily pads: water 0.4-2.5 m deep, 2-9 m from the shore
    wp = wet & (depth > 0.4) & (depth < 2.5)
    js, is_ = np.nonzero(wp)
    xs = is_ - 2048.0; zs = js - 2048.0 + Z_OFF
    far = np.hypot(xs - CLEAR[0], zs - CLEAR[1]) > REACH
    keep = far & (rng.random(js.size) < (1.0 / 160.0))
    n_lily = 0
    for j, i, x, z in zip(js[keep], is_[keep], xs[keep], zs[keep]):
        y = float(level[j, i]) + Y_OFF + 0.09
        for _ in range(int(rng.integers(1, 4))):
            add("polish_lily_pads", x + rng.uniform(-1.5, 1.5), y, z + rng.uniform(-1.5, 1.5), rng.uniform(0, 360), rng.uniform(0.8, 1.4))
            n_lily += 1
    # far trail sides: glow mushrooms and orb flowers where the undergrowth is thin, 350 m+ out
    n_side = 0
    for tr in trails.values():
        L = tr["s"][-1]
        s = 350.0
        while s < L - 10.0:
            p, d = at_s(tr, s)
            ci = int((p[0] + 2048.0) // CELL); cj = int((p[2] - Z_OFF + 2048.0) // CELL)
            if under[cj, ci] < 110:
                side = 1.0 if rng.random() < 0.5 else -1.0
                off = rng.uniform(2.6, 4.5)
                x = p[0] - d[1] * off * side; z = p[2] + d[0] * off * side
                ii, jj = int(round(x + 2048.0)), int(round(z - Z_OFF + 2048.0))
                if 0 <= ii < N and 0 <= jj < N and not mask[jj, ii]:
                    sp = "shroom_cluster_small" if rng.random() < 0.55 else "flower_orb"
                    add(sp, x, float(height[jj, ii]) + Y_OFF - 0.03, z, rng.uniform(0, 360), rng.uniform(0.7, 1.15))
                    n_side += 1
            s += rng.uniform(9.0, 16.0)
    total = sum(len(v) for sp in rows.values() for v in sp.values())
    out = {"about": "Extra plants where the hub region is bare (life_v3, Oct 11, 2026): far lake shores and river banks beyond the polish bank flora (1300 m), far trail sides. Rows [x, y, z, turn_deg, scale] in Godot coords, by 128 m chunk 'cx_cz'. Made by tools/life_v3/bake_habitat.py.",
           "chunk_m": 128.0, "species": {sp: {"mesh": "res://assets/flora/meshes/%s.res" % sp, "far_mesh": "res://assets/flora/meshes/%s_far.res" % sp} for sp in rows},
           "view_m": {"polish_reeds": 110.0, "polish_lily_pads": 100.0, "flower_spiral": 80.0, "shroom_cluster_small": 70.0, "flower_orb": 75.0},
           "chunks": rows, "counts": {sp: sum(len(v) for v in rows[sp].values()) for sp in rows}, "total": total}
    with open(os.path.join(OUT, "flora_v3.json"), "w") as f:
        json.dump(out, f, separators=(",", ":"))
    print("flora: reeds %d lilies %d trail sides %d total %d chunks %d" % (n_reed, n_lily, n_side, total, len({k for sp in rows.values() for k in sp})))


if __name__ == "__main__":
    main()
