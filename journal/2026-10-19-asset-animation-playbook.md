# Asset and animation playbook adopted as a test list — Claude (cloud), 2026-10-19

## Goal
Tyler supplied the MMORPG Asset & Animation Playbook and said to test and use everything that helps. Done meant: the playbook is in the repo, its useful rules are in the studio playbook and the two matching skills, and nothing is claimed to work before it is proven in our engine.

## What was made
- `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` (the supplied document, unchanged).
- `studio/PLAYBOOK.md`: new section 16 (golden asset, scale and axes, origins, naming, one skeleton, post-import script and batch exporter, colour-mask tint, crafting-to-animation list, upper/lower split, in-place plus server-driven movement) and two extra budget rows in section 9.
- `.claude/skills/blender-asset/SKILL.md` steps 8-9; `.claude/skills/animation-and-feel/SKILL.md` step 8.
- `studio/DECISION-LOG.md` line (pending Tyler), `STATUS.md` line.
- Branch `studio/asset-animation-playbook`, pull request for Tyler to merge.

## Wins
- Existing lessons already say researched guides are procedures awaiting proof; the new section follows that and labels every rule untested.

## Fails
- None observed; nothing here was run in Godot or Blender.

## What went right (process)
- Kept the supplied document intact and put our own adoption notes in the playbook, so the source and our conclusions stay separate.

## What went wrong (process)
- The playbook branch waited several hours behind pilot work; the repo moved under it (PRs 10-12), so it was rebuilt on the latest main.

## Tools and tricks
- None new.

## Lessons
- None new (the "researched guides are procedures awaiting proof" lesson already covers this).

## Numbers
- Playbook budgets (player 8-20k, weapon 500-3k, prop 100-1.5k triangles) are the document's figures, not measurements of our game.

## Untested / open
- Whether 8-20k (crowd) or 30-60k (hero) applies to the player body: Tyler's call.
- Frame rate (playbook says 30 fps; ours is undecided), root-motion policy.
- The playbook targets Godot 4.6; we run 4.7.2. Check IK and BoneMap notes against 4.7.2 before relying on them.
- Weapon origin at the grip matches the candidate axis rule (+Y up the haft, +Z edge), which is still an open question.

## Honest rating
5/10 as progress: useful checklist captured, no proof yet. It becomes real when one golden weapon passes through Godot with the rules applied.
