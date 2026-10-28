# Canon audit: items and economy

Area: items, crafting, shops, money, gathering supply, mounts and housing prices.
Date: 2026-10-28. Audit only. No canon file was edited.
Canon is `docs/review/full-game-design/` (chapters 00-60, `data/`, and sources dated 2026-10-16 or later). Newest dated Tyler decision wins.
Known open questions (OQ 1-46) are only repeated here when this audit adds something new.
All money and hour figures are paper estimates from catalogue values. They are untested in play.

Severity counts: 0 critical, 3 major, 22 minor.

---

## MAJOR

### 1. Band 2 and 3 upgrade components cannot be obtained, so T2/T3 upgrades are impossible in the 1-40 build
Type: gap-missing. Severity: major.

What is wrong:
Upgrades T02 (level 10) and T03 (level 20) need BOSS_COMPONENT_02 and _03. You only get a component by trading a boss claim (BOSS_TOKEN_xx) at a quartermaster. No quartermaster takes band 2 or band 3 claims. The only ones are VENDOR08 in R03 (bands 4-5), VENDOR14 in R06 (6-7), VENDOR19 in R09 (8-10) and VENDOR23 in R11 (9-10).
The claim item says it works "at any public quartermaster", so that text is wrong for bands 1-3.
The first quartermaster is in R03, which is levels 40-45. So T04 (level 30) is also delayed to level 40, even though R02 bosses hand out band 4 claims earlier.
BOSS_COMPONENT_01 and BOSS_TOKEN_01 are dead items. No recipe uses component 01, and ch03 says first-tier items need no component. Band-1 bosses still drop a band-1 claim.
Severity is major, not critical: new band gear still drops from bosses, so core progression does not depend on upgrading.

Evidence:
- `data/upgrade_recipes.csv:2` - UPGRADE_T02 needs "BOSS_COMPONENT_02": 1 at level 10.
- `data/vendor_stock.csv:227-228` - VENDOR08 exchanges only BOSS_COMPONENT_04 and _05.
- `data/vendor_stock.csv:353-354, 465-467, 537-538` - the other three quartermasters, bands 6-10 only.
- `data/items.csv:750` - "Exchange for one same-band component at any public quartermaster."
- `data/regions.csv:4` - R03 is levels [40, 45].
- `03-Items-Crafting-and-Economy.md:29` - "First-tier items require no upgrade component."
- grep: BOSS_COMPONENT_01 appears only at `data/items.csv:734`; no recipe uses it.

Suggested fix:
Let every quartermaster take every band (01-10), which matches the "any public quartermaster" text. Or add a band 1-4 claim counter in R01/R02 (for example the Free Town Assembly counter VENDOR_FAC01, or Deme Vale's depot). Then either retire BOSS_COMPONENT_01 and BOSS_TOKEN_01, or have band-1 bosses issue a band-2 claim instead.

### 2. Crafting loses money: 325 recipes output less value than their inputs, against "processing may earn a profit"
Type: contradiction. Severity: major.

What is wrong:
Of 968 recipes, 325 give an output whose catalogue value_copper is lower than the sum of its inputs (26 break even, 617 gain).
Example: REC_METAL_01 takes 3 Veyrite Ore (20 each) plus 1 kindling (20) and makes one Veyrite Stock worth 20. Vendors sell both ore and stock at 20, so buying the stock is always cheaper than making it.
Finished gear has the same problem. Veyrite Longsword is worth 120, but its raw path is about 19 materials at 20 each, about 380 copper.
Cut gems are worth less than rough stones from band 2 up: rough Senovar 60, cut Senovar 56; rough Auroven 1500, cut Auroven 920.
This goes against ch29's own rule that processing may earn a profit.
The small vendor resale caps on crafted goods are not the bug. Ch57 adds them on purpose to block buy-craft-sell loops. Keep them.
Not in OPEN-QUESTIONS. GAP10 only says economy numbers are starting values. That does not cover a systematic inversion in the generator.

Evidence:
- `data/recipes.csv:2` - REC_METAL_01: M_MINING_01: 3, M_FIREMAKING_01: 1, gives 1 stock.
- `data/items.csv:32` - Veyrite Stock value 20, cap 4.
- `data/items.csv:164` - Rough Senovar value 60; `data/items.csv:63` cut Senovar value 56.
- `data/crafting_paths.csv:102` - Veyrite Longsword raw path, about 19 materials.
- `29-Shops-and-Player-Trade.md:21` - "Processing may earn a profit because it takes real work".
- `57-...` line 19 - resale capped by "the new conservative raw-cost cap".

Suggested fix:
Regenerate value_copper so each output is worth at least the sum of its inputs times a small labour markup (about x1.1 to x1.3). Make every cut gem worth more than its rough stone. Keep the resale caps proportional so buy-craft-sell loops stay closed. Run an arbitrage check after the change; none exists today.

### 3. Band 2-10 crops and runes are never sold, so Cooking and Alchemy force Farming, and Anima Tending forces Runecraft
Type: contradiction. Severity: major.

What is wrong:
vendor_stock.csv sells band-1 crops (M_FARMING_01) and band-1 runes (M_RUNECRAFT_01) at first-family supply counters. It has no row for M_FARMING_02..10 or M_RUNECRAFT_02..10.
A script check shows these 18 items are the only recipe inputs with no vendor source. Every other band 2-10 input, ink included, can be bought.
So every band 2+ meal, feast, utility brew and care kit (needs crops), and every band 2+ flow conductor, rune enhancement and decoration (needs runes) can only be made by training Farming or Runecraft yourself, or by buying from players.
Canon says bought or commissioned supplies must stay an alternative to an empty player market. This is a data gap against that rule.
Note: Runecraft does not force Alchemy, because MAT_*_INK is sold.

Evidence:
- `data/recipes.csv` - REC_MEAL_05, REC_BREW_05, REC_CARE_05 use M_FARMING_05.
- `data/recipes.csv` - REC_CONDUIT_05, REC_RUNE_05_*, REC_DECO_05_* use M_RUNECRAFT_05.
- `data/vendor_stock.csv` - VENDOR01_M_FARMING_01 and VENDOR01_M_RUNECRAFT_01 exist; no rows for bands 02-10.
- `22-Material-Uses-and-Service-Economy.md:7` - "Player trade, public merchants and commissions provide alternatives."
- `29-Shops-and-Player-Trade.md:27` - public supplies "remain alternatives to an empty player market".
- `41-...:9` - buying or commissioning ingredients "remains an alternative".
- `38-...:195` - "Missing resources can be bought or commissioned".

Suggested fix:
Add vendor_stock rows for crops 2-10 at the counters that sell band-matched seeds or field tools. Add runes 2-10 at the counters that sell band-matched gem or enhancement stock. Price them at catalogue value (56 to 920 copper).

---

## MINOR

### 4. Two canon catalogues disagree on what the ten Alchemy potions do
Type: contradiction. Severity: minor.

What is wrong:
`data/items.csv` (and hud_item_projection.csv) gives each M_ALCHEMY brew its own effect that matches its name. Clearwater Tonic cleanses poison. Mire Antidote gives 15% poison resistance for 600 s. Deep Breath Flask gives 10 breath minutes. Mist Ward, Ashguard and Stormsteady give cold, fire and knockback resistance. Trail Salve is a shield. Root Renewal is a heal over time. They share a 30 s recovery.
The newer `data/consumable_contracts.csv` (revision 2026-10-18-consolidated-v1, listed in ch57) turns all ten into the same instant heal of 21-30% health with a 60 s potion cooldown.
A builder cannot tell which is right: utility or heal, 30 s or 60 s, one shared slot or not. It matters most for Deep Breath Flask and underwater routes (ch17's 60 s breath rule). status_effects.csv also has no poison entry, so a cleanse has nothing to cleanse.

Evidence:
- `03-Items-Crafting-and-Economy.md:19` - "Mist Ward, Mire Antidote, Root Renewal, Deep Breath Flask".
- `data/items.csv` - M_ALCHEMY_02 effect "poison cleanse"; M_ALCHEMY_07 "supported breath minutes" 10.
- `data/consumable_contracts.csv` - M_ALCHEMY_01..10 all "instant_restore_max_health_percent".
- `data/status_effects.csv` - no poison row.

Suggested fix:
Make consumable_contracts.csv match the items.csv effects (add duration and stack-group per effect type), and add a poison status if the cleanse stays. Or state that consumable_contracts wins and rename the potions as plain healing tiers. No dated Tyler decision picks one, so log it in OPEN-QUESTIONS.

Question for Tyler: Should the ten potions keep their special effects (antidote, breathing, wards), or all be simple heals?

### 5. Market fee and craft queue numbers in ch01 are stale
Type: data-mismatch. Severity: minor.

What is wrong:
Ch01 says the trade-board fee is 2% and the craft queue holds ten jobs. Ch29, commerce_rules.csv and the 2026-10-18 CRAFT_TRANSACTION_V1 contract say 3%, queue 20 and batch 99. The contract even calls 3% the "existing" fee.
Canon order (ch01:110 points to ch57) already makes the newer numbers win, so no decision is needed. But ch01 is the first rules page builders read, and it shows the wrong numbers with no note.
Ch38's crafting screen (line 43, controls at line 193) shows a batch count and a Queue control but no limit.

Evidence:
- `01-Game-Rules.md:61` - "Board fee is 2 percent of sale value".
- `01-Game-Rules.md:67` - "Queue length is ten jobs".
- `29-Shops-and-Player-Trade.md:25` - "a three-percent fee only on completed sales".
- `data/commerce_rules.csv:8,12` - "floor(total copper times 0.03)".
- `data/craft_transaction_contract.csv:2` - queue_limit 20, batch_limit 99.

Suggested fix:
Change ch01 to 3%, queue 20 and batch 99, citing the 2026-10-18 contract. Add the 20/99 limits to the ch38 crafting screen spec.

### 6. Gathering tools are labelled "Crafting" but their recipes are Smithing; Tyler's woodland tools are set to Crafting 10
Type: data-mismatch. Severity: minor.

What is wrong:
50 gathering-tool rows in items.csv (every band of pick, axe, field knife, forage shears and the other SK04 tools) have source "Crafting". Their recipes are SK04 Smithing at the forge. Every other "Crafting" item has an SK05 recipe, and forge-made materials say "Smithing". So these 50 rows are the only mismatch.
Tyler's woodland gather axe and pickaxe are provisionally "Crafting skill 10". Canon makes axes and picks Smithing recipes (REC_TOOL_02_AXE needs SK04 level 11). The spec itself says to change the skill if canon names another, so no question for Tyler. No woodland item rows exist yet.

Evidence:
- `data/items.csv` - TOOL_01_PICK source "Crafting".
- `data/recipes.csv` - REC_TOOL_01_PICK skill SK04, station forge.
- `data/skills.csv` - SK04 Smithing, SK05 Crafting.
- `docs/specs/build-1-40/tyler-woodland-weapons.md:17` - "PROVISIONAL: the requirement is Crafting skill 10".
- `studio/DECISION-LOG.md:27` - Crafting 10 marked provisional.

Suggested fix:
Change those 50 source fields to "Smithing". Add the woodland gather tools as SK04 forge recipes around Smithing 10 and add their item rows.

### 7. Housing has prices but no places, no way to buy a plot and no claim command
Type: gap-missing. Severity: minor.

What is wrong:
Canon prices housing claims (personal plot 24x24 m for 40 gold, hall 48x48 for 200 gold, charter 500 gold) and lists housing parcels as a money sink. It never says how a plot is acquired.
There is no plot or licence item, no vendor_stock row, no claim or purchase command (ui_commands.csv has only plot_place, plot_remove and plot_permissions), no claim control in UI_housing, no plot field in the UI models, and no data marking where plots can go.
Housing is out of the first playable and the required story path (ch55:57, ch59:128), so nothing in 1-40 is blocked. But ch17:27 wants "one housing piece" in the first slice, so it needs a place.
Not part of this finding: the SET01_BLOCK09 size (every block shares the same untuned [18,10,15] placeholder), building items not being sold (they are crafted on purpose), and homestead vs My Home in general (already OQ42 and BU02). The only new angle is where the first housing piece goes.

Evidence:
- `13-Remaining-Systems-and-Content-Rules.md:55` - "A personal plot is 24 by 24 metres for forty gold".
- `01-Game-Rules.md:71` - "Personal homes begin with a modest licensed plot".
- `data/ui_commands.csv` - only UI_CMD_plot_place, _remove, _permissions.
- `17-Launch-Scope-and-Implementation-Order.md:27` - one housing piece in the first slice.

Suggested fix:
Add a plot-licence item, a claim counter (for example Elda's civic room in SET01), claim-zone markers per settlement and wilderness area, and a UI_CMD_plot_claim. Decide where the first-slice housing piece goes.

Question for Tyler: Does the first housing piece go at the family homestead, or on a 40-gold plot bought later in town?

### 8. No place to level Farming from level 1 during the 1-40 build
Type: decision-conflict. Severity: minor.

What is wrong:
New part only. Canon Farming (SK12) starts at level 1 and needs a "cultivated bed". The first meal REC_MEAL_01 needs 2 M_FARMING_01. The Farming perk talks about "owned beds".
OQ42 makes the homestead crops scenery and pushes player plots to BU02, which is still a research proposal. Canon names no other bed. So in 1-40 the player cannot level Farming at all, only buy the bean or seed.
Already logged, not repeated: homestead as scenery (OQ42, which matches ch32:62), and the Velluun Fleece item record (OQ44). One extra note for OQ44: MAT_01_FIBER already fills band-1 fibre.
Dropped as unsupported: crops reserving a station (CRAFT_TRANSACTION_V1 reserves ingredients only) and a public bed in Old Crown Ford (no canon text).

Evidence:
- `data/recipes.csv` - REC_CROP_01 SK12 level 1, cultivated bed, 1500 s.
- `data/recipes.csv` - REC_MEAL_01 inputs M_FISHING_01:1, M_FARMING_01:2.
- `OPEN-QUESTIONS.md` 42 - crops "are living scenery and not interactable".
- `03-Items-Crafting-and-Economy.md:33` - "Crops continue toward maturity offline".

Suggested fix:
Add a note under OQ42: "where are the level-1 cultivated beds before BU02?" Cheapest answer: one small homestead crop bed as the Farming start, reusing REC_CROP_01, with a planted-bed timer object separate from the craft queue.

Question for Tyler: Can the player farm one small bed at the homestead from the start, or should all farming wait for player plots?

### 9. Bartle, the canon traveling merchant, has no shop record or stock
Type: gap-missing. Severity: minor.

What is wrong:
Ch29 gives Bartle (NPC001) optional traveling appearances along the Ford, depot and Confluence route, with the next stop in the journal and local goods for sale. No vendor, stock or shop_experiences row exists for him, and no route schedule.
Two canon files claim it is covered. Ch14:3 says the roster includes traveling appearances, but no row is traveling. mechanics_coverage.csv EC03 marks travelling merchants as addressed by linked catalogs, but there is no catalog.
Essential goods stay at permanent counters, so the opening is not blocked.

Evidence:
- `29-Shops-and-Player-Trade.md:13` - "Bartle's optional traveling appearances follow the Ford, depot and Confluence route".
- `data/vendors.csv` - 34 rows, none for Bartle or NPC001.
- `data/npcs.csv` - NPC001 "Merchant and recurring road friend".
- `data/mechanics_coverage.csv` EC03 - "Addressed by completed baseline rules and linked catalogs".

Suggested fix:
Add VENDOR_BARTLE with stops tied to main-quest progress (Ford after MQ02, depot after the waystation, Confluence after the city arrival), a small band 1-3 local-goods stock, and a shop_experiences card. Correct the EC03 note.

### 10. Faction counters stock only a mount; the other rank rewards and discounts do not exist in data
Type: gap-missing. Severity: minor.

What is wrong:
Canon sets five rank rewards per faction: Initiate tabard, Sworn decorative set (20 gold), Enforcer gear catalog plus service entrance, Champion mount (60 gold) plus ornament set (30 gold), Exalted title plus landmark ornament recipe. It also sets rank discounts of 2/4/6/8%.
Data has only the mount: one row per VENDOR_FAC counter. No tabard, decorative set, ornament, landmark recipe or title flag exists. Discounts are prose only, with no number field or rank-requirement column. The tabard drives the reputation trickle in ch01:95, so that mechanic has no item.
Design is already written; this is data work. Factions are optional and mid-to-late game, so 1-40 is not blocked.

Evidence:
- `13-Remaining-Systems-and-Content-Rules.md:49` - Sworn sells a decorative building style for "twenty gold".
- `data/faction_rewards.csv:4` - FAC01_Champion "MOUNT01 plus regional home ornament catalog".
- `data/vendor_stock.csv:627-633` - VENDOR_FAC01..07, one mount row each.
- `data/vendors.csv` - only the text "rank discounts apply", no number.
- grep "tabard|ornament" in items, recipes, vendor_stock: 0 matches.

Suggested fix:
Add per-faction items and recipes (tabard, decorative set, ornament set, landmark recipe, title flag) and rank-gated stock rows. Add a discount_by_rank field to vendors and a rank requirement column to stock rows.

### 11. Several priced sinks and trade actions have no price or command
Type: gap-missing. Severity: minor.

What is wrong:
Licences are fine: data/licenses.csv has all three with prices and trainers, and the ground-licence purchase step is already OQ40. The appearance service is priced at 2 gold.
What is really missing:
(a) Waypoint fares are a "modest fare" with no price anywhere, but ch38 and acceptance case T_38 require a real fare preview.
(b) Bank expansion "through ordinary purchase" has no price ladder or stock row.
(c) Guild registration is named as a capital service but never priced.
(d) ui_commands.csv has market_post but no command to buy or cancel a listing, no buyback, and no explicit training or licence purchase (vendor_buy may or may not cover trainers).

Evidence:
- `01-Game-Rules.md:29` - "connect settled hubs for a modest fare".
- `13-Remaining-Systems-and-Content-Rules.md:23` - "can be expanded through ordinary purchase".
- `data/ui_acceptance_cases.csv` T_38 - requires the actual fare.
- `data/ui_commands.csv` - vendor_buy, vendor_sell, market_post only.

Suggested fix:
Add a draft fare table per waypoint pair, a bank-expansion price ladder and a guild fee as test prices. Add UI_CMD_market_buy, UI_CMD_market_cancel and UI_CMD_vendor_buyback, plus either UI_CMD_training_purchase or a note that vendor_buy covers trainers. Feed all of these into the budget in finding 12.

### 12. No income-versus-spend budget past level 20
Type: scope-risk. Severity: minor.

What is wrong:
Canon names the income sources: main quests (about 108 gold total), side quests (15 + 2 x level silver each), armed-crew coin (2 + level copper), dungeon and boss silver (5 + 2 x level silver per clear), repeatable local contracts (24-68 silver every 30 active minutes), and selling goods.
Canon also says on purpose that prices are not meant to be covered by quests alone: the level-20 mount is "not automatically affordable", class switches are "a substantial planned expense", and flight is optional. So this is not a proven failure.
What is missing is any target for how many hours each purchase should take. On paper the 45 licence (80 gold) and the 65 flight licence (100 gold, plus a mount) need many hours of contract repeats on top of quest money. Level 20 is already OQ2; the bands past 20 are not logged anywhere.

Evidence:
- `data/main_quests.csv` - MQ01 12000 to MQ20 88000 copper (sum 1,082,400).
- `data/side_quests.csv` - reward silver "15 + 2*completion level".
- `20-...:49` - "armed crews may yield `2 + enemy level` copper".
- `01-Game-Rules.md:29` - "12 gold training plus 18 gold for the mount".
- `26-Travel-Services-and-Ownership.md:7` - "Safe Flight at sixty-five costs one hundred gold".
- `data/class_trainers.csv:2` - fee "20 + 2 * overall level" gold.

Suggested fix:
Add one income/spend budget per 10-level band (quest money, boss and wilderness silver, contract income, realistic gathering income, sinks) with a target hours-to-earn for each licence. Put it in the GAP10 playtest work and tune against it.

Question for Tyler: Should licences at 45 and 65 take a few hours of saving, or a long grind?

### 13. Band-10 gear needs level 100, so it is mostly worn after the finale
Type: player-experience. Severity: minor.

What is wrong:
Tier 10 and all band-10 gear need level 100 (18 Aunoryth weapons and armour plus TRINKET_10). MQ20 runs 97-100 and D12 runs 90-96. So band-10 gear is usable at best for the last fight of MQ20.
It does have a use after the story: side quests S73-S75 are all level 100, R11 covers 94-100, and Tyler's 2026-10-19 decision raises the cap in Arc Two. The gap is that canon never says whether band 10 is meant as after-the-ending and Arc Two gear, or gear for the final arc.

Evidence:
- `01-Game-Rules.md:47` - "require character levels 1, 10, 20, 30, 40, 50, 60, 70, 85 and 100".
- `data/items.csv` - tier 10 equip_level 100 (18 items plus TRINKET_10).
- `data/main_quests.csv` - MQ20 [97, 100].
- `studio/DECISION-LOG.md:10` - "Arc Two raises it".

Suggested fix:
Either lower T10 to about 92-95 so it serves the final arc, or write one line in ch01 saying band 10 is cap-level gear carried into Arc Two.

Question for Tyler: Should the top gear tier be wearable in the final story chapter (about level 92-95), or stay after-the-ending gear?

### 14. Fishing tiers 6-10 have one spot each in the whole world, and the data disagrees on where they are
Type: gap-missing. Severity: minor.

What is wrong:
Fishing tiers 6-10 each have exactly one school, all in R04 Stillwater (count 1, respawn 300 s). Tier 5 has two. Every other gathering skill has 14-36 nodes per tier at tiers 6-10.
The data files disagree on where expert fishing lives. skill_band_contracts.csv puts fishing bands 6-10 in R05, R07, R08, R09 and R11. crafting_world_plan.json says expert fishing "returns to Stillwater water".
Lower-tier fish still give full XP within 20 levels (ch01:21), so Fishing 51-60 is a few hours, not dozens. The real squeeze is bands 8-10, where only 1-3 nodes are in the full-XP range.
Ch21:17 already says node counts are not certified, and this is outside the 1-40 build. Seeds and rough gems also have one guaranteed site per band (fiber, stone, clay and sand counts not re-checked).

Evidence:
- `data/material_acquisition.csv` - SOURCE_M_FISHING_06..10, one node each, respawn 300.
- `data/resource_node_contracts.csv` - CELL_71_FISHING_1-3, CELL_72_FISHING_1-2, all R04.
- `data/skill_band_contracts.csv` - fishing bands 6-10 primary regions R05, R07, R08, R09, R11.
- `21-Resource-and-Habitat-Placement.md:17` - data do "not certify node counts".

Suggested fix:
Pick one home for expert fishing and make the band contract and node list agree. Place 5-8 schools per tier 6-10, using real water in R05-R11 where it exists (ch21:25 notes six old R06/R08 records with no water). Add 2-3 sites per band for seeds and rough gems. Re-run the hours-per-band estimate.

### 15. Only three Veyrite ore seams in the world, all about 3 km from the homestead
Type: player-experience. Severity: minor.

What is wrong:
There are only 3 tier-1 Veyrite seams, all in R01. Each gives 3 ore in 10 s for 15 XP with a 300 s renewal. Mining 11 needs 2253 XP, about 150 extractions, so at least about 4.2 hours with perfect renewal and no travel.
Two seams sit near x -250 to -425, z 3800-4000. The third is about 3.3 km west. The homestead (SITE_OPEN_HOME, -1496, 904) is about 3 km south of all of them, so the start area has no ore.
Crafting is not blocked: 11 vendors sell Veyrite Ore at 20 copper. This is a Mining pacing problem. Canon already says node counts and training density need measured play, so treat it as a tuning default. No open question covers it.

Evidence:
- `data/resource_node_contracts.csv` - M_MINING_01: CELL_74_MINING_1, CELL_74_MINING_3, CELL_84_MINING_2.
- `data/skill_level_book.csv` - SK03 level 11 at 2253 XP.
- `36-...:37` - "regional training density and minutes per activity need measured play".
- `docs/specs/rebuild/STEP1-REVIEW.md:11` - "It takes too long, has no feedback and no reward feel".

Suggested fix:
In the gathering redo, add 6-10 more tier-1 seams in R01, some within walking distance of the homestead (the pilot already fits 3 there). Or shorten band-1 renewal to about 120 s. Re-time against the 3-swing gather from 2026-10-27.

### 16. Shops never sell equipment for bands 3, 6 and 10, or enhancements for bands 1-3
Type: player-experience. Severity: minor.

What is wrong:
Equipment shops sell bands 1, 2, 4, 5, 7, 8 and 9 only. R02 has supply and materials vendors carrying band 3 but no equipment counter. A non-crafter at levels 20-29 gets new gear only from boss drops.
Gem, rune and decoration enhancements are first sold at band 4 (Nessa Coil, R03). Items gain their first slot at T2 (level 10), so bands 1-3 enhancements come only from crafting or players.
Not a canon break: ch13's armour-around-40 promise is met by band 5 at Rovan Pike, items.csv lists the skipped bands as "crafted or eligible boss pool", and slots do not have to be filled. It is a pacing gap.

Evidence:
- `data/vendor_stock.csv` - EQ_ prefixes 01, 02, 04, 05, 07, 08, 09 only; GEM/RUNE/DECO bands 4-9.
- `01-Game-Rules.md:49` - "At T2 equipment gains one enhancement slot".
- `data/vendors.csv` - VENDOR02 equipment [1, 2], VENDOR06 [4, 5].

Suggested fix:
Add band 3 to Orla (R01) or an R02 equipment row, band 6 to an R04/R05 counter, band 10 to an R11 counter. Add band 1-3 gem and rune enhancements to Sella or Orla.

### 17. Top rarities have no armour affix choice: S and Legendary get 4 affixes, armour has exactly 4 eligible stats
Type: gap-missing. Severity: minor.

What is wrong:
Six affixes exist and no stat may repeat. Armour can take only health, armour, haste and resist. So S and Legendary armour (4 affixes) always get the same four affix types, and A armour picks 3 of 4. The only choice left is which element RESIST covers.
Pieces still differ by base armour, band, enhancements and the Legendary signature. Canon also does not say whether two RESIST affixes on different elements count as a "repeated identical stat". Weapons are fine (4 of 5).

Evidence:
- `data/equipment_affixes.csv` - 6 rows: HEALTH, POWER, ARMOR, CRIT, HASTE, RESIST.
- `data/rarity_rules.csv` - S affixes 4, Legendary 4.
- `25-Equipment-and-Companion-Details.md:26` - "No repeated identical stat or destructive reroll."

Suggested fix:
Add 2-4 armour-eligible affixes (for example healing received, guard strength, resource regen), or state that RESIST may repeat for different elements. Run new affixes through the ch12 capped-stacking check.

### 18. Hunting products don't match their creatures
Type: data-mismatch. Severity: minor.

What is wrong:
(1) M_HUNTING_10 "Vaelkir Carapace" (band 10) comes from CR015 Vaelkir, a giant hunting bird at material band 8. A bird has no carapace, and the band is two too high.
(2) M_HUNTING_05 "Veshuk Scale" (band 5) comes from CR024 Veshuk, material band 6.
(3) M_HUNTING_09 "Esharu Flight Filament" (band 9) comes from CR019 Esharu, material band 8.
(4) Kelvran, Kharusk, Lysarel and Zharal (sources of hunting 02, 03, 04 and 08) have no creature rows.
Each breaks the catalogue's own rule that source anatomy must match the creature record. Hides from a species that also has a named boss individual are intended and not a defect.

Evidence:
- `data/items.csv:131` - "M_HUNTING_10,Vaelkir Carapace,hide,91".
- `data/creatures.csv:16` - CR015 Vaelkir, "Giant western hunting bird", band 8, level 80.
- `data/creatures.csv:25` - CR024 Veshuk, band 6.
- `data/native_resource_names.csv:91` - anatomy and habitat "must match the creature record".

Suggested fix:
Re-align hunting bands to each creature's material band. Rename the Vaelkir product (for example a flight plume or quill). Add creature records for the four missing sources.

### 19. The wild Ruvashi cousin has no name or record, so hunting items and the D13 boss point at the farm animal
Type: player-experience. Severity: minor.

What is wrong:
Tyler decided on 2026-10-27 that the forest has "bigger, shaggier wild cousins" of the tame animals. That wild Ruvashi has no canon name or creature record.
The band-1 hunting items ("Ruvashi Field Cut", "Ruvashi Hide"), the D13 boss "Rootwarden Ruvashi" (CR001), the hostile entry in ch07:7 and Mossfoot the tame companion all use the same bare name and the same CR001. Builders and players cannot tell wild from tame.
The Tharuun is not a conflict. The family work animal and a Champion riding mount are separate things. At most add a lore line that the family Tharuun is a draft beast, not a licensed mount.

Evidence:
- `studio/DECISION-LOG.md:37` - wild cousins "in the forest".
- `data/items.csv:960` - MAT_01_PROTEIN "Ruvashi Field Cut".
- `03-Items-Crafting-and-Economy.md:21` - "Ruvashi Hide".
- `07-Creatures-and-Companions.md:34` - Mossfoot "A willing Ruvashi raised around the garden".

Suggested fix:
Give the wild cousin its own name (or a clear wild/tame label) and a creature record. Point the hunting items and D13 at it, keeping CR001 for the tame farm Ruvashi and Mossfoot.

Question for Tyler: What should the wild, shaggier Ruvashi cousin be called?

### 20. Weapon forms named in canon have no weapon profile, and the woodland weapon rule was never logged
Type: gap-missing. Severity: minor.

What is wrong:
(1) Canon gap: ch13 gives Ranger and Artificer a "utility blade", but weapon_profiles.csv has no such form, and no blade form lists Ranger or Artificer.
(2) Process miss: tyler-woodland-weapons.md says to record the D13 drop rule and chosen sources in OPEN-QUESTIONS. That was never done.
The spec already maps the chain blades to Twin Blades and the battle-axe to the Greatblade family, so no new forms are needed. Open: Greatblade or Warhammer stats for the axe. The provisional drop rule (first clear guarantees one by class, then 15% each) fits inside canon's guaranteed pick plus bonus roll. The weapons are not wired in yet.

Evidence:
- `13-Remaining-Systems-and-Content-Rules.md:29` - "Ranger bows, crossbows and a close utility blade".
- `data/weapon_profiles.csv` - 12 FORM_ rows; Longsword allows Warrior, Ninja, Warden only.
- `docs/specs/build-1-40/tyler-woodland-weapons.md` - "Later clears: 15% chance each."

Suggested fix:
Add FORM_UTILITY_BLADE (off-hand, about 0.4 power like the shield) or remove the phrase from ch13, and log the choice. Log the woodland drop rule and sources in OPEN-QUESTIONS as the spec requires.

Question for Tyler: Should your battle-axe use Greatblade stats or Warhammer stats?

### 21. Ketta's materials counter is in R02 but nothing marks it as a work-site appearance
Type: data-mismatch. Severity: minor.

What is wrong:
Not a hard contradiction. Ch14:3 allows work-site appearances for existing people, so Ketta (home R01, workshop in Old Crown Ford) may run the R02 Lantern Depot counter (VENDOR04).
The gap is in data: VENDOR04 is not marked as a work-site appearance, nothing says when she is at the depot versus the Ford, SET02's function list has no Ketta counter, and R01 (home of the artisan workshops) has no materials vendor.

Evidence:
- `data/vendors.csv:5` - "VENDOR04,Ketta,NPC003,R02,materials".
- `data/npcs.csv:4` - NPC003 Ketta region R01.
- `data/settlements.csv` - SET01 "Ketta and Orla workshops".
- `14-Vendors-Factions-and-Services.md:3` - roster includes "temporary work-site service appearances".

Suggested fix:
Add a work-site field or note to VENDOR04 and a Ketta counter to SET02. Then either confirm that band-1 materials come only from gathering and supply counters, or add a small band-1 materials service at her Ford workshop.

### 22. "Drowned Memorial Tile" reads like a sold war memorial; ch03 relic name is stale
Type: contradiction. Severity: minor.

What is wrong:
Selling relic salvage is settled canon (ch03:33, ch22:13), so VENDOR05 selling M_RELIC_RECOVERY_05 is fine. Two naming problems remain.
(1) The band-5 name "Drowned Memorial Tile" suggests a piece of the Drowned Causeway war memorial (ch08:116, ch18 Memorial Walk), next to the rule "No sale of memorials." Ch22 already renamed band 10 for this reason but not band 5. "First City Shard" (band 6) is optional polish.
(2) The ch03:22 table still says "Concord Archive Seal". All data says "Concord Seal Facsimile". The cause: build_catalogs.py:42 keeps the old name and build_material_details.py:59 renames it later.

Evidence:
- `data/vendor_stock.csv:1038` - M_RELIC_RECOVERY_05 at VENDOR05, "unlimited ordinary stock".
- `data/material_acquisition.csv:56` - "No sale of memorials."
- `03-Items-Crafting-and-Economy.md:22` - "Star Chamber Disc, Concord Archive Seal".
- `data/items.csv:141` - "Concord Seal Facsimile".

Suggested fix:
Rename band 5 to a salvage name (for example "Drowned Causeway Fitting" or "Memorial Tile Facsimile") in build_catalogs.py and regenerate. Update the ch03 table and the build_catalogs.py source list.

### 23. Eshavorn is sold at three counters; ch14 counter count is one short
Type: data-mismatch. Severity: minor.

What is wrong:
(1) Ch14 says thirty-three counters twice, but vendors.csv has 34 because VENDOR_FLIGHT_ELVEN was added.
(2) vendor_stock.csv:536 (VENDOR22 Vara Cloudline, R10) is a leftover third storefront for Eshavorn. A cleanup script removed the older VENDOR26 copy but kept this one.
(3) Eshavorn is meant as the seventh faction mount, but players buy it at 65 through first flight long before Asgard Champion. So the FAC07 mount reward is usually already owned; only the ornament catalog is new.

Evidence:
- `data/vendor_stock.csv:536, 633, 993` - MOUNT07 at VENDOR22, VENDOR_FAC07, VENDOR_FLIGHT_ELVEN.
- `14-Vendors-Factions-and-Services.md:3` - "Thirty-three vendor services".
- `26-Travel-Services-and-Ownership.md:5` - "Seven separate cultural mounts are optional sixty-gold Champion purchases."

Suggested fix:
Fix the ch14 count to 34. Remove the VENDOR22 mount row, or limit it to the licence and landing training ch14:28 describes. Optionally give FAC07 an Asgard livery variant of Eshavorn so the Champion reward stays fresh.

### 24. Stale numbers and Earth material names left in canon chapters
Type: data-mismatch. Severity: minor.

What is wrong:
(a) Ch21:17 links crafting_world_audit.json, an October 18 snapshot that says 955 items and 818 recipes. Ch57 says 1145 and 968. Nothing labels the audit as superseded.
(b) Ch22:7 still uses Earth metals ("Bronze", "copper", "Tempered iron and quartzsteel"). items.csv has none of these, and Tyler's 2026-10-17 rule (ch33:3) requires native names.
(c) Ch13:31 says trinket utility arrives at level 70 with examples like survey clarity and longer meals. items.csv has trinkets from level 10 to 100, all ten with the same effect (a shield after assisting). Nothing changes at 70.

Evidence:
- `data/crafting_world_audit.json:2-3` - items 955, recipes 818.
- `22-Material-Uses-and-Service-Economy.md:7` - "Bronze work additionally needs earlier copper."
- `13-Remaining-Systems-and-Content-Rules.md:31` - "At level seventy, trinkets offer utility".
- `data/items.csv` - TRINKET_01..10, equip levels 10-100, same effect.

Suggested fix:
Regenerate the audit or label it superseded. Reword ch22:7 with ch33 names (Veyrite Ore, Veyrite Stock and so on); do not invent new metal names without Tyler. Vary the trinket effects by tier as ch13 describes, or update ch13 to match.

### 25. Crafting holds 528 of 968 recipes; most skill levels give only small speed steps
Type: scope-risk. Severity: minor.

What is wrong:
Crafting (SK05) holds 528 recipes, including 240 construction pieces (24 kinds x 10 bands) and 70 tools. That is a heavy recipe book and UI load for a solo 1-40 build. Being the biggest skill is by design (ch01:67), and ch17 already says one housing piece and no mass recipe buttons in the first slice.
1388 of 1700 skill levels are practice or refinement steps. They are not empty: they give +0.5 point speed steps and some technique changes. Ch02 admits these may not feel fun yet.
Open parts: no cut line says which Crafting bands and construction kinds 1-40 needs, and nobody has tested whether the speed steps feel like progress.

Evidence:
- `data/recipes.csv` - SK05 528, SK04 200, SK06 60.
- `data/skill_level_book.csv` - practice/refinement 1388 of 1700.
- `02-Skills-and-Progression.md:3` - "not a promise that the increments are already fun".
- `17-Launch-Scope-and-Implementation-Order.md:27` - "Do not build hundreds of recipe buttons".

Suggested fix:
For 1-40, build only bands 1-4 of non-construction Crafting recipes and defer construction until housing has a place. In playtest, show the speed change on each skill level-up and add a small marker at milestone levels.

---

## Coverage note

Read fully: chapters 03, 14, 21, 22, 25, 26, 29, 33, 34, 57, 60; ch01 lines 45-75 plus economy and riding grep hits; ch13 lines 23-59; OPEN-QUESTIONS.md (1-46); studio/DECISION-LOG.md entries 2026-10-19 to 2026-10-27; docs/specs/build-1-40/tyler-woodland-weapons.md; rebuild spec grep hits (STEP1-REVIEW, START-HERE-NEXT-SESSION).

Checked with scripts across all rows: items, recipes, vendor_stock, vendors, material_acquisition, resource_node_contracts, upgrade_recipes, rarity_rules, loot_tables, consumable_contracts, enhancements, equipment_affixes, faction_rewards, mounts, mount_acquisition_rules, station_contracts, commerce_rules, craft_transaction_contract, skill_level_book (recipe cross-check and XP sums), main_quests and side_quests reward columns, class_trainers, weapon_profiles, settlements and the SET01 blocks, ui_commands. crafting_paths was checked for one row only.

Skimmed only: ch09, ch19, ch36, ch49 and design_gap_ledger (to avoid duplicates), creatures and npcs (single rows), crafting_world_audit.json summary, gathering_equipment_contract.json.

Not read: ch28, ch38 beyond the housing and crafting sections, ch42, regional_resource_tiers detail, resource_patches, habitat_plan, native_resource_names beyond the hunting rows, sources/ decision files. Fibre, stone, clay and sand node counts were not re-checked.

All money and hour figures are paper estimates from catalogue values and are untested in play.
