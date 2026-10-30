# Ford v3 attempt ? 2026-10-30

## What was made
A prototype blended the existing homestead brown mud into the road-strip forest floor, and two attempts layered existing forest trees and ferns around Ford. Both live world scripts were restored from backup after visual failure; the prototype scripts and original 1600x900 captures are under `C:/LocalStudio/Backups/codex-2026-10-30/ford-v3/`. The four-view comparison `docs/specs/rebuild/ford/ford_v3.jpg` is evidence of the failed prototype, not the current playable scene: old is left, prototype is right, rows arrival, street, stalls, inn door.

## Wins
The central path blended into the ground with irregular edges and no raised geometry. Added trees reduced the large open gaps in the two street-facing captures. The capture job and original/zoomed images make the failure inspectable.

## Flaws
The path branches were placed approximately and the pictures do not prove they meet every actual doorway; it is not accepted. The skyline still has pale openings, the tour exterior still shows the horizon by the inn, and the repeated trees form an unnatural tangled wall. A ground edge is visible behind the stalls. The prototype was removed from live code. Street goods, loaded wagon, lights, extra people, signpost and roof-cap restyle were not attempted. The existing inn box was left alone as requested. Motion, walkability, GPU cost and the 60 fps / 12 ms budget were not measured. Existing logs contain warnings.

## Lessons
Verify door positions individually before drawing branches. Adding rows of the same large tree repeatedly does not solve the lower horizon cleanly; use a different, measured backdrop/undergrowth approach after two tries, and inspect all viewing angles plus the tour before moving on.

## Numbers
Comparison: 1600 x 1800, 730197 bytes. Two tree-layout attempts; originals and zoomed crops are retained. Prototype core run 20261030-043740: 17/18 including import; mq02_flow passed, tour flagged Ford exterior difference 0.1017 against 0.080 threshold. No golden was approved.

## Honest rating
Not accepted: 0% of the four ordered items finished in the live game. The test prototype demonstrated a possible path material, but its door connections and skyline failed review and were rolled back. Previous camp/Ford entry rated its own broader attempt at 45%; the figures are different scopes and not directly comparable.

## Next
1. Map and photograph each actual doorway; finish and verify blended paths from the street to each.
2. Use a different layered backdrop solution for horizon gaps without a wall of duplicated trunks; review arrival, inn and stall-side angles and measure performance.
3. Only after those pass, complete goods, lighting, townsfolk and the sign/stall restyle, then rerun the requested checks and review in motion.

## Checks after rollback
`python -I tests/run_suite.py --tier core` passed 18/18 including import, smoke jobs, mq02_flow and the tour (20261030-044306). The restored tour image was inspected and still shows the existing horizon gap; a passing regression score does not mean the art passed. `python -I tests/run_suite.py --job playthrough` passed 2/2 including import (20261030-044902); it is staged and does not establish continuous human play. The restored ground and tree scripts matched their pre-attempt backup hashes. No golden was approved. A Ford review capture script and suite entry remain in the live game for repeatable inspection.

## Claude review (after Codex rolled back)
- Claude judged the prototype better than the live Ford (path blends into the forest floor; the dense tree screen closes the skyline and matches the homestead forest Tyler likes) and re-applied it from Codex's backup (camp_ford_art.gd, standin_road_strip.gd, shaders/ford_ground.gdshader; live copies backed up to C:\LocalStudio\Backups\ford-live-before-prototype-2026-10-30). smoke + mq02_flow PASS; tour flagged only 09_ford_inn_exterior (expected: new trees behind the stand-in inn); golden approved after review.
- Still open in this item: path branches to each door unverified; street life and restyle (items 3-4) next; tour 10/12 show sword+shield drawn indoors because the staged tour runs an ability just before (6 s drawn window).
- Weapons indoors: player.gd now keeps weapons drawn after a fight only while a target is within 25 m; warrior_presenter checks drawn while fighting and sheathed when the target is far (PASS). The tour still shows them in shots 10-12 because it stages shots with processing frozen right after the combat shot (test artifact, not game behaviour).
