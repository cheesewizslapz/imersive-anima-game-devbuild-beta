"""Write res://data/campaign/humanoid_enemies.json (build-1-40 task B0-data, 2026-10-20). PROVISIONAL layer.

Canon names four enemy types only in prose and gives them no stat row: the cargo thieves (D01, side quest S77), the
hostile scavengers (D02), the smuggling watch (D03) and Iven's paid enforcers (MQ06_03). This file gives each ONE id in
the HUM_* namespace. The older ids stay valid as aliases (PROV_* in the dungeon data and the stand-in bindings, ENEMY_*
from the first stand-in pass), so every runtime lookup goes: id or alias -> one row here.

Numbers (PROVISIONAL): ch01 line 35 formulas at the level each encounter names, HP = 100 + 24*(L-1) and move damage =
(12 + 4*(L-1)) * attack multiplier * move coefficient. Health and attack multipliers stay 1.0, the values task D4 already
used for the dungeon rooms, so no room number changes. The canon creature nearest each humanoid's level is recorded as
scale_ref with its own multipliers for comparison: the ordinary native family (CR001, CR002) is 2.0 / 1.2, and every
other canon creature up to level 40 is boss-class (8.0 / 1.2). Moves use the one numeric template every canon creature
shares (creature_attacks MOVE1-3).

Usage: python -I tools/campaign/gen_humanoid_enemies.py [--check]
  --check  build in memory and compare with the file on disk; exit 1 when it differs (no writes).
"""
import argparse, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CANON = ROOT / 'data' / 'canon'
CAMP = ROOT / 'data' / 'campaign'
OUT = CAMP / 'humanoid_enemies.json'
REVISION = 'build-1-40 B0-data 2026-10-20 (provisional)'
LEVEL_CAP = 40
REGIONS = ('R01', 'R02', 'R03')

HUMANOIDS = {
    'HUM_CARGO_THIEF': {
        'name': 'Cargo thief', 'body': 'humanoid', 'aliases': ['PROV_CARGO_THIEF', 'ENEMY_CARGO_THIEF'],
        'standin_role': 'PROV_CARGO_THIEF',
        'canon_text': 'Specific cargo thieves: D01 Sorting Yard (two thieves, ch18) and the S77 theft camp holding Ketta\'s stamped load.',
        'surrender_at': 0.1, 'retreat_at': None,
        'end_note': 'People, not monsters: a genuine surrender at 10% health ends the fight (the ENEMY_SMUGGLER_LIEUTENANT rule).'},
    'HUM_HOSTILE_SCAVENGER': {
        'name': 'Hostile scavenger', 'body': 'animal', 'aliases': ['PROV_HOSTILE_SCAVENGER'],
        'standin_role': 'PROV_HOSTILE_SCAVENGER',
        'canon_text': 'Hostile scavengers (D02 minor threats; canon names no species).',
        'surrender_at': None, 'retreat_at': None,
        'end_note': 'Task D4 chose an animal body (a smaller, darker cousin of the CR004 stand-in). It keeps the HUM_ id because '
                    'it is one of the four canon-less enemy types; whether canon means people or animals is an open question.'},
    'HUM_SMUGGLING_WATCH': {
        'name': 'Smuggling watch', 'body': 'humanoid', 'aliases': ['PROV_SMUGGLING_WATCH', 'ENEMY_SMUGGLER_WATCH'],
        'standin_role': 'PROV_SMUGGLING_WATCH',
        'canon_text': 'Smuggling watch (D03): the Store Shell lookout, the smugglers in the cistern and the two ordinary '
                      'reinforcements the lieutenant\'s Loading Signal calls.',
        'surrender_at': 0.1, 'retreat_at': None,
        'end_note': 'People: surrender at 10% health like their lieutenant (PROVISIONAL; canon states it only for the lieutenant).'},
    'HUM_IVEN_ENFORCER': {
        'name': "Iven's enforcer", 'body': 'humanoid', 'aliases': [],
        'standin_role': 'HUM_IVEN_ENFORCER',
        'canon_text': "Iven's paid enforcers resist on the depot work approach (MQ06_03); they are paid rather than possessed "
                      'and a genuine surrender is accepted (ch08, ch32).',
        'surrender_at': 0.1, 'retreat_at': None,
        'end_note': 'Canon: accept a genuine surrender instead of requiring every person to die.'},
}
MOVE_NAMES = ['Testing Strike', 'Pressing Attack', 'Committed Attack']


def load(p: Path):
    return json.loads(p.read_text(encoding='utf-8'))


def find_key(o, key):
    """Every dict value stored under `key` anywhere inside `o`."""
    if isinstance(o, dict):
        for k, v in o.items():
            if k == key and isinstance(v, dict):
                yield v
            yield from find_key(v, key)
    elif isinstance(o, list):
        for v in o:
            yield from find_key(v, key)


def base_hp(lv: int) -> int:
    return 100 + 24 * (lv - 1)


def base_attack(lv: int) -> int:
    return 12 + 4 * (lv - 1)


def build() -> dict:
    creatures = [c for c in load(CANON / 'creatures.json') if c['level'] <= LEVEL_CAP and c['region'] in REGIONS]
    attacks = load(CANON / 'creature_attacks.json')
    template = sorted((a for a in attacks if a['creature'] == 'CR001'), key=lambda a: a['id'])
    assert len(template) == 3, 'creature_attacks: CR001 needs MOVE1-3'
    for a in attacks:   # the template is shared: every canon creature has the same MOVE1-3 numbers
        t = template[int(a['id'][-1]) - 1]
        assert all(a[k] == t[k] for k in ('tell_seconds', 'active_seconds', 'recovery_seconds', 'damage_coefficient', 'reach_m')), a['id']
    alias_of = {a: hid for hid, h in HUMANOIDS.items() for a in [hid] + h['aliases']}

    used = {hid: [] for hid in HUMANOIDS}   # (level, where)
    enc = load(CAMP / 'dungeon_encounters.json')
    for did, d in enc['dungeons'].items():
        for rid, r in d['rooms'].items():
            for e in r.get('encounters', []):
                hid = alias_of.get(e.get('creature'))
                if hid:
                    used[hid].append((int(e['level']), '%s %s x%d' % (did, rid, int(e.get('count', 1)))))
            calls = set()
            for rf in find_key(r.get('boss') or {}, 'reinforcements'):
                hid = alias_of.get(rf.get('creature'))
                if hid:
                    calls.add((hid, int(rf.get('count', 1))))
            for hid, n in sorted(calls):
                used[hid].append((int(d['ordinary_level']), '%s %s boss reinforcements x%d' % (did, rid, n)))
    for fn in ('stage_scripts_main.json', 'stage_scripts_side.json'):
        doc = load(CAMP / fn)
        for pid, p in doc.get('provisional_ids', {}).items():
            sp = p.get('spec') or {}
            hid = alias_of.get(sp.get('humanoid') or sp.get('creature'))
            if hid and sp.get('level') is not None:
                used[hid].append((int(sp['level']), '%s %s x%d' % (fn.replace('.json', ''), pid, int(sp.get('count', 1)))))

    rows = {}
    for hid, h in HUMANOIDS.items():
        levels = sorted({lv for lv, _ in used[hid]})
        assert levels, 'no encounter uses ' + hid
        ref_lv = levels[len(levels) // 2]
        near = min(creatures, key=lambda c: (abs(c['level'] - ref_lv), c['health_multiplier'], c['id']))
        moves = [{'id': '%s_MOVE%d' % (hid, i + 1), 'name': MOVE_NAMES[i], 'tell_s': t['tell_seconds'],
                  'active_s': t['active_seconds'], 'recover_s': t['recovery_seconds'], 'reach_m': t['reach_m'],
                  'coefficient': t['damage_coefficient'], 'template': t['id'].replace('CR001_', 'creature_attacks ')}
                 for i, t in enumerate(template)]
        stats = {}
        for lv in levels:
            stats[str(lv)] = {'hp': int(round(base_hp(lv) * 1.0)),
                              'move_damage': [int(round(base_attack(lv) * 1.0 * m['coefficient'])) for m in moves]}
        band = min(5, 1 + max(levels) // 10)
        rows[hid] = {
            'name': h['name'], 'label_text': 'STAND-IN: ' + h['name'], 'body': h['body'], 'provisional': True,
            'aliases': h['aliases'], 'standin_role': h['standin_role'], 'canon_text': h['canon_text'],
            'levels_used': levels, 'used_by': sorted(w for _, w in used[hid]),
            'hp_multiplier': 1.0, 'attack_multiplier': 1.0,
            'scale_ref': {'creature': near['id'], 'name': near['name'], 'level': near['level'],
                          'health_multiplier': near['health_multiplier'], 'attack_multiplier': near['attack_multiplier'],
                          'note': 'Nearest canon creature (levels 1-40, R01-R03) to level %d; for comparison only.' % ref_lv},
            'surrender_at': h['surrender_at'], 'retreat_at': h['retreat_at'], 'end_note': h['end_note'],
            'moves': moves, 'selection': template[0]['selection'], 'stats_by_level': stats,
            'material_band': band, 'drop_table': 'CAMP_' + hid,
        }
    return {
        'id': 'humanoid_enemies', 'revision': REVISION, 'provisional': True,
        'generated_by': 'tools/campaign/gen_humanoid_enemies.py',
        'note': 'One HUM_* id per canon-less enemy type (canon gives these no stat row). Resolve any actor id through '
                '"aliases" (PROV_* in data/dungeons/canon and dungeon_encounters, ENEMY_* from the first stand-in pass). '
                'Stand-ins: standin_role is a row role in data/campaign/asset_bindings.json, which also lists the HUM_ id as an '
                'alias. Loot: drop_table is a campaign table in data/economy/drops.json. Every value is ours: tune in playtest.',
        'formulas': {'hp': 'round((100 + 24*(L-1)) * hp_multiplier)  (ch01 line 35)',
                     'move_damage': 'round((12 + 4*(L-1)) * attack_multiplier * coefficient)  (ch01 line 35)',
                     'material_band': 'min(5, 1 + floor(highest level used / 10))',
                     'group_scaling': 'runtime, as dungeon_encounters.formulas.group_scaling'},
        'aliases': {a: hid for a, hid in sorted(alias_of.items()) if a != hid},
        'enemies': rows,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    x = ap.parse_args()
    text = json.dumps(build(), indent=1, ensure_ascii=False) + '\n'
    if x.check:
        same = OUT.exists() and OUT.read_text(encoding='utf-8') == text
        print('CHECK', 'OK' if same else 'DIFFERS: ' + OUT.relative_to(ROOT).as_posix())
        return 0 if same else 1
    OUT.write_text(text, encoding='utf-8', newline='\n')
    doc = json.loads(text)
    for hid, r in doc['enemies'].items():
        print(hid, 'levels', r['levels_used'], 'scale_ref', r['scale_ref']['creature'], 'band', r['material_band'])
    print('wrote', OUT.relative_to(ROOT).as_posix(), len(text), 'bytes')
    return 0


if __name__ == '__main__':
    sys.exit(main())
