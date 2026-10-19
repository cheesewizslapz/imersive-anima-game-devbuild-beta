#!/usr/bin/env python3
"""Polish placements (hub_polish, Oct 11, 2026): writes data/flora_polish.json, the extra plants and stones the
hub polish adds, in the same row format as data/flora_near.json ({"s": species, "p": [x, y, z], "r": turn
degrees, "k": scale, "snap": "terrain" | "water"}). The builder (tools/polish_build.gd, called from
tools/build_hub.gd) snaps "terrain" rows to the ground and keeps the given y for "water" rows (pads and
sandbars float at the water line), then groups them in chunks like every other plant.

What it places (Godot world coordinates, Y up, the clearing centre is (0, 0, 26)):
  - the clearing floor (like outside_11B): small blue-grey pebble patches and stones scattered over the cream
    stone, more toward the edge, none on the stepping-stone path, the gazebo deck or the door apron;
  - the clearing's mossy rim: moss and grass tufts in the band where the stone meets the moss;
  - river, stream and plunge-pool banks (world_data's water mask, water level and biome maps): reed clumps
    (thick on the "mud and reeds" bank class), bank rocks, surface roots on the floodplain, peach sandbars in
    the shallows off the "sandbar" class, and lily pad clusters near the shore.
Only inside the plants' reach (1,300 m from the clearing centre; the game draws nothing beyond ~1,390 m).
Needs numpy and Pillow. Deterministic (fixed seed). Run from anywhere:  python3 tools/polish_placements.py
"""
import json
import math
import os

import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
SRC = os.path.join(PROJ, "world_data", "source")
OUT = os.path.join(PROJ, "data", "flora_polish.json")
SEED = 20261011
C = (0.0, 26.0)            # clearing centre (Godot x, z)
REACH = 1300.0             # metres from the clearing centre
Z_OFF = 26.0               # world z = region z + 26 (region pixel (i, j) -> world (i - 2048, j - 2048 + 26))

rng = np.random.default_rng(SEED)
plants = []


def add(species, x, z, rot, scale, snap="terrain", y=0.0, wl=None):
    e = {"s": species, "p": [round(float(x), 2), round(float(y), 3), round(float(z), 2)],
         "r": round(float(rot), 1), "k": round(float(scale), 3), "snap": snap}
    if wl is not None:
        e["wl"] = round(float(wl), 2)     # the water level next to it: the builder drops reeds high above it
    plants.append(e)


def seg_dist(p, a, b):
    ax, az = a
    bx, bz = b
    px, pz = p
    abx, abz = bx - ax, bz - az
    t = max(0.0, min(1.0, ((px - ax) * abx + (pz - az) * abz) / max(abx * abx + abz * abz, 1e-9)))
    return math.hypot(px - ax - abx * t, pz - az - abz * t)


# ------------------------------------------------------------------------------------------- the clearing
PATH = [((0.0, 13.0), (0.0, 26.0)), ((0.0, 26.0), (-9.96, 33.47))]   # gazebo v2 (Oct 12)
TRAILS = [((-18.0, 26.0), (-48.7, 32.2)), ((18.0, 26.0), (48.6, 18.9))]
GAZEBO = (-16.0, 38.0)   # gazebo v2 (Oct 12)


def clearing_free(x, z, path_gap=1.7):
    if min(seg_dist((x, z), a, b) for a, b in PATH) < path_gap:
        return False
    if min(seg_dist((x, z), a, b) for a, b in TRAILS) < 2.6:
        return False
    if math.hypot(x - GAZEBO[0], z - GAZEBO[1]) < 9.6:
        return False
    if -9.8 <= x <= 9.8 and z <= 16.8:        # the door apron and the facade
        return False
    return True


def clearing():
    n_peb = n_stone = n_moss = 0
    # pebble patches and stones: rejection sampling with a minimum spacing, denser toward the edge
    pts = []
    tries = 0
    while len(pts) < 150 and tries < 20000:
        tries += 1
        a = rng.uniform(0, math.tau)
        r = 21.5 * math.sqrt(rng.uniform(0.02, 1.0))
        x, z = C[0] + math.cos(a) * r, C[1] + math.sin(a) * r
        if rng.uniform() > 0.35 + 0.65 * (r / 21.5):
            continue
        if not clearing_free(x, z):
            continue
        if any(math.hypot(x - px, z - pz) < 1.6 for px, pz in pts):
            continue
        pts.append((x, z))
        if rng.uniform() < 0.72:
            add("polish_pebbles", x, z, rng.uniform(0, 360), rng.uniform(1.0, 1.9))
            n_peb += 1
        else:
            add("polish_stones", x, z, rng.uniform(0, 360), rng.uniform(0.7, 1.7))
            n_stone += 1
    # mossy rim: moss and grass tufts where the stone ends (the shader's stone edge is ~23 m +- 2.4 m)
    tries = 0
    rim = []
    while len(rim) < 70 and tries < 20000:
        tries += 1
        a = rng.uniform(0, math.tau)
        r = rng.uniform(22.0, 26.5)
        x, z = C[0] + math.cos(a) * r, C[1] + math.sin(a) * r
        if not clearing_free(x, z, 2.0) or z < 14.0:
            continue
        if any(math.hypot(x - px, z - pz) < 1.3 for px, pz in rim):
            continue
        rim.append((x, z))
        sp = "moss_tuft" if rng.uniform() < 0.65 else "grass_tuft"
        add(sp, x, z, rng.uniform(0, 360), rng.uniform(0.8, 1.35))
        n_moss += 1
    return {"pebble_patches": n_peb, "stones": n_stone, "rim_tufts": n_moss}


# ------------------------------------------------------------------------------------------- the banks
def banks():
    water = np.array(Image.open(os.path.join(SRC, "region_water_mask_4096.png")))
    level = np.array(Image.open(os.path.join(SRC, "region_water_level_4096.png"))).astype(np.float32)
    biome = np.array(Image.open(os.path.join(SRC, "region_biome_4096.png")))
    # window around the reach circle (pixel i = x + 2048, j = z - 26 + 2048)
    r = int(REACH) + 16
    i0, i1 = max(0, int(C[0]) + 2048 - r), min(4096, int(C[0]) + 2048 + r)
    j0, j1 = max(0, 2048 - r), min(4096, 2048 + r)
    wet = water[j0:j1, i0:i1] > 0
    lvl = level[j0:j1, i0:i1]
    bio = biome[j0:j1, i0:i1]
    kind = water[j0:j1, i0:i1]
    jj, ii = np.mgrid[j0:j1, i0:i1]
    xs = (ii - 2048).astype(np.float32)
    zs = (jj - 2048 + Z_OFF).astype(np.float32)
    in_reach = np.hypot(xs - C[0], zs - C[1]) < REACH

    # distance (in steps of 1 m, 4-neighbour) from the shore, on both sides, up to 14 m
    def grow(mask, n):
        dist = np.full(mask.shape, 99, np.int16)
        cur = mask.copy()
        dist[cur] = 0
        for k in range(1, n + 1):
            nxt = cur.copy()
            nxt[1:, :] |= cur[:-1, :]
            nxt[:-1, :] |= cur[1:, :]
            nxt[:, 1:] |= cur[:, :-1]
            nxt[:, :-1] |= cur[:, 1:]
            dist[nxt & ~cur] = k
            cur = nxt
        return dist
    d_dry = grow(wet, 14)          # for dry pixels: metres to the nearest water
    d_wet = grow(~wet, 14)         # for wet pixels: metres to the nearest dry ground
    # the water level near each dry shore pixel (copy it outward from the water, a few steps)
    lv = np.where(wet, lvl, 0.0)
    for _ in range(4):
        sh = np.zeros_like(lv)
        sh[1:, :] = np.maximum(sh[1:, :], lv[:-1, :])
        sh[:-1, :] = np.maximum(sh[:-1, :], lv[1:, :])
        sh[:, 1:] = np.maximum(sh[:, 1:], lv[:, :-1])
        sh[:, :-1] = np.maximum(sh[:, :-1], lv[:, 1:])
        lv = np.where(lv > 0, lv, sh)

    def pick(mask, spacing, salt):
        """one random pixel of `mask` per spacing x spacing cell (even spread, no clumps)."""
        js, is_ = np.nonzero(mask & in_reach)
        if js.size == 0:
            return []
        order = rng.permutation(js.size)
        seen = set()
        out = []
        for k in order:
            x = float(xs[js[k], is_[k]])
            z = float(zs[js[k], is_[k]])
            cell = (int(math.floor(x / spacing + salt)), int(math.floor(z / spacing + salt * 0.7)))
            if cell in seen:
                continue
            seen.add(cell)
            out.append((js[k], is_[k], x + rng.uniform(-0.45, 0.45), z + rng.uniform(-0.45, 0.45)))
        return out

    def wy(j, i):
        v = lv[j, i]
        return float(v) * 0.01 - 60.0 if v > 0 else float("nan")

    counts = {}

    def count(k, n=1):
        counts[k] = counts.get(k, 0) + n

    river_or_pool = (kind == 1) | (kind == 3) | (kind == 4)
    near_water = (~wet) & (d_dry <= 2)
    reedy = (bio == 4) | (bio == 5) | (bio == 3) | (bio == 13) | (bio == 8) | (bio == 9)
    # 1) reed clumps: clusters along the shore, thick on the "mud and reeds" bank
    for (j, i, x, z) in pick(near_water & reedy, 9.0, 0.13):
        n = 6 if bio[j, i] == 4 else (3 if bio[j, i] in (5, 13) else 2)
        for _ in range(int(rng.integers(max(1, n - 2), n + 1))):
            a = rng.uniform(0, math.tau)
            rr = rng.uniform(0.0, 2.6)
            add("polish_reeds", x + math.cos(a) * rr, z + math.sin(a) * rr, rng.uniform(0, 360), rng.uniform(0.75, 1.3), wl=wy(j, i))
            count("reeds")
    # 2) bank rocks right at the water line
    rocks = ["boulder_round", "boulder_flat", "polish_stones", "boulder_round", "rock_medium_outcrop"]
    for (j, i, x, z) in pick((~wet) & (d_dry <= 1) & (bio != 3), 23.0, 0.41):
        sp = rocks[int(rng.integers(0, len(rocks)))]
        k = rng.uniform(0.8, 1.6) if sp != "polish_stones" else rng.uniform(1.6, 3.0)
        add(sp, x, z, rng.uniform(0, 360), k, wl=wy(j, i))
        count("bank_rocks")
    # 3) surface roots on the floodplain a few metres back from the water
    roots = ["root_surface_long", "root_surface_knot"]
    for (j, i, x, z) in pick((~wet) & (d_dry >= 3) & (d_dry <= 8) & (bio == 5), 45.0, 0.77):
        add(roots[int(rng.integers(0, 2))], x, z, rng.uniform(0, 360), rng.uniform(0.7, 1.05))
        count("roots")
    # 4) sandbars in the shallows off the sandbar banks (just above the water line)
    sandy_shore = (~wet) & (d_dry <= 2) & (bio == 3)
    sand_near = grow(sandy_shore, 6) <= 6
    for (j, i, x, z) in pick(wet & (kind == 1) & (d_wet >= 2) & (d_wet <= 5) & sand_near, 15.0, 0.29):
        y = wy(j, i)
        if math.isnan(y):
            continue
        # long side along the shore: turn toward the nearest dry pixel and lie across it
        win = d_wet[max(0, j - 6):j + 7, max(0, i - 6):i + 7]
        dj, di = np.unravel_index(int(np.argmin(win)), win.shape)
        ang = math.degrees(math.atan2(float(dj - min(j, 6)), float(di - min(i, 6))))
        add("polish_sandbar", x, z, -ang + 90.0 + rng.uniform(-15, 15), rng.uniform(0.8, 1.5), "water", y - 0.16)
        count("sandbars")
    # 5) lily pad clusters near the shore, on the river, the stream's slow bends and the plunge pool
    for (j, i, x, z) in pick(wet & river_or_pool & (d_wet >= 2) & (d_wet <= 10), 21.0, 0.57):
        y = wy(j, i)
        if math.isnan(y):
            continue
        if math.hypot(x - 705.2, z - (-881.9)) < 11.0:
            continue        # not in the foam where the waterfall lands
        for _ in range(int(rng.integers(1, 4))):
            a = rng.uniform(0, math.tau)
            rr = rng.uniform(0.0, 2.5)
            add("polish_lily_pads", x + math.cos(a) * rr, z + math.sin(a) * rr, rng.uniform(0, 360), rng.uniform(0.8, 1.4), "water", y + 0.09)   # just above the wave tops
            count("lily_pads")
    return counts


def main():
    info = {"clearing": clearing(), "banks": banks()}
    by = {}
    for p in plants:
        by[p["s"]] = by.get(p["s"], 0) + 1
    out = {"about": "hub_polish extra plants and stones (tools/polish_placements.py, Oct 11, 2026); Godot world, Y up; "
                    "snap 'terrain' = put on the ground, 'water' = keep y (at the water line)",
           "counts": info, "by_species": by, "plants": plants}
    with open(OUT, "w") as f:
        json.dump(out, f)
    print("POLISH placements", json.dumps(info), "total", len(plants))
    print("POLISH by species", json.dumps(by))


if __name__ == "__main__":
    main()
