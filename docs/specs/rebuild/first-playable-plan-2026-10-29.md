# First playable build plan: home to the inn, MQ01 and MQ02, levels 1-10 (2026-10-29)

Target: v5 game (`C:\LocalStudio\GameEngine\immersive-anima-v5`). Canon paths are relative to `docs/review/full-game-design/`. This is a plan only. Nothing here has been built or run yet.

## Rules for every stage
- Run Godot only through `python -I tests/run_suite.py [--tier ...] [--job NAME]`. Each new job goes into `tests/suite.json` using the existing pattern (`--headless --debug --script res://tests/test_<x>.gd`, pass `<PREFIX> RESULT PASS`).
- Do not change `pilot.gd`'s look and speed code, `project.godot` rendering or `mannequin_grey.glb`. The only edits to `pilot.gd` are `add_child(load(...).new()).setup(self)` lines added after the `starter_resources` hook (line ~124). Back it up to `pilot.gd.pre-fp` first.
- Back up every existing file to `<file>.pre-fp` before you change it.
- Every stand-in node or Label3D is named `STANDIN_*`. Looks stay manly and heroic, never cute.
- A stage counts as done only when the full suite passes (`--tier all`, which includes the `perf_*` jobs) and the journal line plus the STATUS line are written. Anything not run gets marked "untested".

---

## S1: Progression core (XP and levels to 10, save and load, wallet, campaign state)
**Goal:** One quest flag, one reward receipt and one level-up survive a restart (`56:17-22`).

**Create**
- `scripts/core/safe_file.gd`: copied as-is from v4.3 `scripts/save/safe_file.gd`.
- `scripts/core/campaign_state.gd`: a child node, about 300 lines, cut down from v4.3 `campaign.gd` with TreeConstruction removed. It holds the `quests.campaign` section, `schema_version=1`, and the 16 fields from `55:25`. It has a revisioned `submit()` and atomic checkpoints that bypass the 60 s throttle (`55:13`). The receipt key is `character_id:campaign_run:<stage>`, and a receipt is never paid twice (`44:107`). A fresh profile starts at L1, 0 XP and 0 copper (`55:21`).
- `scripts/core/class_progress.gd`: the class XP and level code (about 80 lines from v4.3 `adventure_skills.gd`), with a `class_level_up` signal. It also holds the Warrior table (`data/class_level_book.csv:2-11`): HP 100 +24 per level, AR 12 +4 per level, Resolve 0/100. Unlocks and points come from `data/class_tree_nodes.csv:2-4,15`.
- `scripts/core/wallet.gd`: integer copper (100 copper = 1 silver, 100 silver = 1 gold, `44:109`), plus pending rewards that survive a full bag (`55:9-17`).
- `data/campaign/`: copy the opening subset from v4.3 `data/canon` and `data/campaign` (`class_curve.json`, `opening_build_rewards`, `opening_build_beats/objects/sites/encounters/loadouts`, `main_quests`, `stage_scripts_main.json`, `creatures.json`). Check each against the canon CSVs: `data/xp_curves.csv:2-12`, `data/opening_build_rewards.csv:2-13`.
- `starter_resources.inventory` is extended through an adapter, not by rewriting the file. Back up `starter_resources.gd` first if it has to be touched at all.

**New jobs**
- `progress` (core): checks that cumulative XP is 0/219/485/806/1190/1645/2179/2800/3516/4335 and that HP is 316 and AR is 48 at L10. Checks that unlocks land at L1 A01, L2 N01, L4 N02, L5 A02, L8 N03 and L10 A03/M01/EQ_02, and that points arrive at L2/4/6/8/10.
- `campaign_save` (core): sets a flag, pays one receipt, levels up, saves, reloads a new instance and checks everything is the same. A second pay of the same receipt must be refused. A corrupt temp file must fall back to the backup.
- `reward_sum` (core): this is OPEN_TEST18. MQ01 stage XP must total 774 and MQ02 must total 2,044.

**Done:** the three jobs pass, the full suite passes, and the boot job still finds `PilotWorld`.

---

## S2: Quest runner, interaction, dialogue and MQ01 (OPEN01-09) with stand-ins
**Goal:** Play from breakfast to dawn on the current terrain, and the save resumes mid-quest.

**Create or port**
- `scripts/quest/quest_runner.gd`: a lean rewrite (about 300 lines) of v4.3 `quest_runner.gd`. It drives the 17 beats from `data/opening_build_beats.csv` and the stages from `data/main_quest_stages.csv:2-13`. It handles only these objective types: talk, interact, choose, goto, rest, survive, kill, collect and escort.
- `scripts/quest/interaction.gd`: ported from v4.3 `interaction.gd` (`use_priority`, `claims_use()`, 3 m range). When an NPC or object is in range it owns E, and it calls `starter_resources.cancel_for_combat_or_ui()`. A gathering click never replaces the enemy target (DECISION-LOG:32).
- `scripts/quest/dialogue_runner.gd` and `scripts/hud/dialogue_panel.gd`: ported. The HudService theme is replaced with a local StyleBoxFlat and Keybinds with InputMap. The game does not pause during dialogue, and there are subtitles only (`44:91`). Data: `data/opening_build_dialogue.csv` (43 lines, `44:45-89`) and `data/opening_dialogue_states.csv` (`55:83`).
- `scripts/world/standin_actor.gd`, `story_npc.gd`, `route_follower.gd`: ported, with the floating label renamed to `STANDIN_`.
- `scripts/world/opening_sites.gd`: the 7 site roots (`44:121-129`) and the 30 markers (`55:108-139`), placed with `pilot.height_at()`.
- `scripts/world/opening_mq01.gd`: STANDIN_FAMILY ×4 cast from `data/opening_family_cast.csv` by the chosen origin (never defaulting to the human parent, `44:43`), STANDIN_CAMP, the shelter and water. It also holds the OPEN08 clash director: warnings at 4/8/12 s and hits at 6/10/14 s, 2 m footprints, 10% max HP with a 0.75 s repeat, then shelter plus a 4 s hold from 18 s (`55:143-156`). STANDIN_DRAGON and STANDIN_DEMON are not targets.
- Beat rules that must hold:
  - OPEN02 grants the kit once by receipt (`data/opening_build_loadouts.csv:2`).
  - In OPEN03, closing the prompt is not the same as choosing "none".
  - MQ01_01 commits when the player actually crosses OPEN_HOME_GATE.
  - OPEN06 has a camp-cache fallback.
  - OPEN07 needs an explicit choice.
  - In OPEN09, recovering the pack does not re-grant the kit.

**New jobs**
- `mq01_flow` (core): a scripted headless run through OPEN01-09. It checks each stage receipt (120/100/120/100/200/134), the single kit grant, the gate commit, that the player survives the clash by moving alone, and that 12,000 copper plus the C item choice are paid at MQ01_06.
- `mq01_resume` (core): save at OPEN05, reload, and check the beat, cursors and flags are unchanged.

**Done:** both jobs pass, the full suite passes, and MQ02 is offered after MQ01.

---

## S3: MQ02, the route to the inn and the inn stand-in (OPEN10-17)
**Goal:** Bartle, scavengers, cargo, the escort, the Ford yard and the inn bed, ending on a saved town morning with MQ03 offered and not auto-accepted (`55:79`).

**Ground (provisional):** the current terrain ends before ROAD (local x 252+). Build `scripts/world/standin_road_strip.gd`. It is a separate module with its own small height cut from canon `height.npy`, made by a new script `source/prepare_road_strip.py`. If that cut is not possible, it falls back to flat collision. `_terrain()` is not touched, so the approved look is safe. Re-cutting the main patch is left for Tyler to choose.

**Create or port**
- `scripts/combat/player_melee.gd`: about 200 lines, using the `player_combat.gd` hit contract. It covers A01: hit at 0.22 s, 0.65 s motion, coefficient 1.0, +12 Resolve, and it also serves as the auto-attack on T or right-click. Left-click selects a target and Tab cycles targets. There is a 1.5 s offensive GCD (OPEN-QUESTIONS:23). A02/A08/A09/A10/A03 are built from `data/opening_warrior_action_contracts.csv:2-7` as they unlock. Slots map to 1-0, - and =, Shift for the secondary row (`60:9-15`). Anything not built is shown as unavailable.
- `scripts/combat/creature.gd` plus `canon_creature_adapter.gd`: ported from `ambient_monster.gd` with Waypoints stubbed. STANDIN_SCAVENGER is CR001 at L3 with 89 HP and 10 damage every 2.8 s. Its tell is 0.95 s, then a 2 m lunge, then 1.2 s recovery, and it leashes 20 m out (`data/opening_build_encounters.csv:3`, `data/creature_attacks.csv:2-4`). Waves are [A], then [B, C] 3 s later. A scavenger that retreats at 20% HP or below gives no loot and no XP (`55:45`).
- `scripts/world/opening_mq02.gd`:
  - STANDIN_BARTLE, the wagon and the pack animal. These cannot be killed.
  - 3 cargo pieces held in escrow, not in bag slots.
  - The first-load choice.
  - The escort over 2 legs at 2.2 m/s. The wagon waits beyond 18 m, and after 8 s blocked it shows "Regroup wagon".
- `scripts/world/opening_ford.gd`: ported from v4.3. It has STANDIN_TOWN with Ketta, Elda and Dena, the giant trees and the bench, plus STANDIN_INN with stairs and OPEN_INN_BED [-3,3,2]. Arrival plays a 3 s canopy shot, then market sound fades in over 4 s. There is no World Tree skyline.
- `scripts/world/graves.gd`: 3 STANDIN_GRAVE markers. Respawn at 25% HP with items kept, buffs cleared and cooldowns still running (`44:99`, `55:37`).
- Cooking (`55:104`) and the REC_ASSEMBLY_01 bench are optional. Cancelling before commit returns the inputs. The personal workbench shows a truthful locked preview (Crafting 9).

**New jobs**
- `mq02_flow` (core): a scripted run through OPEN10-17. It checks the receipts (160/360/240/200/400/684) and that 16,000 copper is paid. It checks that each defeated scavenger gives its XP once and that a retreat gives none. It checks the wagon wait and regroup timers, that rest restores HP and resource but not cooldowns, and that MQ03 ends up offered and not accepted.
- `scavenger_fight` (core): checks the tell, lunge and recovery timings, the leash, and the retreat rule.
- `death_respawn` (core): checks a grave respawn at 25% HP with cooldown deadlines kept.

**Done:** the jobs pass, the full suite passes (including perf), and none of the approved-look files have changed.

---

## S4: HUD hookup and the end-to-end playthrough test
**Goal:** The player can always read what is happening, and the whole run passes in one test.

**Create or port**
- `scripts/hud/xp_bar.gd`, `quest_tracker.gd`, `unit_frame.gd`, `combat_text.gd`: from v4.3 widgets, fed directly without UiState.
- `scripts/hud/notify.gd`: a slim Notify with system, toast and XP lanes, styled with StyleBoxFlat.
- `scripts/hud/action_bar.gd`: 12 main and 12 secondary slots, 4 stance pips and 6 companion command slots. Unbuilt slots are drawn disabled (`55:53`).

**New jobs**
- `hud_smoke` (smoke): every widget instantiates, and the disabled slots report unavailable.
- `playthrough` (all): one headless run from a fresh profile through OPEN01 to OPEN17. It saves and reloads at 3 checkpoints. At the end it checks: level ≥ 8, XP ≥ 2,818 plus the provisional extras, copper 28,000 plus loot, and that MQ03 is offered. It also lists `data/opening_build_acceptance.csv` (24 cases) and `data/opening_closure_acceptance.csv` (18) with a pass, fail or not_run status for each. OPEN_TEST24 (co-op) is marked N/A.

**Done:** every job passes, and the acceptance results are written to the journal truthfully, case by case.

---

## Canon gaps: provisional defaults (all labelled PROVISIONAL and logged in OPEN-QUESTIONS)
1. **Reaching level 10.** The main quests give 2,818 XP, which is level 8 (`55:102`). Level 10 needs 4,335, so 1,517 XP is missing.
   - Default: kill XP = 20 + 5 × creature level, once per defeat, and none for a retreat.
   - Also add S25 (L1-5, NPC001), S26 (L5-17, NPC323) and S76 (L8-12, NPC004) (`data/side_quests.csv:26,27,77`) as optional stub quests, each worth about 500 XP. Tyler decides.
2. **Camp distance against the 150 m zone** (#58). Default: use the canon offsets as they are, plus a short STANDIN travel fade on the trail.
3. **Pack animal species** (#61). Default: an unnamed STANDIN_PACK_ANIMAL box shape, no species given.
4. **Ground past x 180.** Default: the separate STANDIN road strip described in S3. Re-cutting the main terrain is left for Tyler.
5. **The ch56 header still says "on hold"** (`56:3`). DECISION-LOG:21 released the hold, so the build follows the release. The header is noted for cleanup and not edited.
6. **Origin.** Default: the first origin in `data/opening_family_cast.csv`, used for the test profile only. The player still chooses in game, and the test never falls back to the human parent.
7. **Item-choice C rewards.** Default: the first 3 C, tier-1 rows in `data/opening_content_subset.csv`, until a reward pool is confirmed.
