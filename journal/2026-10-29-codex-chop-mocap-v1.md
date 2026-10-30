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


## Continuation: close review and conservative collision screening

### What was made
Re-rendered `docs/specs/rebuild/gathering-visuals/chop_mocap_v1_sheet.jpg` (87,291 bytes, 2000 x 900) and `chop_v2_vs_mocap_v1.jpg` (65,290 bytes, 2000 x 600). Previous JPEGs are backed up alongside them with `.bak-before-close-review`. The 5 columns are frames 0, 72, 89, 101, 113 at 60 Hz; rows are gameplay, left side and front 3/4. The comparison uses recorded v2 poses, top, and mocap, bottom; this is a reconstruction, not a live recording. Capture script and full per-frame JSON are in the v5 game at `tests/capture_chop_mocap.gd` and `evidence/chop_mocap_measurements.json`. Existing research and capture references are listed in the preceding continuation.

### Capture and visual findings
Grey studio with dark ground; capture library is an occlusion/framing utility, not a forest-lighting preset. Camera 2.8-3 m away; 46-degree review FOV to fill roughly two-thirds to three-quarters of panel height, aiming near chest. Gameplay camera follows the right-shoulder direction and 0.4 m lateral offset in `scripts/player.gd`; real camera FOV is 75 degrees, and its parallel look direction is replaced here by look-at, so this is a close review approximation, not a literal gameplay camera. Trunk is hidden in side and front rows to expose the subject. In the comparison some v2 axe parts are occluded by the trunk or body. Both sheets were visually inspected. Crossed legs and open hands are conspicuous; side view is partly self-occluded. These stills do not establish smooth motion or contact.

### Measurements
Handle angle is the unsigned angle between shaft axis and vertical, 0 = vertical, 90 = horizontal. Frame 72 wind-up 86.13 degrees, frame 89 downswing 88.31 degrees, frame 101 estimated impact 82.09 degrees. At frame 72 the estimated head marker is 0.323 m above the right shoulder, 0.414 m to the character's right, and 0.058 m forward, not behind it. Thus the handle lies nearly flat, not vertical-to-diagonal behind the shoulder. At frame 101 the model's positive-X blade-side axis points toward the positioned trunk (horizontal radial dot 0.777); this suggests the blade side faces the trunk, but the actual sharpened edge and contact point have not been identified, so edge-first bark contact is not proven. The trunk position itself was defined from an approximate blade marker.

Every loop sample 0-126 was screened. For each axe mesh its local AABB was expanded by the body capsule radius and tested against the bone-to-bone segment: neck-to-head radius 0.12 m, spine-to-chest 0.19 m, and each upper-arm-to-lower-arm 0.09 m. The neck-to-head proxy does not cover the full skull. This expanded-box method is a conservative broad-phase approximation, not exact mesh/capsule intersection; `GA_Body` includes empty space around the whole axe, and radii are approximate, so the following are candidate overlaps, not confirmed penetrations. No mesh AABB is on a hand; hands are intentionally omitted because they grip the shaft.

- Any axe mesh versus a proxy: all frames 0-126.
- Blade AABB versus head, chest or either upper arm: none.
- Body AABB versus head: 42-90; chest: 0-47, 88, 93-126; left upper arm: 0-30, 45-64, 82-126; right upper arm: 0-56, 84-126.
- Lashings AABB versus head: 59-83; chest: 0-46, 122-126; left upper arm: 12-31, 42-55, 84-88; right upper arm: 46-54, 86-88.

### Wins, flaws, lessons and verification
Close sheets show the faulty flat hold and crossed legs; both are well under 2 MB. The tests passed: measurement and capture 2/2 in run 20261029-230644, and final capture 1/1 in run 20261029-230733. These verify the scripts completed, not true blade contact or precise collision. The collision screen is useful for identifying suspect ranges but its broad box cannot prove penetration, and the head proxy is incomplete. Blade cutting edge, grip, live playback, foot motion and normal-speed feel remain unverified. Lesson: size review subjects for the actual decisions and distinguish broad-phase overlap from surface contact. Honest rating: 45% toward a reviewed candidate (previously 35%); visual diagnosis improved, motion remains unsuitable for approval. Next: identify real edge and use tighter axe geometry plus full body proxies; diagnose crossed-leg retarget and grip; inspect normal-speed playback and trunk contact. No gathering wiring changed.
