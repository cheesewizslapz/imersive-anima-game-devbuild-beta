"""Add the campaign loot tables to res://data/economy/drops.json (build-1-40 task B0-data, 2026-10-20). PROVISIONAL.

Writes three kinds of table into drops.json "tables" (every one carries "campaign": true) and leaves every legacy table,
pool, curve and size untouched:
  LOOT_D13, LOOT_D01, LOOT_D02, LOOT_D03   the canon row held in each res://data/dungeons/canon/D*.json "loot"
  LOOT_W01, LOOT_W02                       the canon rows in res://data/canon/loot_tables.json (wilderness bosses)
  CAMP_SPECIES_<CR id>                     ordinary kills of each species in creatures_campaign (canon: "ordinary family
                                           uses normal enemy rates"; canon gives no rate, so the numbers are ours)
  CAMP_HUM_<id>                            the four canon-less enemies in data/campaign/humanoid_enemies.json

Campaign tables are legacy-safe: "rolls" [0, 0], no pools and no currency, so the legacy Drops autoload rolls nothing
from them (it also skips campaign-owned actors). The campaign encounter path reads each table's "grant" (typed, every id
resolves in res://data/campaign/catalog/items_campaign.json) and, for LOOT_*, the verbatim "canon" row.
Copper: 1 silver = 100 copper (12,000 copper = 1 gold 20 silver).

Usage: python -I tools/campaign/gen_campaign_drops.py [--check]
"""
import argparse, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DROPS = ROOT / 'data' / 'economy' / 'drops.json'
ITEMS = ROOT / 'data' / 'campaign' / 'catalog' / 'items_campaign.json'
CREATURES = ROOT / 'data' / 'campaign' / 'catalog' / 'creatures_campaign.json'
HUMANOIDS = ROOT / 'data' / 'campaign' / 'humanoid_enemies.json'
DUNGEONS = ROOT / 'data' / 'dungeons' / 'canon'
CANON = ROOT / 'data' / 'canon'
REVISION = 'build-1-40 B0-data 2026-10-20 (provisional)'
SILVER = 100

# Local common materials per loot source (PROVISIONAL picks; {b} = the band). Canon: "3 matching local common units".
# Material band (fix round): the boss's canon creatures.json material_band; a boss with no canon creature row (the D03
# lieutenant) uses ceil(level / 10) clamped into its region's dominant_material_tiers. A unit is "local" only when
# SOURCE_<unit id> is in the boss region's regional_resource_tiers source_ids. Carcass units (hunting product, protein)
# come off the boss's own body, so for a creature boss they count as local at the creature's band even where the region
# has no node at that band (only W01 needs this: CR021 is band 3, R01 nodes are band 1). The equipment pool stays at the
# equip-level band (EQ_0n equip_level 1/10/20/30/40) = band_for(level).
LOCAL = {
    'D13': ['M_FORAGING_0{b}', 'M_WOODCUTTING_0{b}', 'M_HUNTING_0{b}'],      # Rootshelter Grotto: roots, garden edge
    'D01': ['M_MINING_0{b}', 'MAT_0{b}_STONE', 'MAT_0{b}_CLAY'],              # Lantern Quarry
    'D02': ['M_MINING_0{b}', 'M_WOODCUTTING_0{b}', 'MAT_0{b}_STONE'],         # Watchtower Lower Halls: work bays
    'D03': ['M_FISHING_0{b}', 'MAT_0{b}_SAND', 'MAT_0{b}_CLAY'],              # Underford Cistern
    'W01': ['M_HUNTING_0{b}', 'MAT_0{b}_PROTEIN', 'M_WOODCUTTING_0{b}'],      # Tervuun, R01 woodland
    'W02': ['M_HUNTING_0{b}', 'MAT_0{b}_PROTEIN', 'M_FORAGING_0{b}'],         # Vareshan, R02 ravine
}
CARCASS = ('M_HUNTING_0{b}', 'MAT_0{b}_PROTEIN')
HUMANOID_MATS = {'humanoid': ['MAT_0{b}_FITTING', 'MAT_0{b}_CLOTH'], 'animal': ['M_HUNTING_0{b}', 'MAT_0{b}_PROTEIN']}


def load(p: Path):
    return json.loads(p.read_text(encoding='utf-8'))


def band_for(level: int) -> int:
    return max(1, min(5, 1 + level // 10))


def safe(extra: dict) -> dict:
    """Legacy Drops keys that make roll_table give nothing (no curve rolls, no pools, no shards)."""
    t = {'campaign': True, 'provisional': True, 'rolls': [0, 0], 'guaranteed': {}, 'pools': [], 'currency': [0, 0],
         'currency_chance': 0.0}
    t.update(extra)
    return t


def build(drops: dict) -> dict:
    items = {i['id']: i for i in load(ITEMS)['items']}
    kinds = load(CREATURES)['kinds']
    canon_cr = {c['id']: c for c in load(CANON / 'creatures.json')}
    canon_loot = {r['id']: r for r in load(CANON / 'loot_tables.json')}
    tiers = {r['region']: r for r in load(CANON / 'regional_resource_tiers.json')}

    def need(i: str) -> str:
        assert i in items, 'not in items_campaign: ' + i
        return i

    def eq_pool(band: int) -> list:
        return sorted(i for i, r in items.items() if i.startswith('EQ_') and int(r.get('material_band', 0)) == band)

    owner = {}   # drop_table -> the creatures_campaign kind that carries it (its level sets the band and the copper)
    for k, v in kinds.items():
        if v.get('drop_table'):
            owner.setdefault(v['drop_table'], (k, v))

    out = {}
    # --- boss and wilderness boss tables (canon rows) ---
    sources = {}
    for did in ('D13', 'D01', 'D02', 'D03'):
        loot = load(DUNGEONS / ('%s.json' % did)).get('loot', {})
        for lid, row in loot.items():
            sources[lid] = (did, row, 'res://data/dungeons/canon/%s.json loot' % did)
    for wid in ('W01', 'W02'):
        lid = 'LOOT_' + wid
        sources[lid] = (wid, canon_loot[lid], 'res://data/canon/loot_tables.json')
    for lid, (src, row, where) in sources.items():
        assert canon_loot.get(lid) == row, lid + ': the copy differs from canon loot_tables.json'
        k, v = owner[lid]
        lv = int(v['level'])
        eb = band_for(lv)                       # equip-level band (equipment pool only)
        reg = v['region']
        rt = tiers[reg]
        cid = v.get('canon_id', '')
        if cid in canon_cr:
            b = int(canon_cr[cid]['material_band'])
            band_from = 'canon creatures.json %s material_band' % cid
        else:
            b = max(min(rt['dominant_material_tiers']), min(max(rt['dominant_material_tiers']), -(-lv // 10)))
            band_from = 'no canon creature row (%s): ceil(level %d / 10) clamped to %s dominant_material_tiers %s' % (
                cid, lv, reg, rt['dominant_material_tiers'])
        srcs = set(rt['source_ids'])
        picks, carcass = [], []
        for x in LOCAL[src]:
            u = x.format(b=b)
            if 'SOURCE_' + u in srcs:
                picks.append(need(u))
            elif cid in canon_cr and x in CARCASS:
                picks.append(need(u))
                carcass.append(u)
        assert len(picks) >= 2, '%s: fewer than 2 local units at band %d in %s' % (lid, b, reg)
        rule = 'canon: 3 matching local common units. Ours: which units; each is a %s source (regional_resource_tiers)' % reg
        if carcass:
            rule += '; %s come off the boss itself (carcass units at its band; %s has no band-%d node)' % (
                ', '.join(carcass), reg, b)
        out[lid] = safe({
            'size': 'boss', 'safe_zone_ok': True,
            'note': 'Canon %s (%s). Rolled by the campaign encounter path only; legacy Drops gives nothing here.' % (lid, where),
            'canon': row,
            'grant': {
                'level': lv, 'level_from': 'creatures_campaign kind %s' % k, 'region': reg,
                'material_band': b, 'material_band_from': band_from, 'equip_band': eb,
                'materials': {'count': 3, 'choose_from': picks, 'rule': rule},
                'component_token': {'id': need('BOSS_TOKEN_0%d' % b), 'count': 1,
                                    'rule': 'canon: 1 band upgrade-component choice token (exchanged for BOSS_COMPONENT_0%d)' % b},
                'equipment': {'count': int(row['guaranteed_equipment_count']), 'pool': eq_pool(eb), 'band': eb,
                              'base_roll': row['base_roll'], 'bonus_roll': row['bonus_roll'],
                              'rule': 'canon: matching equip-level band, at least one usable option for every class'},
                'copper': {'formula': '(5 + 2 * encounter level) silver * 100', 'at_level': (5 + 2 * lv) * SILVER},
            }})
    # --- ordinary species kills ---
    for k, v in sorted(kinds.items()):
        if v.get('variant') != 'species':
            continue
        cid = v['canon_id']
        lv = int(v['level'])
        b = int(v.get('material_band') or band_for(lv))
        elite = float(canon_cr[cid]['health_multiplier']) > 2.0
        mats = [{'id': need('M_HUNTING_0%d' % b), 'chance': 1.0 if elite else 0.35, 'count': [1, 2] if elite else [1, 1]},
                {'id': need('MAT_0%d_PROTEIN' % b), 'chance': 0.5 if elite else 0.25, 'count': [1, 1]}]
        g = {'level': lv, 'material_band': b, 'materials': mats,
             'copper': {'chance': 1.0 if elite else 0.6, 'range': [5 * lv, 10 * lv] if elite else [lv, 3 * lv]},
             'rule': 'canon creatures.json loot: "%s" Canon gives no ordinary rate: chances and copper are ours.' % canon_cr[cid]['loot']}
        if elite:
            g['equipment'] = {'chance': 0.05, 'count': 1, 'pool': eq_pool(b), 'base_roll': canon_loot['LOOT_W01']['base_roll'],
                              'bonus_roll': {'none': 100}, 'rule': 'ours: boss-class family (health x8), not a named boss'}
        out['CAMP_SPECIES_' + cid] = safe({
            'size': 'large' if elite else 'medium', 'species': cid, 'kind': k,
            'note': 'Ordinary %s kills (%s, level %d). Provisional campaign table; legacy Drops gives nothing here.' % (canon_cr[cid]['name'], cid, lv),
            'grant': g})
    # --- canon-less enemies ---
    for hid, h in load(HUMANOIDS)['enemies'].items():
        b = int(h['material_band'])
        lv = max(h['levels_used'])
        mats = [{'id': need(x.format(b=b)), 'chance': 0.2, 'count': [1, 1]} for x in HUMANOID_MATS[h['body']]]
        out[h['drop_table']] = safe({
            'size': 'medium', 'humanoid': hid,
            'note': '%s (%s). Provisional campaign table; quest cargo comes from the stage script, never from this roll.' % (h['name'], hid),
            'grant': {'level': lv, 'material_band': b, 'materials': mats,
                      'copper': {'chance': 0.8 if h['body'] == 'humanoid' else 0.0, 'range': [2 * lv, 6 * lv]},
                      'rule': 'ours: canon gives these enemies no loot row'}})

    tables = {k: v for k, v in drops['tables'].items() if not (isinstance(v, dict) and v.get('campaign'))}
    tables.update(out)
    doc = dict(drops)
    doc['tables'] = tables
    doc['campaign_tables'] = {
        'revision': REVISION, 'generated_by': 'tools/campaign/gen_campaign_drops.py', 'provisional': True,
        'note': 'Tables with "campaign": true belong to the build-1-40 campaign (LOOT_* canon rows, CAMP_SPECIES_*, CAMP_HUM_*). '
                'Legacy Drops rolls nothing from them (rolls [0,0], no pools, no currency). Read "grant" for the typed payout; '
                'every item id is in data/campaign/catalog/items_campaign.json; copper is integer copper (1 silver = 100).',
        'ids': sorted(out)}
    return doc


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    x = ap.parse_args()
    drops = load(DROPS)
    text = json.dumps(build(drops), indent=1, ensure_ascii=False)   # the file's own style: indent 1, no final newline
    if x.check:
        same = DROPS.read_text(encoding='utf-8') == text
        print('CHECK', 'OK' if same else 'DIFFERS: data/economy/drops.json')
        return 0 if same else 1
    DROPS.write_text(text, encoding='utf-8', newline='\n')
    print('wrote data/economy/drops.json; campaign tables:', ', '.join(json.loads(text)['campaign_tables']['ids']))
    return 0


if __name__ == '__main__':
    sys.exit(main())
