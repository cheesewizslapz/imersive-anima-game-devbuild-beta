# Canon audit: creatures, companions, dungeons and loot

Area: creatures-dungeons. Audit date: 2026-10-28. Read-only audit. No canon files were changed.

Canon is `docs/review/full-game-design/` (chapters, `sources/` dated 2026-10-16 or later, and `data/`). Every path below is relative to that folder unless it starts with `studio/` or `docs/`.

Severity order: critical, then major, then minor. No critical findings were found in this area. There are 6 major and 14 minor findings.

---

## Major

### 1. Hunting materials name four animals that are not in the creature catalogue, and three hides are in the wrong tier
Type: data mismatch. Severity: major.

What is wrong. Four Hunting source animals have no creature record: Kelvran (tier 2), Kharusk (tier 3), Lysarel (tier 4) and Zharal (tier 8). Their hides and field cuts depend on them. The R02 Lantern Uplands contract (levels 14-40) places Hunting tiers 2-4 there and even describes Kharusk tracks. The resource-name rules say the source animal must match a creature record before it can spawn. So the levels 1-40 build has no animal to spawn for Hunting tiers 2-4. The materials do have source slots in R02, so they can be placed. They just cannot be built until an animal exists.

"Zharal" also contradicts itself. The tier-8 crafting kit says it is not a species, while Zharal Leather says it comes from an animal.

Three tiers do not match their creature's band. Veshuk Scale is tier 5 but CR024 is band 6. Esharu Flight Filament is tier 9 but CR019 is band 8. Vaelkir Carapace is tier 10 but CR015 is band 8.

Evidence.
- `data/items.csv:123-125` M_HUNTING_02/03/04: "Kelvran Hide", "Kharusk Hide", "Lysarel Pelt".
- `data/creatures.csv`: 25 records (CR001-CR025), none named Kelvran, Kharusk, Lysarel or Zharal.
- `data/native_resource_names.csv:83`: "Source anatomy, lawful handling and habitat must match the creature record".
- `data/native_resource_names.csv:79` (Zharal Assembly Kit): "not a biological species".
- `data/native_resource_names.csv:89` (Zharal Leather): "A prepared product from a native animal lineage".
- `data/regional_content_contracts.csv` R02: "Kharusk tracks on scree".
- `data/items.csv:126,130,131` tiers 5, 9 and 10, against `data/creatures.csv` CR024 band 6, CR019 band 8 and CR015 band 8.
- `03-Items-Crafting-and-Economy.md:21`: the Hunting row lists Kelvran, Kharusk, Lysarel and Zharal.

Suggested fix. Rename each hide and meat item to a catalogued species of the same tier. Examples: tier 2 Varesh or Khorvask, tier 3 Oruveth or Tervuun, tier 4 Zhessik or Vareshan, tier 8 Vaelkir, Orvath or Esharu. The other route is to add creature records for the four names, each with a region, level and habitat. Fix the three tier mismatches either way. Give the tier-8 crafting family a name other than "Zharal".

Question for Tyler: rename these hides to existing creatures (cheap), or add four new wild species to the bestiary?

### 2. The starting region has only two wildlife species, and no predator for the food chain Tyler asked for
Type: missing content. Severity: major.

What is wrong. R01 (levels 1-17) has only two open-world species. CR001 Ruvashi is a level-10 scavenger. CR021 Tervuun is a level-30 territorial animal. There is no predator, pack species or flyer. The only lower-level enemies are scripted: the level-3 roadside Ruvashi group (OPEN11), and the small scavengers and Ruvashi brood inside dungeon D13 (levels 8-15).

Canon itself points at a missing animal. CR001's counter text in chapter 07 says a local hunt uses "a different dangerous pack". Side quest S76 needs "the dangerous pack". No R01 pack species has a record.

Tyler's 2026-10-27 decision asks for a visible forest food chain and for wild cousins of the tame Velluun and Ruvashi. Velluun appears in no canon data file, and neither wild cousin has a creature record. OQ44 covers only the tame farm animal, so this gap is new.

Two things are not blocked. Hunting tier 1 in R01 runs on resource nodes (SOURCE_M_HUNTING_01, 11 cells). Local contracts C01 and C02 can use an armed crew instead of an animal.

Evidence.
- `data/natural_wilderness_layout.json` habitat records: R01 has only CR001 (7 cells) and CR021 (7 cells).
- `data/creatures.csv` CR021 Tervuun: "Massive woodland territorial animal", level 30.
- `data/side_quests.csv` S76: "defeat the dangerous pack off the supply path", levels 8-12.
- `studio/DECISION-LOG.md:37`: "The forest gets a visible food chain using canon creatures".
- `studio/DECISION-LOG.md:37`: "bigger, shaggier wild cousins in the forest".

Suggested fix. Write a short R01 bestiary spec. It should have 3-5 low-level families (prey, scavenger, small pack predator, and a flyer or insect) between levels 1 and 17. Give each one tells, a habitat and a Hunting tier-1 or tier-2 material. The pack predator covers S76 and CR001's counter text. Add the wild Ruvashi cousin and the wild Velluun cousin as their own records (see finding 10).

Question for Tyler: can we add a few new low-level forest animals (prey, small predator, wild cousins) so the starting forest has a real food chain?

### 3. Human enemies, constructs and the final region have almost no encounter data
Type: missing content. Severity: major.

What is wrong. Canon names many human and mechanical opponents but defines only two of them. Chapter 07 says hostile crews need believable backgrounds and explicit surrender or withdrawal states. Yet the special-encounter actor file has only the D03 Cistern Lieutenant and the D11 Failed Assembly.

None of these has an actor record (level band, moves, surrender threshold or loot rule):
- the crews in D01, D02, D05 and D07
- the D11 salvage captain
- the marauder crews in D12 and D15
- the crew targets of the local contracts
- the Ashkarath hostile constructs and swarm crews (chapter 09)

Chapter 07 admits enemy attack timelines "remain production records to author". No gap-ledger row or open question tracks that work. It matters now, because D01, D02, D03 and contract C04 are in the levels 1-40 build.

R11 is thin but not empty. D12 Ashen Spillway (90-96) is placed there, REGION_CONTENT_R11 reuses heat and mineral families for wildlife, and EVENT_R11 gives it an activity. R11 still has no creature row tagged R11, no wilderness boss and no local contract (C01-C12 stop at R10).

Evidence.
- `07-Creatures-and-Companions.md:43`: "Hostile salvage crews, smugglers, poachers and extortion gangs use mixed believable backgrounds".
- `data/special_encounter_actors.csv`: only ENEMY_SMUGGLER_LIEUTENANT and ENEMY_FAILED_ASSEMBLY.
- `09-Encounters-and-Loot.md:95`: "hostile constructs, broken approaches and swarm-supported crews".
- `data/local_contracts.csv`: C01-C12 cover R01-R10 only.

Suggested fix. Add an enemy-actors catalogue for people and constructs. Each record needs a level band, a role, 2-3 moves, a surrender or withdrawal threshold and a loot rule. Start with the 1-40 crews (D01, D02, D03, C04). Later, add R11 opponents and at least one R11 contract or hazard pattern. Also tag the reused creature families with R11, or name them in the R11 contract.

### 4. The three divine battles exist only as prose: no actor, phase, move or health data
Type: missing content. Severity: major.

What is wrong. Chapter 09 (lines 83-99) describes three battles in detail: the dragon rescue (MQ17), the demon rescue (MQ18) and the Ashkarath finale (MQ20). Level bands and stage objectives already exist in the main quest data. The combat data does not:
- no actor records for the three bosses
- no move rows (the attack file covers only CR001-CR024)
- no health or damage multipliers and no phase health bands, unlike the dungeon bosses

The curse-lattice window, the heat-vent and cooling routes, the station-defence roles, the solo-ally stations and the final-strike input window have no IDs. The finale's "two disruption actions already demonstrated" are only implied by the prose of MQ16_05 and MQ19_05. No mechanic ID links the teaching stage to the test.

`divine_power_acceptance.csv` POWER04-09 gives acceptance rules (for example, interrupt rather than kill the soul halves, and a viable solo route), but these are criteria, not actor data. The three loot tables reuse the generic boss template. That is a small point, because chapter 09 says main-story power is never loot-only.

Evidence.
- `09-Encounters-and-Loot.md:87`: "Stage two exposes a curse-lattice window after a committed attack".
- `09-Encounters-and-Loot.md:97`: "two disruption actions already demonstrated in the campaign".
- `data/creature_attacks.csv`: rows for CR001-CR024 only.
- `data/loot_tables.csv:24-26`: LOOT_BOSS_DRAGON, LOOT_BOSS_DEMON and LOOT_BOSS_ASHKARATH use the generic template.
- `data/main_quests.csv`: MQ17 [84, 89], MQ18 [89, 94], MQ20 [97, 100].

Suggested fix. Add three actor records: dragon form, demon form and Ashkarath. Each needs phases with health bands, moves (tell, recovery, power, counter), health and damage multipliers relative to the quest band, station and solo-ally roles, and the non-lethal soul-half rule. Give each "demonstrated" mechanic an ID and tie it to the quest stage that teaches it. This sits past level 40, so it can wait, but it should be logged now.

### 5. 29 of the 30 loot tables are identical, and they leave out the rewards the dungeons promise
Type: data mismatch. Severity: major.

What is wrong. In `data/loot_tables.csv`, 29 of the 30 rows are the same: D01-D16, W01-W10 and the three divine bosses. Only LOOT_SENTINEL_CIRCUIT differs. Every row gives three local common units plus one upgrade token, one item from the same 60/40 pool, the same bonus roll and silver of 5 + 2 x encounter level. No row names an item ID. The Ashkarath finale pays the same as D01.

These promises have no row or item:
- D13's optional local pattern, D14's optional machinery or furnishing pattern, D15's guaranteed pattern choice and D16's local service pattern.
- D15 has two variants (material tier 8 and 10), but they share one table.
- Wilderness bosses promise a trophy appearance on first clear, but items.csv has no trophy item. Its only cosmetics are 17 "cosmetic certificate" rows.
- Chapter 41 promises a part-specific bonus that is not represented anywhere.

The silver formula needs an "encounter level". Only the D15 variants define one (74 and 91). The other dungeons give only level ranges.

Evidence.
- `data/loot_tables.csv:2` LOOT_D01: "3 matching local common units plus 1 band upgrade-component choice token".
- `data/loot_tables.csv:30` LOOT_D15: same row.
- `data/dungeons.csv` D15 variants: material_tier 8 and 10.
- `data/wilderness_bosses.csv` first_clear: "Trophy appearance, materials and guaranteed gear".
- `09-Encounters-and-Loot.md:103` calls these "Explicit loot tables".

Suggested fix. Give each table material item IDs from its boss species, plus its pattern or trophy item IDs. Split D15 into survey and reclaim rows. Give the three divine battles distinct milestone rewards. Add encounter_level to every dungeon, or define it as the top of the level range. For the 1-40 build, do D13, D01, D02, D03 and W01-W02 first.

### 6. Eight of the nine companions have no quest, join level or acquisition record, including the one for levels 1-40
Type: missing content. Severity: major.

What is wrong. Only Lilt (COMP09, discovery DISC_LILT after MQ12) has a real acquisition record. COMP01-COMP08 have only generic text. No side quest, discovery, stage list or level window exists for any of them. Mossfoot (R01) is said to follow S12 through a separate care chain, but S12 promises no pet reward and that chain is not written. The common-helper route and the optional Keeper/Ilurin introduction (chapter 07 line 46) exist only in prose. Nalo Fen has an intro line and the level-20 riding quest QRIDE01, but no companion introduction.

So no companion has a defined way in during levels 1-40. Yet chapter 17 needs "one companion" in the first slice.

Evidence.
- `data/companions.csv` COMP01-COMP08 unlocked_by: "Optional care/service chain; never mandatory for main story".
- `data/side_quests.csv:13` S12: "no automatic pet reward".
- `17-Launch-Scope-and-Implementation-Order.md:27`: "one public station, one housing piece, one companion".
- `data/companion_acquisition_rules.csv` COMP_RULE_COMMON: "after the first Beastkeeping introduction".
- `24-*.md:65`: Nalo Fen "can introduce two willing ordinary adults through completed care tasks".

Suggested fix. Give each companion a join quest or discovery ID with a level window. For levels 1-40, write Mossfoot's care chain (after S12, about levels 17-24) or Nalo Fen's Beastkeeping introduction. State which companion meets chapter 17's first-slice requirement.

Question for Tyler: which companion does the player get first in levels 1-40, and at about what level?

---

## Minor

### 7. Species have one fixed level that breaks the region, dungeon and wilderness-boss bands
Type: contradiction. Severity: minor.

What is wrong. Canon already has the rule: each spawn has an explicit level inside its region's band. The data breaks it. `creatures.csv` gives each species one level (material band x 10). The habitat, dungeon and wilderness-boss files have no level field to override it. Examples that fall outside the band:
- R03 (40-45) has CR007 Zhesvara and CR023 Osvarek at level 50.
- R06 (60-65) has CR012 Veyrusk at 70.
- R09 (71-96) has CR018 Zharveth at 100.
- D04 (42-45) and D14 (40-45) use CR007 at 50.
- D07 and D16 (61-65) use CR012 at 70.
- D09 (70-78) uses CR016 at 80.
- Wilderness boss W01 is placed at [18, 25] while its creature CR021 is level 30. W04 is at [48, 56] while CR024 is 60.

Only the opening encounter OPEN11 makes an explicit level exception.

Evidence.
- `data/world_level_policy.csv`: "Each spawn archetype has an explicit level inside the region's band".
- `data/creatures.csv`: CR007 level 50, CR012 level 70, CR018 level 100.
- `data/regions.json`: R03 [40, 45], R06 [60, 65], R09 [71, 96].
- `data/placements.csv:25`: W01 Tervuun [18, 25].
- `43-Defeat-and-World-Progression.md:27`: "Creature levels, equip requirements and loot bands remain distinct".

Suggested fix. Add an encounter level or level range to habitat, dungeon-boss and wilderness-boss records. Treat creatures.level as the species' default only. Then decide whether a dungeon boss may sit above its dungeon's band, since canon does not say.

### 8. The habitat plan spawns a unique dragon in packs, and level-30 Tervuun packs fill the starter region
Type: contradiction. Severity: minor.

What is wrong. Ordinary packs of a wilderness-boss family are fine. Canon treats a creature ID as a family, with one named boss in a separate territory. Three real problems remain:
- CR016 Orvath is a single independent dragon whose death is canonical. The habitat plan puts it in packs of 3-5 across three R08 cells. Its nest's "lesser inhabitants" should be a different family.
- CR021 Tervuun is level 30 but appears as ordinary packs of 3-5 in 7 cells of R01 (levels 1-17), near active routes. That goes beyond the single warned boss territory.
- CR022 Vareshan (wilderness boss W02) and CR005 Vharok have no habitat rows, yet W02's repeat rule needs "the same habitat".

Evidence.
- `data/habitat_plan.csv:42` CELL_41_CR016: active_packs 2, pack_size [3, 5].
- `data/habitat_plan.csv:65` CELL_53_CR021: pack_size [3, 5].
- `18-Dungeon-Rooms-and-Attack-Timelines.md:161`: "Its first canonical defeat is death".
- `data/creatures.csv` CR016: "Independent dragon unrelated to Salarn".

Suggested fix. Tag each creature as ambient, elite, wilderness boss or unique. Remove CR016 from pack habitats, or give its nest a lesser kin family. Drop ordinary Tervuun packs from R01, or add a lower-level juvenile tier. Add habitats for CR022 and CR005.

### 9. All 72 creature moves are one cloned template, some are mislabelled, and dungeon boss tells disagree with them
Type: data mismatch. Severity: minor.

What is wrong. All 24 families share the same three timing, reach and power sets in `creature_attacks.csv`. Only the move names differ. Some names do not fit: Orvath (a breath dragon) has "Dive", and Vareshan (a ravine pack leader) has "Burrow Surge". Chapter 18 calls these "starting" numbers, so a placeholder is expected, but the file does not say so.

The real problem is two sources that disagree:
- D13's Ruvashi boss has a 1.8 s head-lower and a 12 m dash. CR001's moves say 4/14/18 m reach, and its catalogue tell is a raised tail and a bark.
- D16's Veyrusk boss uses Druvoth's resonant pulse and Osvarek's seam tells instead of its own shoulder-plate tell.
- D10 mixes Esharu's feather tell with Esharuun's crest tell.

Evidence.
- `data/creature_attacks.csv:48`: "CR016_MOVE2,CR016,Dive,1.2,0.6,1.6,1.6,14".
- `data/creature_attacks.csv:66`: "CR022_MOVE2,CR022,Burrow Surge".
- `data/dungeons.csv` D16 first_teach: "A 2s resonant pulse marks a 6m ring".
- `data/creatures.csv` CR012 tell: "Transparent plates brighten along the charging shoulder."
- `18-Dungeon-Rooms-and-Attack-Timelines.md:3`: "Seventy-two numeric creature moves provide a starting combat contract".

Suggested fix. Label creature_attacks as a placeholder. Make one source authoritative for each boss (the dungeon first_teach text, or merged into the move rows). Write each family's three moves from its own tell before it is built. Start with CR001, CR021 and CR022 for levels 1-40.

### 10. The Ruvashi is the pet, the farm animal, the first enemy, a dungeon boss and Hunting meat, all under one record
Type: player experience. Severity: minor.

What is wrong. Tyler already decided on 2026-10-27 that the tame Ruvashi gets a bigger, shaggier wild cousin. Canon data has not caught up. Every hostile and harvest use still points at CR001, the same record as Mossfoot (COMP01), the farm animals and the breeding family. That covers:
- the OPEN11 roadside fight
- the D13 boss "Rootwarden Ruvashi" and its brood rooms
- seven habitat cells
- the tier-1 Hunting hide, the field cut and the trail meal

Evidence.
- `data/companions.csv` COMP01 Mossfoot: "A willing Ruvashi raised around the garden".
- `data/opening_build_encounters.json` OPEN_ENCOUNTER_SCAVENGERS: species CR001.
- `data/dungeons.csv` D13 boss_name: "Rootwarden Ruvashi".
- `data/items.csv` M_HUNTING_01 "Ruvashi Hide"; MAT_01_PROTEIN "Ruvashi Field Cut".
- `studio/DECISION-LOG.md:33`: "farm animals = tame Ruvashi (canon CR001, the garden-raised kind)".

Suggested fix. Add a wild-cousin creature record (provisional name, stand-in art). Point OPEN11, D13, the hostile habitat cells and the Hunting and Cooking materials at it. Keep CR001 for care, farm and companion uses, and rename the hide and meat to match. The split is already decided. Only the name needs Tyler.

Question for Tyler: what should the wild Ruvashi cousin be called (and the wild Velluun cousin)?

### 11. D04's only boss is in the optional room, and D14 and D16 reuse D04 and D07
Type: contradiction. Severity: minor.

What is wrong. The D04 data row sets its boss to CR007 Zhesvara (the Vent Matriarch), with phases and a pre-boss checkpoint built around it. But the same row, chapter 18 and the 2026-10-16 source all make the matriarch an optional lower-cavity fight. The source says the main route confronts "the existing territorial scavenger". So D04's required route has no defined boss, while its checkpoint and guaranteed loot assume one.

A secondary point about variety. The optional D14 "Quay Zhesvara" reuses CR007 at 40-45, which overlaps D04's 42-45. The optional D16 "Seamwalker Collector" reuses CR012 at 61-65, the same band as D07. Both are optional spurs with their own named bosses, so this is not a contradiction.

Evidence.
- `18-Dungeon-Rooms-and-Attack-Timelines.md:75`: "main repair never requires this".
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md:23`: "confronts the existing territorial scavenger".
- `data/dungeons.csv` D04: boss_creature CR007, optional_depth "The lower matriarch is optional".
- `data/dungeons.csv` D07 and D16: both [61, 65], boss CR012.

Suggested fix. Make a named Zhessik (CR006) elite the required D04 boss at the Outlet Room, and record the matriarch as an optional boss. Consider a different family or a shifted band for D14 or D16.

### 12. Veyrusk is used four times in one band, and D16's room text describes a different creature
Type: player experience. Severity: minor.

What is wrong. Sharing a creature type across fights is allowed. The source says names can be local titles for a creature type. But CR012 Veyrusk is the D07 boss, the D16 boss, the W06 wilderness boss and the only creature listed for R06, all within levels 61-70. It has the same three attacks and the same tell everywhere. In D16, the boss is set to CR012, but the room text describes "a native channel prowler" that slams. That does not match Veyrusk's plate-brightening charge. The pairs W05/D06 (CR011) and W07/D08 (CR014) share families too.

Evidence.
- `data/wilderness_bosses.csv`: W05 CR011, W06 CR012, W07 CR014.
- `data/dungeons.csv`: D06 CR011, D07 CR012, D08 CR014, D16 CR012.
- `data/dungeon_rooms.csv` D16_ROOM04: "a native channel prowler exposes its seam after a readable slam".

Suggested fix. Give D16 its own boss family (the channel prowler) or a Veyrusk variant with its own attacks. Add a second ambient species to R06. Optionally give W05, W06 and W07 variant attacks so each fight reads differently.

### 13. Some wilderness-boss and dungeon region labels do not match their home region
Type: data mismatch. Severity: minor.

What is wrong. The W03, W06 and W08 coordinates fit the source. W06 sits beside D07, and canon puts that approach's surface entrance in R01 on purpose. So no level 62-70 boss leaks into the starter area by mistake. The remaining issue is labelling. The region column in placements.csv (W03 R07, W06 R01, W08 R05, D04 R07) does not match the creature home regions (R03, R06, R08). Only D07 has a geography row that explains the split.

Evidence.
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md:66`: "W06 Glassback | Discover in the human-ruin expedition".
- `data/placements.csv:30`: W06 Veyrusk [62, 70], region R01.
- `data/placements.csv:27`: W03 Osvarek [44, 50], region R07.
- `data/creatures.csv`: CR012 R06, CR023 R03, CR015 R08.
- `data/geography_resolution.csv:2` GEO_FOREIGN_APPROACH: D07 surface R01, story R06.

Suggested fix. Add surface-region and story-region rows like GEO_FOREIGN_APPROACH for W03, W06, W08, D04 and D12, or line the labels up. Make sure W06's territory shows its level and has warning signs.

### 14. D04 is tagged to the wrong region, and there is no rule for showing a high-level entrance's level
Type: build plan. Severity: minor.

What is wrong. Most entrance clustering is already handled. WORLD_GAP01 and WORLD_GAP03 record the pin mismatch and resolve D07. D16 and D11 near D02 are gated by the story. Two items are still open. First, D04 Steamcut Caverns (42-45) is tagged R07, whose band is 65-70. It sits about midway between the R03 and R07 anchors, and no canon note explains it. Second, canon has no rule for how a gated or higher-level entrance shows its level or lock state inside a lower-level region. That matters around the D02/D16/D11 cluster near the R02 tower outpost.

Evidence.
- `data/placements.csv:16`: D04 [42, 45], region R07.
- `data/regions.json`: R07 [65, 70].
- `data/placements.csv:14` D02 at 2920, 2088; `:55` D16 at 2840, 2100 (about 81 m apart).
- `data/crafting_world_plan.json` WORLD_GAP03: "not one surveyed boundary system".

Suggested fix. Retag D04 to R03, or record why it is R07. Add a short entrance-signage rule: show the level band and lock state at every dungeon door.

### 15. The local contracts lost the source level windows and targets and became 12 identical rows
Type: data mismatch. Severity: minor.

What is wrong. A build script made local_contracts.csv and .json. It dropped the 2026-10-16 source's level windows (C01 5-12 up to C12 74-100), the specific jobs and targets (for example C04's theft gang and marked cache), and the recurrence rules. All 12 rows share one generic objective and one repeat rule. C01 was renamed from "Caravan Margin" to "Pack at the Boundary". Silver is a flat placeholder of 24-68, so a level 70-100 contract pays less than a side quest finished at level 23 or higher. The source leaves repeat pay to economy testing, so the pay gap is a tuning note.

Evidence.
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md:84`: "C01 Caravan Margin | 5–12".
- `data/local_contracts.csv:2` C01: "Pack at the Boundary", "Defeat the specifically reported dangerous animals or armed crew".
- `data/local_contracts.csv:11` C10: reward_silver 60.
- `data/side_quests.csv` S11: silver "15 + 2*completion level".

Suggested fix. Add level_min and level_max, the job or target text and the recurrence rule from the source to each row. Restore the name "Caravan Margin". Scale silver by level in the balance-economy pass.

### 16. Monster hunts have no data, and capture is an objective type with no capturable creature
Type: missing content. Severity: minor.

What is wrong. Chapter 41 approves an optional hunt loop: a briefing, tracking signs, part breaks, weakness openings, part rewards and Adventure Guide entries. The side quests already pick the targets: S79 Tervuun (17-24), S88 Druvoth (69-74), S89 Vaelkir (70-74) and the S74 contract. The creature files have no fields for breakable parts, weak points, tracks, part rewards or guide entries. Chapter 41 openly leaves these to be written. Capture is a permitted objective type, but every combat creature is marked not capturable. That is consistent with chapter 01's rules, but no hunt can use capture yet.

Evidence.
- `41-Combat-Challenge-and-Monster-Hunts.md:22`: "Defeat, repel or permitted capture are distinct objective types".
- `41-Combat-Challenge-and-Monster-Hunts.md:42`: "Exact species part thresholds... are authored encounter details to complete".
- `data/creatures.csv` CR001-CR024: captureable False.

Suggested fix. Add a hunts file for the three named hunt species with track signs, parts, opening windows, part rewards, guide fields and objective type. Do Tervuun (S79) first, since it is in the 1-40 range. Add one line saying launch hunts have no capture objective until capture conditions are written.

### 17. Companions are said to wear gear, but no companion equipment exists
Type: missing content. Severity: minor.

What is wrong. Chapter 25 gives combat companions a share of the owner's health and armour "before their explicitly equipped modifiers". Chapter 19 says Lilt "wears adapted companion gear". But items.csv has no companion items, and the companion data has no gear slots, only fixed fractions (0.65 health, 0.75 armour). The 2026-10-16 mechanics inventory (CP02) still lists companion equipment as open.

Evidence.
- `25-Equipment-and-Companion-Details.md:42`: "before their explicitly equipped modifiers".
- `19-Mother-Sentinel-and-Living-Items.md:33`: "It wears adapted companion gear".
- `data/items.csv`: 0 rows matching "companion".
- `sources/2026-10-16-Mechanics-and-Features-Inventory.md:145` CP02: later equipment is open.

Suggested fix. Decide whether companions equip anything. If yes, add slots and a small companion-gear category. If no, remove the two phrases and keep stats tied to the owner.

Question for Tyler: should companions wear their own gear, or keep fixed stats based on yours?

### 18. The Little Sentinel calibration circuit pays boss-level equipment for low-risk work
Type: scope risk. Severity: minor.

What is wrong. From level 65, a calibration circuit pays one guaranteed equipment item plus the full bonus roll, the same as a boss kill. The work is low risk, nonlethal and untimed. A circuit appears about every 20 minutes in each region. Canon has no lockouts anywhere, and the circuit pays no silver, so it does not clearly beat dungeons. The narrower problems are these. The effort-to-reward ratio is out of line. Moving between regions gets around the per-region timer. And "explicit challenge replay" does not say whether a replay pays equipment again.

Evidence.
- `19-Mother-Sentinel-and-Living-Items.md:29`: "roughly once per twenty active-world minutes per region".
- `data/loot_tables.csv:27` LOOT_SENTINEL_CIRCUIT: guaranteed_equipment_count 1, same bonus roll as bosses.
- `01-Game-Rules.md:61`: "No weekly reward lockout".

Suggested fix. In the balance-economy pass, compare equipment per hour from circuits with bosses and hunts. Consider a smaller bonus roll, or equipment only on the timed challenge or the first circuit per region per session. State what replays pay.

### 19. Some creature, companion and mount names are too similar to tell apart
Type: player experience. Severity: minor.

What is wrong. The mount once called Glasswing is now Ilyvar, and "Glassback" is an old label for Veyrusk, so those are not live clashes. Two small points remain. First, the companion COMP05 "Glasswing" has no native name, and it shares a word with the R11 island "Glasswing Rest". Second, several current names differ only by a suffix: Druvok/Druvoth, Zharvak/Zharveth, Esharu/Esharuun, Aelkir/Aelkora, Varesh/Vareshan. The creature Tervuun is close to the mount and farm animal Tharuun. Some pairs are related lineages on purpose. Native names now appear on target frames and in Field Notes (2026-10-27), so readability matters more.

Evidence.
- `data/companions.csv` COMP05: Glasswing.
- `data/islands.csv:29`: "Glasswing Rest".
- `13-Remaining-Systems-and-Content-Rules.md:51`: faction mounts include Tharuun.
- `07-Creatures-and-Companions.md:8-28`: the look-alike pairs.

Suggested fix. Show a plain descriptor under each native name in the UI, for example "Druvoth, horned cave grazer". Check whether the Glasswing companion needs a native name under chapter 33's naming rule.

Question for Tyler: OK to change one syllable in Tervuun or Tharuun so the creature and the mount are easy to tell apart?

### 20. Chapters 09, 18 and 19 still say 12 dungeons and 48 rooms, and D13-D16 have no chapter prose
Type: missing content. Severity: minor.

What is wrong. Chapter 57 (2026-10-18) raised the count to 16 dungeons and 64 rooms, but chapters 09 and 18 still say 12 and 48. Chapter 19 still calls the deep vault "not a thirteenth" dungeon. D13-D16 have full data: a hook, sequence, boss timeline and gate in dungeons.csv, and four rooms each in dungeon_rooms.csv. They have no sections in chapters 09 or 18, though. A builder following the chapters could miss D13, which the rebuild plan lists as built.

Evidence.
- `09-Encounters-and-Loot.md:3`: "Twelve dungeon routes, ten optional wilderness bosses".
- `18-Dungeon-Rooms-and-Attack-Timelines.md:3`: "Forty-eight authored rooms define the twelve destination routes".
- `19-Mother-Sentinel-and-Living-Items.md:17`: "not a thirteenth advertised dungeon".
- `57-Consolidated-World-and-Production-Design.md:9`: "Sixteen dungeons and sixty-four rooms".
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md:27`: "dungeons D13/D01/D02/D03".

Suggested fix. Update the count sentences in chapters 09, 18 and 19. Add short D13-D16 sections generated from the two data files, or a pointer to chapter 57 and the data.

### 21. Dungeon room data: overlapping boxes, missing return-shortcut edges and no encounter fields for D01-D12
Type: build plan. Severity: minor.

What is wrong. This is a data clean-up gap between the original D01-D12 rows and the newer D13-D16 schema (2026-10-18), not a design hole.
- D01-D12 rooms lack the structured encounter field and the revision. A loader built on the D13-D16 schema gets nothing for them. The content does exist in dungeons.csv and the room prose.
- D01-D12 connections are a straight chain. The return shortcut is only prose. For example, D04_ROOM04's return ladder has no edge, while D13-D16 model the shortcut as a requires_clear edge.
- Room boxes overlap where connected rooms meet: D09 ROOM02/03, and 8 pairs in D13-D16 by up to 21 m. Chapter 18 calls these blockout coordinates, but an automatic box placer would break on them.

Inner memorials are already covered by rule and only need placing at blockout, so they are not a finding.

Evidence.
- `data/dungeon_rooms.csv`: D09_ROOM02 [60,0,18] size [72,12,30] against D09_ROOM03 [140,0,-12] size [92,48,70].
- `data/dungeon_room_connections.csv` D01_EDGE01-03 only, return_route "Unlock a visible return shortcut".
- `data/dungeon_rooms.csv` D01_ROOM01: encounter field empty.

Suggested fix. Fill the D01-D12 encounter field and revision from dungeons.csv and the room prose, starting with D01-D03. Add one return-shortcut edge per D01-D12 dungeon, including D04 ROOM04 to ROOM01. Add a note that boxes may overlap at joins, or space them out before any automatic blockout.

---

## Coverage note

Read in full: chapters 07, 09, 18, 19, 25, 41 and 57. Also read in full: `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md`, `sources/2026-10-16-WoW-Loot-Reference-and-Adaptation.md`, `OPEN-QUESTIONS.md`, and the creature, companion and dungeon rows of `studio/DECISION-LOG.md`.

Checked every row by script: creatures, wilderness_bosses, companions, companion_acquisition_rules, special_encounter_actors, rarity_rules, loot_tables, dungeons (all fields), dungeon_rooms (with a box-overlap check), dungeon_room_connections, creature_attacks (all 72), habitat_plan (all 137), the habitat records in natural_wilderness_layout, regions, main_quests (levels only), local_contracts, gravesite_candidates, and the boss, dungeon and wilderness rows of placements.

Searched rather than read in full: items.csv (hunting, boss and companion categories), native_resource_names, side_quests (S11, S12, S28, S76, S82, S86), care_jobs, special_discoveries, npcs (companions, Nalo Fen), opening_build_encounters, and chapters 01, 13, 17, 21, 24 and 43 (companion, defeat and habitat sections only).

Not read: the full quest prose in chapter 08, main_quest_stages (beyond the divine-battle stages), chapters 23 and 30 (divine battle staging), the boss sections of chapter 15 dialogue, and `docs/specs/rebuild/TARGET.md` and `STEP1-REVIEW.md` beyond a keyword search.

Not repeated, because they are already known: OQ37 (boss multipliers, including D13), OQ38 (Vharok level), OQ4 (dragon and demon model files), OQ3 (a killed villain in a shared world) and OQ44 (the Velluun farm-animal record).

Questions for Tyler from this area: findings 1, 2, 6, 10, 17 and 19.
