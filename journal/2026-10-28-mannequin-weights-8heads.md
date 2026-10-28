# Mannequin: research, 8 heads, weights — Claude, 2026-10-28 (day after the overnight run)

## Goal
Tyler: "make sure your animation weights are proper and you've done the research", body shape/anatomy, 8 heads. Done = Tyler approves the mannequin.

## What was made (v5, PC master; reaches GitHub via the sync)
- Research: `docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md` (four topics, real pages quoted) + deltoid-helper sources (tech-artists.org/t/4529, Maya rigging wiki) + Godot class docs (CopyTransformModifier3D, BoneConstraint3D, Skeleton3D, SkeletonModifier3D).
- `source/measure_landmarks.py` (landmarks in head units; chin read from the front midline profile), `source/build_mannequin_base.py` (head shrink k=0.971 by pose-bake, feet on the floor, weight checks, build order), `source/rom_weights.py` + `source/rom_poses.py` (range-of-motion poses by geometry, area-ratio measure, region smoothing), `source/bake_rom_action.py` (ROM_Test clip), `tests/capture_rom.gd` (renders ROM frames in Godot; jobs rom_capture_*), `tests/test_mannequin.gd` (65 bones, BoneMap, 86 clips, height, chop moves the hand).

## Wins (measured)
- 8 heads: 7.79 -> 7.99; head 1.00 / torso 3.00 / legs 4.00 of an 8-head figure; weights identical through the reshape (checksums).
- Elbow weight fix: worst stretch 1.48 -> 1.05.
- Weights valid everywhere: max 4 influences, all sums 1.0.
- Godot: core 4/4 (run 20261028-132518); ROM frames rendered in Godot for the first time.

## Fails / honest notes
- First chin measurement was wrong (grabbed the neck), caught and fixed from the profile.
- Smoothing the shoulder, hip and knee made them worse (rom_pass1/2.json); not applied.
- Shoulder helper bones v1 and v2 and the armpit gradient gave no gain (Blender area 0.859 -> 0.857; Godot renders look the same); removed.
- My records overstated the helpers (council): corrected in DECISION-LOG. The first Godot helper driver turned the helper about the wrong axis on top of baked tracks; caught by the council, not by my test (which only checked angle size).
- The area-ratio measure and its 0.80/1.25 thresholds are my own (INFERRED), not sourced.
- Final council (fix first) found my Godot captures invalid (constant-key step did nothing in Blender 5.2) and the sheets stale. Fixed: keys set via the channelbag (18200/18200), captures now verified against Blender (0 poses off by more than 5 deg); helpers still show no gain (and v2 measured 0.831 vs 0.859 in Blender), so removal stands. Sheets re-rendered on the final 65-bone body.
- Still open: the KNEE in full flex (0.66, present since the original weights; not the hip as I first wrote); shoulder behind head 0.859 (no fix found); known visual weak spots: neck sinks into the shoulders (kneel, harvest), glute bulge/pinch (crouch, roll, sword heavy B), forearm twist kink; anatomy sculpt waits for the real warrior (shoulders 2.72 heads wide, legs and hands slimmer than the target build).

## Lessons
- A test that checks only "how much" can pass a wrong "which way"; test the direction too. (promote)
- Re-measure on the same vertex set when weights move between groups.
- Exporters bake constraints into clips; do not drive the same bone again at runtime.

## Honest rating
6.5/10: the body and weights are now measured and valid, but the shoulder spot is unsolved and the day included two overclaims the council had to catch.
