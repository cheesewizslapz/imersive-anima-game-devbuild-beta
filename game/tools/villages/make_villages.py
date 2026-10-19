"""Village layouts as data (world-build, Oct 13 2026). Writes data/world8k/villages.json.
Each village: id, name, centre [x, z] in world metres (or null = layout only), rot_y (degrees, whole village),
radius_m (keep-out for monster spawns and plant clearing), pieces.
Each piece: kit (file in assets/props_v4/town_kit without .glb), pos [x, z] in village space, rot_y (degrees), optional y.
Kit pieces face +z at rot_y 0. The way in (gate) is at village -z; rot_y is chosen so the gate faces the garage.
Three starter tribal villages (Tyler, Oct 13 3:20 pm): glade near the garage, floodplain jungle, plateau mistwood.
Spots were picked from the 8 km maps: flat (height range under ~2 m within 24 m), dry, inside the biome."""
import json, math, os, random
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, 'data', 'world8k', 'villages.json')

def face(px, pz, tx=0.0, tz=0.0):
    return math.degrees(math.atan2(tx - px, tz - pz))

def polar(r, a_deg):
    a = math.radians(a_deg)
    return r * math.sin(a), r * math.cos(a)

def gate_to_garage(cx, cz):
    """rot_y that turns the village's gate (local -z) toward the garage at (0, 0)."""
    return round(math.degrees(math.atan2(cx, cz)), 1)   # local -z rotated by yaw -> (-sin, -cos); want (-cx, -cz)/d

def tribe(vid, name, seed, hut_angles, hut_r, fence_r, extras, note, centre=None):
    rng = random.Random(seed)
    P = []
    def add(kit, x, z, rot, y=0.0):
        P.append({'kit': kit, 'pos': [round(x, 2), round(z, 2)], 'rot_y': round(rot, 1), **({'y': y} if y else {})})
    add('kit_firepit', 0, 0, rng.uniform(0, 360))
    for a in hut_angles:                                  # ring of huts, doors to the fire
        a2 = a + rng.uniform(-6, 6); r2 = hut_r + rng.uniform(-0.6, 0.6)
        x, z = polar(r2, a2); add('kit_hut', x, z, face(x, z) + rng.uniform(-8, 8))
    for a in (152, 208):                                  # market stalls either side of the way in
        x, z = polar(hut_r * 0.77, a); add('kit_stall', x, z, face(x, z))
    for a in extras.get('awnings', [90]):                 # shaded goods corners
        x, z = polar(hut_r * 0.68, a); add('kit_awning', x, z, face(x, z))
        for dx, dz in ((0.6, -0.5), (-0.7, 0.4), (0.2, 0.9))[:extras.get('crates', 3)]:
            add('kit_crate', x + dx, z + dz, rng.uniform(-25, 25))
    for a in (45, 135, 225, 315):                         # lamps round the plaza
        x, z = polar(4.3, a); add('kit_lantern_post', x, z, face(x, z))
    for side in (-1, 1):                                  # lit path in from the gate
        for zz in [-(fence_r - 2.0) - 3.0 * k for k in range(extras.get('path_lamps', 2))]:
            add('kit_lantern_post', 2.6 * side, zz, 90 * side)
    add('kit_signpost', 3.4, -(fence_r + 6.5), 180)
    for a in (200, 160):                                  # goods next to the stalls
        x, z = polar(hut_r * 0.98, a)
        add('kit_barrel', x, z, rng.uniform(0, 360)); add('kit_crate', x + 0.9, z + 0.4, rng.uniform(-20, 20))
    for a in extras.get('barrels', (330, 30)):
        x, z = polar(hut_r + 2.6, a); add('kit_barrel', x, z, rng.uniform(0, 360))
    for a in extras.get('lookouts', [270]):               # lookout decks with stairs
        x, z = polar(fence_r - 2.3, a); add('kit_platform', x, z, face(x, z))
        sx, sz = polar(fence_r - 4.4, a); add('kit_stairs', sx, sz, face(sx, sz, x, z) + 180)
        lx, lz = polar(fence_r - 1.2, a + 4); add('kit_lantern_post', lx, lz, face(lx, lz))
    n = max(12, int(2 * math.pi * fence_r / 2.85))        # fence ring, open at the way in and behind each lookout
    for i in range(n):
        a = i * 360.0 / n + 5
        if abs(((a - 180 + 180) % 360) - 180) < 14:
            continue
        if any(abs(((a - la + 180) % 360) - 180) < 8 for la in extras.get('lookouts', [270])):
            continue
        x, z = polar(fence_r, a); add('kit_fence', x, z, a)
    v = {'id': vid, 'name': name, 'centre': centre, 'rot_y': gate_to_garage(*centre) if centre else 0.0,
         'radius_m': round(fence_r + 1.0, 1), 'note': note, 'pieces': P}
    return v

villages = [
    tribe('village_01', 'First village (test layout)', 101, (0, 60, 120, 240, 300), 8.8, 14.5, {},
          'Layout preview only (tests/village/village_test.tscn). Not placed in the world.'),
    tribe('village_glade', 'Glade Hollow (starter tribe)', 211, (10, 70, 130, 230, 290), 8.8, 14.5,
          {'awnings': [90], 'path_lamps': 3},
          'Easy, safe first find, about 310 m west of the garage in the glade (biome 12).', centre=[-290.0, 110.0]),
    tribe('village_floodplain', 'Reedwater Camp (starter tribe)', 317, (0, 50, 100, 260, 310, 355), 9.6, 15.5,
          {'awnings': [75, 285], 'crates': 2, 'barrels': (330, 30, 90), 'path_lamps': 2},
          'Middle distance, floodplain jungle (biome 5) about 850 m north-west, near the river. Six huts, two goods corners.',
          centre=[-346.0, 778.0]),
    tribe('village_mistwood', 'Mistwood Watch (starter tribe)', 421, (20, 100, 260, 340), 8.0, 13.5,
          {'awnings': [90], 'lookouts': [270, 60], 'path_lamps': 3, 'barrels': (330,)},
          'Hard to reach reward, plateau mistwood (biome 14) about 2.4 km north-east. Four huts, two lookout decks.',
          centre=[1310.0, -2050.0]),
]
data = {'about': 'Village layouts (world-build, Oct 13 2026). Made by tools/villages/make_villages.py. Placed in the world by scripts/props/villages_world.gd (hub_main) using scripts/props/village.gd. centre null = layout only.',
        'villages': villages}
open(OUT, 'w', encoding='utf-8', newline='').write(json.dumps(data, indent=1))
for v in villages:
    print(v['id'], len(v['pieces']), v['centre'], v['rot_y'])
