#!/usr/bin/env python3
"""wildlife2 (Oct 13, 2026): puts the two world bosses in ONE zone each and fills 500 m cells that have fewer than 2 monster kinds.
Data only: edits data/life/zones_8k.json (appends zones w8_boss_* and w8_gap_*; safe to re-run, it replaces its own zones) and
data/life/monsters.json (boss health-bar heights). NOTE: tools/wildlife/build_wildlife_data.py rewrites both files from its KINDS
table and does NOT know the bosses or these zones, so re-running it drops them: run this script again afterwards.
 usage: python3 tools/wildlife/add_boss_and_gap_zones_8k.py   (then python3 tools/coverage_8k.py)"""
import json, os, zlib, base64
import numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
P = lambda p: os.path.join(R, p)
mon = json.load(open(P('data/life/monsters.json'))); kinds = mon['kinds']
zf = json.load(open(P('data/life/zones_8k.json')))
g = json.load(open(P('data/life/habitat_8k.json'))); n = g['cells']
code = np.frombuffer(zlib.decompress(base64.b64decode(g['code_b64'])), np.uint8).reshape(n, n)
flags = np.frombuffer(zlib.decompress(base64.b64decode(g['flags_b64'])), np.uint8).reshape(n, n)
hgt = np.array(Image.open(P('data/world8k/maps/height_8k_2048_4cm.png'))).astype(np.float32) * 0.04
ok = (code >= 10) & ((flags & 16) == 0)
BOSS = {  # id: (kind, centre x, z, why)
 'w8_boss_dragon': ('world_boss_dragon', -3380.0, -760.0, 'west plateau mistwood (biome 14), 3.5 km out, one flat open stretch'),
 'w8_boss_demon': ('world_boss_demon', 2700.0, -3092.0, 'NE foothill hill-crest (biome 7) beside the range cliffs, 4.1 km out'),
}
def ring_of(d): return 1 if d < 800 else 2 if d < 1800 else 3 if d < 3000 else 4
def kinds_for(biome, ring):
    return [k for k, c in kinds.items() if not c.get('max_alive') and c['rings'][0] <= ring <= c['rings'][-1] and (c['biomes'] is None or biome in c['biomes'])]
def ground_y(x, z): return round(float(hgt[int((z + 4096) / 4), int((x + 4096) / 4)]) - 60.0, 2)
def cell_at(x, z): return int((x + 4096) // 8), int((z + 4096) // 8)   # (ci, cj)
yy, xx = np.mgrid[-11:12, -11:12]; DISC = (xx ** 2 + yy ** 2) <= 121     # 85 m in 8 m cells
def disc_ok(x, z):
    ci, cj = cell_at(x, z)
    if ci < 11 or cj < 11 or ci > n - 12 or cj > n - 12: return 0
    return int(ok[cj - 11:cj + 12, ci - 11:ci + 12][DISC].sum())
hub = json.load(open(P('data/life/habitat.json')))
HUB = [dict(z, **zf['patch'].get(z['id'], {})) for z in hub['zones']]   # hub zones, kinds from the patch
zones = [z for z in zf['zones'] if not z['id'].startswith(('w8_boss_', 'w8_gap_'))]
new = []
for zid, (kind, x, z, why) in BOSS.items():
    ci, cj = cell_at(x, z)
    b = int(code[cj, ci]) - 10
    d = float(np.hypot(x, z))
    assert ring_of(d) == 4 and b in kinds[kind]['biomes'] and b in (7, 8, 14), (zid, b, d)
    new.append({'id': zid, 'centre': [x, ground_y(x, z), z], 'radius': 100.0, 'from_garage_m': int(d), 'biome': b, 'ring': 4, 'slots': 1,
                'kinds': [kind], 'note': 'WORLD BOSS zone (wildlife2, Oct 13, 2026): the only zone that lists %s; %s; spawnable points %d' % (kind, why, disc_ok(x, z))})
# gap cells: any 500 m cell (17x17) whose zones list fewer than 2 kinds in total
def cell_kinds():
    ck = {}
    for zz in HUB + zones + new:
        cx, _, cz = zz['centre']; rad = zz['radius'] * 0.85
        for X in np.arange(cx - rad, cx + rad + 1, 8.0):
            for Z in np.arange(cz - rad, cz + rad + 1, 8.0):
                if np.hypot(X - cx, Z - cz) > rad or np.hypot(X, Z) < 130: continue
                ci, cj = cell_at(X, Z)
                if 0 <= ci < n and 0 <= cj < n and ok[cj, ci]:
                    ck.setdefault((int((X + 4096) // 500), int((Z + 4096) // 500)), set()).update(zz['kinds'])
    return ck
ck = cell_kinds()
for a in range(17):
    for b in range(17):
        if len(ck.get((a, b), ())) >= 2: continue
        best = None
        for X in np.arange(-4096 + a * 500 + 8, min(-4096 + (a + 1) * 500, 4090), 16.0):
            for Z in np.arange(-4096 + b * 500 + 8, min(-4096 + (b + 1) * 500, 4090), 16.0):
                ci, cj = cell_at(X, Z)
                if not ok[cj, ci] or np.hypot(X, Z) < 300: continue
                c = disc_ok(X, Z)
                if best is None or c > best[0]: best = (c, float(X), float(Z), int(code[cj, ci]) - 10)
        if best is None or best[0] < 12:
            print('cell', a, b, 'no usable ground (best %s): left empty' % (best[0] if best else 0)); continue
        c, X, Z, bio = best
        d = float(np.hypot(X, Z)); ks = kinds_for(bio, ring_of(d))
        if len(ks) < 2: print('cell', a, b, 'biome', bio, 'ring', ring_of(d), 'fits <2 kinds: left empty'); continue
        new.append({'id': 'w8_gap_%d_%d' % (a, b), 'centre': [X, ground_y(X, Z), Z], 'radius': 100.0, 'from_garage_m': int(d), 'biome': bio, 'ring': ring_of(d),
                    'slots': 1, 'kinds': ks, 'note': 'gap-fill zone (wildlife2, Oct 13, 2026): cell had < 2 kinds; %d spawnable points' % c})
        print('added', new[-1]['id'], X, Z, 'biome', bio, 'points', c, 'kinds', len(ks))
zf['zones'] = zones + new
json.dump(zf, open(P('data/life/zones_8k.json'), 'w'), separators=(',', ':'))
# boss health bars sit 0.5 m above the model top (like the other kinds): dragon top 19.2 m, demon 19.6 m
for k, y in (('world_boss_dragon', 19.7), ('world_boss_demon', 20.1)):
    m = kinds[k]['models'][0]
    kinds[k]['bar_y'][m] = y
json.dump(mon, open(P('data/life/monsters.json'), 'w'), indent=1)
print('zones now', len(zf['zones']), '(added %d)' % len(new))
