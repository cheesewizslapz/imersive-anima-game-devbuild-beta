# Build brief: levels 1-40 into v4.3 (overnight run, started 2026-10-19)

Tyler released the adventure hold (DECISION-LOG 2026-10-19): build the **whole game to level 40** (story, side quests, the 17 skills, crafting, items/gear, vendors and economy, creatures, dungeons, towns, travel) into the **v4.3 game**, with the **woodland pilot's homestead, forest and gathering as the starting area**. The **garage hub and its "system" features are removed** (assets kept). Rough first, with labelled stand-ins, in playable stages. Quality and efficiency over speed. Do not stop Tyler for routine choices: use provisional defaults and log them.

## Where things are
- Game master (edit here): `C:\LocalStudio\GameEngine\immersive-anima-v4.3`. **Not a git repo.** Backup taken: `C:\LocalStudio\Backups\immersive-anima-v4.3-2026-10-19-pre-build-1-40\`. Real saves backup: `C:\LocalStudio\Backups\real-saves-2026-10-19-pre-build-1-40\`.
- Pilot master (read and copy from it, never edit): `C:\LocalStudio\GameEngine\anima-visual-pilot`.
- Canon design and data (read-only): `docs/review/full-game-design/` and its `data/` in the repo `C:\LocalStudio\imersive-anima-game-devbuild-beta`.
- Technical map from the scouts: `docs/specs/build-1-40/scout-maps.json`. Read the parts for your task. It gives exact files, functions and line numbers, verified on 2026-10-19.

## Architecture (PROVISIONAL defaults; log changes in studio/DECISION-LOG.md)
1. **One campaign authority**: autoload `Campaign` (`res://scripts/campaign/campaign.gd`, registered in project.godot after `Economy`). It holds all story, quest, flag, receipt, encounter, cargo and cooldown state. It has one submit/command path with receipts, so nothing is granted twice. No other system keeps quest state. Reuse the parked `C:\LocalStudio\GameEngine\_terrain_work\opening_deferred\campaign_store.gd` where it fits.
2. **The campaign is a profile folder** (`user://profiles/<name>/`), not a uid in the main roster. Entering a profile redirects the CharacterRoster, Inventory (with `bags.clear()`), SaveManager `save_dir` and SaveMirror subfolder paths, and resets Waypoints, playtime and TreeConstruction. Original saves and roster stay byte-identical.
3. **One world**: everything from level 1 to 40 is mounted into the existing 8 km hub world from `scripts/hub_main.gd _ready` as modules (one line each). Region id stays `hub`. World frame = canon `terrain_fit.json` frame (verified identical terrain). Positions come from `terrain_fit.json` survey_xyz and floors from proposed_finished_floor_y.
4. **Save schema v6**: `quests = {"campaign": Campaign.save_state()}`. Old saves migrate with an empty campaign. Quest checkpoints use a critical atomic save that the 60 s autosave throttle cannot drop.
5. **Progression**: the canon class track (one class level and XP from `xp_curves`) plus the 17 general skills (1-100) live in the campaign profile. The legacy 9 AdventureSkills, the x10 XP multiplier and per-damage XP do not apply while the campaign is active.
6. **Currency**: integer copper beside the legacy shards (never revalue shards). 12,000 copper displays as "1 gold 20 silver".
7. **Gates while a campaign is active**: no map teleport or holotable travel; no god mode; no tree builder; no legacy starter kit; no legacy drops or XP for campaign-owned actors. Fast travel only between discovered campaign sites (PROVISIONAL, logged in OPEN-QUESTIONS).
8. **Stand-ins**: every stand-in model gets a `STAND-IN: <name>` Label3D and a row in `data/opening/asset_bindings.json` (or the campaign-wide equivalent) with `accepted:false`. Licences are logged in `studio/ASSET-LICENCES.md`. Never overwrite dragon or demon sources; use copies.
9. **Content as data**: quests, stages, dialogue, encounters, vendors, recipes and dungeons are read from `res://data/canon/` (verbatim typed JSON copied from canon, with a manifest and sha256) and `res://data/campaign/` (our typed layer, provisional, labelled). Runtime code is generic. One-off directors are allowed only where canon needs bespoke behaviour (clash, wagon).

## Rules for every task
- **Run Godot only through** `python -I tests/run_suite.py` (in the game master). It takes the one-Godot-at-a-time lock, isolates APPDATA and LOCALAPPDATA, kills hung processes and scans for script errors. Never run the Godot exe directly, never open the editor, never run `tests/run_all.sh`. Use `--job <name>` for single jobs and `--tier smoke` after every change. Add every new test to `tests/suite.json`; its last line must print `<PREFIX> RESULT PASS|FAIL`, and it must `quit(1)` on failure.
- **Tests must isolate saves**: set the in-test paths (roster, inventory, save_dir, mirror folder override, photos) as in `tests/test_start_screen.gd:115-120`.
- **Loop limit**: if the same failure appears twice after two different fixes, stop that sub-task. Write what you saw and the evidence in your report, and move on. At most 6 Godot runs per task unless the reviewer asks for more.
- **Back up before overwriting** a file that existed before this build: copy it once to `C:\LocalStudio\Backups\immersive-anima-v4.3-2026-10-19-pre-build-1-40\` (it is already there if it existed at the start). To retire code, move it to `C:\LocalStudio\GameEngine\immersive-anima-v4.3\_to_delete\<same path>`. Never delete.
- **File ownership**: edit only the files your task names. If you need a change in a file another task owns, report it instead of editing.
- **No** files over 50 MB, no secrets or personal paths in files (use res:// and %LOCALAPPDATA%), no raw Sonniss audio in the game folder, no paid or online services.
- **Honesty**: report only what you ran. Say "untested" plainly. Never mark a canon acceptance case passed unless it executed and passed.
- **Records** (the main session writes the journal and STATUS): your report lists edited and new files, tests run with results (paste the summary line), provisional choices and open problems.
