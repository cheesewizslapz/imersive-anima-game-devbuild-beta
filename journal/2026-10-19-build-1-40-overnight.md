# 2026-10-19/20 — Overnight build: levels 1-40 into v4.3 (Claude Code)

Branch `agent/build-1-40`. Tyler released the adventure hold. The pilot is good enough. Build the whole game to level 40 (story, skills, crafting, everything) into v4.3, with the pilot homestead as the start area and the garage hub removed. Run all night, with a watcher on every task so nothing loops.

## Needs Tyler
(filled in as the night goes; final list at the end)

## Setup (done before any game edit)
- Decisions recorded: DECISION-LOG (hold released, garage removal, full 1-40 scope), AGENTS.md rule 7 rewritten, OQ 36 decided.
- Backups:
  - game master minus .godot, captures, addons and assets: `C:\LocalStudio\Backups\immersive-anima-v4.3-2026-10-19-pre-build-1-40\` (2,044 files, 708 MB, plus an asset manifest);
  - Tyler's real saves (`%APPDATA%\Godot\app_userdata\Immersive Anima`, `C:\LocalStudio\GameSaves`): `C:\LocalStudio\Backups\real-saves-2026-10-19-pre-build-1-40\` (433 files, 182 MB).
- Found: the game's `tests/run_all.sh` isolates saves with XDG_DATA_HOME, which Godot on Windows ignores, so the old suite could write into real saves. New `tests/run_suite.py`:
  - one Godot at a time (lock file, plus a wait while any other Godot is open on the project);
  - fresh APPDATA and LOCALAPPDATA per job;
  - process-tree kill on timeout;
  - a job passes only on its pass line with no script or parse errors.
  `tests/suite.json` holds the 30 old jobs plus a new `compile` job. `tests/suite_edit.py` makes locked edits.
- Baseline: the old suite run with APPDATA redirected (results in the backup folder).
- Scouting: six read-only scouts plus a critic mapped the game, the pilot and canon (`docs/specs/build-1-40/scout-maps.json`). Key facts:
  - the pilot terrain is the game's own terrain (hashes match);
  - the pilot origin is world (-1496, -14.354, 904);
  - there must be one campaign authority, and the campaign is a separate profile folder, so the real saves never change.
- Build brief for every agent: `docs/specs/build-1-40/BUILD-BRIEF.md`.
- The studio Godot lock (`_godot_lock.txt`) is marked HELD.

## Stage A + data track (workflow wf_3dda0ac8-18f)
A1 garage out -> A2 campaign core -> A3 homestead port. D1 canon import, D2 main-quest stages, D3 side-quest stages, D4 dungeons and D5 stand-ins run in parallel. Each task gets an independent watcher, one fix round at most, then an end-of-stage watchdog.
- 23:00-23:40:
  - The old run_all.sh baseline hung at scene_load. Cause: `scripts/dungeon/dungeon_runner.gd` is truncated on disk (DBoss and DDoor missing, unchanged since Oct 13), so `--debug` stopped at a debugger prompt. I killed every baseline process. A1 moved the file to `_to_delete/` (pre-existing defect; nothing loads it).
  - **Process mistake (mine):** I sent a message to A1 while it was still running inside the workflow. That resumed a second copy of the agent, and the two copies briefly worked in the same folder. The copy outside the workflow was told to stand down without applying anything. Baseline `tests/results/20261019-232047` is valid only up to `avatar`; from `sparring` on it tested a half-edited hub.
  - Rule from now on: never message a workflow agent mid-run; answer its questions in the next stage brief instead.
