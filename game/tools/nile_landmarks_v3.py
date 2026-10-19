"""nile_landmarks_v3.py (nile assembly, Oct 11, 2026): the plateau plan with the bigger tombs.

The lead's call: from the arrival pad the tombs read too small, so the great tomb is scaled 1.3x and the two
big tombs 1.25x. At those sizes the landmarks helper's v2 plan (great tomb in the middle, big tombs due north and
south of it) no longer fits the 430 m plateau: the great tomb alone becomes 206 m wide north-south, so a 143 m
big tomb cannot fit beside it. This plan (v3, Claude) keeps the helper's processional axis (cliff gate ->
avenue -> great temple -> great tomb) and moves the two big tombs east of the great tomb, one on each side of
the avenue, facing it, with their temples opening onto it. From the arrival pad the axis now reads: two big tombs
flanking the avenue, the great tomb at its end. Queens 1-3 move to the north-west (beside the great tomb, facing
it), queens 4-5 to the east of the gold tomb; the guardian, the gate, the paths, the causeway and the landing stay.
Mastabas are re-planted in the fields that are still open.

Reads data/nile/landmarks_placements_v2.json (the helper's placements, copied by tools/nile_copy_parts.sh) and
writes data/nile/landmarks.json (Godot world placements with scale) plus previews/plan_v2_v3.png.
Run from the project folder:  python3 -I tools/nile_landmarks_v3.py
Plateau frame (from the helper's layout.py): u along world (cos 8, sin 8) (about east), v along (-sin 8, cos 8)
(about south), origin (-1150, 38, -170); flat top |u|^4 + |v|^4 <= 215^4 at y = 38.
"""
import json, math, os, sys

HERE = os.path.dirname(os.path.abspath(__file__))
PROJ = os.path.dirname(HERE)
SRC = os.path.join(PROJ, "data/nile/landmarks_placements_v2.json")
OUT = os.path.join(PROJ, "data/nile/landmarks.json")
PREV = os.path.join(os.path.dirname(PROJ), "previews")

C8, S8 = math.cos(math.radians(8.0)), math.sin(math.radians(8.0))
ORIGIN = (-1150.0, 38.0, -170.0)
RIM = 215.0

# local extents (x half-width, y of the front (negative), y of the back), unscaled, from the helper's layout.py
EXT = {
    "tomb_great": (79.3, -85.0, 79.0),
    "tomb_big_a": (57.3, -61.9, 57.0),
    "tomb_big_b": (44.3, -48.3, 44.0),
    "tomb_small_a": (21.3, -37.7, 21.0),
    "tomb_small_b": (17.8, -32.9, 17.5),
    "tomb_small_c": (15.3, -29.9, 15.0),
    "mortuary_temple": (15.2, -21.2, 19.2),
    "guardian_statue": (19.0, -32.0, 30.5),
    "mastaba_a": (6.5, -4.1, 4.0),
    "mastaba_b": (5.0, -3.6, 3.5),
}
SCALE = {"great": 1.3, "big_a": 1.25, "big_b": 1.25}

# (id, file, ext key, u, v, turn); turn: the front faces +u at 0, +v (south) at 90, -v (north) at -90
G_HALF = EXT["tomb_great"][0] * 1.3          # 103.1
A_HALF = EXT["tomb_big_a"][0] * 1.25         # 71.6
B_HALF = EXT["tomb_big_b"][0] * 1.25         # 55.4
GREAT_U = -207.0 + EXT["tomb_great"][2] * 1.3                 # back 8 m inside the rim on the axis
GREAT_FRONT = GREAT_U - EXT["tomb_great"][1] * 1.3
TEMPLE_G_U = GREAT_FRONT + 4.0 + EXT["mortuary_temple"][2]   # its back door 4 m from the great tomb's stair
GREAT_BODY_FRONT = GREAT_U + EXT["tomb_great"][2] * 1.3      # the stepped body (the stair reaches 7.8 m further)
FLANK_U = max(TEMPLE_G_U - EXT["mortuary_temple"][1] + 4.0 + EXT["mortuary_temple"][0],   # flanking temples clear of it
              GREAT_BODY_FRONT + 4.0 + A_HALF)                                           # big tombs clear of its body
A_TEMPLE_V = -8.0 + EXT["mortuary_temple"][1]                # front 2 m from the avenue's north edge (v = -6)
A_V = A_TEMPLE_V - EXT["mortuary_temple"][2] - 1.0 - (-EXT["tomb_big_a"][1] * 1.25)   # stair foot 1 m from the temple's back door
B_TEMPLE_V = 12.0 - EXT["mortuary_temple"][1]                # front 2 m from the avenue's south edge (v = 10)
B_V = B_TEMPLE_V + EXT["mortuary_temple"][2] + 1.0 + (-EXT["tomb_big_b"][1] * 1.25)
Q_FRONT_V = -2.0 - G_HALF - 10.0                             # queens 1-3: front 10 m from the great tomb's north face
PLAN = [
    ("great", "tomb_great.glb", "tomb_great", GREAT_U, 2.0, 0),
    ("temple_great", "mortuary_temple_teal.glb", "mortuary_temple", TEMPLE_G_U, 2.0, 0),
    ("big_a", "tomb_big_a.glb", "tomb_big_a", FLANK_U, A_V, 90),
    ("temple_big_a", "mortuary_temple_violet.glb", "mortuary_temple", FLANK_U, A_TEMPLE_V, 90),
    ("big_b", "tomb_big_b.glb", "tomb_big_b", FLANK_U, B_V, -90),
    ("temple_big_b", "mortuary_temple_gold.glb", "mortuary_temple", FLANK_U, B_TEMPLE_V, -90),
    ("queen_1", "tomb_small_a.glb", "tomb_small_a", -34.0, Q_FRONT_V - 37.7, 90),
    ("queen_2", "tomb_small_b.glb", "tomb_small_b", -84.0, Q_FRONT_V - 32.9, 90),
    ("queen_3", "tomb_small_c.glb", "tomb_small_c", -128.0, Q_FRONT_V - 29.9, 90),
    ("queen_4", "tomb_small_c.glb", "tomb_small_c", 165.0, 100.0, 180),
    ("queen_5", "tomb_small_b.glb", "tomb_small_b", 168.0, 150.0, 180),
    ("queen_6", "tomb_small_a.glb", "tomb_small_a", -102.0, 152.0, 0),
    ("guardian", "guardian_statue.glb", "guardian_statue", 172.0, 50.0, 0),
]
# pylons: (id, file, u, v, scale)
PYLONS = [
    ("pylon_plateau_0", "pylon_a.glb", 200.0, -11.8, 1.0), ("pylon_plateau_1", "pylon_a.glb", 200.0, 15.2, 1.0),
    ("pylon_plateau_2", "pylon_c.glb", 104.0, -11.0, 1.0), ("pylon_plateau_3", "pylon_c.glb", 104.0, 15.0, 1.0),
    ("pylon_plateau_4", "pylon_b.glb", FLANK_U - 20.0, -16.0, 1.0), ("pylon_plateau_5", "pylon_b.glb", FLANK_U + 20.0, -16.0, 1.0),
    ("pylon_plateau_6", "pylon_b.glb", FLANK_U - 20.0, 20.0, 1.0), ("pylon_plateau_7", "pylon_b.glb", FLANK_U + 20.0, 20.0, 1.0),
    ("pylon_plateau_8", "pylon_c.glb", 178.0, -11.0, 0.75), ("pylon_plateau_9", "pylon_c.glb", 178.0, 15.0, 0.75),
    ("pylon_plateau_10", "pylon_c.glb", 152.0, -11.0, 0.75), ("pylon_plateau_11", "pylon_c.glb", 152.0, 15.0, 0.75),
    ("pylon_plateau_12", "pylon_c.glb", 126.0, -11.0, 0.75), ("pylon_plateau_13", "pylon_c.glb", 126.0, 15.0, 0.75),
]
PYLON_R = 2.6   # sockets are 4.4-4.9 m across
# processional paths of plateau_paths.glb (fixed mesh, from the helper's layout.py): (polyline, width)
PATHS = [
    ([(222.0, -2.2), (202.0, 1.7), (61.0, 2.0)], 16.0),
    ([(100.0, 2.0), (100.0, -147.0), (83.0, -147.0)], 10.0),
    ([(100.0, 2.0), (100.0, 147.0), (78.0, 147.0)], 10.0),
    ([(41.0, -16.0), (41.0, -60.0), (111.0, -60.0)], 6.0),
    ([(41.0, 20.0), (41.0, 70.0), (100.0, 70.0)], 6.0),
]
# the avenue ends at u = 61; the great temple now stands further west: a paved forecourt fills the gap
FORECOURT = {"u0": TEMPLE_G_U - EXT["mortuary_temple"][1] - 0.5, "u1": 61.5, "v0": -6.0, "v1": 10.0}
MASTABA_FIELDS = [
    (-206.0, -20.0, -206.0, -168.0),     # north-west strip, north of queens 1-3
    (-206.0, -150.0, -166.0, -110.0),    # west of queen 3
    (150.0, 206.0, -200.0, -26.0),       # east of the violet tomb
    (130.0, 206.0, 70.0, 206.0),         # around queens 4 and 5
    (-206.0, -128.0, 112.0, 206.0),      # south-west, beside queen 6
    (-56.0, 6.0, 112.0, 206.0),          # between queen 6 and the gold tomb
]


def corners(u, v, ext, turn=0.0, s=1.0):
    hx, yf, yb = ext[0] * s, ext[1] * s, ext[2] * s
    pts = []
    t = math.radians(turn)
    for lx, ly in ((-hx, yf), (hx, yf), (hx, yb), (-hx, yb)):
        du, dv = -ly, lx
        du, dv = du * math.cos(t) - dv * math.sin(t), du * math.sin(t) + dv * math.cos(t)
        pts.append((u + du, v + dv))
    return pts


def rim_margin(pts):
    worst = 1e9
    for (u, v) in pts:
        r = math.hypot(u, v)
        if r < 1e-6:
            continue
        q = (abs(u) ** 4 + abs(v) ** 4) ** 0.25 / RIM
        worst = min(worst, r / q - r)
    return worst


def box(pts):
    us = [p[0] for p in pts]; vs = [p[1] for p in pts]
    return (min(us), max(us), min(vs), max(vs))


def gap(a, b):
    return max(a[0] - b[1], b[0] - a[1], a[2] - b[3], b[2] - a[3])


def to_world(u, v):
    return (ORIGIN[0] + u * C8 - v * S8, ORIGIN[2] + u * S8 + v * C8)


def path_rects():
    out = []
    for pts, w in PATHS:
        for (a, b) in zip(pts[:-1], pts[1:]):
            out.append((min(a[0], b[0]) - w / 2, max(a[0], b[0]) + w / 2, min(a[1], b[1]) - w / 2, max(a[1], b[1]) + w / 2))
    return out


def mastaba_spots(boxes, step_u=15.0, step_v=17.0):
    blocked = [(b[0] - 7, b[1] + 7, b[2] - 7, b[3] + 7) for b in boxes]
    blocked += [(r[0] - 3, r[1] + 3, r[2] - 3, r[3] + 3) for r in path_rects()]
    blocked += [(p[2] - 7, p[2] + 7, p[3] - 7, p[3] + 7) for p in PYLONS]
    out = []
    for (u0, u1, v0, v1) in MASTABA_FIELDS:
        nu = max(1, int((u1 - u0) // step_u))
        nv = max(1, int((v1 - v0) // step_v))
        for i in range(nu + 1):
            for j in range(nv + 1):
                u = u0 + (u1 - u0) * i / nu
                v = v0 + (v1 - v0) * j / nv
                f = "mastaba_a" if (i + j) % 3 else "mastaba_b"
                c = corners(u, v, EXT[f], 0)
                if rim_margin(c) < 7.0:
                    continue
                bx = box(c)
                if any(gap(bx, b) < 0 for b in blocked):
                    continue
                if any(abs(u - o[0]) < 10 and abs(v - o[1]) < 14 for o in out):
                    continue
                out.append((u, v, f))
    return out


def main():
    src = json.load(open(SRC))
    keep = []
    for p in src["placements"]:
        pid = p.get("id", "")
        f = p["file"]
        if f.startswith("mastaba") or pid.startswith("pylon_plateau") or any(pid == x[0] for x in PLAN):
            continue
        keep.append(dict(p, scale=float(p.get("scale", 1.0))))
    # monuments
    boxes, report, placed, boxes_extra = [], [], [], []
    for (pid, f, ek, u, v, turn) in PLAN:
        s = SCALE.get(pid, 1.0)
        c = corners(u, v, EXT[ek], turn, s)
        if pid == "great":   # check the stepped body and its stair (about 50 m wide) separately
            body = corners(u, v, (EXT[ek][0], -EXT[ek][2], EXT[ek][2]), turn, s)
            boxes.append(box(body))
            stair = box(c)
            boxes_extra.append(("great_stair", (body and box(body)[1], stair[1], v - 25.0 * s, v + 25.0 * s)))
        else:
            boxes.append(box(c))
        report.append((pid, round(rim_margin(c), 1)))
        x, z = to_world(u, v)
        old = next((p for p in src["placements"] if p.get("id") == pid), {})
        placed.append({"file": f, "at": [round(x, 2), 38.0, round(z, 2)], "rot_y": round(82.0 - turn, 2), "scale": s,
                       "id": pid, "far": old.get("far", ""), "plateau_uv": [round(u, 1), round(v, 1), turn],
                       "notes": "v3 plan (nile assembly): " + ("scaled %.2fx; " % s if s != 1.0 else "") + old.get("notes", "")})
    for (pid, f, u, v, s) in PYLONS:
        x, z = to_world(u, v)
        placed.append({"file": f, "at": [round(x, 2), 38.0, round(z, 2)], "rot_y": 82.0, "scale": s, "id": pid,
                       "plateau_uv": [u, v, 0], "notes": "floating crystal pylon on the plateau (v3 plan)"})
    ms = mastaba_spots(boxes)
    for k, (u, v, f) in enumerate(ms):
        x, z = to_world(u, v)
        placed.append({"file": f + ".glb", "at": [round(x, 2), 38.0, round(z, 2)], "rot_y": 82.0, "scale": 1.0,
                       "id": "mastaba_%d" % k, "plateau_uv": [round(u, 1), round(v, 1), 0], "notes": "low bench tomb (v3 fields)"})
    # checks: overlaps between monuments (and pylons), rim margins
    problems = []
    names = [x[0] for x in PLAN]
    for i in range(len(boxes)):
        for j in range(i + 1, len(boxes)):
            g = gap(boxes[i], boxes[j])
            if g < 3.0:
                problems.append("TIGHT %s %s %.1f m" % (names[i], names[j], g))
    for (nm, bx) in boxes_extra:
        for i, b in enumerate(boxes):
            if names[i] != "great" and gap(bx, b) < 3.0:
                problems.append("TIGHT %s %s %.1f m" % (nm, names[i], gap(bx, b)))
    for (pid, f, u, v, s) in PYLONS:
        pb = (u - PYLON_R, u + PYLON_R, v - PYLON_R, v + PYLON_R)
        for i, b in enumerate(boxes):
            if gap(pb, b) < 1.0:
                problems.append("PYLON %s touches %s (%.1f m)" % (pid, names[i], gap(pb, b)))
    for (pid, m) in report:
        if m < 4.0:
            problems.append("RIM %s only %.1f m from the rim" % (pid, m))
    fc = FORECOURT
    fx = []
    for (u, v) in ((fc["u0"], fc["v0"]), (fc["u1"], fc["v0"]), (fc["u1"], fc["v1"]), (fc["u0"], fc["v1"])):
        x, z = to_world(u, v)
        fx.append([round(x, 2), round(z, 2)])
    out = {"about": "Sefarrun landmarks, v3 plan (nile assembly, Oct 11, 2026; Claude): the landmarks helper's v2 placements "
                    "with the great tomb at 1.3x and the big tombs at 1.25x (the lead's call), re-planned so nothing overlaps or "
                    "leaves the plateau. Godot world coordinates; rot_y = Godot rotation.y in degrees; plateau_uv = [u, v, turn] "
                    "in the helper's plateau frame. Made by tools/nile_landmarks_v3.py.",
           "rim_margins_m": dict(report), "problems": problems, "forecourt_xz": fx,
           "counts": {"monuments": len(PLAN), "pylons_plateau": len(PYLONS), "mastabas": len(ms), "kept_from_v2": len(keep)},
           "placements": placed + keep}
    with open(OUT, "w") as fh:
        json.dump(out, fh, indent=1)
    print("LANDMARKS v3: %d placements (%d monuments, %d pylons, %d mastabas, %d kept); rim margins %s" % (
        len(out["placements"]), len(PLAN), len(PYLONS), len(ms), len(keep), sorted(report, key=lambda r: r[1])[:4]))
    for p in problems:
        print("  ", p)
    _plan_png(src, boxes, ms)


def _plan_png(src, boxes, ms):
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        return
    S = 1.6

    def draw(title, items, masts, pyl):
        im = Image.new("RGB", (int(480 * S), int(480 * S)), (230, 170, 160))
        d = ImageDraw.Draw(im)

        def P(u, v):
            return (240 * S + u * S, 240 * S + v * S)
        rim = []
        for i in range(360):
            a = math.radians(i)
            c, s = math.cos(a), math.sin(a)
            r = RIM / (abs(c) ** 4 + abs(s) ** 4) ** 0.25
            rim.append(P(r * c, r * s))
        d.polygon(rim, fill=(215, 190, 180), outline=(120, 60, 60))
        for pts, w in PATHS:
            d.line([P(*p) for p in pts], fill=(200, 160, 80), width=max(1, int(w * S)))
        for (name, pts) in items:
            d.polygon([P(*p) for p in pts], outline=(40, 40, 120), fill=(240, 230, 210))
            cu = sum(p[0] for p in pts) / 4; cv = sum(p[1] for p in pts) / 4
            d.text(P(cu - 12, cv), name, fill=(0, 0, 0))
        for pts in masts:
            d.polygon([P(*p) for p in pts], outline=(120, 90, 60), fill=(235, 215, 190))
        for (u, v) in pyl:
            d.ellipse([P(u, v)[0] - 3, P(u, v)[1] - 3, P(u, v)[0] + 3, P(u, v)[1] + 3], fill=(40, 200, 190))
        d.text((8, 8), title, fill=(0, 0, 0))
        return im

    def uv(x, z):
        dx, dz = x - ORIGIN[0], z - ORIGIN[2]
        return (dx * C8 + dz * S8, -dx * S8 + dz * C8)
    old_items, old_m, old_p = [], [], []
    for p in src["placements"]:
        f = p["file"].replace(".glb", "")
        u, v = uv(p["at"][0], p["at"][2])
        turn = 82.0 - p["rot_y"]
        if f.startswith("mastaba"):
            old_m.append(corners(u, v, EXT[f], turn))
        elif f.startswith("pylon") and p.get("id", "").startswith("pylon_plateau"):
            old_p.append((u, v))
        elif f.startswith("mortuary_temple"):
            old_items.append((p.get("id", f), corners(u, v, EXT["mortuary_temple"], turn)))
        elif f in EXT:
            old_items.append((p.get("id", f), corners(u, v, EXT[f], turn)))
    new_items = [(pid, corners(u, v, EXT[ek], turn, SCALE.get(pid, 1.0))) for (pid, f, ek, u, v, turn) in PLAN]
    new_m = [corners(u, v, EXT[f], 0) for (u, v, f) in ms]
    a = draw("v2 (landmarks helper)", old_items, old_m, old_p)
    b = draw("v3 (great 1.3x, big 1.25x)", new_items, new_m, [(p[2], p[3]) for p in PYLONS])
    sheet = Image.new("RGB", (a.width * 2 + 10, a.height), (255, 255, 255))
    sheet.paste(a, (0, 0))
    sheet.paste(b, (a.width + 10, 0))
    os.makedirs(PREV, exist_ok=True)
    sheet.save(os.path.join(PREV, "plan_v2_v3.png"))


if __name__ == "__main__":
    main()
