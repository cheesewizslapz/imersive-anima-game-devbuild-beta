#!/usr/bin/env python3
"""Builds data/life/monsters.json (the monster kinds) and data/life/zones_8k.json (the zones for the whole 8 km)
(wildlife, Oct 13, 2026). Edit the KINDS table below and re-run; needs numpy and PIL.
 usage: python3 tools/wildlife/build_wildlife_data.py            (monsters.json only; keeps head beasts and bosses)
        python3 tools/wildlife/build_wildlife_data.py --zones    (also rebuilds zones_8k.json: drops later zone edits!)
Zones: a jittered grid (~250 m) over the 8 km world, skipping water, snow, steep ground and anything near the garage;
each zone lists the kinds that fit its biome and its ring (1 <800 m easy ... 4 >3000 m hard)."""
import json, os, zlib, base64, copy, numpy as np
from PIL import Image
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
M = os.path.join(R, 'data/world8k/maps')
V4 = 'res://assets/creatures_v4/'
V3 = 'res://assets/creatures_v3/'
V1 = 'res://assets/creatures/'
ALL = None
JUNG = [5, 6, 7, 12]
WET = [3, 4]
ROCK = [8, 9, 15, 17]
PLAT = [13, 14]
OPEN = [10, 11, 12]

# size defaults (distances in m, times in s). Very large kinds hit hard but wind up slowly and read clearly.
SIZE = {
 'small': dict(hp=45, hit_radius=0.9, notice_m=14, lose_m=28, roar_s=0.6, speed_walk=1.0, speed_chase=4.6, reach_m=1.8, cone_deg=90, windup_s=0.5, recover_s=0.9, damage=7, knockback=2.0, stagger=0.5, flee_below=0.2, flee_s=5, stagger_s=0.4, respawn_s=40),
 'medium': dict(hp=140, hit_radius=1.4, notice_m=20, lose_m=38, roar_s=1.2, speed_walk=1.3, speed_chase=4.6, reach_m=2.6, cone_deg=70, windup_s=0.75, recover_s=1.1, damage=13, knockback=4.0, stagger=0.35, flee_below=0.25, flee_s=6, stagger_s=0.45, respawn_s=60),
 'large': dict(hp=340, hit_radius=2.4, notice_m=22, lose_m=42, roar_s=1.6, speed_walk=1.1, speed_chase=3.8, reach_m=4.4, cone_deg=80, windup_s=1.1, recover_s=1.5, damage=24, knockback=7.0, stagger=0.6, flee_below=0.2, flee_s=7, stagger_s=0.35, respawn_s=100),
 'very_large': dict(hp=900, hit_radius=4.0, notice_m=28, lose_m=52, roar_s=2.2, speed_walk=1.2, speed_chase=3.0, reach_m=7.0, cone_deg=90, windup_s=1.6, recover_s=2.0, damage=36, knockback=10.0, stagger=0.8, flee_below=0.1, flee_s=8, stagger_s=0.25, respawn_s=180),
}
NIGHT = None

# Temper rules (creature-behaviour fix, Oct 14, 2026; Tyler: aggressive monsters attack until they win or lose, only docile
# creatures shy away). aggressive: roars and chases; territorial: attacks when you come within notice range, chases only
# chase_leash_m from where it engaged, fights to the end; ambush: waits, strikes up close, fights to the end; defensive:
# ignores you until hit, may break off below 10 %; passive: ignores you, runs when hit; skittish: runs when you come near.
# ambient_monster.gd enforces the same rule in code (never-flee kinds refuse FLEE whatever asks).
FLEE_BELOW = {'aggressive': 0.0, 'territorial': 0.0, 'ambush': 0.0, 'defensive': 0.1}
TERRITORIAL = dict(chase_leash_m=35.0)

def apply_temper(c):
    t = c.get('temper')
    if t in FLEE_BELOW:
        c['flee_below'] = FLEE_BELOW[t]
    if c.get('world_boss'):
        c['flee_below'] = 0.0
    if t == 'territorial':
        for k, v in TERRITORIAL.items():
            c.setdefault(k, v)
        c['lose_m'] = min(float(c.get('lose_m', 40)), float(c.get('notice_m', 20)) + 14.0)
    else:
        c.pop('chase_leash_m', None)
    return c

def K(id, name, models, size, temper, rings, biomes, level, weight=2.0, tint=None, scale=1.0, top=2.0, hp_x=1.0, dmg_x=1.0, **kw):
    d = dict(SIZE[size])
    d.update(kw)
    d['hp'] = round(d['hp'] * hp_x)
    d['damage'] = round(d['damage'] * dmg_x, 1)
    out = {'name': name, 'models': models, 'size': size, 'temper': temper, 'rings': rings, 'biomes': biomes, 'level_band': level,
           'weight': weight, 'scale': 1.0, 'model_scale': {models[0]: scale}, 'bar_y': {models[0]: round(top * scale + 0.5, 2)},
           'yaw_deg': 0.0}
    if tint:
        out['tint'] = tint
        out['tint_any'] = True
    out.update(d)
    return id, out

KINDS = dict([
 # ---- small ----
 K('gulpling', 'Gulpling', [V4 + 'gulp_toad.glb'], 'small', 'skittish', [1, 3], WET + [5, 6, 12, 13, 14], [1, 5], 3, scale=0.8, top=1.45, hp=35, damage=6),
 K('clatter_crab', 'Clatter Crab', [V4 + 'shard_crab.glb'], 'small', 'territorial', [1, 3], [3, 4, 7, 8, 9, 15, 17], [2, 7], 3, scale=0.8, top=1.08, hp=50),
 K('grin_bloom', 'Grin Bloom', [V4 + 'snap_bloom.glb'], 'small', 'ambush', [1, 4], [4, 5, 6, 7, 12, 13, 14], [3, 9], 2, scale=0.9, top=2.1, rooted=True, notice_m=6, reach_m=3.0, cone_deg=360, windup_s=0.45, damage=11, hp=60),
 K('tophat_imp', 'Tophat Imp', [V4 + 'hat_imp.glb'], 'small', 'aggressive', [1, 3], [5, 6, 7, 8, 9, 10, 11, 12, 14], [3, 10], 2, scale=0.75, top=2.32, speed_chase=5.2, hp=55),
 K('wobble_bulb', 'Wobble Bulb', [V4 + 'gravity_bulb.glb'], 'small', 'passive', [1, 4], ALL, [1, 12], 3, scale=0.8, top=2.62, hover_m=1.4, speed_walk=0.7, hp=30),
 K('glass_crow', 'Glass Crow', [V4 + 'glass_crow.glb'], 'small', 'territorial', [1, 4], [7, 8, 9, 13, 14, 15, 17], [4, 14], 2, scale=0.75, top=1.9, hover_m=3.0, hover_attack_m=0.8, speed_walk=3.0, speed_chase=6.0, hp=40),
 K('prism_moth', 'Prism Moth', [V4 + 'mirror_moth.glb'], 'small', 'passive', [1, 4], [3, 4, 5, 6, 7, 12, 13, 14], [1, 10], 3, scale=0.8, top=2.0, hover_m=1.0, speed_walk=1.6, hp=25),
 K('twintail_biter', 'Twintail Biter', [V1 + 'beast_twintail.glb'], 'small', 'skittish', [1, 2], [3, 4, 5, 6, 12], [1, 5], 2, scale=1.6, top=0.6, hp=40),
 # ---- medium ----
 K('rift_hound', 'Rift Hound', [V4 + 'rift_hound.glb'], 'medium', 'aggressive', [1, 2], [3, 4, 5, 6, 7, 10, 11, 12, 14], [4, 10], 3, top=1.78),
 K('ember_hound', 'Ember Hound', [V4 + 'rift_hound.glb'], 'medium', 'aggressive', [2, 3], [5, 6, 7, 8, 9, 12, 14], [10, 18], 3, tint=[1.0, 0.55, 0.35], scale=1.1, top=1.78, hp_x=1.6, dmg_x=1.4),
 K('gloam_hound', 'Gloam Hound', [V4 + 'rift_hound.glb'], 'medium', 'aggressive', [3, 4], [7, 8, 9, 13, 14, 15, 17], [18, 32], 3, tint=[0.55, 0.65, 1.0], scale=1.2, top=1.78, hp_x=2.4, dmg_x=1.9, speed_chase=5.0),
 K('mirror_boar', 'Mirror Boar', [V4 + 'mirror_boar.glb'], 'medium', 'territorial', [1, 3], [3, 4, 5, 6, 7, 10, 11, 12], [3, 9], 3, top=2.16, speed_chase=5.2, knockback=6.0),
 K('thorn_boar', 'Thorn Boar', [V4 + 'mirror_boar.glb'], 'medium', 'territorial', [2, 4], [5, 6, 7, 12, 13, 14], [11, 24], 2, tint=[0.7, 1.0, 0.6], scale=1.2, top=2.16, hp_x=1.6, dmg_x=1.4, speed_chase=5.4, knockback=7.0),
 K('ribbon_wyrm', 'Ribbon Wyrm', [V4 + 'ribbon_serpent.glb'], 'medium', 'ambush', [1, 3], [3, 4, 5, 12], [4, 12], 2, scale=0.9, top=1.02, notice_m=9, speed_chase=5.4, reach_m=3.2),
 K('peek_spider', 'Peek Spider', [V4 + 'mirror_spider.glb'], 'medium', 'ambush', [2, 4], [6, 7, 8, 9, 13, 14, 15, 17], [9, 22], 2, top=1.76, hp_x=1.3, speed_chase=5.0),
 K('sunbake_spider', 'Sunbake Spider', [V4 + 'mirror_spider.glb'], 'medium', 'aggressive', [1, 2], [3, 4, 5, 10, 11, 12], [3, 8], 1.5, tint=[1.0, 0.85, 0.4], scale=0.85, top=1.76, hp_x=0.8),
 K('dreamdeer', 'Dreamdeer', [V1 + 'beast_lumadeer.glb'], 'medium', 'skittish', [1, 3], [3, 5, 6, 7, 10, 11, 12, 13, 14], [1, 8], 3, scale=1.2, top=1.8, hp=90, tint=[0.85, 0.7, 1.0]),
 K('stilt_stalker', 'Stilt Stalker', [V1 + 'beast_stiltneck.glb'], 'medium', 'skittish', [1, 3], [3, 4, 5, 12], [2, 9], 2, scale=1.2, top=2.5, hp=100, tint=[1.0, 0.8, 0.7]),
 K('shardfang', 'Shardfang', [V3 + 'monster_shardfang.glb', V1 + 'beast_frillrunner.glb'], 'medium', 'aggressive', [1, 2], [4, 5, 6, 7, 12], [3, 9], 3, scale=1.0, top=1.5, tint=[1.0, 0.55, 0.6], tint_any=False),
 K('skyray_swooper', 'Skyray Swooper', [V1 + 'flyer_skyray.glb'], 'medium', 'aggressive', [2, 3], [3, 4, 5, 10, 11, 12, 13, 14], [8, 16], 2, scale=1.4, top=0.4, hover_m=6.0, hover_attack_m=0.9, speed_walk=3.5, speed_chase=6.5, tint=[1.0, 0.6, 0.8]),
 # ---- large ----
 K('split_stag', 'Split Stag', [V4 + 'split_stag.glb'], 'large', 'defensive', [2, 3], [5, 6, 7, 10, 11, 12, 13, 14], [8, 16], 3, top=3.43),
 K('rime_stag', 'Rime Stag', [V4 + 'split_stag.glb'], 'large', 'defensive', [3, 4], [8, 9, 13, 14, 15, 17], [18, 30], 2, tint=[0.7, 0.85, 1.0], scale=1.15, top=3.43, hp_x=1.5, dmg_x=1.3),
 K('burrow_worm', 'Burrow Worm', [V4 + 'split_worm.glb'], 'large', 'ambush', [2, 4], [3, 4, 5, 8, 9, 10, 11, 12], [8, 24], 2, top=1.63, notice_m=10, speed_chase=4.8, hp_x=1.1),
 K('geode_golem', 'Geode Golem', [V4 + 'geode_golem.glb'], 'large', 'territorial', [2, 4], [7, 8, 9, 15, 17], [10, 26], 3, top=3.37, speed_chase=2.8, hp_x=1.4),
 K('mumble_golem', 'Mumble Golem', [V4 + 'geode_golem.glb'], 'large', 'defensive', [2, 3], [5, 6, 7, 12, 13, 14], [9, 18], 2, tint=[0.6, 1.0, 0.6], scale=1.1, top=3.37, speed_chase=2.8, hp_x=1.2),
 K('crystalhorn_charger', 'Crystalhorn Charger', [V1 + 'beast_crystalhorn.glb'], 'large', 'territorial', [2, 3], [7, 9, 10, 11, 12, 13, 14], [8, 16], 2, scale=1.4, top=2.4, tint=[0.7, 0.55, 1.0], speed_chase=5.0),
 K('bramblejaw', 'Bramblejaw', [V3 + 'monster_bramblejaw.glb', V1 + 'beast_crystalhorn.glb'], 'large', 'aggressive', [1, 3], [4, 5, 6, 7, 12, 14], [5, 14], 3, scale=1.0, top=5.4, tint=[0.7, 0.55, 1.0], tint_any=False),
 K('lantern_lumber', 'Lantern Lumber', [V3 + 'creature_lanternback.glb'], 'large', 'defensive', [2, 3], [3, 5, 10, 11, 12, 13, 14], [7, 15], 2, scale=0.9, top=3.6, hp_x=1.3),
 K('rift_roc', 'Rift Roc', [V4 + 'rift_roc.glb'], 'large', 'aggressive', [3, 4], [6, 7, 8, 9, 13, 14, 15, 17], [16, 30], 2, top=4.36, hover_m=6.5, hover_attack_m=0.6, speed_walk=4.0, speed_chase=7.0, hit_radius=3.0, hp_x=1.1),
 K('cinder_roc', 'Cinder Roc', [V4 + 'rift_roc.glb'], 'large', 'aggressive', [4, 4], ALL, [26, 40], 2, tint=[1.0, 0.6, 0.4], scale=1.15, top=4.36, hover_m=7.0, hover_attack_m=0.6, speed_walk=4.0, speed_chase=7.5, hit_radius=3.2, hp_x=1.7, dmg_x=1.5),
 # ---- very large ----
 K('void_bear', 'Void Bear', [V4 + 'void_bear.glb'], 'very_large', 'territorial', [3, 4], [5, 6, 7, 8, 9, 12, 13, 14, 17], [18, 32], 3, top=4.18),
 K('shell_titan', 'Shell Titan', [V4 + 'shell_titan.glb'], 'very_large', 'defensive', [2, 4], [3, 4, 5, 6, 10, 11, 12, 14], [14, 30], 3, top=6.26, speed_walk=0.8, speed_chase=2.4, hp_x=1.4),
 K('hollow_giant', 'Hollow Giant', [V4 + 'hollow_giant.glb'], 'very_large', 'aggressive', [3, 4], [6, 7, 8, 9, 13, 14, 15, 17], [22, 36], 2, top=6.65, speed_chase=2.6, reach_m=8.0, hp_x=1.3),
 K('hollow_elder', 'Hollow Elder', [V4 + 'hollow_giant.glb'], 'very_large', 'aggressive', [4, 4], ALL, [32, 48], 1.5, tint=[0.8, 0.7, 1.0], scale=1.1, top=6.65, speed_chase=2.6, reach_m=8.8, hp_x=1.8, dmg_x=1.3),
 K('moss_behemoth', 'Moss Behemoth', [V1 + 'giant_mossback.glb'], 'very_large', 'defensive', [2, 4], [4, 5, 6, 7, 12, 13, 14], [14, 28], 2, scale=0.7, top=7.5, speed_walk=0.8, speed_chase=2.2, hp_x=1.2),
])

def ring_of(d):
    return 1 if d < 800 else 2 if d < 1800 else 3 if d < 3000 else 4

def kinds_for(biome, ring):
    out = []
    for k, c in KINDS.items():
        if c['rings'][0] <= ring <= c['rings'][1] and (c['biomes'] is None or biome in c['biomes']):
            out.append(k)
    return out

def write_monsters():
    p = os.path.join(R, 'data/life/monsters.json')
    old = json.load(open(p))
    kinds = {}
    for k, c in KINDS.items():
        c = copy.deepcopy(c)
        if k in ('shardfang', 'bramblejaw'):
            # the first two kinds keep their original numbers and their roam_xx zone lists (hub test zones)
            o = old.get('kinds', {}).get(k) or old.get('_orig', {}).get(k)
            if o:
                for f in ('hp', 'hit_radius', 'notice_m', 'lose_m', 'roar_s', 'speed_walk', 'speed_chase', 'reach_m', 'cone_deg', 'windup_s', 'recover_s', 'damage', 'knockback', 'stagger', 'flee_below', 'flee_s', 'stagger_s', 'respawn_s', 'tint', 'scale', 'model_scale', 'bar_y', 'zones'):
                    if f in o:
                        c[f] = o[f]
                c.pop('tint_any', None)
        kinds[k] = apply_temper(c)
    # kinds made elsewhere (the head beasts: add_head_beasts.py; the world bosses: hand-made) are kept, not dropped
    for k, c in old.get('kinds', {}).items():
        if k not in kinds:
            kinds[k] = apply_temper(copy.deepcopy(c))
    out = {'about': "Monster kinds (life_v3 Oct 11; wildlife Oct 13, 2026). Made by tools/wildlife/build_wildlife_data.py (edit its KINDS table, re-run). Each kind: models (first that exists is used), size tier (small, medium, large, very_large), temper (aggressive: roars and chases, never flees; territorial: attacks when the player comes within notice range, chases only chase_leash_m from where it engaged, never flees; skittish: runs from the player; passive: ignores the player, runs when hit; defensive: ignores the player until hit, then fights, may break off below 10 %; ambush: stays still until the player is very near, never flees), rings (garage distance 1 <800 m, 2 <1800, 3 <3000, 4 farther) and biomes it lives in (null = all; biome ids in data/world8k/biome_legend_8k.json), level_band, weight (how often a zone picks it), hover_m / hover_attack_m (flyers and floaters: height while roaming / while attacking), rooted (never moves), model_scale + bar_y per model, yaw_deg (turn a model that faces the wrong way), tint + tint_any (tint any model, not only /creatures/ stand-ins). Combat contract as before (group combat_target, take_hit, is_alive, hit_radius, hit_taken, died). Zone lists live in data/life/zones_8k.json ('kinds' per zone).",
           '_orig': old.get('_orig') or {k: v for k, v in old.get('kinds', {}).items() if k in ('shardfang', 'bramblejaw')},
           'kinds': kinds}
    json.dump(out, open(p, 'w'), indent=1)
    return kinds

def load_grid():
    g = json.load(open(os.path.join(R, 'data/life/habitat_8k.json')))
    n = g['cells']
    code = np.frombuffer(zlib.decompress(base64.b64decode(g['code_b64'])), np.uint8).reshape(n, n)
    flags = np.frombuffer(zlib.decompress(base64.b64decode(g['flags_b64'])), np.uint8).reshape(n, n)
    return code, flags

def build_zones():
    code, flags = load_grid()
    hgt = np.array(Image.open(os.path.join(M, 'height_8k_2048_4cm.png'))).astype(np.float32) * 0.04
    bio = np.array(Image.open(os.path.join(M, 'biome_8k_2048.png')))
    gy, gx = np.gradient(hgt, 4.0)
    slope = np.degrees(np.arctan(np.hypot(gx, gy)))
    hab = json.load(open(os.path.join(R, 'data/life/habitat.json')))
    old = hab['zones']
    oldc = np.array([[z['centre'][0], z['centre'][2]] for z in old])
    rng = np.random.default_rng(1013)
    SP = 250.0
    n = int(8192 // SP)               # 32 x 32 cells
    cell = 8192.0 / n
    walk = (code >= 10) & ((flags & 16) == 0)
    zones = []
    rad = 100.0
    for cj in range(n):
        for ci in range(n):
            ok = None
            for _try in range(8):
                x = -4096 + (ci + rng.uniform(0.12, 0.88)) * cell
                z = -4096 + (cj + rng.uniform(0.12, 0.88)) * cell
                d = float(np.hypot(x, z))
                if d < 240:
                    continue
                if len(oldc) and np.min(np.hypot(oldc[:, 0] - x, oldc[:, 1] - z)) < 130:
                    continue
                px, pz = int((x + 4096) / 4), int((z + 4096) / 4)
                gx8, gz8 = int((x + 4096) / 8), int((z + 4096) / 8)
                if code[gz8, gx8] < 10 or bio[pz, px] == 16:
                    continue
                if slope[max(pz - 3, 0):pz + 4, max(px - 3, 0):px + 4].max() > 35:
                    continue
                r8 = int(rad / 8)
                sub = walk[max(gz8 - r8, 0):gz8 + r8 + 1, max(gx8 - r8, 0):gx8 + r8 + 1]
                if sub.mean() < 0.55:
                    continue
                ok = (x, z, d, int(bio[pz, px]), float(hgt[pz, px]) - 60.0)
                break
            if ok is None:
                continue
            x, z, d, b, y = ok
            ring = ring_of(d)
            ks = kinds_for(b, ring)
            zones.append({'id': 'w8_%02d_%02d' % (ci, cj), 'centre': [round(x, 1), round(y, 2), round(z, 1)], 'radius': rad,
                          'from_garage_m': int(d), 'biome': b, 'ring': ring, 'slots': 3 if ring < 4 else 2, 'kinds': ks,
                          'note': 'wildlife zone (Oct 13, 2026), ring %d' % ring})
    patch = {}
    for z in old:
        ring = ring_of(z['from_garage_m'])
        ks = kinds_for(int(z['biome']), ring)
        patch[z['id']] = {'ring': ring, 'slots': 1 if z['id'].startswith('roam_') else 2, 'kinds': ks}
    return zones, patch

if __name__ == '__main__':
    import sys
    kinds = write_monsters()
    if '--zones' not in sys.argv:
        # creature-behaviour fix (Oct 14, 2026): by default only monsters.json is rewritten. Rebuilding the zones also
        # wipes the boss and gap zones and every later hand edit of zones_8k.json (world-build moved the demon there).
        from collections import Counter
        print(len(kinds), 'kinds written (zones left alone; add --zones to rebuild them)')
        print('tempers', sorted(Counter(c['temper'] for c in kinds.values()).items()))
        sys.exit(0)
    zones, patch = build_zones()
    out = {'about': "Monster zones for the whole 8 km (wildlife, Oct 13, 2026). Made by tools/wildlife/build_wildlife_data.py: a jittered ~250 m grid, no water, snow, steep ground or ground within 240 m of the garage. Same record as habitat.json zones plus ring (1 <800 m ... 4 >3000 m), slots (monsters alive at once in the zone) and kinds (monster kinds from monsters.json that fit the biome and ring). 'patch' adds ring, slots and kinds to the old hub zones in habitat.json, which stay as they were.",
           'zones': zones, 'patch': patch}
    json.dump(out, open(os.path.join(R, 'data/life/zones_8k.json'), 'w'), separators=(',', ':'))
    print(len(kinds), 'kinds;', len(zones), 'zones;', len(patch), 'patched old zones')
    from collections import Counter
    print('rings', sorted(Counter(z['ring'] for z in zones).items()))
    print('sizes', Counter(c['size'] for c in kinds.values()))
