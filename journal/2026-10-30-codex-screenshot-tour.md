# Screenshot tour ? 2026-10-30

## What was made
12 staged opening checkpoints in the v5 game workspace: `tests/capture_tour.gd`, `tests/tour_report.py`, suite job `capture_tour`, and `evidence/tour/`; contact sheet `docs/specs/rebuild/tour/tour_latest.jpg`. The baseline is an automatic, provisional reference, not Tyler's art approval. Run and approve commands are in `studio/TASK-MAP.md`.

## Wins
Isolated save via the existing suite, fixed scene camera positions, labelled tree-line clearing, per-image comparison, player and combat-equipment render probes, empty-frame and log checks, and a readable report. A trial with intentionally changed camera compositions was flagged. A close review revealed absent weapons in an earlier passing capture: the tour now lets the actual player equipment update run and probes sword and shield separately. The corrected shot visibly includes both.

## Flaws
Staged teleports and seeking an ability pose do not prove ordinary travel, interaction, animation motion or combat hits. The camp is sparse; Ford and inn are primitive stand-ins; the stump and chips remain small and partly surrounded by vegetation, even after labelled line clearing. The first automatic baseline was replaced after composition corrections; it has not been approved by Tyler. Mean whole-image difference can miss small defects, and thresholds are heuristic. Existing Warrior work may change while another job edits it. This tour does not watch the filesystem: it runs when the core suite or the explicit job is run. The default smoke tier alone does not run it. Pillow is required for report generation. No motion or performance budget evaluation was made. The full core run emitted existing GDScript warnings, including shadowed names, incompatible ternary values and integer division; they were not fixed in this task.

## Lessons
Inspect full-size images and check the subject, not only the comparison score. A clean second comparison can repeat the same broken image; probe expected components and keep the baseline provisional until a human reviews it. Isolated, staged screenshots complement a human-like playthrough rather than replacing it.

## Numbers
12 images at 1600 x 900; each corrected tour about 30 seconds on this machine without import. Contact sheet below 2 MB. Per-image score downsamples to 160 x 90, discards RGB changes up to 8/255, and flags a mean above 0.08. The suite's optional import adds time. Corrected tours 20261030-004400 and 20261030-004523 both passed with zero flags; the full core suite 20261030-004640 passed 16/16 including import and tour (30.6 seconds for capture). Contact sheet: 220,365 bytes. Synthetic negative checks flagged a missing player, black frame, missing sword, and an injected Godot error.

## Honest rating
Progress, about 80% toward the requested tour: repeatable capture and checks work, but baseline approval and the visual limitations above remain. No earlier rating for this task.

## Next
1. Tyler or Claude reviews full-size tree/chips and Warrior framing before approving a baseline.
2. Re-run after the concurrent Warrior job settles; inspect any changed equipment and grips.
3. Improve checkpoint composition and extend checks for small local changes; separately run a human-like route.

## Sources and review
Used `studio/REVIEW-CHECKLIST.md`, `studio/TASK-MAP.md`, `studio/RESEARCH-INDEX.md` (visual style and combat animation rows), existing `tests/capture_lib.gd`, `tests/opening_test_lib.gd`, capture and gathering tests, and the actual opening scene. No external art or research was added. No game combat files, player script or presenter were edited. Reviewed the contact sheet and full-size tree and Warrior captures; result is diagnostic evidence, not art acceptance.
