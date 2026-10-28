# Canon audit: skills and progression

Area: class levels and XP, the 17 general skills, gathering and crafting pace, quest rewards and gold, riding, flight, islands and level bands.
Date: 2026-10-28. Audit only. No canon file was changed.

Canon is `docs/review/full-game-design/` (chapters, `sources/` dated 2026-10-16 or later, and `data/`). Paths below are relative to that folder unless they start with `studio/`, `docs/` or `OPEN-QUESTIONS`.

Every finding below was checked a second time against the files. Where the check found a finding overstated, the text has been narrowed to what holds up. Already-logged open questions are only repeated when this audit adds something new.

There are no critical findings in this area. There are 4 major and 18 minor.

---

## Major

### 1. Open-world enemy levels are missing (gap, major)

What is wrong: canon says every spawn has its own level inside its region's band, but the data only gives one level per species, in round tens. There is no table of spawn variants. So the starting region R01 (levels 1-17) has no ordinary wildlife below level 10 except the one-off level-3 Ruvashi opening fight. R02 (levels 14-40) has nothing below 20. R06 (60-65) has only Veyrusk at 70, which is outside its own band. R11 has no habitat rows, and canon never says whether that is on purpose. The XP formula still works, because it only changes when the gap is more than ten levels. The problem is that the 1-40 build has no fights at the player's level to tune, and the combat leg of the planned three-route test has no data.

Evidence:
- `data/world_level_policy.csv`: "Each spawn archetype has an explicit level inside the region's band."
- `43-...` line 25 asks for "authored level bands and explicit creature levels".
- `data/creatures.csv`: CR001 Ruvashi R01 level 10; CR021 Tervuun R01 level 30; CR012 Veyrusk R06 level 70.
- `data/habitat_plan.csv` header has no level column: "id,cell,creature,type,active_packs,pack_size,..."
- `data/opening_build_encounters.csv`: the early variant "does not change the species catalog's level-ten specimen".
- Partial cover: D13 Rootshelter Grotto (R01, levels 8-15) in `data/zone_content_additions.csv`.

Fix: add a spawn-variant table (habitat cell, species, level range, normal or elite) that covers every region band with no gaps. Do R01 levels 1-9 and R02 levels 14-24 first, for the 1-40 build. Bring Veyrusk into the R06 band or give it a variant. State whether R11 has ordinary threats. Not logged anywhere yet.

### 2. Agility cannot realistically be levelled (gap, major)

What is wrong: Agility (SK16) gets XP from one source only: one course per 10-level band. A course pays full XP once and 25% on repeats. Agility uses the same XP curve as gathering, which assumes renewable XP. Getting from level 1 to 11 takes about 600 repeat laps of the one 22 m starting course. The field technique at level 15 (Footing Sense) needs over 1,000 laps. No quest or other activity grants Agility XP. The numbers are marked provisional, but the structure cannot work at any tuning without more XP sources.

Secondary: all ten courses share one copied set of route points. Ch26 line 11 already calls these blockout placeholders, so that part is known.

Evidence:
- `data/agility_routes.csv` every row: "New-route XP once; 25% for deliberate repeat practice".
- `data/skill_band_contracts.csv` SK16 rows: no source_ids, no recipe_ids; "Agility repeats use 25%."
- `data/xp_curves.csv` general track: level 11 at 2,253 total XP, level 15 at 4,347, level 40 at 49,842.
- `data/agility_routes.csv` AGILITY01-10 local_route all "[[-12, 0, 0], [0, 1.5, 8], [12, 2, 14], [22, 0, 22]]".
- `26-Travel-Services-and-Ownership.md` line 11: "local blockout coordinates".

Fix: give Agility a renewable XP source. Options: several courses per band, XP for traversal shortcuts during normal travel, full XP on repeats after a cooldown, or a gentler curve just for SK16. Tune in playtest. Author a real route shape per course at blockout. Not logged anywhere yet.

### 3. Late regions and capitals can be reached before the story arrives (gap, major)

What is wrong: canon protects first arrivals at capitals only from teleport and fast travel. It has no rule for walking, riding or flying there. Asgard Heights (R10) is on the mainland, and the regions data has no access gate for R08-R11. So a player on foot, on the level-20 ground mount or on the level-65 flyer can reach Asgard (story levels 74-79), the dragon valley, Fire Country and the Broken Seal Basin early. Ch26 rules out the easy fix of no-fly cities. Flight makes the problem bigger but did not cause it. Ch42 line 23 ("does not reveal Asgard early") covers only the three training routes.

Evidence:
- `01-Game-Rules.md` line 29: "Unique city arrivals happen once before the shortcut opens."
- `11-...` line 83: "fast travel only after first arrival".
- `26-Travel-Services-and-Ownership.md` line 7: "No blanket no-fly cities or arbitrary invisible boss exclusion spheres".
- `46-...` line 5: Asgard is "extending from the river below the existing storm territory".
- `data/main_quests.csv` MQ14 The City Above the Storm, levels [74, 79], R10.
- `data/riding_quests.csv` QFLY01 prerequisites [].

Fix: pick one rule for early entry by any movement. Options, with cost:
- Story-flag barriers that make sense in the world (Asgard storm galleries ground mounts until MQ14, chaos winds force landing in the dragon valley, sealed airspace over the Broken Seal until MQ19). Needs a small airspace table: region, flag that opens it, in-world reason. Medium cost.
- Level-scaled danger only. Cheap, but a strong or careful player still sees the reveals early.
- Accept early sightseeing, and play the authored arrival scene the first time the story gets there. Cheapest, weakest for the reveals.
Recommend the first. Adding MQ10 as a QFLY01 prerequisite does almost nothing, since MQ10 ends at 60. Add to OPEN-QUESTIONS.

Question for Tyler: can players reach Asgard and the late regions early, or should storms and sealed air keep them out until the story arrives?

### 4. No data exists for the public relay to any island (gap, major)

What is wrong: canon promises every island a public relay, and ch20 says it uses trained carriers or inspected transit. But there is no relay network in the data: no ground stations, carriers per route, fares, cycle times, opening level or landing records. The island links table only covers island-to-island hops. The one partial exception is Silver Thread Pool, which has a public relay landing and a quest stage that uses it, but even there the ground departure point is not defined. This does not block the 1-40 build. It is needed before the level-40 islands, the level-65 flight quest, and Asgard at 74-79.

Evidence:
- `data/islands.csv` access, all 31 rows: "Public lift/ferry relay from nearest inspected landing".
- `01-Game-Rules.md` line 29: "Every island has a paid/public access alternative once its content band is reached."
- `20-World-Activities-and-Pacing.md` line 42: "not 2-kilometre unsupported lift towers or resurrected ancient gateways".
- `data/island_connections.csv`: 30 links, all "natural_and_anima".
- `data/riding_quest_stages.csv` QFLY01_S02: "Take the public relay to Silver Thread Pool".

Fix: add a sky-relay table: ground station, carrier type, destination island, fare, opening level or story flag, cycle time. Cover all 31 islands. Not logged anywhere yet.

---

## Minor

### 5. Base run speed is not set, so mount speeds have nothing to multiply (gap, minor)

What is wrong: mount speeds are given only as multiples of "running speed" (1.6x ground at 20, 1.9x advanced at 45). No chapter or data file gives the player's run speed in metres per second. Ch58 assumes 5 m/s for its travel times. Ch43 says its 30-90 s grave-return targets are not measured. The wagon follow speed is fixed at 2.2 m/s. Tyler's step-1 review says movement is too slow, so the run speed will change, and every mount speed, travel time and grave spacing changes with it.

Evidence:
- `01-Game-Rules.md` line 29: "Ground mounts travel at 1.6 times running speed, advanced at 1.9."
- `58-Installed-Terrain-Fitting.md` line 35: time estimates use "a stated 5m/s assumption".
- `43-...` line 17: grave-return targets are "not measured claims".
- `docs/specs/rebuild/STEP1-REVIEW.md` line 6: "Movement: fix. Too slow, floaty with no weight".

Fix: the rebuild Feel step records the tuned run speed in m/s as a canon number. Then derive mount speeds from it and recheck the ch43 grave spacing, the ch58 travel times and the 2.2 m/s wagon speed. Not logged yet.

### 6. Riding at level 20 is in scope but has no step in the rebuild plan (build plan, minor)

What is wrong: the level-20 mount is inside the 1-40 scope, and the QRIDE01 loan already exists in code, but neither the loan nor the new mounts have been tested. The rebuild Feel step lists movement, camera, combat and gathering, with no mount handling. The golden-reference step has no mount model, though TARGET.md names mounts in its quality bar. The licence purchase is already OPEN-QUESTIONS 40, so that part is not new.

Evidence:
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` lines 35-41: steps 0-7, no mount step.
- `docs/specs/build-1-40/HANDOFF-2026-10-22.md` line 28: "the QRIDE01 loan in mount_controller.gd".
- `data/riding_quests.csv` QRIDE01 level 20, region R01.
- `docs/specs/rebuild/TARGET.md` line 17: "creatures, rock, mounts and the whole world".

Fix: add mount, dismount, 1.6x handling and combat retreat to the Feel step's measurement sheet. Add the Varushi to the golden references or to the step-5 walk. Where QRIDE01 sits on the route (R01 while MQ04 runs in R02) is a pacing note for step 6, not a conflict.

Question for Tyler: should the level-20 mount be in the first 1-40 playthrough, or wait until after the vertical slice?

### 7. The rebuild plan defers Farming, but canon Farming needs no plot (decision conflict, minor)

What is wrong: STEP1-REVIEW and OPEN-QUESTIONS 42 say player farming waits for BU02 player plots and building. Canon Farming (SK12) uses a public allotted bed with no home purchase, starting in R01 with a free tool roll at Old Crown Ford. So gating the Farming skill on BU02 goes against canon. The new fact here is that canon SK12 already has public beds; OQ42 does not mention it. This is wording, not a scope blocker, since the 2026-10-27 rebuild order replaced the old "all 17 skills" scope.

Evidence:
- `docs/specs/rebuild/STEP1-REVIEW.md` line 10: "Farming comes later with player plots and building (canon BU02)."
- `data/skill_band_contracts.csv` SKILL_BAND_SK12_01: "Public allotted bed, no home purchase".

Fix: reword OQ42 and STEP1-REVIEW. Homestead crops and livestock stay scenery. The Farming skill follows canon: public allotted beds from R01. Only private player plots wait for BU02. Putting a bed on the family farm instead would be a design change, not the canon equivalent.

Question for Tyler: should Farming start at the public bed at Old Crown Ford as canon says, or should the family farm get its own starter bed?

### 8. The first required fight still uses the same Ruvashi as the farm animals (player experience, minor)

What is wrong: canon already has wild and tame Ruvashi side by side, and the 2026-10-27 decision approved "bigger, shaggier wild cousins". But the follow-through is missing. The opening roadside fight, ch44, ch55 (one reused Ruvashi body) and the CR001 row still describe plain CR001, and the wild cousin has no name or look yet. Separately, nothing says the family Tharuun is a work animal and not the trained riding mount that the Free Town Assembly gives at Champion standing.

Evidence:
- `studio/DECISION-LOG.md` 2026-10-27: "farm animals = tame Ruvashi (canon CR001, the garden-raised kind)".
- `data/opening_build_encounters.csv` OPEN_ENCOUNTER_SCAVENGERS, CR001: "Dangerous roadside Ruvashi group".
- `data/faction_rewards.csv` FAC01_Champion: "MOUNT01 plus regional home ornament catalog".

Fix: tag the opening group as the wild cousin with its own look, and a name if Tyler wants one. Add one line saying the family Tharuun is an old draught animal.

Question for Tyler: should the wild Ruvashi cousin get its own name, so the first fight does not read as killing farm animals?

### 9. Gathering XP is worded "per unit" in ch01 but paid per gather in the data (data mismatch, minor)

What is wrong: wording only. Ch01 grants the gathering XP formula "per finished unit". The node data pays it once per completed gather (15 at level 1, 225 at level 71), not per item yielded. A builder could read "unit" as each item and pay 45 XP for a 3-item node. The 3-swing split is already settled by the research doc behind the 2026-10-27 decision: 5 XP per swing, 15 per gather.

Evidence:
- `01-Game-Rules.md` line 21: "grants `round(12 + 3*unlock_level)` XP per finished unit".
- `data/resource_node_contracts.csv` SK03 tier 1: yield 3, seconds 10, xp 15.
- `docs/research/2026-10-27-gathering-interaction-and-object-info.md` line 88: "+1 Thaelun Wood +5 XP".

Fix: change ch01 to "per completed gather or craft action, not per item yielded". Add one line to the gathering spec: 5 XP per swing, 15 per gather. No Tyler question needed.

### 10. Quest gold covers only about a third of the travel bill (data mismatch, minor)

What is wrong: adding up canon's own reward formulas, quests pay about 11 gold by level 20, 48 by 45, 85 by 65 and 226 over the whole game. The travel steps cost 30 gold at 20 (12 licence plus 18 for the Varushi), 110 by 45 and 270 by 65. All these prices are marked draft, and ch20 already asks for a three-route economy test. But no canon file adds up the other income it names (contracts, boss silver, armed-crew copper, selling goods), so no one can yet say whether the gap closes. OPEN-QUESTIONS 2 and 40 already ask about the first mount and the licence price. What is new is the totals across all the steps.

Evidence:
- `20-World-Activities-and-Pacing.md` line 47: "Main arc payment is `0.8 + 0.08 * arc ending level` gold".
- `data/side_quests.csv` reward: "15 + 2*completion level" silver.
- `01-Game-Rules.md` line 29: "12 gold training plus 18 gold for the mount".
- `42-Riding-and-First-Flight.md` line 19: "the draft total is 160 gold".
- `data/licenses.csv`: "Draft test price; exact gold amount not approved".
- `20-World-Activities-and-Pacing.md` line 49: mount at twenty is "not automatically affordable or free".

Fix: add these totals as a note on OPEN-QUESTIONS 2. Build one simple income model for levels 1-100 (quests, contracts, boss silver, crew copper, selling goods) for the ch20 three-route test, then set licence prices as a share of expected savings.

Question for Tyler: quests pay about 226 gold in total but travel costs 270. Lower travel prices, raise quest gold, or leave the rest to contracts and trade?

### 11. Levels 24-38 have almost no side quests (gap, minor)

What is wrong: no side quest covers levels 25-30, and R02 (levels 14-40) has only 5 side quests against 33 in R01. Canon fills the gap with dungeon D02 (24-31), R02 contracts and combat XP. Main-quest objective XP is set to exactly 65% of each band, so the other 35% is meant to come from fighting and side content. Nobody has checked yet whether that is enough to keep the MQ07 top-up to level 40 small, as its floor rule asks. The R02 hook says rescue urgency overrides detours, so thin side content there may be on purpose.

Evidence:
- `data/side_quests.csv`: ranges end at 24 (S27, S79, S02) and restart at 31 (S04, S20, S18).
- `data/regional_resource_tiers.csv` R02 side_quest_count 5; R01 33.
- `data/main_quests.csv` MQ07 floor rule: "Tune earlier main encounter/objective XP to make this correction small."
- `20-World-Activities-and-Pacing.md` line 47: "Main arc XP budgets 65% of its recommended interval".

Fix: in the 1-40 playtest, log how big the MQ07 top-up is. If it is more than about one level, add 2-4 R02 side quests or local stories at 24-31. Publish a target XP split per band (main, side, combat, dungeon) in ch20.

### 12. Land-gathering skills past about 70 need the late story regions (decision conflict, minor)

What is wrong: Mining, Woodcutting, Foraging, Hunting and Relic Recovery follow the region bands. Tier-10 nodes for the first four exist only in R09 (71-96) and R11 (94-100). Relic Recovery tier 10 exists only in R11, the final-battle basin. So these skills cannot practically be trained past about 70 without entering level-70+ regions. Crafting skills are not blocked, since every hub's exchange sells all tiers, and Fishing reaches tier 10 in R04. Canon allows higher-level pockets and a calmer postwar return to R11, but assigns none for gathering.

Evidence:
- `data/resource_node_contracts.csv`: SK03 tier 10 only in R09 and R11; SK14 tier 10 only in R11.
- `data/regions.csv` R11 Broken Seal Basin [94, 100]: "restraint stations, rehearsals and final battle".
- `data/material_acquisition.csv` fallback: "Public material exchange sells this ordinary input at catalog value."
- `data/regional_resource_tiers.csv`: "Later authored visits may contain higher-level explicit pockets."

Fix: decide on purpose. Option A: accept it and say in ch02 that gathering bands follow the regions. Option B: add safe tier 9-10 pockets outside the dangerous story regions, and move Relic Recovery tier 10 out of the final-battle basin. Recommend B, at least for tier 10.

Question for Tyler: should a gatherer reach skill 100 without going into the level-95 final regions?

### 13. Farming has no bed limit and no time-to-100 target (player experience, minor)

What is wrong: Farming XP comes only at harvest, after 25-70 minutes of growth that runs offline. On one bed it takes about 3,160 hours of growth to reach 100. Firemaking crafts take 10 seconds for the same XP. That compares wall-clock time with active time, so the real play-time gap is smaller. But canon sets no limit on how many public beds one player may plant, and sets no target time to 100 for any skill. The band rows forbid per-action field XP for Farming.

Evidence:
- `data/skill_band_contracts.csv` SK12_01: "grow for 25 minutes"; SK12_10: "grow for 70 minutes".
- `data/recipes.csv` REC_CROP_01 xp 15, 1500 s; REC_FUEL_01 xp 15, 10 s.
- `01-Game-Rules.md` line 17: general curve `round(90 + 12*L + 1.8*L*L)` (659,340 XP to 100).
- `20-World-Activities-and-Pacing.md` line 20: growth progresses offline "with no withering or offline XP grant".

Fix: set a per-player bed limit and a target range for active and wall-clock hours to 100 for each skill. Then scale crop XP or bed count so Farming lands in range. Check against the band data.

### 14. Speed bonuses hit the 30% cap early, leaving hundreds of empty level-ups (player experience, minor)

What is wrong: each skill has 69 levels that only add 0.5 points of action speed (1,173 rows in all). Tools add 2% per material band after the first. With current-band tools, the shared 30% cap is reached at about skill 60. After that, about 27 levels per skill (about 460 in total) give nothing. The two refinement lines also repeat every ten levels, and some rows carry the wrong tag (SK03 level 40 is tagged field technique but has the speed text). Ch02 warns the increments are not yet promised to be fun, so this is a known rough spot. It does not affect the 1-40 build (about 19.5% at skill 40).

Evidence:
- `data/skill_level_book.csv`: "Practice improves action speed by 0.5 percentage points; combined skill/tool speed capped at 30%."
- `13-Remaining-Systems-and-Content-Rules.md` line 25: "2% per material band after the first, capped within the global 30%".
- `02-Skills-and-Progression.md` line 3: "not a promise that the increments are already fun".

Fix: before skills past about 55 are built, rescale practice so practice plus tools reach 30% at 100 (about 0.2-0.25 points per level). Swap the repeated refinements for distinct small unlocks. Fix the unlock tags and regenerate the book with build_skill_book.py.

### 15. Fishing bands 6-10 name regions that have no fishing water (data mismatch, minor)

What is wrong: Fishing bands 6-10 name primary regions R05, R07, R08, R09 and R11. Their real sources are five single nodes, all in R04. So Fishing 51-100 rests on five nodes in one wetland, none in its named region. Ch21 already says fishing coverage needs reconciling, but not this band-to-region conflict, and its line "Fishing currently stops at band nine" is out of date since a tier-10 node now exists. Relic Recovery bands 1-9 are fine: they use custodian-station commissions in the matching region.

Evidence:
- `data/skill_band_contracts.csv` SKILL_BAND_SK01_07 primary_region R07; SK01_10 R11.
- `data/material_acquisition.csv` SOURCE_M_FISHING_06-10: region R04, nodes CELL_71_FISHING_1-3, CELL_72_FISHING_1-2.
- `21-...` line 15: "Fishing currently stops at band nine".

Fix: either add fishing waters for tiers 6-10 in the named regions or set those bands' primary_region to R04. Update ch21. Check that custodian stations are placed in R01-R09.

### 16. Region tags disagree for the flight lessons and the aerie (data mismatch, minor)

What is wrong: the plan to ride a relay from the elven terminal to the training islands is intended. But the region tags disagree. The three training islands are tagged R03 (Confluence) and sit near the Confluence anchor. The flight quests and flight licence are tagged R05. The flight mount is tagged R10. The first lesson is called "Where the Canopy Ends", yet all lessons happen over Confluence. Canon never says which region the aerie household belongs to, or how long the relay ride is.

Evidence:
- `26-Travel-Services-and-Ownership.md` line 17: "The elven hub now hosts the first-flight service."
- `data/islands.csv` ISLAND_12 Silver Thread Pool, region R03, x 471.2 z -598.2.
- `data/regions.csv` R05 World Tree Canopy x -1859; R03 Confluence x 648.
- `42-Riding-and-First-Flight.md` line 13: "Public sky relay reaches the first aerie without personal flying."

Fix: either say in ch42 that the aerie is an elven outpost above Confluence and re-tag the later quest stages R03, or pick training islands near the canopy. Then align the region fields across riding quests, licences, mounts and islands.

Question for Tyler: should first-flight lessons be at islands near the World Tree, or at the existing islands over Confluence with an elven aerie there?

### 17. Island levels follow a repeating pattern, putting a level-40 island over the final basin (data mismatch, minor)

What is wrong: island levels run 50, 60, 70, 80, 90, 40 over and over in row order, with the last island at 100. Canon gives no reason, but makes public access depend on each island's band. Islands are their own layer with a floor of 40, so a high island over an early region is defensible. The real problem is an early island over a late region: The Missing Chime (40) and Glasswing Rest (80) sit over R11, the final-battle basin. A level-40 relay there would show the finale area early, against the earned-arrival reveal rule.

Evidence:
- `data/islands.csv` ISLAND_23 The Missing Chime, R11, level 40.
- `data/islands.csv` ISLAND_04 The Broken Sundial, R02, level 90.
- `data/regions.csv` R11 [94, 100].

Fix: give each island a deliberate level from its relay hub and story timing, at least the R11 islands, and record the reason in the row.

### 18. Quests above their region's band have no advertised level (gap, minor)

What is wrong: canon allows higher-level marked territories and pockets on later visits, but no file records any (region, sub-area, advertised level, triggering quest). Many quests run above their region's band. Main quests: MQ11 [60-65] and MQ15 [79-80] in R03 [40-45], and MQ16 [80-84] in R06 [60-65]. MQ16 has real combat at the R06 cradle. There are also 24 side quests above band, in R01, R03, R05, R06 and R10. Builders have no level for any spawns in these return visits.

Evidence:
- `data/world_level_policy.csv`: "Higher-level marked territories have their own advertised level".
- `data/main_quests.csv` MQ11 [60, 65] R03; MQ16 [80, 84] R06.
- `data/regions.csv` R03 [40, 45]; R06 [60, 65].

Fix: add a return-pocket table (region, sub-area, advertised level, quest that opens it), or state that a quest's level range is the advertised level for its encounters. Only quests with combat or spawns need it.

### 19. The "elven climbing introduction" is referenced but never designed (gap, minor)

What is wrong: canon refers to a later elven climbing introduction three times, and it changes how Bough Poise (level 40) works. No quest, NPC, region or level defines it. The 2026-10-16 sources say Tyler deliberately deferred the details. It is not in OPEN-QUESTIONS. Bough Poise has a working behaviour before the introduction, so nothing is blocked. The elf trait "Canopy Familiarity" could be a hook.

Evidence:
- `01-Game-Rules.md` line 27: "The elves teach advanced canopy movement later".
- `37-General-Skill-Field-Techniques.md` line 102: "After the elven climbing introduction, hold one valid climbing rest".
- `13-Remaining-Systems-and-Content-Rules.md` line 19: "Advanced movement can be added after feel testing".
- `sources/2026-10-16-Story-Draft-Locks.md` line 59: Tyler "explicitly deferred the details".

Fix: log it in OPEN-QUESTIONS as deferred. Later, attach it to an R05 side quest at about 51-55 that unlocks a defined climbing upgrade, or make Bough Poise one behaviour.

### 20. Flight rules are not written yet (gap, minor)

What is wrong: canon defers the flight model on purpose and gives a draft 2.4x speed. It says mounts retreat when the player enters combat, but not what that means in the air. There is no fall-damage rule, no ceiling, and no rule for dismounting in the air or over water. Training islands sit about 1.6-1.7 km up. Useful precedents exist: training aborts return to a safe landing, Agility falls return to safe footing, and sky predators stop chasing 20 m past their visible borders. Flight is a level-65 feature, outside the 1-40 build.

Evidence:
- `42-Riding-and-First-Flight.md` line 16: "it does not settle steady versus momentum flight by accident".
- `13-Remaining-Systems-and-Content-Rules.md` line 51: mounts "retreat safely when the player enters combat".
- `data/licenses.csv` LICENSE_FLIGHT: "Flight movement model remains a separate feel-test decision."
- `02-Skills-and-Progression.md` line 22: falls "return to safe footing".

Fix: before any flight build, write a one-page flight spec: model (from a feel test), speed, ceiling, what happens when hit in the air (default: the mount glides down to the nearest safe ground), fall damage (default: none), and dismount rules over water and islands.

Question for Tyler: when a flying rider is attacked, should the mount glide down and land safely?

### 21. Raising the level cap in Arc Two leaves skill caps and cap XP unclear (gap, minor)

What is wrong: canon says Arc Two raises the class level cap, but does not say whether the 17 general skills also go past 100, whether the level-100 mastery crests move, or whether XP earned at the cap counts toward new levels. The story ends at level 97-100, so tier 10 at level 100 is reachable. The 64-bit storage decision covers the technical side. This can wait until Arc Two is designed.

Evidence:
- `studio/DECISION-LOG.md` 2026-10-19: "Level cap is 100 for Arc One's region; Arc Two raises it."
- `01-Game-Rules.md` line 17: "XP at cap remains visible as lifetime statistics".
- `data/skill_mastery_rewards.csv`: "Once per character at level one hundred in this skill".

Fix: add one paragraph to ch02 when Arc Two is planned.

Question for Tyler: when Arc Two raises the cap, should skills go past 100 and should cap XP carry over?

### 22. The finale's Chaos Hold meter has no HUD or data binding (gap, minor)

What is wrong: canon says the final soul battle shows "Chaos Hold" as its main bar, not boss health. No data supports it. The UI combat model is health only, and the finale has no actor rows. The detailed climax is deferred on purpose and sits at levels 80-100, outside the current build.

Evidence:
- `23-Reveals-and-Finale-Script.md` line 75: "labels the primary progress **Chaos Hold**, not \"Salarn's life.\""
- `data/ui_models.csv` UI_MODEL_CombatView: health, max_health, resource, dodge_charges only.
- `sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md` line 43: demonstrate the method "before implementing the detailed climax".

Fix: when the finale spec is written, add a generic encounter-objective meter to ui_models and the HUD modules (value, phases, window state), shown in place of the health bar. It can be reused for earlier "interrupt the curse" stages.

---

## Coverage note

Read in full: chapters 01, 02, 13, 26, 34, 37, 42, 43 and 54; the progression and income parts of ch20; the riding, flight and progression lines of ch59.

Read in full or checked with scripts: xp_curves (both curves match their formulas), skills, mounts, licenses, mount_acquisition_rules, riding_quests, riding_quest_stages (all 19), flight_training_routes, flight_training_landings, islands (all 31), island_connections, agility_routes, main_quests (XP and gold match ch20 for all 20), side_quests, local_contracts, skill_band_contracts (170 rows), skill_level_book (1,700 rows), resource_node_contracts (736 rows), recipes (XP formula, 0 errors), regional_resource_tiers, regions, creatures, class_tree_nodes and class_abilities (Warrior in full, counts for the rest), class_point_progression, faction_rewards, divine_power_acceptance. Also studio/DECISION-LOG.md, OPEN-QUESTIONS.md (1-46), and the rebuild START-HERE, STEP1-REVIEW and tyler-feedback files.

Skimmed or searched only: ch23, ch30, ch58, ch60, TARGET.md, habitat_plan, opening_build_encounters, skill_unlocks, class_level_book, skill_activity_specs (6 skills), skill_utility_actions.

Not read: the sources/ story files beyond search hits, the dungeon data, and the HTML skill book.

All pacing figures (hours to skill 100, quest gold totals, laps for Agility) are calculations from canon formulas and data, not measured play. The quest gold totals assume side quests are finished at the top of their level range. Every finding is untested in the game.
