# Canon audit: Living World sim, world clock and daily life

Area: extra-living-world-sim. Audit date: 2026-10-28. No files were edited for this audit.

Summary: this area has no critical or major findings. The Living World sim is parked and is not part of the 1-40 build, and canon already says game NPCs are authored. All 10 findings are minor. The most useful ones are about the rebuild plan. No step owns the world clock, the time-of-day light states or daily life. The LIFE_HOME data still describes a garden home, not the approved farm. Old v4.3 "Nile" and garage-era life code could be reused by mistake.

Two findings were merged: "the v4.3 day/night controller follows the real wall clock" and "the rebuild plan has no day/night or routines step" are now finding 1.

---

## 1. The rebuild plan has no step for the world clock, light states or daily life, and the only clock code follows the PC's wall clock

Type: build-plan / data-mismatch. Severity: minor.

What is wrong:
- The rebuild order (START-HERE-NEXT-SESSION steps 0-7, and the TARGET plan order) has no step for time of day, NPC daily routines or ambient life.
- Canon sets a 90-minute day: 60 minutes of daylight and 30 of dusk and night. The 2026-10-27 world facts ask for "long dusk and night".
- TARGET judges every revision under one camera and one light. So the step-3 golden references and the forest v02 detail bar would be approved under a single light state, probably morning.
- The visual pilot (the active base) has no day/night system. It has one fixed morning sun and a night_mode flag.
- The only day/night code is v4.3's life/day_night_controller.gd. By default it follows the PC's real wall clock (use_real_clock = true, day_length_minutes = 0.0). No scene overrides those values, and the HUD flashes "real clock". Its demo mode spreads the 24 hours evenly, so even a 90-minute setting would not give the 60/30 split. It still carries the garage's [ ] mood dial and grime code.
- v4.3 also has routine and ambient code (scripts/nile/townsfolk_director.gd, life/herd_manager.gd, night_life.gd, wanderer.gd). None of it is tied to the canon homestead family, the livestock or the Old Crown Ford townsfolk, and no step reviews, keeps or cuts it.
- The real-clock behaviour was a deliberate choice from the garage era, which is now history. It is leftover code, not an unnoticed bug. It only matters if someone salvages it.

Evidence:
- docs/review/full-game-design/13-Remaining-Systems-and-Content-Rules.md:63 "A day lasts ninety real minutes, with sixty daylight and thirty dusk/night."
- studio/DECISION-LOG.md:33 "deep shaded floor, long dusk and night, wet air"
- docs/specs/rebuild/TARGET.md:33 "Judge revisions with the same camera and light."
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:33-40, steps 0-7 (no clock or routines step).
- docs/specs/rebuild/STEP1-REVIEW.md:3 "v4.3 is a parts bin only".
- C:/LocalStudio/GameEngine/anima-visual-pilot/scripts/pilot.gd:174 'sun.name="FilteredMorningSun"' and pilot.gd:34 "var night_mode=false".
- C:/LocalStudio/GameEngine/immersive-anima-v4.3/life/day_night_controller.gd:18 "@export var use_real_clock: bool = true"
- day_night_controller.gd:19 "0 = the real clock"; line 172 "the garage's [ ] mood dial".
- C:/LocalStudio/GameEngine/immersive-anima-v4.3/scripts/travel/region_shell.gd:228 shows "real clock" on the HUD.

Suggested fix:
- Add a "world clock and light states" item to step 3. Build one world-clock autoload set to the 90-minute day, with the 60/30 split as a data value. Approve the world corner and the UI theme at dawn, day, dusk and night presets.
- If the v4.3 controller is salvaged, set use_real_clock = false and day_length_minutes = 90, and strip the garage dial and grime code.
- Add a headless test that one full cycle lasts 5400 seconds.
- Add a "daily life" item to step 5 or 6: homestead family and livestock first (LIFE_HOME), then Old Crown Ford townsfolk (LIFE_FORD).
- State in START-HERE that the sim/ project is out of scope.

Question for Tyler: Should the golden-reference step approve the world at dawn, day, dusk and night, not just morning?

---

## 2. LIFE_HOME still describes a garden homestead, not the approved alien farm, and livestock have no behaviour note

Type: data-mismatch. Severity: minor.

What is wrong:
- The LIFE_HOME profile in data/living_world_profiles.json still describes a garden-only woodland home. Its architecture is a "garden and family bench", and its day routine is garden care and tool work. The copy in game/data/canon/living_world_profiles.json says the same.
- It has no pens, barn, crop fields, water source or animals. The 2026-10-27 farm direction (OQ42, OQ44, STEP1-REVIEW:9-10, DECISION-LOG:33-34) asks for all of those, with tame Ruvashi, Tharuun and Velluun as living scenery.
- No rebuild spec schedules updating this profile, and none mentions farm, livestock, Velluun or LIFE_HOME.
- No spec says how the livestock behave: grazing, where they are at night, flee radius, reaction to the player and to threats, sounds. The only guide is an INFERRED sketch in the world-depth research doc, section 3.3.
- The decision says the fleece is sheared, but nothing says who does it on screen.
- This is not a care_jobs gap. care_jobs.csv lists player Beastkeeping jobs, and the livestock is non-interactable scenery. Tharuun is a mount. The Velluun item and creature records are already tracked under OQ44.

Evidence:
- docs/review/full-game-design/data/living_world_profiles.json:39 "Garden care, preparing provisions, tool work and household errands"
- OPEN-QUESTIONS.md:68 "livestock and crops are living scenery and not interactable"
- studio/DECISION-LOG.md:34 "Its fleece is sheared (Velluun Fleece)."
- docs/research/2026-10-27-world-depth-terrain-alien-ecology.md section 3.3 (marked INFERRED).

Suggested fix:
- Before the 30 x 30 m corner is dressed, update LIFE_HOME as provisional (tagged to OQ42). Architecture: pens, barn, fields, water. Dawn and day: feeding, moving the Tharuun, a family member shearing. Night: animals penned.
- Write a one-page livestock-behaviour note: graze, flee radius, pen at night, sounds, reaction to the player.

---

## 3. The living-world coverage register misses the 4 consolidation dungeons, including D13, the first rebuild dungeon

Type: data-mismatch. Severity: minor.

What is wrong:
- living_world_location_coverage.json was built before the 2026-10-18 consolidated pass and was never refreshed.
- It has no rows for D13 Rootshelter Grotto (R01, levels 8-15), D14 Countercurrent Vault (R03), D15 Ashbound Foundry (R09) or D16 Severed Service Conduit (R06).
- So it covers 12 of 16 dungeons and 50 of 54 placements. That breaks the profile file's own rule that every location must resolve to a profile and be reassessed after catalogs change.
- D13 is about 495 m from SITE_OPEN_HOME (-1496, 904 against -1400, 1390). Its text puts the brood "below the orchard", but does not say whose orchard. With the new farm layout, this could clash with the homestead. That last part is a design note, not a proven clash.

Evidence:
- docs/review/full-game-design/data/living_world_profiles.json:188 "reassess after catalogs change"
- docs/review/full-game-design/data/placements.csv:52 "D13,Rootshelter Grotto,-1400,,1390" (rows 52-55 tagged 2026-10-18-consolidated-v1).
- docs/review/full-game-design/data/dungeons.csv D13 "territorial brood below the orchard"
- living_world_location_coverage.json: 170 rows, no D13 to D16 ids.

Suggested fix:
- Add D13-D16 rows: LIFE_FIELD for the approaches, and LIFE_CONFLUENCE as context for D14.
- For D13, say whose orchard it is (homestead, ford or wild) so the farm layout and the grotto entrance agree.

---

## 4. Named NPCs have no home, work post or schedule, and 4 ambient exchanges pair people from different regions with no place to meet

Type: gap-missing. Severity: minor.

What is wrong:
- Outside the opening cast, canon gives NPCs no home, work post or daily schedule. npcs.csv has only a region column. living_world_profiles.json gives routines per site, not per person.
- The opening cast is the exception. opening_local_blocking.csv places Bartle, Ketta, Elda and Dena at R01 sites with local positions. vendors.csv and class_trainers.csv also tie some actors to regions.
- Four ambient exchanges pair NPCs from different home regions, with no place or story condition to bring them together: AMB08 Nimra (R05) and Tilli (R06), AMB09 Brannoch (R07) and Ketta (R01), AMB12 Hesta (R10) and Breon (R03), AMB14 Bartle (R01) and Maren (R03).
- Ch06 says missing actors suppress an exchange, so these 4 stay silent until someone stages them.
- Story hooks already exist: Bartle travels toward the city with the player in MQ07_05, Brannoch dispatches engineers in MQ12_06, and Hesta's MQ14 links to Breon's family. The staging just is not written.
- The missing townsfolk counts are a planned deferral, not a hole. Canon ties NPC density to measured performance.

Evidence:
- docs/review/full-game-design/data/npcs.csv:1 "id,name,people,region,role,goal,history,relationships,habit,authority,postwar_state"
- docs/review/full-game-design/data/ambient_exchanges.csv AMB09 "Brannoch,Ketta" with condition "Both speakers present".
- docs/review/full-game-design/data/living_world_profiles.json:22 "NPC counts, timings and performance budgets require later measurement."
- docs/review/full-game-design/data/settlements.csv:1 has no population column.

Suggested fix:
- Add a small npc_routines data file: npc_id, home block, work post, locations for dawn, day, evening and night, and a quest-override flag. Fill only the R01 rows first (family, Old Crown Ford), then each area as it is built.
- Give AMB08, AMB09, AMB12 and AMB14 a place and a quest gate (for example AMB14 in Confluence after MQ07), or retire them.

---

## 5. The sim's Earth ecology and the v4.3 "Nile" and garage-era life code are not canon and must not be reused for the alien forest or towns

Type: scope-risk. Severity: minor.

What is wrong:
- STEP1-REVIEW names v4.3 as a parts bin, but nothing marks which parts are off-limits.
- v4.3's data/nile and scripts/nile describe townsfolk routines for "Sefarrun", an "alien Nile" with an Earth analogue (Giza / Cairo). Sefarrun is not in any canon chapter.
- v4.3's life/ folder still holds garage-hub code (life_director.gd, cleaner_bot.gd) next to the day/night controller and herd manager. The 2026-10-19 decision moved the garage hub to _to_delete/, but life/ was left in place. That makes it easy to pick up by mistake.
- The sim maps Earth Ice Age species (bison, caribou, elk, moose, deer). Canon forbids Earth species by default. The sim is parked, so this risk is lower than the v4.3 one.

Evidence:
- docs/review/full-game-design/33-Native-Names-and-Materials.md:27 "must not reintroduce Earth species by default"
- C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/nile/region_meta.json:2 "region of the alien Nile at Sefarrun (Earth analogue Giza / Cairo)"
- v4.3 data/nile/routines.json "about": "Where the Sefarrun townsfolk spend the day and night"
- v4.3 life/life_director.gd:3 "wires the hub's signs of life"
- sim/land_adapter.py:43 maps "bison_antiquus_standin" to "game.kcal.bison".

Suggested fix:
- Add one line to the rebuild START-HERE parts-bin note: the Nile townsfolk (scripts/nile, data/nile), the life/ hub systems and the sim ecology are reference only.
- Build routines from data/living_world_profiles.json with canon creature ids, timed to the 90-minute day.

---

## 6. The homestead fits all 7 origins, but the rebuild plan does not say the family must swap by origin, or which family the baseline shows

Type: build-plan. Severity: minor.

What is wrong:
- Canon keeps one shared woodland (R01) homestead for every origin and changes only the family. All 7 households are already cast (opening_family_cast.csv; npcs.csv NPC251-257 and NPC_ORIGIN_*). asset_requirements dresses all origin parents from the R01 palette. So one farm design is correct.
- The small gap: the rebuild docs (START-HERE, TARGET, STEP1-REVIEW, tyler-feedback) never say that the family NPCs in the farm scene, including the starter guide, must swap by chosen origin. They also do not say which origin's family the baseline corner shows.
- It is also not said whether a player of another people still hears the woodland hollow-wood chime at the homestead. That is a small follow-on to OQ45.

Evidence:
- docs/review/full-game-design/data/origins.csv:2 "fit presentation to selected people"
- docs/review/full-game-design/32-Opening-Campaign-Continuity.md:9 "Family presentation must fit the chosen origin"
- studio/DECISION-LOG.md:37 "one small corner of about 30 x 30 m (farmhouse edge..."
- OPEN-QUESTIONS.md:71 "The other homelands are still open."

Suggested fix:
- Add one line to the rebuild plan: one shared R01 farm; the family cast swaps by origin per opening_family_cast.csv; the baseline uses the Human (Varn) household. No per-origin farm kits are needed.
- Add the homestead-sound question to OQ45.

Question for Tyler: Is the Human (Varn) family the right one to show in the first farm corner?

---

## 7. The starter-guide family member sleeps at night, and no guide spec says how help works then

Type: player-experience. Severity: minor.

What is wrong:
- LIFE_HOME's night routine is "Sleeping household", and the 2026-10-27 decision makes a family member the starter guide.
- Canon mostly covers this already. Quest commitments override ambient schedules, and necessary services need an attendant or a readable return. The guide sits under ch11's single hints switch, so hints can come through the UI.
- The night window is part of the 30-minute dusk and night, so the household sleeps for less than a third of each cycle.
- What is left: no step-4 guide spec says whether the guide is awake or reachable at night after the opening scene. The HUD round-2 council (item 21) already flagged that the guide is missing from the HUD.

Evidence:
- docs/review/full-game-design/data/living_world_profiles.json:39 "Sleeping household"
- studio/DECISION-LOG.md:32 "a family member at the homestead as the starter guide"
- docs/review/full-game-design/data/living_world_profiles.json:16 "Do not make players wait out a whole night."

Suggested fix:
- Fold this into HUD council item 21. In the step-4 guide spec, either keep one family member reachable at night (the kitchen embers already exist), or route the guide's hints through Field Notes or hint slips so help never depends on the NPC's routine.

---

## 8. Several canon files still say the adventure is on hold, but the 2026-10-19 release is recorded only outside canon

Type: data-mismatch. Severity: minor.

What is wrong:
- Tyler released the adventure for levels 1-40 on 2026-10-19. That is recorded only in DECISION-LOG, OQ36 and AGENTS rule 7, all outside the canon folder.
- The canon files a build agent follows still say the hold is on: ch48:9, ch56:3 and WORK-STATUS.md:5. Smaller dated mentions are in ch20:63 (inside the October 18 section) and living_world_profiles.json:23.
- The release covers levels 1-40 only. The living-world profiles also cover places past level 40, such as Asgard and Fire Country, where the hold still applies. A blanket "superseded" note would be wrong.
- Agents read STATUS, OPEN-QUESTIONS and DECISION-LOG first, so the practical risk is low. This is housekeeping.

Evidence:
- docs/review/full-game-design/48 (line 9) "The adventure stays on hold until Tyler releases it"
- docs/review/full-game-design/56 (line 3) "implementation remains on Tyler's hold"
- docs/review/full-game-design/data/living_world_profiles.json:23 "Adventure implementation remains on user hold."
- docs/review/full-game-design/20-World-Activities-and-Pacing.md:63 "not a new campaign or permission to start adventure/map implementation"
- AGENTS.md rule 7 "Tyler released the adventure hold on 2026-10-19"

Suggested fix:
- Add a dated 2026-10-19 note to ch48, ch56 and WORK-STATUS, and optionally to ch20 and the JSON status field. It should say levels 1-40 are released for build, and content past level 40 stays held until Tyler decides.

---

## 9. The opening's per-character time segments have no rule tying them to the shared 90-minute world clock

Type: gap-missing. Severity: minor.

What is wrong:
- Ch55 rows OPEN07, OPEN09 and OPEN17 set a per-character time_segment (evening, dawn, town_morning).
- Ch13 fixes one shared 90-minute day, and ch24 says resting never fast-forwards everyone else.
- No canon line says how time_segment maps to the world clock.
- For the solo first playable this is harmless. Ch55 says solo release stays labelled solo, and the OPEN_CLOCK row already splits solo time from online time. Ch13 also offers a "local wait option", and ch01 allows local presentation layers.
- It matters for the later online, shared Old Crown Ford. It also matters for the build: v4.3 keeps time_segment in campaign.gd and opening_director.gd, separate from life/day_night_controller.gd, so the two need to be synced.

Evidence:
- docs/review/full-game-design/13-Remaining-Systems-and-Content-Rules.md:63 "A day lasts ninety real minutes"
- docs/review/full-game-design/24-Conversation-State-and-Care.md:75 "Resting or opening a private observation outing never fast-forwards everyone else."
- docs/review/full-game-design/55-First-Playable-Design-Completion.md:69 "evening_confirmed; time_segment=evening"
- docs/review/full-game-design/55-First-Playable-Design-Completion.md:79 "time_segment=town_morning"

Suggested fix:
- Add one rule to ch55 or ch24, and put it on the online/co-op checklist.
- Option A (recommended): opening sites up to OPEN17 use a private sky (a ch01 local presentation layer), and the character joins the shared clock on leaving the inn the morning after.
- Option B: the inn bed waits until the next shared dawn, at most 30 minutes.
- Option C: the opening ignores the sky and only the time_segment flags matter.
- Also say what the LIFE_FORD townsfolk show during a private morning.
- In the solo build, the time_segment change should drive the one world clock.

Question for Tyler: When the opening says evening, dawn or town morning, is that a private sky for your character, or the shared world clock?

---

## 10. The "future simulation integration contract" named in ch17 does not exist, and the parked sim is far from what integration would need

Type: gap-missing. Severity: minor.

What is wrong:
- Canon already treats the autonomous NPC sim as a later integration that the first campaign does not need (ch36:125, ch01:91, ch12:17). Tyler parked the sim on 2026-10-19. NPCs for levels 1-40 are authored. So no decision is needed now.
- Ch17 names a "future simulation integration contract", but no such file exists in canon, docs/specs or sim/.
- The parked sim models Ice Age Earth humans: integer people ids, grid-cell places, Earth species and kcal data. Its trace has no place id or confidence field, while ch12 asks external events to carry both. It has no Anima, none of the 7 peoples, and no mapping to npcs.csv or SET ids.
- So a real integration later would be a large rework, not a hookup.

Evidence:
- docs/review/full-game-design/01-Game-Rules.md:91 "The future autonomous NPC simulation remains a separate staged integration."
- docs/review/full-game-design/17-Launch-Scope-and-Implementation-Order.md:15 "a future simulation integration contract"
- docs/review/full-game-design/12-Engineering-and-Playtest-Acceptance.md:17 "external events identify actor, observed cause, place, time and confidence"
- sim/MAIN-GOAL.md:34 "a history beginning around the end of the Ice Age"
- sim/living-world-master-build-plan.md:89 "S12. Later: ... the link to the game's NPCs"
- sim/run_mind_scene.py:214 "people = tuple(range(1, a.people + 1))"

Suggested fix:
- When the dedicated sim agent starts, make its first deliverable that contract file: id mapping, the 7 peoples' bodies, an Anima layer, time mapping, place ids and a quest-fact guard.
- Optionally add one line to STATUS noting the contract named in ch17 does not exist yet.

---

## 11. The repo's sim/ has drifted from the PC master: about 144 pruned files remain, including backups of rejected code

Type: scope-risk. Severity: minor.

What is wrong:
- The sync copies but never deletes. So the repo's sim/ (565 files) still holds files pruned from the PC master on Oct 27: .claude-staging/ (129 files), 8 diag*.py files, and 7 *_backup*.py files (sim_v1-v4, run_sim_v1, world_v1, knowledge_v1). The PC now has about 422 files outside out/ and __pycache__.
- MAIN-GOAL forbids restoring the old scripted decisions. The leftover backups make that easier to do by mistake.
- The sample run at out/reference-run-seed21-30days/ exists on the PC, but the sync skips out*, so the repo has no copy. The START-HERE path is correct for the PC.
- STATUS.md:7 is stale ("142 tests pass"), while sim/START-HERE.md records 1,791 passed on Oct 20.
- The sim is parked, so this is housekeeping.

Evidence:
- C:/LocalStudio/Tools/Sync-To-GitHub.cmd:38 robocopy into "%REPO%\sim" with "/XD __pycache__ out*"
- sim/START-HERE.md:23 "out/reference-run-seed21-30days/ | The one kept sample run"
- sim/START-HERE.md:18 "1,791 passed, 1 optional skip, 0 failed (Oct 20)"
- STATUS.md:7 "142 tests pass, 1 skipped."
- sim/MAIN-GOAL.md:15 "do not restore older hidden knowledge or scripted decisions"

Suggested fix:
- Ask Tyler first. Then move the stale repo files into an archive folder (move, not delete, per AGENTS rule 5), or add a one-line sim/STALE-FILES.md listing them as rejected history.
- Note in sim/START-HERE that the sample run is on the PC only.
- Update the STATUS sim line.

Question for Tyler: Can we move the sim files you pruned on the PC into an archive folder in the repo?

---

## Coverage note

Read: sim/ START-HERE, MAIN-GOAL, HISTORY, SPEC_living_world_v1, the living-world master build plan, the small-world audit, BUILD-NOTES, the headers of world.py, run_mind_scene.py and land_adapter.py, the research-packet index and the NPC-identity research headings. The repo sim/ was diffed against the PC master (C:/LocalStudio/Living Human World Sim), and the sync script was read.

Canon side: living_world_profiles.json (all 15 profiles, shared rules and review requirements) and living_world_location_coverage.json against all 7 location catalogs. npcs.csv ids were checked against every other CSV, and ambient_exchanges against NPC regions. Also checked: care_jobs, origins, opening_build_sites, opening_family_cast and dungeons D13-D16. Chapter sections read: ch01:91, ch12:13-17, ch13:63, ch15 (ambient), ch17:15, ch19 (Littles, Lilt, lantern), ch20:55-65, ch24:55-78, ch32:7-9, ch33 and ch55's time_segment rows. Also read: the rebuild docs (START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW, tyler-feedback), DECISION-LOG 2026-10-27 and OPEN-QUESTIONS 1-46.

Code checked: the v4.3 day/night controller, region_shell, the life/ and nile/ routine systems, and the pilot's lighting.

Not done: the sim and its tests were not run. The 91 helper reports, research2/, the designs/ notes and research-packet sections 01-63 were not read in depth. settlement_blocks geometry was not checked against profile routes. It was not checked whether the sim backups contain the old dispatcher with the imposed work-day schedule.

Answers to the extra audit question: the sim shares no NPC ids, places or clock with canon, so there are no sim routines pointing at retired places. The retired-garage and non-canon routines sit in v4.3's life/ and nile/ code instead (finding 5). No rebuild step plans to bring the sim in.
