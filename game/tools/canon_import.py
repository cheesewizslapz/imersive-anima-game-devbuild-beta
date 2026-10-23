#!/usr/bin/env python3
"""Canon data import (build-1-40, D1-canon-import, 2026-10-19).

Copies the typed .json files (never the .csv siblings, which keep lists as strings) of every canon data file that
levels 1-40 need from the design repo into res://data/canon/, byte for byte, and writes res://data/canon/manifest.json
with one sha256 per file. Canon is read-only: this script never writes into the design repo.

usage:  python -I tools/canon_import.py [--src <canon data folder>] [--check]
  --src    the canon data folder. Default: $ANIMA_CANON_DATA, else the sibling repo
           ../../imersive-anima-game-devbuild-beta/docs/review/full-game-design/data (relative to this game folder).
  --check  copy nothing; exit 1 when a copied file differs from canon or from the manifest.
Re-run it whenever canon changes; tools/canon_to_game.py then rebuilds res://data/campaign/catalog/ from these copies.
"""
import argparse, datetime, hashlib, json, os, shutil, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEST = ROOT / 'data' / 'canon'
REVISION = '2026-10-18-consolidated-v1'
SOURCE_LABEL = 'docs/review/full-game-design/data'   # repo-relative, never a personal path

# Why each group is needed (levels 1-40, the opening through MQ07 and the MQ08 entry at 40).
GROUPS = {
    'quests and story': [
        'main_quests', 'main_quest_stages', 'side_quests', 'side_conversations', 'opening_side_details',
        'quest_placement_bindings', 'quest_interactables', 'quest_branches', 'quest_recovery_contracts',
        'opening_scenes', 'opening_objects', 'main_conversations', 'main_scene_lines', 'dialogue_lines',
        'ambient_exchanges', 'riding_quests', 'riding_quest_stages', 'local_contracts', 'regional_event_contracts',
        'cinematic_scenes'],
    'people and places': [
        'npcs', 'living_world_profiles', 'settlements', 'settlement_blocks', 'settlement_districts',
        'settlement_streets', 'settlement_extents', 'placements', 'regions', 'regional_content_contracts',
        'world_level_policy', 'campaign_routes', 'terrain_fit', 'gravesite_candidates', 'protected_design_zones',
        'origins', 'peoples', 'factions', 'faction_rewards'],
    'opening (MQ01-MQ02)': [
        'opening_build_beats', 'opening_event_contracts', 'opening_dialogue_states', 'opening_build_dialogue',
        'opening_build_sites', 'opening_build_objects', 'opening_local_blocking', 'opening_grave_candidates',
        'opening_build_rewards', 'opening_reward_pools', 'opening_build_loadouts', 'opening_warrior_action_contracts',
        'opening_build_encounters', 'opening_clash_timeline', 'opening_content_subset', 'opening_crafting_access',
        'opening_build_acceptance', 'opening_closure_acceptance', 'opening_release_contract',
        'opening_system_contracts', 'opening_family_cast', 'opening_family_roles', 'opening_continuity_rules'],
    'creatures, encounters and dungeons': [
        'creatures', 'creature_attacks', 'special_encounter_actors', 'habitat_plan', 'wilderness_bosses',
        'natural_wilderness_layout', 'loot_tables', 'dungeons', 'dungeon_rooms', 'dungeon_room_connections',
        'death_recovery_rules', 'status_effects', 'status_rules'],
    'classes and abilities': [
        'classes', 'class_abilities', 'ability_targeting', 'ability_execution_contracts', 'class_level_book',
        'class_tree_nodes', 'class_point_progression', 'class_interaction_contracts', 'targeting_rules',
        'targeting_bindings', 'xp_curves'],
    'skills, items and crafting': [
        'skills', 'skill_level_book', 'skill_activity_specs', 'skill_utility_actions', 'skill_mastery_rewards',
        'items', 'recipes', 'rarity_rules', 'equipment_affixes', 'weapon_profiles', 'enhancements',
        'upgrade_recipes', 'consumable_contracts', 'craft_transaction_contract', 'station_contracts',
        'gathering_equipment_contract', 'regional_resource_tiers', 'material_acquisition', 'basic_supply_counters'],
    'vendors, services and riding': [
        'vendors', 'vendor_stock', 'shop_experiences', 'commerce_rules', 'class_trainers', 'licenses', 'mounts',
        'mount_acquisition_rules', 'review_runtime_contracts', 'companions', 'companion_acquisition_rules'],
    'revision': ['consolidation_revision'],
}


def default_src() -> Path:
    env = os.environ.get('ANIMA_CANON_DATA', '')
    if env:
        return Path(env)
    return ROOT.parents[1] / 'imersive-anima-game-devbuild-beta' / 'docs' / 'review' / 'full-game-design' / 'data'


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def rows_of(data) -> int:
    if isinstance(data, list):
        return len(data)
    if isinstance(data, dict) and isinstance(data.get('records'), list):
        return len(data['records'])
    return 1


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('--src', default=None)
    ap.add_argument('--check', action='store_true')
    a = ap.parse_args()
    src = Path(a.src) if a.src else default_src()
    if not src.is_dir():
        print('canon_import: canon data folder not found:', src, file=sys.stderr)
        return 2
    rev = json.loads((src / 'consolidation_revision.json').read_text(encoding='utf-8')).get('id', '')
    if rev != REVISION:
        print('canon_import: canon revision is %r, expected %r; update REVISION after review' % (rev, REVISION), file=sys.stderr)
        return 2
    names = [n for g in GROUPS.values() for n in g]
    if len(names) != len(set(names)):
        print('canon_import: a file is listed twice in GROUPS', file=sys.stderr)
        return 2
    missing = [n for n in names if not (src / (n + '.json')).is_file()]
    if missing:
        print('canon_import: missing canon json:', missing, file=sys.stderr)
        return 2
    if a.check:
        man = json.loads((DEST / 'manifest.json').read_text(encoding='utf-8'))
        bad = []
        for f in man['files']:
            p = DEST / f['file']
            if not p.is_file() or sha256(p) != f['sha256'] or sha256(src / f['file']) != f['sha256']:
                bad.append(f['file'])
        print('canon_import check: %d files, %d differ %s' % (len(man['files']), len(bad), bad))
        return 1 if bad else 0
    DEST.mkdir(parents=True, exist_ok=True)
    files = []
    for group, lst in GROUPS.items():
        for n in lst:
            s = src / (n + '.json')
            data = json.loads(s.read_text(encoding='utf-8'))   # must parse before it is copied
            d = DEST / (n + '.json')
            shutil.copyfile(s, d)
            h = sha256(d)
            if h != sha256(s):
                print('canon_import: copy mismatch', n, file=sys.stderr)
                return 1
            files.append({'file': n + '.json', 'group': group, 'source': SOURCE_LABEL + '/' + n + '.json',
                          'sha256': h, 'bytes': d.stat().st_size, 'rows': rows_of(data)})
    man = {
        'note': 'Verbatim copies of canon typed JSON (never the CSV siblings) for levels 1-40. Made by '
                'tools/canon_import.py; do not edit these files by hand. Canon is the design repo folder named in '
                '"source"; when it changes, re-run the import, then tools/canon_to_game.py.',
        'revision': REVISION,
        'generated_utc': datetime.datetime.now(datetime.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ'),
        'source': SOURCE_LABEL,
        'file_count': len(files),
        'total_bytes': sum(f['bytes'] for f in files),
        'files': files,
    }
    (DEST / 'manifest.json').write_text(json.dumps(man, indent=1, ensure_ascii=False) + '\n', encoding='utf-8')
    print('canon_import: %d files, %.1f MB -> %s (revision %s)' % (len(files), man['total_bytes'] / 1e6,
          DEST.relative_to(ROOT).as_posix(), REVISION))
    return 0


if __name__ == '__main__':
    sys.exit(main())
