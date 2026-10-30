# Stump chips ? 2026-10-29

## What was made
Nine light-tan box-mesh chips in one MultiMesh per non-legacy gather tree, positioned at terrain height. The stump depleted toggle shows them and regrowth hides them. Game: `scripts/starter_resources.gd`; capture: `tests/capture_stump_compare.gd`. Comparison: `docs/specs/rebuild/gathering-visuals/stump_chips.jpg`.

## Wins
Close runtime views show a small ground scatter without adding a ring, band, or prompt. Smoke passed 4/4; gather_card passed. The capture checks chips hide on standing and show on depletion, and restores saved state.

## Flaws
The natural 12 m views of all three sampled variants were obscured by plants; the chips did not establish the requested far readability. Even an attempted capture-only sightline clearing left the stump obscured in the chosen far frame. The existing capture test failed its cleared cut-face visibility threshold of 0.90 for variant 2 (0.874) and variant 3 (0.810); the precise occluder is not established. Rectangular chips look a little uniform close up. No manual play acceptance was performed.

## Lessons
A projected screen position does not prove a subject is visible. Check the actual frame and use natural foliage views when judging distance readability. State any capture-only clearing plainly.

## Numbers
Nine boxes, 108 triangles per tree, one MultiMesh instance per non-legacy tree, no chip shadows. JPEG 3,200 x 1,900, 1,354,294 bytes. Smoke 4/4; gather_card passed; capture comparison failed 2 cut-face checks. No performance measurement.

## Honest rating
45% toward the goal; progress on lifecycle and close appearance, but the 12 m acceptance goal remains unmet. First entry for this work; no prior rating.

## Next
1. Find a natural angle or improve foliage interaction so the stump and chips actually read at 12 m (medium; before acceptance).
2. Diagnose the existing cut-face visibility failures without lowering the threshold (medium; before acceptance).
3. Replace rectangular fragments with an appropriate existing irregular chip asset if one becomes available (quick; later).
