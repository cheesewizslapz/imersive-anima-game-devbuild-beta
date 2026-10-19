#!/usr/bin/env python3
"""Placement generator for regions 3 and 4 (regions_assembly helper, Claude, Oct 11, 2026).

Reads the small region maps in world_data_<region>/source/ (biome classes, scatter densities, crystal density,
water mask, region_meta.json) and writes, per region, data/regions/<region>/:
  flora.json   candidate plants {"s": species, "p": [x, 0, z], "r": turn_deg, "k": scale}. Heights, slope limits
               and chunking are done by tools/build_regions.gd (it reads the real Terrain3D heights).
  life.json    creature spots (candidate homes per group, the builder keeps the flattest), flyer volumes
  props.json   beacon, railing pad, arches and floating shards (Hollowmaw), all in Godot world coordinates
Run:  python3 tools/make_region_placements.py        (needs numpy and Pillow; about 20 s)

How plants are chosen: every 2 m scatter pixel gets an expected count = density (per 100 m2, by biome class)
x the scatter channel there x a zone factor: 1 near the arrival pad, along the trails and at the viewpoints
("focus" zones), smaller elsewhere for small plants (they are only drawn within 50-130 m anyway). Then a
Poisson draw and a random spot inside the pixel. Seeds are fixed: the same maps give the same plants.
"""
import json, math, os, sys
import numpy as np
from PIL import Image

Image.MAX_IMAGE_PIXELS = None
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))

# kind: tree | bigrock | rock | under | small | grass   (chunk size and draw distance in build_regions.gd)
# ch: R trees, G undergrowth, B rocks, X crystals (scatter channels); dens: per 100 m2 at channel value 1, by class
# far: zone factor outside the focus zones; slope: max ground slope in degrees (min, max); sink: metres into the ground
SPECIES = {
    "skyspine": [
        {"s": "taiga_needle_pine_a", "kind": "tree", "ch": "R", "dens": {6: 0.20}, "scale": [0.75, 1.3], "sink": 0.2, "slope": [0, 36]},
        {"s": "taiga_needle_pine_b", "kind": "tree", "ch": "R", "dens": {6: 0.10, 4: 0.6, 19: 0.6}, "scale": [0.7, 1.3], "sink": 0.2, "slope": [0, 36]},
        {"s": "mountain_stone_pine", "kind": "tree", "ch": "R", "dens": {4: 1.4, 5: 1.4, 7: 0.8, 8: 0.6, 19: 0.6}, "scale": [0.7, 1.3], "sink": 0.3, "slope": [0, 45]},
        {"s": "taiga_glowcap_log", "kind": "under", "ch": "R", "dens": {6: 0.05}, "scale": [0.8, 1.3], "sink": 0.1, "slope": [0, 20], "far": 0.04},
        {"s": "tundra_lichen_tuft", "kind": "grass", "ch": "G", "dens": {4: 9.0, 6: 2.5, 19: 4.0, 3: 2.0, 7: 2.0}, "scale": [0.7, 1.5], "sink": 0.01, "slope": [0, 36], "far": 0.0},
        {"s": "mountain_alpine_grass", "kind": "grass", "ch": "G", "dens": {5: 9.0, 4: 2.5, 8: 1.5, 7: 2.0}, "scale": [0.7, 1.4], "sink": 0.01, "slope": [0, 38], "far": 0.0},
        {"s": "tundra_lichen_mat", "kind": "small", "ch": "G", "dens": {4: 0.7, 19: 0.6, 6: 0.25}, "scale": [0.5, 2.2], "sink": 0.02, "slope": [0, 30], "far": 0.0},
        {"s": "mountain_cushion_bloom", "kind": "small", "ch": "G", "dens": {5: 1.0, 4: 0.3, 8: 0.15}, "scale": [0.5, 1.8], "sink": 0.03, "slope": [0, 35], "far": 0.0},
        {"s": "tundra_puffball_moss", "kind": "small", "ch": "G", "dens": {4: 0.3, 19: 0.5, 3: 0.4}, "scale": [0.6, 1.6], "sink": 0.03, "slope": [0, 25], "far": 0.0},
        {"s": "tundra_chime_shrub", "kind": "under", "ch": "G", "dens": {4: 0.10, 5: 0.12}, "scale": [0.7, 1.4], "sink": 0.03, "slope": [0, 25], "far": 0.04},
        {"s": "mountain_scree_boulders", "kind": "rock", "ch": "B", "dens": {8: 0.30, 7: 0.5, 5: 0.12, 4: 0.06, 19: 0.2, 11: 0.03}, "scale": [0.4, 2.4], "sink": 0.15, "slope": [0, 42], "far": 0.25},
        {"s": "taiga_boulder_snowcap", "kind": "rock", "ch": "B", "dens": {8: 0.06, 4: 0.08, 6: 0.12, 11: 0.05, 19: 0.1, 5: 0.06}, "scale": [0.4, 2.5], "sink": 0.25, "slope": [0, 40], "far": 0.25},
        {"s": "mountain_crag", "kind": "bigrock", "ch": "B", "dens": {9: 0.6, 8: 0.012, 11: 0.012}, "scale": [0.6, 3.0], "sink": 1.0, "slope": [15, 70]},
        {"s": "mountain_glacier_chunk", "kind": "bigrock", "ch": "B", "dens": {12: 2.0, 13: 0.6, 11: 0.015}, "scale": [0.6, 2.6], "sink": 0.5, "slope": [0, 42]},
        {"s": "tundra_frost_crystals", "kind": "small", "ch": "X", "dens": {10: 0.12, 9: 0.6, 12: 0.4, 13: 0.4, 18: 0.6, 5: 1.0, 8: 0.5}, "scale": [0.5, 2.2], "sink": 0.05, "slope": [0, 45], "far": 0.0},
        {"s": "mountain_crystal_edelweiss", "kind": "small", "ch": "G", "dens": {5: 0.06, 4: 0.03}, "scale": [0.8, 1.8], "sink": 0.01, "slope": [0, 45], "far": 0.0},
    ],
    "hollowmaw": [
        {"s": "mountain_stone_pine", "kind": "tree", "ch": "R", "dens": {14: 0.30, 13: 0.5, 10: 0.8, 11: 0.8, 12: 0.6, 7: 0.4}, "scale": [0.7, 1.3], "sink": 0.3, "slope": [0, 40]},
        {"s": "savanna_bottle_tree", "kind": "tree", "ch": "R", "dens": {13: 0.35, 14: 0.02}, "scale": [0.8, 1.3], "sink": 0.3, "slope": [0, 15]},
        {"s": "savanna_umbrella_tree_b", "kind": "tree", "ch": "R", "dens": {13: 0.25, 14: 0.03}, "scale": [0.8, 1.25], "sink": 0.2, "slope": [0, 18]},
        {"s": "desert_lantern_palm", "kind": "tree", "ch": "R", "dens": {4: 1.0, 17: 1.0, 19: 1.0}, "scale": [0.7, 1.2], "sink": 0.15, "slope": [0, 22]},
        {"s": "savanna_amberstalk_grass", "kind": "grass", "ch": "G", "dens": {13: 9.0, 14: 5.0, 12: 3.0}, "scale": [0.7, 1.5], "sink": 0.02, "slope": [0, 32], "far": 0.0},
        {"s": "mountain_alpine_grass", "kind": "grass", "ch": "G", "dens": {14: 3.0, 13: 1.0, 10: 1.5, 7: 1.5}, "scale": [0.7, 1.4], "sink": 0.01, "slope": [0, 38], "far": 0.0},
        {"s": "desert_saltgrass_tuft", "kind": "grass", "ch": "G", "dens": {7: 3.0, 10: 2.5, 11: 3.0, 4: 5.0, 17: 5.0, 19: 5.0, 3: 3.0}, "scale": [0.6, 1.4], "sink": 0.02, "slope": [0, 34], "far": 0.0},
        {"s": "savanna_puffbush", "kind": "under", "ch": "G", "dens": {13: 0.15, 14: 0.35, 12: 0.1}, "scale": [0.6, 1.5], "sink": 0.05, "slope": [0, 25], "far": 0.04},
        {"s": "mountain_cushion_bloom", "kind": "small", "ch": "G", "dens": {7: 0.6, 10: 0.5, 11: 0.8}, "scale": [0.5, 1.8], "sink": 0.03, "slope": [0, 35], "far": 0.0},
        {"s": "desert_starbloom", "kind": "small", "ch": "G", "dens": {7: 0.4, 10: 0.35, 11: 0.5, 17: 0.6, 4: 0.4}, "scale": [0.7, 1.6], "sink": 0.02, "slope": [0, 28], "far": 0.0},
        {"s": "desert_rose_cactus", "kind": "under", "ch": "G", "dens": {7: 0.05, 10: 0.07, 11: 0.1, 13: 0.03}, "scale": [0.6, 1.3], "sink": 0.1, "slope": [0, 25], "far": 0.04},
        {"s": "savanna_flamelily", "kind": "small", "ch": "G", "dens": {4: 1.0, 17: 1.0, 19: 1.0}, "scale": [0.7, 1.4], "sink": 0.02, "slope": [0, 25], "far": 0.0},
        {"s": "mountain_scree_boulders", "kind": "rock", "ch": "B", "dens": {8: 0.30, 5: 0.6, 10: 0.08, 6: 0.3, 3: 0.1, 7: 0.05}, "scale": [0.4, 2.5], "sink": 0.15, "slope": [0, 42], "far": 0.25},
        {"s": "desert_hoodoo_rocks", "kind": "rock", "ch": "B", "dens": {10: 0.08, 11: 0.1, 7: 0.04}, "scale": [0.7, 2.0], "sink": 0.15, "slope": [0, 22], "far": 0.25},
        {"s": "savanna_kopje_rocks", "kind": "bigrock", "ch": "B", "dens": {13: 0.6, 14: 0.15, 12: 0.12}, "scale": [0.5, 2.2], "sink": 0.4, "slope": [0, 30]},
        {"s": "mountain_crag", "kind": "bigrock", "ch": "B", "dens": {12: 0.04, 10: 0.01}, "scale": [0.5, 2.2], "sink": 1.0, "slope": [15, 70]},
        {"s": "desert_mesa_chunk", "kind": "bigrock", "ch": "B", "dens": {10: 0.02, 8: 0.015}, "scale": [0.7, 2.5], "sink": 0.4, "slope": [12, 60]},
        {"s": "desert_crystal_spires", "kind": "bigrock", "ch": "X", "dens": {18: 1.2, 11: 0.3, 6: 0.25, 8: 0.15, 10: 0.2, 17: 0.4}, "scale": [0.5, 1.4], "sink": 0.2, "slope": [0, 28]},
    ],
}
# caps per species (focus-zone plants are kept first)
CAP = {"tree": 3200, "bigrock": 1600, "rock": 3000, "under": 2500, "small": 6000, "grass": 16000}


def load(region):
    S = os.path.join(ROOT, "world_data_%s" % region, "source")
    meta = json.load(open(os.path.join(S, "region_meta.json")))
    bio = np.array(Image.open(os.path.join(S, "region_biome_4096.png")))
    sc = np.array(Image.open(os.path.join(S, "region_scatter_2048.png"))).astype(np.float32) / 255.0
    cr = np.array(Image.open(os.path.join(S, "region_scatter_crystal_2048.png"))).astype(np.float32) / 255.0
    wm = np.array(Image.open(os.path.join(S, "region_water_mask_4096.png")))
    if wm.ndim == 3:
        wm = wm[..., 0]
    if bio.ndim == 3:
        bio = bio[..., 0]
    return meta, bio, sc, cr, wm


def polyline_mask(mask_shape, lines, half_width, px):
    """Boolean mask (2048 grid at px metres) of points within half_width of any polyline."""
    m = np.zeros(mask_shape, dtype=bool)
    hw = half_width / px
    for pts in lines:
        pts = np.asarray(pts, dtype=np.float64)
        for (x0, z0), (x1, z1) in zip(pts[:-1], pts[1:]):
            # bounding box of the segment, then distance
            i0 = int(max(0, (min(x0, x1) + 2048) / px - hw - 1)); i1 = int(min(mask_shape[1] - 1, (max(x0, x1) + 2048) / px + hw + 1))
            j0 = int(max(0, (min(z0, z1) + 2048) / px - hw - 1)); j1 = int(min(mask_shape[0] - 1, (max(z0, z1) + 2048) / px + hw + 1))
            if i1 < i0 or j1 < j0:
                continue
            ii, jj = np.meshgrid(np.arange(i0, i1 + 1), np.arange(j0, j1 + 1))
            X = ii * px - 2048 + px * 0.5
            Z = jj * px - 2048 + px * 0.5
            dx, dz = x1 - x0, z1 - z0
            L2 = dx * dx + dz * dz + 1e-9
            t = np.clip(((X - x0) * dx + (Z - z0) * dz) / L2, 0, 1)
            d = np.hypot(X - (x0 + t * dx), Z - (z0 + t * dz))
            m[j0:j1 + 1, i0:i1 + 1] |= d <= half_width
    return m


def circles_mask(shape, circles, px):
    m = np.zeros(shape, dtype=bool)
    jj, ii = np.mgrid[0:shape[0], 0:shape[1]]
    X = ii * px - 2048 + px * 0.5
    Z = jj * px - 2048 + px * 0.5
    for (x, z, r) in circles:
        m |= (X - x) ** 2 + (Z - z) ** 2 <= r * r
    return m


def focus_zones(region, meta):
    if region == "skyspine":
        a = meta["markers"]["arrival_point"]["world"]
        circles = [(a[0], a[2], 330.0)]
        for v in meta["viewpoints"]:
            w = v["world"]
            circles.append((w[0], w[2], 150.0))
        circles.append((0.0, 230.0, 200.0))   # lake south shore and the outflow
        lines = [t["points_xz_every_8m"] for t in meta["trails"]]
        return circles, lines, 45.0
    a = meta["markers"]["arrival_point"]["world"]
    circles = [(a[0], a[2], 320.0)]
    for v in meta["viewpoints"]:
        circles.append((v["world"][0], v["world"][2], 130.0))
    circles.append((288.0, -200.0, 160.0))   # the Glimmerfall, its pools and creek
    trail = [[p[0], p[1]] for p in meta["trail"]["points_xzy"]]
    return circles, [trail], 40.0


def plants(region):
    meta, bio, sc, cr, wm = load(region)
    rng = np.random.default_rng(20261011 + (0 if region == "skyspine" else 1))
    circles, lines, corridor = focus_zones(region, meta)
    focus = circles_mask((2048, 2048), circles, 2.0) | polyline_mask((2048, 2048), lines, corridor, 2.0)
    cls2 = bio[::2, ::2]
    chan = {"R": sc[..., 0], "G": sc[..., 1], "B": sc[..., 2], "X": cr}
    arrival = meta["markers"]["arrival_point"]["world"]
    pad_r = meta["markers"]["arrival_point"].get("pad_radius_m", 12.0) + 3.0
    out = []
    counts = {}
    for sp in SPECIES[region]:
        dens = np.zeros(cls2.shape, dtype=np.float32)
        for c, d in sp["dens"].items():
            dens[cls2 == int(c)] = d
        lam = dens * chan[sp["ch"]] * (4.0 / 100.0)
        far = sp.get("far", 1.0)
        lam = lam * np.where(focus, 1.0, far)
        n = rng.poisson(lam)
        jj, ii = np.nonzero(n)
        reps = n[jj, ii]
        jj = np.repeat(jj, reps)
        ii = np.repeat(ii, reps)
        x = ii * 2.0 - 2048 + rng.random(ii.size) * 2.0
        z = jj * 2.0 - 2048 + rng.random(ii.size) * 2.0
        # exact 1 m checks: dry ground, a class the species likes (not trail, pad or paving)
        pi = np.clip((x + 2048).astype(int), 0, 4095)
        pj = np.clip((z + 2048).astype(int), 0, 4095)
        ok = wm[pj, pi] == 0
        cl = bio[pj, pi]
        ok &= np.isin(cl, [int(c) for c in sp["dens"].keys()])
        ok &= (x - arrival[0]) ** 2 + (z - arrival[2]) ** 2 > pad_r ** 2
        x, z, inf = x[ok], z[ok], focus[jj[ok], ii[ok]]
        cap = CAP[sp["kind"]]
        if x.size > cap:
            # keep focus-zone plants first, then a random share of the rest
            order = np.argsort(np.where(inf, 0.0, 1.0) + rng.random(x.size) * 0.5)
            keep = order[:cap]
            x, z = x[keep], z[keep]
        k = rng.uniform(sp["scale"][0], sp["scale"][1], x.size)
        # small sizes more often than big ones
        k = sp["scale"][0] + (k - sp["scale"][0]) * rng.random(x.size) ** 0.6
        r = rng.uniform(0, 360, x.size)
        for a, b, c, d in zip(x, z, r, k):
            out.append({"s": sp["s"], "p": [round(float(a), 2), 0.0, round(float(b), 2)], "r": round(float(c), 1), "k": round(float(d), 3)})
        counts[sp["s"]] = int(x.size)
    rules = {s["s"]: {"kind": s["kind"], "sink": s["sink"], "slope": s["slope"]} for s in SPECIES[region]}
    return out, counts, rules


def candidates(bio, classes, target, radius, rng, n=40):
    """Up to n spots of the given classes near target (x, z), nearest first (the builder keeps the flattest)."""
    x0, z0 = target
    i0 = int(max(0, x0 + 2048 - radius)); i1 = int(min(4095, x0 + 2048 + radius))
    j0 = int(max(0, z0 + 2048 - radius)); j1 = int(min(4095, z0 + 2048 + radius))
    sub = bio[j0:j1:3, i0:i1:3]
    jj, ii = np.nonzero(np.isin(sub, classes))
    X = ii * 3 + i0 - 2048
    Z = jj * 3 + j0 - 2048
    d = np.hypot(X - x0, Z - z0)
    order = np.argsort(d + rng.random(d.size) * 12.0)
    out = []
    for o in order[: n * 6: 6]:
        out.append([float(X[o]), float(Z[o])])
    return out[:n]


def life(region, meta, bio):
    rng = np.random.default_rng(77 + (0 if region == "skyspine" else 1))
    beasts, herds, flyers = [], [], []
    C = "res://assets/regions/biomes/%s.glb"
    H = "res://assets/creatures/%s.glb"
    if region == "skyspine":
        groups = [
            ("mountain_spiral_climber", [5, 4, 8], (-640.0, 960.0), 3, 14.0, 1.13, 3.6, 7.0),
            ("tundra_woolly_grazer", [4, 19], (-60.0, 330.0), 5, 18.0, 0.65, 2.2, 6.0),
            ("tundra_frost_fox", [4, 5, 19, 3], (-470.0, 760.0), 2, 12.0, 0.55, 3.0, 6.0),
            ("tundra_frost_fox", [4, 19, 3], (330.0, 40.0), 2, 12.0, 0.55, 3.0, 6.0),
            ("mountain_spiral_climber", [5, 8, 4], (-200.0, -230.0), 3, 14.0, 1.13, 3.6, 7.0),
        ]
        hd = [("mountain_marmot_mole", [4, 5], (-610.0, 850.0), 7, 7.0), ("mountain_marmot_mole", [4, 19], (40.0, 300.0), 6, 6.0)]
        a = meta["markers"]["arrival_point"]["world"]
        flyers = [
            {"file": H % "flyer_quillwing", "style": "glider", "count": 4, "centre": [a[0] - 60.0, a[1] + 28.0, a[2]], "size": [150.0, 16.0, 120.0], "speed": 4.2},
            {"file": H % "flyer_skyray", "style": "glider", "count": 2, "centre": [-300.0, 330.0, 420.0], "size": [380.0, 60.0, 380.0], "speed": 2.6},
        ]
    else:
        groups = [
            ("savanna_stripe_grazer", [13], (170.0, 980.0), 6, 20.0, 1.32, 4.5, 8.0),
            ("savanna_crest_cat", [13, 14], (-170.0, 1040.0), 2, 14.0, 1.08, 4.0, 0.0),
            ("mountain_spiral_climber", [10, 7], (-130.0, 660.0), 3, 12.0, 1.13, 3.6, 6.0),
            ("desert_dune_strider", [7, 3, 10], (120.0, 140.0), 3, 16.0, 0.9, 2.6, 7.0),
            ("desert_salt_finworm", [3], (51.0, 54.0), 3, 8.0, 0.9, 2.0, 4.0),
        ]
        hd = [("mountain_marmot_mole", [13], (-20.0, 960.0), 7, 7.0)]
        a = meta["markers"]["arrival_point"]["world"]
        flyers = [
            {"file": H % "flyer_skyray", "style": "glider", "count": 3, "centre": [120.0, 520.0, 300.0], "size": [560.0, 120.0, 520.0], "speed": 2.6},
            {"file": H % "flyer_quillwing", "style": "glider", "count": 5, "centre": [a[0], a[1] + 26.0, a[2] - 60.0], "size": [180.0, 20.0, 160.0], "speed": 4.2},
        ]
    for (name, classes, target, count, radius, walk, run, flee) in groups:
        beasts.append({"file": C % name, "count": count, "radius": radius, "walk": walk, "run": run, "flee": flee,
                       "target": list(target), "candidates": candidates(bio, classes, target, 260, rng)})
    for (name, classes, target, count, radius) in hd:
        herds.append({"file": C % name, "count": count, "radius": radius, "speed": [0.2, 0.45], "anim": "walk",
                      "target": list(target), "candidates": candidates(bio, classes, target, 200, rng)})
    return {"beasts": beasts, "herds": herds, "flyers": flyers}


def props(region, meta):
    a = meta["markers"]["arrival_point"]
    w = a["world"]
    yaw = math.radians(a["yaw_deg"])
    fwd = (-math.sin(yaw), -math.cos(yaw))
    left = (fwd[1], -fwd[0])
    if region == "skyspine":
        # 9 m behind the arrival spot (the stairs up to the village leave the pad's west edge, 10 m away)
        beacon = [w[0] - fwd[0] * 9.0, w[1], w[2] - fwd[1] * 9.0]
    else:
        # behind and to the left: the trail leaves the pad straight behind the arrival spot (south)
        beacon = [w[0] - fwd[0] * 5.0 + left[0] * 5.5, w[1], w[2] - fwd[1] * 5.0 + left[1] * 5.5]
    out = {"beacon": {"file": "res://assets/regions/props/travel_beacon.glb", "at": [round(v, 2) for v in beacon], "rot_y": a["yaw_deg"],
                      "note": "behind the arrival spot, so the traveller arrives facing the view with the beacon at the back"},
           "pad": {"centre": w, "radius": a.get("pad_radius_m", 12.0), "yaw_deg": a["yaw_deg"]}}
    if region == "hollowmaw":
        out["arches"] = [{"file": "res://assets/regions/props/hollowmaw_arch_%s.glb" % x["name"], "name": x["name"], "at": x["world_base"], "rot_y": x["yaw_deg"]}
                         for x in meta["arches"]]
        out["shards"] = [{"file": "res://assets/regions/props/hollowmaw_shard_%02d.glb" % (i + 1), "name": s["name"], "at": s["world"], "yaw": s["yaw_deg"],
                          "tilt": s["tilt_deg"], "bob_m": s["bob_m"], "bob_period_s": s["bob_period_s"]} for i, s in enumerate(meta["floating_shards"])]
        out["trail_first_part"] = [[p[0], p[2] - 1397.0, p[1]] for p in meta["trail"]["points_xzy"][:60]]
    else:
        st = [t for t in meta["trails"] if t["name"] == "pilgrim_stair"][0]
        out["trail_first_part"] = st["points_xz_every_8m"][:30]
        # the Landing (200 m), the lower court (206 m) and the village terrace (214 m) are separated by sheer walls:
        # two stair flights up them (on the spur axis, z = 900), so the pilgrim stair can be reached from the pad
        out["stairs"] = [
            {"name": "LandingStair", "axis_z": 900.0, "x_search": [-552.0, -575.0], "dir": -1.0, "lower": 200.0, "upper": 206.0, "width": 5.0},
            {"name": "CourtStair", "axis_z": 900.0, "x_search": [-615.0, -645.0], "dir": -1.0, "lower": 206.0, "upper": 214.0, "width": 5.0},
        ]
    return out


def main():
    for region in ("skyspine", "hollowmaw"):
        d = os.path.join(ROOT, "data", "regions", region)
        os.makedirs(d, exist_ok=True)
        meta, bio, sc, cr, wm = load(region)
        fl, counts, rules = plants(region)
        json.dump({"region": region, "note": "candidate plants; y and slope checks by tools/build_regions.gd", "rules": rules, "plants": fl},
                  open(os.path.join(d, "flora.json"), "w"))
        json.dump(life(region, meta, bio), open(os.path.join(d, "life.json"), "w"), indent=1)
        json.dump(props(region, meta), open(os.path.join(d, "props.json"), "w"), indent=1)
        print("PLACEMENTS", region, len(fl), json.dumps(counts))


if __name__ == "__main__":
    main()
