# Immersive Anima: studio audit and build conversation

Date: 2026-10-30. Prepared for Tyler's voice discussion. This is an evidence-led first whole-studio survey, not proof that every asset, quest, source line, tool or game system has been individually inspected. Four independent council reviewers covered world/narrative, systems/economy, the live v5 slice, and art/tools/performance. They inspected different evidence; none ran the game or claimed a human playtest. Findings are subject to verification on the current PC master.

## Non-negotiable: preserve Tyler's world

Tyler explicitly loves the existing map, World Tree, floating islands and how the game is laid out across it: **they stay 100%.** This instruction is more restrictive than older suggestions to reshape the map. Do not move, replace, redesign or simplify them under this audit. Construction, navigation and dressing must respect the existing layout. Canon and Tyler's later dated decisions remain authoritative; proposals in this document change neither.

The earlier chapter 32/59 instruction to conceal the Tree conflicts with Tyler's later decision: the Tree is faintly visible from the start, islands are visible from level 1, and level 40 is the first close Tree reveal (`studio/DECISION-LOG.md`, 2026-10-28, topic C). Use that decision; do not re-ask it. Proposed Tree-to-island feeder connections and an explanation of flotation are not established as built or approved (`27-Tree-Island-Circulation-and-Feeder-Proposal.md`; story locks). Do not invent them.

## Where we really are

- **Current production:** the 2026-10-28 decision log and `studio/PROGRESS-BOARD.md` name the PC v5 rebuild as the master. v4.3 remains useful history and parts, not the recorded current rebuild. Verify the v5 PC and repo mirror match before a sync. The older instruction in AGENTS.md still names v4.3: flag it as a stale directive for coordinated maintenance rather than silently overwriting the instruction file.
- **Scope and design:** chapters 00–60 and later qualifying decisions describe a broad game; 1,145 items, 968 recipes and 16 dungeons are authored records, not proof of produced assets or playable content (`docs/review/full-game-design/00-START-HERE.md`). Solo first, server-ready, then friend co-op and the intended larger worlds are recorded decisions (`studio/DECISION-LOG.md`, topic B); this audit does not replace them with a solo-only design.
- **Opening:** the PC v5 recorded core suite `20261030-134327` reports 20/20. The separate `20261030-131054` playthrough reports 11 passes, 30 not run, one not applicable, uses staged teleports and reaches level 8. Side-quest flow is scripted and includes direct logic calls. These show useful automated coverage, not continuous player-controlled play, level-10 pacing or fun. Existing warnings need triage; warnings do not by themselves prove player-facing failure.
- **World presentation:** camp, Ford and inn exist in stages. Tyler's acceptance and later logs differ by component and time; the camp/inn journals name unresolved visual and human-play issues. The side-quest journal also says S25's road strip reads flat and its mist/overlook is weak. Review the route in place, respecting the protected layout. Confirm the latest PC state and Tyler's actual verdict before promoting a complete-area label.
- **Art and animation:** mannequin v5 was approved with named remaining flaws; Warrior weapons, creatures and some other content are stand-ins. The Varesh handoff is a source sculpt and an unfitted head, not an approved or game-ready creature. The whole body still needs review per Tyler. Its CC-BY body base is logged and requires attribution in the game's credits; the separate head asset needs licence verification and a log entry if retained (`studio/ASSET-LICENCES.md`; `docs/handoffs/2026-10-30-varesh-for-codex.md`).
- **Performance:** historical v5 measurements reported laptop 4060 day/night routes about 9.5–11.4 ms GPU at 1600×900, with roughly ±2 ms drift; a later spot was 12.36 ms. Neither proves 1080p performance in the expanded current opening. Re-measure with current content, weather/lighting and combat under documented settings. The older pilot's 26–30 ms is not the latest v5 result (`STATUS.md`, 2026-10-28–29).
- **Sound:** signal paths and some audio implementation exist; impact sounds and final mix still need actual listening and licence checks. A working signal is not an accepted sound.
- **Tools:** a Blender executable exists at the location documented in the handoff. Prior records report nine add-ons loading, but that does not prove they work for a production asset. Do not install, buy, download or adopt tools on the strength of this audit.

## Actual decisions versus unfinished questions

1. **Already decided:** offensive GCD is 1.5 s for the opening, each move has its own animation lock, and heavy weapons auto-attack slower and harder (`studio/DECISION-LOG.md`, 2026-10-28). Chapter 01's 0.8 s and OPEN-QUESTIONS 11's residual 'Tyler decides' are stale for that decision. Separate question: chapter 39 says auto-attack follows weapon cadence and does not repeat class abilities, whereas chapter 55 describes repeating Measured Blow. Confirm intent for that interaction before changing combat; do not reopen the GCD.
2. **Already decided:** Tyler accepted the illustrative opening XP gap and asked for a couple of skill quests; actual encounter availability, total XP and pacing still need play. S25 is offered by Bartle after the post-clash meeting (`studio/DECISION-LOG.md`, 2026-10-30). Older alternatives remain historical, not decisions to make again.
3. **Unresolved or requiring verification:** double jump is a provisional conflict (OPEN-QUESTIONS 71); the interaction of level minima and story unlocks needs clarification before changing progression gates; the crafting queue and market fee conflict between chapter 01 and later contracts (10/2% versus 20/3%; chapter 29 and `data/craft_transaction_contract.csv`). Determine applicable precedence and any actual decision before choosing values.
4. **Needs a current data check before becoming a design question:** higher-band crop/rune availability, crafting versus Smithing for woodland tools, duplicated mount rewards and progression estimates. Earlier audits identify risks, not proof a full live economy is broken (`docs/specs/rebuild/canon-audit/items-economy.md`). Model actual transactions before changing prices.
5. **World traversal:** the terrain survey reports crossings and layered circulation still needing construction (`59-Claude-Continuation-and-Visual-Pilot.md`). Validate navigation and grave recovery in the existing map; no map relocation is authorized.

## Studio coverage and proof still needed

| Department | What we have evidence of | Next evidence; not a claim of absence |
|---|---|---|
| Direction and production | Canon, later decisions, prior audits, 20-minute opening target | One current status source, time/cost estimates from real work, owners and decision history |
| World and levels | Existing map and layout are locked; terrain surveys and opening world | Walkable routes, landmark readability, collisions, recovery, day/night and current performance across preserved layout |
| Story, dialogue, quests | Authored main/side records; scripted opening and five side quests | Walk every step with real controls; offer, decline, return, mid-quest reload, once-only rewards, continuity and no dead ends |
| Player and controls | Movement, camera, targeting, gather card, recorded tests | Tyler's fresh-save play: responsiveness, camera, legibility, guidance, controls and animation in motion |
| Combat, classes, creatures, bosses | Warrior slice, action contracts, labelled enemies | First real encounter, tells, timing, hit registration, rewards, death, AI and feel; then representative class/boss tests |
| Progression, items, economy | Extensive catalogs and tests for selected paths | Actual XP pacing, equipment, fees, crafting, refunds, inventory and save consistency; bounded economy model |
| Gathering, crafting, building, housing | Designs and gathering slice, station and item data | One real gather-to-craft loop; placement, costs, cancellation, persistence and collision for representative build pieces |
| Characters, creatures, props and terrain detail | Mannequin candidate/approval, references, model sources and stand-ins | Source-to-Godot proof per asset family; silhouette, scale, UV/materials, rig/animation as applicable, collision, LOD and licences. Pebbles are small props with scale/contact/material checks, not unique hero-asset projects |
| UI and accessibility | HUD and mockups; recorded bindings | Real gameplay readability, prompts, overlap, controls, colour plus non-colour cues, scaling and saves of settings |
| Audio and music | Ambience code and research; some impact signal checks | Listen in the game for mix, sync, spatialisation, missing cues, loudness and licence provenance |
| Engineering, saves and QA | Core 20/20 recorded; backup/fallback code | Current suite; isolated save interruption/corruption/recovery; no loss or duplicate rewards; real-input route and warnings triage |
| Performance and delivery | Historical GPU measures and runner | Current 1080p and route/encounter measurements on target, frame-time variability, memory, reproducible package and restore test |
| Networking and live operations | Staged future direction recorded in decisions | Keep contracts compatible with staged intent; implementation, security, deployment and scale are unverified and require their own future milestones |

No claim of complete coverage is implied: cinematics, all dungeon rooms, all quests, all regions, all creatures, localization and platform release requirements require subsequent inventories and acceptance evidence.

## Recommended build sequence for discussion

The 20-minute Warrior opening is already the recorded target, not a new reduction of the game. Preserve the complete canon and map while delivering it in small proven stages.

1. **Trust the workspace.** Confirm live v5 and its repo mirror, back up and test recovery on a copy, identify how to launch safely, and repair stale entry-point instructions. Avoid duplicate masters and avoid changing Tyler's saved game during tests.
2. **Play the current opening together.** Prepare exact controls and the first objective first. Walk from a fresh isolated save through home, gathering, fight and inn using player input. Capture blockers, save/reload, elapsed time, level, confusion and what feels good. Tyler's feel verdict is separate from automation.
3. **Fix the highest-impact blockers.** One small change at a time with relevant automated regression checks and a short player review. Resolve no new canon question by guessing. Keep the two-attempt route-switch rule.
4. **Prove representative pipelines in the real slice.** One creature, one environment kit including ordinary rocks/pebbles, one UI interaction, one sound set and one quest must travel through source, review, engine, performance and player experience. Work sequentially with one reviewable baseline per type; Varesh may be the creature when Tyler resumes it. Do not demand final art for every placeholder before testing whether the slice is fun.
5. **Make the opening dependable.** Fresh start, normal inputs, recoverable saves, no duplicate/lost rewards, coherent quests, a reasonable target-hardware measurement and Tyler's actual play verdict. Fix critical warnings and document known ones. Any numeric performance result includes device, resolution, settings, scene and variability.
6. **Expand in the existing world.** Build through the decided canon route in small playable stages, reusing approved standards. Track each area, quest, encounter and asset by status and evidence. Preserve levels 1–40 as the authorized direction and the larger game as canon; do not imply a calendar or staffing estimate without measured throughput.

Estimated sizes: workspace identity and documentation cleanup are small-to-medium; human route and targeted fixes are unknown until observed; one production creature and a full playable slice are larger and cannot be responsibly dated yet. Cheapest next risk test is a safe fresh-save continuous opening play, not more bulk asset creation. Large design decisions and purchases remain Tyler's.

## Suggested voice agenda: one question at a time

1. Confirm what 'fun and ready to expand' means to Tyler for the opening.
2. Look at the evidence on current v5, the locked map and what should be kept.
3. Discuss the fastest route to a dependable playable slice, including Varesh's place in the sequence.
4. Discuss production quality, tools, cost and how often Tyler wants to review.
5. Only then take real unresolved canon questions one at a time. Record decisions and update the appropriate source and index.

## Boundaries and sources

No game, map, quest data or canon chapter was changed by this audit. Source material included `studio/RESEARCH-INDEX.md` rows for the solo build method, 2026-10-28 studio review and Blender-to-Godot workflow; those research and design proposals are not tested game outcomes. The 2026-10-27 solo-build research includes superseded art references and speculative scope suggestions: Tyler's latest art, world and multiplayer decisions win. See `journal/2026-10-30-codex-studio-audit.md` for audit method and limits.
