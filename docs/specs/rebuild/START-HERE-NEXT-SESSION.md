# Start here: next session (written 2026-10-29 night, end of the long opening/controls/gathering session)

Previous start pages: `START-HERE-2026-10-27.md` and git history of this file. Read this page fully, then only what each step names.

## 0. Rules — non-negotiable (Tyler, 2026-10-29)
1. **Before EVERY step, re-read `studio/DECISIONS-DIGEST.md`** (one page of everything Tyler decided, with DECISION-LOG line refs). The 2026-10-29 session forgot a decision (15 XP per swing) and built against it.
2. **Research broadly before building anything** (RESEARCH-INDEX rows first, then new research with opened, quoted pages). No trial and error. One miss = stop, research, ask. Tyler pays for every wasted attempt.
3. **Reflect and ask when unsure** (tap questions, AskUserQuestion). Never guess. Don't re-ask settled things.
4. **E is ONLY for dialogue.** Everything in the world is used by mouse click. Never put "(E)" on anything.
5. **Look references: manly heroic only** — DBZ, Solo Leveling, Naruto/Boruto adults, JJK, Slime, WoW, Diablo, Avatar, LOTR. Never cute/feminine anime; never Star Resonance.
6. **Feel work** (movement, camera, jump, animation): show old vs new side by side (`tests/capture_lib.gd` makes unblockable pictures; it clears foliage on the line and labels it), change one thing at a time, Tyler judges by playing.
7. Godot only via `python -I tests/run_suite.py` in the v5 folder. Back up before overwriting. Records each step: journal, STATUS line, DECISION-LOG. Work on a new branch; a merged PR takes no more commits.
8. Keep Tyler's side short. Ask before GPU-heavy runs (he may be training AI).

## 1. Where things stand (verified 2026-10-29)
- Game = v5 master `C:\LocalStudio\GameEngine\immersive-anima-v5` (launch: desktop icon / Start-Game.cmd; fresh save: New-Game.cmd). GitHub `main` has everything up to PR #37 + the PC sync. Branch `claude/gather-card` holds the work below (PR opened at the end of the session).
- **Opening (MQ01-MQ02) playable by clicking**, to level 8 (end of built content). Dialogue box fixed (was drawn off screen), objective arrows and edge arrow, controls strip (F1), inn stair, reward chaining, save-load cooldown fix, origin picker (4 peoples).
- **Movement:** the "1 PM" controller Tyler kept: over-the-shoulder camera, W runs 4.2, Shift 6.8, sprint 9.0, speed-matched clips. Feet still slide about 1/3 (measured). Double jump present against canon ch13:19 (OPEN-QUESTIONS 71, Tyler decides). Jump/P0/mocap experiments exist in code but are unused.
- **Gathering card built** (click tree/ore -> card -> Chop; 3 swings, +1 wood and 15 XP each, 45 per tree; Walk closer; regrow timer). Test `gather_card` PASS.
- **Bronze trunk ring removed.** **Stump now cut from the real tree** (Blender, `source/make_thaelun_stumps.py`, `assets/adapted/thaelun_young_0N_stump.glb`; reviewer 7.5/10 pass; open: the cut face reads pale cream in sun, stump hard to see from far; nobody has judged the tone).
- **Chop arm:** measured (`tests/measure_chop_arm.gd`, evidence JSON). Cause = our CODE pose, not mainly weights: legacy cranked the upper arm to 160 deg behind the head with a 180 deg forearm twist; the plain UAL TreeChopping clip on the same body looks clean. Candidate **v2** (`scripts/gathering_contact_modifier.gd`, default now; `-- --chop-pose-legacy` restores the old) fixes elevation to 117 deg and twist to 127 deg, but the reviewers FAILED it (5/10, 4/10): torso stays stiff (no hip/shoulder turn), left arm hangs (one-handed; two-hand attempt failed, `-- --chop-two-hand`), deltoid lump at the wind-up top, wrist 50 deg at downswing. Side-by-side: `docs/specs/rebuild/gathering-visuals/chop_pose_side_by_side.jpg`. Mannequin rest pose = T-pose (measured).
- Research: `docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md` (+ index row).
- **IMPORTANT, found at the very end:** in play the player body is still `assets/character/standin_body.glb`, NOT the approved mannequin v5 (`assets/characters/mannequin/mannequin_grey.glb`); the chop measurements also rendered v5 separately. Check this first in step 2 (which body should the player wear?) and ask Tyler before swapping.
- Axe: shown in the real chop (it was hidden on purpose in some measurement rows). The left hand is NOT on the handle in any shipped mode.

## 2. Next steps, in order (each: digest -> research -> plan with references -> build -> side by side -> Tyler)
1. **Show Tyler the chop side-by-side and the stump pictures first**; ask: keep v2 or legacy for now; stump cap tone OK or darker.
2. **Two-handed heroic chop (the real fix).** Research first: real two-handed axe technique (CMU 79-1 "chopping wood" is approved: text files, licence logged, our ASF/AMC -> BVH -> GLB pipeline in `source/asfamc_to_bvh.py` + `source/bvh_to_glb.py` works), how WoW/Diablo/LOTR woodsman swings drive from hips and torso, and two-hand IK on a handle. Likely route: retarget CMU 79-1 as the chop's base motion (body + both arms) instead of code arcs on Idle, then small code corrections for contact. Needs a longer two-handed axe (DECISION-LOG 33) — the current hatchet has 0.12 m of handle below the right hand.
3. **Shoulder deltoid lump** only after the pose is right: measure bulge (the skin probe measures pinch/collapse, not bulge), then weights per DECISION-LOG 69 (helper bones only after two measured failures, Tyler approves each).
4. Then (Tyler's order): fast, clean fighting animations; the style frame; face test; first effect; Teral snap kit.

## 3. Paste message to start
"Read docs/specs/rebuild/START-HERE-NEXT-SESSION.md and studio/DECISIONS-DIGEST.md fully. Follow section 0 rules exactly. Start with step 1 of section 2."
