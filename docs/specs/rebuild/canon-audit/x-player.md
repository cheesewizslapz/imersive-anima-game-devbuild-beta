# Canon audit: x-player (the player's journey through levels 1-40)

Area: what a player actually meets, earns and understands from the homestead to level 40. Covers pacing, XP and money, enemies, guidance, story threads, companions, starter kit, travel and the HUD at level 1.
Date: 2026-10-28. No canon file was edited. All numbers are calculated from canon data; none have been playtested.
Findings are ordered by severity: 5 major, then 18 minor. Known open questions are not repeated unless this audit adds something new.

---

## Major

### 1. Levels 1-40 do not add up on XP: a main-story player is 3-6 levels under every band, and 24-31 has no side content
Type: data-mismatch. Severity: major.

What is wrong: main_quests.csv applies the canon budget correctly. Main arcs pay 65% of each band. But nothing checks that the other 35% can actually be earned. A player who only follows the main story starts MQ02 to MQ07 at levels 3, 8, 14, 20, 26 and 32. The bands for those quests start at 5, 10, 17, 24, 31 and 38. That player finishes MQ07 at about level 34. The MQ07 floor then grants about 6 levels at once, but its own note says to "make this correction small". The weakest stretch is MQ05/D02 (levels 24-31). No side quest starts between 24 and 30. Ch32 also rules out sending the player off on favours once the rescue lead is known. So about 10k XP there has to come from D02's own fights plus the repeatable R02 contracts C03 and C04. Nobody has measured whether that is enough. Story fights scale to a supported range, so being under level makes fights harder but does not block them. Vharok's level is already OQ 38.

Evidence:
- docs/review/full-game-design/20-World-Activities-and-Pacing.md:47 "Main arc XP budgets 65% of its recommended interval; side quests grant 18%"
- 20-World-Activities-and-Pacing.md:47 "round(class_xp_to_next / 35)" XP per meaningful encounter
- data/main_quests.csv MQ05 levels [24, 31], class_xp 18459; data/xp_curves.csv cumulative L24 31096, L31 59495
- data/side_quests.csv: no row starts at 24-30 (S27 [14,24], S28 [10,24], S23 [31,38])
- 32-Opening-Campaign-Continuity.md:128 "Do not send the player back for nine optional favors"
- data/main_quests.csv MQ07 floor_rule "make this correction small"
- 12-Engineering-and-Playtest-Acceptance.md:29 "Keep the rescue continuous once its lead is actionable."

Suggested fix: write an XP-source budget per band into the data, labelled PROVISIONAL (for example main 60%, side 20%, kills and contracts 20%). Add 3-5 rescue-route jobs inside D02/MQ05 (crew bracing, a supply cache, a lost-worker search) that pay side-quest XP without leaving the rescue. Raise MQ04-MQ06 stage XP so a main-story player is never more than about 2 levels under a band. Keep the MQ07 floor as a safety net worth under about 1 level. Re-run a main-only curve and a completionist curve with a script before building content for levels 17-40.

Question for Tyler: Should a main-story-only player stay at the right level, or is some grinding between main quests fine?

### 2. The 1-40 enemy roster is almost one species at one fixed level, and boss-class creatures spawn as roaming packs
Type: data-mismatch. Severity: major.

What is wrong: creatures.csv has 25 species, each with one fixed level. R01 has only Ruvashi (CR001, level 10, 2x health) and Tervuun (CR021, level 30, 8x health). R02 has Varesh (20), Khorvask (20), Oruveth (30), Vharok (40) and Vareshan (40). Every species except Ruvashi, Varesh and the domestic Ilurin has 8x health. world_level_policy.csv sets R01 to 1-17 and R02 to 14-40, and asks for an explicit level per spawn. With one level per species, R01 has no ordinary wildlife below level 10. The only lower enemy is the authored level-3 Ruvashi variant in ch44. habitat_plan.csv puts packs of 3-5 of the D01 boss species Khorvask in 9 cells, the D02 boss species Oruveth in 9 cells and Tervuun in 7 cells. Tervuun is also the W01 wilderness boss. Ch20 says a named boss territory is separate, so roaming boss packs go against canon pacing. D13's boss "Rootwarden Ruvashi" reuses CR001 again. Everyday variety for 1-40 is about two species plus human crews. Rows are marked "habitat candidate", and ch43 allows authored per-encounter levels, so this is an authoring gap, not a design contradiction. It still blocks a believable 1-40 build.

Evidence:
- data/creatures.csv CR001 Ruvashi R01 level 10 health 2; CR021 Tervuun R01 level 30 health 8
- data/world_level_policy.csv LEVELS_R01 "Each spawn archetype has an explicit level inside the region's band"
- data/habitat_plan.csv CR003 9 cells, CR004 9 cells, CR021 7 cells, pack_size "[3, 5]"
- 44-Opening-Adventure-Build-Handoff.md:97 "not the catalog's level-ten specimen silently reduced everywhere"
- data/dungeons.csv D13 boss_name "Rootwarden Ruvashi" (boss_creature CR001)
- 20-World-Activities-and-Pacing.md:41 "two to four packs of three to five creatures per square kilometre"

Suggested fix: add a level or level range to each habitat_plan row, so R01 runs about 2-17 and R02 about 14-40. Keep 8x species to single named territories or dungeon bosses, never packs. Add 3-5 new ordinary species for R01/R02 (small skitterers, a canopy glider, a water-edge ambusher, a grazer that fights back), each fitting the 2026-10-27 world facts (deep shade, long dusk, wet air, big pollinators). Treat the new species as canon gaps for Tyler to approve.

Question for Tyler: Can we invent 3-5 new everyday woodland and upland creatures, with you approving each look?

### 3. Canon never says how a player sees where to go or who has work for them
Type: gap-missing. Severity: major.

What is wrong: canon already has map layers for story and work, a Track control, "Navigate known site", directions on request, and a shopping list pinned to the map. What it never defines is how these show in the world. It does not say how a tracked objective appears on a minimap, compass or in the world, or whether that is on by default. It has no rule for marking an NPC who has an offer. Ch32 says optional work comes "through people", but never says how those people stand out. This is the open part of rebuild step 4 ("Player guide and onboarding"), and Tyler asked for "one consistent way to show where to go". The ch41 Guild board is not a conflict, because residents and work crews are listed alternatives before level 40.

Evidence:
- 11-Interface-Art-Audio-and-Cinematics.md:57 "without a compulsory trail of glowing footprints"
- 32-Opening-Campaign-Continuity.md:104 "rather than a wall of simultaneous markers"
- data/ui_acceptance_cases.csv UI_TEST_19 "Set visible tracker without advancing quest facts."
- 38-HUD-Menus-and-Interaction-Design.md:9 adventure display lists bars and frames, no objective marker
- 41-Combat-Challenge-and-Monster-Hunts.md:11 "A local resident, work crew or Adventurers Guild board"
- docs/specs/rebuild/tyler-feedback.md "one consistent way to show where to go and what to do"

Suggested fix: define one signal set inside ch11's limits. The tracked objective shows a soft area ring on the map and compass, on by default. NPCs with an offer get a small in-world cue (for example a teal Anima glint on the nameplate) that the hints switch hides. Elda's civic room in Old Crown Ford gets a "who needs help" list. "Ask for directions" becomes a named button in the journal. Add these as UI acceptance cases and record the answer in step 4.

Question for Tyler: How should NPCs with work show it: an overhead icon, a soft name glow, or only a notice board?

### 4. The opening mystery (the dragon-demon clash) goes silent from about level 10 until level 40
Type: plot-hole. Severity: major.

What is wrong: canon requires early hints. The 2026-10-16 story locks say the pre-40 adventures keep "early atmospheric hints". No 1-40 content delivers them. The clash is last mentioned in MQ02 (fresh falls on the road, levels 5-10). MQ03-MQ06 stages and dialogue never refer to it, and neither do the 1-40 side quests. S25 is set before the clash. The only trace is a light joke in DIA_MQ07. Ch11 wants Salarn's motif heard "as two distorted fragments early", but no cue is placed in 1-40. At level 40 the player is credible partly because of their "own account of the clash". That payoff has no setup across about 30 levels.

Evidence:
- sources/2026-10-16-Story-Draft-Locks.md:238 "early atmospheric hints and the opening clash remain"
- 01-Game-Rules.md:7 "The first night supplies a personal mystery; the formal investigation begins at forty."
- 44-Opening-Adventure-Build-Handoff.md:87 "I still cannot explain what happened above the camp."
- data/main_quest_stages.csv: "clash" appears only in MQ01_05 among MQ01-MQ07 stages
- 11-Interface-Art-Audio-and-Cinematics.md:67 "Salarn's motif appears as two distorted fragments early"
- 08-Campaign-and-Side-Quests.md MQ07 "The regional arc has its own ending; the job starts at forty"

Suggested fix: thread 4-6 small, optional beats through 10-40 that never identify Salarn. Examples: a scorched canopy scar near the camp the player can revisit; Elda's written report coming back unanswered; a traveller at Dena's who saw lights that night; an Anima pressure mark at the waystation that Gale cannot read (S02); a motif fragment at the clash site and in a dream on the first inn night; the level-40 Guild notice naming "the night of the double impact". Respect OR11 (no Salarn identity before MQ10) and the ch23 reveal rules.

Question for Tyler: May we add small optional clash reminders between 10 and 40 without revealing the creatures?

### 5. No companion can be obtained in 1-40, yet the first-slice gates require one
Type: gap-missing. Severity: major.

What is wrong: the only companion placed before 40 is Mossfoot (COMP01, R01). Its acquisition is one line: "a separate care chain follows the garden boundary story". The hook story exists (S12 "Room Beneath the Beds", levels 17-24, after S11), but no quest, stage or line turns it into Mossfoot joining. The common-helper route depends on "the first Beastkeeping introduction", which nothing defines, and then rolls 0.05%. The next companion, Mira Venn, comes in R03 at 40-45. Meanwhile ch17 and ch12 both require "one companion" in the first slices, and that slice ends "through Bartle and the first town" (levels 1-17), before S12 opens. Canon also never says whether the two companion cards and six companion commands are hidden or shown empty before a companion joins. Companions are optional by design, so this is a content and acceptance gap, not a core-play contradiction.

Evidence:
- data/companions.csv COMP01 "a separate care chain follows the garden boundary story"
- data/companions.csv COMP06 Mira Venn R03 "after the basin is secure"
- data/companion_acquisition_rules.csv COMP_RULE_COMMON "after the first Beastkeeping introduction", chance 0.05
- 17-Launch-Scope-and-Implementation-Order.md:27 "one housing piece, one companion and reliable saving"
- 12-Engineering-and-Playtest-Acceptance.md:28 "a home piece and one companion"
- 11-Interface-Art-Audio-and-Cinematics.md:51 "two companion status cards"

Suggested fix: write the Mossfoot care chain as 2-3 real stages after S11/S12. Define the Beastkeeping introduction at a concrete R01 spot (the farm pen is natural). Either move the slice's companion gate to after S12, or give the first slice a labelled stand-in companion. Hide companion cards and the command bar until the first companion joins, matching Tyler's stance-bar default.

Question for Tyler: Should the player get a first companion before 40, for example Mossfoot around level 15-20?

---

## Minor

### 6. The 10-27 starter guide stays at the homestead, and the hints default is not set
Type: player-experience. Severity: minor.

What is wrong: the missing teach map itself is already planned (rebuild step 4, tyler-feedback item 1), so it is not a new hole. Three points are new. First, the 2026-10-27 decision puts the starter guide in a family member at the homestead, but nothing says who or what guides the player after MQ01 takes them through the gate. Field Notes is the only portable piece. Second, ch11 and ch38 never set the default for the global hints switch on a new character. Third, step 4 (guide) comes before step 6 (story and NPCs), but the teaching moments are story beats (OPEN01-OPEN17, Ketta, Dena), so the guide risks being designed in isolation. The ch12 vs ch44 fight order is not a conflict, and OPEN08 does not require the dodge ability.

Evidence:
- 32-Opening-Campaign-Continuity.md:68 "It does not send the player straight through a procession of tutorials."
- 44-Opening-Adventure-Build-Handoff.md:7 "The roadside encounter teaches targeting and reading an enemy."
- 11-Interface-Art-Audio-and-Cinematics.md:57 "One global hints switch hides unsolicited guidance" (no default)
- studio/DECISION-LOG.md 2026-10-27 "a family member at the homestead as the starter guide"
- docs/specs/rebuild/tyler-feedback.md "there needs to be a guide from the start, hints and stuff"

Suggested fix: write the step-4 teach map against the canon beat list OPEN01-OPEN17 plus OPN06: movement and camera in the house, interact and bags at the pack, the tree point at the level-2 popup, targeting at OPEN11, rest and graves after the first defeat, crafting at Ketta's bench, map and journal at the inn. Make the guide portable: the family guide hands over Field Notes and letters, then Bartle and Dena take over. Set hints ON by default.

Question for Tyler: After the gate, who keeps guiding: Field Notes in a family voice, Bartle, or a companion?

### 7. Canon asks for early glimpses of Eris watching the road, but none are written
Type: player-experience. Severity: minor.

What is wrong: the slow pace of levels 10-17 is a deliberate canon choice, and MQ03_01 already has the player notice Nell's empty place at the start. But ch32 relies on "earlier glimpses" of Eris before the meal, and nobody has written them. Eris (NPC203) has no ambient lines, dialogue states or placement before the meal. The journal also has no "unresolved question" entry for the empty place before MQ03_05. Without these the promised early hint may not land in the build.

Evidence:
- 32-Opening-Campaign-Continuity.md:106 "Earlier glimpses of her watching the road become personal now."
- 32-Opening-Campaign-Continuity.md:108 "This is the end of the leisurely lead-in"
- 08-Campaign-and-Side-Quests.md MQ03 "help Elda prepare the gathering and notice Nells unclaimed place"
- data/side_quests.csv S01, S03, S05, S07, S09, S11, S15, S26, S28, S29 all [10,17] town errands

Suggested fix: before the town-morning build, write 2-3 short ambient beats for Eris (watching the road, tending the return lamp), stopping after the rescue. Add a journal entry for "an unclaimed place" when MQ03_01 completes. Point players at the band's combat content (OPN06's undergrowth danger, S76, S77, D13, D01) from the MQ03 journal. No Tyler decision needed unless he wants to change the pace.

### 8. All seven peoples start at the same woodland homestead with no reason given, and later reveals have no origin-variant lines
Type: gap-missing. Severity: minor.

What is wrong: there is no contradiction; ch16 already gives each people its own knowledge, and ch24 shapes the household per people. Two small gaps remain. Canon gives no reason why, for example, a Dragonite or Fish-folk family lives on a woodland plot in R01. And there are no origin-variant lines for the later reveal beats: a Fish-folk player at the MQ09 descent, or a Dragonite or Asgardian player at the archive reveal around level 60. Ch24 covers only the homecoming.

Evidence:
- data/origins.csv all seven "Begin at the woodland family homestead in the opening region"
- 47-Fishfolk-Hidden-Lake-Cities.md:7 "Fish-folk know the city below; most travelers do not know"
- 50-Dragonite-Ridge-Homeland.md:7 "Present Dragonites descend from those transformed elves."
- 06-Peoples-NPCs-and-Dialogue.md:17 Asgardian "chose to travel with Salarn and settled here"

Suggested fix: add a short per-origin note: one line on why the family lives in R01, and what that player already knows. Add optional variant lines at OPEN16, the MQ09 descent and the archive reveal. This can be provisional authoring.

Question for Tyler: Should Fish-folk, Dragonite or Asgardian players already know some of their people's secrets, with different lines?

### 9. The family thread has no follow-up: "write when you reach town" has no mechanic, and the ch23 homecoming leaves the family out
Type: plot-hole. Severity: minor.

What is wrong: ch24 does plan a homecoming payoff (the origin contact notices the keepsake, with return-home lines per origin). But it is not wired into the rest. The ch23 Homecoming script stages only the town cast (Hal, Maren, Hesta, Jory, Pellow, Nell), so ch23 and ch24 disagree about who is there. The parent's "Write when you reach town" has no letter action at the inn and no reply. "Visit family" at 38-40 has no content. No optional family contact is placed between 10 and the finale.

Evidence:
- 44-Opening-Adventure-Build-Handoff.md:58 "Write when you reach town."
- 32-Opening-Campaign-Continuity.md:72 "Optional family contact later can acknowledge the frightening night"
- 32-Opening-Campaign-Continuity.md:162 "The player can stay longer, visit family"
- 23-Reveals-and-Finale-Script.md:149 Homecoming names Hal, Maren, Hesta, Jory, Pellow (no family)

Suggested fix: add a homestead or origin-contact beat to the ch23 Homecoming using the ch24 lines. Add an optional "letter home" at Dena's (OPEN17), with family replies at milestones (rescue, road reopened, level 40). Write a short return-home visit for after road_open. Keep all of it optional and reward-light.

Question for Tyler: Should the family come back (letters, a visit, the ending), or stay a one-time goodbye?

### 10. Quest money through level 20 is about 17 gold against a 30-gold first mount (numbers for OQ2)
Type: data-mismatch. Severity: minor.

What is wrong: this adds numbers to OQ2, not a new conflict. A player who finishes every quest before level 20 earns about 17 gold from quests (4.96 from MQ01-MQ03, about 11.7 from 26 side quests). The first mount costs 12 + 18 = 30 gold. Main-quest money through MQ07 totals 18.8 gold. Selling materials, boss silver and crew copper are not counted and need modelling; ch20 already asks for a three-route money test. The 100-gold class switch at 40 and the 40-gold plot are big savings goals by design, so they are not defects.

Evidence:
- 26-Travel-Services-and-Ownership.md:5 "for eighteen gold, after the twelve-gold license"
- 20-World-Activities-and-Pacing.md:49 "Main arc payment is `0.8 + 0.08 * arc ending level` gold"
- data/main_quests.csv reward_currency_copper MQ01-MQ07: 12000 ... 40000
- data/local_contracts.csv C01-C04 reward_silver 24, 28, 32, 36

Suggested fix: attach these figures to OQ2. Build a gold-by-level curve script next to the XP curve for the ch20 money routes. Options if short: cut the first mount to about 10-12 gold, make QRIDE01 pay, or raise side-quest silver. Target a first mount at about level 22-24 for a mixed player.

Question for Tyler: Around what level should a normal player afford the first mount: 20, 24, or about 30?

### 11. Agility needs about 600 repeats of one route to reach level 11
Type: player-experience. Severity: minor.

What is wrong: Agility has one route per ten-level band. A first clear pays 15 XP and repeats pay 25%. General skill XP to level 11 is 2,253, so reaching Agility 11 takes about 600 repeats of AGILITY01. Nothing else gives Agility XP in 1-40, and AGILITY01/02 share anchor P01. The wider "one activity per band" point applies to all 17 skills and is a known tuning risk canon itself says to measure; it is not a hidden conflict. Beastkeeping, Anima Tending and Relic Recovery do have field actions.

Evidence:
- data/agility_routes.csv AGILITY01 (level 1) and AGILITY02 (level 11) both anchor P01
- 20-World-Activities-and-Pacing.md:24 "then 25% for deliberate repeat practice"
- 26-Travel-Services-and-Ownership.md:11 "Ten optional Agility courses"
- 02-Skills-and-Progression.md:3 "Each ten-level family introduces a meaningful material or activity"

Suggested fix: add 2-4 short Agility routes or practice laps per band in R01/R02, or raise the repeat payout. Treat variety in the other skills as a playtest tuning item. Log the Agility maths as a new open question.

Question for Tyler: For Agility, more short routes per band, or a higher payout for repeats?

### 12. The starter tool kit is not pinned down: the data gives an axe only, the pilot uses axe and pick, and the free tool roll is missing from the data
Type: player-experience. Severity: minor.

What is wrong: opening_build_loadouts.csv gives every class only TOOL_01_AXE and a cooking kit. The rebuilt homestead start uses the pilot's axe and pick, and ch60 calls the pick a Veyrite loan. Ch13 promises "a free basic tool roll" at the first town, but no data file records it; vendor_stock lists every TOOL_01 at 50 copper. Ch20 has the first camp offer Foraging and Firemaking "through simple tools", with no shears or fire kit to back it. Bench access, Thaelun uses, reward feel and the level-1 axe are already covered elsewhere.

Evidence:
- data/opening_build_loadouts.csv OPEN_LOADOUT_CL01 TOOL_01_COOKING_KIT, TOOL_01_AXE only
- 60-Gathering-Tool-Belt-and-Input-Ownership.md:23 "The current pilot exposes Woodcutting/AXE and Mining/PICK"
- 20-World-Activities-and-Pacing.md:31 "The first camp offers Foraging, Firemaking and Cooking through simple tools"
- 13-Remaining-Systems-and-Content-Rules.md:25 "A free basic tool roll is available at the first town"

Suggested fix: add a data entry for the ch13 free tool roll and state that 50 copper is the repeat price. State which tools the family lends at the homestead (axe and pick at least, matching the pilot) and when they become owned. Give the homestead an immediate use for what is gathered (firewood for the camp meal, a small family-bench repair).

Question for Tyler: Which tools does the family pack: just an axe, or axe, pick, shears and fire kit?

### 13. No hub or waypoint in R02 for levels 14-38; Old Crown Ford is about 4 km from the watchtower
Type: player-experience. Severity: minor.

What is wrong: Lantern Depot (SET02) shares the D02 anchor but only gains rest space at MQ06/MQ07, and no chapter says when it joins the waypoint network. At candidate placements, Old Crown Ford is about 4.05 km from D02, 2.8 km from D01 and 2.4 km from D03 "Underford Cistern", whose quest says smugglers are "under the ford". The inn home return, the MQ04 runner rule and the ch20 travel metric soften this, and placements are provisional, so this is a layout note, not a story conflict.

Evidence:
- data/placements.csv P01 Old Crown Ford -1040,1260; D02 2920,2088; D01 1784,1416; D03 1344,1456
- 01-Game-Rules.md:29 "Discovered waypoints connect settled hubs for a modest fare"
- 32-Opening-Campaign-Continuity.md:537 S80 "Lawful cargo is traced to independent smugglers under the ford."
- 20-World-Activities-and-Pacing.md:51 "minutes spent traveling only to turn in a single objective"

Suggested fix: state when SET02 becomes a waypoint and bind point. Consider making Ketta's MQ04 outer camp a small bindable rest point from about level 18. Move D03's entrance under the Ford or name the ford it sits under. Time the walks in the rebuild route blockout (step 5).

Question for Tyler: Should a small safe camp with a waypoint sit near the watchtower from about level 18?

### 14. The new open farm could expose the World Tree before level 40
Type: decision-conflict. Severity: minor.

What is wrong: this is a build risk. Canon already requires player-height sightline tests so the Tree is not exposed early. Tyler's open farm adds open sky about 2.16 km from the R05 anchor and about 307 m below it, which puts the Tree about 8 degrees above the horizon. Canopy blocks that easily, but long open fields facing north-west could expose it. There is also a wording gap inside canon: ch32 says "hidden", while ch11 only forbids exposing the "full Tree".

Evidence:
- data/placements.csv R05 World Tree Canopy -1859.0, 293.24, -1220.0
- data/terrain_fit.json SITE_OPEN_HOME survey_xyz [-1496.0, -14.354, 904.0]
- 32-Opening-Campaign-Continuity.md:11 "Keep the World Tree hidden during the home, camp, first town arrival"
- docs/specs/rebuild/STEP1-REVIEW.md "pens with alien livestock, crop fields and gardens, barn"

Suggested fix: when laying out the farm, keep open fields off the north-west side or screen it with ridges or giant trees. Add the farm to the ch56 step-3 sightline survey, and automate a per-site sightline check if cheap.

Question for Tyler: Must the Tree stay fully hidden until 40, or are brief misty glimpses okay?

### 15. No optional farm moments defined before the gate, and livestock interaction contradicts the Velluun decision
Type: player-experience. Severity: minor.

What is wrong: the homestead beat is short by design and already has optional gathering, optional cooking and bench recipes, and click-to-gather. But nothing defines optional, non-gating farm moments that use the costly farm dressing and teach starter systems. One small new tension: OQ42 says livestock are "not interactable unless a quest uses them", while the Velluun decision says its fleece is sheared. Nothing says whether the player can shear one or how.

Evidence:
- 32-Opening-Campaign-Continuity.md:62 "without implying a mandatory farming or maintenance simulation"
- 32-Opening-Campaign-Continuity.md:66 "Packing and breakfast do not become compulsory ingredient chores."
- OPEN-QUESTIONS.md 42 "living scenery and not interactable unless a quest uses them"
- studio/DECISION-LOG.md 2026-10-27 Velluun "Its fleece is sheared (Velluun Fleece)"

Suggested fix: fold 2-3 optional farm moments into step 4, all through the family guide: shear a Velluun (a Beastkeeping intro), chop firewood for the trip, and the existing cooking and bench recipes. None gates departure. Add a note to OQ42 instead of a new question.

Question for Tyler: Should the farm have a few optional goodbye tasks that teach the controls?

### 16. The level-1 HUD shows far more than a level-1 character has
Type: player-experience. Severity: minor.

What is wrong: ch38 and ch11 install 12+12 action bars, a stance bar, a six-slot pet bar, two companion cards and three skill trackers. A level-1 Warrior owns one ability. Coverage is scattered: the stance bar is hidden until learned (2026-10-27), the empty second bar is a pending round-2 council question, and the round-2 mockups leave out the pet bar and companion cards only as notes. Nothing covers skill trackers at level 1. The pet bar also conflicts: scout-maps.json says show unavailable commands, while the mockups hide it.

Evidence:
- 38-HUD-Menus-and-Interaction-Design.md:9 "twelve-slot main bar, twelve-slot second bar, four-slot stance bar"
- 11-Interface-Art-Audio-and-Cinematics.md:51 "the default layout suggests three"
- data/class_level_book.csv CL01_LEVEL_001 signature_ids ["CL01_A01"]
- studio/DECISION-LOG.md 2026-10-27 "the stance bar hidden until a stance is learned"

Suggested fix: when Tyler answers the round-2 question, log one progressive-reveal default in DECISION-LOG: second bar once something is placed on it; pet bar and companion cards with the first companion; trackers on the first gather or pin; capacities and bindings unchanged. Settle hidden versus visibly unavailable for the pet bar. No separate Tyler question needed.

### 17. Canon never states plainly whether applied class-tree points can be reset for free
Type: gap-missing. Severity: minor.

What is wrong: ch01 covers only the paid switch to a new class at an R03 trainer. Ch38's tree editor applies a "complete allocation" and says there is no invented respec price, which implies free same-class reallocation. But canon never says whether applied ranks can be removed, or when and where. The 2026-10-16 mechanics inventory still lists respec freedom as open.

Evidence:
- 01-Game-Rules.md:19 "Switching at a specialist city trainer ... refunds every point"
- 38-HUD-Menus-and-Interaction-Design.md:29 "Any ordinary tree-reallocation fee not already specified remains absent"
- data/class_trainers.csv TRAINER01-07 location R03

Suggested fix: state in ch01/ch38 that a same-class rebuild is free out of combat, and keep the fee only for switching class.

Question for Tyler: Can players reset their own class tree for free out of combat?

### 18. The wild Ruvashi cousin has no record, and Tharuun on the farm needs one line of story
Type: decision-conflict. Severity: minor.

What is wrong: the tame-versus-wild Ruvashi split is not a conflict. Canon has Mossfoot as a garden-raised Ruvashi, and Tyler's 2026-10-27 decisions add "bigger, shaggier wild cousins". But the wild cousin has no name, creature row or look spec, and OPEN11, D13 and habitat_plan all still point at plain CR001. Tharuun as the farm work animal fits its "calm around wagons" description, but it is a 60-gold Champion-rank mount, so the player may wonder why they cannot ride the family's beast.

Evidence:
- studio/DECISION-LOG.md 2026-10-27 "farm animals = tame Ruvashi (canon CR001..." and Tharuun
- data/opening_build_encounters.csv OPEN_ENCOUNTER_SCAVENGERS species CR001
- data/mounts.csv MOUNT01 Tharuun price_gold 60; MOUNT08 Varushi 18
- 13-Remaining-Systems-and-Content-Rules.md:47 "Champion offers that culture's mount for sixty gold"

Suggested fix: write a CR001 wild-variant record (larger, shaggier, different colour, optional own name) and point OPEN11, D13 and the habitats at it. Add one line explaining that the family's Tharuun is a work beast, not a riding mount.

Question for Tyler: Should the wild cousin get its own on-screen name, different from the tame Ruvashi?

### 19. D13's guaranteed woodland-weapon drop suits only 2 of 7 classes
Type: decision-conflict. Severity: minor.

What is wrong: the provisional, agent-written D13 rule promises a class-matched woodland weapon on first clear. Only the Ninja fits cleanly (twin blades). The Warrior fits only if the battle-axe counts as a greatblade-family form; canon lists no axe. For the other five classes the clause "the one their weapon forms allow" resolves to nothing. Canon's own first-clear equipment choice (ch01) still applies, so no class loses its canon reward. The spec says to log the rule in OPEN-QUESTIONS, but it is not there.

Evidence:
- docs/specs/build-1-40/tyler-woodland-weapons.md "The first clear guarantees one of the two, matched to the player's class"
- 13-Remaining-Systems-and-Content-Rules.md:29 "Warrior uses swords, greatblades, glaives, hammers and shields"

Suggested fix: reword the guarantee as "Warrior and Ninja only; other classes get the canon first-clear choice". Log the axe form and the drop rule in OPEN-QUESTIONS as provisional.

Question for Tyler: Is the woodland battle-axe a Warrior greatblade-type weapon?

### 20. Tervuun's level, band and region disagree, and all wilderness bosses use 8x health against ch09's 10x
Type: data-mismatch. Severity: minor.

What is wrong: Tervuun (CR021) is level 30 in creatures.csv, but the newest source and placements.csv put the W01 hunt at 18-25. W01 sits in R01 (band 1-17), while S79/MQ04 "Warning Stones" are R02 at 17-24. Other bosses drift the same way (W04 60 vs 48-56, W05 60 vs 56-64, W08 80 vs 72-82). All ten wilderness-boss rows use 8x health and 1.2x attack; ch09 says 10x and 1.3x. The hunt is return-when-ready by design, so this is data cleanup, not a fairness hole.

Evidence:
- data/creatures.csv CR021 Tervuun R01 level 30 health_multiplier 8
- data/placements.csv W01 Tervuun level [18, 25] region R01
- data/side_quests.csv S79 region R02 levels [17, 24]
- sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md:65 "Glimpse around 8-12; hunt around 18-25"

Suggested fix: make placement bands the source and set each boss level to its band top (Tervuun 25). Settle 8x/1.2 against 10x/1.3 in one place. Put the W01 hunt in R02 near the warning stones, keeping the R01 glimpse as a separate sighting point. No Tyler decision needed.

### 21. Old Crown Ford's block plan has no bank or practice space, and the stable and supply counter are unassigned
Type: gap-missing. Severity: minor.

What is wrong: SET01 has nine blocks. None holds the bank ch13 requires at every settled hub, or the practice "simple introduction" ch13 places in the Ford. Sella's field supplies most likely sit in the "River store" block. Nalo's public stable (the level-20 riding quest) is placed only at region level and could be the "Keeper shelter" block or a separate site.

Evidence:
- data/settlement_blocks.csv SET01_BLOCK01-09 (no bank or practice yard)
- data/vendors.csv VENDOR01 Sella Reed R01; VENDOR26 Nalo's public stable R01
- 13-Remaining-Systems-and-Content-Rules.md:39 "Each settled hub has food/field supplies, material exchange, public stations, bank"
- 13-Remaining-Systems-and-Content-Rules.md:17 "A simple introduction is available before forty in Old Crown Ford"

Suggested fix: before the step-5 town blockout, add a bank counter (in Elda's civic room or the River store) and a small practice corner. Tag which blocks host VENDOR01 and VENDOR26, and place Nalo's stable at the Keeper shelter or its own site. No Tyler decision needed.

### 22. Field Notes and the Adventure Guide overlap on creature knowledge
Type: decision-conflict. Severity: minor.

What is wrong: Tyler's 2026-10-27 decision adds Field Notes, which fills in as you examine or gather. Canon already has an Adventure Guide holding "learned monster information", with pages built from creatures.csv. Nothing says whether examined creatures go into Field Notes, the Guide or both. The ch11 journal "discoveries" category tracks quests and is not a third book. HUD councils already asked where Field Notes goes; the scope split is the new gap.

Evidence:
- studio/DECISION-LOG.md 2026-10-27 "Adds Field Notes (a book that fills in as you examine or gather)"
- 41-Combat-Challenge-and-Monster-Hunts.md:38 "Adventure Guide for learned monster information"
- 11-Interface-Art-Audio-and-Cinematics.md:57 "separates main chapters, personal adventures, local work and discoveries"

Suggested fix: set a provisional rule. Field Notes holds plants, materials, ore and wildlife you examine or gather. The Adventure Guide keeps hostile creatures, dungeons and journeys. Each links to the other's entries. Add it to ch38's screen list as PROVISIONAL and fold it into the open Field Notes placement question. No separate Tyler decision needed.

---

## Coverage note

Read in full: canon chapters 01, 02, 20, 32 (all 549 lines, including the S01-S80 side details), 41, 43, 44 (lines 1-120), 60, 13 (main body), 38 (lines 1-75), 11 (lines 1-80); the riding sections of 26 and 42; 17; 12; 49; the ch23 Homecoming section; the ch47 opening; the ch50 origin section; OPEN-QUESTIONS.md, studio/DECISION-LOG.md, all four docs/specs/rebuild/*.md files, and docs/specs/build-1-40/tyler-woodland-weapons.md.

Skimmed or partial: ch00, ch08 (MQ01-MQ11 cards), ch36 (first half), ch55 (state, beats, Warrior and staging tables), ch29 (opening), ch24, ch15 and ch30 (grep only).

Data queried with scripts: main_quests, main_quest_stages, side_quests, xp_curves, local_contracts, creatures, habitat_plan, world_level_policy, dungeons, placements, settlements, settlement_blocks, class_abilities, class_level_book, class_trainers, companions, companion_acquisition_rules, recipes, skill_band_contracts, agility_routes, station_contracts, opening_build_loadouts, opening_build_encounters, opening_build_sites, vendor_stock, vendors, licenses, mounts, mount_acquisition_rules, riding_quests, origins, terrain_fit (home site), ui_screens and ui_acceptance_cases (grep).

The XP, gold and distance figures are calculated from canon data (main-story-only level path, per-band XP gap, gold by level, straight-line distances). None of it has been playtested.

Not reviewed: chapters 03-07, 09-10, 14, 16, 18-19, 21-22, 25, 27-28, 31, 33-35, 37, 39-40, 45-48, 51-54, 56-59, most sources/ decision files, and levels past 40 except where a 1-40 thread needs a payoff (the family homecoming). No canon files were edited.
