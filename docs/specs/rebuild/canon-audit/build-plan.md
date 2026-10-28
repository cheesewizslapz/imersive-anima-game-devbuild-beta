# Canon audit: build plan

Area: build-plan. Date: 2026-10-28. Read-only audit; no other files were edited.

Scope: the rebuild plan (docs/specs/rebuild/), the agent rules files, the status records and the canon chapters that set build order, acceptance and production tracking. Each finding below was checked by a second pass. Where that pass found part of a claim overstated, the claim has been narrowed here.

Rule used: canon is docs/review/full-game-design/ (chapters 00-60, sources dated 2026-10-16 or later, data/). Inside canon, the newest dated Tyler decision wins. History is never a conflict. Open questions already logged are only repeated when this audit adds something new.

Severity order: 4 major, then 17 minor.

---

## Major

### 1. The game base was switched to the pilot, but the switch was never logged and the decision files still say v4.3

Type: decision conflict (process records). Severity: major.

What is wrong. On 2026-10-27 Tyler restarted from the visual pilot. Three working notes say so (STATUS L37, STEP1-REVIEW L3, tyler-feedback L4). But there is no DECISION-LOG entry for it, and Tyler hedged when he said it. Every file an agent reads first still says v4.3 is the game: DECISION-LOG L5 and L21/L23, OPEN-QUESTIONS #36 (marked DECIDED for v4.3), AGENTS.md rule 7, QUICK-CONTEXT L9/L18 and START-HERE-NEXT-SESSION L25. DECISION-LOG L41 and ASSET-LICENCES L28 say the Godot add-ons wait for "the new master project", but nothing says what that is: the pilot folder promoted to master, or a fresh project. The sync model still copies `game/` from the v4.3 folder. Nothing says where pilot-based work lives in the repo. Canon chapters 55 and 56 never name v4.3, so this is a records problem, not a canon conflict.

Evidence.
- docs/specs/rebuild/STEP1-REVIEW.md L3: "v4.3 is a parts bin only."
- docs/specs/rebuild/tyler-feedback.md L4: "I'm not sure what's best"
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md L25: "Game master: C:\LocalStudio\GameEngine\immersive-anima-v4.3"
- AGENTS.md hard rule 7: "build the levels 1-40 content into the v4.3 game"
- studio/DECISION-LOG.md L41: "The Godot ones wait for the new master project."
- studio/QUICK-CONTEXT.md L18: "Settled: v4.3 is the current game"

Suggested fix. Write a short decision memo with three options, each costed using the parts-bin inventory in finding 2. (a) The pilot folder becomes master, and v4.3 systems are ported one at a time. (b) v4.3 stays master with its presentation wiped (NPCs, UI skin, sound, start screen) and its systems kept. (c) A fresh project seeded from both. Recommend (b) or (c), because the pilot has none of the game systems. Log the choice in DECISION-LOG so it supersedes L5/L21/L23 and OQ36. Then update AGENTS.md rule 7, QUICK-CONTEXT, START-HERE "What exists now", the sync model and the folder mapping.

Question for Tyler: Which project is the real game now: the pilot folder, v4.3 with its look wiped, or a new project taking parts from both?

### 2. No step ports or rebuilds the v4.3 systems the pilot lacks

Type: build plan. Severity: major.

What is wrong. With the pilot as base, nothing lists which v4.3 systems carry over or when. That covers the campaign profile and SaveManager, the quest runner over canon data, combat for 7 classes, professions and vendors, the HUD and targeting, graves, dungeons, the Terrain3D world and the run_suite test harness. START-HERE is stale. It still describes v4.3 as "What exists now". Its step 2 tunes combat and step 4 says "build on the existing WoW-style HUD", but the pilot has neither. The pilot has no addons/ folder, so no Terrain3D. Its data/ holds only terrain.f32 and 4 json files. The gap first matters at step 2 (combat tuning) and step 4 (HUD). The next agreed steps (add-on review, mannequin, 30 m corner) do not need these systems. Tyler disliked the campaign layer's stand-ins ("I hated all of this... Can we just start fresh?"), so the inventory has to separate code logic from stand-in content.

Evidence.
- docs/specs/build-1-40/HANDOFF-2026-10-22.md: "combat for all 7 classes ... graves, and dungeons D13/D01/D02/D03"
- START-HERE-NEXT-SESSION.md L35: "Tune movement, camera, combat and gathering in a greybox test area"
- 60-Gathering-Tool-Belt-and-Input-Ownership.md L19: "It does **not** implement combat actions"
- C:\LocalStudio\GameEngine\anima-visual-pilot: no addons/terrain_3d (checked).

Suggested fix. Add a step 1b, a parts-bin inventory. List every v4.3 system (Campaign autoload, quest runner, combat, ch40 HUD bindings, SaveManager, Terrain3D world, run_suite harness) as keep, port, rebuild or drop, with an effort estimate. Keep logic (quest runner, saves) apart from content (stand-in NPCs, markers). Tyler approves it with tap answers before step 2. Port a system only when a step first needs it, one at a time, each with its existing test. Update START-HERE to name the real base.

Question for Tyler: Keep v4.3's working game code (quests, combat, saves, HUD wiring) and redo only the look, or rebuild those too?

### 3. The rules files still order the unattended, don't-ask process that caused the rollback

Type: contradiction. Severity: major.

What is wrong. The 2026-10-27 rebuild decision says to build together, one small step at a time, with Tyler checking each one. The rules files were not updated. AGENTS.md is read first by every agent, and its rule 7 still says to use provisional defaults and stop Tyler only for a real design conflict. Rule 7 also still orders building into the v4.3 master. AGENTS.md L14 and QUICK-CONTEXT L31 still send unattended agents to studio/NONSTOP-RUN.md. NONSTOP-RUN.md v1 says "Do not wait" and still holds the old pilot-wrist, mining-sound and GPU queue, which is finished (STATUS L32-33). The Console prompts (studio/console-agent-prompt.md, console-continue-prompt.md) are still live. The no-unattended rule exists only in START-HERE-NEXT-SESSION L16, and AGENTS.md never points there. A Console or cloud agent following AGENTS.md would repeat the 10-23/24 failure. The canon process wording in ch48 L36, ch56 L26 and ch59 L107 is a smaller issue. Those chapters still ask Tyler for meaningful art choices, and the newer 10-27 decision already overrides them.

Evidence.
- AGENTS.md rule 7: "Use provisional defaults; stop Tyler only for a real design conflict (ch59)."
- AGENTS.md L14: "Running unattended? Also read `studio/NONSTOP-RUN.md`."
- 56-First-Playable-Ready-to-Build.md L26: "routine implementation choices ... need no new design interview"
- studio/DECISION-LOG.md L29: "Pace: one small step, then Tyler checks."

Suggested fix. Rewrite AGENTS.md rule 7 and its reading order to match the rebuild: the base from finding 1, build with Tyler, tap questions, council review, no unattended runs. Point it to docs/specs/rebuild/START-HERE-NEXT-SESSION.md. Remove the QUICK-CONTEXT "running unattended" row. Mark NONSTOP-RUN.md and both Console prompts as retired and move them to an archive folder (move, do not delete). Add one canon-reading note: process sentences in ch48/56/59 are superseded by DECISION-LOG 2026-10-27; their design facts stand.

No Tyler question needed.

### 4. The new woodland detail bar has no performance gate, and the sparser pilot already runs over budget

Type: scope risk. Severity: major.

What is wrong. TARGET.md raises the finished-woodland bar to forest v02. Neither TARGET nor plan steps 0-7 has a frame-time, resolution or performance gate. The tie-breaker covers only readability. A studio budget exists (PLAYBOOK section 9: 1080p, 16.6 ms / 60 fps, GPU under 12 ms in busy scenes), but the rebuild never points at it. The pilot is less dense than v02 and already measured 26-30 ms GPU at the gathering spots (laptop RTX 4060, 1600x900). Shadowed lights cost about 12.8 ms of that (scout-maps.json L734). There has been no measurement since the v4.3 build. The PLAYBOOK also disagrees with itself: section 9 says 60 fps, but L111 says the frame rate is still undecided (30 vs 60). Canon ch59 L95 only asks that frame time be reported, and warns against arbitrary budgets before finding the bottleneck, so the target is a studio choice for Tyler.

Evidence.
- docs/specs/rebuild/TARGET.md L21: "the level of detail the **finished in-game woodland** must reach"
- STATUS.md L5: "Measured GPU time at the gathering spots is 26–30 ms"
- START-HERE-NEXT-SESSION.md L28: "no performance check since the build"
- studio/PLAYBOOK.md L111: "our frame rate is still undecided"

Suggested fix. Add a performance line to TARGET that points at PLAYBOOK section 9, with a low-preset fallback. Fix the PLAYBOOK's own 30-vs-60 conflict. Run a performance-check gate on the 30 x 30 m baseline corner before it is called golden, starting from the known shadow-caster cost. Add a second tie-breaker: hold the frame budget before adding density. Log Tyler's answer in OPEN-QUESTIONS and DECISION-LOG.

Question for Tyler: What should the woodland run at on your RTX 4060: 60 fps at 1080p, or something else?

---

## Minor

### 5. The scale check has no canon heights to check against

Type: gap (missing data). Severity: minor.

What is wrong. Tyler's 2026-10-27 rule asks for a height check with a test that fails on wrong scale. PLAYBOOK section 17 L126 checks against "the 1.8 m reference and its canon description". That canon description does not exist. data/peoples.csv has no height or build column. No canon chapter or 2026-10-16+ source gives a height or build band for Humans, Elves, Dwarves (gnome lineage), Fish-folk, Dragonites, Orcs or Asgardians. The CH01 decision leaves body slider ranges open, and ch38 L21 bars sliders with no rig spec. Until each people has a band, the test can only catch gross errors like the 15 ft stand-ins. It cannot catch a dwarf modelled at human height. OPEN-QUESTIONS does not list this (OQ23/29 are about profession props only).

Evidence.
- docs/specs/rebuild/tyler-feedback.md L21: "Use a height check, with a test that fails on wrong scale."
- studio/PLAYBOOK.md L126: "against the 1.8 m reference and its canon description"
- data/peoples.csv header: id,name,origin,aptitude,aptitude_effect,trait,trait_effect (no height).

Suggested fix. Ask Tyler for an adult height and build band for each people, shown as a lineup next to the 1.8 m reference. Record it as PROVISIONAL in a new OPEN-QUESTIONS row and in a rebuild spec file (data/ is a PC-owned canon folder, so a peoples.csv column has to be added on the PC master). Make the scale test read it. If sliders ship, clamp them to the same band.

Question for Tyler: How tall should each people be next to a 1.8 m human (dwarves, Asgardians, orcs, fish-folk and the rest)?

### 6. The alien-farm homestead may not fit canon's measured opening site

Type: data mismatch. Severity: minor.

What is wrong. OQ42 settles farm gameplay (living scenery) but not the space it takes. terrain_fit.json measures SITE_OPEN_HOME at 24 x 22 m, flat (max slope 1.77 degrees, relief 0.21 m) and fully dry (wet_fraction 0.0). ch55 puts the pack, shelf and table within about 2 m of the house and OPEN_HOME_GATE at [0,0,8], the OPEN04 departure trigger. Tyler's farm needs pens, crop fields, gardens, a barn, a workshop, sheds and water. The 2026-10-27 baseline corner (about 30 x 30 m) also asks for a winding hill path and a stream bend, but the measured site has no slope and no water. Fixed points sit inside the farm's likely area: OPEN_GRAVE_HOME (the dry death-return pad about 32 m north-east), the home-to-trail corridor running north-east from the house, and RETURN_OPEN_GRAVE_HOME through the gate.

Evidence.
- docs/specs/rebuild/STEP1-REVIEW.md L9: "pens with alien livestock, crop fields and gardens, barn, workshop"
- 55-First-Playable-Design-Completion.md L113: "OPEN_HOME_GATE | SITE_OPEN_HOME | [0, 0, 8]"
- 56-First-Playable-Ready-to-Build.md L39: "The opening has seven dry sites, six terrain corridors"

Suggested fix. When the 30 m corner is planned, draw the farm over SITE_OPEN_HOME's fitted footprint. Keep ch55's house, pack, shelf, table and gate offsets. Keep the grave pad and both corridors clear. Put the stream bend and slope outside the 24 x 22 m pad, or re-survey a nearby spot. If anything moves, rerun fit_world_terrain.py and review_terrain_fit.py.

No Tyler question needed.

### 7. Canon status pages and production registers are stale and now compete with the rebuild tracker

Type: contradiction. Severity: minor.

What is wrong. Canon's own status pages were never updated after the 2026-10-19 hold release, the v4.3 1-40 build, the 10-23 rollback or the 10-27 rebuild. WORK-STATUS L5 still says implementation is on hold, and "Wider adventure implementation has not begun" repeats through L79-L250. COMPLETION-AUDIT L9 and 00-START-HERE L3 say the same. The 00-START-HERE index (L70-72) stops at 58 and leaves out 59 and 60. In production_build_jobs.csv, ASSET_OPEN_ENV is still "working" with a checkpoint-31 note. There is also a process tension. ch48 L28 and ch59 L101 make the asset register and job list the only trackers and forbid a competing one. The rebuild tracks work in docs/specs/rebuild and STATUS.md, and no dated decision retires the canon registers. Risk is limited: AGENTS.md and START-HERE are the real entry points.

Evidence.
- WORK-STATUS.md L5: "Game implementation remains on user hold."
- COMPLETION-AUDIT.md L9: "Adventure/map implementation remains on hold."
- 48-Build-Orchestration-and-Asset-Management.md L28: "do not start a competing task list"
- data/production_build_jobs.csv ASSET_OPEN_ENV: status "working", note "Checkpoint 31".

Suggested fix. Add a dated status block to WORK-STATUS, 00-START-HERE and COMPLETION-AUDIT: hold released 10-19, v4.3 build rolled back, rebuild under docs/specs/rebuild. Add 59 and 60 to the 00 index. Mark ASSET_OPEN_ENV as superseded or paused. Have Tyler decide whether the rebuild keeps the canon registers (then add mannequin and 30 m corner jobs) or formally replaces them, and log it. These are PC-owned docs, so edit them on the PC master.

Question for Tyler: Should rebuild progress be tracked in canon's asset register and job list, or only in the rebuild folder?

### 8. Canon acceptance cases are written for v4.3 code, and the start flow needs a decision

Type: data mismatch. Severity: minor.

What is wrong. The first-playable gate (ch55 L178) is the 24 opening cases plus 18 closure cases. Several are written against v4.3 internals. ch55 L13 names SaveManager save_slot/SafeFile and autosave_soon's 60-second gap, and OPEN_EXTRA_01 tests that throttle. OPEN_EXTRA_15 assumes an "existing high-level custom character" cloned into a test profile. OPEN_EXTRA_17 assumes "all existing HUD tabs" (the forty v4.3 tabs). With the pilot as base, these setups no longer match. The intents still hold: crash-safe saves, no duplicate rewards, honest unavailable actions. Separately, Tyler found the "Play" vs "Begin the adventure" labels confusing. He did not reject keeping campaign saves separate. The hold-Use point is already settled: DECISION-LOG L32 replaced ch60's hold Use with click/E, and no case depends on hold.

Evidence.
- data/opening_closure_acceptance.csv OPEN_EXTRA_15: "using an existing high-level custom character"
- 55-First-Playable-Design-Completion.md L13: "using SaveManager save_slot/atomic SafeFile handling"
- docs/specs/rebuild/tyler-feedback.md L8: "\"Play\" vs \"Begin the adventure\" is confusing"

Suggested fix. After finding 1 is settled, write a rebuild acceptance set that keeps each case's intent and rewrites the v4.3-specific setups. Add an OPEN-QUESTIONS row for the start flow.

Question for Tyler: Should the start screen be one "New Game" (make a character, start at the homestead) plus "Continue"?

### 9. Single-player vs online is settled in canon, but the rebuild has no rule that keeps co-op possible

Type: gap (missing rule). Severity: minor.

What is wrong. Canon already sets the order. opening_release_contract.json says "solo until co-op independently passes". ch55 L178 has a solo-first candidate mark co-op case 24 not_applicable. ch17 L9 puts small-group testing before the 100-player target. The gaps are smaller. (1) The 10-27 research leaves "which rung" as an open canon question and never links it to those answers. (2) AGENTS.md and QUICK-CONTEXT call it a "solo" game, which can be misread as single-player only (it more likely means solo developer). (3) The rebuild plan has no architecture rule that keeps game state apart from presentation and uses ch12/ch55 request-ID atomic transactions from day one. Without that, later co-op means a rewrite. A fair scope worry also remains: ch12's MMO publication gates (moderation, multiplayer sync) are heavy for one developer.

Evidence.
- 12-Engineering-and-Playtest-Acceptance.md L9: "The server validates combat hits, XP grants, recipes, inventory, trade"
- 12-Engineering-and-Playtest-Acceptance.md L33: "the 100-player shard target separately"
- docs/research/2026-10-27-solo-mmorpg-build-method.md L70: "Which rung ... is a canon question."

Suggested fix. Add one line to TARGET or START-HERE that cites the release-contract mode and requires the state/presentation split plus request-ID transactions. Close the research doc's "canon question" with a pointer to ch55/ch17. Reword "solo" in AGENTS.md and QUICK-CONTEXT to "solo-developed". If an OPEN-QUESTIONS row is filed, ask only about long-term online scope.

Question for Tyler: Do the 100-player shared world and its moderation tools stay a long-term goal, or become a separate later project?

### 10. No step makes or reviews the player character and character creation

Type: gap (missing step). Severity: minor.

What is wrong. Rebuild steps 0-7 have no step for the player character. The representative player body for ch59 L68, the existing rough creator (start_screen.gd, body_chooser.gd in v4.3) and the origin's four-member family (ch55 L162) are all unscheduled. Step 3 names only character and world shaders and "the NPC look". The 10-27 golden asset is a grey mannequin for animation, not the player. OQ5 (orange Warrior benchmark vs creator preset) is still open and no step closes it. Canon already narrows the scope: ch55 L57 certifies "Current chosen Warrior and selected origin" first, and ch38 L17 keeps Tyler's personal Warrior as its own visual authority.

Evidence.
- 59-Claude-Continuation-and-Visual-Pilot.md L68: "One representative character with coherent skin/clothing materials"
- studio/DECISION-LOG.md L35: "The first golden asset is a simple grey test mannequin."
- OPEN-QUESTIONS.md OQ5: "Pick it (orange warrior benchmark vs a creator-preset person)."

Suggested fix. Add to step 3 a player-body baseline: Tyler's chosen Warrior in one selected origin, at gameplay camera distance. Add a keep/fix/cut review of the existing creator (people, preset face and hair, name). The other six peoples come later, labelled untested. Close OQ5 at that point.

Question for Tyler: Which people and origin family should the first player body be built for?

### 11. The opening's dragon and demon have no rebuild step, and the demon has no production job

Type: gap (missing data and step). Severity: minor.

What is wrong. Source files and rigging are in OQ4, and Tyler owns the models (DECISION-LOG 2026-10-20). The opening already plays on stand-ins. Two things are new. (1) production_build_jobs.csv has ASSET_HERO_DRAGON but no demon job, though ch48 L7 puts dragon and demon first and ch55 L167 sets the demon's opening needs (approach, clash recoil, exit, horn energy feeding HornBeamOrigin). (2) The rebuild docs never name the creature intake as a step or say when the stand-ins are swapped. A small detail for OQ4: it names the demon source as arm_warrior_skullmask, but beta_model_intake.csv lists horned_hollow_forward_horns.glb.

Evidence.
- 48-Build-Orchestration-and-Asset-Management.md L7: "The October 18 production order is dragon and demon first."
- 55-First-Playable-Design-Completion.md L167: "DEMON | Use current forward-horn mask source."
- data/production_build_jobs.csv: ASSET_HERO_DRAGON present, no demon row.

Suggested fix. Add an ASSET_HERO_DEMON row mirroring the dragon job (PC-owned data, so on the PC master). Add a plan line: "swap in Tyler's dragon and demon when delivered; until then the clash uses labelled stand-ins (silhouette, pass, debris)". Add the file-name mismatch to OQ4 instead of a new question.

Question for Tyler: Which demon file is current: the skull-mask warrior or horned_hollow_forward_horns?

### 12. No estimate, velocity log or cut list for the solo scope

Type: scope risk. Severity: minor.

What is wrong. Canon already plans a measurement. ch48 work-sequence step 3 says to prove one creature, one environment corner and one effect, then set measured budgets, and step 8 expands in bounded batches. The 10-27 research adds a scope ladder. What is missing: (a) nobody logs hours per asset type, though the new rules (Tyler baseline per type, five-seat council, real clips) raise each asset's cost; (b) nothing turns the pilot results into a written 1-40 scope review with a cut list; (c) the 8 plan steps have no scope checkpoint. Note that the 1,359-row register is whole-game, not 1-40.

Evidence.
- studio/PLAYBOOK.md section 17: "One baseline per asset type, approved by Tyler, before any more of that type."
- studio/LESSONS.md L64: "Make a real clip on a well-weighted rig"
- 48-Build-Orchestration-and-Asset-Management.md L36: "Do not promise a completion time until a working pipeline"

Suggested fix. Log hours per asset type during the step 3 golden references and the ch48 pilots. After the vertical slice, run the scope-and-risk skill for 1-40 with a cut list. Candidates: the OQ18 clip budget, shared one-handed clips (OQ19), one people first, and item variants as material swaps (the register's dedup rule).

Question for Tyler: Once we know how long one finished asset takes, do you want a written 1-40 plan with a cut list to approve?

### 13. The 1-40 rebuild has no stated endpoint

Type: scope risk. Severity: minor.

What is wrong. Step 5 says "the whole 1-40 route" but does not restate where it ends. The earlier build-1-40 plan stopped after MQ08_03 at Confluence (Guild investigation P02-P04), before D04 and MQ08_04-06 (stage-b-watchdog.json). MQ08 and Confluence were built before the rollback (OQ41; HANDOFF-2026-10-22 lists settlement_confluence.gd). Scope "to level 40" is in OQ36, and the S31/level-40 edge is in OQ41. Only the rebuild docs are missing the line.

Evidence.
- START-HERE-NEXT-SESSION.md L38: "the whole 1-40 route roughed out at canon positions"
- data/main_quests.csv MQ08: levels [40, 45], region R03, minimum_overall_level 40
- AGENTS.md rule 7: "Levels past 40 still need Tyler."

Suggested fix. Add one line to TARGET or START-HERE that carries the earlier endpoint into the rebuild: through MQ08_03 with Confluence services; D04 and MQ08_04 onward out. Resolve OQ41 at the same time. This only confirms the earlier recommendation.

Question for Tyler: Does the 1-40 rebuild still stop at MQ08 part 3 in Confluence, as the earlier plan said?

### 14. Canon's story-slice-first build order is replaced, but canon still reads as if it were active

Type: decision conflict (records only). Severity: minor.

What is wrong. Tyler set the order on 2026-10-27: feel, golden references, player guide, 1-40 paths and towns, then story, then the vertical slice (DECISION-LOG L29; TARGET L36). That is the newest dated decision, so it replaces ch17 L27 and ch12's "Playable validation sequence" step 1, which build a story slice first. Neither chapter has a note saying so, and START-HERE Rule 1 ("follow canon") could send an agent back to them. The 10-27 research doc also disagrees with itself: its summary backs Tyler's order, but L12 puts the start-area slice first. This is not a new design question and should not be re-asked.

Evidence.
- 17-Launch-Scope-and-Implementation-Order.md L27: "First implement a complete small playable slice through Bartle"
- docs/research/2026-10-27-solo-mmorpg-build-method.md L12: "vertical slice of the start area, then a horizontal greybox"
- docs/specs/rebuild/TARGET.md L36: "Tyler confirmed the full order on 2026-10-27"

Suggested fix. Add a one-line note to ch17, ch12 and the research doc: "build order replaced by DECISION-LOG 2026-10-27; see docs/specs/rebuild/START-HERE-NEXT-SESSION.md". Add a line in START-HERE that the ch12/ch17 acceptance tests (orientation, controls, readability, reward clarity) still apply when step 7 builds the slice. ch12 and ch17 are PC-owned.

No Tyler question needed.

### 15. The written step order no longer matches the order actually in use

Type: build plan. Severity: minor.

What is wrong. Two docs are stale. (a) START-HERE is still the step-0 kickoff page. Its L41 says steps 3 and 4 are not approved, which contradicts TARGET L36 and the step-0 journal L14. Its "First thing to do" still says "Start step 0", and it has no live "current step" line. (b) After step 1, Tyler chose to build the grey mannequin, rig and two-handed chop first (STATUS L37; DECISION-LOG animation route, 2026-10-27). So step 2 (feel, ending in a measurement sheet) now follows or overlaps part of step 3. The numbered list was never updated. The HUD theme round is step 3 work (UI theme), not step 4.

Evidence.
- START-HERE-NEXT-SESSION.md L41: "except step 3 and step 4's position, which he has not approved yet"
- TARGET.md L36: "Tyler confirmed the full order on 2026-10-27"
- STATUS.md L37: "Next: add-on inventory review, then the mannequin baseline."

Suggested fix. Update START-HERE to the current state. Confirm steps 3 and 4 are approved. Write down the order in use: 3a mannequin, rig and chop clip; then 2 feel sheet; then 3b world corner, UI theme and sound set; then 4. Keep one live "current step" line. This records a choice Tyler already made.

No Tyler question needed.

### 16. The player guide (step 4) has no story beats to test the quest tracker against

Type: player experience. Severity: minor.

What is wrong. The step order is Tyler's (guide at 4, story at 6), and he wants the guide there from the first minute. Many guide pieces need no quests: the click card, Field Notes, the hints switch, controls help and the family-member starter guide (DECISION-LOG 2026-10-27; OQ43). The narrow gap: with the pilot as base, there is no quest runner until step 6. The quest tracker, the current-goal panel and the first-hour flow have no real beats to test against, and ch12's orientation test (departure, camp, first town) cannot be met at step 4. Tyler's main step-1 complaint was exactly this kind of confusion.

Evidence.
- docs/specs/rebuild/tyler-feedback.md L13: "couldn't figure out anything; it was so messy and unorganized."
- tyler-feedback.md L16: "a readable quest tracker;"
- 12-Engineering-and-Playtest-Acceptance.md L27: "Test orientation, controls, camera, readability, reward clarity"

Suggested fix. In step 4, drive the tracker and goal panel with the first canon beats from canon data (OPEN01-05: breakfast, pack, keepsake, farewell, camp inspections) as data-only stand-ins in greybox. Tyler plays that. Acceptance: a new player finishes OPEN01-05 with no outside help. Re-check after step 6. Do not reorder the steps.

Question for Tyler: Can the guide be tested in play on the first five story beats (breakfast to camp), in rough form?

### 17. Terrain sculpting rules are not written down for the new world-depth checklist

Type: gap (missing rule). Severity: minor.

What is wrong. This is a wording gap, not a conflict. The 2026-10-27 world-rules decision (DECISION-LOG L37) adopts the 20-rule world-depth checklist, which means sculpting valleys, gullies and winding hill paths. Canon keeps the 8 km layout (ch59 L59) and island XYZ unchanged in manifests (ch12 L21). ch56 L19 forbids "terrain/tree relocation" only for the first-playable scope; that bans moving things, not sculpting heights. ch58 L50 already requires rerunning the export and fit when terrain changes. But no line says plainly that heights between the fixed anchors may be resculpted, and ch56's word "relocation" could be misread as a ban. The homestead already sits in the v4.3 8 km world (START-HERE L26), so the 321 m pilot patch does not block step 5, but finding 1 decides whether that world moves into the new base.

Evidence.
- 56-First-Playable-Ready-to-Build.md L19: "No region rings, terrain/tree relocation"
- 59-Claude-Continuation-and-Visual-Pilot.md L59: "preserve the established 8km layout"
- docs/specs/rebuild/STEP1-REVIEW.md L8: "Ours is boring with no depth"

Suggested fix. Add one DECISION-LOG line. Heights and landforms may be resculpted. Region, settlement, island and World Tree positions, and island XYZ, stay fixed. Every sculpt pass is followed by fit_world_terrain.py and review_terrain_fit.py, and corridor grades are rechecked.

Question for Tyler: Can we reshape hills, valleys and paths as long as towns, islands and the World Tree stay where canon puts them?

### 18. Status records are stale and miss the biggest events

Type: other (record upkeep). Severity: minor.

What is wrong. STATUS.md is still headed 2026-10-19. Its Builds section (L4-9) still calls v4.3 canonical, the pilot at checkpoint 31 and the design paper only. That clashes with STATUS L37 and STEP1-REVIEW L3. The STATUS log has no line for the 10-20 to 10-22 build of levels 1-40 or for the 10-23/24 Console session, and never names PR #22. The rollback and restart are logged (L36-37). QUICK-CONTEXT is still version 1 and says v4.3 is canonical and the design is on hold. START-HERE "What exists now" (L25-26) still points to v4.3. TASK-MAP's gathering and pilot rows (L14-15) do not link the 10-27 gathering research, gathering option A (DECISION-LOG L32) or PLAYBOOK section 17.

Evidence.
- STATUS.md L1: "# Status (2026-10-19)"
- STATUS.md L9: "Paper only."
- studio/QUICK-CONTEXT.md: "`game/` — main game v4.3 (canonical)."

Suggested fix. Rewrite the STATUS Builds section for the rebuild (base, current step, accepted so far: nothing). Add the missing dated lines for the 1-40 build and the Console session. Bump QUICK-CONTEXT to version 2. Add the pilot-as-base line to START-HERE. Add the 10-27 links to the TASK-MAP rows. Do this after finding 1 is settled.

No Tyler question needed.

### 19. Open questions need re-sorting after the restart

Type: other (record upkeep). Severity: minor.

What is wrong. (1) OQ6, the checkpoint 28 clash, is resolved: WORK-STATUS shows the combined weight and bark work rerun on the master folder (roughly option C), and checkpoints 29-31 sealed after it. (2) OQ36 is marked DECIDED but still sits with the open ones. (3) OQ35 tunes the code-solved pick swing, which STEP1-REVIEW and LESSONS L64 rejected on 2026-10-27, so it is moot. (4) OQ40-41 refer to work built in v4.3 (the QRIDE01 licence step, whether S31 is built) and need rewording once the base is settled. Leave these alone: OQ1 (17 skills still applies), OQ37-39 (canon data contradictions, any base), OQ32 (tool axis rule applies to new tools) and OQ5 (the mannequin is not the representative character).

Evidence.
- OPEN-QUESTIONS.md OQ6: "it also needs someone at the PC to see if (a) is finished."
- WORK-STATUS.md checkpoint 28: "COMBINED STATE (weight + bark work face, rerun 19 Oct on the master folder)"
- studio/LESSONS.md L64: "The pilot spent 32 checkpoints solving gathering arms in code."

Suggested fix. Add a "Superseded by the 2026-10-27 rebuild" section. Close OQ6 with a pointer to WORK-STATUS. Move OQ35 there as moot. Move OQ36 to the closed list (it will be superseded by finding 1 anyway). Tag OQ40-41 "reword after the base decision". Do not delete anything.

No Tyler question needed.

### 20. The two-handed axe decision is not carried into the weapon notes, and the handle is unchecked

Type: doc and asset follow-up. Severity: minor.

What is wrong. Tyler chose a two-handed gathering axe on 2026-10-27 (DECISION-LOG L33), after the animation research (L139) put the hatchet question to him. That settles the grip. Two loose ends remain. (1) docs/specs/build-1-40/tyler-woodland-weapons.md L4/L17 still calls the GatherAxe a hatchet and never records the two-handed decision. (2) Nobody has checked that Anima_WoodlandGatherAxe_v7's handle is long enough for two hands. The checkpoint-23 rejection was of a code-solved two-arm motion before the rollback, not of two-handed grips.

Evidence.
- docs/specs/build-1-40/tyler-woodland-weapons.md: "this IS the hatchet for chopping trees."
- studio/DECISION-LOG.md L33: "The gathering axe is two-handed."
- studio/DECISION-LOG.md L35: "The first clip is the two-handed chop."

Suggested fix. Add a note to tyler-woodland-weapons.md that the GatherAxe is held two-handed. Before rigging the chop, run the PLAYBOOK section 17 scale and grip check on GatherAxe_v7 at the 1.8 m mannequin. Ask Tyler only if the handle is too short.

Question for Tyler (only if the check fails): Lengthen the hatchet's handle, or make a separate bigger two-handed axe?

### 21. The Godot run rule points to a test harness the pilot does not have

Type: build plan. Severity: minor.

What is wrong. START-HERE L17 says Godot runs only through `tests/run_suite.py` in the game folder, and L25 still names v4.3 as master. The pilot has no tests/ folder, so the rule cannot be followed for the project being rebuilt. Saves are mostly covered: Start-Pilot.cmd and Review-Walk.cmd set APPDATA to the pilot's own userdata folder. What the pilot lacks is the single-instance Godot lock and a headless smoke suite.

Evidence.
- START-HERE-NEXT-SESSION.md L17: "Godot runs only through `python -I tests/run_suite.py` in the game folder"
- C:\LocalStudio\GameEngine\anima-visual-pilot root: no tests folder (checked).
- docs/specs/build-1-40/HANDOFF-2026-10-22.md: "`tests/run_all.sh` does not isolate saves on Windows"

Suggested fix. Make porting run_suite.py (the _godot_lock single-instance check and the headless checks) the first change to whichever project becomes master, before any Godot run. Until then, name the pilot's .cmd launchers as the sanctioned way to run it. Update START-HERE L17/L25 to name the right folder.

No Tyler question needed.

---

Note on merging: findings 1-4 are major and 5-21 are minor. The stale START-HERE "What exists now" point comes up under findings 1, 2 and 18, but it only needs fixing once, as part of finding 1's follow-up.

## Coverage note

Read in full: canon chapters 00-START-HERE, 12, 17, 36, 45, 48, 49, 55, 56, 57, 59 and 60; COMPLETION-AUDIT.md; WORK-STATUS.md (all 31 checkpoint blocks); the rebuild docs (START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW, tyler-feedback); STATUS.md; OPEN-QUESTIONS.md (OQ1-46); studio/DECISION-LOG.md; PLAYBOOK sections 17-18; QUICK-CONTEXT.md; docs/specs/build-1-40/HANDOFF-2026-10-22.md; data CSVs production_build_jobs, build_readiness_gates, opening_delivery_gates, opening_build_acceptance (24), opening_closure_acceptance (18) and regions.

Summarised by script: production_asset_register (1,359 rows by state and family), main_quests and dungeons level bands, the count of side quests below level 40.

Skimmed only: ch54 (blocker table, BETA06/08/10), ch26 (opening paragraphs), the 2026-10-27 solo-mmorpg-build-method research (key lines and headings), NONSTOP-RUN.md (first 25 lines), TASK-MAP, LESSONS and ASSET-LICENCES (grep), the step-0/1 journal (first 60 lines), and the pilot project listing (root, scripts, data, checkpoint status), checked to confirm it has no Terrain3D, tests or combat.

Not read: ch44 in full (only through ch45/55/56 references), ch58 beyond the cited lines, the HTML atlases and the generator scripts. Story content (quest text, NPC arcs) is covered by the other audit areas, not this one.

Every finding was checked by a second pass. Where that pass found part of a claim overstated, the claim was narrowed above. Nothing here was run in Godot; every claim about the pilot or v4.3 folders comes from file listings, not play. No files other than this one were edited.
