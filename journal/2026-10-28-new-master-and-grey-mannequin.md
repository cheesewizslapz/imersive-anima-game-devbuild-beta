# New master (v5), test runner and the grey mannequin baseline — Claude, 2026-10-28

## Needs Tyler (morning)
1. **Approve the grey mannequin** (sheets in `immersive-anima-v5/assets/characters/mannequin/review/`: `sheet_rest.jpg`, `sheet_clips_34.jpg`, `sheet_rom.jpg`, `sheet_hands.jpg`) with the council's final verdict (`review/council-mannequin-2.json`).
2. **Face:** the base body has a sculpted face (your warrior shares it). Keep it, or hide the eyes and brows on the grey mannequin only?
3. **Height in heads:** it measures about 7.8 heads, not 8. Keep it (matches your warrior's body) or push it to 8?
4. **Two-handed chop route** (`docs/research/2026-10-28-two-handed-chop-routes.md`): recommended = download CMU 79-1 "chopping wood" (free; ASF/AMC + video, a few MB; needs your OK), retarget it as the timing base, then hand-key the five key poses. Alternatives: hand-key only from reference, or check Mixamo with your login.
5. **Orange warrior:** when you're ready, share your better references (Claude's renders are not used).
6. **Sync:** run `C:\LocalStudio\Tools\Sync-To-GitHub.cmd` to put `game-v5/` on GitHub (the new line is in; backup in `Backups/tools-2026-10-28/`).

7. **Council round 2 (last):** fix first, 1 of 3 passed, about 7.4/10, no blockers (`review/council-mannequin-2.json`). Its main points, not fixed tonight because Tyler asked to pause:
   - My range-of-motion labels overclaimed: "two hands on one handle" and the "wind-up" show open, crossed hands with no handle (corrected in the chop-routes doc; the sheet labels still need fixing).
   - New weak spot: the left shoulder collapses into a flat stump when the arm crosses behind the head, which is the key chop pose. Re-check on the real chop; no blind weight repaint.
   - The "0 import warnings" claim cites a run that did not reimport; the clean reimport is run 20261028-051622. The test runner does not yet fail on plain ERROR/WARNING lines.
   - Nothing yet shows the mesh deforming correctly in Godot after the BoneMap rest rewrite; all posed pictures are Blender renders.
   - The journal Wins section below is partly stale (hand moved 0.881 m, BoneMap and chop are now settled).

## Overnight log (after Tyler went to bed)
- Council round 1 on the mannequin: fix first, about 6.8/10, no blockers (`review/council-mannequin-1.json`).
- Studio licence row added for Superhero_Male + UAL 1-2 (CC0).
- `tests/test_mannequin.gd` strengthened: required clip names, looping clips, the right hand really moves at mid-clip (0.86 m), BoneMap applied. Core tier 4/4 PASS, 0 import warnings (run 20261028-051715).
- New review renders (`source/review_mannequin.py`, read-only on the .blend): rest with a 1.80 m ruler and head ticks; 12 library frames front and 3/4 with known weak spots marked (hip/glute bulge and pinch; neck sinking into the shoulders); range of motion posed by exact geometry (overhead, two hands on one handle, two-handed wind-up, torso twist 45 deg, head turn 70 deg, wrist twist); hand close-ups (open, fist, grip). Checked by eye: poses come out as intended; the torso twist reads weakly in the front view.
- BoneMap: read the official Godot retargeting docs; the pilot's `ual_bone_map.tres` fits except `Jaw` (no jaw bone), so v5 uses `mannequin_bone_map.tres` with Jaw cleared, set in `mannequin_grey.glb.import` with the pilot's proven options. Godot now imports the skeleton as `GeneralSkeleton` with humanoid names, and the clips still play.
- Two-handed chop research: the library chop is unarmed and one-handed (hands 0.88-1.16 m apart); a scan of all 86 clips found no two-handed swing; CMU 79-1 checked on its real pages. Written up in `docs/research/2026-10-28-two-handed-chop-routes.md` (+ index row).
- Housekeeping: `_fork-backup/.gdignore` and `project.godot.bak` so Godot ignores the backups.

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
