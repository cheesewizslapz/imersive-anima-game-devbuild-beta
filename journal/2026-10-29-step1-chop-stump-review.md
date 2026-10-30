# 2026-10-29 (late) — Step 1: show Tyler the chop side-by-side and the stumps

Agent: Claude Code (Opus 5.5). Branch: claude/docs-decisions-review-bd9286.

## Did
- Re-read `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` and `studio/DECISIONS-DIGEST.md`.
- Showed Tyler `docs/specs/rebuild/gathering-visuals/chop_pose_side_by_side.jpg`, `stump_compare_v01_close.jpg`, `stump_compare_v02_close.jpg`.
- Asked: keep v2 or legacy chop; stump tone.

## Tyler's answers
- Chop: no pick between v2/legacy. "Just make it look good like in other survival games", don't over-think it. v2 stays as the stand-in; go to step 2.
- Stump: liked. Make the cut face darker and stumps easier to spot from far.
- New working rule: work together with Codex on everything, following the rules, refs and decisions.

## Records
- DECISION-LOG line 102, digest updated (gathering + how we work), STATUS line.
- No code or assets changed. Nothing tested this step (nothing built).

## Open
- No Codex CLI found on this PC's PATH, npm global folder or Tools; asked Tyler how Codex should join.
- Next: step 2 (two-handed survival-game chop, research first) and the stump tone + visibility pass.

## Later: Codex set up, step 2 research
- Codex CLI (gpt-6.1-terra, full access per Tyler) ran gather_card PASS (36 s) and wrote docs/research/2026-10-29-two-handed-chop-step2.md on its own branch; folded into this branch. Claude spot-checked two quotes (Godot TwoBoneIK3D 'requires a pole target'; Gransfors 'let it slide down the handle'): both real.
- Recommended route: CMU 79-1 timing (not downloaded yet) + 4-6 hand-keyed poses, both hands baked, small off-hand IK only if needed; 0.65-0.75 m axe. Nothing built. Waiting on Tyler: player body, CMU download.

## 2026-10-30: chips redone from the real trunk
- Tyler rejected Codex's box chips ('square blocks, look nothing like the tree'); I should have caught it (Codex's own journal said 'rectangular chips look uniform').
- New: source/make_thaelun_chips.py cuts three thin flakes (1-1.4 cm, bark on the outer edge) from the real young Thaelun trunk; starter_resources.gd places 9 per fresh stump at 1.8x tree scale with the tree's bark shader and the stump's cut-wood tone. First try read as chunky bricks (3-4 cm slabs); thinned to flakes. smoke + gather_card PASS. capture_stump_compare still fails its old cut-face visibility threshold (pre-existing). Close-up: docs/specs/rebuild/gathering-visuals/stump_chips_real_wood.png.
