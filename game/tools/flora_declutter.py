#!/usr/bin/env python3
"""Thins the plants around the garage so you can walk (Oct 13, 2026). The map layout is unchanged:
only plants are removed, nothing is moved or added, so every kept plant stays exactly where it was.

What it edits (same file formats, so the game loads them unchanged):
  data/flora_near.json, data/flora_jungle.json, data/flora_polish.json     (source lists, key "plants")
  data/flora/<set>_<species>.json                                          (what the game reads: chunk rows)
The decision is made once on the source lists and copied to the game's chunk files by matching position
(within 2.5 cm) and species. Rebuilding with tools/build_hub.gd keeps the thinning because the source
lists are thinned too.

Rules (all numbers live in KEEP0 / RAMP below):
  * distance d = the smaller of: metres from the garage (0,0) and metres from the clearing centre (0,26) + 12.
  * Each kind has a keep share k0 for d <= 30 m. From 30 m it rises smoothly (smoothstep) to 1.0 at 140 m.
  * A plant is dropped when a seeded hash of (kind, position) is above its keep share. Same input, same result.
  * Corridors: big/blocking kinds are always removed within 3 m of the stone path, 3.5 m of the trails,
    3 m round the garage, the gazebo and the creature homes (see ZONES).
  * Spacing: solid things (trees, boulders, rocks, mushroom clusters) keep at least 4 m between them near the
    garage, fading to 0 at 120 m, so they cannot form a wall.
  * Always kept: path stones, the root arch over each trail mouth, the tree spots on the garage mound.
  * Scale anchors: knee-high flowers and moss within 8 m of the path/trails keep at least 80 % (d < 60 m).

Usage:
  python3 tools/flora_declutter.py --dry     # print the numbers, write nothing
  python3 tools/flora_declutter.py --apply   # back up to _checkpoints_v41/declutter (once), then write
"""
import json, os, sys, glob, math, shutil, zlib, argparse
from collections import defaultdict, Counter

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
BACKUP = os.path.normpath(os.path.join(PROJ, "..", "_checkpoints_v41", "declutter"))
SEED = "declutter-2026-10-13"
GARAGE = (0.0, 0.0)
CLEARING = (0.0, 26.0)
RAMP_START, RAMP_END = 30.0, 140.0
SPACING_M, SPACING_END = 4.0, 120.0

# keep share for d <= 30 m: (share, class)  class: hard = solid, blocks walking; soft = visual bulk; small = low
def kind_of(sp):
    if sp.startswith("tree_giant_mushroom"): return 0.0, "hard"
    if sp.startswith("tree_titan"): return 0.15, "hard"
    if sp.startswith("tree_"): return 0.35, "hard"
    if sp in ("boulder_pebbles", "boulder_small_sprout"): return 0.7, "small"
    if sp.startswith("boulder_") or sp.startswith("rock_medium"): return 0.30, "hard"
    if sp.startswith("crystal_cluster"): return 0.5, "soft"
    if sp.startswith("shroom_cluster"): return 0.30, "hard"
    if sp.startswith("fern_giant"): return 0.30, "soft"
    if sp.startswith("shrub_"): return 0.35, "soft"
    if sp == "plant_broadleaf_tall": return 0.30, "soft"
    if sp.startswith("plant_broadleaf"): return 0.40, "soft"
    if sp == "flower_orb": return 0.5, "soft"        # has a small collider
    if sp.startswith("flower_"): return 0.85, "small"
    if sp == "grass_tuft": return 0.55, "small"
    if sp == "moss_tuft": return 0.60, "small"
    if sp.startswith("path_stone"): return 1.0, "protect"
    if sp == "root_surface_arch": return 1.0, "protect"
    if sp.startswith("root_surface"): return 0.5, "soft"
    if sp in ("polish_pebbles", "polish_stones"): return 0.7, "small"
    return 1.0, "small"     # water things (reeds, lily pads, sandbars, bank roots) and anything unknown: untouched

ANCHORS = ("flower_trumpet", "flower_trumpet_blue", "flower_spiral", "moss_tuft")

def smooth(a, b, x):
    t = min(1.0, max(0.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)

def u_of(sp, x, z):
    h = zlib.crc32(("%s|%s|%.1f|%.1f" % (SEED, sp, x, z)).encode())
    return (h % 1000003) / 1000003.0

def seg_dist(px, pz, ax, az, bx, bz):
    dx, dz = bx - ax, bz - az
    L = dx * dx + dz * dz
    t = 0.0 if L == 0 else max(0.0, min(1.0, ((px - ax) * dx + (pz - az) * dz) / L))
    return math.hypot(px - (ax + t * dx), pz - (az + t * dz))

def poly_dist(px, pz, pts):
    return min(seg_dist(px, pz, pts[i][0], pts[i][1], pts[i + 1][0], pts[i + 1][1]) for i in range(len(pts) - 1))

def build_zones():
    """returns paths [(pts, half_width)], circles [(x, z, r)], rects [(x0,z0,x1,z1)] to keep clear of blockers"""
    meta = json.load(open(os.path.join(PROJ, "data", "manifests", "region_meta.json")))
    paths = [([(0.0, 13.6), (0.0, 26.0), (-9.96, 33.47)], 3.0)]
    trails = []
    for k in ("trail_west", "trail_east"):
        pts = [(p[0], p[1] + 26.0) for p in meta["trails"][k]["points"]]
        pts = [(math.copysign(18.0, pts[0][0]), 26.0)] + pts
        pts = [p for p in pts if math.hypot(p[0], p[1]) < 230.0] or pts[:3]
        paths.append((pts, 3.5)); trails.append(pts)
    circles = [(-16.0, 38.0, 9.6)]                         # gazebo (6.6 m radius + 3 m)
    life = json.load(open(os.path.join(PROJ, "data", "life_layout.json")))
    for g in life.get("herds", []): circles.append((g["centre"][0], g["centre"][2], g["radius"] + 1.5))
    for g in life.get("beasts", []): circles.append((g["home"][0], g["home"][2], g["radius"] + 1.5))
    for g in life.get("visitors", []): circles.append((g["home"][0], g["home"][2], g["radius"] + 1.5))
    gi = life.get("giant")
    if gi: circles.append((gi["home"][0], gi["home"][2], gi["radius"] + 1.5))
    rects = [(-16.5 - 3, -15.5 - 3, 16.5 + 3, 15.5 + 3),   # garage + 3 m
             (-9.5, 10.0, 9.5, 16.5)]                      # door apron
    return paths, circles, rects, [(0.0, 13.6), (0.0, 26.0), (-9.96, 33.47)], trails

def in_corridor(x, z, Z):
    paths, circles, rects, _, _ = Z
    for pts, w in paths:
        if poly_dist(x, z, pts) < w: return True
    for cx, cz, r in circles:
        if math.hypot(x - cx, z - cz) < r: return True
    for x0, z0, x1, z1 in rects:
        if x0 <= x <= x1 and z0 <= z <= z1: return True
    return False

def d_eff(x, z):
    return min(math.hypot(x - GARAGE[0], z - GARAGE[1]), math.hypot(x - CLEARING[0], z - CLEARING[1]) + 12.0)

SRC = (("flora_near.json", "near"), ("flora_jungle.json", "jungle"), ("flora_polish.json", "polish"))

def decide(Z):
    """returns dict (set, index) -> reason string (removed) and kept set; runs on the source lists"""
    cand = []   # every plant
    for name, st in SRC:
        d = json.load(open(os.path.join(PROJ, "data", name)))
        for i, e in enumerate(d["plants"]):
            cand.append((st, i, e))
    removed = {}
    hard_pool = []
    accepted = []   # (x, z) of kept hard things
    path_pts = Z[3]; trails = Z[4]
    for st, i, e in cand:
        sp = e["s"]; x, _, z = e["p"]
        d = d_eff(x, z)
        if d >= RAMP_END and not (abs(x) < 250 and abs(z) < 250 and in_corridor(x, z, Z)):
            continue                                        # far away: untouched (and no zone is out there)
        k0, cls = kind_of(sp)
        if cls == "protect": continue
        if e.get("band") in ("mound", "mound_root"):        # deliberate tree spots on the garage mound
            if cls == "hard": accepted.append((x, z))
            continue
        if in_corridor(x, z, Z) and cls in ("hard", "soft"):
            removed[(st, i)] = "corridor"; continue
        keep = k0 + (1.0 - k0) * smooth(RAMP_START, RAMP_END, d)
        if e.get("band") in ("inner", "mid", "outer") and sp.startswith("tree_"):
            keep = max(keep, 0.7)                           # the ring of titans framing the clearing
        if sp in ANCHORS and d < 60.0:
            near = min(poly_dist(x, z, path_pts), min(poly_dist(x, z, t) for t in trails))
            if near < 8.0: keep = max(keep, 0.8)
        if u_of(sp, x, z) >= keep:
            removed[(st, i)] = "thinned"; continue
        if cls == "hard" and d < SPACING_END:
            hard_pool.append((st, i, sp, x, z, d))
    # spacing among solid things: greedy in seeded order, protected ones first
    cell = 6.0; grid = defaultdict(list)
    for x, z in accepted: grid[(int(x // cell), int(z // cell))].append((x, z))
    hard_pool.sort(key=lambda t: (0 if t[2].startswith("tree_") else 1, u_of(t[2], t[3], t[4])))
    for st, i, sp, x, z, d in hard_pool:
        S = SPACING_M * (1.0 - smooth(RAMP_START, SPACING_END, d))
        ok = True
        if S > 0:
            cx, cz = int(x // cell), int(z // cell)
            for gx in (cx - 1, cx, cx + 1):
                for gz in (cz - 1, cz, cz + 1):
                    for ox, oz in grid.get((gx, gz), ()):
                        if math.hypot(x - ox, z - oz) < S: ok = False
        if ok: grid[(int(x // cell), int(z // cell))].append((x, z))
        else: removed[(st, i)] = "spacing"
    return removed, cand

def load_json(path): return json.load(open(path, encoding="utf-8"))

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apply", action="store_true"); ap.add_argument("--dry", action="store_true")
    a = ap.parse_args()
    if not (a.apply or a.dry): ap.error("pass --dry or --apply")
    Z = build_zones()
    removed, cand = decide(Z)
    why = Counter(removed.values()); print("removed from source lists:", len(removed), dict(why), "of", len(cand))
    # position keys of removed and kept source plants, per species
    dec = {}
    for st, i, e in cand:
        x, _, z = e["p"]
        dec[(e["s"], int(round(x * 20)), int(round(z * 20)))] = (st, i) in removed
    def lookup(sp, x, z):
        cx, cz = int(round(x * 20)), int(round(z * 20))
        best = None
        for dx in (-1, 0, 1):
            for dz in (-1, 0, 1):
                v = dec.get((sp, cx + dx, cz + dz))
                if v is not None: best = v if best is None else (best and v)
        return best     # True remove, False keep, None unknown (keep)
    # runtime files
    plan = []
    unmatched = 0; rt_removed = 0; rt_total = 0
    for path in sorted(glob.glob(os.path.join(PROJ, "data", "flora", "*.json"))):
        d = load_json(path); ox, oz = d.get("origin", [0.0, 26.0]); sp = d["species"]
        changed = False
        for key, rows in d["chunks"].items():
            size = float(key.split(":")[0]); i, j = [int(v) for v in key.split(":")[1].split(",")]
            cx, cz = ox + i * size, oz + j * size
            keep_rows = []
            for r in rows:
                rt_total += 1
                v = lookup(sp, cx + r[0], cz + r[2])
                if v is None: unmatched += 1
                if v: rt_removed += 1; changed = True
                else: keep_rows.append(r)
            d["chunks"][key] = keep_rows
        if changed: plan.append((path, d))
    print("game chunk rows: %d, removed %d, not found in source (kept) %d" % (rt_total, rt_removed, unmatched))
    if a.dry: return
    # backup once, never overwrite an existing backup
    files = [os.path.join(PROJ, "data", n) for n, _ in SRC] + [p for p, _ in plan]
    for f in files:
        dst = os.path.join(BACKUP, os.path.relpath(f, PROJ))
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        if not os.path.exists(dst): shutil.copy2(f, dst)
    # write sources
    for name, st in SRC:
        p = os.path.join(PROJ, "data", name); d = load_json(p)
        d["plants"] = [e for i, e in enumerate(d["plants"]) if (st, i) not in removed]
        if name == "flora_polish.json":
            by = Counter(e["s"] for e in d["plants"]); d["by_species"] = dict(by)
        open(p, "w", encoding="utf-8").write(json.dumps(d))
    for path, d in plan:
        open(path, "w", encoding="utf-8").write(json.dumps(d, separators=(",", ":")))
    print("written. backup in", BACKUP)

if __name__ == "__main__":
    main()
