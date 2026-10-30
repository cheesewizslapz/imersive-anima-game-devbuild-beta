# Codex chop clip v1 — 2026-10-29

## Goal and what was made
First two-handed chop on the approved v5 mannequin. Made `source/make_two_hand_chop.py` in the v5 game folder as an **incomplete blocking and measurement script**; no clip or offset was exported. Inspected the 67-bone rig and the actual axe. The mannequin's feet point Blender -Y; the blocking rig is rotated to face +Y. Axe blade bounds are approximately x 0.030–0.305 and z 0.556–0.929 relative to its imported root.

## References
Read `docs/research/2026-10-29-two-handed-chop-step2.md`, `2026-10-29-cmu-79-1-check.md`, the relevant gathering, tool-handling, rigging and Blender workflow research index rows, and the [Blender IK manual](https://docs.blender.org/manual/en/latest/animation/constraints/tracking/ik_solver.html). The CMU data is a timing reference, not a demonstrated standing-tree cut. See `docs/research/2026-10-29-chop-ik-reach-check.md` for the one correction.

## Wins and numbers
Blender 5.2.2 headless imported both assets. After one reach-based correction, all-frame wrist-bone-head to marker error measured below 0.0001 m for both hands; these are mathematical markers, not proof of a visible closed grip. Maximum foot-head drift was 0.0012 m left and effectively zero right; maximum measured elbow bend was 86.6 degrees left and 48.2 degrees right. Frame 0 and 44 marker errors matched. These are live constraints, not a baked export.

## Flaws and failures
The initial hand misses reached 0.3103 m left and 0.3320 m right. After correction, frame 25 blade marker was (0.1635, 0.7568, 1.2491) m; distance to the infinite cylindrical surface was 0.0531 m, over the 0.03 m gate, and the edge is 0.2491 m above the requested 1.0 m height. The marker is an approximate blade extremum and has not been checked visually. No wrist angle, finger grip, elbow direction, silhouette, true loop seam or root-space export has been verified; the staggered stance and weight shift are missing. Script stops at blocking and intentionally has no bake/export, JSON, render sheet, or 12-line program summary. Do not use it as a finished generator. The feet were checked at bone heads only, not all vertices or foot orientation.

## Lessons
Arm reach, shaft orientation, stance and blade contact must be solved as a coupled problem; moving the shaft to satisfy both arms alone can defeat contact. Measure geometry and review the pose from the intended cameras and in motion.

## Untested and rating
Godot import, integration, in-game playback and Tyler's look remain untested. Rating: not rateable as an animation; blocking experiment only, not a deliverable or visual progress toward approval. No earlier clip in this task to compare.

## Next
1. Research a coupled stance/shaft/contact solution and check the actual cutting edge.
2. Rebuild blocking with planted staggered feet, readable poles, and correct hand orientation; inspect three views before baking.
3. If gates pass, bake/export, independently reimport, and test in Godot before Tyler reviews the motion.
