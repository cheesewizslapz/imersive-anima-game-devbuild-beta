#!/usr/bin/env python3
"""Canon data -> game catalogs (build-1-40, D1-canon-import, 2026-10-19).

Reads ONLY the verbatim canon copies in res://data/canon/ (made by tools/canon_import.py; their sha256 are checked
against data/canon/manifest.json first) and writes the campaign catalogs in res://data/campaign/catalog/:
  items_campaign.json      every item a player can get up to level 40, in the record shape the Inventory reads
                           (data/inventory/items.json: id, category, stack, picture, shape, colour) and, for gear,
                           the shape Gear reads (data/gear/items.json: slot, kind, picture, model, fit, loot_only)
  recipes_campaign.json    recipes of material tiers 1-5 (stations, inputs, outputs, skill and skill level)
  class_abilities.json     the 7 classes and their techniques up to class level 40 (level, cost, cooldown, targeting)
  general_skills.json      the 17 general skills (1-100) and their XP curve
  class_curve.json         class XP per level (1-100) and the class base-stat formulas
  creatures_campaign.json  canon creatures up to level 40 as data/life/monsters.json-style kind dictionaries
                           (the keys AmbientMonster.setup and its states read), plus the dungeon and wilderness
                           boss variants, the cistern lieutenant and the opening scavenger variant
  vendors_campaign.json    the R01-R03 vendors and their stock in integer copper, trainers and the riding licence
Everything here is PROVISIONAL game-side shaping of canon; the canon numbers themselves are copied, not changed.
usage:  python -I tools/canon_to_game.py
"""
import datetime, hashlib, json, math, sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CANON = ROOT / 'data' / 'canon'
OUT = ROOT / 'data' / 'campaign' / 'catalog'
REVISION = '2026-10-18-consolidated-v1'
LEVEL_CAP = 40          # the campaign build covers class levels 1-40
BAND_CAP = 5            # material band / recipe tier 5 = equip level 40 gear (EQ_05_*); R03 vendors sell bands 4-5
REGIONS = ('R01', 'R02', 'R03')   # world_level_policy bands: R01 [1,17], R02 [14,40], R03 [40,45]
GEN = 'tools/canon_to_game.py'


def C(name):
    return json.loads((CANON / (name + '.json')).read_text(encoding='utf-8'))


def verify_manifest():
    man = json.loads((CANON / 'manifest.json').read_text(encoding='utf-8'))
    if man.get('revision') != REVISION:
        sys.exit('canon_to_game: manifest revision %r != %r' % (man.get('revision'), REVISION))
    for f in man['files']:
        h = hashlib.sha256((CANON / f['file']).read_bytes()).hexdigest()
        if h != f['sha256']:
            sys.exit('canon_to_game: %s does not match the manifest; re-run tools/canon_import.py' % f['file'])
    return man


def write(name, doc):
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / name).write_text(json.dumps(doc, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')


def head(note):
    return {'note': note, 'revision': REVISION, 'generated_by': GEN, 'provisional': True,
            'generated_utc': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')}


# ---------------------------------------------------------------------------------------------------------- items
# Canon category -> the Bag's categories (scripts/inventory/inventory.gd CATEGORIES: gear, weapons, materials, keepsakes).
BAG_CATEGORY = {'weapon': 'weapons', 'armor': 'gear', 'trinket': 'gear', 'tool': 'gear',
                'personal quest object': 'keepsakes', 'living utility item': 'keepsakes', 'mount': 'keepsakes',
                'cosmetic certificate': 'keepsakes'}
# Canon category -> pickup toon shape (the shapes data/inventory/items.json already uses) and colour.
SHAPE = {}
for cats, shape, col in [
        (('fish',), 'fish', [0.40, 0.66, 0.86]),
        (('ore', 'rough gem', 'stone', 'clay', 'sand', 'metal', 'plate', 'forged blank', 'fastening', 'ceramic'), 'ore', [0.62, 0.58, 0.52]),
        (('gem', 'enhancement', 'rune', 'conductor', 'glass', 'upgrade component', 'boss claim'), 'crystal', [0.42, 0.86, 0.90]),
        (('timber', 'board', 'fuel', 'grip', 'building', 'assembly'), 'log', [0.62, 0.44, 0.26]),
        (('herb', 'produce', 'seed', 'fiber', 'extract', 'ink', 'meal', 'brew', 'care kit', 'vessel'), 'leaf', [0.45, 0.78, 0.38]),
        (('hide', 'leather', 'protein', 'cloth', 'special ammunition'), 'scale', [0.78, 0.60, 0.42]),
        (('trinket', 'personal quest object', 'living utility item', 'mount', 'cosmetic certificate'), 'trinket', [0.95, 0.80, 0.40])]:
    for c in cats:
        SHAPE[c] = (shape, col)

# Weapon form / armour piece -> v4.3 gear slot (data/gear/slots.json) and stand-in kind (scripts/character/gear.gd
# STANDIN_KINDS). PROVISIONAL: canon ch60 profession-tool slots and two-handed rules are not in v4.3 yet.
FORM_SLOT = {'LONGSWORD': ('main_hand', 'sword'), 'GREATBLADE': ('main_hand', 'sword'),
             'TWIN_BLADES': ('main_hand', 'sword'), 'GLAIVE': ('main_hand', 'staff'), 'BOW': ('main_hand', 'bow'),
             'CROSSBOW': ('main_hand', 'bow'), 'CHANNEL_STAFF': ('main_hand', 'staff'),
             'CHANNEL_FOCUS': ('main_hand', 'staff'), 'WARHAMMER': ('main_hand', 'hammer'),
             'SHIELD': ('off_hand', 'shield'), 'LIVING_FOCUS': ('main_hand', 'staff'),
             'DEVICE_BRACER': ('main_hand', 'gauntlet')}
ARMOR_SLOT = {'HEADGUARD': 'head', 'COAT': 'chest', 'GLOVES': 'hands', 'LEGGUARDS': 'legs', 'BOOTS': 'feet',
              'MANTLE': 'shoulder'}
COPY_KEYS = ['equip_level', 'material_band', 'value_copper', 'tradeable', 'source', 'use', 'effect',
             'allowed_classes', 'base_rarity', 'tier', 'base_power', 'armor', 'weapon_profile', 'combat_contribution',
             'affix_customization', 'skill_requirement', 'vendor_purchase_cap_copper', 'pvp_eligible',
             'ordinary_guard_reduction_percent', 'first_purchase_vendor', 'qualification_quest', 'collection']


def gear_slot(it):
    cat = it['category']
    if cat == 'trinket':
        return 'trinket', ''
    if cat not in ('weapon', 'armor'):
        return None
    form = (it.get('weapon_profile') or '').replace('FORM_', '')
    if cat == 'weapon':
        if form not in FORM_SLOT:
            sys.exit('canon_to_game: no slot for weapon form %r (%s)' % (form, it['id']))
        return FORM_SLOT[form]
    piece = it['id'].split('_')[-1]
    if piece not in ARMOR_SLOT:
        sys.exit('canon_to_game: no slot for armour piece %r (%s)' % (piece, it['id']))
    return ARMOR_SLOT[piece], ''


def game_item(it):
    cat = it['category']
    shape, col = SHAPE.get(cat, ('', [0.8, 0.8, 0.8]))
    rec = {'id': it['id'], 'name': it['name'], 'category': BAG_CATEGORY.get(cat, 'materials'), 'canon_category': cat,
           'stack': int(it['stack']), 'picture': '', 'shape': shape, 'colour': col}
    for k in COPY_KEYS:
        if k in it and it[k] is not None:
            rec[k] = it[k]
    gs = gear_slot(it)
    if gs:
        rec['slot'], kind = gs
        if kind:
            rec['kind'] = kind
        rec['model'] = ''
        rec['fit'] = {}
        rec['loot_only'] = True          # never part of the legacy starting kit (inventory.gd _starting_kit)
        rec['rarity_per_instance'] = True
    if cat == 'tool':
        rec['tool_family'] = it['id'].split('_', 2)[2].lower()
    return rec


def build_items(items, vendors_in, stock_in, recipes_in):
    by_id = {i['id']: i for i in items}
    keep = {i['id'] for i in items if isinstance(i.get('material_band'), int) and 1 <= i['material_band'] <= BAND_CAP}
    refs = {}

    def ref(iid, why):
        if iid:
            refs.setdefault(iid, set()).add(why)

    for r in stock_in:
        ref(r['item'], 'vendor ' + r['vendor'])
        ref(r.get('required_item'), 'vendor ' + r['vendor'])
    for r in recipes_in:
        ref(r['output'], 'recipe ' + r['id'])
        for i in r['inputs']:
            ref(i, 'recipe ' + r['id'])
    sub = C('opening_content_subset')[0]
    for i in sub['item_ids']:
        ref(i, 'opening content')
    for lo in C('opening_build_loadouts'):
        for i in lo['gear']:
            ref(i, 'starter kit ' + lo['class_id'])
        for i in lo['common_items']:
            ref(i, 'starter kit ' + lo['class_id'])
    for p in C('opening_reward_pools'):
        for i in p['item_ids']:
            ref(i, 'reward pool ' + p['id'])
    # opening quest items canon names outside the subset (opening-data scout gaps 1 and 2) and Gale's lantern (S01/S02)
    for i in ('ITEM_HOME_KEEPSAKE', 'M_HUNTING_01', 'ITEM_FIELD_LANTERN'):
        ref(i, 'opening/quest item')
    unknown = sorted(i for i in refs if i not in by_id)
    if unknown:
        sys.exit('canon_to_game: referenced ids missing from canon items: %s' % unknown)
    over = sorted(i for i in refs if isinstance(by_id[i].get('material_band'), int) and by_id[i]['material_band'] > BAND_CAP)
    if over:
        sys.exit('canon_to_game: a level-40 source references band > %d items: %s' % (BAND_CAP, over))
    keep |= set(refs)
    out = [game_item(i) for i in items if i['id'] in keep]   # canon order
    starter = {}
    for lo in C('opening_build_loadouts'):
        st = {'rarity': lo['rarity'], 'upgrade_tier': lo['upgrade_tier'], 'equip_level': lo['equip_level']}
        starter[lo['class_id']] = {
            'grant_event': lo['grant_event'], 'initial_ability': lo['initial_ability'], 'resource': lo['resource'],
            'gear': [{'id': g, 'count': 1, 'state': dict(st)} for g in lo['gear']],
            'common': [{'id': k, 'count': v, 'state': {}} for k, v in lo['common_items'].items()]}
    pools = [{'id': p['id'], 'stage': p['stage'], 'class_id': p['class_id'], 'item_ids': p['item_ids'],
              'state': {'rarity': p['rarity'], 'upgrade_tier': p['tier'], 'equip_level': p['equip_level']}}
             for p in C('opening_reward_pools')]
    doc = head('Campaign item catalog for levels 1-40: every canon item of material bands 1-%d plus every item a level-40 '
               'source names (R01-R03 vendor stock, tier 1-%d recipes, the opening subset, starter kits, reward pools, '
               'the home keepsake, Ruvashi hide and the field lantern). Same record shape as data/inventory/items.json; '
               'gear records also carry the data/gear/items.json keys (slot, kind, model, fit, loot_only). Ids are '
               'canon ids, unchanged. Rarity, upgrade tier and equip level are PER INSTANCE: they live in the bag '
               'entry\'s state ({"instance_id", "rarity", "upgrade_tier", "equip_level", "affixes"}), never in the '
               'record (a non-empty state never stacks, inventory.gd _add_raw). base_rarity is only the catalog '
               'default. picture is empty (no icons yet): pickups fall back to shape and colour. Slots for canon '
               'weapon forms are PROVISIONAL (OPEN-QUESTIONS 27 is related).' % (BAND_CAP, BAND_CAP))
    doc.update({
        'currency': 'copper',
        'instance_state_keys': ['instance_id', 'rarity', 'upgrade_tier', 'equip_level', 'affixes'],
        'rarities': C('rarity_rules'),
        'category_map': BAG_CATEGORY,
        'opening': {'item_ids': sub['item_ids'] + ['ITEM_HOME_KEEPSAKE', 'M_HUNTING_01'],
                    'starter_kits': starter, 'reward_pools': pools,
                    'kit_rule': 'Grant exactly one kit (the chosen class) at starter_pack_committed; never all seven.'},
        'counts': {'items': len(out), 'by_canon_category': dict(Counter(i['canon_category'] for i in out)),
                   'gear': sum(1 for i in out if 'slot' in i), 'band_cap': BAND_CAP},
        'items': out,
    })
    return doc, {i['id'] for i in out}


# -------------------------------------------------------------------------------------------------------- recipes
def build_recipes(recipes_in, skills):
    sk = {s['id']: s['name'] for s in skills}
    out = []
    for r in recipes_in:
        rec = {'id': r['id'], 'station': r['station'], 'station_capability': r['station_capability'],
               'skill': r['skill'], 'skill_name': sk[r['skill']], 'skill_level': r['skill_level'],
               'inputs': dict(r['inputs']), 'outputs': {r['output']: r['count']}, 'seconds': r['seconds'],
               'xp': r['xp'], 'failure_chance': r['failure_chance'], 'recipe_category': r['recipe_category'],
               'material_tier': r['material_tier'], 'queue_contract': r['queue_contract'],
               'unlock_rule': r['unlock_rule']}
        if r.get('story_requirement'):
            rec['story_requirement'] = r['story_requirement']
        out.append(rec)
    stations = {}
    for r in out:
        s = stations.setdefault(r['station'], {'id': r['station'], 'skills': set(), 'recipes': 0})
        s['skills'].add(r['skill'])
        s['recipes'] += 1
    st = [{'id': s['id'], 'skills': sorted(s['skills']), 'recipes': s['recipes']} for s in stations.values()]
    doc = head('Campaign recipes: every canon recipe of material tier 1-%d (general-skill levels 1-49; tier 5 makes the '
               'equip-level-40 EQ_05 gear). inputs and outputs are {item_id: count}; every id is in '
               'items_campaign.json. skill_level is the general-skill level (SK01-SK17, 1-100), not the class level. '
               'Queue/transaction rules: canon craft_transaction_contract.json (CRAFT_TRANSACTION_V1).' % BAND_CAP)
    doc.update({'stations': sorted(st, key=lambda s: s['id']), 'counts': {'recipes': len(out), 'stations': len(st)},
                'recipes': out})
    return doc


# ------------------------------------------------------------------------------------------------------ abilities
def build_abilities(classes):
    ab = [a for a in C('class_abilities') if a['level'] <= LEVEL_CAP]
    ex = {e['ability']: e for e in C('ability_execution_contracts')}
    tg = {t['ability_id']: t for t in C('ability_targeting')}
    res = {c['id']: c['resource'] for c in classes}
    out = []
    for a in ab:
        e = ex[a['id']]
        t = tg.get(a['id'], {})
        mode = e['targeting']['mode']
        fb = e['targeting']['default_fallback']
        if e['cost'] != a['resource_cost'] or e['cooldown_seconds'] != a['cooldown'] or e['unlock_level'] != a['level']:
            sys.exit('canon_to_game: %s execution contract disagrees with class_abilities' % a['id'])
        rec = {'id': a['id'], 'class_id': a['class_id'], 'name': a['name'], 'kind': a['kind'], 'level': a['level'],
               'resource': res[a['class_id']], 'cost': a['resource_cost'], 'cooldown_s': a['cooldown'],
               'coefficient': a['coefficient'], 'range_m': a['base_reach_m'], 'max_targets': a['max_targets'],
               'targeting': {'mode': mode, 'fallback': fb, 'selection_changes': e['targeting']['selection_changes']},
               'needs_target': mode == 'selected_hostile' or (mode == 'friendly' and fb.startswith('fail')),
               'target_shape': a['target_shape'], 'effect': a['effect'], 'combat_kind': a['combat_kind'],
               'activation_mode': a['activation_mode'], 'priming_window_s': a['priming_window_seconds'],
               'ranks': a['ranks'], 'point_cost': a['point_cost'], 'learn_rule': a['learn_rule'],
               'status_ids': e['status_ids'], 'combo_contract_ids': e['combo_contract_ids'],
               'runner': 'pending', 'icon': ''}
        if t.get('id'):
            rec['targeting_id'] = t['id']
        out.append(rec)
    cl = {}
    for c in classes:
        cl[c['id']] = {'name': c['name'], 'resource': c['resource'], 'resource_max': c['resource_max'],
                       'starting_health': c['starting_health'],
                       'abilities': [a['id'] for a in out if a['class_id'] == c['id']]}
    doc = head('Class techniques up to class level %d for all seven classes (canon class_abilities + '
               'ability_execution_contracts + ability_targeting). cost is in the class resource; cooldown_s in '
               'seconds; kind signature = granted free at level, kind tree = node available at level, learned with '
               'class points. runner: "campaign" only where a campaign runtime executes the technique; none exists '
               'yet, so every row is "pending" (the legacy data/abilities/abilities.json runner never runs these ids). '
               'Commit/validation/resolution rules: canon ability_execution_contracts.json.' % LEVEL_CAP)
    doc.update({'level_cap': LEVEL_CAP,
                'counts': {'abilities': len(out), 'per_class': dict(Counter(a['class_id'] for a in out)),
                           'runner_campaign': sum(1 for a in out if a['runner'] == 'campaign')},
                'classes': cl, 'abilities': out})
    return doc


# ---------------------------------------------------------------------------------------------------------- curves
def curve(track, formula):
    rows = sorted((r for r in C('xp_curves') if r['track'] == track), key=lambda r: r['level'])
    for r in rows[:-1]:
        if formula(r['level']) != r['to_next']:
            sys.exit('canon_to_game: %s curve formula disagrees with xp_curves at level %d' % (track, r['level']))
    return [{'level': r['level'], 'cumulative_xp': r['cumulative_xp'], 'to_next': r['to_next']} for r in rows]


def rnd(x):                       # canon round(): halves away from zero (all values here are positive)
    return int(math.floor(x + 0.5))


def build_curves(skills, recipes_out):
    gen = curve('general', lambda L: rnd(90 + 12 * L + 1.8 * L * L))
    cls = curve('class', lambda L: rnd(180 + 35 * L + 4 * L * L))
    per_skill = Counter(r['skill'] for r in recipes_out)
    sk = []
    for s in skills:
        sk.append({'id': s['id'], 'name': s['name'], 'cap': s['cap'], 'scope': s['scope'], 'station': s['station'],
                   'action': s['action'], 'available_to': s['available_to'], 'main_story_gate': s['main_story_gate'],
                   'campaign_recipes': per_skill.get(s['id'], 0)})
    g = head('The 17 general skills (SK01-SK17), each 1-100 on one shared curve. XP from level L to L+1 = '
             'round(90 + 12*L + 1.8*L*L) (canon ch01 line 17); the cumulative table (canon xp_curves.json, track '
             'general) is authoritative. General skills are independent of the class level; doing the work gives the '
             'XP, never a dialogue choice. They replace the legacy 9 AdventureSkills while a campaign is active.')
    g.update({'cap': 100, 'curve': {'formula': 'round(90 + 12*L + 1.8*L*L)', 'levels': gen}, 'skills': sk,
              'counts': {'skills': len(sk), 'levels': len(gen)}})
    c = head('Class XP per level (one class level = the overall level, 1-100). XP from level L to L+1 = '
             'round(180 + 35*L + 4*L*L) (canon ch01 line 17); the cumulative table (canon xp_curves.json, track class) '
             'is authoritative. The campaign build covers 1-%d; MQ07 tops class XP up to level 40 (cumulative %d) '
             'and never lowers it.' % (LEVEL_CAP, next(r['cumulative_xp'] for r in cls if r['level'] == LEVEL_CAP)))
    c.update({'cap': 100, 'campaign_level_cap': LEVEL_CAP, 'formula': 'round(180 + 35*L + 4*L*L)', 'levels': cls,
              'base_stats': {'max_health': '100 + 24*(L-1)', 'attack_rating': '12 + 4*(L-1)', 'resource_max': 100,
                             'source': 'canon class_level_book.json / ch01 line 35'},
              'combat_xp_rule': 'Ordinary equal-level hostile: round(to_next / 35) per meaningful participant; elite x2, '
                                'named boss x5; more than 10 levels below: x0.25; more than 10 above: at most x1.2 '
                                '(canon ch20 line 47).',
              'counts': {'levels': len(cls)}})
    return g, c


# -------------------------------------------------------------------------------------------------------- creatures
# Stand-in model and movement feel come from an existing v4.3 kind (data/life/monsters.json); every canon combat
# number (hp, damage, tell, recovery, reach) replaces the stand-in's. PROVISIONAL picks, by canon role and size.
STANDIN = {'CR001': 'mirror_boar', 'CR002': 'rift_hound', 'CR003': 'geode_golem', 'CR004': 'burrow_worm',
           'CR005': 'moss_behemoth', 'CR006': 'ember_gator', 'CR021': 'void_bear', 'CR022': 'razor_raptor',
           'ENEMY_SMUGGLER_LIEUTENANT': 'hollow_archon'}
FEEL_KEYS = ['size', 'scale', 'model_scale', 'bar_y', 'yaw_deg', 'hit_radius', 'notice_m', 'lose_m', 'roar_s',
             'speed_walk', 'speed_chase', 'cone_deg', 'knockback', 'stagger', 'stagger_s', 'tint', 'tint_any',
             'hover_m', 'hover_attack_m', 'anim_speeds', 'head_beast']


def base_hp(L):
    return 100 + 24 * (L - 1)


def base_attack(L):
    return 12 + 4 * (L - 1)


def kind_from(standin_kinds, key, name, canon_id, level, hmul, amul, moves, extra):
    sk = standin_kinds[STANDIN.get(canon_id, 'mirror_boar')] if canon_id in STANDIN else standin_kinds['mirror_boar']
    model = sk['models'][0]
    if not (ROOT / model.replace('res://', '')).is_file():
        sys.exit('canon_to_game: stand-in model missing: %s' % model)
    k = {'name': name, 'canon_id': canon_id, 'models': [model], 'temper': 'territorial', 'rings': [], 'biomes': [],
         'weight': 0, 'level': level, 'level_band': [level, level]}
    for f in FEEL_KEYS:
        if f in sk:
            k[f] = sk[f]
    mv = []
    for m in moves:
        mv.append({'id': m['id'], 'name': m['name'], 'tell_s': m['tell'], 'active_s': m.get('active'),
                   'recover_s': m['recover'], 'coefficient': m['coef'], 'reach_m': m.get('reach'),
                   'damage': round(base_attack(level) * amul * m['coef'], 1), 'warning': m.get('warning', ''),
                   'counter': m.get('counter', '')})
    first = next(m for m in mv if m['coefficient'] > 0)
    k.update({'hp': rnd(base_hp(level) * hmul), 'health_multiplier': hmul, 'attack_multiplier': amul,
              'damage': first['damage'], 'windup_s': first['tell_s'], 'recover_s': first['recover_s'],
              'reach_m': first['reach_m'] if first['reach_m'] is not None else 3.0,
              'flee_below': 0.0, 'flee_s': 0, 'chase_leash_m': 20.0, 'respawn_s': 300, 'moves': mv,
              'drop_table': '', 'standin': {'kind': STANDIN.get(canon_id, 'mirror_boar'), 'model': model,
                                            'label': 'STAND-IN: ' + name, 'accepted': False}})
    k.update(extra)
    return key, k


def build_creatures():
    standin_kinds = json.loads((ROOT / 'data' / 'life' / 'monsters.json').read_text(encoding='utf-8'))['kinds']
    cr = [c for c in C('creatures') if c['level'] <= LEVEL_CAP and c['region'] in REGIONS]
    atk = {}
    for a in C('creature_attacks'):
        atk.setdefault(a['creature'], []).append(a)
    habitats = Counter(h['creature'] for h in C('habitat_plan'))
    wb = {w['creature']: w for w in C('wilderness_bosses')}
    dg = {d['id']: d for d in C('dungeons')}
    kinds = {}

    def canon_moves(cid):
        return [{'id': a['id'], 'name': a['name'], 'tell': a['tell_seconds'], 'active': a['active_seconds'],
                 'recover': a['recovery_seconds'], 'coef': a['damage_coefficient'], 'reach': a['reach_m'],
                 'warning': a['warning'], 'counter': a['counter']} for a in sorted(atk[cid], key=lambda a: a['id'])]

    for c in cr:
        if len(atk.get(c['id'], [])) != 3:
            sys.exit('canon_to_game: %s does not have 3 attacks' % c['id'])
        key = '%s_%s' % (c['id'].lower(), c['name'].lower())
        k, v = kind_from(standin_kinds, key, c['name'], c['id'], c['level'], c['health_multiplier'],
                         c['attack_multiplier'], canon_moves(c['id']),
                         {'region': c['region'], 'role': c['role'], 'tell': c['tell'], 'counter': c['counter'],
                          'material_band': c['material_band'], 'retreat_rule': c['retreat'], 'loot_rule': c['loot'],
                          'habitat_cells': habitats.get(c['id'], 0), 'pack_size': [3, 5], 'variant': 'species'})
        kinds[k] = v
    # Dungeon bosses (PROVISIONAL; canon disagrees for CR003/CR004: dungeons.json 12/1.4 vs creatures.json 8/1.2).
    # Canon audit 2026-10-20: follow data/campaign/dungeon_encounters.json, the runtime source: boss level = catalog
    # level clamped to [ordinary level, band top]; species row multipliers when that row is boss-class (> 2), else
    # the dungeon multipliers (D13).
    for did in ('D13', 'D01', 'D02'):
        d = dg[did]
        c = next(x for x in cr if x['id'] == d['boss_creature'])
        lo = (d['levels'][0] + d['levels'][1]) // 2
        L = min(max(c['level'], lo), d['levels'][1])
        hm, am = ((c['health_multiplier'], c['attack_multiplier']) if c['health_multiplier'] > 2
                  else (d['boss_health_multiplier'], d['boss_damage_multiplier']))
        name = d.get('boss_name') or c['name']
        k, v = kind_from(standin_kinds, '%s_boss_%s' % (did.lower(), c['name'].lower()), name, c['id'], L,
                         hm, am, canon_moves(c['id']),
                         {'region': d.get('region', c['region']), 'dungeon': did, 'variant': 'dungeon_boss',
                          'boss_phases': d['boss_phases'], 'drop_table': 'LOOT_' + did, 'respawn_s': 0,
                          'scale': round(float(standin_kinds[STANDIN[c['id']]].get('scale', 1.0)) * 1.4, 2),
                          'model_scale': {m: round(float(s) * 1.4, 3) for m, s in
                                          standin_kinds[STANDIN[c['id']]].get('model_scale', {}).items()},
                          'hit_radius': round(float(standin_kinds[STANDIN[c['id']]].get('hit_radius', 1.5)) * 1.4, 2)})
        kinds[k] = v
    d3 = dg['D03']
    lt = next(a for a in C('special_encounter_actors') if a['id'] == d3.get('boss_actor', 'ENEMY_SMUGGLER_LIEUTENANT'))
    mv = [{'id': 'LIEUTENANT_MOVE%d' % (i + 1), 'name': m['name'], 'tell': m['tell'], 'recover': m['recovery'],
           'coef': m['power'], 'reach': None, 'counter': m['counter']} for i, m in enumerate(lt['moves'])]
    k, v = kind_from(standin_kinds, 'd03_boss_lieutenant', lt['name'], lt['id'], d3['levels'][1],
                     d3['boss_health_multiplier'], d3['boss_damage_multiplier'], mv,
                     {'region': 'R02', 'dungeon': 'D03', 'variant': 'dungeon_boss', 'humanoid': True,
                      'temper': 'aggressive', 'surrender_below': 0.10, 'surrender_rule': lt['surrender'],
                      'motive': lt['motive'], 'drop_table': 'LOOT_D03', 'respawn_s': 0})
    kinds[k] = v
    for cid, w in sorted(wb.items()):
        c = next((x for x in cr if x['id'] == cid), None)
        if c is None:
            continue
        k, v = kind_from(standin_kinds, '%s_%s' % (w['id'].lower(), c['name'].lower()), w['name'], cid, c['level'],
                         c['health_multiplier'], c['attack_multiplier'], canon_moves(cid),
                         {'region': c['region'], 'variant': 'wilderness_boss', 'wilderness_id': w['id'],
                          'warning': w['warning'], 'response': w['response'], 'respawn_s': int(w['respawn_minutes']) * 60,
                          'spawn_safety': w['spawn_safety'], 'drop_table': 'LOOT_' + w['id']})
        kinds[k] = v
    enc = next(e for e in C('opening_build_encounters') if e['id'] == 'OPEN_ENCOUNTER_SCAVENGERS')
    c1 = next(x for x in cr if x['id'] == enc['species'])
    k, v = kind_from(standin_kinds, 'cr001_open_scavenger', 'Roadside ' + c1['name'], c1['id'], enc['level'], 0.60, 1.0,
                     [{'id': 'OPEN_SCAVENGER_LUNGE', 'name': 'Lunge', 'tell': enc['tell_seconds'], 'recover': 1.2,
                       'coef': 1.0, 'reach': 2.0, 'counter': 'Move aside, defend or use a valid learned technique.'}],
                     {'region': 'R01', 'variant': 'opening_encounter', 'encounter': enc['id'],
                      'damage': enc['basic_hit_damage'], 'attack_interval_s': enc['attack_interval_seconds'],
                      'retreat_below': 0.20, 'respawn_s': 0, 'individual_ids': enc['individual_ids'],
                      'waves': enc['waves']})
    v['moves'][0]['damage'] = enc['basic_hit_damage']
    if v['hp'] != 89:
        sys.exit('canon_to_game: opening scavenger hp %d != canon 89' % v['hp'])
    kinds[k] = v
    doc = head('Canon creatures up to level %d (regions R01-R03) as data/life/monsters.json-style kind dictionaries: '
               'the keys AmbientMonster.setup and its states read (hp, damage, windup_s, recover_s, reach_m, notice_m, '
               'lose_m, speed_*, temper, level_band, models, model_scale, bar_y, respawn_s, chase_leash_m ...). '
               'Canon numbers: hp = round((100+24*(L-1)) * health_multiplier); move damage = (12+4*(L-1)) * '
               'attack_multiplier * damage_coefficient; windup_s/recover_s/reach_m = the first damaging move; all '
               'three canon moves are in "moves". Movement feel, size and the model come from an existing v4.3 kind '
               '("standin"): every model is a STAND-IN (accepted false) until canon creature art exists. weight 0, '
               'rings [] and biomes [] keep the legacy ambient spawner from ever picking these; the campaign encounter '
               'director spawns them. drop_table names a canon loot_tables id (LOOT_*) that data/economy/drops.json '
               'does not have yet; "" = ordinary enemy rates (no canon numbers).' % LEVEL_CAP)
    species = [x for x in kinds.values() if x['variant'] == 'species']
    doc.update({'level_cap': LEVEL_CAP, 'regions': list(REGIONS),
                'counts': {'kinds': len(kinds), 'species': len(species),
                           'by_variant': dict(Counter(x['variant'] for x in kinds.values()))},
                'kinds': kinds})
    return doc


# ---------------------------------------------------------------------------------------------------------- vendors
def build_vendors(vendors_in, stock_in):
    shop = {s['vendor']: s for s in C('shop_experiences')}
    vs = {}
    for v in vendors_in:
        rows = []
        for r in (x for x in stock_in if x['vendor'] == v['id']):
            if not isinstance(r['price_copper'], int) or r['price_copper'] < 0:
                sys.exit('canon_to_game: non-integer copper price on %s' % r['id'])
            row = {'id': r['id'], 'item': r['item'], 'price': r['price_copper'], 'price_copper': r['price_copper'],
                   'stock': r['stock'], 'requirement': r['requirement']}
            if r.get('required_item'):
                row['required_item'] = r['required_item']
                row['required_count'] = r['required_count']
            if r.get('acquisition_rule'):
                row['acquisition_rule'] = r['acquisition_rule']
            rows.append(row)
        s = shop.get(v['id'], {})
        vs[v['id']] = {'name': v['name'], 'actor': v['actor'], 'region': v['region'], 'stock_group': v['stock_group'],
                       'bands': v['bands'], 'sell_rate': v['buy_rate'],
                       'canon_rates': {'buy_rate': v['buy_rate'], 'sell_rate': v['sell_rate']},
                       'buyback_slots': v['buyback_slots'], 'buyback_minutes': v['buyback_minutes'],
                       'greeting': s.get('greeting', ''), 'display': s.get('display', ''), 'stock': rows}
    trainers = [{'id': t['id'], 'actor': t['actor'], 'class_name': t['class_name'], 'region': t['location'],
                 'fee_gold': t['fee_gold'], 'fee_copper': '(20 + 2*L) * 10000', 'retains_level': t['retains_level'],
                 'refund': t['refund'], 'loan_weapon': t['loan_weapon']} for t in C('class_trainers')]
    lic = [{'id': x['id'], 'name': x['name'], 'overall_level': x['overall_level'], 'trainer': x['trainer'],
            'price_copper': int(x['cost_gold']) * 10000, 'effect': x['effect'], 'price_status': x['price_status']}
           for x in C('licenses') if x['overall_level'] <= LEVEL_CAP]
    doc = head('Vendors of regions R01-R03 (levels 1-40) and their full canon stock, prices in integer copper '
               '(100 copper = 1 silver, 100 silver = 1 gold; 12000 copper shows as "1 gold 20 silver"). Shape follows '
               'data/economy/vendors.json ({vendors: {id: {name, sell_rate, stock: [{item, price}]}}}) with canon '
               'extras; price = price_copper. sell_rate here keeps the vendors.gd meaning (what the vendor pays: '
               'floor(item value_copper * sell_rate)), which is canon buy_rate 0.25; canon_rates keeps both canon '
               'names. Rounding: buyer totals round up, vendor proceeds round down (canon COMMERCE_FRACTION). '
               'Claim exchanges cost 0 copper plus required_item. Trainers (R03) and riding licences are services.')
    doc.update({'currency': 'copper', 'copper_per_silver': 100, 'silver_per_gold': 100, 'vendors': vs,
                'trainers': trainers, 'licences': lic,
                'commerce_rules': [r['id'] for r in C('commerce_rules')],
                'counts': {'vendors': len(vs), 'stock_rows': sum(len(v['stock']) for v in vs.values()),
                           'trainers': len(trainers), 'licences': len(lic)}})
    return doc


def main():
    verify_manifest()
    items = C('items')
    skills = C('skills')
    classes = C('classes')
    vendors_in = [v for v in C('vendors') if v['region'] in REGIONS]
    vid = {v['id'] for v in vendors_in}
    stock_in = [r for r in C('vendor_stock') if r['vendor'] in vid]
    recipes_in = [r for r in C('recipes') if r['material_tier'] <= BAND_CAP]
    items_doc, item_ids = build_items(items, vendors_in, stock_in, recipes_in)
    recipes_doc = build_recipes(recipes_in, skills)
    for r in recipes_doc['recipes']:
        for i in list(r['inputs']) + list(r['outputs']):
            if i not in item_ids:
                sys.exit('canon_to_game: recipe %s uses %s, not in items' % (r['id'], i))
    gen_doc, cls_doc = build_curves(skills, recipes_doc['recipes'])
    docs = {'items_campaign.json': items_doc, 'recipes_campaign.json': recipes_doc,
            'class_abilities.json': build_abilities(classes), 'general_skills.json': gen_doc,
            'class_curve.json': cls_doc, 'creatures_campaign.json': build_creatures(),
            'vendors_campaign.json': build_vendors(vendors_in, stock_in)}
    for name, doc in docs.items():
        if name == 'class_curve.json':
            # B0-data (2026-10-20): one class curve. data/campaign/class_curve.json is authoritative (AdventureSkills);
            # the catalog path is a byte-identical mirror while tests/campaign/test_canon_data.gd still reads it.
            import importlib.util
            spec = importlib.util.spec_from_file_location('sync_class_curve', ROOT / 'tools' / 'campaign' / 'sync_class_curve.py')
            mod = importlib.util.module_from_spec(spec)
            spec.loader.exec_module(mod)
            doc = mod.write_both(doc)
        else:
            write(name, doc)
        print('canon_to_game: %-24s %s' % (name, json.dumps(doc.get('counts', {}))[:160]))
    return 0


if __name__ == '__main__':
    sys.exit(main())
