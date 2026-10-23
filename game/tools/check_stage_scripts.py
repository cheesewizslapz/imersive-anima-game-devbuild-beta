"""Check campaign stage scripts against canon (build 1-40, schema in data/campaign/STAGE-SCHEMA.md).

Usage:
  python -I tools/check_stage_scripts.py [--canon DIR] [--strict-warnings] [FILE ...]

FILE defaults to data/campaign/stage_scripts_main.json and data/campaign/stage_scripts_side.json
(each only if present). --canon defaults to data/canon/ in this project; it may also be the canon
design data folder (docs/review/full-game-design/data in the studio repo). Read-only: writes nothing.
Exit code 0 when no errors (warnings allowed unless --strict-warnings).
"""
import argparse, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OBJECTIVE_TYPES = {'talk', 'goto', 'kill', 'collect', 'gather', 'craft', 'deliver', 'interact',
                   'escort', 'survive', 'dungeon', 'rest', 'choose'}
RECORD_KEYS = ['id', 'quest', 'stage', 'order', 'completes_stage', 'title', 'text', 'objective', 'giver',
               'turn_in', 'requires', 'grants', 'dialogue_ref', 'encounter_ref', 'level_band', 'urgency',
               'provisional', 'source']
PROV_KINDS = {'encounter', 'humanoid', 'object', 'marker'}
LEVEL_TOKEN = re.compile(r'^class_level>=(\d+)$')
FLOOR_FLAG = re.compile(r'^completion_level_floor_(\d+)$')
FORMULA_XP = 'formula:side_class_xp'
FORMULA_CU = 'formula:side_copper'


class Canon:
    def __init__(self, folder: Path):
        self.dir = folder
        self.missing = []

    def load(self, name, default=None):
        p = self.dir / (name + '.json')
        if not p.exists():
            self.missing.append(name)
            return [] if default is None else default
        return json.loads(p.read_text(encoding='utf-8'))

    def ids(self, name):
        d = self.load(name)
        if isinstance(d, dict):
            for key in ('records', 'sites', 'rows'):
                if isinstance(d.get(key), list):
                    d = d[key]; break
            else:  # dict keyed by id
                return {k for k, v in d.items() if isinstance(v, dict)}
        return {r['id'] for r in d if isinstance(r, dict) and 'id' in r}

    def build(self):
        self.main_quests = {q['id']: q for q in self.load('main_quests')}
        self.main_stages = {s['id']: s for s in self.load('main_quest_stages')}
        self.side_quests = {q['id']: q for q in self.load('side_quests')}
        self.riding_quests = {q['id']: q for q in self.load('riding_quests')}
        self.riding_stages = {s['id']: s for s in self.load('riding_quest_stages')}
        self.beats = {b['id']: b for b in self.load('opening_build_beats')}
        self.rewards = {r['stage']: r for r in self.load('opening_build_rewards')}
        self.npcs = self.ids('npcs') | self.ids('opening_family_roles')
        self.creatures = self.ids('creatures') | self.ids('special_encounter_actors')
        self.items = self.ids('items')
        self.recipes = self.ids('recipes')
        self.dungeons = self.ids('dungeons')
        self.rooms = self.ids('dungeon_rooms')
        self.skills = self.ids('skills')
        self.mounts = self.ids('mounts')
        self.pools = self.ids('opening_reward_pools')
        self.loadouts = self.ids('opening_build_loadouts')
        self.classes = self.ids('classes') or {'CL0%d' % i for i in range(1, 8)}
        # sites: full terrain_fit, or the reduced res://data/canon/sites_1_45.json
        self.sites = self.ids('terrain_fit') if (self.dir / 'terrain_fit.json').exists() else self.ids('sites_1_45')
        self.missing = [m for m in self.missing if m not in ('terrain_fit', 'sites_1_45')] + \
            ([] if self.sites else ['terrain_fit|sites_1_45'])
        self.objects = (self.ids('opening_build_objects') | self.ids('opening_objects') |
                        self.ids('opening_local_blocking') | self.ids('quest_interactables'))
        self.encounters = (self.ids('opening_build_encounters') | self.dungeons | self.ids('wilderness_bosses') |
                           self.ids('local_contracts') | self.ids('regional_event_contracts'))
        self.dialogue = (set(self.beats) | self.ids('opening_scenes') | self.ids('main_conversations') |
                         self.ids('main_scene_lines') | self.ids('side_conversations') |
                         set(self.riding_stages) | self.ids('dialogue_lines') | self.ids('opening_build_dialogue'))
        flags = set()
        for b in self.beats.values():
            flags.update(b.get('grants_flags', [])); flags.update(b.get('requires_all', []))
        for s in self.load('opening_scenes'):
            if s.get('completion_flag'): flags.add(s['completion_flag'])
        for o in self.load('opening_objects'):
            if o.get('state_key'): flags.add(o['state_key'])
        for s in self.riding_stages.values():
            if s.get('checkpoint'): flags.add(s['checkpoint'])
        for q in self.riding_quests.values():
            if q.get('reward_flag'): flags.add(q['reward_flag'])
        for sid in self.main_stages:
            flags.add(sid + '_complete')
        for qid in list(self.main_quests) + list(self.side_quests) + list(self.riding_quests):
            flags.add(qid + '_complete')
            for st in self.stage_list(qid):
                flags.add(st + '_complete')
        self.flags = flags
        self.any_id = (self.npcs | self.creatures | self.items | self.recipes | self.dungeons | self.rooms |
                       self.objects | self.sites | self.mounts | self.encounters)

    def quest(self, qid):
        if qid in self.main_quests: return 'main', self.main_quests[qid]
        if qid in self.side_quests: return 'side', self.side_quests[qid]
        if qid in self.riding_quests: return 'riding', self.riding_quests[qid]
        return None, None

    def stage_list(self, qid):
        kind, q = self.quest(qid)
        if kind == 'main': return list(q['stages'])
        if kind == 'side': return ['%s_%d' % (qid, i + 1) for i in range(len(q['stages']))]
        if kind == 'riding':
            return [s['id'] for s in sorted((s for s in self.riding_stages.values() if s['quest'] == qid),
                                            key=lambda s: s['order'])]
        return []

    def stage_text(self, qid, stage):
        kind, q = self.quest(qid)
        if kind == 'main': return self.main_stages.get(stage, {}).get('objective')
        if kind == 'riding': return self.riding_stages.get(stage, {}).get('objective')
        if kind == 'side':
            m = re.match(r'^%s_(\d+)$' % re.escape(qid), stage)
            if m and 1 <= int(m.group(1)) <= len(q['stages']): return q['stages'][int(m.group(1)) - 1]
        return None

    def levels(self, qid):
        kind, q = self.quest(qid)
        if kind in ('main', 'side'): return list(q['levels'])
        if kind == 'riding': return [q['level'], q['level']]
        return None


def side_xp(level):
    return int(round((180 + 35 * level + 4 * level * level) * 0.18))


class Checker:
    def __init__(self, canon):
        self.c = canon
        self.errors, self.warnings = [], []

    def err(self, where, msg): self.errors.append('%s: %s' % (where, msg))
    def warn(self, where, msg): self.warnings.append('%s: %s' % (where, msg))

    def run(self, files):
        docs = []
        for f in files:
            d = json.loads(Path(f).read_text(encoding='utf-8'))
            if isinstance(d, list):
                d = {'records': d, 'provisional_ids': {}, 'canon_budgets': {}}
            docs.append((Path(f).name, d))
        all_records = []
        prov_ids = {}
        for name, d in docs:
            if d.get('schema') not in (None, 'anima.stage_scripts/1'):
                self.err(name, 'unknown schema %r' % d.get('schema'))
            for pid, spec in (d.get('provisional_ids') or {}).items():
                if pid in self.c.any_id:
                    self.err(name, 'provisional id %s collides with a canon id' % pid)
                if not isinstance(spec, dict) or spec.get('kind') not in PROV_KINDS:
                    self.err(name, 'provisional id %s needs kind in %s' % (pid, sorted(PROV_KINDS)))
                    continue
                prov_ids[pid] = spec
            for r in d.get('records', []):
                all_records.append((name, r))
        self.prov_ids = prov_ids
        ids = {}
        for name, r in all_records:
            rid = r.get('id', '?')
            if rid in ids: self.err(name, 'duplicate record id %s (also in %s)' % (rid, ids[rid]))
            ids[rid] = name
        self.record_ids = set(ids)
        self.granted_by = {}
        for name, r in all_records:
            for fl in (r.get('grants') or {}).get('flags', []):
                self.granted_by.setdefault(fl, set()).add(r.get('quest'))
        for name, r in all_records:
            self.check_record(name, r)
        self.check_specs()
        for name, d in docs:
            self.check_quests(name, d, [r for n, r in all_records if n == name])
        self.check_flag_order(all_records)
        return all_records

    # ---------- per record ----------
    def ref_ok(self, rid, value, pool, prov, kinds=None):
        if value in pool: return True
        spec = self.prov_ids.get(value)
        if spec and (kinds is None or spec.get('kind') in kinds):
            if not prov: self.err(rid, '%s is a provisional id but the record is not provisional' % value)
            return True
        return False

    def flag_ok(self, flag):
        if flag in self.c.flags: return True
        if flag.endswith('_done') and flag[:-5] in self.record_ids: return True
        if FLOOR_FLAG.match(flag): return True
        return False

    def check_record(self, fname, r):
        rid = '%s/%s' % (fname, r.get('id', '?'))
        missing = [k for k in RECORD_KEYS if k not in r]
        if missing:
            self.err(rid, 'missing fields %s' % missing); return
        if not isinstance(r['objective'], dict) or not isinstance(r['grants'], dict) or not isinstance(r['requires'], list):
            self.err(rid, 'objective and grants must be objects, requires a list'); return
        prov = bool(r['provisional'])
        if prov and not str(r.get('provisional_notes', '')).strip():
            self.err(rid, 'provisional record needs provisional_notes')
        qid = r['quest']
        kind, q = self.c.quest(qid)
        if not kind:
            self.err(rid, 'unknown quest %s' % qid); return
        stages = self.c.stage_list(qid)
        if r['stage'] not in stages:
            self.err(rid, 'stage %s is not a canon stage of %s' % (r['stage'], qid))
        else:
            canon_text = self.c.stage_text(qid, r['stage'])
            if canon_text is not None and r['text'] != canon_text:
                self.err(rid, 'text is not the canon objective verbatim')
        if self.c.levels(qid) != list(r['level_band']):
            self.err(rid, 'level_band %s != canon %s' % (r['level_band'], self.c.levels(qid)))
        if kind == 'main' and r['stage'] in self.c.main_stages and r['urgency'] != self.c.main_stages[r['stage']]['urgency']:
            self.err(rid, 'urgency differs from canon')
        # giver
        canon_giver = q.get('giver') or q.get('actor')
        if r['giver'] != canon_giver:
            if r.get('canon_giver') != canon_giver:
                self.err(rid, 'giver %s != canon %s (set canon_giver to override)' % (r['giver'], canon_giver))
            elif not prov and not q.get('giver_override'):
                self.err(rid, 'giver override must be provisional')
        if r['giver'] not in self.c.npcs: self.err(rid, 'giver %s not in npcs' % r['giver'])
        if r['turn_in'] is not None and r['turn_in'] not in self.c.npcs:
            self.err(rid, 'turn_in %s not in npcs' % r['turn_in'])
        # objective
        o = r['objective']
        t = o.get('type')
        if t not in OBJECTIVE_TYPES: self.err(rid, 'objective type %r' % t)
        if not isinstance(o.get('count'), int) or o['count'] < 1: self.err(rid, 'objective count must be int >= 1')
        if not isinstance(o.get('radius_m'), (int, float)) or o['radius_m'] <= 0: self.err(rid, 'radius_m must be > 0')
        site = o.get('site_id')
        if site is None:
            if t == 'goto': self.err(rid, 'goto needs site_id')
        elif not self.ref_ok(rid, site, self.c.sites, prov, {'marker'}):
            self.err(rid, 'site_id %s not a canon site' % site)
        targets = o.get('targets', [])
        pools = {'talk': self.c.npcs, 'escort': self.c.npcs | self.c.objects,
                 'kill': self.c.creatures, 'dungeon': self.c.dungeons | self.c.rooms,
                 'craft': self.c.recipes, 'gather': self.c.items}
        pool = pools.get(t, self.c.any_id)
        kinds = {'kill': {'humanoid'}, 'talk': set(), 'craft': set(), 'gather': set()}.get(t, {'object', 'marker', 'humanoid'})
        for tg in targets:
            if not self.ref_ok(rid, tg, pool, prov, kinds):
                self.err(rid, '%s target %s not found in canon' % (t, tg))
        if t in ('talk', 'interact', 'collect', 'deliver', 'kill', 'dungeon', 'craft', 'gather', 'escort', 'choose', 'rest') and not targets:
            self.err(rid, '%s needs targets' % t)
        if t in ('talk', 'interact') and o.get('count', 0) > len(targets):
            self.err(rid, 'count %s exceeds distinct targets' % o.get('count'))
        if t == 'choose' and not o.get('options'):
            self.err(rid, 'choose needs options')
        # refs
        if r['dialogue_ref'] is not None and r['dialogue_ref'] not in self.c.dialogue:
            self.err(rid, 'dialogue_ref %s not found' % r['dialogue_ref'])
        if r['encounter_ref'] is not None and not self.ref_ok(rid, r['encounter_ref'], self.c.encounters, prov, {'encounter'}):
            self.err(rid, 'encounter_ref %s not found' % r['encounter_ref'])
        # requires
        for req in r['requires']:
            m = LEVEL_TOKEN.match(req)
            if m:
                lvl = int(m.group(1))
                need = q.get('minimum_overall_level') if kind == 'main' else (q.get('level') if kind == 'riding' else None)
                if need is not None and lvl != need:
                    self.err(rid, '%s != canon minimum level %s' % (req, need))
                elif need is None:
                    self.warn(rid, '%s has no canon level gate to compare' % req)
            elif not self.flag_ok(req):
                self.err(rid, 'requires unknown flag %s' % req)
        # grants
        g = r['grants']
        for k in ('class_xp', 'copper', 'items', 'skill_xp', 'flags'):
            if k not in g: self.err(rid, 'grants missing %s' % k)
        for it in g.get('items', []):
            if it.get('id') not in self.c.items: self.err(rid, 'item %s not in items' % it.get('id'))
            if not isinstance(it.get('qty'), int) or it['qty'] < 1: self.err(rid, 'item qty must be int >= 1')
        for sx in g.get('skill_xp', []):
            if sx.get('skill') not in self.c.skills: self.err(rid, 'skill %s not in skills' % sx.get('skill'))
        for fl in g.get('flags', []):
            if not self.flag_ok(fl): self.err(rid, 'grants unknown flag %s' % fl)
            m = FLOOR_FLAG.match(fl)
            if m:
                floor = q.get('completion_level_floor') if kind == 'main' else None
                if floor != int(m.group(1)):
                    self.err(rid, '%s does not match canon completion_level_floor %s' % (fl, floor))
        if g.get('flags') and r['stage'] + '_complete' in g['flags'] and not r['completes_stage'] and kind != 'side':
            self.err(rid, 'grants %s_complete but completes_stage is false' % r['stage'])
        eq = g.get('equipment_choice')
        if eq:
            pool_id = eq.get('pool', '')
            if pool_id.startswith('EQUIP_BAND:'):
                band = pool_id.split(':', 1)[1]
                if not any(i.startswith(band + '_') for i in self.c.items):
                    self.err(rid, 'equipment band %s has no items' % band)
            elif '{class}' in pool_id:
                miss = [c for c in sorted(self.c.classes) if pool_id.replace('{class}', c) not in self.c.pools]
                if miss: self.err(rid, 'equipment pool %s missing for %s' % (pool_id, miss))
            elif pool_id not in self.c.pools:
                self.err(rid, 'equipment pool %s not found' % pool_id)
            fcr = (q.get('first_clear_reward') or '')
            if kind == 'main' and fcr and eq.get('rarity') != fcr[0]:
                self.err(rid, 'equipment rarity %s != canon %s' % (eq.get('rarity'), fcr))
        lo = g.get('loadout')
        if lo:
            miss = [c for c in sorted(self.c.classes) if lo.replace('{class}', c) not in self.c.loadouts]
            if miss: self.err(rid, 'loadout %s missing for %s' % (lo, miss))
        # opening beats must match canon exactly
        if r['id'] in self.c.beats:
            b = self.c.beats[r['id']]
            if b['stage'] != r['stage']: self.err(rid, 'beat stage != canon')
            if list(b['requires_all']) != list(r['requires']): self.err(rid, 'beat requires != canon requires_all')
            extra = [f for f in g.get('flags', []) if f not in b['grants_flags']]
            if [f for f in g.get('flags', []) if f in b['grants_flags']] != list(b['grants_flags']) or extra:
                self.err(rid, 'beat flags != canon grants_flags')
            if bool(b['completes_stage']) != bool(r['completes_stage']): self.err(rid, 'beat completes_stage != canon')
            rw = self.c.rewards.get(b['stage'])
            want = (rw['class_xp'], rw['currency_copper']) if (rw and b['completes_stage']) else (0, 0)
            if (g.get('class_xp'), g.get('copper')) != want:
                self.err(rid, 'beat reward %s != canon receipt %s' % ((g.get('class_xp'), g.get('copper')), want))

    def check_specs(self):
        for pid, spec in self.prov_ids.items():
            s = spec.get('spec') or {}
            if spec['kind'] == 'encounter':
                if not s: self.err(pid, 'provisional encounter needs spec'); continue
                actor = s.get('creature') or s.get('humanoid')
                if not actor: self.err(pid, 'spec needs creature or humanoid')
                elif actor not in self.c.creatures and self.prov_ids.get(actor, {}).get('kind') != 'humanoid':
                    self.err(pid, 'spec actor %s unknown' % actor)
                if s.get('site_id') and s['site_id'] not in self.c.sites: self.err(pid, 'spec site %s unknown' % s['site_id'])
                if s.get('room') and s['room'] not in self.c.rooms: self.err(pid, 'spec room %s unknown' % s['room'])
                if not isinstance(s.get('count'), int) or s['count'] < 1: self.err(pid, 'spec count must be int >= 1')

    # ---------- per quest ----------
    def check_quests(self, fname, doc, records):
        by_q = {}
        for r in records:
            if 'quest' in r: by_q.setdefault(r['quest'], []).append(r)
        budgets = doc.get('canon_budgets') or {}
        for qid, rs in by_q.items():
            where = '%s/%s' % (fname, qid)
            kind, q = self.c.quest(qid)
            if not kind: continue
            orders = [r.get('order') for r in rs]
            if orders != list(range(1, len(rs) + 1)):
                self.err(where, 'order must be 1..%d in file order, got %s' % (len(rs), orders))
            stages = self.c.stage_list(qid)
            idx = [stages.index(r['stage']) for r in rs if r.get('stage') in stages]
            if idx != sorted(idx): self.err(where, 'stages out of canon order')
            for st in stages:
                srs = [r for r in rs if r.get('stage') == st]
                if not srs:
                    self.err(where, 'canon stage %s has no record' % st); continue
                done = [r for r in srs if r.get('completes_stage')]
                if len(done) != 1: self.err(where, 'stage %s needs exactly one completes_stage record' % st)
                elif done[0] is not srs[-1]: self.err(where, 'stage %s completes before its last record' % st)
            givers = {r.get('giver') for r in rs}
            if len(givers) != 1: self.err(where, 'giver differs between records: %s' % sorted(givers))
            # prerequisite
            pre = q.get('prerequisite') if kind in ('main', 'side') else None
            if pre:
                pre_stages = self.c.stage_list(pre)
                want = (pre_stages[-1] + '_complete') if pre_stages else pre + '_complete'
                first_req = rs[0].get('requires', [])
                if want not in first_req and (pre + '_complete') not in first_req:
                    self.err(where, 'first record must require %s (canon prerequisite %s)' % (want, pre))
            # budgets
            xs = [r['grants'].get('class_xp', 0) for r in rs]
            cs = [r['grants'].get('copper', 0) for r in rs]
            if kind == 'main':
                want = (q['class_xp'], q['reward_currency_copper'])
                got = (sum(x for x in xs if isinstance(x, int)), sum(c for c in cs if isinstance(c, int)))
                if any(not isinstance(v, int) for v in xs + cs): self.err(where, 'main rewards must be integers')
                if got != want: self.err(where, 'rewards %s != canon budget %s' % (got, want))
                if 'item choice' in (q.get('first_clear_reward') or ''):
                    n = sum(1 for r in rs if r['grants'].get('equipment_choice'))
                    if n != 1: self.err(where, 'expected exactly one equipment_choice, got %d' % n)
            elif kind == 'riding':
                if sum(x for x in xs if isinstance(x, int)) or sum(c for c in cs if isinstance(c, int)):
                    self.err(where, 'riding quests grant no class XP or copper in canon')
                if q.get('reward_flag') and not any(q['reward_flag'] in r['grants'].get('flags', []) for r in rs):
                    self.err(where, 'reward_flag %s never granted' % q['reward_flag'])
            elif kind == 'side':
                self.check_side_budget(where, q, xs, cs)
            b = budgets.get(qid)
            if b and kind == 'main' and (b.get('class_xp'), b.get('copper')) != (q['class_xp'], q['reward_currency_copper']):
                self.err(where, 'canon_budgets block differs from canon main_quests')
            if b and kind == 'side' and b.get('formula') not in (None, 'side'):
                self.err(where, 'side canon_budgets formula must be "side"')

    def check_side_budget(self, where, q, xs, cs):
        if FORMULA_XP in xs or FORMULA_CU in cs:
            ok = (xs.count(FORMULA_XP) == 1 and cs.count(FORMULA_CU) == 1 and
                  all(x in (0, FORMULA_XP) for x in xs) and all(c in (0, FORMULA_CU) for c in cs))
            if not ok: self.err(where, 'formula rewards must appear once each, 0 elsewhere')
            return
        if any(not isinstance(v, int) for v in xs + cs):
            self.err(where, 'side rewards must be integers or the formula tokens'); return
        lo, hi = q['levels']
        tx, tc = sum(xs), sum(cs)
        if not any(tx == side_xp(L) and tc == (15 + 2 * L) * 100 for L in range(lo, hi + 1)):
            self.err(where, 'rewards (%d XP, %d copper) match the side formula at no level in %s' % (tx, tc, q['levels']))

    # ---------- flag order across quests ----------
    def check_flag_order(self, all_records):
        by_q = {}
        for name, r in all_records:
            if 'quest' in r: by_q.setdefault(r['quest'], []).append((name, r))
        for qid, rs in by_q.items():
            seen = set()
            for name, r in rs:
                for req in r.get('requires', []):
                    if LEVEL_TOKEN.match(req): continue
                    granters = self.granted_by.get(req, set())
                    if req in seen: continue
                    if granters - {qid}: continue
                    if qid in granters:
                        self.err('%s/%s' % (name, r['id']), 'requires %s before any earlier record of %s grants it' % (req, qid))
                    elif self.flag_ok(req):
                        self.warn('%s/%s' % (name, r['id']), 'requires %s, which no loaded record grants' % req)
                seen.update((r.get('grants') or {}).get('flags', []))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('files', nargs='*')
    ap.add_argument('--canon', default=str(ROOT / 'data' / 'canon'))
    ap.add_argument('--strict-warnings', action='store_true')
    a = ap.parse_args()
    files = a.files or [str(p) for p in (ROOT / 'data/campaign/stage_scripts_main.json',
                                         ROOT / 'data/campaign/stage_scripts_side.json') if p.exists()]
    if not files:
        print('STAGE CHECK FAIL: no stage script files'); return 1
    canon = Canon(Path(a.canon))
    if not canon.dir.exists():
        print('STAGE CHECK FAIL: canon folder not found: %s' % canon.dir); return 1
    canon.build()
    ck = Checker(canon)
    recs = ck.run(files)
    if canon.missing:
        ck.warn('canon', 'files not found (their references were not checked): %s' % ', '.join(sorted(set(canon.missing))))
    for w in ck.warnings: print('WARN ', w)
    for e in ck.errors: print('ERROR', e)
    quests = {}
    for name, r in recs:
        quests.setdefault(name, {}).setdefault(r.get('quest'), [0, 0])
        quests[name][r.get('quest')][0] += 1
        quests[name][r.get('quest')][1] += 1 if r.get('provisional') else 0
    for name, qs in quests.items():
        n = sum(v[0] for v in qs.values()); p = sum(v[1] for v in qs.values())
        print('%s: %d records, %d quests, provisional %d (%.1f%%)' % (name, n, len(qs), p, 100.0 * p / max(n, 1)))
    n = len(recs); p = sum(1 for _, r in recs if r.get('provisional'))
    fail = ck.errors or (a.strict_warnings and ck.warnings)
    print('STAGE CHECK %s: %d files, %d records, %d errors, %d warnings, provisional %d/%d (%.1f%%)' % (
        'FAIL' if fail else 'PASS', len(files), n, len(ck.errors), len(ck.warnings), p, n, 100.0 * p / max(n, 1)))
    return 1 if fail else 0


if __name__ == '__main__':
    sys.exit(main())
