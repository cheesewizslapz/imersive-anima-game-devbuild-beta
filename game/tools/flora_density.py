#!/usr/bin/env python3
"""Counts plant instances per kind per distance ring from the garage (world 0,0,0).

Reads the files the game actually loads: data/flora/<set>_<species>.json (set = near, jungle, polish).
Rows there are [x, y, z, turn, scale] relative to a chunk centre; chunk key "size:i,j",
centre = origin + (i, j) * size, origin = [0, 26] (the clearing).
Also can read the source lists (data/flora_near.json, flora_jungle.json, flora_polish.json) with --src,
and the extra layer data/life/flora_v3.json with --extra.

Usage:
  python3 tools/flora_density.py                 # table of the current runtime files
  python3 tools/flora_density.py --dir PATH      # read a different flora folder (e.g. a backup)
  python3 tools/flora_density.py --json out.json # also write the numbers
  python3 tools/flora_density.py --src           # source lists instead
"""
import json, os, sys, glob, math, argparse
from collections import defaultdict

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
RINGS = [(0, 30), (30, 60), (60, 120), (120, 250), (250, 500)]

# kind groups used in the tables
def group_of(sp):
    if sp.startswith("tree_giant_mushroom"): return "giant mushroom"
    if sp.startswith("tree_titan"): return "titan tree"
    if sp.startswith("tree_"): return "other tree"
    if sp.startswith("fern_giant"): return "giant fern"
    if sp.startswith("boulder") or sp.startswith("rock_") or sp.startswith("crystal_cluster"): return "boulder/rock/crystal"
    if sp.startswith("shrub_") or sp.startswith("plant_broadleaf"): return "shrub/broadleaf"
    if sp.startswith("shroom_cluster"): return "shroom cluster"
    if sp.startswith("flower_"): return "flower"
    if sp in ("grass_tuft", "moss_tuft"): return sp
    if sp.startswith("path_stone"): return "path stone"
    if sp.startswith("polish_") or sp.startswith("root_"): return "polish/root detail"
    return "other"

def load_runtime(flora_dir):
    """yield (set, species, x, z) in world metres"""
    for path in sorted(glob.glob(os.path.join(flora_dir, "*.json"))):
        d = json.load(open(path))
        ox, oz = d.get("origin", [0.0, 26.0])
        st, sp = d["set"], d["species"]
        for key, rows in d["chunks"].items():
            size_s, ij = key.split(":")
            size = float(size_s); i, j = [int(v) for v in ij.split(",")]
            cx, cz = ox + i * size, oz + j * size
            for r in rows:
                yield st, sp, cx + r[0], cz + r[2]

def load_src():
    for name, st in (("flora_near.json", "near"), ("flora_jungle.json", "jungle"), ("flora_polish.json", "polish")):
        d = json.load(open(os.path.join(PROJ, "data", name)))
        for e in d["plants"]:
            yield st, e["s"], e["p"][0], e["p"][2]

def load_extra():
    d = json.load(open(os.path.join(PROJ, "data", "life", "flora_v3.json")))
    cm = d.get("chunk_m", 128.0)
    for sp, ch in d["chunks"].items():
        for k, rows in ch.items():
            for r in rows:   # rows [x,y,z,turn,scale] world coords
                yield "extra", sp, r[0], r[2]

def ring_of(dist):
    for n, (a, b) in enumerate(RINGS):
        if a <= dist < b: return n
    return None

def measure(it):
    byk = defaultdict(lambda: [0] * len(RINGS))
    tot = [0] * len(RINGS)
    for st, sp, x, z in it:
        n = ring_of(math.hypot(x, z))
        if n is None: continue
        byk[group_of(sp)][n] += 1
        tot[n] += 1
    return byk, tot

def area(n):
    a, b = RINGS[n]
    return math.pi * (b * b - a * a)

def print_table(byk, tot, title):
    print(title)
    hdr = "%-22s" % "kind" + "".join("%12s" % ("%d-%d m" % r) for r in RINGS)
    print(hdr); print("-" * len(hdr))
    for k in sorted(byk, key=lambda k: -sum(byk[k])):
        print("%-22s" % k + "".join("%12d" % v for v in byk[k]))
    print("%-22s" % "TOTAL" + "".join("%12d" % v for v in tot))
    print("%-22s" % "per 100 m2" + "".join("%12.2f" % (tot[n] * 100.0 / area(n)) for n in range(len(RINGS))))

if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--dir", default=os.path.join(PROJ, "data", "flora"))
    ap.add_argument("--src", action="store_true")
    ap.add_argument("--extra", action="store_true")
    ap.add_argument("--json")
    a = ap.parse_args()
    it = load_src() if a.src else (load_extra() if a.extra else load_runtime(a.dir))
    byk, tot = measure(it)
    print_table(byk, tot, "source lists" if a.src else ("extra layer" if a.extra else "runtime files: " + a.dir))
    if a.json:
        json.dump({"rings": RINGS, "by_kind": byk, "total": tot, "per100m2": [tot[n] * 100.0 / area(n) for n in range(len(RINGS))]}, open(a.json, "w"), indent=1)
