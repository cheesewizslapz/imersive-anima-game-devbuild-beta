# Ford v4 - 2026-10-30

## What was made
Live game `scripts/world/camp_ford_art.gd`: three stalls with Poly Haven goods, five groups of three ground props beside the buildings, three wagon cargo pieces, two warm shadowless 5 m lantern lights, and muted stall/signpost materials. Assets copied to `assets/adapted/ford_props/` and recorded in `studio/ASSET-LICENCES.md`. The camp, inn box, approved path and tree screen were not edited.

## Wins
All three stalls now have individual scanned objects; old built-in bowls were hidden to avoid overlapping the additions. Cargo appears on the Ford wagon, and zoom review exposed and prompted a 22 cm upward adjustment. Stall wood and canvas are darker. The Ford, gather-card and dialogue tour shots were inspected: no HUD/world-label overlap was visible in those HUD shots. The previously approved golden was retained; the Ford tour shot looks at the unchanged inn and does not demonstrate this dressing.

## Flaws
The items are dark in stall shadow; the single potato does not read as a produce display, and some cargo remains partially obscured by the wagon cover. The wagon cover, wheels, lantern posts, nearby fence and building geometry still look pale or stylized. No sacks were added; groups use crates, barrels and buckets. The stand-in NPC class is a static primitive with no idle clip, so no extra townsfolk were added. The camera views do not establish that every prop is perfectly seated or clear of every doorway; walking and motion have not been human-reviewed. The existing inn box and block people remain stand-ins. Door branches remain unverified from v3. GPU frame time and night lighting were not measured. Existing Godot warnings remain. The staged playthrough is not continuous human play.

## Pictures
`docs/specs/rebuild/ford/ford_v4.jpg`: 1600 x 2250, 1,264,301 bytes; left before, right after, rows arrival, street, stalls, wagon, inn door; no captions in image. Original 1600 x 900 captures and enlarged crops are in `C:/LocalStudio/Backups/codex-2026-10-30/ford-v4/`. The wagon before is reconstructed from the live scene with FordProp nodes and new lights hidden; its signpost and other surrounding changes are not a pristine baseline. The other four before images are actual captures of the approved live baseline. The stall shot shows all three stalls rather than filling the frame with one.

## Lessons
Inspect cargo at enlarged scale against its actual supporting surface, not only at gameplay distance. A regression shot of the inn can pass while never showing the market. Shadowed scanned produce needs deliberate presentation to remain readable. A static stand-in is not an idle animation.

## Numbers
10 copied Poly Haven model folders, approximately 75,084,025 bytes; 9 stall prop instances, 15 ground instances, 3 cargo instances, 2 shadowless lights. No frame-time or triangle benchmark was recorded.

## Honest rating
Progress, approximately 60% of the requested visual outcome; v3 did not attempt these two items, so this is not comparable to its whole-task 0%. Art acceptance is open: lighting, contact, stylized wagon and play-distance readability still need review.

## Next
1. Check every prop at its support and each doorway in an actual walk, including night lighting; correct any floating, clipping or blocked approaches.
2. Improve produce presentation and cargo readability, then replace or restyle the remaining toy-like wagon and post pieces if Claude agrees.
3. Measure frame time on the 4060 and watch motion; introduce townsfolk only with an existing suitable animated actor and idle clip.

## STATUS
Live for Claude review; incomplete visual acceptance. Tests and capture run results are recorded below.

## Final checks
- `python -I tests/run_suite.py --tier core`: 18/18, run `20261030-053045`, including smoke, `mq02_flow`, HUD smoke and `capture_tour`. Tour report had no automated flags. Viewed Ford exterior and the prior run's gather-card/dialogue HUD captures; no overlay of world text on those panels was seen. The Ford exterior is the unchanged inn and does not validate market art. No new golden approved.
- `python -I tests/run_suite.py --job playthrough`: 2/2 including import, run `20261030-053718`; staged automation, not human play.
- Final visual capture `ford_v3_review`: 2/2 including import, run `20261030-052815`; screenshots after the cargo-height correction. No visible movement or frame-time benchmark was performed.
- Godot script warnings remain in the logs, including existing shadowed names and integer division. The clean-log checklist is not met.
