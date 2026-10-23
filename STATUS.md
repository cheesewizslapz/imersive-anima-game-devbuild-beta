# Status (2026-10-19)

## Builds
- game v4.3 (`game/`): canonical main game; last change 2026-10-17, pass 22, about 70% visual completion, 166 checks passing.
- pilot (`pilot/`): checkpoint 31 sealed; 32 (wrist) and nonstop-1 (pick wrist, mining sound) built in the PC master, not sealed (see log). Earlier checkpoint 26: Verified: 41 resource/equipment cases, 130 approaches swept (worst 0.0683 m), strike contact under 3 cm in two captured encounters, 17-target walk, 17–19 ms median frame delta on the walk route (wall-clock, not GPU time; corrected 2026-10-19). Measured GPU time at the gathering spots is 26–30 ms (laptop RTX 4060, 1600x900, vsync off), over the 12 ms budget.
  Not accepted yet: art, listening, animation. Next: wrist/finger grip and arcs, ore audio, the rod.
- sim (`sim/`, herds-wip): land and animals run (`--nature-only`); people model is being rebuilt (memory, body, action) with no production mind yet. 142 tests pass, 1 skipped.
  Open realism issue: seed 1 killed 586k animals in 5 years.
- design (`docs/review/full-game-design/`): chapters 00–60, 1,145 items, 968 recipes, 20 main and 93 side quests, 16 dungeons. Paper only.

## Not in this repo yet (Phase 2)
Pilot .blend source files, pilot screenshot evidence and pilot audio (licence check pending). Game assets, world data and pilot models are now included.

## Log
- 2026-10-19: repo created; Phase 1 upload (code, data, design docs, sim).
- 2026-10-19: Phase 2 upload (game assets, world data, pilot models).
- 2026-10-19: studio setup on branch studio/agent-v1 (AGENTS.md, game-designer agent, playbook, lessons, shared journal).
- 2026-10-19: Sim work parked; a separate sim agent will own sim/ later.
- 2026-10-19: Decision memo for open questions 1–11 (docs/decisions/2026-10-19-open-questions-1-to-11.md); 8 need only confirmation, 3 are real choices. Awaiting Tyler.
- 2026-10-19: Canon rule set; OPEN-QUESTIONS rescoped to 5 gaps inside canon.
- 2026-10-19: Pilot checkpoint 27 sealed: fitted one-hand grip + code-driven axe/pick arcs; all gathering tests and 130-approach sweep pass; arcs read better, grip still loose; not visual acceptance (journal/2026-10-19-pilot-grip-arcs.md).
- 2026-10-19: Pilot checkpoint 28 (hip/torso weight) built and tested in an isolated copy, NOT sealed: another session is editing the master pilot under the same checkpoint number. Weight mode passes all gathering checks (sweep worst 0.019 m, foot slide under 1 mm, shoulder crush reduced); GPU 26–30 ms at gathering spots in both modes, over budget. Seal waits on Tyler (journal/2026-10-19-pilot-hip-torso-weight.md).
- 2026-10-19: Checkpoint 28 clash logged as open question 6 (recommend: work face first, then port weight as 29); STATUS frame-time figure corrected (it was a frame delta, not GPU time).
- 2026-10-19: Pilot GPU budget plan written from code reading (docs/specs/2026-10-19-pilot-gpu-budget-plan.md): suspects ranked, measurement table, fix order. Nothing measured yet.
- 2026-10-19: Pilot checkpoint 31 sealed (assisted step-in + chopping stance). Input-test failure traced to the assist stalling work when player physics is off; fixed in game and test; all gates pass. Arm extends at impact; wrist still punch-like (checkpoint 32 diagnosed, paused for a restart) (journal/2026-10-19-pilot-ckpt31-assist-seal.md).
- 2026-10-19: Perf patch 1 ready (docs/specs/patches/pilot-perf-1/): measurement switches + low-poly plant switch, defaults unchanged; script tested on fixtures only, GDScript never parsed in Godot.
- 2026-10-19: Pilot checkpoint 32 (natural wrist) built and gated, not sealed: axe stance 0.82->0.56 m (too-far stance forced the punch line), wrist anatomical through the swing, blade into the bark; all gates pass after two single reruns; not watched live (journal/2026-10-19-pilot-ckpt32-wrist.md). Gathering-animation research logged (docs/specs/2026-10-19-gathering-animation-research.md).
- 2026-10-19: MMORPG Asset & Animation Playbook added (docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md); studio/PLAYBOOK.md section 16 plus blender-asset and animation-and-feel skills updated; all points untested until a golden asset passes (journal/2026-10-19-asset-animation-playbook.md).
- 2026-10-19: Research index added (studio/RESEARCH-INDEX.md) and AGENTS.md v2: agents must read the matching research rows before building, do more research when the index has a gap, and journal as they work. Key animation, audio and weapon research copied into docs/research/ (journal/2026-10-19-research-index-and-agent-rules.md).
- 2026-10-19 (Claude Code, cloud): added weapon/skill/tool handling research to docs/research and the research index (PR #14). Open questions Q1-Q25 still to be filed in OPEN-QUESTIONS.md.
- 2026-10-19 (Claude Code, cloud): added OPEN-QUESTIONS 7-31, studio/TASK-MAP.md, studio/NONSTOP-RUN.md; agents and skills now point to the right research (PR #14).
- 2026-10-19 (nonstop-1, PC): pick wrist fixed in the master pilot (impact extension -50 -> +3 deg: steeper reach-limited pick angle + elbow dropped, pick only; axe unchanged); pick now has its own CC0 mining sound pool and the axe 6 wood variants (signal + mute check pass, not listened to). Not sealed; rendered gates not rerun after the elbow drop (journal/2026-10-19-nonstop-1.md).
- 2026-10-19 (nonstop-1): GPU breakdown measured (26.5 ms GPU; shadows off 13.7 ms, so shadow casters are the main cost; no changes). Weapon prep drafts in docs/specs/ (socket format; hold validator runs, pick edge 38.9 vs 35 provisional; skill-to-motion map 136 settled / 32 open). OPEN-QUESTIONS 32-36 added (36 = Tyler wants to play to level 40; scope decision).
- 2026-10-19: Play plan to level 40 summarised from canon (docs/specs/2026-10-19-play-plan-to-level-40.md): pilot -> Tyler visual OK -> home-to-inn first playable (MQ01-02, Warrior, about level 8) -> expand to 40 one dungeon at a time. The one gate is Tyler releasing the adventure hold (COMPLETION-AUDIT para 4); none of the story is built in game/ yet.
- 2026-10-20 canon audit (no Godot): 3 mismatches fixed (World Tree reveal now at the MQ07_05 start, boss stats unified across files, the QRIDE01 loan now ends and no longer grants a free licence); OQ 37-41 added; untested.
- 2026-10-23 (Claude, cloud, autonomous): merged main into agent/build-1-40. Godot 4.7.2 headless now runs in the cloud session. Full run 43/55 at start. Fixed: stale files the PC sync re-added (mirrored the PC's _to_delete), canon copies re-indented by the sync (restored byte-for-byte), Ford greybox inn not retired, d2run band pacing. New jobs d3run (MQ06, D03, S80) and d4run (QRIDE01, riding purchase, MQ07 to level 40, S22/S24/S30): both pass. Checklist: docs/specs/build-1-40/MASTER-CHECKLIST.md.
  - Checkpoint 1. Done: merge, Phase 0 checklist, D3/D4 tested. Next: watchdog_real past MQ03, woodland set, art manifest. Blocked: nothing. Still red (legacy hub, not campaign): life, nile, picker, life3, planet, terrain8k, playthrough grip.
  - NEEDS TYLER (info): the PC sync re-indents JSON when it uploads; data/canon must stay byte-identical (canon_data checks sha256). Please make the sync copy JSON as-is.
- 2026-10-23 checkpoint 2. Done: watchdog_real now plays MQ03-MQ07 to level 40 by real E presses; Tyler's woodland set is live (D13 first-clear weapon by class, hatchet/pick at Crafting 10, woodland_dressing mounted, switch anima/art/woodland_dressing); new sidewalk job plays all 35 side quests 1-40 by the real E path (found and fixed a soft lock: side quests marked "offered" by talking to their giver could never be accepted). Next: full core run, W01 Tervuun, World Tree reveal check, rewards/economy audit, performance. Blocked: nothing.
