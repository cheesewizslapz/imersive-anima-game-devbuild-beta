#!/usr/bin/env python3
"""Seam test for the void room (voidroom round 2, Oct 12, 2026).
usage: python3 tools/seam_analysis.py <dir with corner_*<tag>.png, set_*<tag>.png and seams<tag>.json> [tag]
For each picture of a corner (wall-floor, wall-ceiling) looked at straight on: a strip of pixels 3..43 px from the projected
seam line on each side (columns kept clear of pillars and the stone floor). Reports mean colour and star density (share of
pixels with luminance above 0.5) on both sides and their ratio. Over the "set_*" pictures (the same two corners from five spots
along the wall) it also reports the sums over all pictures, which is the number to judge by (a single strip holds only a few
hundred star pixels, so one picture alone is noisy); stars are white-blue pixels above 0.5 luminance. Continuous space: ratios within 10%."""
import sys, json, os
import numpy as np
from PIL import Image
d = sys.argv[1]
tag = sys.argv[2] if len(sys.argv) > 2 else ""
seams = json.load(open(os.path.join(d, "seams%s.json" % tag)))
COLS = {"corner_floor": [(80, 1200)], "corner_floor45": [(100, 1050)], "corner_ceiling": [(240, 660), (900, 1200)]}   # (at 1280x720)
T0, T1, THR = 3, 43, 0.5


def lum(a):
    return a[..., 0] * 0.2126 + a[..., 1] * 0.7152 + a[..., 2] * 0.0722


def strips(name):
    im = np.asarray(Image.open(os.path.join(d, name + tag + ".png")).convert("RGB")).astype(np.float64) / 255.0
    h, w, _ = im.shape
    ys = int(round(seams[name]["ny"] * h))
    sel = np.zeros(w, bool)
    for a, b in COLS.get(name, [(w // 8, w - w // 8)]):
        sel[a:b] = True
    return im[ys - T1:ys - T0][:, sel], im[ys + T0:ys + T1][:, sel], ys


def starmask(a):
    """star pixels: bright and not amber (the lattice's glowing nodes are amber, so they are not counted as stars)"""
    return (lum(a) > THR) & (a[..., 2] >= 0.9 * a[..., 0])


def stats(above, below):
    la, lb = lum(above), lum(below)
    ma, mb = starmask(above), starmask(below)
    return {"mean_rgb_above": [round(float(v), 4) for v in above.mean(axis=(0, 1))], "mean_rgb_below": [round(float(v), 4) for v in below.mean(axis=(0, 1))],
            "mean_lum_ratio_below_over_above": round(float(lb.mean() / max(la.mean(), 1e-9)), 3),
            "star_pixels_above": int(ma.sum()), "star_pixels_below": int(mb.sum()),
            "star_density_ratio": round(float(mb.mean() / max(ma.mean(), 1e-9)), 3)}


rep = {}
for name in ("corner_floor", "corner_floor45", "corner_ceiling"):
    if name in seams:
        a, b, ys = strips(name)
        rep[name] = dict(stats(a, b), seam_row=ys)
for kind in ("floor", "ceiling"):
    A, B = [], []
    for name in seams:
        if name.startswith("set_" + kind):
            a, b, _ = strips(name)
            A.append(a.reshape(-1, 3)); B.append(b.reshape(-1, 3))
    if A:
        A, B = np.concatenate(A)[None], np.concatenate(B)[None]
        rep["all_%s_corners" % kind] = dict(stats(A, B), pictures=len([n for n in seams if n.startswith("set_" + kind)]))
json.dump(rep, open(os.path.join(d, "seam_report%s.json" % tag), "w"), indent=2)
for k, v in rep.items():
    print(k, {a: v[a] for a in ("mean_lum_ratio_below_over_above", "star_pixels_above", "star_pixels_below", "star_density_ratio")})
