# Player body swap - 2026-10-29

## What was made
Tyler directed the PC master player to use the approved mannequin v5. Changed the one body resource path in scripts/player.gd after backing it up. Created a labelled same-gameplay-camera idle and sampled run comparison at docs/specs/rebuild/gathering-visuals/body_swap_standin_vs_v5.jpg. Used tests/capture_lib.gd to clear the camera line and retain shadows.

## Wins
UAL library clips Idle, Walk, Jog_Fwd, Sprint, Jump_Start, Jump, Jump_Land and Sword_Attack are present; their track nodes and bones resolve on both models. Required gathering hand, finger, body and leg bones checked present. Unit scale on both. Rest AABB heights: old 1.819586 m, new 1.800113 m. Body check PASS, smoke PASS (import, compile, boot, hud_smoke), gather_card PASS, capture PASS.

## Flaws
The image shows one static run pose, not continuous running or foot-slide behavior. Gathering arm and grip motion was not visually reviewed in this comparison. No human playthrough. The two models are small in the actual gameplay camera view, and the room is dark; the image cannot settle fine anatomy or contact quality. Capture removes two obstructing objects, so it is a cleared view.

## Lessons
Check the externally loaded animation tracks against the actual imported skeleton, not merely a GLB's embedded clip names. Still frames cannot prove a moving foot is planted.

## Numbers
Old/new skeletons: 65/67 bones. JPEG 491085 bytes; rest bounds differ by about 1.95 cm. Tests use isolated profiles and the suite runner.

## Honest rating
80% toward the requested swap and comparison: code path and automated gates pass, visual motion remains unverified. No comparable prior rating.

## Next
1. Watch continuous walking and running at gameplay distance for foot slide and floating. 2. Inspect gathering arm, grip and tool contact in motion with Claude's parallel work integrated. 3. Have Tyler judge the body in normal play.

## Context and references
Read AGENTS.md, QUICK-CONTEXT, STATUS, OPEN-QUESTIONS, LESSONS, RESEARCH-INDEX and TASK-MAP from this worktree. Applied the existing player controller and capture helper; no new anatomy, animation, or tuning was designed. Research index rows on combat animation/feel and 3D asset workflow are relevant context; this was a resource substitution, not new animation design. User expressly assigned git to Claude and named the destination worktree.
