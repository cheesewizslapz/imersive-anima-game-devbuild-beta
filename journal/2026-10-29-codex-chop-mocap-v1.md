# CMU 79-1 chop mocap v1 ? 2026-10-29

## Goal
Retarget the approved CMU 79-1 first stroke to mannequin v5, assess the two-hand axe and make comparison captures before any live integration.

## Research and plan
Read indexed `docs/research/2026-10-29-cmu-79-1-check.md`, `2026-10-29-two-handed-chop-step2.md`, and relevant sections of `2026-10-19-weapon-skill-tool-handling-data.md` and `2026-10-27-animation-rigging-gathering.md`. Existing `tests/capture_mocap_jump.gd` and the source and mannequin BoneMaps define the intended route. CMU lists this trial at 60 fps; its first stroke is approximately frames 37?163, with an already measured poor candidate seam. The new GLB is not yet retargeted.

## What was made
Added optional `--fps` to `source/asfamc_to_bvh.py`; default stays 120. Converted the existing local 79-1 ASF/AMC to 60 fps BVH, then made `assets/character/mocap/cmu_79_01.glb` using the existing Blender converter. Source backup has suffix `.bak-2026-10-29-chop`.

## Wins and numbers
Converter checks passed for default 120 fps, 60 fps, two-frame cut and rejecting zero fps. BVH: 586 frames, header 0.016667 s, 503,688 bytes. Blender reported 59.9988 fps and wrote a 277,528-byte GLB. The slight rate difference comes from the six-decimal BVH frame time.

## Flaws / untested
The requested clip, two-hand hold, impact and seam measurements, collision checks, and both review sheets are missing. The GLB has not been imported with the CMU BoneMap, played in Godot, or visually reviewed. No claim can be made about its retarget, contact or suitability. Godot was not run; live gathering was not modified. This is incomplete work, not an animation candidate.

## Lessons
An intermediate GLB and correct source timing do not validate a retarget or establish a contact point. A mapped import and sampled mannequin poses must precede blade and trunk placement.

## Honest rating
10% toward the requested end result, an unreviewed estimate; timing conversion only. No earlier comparable mocap candidate rating.

## Next
1. Configure the imported GLB using the same CMU humanoid BoneMap as the jump, and validate against mannequin v5 via the suite.
2. Extract the first stroke with in-place root and measured seam; build and inspect the axe hold and identify contact.
3. Run the registered capture and measurement job, inspect both requested sheets, and report actual failures.
