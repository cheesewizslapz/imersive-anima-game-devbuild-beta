# Side quests — Codex, 2026-10-30

1. Goal: S25, S26 and S76 as playable, saved, once-paid stand-ins; this is incomplete.
2. MQ01 + MQ02 award 774 + 2,044 = 2,818 class XP.
3. Example MQ02 kills award 70 XP; three assumed level-10 S76 kills award 210 XP.
4. Example side rewards at completion levels 1, 8, 8 are 39, 129, 129 XP.
5. Example total is 3,395 / 4,335: 940 XP short of level 10.
6. S25's pre-clash timing conflicts with Bartle's post-clash roadside introduction; Tyler's answer is pending.
7. No side quests or requested picture were built; real play, 20-minute timing and rewards remain unverified.
8. E-to-start-dialogue repair failed its input test and was rolled back; the existing defect remains.

## Goal and sources
Read canon side_quests.csv, creatures.csv, xp_curves.csv, chapter 32, chapters 44 and 55, first-playable plan, decisions digest, world look and review checklist. Checked the research index: no quest-specific implementation entry was found. Used existing opening scripts as an implementation reference; no external research was added. A non-implemented work spec is in docs/specs/rebuild/quests/side-quests-standins-2026-10-30.md. This is a calculation and audit, not a playable feature.

## Wins and evidence
The arithmetic was run in Python and checked against the XP curve. Added a conditional model, three costed options and a recommendation to OPEN-QUESTIONS; no XP decision was applied. The level-10 Ruvashi catalog entry differs from the authored level-3 MQ02 variant. The illustrative pack size is not established by the game or measured play.

## Fails and flaws
No quest givers, objectives, markers, creatures, payments, save/resume flows or requested JPEG were implemented or verified. An E-dialogue input change compiled, but the first test launch did not activate opening mode; after correcting its arguments the input test failed both assertions. Its exact cause is not established; test code and the live change were removed from the game and preserved in the dated backup. SHA-256 checks confirmed both restored files match their backups. The restored game still lacks the handler to start dialogue with E. Existing playthrough automation is not human-play proof. The game and pictures were not reviewed against the full visual checklist. No performance measurement was made.

## Process, tools and lessons
Godot was run only through tests/run_suite.py with isolated saves. Check the actual input route and world coordinate spaces in a focused diagnostic before changing dialogue controls again. Avoid treating a passing compile as input proof. Records were backed up before modification except the core capture_tour job refreshed docs/specs/rebuild/tour/tour_latest.jpg without a prior backup; this was an unintended suite side effect. No git operations or public actions were performed after the initial read-only status probe.

## Tests and numbers
Compile: PASS, run 20261030-121812. Dialogue-key attempt: FAIL, runs 20261030-121839 (wrong launch argument) and 20261030-121900 (both assertions failed). Restored baseline core: PASS 18/18, run 20261030-121949 (includes smoke, MQ01 and MQ02). Separate baseline playthrough: PASS, run 20261030-122545 (scripted, not human play). This is a hypothetical progression calculation, not a measured run.

## Untested / open
Await Tyler's S25 timing choice. Implement and verify all quests, test actual clicks, E dialogue, receipts, reloads, and the full requested suite, then capture and review the six in-game views. Confirm actual pack size and completion levels before updating the XP model. Time-to-level and fun remain to be judged by a human player.

## Honest rating
1/10 against the requested build: the arithmetic and conflict review are useful, but the playable work and acceptance evidence are missing.

## Claude: E for dialogue
- interaction.gd: E (real key event) now talks to the nearest person in range (kind talk) and nothing else; clicking still works. New core test e_talk drives the real input event (PASS). Core 19/19.
