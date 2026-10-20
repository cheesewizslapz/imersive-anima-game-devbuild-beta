# 2026-10-19 — Pilot checkpoint 32: natural wrist (built, gated, not sealed)

Agent: Claude Code (Opus 5.5), game-designer role run inline in the session (Tyler asked for no background agents). Master pilot folder.

## Wins
- Found the real cause of the "punch": at the 0.82 m stance the arm (0.49 m) plus the axe (0.45 m) could only reach the face in one straight line, so no wrist angle could fix it. The axe stance is now 0.56 m and the arm still extends, because the hand sits beside the trunk.
- Axe at impact: wrist flex 4 / side bend 17 / twist 1 deg (was -65 / 72 / -5), handle 58 deg to the forearm (was 33), blade 44 deg into the bark (was 74, pointing down). Contact still exact.
- Wind-up: the head stays up and back over the shoulder, with the wrist cocked toward the thumb.
- Legacy switch `-- --wrist-legacy` checked identical to checkpoint 31 (max diff 0).
- All gates pass (`evidence/ckpt32-gates.txt`).

## Fails
- Took far too long. Tyler: "this is taking to long for something soe simole". Too many probe, grid and sweep runs, plus chasing two test flukes.
- First diagonal-plane attempt never applied (out of reach); first wind-up attempts produced impossible wrists (up to 176 deg) and a flipping forearm roll.
- Two intermittent gate failures, each passed on rerun: the input test (window unfocused, E not registered) and the bark review (stopped without its marker, no errors). Causes not proven.
- The motion test turned out to exercise the assist at a fixed spot, so the feet appeared to slide 3.6 cm. Fixed by disabling the assist there (as the input test already does).

## What went right / wrong
- Right: probe first, legacy switch kept, one picture comparison per change.
- Wrong: should have checked the reach geometry (arm + tool vs stance) before tuning angles.

## Tools and tricks
- Swing-twist split: give the hand's twist about the forearm to the forearm bone; the hand's world pose is unchanged.
- Away from contact, pose the hand against the forearm and use the forearm roll to aim the tool; only blend in the world tool angle near contact.

## Lessons
- Check reach (arm length + tool grip-to-tip vs shoulder-to-target) before tuning tool angles: a too-far stance forces arm and tool into one line.
- For a simple-looking fix, ship the cheapest working change and one picture; list side issues instead of chasing them.

## Numbers
Stance 0.82 -> 0.56 m. Assist 64/64, slowest 0.73 s, stance within 4.8 cm. Sweep 137 approaches, worst 0.0024 m. Facing 0/103 backwards. Bark gap 0.000005 m. Wrist file `evidence/wrist-check-ckpt32.json`.

## Honest rating
Impact clearly better in pictures; wind-up acceptable. Not watched live by Tyler. Pick wrist still bends back 50 deg at impact; forearm twist at the wind-up top is near its limit. 6/10.

Research brief logged: `docs/specs/2026-10-19-gathering-animation-research.md`.
