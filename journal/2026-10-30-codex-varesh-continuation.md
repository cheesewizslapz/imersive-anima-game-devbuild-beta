# Varesh continuation — Codex, 2026-10-30

## Goal
Continue Varesh from Claude's saved handoff toward a game-ready creature and report progress together with the build plan. Preserve the original source and Tyler's protected world layout.

## Sources and research
Read the project quick context, status, open questions, lessons, research index, task map and review checklist during the studio audit. For this task read the Varesh handoff, forest look spec, head plan and critique; research-index rows for Blender-to-Godot workflow and asset animation playbook. The plans contain untested methods, not proof of quality.

## What was made
Created `docs/plans/2026-10-30-build-continuation-proposal.md`, two isolated head-fit previews, source-inspection and preview scripts, failed-review screenshots and `docs/research/2026-10-30-varesh-head-isolation.md`. All preview edits were made on in-memory copies; no original model or game file changed.

## Wins
The saved handoff scene opened successfully in Blender 5.2.2. The source animal was rendered and its CC BY 4.0 listing metadata checked and logged. The second preview removed the spurious legs from the first. A separate review identified S76's model and animation hookup requirements.

## Fails
Both new planar-fit previews failed: the first included the source animal's legs; the second still had a large open neck and a soft cat-like head. A disposable background Grab-brush probe made no measurable movement; a second probe crashed Blender. No creature source was open in that probe. Two fit attempts used: switch method.

## What went right (process)
Started from existing source and recorded references, rendered the results, inspected at close range, and retained both failures for review.

## What went wrong (process)
The infinite plane selected overlapping limbs, and a second cut could not solve head anatomy or the open neck. A successful operator status did not prove brush motion, and forcing the headless view caused a crash.

## Tools and tricks
Blender background Workbench rendering and read-only source metadata. Grab crash reproducer is disabled by default; do not use it on production.

## Lessons
Do not treat a scripted edit or operator return as visual acceptance; measure deformation and visually review. An infinite cut is not an anatomical selection.

## Numbers
Source inventory: sculpt5 body 205,910 polygons; head source spans three meshes. The preview retains high-poly source and is not a roughly 10,000-triangle game mesh. No new performance measurement.

## Untested / open
Head fit and whole-creature look remain failed. Topology, UVs, materials, rig, animation, Godot integration, performance and Tyler's approval remain open. The background sculpt method is not proven and crashed on a disposable sphere. A different safe sculpt route or suitable source is needed.

## Honest rating
2/10 toward the finished creature: failure documented and source/licence confirmed, but no acceptable new model or in-game proof. The planning document is complete as a proposal.

## Next
1. Establish a safe visually guided sculpt method on a protected copy or identify a different suitable licensed source with Tyler's required approval.
2. Prove the whole grey silhouette before topology, materials, rigging or animation.
3. Integrate the model and verify animation, light-attack timing, rewards, save behavior and player-controlled performance in Godot.
