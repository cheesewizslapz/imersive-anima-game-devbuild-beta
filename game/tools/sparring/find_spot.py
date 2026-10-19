# Sparring Grounds spot finder (sparring helper, Oct 11, 2026).
# Reads what the hub really draws (the FloraChunk rows in data/flora/ at the chunk nodes' positions in
# scenes/hub/hub_main.tscn) and the region heights, then scores candidate centres for a ~32 m round arena:
# flat ground, few trees/rocks to clear, away from the clearing, paths, trails, gazebo, garage and creature homes.
# usage: python3 -I tools/sparring/find_spot.py <proj> <region_height_4096.r16> [out.json]
import json, math, re, sys
import numpy as np

proj = sys.argv[1]
r16 = sys.argv[2]
out = sys.argv[3] if len(sys.argv) > 3 else None

tscn = open(proj + "/scenes/hub/hub_main.tscn").read()
plants = []   # (x, z, species, set)
for blk in tscn.split("\n[node ")[1:]:
    if 'data_file = "res://data/flora/' not in blk:
        continue
    m = re.search(r'data_file = "res://data/flora/([a-z_]+)\.json"', blk)
    k = re.search(r'chunk_key = "([^"]+)"', blk)
    t = re.search(r'transform = Transform3D\(([^)]*)\)', blk)
    if not (m and k):
        continue
    if "_far\"" in blk.split("\n")[0]:
        continue   # far copies use the same rows
    ox = oy = oz = 0.0
    if t:
        v = [float(a) for a in t.group(1).split(",")]
        ox, oy, oz = v[9], v[10], v[11]
    name = m.group(1)
    rows = json.load(open(proj + "/data/flora/" + name + ".json"))["chunks"].get(k.group(1), [])
    for r in rows:
        x, z = r[0] + ox, r[2] + oz
        if abs(x) < 160 and abs(z - 26) < 160:
            plants.append((x, z, name, float(r[4])))

def kind(name):
    if "_tree_" in name: return "tree"
    if "boulder" in name or "rock_" in name or "root_" in name: return "rock"
    if "path_stone" in name: return "path"
    if "fern_giant" in name or "broadleaf" in name or "shrub" in name: return "bush"
    return "small"

H = np.fromfile(r16, dtype="<u2").reshape(4096, 4096).astype(np.float32) * 0.01
def height(x, z):   # Godot x, z -> metres above clearing (world y)
    i = int(round(x + 2048)); j = int(round(z - 26 + 2048))
    return float(H[j, i]) - 60.0

meta = json.load(open(proj + "/world_data/source/region_meta.json"))
trail_pts = []
for t in meta["trails"].values():
    for p in t["points"][:40]:
        trail_pts.append((p[0], p[1] + 26.0))
life = json.load(open(proj + "/data/life_layout.json"))
homes = []
for b in life["beasts"]:
    homes.append((b["home"][0], b["home"][2], b.get("radius", 5)))
homes.append((life["giant"]["home"][0], life["giant"]["home"][2], life["giant"]["radius"]))
for h in life["herds"]:
    homes.append((h["centre"][0], h["centre"][2], h["radius"]))
for v in life["visitors"]:
    homes.append((v["home"][0], v["home"][2], v["radius"]))

R = 16.0
cands = []
for cx in np.arange(-90, 91, 2.0):
    for cz in np.arange(-40, 121, 2.0):
        dc = math.hypot(cx, cz - 26)
        if dc < 24 + R + 2:          # keep out of the clearing (r 24)
            continue
        if dc > 75:                   # "near the clearing"
            continue
        # garage + mound: interior x -14..14, z -13..13, mound ~20 m beyond the sides/back
        if -36 < cx < 36 and cz < 14 + R and cz > -36 - R:
            continue
        if math.hypot(cx + 14, cz - 26) < 30 + R:   # gazebo
            pass
        dtrail = min(math.hypot(cx - a, cz - b) for a, b in trail_pts)
        if dtrail < R + 4:
            continue
        hs = []
        for a in np.linspace(0, 2 * math.pi, 24, endpoint=False):
            for rr in (0, 6, 11, R):
                hs.append(height(cx + rr * math.cos(a), cz + rr * math.sin(a)))
        hs = np.array(hs)
        spread = float(hs.max() - hs.min())
        if spread > 3.0:
            continue
        inside = [p for p in plants if math.hypot(p[0] - cx, p[1] - cz) < R + 1.5]
        trees = sum(1 for p in inside if kind(p[2]) == "tree")
        rocks = sum(1 for p in inside if kind(p[2]) == "rock")
        bush = sum(1 for p in inside if kind(p[2]) == "bush")
        small = sum(1 for p in inside if kind(p[2]) == "small")
        path = sum(1 for p in inside if kind(p[2]) == "path")
        if path:
            continue
        hit_home = sum(1 for (hx, hz, hr) in homes if math.hypot(hx - cx, hz - cz) < R + hr + 2)
        dg = math.hypot(cx + 14, cz - 26)
        score = trees * 10 + rocks * 3 + bush * 1 + small * 0.1 + spread * 6 + hit_home * 25 + max(0, dc - 45) * 0.8
        cands.append(dict(c=[float(cx), float(cz)], d_clearing=round(dc, 1), d_gazebo=round(dg, 1), d_trail=round(dtrail, 1),
                          spread=round(spread, 2), h=round(float(hs.mean()), 2), trees=trees, rocks=rocks, bush=bush,
                          small=small, homes=hit_home, score=round(score, 1)))
cands.sort(key=lambda c: c["score"])
for c in cands[:25]:
    print(c)
print(len(plants), "plants near; candidates", len(cands))
if out:
    json.dump({"best": cands[:40]}, open(out, "w"), indent=1)
