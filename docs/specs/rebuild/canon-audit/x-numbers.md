# Canon audit: numbers and data catalogues (x-numbers)

Date: 2026-10-28. Scope: every number in canon chapters 00-60 and every catalogue in `docs/review/full-game-design/data/`. All paths below are relative to `docs/review/full-game-design/` unless they start with `OPEN-QUESTIONS.md` or `studio/`.

Severity order: one major finding, then the minor ones. The minor ones that touch the level 1-40 build come first. No critical findings. Nothing here breaks the story or the 1-40 build plan. Most of these are data hygiene or stale prose where canon already says which side wins.

## Major

### 1. Consumable catalogue overwrites potion effects, cooldown and meal duration
Type: data-mismatch. Severity: major.

What is wrong: `data/consumable_contracts.csv` (rev 2026-10-18) disagrees with `data/items.csv` and ch01 in four ways.
1. All ten alchemy brews become flat instant heals of 21-30%. That wipes out their named effects in items.csv: poison cleanse, shield, cold resistance, poison resistance, heal-over-time, breath minutes, fire resistance and knockback resistance.
2. The shared potion cooldown is 60 s. items.csv and ch01 say 30 s.
3. Meals last 1200 s. items.csv says 1800 s, and ch01 says thirty minutes.
4. There are only two stack groups, meal and potion. The 180 s ward brews sit in "potion" with the 60 s cooldown, so drinking a ward blocks healing. Ch01 allows one meal and one drink, and keeps utility brews separate.

items.csv also leaves 30 of 40 meal effects and 20 of 30 brew effects blank. For those items the contract is the only definition. Ch57 lists the contract file but gives no values. No chapter, dated source, decision-log entry or open question settles this. Both files are canon data.

Evidence:
- `01-Game-Rules.md:41` "Healing potions share a thirty-second recovery"
- `01-Game-Rules.md:41` "lasting thirty minutes of active play"
- `03-Items-Crafting-and-Economy.md:33` "potions restore 20% plus 1% per band"
- `data/items.csv` M_ALCHEMY_02 Clearwater Tonic, effect "poison cleanse", shared_recovery_seconds 30
- `data/consumable_contracts.csv` USE_M_ALCHEMY_02, instant_restore_max_health_percent 22, shared_cooldown_seconds 60
- `data/consumable_contracts.csv` USE_M_COOKING_01 duration_seconds 1200, against items.csv M_COOKING_01 at 1800
- `data/consumable_contracts.csv` stack groups are only "meal" (40 rows) and "potion" (30 rows); every MAT_xx_WARD_BREW is in "potion"

Suggested fix: regenerate the contract from the items.csv effects. Keep each brew's named effect. Use 30 s for the healing-potion shared cooldown and 1800 s for meals. Add a separate drink or utility stack group so ward brews do not block healing. Fill the 50 blank effects. Point 1 is clearly a generation error. Points 2 and 3 only need the prose values (30 s, 30 min) confirmed when the file is rebuilt.

Needs Tyler: no.

## Minor (touch the level 1-40 build)

### 2. Global attack cadence: ch01 says 0.8 s, ch55 and the opening data say 1.5 s
Type: contradiction (stale text plus a wrong open-question premise). Severity: minor.

What is wrong: OQ 11 says canon defines no global cooldown. That is not true. Ch55 and the opening warrior contracts set a 1.5 s offensive GCD with a 0.15 s input queue, and acceptance case OPEN_EXTRA_06 tests for it. Ch01 still says global action recovery is 0.8 s and was never updated. Ch55 is newer and more specific, so 1.5 s already governs, and it matches OQ 11's provisional default. Ch01's 0.8 s is either stale or means the post-action lock. If it is the lock, it is close to OQ 11's suggested lock of at most 0.7 s. Nothing being built is affected today.

Evidence:
- `01-Game-Rules.md:37` "Global action recovery is 0.8 seconds"
- `55-First-Playable-Design-Completion.md:98` "All offensive actions share the specified 1.5-second cadence"
- `data/opening_closure_acceptance.csv` OPEN_EXTRA_06 "One 1.5-second offensive cadence and one authoritative hit"
- `OPEN-QUESTIONS.md:23` (OQ 11) "Canon defines neither"

Suggested fix: rewrite OQ 11 so it cites ch55's 1.5 s GCD as canon. Record ch01's 0.8 s as the only open part: is it the animation lock, or stale text? Keep the GCD and the lock as two separate data values. State that weapon_profiles' basic_recovery_multiplier scales the basic or auto-attack recovery, because ch55 fixes the GCD at 1.5 s with no haste in the first calibration. Then fix ch01.

Question for Tyler: is ch01's 0.8 s the after-swing lock (versus the suggested 0.7 s), or old text to delete?

### 3. Level-40 "small shortfall" top-up is really about 35% of the XP
Type: player-experience. Severity: minor.

What is wrong: ch20 budgets main-quest XP at 65% of each level interval on purpose. Combat and side quests supply the rest. So getting XP from outside the main arc is designed, not a gap. The problem is narrower. Ch25 and the MQ07 floor rule promise that the level-40 top-up only fixes a small shortfall. With a 65% main budget, a player who skips optional content reaches about level 34 from main quests alone. That is 75,713 XP against 116,480 needed. Unless ordinary combat on the main route gives about 40k XP, the "small" top-up is about a third of the XP to level 40. Nobody has estimated route combat XP, and ch20 says its numbers are not a measured leveling time. Across the whole game, main quests give 977,907 XP against 1,504,470 for level 100.

Evidence:
- `25-Equipment-and-Companion-Details.md:58` "only if its ordinary earned XP has left a small shortfall"
- `20-World-Activities-and-Pacing.md:47` "Main arc XP budgets 65% of its recommended interval"
- `data/main_quests.csv` class_xp MQ01-MQ07: 774 + 2,044 + 6,038 + 11,357 + 18,459 + 27,346 + 9,695 = 75,713
- `data/xp_curves.csv` class level 40 cumulative_xp 116480; level 34 starts at 75,691

Suggested fix: count the main-route encounters for MQ01-MQ07 and price them with the ch20 combat formula (to_next/35 each, elites x2, bosses x5). Then either raise the MQ01-MQ07 XP budget, or change "small shortfall" in ch25 to the real expected size. No extra floors at 60 or 80 are needed, because ch20 makes the later mix deliberate.

Question for Tyler: should main quests alone carry players to level 40, or is a big top-up there fine?

### 4. Big prices far exceed modelled income (mount, class switch, flight, Champion mounts)
Type: scope-risk (extends OQ 2 and GAP10). Severity: minor.

What is wrong: main-quest money adds up to about 7.7 gold after MQ04, 18.8 gold at level 40 and 108 gold at level 100. The prices are much bigger. The ground mount is 30 gold at level 20. The class switch costs 20 + 2 x level gold. First flight is 160 gold. Each Champion-rank mount is 60 gold. Canon already calls these draft starting values. Ch20 asks for three test routes that track money, and ch49 GAP10 makes economy pace a playtest gate. So the gap is known. What is new is that it reaches past the first mount (OQ 2) to the class switch, flight and Champion mounts, and that nobody has sketched income per level band. Note: ch01 line 29 is about riding licences, not the class-switch fee. The fee is on ch01 line 19 and in `data/class_trainers.csv`.

Evidence:
- `data/main_quests.csv` reward_currency_copper MQ01-MQ04 sum 76,800; MQ01-MQ07 sum 188,000; MQ01-MQ20 sum 1,082,400
- `42-Riding-and-First-Flight.md:19` "the draft total is 160 gold"
- `data/class_trainers.csv` fee "20 + 2 * overall level"
- `data/faction_rewards.csv` Champion rows price_gold 60
- `49-Design-Readiness-and-Gap-Ledger.md:45` (GAP10) "Numbers remain starting values"

Suggested fix: fold every big price into OQ 2 as one economy-scale question. Before the three-route playtest, sketch rough income per band: main and side quests, boss silver, contracts and gathering sales. Then set each big price as a number of hours of that income.

Question for Tyler: about how many hours of saving should the mount, class switch and flight each cost?

### 5. Wilderness boss levels and regions disagree between placements and creatures
Type: data-mismatch. Severity: minor.

What is wrong: the dated canon encounter source sets wilderness boss level bands. `data/placements.csv` matches it (W01 is 18-25, which fits side quest S79 at 17-24). The level column in `data/creatures.csv` for named bosses is just 10 x material band (Tervuun 30, Veshuk 60, Veyrusk 70). That is a tier placeholder, and it contradicts the source. The region tags in placements.csv are wrong against the same source. W03 belongs in R03, W06 in R06 and W08 in R08. P10 sits inside the R08 dragonite range but is tagged R05. The tags look like nearest-anchor output. W06's spot (510,1810) is far from R06, so it needs moving, not just retagging. Loot tables use "5 + 2 x encounter level", but no boss record holds a single encounter level. In the 1-40 build this touches W01/S79 and W02. Every placement row is still marked "designer candidate", so this is cleanup with the answer already in canon.

Evidence:
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md:65-74` "hunt around 18–25" for W01
- `data/placements.csv` W01 Tervuun level [18, 25], against `data/creatures.csv` CR021 level 30
- `data/side_quests.csv` S79 levels [17, 24]
- `data/placements.csv` W06 Veyrusk region R01, against `data/creatures.csv` CR012 region R06
- `data/placements.csv` W08 Vaelkir R05, against `data/creatures.csv` CR015 R08
- `data/placements.csv` P10 region R05, but P10 lies inside DRAGONITE_RANGE (R08) in `data/dragonite_homeland.csv`
- `data/loot_tables.csv` LOOT_W01 currency_silver "5 + 2 * encounter level"

Suggested fix: add one explicit level per boss to `data/wilderness_bosses.csv` (for example the low end of the band, or the player's level clamped to the band). Use it for loot, XP and spawning. Relabel the creatures.csv boss level as a tier. Fix the region tags for W03, W06, W08 and P10, and move W06 near R06.

Needs Tyler: no.

### 6. Wilderness boss multipliers disagree with ch09
Type: data-mismatch (extends OQ 37). Severity: minor.

What is wrong: ch09 sets wilderness bosses at 10x health and 1.3x damage. All ten wilderness boss species in creatures.csv (CR011, CR012, CR014, CR015, CR018, CR020, CR021-CR024) carry 8x and 1.2x. `data/wilderness_bosses.csv` has no multiplier column, so the build will use 8 / 1.2 unless told otherwise. This is the same kind of clash as OQ 37, which today names only the D01/D02 dungeon bosses. D13's 10 / 1.3 is already in OQ 37, so it is not new. At most, OQ 37 could note that 10 / 1.3 matches ch09's wilderness numbers, not its dungeon numbers (12 / 1.4). W01 Tervuun is inside the 1-40 build.

Evidence:
- `09-Encounters-and-Loot.md:81` "Wilderness bosses use ten times ordinary health, 1.3 times ordinary damage"
- `09-Encounters-and-Loot.md:79` "twelve times equal-level base health and 1.4 times"
- `data/creatures.csv` CR021 Tervuun health_multiplier 8, attack_multiplier 1.2

Suggested fix: widen OQ 37 to cover wilderness bosses, with the options 8 / 1.2 (species row, the current provisional rule) or 10 / 1.3 (ch09). Add multiplier columns to wilderness_bosses.csv once Tyler picks.

Needs Tyler: only through OQ 37 (no new question).

### 7. Player-market fee is 2% in ch01 but 3% in ch29 and the data
Type: contradiction. Severity: minor.

What is wrong: ch01 says the trade-board fee is 2% of the sale. Ch29 and two rows of `data/commerce_rules.csv` say 3%. No decision or open question covers it. Ch29 and the data are the detailed contract the code will use.

Evidence:
- `01-Game-Rules.md:61` "Board fee is 2 percent of sale value, paid on success"
- `29-Shops-and-Player-Trade.md:25` "a three-percent fee only on completed sales"
- `data/commerce_rules.csv` COMMERCE_FRACTION "floor(total copper times 0.03)"

Suggested fix: change ch01 to 3 percent. This is a wording fix.

Needs Tyler: no.

### 8. Crafting queue length: chapters say 10 jobs, contract says 20
Type: data-mismatch (stale prose). Severity: minor.

What is wrong: ch01 and ch38 still say the craft queue holds ten jobs. The newer October 18 contract sets a queue limit of 20 and a batch limit of 99, and every station points to it. Ch57 makes that contract govern, and both chapters' footers defer to ch57. So 20 is the working value. Builders of the crafting HUD should use 20 queued jobs and 99 per batch. The chapters are just stale.

Evidence:
- `01-Game-Rules.md:67` "Queue length is ten jobs"
- `38-HUD-Menus-and-Interaction-Design.md:43` "A queue has ten jobs"
- `data/craft_transaction_contract.csv` queue_limit 20, batch_limit 99
- `57-` (ch57) line 19 "Every batch uses CRAFT_TRANSACTION_V1"

Suggested fix: change "ten" to "twenty" in ch01 and ch38, and mention the 99-per-batch cap, or point to the contract.

Needs Tyler: no.

### 9. Bonus outputs (rough gems, seeds, fibre) exist only in prose
Type: data-mismatch. Severity: minor.

What is wrong: canon prose promises a 20% rough-gem bonus on each mining harvest and a 25% seed bonus on each herb harvest. The node data does not hold these bonuses. In `data/resource_node_contracts.csv`, extra_outputs is empty on all 128 Mining rows and all 182 Foraging rows. It is used only for Hunting protein. No other catalogue holds a bonus-chance field. Fibre is described two ways. Ch22 calls it a one-unit bonus with every herb. `data/material_acquisition.csv` makes it a separate harvest of three fibre every eight seconds. Gathering is part of the starting area, so this affects the 1-40 build.

Evidence:
- `20-World-Activities-and-Pacing.md:11` "three ore and an independent 20% rough-gem chance"
- `22-Material-Uses-and-Service-Economy.md:3` "Foraging yields one same-band fiber from mature stem patches"
- `data/resource_node_contracts.csv` SK03 and SK10 rows extra_outputs empty; SK13 rows {"MAT_xx_PROTEIN": 1}
- `data/material_acquisition.csv` SOURCE_MAT_01_FIBER "three fiber per eight-second harvest"

Suggested fix: add chance-weighted bonus outputs to the Mining and Foraging rows, for example a rough gem at 0.20 and a seed at 0.25. Pick one fibre model. The data's separate fibre harvest is more detailed, so rewrite the ch22 sentence to match it.

Needs Tyler: no.

### 10. Ch22 recipe compositions do not match recipes.csv
Type: data-mismatch (stale prose). Severity: minor.

What is wrong: ch22 line 5 gives old armour and weapon recipes. The October 18 recipes.csv uses plate, fitting and plank forms with different counts and stations. Coat and legguards are 3 plate + 2 cloth + 1 leather at the forge. Gloves, boots and mantle are 2 cloth + 2 leather + 1 fitting at the bench. A bow is 2 plank + 1 cloth + 1 crafting assembly. A crossbow is the bow plus 2 fitting. A shield is 2 plate + 2 plank + 1 leather. The ch57 note in ch01 and ch03 already makes the catalogue win, so this is stale text, not a design conflict. Ch22 has no such banner of its own.

Evidence:
- `22-Material-Uses-and-Service-Economy.md:5` "A coat, gloves, legguards or mantle uses two cloth"
- `data/recipes.csv` EQ_01_COAT inputs MAT_01_PLATE 3, MAT_01_CLOTH 2, MAT_01_LEATHER 1
- `data/recipes.csv` EQ_01_BOOTS inputs MAT_01_CLOTH 2, MAT_01_LEATHER 2, MAT_01_FITTING 1

Suggested fix: rewrite ch22 line 5 from recipes.csv, or replace it with a pointer to the catalogue, and add the ch57 banner to ch22.

Needs Tyler: no.

### 11. Habitat plan spawns unique bosses and the dragon as packs of 3-5
Type: gap-missing. Severity: minor.

What is wrong: `data/habitat_plan.csv` and its October 18 successor `natural_wilderness_layout.json` give all 137 habitat rows the same "2 active packs of 3-5", whatever the creature. Solitary and territorial species get packs too. Tervuun, a massive territorial animal, has 7 cells. Orvath, the independent dragon species, has 3 cells. Canon does allow ordinary members of these species, so the D09 rule that the dragon dies once is not broken. But nobody has decided whether dragons of that species roam openly. Vharok (CR005, MQ06) and Vareshan (CR022, W02 boss) have no habitat rows, so W02 has nowhere to respawn "a different individual". Ch09 promises clearly marked territories, but the habitat data has no unique-territory record. Tervuun (W01) and W02 are in the 1-40 range.

Evidence:
- `data/habitat_plan.csv` CR016 (Orvath) active_packs 2, pack_size [3, 5], 3 cells
- `data/habitat_plan.csv` CELL_53_CR021 (Tervuun) active_packs 2, pack_size [3, 5]; 7 cells in total
- `09-Encounters-and-Loot.md:57` "The dragon dies on first canonical defeat"
- `data/habitat_plan.csv` has no CR005 or CR022 rows

Suggested fix: set pack size by role (solitary, pair, pack). Add single boss-territory records for W01-W10. Add habitats for CR005 and CR022.

Question for Tyler: should wild dragons of Orvath's kind roam the open world, or only appear in D09?

## Minor (past level 40, or documentation only)

### 12. Dungeon boss creature levels fall outside their dungeon bands
Type: data-mismatch. Severity: minor.

What is wrong: dungeon boss levels come only from creatures.csv, which has one level per species. Several land outside their dungeon's band. D04 [42-45] and D14 [40-45] use Zhesvara at 50. D06 [54-59] uses Aelkora at 60. D07 and D16 [61-65] use Veyrusk at 70. D09 [70-78] uses Orvath at 80. D10 [75-79] uses Esharu at 80. Only D15 has its own encounter-level rows. The world level policy wants an explicit level inside each band. All 1-40 dungeons (D01, D02, D03, D13) are in band, so this is not urgent. The opening scavengers are already handled in ch44.

Evidence:
- `data/dungeons.csv` D07 levels [61, 65] boss CR012; `data/creatures.csv` CR012 level 70
- `data/dungeons.csv` D09 [70, 78] boss CR016; CR016 level 80
- `data/dungeons.csv` D14 [40, 45] boss CR007; CR007 level 50
- `data/world_level_policy.csv` "Each spawn archetype has an explicit level inside the region's band"

Suggested fix: add an encounter_level column to dungeons.csv, filled the way D15's variants already are. Treat the creatures.csv level as the default for ordinary wildlife only.

Needs Tyler: no.

### 13. D10 boss teach and phase text belong to a different creature; D11 captain has no record
Type: data-mismatch. Severity: minor.

What is wrong: D10's boss, Esharu (CR019, "Storm Roost Dominant"), is correct. But D10's first teach and its boss phase response copy the warning and counter of a different creature, Esharuun (CR020). Esharu's own tell is a forward discharge with an alcove counter. So the boss record and its teach text describe different animals. Separately, D11's lesser threat "Salvage captain" has no actor or creature record. D03 and D11 bosses are already linked through boss_actor, and the optional D04 boss is deliberate.

Evidence:
- `09-Encounters-and-Loot.md:61` "Feathers and crest illuminate a coming sweep"
- `data/creatures.csv` CR020 warning "The crest lights from rear to front before a sweep"
- `data/creatures.csv` CR019 warning "Feathers rise and crackle before a forward discharge"
- `data/dungeons.csv` D11 minor threat "Salvage captain"; no matching row in `data/special_encounter_actors.csv`

Suggested fix: rewrite D10's teach and phase text to Esharu's discharge tell and alcove counter, in ch09 and dungeons.csv. Add a salvage-captain actor row.

Needs Tyler: no.

### 14. Late fishing depends on five nodes in one region
Type: gap-missing. Severity: minor.

What is wrong: in resource_node_contracts.csv, fishing tiers 6-10 have exactly one node each, all in R04 (cells 71 and 72), each giving 1 fish per 300 s. There is no fishing at all in R05-R11. Ch21 already says the old R06/R08 fishing records lack water and stay unresolved, but no replacement is planned. Ch21 also says fishing stops at band nine, but the data now has a tier-10 node. Relic Recovery is fine. Its finite nodes are deliberate, and commissions cover the lower tiers.

Evidence:
- `data/resource_node_contracts.csv` SK01 tiers 6-10: CELL_71_FISHING_1-3, CELL_72_FISHING_1-2, all R04
- `21-Resource-and-Habitat-Placement.md:15` "Fishing currently stops at band nine"

Suggested fix: add fishing nodes for tiers 6-10 at water in the regions those tiers belong to, settle the R06/R08 records, and update ch21 line 15.

Needs Tyler: no.

### 15. Band-10 gear needs level 100, so the final arc is fought in band-9 gear
Type: player-experience. Severity: minor.

What is wrong: band-10 gear and the T10 upgrade need level 100. The only tier-10 nodes are in R11 [94-100], the region of MQ19 [94-97] and MQ20 [97-100]. Players gather and craft tier-10 materials from 94 but cannot wear the result until 100. Most of the finale is played in band-9 gear (equip 85), and the MQ18-MQ20 item-choice rewards mostly resolve to band 9. A player who does side content can hit 100 during MQ20, so it is not strictly after the story. R11 also mentions a later calmer return, so a post-campaign tier may be deliberate. Canon does not say.

Evidence:
- `01-Game-Rules.md:47` "require character levels 1, 10, 20, 30, 40, 50, 60, 70, 85 and 100"
- `data/upgrade_recipes.csv` UPGRADE_T10 character_level 100
- `data/regional_resource_tiers.csv` R11 [94, 100] tiers [10]
- `data/main_quests.csv` MQ19 [94, 97], MQ20 [97, 100], reward "equip-level item choice"

Suggested fix: either state that band 10 is endgame or post-campaign gear, or lower the band-10 and T10 gate to about 94 so the top tier is used in the finale.

Question for Tyler: should the top gear tier be usable in the final battle (about 94), or only at 100?

### 16. Eshavorn flying mount: duplicate vendor row, Asgard Champion reward, no aquatic rules
Type: gap-missing. Severity: minor.

What is wrong: selling Eshavorn at both the elven first-flight aerie and the Asgard Champion counter is deliberate, and a no-duplicate rule keeps them apart. Its region tag R10 is its cultural home and is correct. Three things remain. First, Asgard's Champion reward is a mount most players will already own by 65, while every other faction gets a unique one. Second, `data/vendor_stock.csv` has a stray row VENDOR22_MOUNT07 on a general mount vendor. It duplicates the faction counter and has no acquisition rule. Third, Orushai is an aquatic mount, but ch26 gives speeds only for ground (1.6x/1.9x) and flight (2.4x). Nothing sets its water speed, licence or underwater behaviour.

Evidence:
- `data/faction_rewards.csv` FAC07_Champion "MOUNT07 plus regional home ornament catalog"
- `data/vendor_stock.csv` VENDOR22_MOUNT07 "matching riding license and Champion faction rank"
- `data/mounts.csv` MOUNT02 Orushai type "aquatic", license_level 20
- `26-Travel-Services-and-Ownership.md:5` "Seven separate cultural mounts are optional sixty-gold Champion purchases"

Suggested fix: give Asgard a distinct Champion reward or an Eshavorn look variant. Delete VENDOR22_MOUNT07 or merge it into the faction counter. Add an aquatic riding speed and licence line to ch26, or treat Orushai as a ground mount that swims at ground speed.

Question for Tyler: should Asgard's Champion reward be a different mount, or a special Eshavorn look?

### 17. Stale counts inside chapter bodies, and no prose for D13-D16
Type: data-mismatch. Severity: minor.

What is wrong: several chapter bodies give old counts: 12 dungeons, 48 rooms, 33 vendors, 2 Nalo stock rows and 119 southern resource candidates. The catalogues now have 16, 64, 34, 1 and 101. Each chapter's footer marks old counts as historical, and ch57 has the right totals, so canon does not contradict itself. But agents keep quoting these lines. More important, D13-D16 have room and encounter data but no section in ch09 or ch18. Only a short mention exists in ch57. Also, `validation-last-run.txt` is a stale log. It shows 12 dungeons and 48 rooms while VALIDATION.json from the same run shows 16. VALIDATION.json itself counts opening_handoff_manifest as 23 when the CSV has 21 rows.

Evidence:
- `09-Encounters-and-Loot.md:3` "Twelve dungeon routes, ten optional wilderness bosses"
- `18-Dungeon-Rooms-and-Attack-Timelines.md:3` "Forty-eight authored rooms define the twelve destination routes"
- `14-Vendors-Factions-and-Services.md:3` "Thirty-three vendor services"; `data/vendors.csv` has 34 rows
- `21-Resource-and-Habitat-Placement.md:13` "There are 119 candidates south of Z2300"
- `validation-last-run.txt` asset_requirements 1343, crafting_paths 818, dungeons 12

Suggested fix: update the numbers in place. Write D13-D16 sections for ch09 and ch18 from dungeon_rooms.csv (D13 is in the 1-40 range, so do it first). Regenerate or retire validation-last-run.txt, and fix the manifest count.

Needs Tyler: no.

### 18. Dungeon room data: D01-D12 lack per-room encounters and the return edge
Type: build-plan. Severity: minor.

What is wrong: the D01-D12 rooms (48 rows) have no per-room encounter data and no revision tag. D13-D16 carry encounter JSON. D01-D12 also have no clear-triggered return edge. Each has only 3 linear connections, while D13-D16 have a fourth ROOM04-to-ROOM01 edge that needs the clear. The return shortcut for D01-D12 exists only in ch18 prose, and their encounter numbers exist only at dungeon level. The coordinate format differs only in the CSV export. The JSON file uses one format for all 64 rooms, so a loader is fine. D01, D02 and D03 are in the 1-40 build, so this matters for the dungeon greybox.

Evidence:
- `data/dungeon_rooms.csv` D01_ROOM01 local_center "[0, 0, 0]", encounter empty
- `data/dungeon_rooms.csv` D13_ROOM02 encounter "{"ordinary_packs": 2 ..."
- `data/dungeon_room_connections.csv` D01 has 3 edges; D13_EDGE04 ROOM04 to ROOM01, requires_clear True

Suggested fix: backfill per-room encounter JSON for D01-D12 from ch09 and ch18, and add a ROOM04-to-ROOM01 requires-clear edge to each, in the consolidated-v1 schema. Optionally re-export the CSV with one bracket style.

Needs Tyler: no.

## Coverage note

Checked by script (row counts, formulas, cross-references): every CSV under `data/`, plus gathering_equipment_contract.json, terrain_fit.json (summary), VALIDATION.json and latest-review.json. That includes items, recipes, crafting paths, skill and class level books, XP curves, class abilities and contracts, quests and stages, opening build data, dungeons, rooms and connections, creatures and attacks, wilderness bosses, placements, habitats, regions and resource tiers, world level policy, resource nodes and patches, material acquisition, consumables, craft and station contracts, upgrades, licences, mounts, factions, vendors and stock, commerce, loot, rarity, death recovery, companions, weapon profiles, cinematics and peoples.

Chapters read in full: 00, 01, 02, 03, 05, 07, 09, 18, 20 (activity table), 21, 22, 26, 29, 34, 42, 43, 57, 60. Partly read or grepped for numbers: 04 (all 168 ability lines parsed against the CSV, no mismatches), 08 (all quest headers and levels plus all 93 side quests; regions and stage counts match), 13, 14, 25, 30, 32, 35, 36, 37, 38, 41, 44, 45, 48, 54, 55, 58, 59. Only grepped for numbers: 06, 10-12, 15-17, 19, 23, 24, 27, 28, 31, 33, 39, 40, 46, 47, 49-53, 56. Not opened: the `sources/` story decision files (except where cited above) and the HTML viewers.

Also read OPEN-QUESTIONS.md, studio/DECISION-LOG.md and docs/specs/rebuild/ to avoid repeating known items. OQ 2, 11, 37 and 38 overlap, and the findings above say where they add new cases.

Checked and consistent (no finding): XP curve formulas; base health and attack formulas; 50 tree points and 120 investments; ability numbers between ch04 and the data; the upgrade-tier formula; faction thresholds; Varushi licence 12 + 18 gold; Mother commissions 20 gold; MQ01/MQ02 totals of 774 / 2,044 XP and 12,000 / 16,000 copper; level 8 at 2,818 XP; catalogue counts 1,145 / 968 / 736 / 130 / 170 / 1,700 / 700 / 168 / 196 / 120 / 93 / 64 / 52; 24 + 18 opening acceptance cases; clash timeline 6 / 12 / 4 s; companion numbers; rarity weights; vendor price equals item value; no vendor arbitrage loop.

Every finding was checked a second time against canon. Severities and claims were cut back where the check showed canon already settles the point.
