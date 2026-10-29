# 2026-10-29 First playable overnight build (home to the inn, MQ01-MQ02, levels 1-10)

Plan: `docs/specs/rebuild/first-playable-plan-2026-10-29.md`. Target: v5 game (PC master). Tyler gave the overnight go and is asleep. Backup of v5 taken before the run: `C:\LocalStudio\Backups\v5-before-first-playable-2026-10-29`.

## S1: Progression core (2026-10-29)

**Built (all new, in the v5 game folder):**
- `scripts/core/safe_file.gd`: copied unchanged from v4.3 `scripts/save/safe_file.gd`.
- `scripts/core/class_progress.gd`: class XP and level from canon tables, with receipt-only XP, a `class_level_up` signal, HP/AR/Resolve per level, signatures, tree nodes, points and gear unlocks.
- `scripts/core/wallet.gd`: integer copper (100 c = 1 s, 100 s = 1 g), one credit per receipt, and pending item rewards kept under their receipt when the bag is full.
- `scripts/core/inventory_adapter.gd`: puts rewards into `starter_resources.inventory` without editing `starter_resources.gd`. It rejects unknown item IDs (canon 55:17). The capacity defaults to no limit because canon gives no bag size (PROVISIONAL). Tests set a capacity of 1 to prove the full-bag case.
- `scripts/core/campaign_state.gd`: cut down from v4.3 `campaign.gd` (no autoloads, roster, SaveManager or TreeConstruction).
  - Holds `quests.campaign` with schema_version 1 and every 55:25 field, plus class_id, origin and command_results.
  - `submit()` is revisioned. A repeated request returns its stored result, a stale revision is refused, and a second pay of a receipt is refused (`receipt_paid`).
  - Every submit writes a critical checkpoint atomically and straight away. `autosave_soon()` keeps the 60 s gap, but critical saves are never throttled.
  - Save file: `user://campaign/<profile>/checkpoint.json`. It pairs quests.campaign, player.class and economy.wallet at one revision. A file with mixed revisions or bad JSON is refused and the `.bak` is used.
  - Receipt key: `character_id:campaign_run:<stage>`. A fresh profile starts at L1, 0 XP and 0 copper.
  - `pay_stage()` builds each stage grant from `opening_build_rewards`. The C equipment choice at MQ01_06 and MQ02_06 stays as a pending choice entitlement (`CHOICE_C_T1`) until the choice screen exists (S2).
- `data/campaign/`: copied from v4.3 `data/canon`: xp_curves, class_level_book, class_tree_nodes, opening_build_rewards, main_quest_stages, opening_build_beats, opening_content_subset, opening_family_cast. A Python script (scratch, not kept in the repo) compared every row and field with canon `data/*.csv`. Result: 0 differences in all 8 files (`CMP PASS`, after treating `False` and `false` as the same).
- Tests: `tests/test_progress.gd`, `tests/test_campaign_save.gd`, `tests/test_reward_sum.gd`, with jobs `progress`, `campaign_save` and `reward_sum` (core tier) added to `tests/suite.json`.

**Changed (backed up first):**
- `scripts/pilot.gd` (backup `pilot.gd.pre-fp`): one line added after the starter_resources hook (line 125) that creates CampaignState and calls `setup(self)`.
  - Why it differs from the plan: the plan's `add_child(...).setup(self)` cannot work because `add_child` returns nothing in Godot 4, so the line uses the same three-step form as the starter_resources line.
  - No look or speed code was touched. `diff` shows only this one line.
- `tests/suite.json` (backup `suite.json.pre-fp`): the 3 jobs were appended.
- `project.godot` and `mannequin_grey.glb` were checked byte for byte against the backup: they are the same.

**Test results** (`python -I tests/run_suite.py --tier core`, run 20261029-000205: 7/7 passed):
```
COMPILE RESULT PASS
BOOT RESULT PASS
MANNEQUIN RESULT PASS
PROGRESS RESULT PASS
CAMPAIGN RESULT PASS
REWARD RESULT PASS
PROGRESS xp=4335 level=10 hp=316 ar=48 sig=["CL01_A01", "CL01_A02", "CL01_A03"] nodes=["CL01_N01", "CL01_N02", "CL01_N03", "CL01_M01"] points=5
REWARD MQ01=[774, 12000] MQ02=[2044, 16000] xp=2818 level=8 copper=28000 (2g 80s 0c) pending=[MQ01_06, MQ02_06 choice receipts]
```
- The first run failed `campaign_save` because of a mistake in the test: it called autosave on a fresh instance that had not saved yet. The test order was fixed and the code was not changed.
- One core run (20261029-000129) printed "2 ObjectDB instances were leaked at exit" in boot.log. The run before it and the run after it, with the same code, did not. It is noted here and not chased further.

**What the checks prove:**
- Cumulative XP is 0/219/485/806/1190/1645/2179/2800/3516/4335.
- HP is 100 + 24 per level and AR is 12 + 4 per level, reaching 316 and 48 at L10. Resolve is 0/100.
- Unlocks land at L1 A01, L2 N01, L4 N02, L5 A02, L8 N03 and L10 A03/M01/EQ_02. Points arrive at L2/4/6/8/10.
- One flag, one receipt and one level-up (L1 to L2) survive a restart into a new instance.
- A repeat or stale request is handled correctly, and a second pay is refused before and after reload.
- A crash mid-write (main file gone, corrupt `.tmp`), a corrupt main file and a mixed-revision main file all fall back to `.bak`.
- A full bag keeps the reward pending, and it is claimed later.
- The main quests pay 2,818 XP (L8) and 28,000 copper once.

**Stand-ins:** none in S1. Nothing is drawn.

**Untested / not done:**
- `--tier all` was not run: the perf_* GPU jobs and the ROM captures. S1 adds no visuals, but its effect on frame time is unmeasured.
- The in-game path was not played by a person. Boot only shows that the scene builds with the hook in place.
- A failed disk write (the save_pending retry path) has no test.
- Rewards placed in the gathering inventory reach disk only when the gathering study next saves (PROVISIONAL).
- One default profile, `first_playable`, is used (PROVISIONAL) until a profile picker exists.
- Kill XP and the L10 gap (1,517 XP short) are for later stages (plan canon gap 1).

## S2 (2026-10-29): quest runner, interaction, dialogue and MQ01 (OPEN01-09) with stand-ins

**Built (in `C:\LocalStudio\GameEngine\immersive-anima-v5`):**
- `scripts/quest/quest_runner.gd`: a lean rewrite. It drives the 17 beats and the MQ stages only through `CampaignState.submit`, using the types talk, interact, choose, goto, rest, survive, kill, collect and escort. Progress on each target is saved as a flag. The report that completes a beat sends one batch: any extra commands, the beat's flags, the stage receipt, quest complete plus the next quest *offered*, the next beat and the next site. Request ids are fixed, so a repeated event grants nothing.
- `data/campaign/opening_beat_objectives.json`: maps each beat's canon action text to an objective (PROVISIONAL).
- `scripts/quest/interaction.gd`: the Use (E) driver plus the Interactable class. Range is 3 m. While something is in focus or a prompt is open, it calls `starter_resources.cancel_for_combat_or_ui()`. This is a cut-down port: no autoloads and no map pins.
- `scripts/quest/dialogue_runner.gd` and `scripts/hud/dialogue_panel.gd`: lean ports.
  - The panel uses a local StyleBoxFlat. It shows subtitles only and never pauses the game.
  - Input goes through InputMap: use/ui_accept, dialogue_choice_1-9 and ui_cancel.
  - Dialogue cursors are saved. A paused talk resumes with the canon "resume" line.
  - Closing a prompt is never treated as a choice.
- `scripts/world/standin_actor.gd`, `story_npc.gd` and `route_follower.gd`: plain labelled primitives (v4.3 loaded glTF bindings). Every node is `STANDIN_*` with a "STAND-IN:" Label3D. People are broad-shouldered block figures, not cute shapes. The route follower is minimal; S3 adds the wagon rules.
- `scripts/world/opening_sites.gd`: 7 site roots and the 30 markers from 55:108-139, placed with `height_at`, using the floor height inside the house.
  - HOME, TRAIL and CAMP use the 44:121-129 offsets.
  - ROAD, ESCORT, TOWN and INN use the surveyed spots in `data/pilot.json` (PROVISIONAL, because 44 calls its offsets candidates). They sit past the terrain and S3 will place them again.
  - Bay B's canon y of -24.87 is snapped to the ground.
- `scripts/world/opening_mq01.gd`: the MQ01 director and the shared opening hub (HUD layer, runners, sites).
  - Stand-ins: STANDIN_FAMILY x4 cast from the chosen origin, the pack, the shelf, STANDIN_GATE, the trail markers, STANDIN_CAMP (hearth, supplies), STANDIN_SHELTER, the debris footprints, and STANDIN_DRAGON/DEMON (no collision, no group).
  - The ClashDirector is a pure step function.
  - It also shows a STANDIN objective/HP/XP panel.
  - It is off whenever the pilot has user args (captures, verify, perf, GPU), unless `--opening` is passed. This keeps the approved look evidence free of stand-ins.
- Canon data copied unchanged into `data/campaign/`: opening_build_dialogue, opening_dialogue_states, opening_clash_timeline, opening_build_loadouts and opening_reward_pools. `opening_npc_names.json` is a 4-row subset of npcs.json.
- `campaign_state.gd` (backup `.pre-fp`): a new `claim` command. It turns the pending C choice of a stage into one item from the canon `opening_reward_pools` (CL01: longsword, shield, coat, boots), once only. This replaces plan gap 7's "first 3 C rows" default because canon has the pools.
- `pilot.gd` (backup `pilot.gd.pre-fp-s2`): one hook line after the S1 line. No other change. `suite.json` (backup `.pre-fp-s2`): 2 core jobs added.
- `project.godot` and `mannequin_grey.glb` are byte-identical to the backup.

**Tests** (`python -I tests/run_suite.py --tier core`, run 20261029-002108, 9/9):
```
COMPILE RESULT PASS
BOOT RESULT PASS
MANNEQUIN RESULT PASS
PROGRESS RESULT PASS
CAMPAIGN RESULT PASS
REWARD RESULT PASS
MQ01FLOW RESULT PASS
MQ01RESUME RESULT PASS
MQ01FLOW level=3 xp=774 copper=12000 beat=OPEN10 origin=ORIGIN_HUMAN
```
- The first `mq01_resume` run failed in the test's own comparison: a reloaded save holds `1` as `1.0`. The test now compares both sides after one JSON round trip. The values were the same; no code changed.
- "2 ObjectDB instances were leaked at exit" shows in boot, mq01_flow and mq01_resume. It has appeared on and off since 20261028-220539, which was before S1. Not chased.

**What mq01_flow proves**, run on the real pilot scene with Use pressed through the driver and its range check:
- The family is cast from the chosen origin.
- The 5-line breakfast exchange completes OPEN01.
- The kit is granted once. A second use of the pack, and the pack recovery at OPEN09, add nothing.
- Closing the keepsake or rest prompt commits nothing. "Not yet" also commits nothing.
- Standing outside the gate, or teleporting there, does not commit. Walking out of the house does, and pays 120.
- The camp cache is offered alongside the supplied food.
- In the clash, the player walks (the player's own auto-move) from the hearth to the shelter. It takes no hit. Every timeline event fires, and dawn comes only after 18 s plus a 4 s hold.
- In the director unit check, standing on debris A takes exactly one 10% hit.
- STANDIN_DRAGON and STANDIN_DEMON have no group and no collision.
- The receipts are 120/100/120/100/200/134, for a total of 774 XP (L3) and 12,000 copper.
- The C longsword is claimed from the canon pool, and a second claim is refused.
- MQ01 is complete and MQ02 is *offered*, not accepted.

**What mq01_resume proves:** the scene is saved at OPEN05 with one marker done and the farewell paused at line 1, freed, and loaded new from the main checkpoint.
- The beat, flags, choices, cursors, receipts, revision and ids are all unchanged.
- The player is back at the trail.
- The paused farewell resumes with the "resume" line and then line 2.
- The second marker completes OPEN05 once.

**PROVISIONAL defaults (for OPEN-QUESTIONS, not yet logged there):**
- Origin is chosen through a STANDIN prompt until character creation exists. The tests pick the first origin.
- The keepsake is a recorded choice with no bag item, because canon has no item ids for it.
- There is a 4 s quiet moment before the clash.
- One hit volume stays live for 0.3 s.
- Player HP lives in the director and is saved in recovery.hp, until S3 adds combat and graves. At 0 HP the attempt restarts at the hearth with 25% HP. The clash cannot reach 0 from full HP (3 x 10%).
- Gear rarity is kept only in choice records; the bag holds plain counts.
- Evening and dawn use the pilot's own night switch (`_apply_time`).

**Untested / not done:**
- `--tier all` was not run, so the perf_* and ROM jobs did not run. The opening is off under their arguments, but this is unmeasured.
- No person has played it, so prompts, mouse release, hint placement, text size and the house-to-trail-to-camp walk are not checked by eye.
- The real E keypress path (`_unhandled_input`) is not exercised; the tests call `press_use()` directly.
- A clash that resumes after a mid-clash reload restarts its attempt (code path untested).
- Optional cooking and bench assembly are not built (they are in S3).
- The DECISION-LOG and STATUS lines were not written in this step.

## S3 (2026-10-29): MQ02, the road to the inn, combat and graves (OPEN10-17) with stand-ins

**Result:** S3 is built and passes the core tier, 12 of 12 jobs, run 20261029-005023. `--tier all` (the perf_* jobs and ROM captures) was NOT run, so those are untested. No person has played it.

**Research used:**
- Canon chapter 44: the encounter at 44:97 and the graves at 44:99.
- Canon chapter 55: the beat table (55:60-80), the Warrior execution section, and the layout and clash notes (55:140-171).
- 01-Game-Rules for the HP and attack-rating formulas, and chapter 04 for the Warrior abilities.
- Canon data: opening_build_encounters, opening_grave_candidates, opening_warrior_action_contracts, class_tree_nodes, opening_build_dialogue and opening_dialogue_states.
- The v4.3 opening_ford.gd, used for the inn layout only.

**Created in the v5 game:**
- **Road strip.** `source/prepare_road_strip.py` cuts `data/road_strip.f32` and `data/road_strip.json` from the canon terrain-fit height.npy (the PC copy under C:\LocalStudio\Docs). The strip covers local x 180-500 and z 100-380 at 1 m spacing. Its seam with the pilot patch at x 180 matches exactly (0 m difference).
- `scripts/world/standin_road_strip.gd` builds STANDIN_RoadStrip from that data: a visual mesh at 2 m spacing plus HeightMapShape3D collision. `_terrain()` is not touched.
- `scripts/combat/player_melee.gd`:
  - Abilities A01, A02, A08, A09, A10 and A03, built from the canon contracts.
  - A shared 1.5 s GCD and auto-attack on T or right-click.
  - Targeting by left-click and Tab.
  - Slots on 1-0, - and =, with a Shift row.
  - An N learn prompt; spent points are stored as `learned:<node>` choices.
  - Cooldown deadlines mirrored into cooldown_ready_utc_ms.
  - Guard and parry mitigation.
- `scripts/combat/creature.gd` and `scripts/combat/canon_creature_adapter.gd`: the CR001 scavenger at L3. It has 89 HP, deals 10 damage every 2.8 s, shows a 0.95 s tell, lunges 2 m and recovers for 1.2 s. It leashes at 20 m, retreats at 20% HP or below, and stays out of the wagon bay.
- `scripts/world/graves.gd`:
  - 3 STANDIN_GRAVE markers at the canon offsets.
  - Every player hit goes through `hurt()`.
  - Defeat moves the player to the nearest grave with 25% HP, items kept, effects cleared and cooldowns still running.
  - Resting at a grave for 8 s heals fully; damage interrupts it.
- `scripts/world/opening_mq02.gd`:
  - Bartle, the wagon and STANDIN_PACK_ANIMAL, none of which can be killed.
  - Cargo escrow, the load choice and the escort.
  - The arrival, Ketta, Elda and Dena, the toast, the bed and the C choice.
  - A STANDIN road-sign travel fade from the camp to the road (canon gap 2).
  - A STANDIN combat HUD line.
- `scripts/world/opening_ford.gd`:
  - STANDIN_TOWN: the yard, 4 giant trees, the wheel yard, the report post and the bench.
  - STANDIN_INN: floor, walls with a door, a gallery 3 m up, a 26.6 degree stair, roof, table and bed.
- `data/campaign/`: unchanged JSON copies of the canon opening_build_encounters, opening_grave_candidates and opening_warrior_action_contracts.
- `tests/test_scavenger_fight.gd`, `tests/test_death_respawn.gd` and `tests/test_mq02_flow.gd`, added to `tests/suite.json` as core jobs.

**Changed (each file has a backup next to it):**
- `scripts/pilot.gd`: one hook line added; backup `pilot.gd.pre-fp-s3`. The CRLF line endings are kept.
- `scripts/world/opening_sites.gd`: `ground()` now reads the strip, and a new `set_strip()` re-places the ROAD/ESCORT/TOWN/INN roots and markers and sets the inn floor height. Backup `.pre-fp`.
- `scripts/world/opening_mq01.gd`: debris damage goes through the graves when they exist. A defeat during the clash resets only the clash, and using the fire on purpose restarts it at the warning. Backup `.pre-fp`.
- `tests/opening_test_lib.gd`: looks up the MQ02 NPCs and adds `skip_to_mq02()`. Backup `.pre-fp`.
- `tests/suite.json`: backup `.pre-fp-s3`.
- `project.godot` and `mannequin_grey.glb` are byte-identical to the backup.

**Tests** (`python -I tests/run_suite.py --tier core`):
```
COMPILE RESULT PASS
BOOT RESULT PASS
MANNEQUIN RESULT PASS
PROGRESS RESULT PASS
CAMPAIGN RESULT PASS
REWARD RESULT PASS
MQ01FLOW RESULT PASS
MQ01RESUME RESULT PASS
SCAVENGER RESULT PASS
DEATH RESULT PASS
MQ02FLOW RESULT PASS
```
- The first full core run failed mq01_flow with "no debris hit". The cause was my first level-up code, which also raised current HP. Canon defines no such heal, so a level-up now raises max HP only.
- mq01_resume printed the known, intermittent "ObjectDB instances leaked" line once.

**What mq02_flow proves** (a fresh profile skipped to the end of MQ01 through the normal receipts):
- Declining Bartle keeps OPEN10. Accepting pays 160.
- Cargo cannot be taken before OPEN12.
- The real melee code, auto-attacking with Measured Blow, defeats A and B. C retreats.
- A and B each pay 35 kill XP once; C pays none. A second kill grant is refused. MQ02_02 pays 360.
- Cargo goes into escrow and never into the bag.
- Closing the load prompt chooses nothing. Choosing food loads all three pieces.
- The wagon holds still while the player is 30 m away. After 8 s it offers Regroup, and it regroups to its bay while off camera.
- Both escort legs complete and their leg flags are saved.
- Arrival: 3 s of canopy, then the market layer fades in over 4 s.
- Ketta and Elda are met, and Elda gets the brief report.
- The bed offers the toast first, then rest.
- Rest gives full HP and sets Resolve to 0. The cooldown deadline is unchanged, and the town morning is saved.
- Stage receipts are 160/360/240/200/400/684. The C choice comes from the canon pool.
- Totals: 2,888 XP, which is level 8 (2,818 from quests plus 70 kill XP), and 28,000 copper.
- MQ02 is complete, and MQ03 is offered but not accepted.

**What death_respawn proves:**
- Defeat on the road respawns the player at the road grave with 25% HP.
- The bag is unchanged. Guard, auto-attack and target are cleared. The cooldown is kept.
- The unresolved scavenger resets, the resolved one stays resolved, and no XP is paid again.
- The 8 s grave rest heals, and damage interrupts it.
- A defeat in the clash goes to the camp grave and resets only the clash. Using the fire restarts it at the warning.

**What scavenger_fight proves:**
- All the canon numbers and timings.
- One hit per lunge, and side-stepping during the tell avoids the hit.
- The leash sends it home at full HP.
- A retreat resolves exactly once.
- It never enters the wagon bay.

**PROVISIONAL defaults (not yet logged in OPEN-QUESTIONS):**
- Combat numbers:
  - Kill XP is 20 + 5 x level = 35 (plan gap 1).
  - Scavengers drop no loot, because the opening content subset has no hunting material ID.
  - C is the one authored retreat.
  - Aggro range 12 m, wave wake range 14 m, chase speed 3.6 m/s, lunge duration 0.25 s.
  - Melee range is 3 m, and damage is round(AR x coefficient), with no gear or mitigation yet.
- Rest and levels:
  - Rest sets Warrior Resolve to 0, reading "normal" resource as its starting value. Tyler may prefer to leave it unchanged.
  - A level-up does not heal.
- MQ02 content:
  - Cargo A/B/C map to lamps/food/fittings.
  - The wagon pauses 2 s at bay A. The arrival radius is 18 m.
  - The market layer is a silent player with a volume ramp (there is no licensed market loop).
- Plan gaps:
  - The camp-to-road travel fade is a road sign (gap 2).
  - The pack animal is an unnamed box (gap 3).
  - The road strip is a separate module (gap 4).

**Untested or not done:**
- `--tier all` (perf and ROM) was not run.
- Nothing was checked by eye:
  - the strip look, whether the inn stair is walkable, the giant trees and the HUD text;
  - click targeting, Tab, the slot keys and G.
- The tests move the player by teleport during the escort, at 4x time scale. A walking player was not tested.
- Only A01 is tested in combat. A02, A08, A09, A10 and A03 (including A03's collision stop) are untested.
- Reloading in the middle of the escort or the fight is untested.
- Cooking, the REC_ASSEMBLY_01 bench and the personal workbench preview were not built. They are optional.
- The ground with x below 180 and z above 180 is outside both height fields and has no collision.
- STATUS.md, DECISION-LOG and OPEN-QUESTIONS were not updated in this step.


## S4 (2026-10-29): HUD hookup and the end-to-end playthrough test

**Built** (in `C:\LocalStudio\GameEngine\immersive-anima-v5`):
- `scripts/hud/hud_style.gd`: one local StyleBoxFlat look (dark iron, thin worn-brass edge). It is a STAND-IN look: no theme file and no UiState autoload were ported.
- `scripts/hud/xp_bar.gd`, `quest_tracker.gd`, `unit_frame.gd`, `combat_text.gd`: ported in shape from the v4.3 widgets, fed directly by class_progress, quest_runner, campaign_state, player_melee and graves signals. The v4.3 rested band is dropped.
- `scripts/hud/notify.gd`: a slim Notify with system, toast and XP lanes, plus persistent hints ("Regroup wagon: press G").
- `scripts/hud/action_bar.gd`: 12 main and 12 secondary slots, 4 stance pips and 6 companion command slots. It reads `player_melee.slot_state()`. Empty or not-owned slots, all stances and all companion commands are drawn disabled and report "unavailable". It is display only: the keys stay in player_melee, so the bar cannot fire an action twice.
- `scripts/hud/opening_hud.gd` (FirstPlayableHUD): builds everything under a root called `STANDIN_HUD`, below the dialogue panel and the fade. It hides the S2 `STANDIN_Objective` panel and the S3 `STANDIN_CombatHUD` label, and their content moves into the new widgets.
- Tests: `tests/test_hud_smoke.gd` (smoke tier) and `tests/test_playthrough.gd` (tier all).

**Changed (backups `.pre-fp-s4`):**
- `scripts/pilot.gd`: one hook line after the S3 line.
- `tests/suite.json`: two jobs added.
- `scripts/core/inventory_adapter.gd`: new `flush()` method.
- `scripts/core/campaign_state.gd`: calls `flush()` after items go into the bag.
  - Why: the playthrough found a real bug. After a reload the kit was gone from the bag while its receipt said it had been paid (OPEN_TEST04). The gathering file was only saved on its own events. Now the bag is saved as soon as a grant or claim lands.
  - Still a gap: the bag file and the campaign checkpoint are two separate writes, not one atomic write.
- `project.godot` and `mannequin_grey.glb`: byte-identical to the backup. No look or speed code was touched.

**Tests:**
- `--tier core`, run 20261029-090040, 13/13:
```
COMPILE / BOOT / MANNEQUIN / PROGRESS / CAMPAIGN / REWARD RESULT PASS
MQ01FLOW / MQ01RESUME / SCAVENGER / DEATH / MQ02FLOW RESULT PASS
HUDSMOKE RESULT PASS
```
- `--job playthrough`, run 20261029-085809:
```
PLAYTHROUGH level=8 xp=2888 copper=28000 beat=OPEN_DONE origin=ORIGIN_HUMAN
PLAYTHROUGH CASES pass=11 fail=0 not_run=30 not_applicable=1
PLAYTHROUGH RESULT PASS
```
- Earlier failed runs:
  - The first playthrough never ran because of a parse error, and the debugger looped until I stopped it.
  - The next run failed CP1 on the kit bag. That was the real bug above.
  - Then three failures were mistakes in the test itself, not the game: auto-attack was never switched on, a Use landed on the nearer cargo B, and the "no fee" check forgot that the MQ02_06 payout lands at rest.
- An earlier hud_smoke run passed while the slot panels were never added to their rows (the test read the slot data, not the drawn panels). Fixed (`row.add_child`).

**Acceptance cases (playthrough run 20261029-085809):**
- **pass:**
  - OPEN_TEST04, 05, 06, 10, 11, 14, 18, 21.
  - OPEN_EXTRA_01, 06, 14.
  - Limits on these passes:
    - 06 used one body size (the only one built).
    - EXTRA_01 was a scene free and reload from disk, not an OS process kill.
- **not_applicable:** OPEN_TEST24 (solo build, no co-op).
- **not_run** (each has its reason printed in the log):
  - OPEN_TEST01, 02, 03, 07, 08, 09, 12, 13, 15, 16, 17, 19, 20, 22, 23.
  - OPEN_EXTRA_02, 03, 04, 05, 07, 08, 09, 10, 11, 12, 13, 15, 16, 17, 18.
  - Partly covered but still not_run:
    - 09: Tab and the range refusal were checked; the mouse click was not.
    - EXTRA_17: unbuilt slots report unavailable; there are no HUD tabs yet.
    - 13 and 17 cannot run because the bag has no size limit (PROVISIONAL).
- **fail:** none.

**Stand-ins:** the whole HUD look (`STANDIN_HUD` root). The stance pips and companion slots are placeholders with no names (canon has no stance or companion for the opening).

**Untested:**
- Nothing was looked at by eye: the layout, overlaps with the pilot's top-left banner and the dialogue box, and readability at 1080p.
- Combat numbers are positioned by the camera but were only counted headless, never seen.
- The playthrough moves the player by teleport, at 4x time during the escort.
- `--tier all` (the perf_* and ROM jobs) was not run, so the HUD's frame cost is unmeasured.
- Level 10 is not reached: the run ends at L8 with 2,888 XP. The L10 gap (plan gap 1) is still open for Tyler.
- STATUS.md, DECISION-LOG and OPEN-QUESTIONS were not updated in this step.
