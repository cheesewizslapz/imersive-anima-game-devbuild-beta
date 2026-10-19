#!/usr/bin/env python3
"""Immersive Anima: placement generator (Claude, assembly agent, Oct 11 2026).

Writes the placement data the Godot builder (tools/build_hub.gd) turns into the hub scene:
  data/hub_layout.json     building pieces, stations, props, lights, markers (Godot coordinates)
  data/life_layout.json    pets, bots, flyers, herds, beasts, the giant, visitors, night spawns
  data/flora_near.json     the clearing, its jungle ring and the mound (flora rules + the 148-tree layout)
  data/flora_jungle.json   the jungle across the region from world_data's scatter density map
  data/water.json          water meshes (river, oxbow lakes, stream, plunge pool) from the water maps

Coordinates: everything written here is Godot world space (Y up). Blender hub (x, y, z) -> Godot (x, z, -y).
Heights of plants are NOT final: the builder snaps every plant to the terrain (Terrain3D height query) or to
the mound/building collision (raycast).

Run from the project folder:  python3 -I tools/make_placements.py [--seed N]
Needs: numpy, Pillow. Reads the source manifests copied to data/manifests/ and the world_data region maps
(path in REGION_DIR below, or env ANIMA_REGION_DIR).
"""
import json, math, os, sys, random
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
DATA = os.path.join(PROJ, "data")
MAN = os.path.join(DATA, "manifests")
REGION_DIR = os.environ.get("ANIMA_REGION_DIR", os.path.join(PROJ, "world_data", "source"))
SEED = 20261011
for i, a in enumerate(sys.argv):
    if a == "--seed":
        SEED = int(sys.argv[i + 1])
rng = random.Random(SEED)
nrng = np.random.default_rng(SEED)

C = (0.0, 26.0)            # clearing centre (Godot x, z)
NEAR_R = 62.0              # the hand-made near zone (flora rules) reaches this far from the clearing centre
JUNGLE_R = 1200.0          # jungle scatter reaches this far
DENSE_R = 400.0            # dense jungle (trees + undergrowth everywhere) inside this radius
MOUND_BOX = (-36.0, 36.0, -40.0, 18.0)   # x0, x1, z0, z1: the near zone also covers the mound and behind it


def b2g(p):
    """Blender hub coords (x, y, z) -> Godot (x, y_up, z)."""
    return [round(p[0], 4), round(p[2] if len(p) > 2 else 0.0, 4), round(-p[1], 4)]


def load(name):
    with open(os.path.join(MAN, name)) as f:
        return json.load(f)


# ------------------------------------------------------------------------------------------------ hub layout
def hub_layout():
    st = load("hub_stations_manifest.json")
    out = {"about": "Hub placements in Godot coordinates (x, y, z), rot_y in degrees. Made by tools/make_placements.py.",
           "building": [], "stations": [], "props": [], "lights": [], "markers": {}}
    for f in ["hub_shell.glb", "hub_floor.glb", "hub_loft.glb", "hub_stairs.glb", "hub_door.glb", "hub_mound.glb", "hub_details.glb"]:
        out["building"].append({"file": "res://assets/hub/" + f, "pos": [0, 0, 0], "rot_y": 0})
    # props that the player should bump into (convex hull); small or flat things get none
    no_collision = {"prop_rug.glb", "prop_blanket.glb", "prop_cushion_round.glb", "prop_cushion_square.glb",
                    "prop_cans_bottles.glb", "prop_food_bowls.glb", "prop_poster_creature.glb", "prop_poster_planet.glb",
                    "prop_poster_shapes.glb", "prop_pet_bed.glb", "prop_toolbox.glb", "prop_box_closed.glb",
                    "prop_retro_tv.glb", "prop_alien_instrument.glb"}
    for it in st["items"]:
        for p in it.get("place", []):
            pos = b2g(p["at"])
            e = {"file": ("res://assets/stations/" if it["kind"] == "station" else "res://assets/props/") + it["file"],
                 "pos": pos, "rot_y": p["rot_z"], "area": p.get("area", ""), "note": p.get("note", "")}
            if it["kind"] == "station":
                e["collision"] = "trimesh"
                if it["file"] == "station_progress_rail.glb":
                    # The rail (x -12.125..12.125) crosses the stair exit (x -11.9..-10.1). Squeeze it 8.5 % along X,
                    # anchored at its right end, so it starts at x -10.06 and the stair landing stays open.
                    e["scale"] = [0.915, 1.0, 1.0]
                    e["pos"] = [round(12.125 * (1 - 0.915), 4), 0.0, 0.0]
                    e["collision"] = "none"
                    e["note"] = "squeezed 0.915 in X so the stair exit at x -11.9..-10.1 stays open"
                out["stations"].append(e)
            else:
                e["collision"] = "none" if it["file"] in no_collision else "convex"
                out["props"].append(e)
    # interior lamps: warm omni lights at the lamp spots (hub_details.meta.json)
    meta = json.load(open(os.path.join(PROJ, "assets", "hub", "hub_details.meta.json")))
    sug = meta["suggested_omni_lights"]
    shadowed = {(0.0, -1.3), (-6.85, 10.4), (6.85, 10.4)}   # 3 shadowed lamps: over the pit, the lounge, the workbench
    for p in sug:
        g = b2g(p)
        hanging = p[2] > 5.0
        wall = not hanging or abs(p[1]) > 12.5
        key = (round(p[0], 2), round(p[1], 2))
        out["lights"].append({
            "type": "omni", "pos": g, "color": [1.0, 0.74, 0.46] if hanging else [1.0, 0.7, 0.42],
            "energy": 2.0 if hanging else 1.2, "range": 9.5 if hanging else 6.0, "attenuation": 0.75,
            "shadow": key in shadowed, "group": "lamps", "what": "hanging lamp" if hanging else "wall lamp"})
    # accent lights at glows (teal terminal is done by the TerminalHeartbeat itself)
    acc = [
        ("skill tree glow", (0.0, 11.6, 6.8), (0.25, 0.94, 0.85), 1.2, 7.0),
        ("violet floor crack, left wall", (-11.6, -5.0, 0.4), (0.7, 0.36, 1.0), 0.8, 3.6),
        ("violet wall crack", (-13.4, -4.1, 1.8), (0.7, 0.36, 1.0), 0.6, 3.0),
        ("violet crack by the door", (-5.6, -12.2, 0.4), (0.7, 0.36, 1.0), 0.6, 3.0),
        ("gear rack teal wash", (-12.6, 1.0, 2.2), (0.3, 0.9, 0.85), 0.5, 3.4),
        ("card emitter", (7.0, 3.5, 1.4), (0.55, 0.45, 1.0), 0.8, 4.5),
        ("lounge floor lamp", (-10.3, 12.1, 5.6), (1.0, 0.7, 0.42), 1.3, 6.5),
        ("retro TV glow", (-8.6, 8.9, 5.0), (0.4, 0.85, 1.0), 0.5, 3.0),
        ("workbench task lamp", (8.0, 10.6, 1.6), (1.0, 0.82, 0.6), 1.2, 5.0),
        ("trophy shelf spots", (8.5, 11.9, 6.6), (1.0, 0.8, 0.55), 1.0, 5.0),
        ("quest board lamps", (-12.8, -8.0, 3.0), (1.0, 0.8, 0.55), 0.9, 4.5),
        ("progress rail glow", (0.0, 6.0, 4.6), (0.3, 0.95, 0.85), 0.6, 6.0),
        ("bot dock pads", (-8.4, 11.0, 0.6), (0.3, 0.95, 0.85), 0.6, 3.5),
    ]
    for what, p, col, en, rng_m in acc:
        out["lights"].append({"type": "omni", "pos": b2g(p), "color": list(col), "energy": en, "range": rng_m,
                              "attenuation": 1.6 if ("crack" in what or "wash" in what) else 0.8,
                              "shadow": False, "group": "lamps", "what": what})
    # outside: door ring glow, facade lamps, gazebo lanterns (night lights switch on after dark)
    # (Oct 11 fix: low and soft so it lays a teal pool on the path in front of the door)
    out["lights"].append({"type": "omni", "pos": b2g((0.0, -15.6, 3.2)), "color": [0.35, 0.9, 0.95], "energy": 0.75,
                          "range": 9.0, "attenuation": 0.2, "shadow": False, "group": "night_lights", "what": "door ring glow"})
    mm = json.load(open(os.path.join(PROJ, "assets", "hub", "hub_mound.meta.json")))
    for fx, fz in mm["facade_lamps"]:
        out["lights"].append({"type": "omni", "pos": b2g((fx, -14.4, fz)), "color": [1.0, 0.75, 0.45], "energy": 0.6,
                              "range": 7.0, "attenuation": 0.8, "shadow": False, "group": "night_lights", "what": "facade lamp"})
    # gazebo v2 (Oct 12): centre (-16, -38) Blender, front stair toward the clearing centre; 3 lights in all
    out["lights"].append({"type": "omni", "pos": b2g((-16.0, -38.0, 3.9)), "color": [1.0, 0.72, 0.42], "energy": 1.5,
                          "range": 12.0, "attenuation": 0.15, "shadow": False, "group": "night_lights", "what": "gazebo lanterns"})
    out["lights"].append({"type": "omni", "pos": b2g((-9.756, -33.317, 1.6)), "color": [0.45, 0.95, 0.9], "energy": 1.1,
                          "range": 6.5, "attenuation": 0.2, "shadow": False, "group": "night_lights", "what": "gazebo braziers"})
    out["lights"].append({"type": "omni", "pos": b2g((-16.0, -38.0, 2.1)), "color": [0.3, 0.95, 0.9], "energy": 0.7,
                          "range": 5.0, "attenuation": 0.8, "shadow": False, "group": "lamps", "what": "holotable glow"})
    # pit bench: curved cushioned bench on step 2 (r 3.6..4.4, z -0.6) around 300 degrees, gap toward the door
    out["bench"] = {"centre": b2g((0.0, -1.0, -0.6)), "r_in": 3.62, "r_out": 4.38, "seat_top": -0.17,
                    "back_top": 0.22, "gap_centre_deg": -90.0, "gap_deg": 64.0,
                    "note": "Blender angles: 0 = +X, -90 = toward the door (-Y). Built by the builder as a toon mesh."}
    out["markers"] = {
        "player_spawn": {"pos": b2g((0.0, -10.6, 0.0)), "rot_y": 180.0, "note": "inside the door, facing the room (Godot -Z)"},
        "door_trigger": {"pos": [0.0, 0.0, 12.0]},
        "voxelgi": {"pos": [0.0, 5.6, 0.0], "size": [29.6, 12.6, 27.4]},
        "pet_perch": [b2g((4.0 * math.cos(math.radians(a)), -1.0 + 4.0 * math.sin(math.radians(a)), -0.15))
                      for a in (0, 50, 100, 140, 180, 220)],
    }
    return out


# ------------------------------------------------------------------------------------------------ region maps
class Region:
    def __init__(self):
        d = REGION_DIR
        self.biome = np.array(Image.open(os.path.join(d, "region_biome_4096.png")))
        self.wmask = np.array(Image.open(os.path.join(d, "region_water_mask_4096.png")))
        self.wlevel = np.array(Image.open(os.path.join(d, "region_water_level_4096.png")), dtype=np.float32) * 0.01 - 60.0
        self.scatter = np.array(Image.open(os.path.join(d, "region_scatter_2048.png"))).astype(np.float32) / 255.0
        # water dilated (for keep-clear) at 1 m: 4 m for plants, 8 m for trees
        w = self.wmask > 0
        self.water4 = self._dilate(w, 4)
        self.water8 = self._dilate(w, 8)
        tr = self.biome == 11
        self.trail2 = self._dilate(tr, 2)
        self.trail4 = self._dilate(tr, 4)
        self.trail30 = self._dilate(self.trail4, 26)

    @staticmethod
    def _dilate(m, r):
        out = m.copy()
        for _ in range(r):
            o = out.copy()
            o[1:, :] |= out[:-1, :]
            o[:-1, :] |= out[1:, :]
            o[:, 1:] |= out[:, :-1]
            o[:, :-1] |= out[:, 1:]
            out = o
        return out

    @staticmethod
    def px(gx, gz):
        """Godot world (x, z) -> region pixel (i, j)."""
        return int(round(gx + 2048)), int(round(gz + 2022))

    def inside(self, gx, gz):
        i, j = self.px(gx, gz)
        return 2 <= i < 4094 and 2 <= j < 4094

    def at(self, arr, gx, gz):
        i, j = self.px(gx, gz)
        return arr[j, i]

    def sc(self, gx, gz):
        i, j = self.px(gx, gz)
        return self.scatter[min(j // 2, 2047), min(i // 2, 2047)]


# ------------------------------------------------------------------------------------------------ geometry helpers
def seg_dist(p, a, b):
    ax, az = a; bx, bz = b; px_, pz = p
    vx, vz = bx - ax, bz - az
    L2 = vx * vx + vz * vz
    t = 0.0 if L2 == 0 else max(0.0, min(1.0, ((px_ - ax) * vx + (pz - az) * vz) / L2))
    return math.hypot(px_ - (ax + t * vx), pz - (az + t * vz))


def poly_dist(p, pts):
    return min(seg_dist(p, pts[i], pts[i + 1]) for i in range(len(pts) - 1))


class Hash:
    """Spatial hash of circles for spacing checks."""
    def __init__(self, cell=4.0):
        self.cell = cell
        self.g = {}

    def add(self, x, z, r):
        k = (int(math.floor(x / self.cell)), int(math.floor(z / self.cell)))
        self.g.setdefault(k, []).append((x, z, r))

    def hit(self, x, z, r, extra=0.0):
        n = int(math.ceil((r + 16.0) / self.cell))
        cx, cz = int(math.floor(x / self.cell)), int(math.floor(z / self.cell))
        for i in range(cx - n, cx + n + 1):
            for j in range(cz - n, cz + n + 1):
                for (ox, oz, orr) in self.g.get((i, j), ()):
                    if (ox - x) ** 2 + (oz - z) ** 2 < (orr + r + extra) ** 2:
                        return True
        return False


# Footprint radius (m, at scale 1) of each species for cross-species spacing; 0 = ignore
FOOT = {
    "tree_titan_buttress_a": 4.5, "tree_titan_buttress_b": 4.0, "tree_lantern_twist_a": 1.6, "tree_lantern_twist_b": 1.4,
    "tree_fan_palm_a": 1.1, "tree_fan_palm_b": 1.0, "tree_giant_mushroom_a": 2.0, "tree_giant_mushroom_b": 1.6,
    "tree_tube_coral": 1.6, "tree_crystal_leaf": 1.5,
    "shrub_jungle_green": 1.4, "shrub_jungle_teal": 1.0, "fern_giant_green": 1.0, "fern_giant_blue": 0.9,
    "plant_broadleaf": 0.6, "plant_broadleaf_tall": 0.8, "rock_medium_ledges": 1.5, "rock_medium_crystal": 1.3,
    "rock_medium_outcrop": 1.7, "boulder_round": 0.5, "boulder_flat": 0.8, "boulder_tall": 0.6,
    "boulder_split_glow": 0.8, "boulder_pebbles": 0.3, "boulder_small_sprout": 0.3,
    "flower_trumpet": 0.3, "flower_trumpet_blue": 0.3, "flower_orb": 0.3, "flower_spiral": 0.3,
    "shroom_cluster_small": 0.3, "shroom_cluster_tall": 0.5, "crystal_cluster_teal": 0.5, "crystal_cluster_magenta": 0.4,
    "root_surface_long": 0.0, "root_surface_knot": 0.0, "root_surface_arch": 0.0, "grass_tuft": 0.0, "moss_tuft": 0.0,
}
TREES = [k for k in FOOT if k.startswith("tree_")]
ORDER = ["rock_medium_ledges", "rock_medium_crystal", "rock_medium_outcrop", "boulder_split_glow", "boulder_flat",
         "boulder_tall", "boulder_round", "shrub_jungle_green", "shrub_jungle_teal", "fern_giant_green", "fern_giant_blue",
         "plant_broadleaf_tall", "plant_broadleaf", "crystal_cluster_teal", "crystal_cluster_magenta", "shroom_cluster_tall",
         "shroom_cluster_small", "flower_trumpet", "flower_trumpet_blue", "flower_orb", "flower_spiral", "boulder_pebbles",
         "boulder_small_sprout", "root_surface_knot", "root_surface_long", "moss_tuft", "grass_tuft"]


# ------------------------------------------------------------------------------------------------ near zone (rules)
def near_zone(reg):
    rules = load("flora_scatter_rules.json")
    assets = rules["assets"]
    path = [(0.0, 13.6), (0.0, 26.0), (-9.96, 33.47)]   # gazebo v2 (Oct 12): to the new front stair
    trails = []
    meta = load("region_meta.json")
    for k in ("trail_west", "trail_east"):
        pts = [(p[0], p[1] + 26.0) for p in meta["trails"][k]["points"]]
        start = (math.copysign(18.0, pts[0][0]), 26.0)          # the trail mouth inside the clearing edge
        trails.append([start] + pts)
    gazebo = (-16.0, 38.0)   # gazebo v2 (Oct 12)

    def in_building(x, z):
        return -16.0 <= x <= 16.0 and -15.0 <= z <= 15.0

    def on_mound_area(x, z):
        return -24.5 <= x <= 24.5 and -26.0 <= z <= 14.2 and not (-9.5 <= x <= 9.5 and z > 12.6)

    def over_hangar(x, z):
        return -14.6 <= x <= 14.6 and -13.6 <= z <= 13.6

    def in_domain(x, z):
        return math.hypot(x - C[0], z - C[1]) < NEAR_R or (MOUND_BOX[0] <= x <= MOUND_BOX[1] and MOUND_BOX[2] <= z <= MOUND_BOX[3])

    def zone(x, z):
        dp = poly_dist((x, z), path)
        if dp < 1.2:
            return "path"
        dt = min(poly_dist((x, z), t[:6]) for t in trails)
        if dt < 3.5:
            return "trail"
        if math.hypot(x - gazebo[0], z - gazebo[1]) < 9.6:   # gazebo v2: footprint + 3 m
            return "gazebo"
        if -9.5 <= x <= 9.5 and 10.0 <= z <= 16.5:
            return "apron"
        if on_mound_area(x, z):
            return "mound"
        if in_building(x, z):
            return "building"
        if dp < 3.2:
            return "path_side"
        if dt < 6.5:
            return "trail_edge"
        if z < -30.0:
            return "mound_back"
        d = math.hypot(x - C[0], z - C[1])
        if d < 18.0:
            return "clearing"
        if d < 26.0:
            return "clearing_edge"
        if d < 45.0:
            return "jungle_floor"
        return "deep_jungle"

    # zone cells (0.5 m) inside the near domain
    step = 0.5
    xs = np.arange(-64.0, 64.0, step)
    zs = np.arange(-42.0, 90.0, step)
    cells = {}
    for x in xs:
        for z in zs:
            if not in_domain(x, z):
                continue
            if not reg.inside(x, z) or reg.at(reg.water4, x, z):
                continue
            zn = zone(x, z)
            cells.setdefault(zn, []).append((float(x), float(z)))
    areas = {k: len(v) * step * step for k, v in cells.items()}

    plants = []
    big = Hash(6.0)        # trees and big rocks
    med = Hash(3.0)        # shrubs, ferns, boulders
    same = {}

    def add(species, x, z, rot, scale, snap, extra=None):
        e = {"s": species, "p": [round(x, 3), 0.0, round(z, 3)], "r": round(rot, 1), "k": round(scale, 3), "snap": snap}
        if extra:
            e.update(extra)
        plants.append(e)

    # 1) the tree layout (148) + trees on the 4 root-stump spots of the mound
    giant_home = (40.0, 28.0)     # the giant's glade at the east trail mouth: keep it clear of trees
    layout = rules["tree_layout"]["trees"]
    mound_meta = json.load(open(os.path.join(PROJ, "assets", "hub", "hub_mound.meta.json")))
    root_trees = [("tree_fan_palm_b", 0.95), ("tree_fan_palm_b", 0.85), ("tree_lantern_twist_a", 0.9), ("tree_lantern_twist_b", 1.0)]
    extra_trees = []
    for (spot, (sp, sc)) in zip(mound_meta["tree_spots"], root_trees):
        extra_trees.append({"file": sp + ".glb", "at": [spot[0], spot[1], spot[2]], "rot_z": rng.uniform(0, 360), "scale": sc, "band": "mound_root"})
    for t in layout + extra_trees:
        sp = t["file"].replace(".glb", "")
        g = b2g(t["at"])
        x, z = g[0], g[2]
        if math.hypot(x - giant_home[0], z - giant_home[1]) < 10.0:
            continue
        if min(poly_dist((x, z), tr[:8]) for tr in trails) < 4.5:
            continue
        snap = "mound" if t["band"] in ("mound", "mound_root") else "terrain"
        add(sp, x, z, t["rot_z"], t["scale"], snap, {"band": t["band"]})
        big.add(x, z, FOOT[sp] * t["scale"])
        same.setdefault(sp, Hash(6.0)).add(x, z, 0.0)

    # 2) everything else by the rules, in a fixed order (rocks, shrubs, ferns, flowers, grass)
    for sp in ORDER:
        a = assets.get(sp + ".glb")
        if a is None:
            continue
        dens = a["density_per_100m2"]
        spacing = float(a["min_spacing_m"])
        smin, smax = a["scale"]
        foot = FOOT.get(sp, 0.3)
        hs = same.setdefault(sp, Hash(max(2.0, spacing)))
        for zn, dv in dens.items():
            if not isinstance(dv, (int, float)):
                continue
            if zn == "path_side" and sp.startswith(("fern_", "plant_broadleaf", "shrub_")):
                continue   # keep the stone path open like the reference: only flowers and small things beside it
            zone_cells = cells.get(zn)
            if not zone_cells:
                continue
            if sp.startswith("tree_"):
                continue
            want = int(round(areas[zn] * dv / 100.0))
            tries = want * 6
            got = 0
            while got < want and tries > 0:
                tries -= 1
                x, z = zone_cells[rng.randrange(len(zone_cells))]
                x += rng.uniform(-0.25, 0.25)
                z += rng.uniform(-0.25, 0.25)
                sc = rng.uniform(smin, smax)
                if zn == "mound" and over_hangar(x, z) and foot > 1.05:
                    continue   # the vault top carries only small plants
                if hs.hit(x, z, spacing * 0.5, spacing * 0.5 - 0.0):
                    continue
                if foot > 0 and big.hit(x, z, foot * sc * 0.6):
                    continue
                if foot >= 0.5 and med.hit(x, z, foot * sc * 0.7):
                    continue
                snap = "mound" if zn == "mound" else "terrain"
                add(sp, x, z, rng.uniform(0, 360), sc, snap, {"zone": zn})
                hs.add(x, z, spacing * 0.5)
                if foot >= 1.2:
                    big.add(x, z, foot * sc)
                elif foot >= 0.5:
                    med.add(x, z, foot * sc)
                got += 1

    # 3) surface roots at titan feet and an arch over each trail mouth
    for e in list(plants):
        if e["s"].startswith("tree_titan") and e["snap"] == "terrain":
            for _ in range(rng.choice([1, 2])):
                ang = rng.uniform(0, 360)
                x = e["p"][0] + math.cos(math.radians(ang)) * 1.5
                z = e["p"][2] + math.sin(math.radians(ang)) * 1.5
                if zone(x, z) in ("path", "trail", "gazebo", "clearing"):
                    continue
                add("root_surface_long", x, z, -ang + 90.0, rng.uniform(0.9, 1.3), "terrain", {"zone": "titan_root"})
    for tr in trails:
        p0, p1 = tr[1], tr[2]
        ang = math.degrees(math.atan2(p1[1] - p0[1], p1[0] - p0[0]))
        mx, mz = (p0[0] * 0.6 + p1[0] * 0.4), (p0[1] * 0.6 + p1[1] * 0.4)
        add("root_surface_arch", mx, mz, -ang, 1.15, "terrain", {"zone": "trail_arch",
                                                                  "note": "a root arch over the trail mouth"})

    # 4) the cracked stone path: door -> clearing centre -> gazebo step, stones cycling a..e
    stones = ["path_stone_a", "path_stone_b", "path_stone_c", "path_stone_d", "path_stone_e"]
    si = 0
    for (a, b) in [(path[0], path[1]), (path[1], path[2])]:
        L = math.hypot(b[0] - a[0], b[1] - a[1])
        dx, dz = (b[0] - a[0]) / L, (b[1] - a[1]) / L
        t = 0.6
        while t < L - 0.3:
            j = rng.uniform(-0.25, 0.25)
            x = a[0] + dx * t - dz * j
            z = a[1] + dz * t + dx * j
            add(stones[si % 5], x, z, rng.uniform(0, 360), rng.uniform(0.95, 1.15), "terrain", {"zone": "path"})
            si += 1
            # a second, offset stone now and then so the path reads ~1.6 m wide
            if rng.random() < 0.55:
                j2 = rng.choice([-1, 1]) * rng.uniform(0.6, 0.85)
                add(stones[(si + 2) % 5], a[0] + dx * (t + 0.4) - dz * j2, a[1] + dz * (t + 0.4) + dx * j2,
                    rng.uniform(0, 360), rng.uniform(0.7, 0.9), "terrain", {"zone": "path"})
            t += rng.uniform(1.0, 1.3)
    return plants, {"areas_m2": {k: round(v) for k, v in areas.items()}, "trails": trails, "giant_home": giant_home}


# ------------------------------------------------------------------------------------------------ jungle (scatter map)
# per-biome tree mix (weights) and undergrowth mix; biome ids from region_biome_legend.json
TREE_MIX = {
    5: {"tree_titan_buttress_b": 2, "tree_fan_palm_a": 3, "tree_fan_palm_b": 2, "tree_giant_mushroom_b": 1, "tree_lantern_twist_b": 1},
    6: {"tree_titan_buttress_a": 4, "tree_titan_buttress_b": 3, "tree_fan_palm_a": 3, "tree_lantern_twist_a": 1.5,
        "tree_lantern_twist_b": 1, "tree_giant_mushroom_b": 0.6, "tree_tube_coral": 0.4, "tree_crystal_leaf": 0.3, "tree_giant_mushroom_a": 0.2},
    7: {"tree_titan_buttress_a": 4, "tree_lantern_twist_a": 2, "tree_fan_palm_b": 2, "tree_crystal_leaf": 0.6},
    9: {"tree_fan_palm_b": 1, "tree_lantern_twist_b": 1},
    12: {"tree_giant_mushroom_b": 1, "tree_tube_coral": 1, "tree_fan_palm_b": 1},
    13: {"tree_fan_palm_a": 1, "tree_lantern_twist_b": 1, "tree_giant_mushroom_b": 1},
    14: {"tree_crystal_leaf": 2, "tree_titan_buttress_b": 2, "tree_lantern_twist_a": 2, "tree_fan_palm_a": 1},
    4: {"tree_fan_palm_b": 2, "tree_giant_mushroom_b": 1},
}
FAR_OK = {"tree_titan_buttress_a", "tree_titan_buttress_b", "tree_fan_palm_a", "tree_fan_palm_b", "tree_lantern_twist_a",
          "tree_giant_mushroom_b", "tree_crystal_leaf"}
UNDER_MIX = {"shrub_jungle_green": 3.0, "shrub_jungle_teal": 1.5, "fern_giant_green": 3.0, "fern_giant_blue": 1.5,
             "plant_broadleaf": 2.0, "plant_broadleaf_tall": 1.0, "shroom_cluster_small": 1.6, "shroom_cluster_tall": 0.5}
GLADE_MIX = {"flower_trumpet": 3.0, "flower_trumpet_blue": 2.0, "flower_orb": 2.0, "flower_spiral": 2.0, "grass_tuft": 6.0,
             "crystal_cluster_teal": 0.3}
TRAIL_UNDER = {"shrub_jungle_green": 3.0, "fern_giant_green": 3.0, "plant_broadleaf": 2.0}
TRAIL_SMALL = {"flower_trumpet": 1.0, "flower_orb": 0.8, "shroom_cluster_small": 1.0, "moss_tuft": 2.0, "grass_tuft": 3.0}
ROCK_MIX = {"boulder_round": 3, "boulder_flat": 2, "boulder_tall": 1.5, "rock_medium_ledges": 1, "rock_medium_outcrop": 1,
            "rock_medium_crystal": 0.4, "boulder_pebbles": 2}
SCALE = {"tree_titan_buttress_a": (0.85, 1.15), "tree_titan_buttress_b": (0.85, 1.15), "tree_lantern_twist_a": (0.85, 1.2),
         "tree_lantern_twist_b": (0.85, 1.2), "tree_fan_palm_a": (0.85, 1.2), "tree_fan_palm_b": (0.8, 1.2),
         "tree_giant_mushroom_a": (0.85, 1.1), "tree_giant_mushroom_b": (0.8, 1.2), "tree_tube_coral": (0.8, 1.2),
         "tree_crystal_leaf": (0.85, 1.15)}


def pick(mix):
    tot = sum(mix.values())
    r = rng.uniform(0, tot)
    for k, v in mix.items():
        r -= v
        if r <= 0:
            return k
    return k


def jungle(reg, near_info):
    trails = near_info["trails"]
    out = []
    trees = Hash(8.0)

    def excluded_near(x, z):
        if math.hypot(x - C[0], z - C[1]) < NEAR_R:
            return True
        return MOUND_BOX[0] <= x <= MOUND_BOX[1] and MOUND_BOX[2] <= z <= MOUND_BOX[3]

    def trail_dist(x, z):
        return min(poly_dist((x, z), t) for t in trails)

    # --- trees: jittered 6 m grid, accept by density, per-species spacing
    cell = 6.0
    R = JUNGLE_R
    n = int(R / cell)
    for gi in range(-n, n + 1):
        for gj in range(-n, n + 1):
            x = C[0] + gi * cell + rng.uniform(-2.6, 2.6)
            z = C[1] + gj * cell + rng.uniform(-2.6, 2.6)
            d = math.hypot(x - C[0], z - C[1])
            if d > R or excluded_near(x, z) or not reg.inside(x, z):
                continue
            if reg.at(reg.water8, x, z) or reg.at(reg.trail4, x, z):
                continue
            b = int(reg.at(reg.biome, x, z))
            if b in (0, 1, 2, 3, 8, 10, 11):
                continue
            s = reg.sc(x, z)
            k = 0.65 if d < DENSE_R else 0.32
            if b == 12:
                k *= 0.25            # glades are open meadows
            p = k / 100.0 * cell * cell * float(s[0])
            if rng.random() > p:
                continue
            mix = TREE_MIX.get(b, TREE_MIX[6])
            if d >= DENSE_R:
                mix = {kk: vv for kk, vv in mix.items() if kk in FAR_OK} or {"tree_fan_palm_a": 1}
            sp = pick(mix)
            sc = rng.uniform(*SCALE[sp])
            sp_r = {"tree_titan_buttress_a": 9.0, "tree_titan_buttress_b": 8.0}.get(sp, 4.5)
            if trees.hit(x, z, sp_r * 0.5 * sc, 0.0):
                continue
            trees.add(x, z, sp_r * 0.5 * sc)
            out.append({"s": sp, "p": [round(x, 2), 0.0, round(z, 2)], "r": round(rng.uniform(0, 360), 1), "k": round(sc, 3)})

    # --- undergrowth: dense ring to DENSE_R, then only along the trails (corridor 30 m)
    cell = 2.2
    n = int(R / cell)
    under = []
    for gi in range(-n, n + 1):
        x0 = C[0] + gi * cell
        if abs(x0 - C[0]) > R:
            continue
        for gj in range(-n, n + 1):
            x = x0 + rng.uniform(-0.9, 0.9)
            z = C[1] + gj * cell + rng.uniform(-0.9, 0.9)
            d = math.hypot(x - C[0], z - C[1])
            if d > R or excluded_near(x, z) or not reg.inside(x, z):
                continue
            far = d >= DENSE_R
            if far and not reg.at(reg.trail30, x, z):
                continue
            if reg.at(reg.water4, x, z) or reg.at(reg.trail2, x, z):
                continue
            b = int(reg.at(reg.biome, x, z))
            if b in (0, 1, 2, 3, 8, 10, 11):
                continue
            s = reg.sc(x, z)
            if b == 12:
                if d > 600.0:
                    continue               # glade flowers only where you are likely to walk
                dens = 12.0 * 0.7          # glade: flowers and grass
                mix = GLADE_MIX
            elif far:
                dens = 9.0 * float(s[1])   # trail corridors far out: fewer kinds, a bit sparser
                mix = TRAIL_UNDER
            else:
                dens = 13.0 * float(s[1])
                mix = UNDER_MIX
            p = dens / 100.0 * cell * cell
            if rng.random() > p:
                continue
            sp = pick(mix)
            if trees.hit(x, z, 0.8, 0.0) and sp.startswith("shrub"):
                continue
            under.append({"s": sp, "p": [round(x, 2), 0.0, round(z, 2)], "r": round(rng.uniform(0, 360), 1),
                          "k": round(rng.uniform(0.8, 1.3), 3)})
    out += under

    # --- small plants along trails (inside DENSE_R the corridor edge gets flowers, moss and grass)
    for t in trails:
        for i in range(len(t) - 1):
            a, b = t[i], t[i + 1]
            L = math.hypot(b[0] - a[0], b[1] - a[1])
            if L <= 0:
                continue
            steps = int(L / 1.6)
            for s_ in range(steps):
                u = (s_ + rng.random()) / max(steps, 1)
                side = rng.choice([-1, 1])
                off = rng.uniform(2.6, 5.0)
                nx, nz = -(b[1] - a[1]) / L, (b[0] - a[0]) / L
                x = a[0] + (b[0] - a[0]) * u + nx * off * side
                z = a[1] + (b[1] - a[1]) * u + nz * off * side
                if excluded_near(x, z) or not reg.inside(x, z) or reg.at(reg.water4, x, z) or reg.at(reg.trail2, x, z):
                    continue
                sp = pick(TRAIL_SMALL)
                out.append({"s": sp, "p": [round(x, 2), 0.0, round(z, 2)], "r": round(rng.uniform(0, 360), 1),
                            "k": round(rng.uniform(0.8, 1.25), 3)})

    # --- rocks from the rock channel (cliffs and scree get the most)
    cell = 5.0
    n = int(R / cell)
    for gi in range(-n, n + 1):
        for gj in range(-n, n + 1):
            x = C[0] + gi * cell + rng.uniform(-2.2, 2.2)
            z = C[1] + gj * cell + rng.uniform(-2.2, 2.2)
            d = math.hypot(x - C[0], z - C[1])
            if d > R or excluded_near(x, z) or not reg.inside(x, z):
                continue
            if reg.at(reg.water4, x, z) or reg.at(reg.trail2, x, z):
                continue
            b = int(reg.at(reg.biome, x, z))
            if b in (0, 1, 2, 10, 11):
                continue
            if d >= DENSE_R and b not in (8, 9) and not reg.at(reg.trail30, x, z):
                continue                   # far out: rocks only on cliffs, scree and along the trails
            s = reg.sc(x, z)
            dens = 2.2 * float(s[2]) + (1.2 if b in (8, 9) else 0.0)
            p = dens / 100.0 * cell * cell
            if rng.random() > p:
                continue
            sp = pick(ROCK_MIX)
            sc = rng.uniform(0.5, 1.4) if sp.startswith("boulder") else rng.uniform(0.8, 1.3)
            if trees.hit(x, z, 1.0, 0.0):
                continue
            out.append({"s": sp, "p": [round(x, 2), 0.0, round(z, 2)], "r": round(rng.uniform(0, 360), 1), "k": round(sc, 3)})
    return out


# ------------------------------------------------------------------------------------------------ water meshes
def water(reg):
    """Grid meshes over each water body: cells where any water is, plus a 1-cell rim; vertex heights from the
    water-level map (flat river, lakes and pool; the stream follows its slope). Godot world coordinates."""
    bodies = {"river": (1, 8), "oxbow": (2, 8), "stream": (3, 3), "pool": (4, 3)}
    out = {}
    for name, (code, cell) in bodies.items():
        m = reg.wmask == code
        if not m.any():
            continue
        H, W = m.shape
        nh, nw = H // cell, W // cell
        mc = m[:nh * cell, :nw * cell].reshape(nh, cell, nw, cell).any(axis=(1, 3))
        lv = np.where(m, reg.wlevel, np.nan)[:nh * cell, :nw * cell].reshape(nh, cell, nw, cell)
        with np.errstate(all="ignore"):
            lvc = np.nanmax(lv, axis=(1, 3))
        # dilate one cell, fill the rim's level from the nearest wet neighbour
        md = mc.copy()
        md[1:, :] |= mc[:-1, :]; md[:-1, :] |= mc[1:, :]; md[:, 1:] |= mc[:, :-1]; md[:, :-1] |= mc[:, 1:]
        lvd = lvc.copy()
        for _ in range(2):
            nb = np.full_like(lvd, np.nan)
            with np.errstate(all="ignore"):
                stack = np.stack([np.roll(lvd, 1, 0), np.roll(lvd, -1, 0), np.roll(lvd, 1, 1), np.roll(lvd, -1, 1)])
                nb = np.nanmax(stack, axis=0)
            lvd = np.where(np.isnan(lvd), nb, lvd)
        verts = {}
        vlist, idx = [], []

        def vid(ci, cj):
            key = (ci, cj)
            if key not in verts:
                # vertex level = max level of the touching wet cells
                hs = []
                for (a, b) in ((cj - 1, ci - 1), (cj - 1, ci), (cj, ci - 1), (cj, ci)):
                    if 0 <= a < nh and 0 <= b < nw and md[a, b] and not np.isnan(lvd[a, b]):
                        hs.append(lvd[a, b])
                y = float(max(hs)) if hs else float(np.nanmax(lvd))
                gx = ci * cell - 2048.0
                gz = cj * cell - 2022.0
                verts[key] = len(vlist)
                vlist.append([round(gx, 2), round(y + (0.0 if code in (1, 2) else 0.02), 3), round(gz, 2)])
            return verts[key]
        for cj in range(nh):
            for ci in range(nw):
                if not md[cj, ci]:
                    continue
                a = vid(ci, cj); b = vid(ci + 1, cj); c = vid(ci + 1, cj + 1); d = vid(ci, cj + 1)
                idx += [a, b, c, a, c, d]
        out[name] = {"cell_m": cell, "vertices": vlist, "indices": idx, "level_note": "flat" if code in (1, 2, 4) else "sloped"}
    # waterfall sheet: from the lip down the chute to the pool (Godot coords)
    meta = load("region_meta.json")
    wf = meta["waterfall"]
    lip = [wf["lip"][0], wf["lip_water_level_m"] - 60.0, wf["lip"][1] + 26.0]
    base = [wf["cliff_base_end_of_chute"][0], wf["pool_water_level_m"] - 60.0, wf["cliff_base_end_of_chute"][1] + 26.0]
    out["waterfall"] = {"lip": lip, "base": base, "width": 9.0}
    return out


# ------------------------------------------------------------------------------------------------ life layout
def life_layout(near_info):
    g = near_info["giant_home"]
    L = {"about": "Creature placements (Godot coords). Made by tools/make_placements.py.", "pets": [], "bots": [],
         "flyers": [], "herds": [], "beasts": [], "giant": {}, "visitors": [], "night_spawns": []}
    L["pets"] = [
        {"file": "res://assets/creatures/pet_scalepup.glb", "pos": [-4.0, 0.0, 3.0], "rot_y": 200, "follow": True,
         "home": [0.0, 0.0, 0.0], "home_radius": 18.0, "note": "follows you around the ground floor"},
        {"file": "res://assets/creatures/pet_finnub.glb", "pos": [-2.6, 0.0, -2.8], "rot_y": 30, "follow": True,
         "home": [0.0, 0.0, 0.0], "home_radius": 18.0, "note": "floats near the pit and the terminal"},
        {"file": "res://assets/creatures/pet_mossmuff.glb", "pos": b2g((-9.2, 10.4, 4.02)), "rot_y": 160, "follow": False,
         "home": b2g((-8.0, 10.0, 4.0)), "home_radius": 3.6, "note": "the loft lounge pet: naps on the rug and its bed"},
    ]
    L["bots"] = [
        {"file": "res://assets/creatures/bot_sweeper.glb", "kind": "cleaner_bot", "pad": 0, "pos": b2g((-9.4, 11.65, 0.17)), "rot_y": 0},
        {"file": "res://assets/creatures/bot_mopper.glb", "kind": "mop_bot", "pad": 2, "pos": b2g((-7.4, 11.65, 0.17)), "rot_y": 0},
    ]
    # Godot coords; none inside the keep-empty zone (Blender x 3..13, y -12..-3 = Godot x 3..13, z 3..12)
    L["dirty_spots"] = [[0, 0, 10.5], [6, 0, -1.5], [8, 0, -9], [-12.3, 0, -1], [-12.3, 0, 8], [9, 0, 0.5], [-8.5, 0, -4], [-3, 0, 9.5]]
    L["flyers"] = [
        {"file": "res://assets/creatures/flyer_driftjelly.glb", "style": "jelly", "count": 3, "centre": [2.0, 6.4, 3.0],
         "size": [18.0, 2.6, 11.0], "speed": 0.35, "note": "indoor jellies over the pit"},
        {"file": "res://assets/creatures/flyer_driftjelly.glb", "style": "jelly", "count": 3, "centre": [8.0, 11.0, 30.0],
         "size": [30.0, 5.0, 26.0], "speed": 0.4, "note": "sky jellies over the clearing"},
        {"file": "res://assets/creatures/flyer_quillwing.glb", "style": "glider", "count": 5, "centre": [0.0, 17.0, 28.0],
         "size": [56.0, 8.0, 50.0], "speed": 4.2},
        {"file": "res://assets/creatures/flyer_skyray.glb", "style": "glider", "count": 2, "centre": [0.0, 24.0, 30.0],
         "size": [70.0, 8.0, 60.0], "speed": 2.6},
    ]
    L["herds"] = [
        {"file": "res://assets/creatures/critter_beetlecrab.glb", "count": 5, "centre": [9.0, 0.0, 33.0], "radius": 5.0, "speed": [0.15, 0.35], "anim": "walk"},
        {"file": "res://assets/creatures/critter_spikepuff.glb", "count": 4, "centre": [-6.0, 0.0, 38.0], "radius": 4.0, "speed": [0.3, 0.6], "anim": "walk"},
        {"file": "res://assets/creatures/critter_glowcap.glb", "count": 6, "centre": [-20.0, 0.0, 40.0], "radius": 4.5, "speed": [0.3, 0.6], "anim": "walk"},
        {"file": "res://assets/creatures/critter_glowcap.glb", "count": 5, "centre": [19.0, 0.0, 14.0], "radius": 3.5, "speed": [0.3, 0.6], "anim": "walk"},
    ]
    L["beasts"] = [
        {"file": "res://assets/creatures/beast_lumadeer.glb", "count": 4, "home": [14.0, 0.0, 40.0], "radius": 7.0, "walk": 0.9, "run": 4.5, "flee": 5.0},
        {"file": "res://assets/creatures/beast_stiltneck.glb", "count": 2, "home": [-17.0, 0.0, 44.0], "radius": 6.0, "walk": 0.94, "run": 5.0, "flee": 4.0},
        {"file": "res://assets/creatures/beast_crystalhorn.glb", "count": 2, "home": [22.0, 0.0, 20.0], "radius": 5.0, "walk": 0.79, "run": 3.5, "flee": 0.0},
        {"file": "res://assets/creatures/beast_twintail.glb", "count": 2, "home": [-25.0, 0.0, 22.0], "radius": 5.0, "walk": 0.59, "run": 2.0, "flee": 4.0},
        {"file": "res://assets/creatures/beast_frillrunner.glb", "count": 2, "home": [-38.0, 0.0, 31.0], "radius": 6.0, "walk": 1.5, "run": 4.0, "flee": 6.0},
    ]
    L["giant"] = {"file": "res://assets/creatures/giant_mossback.glb", "home": [g[0], 0.0, g[1]], "radius": 7.0, "walk": 1.19,
                  "rot_y": 250, "note": "wanders in its own glade at the east trail mouth, in view of the clearing"}
    L["visitors"] = [
        {"file": "res://assets/creatures/npc_ommo.glb", "home": [-9.6, 0.0, 24.0], "radius": 2.8, "walk": 0.97},
        {"file": "res://assets/creatures/npc_pipwa.glb", "home": [-10.0, 0.0, 29.5], "radius": 3.0, "walk": 1.07},
        {"file": "res://assets/creatures/npc_mossel_elder.glb", "home": [-17.5, 0.0, 22.5], "radius": 2.0, "walk": 0.9},
    ]
    sp = []
    for x, z in [(-13.0, 2.0), (-12.0, 5.0), (-10.5, 7.5), (-13.0, 9.0), (-4.5, 12.4), (-2.5, 12.6), (-7.5, 12.2), (-6.0, 11.0)]:
        sp.append({"pos": [x, 0.02, z], "up": [0, 1, 0]})
    sp.append({"pos": [-13.9, 1.6, 4.1], "up": [1, 0, 0]})     # on the left wall by the crack
    sp.append({"pos": [-13.9, 2.2, 3.4], "up": [1, 0, 0]})
    for i in range(10):
        a = math.radians(i * 36.0 + 10.0)
        x, z = round(C[0] + math.cos(a) * 21.0, 2), round(C[1] + math.sin(a) * 21.0, 2)
        if abs(x) < 16.5 and abs(z) < 15.5:
            continue    # this part of the ring falls inside the garage (and the keep-empty zone): no crawlers there
        sp.append({"pos": [x, 0.0, z], "up": [0, 1, 0], "snap": True})
    L["night_spawns"] = sp
    return L


def main():
    os.makedirs(DATA, exist_ok=True)
    hub = hub_layout()
    json.dump(hub, open(os.path.join(DATA, "hub_layout.json"), "w"), indent=1)
    print("hub_layout: %d building, %d stations, %d props, %d lights" % (len(hub["building"]), len(hub["stations"]), len(hub["props"]), len(hub["lights"])))
    reg = Region()
    near, info = near_zone(reg)
    json.dump({"about": "Near zone flora (clearing, ring, mound). s=species p=[x,0,z] r=rot_y k=scale snap=terrain|mound",
               "areas_m2": info["areas_m2"], "plants": near}, open(os.path.join(DATA, "flora_near.json"), "w"))
    from collections import Counter
    print("flora_near:", len(near), dict(Counter(e["s"] for e in near)))
    jung = jungle(reg, info)
    json.dump({"about": "Jungle flora from the region scatter map (Godot coords; y snapped by the builder).",
               "radius_m": JUNGLE_R, "dense_radius_m": DENSE_R, "plants": jung}, open(os.path.join(DATA, "flora_jungle.json"), "w"))
    print("flora_jungle:", len(jung), dict(Counter(e["s"] for e in jung)))
    w = water(reg)
    json.dump(w, open(os.path.join(DATA, "water.json"), "w"))
    print("water:", {k: (len(v["vertices"]), len(v["indices"]) // 3) for k, v in w.items() if "vertices" in v})
    life = life_layout(info)
    json.dump(life, open(os.path.join(DATA, "life_layout.json"), "w"), indent=1)
    print("life_layout written")


if __name__ == "__main__":
    main()
