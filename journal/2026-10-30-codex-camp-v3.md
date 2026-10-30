# Camp v3 route switch ? 2026-10-30

## What was made
Live game: `scripts/world/camp_ford_art.gd`, `assets/adapted/camp/homestead_roof_half.glb`, `homestead_post.glb`, `source/export_camp_shelter.py` and `tests/capture_camp_ford.gd`. Three Thaelun trunk seats, six split pieces, a half homestead roof with two posts, supplies, and the existing fire fallback. Comparison: `docs/specs/rebuild/ford/camp_v3.jpg`. Ford code was not changed.

## Wins
The seats read as trunk sections instead of dirt mounds, and the homestead roof reads as an open lean-to. The crate overlap and barrels penetrating the roof were fixed after checking screenshots. Axe and failed awning were removed. Fire pit, seats and posts have collision; split pieces have individual box collisions. The old vs new comparison is cropped from real-lit Godot captures.

## Flaws
Not accepted. One seat end still appears to float in the low view despite terrain slope alignment. The flame remains a flat crossed card. The six split logs read as pale blocks rather than a convincing woodpile. The roof looks like neat shingles rather than a rough traveller-built shelter. Bedrolls were removed because the test cylinders did not read as rolled blankets; no convincing bedrolls remain. No cooking tripod was placed. The existing clash-safe marker lies separately from the new shelter, so sheltering under the visible roof is not established as safe. Approach view exposes a terrain edge. The low comparison crop clips a seat, and staged camera angles are not the actual gameplay camera. Continuous human motion, all interactions, every ground contact and 12 ms GPU budget remain unverified. Existing Godot warnings remain. No art golden approved.

## Lessons
Inspect both sides of a sloped shelter and its contents at gameplay scale. Grounding a long mesh by sampling terrain endpoints is not sufficient visual proof of contact. Do not infer a safe area from shelter appearance or treat the staged quest test as continuous play.

## Numbers
Comparison 1600 x 932, 337229 bytes. Source logs 47476 bytes; roof 731144 bytes; post 243308 bytes. Final smoke + core 15/15 (`20261030-025055`, no import); separate import, playthrough and captures 3/3 (`20261030-024631`). Playthrough uses teleports for portions of the sequence and an automated movement segment to the existing safe marker. Existing warnings are not failures in the runner. FPS, GPU time and triangles not measured.

## Honest rating
Partial progress, not accepted: approximately 55% toward the requested camp, up from v2's 45%. The trunk and shelter silhouettes improve, but grounding, fire, bedding, woodpile and actual safe-zone alignment fail important requirements.

## Next
1. Fix apparent floating and inspect all log and prop contacts in motion from the gameplay camera; correct split woodpile appearance.
2. Make a dimensional fire and convincing rolled blankets; recheck roof and supplies close up.
3. Resolve visible shelter versus safe marker, then human-walk the route and interactions; address the terrain edge and measure GPU performance.
