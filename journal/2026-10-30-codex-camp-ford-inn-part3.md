# Camp and Ford: second visual try, 2026-10-30

## What was made
Live v5 camp dressing uses owned Poly Haven scans at 1K and the owned awning, while Ford uses the homestead forest-floor material, Thaelun tree assets, and fern assets. The inn remains the named stand-in. Licences are recorded in `studio/ASSET-LICENCES.md`. The v1/v2 staged comparison is `docs/specs/rebuild/ford/camp_ford_v2.jpg`; originals and enlarged crops are in `C:/LocalStudio/Backups/codex-2026-10-30/camp-ford-review/`.

## Wins
The toy camp firepit, crates, barrels, hut and lantern post were removed from camp. Scanned supplies have more realistic surface detail; the Ford ground now uses the same forest-floor material and its backdrop contains the real forest tree asset. The staged full playthrough passed with save/reloads (20261030-021217); this does not prove continuous human play.

## Flaws
This second camp try fails visual review. Both stump scans read as dirt mounds rather than seats; the axe does not convincingly embed in a visible cut stump. The crossed-card flame looks flat and graphic, not a convincing real fire. The owned awning reads as an edge-on thin frame rather than a rough shelter and does not visually cover the safe area. Some moss rocks look detached from the ground. The camp remains very sparse, and the approach reveals a bare terrain edge. Ford has gaps in the tree line and an exposed strip edge; its undergrowth is not evident from the review views, and the giant trees do not yet read as the intended huge landmarks. There is no worn street path. The requested inn is intentionally still a box stand-in. The comparison subjects are small, not the checklist's roughly 70% of frame. Godot logs retain warnings. This is not accepted art and no golden was approved.

## Lessons
Inspect models in the actual scene before treating their names as evidence of shape. An awning's orientation and safe-zone coverage must be checked from the arrival camera, and terrain extent must surround the full skyline. Staged quest tests do not establish natural walking, in-motion presentation, or visual quality.

## Numbers
The comparison is 1600 x 1870, 555,840 bytes. Copied camp source assets total about 15.8 MB excluding import metadata, including an unused animal-shelter export. Staged playthrough and capture job passed 3/3 including import (20261030-021217). Final smoke + core passed 16/16 (20261030-021537). GPU frame time, FPS and triangle counts were not measured.

## Honest rating
Not accepted: about 45% toward the requested result, down from 55% in the previous entry. Some material choices improved, but the shelter and seats fail at gameplay distance and the skyline remains incomplete.

## Next
1. Stop and review the failed second camp attempt under the two-tries rule; do not promote this as accepted.
2. Resolve a credible shelter, actual cut-log seating, grounded rocks and a dimensional fire before any further camp attempt.
3. Extend and dress the Ford horizon, then verify real movement, ground contact, warnings and GPU budget.

## Eight-line handoff
1. Second camp visual try failed; no art golden was approved.
2. Poly Haven props and 1K textures are live and licence-logged.
3. Seats look like dirt mounds; the axe placement is unconvincing.
4. Flame looks flat, rocks look detached, and the awning does not read as shelter.
5. Ford ground is textured and forest assets were added, but the horizon still has gaps.
6. The inn remains the requested stand-in; the worn street path is missing.
7. Staged playthrough and final smoke/core passed; warnings remain.
8. Human movement, motion review, collision coverage and GPU budget remain unverified.
