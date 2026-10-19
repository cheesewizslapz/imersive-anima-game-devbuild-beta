# Pilot performance patch 1
Implements step 1 (measurement) and fix 1 (fewer triangles in code-built plants) of `docs/specs/2026-10-19-pilot-gpu-budget-plan.md`.
Status: **untested in Godot.** The patch script was tested only against fixture files (see journal/2026-10-19-pilot-perf-patch-1.md).

## What it changes
Only `scripts/pilot.gd` and `scripts/forest_accents.gd`. **With no switches, the game behaves exactly as before.** Every new behaviour needs a command-line switch after `--`:

| Switch | Effect |
|---|---|
| `--perf-report=<label>` | vsync off, uncapped fps, GPU timer on; measures frames 121–600; writes `evidence/perf-<label>.json`; prints `PERF_REPORT_DONE <label>`; quits |
| `--perf-at=x,z[,yaw]` | puts the player (and the follow camera) at that spot |
| `--lowpoly-plants` | rosette blade 1,024→144 triangles, fan/cup 1,536→512, frond 1,344→336, carpet leaf 96→48 |
| `--hide=rosettes,fronds,carpet,ferns,background` | hides those groups (any subset) |
| `--no-msaa` | MSAA off, TAA stays |
| `--no-omni-shadows` | the 3 house lights stop casting shadows |
| `--shadow-distance=90` | sun shadow distance (default 145) |
| existing `--native-probe=4/5/6` | no sun shadow / no SSAO / no fog |

The report also records draw calls, objects, triangles (`primitives`), video memory and a **placement hash** (a fingerprint of every object's position to the millimetre). The hash must be identical between `base` and `--lowpoly-plants`: if it differs, the forest layout moved and the change is wrong.

## Before applying
1. Open question 6 must be settled; apply to the folder that will become the next checkpoint, after the other session's work is sealed.
2. List files changed since the last seal (lesson).

## Apply (in the pilot folder)
```
python -I <repo>/docs/specs/patches/pilot-perf-1/apply_perf_patch.py           (dry run, writes nothing)
python -I <repo>/docs/specs/patches/pilot-perf-1/apply_perf_patch.py --write   (backs up, then patches)
```
Require `PERF_PATCH_DONE`. If it prints `ABORT ... anchor ... found 0 times`, the scripts changed since this patch was written; nothing was touched. Send me the message and I'll re-target it.
Undo: put back the two `*.pre-perf-patch` files.

## Measure
Run each line with the pilot's Godot executable (as in `Start-Pilot.cmd`) and `--path .`, at both gathering spots (take x,z,yaw from the checkpoint 28 frame-time script). Run base, the case, base, the case (A/B/A/B), because one run lies.
```
-- --perf-report=base --perf-at=X,Z,YAW
-- --perf-report=noshadow --perf-at=X,Z,YAW --native-probe=4
-- --perf-report=nossao --perf-at=X,Z,YAW --native-probe=5
-- --perf-report=nofog --perf-at=X,Z,YAW --native-probe=6
-- --perf-report=nomsaa --perf-at=X,Z,YAW --no-msaa
-- --perf-report=noomni --perf-at=X,Z,YAW --no-omni-shadows
-- --perf-report=shadow90 --perf-at=X,Z,YAW --shadow-distance=90
-- --perf-report=hide-rosettes --perf-at=X,Z,YAW --hide=rosettes
-- --perf-report=hide-fronds --perf-at=X,Z,YAW --hide=fronds
-- --perf-report=hide-carpet --perf-at=X,Z,YAW --hide=carpet
-- --perf-report=hide-ferns --perf-at=X,Z,YAW --hide=ferns
-- --perf-report=hide-background --perf-at=X,Z,YAW --hide=background
-- --perf-report=lowpoly --perf-at=X,Z,YAW --lowpoly-plants
```
Note: `--native-probe` also turns on capture mode, which swaps in a review camera; treat those three as rough until checked. Then screenshot base vs `--lowpoly-plants` from the same camera at close, mid and far distance before accepting fix 1.

Send back the `evidence/perf-*.json` files; I'll rank the next fixes from real numbers.
