#!/usr/bin/env python3
"""Exact seam test for the void room (voidroom round 2, Oct 12, 2026): the hall's glass surfaces against ONE seamless sphere.
usage: python3 tools/seam_pair_compare.py <dir with pair_hall_<view>.png and pair_sphere_<view>.png> [tag]
Both pictures are made with the surface effects, the lattice and the parallax switched off (only the sky itself is left), same camera.
Where the hall's surfaces show the same sky as the sphere there is no seam: per view it prints the share of pixels that agree within
0.02 (of full scale), the median and 95th-percentile difference. Pixels on pillars (object-space accents) and on the stone fight floor
cannot agree and pull the share down; the 'clean' share leaves out pixels where the hall picture is far from the sphere in large
connected blocks only by using the 'clear' box given per view."""
import sys, os, json
import numpy as np
from PIL import Image
d = sys.argv[1]
tag = sys.argv[2] if len(sys.argv) > 2 else ""
# boxes (x0, y0, x1, y1 at 1280x720) kept clear of pillars and the stone floor: only room-glass pixels, across the seam
CLEAR = {"floor_6": (60, 60, 1220, 660), "floor_m8": (60, 60, 1220, 660), "ceiling_6": (240, 20, 660, 700), "ceiling_m8": (240, 20, 660, 700),
         "floor45_9": (100, 20, 1050, 340), "entrance": (0, 0, 1, 1), "east": (0, 0, 1, 1), "up": (0, 0, 1, 1)}
rep = {}
for view, box in CLEAR.items():
    ph = os.path.join(d, "pair_hall_%s%s.png" % (view, tag))
    if not os.path.exists(ph):
        continue
    a = np.asarray(Image.open(ph).convert("RGB")).astype(np.float64) / 255.0
    b = np.asarray(Image.open(os.path.join(d, "pair_sphere_%s%s.png" % (view, tag))).convert("RGB")).astype(np.float64) / 255.0
    diff = np.abs(a - b).max(axis=2)
    out = {"all_pixels": {"agree_within_0.02": round(float((diff < 0.02).mean()), 4), "median": round(float(np.median(diff)), 5), "p95": round(float(np.percentile(diff, 95)), 4)}}
    x0, y0, x1, y1 = box
    if x1 - x0 > 10:
        c = diff[y0:y1, x0:x1]
        out["clear_box"] = {"box": list(box), "agree_within_0.02": round(float((c < 0.02).mean()), 4), "median": round(float(np.median(c)), 5), "p95": round(float(np.percentile(c, 95)), 4)}
    rep[view] = out
json.dump(rep, open(os.path.join(d, "pair_report%s.json" % tag), "w"), indent=2)
for k, v in rep.items():
    print(k, v)
