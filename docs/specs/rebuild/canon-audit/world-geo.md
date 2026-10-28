# Canon audit: world and geography

Area: world-geo. Date: 2026-10-28. Read-only audit. No canon file was edited.

Canon is `docs/review/full-game-design/` (chapters 00-60, `sources/` dated 2026-10-16 or later, and `data/`). Inside canon, the newest dated Tyler decision wins. Paths below are relative to that folder unless stated.

Coordinates and polygon results are our own calculations from canon data. Nothing here was tested in the engine. Every finding was checked a second time, and the corrections from that check are folded in.

There are no critical findings. There are 5 major and 19 minor.

---

## Major

### 1. The World Tree is very close to the start area, and canon's plan to hide it depends on a roof of leaves no one has planned
Type: plot-hole. Severity: major.

What is wrong:
- Canon says to keep the World Tree hidden at home, at camp and on the first town arrival.
- The installed pass22 tree is about 2.7 km tall. One point on its mesh is about 565 m across the ground from the homestead, at about Y2156.
- Distance and terrain cannot hide it. Canon expects overhead leaves to hide it ("enclosure hides the World Tree", "giant trees overhead").
- From the homestead, the tree sits high overhead, roughly 45 to 75 degrees above the horizon. It is not out on the horizon. No document says this.
- Old Crown Ford's outline is 45.8% open water. Leaves cannot grow over water, so canon does not say how the first town arrival stays covered.
- The floating island ISLAND_29 is about 1.5 km away at Y2054.
- Canon already lists the sightline as a check to make (ch45:15, ch58:36). It does not say the tree is impossible to hide. The FEED03 curve that passes about 2 km above the homestead is a proposal, not installed geometry.

Evidence:
- 32-Opening-Campaign-Continuity.md:11 "Keep the World Tree hidden during the home, camp, first town arrival"
- 32-Opening-Campaign-Continuity.md:164 "The woodland exit offers the first broad World Tree view"
- 11-Interface-Art-Audio-and-Cinematics.md:31 "without making the forest uniformly dark or using a wall of fog"
- 58-Installed-Terrain-Fitting.md:36 "Terrain alone does not prove the World Tree remains hidden"
- data/proposed_tree_feeders.json FEED01 start [-727, 2978, -2775]; FEED03 start [-1913, 2156, 522]
- data/islands.csv ISLAND_29 "The Last Clear View", y 2053.8, region R01
- data/terrain_fit.json EXTENT_SET01 water_fraction 0.458

Suggested fix:
- Before steps 3 to 5 (canopy and town), put a camera at player height at SITE_OPEN_HOME, TRAIL, CAMP, ESCORT and TOWN.
- Render each view against the pass22 tree and the islands. List exactly what shows.
- Then plan where the leaf roof must close, and how views across the town's water are framed (for example, facing away from the tree).
- If the town or the water cannot be covered, use the fallback below.

Question for Tyler: If the town can't fully hide the World Tree, is a faint misty glimpse OK, with the reveal as the first clear view?

### 2. No 1-40 route is planned, and the only existing road to Lantern Depot runs through Confluence, the level-40 city
Type: build-plan. Severity: major.

What is wrong:
- terrain_fit.json has only opening legs, grave returns and streets. Its 37 "world connections" are those corridors, not routes between regions.
- The only existing road chain from start_human (R01) to tower_outpost (R02, Lantern Depot) is ROAD24, ROAD05, ROAD04, ROAD23, ROAD22. That is about 8.9 km, and it passes through "hub".
- Ch05 makes "hub" the anchor of Confluence, which is the level-40 arrival.
- ROUTE01 says to "follow existing surveyed roads". Taken literally in step 5, a level-14 player would walk through Confluence. That spoils the level-40 arrival and breaks the rule that a city arrival happens once.
- Old Crown Ford (P01), Lantern Quarry (D01) and Underford Cistern (D03) form a southern belt with no road. The nearest road node to P01, Reedwater, is about 870 m away.
- Canon does not require the route through Confluence. Ch05:24 says route lines "are not buildable roads". So this is a missing spec, not a contradiction. It is still a real risk for step 5.
- Side issue: the road ends at the glade and at Reedwater miss each other by 30 to 41 m, because the roads were sampled every 16 m. They need snapping, not new roads.

Evidence:
- 59-Claude-Continuation-and-Visual-Pilot.md:115 "Thirty-seven world connections have terrain corridors."
- data/campaign_routes.csv ROUTE01 "Intent line only; follow existing surveyed roads/ferries"
- data/existing_roads.json ROAD23 "Hub - Dwarf camp"; ROAD22 "Dwarf camp - Tower Hills outpost"
- 32-Opening-Campaign-Continuity.md:15 "The level-forty destination is Confluence, a regional city"
- 01-Game-Rules.md:29 "Unique city arrivals happen once before the shortcut opens."
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:38 (step 5 roughs out the 1-40 route "at canon positions")

Suggested fix:
- Before step 5, add a rule: the 1-40 route runs from P01, through the D03/D01 belt, to R02, and stays south of hub.
- Run that route through the same slope and water corridor search used for the opening legs (fit_world_terrain.py). Save it as new data, for example a 1-40 travel-route file.
- Mark the old roads through hub as closed or under repair until MQ07.
- Snap the road ends that do not meet.

Question for Tyler: Must the road to Lantern Depot avoid Confluence completely until level 40, or may it pass the city's outskirts?

### 3. The opening journey is squeezed into about 500 m: the camp is 156 m from home and Bartle's road is inside the town
Type: player-experience. Severity: major.

What is wrong:
- The opening sites use the ch44 offsets, and the ch58 terrain fit did not move them (moved_m 0.0 for HOME, TRAIL, CAMP, ROAD and ESCORT).
- The trail is 71 m from the homestead. The first camp, where the clash happens (ch55 OPEN_CLASH_SAFE), is 156 m away. The town anchor is about 578 m away in a straight line.
- SITE_OPEN_ROAD (Bartle's bend and the scavenger fight) is 94 m inside the Old Crown Ford outline. SITE_OPEN_ESCORT is 167 m inside it. The camp is only 16 m outside its edge.
- So the "road journey" to "the first taste of the wider world" happens mostly inside the town's own outline.
- The home footprint is 24 x 22 m. That leaves no room for the 2026-10-27 farm direction. Open question 42 covers the farm's content, not its size or its distance from town.
- Nothing is locked: the offsets and the outline are both marked as unverified candidates. But step 5 would build this layout as it stands.

Evidence:
- 44-Opening-Adventure-Build-Handoff.md:125 "SITE_OPEN_CAMP First camp | R01 | [120, 0, 100]"
- 44-Opening-Adventure-Build-Handoff.md:126 "SITE_OPEN_ROAD Bartle wagon bend | R01 | [260, 0, 210]"
- 32-Opening-Campaign-Continuity.md:80 "This town offers the first taste of the wider world"
- data/terrain_fit.json SITE_OPEN_HOME footprint_m [24, 22]
- data/settlement_extents.json EXTENT_SET01 polygon contains SITE_OPEN_ROAD (-1236, 1114) (computed)
- docs/specs/rebuild/STEP1-REVIEW.md:9 "A family homestead is a farm, not a shed"

Suggested fix:
- Before step 5, either (a) move the homestead and camp 1 to 1.5 km south or west of Old Crown Ford, on dry R01 ground, or (b) shrink the town outline so it starts after the escort leg.
- Reserve about 120 x 120 m for the farm before placing the trail.
- Re-run the opening corridor and grave-return survey after any move.
- Add the spacing to OPEN-QUESTIONS.

Question for Tyler: Should we move the farm and first camp about 1-1.5 km farther from town so leaving home feels like a journey?

### 4. Floating-island levels follow a repeating pattern that ignores the region below, and the "elven" flight islands sit above Confluence
Type: data-mismatch. Severity: major.

What is wrong:
- In islands.csv, ISLAND_00 to ISLAND_29 cycle 50, 60, 70, 80, 90, 40 by row number. Only ISLAND_30 (MQ20, level 100) breaks the pattern.
- Examples: ISLAND_23 is level 40 over R11 (band 94-100). ISLAND_04 is level 90 over R02 (band 14-40). ISLAND_14 is level 70 over R01 (band 1-17). ISLAND_05 is level 40 over R06 (band 60-65).
- Access is "from nearest inspected landing". So a low-level island over a late region can only be reached by crossing that late region.
- The three first-flight islands (ISLAND_12, ISLAND_19, ISLAND_13) are tagged R03 Confluence. ISLAND_12 is about 180 m from the Confluence anchor.
- Canon calls these islands elven and says they are reached from the elven city (SET05, R05). They are about 2.4, 3.5 and 3.9 km from that city.
- SET05 has a public lift terminal, and ch42 names a public sky relay. But nothing says how the relay crosses 2.4 to 3.9 km sideways plus the climb. Islands float about 1.0 to 1.6 km above the ground below them.

Evidence:
- data/islands.csv ISLAND_23 "The Missing Chime", region R11, level 40
- data/islands.csv ISLAND_12 "Silver Thread Pool", x 471.2, z -598.2, region R03
- 26-Travel-Services-and-Ownership.md:17 "The elven hub now hosts the first-flight service."
- 59-Claude-Continuation-and-Visual-Pilot.md:122 "Flight training belongs to the elven inhabited islands"
- data/islands.csv access "Public lift/ferry relay from nearest inspected landing"

Suggested fix:
- Set each island's level by hand from the region below and the route that reaches it.
- Either say in ch42 that the elven aerie community lives above Confluence, or pick three islands nearer R05 and update flight_training_landings.csv.
- Define the sky relay route and stations (see finding 9).

### 5. No villages or hamlets on the 1-40 route: Old Crown Ford is the only inhabited stop for about levels 17-38
Type: gap-missing. Severity: major.

What is wrong:
- Only two settlements serve levels 1-40: SET01 Old Crown Ford (P01) and SET02 Lantern Depot (R02, about 4 km away).
- Lantern Depot is the site being reopened. It only becomes an inhabited rest stop at levels 38-40 (ch32:156, "occupied rest space").
- So for about levels 17-38, all R02 content (D01 Lantern Quarry, D03 Underford Cistern, W02) has no inhabited place to rest, eat or pick up work.
- The only exceptions are temporary story camps (the outer expedition camp, ch32:126; the first camp; the wagon bays). None of them is recorded as a site with services.
- This sits badly with Tyler's 2026-10-18 request for everyday life in "small villages". Canon has no village or hamlet record at all.
- Gale's tower does not fill the gap. It belongs to the depot site (same position as D02).
- Ch20:61 warns against "invented villages" in peaceful wilderness. So adding hamlets needs Tyler.

Evidence:
- 20-World-Activities-and-Pacing.md:59 "from the family homestead and small villages to the largest kingdoms"
- data/settlements.csv: only SET01 and SET02 serve levels 1-40
- data/regions.csv R02 Lantern Uplands [14, 40]
- 32-Opening-Campaign-Continuity.md:21 "Gale is the retired route surveyor living near the old watchtower."

Suggested fix:
- Record 1 to 3 small working sites on the road between P01 and the quarry and cistern belt, each with 2 to 4 buildings, a waypoint, a cook and a notice board.
- Candidates: a quarry crew camp near D01, a ferry or bridge keeper near D03, and a herders' hamlet near the homestead.
- Optionally make the outer expedition camp a lasting crew post.
- Settle this before step 5 (paths and towns).

Question for Tyler: Between levels 17 and 38 there is only one town. Add one to three small work camps or hamlets on the road?

---

## Minor

### 6. Old Crown Ford's anchor P01 is 8.6 m underwater, and the "ford" town has no ford
Type: data-mismatch. Severity: minor.

What is wrong:
- P01 is at (-1040, -39.2, 1260). terrain_fit.json measures it as fully underwater (ground -36.4, water -27.8).
- Ch58 already moved the town and inn sites to dry ground (SITE_OPEN_TOWN to (-1064, 1192); SITE_OPEN_INN to (-1024, 1188)). The rebuild uses those surveyed positions, so nothing gets built underwater.
- But placements.csv, settlements.csv and 15 quest-binding rows still use the wet P01 point. Anyone placing NPCs or markers from the bindings table would put them underwater.
- Ch46 calls it a "roadside ford town" whose streets "follow the ford". The outline is 45.8% water, district 4 is 75% water, and no shallow crossing has been found.

Evidence:
- 28-Settlements-and-Service-Blockouts.md:7 "Anchor P01; surface."
- data/terrain_fit.json P01 wet_fraction 1.0, ground_y -36.427, water_y -27.799
- 58-Installed-Terrain-Fitting.md:17 "The inn's old position was below the installed lake surface"
- data/quest_placement_bindings.csv: 15 rows anchored at P01

Suggested fix:
- Keep P01 as the story label. Add a dry service point next to it (for example the fitted SITE_OPEN_TOWN at (-1064, -26.8, 1192)). Point placements, settlements and the 15 bindings at it.
- During the town blockout, find or build the actual ford: a shallow outlet, a causeway or stepping stones.

### 7. Lantern Depot, Mother's cavern and two dungeons share the same ground with no plan for how the underground spaces fit
Type: contradiction. Severity: minor.

What is wrong:
- The story side is already settled. Ch19 puts the lair approach next to the depot on purpose, lets it be noticed at 30-40, and keeps it inactive with a stated reason.
- What is missing is the production layout. The SET02 and SET06 outlines overlap. No plan separates in 3D the D02 interior (levels 24-31, Y60), the D16 interior (levels 61-65, its Y is blank in placements.csv), the SET06 cavern levels (for example a floor at Y43.9 under ground at Y61.9) and the depot's lower refuge passages.
- The R06 anchor's 12 m footprint measures 74 degrees of slope and 28 m of relief. The surface quest bindings there need a carved approach or a stated offset.

Evidence:
- data/placements.csv R02 2920,2088 [14,40]; R06 3098,2220 [60,65]
- data/placements.csv D16 "The Severed Service Conduit" 2840,,2100 [61,65] (Y blank)
- data/terrain_fit.json R06 max_slope_degrees 74.32, relief_m 28.417
- data/terrain_fit.json SET06_BLOCK01 floor 43.884 at (2878, 2120)
- data/main_quests.csv MQ05 "inactive gateway remains inactive"

Suggested fix:
- Write one combined underground volume plan for R02 and R06: D02, D16, the SET06 levels and the depot refuge passages, with height ranges and minimum rock between them.
- Fill in D16's Y.
- Make D02's "older meeting hall" and the refuge passages visibly stop short of the cradle network.
- No Tyler decision is needed. Do not move the lair; canon chose its position.

### 8. Content levels sometimes fall outside their region's band, and some placements carry the wrong region tag
Type: data-mismatch. Severity: minor.

What is wrong:
- The level policy allows marked higher-level territories and story revisits. So W06 and the other optional bosses, MQ11 and MQ15 returning to R03, MQ16 and D11 in R06, D07 and Neravel's access range are all fine.
- Real problem 1: P10 (the MQ17 dragon arena) and W08 Vaelkir are tagged R05, but MQ17 is an R08 quest and ch50 treats P10 as Dragonite homeland.
- Real problem 2: D04 Steamcut (42-45, used by MQ08) and W03 Osvarek (44-50) sit in R07, whose band is 65-70. The policy only allows higher-level pockets, not lower ones.
- The ch05 level table gives no hint that regions hold returning story beats or marked exceptions.

Evidence:
- data/world_level_policy.csv LEVELS_R01 "explicit level inside the region's band"
- data/placements.csv P10 Western Fragment Arena [84, 89] R05
- data/placements.csv D04 Steamcut Caverns [42, 45] R07

Suggested fix:
- Re-tag P10 and W08 as R08, or move them.
- Re-tag D04 and W03 as R03 border content, or add a "lower-level pocket" rule.
- Add a note to the ch05 table, and a data check that flags placements outside their band unless they are marked territory, a story revisit or a resolved geography record.

### 9. No concrete travel network: no list of waypoints, fares, relays, ferries or lifts
Type: gap-missing. Severity: minor.

What is wrong:
- The rules exist. Waypoints connect settled hubs for a visible fare with no cooldown. Inn home-return has a 15-minute cooldown (ch13:69). Each island has an access line. SET05 has a lift terminal. Ch26 names Talae Lorun's aerie.
- What is missing is the catalogue: which hubs are waypoints, fare amounts, ferry and lift cycle times, which landing each island relay leaves from, and the operator NPCs. vendors.csv and npcs.csv have none.
- For levels 1-40, only ordinary waypoint hubs matter. Islands start at 40 and personal flight at 65.

Evidence:
- 01-Game-Rules.md:29 "Discovered waypoints connect settled hubs for a modest fare"
- 26-Travel-Services-and-Ownership.md:7 "Public sky ferries and supported main routes preserve solo access"
- 42-Riding-and-First-Flight.md:13 "Public sky relay reaches the first aerie without personal flying."

Suggested fix:
- Add travel_nodes and travel_links data files: each hub or endpoint, operator, fare, cycle time, unlock and station position.
- Fill only the 1-40 band now (Old Crown Ford, Lantern Depot, then Confluence at 40), with provisional fares. Island relays can wait.

### 10. About 36 R01 quests share one region anchor, and none has its own position
Type: data-mismatch. Severity: minor.

What is wrong:
- 41 binding rows (MQ01_01-05, MQ02_01-03 and 33 R01 side quests) use the R01 anchor (-1496, -14.33, 904), which is also SITE_OPEN_HOME.
- Every row says it is a design anchor to be surveyed later, so this is a known placeholder. But step 5 will need real sub-anchors (town, forge, quarry route, hunt edge, mist camp).
- S10 (17-24), S20 (31-40) and S30 (38-40) are bound to R01, whose band is 1-17.
- MQ02_01-03 should use the SITE_OPEN_ROAD and SITE_OPEN_ESCORT offsets, not the bare anchor.

Evidence:
- data/quest_placement_bindings.csv MQ01_01,R01,-1496,-14.33,904,surface/service
- data/quest_placement_bindings.csv: 41 rows anchored at R01
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:38 "the whole 1-40 route roughed out at canon positions"

Suggested fix:
- Before step 5, give each R01 side quest a provisional sub-anchor taken from its stage text in ch08 and ch32.
- Re-bind MQ02_01-03 to the ROAD and ESCORT sites.
- Add a check that flags more than a few quests sharing one anchor.

### 11. Underford Cistern ("smugglers under the ford") is 2.4 km from the only ford
Type: contradiction. Severity: minor.

What is wrong:
- Ch32 calls the S80 line "the smugglers under the ford". The quest needs a dockworker, and the dungeon ends at a "lower dock".
- The only ford in canon data is Old Crown Ford (P01). D03 is placed at (1344, 1456) in R02, about 2.4 km away, with no ford, crossing or dock near it.
- The D03 pin is a "designer candidate", so this is a naming and placement mismatch, not a locked conflict.
- The "cistern" at ch32:21 is D02's Refuge Cistern, which is consistent.

Evidence:
- 32-Opening-Campaign-Continuity.md:23 "the smugglers under the ford"
- data/placements.csv D03 Underford Cistern 1344,-74.1,1456 R02

Suggested fix:
- Cheapest: when D03 is placed, put it at a river crossing or dock in R02 near the depot route, and record that crossing as the "ford".
- Or move it to the Old Crown Ford lake edge (S80 would then run in R01).
- Last resort: rename the dungeon and change the ch32 wording.

### 12. The orc capital and Asgard are about 40-46 m apart, a road calls the gap "the front", and canon never says how the two peoples relate
Type: gap-missing. Severity: minor.

What is wrong:
- The SET09 (orc hold) and SET10 (Asgard) outlines are only about 40-46 m apart.
- The road data names an "orc_war_wall", with ROAD28 "Asgard foot - war wall (the front)" and ROAD34 "Ash valley - war wall".
- No chapter says what the war wall is, which way "the front" faces, or how the neighbours see each other.
- Canon gives the orcs a fight with the demon (ch06:307) and makes them coalition partners. Players reach the orc hold in MQ13 (70-74), before Asgard (MQ14, 74-79).

Evidence:
- data/settlement_extents.json SET09 vs SET10 gap about 40-46 m (computed)
- data/existing_roads.json ROAD28 "Asgard foot - war wall (the front)"

Suggested fix:
- Provisional default: the war wall is the orc defence line facing the demon or the volcano, not a border with Asgard.
- Add one line to ch05 or ch16 saying what it faces and how the neighbours relate. Check at blockout that the two outlines do not visually merge.

Question for Tyler: Asgard and the orc hold are next-door neighbours. Are they at odds, wary neighbours, or allies?

### 13. All seven peoples start at one woodland farm, ch05 still describes separate start homes, and nothing says why a non-human family lives there
Type: contradiction. Severity: minor.

What is wrong:
- Stale text: ch05:31 still describes separate start homes. Ch32 (2026-10-17) and origins.csv supersede it: every origin starts at the R01 woodland homestead. Ch05 lacks the "ch32 governs" note that ch06, 15, 24 and 30 carry.
- Story gap: canon never says why an orc, elf, dwarf, Fish-folk, Dragonite or Asgardian family farms in First Hearth Country. Ch06:17 gives a general reason only for Asgardians.
- This matters before any non-human origin is written or tested. It does not block the current build, because ch55:178 tests only the chosen origin.

Evidence:
- data/origins.csv ORIGIN_ORC "Begin at the woodland family homestead in the opening region"
- 05-World-and-Map-Placement.md:31 "represent family homes or lower settlements"
- 32-Opening-Campaign-Continuity.md:9 "Family presentation must fit the chosen origin"

Suggested fix:
- Add the "ch32 governs" note to ch05, or rewrite line 31 to match origins.csv.
- Add a one-line "why this family lives here" for each people, and feed it into the family-cast dialogue.

Question for Tyler: Why do non-human families farm in the woodland: a mixed frontier, parents moved for work, or a story per people?

### 14. Nothing says what a woodland-raised Fish-folk player knows about the hidden lake cities
Type: plot-hole. Severity: minor.

What is wrong:
- Every origin grows up at the woodland farm, so most peoples' hidden places are hidden by scenery and travel, not by secrecy. That part is fine.
- The Fish-folk case is a real gap. underwater_cities.csv says Fish-folk residents know the cities exist, and ch47:17 notes family links between them.
- Canon does not say whether a Fish-folk player (Reedwake household, ch32:53) knows the submerged city exists. It also does not say whether the MQ09 reveal lines and the hidden map name need a Fish-folk version.

Evidence:
- 47-Fishfolk-Hidden-Lake-Cities.md:22 "Before discovery the player sees stilt streets, not the submerged-city name"
- data/underwater_cities.csv secret "Fish-folk residents and trusted visitors know."

Suggested fix:
- Add a note to ch47 or lake_city_dialogue.csv. A Fish-folk player has heard of the cities as family talk but has never been invited below. The map still hides the names until MQ09. Pellow gets one alternate line for that player.

### 15. The main-story lake city sits in a lake only 13-17 m deep, but canon describes galleries at many depths
Type: other. Severity: minor.

What is wrong:
- Ch47 promises Stillwater "layered galleries" and "clusters at different depths".
- The survey puts every sealed-chamber floor between Y -53.2 and -56.5, under water at Y -40.2.
- The original plan spread the floors over -35, -45 and -55. The survey squeezed them into a band about 3 m tall.
- With ch58's rule of at least 3 m of water over each roof, chambers get 10-13 m of height. That is about two storeys. Only 9 points were measured, so the deepest part is unknown.
- The optional Neravel lake is about 55 m deep.
- Canon already says depth is unverified and allows authored chambers below the bed (ch28:158, ch05:27). So this is a blockout risk, not a canon conflict.

Evidence:
- 47-Fishfolk-Hidden-Lake-Cities.md:15 "Use clusters at different depths"
- data/terrain_fit.json SET04_BLOCK02-09 floors about -53 to -56.5, water_y -40.218
- 58-Installed-Terrain-Fitting.md:20 "at least three metres of water above the roof"

Suggested fix:
- Plan Stillwater's layers as authored chambers below the lakebed and into the shoreline rock. Canon already allows this.
- Record it as a blockout note in the Stillwater/MQ09 build spec.
- Raise it with Tyler only if he wants the lake made deeper.

### 16. Lantern Depot's buildings span about 235 m of height, which does not fit a "long depot road"
Type: other. Severity: minor.

What is wrong:
- SET02 blocks sit from Y36.6 to Y270.9. Four blocks sit near Y37-64. BLOCK01 is at 191.8 and BLOCK06 at 270.9.
- The survey already marks every SET02 street as needing stairs or a public lift, with height jumps up to 121 m.
- So the data knows. What no one has said is the design result: a level 14-40 "practical route stop" becomes a cliff town of long stairs and lifts.
- The Joint work camp (SET11) has the same issue but is past level 40. SET06 and SET07 are interiors, so their surface slope does not matter.

Evidence:
- data/terrain_fit.json EXTENT_SET02 steep_fraction_over_30deg 0.739
- data/terrain_fit.json SET02_BLOCK01 survey y 191.839
- 46-Settlement-Scale-and-Asgard-Revision.md:23 "Long depot road with separate refuge and work yards."

Suggested fix:
- For the 1-40 rough-in, put the depot yard on the Y37-64 bench where four blocks already sit.
- Move BLOCK01 and BLOCK06 onto that bench, or reassign them to the lower halls or the watchtower layer.
- Record this as a provisional default in the journal.
- Optional: add a survey check that flags any settlement with more than 40 m between its blocks unless lifts are planned.

### 17. The cities cover about 8.9 square km with no detail tier for each one
Type: scope-risk. Severity: minor.

What is wrong:
- The 12 settlement outlines add up to about 8.9 square km. Asgard alone is about 2.4, Confluence 1.2 and East Range about 1.0.
- Canon already orders the work (MAP_CITY_BLOCKOUT before mass dressing, city kits in batches, budgets after measuring). Ch46:13 says outlines include terrain gaps.
- What is missing is a tier for each city: which part is a fully detailed core and which is lower-detail outer district, and a minimum playable size.
- Only Old Crown Ford and Lantern Depot matter for levels 1-40.

Evidence:
- data/settlement_extents.json EXTENT_SET10 area about 2.40 square km (computed)
- 46-Settlement-Scale-and-Asgard-Revision.md:71 "One of the most detailed and magical capitals"
- studio/DECISION-LOG.md 2026-10-27 "one small corner of about 30 x 30 m"

Suggested fix:
- When MAP_CITY_BLOCKOUT is scheduled, add a core versus outer-district tier and a minimum playable footprint for each city.
- Use the scope-and-risk skill to size Asgard and the dwarven interior before anyone promises their full size.

Question for Tyler: For the big cities, a small detailed core with simple outer districts, or full detail built later?

### 18. The Foreign Quarter has no place for its living residents
Type: gap-missing. Severity: minor.

What is wrong:
- Canon already places the Foreign Quarter. D07 is its southern surface approach (geography_resolution GEO_FOREIGN_APPROACH, ATLAS03 "design resolved"). Its streets are written into the D07 interior.
- But MQ11_04 asks players to get "resident permission", and the source says inhabitants "built later lives around the scar".
- There is no settlement, safe hub, resident NPC home or peaceful street for that scene. D07 is a hostile dungeon and SET06 is Mother's cavern.

Evidence:
- 05-World-and-Map-Placement.md:12 "Foreign Quarter and Cradle | [60, 65] | sentinel_lair_entrance"
- 11-Interface-Art-Audio-and-Cinematics.md:39 "The Foreign Quarter fuses impossible tall foreign forms"
- data/settlements.csv: SET01-SET12, no Foreign Quarter row

Suggested fix:
- Add a small safe resident hub (a settlement row or a peaceful surface pocket) beside the D07 entrance.
- Bind MQ11_04's permission step to it. Keep GEO_FOREIGN_APPROACH as it is.

Question for Tyler: OK to add a small safe resident hub for the Foreign Quarter beside the D07 entrance?

### 19. Neravel opens at level 65 but sits in a level 74-90 region, with no stated approach and no named residents
Type: plot-hole. Severity: minor.

What is wrong:
- Neravel's sites P13 and P16 are in R10, which is banded 74-90. NQ01, P13 and P16 open at 65.
- Personal flight unlocks at 65, and NQ03_02 mentions an Asgard road connection. But canon never says how a level-65 player gets there.
- The missions ask for a "named quaykeeper/caretaker cast", but npcs.csv has no Neravel residents. The dialogue uses generic speakers.
- The name is still provisional.
- Flight at 65 revealing Asgard early is a world-wide question. Moving Neravel alone would not fix it.

Evidence:
- data/regions.csv:11 "R10,Asgard Heights,[74, 90]"
- data/lake_city_missions.csv NQ01 entry "Level 65 and local public arrival"
- data/lake_city_dialogue.csv LAKE_LINE05 speaker "Neravel quaykeeper"
- 46-Settlement-Scale-and-Asgard-Revision.md:5 "provisionally Neravel"

Suggested fix:
- Either (a) set Neravel to 74-90 so it opens after the Asgard arrival (cheapest), or (b) keep 65, mark P13/P16 as a level-65 pocket in R10, and say the approach is by flight.
- Add 2-3 named Neravel residents to npcs.csv.

Question for Tyler: Should Neravel open only after Asgard (level 74+), and do you keep the name Neravel?

### 20. Goblins have no origin, and gnomes have no home of their own
Type: gap-missing. Severity: minor.

What is wrong:
- Goblins are a canon non-playable people. Several 2026-10-16 sources adopt them (Snig in S49/S50, goblin passages, a "goblin door"). The "goblinoids" error note covers only the playable list.
- No canon file gives goblins an origin or a short description. Ch06 and ch16 cover only the seven playable peoples and gnomes.
- Gnomes live in mixed communities in R01, R03, R06 and R07. A gnome community is left open "if chosen", so that is an optional choice, not a hole.

Evidence:
- 01-Game-Rules.md:9 "Gnomes are living inhabitants and ancestral relatives of dwarves"
- data/npcs.csv NPC028 Snig, Goblin, R07
- 18-Dungeon-Rooms-and-Attack-Timelines.md:135 "Goblins outside that crew have neutral routes."

Suggested fix:
- Add a short goblin origin line to ch16 and the peoples table, written so it does not create a new secret race origin.
- Optionally place a gnome workshop quarter inside R07.

Question for Tyler: Goblins are in the story but have no origin. Write a short one?

### 21. Roads still lead to retired sites: the old fish town, the lowland Dragonite hold and the wiped garage
Type: build-plan. Severity: minor.

What is wrong:
- ROAD21 ends at fish_town (R04, "provenance only"). ROAD11 ends at dragonite_hold (R08, "not the current inhabited city pin").
- ROAD06 "Garage footpath" goes from the garage to the glade, though the 2026-10-19 decision wipes the garage area.
- No chapter says what players find at the old fish town or the lowland hold, or whether those roads should go to the new Stillwater and ridge approaches.
- The start_* camps are fine. Ch05 says what they are. The only snag there is the wording in finding 13.

Evidence:
- data/placements.csv R04 "Original region survey reference retained as provenance only."
- data/placements.csv R08 "not the current inhabited city pin."
- data/existing_roads.json ROAD06 "Garage footpath"; ROAD21 "Fish camp - stilt-town"
- studio/DECISION-LOG.md 2026-10-19 "wipe that area so it becomes part of the actual game world"

Suggested fix:
- Give each old site a small job (for example a fishing hamlet on the road to Stillwater, or a foothill post), or mark it for removal.
- Re-route ROAD21 and ROAD11 to the new approaches. Drop ROAD06 or re-label it as a glade path.

### 22. Stale lines in canon chapters still name old anchors and old numbers
Type: contradiction. Severity: minor.

What is wrong:
- Ch28:3 says "Twelve settlement/workplace plans", but the chapter has 11 sections.
- Ch11:35 still says "level-eighty flight". Ch01:29 says flight comes at 65.
- The ch05 table (line 14) still names dragonite_hold and "glacial routes" for Western Scars with no correction note. The Stillwater row is already corrected at ch05:48.
- Ch28:52 and :106 still name the R04 and R08 anchors. Ch28's own revision section already defers to ch46 and ch47, so this is wording only.
- P05 is marked "Superseded... moved" but has the same coordinates as P15 (-3160, 3, 1440). One binding, MQ09_01, still uses P05.

Evidence:
- 28-Settlements-and-Service-Blockouts.md:3 "Twelve settlement/workplace plans"
- 11-Interface-Art-Audio-and-Cinematics.md:35 "level-eighty flight numbers remain draft progression values"
- 01-Game-Rules.md:29 "first available at sixty-five"
- data/placements.csv P05 and P15 both -3160,3,1440

Suggested fix:
- Do one tidy pass on ch05, ch11 and ch28.
- Retire P05 or mark it as a duplicate of P15, and re-bind MQ09_01 to P15.

### 23. Ch11 still says the Dragonite homeland uses pale stone, against Tyler's newer dark-stone approval
Type: contradiction. Severity: minor.

What is wrong:
- Ch11:39 says western settlements use "weathered pale stone". Ch51 (Tyler's 2026-10-17 approval) calls for dark native stone. Ch51 is newer, so it wins.
- There is no real glacial versus volcanic conflict. Ch51:37 limits the volcanic look to caves. Ch28:106 already puts snow in a localized cold upland pocket.

Evidence:
- 11-Interface-Art-Audio-and-Cinematics.md:39 "Western settlements use weathered pale stone and protected open views."
- 51-Dragonite-Valyrian-Architecture-References.md:98 "Dark native stone, continuous-looking worked surfaces"

Suggested fix:
- Change the ch11 line to dark native stone, with final materials still pending visual review.
- Optional: add "cold upper pocket above dark native rock" to the Dragonite region brief so asset makers have one material line.

### 24. The Dragonite homeland's two halves meet only through a narrow strip at the world's western edge
Type: player-experience. Severity: minor.

What is wrong:
- The SET08 outline joins the upper ridge homes to the lower refuges only through a strip about 140-160 m wide. The strip is 80-240 m from the world edge (-4096).
- Ch50:23 chose to send public paths around P10's western side, and canon already plans stairs, lifts and links through interior homes.
- The strip is only about 25 m wider than the provisional 400 m dragon reserve. If blockout widens the reserve, the overland link is lost.
- D09 (about 130 m from homes) and W08 (about 150 m) are close. But D09 is a separate interior with a safe exit, and W08 already needs a bypass, so they are not separate problems.

Evidence:
- data/settlement_extents.json EXTENT_SET08 points [-4020,-980], [-3870,-800]
- data/dragonite_homeland.json dragon_exclusion_radius_m 400
- 50-Dragonite-Ridge-Homeland.md:57 "A provisional 400-metre reserve separates service buildings from it"

Suggested fix:
- Route the main upper-to-lower link through the mountain interiors or lifts. Keep the edge strip as a second path.
- Measure P10's flight and attack envelope before freezing the outline.

### 25. Wilderness boss W09 sits inside Asgard's outline with no exclusion zone recorded
Type: data-mismatch. Severity: minor.

What is wrong:
- Canon expects the W09 overlap: CITY_RULE_ASGARD extends the city "from the river below W09", and tracing the wild reserve is left to blockout.
- But no data record yet marks W09's attack and pursuit zone. A blockout built straight from the polygon could put streets or homes inside the hunt space.
- D12 Ashen Spillway's entrance sits inside the work camp (SET11) outline. That is not a canon break, but the camp's care and rest lanes should stay away from it.

Evidence:
- 46-Settlement-Scale-and-Asgard-Revision.md:91 "public streets and homes must avoid its attack and pursuit space"
- data/placements.csv W09 Esharuun -1770,277.6,-2780 R10 (inside EXTENT_SET10, computed)
- data/placements.csv D12 Ashen Spillway 2210,601.0,-2690 (inside EXTENT_SET11, computed)

Suggested fix:
- Add a W09 exclusion polygon (a hole in the outline, or a protected-zone record) with a buffer.
- Add a blockout note to keep SET11's care and rest lanes away from the D12 mouth.

### 26. Some open items that canon itself names are missing from OPEN-QUESTIONS.md
Type: decision-conflict. Severity: minor.

What is wrong:
- Ch27's three World Tree feeder roots are "a design proposal for Tyler's review", with no approval recorded. Ch30:46 already assumes one is built.
- The dwarven kingdom has no final name (ch53:3).
- The new Fish-folk town is only "provisionally Neravel" (ch46:5). This overlaps finding 19.
- Ch05:31 says the old orc start marker may get "a new origin later".
- The Asgardian homeworld and the Dragonite founding scene should NOT be added. Canon already tracks them as open mysteries on purpose (Story-Draft-Locks:150-152).

Evidence:
- 27-Tree-Island-Circulation-and-Feeder-Proposal.md (implementation gate) "This is a design proposal for Tyler's review."
- 53-Dwarven-Kingdom-Architecture-References.md:3 "a finished kingdom name is still open"
- 46-Settlement-Scale-and-Asgard-Revision.md:5 "provisionally Neravel"

Suggested fix:
- Add the feeder roots, the dwarven kingdom name, the Neravel name and the orc marker as OPEN-QUESTIONS 47 and up, each with a provisional default.
- Default for the feeder roots: leave them off until the World Tree sightline study (finding 1) is done.

Question for Tyler: Can we add the feeder roots, the dwarven kingdom name and the Neravel name to the open-questions list?

---

## Coverage note

Read in full: chapters 05, 26, 27, 28, 46, 47, 50, 51, 52, 57 and 58; OPEN-QUESTIONS.md; studio/DECISION-LOG.md.

Read in part: 53 (requirements and production), 59 (lines 1-30 and 95-135), 06 (peoples table and opening), 32 (lines 1-60 plus search hits), 42 (lines 1-30), 11 (lines 25-40), 01 (line 29), 20 (lines 59 and 65), 44 (site table), and the rebuild specs (searched: STEP1-REVIEW, TARGET, START-HERE-NEXT-SESSION, tyler-feedback).

Data checked by script, not just headers: regions, placements, settlements, settlement_extents (areas, overlaps, point-in-polygon), dragonite_homeland, underwater_cities, geography_resolution, peoples, origins, campaign_routes, world_level_policy, existing_roads (endpoints, shortest paths, connectivity), terrain_fit.json (all 109 routes, landmark, building and opening records, and 70 envelopes), islands, island_connections, proposed_tree_feeders, flight_training_landings, quest_placement_bindings, lake_city_missions and lake_city_dialogue, race_city_visual_review_queue, factions, npcs (counts per region and people), native_naming_rules. The 736 resource rows in terrain_fit.json were not reviewed one by one.

Not read: chapter 21 (resources and habitat), surface_coverage.csv, habitat_plan, regional content and event contracts, the row detail of settlement streets and districts, the dwarven and Dragonite brief CSVs, and most `sources/` history files (only targeted snippets).

Limits: all distances, heights and polygon results are our own calculations from canon data. Nothing was tested in the engine. No canon file was edited. Some line numbers in sources were corrected during checking; where a quote has no line number, it was found by section, not by line.
