# res://data/campaign/ — the campaign's typed data layer (levels 1-40)

PROVISIONAL (build 1-40, started 2026-10-19). Two layers feed the campaign:

1. **`res://data/canon/`**: verbatim copies of canon typed JSON (revision `2026-10-18-consolidated-v1`). Never edit
   them by hand. Source: the design repo folder `docs/review/full-game-design/data/` (the `.json` files only; the
   `.csv` siblings keep lists as strings and are never copied). `manifest.json` lists each file with its group, rows,
   bytes and sha256. Made by `tools/canon_import.py` (`--check` compares the copies with canon and the manifest).
2. **`res://data/campaign/`** (this folder): our layer. It converts or extends canon into the shapes the game code
   reads. Canon wins on every id and number; anything we chose is labelled provisional.

Rebuild after a canon change, from the game folder:

```
python -I tools/canon_import.py
python -I tools/canon_to_game.py
```

`canon_to_game.py` reads only `data/canon/` (it checks every sha256 against the manifest first) and the existing
`data/life/monsters.json` (stand-in models). Test: `tests/campaign/test_canon_data.gd` (suite job `canon_data`,
prefix `CANONDATA`, tier smoke).

## catalog/ (written by tools/canon_to_game.py)

| File | What it holds | Canon source |
|---|---|---|
| `items_campaign.json` | Every item a player can get up to level 40: all canon items of material bands 1-5 (EQ_01..EQ_05 gear, tools, materials, meals, brews, buildings, enhancements, boss claims and components, trinkets) plus every item a level-40 source names (R01-R03 vendor stock, the two mounts sold there, tier 1-5 recipes, the opening subset, starter kits, reward pools, `ITEM_HOME_KEEPSAKE`, `M_HUNTING_01`, `ITEM_FIELD_LANTERN`). Records use the `data/inventory/items.json` shape (`id, name, category, stack, picture, shape, colour`); gear also has the `data/gear/items.json` keys (`slot, kind, model, fit, loot_only`). `opening` holds the seven starter kits and the MQ01/MQ02 reward pools. | `items`, `opening_content_subset`, `opening_build_loadouts`, `opening_reward_pools`, `rarity_rules`, `vendor_stock`, `recipes` |
| `recipes_campaign.json` | All recipes of material tier 1-5 (general-skill levels 1-49): station, skill, skill level, `inputs` and `outputs` as `{item_id: count}`, seconds, XP. `stations` lists the 10 stations used. | `recipes`, `skills` |
| `class_abilities.json` | The 7 classes (name, resource, resource max) and their 98 techniques up to class level 40: level, kind (signature or tree), cost, cooldown, range, targeting mode and fallback, coefficient, effect. `runner` is `pending` on every row: no campaign runtime executes them yet. | `classes`, `class_abilities`, `ability_execution_contracts`, `ability_targeting` |
| `general_skills.json` | The 17 general skills (SK01-SK17, 1-100) and their shared curve: `round(90 + 12*L + 1.8*L*L)` to next level, with the full cumulative table. | `skills`, `xp_curves` (track general), ch01 line 17 |
| `class_curve.json` | Class XP per level 1-100 (`round(180 + 35*L + 4*L*L)`), the class base-stat formulas and the combat XP rule. Level 40 = 116,480 cumulative XP. | `xp_curves` (track class), `class_level_book`, ch01, ch20 |
| `creatures_campaign.json` | Canon creatures up to level 40 in R01-R03 (CR001-CR006, CR021, CR022) as `data/life/monsters.json`-style kind dictionaries for `AmbientMonster.setup`, plus the D13/D01/D02 dungeon bosses, the D03 Cistern Lieutenant, the W01/W02 wilderness bosses and the opening roadside scavenger variant (89 HP). Every model is a labelled stand-in taken from an existing v4.3 kind. `weight 0`, empty `rings` and `biomes` keep the legacy ambient spawner from picking them. | `creatures`, `creature_attacks`, `special_encounter_actors`, `dungeons`, `wilderness_bosses`, `habitat_plan`, `opening_build_encounters`, ch01 line 35 |
| `vendors_campaign.json` | The 10 vendors of R01-R03 with all 453 stock rows in integer copper, the 7 class trainers (fee formula) and the level-20 riding licence. Shape follows `data/economy/vendors.json`; `sell_rate` keeps the `vendors.gd` meaning (canon `buy_rate`). | `vendors`, `vendor_stock`, `shop_experiences`, `commerce_rules`, `class_trainers`, `licenses` |

### Rules the catalogs follow

- **Ids are canon ids**, unchanged (`EQ_01_LONGSWORD`, `M_FISHING_01`, `CL01_A01`, `CR001`).
- **Rarity is per instance.** Rarity, upgrade tier, equip level, affixes and an instance id live in the bag entry's
  `state`. A non-empty state never stacks (`inventory.gd _add_raw`). `base_rarity` is only the catalog default.
  Starter kits grant rarity D, upgrade tier 1; reward pools grant rarity C.
- **Currency is integer copper.** 100 copper = 1 silver, 100 silver = 1 gold. Buyer totals round up; vendor
  proceeds round down. No float currency.
- **Gear never joins the legacy starting kit**: every canon gear record has `loot_only: true`.
- **Nothing here is loaded by the game yet.** The inventory, vendor, skill, ability and encounter tasks wire these
  files in. Canon items must be registered in the Inventory before `load_file()` in `_ready`, or saved canon items
  are dropped at boot (`inventory.gd load_state`).

### Provisional choices in the catalogs

- "Up to level 40" = material band / recipe tier 1-5. Band 5 is the equip-level-40 gear (EQ_05) and the top band
  the R03 vendors sell. Tier-5 recipes need general-skill levels 41-49.
- Slots for canon weapon forms: longsword, greatblade and twin blades are `main_hand` swords; glaive, channel staff,
  channel focus and living focus are `main_hand` staffs; bow and crossbow are `main_hand` bows; device bracer is a
  `main_hand` gauntlet; shield is `off_hand`. Mantle goes in `shoulder`. Tools have no slot (v4.3 has no ch60
  profession-tool slots).
- Creature stand-ins (model and movement feel): Ruvashi = mirror_boar, Varesh = rift_hound, Khorvask = geode_golem,
  Oruveth = burrow_worm, Vharok = moss_behemoth, Zhessik = ember_gator, Tervuun = void_bear, Vareshan = razor_raptor,
  Cistern Lieutenant = hollow_archon. Dungeon bosses use the dungeon multipliers (12 HP / 1.4 damage; D13 10 / 1.3)
  rather than the species row (8 for CR003/CR004), at the top level of the dungeon band, and 1.4x the stand-in size.
- Kind `damage`, `windup_s`, `recover_s` and `reach_m` come from the first damaging canon move; all three moves are in
  `moves`. Species are `territorial` with a 20 m chase leash (canon: stop 20 m beyond the territory) and a 5-minute
  respawn (habitat_plan). Ordinary species have no canon drop numbers (`drop_table` empty).

## Other files in this folder

Written by other build tasks; see their own notes: `STAGE-SCHEMA.md` and the stage scripts, `asset_bindings.json`,
`dungeon_encounters.json`.
