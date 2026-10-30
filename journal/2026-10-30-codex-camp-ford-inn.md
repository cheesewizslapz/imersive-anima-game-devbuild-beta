# Camp, Ford and inn — Codex asset investigation, 2026-10-30

## What was made
16 provisional visual-only GLB exports and `source/export_ford_buildings.py` in the v5 game master. The opening itself is unchanged. Blender EEVEE inspections are in `C:/LocalStudio/Backups/codex-2026-10-30/ford_export_preview.png` and `camp_kit_preview.png`.

## Wins
The exported inn has visible timber, stone and shingle materials in the EEVEE preview; source texture files exist. The baseline automated playthrough passed (run `20261030-012120`), but uses staged gameplay and is not proof of human walkability.

## Flaws
No camp, Ford or inn replacement was implemented. The original inn generator builds a continuous 0.6 m stone base across its doorway and an uncut upper floor over the staircase; the asset manifest explicitly calls for opening the stairwell. Its layout differs from the current playable footprint and marker elevations. The visual-only export excludes collision-only objects and is not ready to place. The kit hut and firepit preview looks stylized; fit against the real forest remains unreviewed. No in-game close-ups, before/after sheet, movement review, performance measurement or new golden approval. No new bed-route or collision validation.

## Lessons
Inspect asset interiors, threshold heights, and source collision separately from exterior presentation. Do not place a mesh over an unrelated collider or approve a staged view as proof of a walkable route.

## Numbers
16 GLBs exported; no runtime frame-rate or triangle measurements. Unchanged-opening smoke plus core baseline: 16/16 passed, including mq02_flow and capture_tour (run 20261030-012712). Existing integer-division warnings appeared in opening logs. The baseline tour was not approved as a new golden.

## Honest rating
Asset preparation only; 0% of the requested in-game replacement is complete. No earlier entry for this task to compare.

## Next
1. Adapt the source inn threshold, stair opening and floor heights in a reproducible export without changing the source blend; match visible geometry and collision, and verify the bed route by human-like movement.
2. Place owned camp and Ford assets around the unchanged quest markers, checking terrain, scale, style, and walkable paths.
3. Run the required suite and real-camera visual review, then approve only inspected changed tour shots and make the requested picture sheet.


## Step A follow-up
See `2026-10-30-codex-camp-ford-inn-part2.md`: exteriors placed, staged playthrough passed after a route fix, but visual acceptance remains incomplete; no tour golden approved.
