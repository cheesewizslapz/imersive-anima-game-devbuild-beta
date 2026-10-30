# Plain chop comparison — 2026-10-29

## Goal and research
Compare the real starter-tree gather with legacy and plain UAL chop. Existing gathering capture procedure and bark/foliage handling: `docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md`; existing animation context: `docs/research/2026-10-19-mmorpg-gathering-animation-methods.md`. No new research or asset added.

## What was made
`tests/capture_plain_chop.gd` and two suite jobs in the v5 game; review picture `docs/specs/rebuild/gathering-visuals/chop_plain_vs_legacy.jpg` in the docs worktree. Real scene, starter resource and gathering code; test positions player as in measure_chop_arm.

## Wins and flaws
Both jobs ran the real three-yield gather, with the selected clip checked. The first capture exposed a leaf blocking the view; the clearing keep list was corrected and rerun. The five frames alone cannot establish continuous collision, exact timing of the clip's visual strike, or nearest surface distance; selected target contact point distance is only a proxy. Assisted positioning and scripted start are not a human-play test. Review picture is not art approval.

## Lessons and numbers
Keep the trunk's bark rather than its entire tree root when clearing foliage; keeping the root also preserves obstructing leaves. Phase samples can overshoot under capture load, so printed phases matter. See suite logs for measured samples.

## Honest rating and next
Partial review evidence; no earlier rating for this capture. Next: measure closest blade-to-bark mesh through a full cycle, test actual intersections continuously, inspect motion in real play. No game logic changed.

Final evidence: suite run 20261029-231614 passed 2/2; JPEG 986,572 bytes, 2300 x 1380. Plain samples at phases .045, .211, .308, .411, .609; selected contact point distances 1.5841, .4416, .4394, .4726, 1.1282 m. Legacy socket errors observed .287-.587 m, plain sampled socket errors zero; full-cycle hand-following remains unverified. Capture load skipped the planned .33 phase; plain sample labels do not establish the requested motion landmarks. Gameplay camera hides the axe behind the body or trunk in some samples; no continuous collision verdict. Plain clip is speed-scaled to 1.45 s, but visual impact synchronization is not established. Rating: 5/10, partial review picture; no previous rating.
