"""One class curve for the campaign (build-1-40 task B0-data, 2026-10-20).

Two files held the same class XP table: res://data/campaign/class_curve.json (task A2; AdventureSkills reads it) and
res://data/campaign/catalog/class_curve.json (task D1; written by tools/canon_to_game.py, read by
tests/campaign/test_canon_data.gd). This tool merges both into ONE document and makes data/campaign/class_curve.json
the authoritative file. The catalog path gets a byte-identical mirror only because test_canon_data.gd still reads it;
when that test reads the authoritative path, move the catalog copy to _to_delete/ and drop MIRROR below.
tools/canon_to_game.py calls write_both() for its class curve, so a full regeneration keeps the two identical.

Usage: python -I tools/campaign/sync_class_curve.py [--check]
"""
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MAIN = ROOT / 'data' / 'campaign' / 'class_curve.json'
MIRROR = ROOT / 'data' / 'campaign' / 'catalog' / 'class_curve.json'
CANON_XP = ROOT / 'data' / 'canon' / 'xp_curves.json'
AUTHORITY = ('Authoritative file: res://data/campaign/class_curve.json (AdventureSkills reads it). '
             'res://data/campaign/catalog/class_curve.json is a byte-identical mirror kept only while '
             'tests/campaign/test_canon_data.gd reads that path; tools/campaign/sync_class_curve.py writes both.')
ORDER = ['note', 'authority', 'revision', 'generated_by', 'provisional', 'generated_utc', 'source', 'source_sha256',
         'canon_copy_matches', 'track', 'cap', 'campaign_level_cap', 'formula', 'base_stats', 'combat_xp_rule', 'counts',
         'levels']


def merge(d1: dict, a2: dict | None = None) -> dict:
    """The D1 catalog document (canon_to_game build_curves) plus the A2 provenance keys, checked against canon."""
    rows = [r for r in json.loads(CANON_XP.read_text(encoding='utf-8')) if r.get('track') == 'class']
    canon = {int(r['level']): int(r['cumulative_xp']) for r in rows}
    levels = d1['levels']
    matches = len(levels) == len(canon) and all(canon.get(int(r['level'])) == int(r['cumulative_xp']) for r in levels)
    if not matches:
        sys.exit('sync_class_curve: the class curve does not equal canon xp_curves.json (track class)')
    if a2 is not None and [int(r['cumulative_xp']) for r in a2.get('levels', [])] != [int(r['cumulative_xp']) for r in levels]:
        sys.exit('sync_class_curve: the two class curve files disagree; fix the source before merging')
    doc = dict(d1)
    doc.update({'authority': AUTHORITY,
                'generated_by': 'tools/canon_to_game.py (merged by tools/campaign/sync_class_curve.py)',
                'source': 'docs/review/full-game-design/data/xp_curves.json (copy: res://data/canon/xp_curves.json)',
                'source_sha256': hashlib.sha256(CANON_XP.read_bytes()).hexdigest(),
                'canon_copy_matches': True, 'track': 'class'})
    return {k: doc[k] for k in ORDER if k in doc} | {k: v for k, v in doc.items() if k not in ORDER}


def text_of(doc: dict) -> str:
    return json.dumps(doc, indent=1, ensure_ascii=False) + '\n'


def write_both(d1: dict) -> dict:
    doc = merge(d1)
    t = text_of(doc)
    for p in (MAIN, MIRROR):
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(t, encoding='utf-8', newline='\n')
    return doc


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--check', action='store_true')
    x = ap.parse_args()
    d1 = json.loads(MIRROR.read_text(encoding='utf-8'))
    a2 = json.loads(MAIN.read_text(encoding='utf-8'))
    t = text_of(merge(d1, a2))
    if x.check:
        bad = [p.relative_to(ROOT).as_posix() for p in (MAIN, MIRROR) if p.read_text(encoding='utf-8') != t]
        print('CHECK', 'OK' if not bad else 'DIFFERS: ' + ', '.join(bad))
        return 1 if bad else 0
    write_both(d1)
    print('wrote', MAIN.relative_to(ROOT).as_posix(), 'and its mirror', MIRROR.relative_to(ROOT).as_posix(), len(t), 'bytes')
    return 0


if __name__ == '__main__':
    sys.exit(main())
