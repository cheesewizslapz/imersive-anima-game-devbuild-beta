# Stage scripts schema (campaign typed layer) — version 1

PROVISIONAL (build 1-40, 2026-10-19). This is our typed layer over canon. Canon stage text is prose;
these records turn each stage into one runnable objective. Canon wins on every number and every id.

Files that use this schema:
- `res://data/campaign/stage_scripts_main.json` — MQ01-MQ08 and QRIDE01 (task D2).
- `res://data/campaign/stage_scripts_side.json` — the side quests below level 40 (task D3).

Checker: `python -I tools/check_stage_scripts.py --canon <canon data folder> [files...]`
(defaults: both files above; canon from `res://data/canon/` when present). Test: `tests/campaign/test_stage_scripts.gd` (prefix STAGES).

## File shape

```json
{
  "schema": "anima.stage_scripts/1",
  "file_role": "main | side",
  "revision": "2026-10-19-build-1-40-v1",
  "canon_revision": "2026-10-18-consolidated-v1",
  "note": "free text",
  "canon_budgets": { "MQ03": {"class_xp": 6038, "copper": 21600} },
  "provisional_ids": { "ENC_MQ04_03_PACK": {"kind": "encounter", "note": "...", "spec": {}} },
  "records": [ ... ]
}
```

- `canon_budgets`: per quest, copied from canon (`main_quests.class_xp`, `reward_currency_copper`).
  Side quests whose reward scales with completion level use `{"formula": "side"}` instead of numbers.
  The checker re-derives every budget from canon; this block lets the in-game test check sums when
  `res://data/canon/` is absent.
- `provisional_ids`: every id we invented (stand-in encounters, humanoids, props). `kind` is one of
  `encounter | humanoid | object | marker`. A record may reference one only when `provisional` is true.
  `spec` (encounters only) names canon ids where possible: `{creature|humanoid, count, level, site_id, room, retreat_at, surrender_at}`.
- A plain JSON array of records is also accepted (no budgets block, no provisional ids).

## Record

| field | type | meaning |
|---|---|---|
| `id` | String | Unique across all stage-script files. Opening: the canon beat id (`OPEN01`). Later main stages: the canon stage id (`MQ03_02`), or `<stage>_A/_B/...` when one prose stage is split into steps. Riding: `QRIDE01_S01`. |
| `quest` | String | Canon quest id (`MQ03`, `S01`, `QRIDE01`). |
| `stage` | String | Canon stage id this record belongs to (`MQ03_01`). Side quests: `<quest>_<n>` with n = 1..3 (canon lists three unnamed stages). |
| `order` | int | 1..n inside the quest, consecutive, in file order. |
| `completes_stage` | bool | True on exactly one record per stage: the last record of that stage. |
| `title` | String | Short label for the tracker (ours; opening uses the canon beat name). |
| `text` | String | The canon stage objective, verbatim (`main_quest_stages.objective`, `riding_quest_stages.objective`, `side_quests.stages[n-1]`). |
| `objective` | Dictionary | See below. |
| `giver` | String | NPC (or `ROLE_*`) who offers the quest. Same on every record of a quest. |
| `canon_giver` | String | Present only when `giver` deliberately differs from canon (always provisional, always in OPEN-QUESTIONS). |
| `turn_in` | String or null | Who receives the result of this record; null when completion is automatic (reach, survive). |
| `deliver_to` | Array of NPC ids (optional) | deliver records with several recipients: one hand-over to each listed NPC counts once (S24_2). |
| `requires` | Array[String] | Flags that must be set before the record activates, plus optional `class_level>=N` tokens. |
| `grants` | Dictionary | See below. Granted once per record by receipt `character:run:<record id>`. |
| `dialogue_ref` | String or null | Canon dialogue key: `OPEN01`-`OPEN17` (opening_build_dialogue/opening_dialogue_states beat), `OPN##` (opening_scenes), `DIA_MQ##` (main_conversations), `SCENE_LINE###`, `QRIDE01_S0#` (riding stage line), side_conversations ids, dialogue_lines ids. |
| `encounter_ref` | String or null | Canon encounter (`OPEN_ENCOUNTER_*`, dungeon `D01`, wilderness boss `W01`, local contract `C01`) or a declared provisional encounter id. |
| `level_band` | [int, int] | Canon quest levels (riding: `[level, level]`). |
| `urgency` | String | Copied from canon (`local safe pause` or `continuous rescue/battle; suppress optional invitations`). |
| `provisional` | bool | True when the objective type, targets, count, site, split or giver were chosen by us rather than read from typed canon. |
| `provisional_notes` | String | Why (one sentence). Empty when not provisional. |
| `source` | String | Canon file#row list, `;`-separated, e.g. `main_quest_stages.json#MQ03_01; opening_scenes.json#OPN06`. |

### objective

```json
{"type": "talk", "targets": ["NPC002", "NPC003"], "count": 2, "site_id": "SET01_BLOCK01", "radius_m": 6.0, "options": []}
```

| type | targets are | count means |
|---|---|---|
| `talk` | NPC ids or `ROLE_*` | how many of the targets must be spoken to |
| `goto` | optional marker ids | always 1; reach `radius_m` of `site_id` (or of the marker) |
| `kill` | creature ids, special actors or declared humanoid ids | individuals resolved (defeat, retreat or surrender all count) |
| `collect` | object or item ids | pieces taken into quest escrow (never needs bag space) |
| `gather` | item ids | units gathered with a general skill |
| `craft` | recipe ids | crafts completed |
| `deliver` | object or item ids | pieces handed to `turn_in` |
| `interact` | object / marker ids | distinct targets used |
| `escort` | actor ids (NPC, `OPEN_WAGON`) | 1; the actor reaches `site_id` safely |
| `survive` | marker ids (safe zone) | 1; stay alive / hold until the encounter ends |
| `dungeon` | dungeon or dungeon room ids | rooms cleared |
| `rest` | marker id (bed, hearth) | 1 |
| `choose` | option refs | 1; `options` lists the choice keys the runtime persists |

`site_id` is a canon site record id (`terrain_fit.json` records / `res://data/canon/sites_1_45.json`):
`SITE_OPEN_*`, `OPEN_*` markers, `P01`-`P17`, `R01`-`R11`, `SETnn_BLOCKnn`, `D01`-`D16`, `W01`-`W10`, graves.
`radius_m` is the completion or activation radius (provisional defaults: interact 3, talk 4, goto 8-150).

### grants

```json
{"class_xp": 0, "copper": 0, "items": [{"id": "ITEM_HOME_KEEPSAKE", "qty": 1, "when": "choice!=none"}],
 "skill_xp": [{"skill": "SK05", "xp": 15}], "flags": ["MQ03_01_complete"],
 "equipment_choice": {"rarity": "C", "equip_level": 10, "pool": "EQUIP_BAND:EQ_02"},
 "loadout": "OPEN_LOADOUT_{class}"}
```

- `class_xp`, `copper`: integers. Per quest they must sum exactly to the canon budget. Opening stages carry
  the exact `opening_build_rewards` receipts on the beat that completes the stage. Side quests with the
  level formula use the strings `"formula:side_class_xp"` and `"formula:side_copper"` on one record
  (runtime evaluates `round((180+35L+4L^2)*0.18)` and `(15+2L)*100` at completion level L), 0 elsewhere.
- `items`: canon item ids only. Optional `when` is a runtime condition on a persisted choice.
- `skill_xp`: canon general skills `SK01`-`SK17`.
- `flags`: see Flags. Directive flag `completion_level_floor_<N>` tells the runtime to top class XP up to
  level N (never down) after this record's own XP; N must equal `main_quests.completion_level_floor`.
- `equipment_choice` (optional): a pending one-item choice. `pool` is either a canon reward pool id with
  `{class}` for the class id (`OPEN_GEAR_MQ01_{class}`) or `EQUIP_BAND:EQ_0n` (class-allowed items with
  that prefix in items.json). Rarity must match canon (`first_clear_reward` letter).
- `loadout` (optional): canon starter loadout id template (`OPEN_LOADOUT_{class}`).

## Flags

A flag is valid when it is one of:
1. a canon flag: opening_build_beats `grants_flags`/`requires_all`, opening_scenes `completion_flag`,
   opening_objects `state_key`, riding_quest_stages `checkpoint`, riding_quests `reward_flag`;
2. a canon stage checkpoint `<stage id>_complete` (main_quest_stages `entry` uses these) or `<quest id>_complete`;
3. a step flag `<record id>_done` for a record in the loaded files (used only when a stage is split);
4. a directive flag `completion_level_floor_<N>`.

## Order rules (checked)

- Records of a quest are consecutive in `order` and stages appear in canon order.
- Every canon stage has exactly one `completes_stage` record, and it is that stage's last record.
- Every `requires` flag is granted by an earlier record of the same quest, by a record of another quest,
  or is a canon flag (a warning when nothing in the loaded files grants it).
- The first record of a quest requires the prerequisite quest's last stage flag (canon `prerequisite`).
- Opening beats must match `opening_build_beats` exactly (stage, requires_all, grants_flags, completes_stage).
