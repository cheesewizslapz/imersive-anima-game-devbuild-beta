"""Generate res://data/campaign/stage_scripts_side.json (task D3, build 1-40).

Reads canon side-quest data (read-only) and the authored stage table below.
Usage: python -I tools/campaign/gen_side_stages.py [--check] [<canon data dir> [<out json>]]
  defaults: res://data/canon and res://data/campaign/stage_scripts_side.json (this project).
Moved out of the session scratchpad by build-1-40 B0-data (2026-10-20); d3_history/ holds the two patches D3
already applied to it (kept for the record; they do not run again).
"""
import json, sys, hashlib
from pathlib import Path

_ROOT = Path(__file__).resolve().parents[2]
CHECK = '--check' in sys.argv[1:]   # --check: rebuild in memory, compare with the file, write nothing
sys.argv = [x for x in sys.argv if x != '--check']
CANON = Path(sys.argv[1]) if len(sys.argv) > 1 else _ROOT / 'data' / 'canon'
OUT = Path(sys.argv[2]) if len(sys.argv) > 2 else _ROOT / 'data' / 'campaign' / 'stage_scripts_side.json'

def L(name):
    return json.loads((CANON / f'{name}.json').read_text(encoding='utf-8'))

side = [q for q in L('side_quests') if q['levels'][1] <= 40]
SQ = {q['id']: q for q in side}
CONV = {c['quest']: c for c in L('side_conversations')}
DET = {d['quest']: d for d in L('opening_side_details')}
OBJ = {}
for o in L('quest_interactables'):
    OBJ.setdefault(o['quest'], []).append(o['id'])
BR = {b['quest']: b for b in L('quest_branches')}

URGENCY = 'Safe pause outside the current main rescue/battle'

# Provisional ids we invent (schema kinds: encounter | humanoid | object | marker).
PROV = {}
def prov(pid, kind, note, spec=None):
    PROV[pid] = {'kind': kind, 'note': note}
    if spec is not None:
        PROV[pid]['spec'] = spec
    return pid

# ---- humanoids and encounters ----
prov('HUM_CARGO_THIEF', 'humanoid', 'Stand-in cargo thief for the S77 theft camp (canon has no humanoid stat row; ch01 formulas, surrender at 10% like ENEMY_SMUGGLER_LIEUTENANT). Stats: res://data/campaign/humanoid_enemies.json (alias PROV_CARGO_THIEF in the D01 data).')
prov('ENC_S76_PASTURE_PACK', 'encounter', 'The dangerous pack off the pasture supply path; canon names no species. CR001 Ruvashi chosen as the R01 native at level 10.',
     {'creature': 'CR001', 'count': 3, 'level': 10, 'site_id': 'P01', 'room': None, 'retreat_at': None, 'surrender_at': None})
prov('ENC_S77_THEFT_CAMP', 'encounter', 'The specific theft camp holding Ketta\'s stamped load; three stand-in thieves.',
     {'humanoid': 'HUM_CARGO_THIEF', 'count': 3, 'level': 14, 'site_id': 'P01', 'room': None, 'retreat_at': None, 'surrender_at': 0.1})
prov('ENC_S27_WORKFACE', 'encounter', 'The bounded dangerous workface at Lantern Quarry; canon names no species. CR002 Varesh pack (R02, level 20) chosen.',
     {'creature': 'CR002', 'count': 2, 'level': 20, 'site_id': 'D01', 'room': None, 'retreat_at': None, 'surrender_at': None})

# ---- objects ----
def o(pid, note):
    return prov(pid, 'object', note)
def m(pid, note):
    return prov(pid, 'marker', note)
def person(pid, note):
    # Unnamed canon people (no npcs.json row). The checker accepts only canon NPC ids for talk/turn_in,
    # so these are typed as interactable stand-in persons (kind object) until a provisional NPC kind exists.
    return prov(pid, 'object', 'STAND-IN PERSON (unnamed in canon, no npcs.json row): ' + note)

person('OBJ_S01_BORROWER_A', 'first kettle borrower household.')
person('OBJ_S01_BORROWER_B', 'second kettle borrower household.')
person('OBJ_S01_BORROWER_C', 'last borrower household, which has the kettle.')
person('OBJ_S07_HOUSEHOLD', 'the family quietly included in the third pie; never named to the market.')
person('OBJ_S09_LOCAL_FISHER', 'the local fisher who remembers the catch differently from Pellow.')
person('OBJ_S11_GARDENER', 'the gardener who blames a beast for the damaged beds.')
person('OBJ_S14_WORKER', 'a worker who uses the finished route.')
person('OBJ_S15_WITNESS', 'a witness to the axe incident.')
person('OBJ_S15_ACCUSER', 'the local who accused Osk.')
person('OBJ_S18_RECIPIENT', 'the family the memorial honours.')
person('OBJ_S19_RECIPIENT', 'the recipient who distrusts the house behind the delivery.')
person('OBJ_S22_DESCENDANT', 'the living descendant who still knows the song.')
person('OBJ_S29_CONTESTANT_A', 'first boastful contestant.')
person('OBJ_S29_CONTESTANT_B', 'second boastful contestant.')
person('OBJ_S76_HERDER', 'the herder whose supply path the pack keeps using.')

# ---- record builder ----
RECS = []
def rec(quest, n, objective, *, turn_in=None, title, suffix=None, completes=True, note,
        dialogue=None, encounter=None, extra_requires=(), extra_flags=(), final=False, src_extra=''):
    q = SQ[quest]
    stage = f'{quest}_{n}'
    rid = stage if suffix is None else f'{stage}_{suffix}'
    RECS.append({
        '_quest': quest, '_n': n, '_final': final,
        'id': rid, 'quest': quest, 'stage': stage, 'order': 0,
        'completes_stage': completes, 'title': title, 'text': q['stages'][n - 1],
        'objective': objective, 'giver': q['giver'], 'turn_in': turn_in,
        'requires': list(extra_requires), 'grants': {'class_xp': 0, 'copper': 0, 'items': [], 'skill_xp': [], 'flags': list(extra_flags)},
        'dialogue_ref': dialogue, 'encounter_ref': encounter, 'level_band': list(q['levels']),
        'urgency': q['urgency'], 'provisional': True, 'provisional_notes': note,
        'source': '', '_src_extra': src_extra,
    })

def obj(t, targets, count=None, site=None, radius=None, options=None):
    if count is None:
        count = 1 if t in ('goto', 'escort', 'survive', 'rest', 'choose') else len(targets)
    if radius is None:
        radius = {'talk': 4.0, 'interact': 3.0, 'collect': 3.0, 'deliver': 4.0, 'goto': 12.0, 'escort': 12.0,
                  'kill': 30.0, 'dungeon': 40.0, 'choose': 4.0}[t]
    return {'type': t, 'targets': list(targets), 'count': count, 'site_id': site, 'radius_m': radius, 'options': list(options or [])}

DIA = lambda q: f'DIA_{q}'

# ===================== S01 The Hermit's Borrowed Kettle (Gale) =====================
rec('S01', 1, obj('interact', ['OBJ_S01_BORROWER_A', 'OBJ_S01_BORROWER_B', 'OBJ_S01_BORROWER_C'], 3, 'SET01_BLOCK09', 4.0),
    title='Ask the three borrowers', dialogue=DIA('S01'), note='Canon names no borrowers; three stand-in households in the small home plots (count 3 is canon text).')
rec('S01', 2, obj('interact', ['OBJ_KETTLE'], 1, 'SET01_BLOCK09'),
    title='Compare their accounts', note='Comparing accounts is staged as examining the kettle\'s tied cloth marks (canon look text); no accusation option.')
rec('S01', 3, obj('deliver', ['OBJ_KETTLE'], 1, 'R02'), turn_in='NPC005', final=True,
    title='Return the kettle to Gale', dialogue=DIA('S01'), note='Kettle is taken from the last household and handed to Gale at his watchtower (R02 anchor; Gale is an R02 NPC).')

# ===================== S02 Words Before the Rain (Gale) =====================
m('MK_S02_INSCRIPTION', 'Exposed inscription beside Gale\'s watchtower (OPN12 location "Gales tower").')
rec('S02', 1, obj('interact', ['OBJ_INSCRIPTION'], 1, 'R02'), title='Inspect the old marks', dialogue=DIA('S02'),
    note='Site is the R02 anchor (watchtower) because canon gives only the regional anchor.')
o('OBJ_S02_COVER', 'Supplied weather cover Gale provides (canon: cover and copying supplies are provided).')
rec('S02', 2, obj('interact', ['OBJ_S02_COVER'], 1, 'R02'), title='Set the cover with Gale',
    note='The supplied cover is a stand-in quest object; canon gives no item id.')
rec('S02', 3, obj('interact', ['OBJ_INSCRIPTION'], 1, 'R02'), turn_in='NPC005', final=True,
    title='Copy the readable marks', dialogue=DIA('S02'), extra_flags=['gale_record_copied'],
    note='Copying is a second use of OBJ_INSCRIPTION (state authorized work -> resolved); grants the canon OPN12 flag.',
    src_extra='opening_scenes.json#OPN12; opening_objects.json#OP_OBJ10')

# ===================== S03 A Letter Kept for Someone Else (Ari Vale) =====================
rec('S03', 1, obj('interact', ['OBJ_LETTER'], 1, 'P01'), title='Read the address with permission', dialogue=DIA('S03'),
    note='Ari Vale has no canon home block; P01 used until NPC placement exists.')
rec('S03', 2, obj('talk', ['NPC001'], 1, 'P01'), turn_in='NPC001', title='Ask Bartle about the route',
    note='Direct reading of the canon text (Bartle named); type and site chosen by us.')
rec('S03', 3, obj('deliver', ['OBJ_LETTER'], 1, 'P01'), turn_in='NPC001', suffix='A', completes=False,
    title='Send the letter with Bartle', note='Delivery is arranged through Bartle\'s route (canon: existing travel network), so the letter goes to Bartle.')
rec('S03', 3, obj('talk', ['NPC206'], 1, 'P01'), turn_in='NPC206', suffix='B', final=True,
    title='Tell Ari it is on its way', dialogue=DIA('S03'), note='Split so the giver hears the result and the canon completion line plays.')

# ===================== S04 The Answer That Came Back (Ari Vale) =====================
rec('S04', 1, obj('collect', ['OBJ_REPLY'], 1, 'P01'), turn_in='NPC001', title='Receive the reply', dialogue=DIA('S04'),
    note='The reply arrives with Bartle\'s returning route (inference from S03); "after a natural return interval" cannot be expressed as a flag and is left to pacing.')
rec('S04', 2, obj('deliver', ['OBJ_REPLY'], 1, 'P01'), turn_in='NPC206', title='Bring the reply to Ari',
    note='Delivered on the next ordinary return to town; site P01 until NPC placement exists.')
rec('S04', 3, obj('talk', ['NPC206'], 1, 'P01'), turn_in='NPC206', final=True, title='Let Ari choose',
    dialogue=DIA('S04'), note='Ari makes the choice in dialogue; the player cannot force reconciliation (no choose record).')

# ===================== S05 The Two Smiths (Ketta) =====================
rec('S05', 1, obj('interact', ['OBJ_FITTINGS'], 1, 'SET01_BLOCK04'), title='Inspect both parts', dialogue=DIA('S05'),
    note='Site is the Ketta and Orla workshops block, read from settlement_blocks names.')
m('MK_S05_LOAD_A', 'Ketta\'s part in its intended use.')
m('MK_S05_LOAD_B', 'Orla\'s part in its intended use.')
rec('S05', 2, obj('interact', ['MK_S05_LOAD_A', 'MK_S05_LOAD_B'], 2, 'SET01_BLOCK04'), title='Test each under its load',
    note='Two load-test markers stand in for the parts\' actual uses; no crafting minigame.')
rec('S05', 3, obj('talk', ['NPC003', 'NPC030'], 2, 'SET01_BLOCK04'), turn_in='NPC003', final=True,
    title='Show it is a use problem', dialogue=DIA('S05'), note='Explaining to both smiths; turn-in to Ketta as giver.')

# ===================== S06 Work Both Can Sign (Orla) =====================
o('OBJ_S06_BLANK', 'Supplied fitting blank (canon: supplied support; no item id).')
o('OBJ_S06_SHARED_BENCH', 'Shared bench in the workshops where both makers work.')
rec('S06', 1, obj('deliver', ['OBJ_S06_BLANK'], 1, 'SET01_BLOCK04'), turn_in='NPC030', title='Bring the blank to the bench',
    dialogue=DIA('S06'), note='The blank is a stand-in quest object handed over at the shared bench.')
rec('S06', 2, obj('interact', ['OBJ_S06_SHARED_BENCH'], 1, 'SET01_BLOCK04'), title='Help finish the fitting',
    note='Helping is one bench interaction; profession mechanics stay open (canon).')
rec('S06', 3, obj('talk', ['NPC003', 'NPC030'], 2, 'SET01_BLOCK04'), turn_in='NPC030', final=True,
    title='Both marks on the repair', dialogue=DIA('S06'), note='Each maker places a mark in conversation; turn-in to Orla as giver.')

# ===================== S07 Nobody Ordered the Third Pie (Jory) =====================
o('OBJ_S07_GATHERING_LIST', 'The gathering order list at the public kitchen.')
rec('S07', 1, obj('interact', ['OBJ_PIE', 'OBJ_S07_GATHERING_LIST'], 2, 'SET01_BLOCK05'), title='Check the order against the list',
    dialogue=DIA('S07'), note='Public kitchen block chosen for the order list; the list is a stand-in object.')
rec('S07', 2, obj('interact', ['OBJ_S07_HOUSEHOLD'], 1, 'SET01_BLOCK09', 4.0), title='Find the quiet household',
    note='Canon does not name the household; a stand-in in the small home plots. It is never named to the market.')
rec('S07', 3, obj('collect', ['OBJ_PIE'], 1, 'SET01_BLOCK05'), turn_in='NPC002', final=True,
    title='Get the meal quietly', dialogue=DIA('S07'), note='Supplied meal path only for now (self-cooked option waits for cooking); turn-in to Jory.')

# ===================== S08 A Seat Without a Speech (Jory) =====================
o('OBJ_S08_TABLE_PLACE', 'A place set at the next shared table on the gathering green.')
rec('S08', 1, obj('interact', ['OBJ_S07_HOUSEHOLD'], 1, 'SET01_BLOCK09', 4.0), title='Deliver the meal discreetly',
    dialogue=DIA('S08'), note='Handing the S07 meal to the stand-in household is one interaction (no canon NPC can receive it).')
rec('S08', 2, obj('interact', ['OBJ_S08_TABLE_PLACE'], 1, 'SET01_BLOCK01'), title='Make space at the table',
    note='A table place on the gathering green; a missed festival uses the next ordinary supper (canon).')
rec('S08', 3, obj('talk', ['NPC002'], 1, 'SET01_BLOCK01'), turn_in='NPC002', final=True, title='See them included',
    dialogue=DIA('S08'), note='Return visit is a talk with Jory at the table; no public gratitude scene.')

# ===================== S09 The Longest Fish (Pellow) =====================
m('MK_S09_BANK_1', 'Fishing place 1 on the ford bank.')
m('MK_S09_BANK_2', 'Fishing place 2 on the ford bank.')
m('MK_S09_BANK_3', 'Fishing place 3 on the ford bank.')
rec('S09', 1, obj('talk', ['NPC015'], 1, 'SET01_BLOCK08'), turn_in='NPC015', suffix='A', completes=False, title="Hear Pellow's account",
    dialogue=DIA('S09'), note='Split in two: Pellow (canon NPC) then the local fisher stand-in; River store block chosen as the bank start.')
rec('S09', 1, obj('interact', ['OBJ_S09_LOCAL_FISHER'], 1, 'SET01_BLOCK08', 4.0), suffix='B', title="Hear the fisher's account",
    note='The local fisher has no canon NPC row; a stand-in person.')
rec('S09', 2, obj('interact', ['MK_S09_BANK_1', 'MK_S09_BANK_2', 'MK_S09_BANK_3'], 3, 'P01'), title='Compare three fishing places',
    note='Count 3 is canon text; the three places are stand-in markers along the ford.')
rec('S09', 3, obj('talk', ['NPC015'], 1, 'SET01_BLOCK08'), turn_in='NPC015', final=True, title='Name the unusual animal',
    dialogue=DIA('S09'), note='Identification closes in conversation with Pellow; neither fisher made foolish.')

# ===================== S10 The One That Got Away (Pellow) =====================
m('MK_S10_HABITAT', 'The unusual fish\'s actual habitat, a later river outing from the ford.')
rec('S10', 1, obj('goto', ['MK_S10_HABITAT'], 1, 'P01', 25.0), title='Find its habitat', dialogue=DIA('S10'),
    note='Habitat is a stand-in marker reached from P01; canon gives no location.')
b = BR['S10']
rec('S10', 2, obj('choose', ['MK_S10_HABITAT'], 1, 'P01', 25.0, b['options']), title='Document it or catch one',
    note='Choice uses the canon BR_FISH options at the habitat marker; a lawful catch yields its fish through the normal fishing rule, not a quest grant.',
    src_extra='quest_branches.json#BR_FISH')
rec('S10', 3, obj('interact', ['OBJ_S09_LOCAL_FISHER'], 1, 'SET01_BLOCK08', 4.0), suffix='A', completes=False, title='Bring the fisher the account',
    note='Split: the local fisher stand-in first, then Pellow closes.')
rec('S10', 3, obj('talk', ['NPC015'], 1, 'SET01_BLOCK08'), turn_in='NPC015', suffix='B', final=True,
    title='Share the account and a meal', dialogue=DIA('S10'), note='Shared meal closes with Pellow (giver).')

# ===================== S11 Tracks Beside the Garden (Elda) =====================
o('OBJ_S11_GARDEN_BEDS', 'The gardener\'s damaged beds with small sheltered tracks.')
o('OBJ_S11_YOUNG_SCAVENGER', 'The young nonhostile scavenger under the beds (observed, never fought); stand-in model.')
rec('S11', 1, obj('interact', ['OBJ_S11_GARDEN_BEDS'], 1, 'SET01_BLOCK09'), title='Inspect beds and tracks', dialogue=DIA('S11'),
    note='Garden placed in the small home plots; canon gives no garden site.')
rec('S11', 2, obj('interact', ['OBJ_S11_YOUNG_SCAVENGER'], 1, 'SET01_BLOCK09', 8.0), title='Observe the young scavenger',
    note='Observation is an interaction at 8 m; the animal is not a combat target.')
rec('S11', 3, obj('interact', ['OBJ_S11_GARDENER'], 1, 'SET01_BLOCK09', 4.0), turn_in='NPC004', final=True,
    title='Explain it to the gardener', dialogue=DIA('S11'), note='The gardener is a stand-in person; Elda (giver) receives the result.')

# ===================== S12 Room Beneath the Beds (Elda) =====================
rec('S12', 1, obj('interact', ['OBJ_GARDEN_BOUNDARY'], 1, 'SET01_BLOCK09'), title='Build the boundary and shelter',
    dialogue=DIA('S12'), note='Uses canon OBJ_GARDEN_BOUNDARY; site follows S11.')
b = BR['S12']
rec('S12', 2, obj('choose', ['OBJ_GARDEN_BOUNDARY'], 1, 'SET01_BLOCK09', 4.0, b['options']), title='Pick the arrangement',
    note='Keeping the creature unchanged is expressed through the canon BR_GARDEN choice; no option alters the animal.',
    src_extra='quest_branches.json#BR_GARDEN')
rec('S12', 3, obj('interact', ['OBJ_S11_GARDENER'], 1, 'SET01_BLOCK09', 4.0), turn_in='NPC004', final=True,
    title='Return to a usable garden', dialogue=DIA('S12'), note='Return visit to the gardener stand-in; Elda (giver) receives the result.')

# ===================== S13 The Gnome's Impossible Measure (Pem) =====================
m('MK_S13_BELL', 'Town bell reference point.')
m('MK_S13_BANK', 'Bank reference point.')
rec('S13', 1, obj('interact', ['MK_S13_BELL', 'MK_S13_BANK', 'OBJ_SURVEY_POST'], 3, 'P01', 4.0), title='Check bell, bank and post',
    dialogue=DIA('S13'), note='Three canon-named references; bell and bank are stand-in markers, the post is canon OBJ_SURVEY_POST.')
rec('S13', 2, obj('interact', ['OBJ_SURVEY_POST'], 1, 'P01'), title='Find the moved marker',
    note='Second examination of OBJ_SURVEY_POST reveals it moved.')
o('OBJ_S13_INSTRUMENT', 'Pem\'s repaired survey instrument.')
rec('S13', 3, obj('interact', ['OBJ_S13_INSTRUMENT'], 1, 'P01'), turn_in='NPC031', final=True,
    title='Realign the instrument', dialogue=DIA('S13'), note='Realignment is one interaction with Pem\'s instrument; no technical minigame.')

# ===================== S14 A Route Someone Can Use (Pem) =====================
m('MK_S14_ROUTE_END', 'End of the corrected survey route.')
m('MK_S14_MARKER_1', 'Route marker spot 1.')
m('MK_S14_MARKER_2', 'Route marker spot 2.')
m('MK_S14_MARKER_3', 'Route marker spot 3.')
rec('S14', 1, obj('goto', ['MK_S14_ROUTE_END'], 1, 'P01', 15.0), title='Walk the corrected route', dialogue=DIA('S14'),
    note='Route is a stand-in path from P01 to a marker; canon gives no route.')
rec('S14', 2, obj('interact', ['MK_S14_MARKER_1', 'MK_S14_MARKER_2', 'MK_S14_MARKER_3'], 3, 'P01', 4.0), title='Place three markers',
    note='Count 3 is canon text; marker spots are stand-ins.')
rec('S14', 3, obj('interact', ['OBJ_S14_WORKER'], 1, 'P01', 6.0), turn_in='NPC031', final=True, title='Watch a worker use it',
    dialogue=DIA('S14'), note='The worker stand-in walks the route; the record completes when the player meets them at the end. Pem receives.')

# ===================== S15 An Axe Carried the Wrong Way (Osk) =====================
rec('S15', 1, obj('interact', ['OBJ_AXE'], 1, 'SET01_BLOCK04'), title='Inspect the axe and route', dialogue=DIA('S15'),
    note='Workshop block chosen from the canon window "Workshop visit".')
rec('S15', 2, obj('talk', ['NPC207'], 1, 'SET01_BLOCK04'), turn_in='NPC207', suffix='A', completes=False, title="Hear Osk's reason",
    note='Split: Osk (canon NPC) then the witness stand-in.')
rec('S15', 2, obj('interact', ['OBJ_S15_WITNESS'], 1, 'SET01_BLOCK04', 4.0), suffix='B', title='Hear the witness',
    note='Witness has no canon NPC row; a stand-in person.')
rec('S15', 3, obj('interact', ['OBJ_S15_ACCUSER'], 1, 'P01', 4.0), turn_in='NPC207', final=True, title='Show the accuser the facts',
    dialogue=DIA('S15'), note='The accuser is a stand-in person; Osk (giver) receives. No combat trial.')

# ===================== S16 Finish the Job (Osk) =====================
o('OBJ_S16_BEAM', 'The beam job Osk came to finish ("An accusation has not shortened the beam").')
rec('S16', 1, obj('escort', ['NPC207'], 1, 'SET01_BLOCK01'), title='Go with Osk to the job', dialogue=DIA('S16'),
    note='Job placed at the gathering green shelter (beam work); canon gives no site.')
rec('S16', 2, obj('interact', ['OBJ_S16_BEAM'], 1, 'SET01_BLOCK01'), title='Help finish the job',
    note='One practical interaction with the beam.')
rec('S16', 3, obj('interact', ['OBJ_S15_ACCUSER'], 1, 'SET01_BLOCK01', 4.0), suffix='A', completes=False, title='Bring the apology',
    note='The accuser stand-in offers the apology.')
rec('S16', 3, obj('talk', ['NPC207'], 1, 'SET01_BLOCK01'), turn_in='NPC207', suffix='B', final=True,
    title='Let Osk answer the apology', dialogue=DIA('S16'), note='Osk decides in dialogue (no forced forgiveness).')

# ===================== S17 The Dragonite's Commission (Sirin) =====================
m('MK_S17_MATERIAL_SITE', 'Optional exploration stop with memorial-grade material.')
o('OBJ_S17_MEMORIAL_MATERIAL', 'Material that will take a name clearly (supplied or gathered).')
rec('S17', 1, obj('talk', ['NPC208'], 1, 'P01'), turn_in='NPC208', title='Hear the commission', dialogue=DIA('S17'),
    note='Sirin has no canon home block; P01 used.')
rec('S17', 2, obj('collect', ['OBJ_S17_MEMORIAL_MATERIAL'], 1, 'R01', 20.0), title='Collect the material',
    note='Material is a stand-in object at an R01 exploration marker; no encounter added (canon: bounded danger only where appropriate).')
rec('S17', 3, obj('interact', ['OBJ_S18_RECIPIENT'], 1, 'P01', 4.0), turn_in='NPC208', final=True, title='Verify the recipient',
    dialogue=DIA('S17'), note='The recipient family is a stand-in person; Sirin (giver) receives.')

# ===================== S18 A Name in the Finished Work (Sirin) =====================
rec('S18', 1, obj('interact', ['OBJ_MEMORIAL'], 1, 'P01'), title='Inspect the finished piece', dialogue=DIA('S18'),
    note='"After time for the commissioned work" cannot be expressed as a flag; left to pacing.')
b = BR['S18']
rec('S18', 2, obj('choose', ['OBJ_MEMORIAL', 'OBJ_S18_RECIPIENT'], 1, 'P01', 4.0, b['options']), title='Ask where it may stand',
    note='The recipient chooses placement through the canon BR_MEMORIAL options.', src_extra='quest_branches.json#BR_MEMORIAL')
rec('S18', 3, obj('deliver', ['OBJ_MEMORIAL'], 1, 'P01'), turn_in='NPC208', final=True, title='Place it, grief kept private',
    dialogue=DIA('S18'), note='Placement follows the chosen option; not at Nell\'s reunion.')

# ===================== S19 A Promise from the High Country (Tessa) =====================
m('MK_S19_DISRUPTED_ROUTE', 'Point on the route where the delivery was disrupted.')
rec('S19', 1, obj('interact', ['OBJ_COURIER_PARCEL'], 1, 'P01'), title='Inspect the parcel', dialogue=DIA('S19'),
    note='Tessa has no canon home block; P01 used.')
rec('S19', 2, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), title='Compare terms and expectation',
    note='The distrustful recipient has no canon NPC row; a stand-in person.')
rec('S19', 3, obj('goto', ['MK_S19_DISRUPTED_ROUTE'], 1, 'P01', 30.0), turn_in='NPC210', final=True,
    title='Trace the disrupted route', dialogue=DIA('S19'), note='Tracing is reaching a stand-in route marker; Tessa closes.')

# ===================== S20 What Was Actually Promised (Tessa) =====================
rec('S20', 1, obj('talk', ['NPC210'], 1, 'P01'), turn_in='NPC210', suffix='A', completes=False, title='Agree terms with Tessa',
    dialogue=DIA('S20'), note='Split: Tessa (canon NPC) then the recipient stand-in.')
rec('S20', 1, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), suffix='B', title='Agree terms with the recipient',
    note='The recipient is a stand-in person.')
rec('S20', 2, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), title='Deliver the useful item',
    note='Handing over the parcel (OBJ_COURIER_PARCEL) to the recipient stand-in is one interaction.')
rec('S20', 3, obj('talk', ['NPC210'], 1, 'P01'), turn_in='NPC210', final=True, title='See the promise kept',
    dialogue=DIA('S20'), note='Closing talk with Tessa; no treaty.')

# ===================== S21 The Elf Who Cannot Remember a Name (Maelin) =====================
m('MK_S21_PATH_BEND', 'The bend in the path and the plant beside the door Maelin remembers.')
o('OBJ_S21_HOUSEHOLD_OBJECT', 'An ordinary household object tied to the remembered friend.')
o('OBJ_S21_TOWN_RECORD', 'An ordinary town record kept in Elda\'s civic room.')
rec('S21', 1, obj('goto', ['MK_S21_PATH_BEND'], 1, 'P01', 10.0), title='Follow the remembered path', dialogue=DIA('S21'),
    note='The path is a stand-in marker near the ford.')
rec('S21', 2, obj('interact', ['OBJ_S21_HOUSEHOLD_OBJECT', 'OBJ_S21_TOWN_RECORD'], 2, 'SET01_BLOCK02'), title='Compare object and record',
    note='The record sits in the civic room block; both items are stand-ins.')
rec('S21', 3, obj('talk', ['NPC209'], 1, 'P01'), turn_in='NPC209', final=True, title='Name the friend\'s family',
    dialogue=DIA('S21'), note='Told to Maelin in conversation; no lore quiz.')

# ===================== S22 Someone Who Still Knows the Song (Maelin) =====================
rec('S22', 1, obj('interact', ['OBJ_S22_DESCENDANT'], 1, 'P01', 4.0), title='Find the living relative', dialogue=DIA('S22'),
    note='The descendant is a stand-in person who arrives at P01 once road_open is set.')
rec('S22', 2, obj('interact', ['OBJ_OLD_SONG'], 1, 'P01'), title='Hear their version of the song',
    note='Uses canon OBJ_OLD_SONG as the recorded song.')
rec('S22', 3, obj('talk', ['NPC209'], 1, 'P01'), turn_in='NPC209', final=True,
    title='Keep the connection, with consent', dialogue=DIA('S22'), note='Maelin and the descendant agree in one conversation; no archive pass.')

# ===================== S23 A Place for the Next Traveler (Nell) =====================
o('OBJ_S23_WORK_OPTIONS', 'Recovery work notes for station and surface jobs, kept in Elda\'s civic room.')
rec('S23', 1, obj('talk', ['NPC204', 'NPC205'], 2, 'P01'), title='Hear Lenn and Mila', dialogue=DIA('S23'),
    note='Lenn and Mila are named by canon detail; site P01 chosen because rescued workers return to town.')
rec('S23', 2, obj('interact', ['OBJ_S23_WORK_OPTIONS'], 1, 'SET01_BLOCK02'), title='Look at the work options',
    note='Options are inspected as one record in the civic room (canon: discuss with the people arranging the recovery).')
rec('S23', 3, obj('talk', ['NPC007'], 1, 'P01'), turn_in='NPC007', final=True, title='Record their choices',
    dialogue=DIA('S23'), note='Recorded with Nell (giver); nobody is sent underground.')

# ===================== S24 Work on Their Own Terms (Mila) =====================
o('OBJ_S24_STATION_WORKSPACE', 'Lenn\'s station workspace at the public waystation.')
o('OBJ_S24_SURFACE_WORKSPACE', 'Mila\'s surface mason workspace in town.')
o('OBJ_S24_SUPPLIES', 'Supported supplies for both workplaces (supplied, no item id).')
b = BR['S24']
rec('S24', 1, obj('choose', ['NPC204', 'NPC205'], 1, 'P01', 4.0, b['options']), suffix='A', completes=False, title='Pick who to help first',
    dialogue=DIA('S24'), note='Canon BR_WORK options only change the first return conversation; both workspaces are still required.',
    src_extra='quest_branches.json#BR_WORK')
rec('S24', 1, obj('interact', ['OBJ_S24_STATION_WORKSPACE'], 1, 'SET02_BLOCK02'), suffix='B', completes=False,
    title='Prepare the station workspace', note='Station work placed at the public waystation block (Lenn chose the station).')
rec('S24', 1, obj('interact', ['OBJ_S24_SURFACE_WORKSPACE'], 1, 'P01'), suffix='C', title='Prepare the surface workspace',
    note='Surface work placed in town; canon gives no block.')
rec('S24', 2, obj('deliver', ['OBJ_S24_SUPPLIES'], 2, 'P01'), title='Deliver the supplies',
    note='Two deliveries (one per workplace) of a stand-in supplies object; turn-in is each worker at their workspace. 2026-10-23: deliver_to names the two workers; one hand-over each (distinct), so the supplies reach both workplaces.')
RECS[-1]['deliver_to'] = ['NPC204', 'NPC205']   # 2026-10-23: no single turn-in; each worker receives one hand-over
rec('S24', 3, obj('talk', ['NPC204', 'NPC205'], 2, 'P01'), turn_in='NPC205', final=True, title='See both livelihoods continue',
    dialogue=DIA('S24'), note='Later visit is a talk with both; Mila (giver) closes.')

# ===================== S25 The Camp Above the Mist (Bartle) =====================
m('MK_S25_MIST_RISE', 'Visible rise above the mist seen from Bartle\'s road.')
o('OBJ_S25_OLD_CAMP_CACHE', 'Weathered traveler\'s mark and modest cache at the old camp (contents not defined by canon).')
rec('S25', 1, obj('talk', ['NPC001'], 1, 'SITE_OPEN_ROAD'), turn_in='NPC001', title='Notice the detour', dialogue=DIA('S25'),
    note='Offered by Bartle on the road (data giver NPC001) so the canon offer line can play; conflicts with the window "Before the first clash" (OPEN-QUESTIONS).')
rec('S25', 2, obj('goto', ['MK_S25_MIST_RISE'], 1, 'SITE_OPEN_ROAD', 10.0), title='Climb to the old camp',
    note='Ordinary footing only; the rise is a stand-in marker off the road.')
rec('S25', 3, obj('collect', ['OBJ_S25_OLD_CAMP_CACHE'], 1, 'SITE_OPEN_ROAD'), turn_in=None, final=True,
    title='Inspect the camp, take the cache', dialogue=DIA('S25'), note='Completes on taking the cache; the view frames mist and forest, never the whole World Tree.')

# ===================== S26 The Locked Cupboard (Dena Marr) =====================
o('OBJ_S26_CUPBOARD', 'The "haunted" cupboard with a bad latch at Dena\'s inn.')
m('MK_S26_SIGN_1', 'Small physical sign 1 (scratches).')
m('MK_S26_SIGN_2', 'Small physical sign 2 (crumbs).')
m('MK_S26_SIGN_3', 'Small physical sign 3 (the animal\'s entrance).')
o('OBJ_S26_ANIMAL_ENTRANCE', 'The clever animal\'s mundane entrance, to be closed after relocating it.')
rec('S26', 1, obj('interact', ['OBJ_S26_CUPBOARD'], 1, 'SET01_BLOCK03'), title='Inspect the haunted cupboard', dialogue=DIA('S26'),
    note='Inn block read from settlement_blocks names; cupboard is a stand-in object.')
rec('S26', 2, obj('interact', ['MK_S26_SIGN_1', 'MK_S26_SIGN_2', 'MK_S26_SIGN_3'], 3, 'SET01_BLOCK03'), title='Follow the small signs',
    note='Three signs chosen; canon gives no count.')
rec('S26', 3, obj('interact', ['OBJ_S26_ANIMAL_ENTRANCE'], 1, 'SET01_BLOCK03'), turn_in='NPC323', final=True,
    title='Move the animal on, no fight', dialogue=DIA('S26'), note='Relocation is one interaction; no pet award, no combat.')

# ===================== S27 The Miner's Last Route (Ketta) =====================
m('MK_S27_WORKING_MARKS', 'Old working marks at the Lantern Quarry approach.')
rec('S27', 1, obj('goto', ['MK_S27_WORKING_MARKS'], 1, 'D01', 20.0), title='Follow the old working marks', dialogue=DIA('S27'),
    note='Marks lead to the D01 site (canon data says "at Lantern Quarry").')
rec('S27', 2, obj('kill', ['CR002'], 2, 'D01'), encounter='ENC_S27_WORKFACE', title='Clear the dangerous workface',
    note='Canon names no species for the workface; ENC_S27_WORKFACE uses two CR002.')
rec('S27', 3, obj('collect', ['OBJ_MINER_TOKEN'], 1, 'D01'), turn_in='NPC003', final=True, title='Recover the named token',
    dialogue=DIA('S27'), extra_flags=['quarry_marker_returned'],
    note='The token is canon OBJ_MINER_TOKEN; recovering it sets the shared canon flag so S78 needs no second token (opening_objects OP_OBJ08).',
    src_extra='opening_objects.json#OP_OBJ08')

# ===================== S28 A Lamp Left Burning (Elda) =====================
m('MK_S28_LIGHT', 'The maintained light at Nell\'s family home.')
rec('S28', 1, obj('goto', ['MK_S28_LIGHT'], 1, 'SET01_BLOCK06', 8.0), title='Follow the maintained light', dialogue=DIA('S28'),
    note='Light placed at the Nell family home because canon OBJ_LAMP names Eris (Nell\'s mother) as custodian.')
rec('S28', 2, obj('talk', ['NPC203'], 1, 'SET01_BLOCK06'), turn_in='NPC203', title='Meet the keeper',
    note='Keeper is Eris per OBJ_LAMP custodian.')
rec('S28', 3, obj('interact', ['OBJ_LAMP'], 1, 'SET01_BLOCK06'), turn_in='NPC004', final=True, title='Replace the lamp fitting',
    dialogue=DIA('S28'), note='One practical fitting; no supernatural twist. Elda (giver) receives the result.')

# ===================== S29 The Empty Prize (Jory) =====================
rec('S29', 1, obj('interact', ['OBJ_TROPHY'], 1, 'SET01_BLOCK01'), title='Inspect the empty stand', dialogue=DIA('S29'),
    note='Contest placed on the gathering green.')
rec('S29', 2, obj('interact', ['OBJ_S29_CONTESTANT_A', 'OBJ_S29_CONTESTANT_B'], 2, 'SET01_BLOCK01', 4.0), title='Trace the mix-up',
    note='Two competing accounts from stand-in contestants (no canon NPC rows).')
rec('S29', 3, obj('deliver', ['OBJ_TROPHY'], 1, 'SET01_BLOCK01'), turn_in='NPC002', final=True,
    title='Return the prize', dialogue=DIA('S29'), note='Entering the contest stays optional and outside the quest.')

# ===================== S30 The Morning After the Road Opens (Nell) =====================
m('MK_S30_STOP', 'Stopping place the worker chooses on the reopened road (ROUTE01 intent line between P01 and the Lantern Depot).')
rec('S30', 1, obj('escort', ['NPC204'], 1, 'MK_S30_STOP'), title='Walk with the worker', dialogue=DIA('S30'),
    note='Worker is Lenn (station work) by our choice; escort along the reopened road at the worker\'s pace.')
rec('S30', 2, obj('talk', ['NPC204'], 1, 'MK_S30_STOP'), turn_in='NPC204', title='Let them choose the stop',
    note='The worker chooses in dialogue; the player does not.')
rec('S30', 3, obj('escort', ['NPC204'], 1, 'SET02_BLOCK02'), turn_in='NPC007', final=True, title='Finish the trip safely',
    dialogue=DIA('S30'), note='No ambush may spawn on this escort (canon); ends at the public waystation, Nell closes.')

# ===================== S76 Marks on the Pasture Road (Elda) =====================
m('MK_S76_TRACKS', 'The herder\'s tracks leading off the supply path to the den.')
o('OBJ_S76_MARKED_SACK', 'The marked supply sack in the den.')
rec('S76', 1, obj('goto', ['MK_S76_TRACKS'], 1, 'P01', 15.0), title='Follow the herder\'s tracks', dialogue=DIA('S76'),
    note='Track route is a stand-in marker near the ford; canon gives no site.')
rec('S76', 2, obj('kill', ['CR001'], 3, 'P01'), encounter='ENC_S76_PASTURE_PACK', title='Clear the dangerous pack',
    note='Canon names no species; ENC_S76_PASTURE_PACK uses three level-10 CR001 Ruvashi.')
m('MK_S76_DEN', 'The pack den off the supply path.')
rec('S76', 3, obj('collect', ['OBJ_S76_MARKED_SACK'], 1, 'P01'), suffix='A', completes=False,
    title='Recover the marked sack', note='The sack waits in the den after the pack is cleared; stand-in object.')
rec('S76', 3, obj('interact', ['OBJ_S76_HERDER'], 1, 'P01', 4.0), suffix='B', completes=False,
    title='Return the marked sack', note='The sack (OBJ_S76_MARKED_SACK, collected at the den) goes back to the herder stand-in.')
rec('S76', 3, obj('talk', ['NPC004'], 1, 'P01'), turn_in='NPC004', suffix='C', final=True, title='Report the path in use',
    dialogue=DIA('S76'), note='Split so the giver (Elda) hears the result and the canon completion line plays.')

# ===================== S77 What Never Reached the Forge (Ketta) =====================
o('OBJ_S77_ABANDONED_CART', 'The abandoned delivery cart that makes the theft specific.')
rec('S77', 1, obj('interact', ['OBJ_S77_ABANDONED_CART'], 1, 'P01'), title='Find the abandoned cart', dialogue=DIA('S77'),
    note='Cart is a stand-in object near the ford; canon gives no site.')
rec('S77', 2, obj('kill', ['HUM_CARGO_THIEF'], 3, 'P01'), encounter='ENC_S77_THEFT_CAMP', title='Fight the theft camp',
    note='Canon has no humanoid stat row; three stand-in thieves (surrender counts).')
rec('S77', 3, obj('deliver', ['OP_OBJ06', 'OP_OBJ07'], 2, 'SET01_BLOCK04'), turn_in='NPC003', final=True,
    title='Return the load and route record', dialogue=DIA('S77'), extra_flags=['forge_load_returned', 'quarry_route_known'],
    note='Uses canon opening objects OP_OBJ06/OP_OBJ07 and their state keys; evidence found at the quarry first is accepted (OPN10).',
    src_extra='opening_scenes.json#OPN10; opening_objects.json#OP_OBJ06; opening_objects.json#OP_OBJ07')

# ===================== S78 The Quarry Has an Answer (Ketta) =====================
rec('S78', 1, obj('goto', [], 1, 'D01', 20.0), title='Enter Lantern Quarry', dialogue=DIA('S78'),
    note='Entering is reaching the D01 site entrance.')
rec('S78', 2, obj('dungeon', ['D01_ROOM01', 'D01_ROOM02', 'D01_ROOM03'], 3, 'D01'), encounter='D01',
    title='Overcome the occupants and Khorvask', note='Canon text says "Mauler" (former label of CR003 Khorvask); rooms 1-3 incl. the Dust Court boss.')
rec('S78', 3, obj('deliver', ['OP_OBJ09', 'OP_OBJ08'], 2, 'D01'), turn_in='NPC003', final=True,
    title='Return crate and marker, give the assessment', dialogue=DIA('S78'),
    extra_flags=['quarry_crate_returned', 'quarry_marker_returned', 'quarry_assessed'],
    note='Canon objects OP_OBJ09/OP_OBJ08; a marker already returned by S27 satisfies its half. OPN11\'s former worker has no NPC row, so Ketta receives.',
    src_extra='opening_scenes.json#OPN11; opening_objects.json#OP_OBJ08; opening_objects.json#OP_OBJ09; dungeon_rooms.json#D01_ROOM01; dungeon_rooms.json#D01_ROOM02; dungeon_rooms.json#D01_ROOM03')

# ===================== S79 Noise Beyond the Warning Stones (Ketta) =====================
m('MK_S79_OBSERVATION', 'Safe observation point overlooking the W01 Tervuun territory.')
rec('S79', 1, obj('goto', ['MK_S79_OBSERVATION'], 1, 'W01', 60.0), title='Observe the territory from safety', dialogue=DIA('S79'),
    note='Observation point is a stand-in marker 60 m around W01; it must stay outside the 20 m-beyond-territory leash.')
rec('S79', 2, obj('kill', ['CR021'], 1, 'W01'), encounter='W01', title='Take the Tervuun hunt when ready',
    note='Canon W01 wilderness boss (CR021 Tervuun); the hunt never gates Nell\'s rescue.')
rec('S79', 3, obj('talk', ['NPC003'], 1, 'P01'), turn_in='NPC003', final=True, title='Report the threat removed',
    dialogue=DIA('S79'), note='Report to Ketta; P01 used until NPC placement exists.')

# ===================== S80 A Debt Beneath the Ford (Bartle) =====================
o('OBJ_S80_LAWFUL_CARGO', 'Identifiable lawful cargo recovered from the cistern.')
o('OBJ_S80_OWNERSHIP_EVIDENCE', 'Evidence of ownership (cargo list) from the holding bays.')
rec('S80', 1, obj('goto', [], 1, 'D03', 20.0), title='Trace the cargo to the cistern', dialogue=DIA('S80'),
    note='Tracing ends at the D03 Underford Cistern entrance; the dockworker who recognised the cargo has no NPC row.')
rec('S80', 2, obj('dungeon', ['D03_ROOM01', 'D03_ROOM02', 'D03_ROOM03'], 3, 'D03'), encounter='D03',
    title='Confront the smugglers', note='Rooms 1-3 incl. the lieutenant (ENEMY_SMUGGLER_LIEUTENANT, surrender counts).')
rec('S80', 3, obj('deliver', ['OBJ_S80_LAWFUL_CARGO', 'OBJ_S80_OWNERSHIP_EVIDENCE'], 2, 'P01'), turn_in='NPC001', final=True,
    title='Return goods with proof of ownership', dialogue=DIA('S80'),
    note='Cargo and evidence are stand-in objects; Bartle (giver) receives.',
    src_extra='dungeon_rooms.json#D03_ROOM01; dungeon_rooms.json#D03_ROOM02; dungeon_rooms.json#D03_ROOM03')

# ---------------- availability (first record requires) ----------------
# Window prose -> canon flags. Bands are pacing, not gates (canon), so no class_level tokens.
WINDOW_FLAGS = {
    'S01': ['first_inn_rest'], 'S03': ['first_inn_rest'], 'S05': ['first_inn_rest'], 'S07': ['first_inn_rest'],
    'S09': ['first_inn_rest'], 'S11': ['first_inn_rest'], 'S13': ['first_inn_rest'], 'S15': ['first_inn_rest'],
    'S17': ['first_inn_rest'], 'S19': ['first_inn_rest'], 'S21': ['first_inn_rest'], 'S26': ['first_inn_rest'],
    'S27': ['first_inn_rest'], 'S28': ['first_inn_rest'], 'S29': ['first_inn_rest'], 'S76': ['first_inn_rest'],
    'S77': ['first_inn_rest'], 'S78': ['first_inn_rest'],
    'S79': ['crew_inquiry_accepted'], 'S23': ['crew_rescued'], 'S80': ['crew_rescued'],
    'S22': ['road_open'], 'S24': ['road_open'], 'S30': ['road_open'],
    'S25': ['bartle_met'],
}

# ---------------- finalize ----------------
order_by_quest = {}
quest_order = [q['id'] for q in side]
RECS.sort(key=lambda r: (quest_order.index(r['_quest']), r['_n']))  # stable within stage
prev_done = {}
for r in RECS:
    qid = r['_quest']
    k = order_by_quest.get(qid, 0) + 1
    order_by_quest[qid] = k
    r['order'] = k
    reqs = []
    if k == 1:
        pre = SQ[qid]['prerequisite']
        if pre:
            reqs.append(f'{pre}_complete')
        reqs += WINDOW_FLAGS.get(qid, [])
    else:
        reqs.append(prev_done[qid])
    r['requires'] = reqs + r['requires']
    g = r['grants']
    # Side stage ids (S01_1) have no canon checkpoint flag, so every record grants its step flag <record id>_done.
    g['flags'].insert(0, f"{r['id']}_done")
    prev_done[qid] = f"{r['id']}_done"
    if r['_final']:
        g['class_xp'] = 'formula:side_class_xp'
        g['copper'] = 'formula:side_copper'
        g['flags'].append(f'{qid}_complete')
    src = [f"side_quests.json#{qid}", f"opening_side_details.json#DETAIL_{qid}", f"side_conversations.json#DIA_{qid}"]
    tgts = r['objective']['targets']
    for oid in OBJ.get(qid, []):
        if oid in tgts:
            src.append(f'quest_interactables.json#{oid}')
    if qid in BR and BR[qid]['id'] in tgts:
        src.append(f"quest_branches.json#{BR[qid]['id']}")
    if r['_src_extra']:
        src += [s.strip() for s in r['_src_extra'].split(';')]
    src.append('32-Opening-Campaign-Continuity.md#' + qid)
    r['source'] = '; '.join(src)
    for kx in ('_quest', '_n', '_final', '_src_extra'):
        del r[kx]

# Every record is provisional: canon side stages are prose only (no typed objective exists).
# Finer measure for the report: records that reference an id we invented.
def invented(r):
    ids = list(r['objective']['targets']) + [r['objective']['site_id'] or '', r['encounter_ref'] or '', r['turn_in'] or '']
    return any(i in PROV for i in ids)

n_inv = sum(1 for r in RECS if invented(r))
stage_ids = sorted({r['stage'] for r in RECS})

doc = {
    'schema': 'anima.stage_scripts/1',
    'file_role': 'side',
    'revision': '2026-10-19-build-1-40-v1',
    'canon_revision': '2026-10-18-consolidated-v1',
    'note': ('PROVISIONAL typed layer for the %d side quests whose canon level band ends at or below 40 '
             '(task D3). Canon gives three prose stages per side quest and no typed objectives, so every record is '
             'provisional; %d of %d records also reference an id we invented (MK_*, OBJ_S*, ENC_*, HUM_*). '
             'level_band keeps the side_quests.json DATA band; mismatches with the quest-order prose are listed in '
             'OPEN-QUESTIONS. Rewards: one record per quest carries formula:side_class_xp / formula:side_copper; '
             'canon also grants three units of the current local common material on completion, which has no item id '
             'and is left to the runtime side formula. Requires use canon story flags for the canon window (bands are '
             'pacing, not gates). Unnamed canon people (borrowers, gardener, herder...) have no npcs.json row and the checker '
             'accepts only canon NPC ids for talk/turn_in, so they are STAND-IN PERSON objects reached with interact. '
             'Canon text keeps former creature labels (e.g. "Mauler" = CR003 Khorvask); titles use the current names.')
            % (len(side), n_inv, len(RECS)),
    'canon_budgets': {q['id']: {'formula': 'side'} for q in side},
    'provisional_ids': PROV,
    'records': RECS,
}
OUT.parent.mkdir(parents=True, exist_ok=True)
_TEXT = json.dumps(doc, indent=1, ensure_ascii=False) + '\n'
if CHECK:
    _same = OUT.exists() and OUT.read_text(encoding='utf-8') == _TEXT
    print('CHECK', 'OK' if _same else 'DIFFERS: ' + OUT.name)
    sys.exit(0 if _same else 1)
OUT.write_text(_TEXT, encoding='utf-8')
print('quests', len(side), 'records', len(RECS), 'stages', len(stage_ids), 'invented-id records', n_inv, 'provisional ids', len(PROV))
