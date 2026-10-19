# Claude's Full Build Proposal: XP, Economy, Arc End and Next Arc (draft for Tyler)

Oct 14, 2026 · @tyler

## 1. What this is

This is Claude's own end-to-end proposal for everything Immersive Anima has not planned yet. It is for reading and inspiration only: nothing here is locked, and it never edits the draft-lock doc or any Project file.

How to read it:

- **\[Locked\]** means it repeats a decision already in the draft-lock doc or the vision doc, so the proposal builds on it rather than changing it.
- **\[Proposal\]** is Claude's own design, offered for you to accept, change or bin.
- **\[Research\]** is a finding from a web page that was read, with the source in the last section. Nothing from the web is adopted until you say yes.

Rules it follows: the lore exactly as locked (Salarn, Ashkarath, the split, the five hundred years of peace (changed from one hundred on Oct 14), the seven races, the three kingdoms, the lost human kingdom, the uprising seed); the layout v2 map; cheap vs expensive routes for every system; lock-in flags; no names are final.

## 2. Gap audit: what's planned and what isn't

The plan already covers the feel of almost every system; what it lacks is numbers, the economy, everything from level 40 to 100, the final battle, and the next arc. Read from the vision doc, the draft-lock doc (sections 1 to 38), the master plan and the levels research.

| Area | Already planned \[Locked\] | Missing (this doc fills it) |
| --- | --- | --- |
| Character level | Cap about 100; mount at 20 and 50; full armor by 40; trinkets strong from 70; world bosses at 80 to 100 | The XP curve, hours per band, XP sources, rested and catch-up rules |
| Skill levels | 1 to 99 per skill, separate from the System; level power curves (levels research) | How skill levels relate to character level |
| Economy | Mount needs money; 75% saved by 20; traveling merchants; trade monopoly is possible; no repair on gear or buildings | Currency, prices, income, sinks, trading, housing prices |
| Gear | About 10 tiers; rarity sets the ceiling; sockets and decorations; tier-ups need region rare drops | Which tier fits which level band and where each ingredient comes from |
| Crafting | Parts and rules; stations by category; top station at 75% of a region | The profession list and station list |
| Story | Levels 1 to 40 scaffold; the investigation chain; S1 to S4 sites; the uprising seed | Levels 40 to 100 and the death-or-hope fracture |
| Bosses | Monster Hunter style; dwarf depths 60 to 80; Smaug-style dragon | Dungeon and raid list per band; the world boss fights |
| Factions | Five ranks; found your own late; race and faction PvP rules | The war itself; what the choice changes |
| Building | Fixed spots now, digging later; no wear | Where players build; plot rules; town growth |
| Online | Private friends server on the rented server | Networking, saves, anti-cheat, social, travel |
| Ending | Designed last | The final battle and the next arc |

## 3. XP and leveling plan, levels 1 to 100

&#91;Proposal\] A normal player reaches level 20 in about 10 hours, 50 in about 93 hours and 100 in about 730 hours (roughly 17 months at 10 hours a week, about 14 with the rested bonus). That sits between WoW Classic (240 to 480 hours to 60) and Guild Wars 2 (20 to 30 hours to 80) \[Research\], so map one is a long road, not a wall.

**Two kinds of level, one rule.** Every action pays twice: skill XP to the skill you used (1 to 99, the existing curves) and character XP (1 to 100). Character level gates regions, gear tiers, mounts and story. Skill levels give power and unlocks, as the levels research already proposes. Total skill level (the sum of all skills) is shown as a prestige number, as in RuneScape. Specialization points \[Locked: specs level up and switching costs them\] come from character levels, one per level from 10, plus a few from main-story beats.

**The curve \[Proposal\]:** XP to the next level = 73.2 × L^1.68 × K, rounded to 3 figures. K starts at 1 and steps ×1.5 at levels 20, 40 and 60 and ×1.75 at 80. Each step is a "knee", a felt wall when you enter a new tier of the world. It fits the time targets within about 4% from six numbers; a fully hand-built table fits exactly but means editing 99 numbers per tune.

| Level | Total XP | XP for the next level | Hours to reach (normal play) | What it opens (mounts, armor, trinkets and world bosses are locked; the rest is proposal) |
| --- | --- | --- | --- | --- |
| 10 | 11,315 | 3,500 | 3 | First town reach |
| 20 | 77,815 | 17,000 | 10 | Mount, apprentice license, main quest starts |
| 30 | 315,815 | 33,000 | 27 | Following the trail outward |
| 40 | 736,815 | 81,000 | 50 | Full armor set, chapter close |
| 50 | 1,704,815 | 120,000 | 93 | Faster mount license |
| 60 | 3,074,815 | 240,000 | 144 | Dwarf depths open |
| 70 | 5,784,815 | 310,000 | 231 | Trinkets turn strong |
| 80 | 9,234,815 | 680,000 | 329 | World bosses become a target |
| 90 | 16,684,815 | 830,000 | 519 | Seal approach |
| 100 | 25,694,815 | n/a | 729 | Final battle, cap |

The model assumes a normal player earns 900 × L^0.85 XP an hour (about 6,400 at level 10 and 45,000 at 100). Level 20 lands about 2 hours earlier than the 12-hour target used in the model; raise the first knee or the early step if that feels fast.

**Where XP comes from \[Proposal\]** (share of XP in each band):

| Band | Quests | Kills | Gather and craft | Exploration | Dungeons and events | Story |
| --- | --- | --- | --- | --- | --- | --- |
| 1 to 10 | 45% | 25% | 5% | 15% | 0% | 10% |
| 11 to 20 | 40% | 25% | 10% | 12% | 5% | 8% |
| 21 to 40 | 32% | 25% | 13% | 12% | 12% | 6% |
| 41 to 60 | 28% | 25% | 15% | 12% | 15% | 5% |
| 61 to 80 | 24% | 25% | 15% | 12% | 19% | 5% |
| 81 to 100 | 20% | 25% | 15% | 10% | 25% | 5% |

Exploration always pays 10 to 15%: each first discovery is worth 5 to 10 minutes of normal XP at your level, so finding a waterfall or cave mouth is never wasted at any level.

**Rested bonus \[Proposal\].** Time away fills a pool by 5% of a level every 8 hours, up to 1.5 levels. While it lasts, kills and gathering pay +50%. It never takes anything away. For a 10-hour-a-week player it cuts 1 to 100 from 72 weeks to 60 (about 16% faster).

**Catch-up for late friends \[Proposal\].** If you are more than 3 levels below the server's middle level (players active in the last 14 days), all XP gets +10% per level behind, up to +100%, and it switches off 3 levels below the middle so you can never pass the group with it. Level sync down does the rest: a high-level friend joining a low one plays at the low friend's level (the cap-down rule from the levels research), so the group can quest together whatever their levels (section 16). A friend joining when the group is at 50 reaches 47 in about 47 hours instead of 79.

**Lock-ins.** Save total XP plus a curve version, never the level, so a later re-tune or a new arc's cap never loses anyone's progress (this matches foundation decision 7 in the night decisions doc). The curve extended unchanged reaches about 170 million XP at level 150 and 423 million at 200, well inside the safe number range, so a second arc needs no squish. Settle the knees before enemy health is final, since enemies get tuned to them.

## 4. Economy plan

&#91;Proposal, made harder on Oct 14 at Tyler's call\] Money is scarce. Every number is about ten times smaller than the first draft and every purchase takes about twice the hours of play. The level-20 mount costs 200 gold, about 14 hours of income, so most players ride at about level 21 or 22. There are two currencies: gold, which you can trade, and anima shards, which are earned only and spent on tier-ups. A small server needs NPC price floors and ceilings plus optional luxury sinks, or gold piles up with gatherers and traders.

**The two currencies.**

- **Gold** (placeholder name) is for everything you can trade. Income is about 0.725 × level gold an hour, never below 2: about 2 an hour at level 1, 15 at 20, 29 at 40, 36 at 50, 51 at 70 and 73 at 100. Quests, monster drops and selling to NPCs create it. Trade between players only moves it around.
- **Anima shards** are crystallised anima, the tree's life-energy. They gather where the land is wounded: catastrophe sites, boss kills, first discoveries, world events and big Ruin Hunter finds. They are tied to your character, can't be traded or bought, and are spent only on tier-ups and on region rare-ingredient trades. On a 3 to 30 player server this stops one rich player from buying their way to top-tier gear. Lock-in: decide this before the first tier-3 recipe is written.

**Prices \[Proposal\]** (gold, and hours of income at that level):

| Item | Level | Gold | Hours of income |
| --- | --- | --- | --- |
| Base mount + apprentice license | 20 | 200 | 14 |
| Level-20 investigation quest reward | 20 | +60 | about 30% of the mount |
| Full tier-3 armor set bought from NPCs | 40 | 700 | 24 |
| Full armor set crafted (materials and fees) | 40 | 230 | 8, plus gathering time |
| Home plot (one per character) | 40 | 1,200 | 41 |
| Faster mount license | 50 | 1,400 | 39 |
| Crafting station upgrade | 50 | 720 | 20 |
| Faction rank fee | 50 | 140 | 4 |
| Tier-up step, tier 3 / 6 / 9 (NPC part only) | 30 / 60 / 90 | 87 / 350 / 1,000 | 4 / 8 / 15, plus shards and a region rare drop |
| Death-realm buyback | any | 15% of the item's value | up to about 4 hours |
| Fast travel, per hop | any | about 4 minutes of income | kept cheap: travel fees annoy players \[Research\] |
| Guild or town plot (one per group) | 70 | 15,000 | 296, shared |
| Luxury cosmetic (mount, look, trophy) | 90 | 52,000 | 800, optional prestige |
| Commission board sale | any | 5% tax | paid by the seller |

What changed on Oct 14, and why:

- **Saving for the mount.** By level 20, natural play now leaves about 38% of the mount price, down from 75%. That 75% was a locked rule, and Tyler loosened it on Oct 14.
- **The level-20 quest.** It pays 60 gold (about 30% of the price), so most players hold about 68% at level 20. They buy the mount after about 5 more hours, around level 21 or 22.
- **Savings band.** The target for gold on hand doubles to 10 to 40 hours of income.
- **Prices vs income.** Every price keeps the same ratio to the others, so the first draft's simulation findings still hold. The new numbers are re-simulated in the stress-test section.

**Where gold leaves the game (the sinks).** No repair on combat gear or buildings \[Locked\]; only skilling tools wear, so the sinks are things people want: consumables (10 to 12% of income), tier-up parts (up to 12% late), housing and town upgrades, faction dues, mounts and licenses, cheap travel, skilling-tool replacement (the only wear in the game), the 5% board tax, death-realm buybacks, and optional luxury cosmetics (up to 18% at 81 to 100). Spending rises from 19% of income at levels 1 to 20 to 60% at 81 to 100, so savings grow but never balloon. The best sinks are optional but desirable, and the worst are punitive fees \[Research\]. The luxury items must appeal to gatherers and traders too, because that is where gold collects.

**Trading on a small server \[Proposal\].**

- **NPC floor and ceiling (harder).** NPCs buy anything at 30% of its base value and sell basics at 130%, with small daily restocks. For gear tier 4 and above they sell nothing, so crafters stay needed. NPC buy orders priced just above production cost set a floor, and unlimited NPC sellers kill player production \[Research\].
- **Commission board, not an auction house.** A player posts a buy order with the gold held up front; anyone fills it at any town's board, and it is delivered to the poster's town. A 5% tax applies, and the poster can add an optional carry fee for haulers. It is cheaper to build than an auction house and works with 3 players. Founding a faction is locked to wait for the auction house \[Locked\]; the proposal is that this board counts as that market, which is Tyler's call.
- **Scarcer resources (Oct 14).** Gathering nodes regrow about twice as slowly, tier rare drops aim for about one per 2 to 4 hours of focused play in their region, and each node gives one roll per player, so friends don't steal each other's finds. Materials, not gold, are the real bottleneck.
- **Regional specialties along the roads.** Each homeland sells its own goods cheaply and pays more for what it lacks, 10% more next door up to 35% more across the map:

| Place | Sells cheaply | Pays more for |
| --- | --- | --- |
| Dwarven Kingdom | Ore, metal bars, stone | Timber, food, herbs |
| Elven Kingdom | Timber, herbs, anima-touched reagents | Metal, glass |
| Asgardian citadel | Fine arms, enchant scrolls | Raw ore, hides, fish |
| Hub town | Everything at list price; home of the commission board | Nothing extra |
| Orc hold | Fire materials, obsidian, war gear | Food, cloth, timber |
| Dragonite hold | Ice crystal, hides, horn | Fire materials, grain |
| Fish-folk stilt-town | Fish, swamp reagents, pearls | Metal tools, timber |

Hauling only pays well on player-made goods, so the carry fee is what makes a hauler's or trade baron's living. That is where the locked trade-monopoly fantasy lives: production chains, warehouses in two towns, NPC workers later, and contracts on the board.

**What to track from day one.** Gold created and destroyed per hour by level and activity, average gold on hand in hours of income, and the 10 most-traded items with their prices \[Research\]. One data file holds every price and rate, so tuning never needs a code change.

**Lock-ins.** The two-currency split, shards tied to the character, one plot per character and one per group, the 30%/130% NPC rule, and the tier-price scale. Tax rates and drop rates are easy to change later.

## 5. Professions, crafting and the gear loop

&#91;Proposal\] Launch with 5 gathering skills, 7 making skills and 1 building skill. Each making skill has one station whose home is the kingdom that fits it. Each of the 10 gear tiers needs one rare ingredient from one region, so tiering up walks you across the whole map in story order.

**Skills and stations.** Any race can learn any skill \[Proposal; class is locked as not tied to race\], and each race's aptitude bonuses still apply \[Locked\]; the home station just has the best tier and the master trainer.

| Skill | Kind | Makes or gives | Home station |
| --- | --- | --- | --- |
| Woodcutting | Gathering | Logs, sap | Anywhere |
| Mining | Gathering | Ore, stone, gems in rock | Anywhere |
| Fishing | Gathering | Fish, pearls, rare companions \[Locked\] | Anywhere |
| Foraging | Gathering | Herbs, mushrooms, anima-touched plants | Anywhere |
| Hunting and skinning | Gathering | Hides, bone, horn | Anywhere |
| Smithing | Making | Metal weapons and armor | Dwarven forge |
| Woodworking | Making | Bows, staves, handles, building parts | Elven loom-tree |
| Leather and cloth | Making | Light armor, packs, saddles | Hub town tannery |
| Alchemy | Making | Potions (every skill also gets its own rare consumable recipes \[Locked\]) | Fish-folk brewing vats |
| Cooking | Making | Food buffs, camp meals | Any camp fire; best at the hub |
| Gemcutting | Making | Gems for armor sockets | Dragonite ice-cutters |
| Runecraft | Making | Weapon decorations, enchant scrolls | Asgardian rune hall |
| Construction | Building | Player buildings in allowed spots | Your own plot |

That is 13 skills, close to RuneScape-style breadth without a 20-skill content bill. The orcs' war-forge (fire tempering) can join later as a smithing upgrade rather than a 14th skill.

**Gear tiers mapped to the map and the story.** Rarity sets an item's ceiling and tier is how far it's pushed \[Locked\]. The tier you can reach tracks your level band, and each step needs that region's rare ingredient, plus shards and gold. The ingredient names are placeholders in the fun-name style the plan asks for.

| Tier | Level band | Region and source | Rare ingredient (placeholder) |
| --- | --- | --- | --- |
| 1 | 1 to 10 | Starter camps, wild | None (common parts only) |
| 2 | 10 to 20 | Central Plains, the lost-kingdom ruins | Old-crown bronze (from the ruins) |
| 3 | 20 to 30 | S1 geyser plains, eastern lowlands, world-tree hill | Geyser glass |
| 4 | 30 to 40 | S2 west falls below the tree, Tower Hills, outer lakes | Heartwood sap |
| 5 | 40 to 50 | Tepui highlands, S3 and S4, the Asgardian foothills | Stormfeather quill |
| 6 | 50 to 60 | South-west swamp and the fish-folk stilt-town | Bog pearl |
| 7 | 60 to 70 | Dwarf depths: goblin warrens | Deepforge cinder |
| 8 | 70 to 80 | Fire Region, orc hold, the Balrog-type deep | Molten obsidian heart |
| 9 | 80 to 90 | The dragon and the demon (world bosses) | Frost-scale and hell-ember |
| 10 | 90 to 100 | The seal volcano, the final raid | Sealstone fragment |

This lands the locked pacing anchors: a full tier-4 or tier-5 set at about level 40, trinkets turning strong from tier 8 (level 70), and gem sockets opening from tier 5 so the first socket arrives with the full set. A region's top station unlock sits about 75% of the way through its band \[Locked\], for example the tier-6 alchemy vats at about level 57.

**The loop in one line.** Fight and explore a region, which gives its rare drop and shards; gather its materials; craft and tier up at that region's station; the new tier lets you survive the next region.

**Cheap vs expensive.** The cheap route is 13 skills on one shared skill system (one XP function, the existing 1 to 99 curves, data-file recipes), with parts and rules for the words-to-item table \[Locked\]. The expensive route gives each skill its own minigame, like FFXIV's two-bar crafting; that is worth doing later for 2 or 3 skills, not all 13. Lock-in: the tier-to-region table. Once players hold tier-6 gear, moving bog pearl to another region breaks saved recipes, so keep ingredients as data ids.

**New: the Ruin Hunter skill (archaeology) \[Proposal, from Tyler's idea, Oct 14\].** The five-hundred-year gap buries three layers of history across the map, and a 14th skill digs them up. It is the main way to find forgotten areas, lost gear patterns and story secrets.

| Layer | Age | What you find | Where |
| --- | --- | --- | --- |
| Salarn's calm era | 1,000 to 500 years | Shrines, early anima tools, the god's own marks | Around the world tree's roots, the tepuis |
| The war against Ashkarath | About 500 years | Human soldiers' arms, banners, battlefield relics, the old seal works | Central Plains ruins, the Fire Region approach, the dwarf deeps |
| After the war | 500 years to now | Abandoned human towns, records of who refused to help | The plains, the swamp's edge |

The loop has four steps:

1. **Survey.** Clues point you to fixed dig sites: journals, elders' rumours, anima glints. More sites show up as your level rises.
2. **Excavate.** Each site is small and placed by hand, which fits the locked fixed-building rule. Dig-anywhere later just adds more sites.
3. **Restore.** Turn fragments into an artifact at a restoration bench in the Free Towns.
4. **Study.** Each restored artifact gives a lore page and XP. Some also give a lost gear pattern (for example the old-crown bronze set, the tier-2 ingredient in the tier table), a map to a forgotten area (a sealed vault, a hidden dungeon), or a story secret.

**What it feeds.**

- **Rewards:** completing a set gives a relic trinket, a title or a cosmetic, and you can show it in a museum case on your own plot or at the hub.
- **Story:** restored human banners and records give the Free Towns reputation and fuel the uprising's second step, "the free towns organize" (section 8).
- **Shards:** big finds give anima shards.

**Lessons taken from other games \[Research\].**

- **From WoW players:** random triangulation, huge dig sites, duplicate finds, very low rare odds, unclear progress and rewards that don't match the dig all made its archaeology feel hopeless. Fixed small sites, no duplicates, clear progress bars and rewards that match the era avoid all of them.
- **From RuneScape:** its team built archaeology as a standalone skill that fits the world rather than overlapping existing skills.

Cost: cheap to middle. A dig site is a data entry plus one interaction, and restoration reuses the crafting system. Artifact ids are data, so there is no hard lock-in.

## 6. Quest and story pacing, zone by zone to level 100

&#91;Proposal\] The story runs in five chapters that follow the layout v2 level bands and the S1 to S4 trail. The locked levels 1 to 40 scaffold stays as written; chapters 3 to 5 are new. The fracture of the three kingdoms and the death-or-hope choice land at about level 70, and the final battle at the seal comes at 100.

| Chapter | Levels | Where (layout v2) | Main story beat | Side content and dungeons |
| --- | --- | --- | --- | --- |
| 1. Alone in the wild | 1 to 20 | Race starter camps, then the Central Plains | Leave home, the quiet camp, the world bosses clash overhead \[Locked\]. Rumours of shaking ground at the hub | Traveling merchants, the hermit arc, first town, first station \[Locked\] |
| 2. The investigation | 20 to 40 | Hub, S1 geyser plains, Elven road, S2 west falls, eastern lowlands, Tower Hills | The four townsfolk, S1, the traveling investigator, S2 \[Locked\]. At 40 the eternal elven king and queen, who lived through the war, tell of the five-hundred-year peace: it has just ended | Survivor quests at each site, a gathering chain that can give a companion \[Locked\], Tower Hills cave dungeon, first faction ranks |
| 3. The broken peace | 40 to 60 | Asgardian road, Tepui highlands, S3, S4 waterfall foot (north, near Mistwood), and the south-west swamp | S3 and S4 show the disasters are the world bosses' rage, not nature. The player carries the warning to all three kingdoms | The hub bar fight starts the human uprising (Asgardian picks on a human, bystanders stand up) \[Locked seed\]; swamp and fish-folk quests; level-50 mount license |
| 4. Into the deep and the fire | 60 to 80 | The depths below the dwarf Great Gate (its surface is 40 to 60), goblin door, the Fire Region, the orc hold | Clearing the goblin warrens and the Balrog-type deep \[Locked\] finds old seal records in the dwarves' deepest halls: the seal is cracking. Orcs, who watch the volcano, confirm it. At about 70 the player's call to unite fails: the kingdoms, at odds since the peace ended, split over how to answer the crisis, and the death-or-hope choice is made (section 8) | Smaug-style hoard dragon as a just-for-fun boss \[Locked\]; orc and dragonite reputation; trinkets turn strong at 70 |
| 5. The fracture and the seal | 80 to 100 | Kingdoms, the dragon's west, the demon's north-east, the seal volcano | Hunting or calming the world bosses at 80 to 90, then the final battle at the seal at 100 | World boss fights, the uprising's turning point, the final raid |

**How the kingdoms split at 70 \[Proposal\].** Their rivalries are already open from level 1, because the peace has just ended \[Locked\]. At 70 the player tries to rally them against the crisis, and they split three ways, following the vision doc's idea pool.

- **The elves believe.** They keep the calm, balance side of Salarn's lore and still remember the pact.
- **The Asgardians are too proud to** follow. Tied to Salarn's untouched god side, they sense his wound better than anyone, but refuse to share power or take any blame for the broken peace.
- **The dwarves sit on the fence.** If they forged the locks (still open, Tyler's call), they quietly check them rather than take a side, and their own depths are already full of trouble.

**How dense the content needs to be.** The locked rule is that you can linger in one area for a while \[Locked\]. The estimate below comes from the XP model: quests' share of XP in each band (section 3) times the hours spent in that band, at about 12 minutes a quest up to level 40 and 25 minutes above it. It gives roughly 7 quests in levels 1 to 10, 14 in 10 to 20, 64 in 20 to 40, 63 in 40 to 60, 107 in 60 to 80 and 192 in 80 to 100. That is about 450 quest-sized jobs, too many for one builder to hand-write.

The cheap route is about 150 hand-written quests (all main story and every named NPC). The other 300 come from templates: contracts on the commission board, catastrophe cleanup jobs, bounties and gathering orders, each filled from data (who, where, what, reward). Rotating world events keep the higher bands busy without new writing. The expensive route is all 450 hand-written, which is years of work.

**One main beat per region, not per level \[Locked rule of thumb\].** Side content fills the levels between, and each chapter opens with a side-quest-heavy lull so the player can breathe \[Locked\].

## 7. Dungeons, raids and world bosses

&#91;Proposal\] Map one needs 7 dungeons, 2 raids (one is the just-for-fun hoard dragon), 2 world bosses and the final raid: 12 boss sites, each in a cave or landmark already on the map. That matches the scale big games launched with. FFXIV's level-50 endgame at launch was a handful of hard and extreme trials, two raid tiers and one 24-player raid \[Research\].

| Level | Site | Kind and group | Lore hook |
| --- | --- | --- | --- |
| 15 | Lost-kingdom crypt, under the Central Plains ruins | Dungeon, 1 to 4 players | The human soldiers who fought Ashkarath's forces; first hint of the old war |
| 25 | Geyser vents below S1 | Dungeon, 4 | The first catastrophe tore the ground open |
| 35 | Tower Hills cave (layout v2 door) | Dungeon, 4 | Bandits and corrupted wildlife holed up as the disasters spread |
| 45 | Storm aerie under the Asgardian cliffs (S3) | Dungeon, 4 | Asgard's own guards turned away the warning |
| 55 | Sunken temple in the south-west swamp | Dungeon, 4 | Fish-folk shrine where anima pools, flooded by the rage |
| 65 | Goblin warrens, behind the goblin door | Dungeon, 4 to 5 | Goblins swarming up as the seal's leak reaches the deep |
| 75 | The Balrog-type deep | Raid, 8 | Drawn by Ashkarath's leaking power; guards the old seal records |
| 70 to 80 | Smaug-style hoard dragon, bottom of the dwarf mountain | Raid, 8, optional | Just for fun, no link to Salarn \[Locked\] |
| 78 | Orc obsidian forge, Fire Region | Dungeon, 5 | The orcs' watch over the volcano, and the cracks they've seen |
| 85 | The dragon, the west snow massif | World boss, open, up to 10 | Half of Salarn, all chaos \[Locked\] |
| 88 | The demon, the north-east fire region | World boss, open, up to 10 | The other half \[Locked\] |
| 100 | The seal volcano | Final raid, 10 | Section 11 |

**Boss fights follow the locked Monster Hunter direction.** That means reactive positional AI, optional wound breaks, environment tricks and staged set pieces \[Locked\]. The two world bosses are the perfect home for the locked "second boss crashes in" idea: while a group fights one, there is a chance the other arrives. They fought in the opening cutscene and don't know each other, so they turn on each other first, then on the players, with bonus loot for surviving.

**One fight, two endings (cheap).** After the choice at level 70, the death side wins a world-boss fight by draining health. The hope side wins the same fight by filling a calm bar: you stand in Salarn's old anima light at the right moments instead of only hitting. Same arena, same moves, different last phase, ending cutscene and reward, so both sides get a real story for about 1.2 times the cost of one fight.

**Lockouts.** None on dungeons, since a friends server can't afford to ration fun. World bosses respawn on a timer of a few real hours, announced in chat. Raids have a weekly lockout on the rare drop only, so you can still run them with friends who need it. Raids scale from 3 players up to full size, and the final raid fills empty spots with NPC allies, so a small friends group can still finish the story.

**Cost.** A dungeon is roughly a greybox in 4 to 5 helper-hours and a whole dungeon in 9 to 12, going by the test dungeon plan's estimate. So the 9 dungeon and raid sites are about 100 helper-hours before art. The world bosses are already nearly built \[Locked\], and the final raid is its own big job (section 11).

## 8. Factions, reputation, guilds and the uprising

&#91;Proposal\] Run two layers. Seven peoples' factions give everyday reputation. At level 70, two causes, Hope and Death, cut across every race. The causes are where the war happens, and because they recruit from all races, the death-or-hope split does not follow race lines.

**Layer 1: the seven peoples (everyday reputation).** At creation you pick a starting allegiance \[Locked\], usually your own people. You start as an Initiate and earn standing from Initiate up to Exalted \[Locked ladder\] with every other people through quests, skilling and wearing their colours \[Locked\].

| Faction (placeholder) | Home | Signature unlock idea (Champion to Exalted) |
| --- | --- | --- |
| Elven Court | World-tree city | Heartwood mount, anima-light cosmetics |
| Asgardian Host | Tepui 3 citadel | Rune hall master recipes, winged mount look |
| Dwarven Hold | Great Gate, East Range | Forge master recipes, armored goat mount |
| Free Towns (humans) | Hub and plains towns | The uprising questline's last chapter |
| Orc Warbands | Fire Region hold | Obsidian war gear, fire-tempering |
| Dragonite Clans | West snow massif | Gemcutting master, ice-drake mount |
| Fish-folk Shoals | South-west stilt-town | Alchemy master, swamp strider mount |

**What each rank unlocks \[Proposal\].**

| Rank | Unlocks |
| --- | --- |
| Initiate | Safe passage and city entry; basic merchants \[vision doc\] |
| Sworn | That people's tier recipes and their tabard (the passive reputation trickle) |
| Enforcer | Their master station and faction quests |
| Champion | Their mount and gear look |
| Exalted | A title and a cosmetic; counts toward founding your own faction |

**Layer 2: the two causes at level 70.**

- **Hope** says Salarn can still be calmed and the peace renewed. Its players calm the world bosses rather than kill them (section 7).
- **Death** says the god is already gone, and ending the two beasts is the only way to stop the disasters.

The choice comes out of the kingdoms' fracture rather than a menu \[Locked\]. It is reversible at a reputation cost \[Locked\], and it gives the war two real sides.

**Where cause-versus-cause PvP happens.** A cause is a separate allegiance, not a faction. The locked race and faction PvP rules apply everywhere exactly as before. Causes only add open cause-against-cause PvP in the warfronts after 70 (the world boss territories and the land around the seal volcano), with the same 3-item loss. A friends group that splits causes can still quest together outside the warfronts.

**The human uprising, in four steps \[Proposal, built on the locked seed\].**

1. **Level 45, the bar fight.** At the hub an Asgardian picks on a human and bystanders stand up for him \[Locked\].
2. **Level 55, the free towns organize.** Humans quietly arm the plains towns and dig into the lost kingdom's ruins for old banners and records.
3. **Level 75, the march.** Humans gather at the hub and march the pact roads to the kingdoms' gates, demanding a seat beside the three kingdoms, because they were left to rebuild alone after the old war \[Locked reason\]. The player can back them, mediate, or stand with the kingdoms.
4. **Level 100, the payoff.** If the player backed or mediated, humans stand as the fourth hand at the reseal. That seeds the next arc: rebuilding the lost kingdom (section 12).

**Groups and founding your own faction.** A friends server needs simple player groups (shared chat, a shared stash, one group plot) from about level 20. Founding a full faction stays late \[Locked\]. Proposed gate: level 80, Exalted with at least one people, 5 members, and the group plot (15,000 gold, section 4). That lines up with when the economy and raids exist \[Locked reasoning\].

## 9. Garage, housing and player building

&#91;Proposal\] Players build homes and towns on claimed plots inside the open wild-land zones W1 to W5 from layout v2. Each character gets one plot and each group one. Monster raids on a town give you a reason to defend it, which completes the locked loop: grow, claim and reshape, then defend.

**The garage stays Tyler's hub.** Its force-field door is the one true safe point, and the live world presses right up to it \[Tyler's stated direction, not yet final\]. Tyler's own System plugs in there later as an interface \[Locked\]. Other players get the same fantasy through their own plot: an outpost in the wild that they defend.

**Plots \[Proposal\].**

| Rule | Value | Why |
| --- | --- | --- |
| Where | Only inside W1 to W5, at least 300 m from any town or kingdom | Keeps kingdoms and roads clear; the wild land was kept open for exactly this \[Locked\] |
| Home plot | About 40 m across, one per character, 1,200 gold at level 40 | About 41 hours of income: a real goal (section 4) |
| Group plot | About 120 m across, one per group, 15,000 gold at level 70 | The base for a founded faction later |
| Limit | One home per character and one plot per group | Stops hoarding: on one FFXIV server, two players held 28 homes through a guild loophole \[Research\] |
| Inactive plots | After 60 days with no owner logging in, a plot goes dormant and can be claimed after a 14-day notice; buildings go into the owner's storage | No upkeep \[Locked\], but land can't be locked up forever. Tyler's call |

**Building now vs later \[Locked\].** For now, place and remove pieces on your plot's snap points, with no wear and no repair. Dig-anywhere comes later.

**Settlements that grow (the two village ideas) \[Proposal for how they plug in\].**

- **Tiers 1 to 10 by growth, never by spawn.** Tribes and player towns climb the tier ladder only by their own simulated growth \[Idea B\]. The cheap version simulates in full only near a player and runs coarse once-an-hour updates for the rest.
- **NPC townsfolk join you.** They join a player town when offered land or a business \[Locked vision\] and work production nodes. Their output is capped per day, so an absent owner can't pile up unlimited gold.
- **Defend it.** Each region's danger level sets how often monster bands test a town's walls, so a town in the fire region gets tested far more than one by the plains.

**Cost.** Plots, claiming and the dormancy rule are cheap (data plus one claim tool). Growth simulation is the most expensive system in this doc and should come after the friends server is stable. Lock-in: plot size and the claimable zones; once people build, moving a zone means moving their houses.

## 10. Other missing systems

&#91;Proposal\] Five plumbing systems decide whether the friends server works: the server owns every number, saves go to a small database, travel keeps the 8 km map big, social tools stay basic, and backups run daily. None of them needs new art.

| System | Proposal | Friends server now? | Cost |
| --- | --- | --- | --- |
| Networking | One Godot project with a headless server build. The server owns hits, loot, XP, gold and inventory; the client only sends inputs. Keep the network id separate from the account id \[Research\] | Yes, the bottleneck \[Locked note\] | Middle; the biggest unknown |
| Saves | Durable progress in a small database file (SQLite) on the server, written on every important change, never only in memory \[Research\]. Character data apart from the System \[Locked\] | Yes | Cheap |
| Abuse | Invite-only list, server authority, rate limits, a log of every gold and item change, daily backups. Public-scale anti-cheat waits | Yes, the cheap set | Cheap |
| Travel | Walk 7 m/s (the human baseline; races differ by their locked speed identity). Base mount about 11 m/s, level-50 mount about 14 m/s, plus 20% on roads so roads matter. A flying mount works end to end in the first playable version \[Locked priority\], at about ground-mount speed, with no flying over kingdoms or warfronts; faster flight comes with the level-50 license. Anima waypoints at towns, unlocked by visiting, cost a little gold, none into warfronts | Mounts yes; waypoints later | Cheap to middle |
| Social | Party, chat channels (local, group, whisper), friends list, a secure two-sided trade window | Yes | Cheap to middle |
| Social, later | Mail, the commission board, group stash, emotes | Later | Middle |
| Live care | A version number on every save, migration steps, a patch note per update, the economy and XP counters (sections 3 and 4) | Yes | Cheap |
| Fresh content without weekly writing | Rotating world events at catastrophe sites, daily contracts on the board, monthly dungeon twists | After launch | Cheap (data) |

**Why travel speeds matter.** Too-fast travel shrinks a world into a "tiny sandbox", while the real pain players report is travel between zones, not inside them \[Research\]. On this map, crossing corner to corner (about 11 km) takes about 27 minutes on foot, 17 on the first mount and 13 on the level-50 mount. That keeps the map feeling big. Waypoints then cover the long hops between kingdoms once you've walked them.

**Flying mounts.** They are the locked priority for the first playable version, and that clashes with this travel pacing \[Locked\]. The proposal keeps them in the first version but caps early flight at ground-mount speed with no-fly zones, so the map still feels big; faster flight comes at 50. Tyler's call.

## 11. The end of the arc: the final battle

&#91;Proposal\] The arc ends with a four-phase raid at the seal volcano. Ashkarath can't be killed, only sealed again \[Locked: mortal magic plus Salarn's power could only seal him\]. So the goal is to reseal him, and this time the price of the seal comes from the player's death-or-hope choice. For this one fight the war stops: Hope and Death players fight side by side.

**Why it ends here.** The kingdoms broke the five-hundred-year peace, Salarn's soul raged, and the world bosses' thrashing cracked the seal \[Locked\]. By level 100 the crack is open. The only question left is what the new seal costs.

**The four phases (a 10-player raid).**

1. **The slopes.** An open siege up the volcano against what leaks out of the crack. NPC armies of every kingdom that answered the call fight beside you, and the Free Towns too if the player backed or mediated the uprising. The cheap version is a world event with waves.
2. **The broken locks.** Inside the cone are the dwarves' original locks \[their forging role becomes canon here, Tyler's call\]. Teams split to hold one lock per kingdom while the others fight, a fourth lock opens if the humans came, and a lock left unheld makes the final phase harder.
3. **Ashkarath's hand.** The god himself stays sealed; what reaches through the crack is a part of him, a Monster Hunter-style boss \[Locked direction\]: telegraphed and varied moves learned over several attempts, wound breaks on the grasping limbs, and set pieces as the cone collapses.
4. **The reseal.** The seal needs a god's power, as it did five hundred years ago.
   - **Hope:** the calmed fragments of Salarn give their power willingly. The dragon and the demon fly in, recognize each other for the first time \[Locked: they no longer know each other\], and lend their power to the seal as Salarn did five hundred years ago. They survive it calmed, but still two beings, which keeps the parked reunion idea for the next arc.
   - **Death:** the anima taken from the slain beasts is burned to fuel the lock. The god dies so the world can live.
   - Each player sees the ending of their own cause, so a mixed raid shares the fight but not the cutscene. Both endings reseal Ashkarath. They differ in what the world loses.

**What changes in the world after the final battle (cheap, data-driven).** Disasters stop at the S1 to S4 sites, which turn into calm, re-levelled zones \[vision doc strong idea, not locked: regions transform at story thresholds\]. The world changes per player (phasing). On the Hope ending you see the two world bosses calmed; on the Death ending you see their bones. Either way they keep respawning for players still levelling, and calming them drops the same tier-9 ingredients as slaying them. The kingdoms sign a new pact, and the humans sign it too if they stood at the fourth lock.

**Cost.** One new arena (the volcano interior), one event (the slopes), two short ending cutscenes and an epilogue per cause. Estimate: 40 to 60 helper-hours plus art, the largest single content job in the arc. It is designed last \[Locked\], so nothing here needs building now beyond reserving the volcano's interior space when the cone is sculpted.

## 12. Transitions into the next arc

&#91;Proposal\] My recommendation: end arc one with option 4's stinger (the world tree is fading), fill the gap between arcs with option 3 (the humans rebuild their kingdom), and make arc two option 2 (the reunion of Salarn). All five options grow out of threads already in the lore. Big games end an arc by closing most mysteries and opening a new kind of question, as FFXIV did when its first saga ended \[Research\].

| # | Option | What happens | Lore it grows from | Cost |
| --- | --- | --- | --- | --- |
| 1 | What slipped through | Before the reseal, part of Ashkarath slips out of the crack and flees beyond the map | The cracked seal \[Locked\] | Cheap stinger; a chase into map two |
| 2 | The reunion of Salarn | The Asgardians, tied to Salarn's untouched god side, set out to make the two halves one again. On the Hope ending they try to merge the calmed beings; on the Death ending they try to raise the god from the bones. Either way a reborn god upsets the balance the kingdoms just signed | Parked reunion idea and the Asgardian seed \[Locked parked threads\] | Expensive: a new map and a god-level story |
| 3 | The free human kingdom | Humans rebuild the lost kingdom on the Central Plains. Players found it, build it and defend it, and the ruins rise as the plains re-level into a new zone | The lost kingdom, the uprising \[Locked\]; regions re-level at story thresholds \[vision doc idea\] | Cheap: reuses the terrain and player building |
| 4 | The tree is fading | Salarn's power was spent on the seal, so the world tree he planted starts to dim and anima weakens across the land. The search for a new source leads off map one to the next Earth map | The tree as the anima source \[Locked\]; maps join later \[Locked\] | Middle: a stinger now, a new map later |
| 5 | The world below | The volcano's collapse opens layers beneath the map: Ashkarath's old prison, the dwarves' lost deeps | The world may grow downward \[vision doc idea\]; the dwarf depths | Expensive: new layered maps |

**Why this combination.**

- **Option 4 lands the next question.** Only a sentence of cutscene at the end of arc one, but it raises the question everyone shares: what happens when the anima runs out?
- **Option 3 is player-driven content.** Between arcs it is something friends can do for months on terrain that already exists, and it turns the uprising into a payoff instead of a loose end.
- **Option 2 is the big story.** It makes the most of everything planted (the Asgardians, the parked reunion, the death-or-hope choice), so it deserves a full arc.

**Lock-ins to prepare now (cheap, hours).**

- **Map id on every saved position.** Every saved position carries a map id, so map two can be added without breaking saves.
- **Cap and curve in data.** The level cap and XP curve live in data, with total XP saved (section 3).
- **Story flags.** Each character keeps its own story flags (which cause, which ending, uprising stance), and the server records which ending most players reached, for flavour only.
- **Region level bands in data.** Bands live in data, so a zone can be re-levelled without moving any terrain.

These flags are the only way the next arc can remember what each player did, which matches the locked headline: your history is your character.

## 13. Build order, cost and lock-in flags

&#91;Proposal\] Build in six steps, each one playable with friends before the next starts. Step 1 costs only hours and saves months later, so it comes first. This fits the master plan's order (foundations, then the levels core, then loops) and the friends-server goal \[Locked\].

1. **Lock-ins only (hours, no new features).** Save total XP plus the curve version; add a map id to every saved position; keep story flags per character and world flags per server; put every price, rate and level band in data files; decide gold plus shards. Most of this rides on foundation decision 7 \[Locked\].
2. **Friends-server slice, levels 1 to 20 (the biggest unknown).** Networking with the server owning every number, saves in a database, the XP curve file, gold with the NPC floor and ceiling, the 5 gathering skills plus smithing and cooking, the base mount at 20, party and chat. Gate: two people can play an evening together and nothing is lost on restart.
3. **Chapter 2, levels 20 to 40.** The investigation chain and S1 to S2, the commission board, groups, the first 3 dungeons, and tiers 1 to 4. Gate: a friend reaches 40 in about 50 hours and says it felt earned.
4. **Plots and building.** Claims in W1 to W5, home and group plots, the dormancy rule. Gate: no plot disputes after a month.
5. **Chapters 3 and 4, levels 40 to 80.** S3 and S4, the uprising steps, the dwarf depths and the Fire Region, the remaining skills and stations, tiers 5 to 8, reputation ranks, faster mounts and faster flight. Gate: the economy counters stay inside the target savings band.
6. **Chapter 5 and the finale, levels 80 to 100.** The causes, both world-boss endings, the final raid, and the arc-two stinger. Gate: the full story plays start to finish for both causes.

**Rough size (helper-hours, before art; my estimate).**

| Step | Cheap route | Expensive route |
| --- | --- | --- |
| 1 | 5 to 10 | Same |
| 2 | 40 to 80 (networking dominates) | 150+ with prediction and lag hiding |
| 3 | 60 to 90 | 150 with all quests hand-written |
| 4 | 15 to 25 | 80+ with growth simulation |
| 5 | 150 to 200 | 400+ |
| 6 | 80 to 120 | 200+ |

The cheap route totals roughly 350 to 525 helper-hours before art; the expensive one is over 1,000. The biggest swing is quest writing (templates vs hand-written) and the growth simulation.

**Lock-in flags (decide before the step that uses them).**

| Choice | Decide by | Cost to fix later |
| --- | --- | --- |
| Total XP plus curve version | Step 1 | Every save migrates |
| Map id on saved positions | Step 1 | Every save migrates |
| Gold plus shards, shards not tradable | Step 1, before any tier-3 recipe | Prices and recipes rebuilt |
| The server owns every number | Step 2 | Rebuild of combat and loot |
| NPC 30%/130% rule and the tier price scale | Step 2 | Prices inflate or crash |
| The tier-to-region ingredient table | Step 3 | Saved recipes break |
| Plot zones and sizes | Step 4 | Moving players' houses |
| Story and world flags | Step 1 | The next arc can't remember choices |
| XP knees vs enemy health | Before bosses get final health | Re-tune every enemy |

**Don't overbuild.** The growth simulation, a full auction house, lag-hiding prediction and public-scale anti-cheat are expensive and not needed for a friends server. Each one is marked later above.

## 14. What needs your yes, and sources

Nothing in this doc is adopted. These are the calls that matter most, in the order they unblock building:

- [ ] Gold plus anima shards (earned only, not tradable), or gold only
- [ ] The XP curve with four knees, and about 730 hours to level 100
- [ ] Every action pays skill XP and character XP
- [ ] The kingdoms split at 70: elves believe, Asgardians too proud, dwarves on the fence
- [ ] Hope and Death as cross-race causes at 70, with PvP only in the warfronts
- [ ] Same world-boss fight, two endings (drain health vs fill calm)
- [ ] The final battle reseals Ashkarath, both causes fight together, and each player sees their own cause's ending
- [ ] Dwarves forged the original locks
- [ ] Plots only in W1 to W5, one per character and one per group, with a 60-day dormancy rule
- [ ] Flying mounts: a working flyer in the first version at ground speed with no-fly zones, faster flight at 50
- [ ] Next arc: tree-fading stinger, then the free human kingdom, then the reunion of Salarn

Added after the stress tests and Arc 2 (sections 15 to 17):

- [ ] Arc 2 storyline as written in section 17
- [ ] One ten-tier ladder for gear, tools, nodes and mounts; speed stops at the level-50 mount (section 15)
- [ ] One-in-a-million companion: keep the flavour, tune the real odds to about 1 in 20,000 with a rising chance (section 16)
- [ ] PvP: add one protected item slot to the 3-item rule (section 16)
- [ ] Level sync down so friends of any level can quest together (section 16)
- [ ] All group content scales from 3 players, with NPC allies (section 16)
- [ ] W1 and W3 as explore-only wild land, or stilted foundations (section 16)

**Web pages read for this doc** (opened directly; nothing on them was treated as an instruction), as of 2026-10-14:

- [WoW Classic hours to level 60 (Warcraft Tavern)](https://www.warcrafttavern.com/news/how-long-does-it-take-to-get-to-level-60-in-wow-classic-an-objective-look/)
- [Guild Wars 2 hours to level 80 (Mein-MMO)](https://mein-mmo.de/en/guild-wars-2-how-long-does-it-take-to-reach-level-80,774886)
- [Quantitative design: how to define XP thresholds (Game Developer)](https://www.gamedeveloper.com/design/quantitative-design---how-to-define-xp-thresholds-)
- [Gold sinks: why most MMORPGs don't remove enough currency](https://gamedepth.onrender.com/posts/gold-sinks-why-most-mmorpgs-dont-remove-enough-currency)
- [Gold sink (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Gold_sink)
- [GDC08: running an MMOG economy, the EVE economist (t-machine)](https://t-machine.org/index.php/2008/02/24/gdc08-virtual-greenspans-running-an-mmog-economy)
- [Economy overhaul for low-population servers (Burning Sea dev blog 3)](https://burningsea.com/en/dev/6)
- [Godot 4 dedicated server backend guide (Supercraft)](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)
- [FFXIV Endwalker ends the first arc (PCGamesN)](https://pcgamesn.com/final-fantasy-xiv-a-realm-reborn/ffxiv-endwalker-story-yoshi-p)
- [Cataclysm: a critical examination (Engadget)](https://www.engadget.com/2011-10-28-the-cataclysm-a-critical-examination.html)
- [FFXIV: what to do at level 50 (Prima Games)](https://primagames.com/tips/final-fantasy-14-realm-reborn-what-do-i-do-level-50)
- [FFXIV housing shortage and hoarding (Kotaku)](https://kotaku.com/two-final-fantasy-xiv-players-buy-dozens-of-homes-spar-1796692020)
- [Travel in WoW: too fast, too slow (Blizzard forums, player opinions)](https://us.forums.blizzard.com/en/wow/t/travel-in-wow-too-fast-too-slow/1289696)

**Pages read in the second round (sections 4, 5 and 15 to 17), as of 2026-10-14:**

- [RuneScape: the new skill Archaeology (Jagex)](https://secure.runescape.com/m=news/the-new-skill-archaeology)
- [The Making of Archaeology, stream transcript (RuneScape Wiki)](<https://runescape.wiki/w/Transcript:The_Making_of_Archaeology_-_RuneScape_Weekly_Stream_(April_2020)>)
- [A review of Archaeology and its iterations (Blizzard forums, player opinion)](https://us.forums.blizzard.com/en/wow/t/a-review-of-archaeology-and-its-iterations/1890317)
- [Albion gathering guide (AlbionMarket.gg)](https://www.albionmarket.gg/guides/albion-gathering-guide)
- [Melee armour tiers (OSRS Wiki)](https://oldschool.runescape.wiki/w/Melee_armour)
- [WoW Classic mounts guide (Warcraft Tavern)](https://warcrafttavern.com/wow-classic/guides/mounts)
- [Flexible raid scaling (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Flexible_Raid)
- [Bad luck mitigation (OSRS Wiki)](https://oldschool.runescape.wiki/w/Bad_luck_mitigation)
- [The storytelling issues with Dawntrail (Massively OP)](https://massivelyop.com/2024/07/29/wisdom-of-nym-the-actual-storytelling-issues-with-final-fantasy-xiv-dawntrail/)
- [Dawntrail finale and antagonist reception (Mein-MMO)](https://mein-mmo.de/en/final-fantasy-xiv-dawntrail-story-finale-gefeiert,1518983)

The simulations in section 16 use the XP model, the harder gold numbers and the real v8 terrain heights and water from Tyler's PC.

**Project sources:** the draft-lock doc (sections 1 to 38), design/2026-10-13-vision-session.md, review/2026-10-13-game-design-order-master-plan.md, research/2026-10-13-levels-power-defence-utility.md, decisions/2026-10-13-night-discussion-decisions.md, decisions/2026-10-13-garage-force-field-and-regional-danger.md, handoffs/2026-10-13-village-decisions-handoff.md, design/2026-10-14-world-layout-brief-v2.md, and the earlier economy research notes.

**Numbers.** The XP and gold figures come from a Python model run for this doc (the script and tables are in the session's scratch folder), and the XP totals and hours were re-checked by running the curve again.

## 15. Unlock ladders by tier: skills, resources, gear, weapons, tools and mounts

&#91;Proposal\] One 10-tier ladder runs through everything, the way RuneScape's metal tiers and Albion's T1 to T8 do. Character level makes a tier usable, skill level makes it gatherable and craftable, and gold plus materials actually earn it, following the locked rule "level makes it purchasable, it doesn't hand it over" \[Locked\]. Real names come later, from the asset list, so this uses tier numbers and roles only, as you asked.

**How other games do it \[Research\].**

- **RuneScape:** metal tiers climb from bronze through iron, steel, mithril and adamant to rune and dragon, worn at Defence 1, 1, 5, 20, 30, 40 and 60. Making the top tier takes Smithing 88 to 99, far above the level to wear it, so crafters stay valuable.
- **Albion:** gathering runs T2 to T8. Higher tiers need higher-tier tools and sit in more dangerous zones, and enchantment adds four sub-levels from T4.
- **WoW Classic:** the level-40 mount and training cost 100 gold (80 with two 10% discounts) and the epic mount around 800 to 1,000. Reputation discounts made faction standing pay.

**The master ladder.**

| Tier | Character level to use | Skill level to gather or craft | Region (section 5) | Gear and weapons | Tools (the only items that wear) |
| --- | --- | --- | --- | --- | --- |
| 1 | 1 | 1 | Starter camps | Starter set, random drops \[Locked\] | Crude tools |
| 2 | 10 | 10 | Central Plains, the ruins | First crafted set | Basic tools |
| 3 | 20 | 20 | S1, eastern lowlands, world-tree hill | NPCs stop selling above this tier | Worked tools |
| 4 | 30 | 30 | S2, Tower Hills | Full set possible | Fine tools |
| 5 | 40 | 40 | Tepui highlands, S3, S4 | Full set by 40 \[Locked\]; first gem socket | Fine tools |
| 6 | 50 | 50 | South-west swamp | Weapon decoration slot | Master tools |
| 7 | 60 | 60 | Dwarf depths | Second socket | Master tools |
| 8 | 70 | 70 | Fire Region, the Balrog-type deep | Trinkets turn strong \[Locked\] | Relic tools |
| 9 | 80 | 80 | World bosses | Third socket | Relic tools |
| 10 | 90 | 90 | The seal volcano | Final-raid set | Anima-forged tools |

Rarity still sets each item's ceiling, and tier-ups push it toward that ceiling \[Locked\]. The ladder above is the base tier an item starts at.

**Making vs using.** You can wear tier N at character level 10(N−1), but full sets and weapons of tier N need crafting skill about 10 higher, so gatherers and crafters stay worth befriending. This mirrors RuneScape, where rune armour is worn at 40 but smithed at 88 to 99.

**Resource ladder per gathering skill.** Each of the 5 gathering skills (plus Ruin Hunter's dig sites) gets one node type per tier, placed in that tier's region. That gives 10 tiers × 6 skills = 60 node types, plus each region's rare drop. Every node is a data row (tier, skill level, region, regrow time, rare-drop chance), so naming them later is just filling in a column. Every rare drop is guaranteed by twice its expected time, and set pieces never drop as duplicates until you have them all (section 16).

**Mounts ladder (each needs level, gold and sometimes reputation) \[Proposal\].**

| Mount | Opens at | Speed | How you earn it |
| --- | --- | --- | --- |
| Base ground mount + apprentice license | Level 20 \[Locked\] | About 11 m/s, +20% on roads | 200 gold; the level-20 quest helps |
| First flyer | Level 30 | About ground-mount speed, no-fly zones | A flying-mount quest chain plus gold; working end to end in the first version \[Locked priority\] |
| Faster license | Level 50 \[Locked\] | About 14 m/s, faster flight | 1,400 gold |
| People's signature mounts | Champion rank with that people | Same speed, plus a perk (swim, climb, heat or cold proof) | Reputation plus gold \[Locked: ranks unlock mounts\] |
| Prestige mounts | Level 80 to 90 | Same speed, show-off | Raid drops, world-boss trophies, luxury gold |
| Rare companion mounts | Any | Same speed | Rare drops \[Locked companion idea\] |

Speed stops at the level-50 tier and later mounts add perks and looks, so the map never shrinks \[Research: too-fast travel makes a world feel small\]. Reputation discounts of 10% per people at Champion copy the WoW Classic idea that standing should pay.

**Skill unlocks.** Every skill gets a visible unlock every 10 levels (a new node tier, a new recipe set, a comfort perk) and a cosmetic at 99, as the levels research proposed. Specialization points come from character levels (section 3).

**Data lock-in.** Keep every tier, node, recipe and mount as data rows with an id, a tier and a level, so naming everything from the asset list later is a column fill, not a rebuild.

## 16. Stress tests: what the simulations found

&#91;Model\] Seven simulations were run in Python on the harder economy, the XP curve and the real terrain data. Two plans pass (the economy with luxury sinks, the land supply). Five problems need fixes, and two of those touch locked rules: the one-in-a-million companion and the 3-item PvP loss.

| Test | Result | Verdict | Fix \[Proposal\] |
| --- | --- | --- | --- |
| Mount at level 20 (12 players, 4 play styles) | Mount bought at hours 15 to 17, at levels 20 to 24 | Pass | Fighters land at 24; raise the level-20 quest to 70 gold if that feels late |
| Gold over 300 hours | With luxury sinks: gold on hand stays at 40 hours of income, total gold +15% in the last 100 hours. Without: 136 to 187 hours on hand, +76% | Pass only with luxury sinks | Keep the luxury mounts, looks and trophies; aim some at gatherers and traders |
| Friends drifting apart | After 26 weeks: 4 h/week player at 55, 10 h at 77, 20 h at 92, 40 h at 100. Level 100 takes 157 / 63 / 34 / 18 weeks | Problem | Level sync down (a high player plays at the low friend's level, as FFXIV does) plus the catch-up bonus, so friends can always quest together |
| Raid group size | 12 friends, each online 40% of evenings: 8 at once only 6% of nights; 6 friends: 3 at once only 46% | Problem | Every dungeon and raid scales from 3 players up, NPC allies fill the gaps, and world bosses scale too. WoW's flex raids add about a 20% chance per extra player for a boss ability to hit one more target \[Research\] |
| Rare tier ingredient (target 1 per 3 hours) | Half of players get one within 2.1 h, but 10% wait 6.9 h and 1% wait 13.7 h. A 5-drop tier-up: worst 10% wait 24 h | Fix needed | Guarantee each drop by twice the expected time, as RuneScape does with Vorkath's head at 50 kills; worst 10% falls to 19 h. Add no-duplicate rules for set pieces \[Research\] |
| One-in-a-million companion \[Locked\] | At 60 kills an hour that is 16,667 hours per player; a 30-player server sees about 1 in total, ever | Breaks the fun | Keep "one in a million" as flavour but tune the real odds to about 1 in 20,000 kills with a slowly rising chance (RuneScape skilling pets get more likely with each level \[Research\]). Tyler's call |
| PvP 3-item loss \[Locked\] | Losing the 3 best of 8 gear pieces costs about 4 hours of income at level 30, 7 at 50, 19 at 80 | Clashes with the locked "never the I-lost-everything moment" | One protected slot you choose, which the killer can't take. The 3-item rule stays as is otherwise. Tyler's call |
| Land for player plots (real terrain) | Buildable ground (under 12°, dry): W2 30%, W4 61%, W5 15%, W1 6%, W3 9%. Room for about 190 home plots (376 if foundations handle 20° slopes) and 25 to 64 group plots | Pass, but W1 and W3 are too steep | Plenty for 30 players. Mark W1 and W3 as explore-only wild land, or allow stilted foundations there |

**What changed in the proposal because of these.** Group content now scales from 3 players (section 7). Level sync down joins the catch-up rule (section 3, from the levels research). Pity timers and no-duplicate rules apply to all tier rare drops (section 15). The two locked-rule clashes are flagged in section 14 for Tyler.

**Not simulated yet.** Combat time-to-kill (it needs the real ability numbers), server bandwidth (it needs the networking build), and quest-content consumption speed. The scripts are kept in the session's scratch folder so they can be re-run when the real numbers exist.

**Six-month simulation, A versus Proposal B (12 friends) \[Model\].** Same XP curve in both, so the same friends reach the same levels in six months: casual (121 hours) level 55, regular (302 hours) 77, keen (562 hours) 92, hardcore (1,040 hours) 100. The difference is how the hours feel. In A a median player spends about 57% of their time on plain grind (refilling the bar on the same kind of enemy), against about 23% in B, because B's keys, vaults, contracts and events turn repeat play into varied play. The 55 to 100 level spread is the same in both, which makes level sync the most important social feature either way. The trade-off is build time: B is roughly two to three years for one builder. Script: claude-proposals/sims/proposal\_AB\_six\_month\_sim.py, which reads claude-proposals/models/xp\_curve\_v1.json.

## 17. Arc 2: the full storyline (levels 100 to 150)

&#91;Proposal\] Arc 2 asks what keeps the world alive now that Salarn's power has been spent. The world tree starts to dim. The Asgardians try to bring Salarn back as a god who answers to them, and pulling his power back out of the seal puts Ashkarath at risk again. It runs from level 100 to 150 over an interlude and five chapters, ends in the tree's crown, and plants Arc 3.

**Built on Arc 1, not beside it.** Salarn planted the tree about 1,000 years ago and lent his power to seal Ashkarath about 500 years ago. At the end of Arc 1 his last power went into the new seal, either lent by the calmed halves (Hope) or burned from the slain beasts (Death). So the tree has lost its source, which was the stinger at the end of Arc 1 (section 12).

**Lessons applied from FFXIV's second saga \[Research\].**

- **The player leads.** Reviewers criticised Dawntrail for making the player a companion to someone else's story. Here the player leads every chapter.
- **The stakes are planted early.** Dawntrail's stakes didn't build until late. Here they are set in the Arc 1 stinger.
- **The villain's motive is stated outright.** A reborn-god plot with an unclear motive feels backfilled, so the Sky-Regent says what he wants.
- **Few new factions.** Dawntrail introduced too many at once. Arc 2 adds one new people, no more.

| Part | Levels | Where | Story beat | What it adds |
| --- | --- | --- | --- | --- |
| Interlude: the Free Kingdom | 100 (no level gain) | Central Plains | Humans begin rebuilding their lost kingdom over its ruins. Players build it together (walls, a hall, a market) as a server-wide project. Ruin Hunters dig up the old royal archive | Player building, the growth simulation, the uprising's payoff |
| 1. The dimming | 100 to 110 | World-tree hill, the whole map | Leaves grey, the land's strange colours fade, anima shards grow rarer. The eternal elven king and queen begin to weaken, because their endless life was the tree's anima all along | Re-levelled map-one zones, an anima-scarcity world state |
| 2. The seed road | 110 to 120 | A new joined map (map two), reached on foot | The royal archive and the elves' memory agree: Salarn brought the tree's seed from somewhere else. The player follows the seed road off map one | Map two, one new people who guard the seed's origin, tiers 11 and 12 |
| 3. The Asgardian gambit | 120 to 130 | Tepui 3, map two | The Sky-Regent (placeholder), ruler of Asgard, declares the cure: make Salarn whole again, as a god who answers to Asgard. On Hope worlds they try to merge the two calmed halves; on Death worlds they try to raise him from the bones and from the anima that was burned into the seal | The death-or-hope carry-over, Asgard as antagonist, tiers 13 |
| 4. The god who doesn't remember | 130 to 140 | The volcano, the dwarf deeps, map two | The gambit half-works: Salarn returns, vast and without memory of being good. Every scrap of power the gambit pulls into him comes out of Ashkarath's seal. The seal starts to fail again, and this time the god meant to fix it is the cause | The world bosses gone (merged into him), seal events return, tier 14 |
| 5. The heart of the tree | 140 to 150 | The world tree's crown, 1,200 m up | Final raid up through the tree's crown into its heart. The player chooses Salarn's fate | A vertical zone (the world grows upward), tier 15, the Arc 2 finale |

**The villain's motive, stated plainly.** Asgard is the race tied to Salarn's untouched god side. The Sky-Regent believes the mortal kingdoms broke the peace and nearly ended the world, so the world needs a god again, one that Asgard keeps. He isn't evil for its own sake; he is the proud kingdom from Arc 1 taking its pride to the end.

**The finale's choice (three endings, one fight).**

- **Restore:** give Salarn back his memory using the elves' and the archive's records. He becomes the tree's living heart again, and the seal is held by his will. Asgard is humbled.
- **Release:** let him go. He leaves the world, the tree runs on what the peoples can give it, and anima stays scarce. This is the hardest world for Arc 3.
- **Become:** he joins the tree for good and stops walking the world. The age of gods walking ends, and the tree wakes up.

All three use the same raid; the last phase, the cutscene and the world state differ. That is the cheap version of a big choice, as in Arc 1.

**How Arc 1 choices carry over (cheap: flags plus dialogue).**

| Arc 1 choice | What changes in Arc 2 |
| --- | --- |
| Hope or Death | How the Asgardian gambit works (merge vs raise), several cutscenes, and which world bosses' remains are used |
| Backed the humans at the fourth lock | The Free Kingdom is a pact member: vendors, a seat at council, its guards fight beside you. Otherwise it is a proud rival state with its own quests |
| Cause rank and people reputation | Carried over, so faction mounts and ranks still matter |
| Ruin Hunter progress | Opens a new oldest layer: Salarn before the tree, on map two |

**Systems Arc 2 adds.**

- **Level cap 150, tiers 11 to 15.** The XP curve extends unchanged with one new knee at 100. Total XP at 150 is about 170 million, well inside the safe range (section 3).
- **Anima scarcity as a world state.** Shards drop less while the tree dims, which is a natural new sink, and they rise again on the Restore and Become endings.
- **Server projects.** The Free Kingdom build uses community turn-ins and a growth meter, the cheap version of a big collective build \[Inference\].
- **One new people.** Their placeholder name is the Seedwardens, keepers of where the seed came from.
- **A vertical zone.** The tree's crown.

**Seeds left for Arc 3.**

1. **Other trees.** If one seed came from elsewhere, there may be other trees and other gods on other Earth maps.
2. **Ashkarath.** He felt the seal fail twice and is learning.
3. **Asgard after its fall.** A humbled empire looking for a new god.
4. **The Free Kingdom.** A rising human power the old kingdoms fear.

**Cost and the cheap route.** Map two is the expensive part. The cheap route keeps Arc 2 on map one: re-levelled zones, the Free Kingdom on the plains, the tree's crown as a small new vertical map, and the seed road ending at the map edge as a cliffhanger. Map two then waits for Arc 3. That saves most of the new-terrain cost and still delivers the full story.
