#!/usr/bin/env python3
"""Wildlife coverage check for the 8 km map (wildlife2, Oct 13, 2026). Read-only: changes nothing.
 usage: python3 tools/coverage_8k.py [--min 2] [--csv out.csv] [--quiet]
Splits x,z -4096..4095 into 500 m cells (17 x 17, the last row/column is only 192 m wide). A kind 'can spawn' in a cell when a zone (hub zones from habitat.json
patched by zones_8k.json 'patch', plus zones_8k.json zones) lists the kind AND the zone has at least one real spawn point
inside that cell. A spawn point follows ambient_life.gd _try_monster: inside 0.85 x zone radius of the zone centre,
habitat() not '' (dry, not steep; shallows count), at least monster_min_from_garage_m (130) from the garage.
Also checks: JSON valid, model files exist (and have a .import), biome ids 0-18, rings 1-4, zone kinds exist,
boss kinds (max_alive) placement. Exit code 1 when a check fails or a cell with some spawnable ground has fewer kinds than --min."""
import json, os, sys, zlib, base64, collections
import numpy as np
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
def J(p): return json.load(open(os.path.join(R, p)))
def grid(g, key): return np.frombuffer(zlib.decompress(base64.b64decode(g[key])), np.uint8).reshape(g['cells'], g['cells'])
args = sys.argv[1:]
MIN = int(args[args.index('--min') + 1]) if '--min' in args else 2
QUIET = '--quiet' in args
problems = []
def bad(s): problems.append(s); print('PROBLEM:', s)

mon = J('data/life/monsters.json'); kinds = mon['kinds']
bud = J('data/life/ambient_budget.json'); keep = float(bud.get('monster_min_from_garage_m', 130))
legend = [b['id'] for b in J('data/world8k/biome_legend_8k.json')['biomes']]
hub = J('data/life/habitat.json'); z8 = J('data/life/zones_8k.json'); g8 = J('data/life/habitat_8k.json')
# ---- 1. data checks
for k, c in kinds.items():
    ms = c.get('models', [])
    if not any(os.path.exists(os.path.join(R, m.replace('res://', ''))) for m in ms): bad('kind %s: no model file exists %s' % (k, ms))
    for m in ms:
        f = os.path.join(R, m.replace('res://', ''))
        if os.path.exists(f) and not os.path.exists(f + '.import') and not QUIET:
            print('note: %s has no .glb.import yet (Godot imports it when the editor opens the project)' % m)
    r = c.get('rings', [])
    if not r or any(x not in (1, 2, 3, 4) for x in r) or r[0] > r[-1]: bad('kind %s: bad rings %s' % (k, r))
    if c.get('biomes') is not None and any(b not in legend for b in c['biomes']): bad('kind %s: biome id outside 0-18' % k)
    if c.get('max_alive') is not None and c.get('size') != 'boss': pass
zones = []
patch = z8.get('patch', {})
for z in hub['zones']:
    z = dict(z); z.update(patch.get(z['id'], {})); zones.append(z)
zones += z8['zones']
ids = collections.Counter(z['id'] for z in zones)
for i, n in ids.items():
    if n > 1: bad('duplicate zone id %s' % i)
for z in zones:
    if z.get('biome') is not None and int(z['biome']) not in legend: bad('zone %s: biome %s not 0-18' % (z['id'], z.get('biome')))
    if int(z.get('ring', 0)) not in (1, 2, 3, 4): bad('zone %s: ring %s' % (z['id'], z.get('ring')))
    for k in z.get('kinds', []):
        if k not in kinds: bad('zone %s: unknown kind %s' % (z['id'], k))
        else:
            c = kinds[k]
            if int(z['ring']) < c['rings'][0] or int(z['ring']) > c['rings'][-1]: bad('zone %s ring %s outside kind %s rings' % (z['id'], z['ring'], k))
            if c.get('biomes') is not None and int(z['biome']) not in c['biomes']: bad('zone %s biome %s not in kind %s biomes' % (z['id'], z['biome'], k))
# ---- 2. habitat lookup (copy of habitat_map.gd: hub grid first, then 8 km grid)
hc = grid(hub, 'code_b64'); hf = grid(hub, 'flags_b64'); hd = grid(hub, 'depth_dm_b64')
c8 = grid(g8, 'code_b64'); f8 = grid(g8, 'flags_b64')
def lookup(X, Z):
    code = np.zeros(X.shape, np.int32); fl = np.zeros(X.shape, np.int32); dep = np.zeros(X.shape, np.float32)
    ci = np.floor((X - hub['x0']) / hub['cell_m']).astype(int); cj = np.floor((Z - hub['z0']) / hub['cell_m']).astype(int)
    inh = (ci >= 0) & (cj >= 0) & (ci < hub['cells']) & (cj < hub['cells'])
    code[inh] = hc[cj[inh], ci[inh]]; fl[inh] = hf[cj[inh], ci[inh]]; dep[inh] = hd[cj[inh], ci[inh]] * 0.1
    ci = np.floor((X - g8['x0']) / g8['cell_m']).astype(int); cj = np.floor((Z - g8['z0']) / g8['cell_m']).astype(int)
    in8 = ~inh & (ci >= 0) & (cj >= 0) & (ci < g8['cells']) & (cj < g8['cells'])
    code[in8] = c8[cj[in8], ci[in8]]; fl[in8] = f8[cj[in8], ci[in8]]
    return code, fl, dep
def spawnable(X, Z):
    code, fl, dep = lookup(X, Z)
    dry = (code >= 10) & ((fl & 16) == 0)
    shallow = ((code == 1) | (code == 2)) & (dep >= 0.15) & (dep <= 0.9)
    return (dry | shallow) & (np.hypot(X, Z) >= keep)
# biome ids in the 8 km grid
bi = np.unique(c8[c8 >= 10]) - 10
if bi.max() > 18: bad('habitat_8k has biome code %d > 18' % bi.max())
# ---- 3. per-cell coverage
CELL = 500; N = 17   # 16 full cells + a 192 m strip at x/z 3904..4095
cell_kinds = [[collections.Counter() for _ in range(N)] for _ in range(N)]
cell_zones = [[set() for _ in range(N)] for _ in range(N)]
zone_pts = {}
for z in zones:
    cx, _, cz = z['centre']; rad = float(z.get('radius', 100)) * 0.85
    xs = np.arange(cx - rad, cx + rad + 1, 4.0); zs = np.arange(cz - rad, cz + rad + 1, 4.0)
    X, Z = np.meshgrid(xs, zs); inside = np.hypot(X - cx, Z - cz) <= rad
    ok = inside & spawnable(X, Z)
    zone_pts[z['id']] = int(ok.sum())
    gi = np.floor((X[ok] + 4096) / CELL).astype(int); gj = np.floor((Z[ok] + 4096) / CELL).astype(int)
    for a, b in set(zip(gi.tolist(), gj.tolist())):
        if 0 <= a < N and 0 <= b < N:
            cell_zones[b][a].add(z['id'])
            for k in z.get('kinds', []): cell_kinds[b][a][k] += 1
# walkable share of each cell (what could ever hold a monster)
xs = np.arange(-4096 + 4, 4096, 8.0); X, Z = np.meshgrid(xs, xs); W = spawnable(X, Z)
ci = np.minimum(((X + 4096) // CELL).astype(int), N - 1); cj = np.minimum(((Z + 4096) // CELL).astype(int), N - 1)
walk = np.zeros((N, N))
for b in range(N):
    for a in range(N):
        walk[b, a] = W[(cj == b) & (ci == a)].mean()
counts = np.array([[len(cell_kinds[b][a]) for a in range(N)] for b in range(N)])
low = []
print('\nkinds per cell (rows z -4096..4095 top to bottom, columns x left to right; .=0)')
for b in range(N):
    print('z%5d  ' % (-4096 + b * CELL) + ' '.join(('%2d' % counts[b, a]) if counts[b, a] else ' .' for a in range(N)))
for b in range(N):
    for a in range(N):
        if counts[b, a] < MIN:
            low.append((a, b, int(counts[b, a]), float(walk[b, a]), len(cell_zones[b][a])))
print('\ncells %d; total kinds listed: min %d  median %d  max %d' % (N * N, counts.min(), np.median(counts), counts.max()))
print('cells with < %d kinds: %d' % (MIN, len(low)))
for a, b, n, w, nz in low:
    print('  cell x[%5d..%5d] z[%5d..%5d]  kinds=%d  zones=%d  walkable=%.0f%%  %s' % (-4096 + a * CELL, min(-4096 + (a + 1) * CELL - 1, 4095), -4096 + b * CELL, min(-4096 + (b + 1) * CELL - 1, 4095), n, nz, w * 100,
          'no spawnable ground (water / steep / snow / garage)' if w < 0.005 else 'ground exists but no zone reaches it' if nz == 0 else 'thin'))
# ---- 4. bosses
print('\nbosses (kinds with max_alive):')
for k, c in kinds.items():
    if c.get('max_alive'):
        zs = [z for z in zones if k in z.get('kinds', [])]
        print('  %s max_alive=%s rings=%s biomes=%s zones=%s' % (k, c['max_alive'], c['rings'], c['biomes'], [(z['id'], z['centre'][0], z['centre'][2], 'biome', z['biome'], 'slots', z['slots'], 'kinds', len(z['kinds'])) for z in zs]))
        if len(zs) != 1: bad('boss %s sits in %d zones (want exactly 1)' % (k, len(zs)))
        elif zs[0]['slots'] != 1: bad('boss %s zone has %s slots (want 1)' % (k, zs[0]['slots']))
        elif zone_pts.get(zs[0]['id'], 0) < 20: bad('boss %s zone has only %s spawnable points' % (k, zone_pts.get(zs[0]['id'])))
if '--csv' in args:
    with open(args[args.index('--csv') + 1], 'w') as f:
        f.write('x0,z0,kinds,zones,walkable,kind_list\n')
        for b in range(N):
            for a in range(N):
                f.write('%d,%d,%d,%d,%.2f,%s\n' % (-4096 + a * CELL, -4096 + b * CELL, counts[b, a], len(cell_zones[b][a]), walk[b, a], '|'.join(sorted(cell_kinds[b][a]))))
print('\n%d problem(s)' % len(problems))
sys.exit(1 if problems or any(w >= 0.005 for _, _, _, w, _ in low) else 0)
