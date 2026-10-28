# New master (v5), test runner and the grey mannequin baseline — Claude, 2026-10-28

## Goal
Start-page step 3: make the fresh pilot copy as the new master, port the save-isolating test harness, and build the grey mannequin baseline (body + rig + bend test + Godot import), with Tyler choosing at each step.

## What was made
- `C:\LocalStudio\GameEngine\immersive-anima-v5`: lean copy of the pilot (sealed 31 + gated 32; 520 files, 582 MB; no .godot cache, captures or temp files). Scripts repointed to their own folder, personal paths replaced by `%LOCALAPPDATA%` / `%USERPROFILE%`, launchers `Start-Game.cmd` / `Import-Game.cmd` / `Review-Walk.cmd`, `FORK.md`. Originals in `_fork-backup/`.
- `C:\LocalStudio\Tools\Sync-To-GitHub.cmd`: one robocopy line for `game-v5/` (audio, backups and results excluded; backup of the old file in `Backups/tools-2026-10-28/`).
- `tests/run_suite.py` ported from v4.3 (one Godot at a time, throwaway save folder per job, `ANIMA_TEST_USERDIR`), jobs `compile`, `boot` (proves saves land in the throwaway folder), `mannequin`.
- Grey mannequin: `source/build_mannequin_base.py`, `source/mannequin_sheet.py`, `assets/characters/mannequin/mannequin_grey.glb` (86 clips), `review/` (Godot-ignored: .blend, renders, report).
- Research: `docs/research/2026-10-28-base-body-mannequin-sources.md` (+ RESEARCH-INDEX row).
- New rule: no guessing (AGENTS.md rule 9, start page, LESSONS, memory).

## Wins
- Smoke 3/3 then core 4/4 PASS (run 20261028-050346): import, compile (43 scripts), boot (90 frames; user dir in the temp folder), mannequin (65 bones, 3 skinned meshes, 86 clips, 1.80 m, TreeChopping plays 60 frames).
- The mannequin is the researched CC0 Superhero_Male body (the same body as Tyler's orange warrior): 1.80 m, 7.79 heads, 14,318 triangles, max 4 weights per vertex. The bend test uses 12 real frames from the Universal Animation Library clips; no visible collapse in the renders (council verdict pending at time of writing).

## Fails
- **The first mannequin was improvised** with the Skin modifier, three attempts, each worse ("blobby", no neck). Tyler was rightly angry: it was guessing, not research. It was discarded (moved to the scratchpad) and the no-guessing rule was written.
- The first Godot import failed: a .blend inside assets/ made Godot's headless import stop on the Blender-path error, so the GLB never imported. Fixed by keeping only the GLB in assets/ and the rest in a `.gdignore` folder.
- The test first looked for `TreeChopping_Loop`; Godot strips `_Loop` and marks those clips looping, so the clip is `TreeChopping`.
- My renders of the orange warrior were poor references; Tyler says he has much better ones.

## What went right (process)
- Checking the PC before building found everything needed already owned and licensed: the base body, two animation libraries (86 clips, including tree chopping) and a pilot BoneMap (`ual_bone_map.tres`).
- Bend-test poses from real clips instead of invented joint rotations.

## What went wrong (process)
- I skipped research for the mannequin and guessed at anatomy. Three rounds were wasted, and Tyler lost trust. The rule now says: a failed first attempt means stop and research.

## Lessons
- Never guess at what you don't know; check RESEARCH-INDEX and the PC's asset library first, then research how others do it. (promote; done)
- Keep .blend files out of a Godot project's imported folders. (promote)
- Godot's glTF import drops `_Loop` from clip names and loops them; look names up, don't hard-code them.

## Numbers
v5 copy 582 MB; mannequin 14,318 tris, 65 bones, GLB 6 MB with 86 clips; test run times: import about 3 s (cached), boot about 10 s, mannequin under 1 s (measured).

## Untested / open
- Whether `TreeChopping` is two-handed (Tyler chose a two-handed axe); BoneMap to SkeletonProfileHumanoid (reuse the pilot's map after checking it); the face on this body (Tyler had chosen no face for the improvised one); Quaternius's weights are not repainted by us; 7.79 heads vs the 8-head target; game-v5 reaches GitHub only when Tyler runs the sync.
- Orange warrior rework: ask Tyler for his references first.

## Honest rating
6/10 for the session's mannequin work: the final result is solid and tested in Godot, but it came after a guessing detour that cost Tyler's time and patience.
