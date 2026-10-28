# Canon audit: x-timeline (levels 1-100 cross-check)

Area: timeline across the whole campaign. This covers when each quest, person, place, reward and reveal turns up, and whether those times agree.
Date: 2026-10-28. Read-only audit. No canon files were edited.
Canon rule used: `docs/review/full-game-design/` chapters 00-60, `sources/` dated 2026-10-16 or later, and `data/`. Inside canon, the newest dated Tyler decision wins. History files are not counted as conflicts.
Each finding below passed a second check. Where that check found a claim overstated, the finding has been narrowed and the correction is noted.

Order: 3 major, then 16 minor.

---

## Major

### 1. S25 (levels 1-5) is offered by Bartle, but the player first meets Bartle in MQ02

Type: plot hole. Severity: major. Inside the 1-40 build.

What is wrong:
The data makes Bartle (NPC001) the giver of S25, the first side quest in the game (levels 1-5). The player does not meet Bartle until MQ02_01, around levels 5-10. The quest runner reads side_quests.csv, side_conversations.csv and the ch15 offer line, so as written, a stranger who is not there yet would offer this quest.
Canon also disagrees about when S25 happens. Ch32 and opening_side_details.csv say "Before the first clash". The 2026-10-16 source Opening-Quest-Order-and-Side-Stories.md says "After reaching safety", which means the dawn after the clash. That source is the newest dated Tyler file, so its timing should win and the data is stale. The giver is wrong under either timing, because Bartle has not been met yet in both cases.
The 2026-10-16 source also describes S25 as a rise the player finds alone, with no giver. Every objective starts with "Notice a visible detour".

Evidence:
- data/side_quests.csv row S25: giver NPC001, levels [1, 5].
- data/npcs.csv NPC001: "Merchant and recurring road friend".
- data/side_conversations.csv DIA_S25, NPC001: "There is an old camp above the mist."
- data/opening_side_details.csv DETAIL_S25: "Before the first clash".
- 32-Opening-Campaign-Continuity.md:68: "inspect an earlier campsite above the mist through S25".
- data/main_quest_stages.csv MQ02_01: "Find Bartle holding a frightened pack animal".

Suggested fix:
Make S25 self-started, with no giver and no offer dialogue. Clear the giver in side_quests.csv. In side_conversations.csv DIA_S25 and the ch15 S25 offer, remove the line or turn it into the player's own thought. Change the timing in opening_side_details.csv and ch32:433 to "after reaching safety". Update quest_placement_bindings in the same change. The return line ("Someone else slept there...") can stay as a thought. Rebuild step 5 should apply this before S25 goes into the quest runner.

Needs Tyler: no. The newest source already settles it.

### 2. The kingdom war that starts the whole crisis is invisible from level 1 to 59

Type: missing content. Severity: major.

What is wrong:
Canon says the war is already under way on the first night of play: a seizure attempt, a killing, troops and seized goods. Ch16:37 says this organized conflict is what stirs the soul halves. Yet MQ01-MQ10 never mention fighting, troops, seizures or refugees. The only war reference before 60 is an old memorial in MQ09. The first sign comes in MQ11 at level 60 ("notice seizures and displacement"), and that is also when the reveal table says the player learns "renewed warfare matters". So the reveal explains a war the player has never seen.
The details of the first death are also unset: who died, where, and what the instrument is called.

Evidence:
- sources/2026-10-16-World-Timeline.md: "an Asgardian house's armed seizure attempt, a death, and sanctioned reprisals".
- 16-Lore-Continuity-and-Knowledge.md:37: "This organized conflict stirs the soul halves".
- data/main_quest_stages.csv MQ11_01: "notice seizures and displacement".
- data/ambient_exchanges.csv AMB01-AMB14: no war, seizure or instrument line.
- sources/2026-10-16-World-Timeline.md:36: "Exact names, instrument, place, and timing remain open."

Two corrections to the first draft of this finding:
- Breon cannot set up the war before 60. S41 The Deserter's Letter runs at levels 61-65, after MQ11 has started.
- Tessa's S19 (levels 17-24) is kept non-political on purpose. Its note says "avoid another political crisis inside a modest errand". At most it can carry one line of travel news.
Canon also wants news to reach people unevenly ("News moved unevenly"; "not one continuous battlefield"). So the fix is light ambient seeding, not a war storyline in levels 1-40.

Suggested fix:
- Levels 1-40: a few travellers' news lines at Dena's inn and Old Crown Ford. One line about disrupted routes in S19. Guild notices mentioning armed escorts or detained messengers.
- Levels 40-59: Confluence ambient lines about displaced people. Asgardian travellers' accounts and disputes, as Story-Levels-Forty-to-Eighty.md:256 already asks. Elven warnings about renewed war (World-History:577) shown in the MQ10 tree-city exhibits.
- Before MQ14 is written: name the first victim, the place and the instrument.

Question for Tyler: Who died in the instrument seizure and where, and how much war news should the player hear before 60?

### 3. Eight of the nine companions have no way to be acquired, and the "first Beastkeeping introduction" is never defined

Type: missing content. Severity: major.

What is wrong:
Two companions at once is a core rule ("Two companions may accompany a player", ch01). Yet only Lilt has an authored acquisition chain (DISC_LILT, gated on MQ12, around level 65-70). Mossfoot, Tessik, Pip of the Landing, Ashshell, Glasswing, Mira Venn, Tovren and Selli each have only a one-line note in ch07 and companions.csv. None of them has a quest ID, giver, stage or level.
companion_acquisition_rules.csv makes common helpers eligible "after the first Beastkeeping introduction", but no chapter or data file says what that event is. Mossfoot is the R01 starter helper, and its note ties it to S12's garden story. But S12 says "no automatic pet reward" and has no follow-up. So the 1-40 build has no first-companion moment.
Correction: the claimed Lilt mismatch is not real. Ch19 puts the bounded network work at 65-70, which is MQ12, so companions.csv and DISC_LILT agree.

Evidence:
- data/companion_acquisition_rules.csv COMP_RULE_COMMON: "after the first Beastkeeping introduction".
- data/companion_acquisition_rules.csv COMP_RULE_TALKING: "Their named consent/service story".
- data/companions.csv COMP06 Mira Venn: "shares a temporary contract after the basin is secure".
- data/special_discoveries.csv DISC_LILT: gate MQ12.
- 24 (Nalo Fen line 65) covers breeding adults, not a first companion.

Suggested fix:
Name the Beastkeeping introduction, for example a Nalo Fen care task in R01 around level 15-20 that also gives Mossfoot after S12. Then write eight short chains, each with a level, region, giver and prerequisite. Examples: Mossfoot about 20 after S12, Mira after MQ08 about 45, Tovren after MQ14 about 79. Only Mossfoot (and maybe one other) falls inside the 1-40 build.

Needs Tyler: no for the structure. He may want to choose which companions show up before 40.

---

## Minor

### 4. The level-60 reveal (Salarn is the dragon and demon) is written into the peoples' origin text

Type: contradiction. Severity: minor.

What is wrong:
The ch06 peoples table and data/peoples.csv/json write the archive truth straight into each people's origin. Dragonites come from "Salarn's dragon manifestation", orcs from "the demon release", and Asgardians settled "before the splitting". Ch16:45 says Dragonites and orcs "know their own ancestry", but never says whether that ancestry includes Salarn. Ch16:43 keeps public history vague, and ch12:23 bans any reveal before 60.
Canon never says what a Dragonite or orc community, or player character, believes before the archive. If this origin text is shown at character creation, it spoils the reveal. Canon does not say whether it is shown; the first draft assumed it was.
Corrections: Vesk's "ancestor" line in S57 and the MQ13 lines come after 60, so they spoil nothing. Sirin's memorial is already covered (ch32:357 "No dragon identity reveal").

Evidence:
- 06-Peoples-NPCs-and-Dialogue.md:15: "transformed by the release around Salarn's dragon manifestation."
- data/peoples.csv PEOPLE05 and PEOPLE06 origins name Salarn's dragon and the demon release.
- 16-Lore-Continuity-and-Knowledge.md:45: "Dragonites and orcs know their own ancestry".
- 16-Lore-Continuity-and-Knowledge.md:43: "Traditions disagree about the two great creatures."
- 32-Opening-Campaign-Continuity.md:13: "No one here identifies the dragon and demon as Salarn."

Suggested fix:
Write a public origin line for each people that does not name Salarn or the splitting, and keep the full truth in the design record. Decide what each people believes in public. For example, Dragonites know a great dragon's release changed their elven forebears and revere it, but do not know it holds Salarn. Add origin-aware player lines at the MQ01 clash and at MQ10_06.

Question for Tyler: Before 60, do Dragonites and orcs know the dragon and demon are Salarn, or only that they changed their ancestors?

### 5. Following only the story leaves players under the level band after 40, with no side content in the rescue or the finale

Type: build plan. Severity: minor.

What is wrong:
Main-quest XP pays 65% of each band, by design (ch20:47). The other 35% is meant to come from fights and side work, at about 12 equal-level fights per level. Counting main-quest XP alone, a player ends at about 87. The real gaps are smaller than that headline:
- No side quest starts in the 24-30 band (the MQ05 rescue) or in 97-99 (the finale, where side invitations are banned). Only story and route fights can fill those stretches, and canon gives no per-encounter XP for MQ05 or MQ20.
- MQ07's floor at 40 is the only catch-up. Every rate is untested, so after 40 nothing corrects drift.
- MQ01's six stage rewards add up to 774 XP, which is level 3. The band ends at 5, but MQ01_03 promises "without an XP grind".
- A story-only player may still be under 90 or 95 at the finale and miss those class abilities. Story scaling keeps the finale winnable.
Corrections: the "10-13 levels under" headline counts zero combat XP, so it is overstated. Ch20:51 already orders a route test, and ch32:128 bans new level gates, so a low level does not block the rescue or the finale.

Evidence:
- 20-World-Activities-and-Pacing.md:47: "Main arc XP budgets 65% of its recommended interval".
- data/main_quests.csv: only MQ07 has completion_level_floor (40).
- data/side_quests.csv: no quest starts at 24-30 or 97-99.
- 23-Reveals-and-Finale-Script.md:109: "No side invitation interrupts an escaped-god emergency."
- data/class_abilities.csv: 7 abilities unlock at 90 and 7 at 95.
- data/main_quest_stages.csv MQ01_03: "modest local hunt ... without an XP grind".

Suggested fix:
When the ch20:51 route test runs, measure the real XP that story fights give. Then either add catch-up floors at chapter ends (for example 60 after MQ10, 80 after MQ15, 97 after MQ19), or raise the main-quest share in bands that have no side quests. For the 1-40 build now, set MQ01's band to 1-3 and MQ02's to about 3-8, or raise MQ01's stage rewards.

Question for Tyler: Should every chapter end top players up like MQ07 does at 40, or should players fill about 35% with fights and side work?

### 6. Mount upgrades cost about 270 gold by level 65, but quests up to 65 pay about 85 gold

Type: data mismatch. Severity: minor. Outside the 1-40 build except for the level-20 costs.

What is wrong:
Mount and licence costs up to 65 come to about 270 gold: Basic Riding 12 and Varushi 18 at 20, Advanced Handling 80 at 45, Safe Flight 100 and Eshavorn 60 at 65. One-time quest income up to 65 is about 85 gold (39.7 from main quests, 45.8 from side quests). Canon also lists repeatable contracts (24-68 silver), copper from armed crews, boss silver and selling goods, but none of these is budgeted. Covering the gap with contracts would take about 300 or more of them.
All of these prices are marked as draft test prices, and ch20:51 already asks for a three-route economy test. So this is a missing income budget, not a settled conflict. OQ 2 asks only about the first mount.

Evidence:
- data/licenses.csv: LICENSE_GROUND 12, LICENSE_ADVANCED 80, LICENSE_FLIGHT 100 gold; "Draft test price".
- 26-Travel-Services-and-Ownership.md:7: "Advanced Handling at forty-five costs eighty gold."
- 20-World-Activities-and-Pacing.md:49: "Main arc payment is 0.8 + 0.08 * arc ending level gold".
- data/main_quests.csv MQ01-MQ11 reward_currency_copper total 396,800 (39.68 gold).

Suggested fix:
Widen OQ 2 to cover the 45 and 65 milestones. Either scale prices to quest income (for example about 5, 20 and 50 gold), or set the trade and gathering income expected in each band and test it in the three ch20 economy routes.

Question for Tyler: Should the 45 and 65 riding upgrades be affordable from quest income alone, or need trading and gathering?

### 7. Some places carry the wrong region tag: the map tag disagrees with the story region

Type: data mismatch. Severity: minor.

What is wrong:
In placements.csv, the region tag seems to follow the nearest region anchor on the map, not the story region. Examples:
- D04 Steamcut [42,45] is tagged R07 (band 65-70), but S81 and MQ08 put it in R03.
- D12 Ashen Spillway is tagged R11, but MQ18_02 (R09) clears it.
- P10 Western Fragment Arena is tagged R05, but MQ17 is in R08.
- W08 Vaelkir is tagged R05, but CR015 says R08.
- W03 Osvarek is tagged R07, but CR023 says R03.
geography_resolution.csv already keeps surface_region and story_region apart, but only for D07.
Corrections: quests that come back to a region at a higher level are planned revisits and do not break world_level_policy. That covers MQ11 and MQ15 in R03, S73-S75 at 100, R01 side quests, and the 5-40 service band at Old Crown Ford. The "64 rows" count was not reproduced.

Evidence:
- data/placements.csv: D04 Steamcut Caverns [42, 45] region R07; LEVELS_R07 band [65, 70].
- data/placements.csv: D12 Ashen Spillway region R11; MQ18_02 "Clear the Ashen Spillway barricade".
- data/creatures.csv: CR015 Vaelkir R08, but its placement W08 is R05.
- data/world_level_policy.csv: "Higher-level marked territories have their own advertised level".

Suggested fix:
Add story_region rows to geography_resolution.csv (or a story_region column in placements) for D04, D12, P10, W03 and W08. Optionally add a site or region column to main_quest_stages so the tracker shows where each stage happens.

Needs Tyler: no.

### 8. A level 61-65 dungeon entrance sits inside the levels 14-40 uplands, about 80 m from the watchtower rescue

Type: player experience. Severity: minor. Touches the 1-40 build.

What is wrong:
R06, the Foreign Quarter and Cradle (levels 60-65), shares a border with R02, the Lantern Uplands (14-40), at about x=3072. The R06 anchor and the D11 Children's Forge entrance are about 220 m from D02, the Watchtower Lower Halls (24-31). That is a neighbouring region, not a mistake. The 2026-10-16 Mother-Sentinel review already says the lair placement is not settled and that no move is authorized.
The concrete problem: D16 Severed Service Conduit (61-65) is tagged R06 but its position, (2840, 2100), falls inside R02 cell CELL_77, about 80 m from D02. That conflicts with GEO_FOREIGN_APPROACH, which describes D16 as a spur off the R06 platform.
Corrections: D07 and W06 sitting far out in R01 is deliberate (a remote transit approach, gated after MQ11). MQ05 deliberately has "no newly activated gateway".

Evidence:
- data/placements.csv: D02 Watchtower Lower Halls at 2920, 2088 [24, 31].
- data/placements.csv: D11 Childrens Forge at 3098, 2220 [80, 84]; D16 at 2840, 2100 [61, 65].
- data/surface_coverage.csv: CELL_67/77 are R02, CELL_68/78 are R06.
- sources/2026-10-16-Mother-Sentinel-Continuity-Review.md section 6: "Lair placement is not settled by this review."
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md: "whole 1-40 route roughed out at canon positions".

Suggested fix:
Move D16's surface entrance east into R06, or make it underground only. When the Lantern Uplands are roughed out, either leave the R06 edge and the D11 and D16 entrances out of the build, or show them as labelled, locked, high-level stand-ins. Optionally use the watchtower survey lantern (ch19:41) as deliberate foreshadowing.

Question for Tyler: Should Mother's cradle stay beside the level 24-31 watchtower, or move away from the starting uplands?

### 9. Side quests that depend on main-story events have no story flag in data after level 40

Type: build plan. Severity: minor. Future work, not a live bug.

What is wrong:
side_quests.csv has no machine-readable column for main-story requirements. For the opening quests this is already handled. The v4.3 stage_scripts_side.json gates S22, S23, S24, S30 and S80 on road_open and crew_rescued, and opening_side_details.csv has a "window" column. Quests past 40 have no equivalent. For S32 and S81 (after the outlet works), S36 (after district safety), S53 and S67 (after evacuation) and S73-S75 (after victory), the story timing exists only in stage text. S73-S75 are gated only by the [100,100] level band, and the level bands are not hard gates.
Corrections: the 1-40 runner does not offer quests at the wrong time. S70-S72 and S93 do not need to expire (S93 turns into postwar relief).

Evidence:
- data/side_quests.csv S73: prerequisite empty, levels [100, 100], stage "Return after victory".
- 08-Campaign-and-Side-Quests.md:1013: "the level bands are pacing targets, not hard road gates".
- 32-Opening-Campaign-Continuity.md:415 S23: "When: After crew_rescued."

Suggested fix:
When the 41-100 stage scripts are written, add a requires_flags column (for example S73 requires MQ20_complete), or extend the opening_side_details "window" pattern to every side quest.

Needs Tyler: no.

### 10. After the first day the family drops out of the story, and the finale homecoming does not visit them

Type: missing content. Severity: minor. Touches the 1-40 build.

What is wrong:
MQ01 makes the family the emotional start. A parent asks for a letter once the player reaches town, and ch32:9 says the family stays "available for later contact". No quest, stage or dialogue ever sends that letter. Ch32:104 lists "letters" among the town errands but never ties them to the parent's request. The only return home is a passing "visit family" option at ch32:162, around 38-40, and nothing is written for it. MQ20_06 promises "a real homecoming", but ch23 names only Hal, Maren, Hesta, Jory, Pellow and Nell. The family and the homestead are left out, even though the 2026-10-27 rebuild puts a lot of weight on the homestead farm.

Evidence:
- data/main_conversations.csv DIA_MQ01: "Write when you reach town, and come back with a story."
- 32-Opening-Campaign-Continuity.md:9: "The family remains alive and available for later contact."
- 23-Reveals-and-Finale-Script.md:149: the homecoming names Hal, Maren, Hesta, Jory, Pellow and Nell.
- data/main_quest_stages.csv MQ20_06: "then return for a real homecoming".

Suggested fix:
Add a letter-home moment at Dena's inn or the Old Crown Ford post (levels 5-10). Write a short homestead scene for the ch32:162 visit, using the chosen origin's family. Optionally add one or two letters later (after MQ07 and MQ15) and a family stop in the MQ20 homecoming.

Question for Tyler: Should the family come back during the campaign (letters, visits) and at the final homecoming?

### 11. The homeland reveals have no lines for players who are natives of those homelands

Type: player experience. Severity: minor.

What is wrong:
All seven origins start at the same R01 woodland homestead. Canon already sets the rule: native characters know their homeland, and the reveals stay but give them familiarity dialogue (Story-Levels-Forty-to-Eighty.md:76 and :224, Story-Draft-Locks.md:236, First-City-and-Guild-Investigation.md:60, ch05:31). The gap is in the content itself. The reveal stages are written only from an outsider's view, and no chapter or data field supplies the lines for each origin.

Evidence:
- data/origins.csv: all seven rows read "Woodland family homestead ... fit presentation to selected people", camp R01.
- data/main_quest_stages.csv MQ09_06: "the stilt town was only the visible part of the homeland."
- data/main_quest_stages.csv MQ14_01: "enjoy the long-awaited capital".
- sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:76: "a fish-folk player receives acknowledgment of familiarity".

Suggested fix:
Add an origin-conditional line or flag to each homeland reveal stage (MQ09, MQ10, MQ12, MQ13 and MQ14), following the existing rule.

Needs Tyler: no. Canon already settles the framing.

### 12. The dragon, demon and Ashkarath fights have no combat data, but every lesser boss does

Type: missing content. Severity: minor. Deferred (levels 84-100).

What is wrong:
No data row covers the MQ17 dragon fragment, the MQ18 demon fragment or the MQ20 Ashkarath fight. creatures.csv, creature_attacks.csv and special_encounter_actors.csv have nothing for them, and P10, P11 and P12 have no arena rooms. The fights exist only as prose (ch23, ch54 POWER08, SC10-SC14). The optional Orvath has a full 92 x 70 m arena by comparison.
Corrections: the MQ01 escape already has OPEN_ENCOUNTER_CLASH and SC01, so it only needs animated set pieces (BETA06, OQ 4). These fights are past level 40, which rule 7 reserves for Tyler.

Evidence:
- data/creatures.csv CR001-CR025: no dragon fragment, demon fragment or Ashkarath.
- data/special_encounter_actors.csv: only ENEMY_SMUGGLER_LIEUTENANT and ENEMY_FAILED_ASSEMBLY.
- 23-Reveals-and-Finale-Script.md:75: "labels the primary progress Chaos Hold".
- 18-Dungeon-Rooms-and-Attack-Timelines.md:161: Orvath's arena is 92 x 70 m.

Suggested fix:
When the 41-100 content opens, add actor rows, attack rows and arena rooms for SALARN_DRAGON_FRAGMENT, SALARN_DEMON_FRAGMENT and ASHKARATH. Each needs Chaos Hold windows, restraint and carrier phases, and checkpoints. Ashkarath also needs the opening that allies hold and the player's killing strike. Link them to the OQ 4 source files.

Needs Tyler: no, but it waits on his release of 41-100.

### 13. The optional hoard dragon moved from "below the dwarves" to the Dragonite west

Type: contradiction. Severity: minor. Deferred (70-78).

What is wrong:
The 2026-10-16 locks put the hoard dragon (Orvath, CR016) "below the dwarves". Yet D09 Hoard Below and S57 sit in R08 Western Scars, the Dragonite homeland, at 70-78, with the Dragonite Vesk as giver. R08 in that same band is also where MQ13_02 shows Salarn's dragon. No newer decision settles this and no open question logs it. The risk of mixing Orvath up with Salarn is low, because Orvath is named and labelled "unrelated to Salarn". The real problem is the broken lock and a "dwarven" dragon living in the Dragonite homeland.

Evidence:
- sources/2026-10-16-Story-Draft-Locks.md:246: "The optional hoard dragon below the dwarves is a separate being".
- sources/2026-10-16-World-Timeline.md:61: "The dwarven hoard dragon is a separate being."
- data/placements.csv D09 Hoard Below: -3420, -620 [70, 78], region R08.
- data/side_quests.csv S57: R08, giver NPC024, [70, 78].

Suggested fix:
Option a: move D09 and S57 under the East Range (R07, about 65-75) with a dwarven giver such as Brannoch. Option b: keep them in R08 and update the lock wording. Option c: keep R08 but gate S57 until after MQ13_02. Log the choice in OPEN-QUESTIONS.

Question for Tyler: Is the hoard dragon under the dwarven mountains or in the Dragonite west?

### 14. Jory moves to the R03 hub with no setup, although canon asks for one

Type: missing content. Severity: minor.

What is wrong:
Canon says Jory's move from Old Crown Ford (R01) to the R03 hub must be set up before MQ11 (60-65), through letters or an earlier visit. No stage, side quest, scene or ambient line in MQ07-MQ10 does this. Jory then gives MQ11, S43 and S85 in R03 out of nowhere. Elda's later work in R03 and R11 (MQ15, S44, S62, S71) also has no scene showing her travel, but her delegate role explains it, so it needs only a light touch.
Corrections: Ketta, Bartle and Brannoch already have reasons in their roles. A general NPC presence table is a tool idea, not a canon gap. OQ 39 does not cover Jory's move.

Evidence:
- data/npcs.csv NPC002 Jory Fen: region R01. data/main_quests.csv MQ11: giver NPC002, region R03.
- sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:146: "Letters or an earlier visit can establish the move before the incident".

Suggested fix:
Add one setup moment for Jory between MQ07 and MQ11, such as a letter or a sighting in R03 tied to the waystation route. Optionally add one line placing Elda as the town delegate when MQ11 or MQ15 opens.

Needs Tyler: no.

### 15. Underford Cistern's entrance is nowhere near the ford it is named after

Type: data mismatch. Severity: minor. Inside the 1-40 build.

What is wrong:
Both the name and the S80/ch32 story text ("smugglers under the ford") point to a place beneath Old Crown Ford (P01, R01, at -1040, 1260). The candidate entrance for D03 is in R02 at (1344, 1456), about 2.4 km away, and nothing there is a ford, river or dock. Both coordinates are marked "designer candidate", and the source says exact coordinates are still open.
Correction: the waystation "cistern" in ch32:21 is D02's own refuge cistern. It is a separate space and does not conflict.

Evidence:
- 32-Opening-Campaign-Continuity.md:23: "nor the smugglers under the ford".
- data/placements.csv D03 Underford Cistern: 1344, 1456, region R02.
- data/placements.csv P01 Old Crown Ford: -1040, 1260.

Suggested fix:
Settle this when D03 gets its final position in the 1-40 build. Either put the entrance, or a dock-side approach, at a river crossing near Old Crown Ford, or give the R02 site its own ford or dock so "Underford" still fits. Optionally label D02's space "the refuge cistern" so the word does not overlap.

Needs Tyler: no.

### 16. Dena's S26 (levels 5-17) mentions Tobin, the Confluence barkeep the player meets at 40

Type: contradiction. Severity: minor. Inside the 1-40 build.

What is wrong:
Dena gives S26 The Locked Cupboard (R01, levels 5-17), but its return line names Tobin. That is left over from an older version: the generator still assigns S26 to Old Tobin. Ch32 and ch44 make Tobin the later Confluence barkeep and say not to merge him with Dena. The line suggests he belongs to her inn, about 35 levels before the player meets him.

Evidence:
- 15-Quest-Conversations-and-Ambient-Life.md:215: "Tobin would never forgive a completely solved mystery."
- 32-Opening-Campaign-Continuity.md:23: "Old Tobin remains the later regional-city barkeep ... Do not merge them."
- data/side_quests.csv S26: giver NPC323 (Dena), [5, 17].
- build_campaign.py:77 still lists S26 under ('Old Tobin','R01',...).

Suggested fix:
Replace Tobin with an Old Crown Ford regular in ch15, side_conversations.csv/json and build_dialogue.py:36. Change build_campaign.py:77 to Dena so regenerating the data does not bring Tobin back.

Needs Tyler: no.

### 17. Two late side quests disagree with their source on giver or place (S62, S74)

Type: player experience (wording drift). Severity: minor.

What is wrong:
S74's 2026-10-16 source says "At the Guild", which ch13 puts in Confluence (R03). The data, ch08 and ch15 put it in R01 with Bartle. S62's source says "Pellow's hosts", but the data, ch08, ch15 and the same-date refinement audit all use Elda in R03, which fits MQ15.
Corrections: the off-route timing of S54, S59, S69 and S72 is deliberate (these are working windows, and S59 is a return trip). The quarter XP at level 100 has no effect, and the easy fight is intended.

Evidence:
- sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md: "At the Guild, accept a modest piece of useful work".
- data/side_quests.csv S74: R01, giver NPC001, [100, 100].
- sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md: "Help Pellow's hosts and incoming relief workers".

Suggested fix:
Pick one wording for S74: the Guild in Confluence, or Bartle in R01. For S62, drop "Pellow" from the source line, or add a note that Elda hosts Pellow's people.

Needs Tyler: no.

### 18. MQ13's two homeland expeditions are locked into a fixed order, but the source asks for flexible order

Type: scope risk. Severity: minor. Deferred (70-74).

What is wrong:
Three 2026-10-16 sources say the west and Fire Country expeditions can be done in either order after shared preparations. In main_quest_stages.csv, MQ13_03 (Fire Country) cannot start until MQ13_02_complete (west). Ch08 lists them in the same fixed order.
Corrections: the 70-74 band is normal for this stretch and should not be widened. Only ROUTE09 (about 4.8 km) lies between the two expeditions.

Evidence:
- sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:218: "They can have a flexible order after the shared preparations".
- sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:46: "Keep two regional movements and flexible order".
- data/main_quest_stages.csv: MQ13_03 entry MQ13_02_complete.

Suggested fix:
Give MQ13_03 the same entry as MQ13_02 (MQ13_01_complete), so either expedition can come first. Make the stage before MQ13_06 require both expeditions to be done. Keep the band as it is.

Needs Tyler: no.

### 19. The player saw the clash but cannot give that account in the level-40 investigation

Type: player experience. Severity: minor. Inside the 1-40 build (MQ08 starts at 40).

What is wrong:
The 2026-10-16 opening source says the player brings "your own account of the clash" to the Guild investigation. The MQ08 stages, ch08 and the ch15 lines use only Hal, Wenna, Tobin, Sera and Maren as witnesses. The player's own account is missing.
Correction: the player first tells the clash story at Old Crown Ford in MQ02 (levels 5-10), not at 1-5. Also, canon never says the upland-basin marks come from the same night as the clash at the player's camp.

Evidence:
- sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md:163: "your own account of the clash".
- 32-Opening-Campaign-Continuity.md:82: "The player can describe the clash, say only that the road was dangerous".
- data/main_quests.csv MQ08 outcome: "scale and crossing traces suggest a clash, not identities".
- 15-Quest-Conversations-and-Ambient-Life.md:905 Maren: "The scale and the crossing marks are a different question."

Suggested fix:
Add an optional choice for the player to give their account at MQ08_01 or MQ08_04. Maren treats it as testimony that the two beings exist and fight, not as proof that the basin marks come from the same event. Do not match Sera's bearing to the player's camp unless Tyler confirms it was one event.

Needs Tyler: no.

### 20. Old creature names are still in canon text, and some family names clash with other characters

Type: other (cleanup). Severity: minor. Inside the 1-40 build.

What is wrong:
Ch33:19 replaced the old labels with Khorvask (CR003) and Tervuun (CR021). "Mauler" is still used in ch32 lines 118, 517 and 520, ch08:888, side_quests S78, opening_scenes OPN11 and opening_side_details S78. "Bracken-Tusks territory" is still used in ch32:527 and opening_side_details.json:643 (S79). The build scripts still output the old names, so a regenerate would bring them back. The former_draft_label fields are meant to keep the old names and should stay.
Separately, some family names are close to other characters' names. This is a readability issue only: Saelith vs Queen Saelin, Tovin Varn vs Tovren and Old Tobin, Lethorin vs Leth.

Evidence:
- 32-Opening-Campaign-Continuity.md:118: "The Mauler's defeat gives useful materials".
- 32-Opening-Campaign-Continuity.md:527: "introduces Bracken-Tusks territory".
- 08-Campaign-and-Side-Quests.md:888: "Overcome its dangerous occupants and Mauler."
- 32-Opening-Campaign-Continuity.md:50-52: family cast Tovin Varn, Saelith, Lethorin.

Suggested fix:
Replace Mauler with Khorvask and Bracken-Tusk with Tervuun in ch32, ch08, S78, OPN11 and opening_side_details, and in the generator scripts (build_opening_continuity.py and the others). Renaming the family members is optional polish, and Tyler picks any new names.

Needs Tyler: only if he wants the family renamed.

---

## Coverage note

What was checked: one timeline for levels 1-100, built from data. Files used: main_quests (20), main_quest_stages (120), side_quests (93), regions, world_level_policy, placements (50), dungeons (16), wilderness_bosses, companions and their acquisition rules, mounts and their acquisition rules, riding_quests, licenses, campaign_routes, settlements, origins, peoples, npcs (all quest givers), creatures, xp_curves (main-quest-only levelling simulated, with the XP gap per band), class_abilities, ambient_exchanges, special_encounter_actors, special_discoveries, geography_resolution, opening_side_details and side_conversations.

Chapters read in full: 08, 16, 20, 23, 32, 42 and 43.
Read in part: 26, 57, 15, 09, 18, 46, 47, 54 and 60.

2026-10-16 sources:
- Read in full: World-Timeline and Final-Chapter-Eighty-to-One-Hundred.
- Read in part: Story-Levels-Forty-to-Eighty, Dungeons-Bosses and Story-Draft-Locks.

Also read: OPEN-QUESTIONS 1-46, DECISION-LOG, and the rebuild files START-HERE, TARGET, tyler-feedback and STEP1-REVIEW.

Not read: chapters 01-04, 10-14, 17, 19, 21-22, 24-25 (searched only), 27-31, 33-41, 44-45, 48-53, 55-56, 58-59, and most 2026-10-16 source files.

Limits: distances are straight lines only. No terrain or sightline tests were run, and no number here was tested in the engine. Known open questions (OQ 2, 38, 39, 41) are mentioned only where this pass adds new evidence.

Items that affect the current 1-40 build: 1 (S25), 2 (war seeding), 3 (Mossfoot and the Beastkeeping introduction), 5 (MQ01 band), 8 (D16 and the R06 edge), 10 (letter home), 15 (D03 position), 16 (Tobin line), 19 (MQ08 account) and 20 (old names).
