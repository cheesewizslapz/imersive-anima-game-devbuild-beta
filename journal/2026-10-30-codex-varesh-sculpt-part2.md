# Varesh visually guided sculpt — Codex, 2026-10-30

## Goal
Try a visually guided sculpt on a protected copy and continue toward a creature that looks right and works in the game. Preserve Tyler's existing world and original Blender source.

## Sources and research
Studio quick context, status, questions, lessons, research index, task map and checklist; Varesh handoff and `docs/research/2026-10-30-varesh-head-isolation.md`. Relevant index rows: Varesh forest look and head plan, Blender-to-Godot workflow, rigging/animation research. The prior plane-cut route failed twice and must not be repeated.

## What was made
Built a hidden windowed Blender brush probe and two guided sculpt candidates on copies of the existing blank-headed creature, then tried two source-face isolation candidates on copies of the licensed original. Screenshots are under `docs/specs/rebuild/varesh/evidence/`; editable failed candidate copies are stored in the Varesh incoming asset folder under `codex-guided-sculpt-review/`. No candidate was imported into the game.

## Wins
The hidden-window Grab probe moved a disposable sphere without taking over the desktop. A first stroke on the actual copy moved 546 vertices, at most 0.008699 m; the projected-Grab retry moved a maximum of 0.012287 m. The source-face slice candidates reported zero non-manifold edges. These are tool/mesh checks, not visual passes.

## Fails
The guided sculpt route failed twice: the first made a cheek bulge and the retry still had a blank, blunt head. Switched to the already-licensed original face and tried a measured ear mask twice; the first left cut-off ears, the second produced flat triangulated side patches and still read as a hyena. Neither looks like the approved forest predator. Both routes stopped after two attempts.

## What went right (process)
Checked tool operation on a disposable sphere and used saved copies, measured movements, real multi-angle renders and close review. The original model and game were not changed.

## What went wrong (process)
After the first ear-isolation run the existing review renderer saved a same-named review .blend over that *experimental copy*. Blender retained its automatic `.blend1` backup; that backup was copied to the failed-candidate folder. The original source was never overwritten. Renderer output names need explicit separation on future runs.

## Tools and tricks
Blender 5.2.2 windowed with its window hidden; background Workbench review renders. Blender's sculpt brush and mask documentation was opened and added to `docs/research/2026-10-30-varesh-guided-sculpt.md`. Source model metadata for possible alternatives was inspected without downloading or adopting any asset.

## Lessons
Do not infer visual success from an operator return code or manifold count. Measure and inspect the actual surface and preserve the named source copy; ensure review render scripts cannot overwrite it.

## Numbers
Sphere test maximum displacement 0.474663 m (tool test, not asset). First guided stroke max 0.008699 m across 546 vertices; projected-Grab retry max 0.012287 m. Two source-face tests: zero non-manifold edges, but both visually failed. No engine or GPU performance measurement.

## Untested / open
No acceptable grey creature or proven production sculpt route. Rig, materials, topology, animation, game integration, play and performance all remain untested. A genuinely different guided approach or approved new base is needed; do not repeat the plane or ear-mask routes.

## Honest rating
2/10 toward a finished Varesh: the hidden brush route was made operational and its limits are clearer, but the result still fails the visual target and is not in the game.

## Next
Research an alternative that can preserve believable facial anatomy while changing the animal identity, or present a suitable new licensed source to Tyler before adoption or download. Review one grey whole-creature result before rigging. Once accepted, create and verify retopology, animation and S76 gameplay integration.
