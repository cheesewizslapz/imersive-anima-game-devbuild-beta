"""Generate res://data/campaign/stage_scripts_main.json from canon + our provisional choices.
Usage: python -I tools/campaign/gen_main_stages.py [--check] [<canon data dir> [<out json>]]
  defaults: res://data/canon and res://data/campaign/stage_scripts_main.json (this project).
Moved out of the session scratchpad (gen_main.py, task D2) by build-1-40 B0-data (2026-10-20).
"""
import json, sys
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
CHECK = '--check' in sys.argv[1:]   # --check: rebuild in memory, compare with the file, write nothing
sys.argv = [x for x in sys.argv if x != '--check']
CANON = Path(sys.argv[1]) if len(sys.argv) > 1 else _ROOT / 'data' / 'canon'
OUT = Path(sys.argv[2]) if len(sys.argv) > 2 else _ROOT / 'data' / 'campaign' / 'stage_scripts_main.json'
def L(n): return json.loads((CANON / (n + '.json')).read_text(encoding='utf-8'))

MQ = {q['id']: q for q in L('main_quests')}
STAGES = {s['id']: s for s in L('main_quest_stages')}
BEATS = L('opening_build_beats')
REWARDS = {r['stage']: r for r in L('opening_build_rewards')}
RSTAGES = {s['id']: s for s in L('riding_quest_stages')}
RQ = {q['id']: q for q in L('riding_quests')}

records = []
prov_ids = {}

def P(id_, kind, note, spec=None):
    d = {'kind': kind, 'note': note}
    if spec is not None: d['spec'] = spec
    prov_ids[id_] = d

def obj(type_, targets=(), count=1, site=None, radius=4.0, options=None):
    o = {'type': type_, 'targets': list(targets), 'count': count, 'site_id': site, 'radius_m': float(radius)}
    if options: o['options'] = list(options)
    return o

def grants(xp=0, cu=0, items=(), skill=(), flags=(), equip=None, loadout=None):
    g = {'class_xp': xp, 'copper': cu, 'items': list(items), 'skill_xp': list(skill), 'flags': list(flags)}
    if equip: g['equipment_choice'] = equip
    if loadout: g['loadout'] = loadout
    return g

def rec(id_, quest, stage, completes, title, text, objective, giver, turn_in, requires, g,
        dialogue=None, encounter=None, band=None, urgency=None, prov=False, note='', source='', canon_giver=None):
    r = {'id': id_, 'quest': quest, 'stage': stage, 'order': 0, 'completes_stage': completes, 'title': title,
         'text': text, 'objective': objective, 'giver': giver}
    if canon_giver: r['canon_giver'] = canon_giver
    r.update({'turn_in': turn_in, 'requires': list(requires), 'grants': g, 'dialogue_ref': dialogue,
              'encounter_ref': encounter, 'level_band': band, 'urgency': urgency,
              'provisional': prov, 'provisional_notes': note if prov else '', 'source': source})
    records.append(r)
    return r

# ---------------- MQ01 / MQ02: the 17 opening beats ----------------
BEAT_OBJ = {
 'OPEN01': (obj('talk', ['ROLE_PARENT_A', 'ROLE_PARENT_B', 'ROLE_BROTHER', 'ROLE_SISTER'], 1, 'OPEN_HOME_TABLE', 4), None, False, ''),
 'OPEN02': (obj('interact', ['OPEN_PACK'], 1, 'OPEN_PACK', 3), None, False, ''),
 'OPEN03': (obj('choose', ['OPEN_KEEPSAKE_SHELF'], 1, 'OPEN_KEEPSAKE_SHELF', 3, ['letter', 'tool', 'token', 'none']), 'ROLE_SISTER', False, ''),
 'OPEN04': (obj('goto', ['OPEN_HOME_GATE'], 1, 'OPEN_HOME_GATE', 2), None, False, ''),
 'OPEN05': (obj('interact', ['OPEN_CAMP_WATER', 'OPEN_CAMP_SHELTER'], 2, 'SITE_OPEN_TRAIL', 3), None, False, ''),
 'OPEN06': (obj('choose', ['OPEN_CAMP_SUPPLIES', 'OPEN_CAMP_FIRE'], 1, 'SITE_OPEN_CAMP', 3, ['supplied', 'cooked', 'cache']), None, False, ''),
 'OPEN07': (obj('rest', ['OPEN_CAMP_FIRE'], 1, 'OPEN_CAMP_FIRE', 3), None, False, ''),
 'OPEN08': (obj('survive', ['OPEN_CLASH_SAFE'], 1, 'OPEN_CLASH_SAFE', 2), None, False, ''),
 'OPEN09': (obj('interact', ['OPEN_CAMP_SUPPLIES'], 1, 'SITE_OPEN_CAMP', 3), None, True,
            'Canon has no marker for the damaged-camp inspection; the owned pack at OPEN_CAMP_SUPPLIES is inferred.'),
 'OPEN10': (obj('talk', ['NPC001'], 1, 'OPEN_BARTLE', 4), 'NPC001', False, ''),
 'OPEN11': (obj('kill', ['CR001'], 3, 'SITE_OPEN_ROAD', 20), 'NPC001', False, ''),
 'OPEN12': (obj('collect', ['OPEN_CARGO_A', 'OPEN_CARGO_B', 'OPEN_CARGO_C'], 3, 'SITE_OPEN_ROAD', 3), 'NPC001', False, ''),
 'OPEN13': (obj('choose', ['NPC001'], 1, 'OPEN_WAGON', 4, ['lamps', 'food', 'fittings']), 'NPC001', False, ''),
 'OPEN14': (obj('escort', ['OPEN_WAGON'], 1, 'OPEN_WAGON_BAY_B', 6), 'NPC001', False, ''),
 'OPEN15': (obj('goto', [], 1, 'SITE_OPEN_TOWN', 25), None, True,
            'Canon gives no coordinates for the trading-yard arrival volume; a 25 m radius around SITE_OPEN_TOWN is our default.'),
 'OPEN16': (obj('talk', ['NPC003', 'NPC004'], 2, 'SITE_OPEN_TOWN', 4), 'NPC004', False, ''),
 'OPEN17': (obj('rest', ['OPEN_INN_BED'], 1, 'OPEN_INN_BED', 3), 'NPC323', False, ''),
}
BEAT_ENC = {'OPEN08': 'OPEN_ENCOUNTER_CLASH', 'OPEN11': 'OPEN_ENCOUNTER_SCAVENGERS'}
for b in BEATS:
    q = MQ[b['quest']]; st = STAGES[b['stage']]
    o, turn_in, prov, note = BEAT_OBJ[b['id']]
    xp = cu = 0; equip = None
    if b['completes_stage']:
        rw = REWARDS[b['stage']]
        xp, cu = rw['class_xp'], rw['currency_copper']
        if rw['equipment_choice_rarity']:
            equip = {'rarity': rw['equipment_choice_rarity'], 'equip_level': 1,
                     'pool': 'OPEN_GEAR_%s_{class}' % b['quest']}
    items = []
    if b['id'] == 'OPEN03':
        items = [{'id': 'ITEM_HOME_KEEPSAKE', 'qty': 1, 'when': 'choice!=none'}]
    giver = 'ROLE_PARENT_A' if b['quest'] == 'MQ01' else q['giver']
    src = 'opening_build_beats.json#%s; main_quest_stages.json#%s; opening_scenes.json#%s' % (b['id'], b['stage'], b['source_scene'])
    if b['completes_stage']: src += '; opening_build_rewards.json#OPEN_XP_%s' % b['stage']
    if b['id'] in BEAT_ENC: src += '; opening_build_encounters.json#' + BEAT_ENC[b['id']]
    rec(b['id'], b['quest'], b['stage'], b['completes_stage'], b['name'], st['objective'], o, giver, turn_in,
        b['requires_all'], grants(xp, cu, items, (), b['grants_flags'], equip,
                                  'OPEN_LOADOUT_{class}' if b['id'] == 'OPEN02' else None),
        dialogue=b['id'], encounter=BEAT_ENC.get(b['id']), band=q['levels'], urgency=st['urgency'],
        prov=prov, note=note, source=src, canon_giver='NPC251' if b['quest'] == 'MQ01' else None)

# ---------------- MQ03 - MQ08 ----------------
# per-stage XP weights (provisional split of the canon quest budget; copper on the payment stage)
WEIGHTS = {
 'MQ03': [1.4, 0.8, 1.2, 1.2, 0.8, 1.6],
 'MQ04': [0.8, 1.0, 1.6, 1.0, 1.2, 1.4],
 'MQ05': [1.0, 1.4, 2.0, 1.0, 1.6, 1.4],
 'MQ06': [0.9, 0.9, 1.6, 1.4, 2.0, 1.4],
 'MQ07': [1.0, 0.8, 0.8, 1.2, 1.0, 1.2],
 'MQ08': [0.8, 1.2, 1.0, 0.9, 1.8, 1.5],
}
PAY_STAGE = {'MQ03': 'MQ03_06', 'MQ04': 'MQ04_06', 'MQ05': 'MQ05_06', 'MQ06': 'MQ06_06', 'MQ07': 'MQ07_04', 'MQ08': 'MQ08_06'}
EQ_BAND = {'MQ03': ('EQ_02', 10), 'MQ04': ('EQ_03', 20), 'MQ05': ('EQ_04', 30), 'MQ06': ('EQ_04', 30),
           'MQ07': ('EQ_05', 40), 'MQ08': ('EQ_05', 40)}

def split(total, weights):
    raw = [total * w / sum(weights) for w in weights]
    base = [int(x) for x in raw]
    rem = total - sum(base)
    order = sorted(range(len(raw)), key=lambda i: -(raw[i] - base[i]))
    for i in order[:rem]: base[i] += 1
    assert sum(base) == total
    return base

# Provisional ids (declared once)
P('ENC_MQ03_01_OUTER_EDGE', 'encounter', 'OPN06 "unfamiliar creature" on the outer undergrowth; canon names no species. R01 band [10,17] has only CR001 Ruvashi.',
  {'creature': 'CR001', 'count': 1, 'level': 10, 'site_id': 'P01', 'retreat_at': 0.2})
P('OBJ_MQ03_SHELTER_JOINT_A', 'object', 'Jory\'s version of the shelter joint under visible load (MQ03_03).')
P('OBJ_MQ03_SHELTER_JOINT_B', 'object', 'Ketta\'s version of the shelter joint under visible load (MQ03_03).')
P('OBJ_MQ03_IVEN_ACCOUNT', 'object', 'Iven\'s written account beside the family\'s dates on the gathering table (MQ03_06, OPN09).')
P('OBJ_MQ04_WARNING_STONE', 'object', 'Warning stone compared with the route map (MQ04_02); no canon prop or position.')
P('ENC_MQ04_03_PACK', 'encounter', 'MQ04_03 "territorial pack"; canon names no species. CR002 Varesh is the R02 pack hunter at level 20.',
  {'creature': 'CR002', 'count': 3, 'level': 20, 'site_id': 'D01', 'retreat_at': None})
P('OBJ_MQ04_ABANDONED_TOOLS', 'object', 'Abandoned tools and removed recovery equipment at the outer camp (MQ04_04, OPN13).')
P('ENC_D02_WORK_SPINE', 'encounter', 'D02 "hostile scavengers" (minor_threats); canon names no species. CR001 is the native scavenger family (D13, opening).',
  {'creature': 'CR001', 'count': 4, 'level': 26, 'site_id': 'D02', 'room': 'D02_ROOM02', 'retreat_at': 0.2})
P('HUM_IVEN_ENFORCER', 'humanoid', 'Iven\'s paid enforcers (MQ06_03); canon has no stat row. Stats: res://data/campaign/humanoid_enemies.json (PROVISIONAL).')
P('ENC_MQ06_03_ENFORCERS', 'encounter', 'Enforcers on the depot work approach; genuine surrender accepted (ch32).',
  {'humanoid': 'HUM_IVEN_ENFORCER', 'count': 4, 'level': 33, 'site_id': 'D02', 'surrender_at': 0.1})
P('OBJ_MQ06_FIRE_A', 'object', 'Fire point in the depot records and stores (MQ06_04).')
P('OBJ_MQ06_FIRE_B', 'object', 'Fire point in the depot records and stores (MQ06_04).')
P('OBJ_MQ06_FIRE_C', 'object', 'Fire point in the depot records and stores (MQ06_04).')
P('ENC_MQ06_05_VHAROK', 'encounter', 'Vharok drive-off: ch24 says it retreats at a threshold rather than leaving a trophy corpse; retreat_at is our default.',
  {'creature': 'CR005', 'count': 1, 'level': 40, 'site_id': 'D02', 'retreat_at': 0.3})
P('ENC_D04_WORK_REACH', 'encounter', 'MQ08_05 territorial scavenger = CR006 Zhessik (heat-adapted scavenger, D04 minor threat, room D04_ROOM02).',
  {'creature': 'CR006', 'count': 1, 'level': 42, 'site_id': 'D04', 'room': 'D04_ROOM02', 'retreat_at': None})
P('OBJ_D04_ROCKFALL', 'object', 'Rockfall diversion at the Steamcut outlet (MQ08_06, D04_ROOM03).')
P('OBJ_D04_OUTLET_GAUGE', 'object', 'Downstream temperature check point (MQ08_06, D04_ROOM03).')
P('OBJ_QRIDE_PRACTICE_CROSSING', 'marker', 'Marked crossing on the stable practice path (QRIDE01_S03).')
P('OBJ_QRIDE_STABLE_DELIVERY', 'object', 'Small stable delivery parcel (QRIDE01_S04).')

U_SAFE = 'local safe pause'
# (id, stage, completes, title, objective, turn_in, extra_requires, extra_flags, dialogue, encounter, prov, note, extra_source)
MAIN = [
 # MQ03 A Place at the Table [10,17] Elda
 ('MQ03_01_A', 'MQ03_01', False, 'The escaped animal', obj('kill', ['CR001'], 1, 'P01', 40), 'NPC001', [], ['market_animal_returned'],
  'OPN06', 'ENC_MQ03_01_OUTER_EDGE', True, 'Stage split into steps; the outer-edge creature species and count are ours.', 'opening_scenes.json#OPN06; opening_objects.json#OP_OBJ04'),
 ('MQ03_01_B', 'MQ03_01', False, 'Scattered deliveries', obj('deliver', ['OP_OBJ03'], 3, 'SITE_OPEN_TOWN', 60), None, [], ['market_parcels_returned', 'quarry_lead_heard'],
  'OPN06', None, True, 'Three parcels is our count; recipients are town stand-ins until NPC placement exists.', 'opening_objects.json#OP_OBJ03; opening_objects.json#OP_OBJ05'),
 ('MQ03_01_C', 'MQ03_01', True, 'Help Elda prepare', obj('talk', ['NPC004'], 1, 'SET01_BLOCK01', 4), 'NPC004', [], [],
  'DIA_MQ03', None, True, 'Elda at the gathering green is our placement (settlement_blocks SET01_BLOCK01).', 'settlement_blocks.json#SET01_BLOCK01'),
 ('MQ03_02', 'MQ03_02', True, 'Jory and Ketta', obj('talk', ['NPC002', 'NPC003'], 2, 'SET01_BLOCK01', 4), None, [], [],
  'OPN08', None, False, '', 'opening_scenes.json#OPN08'),
 ('MQ03_03', 'MQ03_03', True, 'Test the joints', obj('interact', ['OBJ_MQ03_SHELTER_JOINT_A', 'OBJ_MQ03_SHELTER_JOINT_B'], 2, 'SET01_BLOCK01', 3), 'NPC004', [], [],
  'OPN08', None, True, 'The two test parts are new props.', 'opening_scenes.json#OPN08'),
 ('MQ03_04', 'MQ03_04', True, 'Gathering supplies', obj('choose', ['C01', 'SET01_BLOCK05'], 1, 'SET01_BLOCK05', 6, ['paid_excursion', 'public_supplies']), 'NPC004', [], ['gathering_prepared'],
  'OPN08', None, True, 'Paid excursion = local contract C01; public supplies = public kitchen block; the pairing is ours.', 'local_contracts.json#C01; settlement_blocks.json#SET01_BLOCK05; opening_scenes.json#OPN08'),
 ('MQ03_05', 'MQ03_05', True, 'The kept place', obj('talk', ['NPC203'], 1, 'SET01_BLOCK01', 4), None, [], [],
  'OPN09', None, False, '', 'opening_scenes.json#OPN09'),
 ('MQ03_06_A', 'MQ03_06', False, 'Iven\'s account', obj('interact', ['OBJ_MQ03_IVEN_ACCOUNT'], 1, 'SET01_BLOCK01', 3), None, [], [],
  'OPN09', None, True, 'Stage split; Iven\'s account is a new prop.', 'opening_scenes.json#OPN09'),
 ('MQ03_06_B', 'MQ03_06', True, 'A careful inquiry', obj('talk', ['NPC004'], 1, 'SET01_BLOCK01', 4), 'NPC004', [], ['crew_inquiry_accepted'],
  'DIA_MQ03', None, False, '', 'opening_scenes.json#OPN09; main_conversations.json#DIA_MQ03'),
 # MQ04 Beyond the Warning Stones [17,24] Ketta
 ('MQ04_01', 'MQ04_01', True, 'Plan the outing', obj('talk', ['NPC003'], 1, 'SET01_BLOCK04', 4), 'NPC003', [], [],
  'DIA_MQ04', None, True, 'Ketta at her workshop block is our placement.', 'main_conversations.json#DIA_MQ04; settlement_blocks.json#SET01_BLOCK04'),
 ('MQ04_02', 'MQ04_02', True, 'The warning stone', obj('interact', ['OBJ_MQ04_WARNING_STONE'], 1, 'D01', 60), None, [], [],
  None, None, True, 'Canon anchors this at D01 although ch32 keeps Lantern Quarry separate (open question); surface approach, not inside D01.', 'quest_placement_bindings.json#MQ04_02'),
 ('MQ04_03', 'MQ04_03', True, 'Territorial pack', obj('kill', ['CR002'], 3, 'D01', 60), None, [], [],
  None, 'ENC_MQ04_03_PACK', True, 'Pack species and size are ours; anchor as MQ04_02.', 'quest_placement_bindings.json#MQ04_03; creatures.json#CR002'),
 ('MQ04_04', 'MQ04_04', True, 'The outer camp', obj('interact', ['OBJ_MQ04_ABANDONED_TOOLS'], 1, 'SET02_BLOCK02', 8), 'NPC003', [], [],
  'OPN13', None, True, 'Outer camp placed at the public waystation block; the tools prop is new.', 'opening_scenes.json#OPN13; settlement_blocks.json#SET02_BLOCK02'),
 ('MQ04_05', 'MQ04_05', True, 'Fastened from outside', obj('interact', ['OP_OBJ11'], 1, 'SET02_BLOCK05', 4), 'NPC003', [], ['rescue_route_known'],
  'OPN13', None, False, '', 'opening_objects.json#OP_OBJ11; opening_scenes.json#OPN13; settlement_blocks.json#SET02_BLOCK05'),
 ('MQ04_06', 'MQ04_06', True, 'Send for the rescue', obj('talk', ['NPC003'], 1, 'SET02_BLOCK03', 4), 'NPC003', [], ['rescue_support_dispatched'],
  'OPN13', None, True, 'Reporting to Ketta at the rescue dispatch shelter is our placement (ch32 line 128 expedition runner).', 'opening_objects.json#OP_OBJ12; settlement_blocks.json#SET02_BLOCK03'),
 # MQ05 Beneath the Watchtower [24,31] (canon giver Nell, provisional Ketta)
 ('MQ05_01', 'MQ05_01', True, 'A stable threshold', obj('dungeon', ['D02_ROOM01'], 1, 'D02', 10), None, [], [],
  'DIA_MQ05', 'D02', False, '', 'dungeon_rooms.json#D02_ROOM01; dungeons.json#D02'),
 ('MQ05_02', 'MQ05_02', True, 'The work passages', obj('kill', ['CR001'], 4, 'D02', 30), None, [], [],
  None, 'ENC_D02_WORK_SPINE', True, 'Scavenger species and count are ours.', 'dungeon_rooms.json#D02_ROOM02; dungeons.json#D02'),
 ('MQ05_03', 'MQ05_03', True, 'Oruveth', obj('kill', ['CR004'], 1, 'D02', 30), None, [], [],
  'OPN14', 'D02', False, '', 'dungeons.json#D02; dungeon_rooms.json#D02_ROOM03; creatures.json#CR004'),
 ('MQ05_04', 'MQ05_04', True, 'Nell\'s refuge', obj('talk', ['NPC007'], 1, 'D02', 30), 'NPC007', [], ['nell_refuge_reached'],
  'OPN14', None, False, '', 'opening_scenes.json#OPN14; opening_objects.json#OP_OBJ13; dungeon_rooms.json#D02_ROOM03'),
 ('MQ05_05', 'MQ05_05', True, 'The escape ramp', obj('survive', ['D02_ROOM04'], 1, 'D02', 30), 'NPC007', [], [],
  'OPN15', 'D02', True, 'Hold duration and pressure on the escape ramp are not typed in canon.', 'dungeon_rooms.json#D02_ROOM04; opening_scenes.json#OPN15'),
 ('MQ05_06', 'MQ05_06', True, 'Home to their families', obj('talk', ['NPC203'], 1, 'SET02_BLOCK05', 6), 'NPC203', [], ['crew_rescued'],
  'OPN15', None, False, '', 'opening_scenes.json#OPN15'),
 # MQ06 The Last Lantern [31,38] Elda
 ('MQ06_01', 'MQ06_01', True, 'Revoke the contract', obj('interact', ['OP_OBJ14'], 1, 'SET01_BLOCK02', 3), 'NPC004', [], ['iven_contract_revoked'],
  'OPN16', None, False, '', 'opening_scenes.json#OPN16; opening_objects.json#OP_OBJ14; settlement_blocks.json#SET01_BLOCK02'),
 ('MQ06_02', 'MQ06_02', True, 'The depot team', obj('talk', ['NPC001', 'NPC002', 'NPC003'], 3, 'SET01_BLOCK02', 4), 'NPC004', [], [],
  'OPN16', None, True, 'Canon anchors MQ06_02 at D02 but OPN16 sets the crew assignment at the town civic worktable; we use the worktable.', 'opening_scenes.json#OPN16; quest_placement_bindings.json#MQ06_02'),
 ('MQ06_03', 'MQ06_03', True, 'Iven\'s enforcers', obj('kill', ['HUM_IVEN_ENFORCER'], 4, 'D02', 40), None, [], [],
  'OPN17', 'ENC_MQ06_03_ENFORCERS', True, 'Enforcer stats and count are ours; surrender resolves an individual.', 'opening_scenes.json#OPN17'),
 ('MQ06_04', 'MQ06_04', True, 'Smoke and fire', obj('interact', ['OBJ_MQ06_FIRE_A', 'OBJ_MQ06_FIRE_B', 'OBJ_MQ06_FIRE_C'], 3, 'D02', 40), 'NPC002', [], [],
  'OPN17', None, True, 'Fire points are new props; count is ours.', 'opening_scenes.json#OPN17'),
 ('MQ06_05', 'MQ06_05', True, 'Draw Vharok away', obj('kill', ['CR005'], 1, 'D02', 40), None, [], [],
  'OPN17', 'ENC_MQ06_05_VHAROK', True, 'Drive-off at a retreat threshold per ch24 line 54 (open question vs. "defeat").', 'creatures.json#CR005; opening_scenes.json#OPN17'),
 ('MQ06_06', 'MQ06_06', True, 'Every worker counted', obj('talk', ['NPC003'], 1, 'SET02_BLOCK02', 6), 'NPC003', [], ['depot_secured'],
  'OPN17', None, True, 'Ketta takes the count at the waystation (our placement).', 'opening_scenes.json#OPN17; settlement_blocks.json#SET02_BLOCK02'),
 # MQ07 A Road with Your Name [38,40] Bartle
 ('MQ07_01', 'MQ07_01', True, 'The first convoy', obj('escort', ['NPC001'], 1, 'SET02_BLOCK02', 15), 'NPC001', [], ['road_open'],
  'OPN18', None, True, 'Convoy escort leg and destination are ours.', 'opening_scenes.json#OPN18'),
 ('MQ07_02', 'MQ07_02', True, 'Repaired spaces', obj('talk', ['NPC204', 'NPC205'], 1, 'SET02_BLOCK02', 4), None, [], [],
  'OPN18', None, True, 'Lenn or Mila as the follow-up contact is ours.', 'opening_scenes.json#OPN18'),
 ('MQ07_03', 'MQ07_03', True, 'The gathering', obj('goto', [], 1, 'SET01_BLOCK01', 15), None, [], [],
  'OPN19', None, True, 'Attendance as reaching the gathering green is ours.', 'opening_scenes.json#OPN19'),
 ('MQ07_04', 'MQ07_04', True, 'A Guild recommendation', obj('talk', ['NPC004'], 1, 'SET01_BLOCK01', 4), 'NPC004', [], ['guild_recommendation_received'],
  'OPN19', None, False, '', 'opening_scenes.json#OPN19; opening_objects.json#OP_OBJ15'),
 ('MQ07_05', 'MQ07_05', True, 'Toward the city', obj('escort', ['NPC001'], 1, 'R03', 400), None, [], [],
  'OPN20', None, True, 'Travel with Bartle as an escort to the Confluence region edge is ours.', 'opening_scenes.json#OPN20'),
 ('MQ07_06', 'MQ07_06', True, 'Confluence', obj('goto', [], 1, 'SET03_BLOCK01', 12), None, [], ['confluence_arrived', 'completion_level_floor_40'],
  'OPN20', None, True, 'Noticing the Guild investigation = reaching the Adventurers Guild block.', 'opening_scenes.json#OPN20; main_quests.json#MQ07.completion_level_floor'),
 # MQ08 Someone Has to Look [40,45] Maren
 ('MQ08_01', 'MQ08_01', True, 'The Guild contract', obj('talk', ['NPC014'], 1, 'SET03_BLOCK01', 4), 'NPC014', ['class_level>=40'], [],
  'DIA_MQ08', None, True, 'Maren offers the contract at the Guild (our placement; MQ08_04 "meet Maren" read as the field meeting).', 'main_conversations.json#DIA_MQ08; main_quests.json#MQ08.minimum_overall_level'),
 ('MQ08_02_A', 'MQ08_02', False, 'Hal\'s landing', obj('talk', ['NPC010'], 1, 'P02', 8), None, [], [],
  None, None, True, 'Stage split into three witness visits.', 'quest_placement_bindings.json#MQ08_02'),
 ('MQ08_02_B', 'MQ08_02', False, 'Wenna\'s crop boundary', obj('talk', ['NPC011'], 1, 'P03', 8), None, [], [],
  None, None, True, 'Stage split into three witness visits.', 'placements.json#P03'),
 ('MQ08_02_C', 'MQ08_02', True, 'Tobin\'s bird-fall site', obj('talk', ['NPC012'], 1, 'SET03_BLOCK03', 6), None, [], [],
  None, None, True, 'Tobin met at his inn; the bird-fall site itself has no canon position.', 'settlement_blocks.json#SET03_BLOCK03'),
 ('MQ08_03', 'MQ08_03', True, 'Sera\'s bearing', obj('talk', ['NPC013'], 1, 'P04', 8), None, [], [],
  None, None, False, '', 'quest_placement_bindings.json#MQ08_03'),
 ('MQ08_04', 'MQ08_04', True, 'Meet Maren', obj('talk', ['NPC014'], 1, 'D04', 20), 'NPC014', [], [],
  None, None, False, '', 'quest_placement_bindings.json#MQ08_04'),
 ('MQ08_05', 'MQ08_05', True, 'The territorial scavenger', obj('kill', ['CR006'], 1, 'D04', 30), None, [], [],
  None, 'ENC_D04_WORK_REACH', True, 'CR006 Zhessik read from "territorial scavenger" and D04 minor_threats.', 'dungeons.json#D04; dungeon_rooms.json#D04_ROOM02; creatures.json#CR006'),
 ('MQ08_06', 'MQ08_06', True, 'Normal temperature', obj('interact', ['OBJ_D04_ROCKFALL', 'OBJ_D04_OUTLET_GAUGE'], 2, 'D04', 30), 'NPC014', [], [],
  None, None, True, 'Rockfall and gauge are new props.', 'dungeon_rooms.json#D04_ROOM03'),
]

for qid in ['MQ03', 'MQ04', 'MQ05', 'MQ06', 'MQ07', 'MQ08']:
    q = MQ[qid]
    xps = dict(zip(q['stages'], split(q['class_xp'], WEIGHTS[qid])))
    rows = [m for m in MAIN if m[1].startswith(qid)]
    prev_flag = '%s_complete' % MQ[q['prerequisite']]['stages'][-1] if q['prerequisite'] else None
    prev_step = None
    for i, (rid, stage, completes, title, o, turn_in, ereq, eflags, dia, enc, prov, note, xsrc) in enumerate(rows):
        st = STAGES[stage]
        req = []
        if i == 0 and prev_flag: req.append(prev_flag)
        elif prev_step: req.append(prev_step)
        req += ereq
        flags = list(eflags)
        xp = cu = 0; equip = None
        if completes:
            flags.append(stage + '_complete'); xp = xps[stage]
            prev_step = stage + '_complete'
        else:
            flags.append(rid + '_done'); prev_step = rid + '_done'
        if completes and stage == PAY_STAGE[qid]:
            cu = q['reward_currency_copper']
            band, lvl = EQ_BAND[qid]
            equip = {'rarity': q['first_clear_reward'][0], 'equip_level': lvl, 'pool': 'EQUIP_BAND:' + band}
        giver = q['giver']; cg = None
        if qid == 'MQ05':
            giver, cg = 'NPC003', 'NPC007'
            prov = True
            note = (note + ' ' if note else '') + 'Giver Ketta instead of Nell, who is trapped until MQ05_04 (open question).'
        src = 'main_quest_stages.json#%s; main_quests.json#%s' % (stage, qid)
        if xsrc: src += '; ' + xsrc
        rec(rid, qid, stage, completes, title, st['objective'], o, giver, turn_in, req,
            grants(xp, cu, (), (), flags, equip), dialogue=dia, encounter=enc, band=q['levels'],
            urgency=st['urgency'], prov=prov, note=note, source=src, canon_giver=cg)

# ---------------- QRIDE01 ----------------
rq = RQ['QRIDE01']
QR = [
 ('QRIDE01_S01', obj('talk', ['NPC322'], 1, 'SET01_BLOCK07', 4), 'NPC322', ['class_level>=20'], [], True,
  'Nalo\'s public stable placed at the Keeper shelter block (no stable block in SET01).'),
 ('QRIDE01_S02', obj('interact', ['MOUNT08'], 1, 'SET01_BLOCK07', 3), 'NPC322', [], [], True,
  'Preparing the loaned Varushi (MOUNT08) as an interact step is ours.'),
 ('QRIDE01_S03', obj('goto', ['OBJ_QRIDE_PRACTICE_CROSSING'], 1, 'SET01_BLOCK07', 3), None, [], [], True,
  'Practice path crossing is a new marker; mounted state is required by the runtime.'),
 ('QRIDE01_S04', obj('deliver', ['OBJ_QRIDE_STABLE_DELIVERY'], 1, 'SET01_BLOCK07', 4), 'NPC322', [], [rq['reward_flag']], True,
  'Stable delivery parcel is a new prop.'),
]
prev = None
for i, (sid, o, turn_in, ereq, eflags, prov, note) in enumerate(QR):
    st = RSTAGES[sid]
    req = ([prev] if prev else []) + ereq
    flags = [st['checkpoint']] + eflags
    prev = st['checkpoint']
    rec(sid, 'QRIDE01', sid, True, st['objective'], st['objective'], o, rq['actor'], turn_in, req,
        grants(0, 0, (), (), flags), dialogue=sid, encounter=None, band=[rq['level'], rq['level']],
        urgency=U_SAFE, prov=prov, note=note,
        source='riding_quest_stages.json#%s; riding_quests.json#QRIDE01' % sid)

# order numbers
cnt = {}
for r in records:
    cnt[r['quest']] = cnt.get(r['quest'], 0) + 1
    r['order'] = cnt[r['quest']]

budgets = {}
for qid in ['MQ01', 'MQ02', 'MQ03', 'MQ04', 'MQ05', 'MQ06', 'MQ07', 'MQ08']:
    budgets[qid] = {'class_xp': MQ[qid]['class_xp'], 'copper': MQ[qid]['reward_currency_copper']}
budgets['QRIDE01'] = {'class_xp': 0, 'copper': 0}

doc = {
 'schema': 'anima.stage_scripts/1',
 'file_role': 'main',
 'revision': '2026-10-19-build-1-40-v1',
 'canon_revision': '2026-10-18-consolidated-v1',
 'note': 'PROVISIONAL typed layer for MQ01-MQ08 and QRIDE01. text is canon verbatim; numbers are canon budgets. '
         'MQ01-MQ02 follow opening_build_beats exactly. MQ03+ objective types, targets, sites and the per-stage XP split are ours '
         '(provisional=true where chosen by us). See STAGE-SCHEMA.md.',
 'canon_budgets': budgets,
 'provisional_ids': prov_ids,
 'records': records,
}
_TEXT = json.dumps(doc, indent=1, ensure_ascii=False) + '\n'
if CHECK:
    _same = OUT.exists() and OUT.read_text(encoding='utf-8') == _TEXT
    print('CHECK', 'OK' if _same else 'DIFFERS: ' + OUT.name)
    sys.exit(0 if _same else 1)
OUT.write_text(_TEXT, encoding='utf-8')
n = len(records); p = sum(1 for r in records if r['provisional'])
print('records', n, 'provisional', p, '%.1f%%' % (100.0 * p / n))
