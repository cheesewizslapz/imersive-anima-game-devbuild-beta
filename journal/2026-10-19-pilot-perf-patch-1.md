# Pilot performance patch 1 — Claude (lead designer, cloud), 2026-10-19

## Goal
Give the PC session a ready-to-apply patch for the GPU plan's measurement step and fix 1, so the next Godot session measures instead of guessing. Done = a patch script that changes nothing by default, refuses to apply if the code has drifted, and has run instructions.

## What was made
`docs/specs/patches/pilot-perf-1/` (`apply_perf_patch.py`, `README.md`). Branch `agent/pilot-perf-patch-1`.
The patch adds test-only switches to `pilot.gd` and `forest_accents.gd`: `--perf-report`, `--perf-at`, `--lowpoly-plants`, `--hide=<groups>`, `--no-msaa`, `--no-omni-shadows`, `--shadow-distance`. The report writes GPU median, draw calls, objects, triangles, video memory and a placement hash.

## Wins
- Patch-script mechanics tested on fixture files: dry run, write, CRLF line endings preserved, refuses a second application, refuses an anchor that appears twice, writes nothing on any failure.
- Mesh index maths checked in Python for every grid size (all indices in range). Triangle counts: rosette blade 1,024→144, fan/cup 1,536→512, frond 1,344→336, carpet leaf 96→48.
- Fan and cup keep their full width resolution (33 columns) so the pleats and rim ripple survive; only rows along the length drop.
- Placement hash lets the run itself prove the forest did not move.

## Fails
- **Not run in Godot. The GDScript has never been parsed.** A typo would show up as a script error on launch.
- The anchors were copied from the GitHub versions of the files. If the master pilot has drifted (the other session is editing it), the script will abort, safely, and need re-targeting.
- The fixtures contain only the anchors, not the full real files; anchor uniqueness in the real files was checked by reading, not by running.
- `--native-probe` switches turn on capture mode (review camera), so their numbers are not directly comparable to follow-camera runs.
- Could not clone the repo from this environment (timeouts), so I could not run the patch on the real files.

## What went right (process)
Defaults unchanged; every behaviour switchable; all-or-nothing writes with backups; completion marker; layout fingerprint built into the measurement.

## What went wrong (process)
Nothing new beyond the clone timeouts noted before.

## Tools and tricks
- Exact-anchor patching: count each anchor, require exactly 1, check all before writing, normalise CRLF and restore it.
- `String.md5_text()` over millimetre-rounded positions as a cheap layout fingerprint.

## Lessons
- Ship engine changes from the cloud as anchor-checked patch scripts with dry runs, not edited copies of PC-owned files that sync would overwrite. (promote)

## Numbers
Triangles per mesh (from index maths, run here): listed above. Patch script 174 lines. No engine numbers.

## Untested / open
Everything in Godot. Needs open question 6 settled, then one PC session: apply, run the measurement list, send back `evidence/perf-*.json`.

## Honest rating
6/10: ready to use and safe to try, but the GDScript has never been parsed.
