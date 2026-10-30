# Camp and Ford Step A ? placement and review, 2026-10-30

## What was made
Camp and Ford exteriors were placed in the live `C:/LocalStudio/GameEngine/immersive-anima-v5` opening via `scripts/world/camp_ford_art.gd`. The inn remains the existing stand-in for Step B. The eight-view before/after review sheet is `docs/specs/rebuild/ford/camp_ford_v1.jpg`; original captures and zoom crops are in `C:/LocalStudio/Backups/codex-2026-10-30/camp-ford-review/`.

## Wins
The camp fire and supplies visuals were replaced without moving their interactions. Hut, crates, two barrels, three cut native trunk pieces and a lantern were added. Ford has both homes, civic room, river store, workshop, three stalls, wagon, fencing, posts and native trees, with solid footprint colliders. A staged playthrough passed after moving barrels off the fire-to-shelter route (run 20261030-015453); the earlier obstructed run failed at OPEN08 and was stopped.

## Flaws
Step A is not accepted. Zoom review shows the fire as a faceted orange ball, a toy-like kit hut and barrels, and pale log ends with questionable apparent ground contact. The original primitive clash shelter and public bench remain, and the Ford background is bare provisional road-strip terrain with an exposed horizon. The inn is still a stand-in by instruction. The sheet is evidence of a provisional build, not a polished acceptance picture; the camp approach remains broad. The staged tour's Ford exterior shot frames the inn rather than the street. The final tour and prior golden were compared by eye: camp retains the listed failures, and shot 09 mainly shows the unchanged inn, so no golden was approved. Individual click picking, a continuous human walk, in-motion visual inspection and the 60 fps / 12 ms GPU budget have not been established. Existing Godot warnings remain.

## Lessons
Measure ground over the footprint, not only at its center. Keep props off the actual quest route and rerun the movement check after moving them. A numerical image diff and staged quest test cannot certify shape, style, or natural play.

## Numbers
The review sheet is 1600 x 1800 and 493,311 bytes. The exact final-layout smoke + core run passed 16/16, including mq02_flow and capture_tour (20261030-015744). The final staged playthrough passed (20261030-015453). No FPS, GPU time or new triangle count was measured.

## Honest rating
Partial progress, about 55% of Step A toward the requested visual and play acceptance; previously 0% placed. The new buildings and quest flow are present, but the visual failures and unverified player route prevent completion.

## Next
1. Replace or rework the fire, camp shelter and log ends, inspect actual ground contact and clear the clash shelter frame; repeat zoomed real-game captures.
2. Dress and validate the Ford backdrop and inspect every building footprint, collision, NPC, marker, and path in actual player movement; measure performance.
3. Rerun the required checks, review changed tour images by eye, approve only acceptable camp/Ford goldens, and then take up the inn as Step B.

## Eight-line handoff
1. Camp and Ford exterior art is live in the game; the inn is unchanged.
2. Fire and supply interactions and Ford quest markers were not moved.
3. Solid props and buildings have collision, and the hut has a sampled footing.
4. A blocked camp route failed once; moving barrels allowed the staged playthrough to pass.
5. The camp fire, hut, barrel style and pale log ends fail the visual review.
6. The primitive clash shelter and Ford's bare road-strip horizon remain visible.
7. No tour golden was approved; human walk, visual motion and GPU budget remain unverified.
8. Step A remains incomplete; fix those failures before starting the inn.
