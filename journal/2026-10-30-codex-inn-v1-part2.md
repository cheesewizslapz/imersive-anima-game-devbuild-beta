# Inn v1, attempt 2 ? 2026-10-30

## What was made
Replaced the live v5 stand-in with the source inn, placed 0.72 m below the site datum, with upper-floor cut, separate collision, entry steps, graded stone approach, furnishings, lights, banner and flowers. Bed furniture is at OPEN_INN_BED. Added speaker framing and route/rendered review jobs. Source .blend was not saved.

## Wins
The original 2.46 m stair fits the floor rise. Source boards and joists are cut, the porch post was moved out of the doorway, and a timber underside blocks the large roof light leaks. The rendered W/A/D route reached the bed with no over-two-second stop in 7.854 seconds after one initial placement on the street. Dena and all four family speakers passed staged centre-third and rendered visibility checks (90.6% to 98.5%). These checks are not human play.

## Flaws
Dena, the family and player are still stand-in mannequins; the home family remains dark in the tour. Compared with world references 01, 02 and 05, the inn silhouette remains rectangular, the windows read as flat coloured panes, moss and vines are missing, the source walls and roof have some visible seams, the common room is sparsely dressed, and the hearth flame is weak in stills. Furniture does not have dedicated player colliders. The camera can pull very close to the body by the narrow stair. Godot logs retain existing warnings. No GPU budget or human play check was made. The selected tour golden is a regression baseline, not visual approval.

## Lessons
Test the actual input route and inspect a rendered run: the first headless pass missed a porch-post clipping issue, a covered camera and an approach stall. A source asset can have floor boards, joists and roof gaps that all need separate inspection.

## Numbers
Inn source export: 55,820 triangles; stairwell cut 75 faces; original bed removed 62 faces; porch post and sign move 205 faces. Source ground floor Z 1.26, upper Z 3.72; site offset -0.72 m; entry risers 0.18 m. JPEG 619,422 bytes. Rendered route 7.854 s. No GPU/fps measurement.

## Honest rating
Progress, approximately 40% toward the requested world look, up from 0% in the prior entry; it is playable by the automated route but not visually accepted or human-play tested.

## Next
1. Check the narrow-stair camera and route in human play; give exact controls and the bed objective.
2. Improve source wall seams, window depth, hearth fire and common-room detail, then add and test prop collisions.
3. Replace character stand-ins, improve home lighting and measure GPU cost at the inn before visual/performance acceptance.

## Verification
Final smoke/core, including MQ01 and MQ02, passed 18/18 in `tests/results/20261030-073449`, including the tour with zero flags. The final tour, headless route, rendered route and dialogue review passed 5/5 in `tests/results/20261030-072440`. The requested golden was approved from that checked tour as a regression baseline, not visual or human-play acceptance. The final staged playthrough passed in `tests/results/20261030-074741`: 11 cases passed, 30 were not run and one was not applicable; it uses teleports, not a human route. Mother Sentinel's MCP tools were unavailable, so files and test output were checked directly.
