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


## Continuation: retarget and first review attempt
Read AGENTS.md, QUICK-CONTEXT, relevant STATUS, OPEN-QUESTIONS, LESSONS, TASK-MAP and the animation/gathering rows of RESEARCH-INDEX. Used the existing CMU 79-1 check and two-handed-chop research, the 2026-10-27 rigging/gathering report and 2026-10-19 gathering methods and weapon handling research. Existing jump retarget and capture library supplied the implementation pattern. Tyler explicitly chose mannequin v5, the real trial and 60 Hz. No git used.

Built `assets/character/mocap/cmu_79_01.glb.import` with the CMU humanoid BoneMap at 60 Hz; `tests/build_chop_mocap.gd` saves `assets/characters/mannequin/chop_two_hand_mocap.res` (resource name Chop_TwoHand), source frames 37-163, last six intervals blended into the start. `scripts/two_hand_axe_hold.gd` aligns the shaft with both hand-bone origins, left grip 0.08 m up, with blade side radially away. Tests and measurements are registered in the suite. No live gathering changes.

Initial render exposed the axe floating far from the hands. Investigation of GLB node transforms and Godot node tree established the authored `GatherAxe_Woodland_ROOT` sits at +1.10 m in its outer scene. The one fix accounted for that transform and moved the front camera clear of the trunk; measurement and capture jobs both passed after that correction. The corrected screenshots still show visibly crossed legs and the mannequin and grip are too small for reliable review. The axe now appears near the hands, but contact and grip are not proven. Per rule 9 and Tyler's one-fix instruction, stop rather than tune the pose again.

## Measurements and limits
Measured candidate: 2.100 s, impact candidate at 1.683 s (loop frame 101, source frame 138), following fastest blade descent at frame 89. This uses an estimated blade marker in the model frame (x=0.17, y=0.74, z=0), not a verified cutting edge; position relative to root = x -0.552 m (right), y 1.014 m, z +1.037 m (forward). The radius 0.2 m cylinder is positioned so that marker touches its surface mathematically. Retarget/hands/marker and camera have not established actual blade contact with bark.

Hand-origin separation min 0.161 m, median 0.263 m, max 0.337 m; no frames exceed 0.35 m. Horizontal hips drift sampled 0.000 m. Endpoint rotation difference read from animation tracks up to 0.119 degrees, and the last 60 Hz sample to the start changes up to 8.577 degrees (LeftHand). The earlier measurement's seek-to-loop-end value wrapped to the first pose; use the direct track numbers instead. Six-frame blending ensures matching endpoints but does not prove acceptable velocity or foot motion.

Frames are zero-based loop samples, 0-126: elbow bend >60 degrees left 32-124; right 0-4 and 26-126. Wrist >60 degrees: none by the existing rest-relative wrist swing metric; this does not establish safe anatomy or closed fingers. Axe/head/body intersections were not measured; the small stills cannot support a frame list. Full measurements are in `evidence/chop_mocap_measurements.json`. The baseline row is a recorded v2 pose reposed onto mannequin v5, with its tool reconstructed using the existing grip transform in this simplified scene; it is not a live-game recording or identical game environment.

## Review and verification
`docs/specs/rebuild/gathering-visuals/chop_mocap_v1_sheet.jpg` (85,862 bytes) and `chop_v2_vs_mocap_v1.jpg` (59,732 bytes) are failure evidence, not review-quality approval sheets. Viewed both: distant framing, crossed legs, uncertain fingers and contact. Neither normal-speed playback nor collision geometry was checked. Suite results: import/build 2/2, initial measurement 1/1, corrected measurement/capture 2/2, seam diagnostic 1/1. These jobs prove creation and sampling only, not a successful visual gate. The first result was a visibly detached tool; the one allowed correction fixed its 1.1 m offset but left the visual defects above.

Wins: source imported on humanoid profile, candidate saved, shaft node offset identified, endpoints and hand distances sampled. Flaws: crossed leg silhouette, review framing too small, marker approximate, body/head intersection unknown, unverified grip, contact and continuous motion. Lesson: inspect imported node transforms before fitting a prop, and make capture framing adequate before judging a motion. Honest rating: 35% toward the requested reviewed candidate, up from the earlier 10% conversion-only estimate; not approved. Next: research/diagnose leg retarget and silhouette; establish exact axe edge and mesh collision check; make readable, representative camera captures and inspect continuous motion before any integration.

## 12-line summary
1. CMU 79-1 stroke 1 imported and retargeted onto mannequin v5.
2. `Chop_TwoHand` candidate length: 2.100 seconds.
3. The last six frames blend toward the loop start.
4. Endpoint rotation difference: up to 0.119 degrees.
5. Last sample to start: up to 8.577 degrees at the left hand.
6. Horizontal hips drift: 0.000 m in sampled poses.
7. Hand separation: 0.161 / 0.263 / 0.337 m min / median / max.
8. No sampled hand separations exceeded 0.35 m.
9. Candidate impact: 1.683 s; marker right 0.552 m, forward 1.037 m, height 1.014 m.
10. Elbows exceed 60 degrees on the ranges recorded above; wrist metric reports none.
11. Two JPEGs saved as failure evidence; crossed legs and small framing prevent approval.
12. Axe-body intersections and true blade contact remain unverified; live gathering unchanged.
