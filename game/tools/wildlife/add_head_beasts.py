"""Register the 'head beasts' (bodies built for Tyler's creature-head sheet, Oct 13 2026) as monster kinds
and add each one to the wildlife zones that match its biomes and rings. Safe to re-run (idempotent).
NOTE: tools/wildlife/build_wildlife_data.py rebuilds monsters.json/zones from its own table and would drop these;
re-run this script after it."""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MON = os.path.join(ROOT, 'data', 'life', 'monsters.json')
ZON = os.path.join(ROOT, 'data', 'life', 'zones_8k.json')

BEASTS = {
    # kind: name, size, temper, biomes, rings, level band, hp, dmg, bar_y, hit_radius, reach, speed chase
    'ember_gator': dict(name='Ember Gator', size='large', temper='ambush', biomes=[3, 4, 5, 6, 12, 13, 14], rings=[1, 2, 3],
                        level_band=[8, 16], hp=320, damage=24.0, bar_y=1.9, hit_radius=1.6, reach_m=3.4, speed_chase=4.2),
    'ridge_ram': dict(name='Ridge Ram', size='medium', temper='territorial', biomes=[5, 6, 7, 12, 13, 14], rings=[2, 3],
                      level_band=[10, 18], hp=260, damage=20.0, bar_y=3.7, hit_radius=1.2, reach_m=2.6, speed_chase=5.2),
    'crest_shrike': dict(name='Crest Shrike', size='medium', temper='aggressive', biomes=[4, 5, 6, 7, 12, 14], rings=[1, 2, 3],
                         level_band=[6, 14], hp=180, damage=18.0, bar_y=3.3, hit_radius=1.0, reach_m=2.4, speed_chase=6.0),
    'puddle_newt': dict(name='Puddle Newt', size='small', temper='skittish', biomes=[3, 4, 5, 6, 12, 13, 14], rings=[0, 1, 2],
                        level_band=[1, 6], hp=60, damage=6.0, bar_y=1.3, hit_radius=0.7, reach_m=1.4, speed_chase=3.6, weight=4),
    'plate_tortoise': dict(name='Plate Tortoise', size='large', temper='passive', biomes=[4, 5, 6, 12, 13, 14], rings=[1, 2, 3],
                           level_band=[8, 15], hp=480, damage=18.0, bar_y=2.4, hit_radius=1.6, reach_m=2.6, speed_chase=2.2, speed_walk=0.7),
    'brass_horn_beetle': dict(name='Brass Horn Beetle', size='medium', temper='defensive', biomes=[5, 6, 7, 9, 12, 14, 17], rings=[1, 2, 3],
                              level_band=[7, 14], hp=240, damage=19.0, bar_y=2.1, hit_radius=1.2, reach_m=2.6, speed_chase=4.4),
    'ocelli_crab': dict(name='Ocelli Crab', size='medium', temper='ambush', biomes=[3, 4, 5, 6, 8, 9, 12, 14, 17], rings=[2, 3, 4],
                        level_band=[14, 24], hp=300, damage=26.0, bar_y=2.4, hit_radius=1.3, reach_m=2.8, speed_chase=5.0),
    'puff_moth': dict(name='Puff Moth', size='small', temper='passive', biomes=[3, 4, 5, 6, 7, 12, 13, 14, 17], rings=[1, 2, 3],
                      level_band=[3, 9], hp=80, damage=8.0, bar_y=3.3, hit_radius=0.9, reach_m=1.8, speed_chase=3.0, hover_m=0.6),
    'moss_hippo': dict(name='Moss Hippo', size='large', temper='territorial', biomes=[3, 4, 5, 6, 12, 13, 14], rings=[1, 2, 3],
                       level_band=[9, 16], hp=420, damage=22.0, bar_y=3.4, hit_radius=1.7, reach_m=3.0, speed_chase=3.6, speed_walk=0.9),
    'fin_drake': dict(name='Fin Drake', size='large', temper='aggressive', biomes=[3, 4, 8, 9, 12, 13, 14, 17], rings=[2, 3, 4],
                      level_band=[12, 22], hp=340, damage=24.0, bar_y=4.4, hit_radius=1.5, reach_m=3.2, speed_chase=5.6),
    'tusk_hare': dict(name='Tusk Hare', size='small', temper='defensive', biomes=[4, 5, 6, 7, 12, 13, 14], rings=[0, 1, 2],
                      level_band=[3, 9], hp=120, damage=12.0, bar_y=2.6, hit_radius=0.8, reach_m=1.8, speed_chase=5.5, speed_walk=1.4, weight=4),
    'frill_lizard': dict(name='Frill Lizard', size='medium', temper='territorial', biomes=[4, 5, 6, 12, 13, 14], rings=[1, 2, 3],
                         level_band=[8, 16], hp=260, damage=20.0, bar_y=3.0, hit_radius=1.3, reach_m=2.8, speed_chase=5.0),
    'mask_wisp': dict(name='Mask Wisp', size='medium', temper='ambush', biomes=[5, 6, 7, 9, 12, 14, 17], rings=[2, 3, 4],
                      level_band=[14, 24], hp=220, damage=26.0, bar_y=3.3, hit_radius=1.0, reach_m=2.6, speed_chase=4.8, hover_m=0.3, weight=2),
    'razor_raptor': dict(name='Razor Raptor', size='medium', temper='aggressive', biomes=[4, 5, 6, 7, 12, 14], rings=[2, 3, 4],
                         level_band=[14, 24], hp=280, damage=28.0, bar_y=3.2, hit_radius=1.1, reach_m=2.8, speed_chase=7.0),
    'spot_wyvern': dict(name='Spotted Wyvern', size='large', temper='aggressive', biomes=[5, 6, 7, 9, 12, 13, 14, 17], rings=[3, 4],
                        level_band=[18, 28], hp=420, damage=30.0, bar_y=4.2, hit_radius=1.6, reach_m=3.2, speed_chase=6.0),
    'sky_serpent': dict(name='Sky Serpent', size='large', temper='defensive', biomes=[5, 6, 7, 9, 12, 13, 14, 17], rings=[3, 4],
                        level_band=[20, 30], hp=500, damage=32.0, bar_y=4.0, hit_radius=1.6, reach_m=3.4, speed_chase=5.0, weight=2),
}

# Signature homes (Tyler, Oct 13 2026: "option 3 but have some in everyone").
# Each beast spawns at full weight in its home biomes and at AWAY x weight in every other zone of its rings,
# so every area has its own signature creatures but any beast can turn up anywhere. Biome ids: data/world8k/biome_legend_8k.json.
AWAY = 0.15
HOME = {
    'puddle_newt': [3, 4, 5], 'ember_gator': [4, 5], 'fin_drake': [3, 4, 5], 'moss_hippo': [5, 12],
    'frill_lizard': [6], 'ocelli_crab': [6, 8], 'brass_horn_beetle': [6, 9], 'puff_moth': [12, 6],
    'razor_raptor': [7, 12], 'ridge_ram': [14, 9, 15], 'crest_shrike': [6, 12],
    'tusk_hare': [6, 14, 12], 'plate_tortoise': [12, 14],
    'mask_wisp': [14, 17], 'sky_serpent': [14, 17], 'spot_wyvern': [17, 8, 15, 14],
}

def kind_cfg(k, b):
    m = 'res://assets/creatures_v4/%s.glb' % k
    return {
        'name': b['name'], 'models': [m], 'size': b['size'], 'temper': b['temper'], 'rings': b['rings'], 'biomes': b['biomes'],
        'level_band': b['level_band'], 'weight': b.get('weight', 3), 'scale': 1.0, 'model_scale': {m: 1.0},
        'bar_y': {m: b['bar_y']}, 'yaw_deg': 0.0, 'hp': b['hp'], 'hit_radius': b['hit_radius'], 'notice_m': b.get('notice_m', 22),
        'lose_m': b.get('lose_m', 40), 'roar_s': 1.2, 'speed_walk': b.get('speed_walk', 1.2), 'speed_chase': b['speed_chase'],
        'reach_m': b['reach_m'], 'cone_deg': 70, 'windup_s': 0.8, 'recover_s': 1.1, 'damage': b['damage'], 'knockback': 5.0,
        'stagger': 0.35, 'flee_s': 6, 'stagger_s': 0.45, 'respawn_s': 90, 'head_beast': True,
        # temper rule (creature-behaviour fix, Oct 14, 2026): aggressive / territorial / ambush never flee, defensive below 10 %
        'flee_below': {'aggressive': 0.0, 'territorial': 0.0, 'ambush': 0.0, 'defensive': 0.1}.get(b['temper'], 0.2),
        **({'chase_leash_m': 35.0, 'lose_m': min(b.get('lose_m', 40), b.get('notice_m', 22) + 14)} if b['temper'] == 'territorial' else {}),
        **({'hover_m': b['hover_m']} if 'hover_m' in b else {}),
    }

mon = json.load(open(MON, encoding='utf-8'))
zon = json.load(open(ZON, encoding='utf-8'))
zones = zon['zones'] if isinstance(zon, dict) else zon
added = {}
for k, b in BEASTS.items():
    b = dict(b, biomes=HOME.get(k, b['biomes']))
    mon['kinds'][k] = kind_cfg(k, b)
    n_home = n_away = 0
    for z in zones:
        if 'kinds' not in z or 'world_boss' in str(z.get('id')) or str(z.get('id', '')).startswith('w8_boss'):   # boss zones hold only their boss (fix Oct 14)
            continue
        kw = z.setdefault('kind_weights', {})
        if z.get('ring') in b['rings']:
            if k not in z['kinds']:
                z['kinds'].append(k)
            if z.get('biome') in b['biomes']:
                kw.pop(k, None); n_home += 1
            else:
                kw[k] = AWAY; n_away += 1
        else:
            if k in z['kinds']:
                z['kinds'].remove(k)
            kw.pop(k, None)
        if not kw:
            z.pop('kind_weights', None)
    added[k] = (n_home, n_away)
open(MON, 'w', encoding='utf-8', newline='').write(json.dumps(mon, ensure_ascii=False, indent=2))
open(ZON, 'w', encoding='utf-8', newline='').write(json.dumps(zon, ensure_ascii=False, indent=1))
print('zones per kind (home, away)', added)
