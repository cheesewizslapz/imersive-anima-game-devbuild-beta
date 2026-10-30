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

## Continuation started
Tyler resolved both earlier questions: post-OPEN10 Bartle offer and the level gap is acceptable; build two opening skill quests. S25 is first. Work in progress; no result is claimed yet.

### Continuation in progress — S25 first
Tyler resolved the prior two questions in DECISION-LOG: Bartle offers after OPEN10 and the level gap is acceptable; add two skill quests. Canon S25 uses three steps and round((180+35L+4L²)*0.18) class XP, 15+2L silver and three common local materials. No corresponding R01 level 1–10 gathering side quest was found in side_quests.csv; skill_activity_specs.csv describes activities rather than quests.

A live S25 prototype uses post-meeting Bartle dialogue at the OPEN12 safe pause, persisted accepted/notice/reach/inspect/complete flags and a once-only S25 receipt with wood, silver and completion-level class XP. It leaves the main quest state separate. Compile 20261030-124442 and isolated scripted s25_flow 20261030-124502 passed; the fixture uses positioning and direct interaction calls, not player click/walking proof. The current prototype is NOT visually accepted and is not a finished S25: first capture 20261030-124553 showed a bare road strip and primitive camp; second capture 20261030-124703 showed a black path, sparse woods, unreadable mist and no real overlooking view. The second capture is evidence/s25_work_in_progress.png in the game. The two-tries rule requires a different route; investigate using the existing forest/trail rather than further tuning the bare road strip. Do not represent the render or staged test as human play.

Read AGENTS, decisions digest, review checklist, WORLD-LOOK, the existing side-quest spec and journal, canon chapters 20/32 and side_quests.csv, skill_activity_specs.csv, existing quest runner, campaign state, opening directors and road strip. The research index has no quest-specific implementation row; existing game and stand-in spec were used as the implementation reference. No external assets were installed. Progression and total play time remain unmeasured. Regression suite running separately.
Additional research: docs/research/2026-10-30-s25-mist-terrain.md (Godot FogVolume/fog docs opened); route options untested, no download.

Illustrative arithmetic only, not a measured route: with two level-3 MQ02 kills (70), S25 completed at the first OPEN12 pause (level 5, 82), and MQ01+MQ02 (2,818), total is 2,970 / 4,335 class XP. If S26, a hypothetical three level-10 S76 kills using the existing provisional 20+5L kill grant, S76, then both unbuilt skill quests are added at their resulting levels, their illustrative grants are 129+210+129+129+147, total 3,714 / 4,335 (level 9, 621 short). Pack size, kill formula and route ordering are assumptions; none is a measured full playthrough or proof of fun. Gathering XP is a separate track.

Alternate route update: a different, surveyed path on the road strip now runs from (252,198) to (300,154); a variant of the existing ground-blend shader replaces the earlier black overlay. Eight terrain samples ascend about 2.77 m in 65 m. S25 scripted fixture passed after this change, including a character-controller automatic walk to the camp (20261030-130245), mid-quest reload and reward receipt. This is not a real mouse-click test or human play. Captures 20261030-125829 and 20261030-130129 show the black path is gone but still fail review: sparse forest, cutout-looking tree bases, bare ground, mist/overlook not readable, no proof of in-motion quality or frame budget. The camp and overlook screenshots are evidence/s25_camp_work_in_progress.png and evidence/s25_overlook_work_in_progress.png; they are staged, with small subjects and debug/HUD text, not the requested delivery image. Main-story scripted playthrough 20261030-124843 passed on the earlier road-strip version; core 19/19 at 20261030-125119 passed before the alternate shader and route. Full core rerun after that change is underway. The once-only check covers one campaign run and reload, not a cross-run reset of the same character.

### Current eight-line handoff
1. S25 has a live stand-in offer at the OPEN12 safe pause after Bartle is met; accepted state and each action are saved.
2. An automated walk reaches the surveyed uphill camp, with a clickable camp and cache wired; actual clicks are not yet tested.
3. S25 pays completion-level class XP, silver and three wood through a saved receipt; the fixture checks reload and repeat use in one run.
4. Alternate visual review failed: sparse forest, cutout tree bases, unclear mist and overlook, no objective pin, and no performance measurement.
5. S26, S76 and both provisional skill quests remain unbuilt, as does the full side_quests_flow job.
6. Illustrative total after MQ01, MQ02, two roadside kills and S25 at level 5 is 2,970 / 4,335; other kills and unbuilt quests are excluded.
7. Core 19/19 on the latest route passed in 20261030-130339, including smoke, MQ01, MQ02, E-talk, tour and partial S25 fixture; latest scripted playthrough passed (20261030-131054), with 30 of 42 cases not run.
8. No requested five-quest JPEG exists; staged work-in-progress shots are evidence only. Human play, clicks, cross-run receipt behavior, performance, and fun remain unverified.

Self-review against quest spec and WORLD-LOOK: progress on S25 state, scripted walk and receipt only. Missing or failed: believable mist/overlook and woodland dressing, objective pin, actual input clicks, in-motion review, frame-time evidence, the other four quests and the requested picture. Next fixes in order: (1) correct and visually verify S25 route and mist, including real inputs and saved resume; (2) build S26, S76 and the two skill quests; (3) full combined flow and all requested pictures. Honest rating for the requested five-quest delivery: 2/10; this is not accepted or complete.
Latest separate playthrough: 20261030-131054 PASS, 11 cases passed, 30 of 42 not run and 1 not applicable; staged teleports, not human play. Core latest: 20261030-130339 19/19, including smoke, MQ01/MQ02, E-talk, the tour and partial S25 flow. Existing Godot warning output remains in the logs.

## Claude: all five side quests built (2026-10-30, afternoon)
Codex stopped after S25, and its S25 broke canon (made-up lines, no return line, no marker, overlapping tracker). Claude rebuilt it and built the rest.

**Research read:** canon side_quests.csv, side_conversations.csv, ch08, ch32, xp_curves; outside pages on quest state machines and WoW giver marks (saved as `docs/research/2026-10-30-side-quest-flow.md`, indexed). Key rules used: locked > available > active > ready > done; set state before paying; recount the bag; "!" = offer, "?" = turn in.

**Built (v5 game):**
- `scripts/quest/side_quest.gd`: one shared base. Canon choices ("I can help." / "I will come back."), early discovery acknowledged on accept, giver "!"/"?" marks, tracker lines, objective arrows, one batch turn-in (complete flag + receipt + grant), canon return line.
- S25 (Bartle): cairn, worn path, old camp, cache, basin mist.
- S26 (Dena): cupboard, three signs, coax the tree lizard, let it go at the old tree.
- S76 (Elda): three tracks, pack of three level-6 hunters at the den, sack, herder walks the path.
- Two skill quests (Tyler said yes): firewood for Dena (6 Thaelun wood), ore for Ketta (4 Veyrite ore). Five new gathering nodes by the Ford so they do not send you 500 m home.
- Rewards follow canon: class XP round((180+35L+4L²)*0.18), silver 15+2L, 3 local wood (firewood pays no wood back).

**Tests:** side_quests_flow PASS (all five end to end, decline/accept, early discovery, reloads mid-quest, formula rewards, second talk pays nothing). Core 20/20 PASS, run 20261030-134327. Scripted, not human play.

**Pictures:** evidence/side_quests/*.png (15 shots), reviewed zoomed. Fixed: invisible paths, ferns on the path, small cairn, faint mist, sign in the doorway, "Use the tree lizard" verbs, hidden "!" mark, bare pasture.

**Still wrong (honest):**
- Road-strip ground is flat tan stand-in ground; S25's rise is only 3-8 m and the view over the mist reads weakly. Needs the real terrain pass.
- Pack hunters, lizard, cupboard and herder are crude labelled stand-ins. Tyler: "dont use any old assets"; the Quaternius wolf was removed. New detailed Blender models come next.
- Toasts and "+XP" stay frozen in capture shots (test artifact).
- Fun, timing and real clicks not yet played by a human.

**Honest rating:** 6/10. The quest flow is complete and canon-true; the art is stand-in.
