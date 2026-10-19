# Start small: crafting bones that grow without rebuilds

**Bottom line: build crafting as one small, data-driven "recipe in, item out" function, and make every deeper crafting style a layer that reads or writes properties on items.** The notes show more than 20 distinct crafting models, but they differ mostly in *where the player's decision lives*: choosing ingredients, choosing a tool, executing a skill test, or planning logistics (this report's reading, not a stated taxonomy). Because those layers all act on the same few things (an item with a quality number, tags and traits; a recipe; a station tag), a solo developer can ship an instant-craft core first and add quality, traits, stations, timers, minigames, progression and orders later. Retrofitting is the main danger, and the notes point to a short list of choices that are cheap now and costly later: **stable text IDs for everything, items split into "definition" (shared data) and "instance" (this one item's state), a single `craft()` entry point, a `save_version` number, and tags instead of hard-coded item names.** Cheapest high-payoff options for a solo developer (report estimate): fixed recipes, station tiers, a small trait system, rule-matching cooking, NPC orders and timers. Most expensive in content or balance (estimate): part-based monster gear trees, modifier-pool gambling, real-time minigames and anything that needs servers. Everything about Godot 4.7 specifically rests on one secondary news article; treat 4.7 claims as unconfirmed.

**How to read this.** Facts are cited inline. "(est.)" and "Inference" mark this report's own judgement, including all cost ratings; no source measured solo-developer effort. "Third-party" means a fan or guide site, not the developer. "The notes" means the research notes this report was built from. Jargon is explained in plain English where first used.

---

## 1. Twenty-plus crafting models, grouped by where the player's decision lives

Basics for WoW quality tiers and orders, GW2 Mystic Forge, Albion refining, Black Desert workers, FFXIV Ishgard Restoration and Path of Exile currency orbs are summarised in one line each below, with their original sources; the full write-up lives in the earlier MMO-systems report. Cost key: **Cheap** = mostly a data table plus a formula; **Medium** = real UI or authored content; **Expensive** = large content volume, heavy balancing, or servers. All ratings are (est.).

### 1a. Recipe and discovery models

| Model (plain English) | Games | Why players like it | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Fixed recipe list**: "these items make that item." | Valheim, most RPGs; recipes unlock automatically when ingredients are found ([Corrosion Hour](https://www.corrosionhour.com/how-does-food-work-in-valheim/)) | Clear goals; wishlists | Cheap | Low. Risk: dull if it is the only layer |
| **Hidden-recipe discovery**: recipes are not shown; experiment to find them. | GW2 Mystic Forge: unlisted recipes, about 20% chance of a higher tier, often a net loss so it doubles as a sink, meaning something that removes goods from the economy ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Mystic_Forge)) | Discovery feels clever | Cheap (lookup table) | Hidden-versus-listed visibility is hard to change later; players need in-game hints |
| **Rule-matching free combination**: drop up to five ingredients in a pot; the game checks category rules in priority order. | Breath of the Wild: invalid mixes give "Dubious Food"; effect points stack to thresholds; each unique material has a base 5% chance of a bonus ([Zelda Wiki](https://zeldawiki.wiki/wiki/Cooking_in_Breath_of_the_Wild)) | A few rules yield many outcomes; experimenting feels inventive | Cheap to Medium | Needs a clear rule priority list; mixed effect categories cancel effects, which must be explained |
| **Spatial experimentation**: each ingredient moves a point on a map; stop in the right zone. | Potion Craft: start at map centre, grind to extend reach, boil to lock in, hazard zones ruin it, successes save to a recipe book ([HackerNoon, a review](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)) | Tactile, instantly readable | Medium (art and UI heavy) | Ingredient "vectors" and map regions become hard to rebalance |
| **Blueprint ownership and research**: you own a plan with limited or unlimited uses and can improve it. | EVE Online: Blueprint Original (unlimited runs) vs Copy (fixed runs, sold by contract); Material Efficiency cuts materials, Time Efficiency cuts time; invention is the only route to top-tier items ([EVE University](https://wiki.eveuniversity.org/Blueprint)) | Long-term investment; tradable assets | Medium; value is mostly in multiplayer | **Skip for single-player** (see section 5) |

### 1b. Slot, component and inheritance models

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Slot/component synthesis**: a recipe is a board of slots; the right materials unlock neighbouring slots. | Atelier Ryza 3: slots for effects, traits and quality; matching element needed; "Auto-Add" fills for you ([GINX](https://www.ginx.tv/en/atelier-ryza-3-synthesis-system-explained)) | Choice depth like planning a skill sequence, with no fast-reflex skill needed, so it suits a controller | Medium (UI heavy, authored materials) | Changes what a recipe *is*, so decide early whether you want it |
| **Trait inheritance**: ingredients carry traits (small named perks) that pass to the product. | Atelier Ryza 2: up to three traits per item, trait slots unlock by rebuilding, ingredient level and element colour matter, quality can reach 999+ ([Prima Games](https://primagames.com/?p=314653)) | Deep min-maxing; each item feels authored by you | Medium | Needs item *instances*, not plain stacks. Risk: UI complexity; clashes with random-affix gambling (inference) |
| **Part-based gear tree**: weapons are nodes in a tree; each node costs monster parts. | Monster Hunter Wilds: 14 weapon trees; upgrades replace the base weapon; a wishlist notifies you when you can afford a pick ([Prima Games](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)). Artian weapons: three random-dropped parts set element/status, five ore-fed upgrade levels ([Loot Level Chill](https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/)) | Bosses become shopping lists | Medium-Expensive (content per monster) | Heavy authored content; competes with random loot for "gear identity" (inference) |
| **Attach/fuse**: bolt one object onto another, keeping the base. | Tears of the Kingdom: fuse adds attack value; fused weapons tend to break first; fusion can be undone from the menu ([Nintendo Wire](https://nintendowire.com/guides/the-legend-of-zelda-tears-of-the-kingdom/basics-of-fusing/)) | Emergent play with world objects | Medium | Special cases multiply per material |

### 1c. Quality, rarity, upgrade, reroll, socket and dismantle

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Quality tiers from skill vs difficulty**: output tier comes from your skill plus reagent quality compared with a recipe's difficulty. | WoW Dragonflight: five tiers, specialisation knowledge, proc-style (chance-triggered) bonuses ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)); reagent quality alone can add large skill, e.g. +100 in a guide example ([Wow-Professions, third-party](https://www.wow-professions.com/guides/dragonflight-crafting-system-overview)) | Gear and skill visibly matter | Cheap | Lock-in: the difficulty scale. Risk: many stats to balance |
| **Recraft**: reopen a made item to swap optional reagents or raise quality; replaced reagents are lost ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)) | WoW | Fixes mistakes without total loss | Cheap | Item must remember its crafting history (an instance field) |
| **Tool-per-action modifier crafting ("currency crafting")**: each consumable does one edit, such as reroll, add or remove a perk. | Path of Exile: about ten orb types plus essences, bench, fossils and corruption that can ruin an item ([Maxroll, third-party](https://maxroll.gg/poe/resources/crafting-resources)); built around items-as-currency ([GGG](https://pathofexile.com/forum/view-thread/55102)) | Gambler/planner depth, long endgame | Expensive (hundreds of perks, tags, weights; players rely on an external simulator) | Hard to reverse; clashes with trait inheritance |
| **Add/reroll with capped tries** | Diablo 4 Tempering: reusable manuals add a chosen perk; Rare items get 1 reroll, Legendary 3, plus 1 per Greater Affix; spent perks lock (numbers unreliable, see section 7) ([Icy Veins](https://www.icy-veins.com/d4/guides/tempering-guide)); Masterworking raises existing perks over 12 ranks ([Prima Games](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained)) | You choose the result; randomness sits in the resources | Medium | Cap size is a core balance dial |
| **Upgrade by consumption**: the old item is used up to make the next tier. | Palia tools: four tiers, each upgrade consumes the previous tool, recipes bought at skill 3/6/9 ([Palia Wiki](https://palia.wiki.gg/wiki/Tools)) | Simple, readable progress | Cheap | Tier ladder values are hard to change later |
| **Dismantle / salvage / desynthesis**: break items into parts. | FFXIV desynthesis: per-class skill; failure often gives low-value sand; the only source of some items ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Desynthesis)). Guild Wars 1 Salvage: extracting upgrades has a base 50% chance to destroy the item; "Perfect" kits remove that risk ([Guild Wars Wiki](https://wiki.guildwars.com/wiki/Salvage)). Artian breakdown gives ore ([Loot Level Chill](https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/)) | Spare loot becomes useful; rare parts feel earned | Cheap | Yield percentages unsourced. Probability-only destruction annoys players unless a safety item exists (inference) |
| **Sockets/gems/reforging** | Not retrieved for any specific game | n/a | n/a | **Gap**: nothing here is sourced; design from first principles as "traits with a slot count" |

### 1d. Process layers: when and how the craft happens

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Instant craft** (press, receive) | Most RPGs | No friction | Cheapest | Baseline lane every other layer should keep |
| **Machine load-and-wait**: load an input; a timer converts it. | Stardew Valley: Keg wine about 6.25 days, mead 10 hours, coffee 2 hours; Casks add a second timed layer that raises quality tiers (silver at 14 days, gold at 28, iridium at 56 for wine); no failure ([Stardew Wiki](https://stardewvalleywiki.com/Artisan_Goods)) | Planning without execution stress | Cheap | Timestamps, not frame timers, so it survives quitting |
| **Queues / idle workers**: crafters or workers run jobs while you are away. | Black Desert: crafting ticks every 5 minutes, node jobs every 10; "Complete Now" speed-ups cost silver ([Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)) | The world works while you are away | Cheap (formulas plus end-timestamps; cap offline catch-up, est.) | Players optimise around rates; nerfs feel like theft; skip-for-money reads as monetisation |
| **Skill-rotation minigame**: spend a point budget on a sequence of skills. | FFXIV: Progress, Quality, Durability and CP (a point budget); random step "conditions"; collectables turn quality into a score ([Icy Veins](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv); [skills guide](https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv)) | Skill expression | Expensive (skill library, balance) | Players solve it with calculators and macros (inference); one forum thread argued crafting "should either be interactive or automated" ([FFXIV Forum](https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.), single dated thread) |
| **Action/timing minigame** | Fantasy Life i: fill a completion gauge in limited turns; press, hold, rapid-tap, stick-rotate; up to two companions add half and a quarter of their stat ([GamerGuides](https://www.gamerguides.com/fantasy-life-i-the-girl-who-steals-time/guide/getting-started/introduction/crafting-system-explained)) | Tactile, anime-friendly | Expensive (animation, input, accessibility) | Per-profession variants multiply work. Companion-stat support lets non-skilled players still reach quality |
| **Timed multi-step cooking** | Palia: learn recipe, then chop/stir/flip/bake against a timer; failing gives Ruined Food ([Palia Wiki](https://palia.wiki.gg/wiki/Cooking)) | Hands-on feel | Medium | Same minigame costs, smaller scale |

### 1e. Failure, pity and durability

"Pity" means a hidden or visible counter that guarantees success after enough failures, so bad luck has a ceiling.

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Pity gauge** | Lost Ark honing: failures fill a hidden "Artisan's Energy" gauge; at 100% the next attempt is guaranteed; materials are consumed every attempt ([PlayNews, third-party; increments not stated](https://www.playnews.gg/en/guides/lost-ark-honing-1650-the-complete-strategy-to-hone-your-t4-gear-without-wasting-materials-july-2026)) | Bounded worst case | Cheap (one counter) | Hidden pity costs trust; a visible meter is easier to explain (inference, no source compares them) |
| **Failstacks / safe zones** | Black Desert: safe levels (e.g. armour to +5), forced levels, failures raise later odds, durability loss, optional protective stones ([Black Desert Foundry](https://www.blackdesertfoundry.com/upgrading-gearfailstacking-guide); [Inven](https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing)) | Failure becomes progress | Cheap-Medium | Grows into a meta-game of stack building (inference). Exact odds are not published in the sources |
| **Craft failure bounded by a meter** | FFXIV: a craft breaks only when durability hits 0, unless that step finishes Progress ([Icy Veins](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv)) | Failure feels fair | Part of rotation system | n/a |
| **Failure that costs cheap things** | Evennia's crafting module lets each recipe choose whether failed crafts consume ingredients ([Evennia docs](https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html)) | Low frustration | Cheap (one flag) | n/a |
| **Durability and repair** | Palia: tools lose durability, repair costs gold or kits, and a fully worn tool *downgrades one tier* instead of vanishing ([Palia Wiki](https://palia.wiki.gg/wiki/Tools)). Breath of the Wild durability made players hoard weapons ([Unwinnable, opinion](https://unwinnable.com/2017/04/27/weapon-durability-in-breath-of-the-wild/)) | A repair money sink | Cheap | Can feel punishing with no offsetting crafting or repair |

### 1f. Progression, specialisation and recipe sources

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Level-gated unlock table** | Palia furniture sets unlock at levels 1 to 8 with a 25 to 750 gold first-recipe price; guild at level 10 with weekly challenges ([Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)) | Clear ladder | Cheap | Level curve values |
| **Knowledge-point specialisation** | WoW Dragonflight: totals from 400 (Skinning) to 800 (Blacksmithing) points; first-craft bonuses are capped; many sources are weekly ([Blizzard Watch](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)) | Meaningful build choices | Expensive (content in every zone, resets) | Reviewer: "much more interesting" but "much harder to level", needing third-party trackers |
| **Specialist slots** | FFXIV: only three crafters can be specialists; soul gives +20 Craftsmanship, +20 Control, +15 CP ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Specialist_System)); specialist recipes are cosmetic-only | Small, safe flavour | Medium | Conflicting sources on swap limits (see section 7) |
| **Station tiers tied to exploration** | Valheim: stations are upgraded by building add-on pieces nearby; Workbench has 4 upgrades, Forge 6; top levels need hard-biome materials; a roof and about 70% cover are required ([allthings.how](https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/); [GameSpot](https://gamespot.com/articles/valheim-workbench-upgrades-how-to-enhance-your-crafting-station-to-level-5/1100-6488182/)) | Crafting pulls you to new areas | Cheap (a requirement field) | Tier ladder values |
| **Mastery meter** | Black Desert Life Skill Mastery raises rewards and batch size (Korean June 2018 build, may be outdated) ([Inven](https://www.invenglobal.com/articles/5485/life-skill-mastery-and-new-life-skill-gear-added-in-kr)) | Long-term growth | Cheap | Outdated source |

### 1g. Orders, economy, codex and links to the rest of the game

| Model | Games | Why liked | Cost (est.) | Lock-in / risk |
|---|---|---|---|---|
| **Commission / order board (NPC)** | Potion Craft: customers arrive with problems, optional extra requirements pay more, reputation chooses who comes, no time limit ([HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)) | Demand without other players | Cheap | Low |
| **Commission (player-to-player)** | WoW orders: public, guild, personal; reported problems: public orders filled instantly, uncertain result quality, poor matchmaking ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Crafting_orders); [Warcraft Tavern](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)) | Social profession | Expensive (needs players) | Skip for single-player |
| **Gathering interlock** | OSRS Smithing needs Mining and feeds Fletching, Ranged and Magic ([OSRS Wiki](https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing)); Potion Craft's garden yields a random set each day ([HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)) | Gathering never feels like a separate chore | Cheap | Daily seeded randomness forces adaptation |
| **Return-rate refining** | Albion: about 15.3% base, 36.7% in a bonus city, 53.9% with the bonus and "focus", a spendable resource (third-party figures) ([AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)) | Region matters | Cheap | Item value doubles per tier, baking in economic scale |
| **Collective / turn-in goals** | FFXIV Ishgard Restoration ([Aywren](https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11)); Splendorous tools need collectables from crafters and gatherers into one component currency ([Icy Veins](https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two)) | Shared purpose | Cheap as a local "town rebuild meter" (est.) | Low |
| **Codex / recipe book / wishlist** | Potion Craft saves brews to a recipe book; Monster Hunter's wishlist ([HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator); [Prima Games](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)) | Removes "what do I farm" friction | Cheap (one table, one screen) | Recipe visibility rules |
| **Housing/decor crafting** | Palia furniture, ingredients from other skills ([Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)) | Cosmetic sink, no combat balance impact | Cheap | Low |
| **Combat tie** | Monster-part weapons (MH), item-currency gear (PoE), Albion's player-made gear fed by loss in full-loot PvP ([ExitLag, third-party](https://www.exitlag.com/blog/albion-mmo-meaning/)) | Crafting output is what the game demands | Varies | Pick one owner of "gear identity" |
| **Quest/exploration tie** | Valheim station tiers, Palia bundles (collection requests that gate questlines) ([TechRaptor](https://techraptor.net/gaming/guides/palia-bundles-guide)) | Crafting feels purposeful | Cheap | Low |

**Two models are not sourced at all**: Factorio/Satisfactory-style automation chains and Borderlands-style procedural item generation. The notes record failed fetches; see section 7.

---

## 2. Why crafting feels meaningful: it is a receipt for something you did

Across the notes, crafting works when its output is what the rest of the game asks for. Monster Hunter turns each kill into a shopping list, Valheim makes a better workbench require a harder biome, Albion's gear is made by players and destroyed in full-loot fights, and FFXIV's Splendorous tools are said to "compete with endgame gear" but need both crafters and gatherers ([Icy Veins](https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two)). It feels like a chore when output is cosmetic-only or progress is only a number. Inference: cosmetic-only crafting is a safe lane for *extra* content because it cannot break combat balance, which is how FFXIV uses specialist recipes ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Specialist_System)). No source offers retention data on crafted-versus-dropped gear; the evidence is descriptive.

Combination guidance (inference, not sourced): good partners are stations plus fixed recipes, a quality number, a 2-3 slot trait cap, tag-based cooking buffs, workers running ordinary recipes, and a few hidden recipes. Poor partners without care are modifier gambling plus trait inheritance (two random sources on one item), part-based monster trees plus procedural loot (both own gear identity), and deep minigames plus workers (a minigame cannot run unattended, so give workers a fixed average quality).

---

## 3. The bones: a minimal blueprint

### 3a. Core entities, and which ones collapse into tags and properties

Evidence from a GameDev.net design thread, Minecraft's JSON recipes and Evennia's crafting module converges on one shape: things are bags of **tags** (labels such as `metal`, `forge`) plus **properties** (numbers such as `hardness`), recipes *query* tags rather than naming items, and everything is referenced by stable IDs ([GameDev.net](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/); [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/); [Evennia](https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html)). The mapping below is this report's synthesis.

| Your concept | Becomes | Needs its own code class? |
|---|---|---|
| **Item** | `ItemDef` (shared, read-only data: id, name key, tags, props, stack rule) and `ItemInstance` (this item's state: quality, traits, durability, history, count) | Yes, the def/instance split is the key hook |
| **Material** | An `ItemDef` with tags like `metal` and props like `purity` | No, just tags |
| **Property / Trait** | Property = `key: number` with a *merge rule* (sum, max, min, average) so conflicting values have a defined answer, which the source thread left unresolved. Trait = `{trait_id, source, magnitude}` list on the instance | A small `TraitDef` table |
| **Recipe** | `RecipeDef`: id, process id, inputs (item or tag query, quantity, minimum props), tool tags, station tag, outputs, unlock condition | Yes (a verb) |
| **Station** | Any entity offering a tag such as `forge`, plus optional tier | No, just tags |
| **Process** | A named verb (smelt, assemble, brew, dismantle) choosing which resolver code runs; keep a small fixed list | Yes, small |
| **Quality** | A number on the instance plus a tier-threshold table | No |
| **Profession** | A skill id plus XP curve data; recipes reference it as a requirement | No |

How they connect:

```
Recipe --needs--> input queries (tags/props) + tool tags + station tag + profession level
Recipe --uses--> Process (which resolver)
craft(request): validate -> consume inputs -> resolver computes quality/traits
                -> create ItemInstance(s) -> emit event -> return result
Station --offers--> tags (+ tier)      Profession --gates--> recipes
Event "crafted" --> codex, quests, achievements, XP
```

Two Godot-flavoured ideas worth stating (inference; no tested code): compute final stats from an ordered **modifier stack** (base, then additive, then multiplicative, then clamp) *on demand* and store the sources in saves, so fixing a trait definition later corrects old items. And expand a tag hierarchy once at load so queries become fast set-intersections.

### 3b. The smallest first slice

Build this and nothing more: roughly 15 items, 8 recipes, one station tag, a recipe codex with "known, missing ingredient X" and a wishlist, a `craft()` function, and a `crafted` event. Make quality a number that defaults to a constant. Everything below adds to this without changing it. Cost to build (est.): days, mostly UI.

### 3c. Staged expansion and the hook each stage needs now

| Stage | Adds | Hook to build in stage 1 (cheap now) | Retrofit pain if skipped |
|---|---|---|---|
| **1. Instant core** | Recipes, inventory, codex | IDs, def/instance split, `craft()` entry point, `crafted` event, `save_version` | Very high for IDs; medium for the rest |
| **2. Quality and traits** | Quality tiers, 2-3 trait slots, modifier stack | `quality` float and `traits[]` already on instances; recipe has `difficulty` | Medium-high if items were plain stacks |
| **3. Stations and durability** | Tiered stations, tools, repair, tier ladder | Recipe `station_tag`; tools as tag requirements; `durability` on instances | Low if tags exist |
| **4. Process layers** | Timers/queue, failure and pity, optional hands-on mode | `craft(recipe, inputs, crafter_stats)` returning `(item, quality, byproducts)`; end-timestamps; failure flag per recipe; pity counter field in save | Low if the signature exists; a minigame then only changes `crafter_stats` |
| **5. Progression** | Profession XP, mastery meter, recipe sources (vendor, quest, discovery) | Recipe `unlock` condition; known-recipes as an ID list | Low |
| **6. Orders and economy** | NPC order board, dismantle, sinks, housing | Event log; item `tags` to express "any weapon ≥ quality 3" | Low |
| **7. Multiplayer or markets (optional)** | Server validation, shared markets | See section 5 | High unless the command boundary exists |

Inference behind stage 4: nothing in the notes shows a studio retrofitting these layers at a known cost beyond WoW adding quality, specialisation, recrafting and orders onto an existing profession system. The recommended hook list is a reasoned design, not a documented practice.

---

## 4. Godot-specific choices: Resources, JSON or database

A Godot **Resource** (a `.tres` file) is Godot's built-in data container, editable in the inspector. **JSON** is a plain-text data format any tool can read. A **database** (such as SQLite) is a table engine.

| Option | Cost now | Cost later | Notes |
|---|---|---|---|
| **Resources with an explicit `id` field** | Lowest: typed fields, editor inspector, no parsing ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/save-load-system/)) | Moderate: write a one-off exporter to JSON | Item identity by file path breaks when files move ([uhiyama-lab inventory](https://uhiyama-lab.com/en/notes/godot/inventory-system/)) |
| **JSON/CSV plus a loader** | More code; loses the inspector | Easiest to mod, diff and migrate | JSON returns all numbers as floats ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/save-load-system/)); GLoot already uses JSON item prototypes ([GLoot](https://github.com/peter-kish/gloot)) |
| **Database** | Highest | n/a | Not worth it at solo scale (est.); an in-memory dictionary by ID already acts like a table |

**Recommended hybrid (inference):** a `DefRegistry` (an "autoload", Godot's term for a script that is always loaded and globally reachable) that is the only code knowing where data came from, with calls like `get_item(id)`. About an hour of work now; it makes a later format switch a one-file change. Resources for rich entries (icons, scenes), CSV for bulk balance numbers; editor table plugins exist for this (section 8).

**Stable IDs.** Use short namespaced text IDs like `base:iron_ingot` stored *inside* the definition and every save and recipe, never file path, node name, array index or display name. The GameDev.net thread warns that "strings will break as soon as you need to rename a tag", which argues for IDs hidden behind an editor; Minecraft's `modid:name` convention does the same job ([GameDev.net](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/); [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)). Godot's own `.uid` files (added in 4.4) keep *editor* references alive across file moves but are not a gameplay ID, and must be committed to version control ([Godot blog](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)). Keep a `renamed_from` map so old saves migrate.

**Shared-Resource trap.** A Resource assigned in the inspector is one object shared by every user of it; ten enemies sharing one stats Resource all took damage ([Bugnet](https://bugnet.io/blog/how-to-fix-godot-resource-default-shared-across-instances)). That is why per-item state belongs in instances, not definitions. Godot 4.5 added `duplicate_deep()` for copying nested resources ([4.5 release](https://godotengine.org/releases/4.5/)).

**Inventory UI.** A three-layer split works: data Resources, one autoload owning state, and UI that redraws on a **signal** (Godot's event announcement) like `inventory_changed` ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/inventory-system/)). Drag-and-drop uses three Control methods, `_get_drag_data`, `_can_drop_data`, `_drop_data` ([DEV](https://dev.to/pdeveloper/godot-4x-drag-and-drop-5g13)). Give the crafting panel a `preview()` call that predicts results so UI never duplicates rules (inference).

---

## 5. Cheap vs expensive routes, safety, and what forces a rebuild

### 5a. Route trade-offs

| Choice | Cheap route | Expensive route | Recommendation (inference) |
|---|---|---|---|
| **How the craft is played** | Instant craft or machine timer (Stardew-style, no minigame) | Rotation or action minigame | Start instant. Add an *optional* hands-on mode for bonus quality while keeping an auto baseline, so bulk crafting never forces a minigame. FFXIV's cautionary example is repeated-synthesis grind ([FFXIV Forum](https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.), single thread) |
| **Depth type** | Slot/trait synthesis (choice depth, no execution skill) | Rotation (needs solver-proof balance) | Slot/trait fits a controller and avoids macro problems |
| **Single vs multiplayer** | Single-player with NPC orders, daily seeded supply, local town meter | Auction house, player order boards, weekly caps | WoW's order matchmaking relied on trade chat and a live population ([Warcraft Tavern](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)); Albion's flooding exists because markets are shared ([ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/)). Skip until needed |

**Multiplayer-ready at low cost.** Route every state-changing action through one `execute(cmd)` function that takes an actor and a command dictionary, validates, mutates, emits events and returns a result (inference, untested). Single-player runs it locally; a later server runs the *same* function. Godot forum advice points to default "authority" RPCs (remote procedure calls: functions that run on another machine) for server-to-all calls and `any_peer` for client input the server verifies ([Godot forum](https://forum.godotengine.org/t/im-trying-to-understand-the-logic-and-use-cases-of-rpcs-in-relation-to-server-authoritative-gameplay-on-a-dedicated-server/86218), a single forum thread). "Server-authoritative" means the server decides outcomes so clients cannot cheat. Keep event payloads to IDs and numbers only so they can cross a network later. Cost now: one function boundary. Retrofit cost: large, because UI and objects tend to mutate state directly (inference).

### 5b. Safety and saves

- **Untrusted `.tres` files can run code.** Text Resource files can embed GDScript that runs when loaded, so a shared save or mod could execute code. Safe-loader add-ons screen for this, but the author describes the approach as blacklist-based and not guaranteed ([safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader)). `FileAccess.store_var()/get_var()` disable object serialisation by default ([GDQuest](https://gdquest.com/library/save_game_godot4)).
- **Recommendation (inference):** JSON saves (readable, diffable); Resources only for definitions *you* ship; accept only JSON/CSV from mods and treat PCK (Godot's packaged-content file) or Resource packs as trusted-only. Whether Godot 4.5 to 4.7 changed untrusted-resource loading is unverified.
- **Versioning.** Put `save_version` in the save root from day one and migrate with explicit step functions ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/save-load-system/); [GDQuest](https://gdquest.com/library/save_game_godot4)). Keep unknown IDs in a "missing" list instead of silently dropping them (inference). Shape: `{save_version, content_version, items:[{def, qty, props}], known_recipes:[ids]}`.
- **Encryption** shipped with the game only deters casual editing ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/save-load-system/)).

### 5c. Economy guardrails (sinks and faucets)

A **faucet** adds goods or currency; a **sink** removes them. Visible protections: consume something on every attempt (Lost Ark), cap changes while letting the player choose the result (Diablo 4), tier stop points so cheap gear absorbs risk (Black Desert), a downgrade-on-zero-durability repair sink (Palia), vendor-bought recipes as a pacing gate (Palia), capped special currencies such as FFXIV's scrips (extra Souls cost 480 purple scrips per [Icy Veins](https://icy-veins.com/ffxiv/crafting-specialists-for-ffxiv)), and dismantle destruction chance (GW1). In a solo game the danger is mostly "too rich", so scale costs to expected income (inference).

### 5d. What forces a rebuild, and the cost of preparing now vs later

| Rebuild trigger | Prepare now | Fix later |
|---|---|---|
| Unstable item IDs (path, name, index) | One field plus a validator | Very high: every save, recipe and quest reference needs a remap table |
| Hard-coded names in scripts (`if item.name == "Iron"`) | Near zero: query by tag or constant | High |
| Items as plain stacks (no instances) | Low: make instances from the start | Medium-high; blocks traits, quality, recraft |
| Per-item scripts | Zero: effect IDs plus data parameters | High |
| Stats baked into scenes | Low: scenes hold visuals only | Medium-high |
| No save version | One integer | Medium |
| Mutating shared Resources at runtime | Separate def from instance | Medium; hard-to-find bugs |
| Crafting logic in UI code | One `craft()` function | Medium |
| Tier ladder and value scale (e.g. Albion's doubling per tier) | Decide the curve on paper first | High: economic scale is baked in |
| Hidden vs listed recipes | Decide early | Hard to change |
| Currency model (gold vs item-currency, bind rules) | Decide early | Among the hardest to reverse ([GGG](https://pathofexile.com/forum/view-thread/55102)) |

All "prepare now" costs are days at most (est.). **Keep it simple on these**, because the extra complexity buys something unlikely for a solo game: a database, blueprint/research systems, modifier-currency crafting, weekly knowledge-point trees, a player market, and full mod support. A thin registry and a command function cover the realistic upside.

---

## 6. Future possibilities (inference, none sourced as shipped practice)

Because layers only read and write properties, the same bones can later support: cooking buffs as tag rules feeding stats (Valheim limits food to three slots, each with its own timer, to stop stacking per [Corrosion Hour](https://www.corrosionhour.com/how-does-food-work-in-valheim/)); companion-assisted crafting like Fantasy Life i's buddy stat; a town-rebuild meter fed by turn-ins; seasonal or daily seeded ingredient supply; achievements keyed to tags (an event like "crafted any item with tag `weapon` three times", read by a quest add-on such as [Questify](https://github.com/TheWalruzz/godot-questify)); and a cosmetic-only housing-decor track. A Blender-to-Godot pipeline fits the split naturally: the model and icon live in a scene, the numbers live in the definition.

---

## 7. What could not be verified, conflicts and gaps

**Not found or not fetched**
- **Automation chains** (Factorio/Satisfactory): the forum fetch failed; no source.
- **Procedural item generation** (Borderlands-style, roguelike loot): not sourced.
- **Minecraft/Terraria station trees**: not sourced. Only Minecraft's JSON recipe format (Forge docs) was.
- **Socketing, reforging, enchant slots**: no game-specific source. **Dismantle yields**: no percentages beyond GW1's 50% destroy chance and FFXIV qualitative results.
- **Dragonflight specialisation tree structure**: only point totals and sources were found; no description of the tree itself. Search returned build links only.
- **Official Godot multiplayer docs**: navigation-only fetches; the high-level multiplayer API, `MultiplayerSynchronizer` and `MultiplayerSpawner` behaviour are unconfirmed. Godot 4.5 and 4.6 release pages mention no networking changes.
- **Official Godot 4.7 pages**: the 4.7 docs bodies (including exporting PCKs) returned only navigation. 4.7's June 19, 2026 release, its new Asset Store and "API stability promise has held since 4.5" come only from [Cinevva](https://app.cinevva.com/news/2026-06-19-godot-4-7-released), a secondary article that says nothing on Resources, UIDs, GDScript or multiplayer.
- **No post-mortems** on crafting-system development cost; all solo-dev cost ratings are this report's estimates. No benchmark for loading many `.tres` vs JSON in Godot 4. No open-source Godot crafting demo was found.
- Other unretrieved: Black Desert mass-craft minigame, Rune Factory/Dragon Quest Builders/Dave the Diver, crafting queue UIs, adjacent-station bonuses, Stardew special orders, Palia request rewards, Fantasy Life i other professions' minigames and quality formula, FFXIV HQ% formula and full condition list, Lost Ark base rates and pity increments, Diablo 4 Masterworking rank math, Black Desert per-failure gains.

**Conflicts and caveats**
- **Diablo 4 reroll limits**: the Icy Veins tempering page is internally inconsistent on "infinite" vs capped rerolls and carries a Season 15 label, while the Prima Games description comes from a Season 4 test-server note that "may have changed". Treat Diablo 4 numbers as unreliable.
- **FFXIV specialist swap limits**: Icy Veins says you can switch up to three times a week; the Console Games Wiki page states no weekly limit.
- **Black Desert stacks**: the Inven article says stacks reset on a low-level success and calls stack targets player estimates; the Foundry guide gives per-tier stop points. Neither gives exact odds. The mastery article is a Korean 2018 build and may be outdated.
- **Valheim workbench**: GameSpot lists five levels; allthings.how counts four upgrades (consistent), but the Valheim Wiki workbench page covered neither upgrades nor extensions.
- **Guild Wars**: the Salvage numbers are from Guild Wars *1* (wiki.guildwars.com), not GW2.
- **Third-party only**: Albion return rates (AlbionMarket.gg) and economy claims (ExitLag), Lost Ark honing (PlayNews), PoE crafting (Maxroll), WoW reagent example (Wow-Professions), all guide or fan sites. Review-style or opinion pieces: HackerNoon (Potion Craft), Unwinnable, Bit-Tech, the FFXIV forum thread (single, dated), Wayline.
- **Single-source design thread**: the tags-and-IDs data design rests on one forum thread plus engine docs; its own open problems (property merge rules, ambiguous templates) are unresolved, and the merge-rule fix here is this report's suggestion.
- **Not confirmed for Godot 4.7**: typed Dictionary syntax and `@export` behaviour; `ResourceLoader` behaviour with untrusted files; `duplicate_deep()` semantics; `.uid` handling for custom Resources; RPC and multiplayer changes since 4.5; `load_resource_pack` flags for mods; drag-and-drop signatures; Asset Store versus Asset Library install paths. Checked only through 4.6 release pages. Also unconfirmed: whether Godot exposes a stable ID for custom Resource instances without a file (it appears not).
- **No code in this report was run.** All Godot code shapes are untested suggestions.

---

## 8. Godot plugin candidates (candidates only, not recommendations)

Details come from each project's page as summarised in the notes; re-check on the repository before any use.

| Name | Category | Licence | Version stated | URL |
|---|---|---|---|---|
| GLoot | Inventory, grid/weight limits, JSON item prototypes | MIT | 4.4 and newer (v3.0 on master breaks 2.x) | https://github.com/peter-kish/gloot |
| Resources as Sheets | Spreadsheet-style editing, CSV import/export | MIT | "Godot 4" | https://github.com/don-tnowe/godot-resources-as-sheets-plugin |
| Godot Resource Database | Tables with generated IDs, duplicate/missing-ID validation | MIT | Minimum 4.4 stated | https://store.godotengine.org/asset/iffy/godot-resource-database/ |
| Godot Safe Resource Loader | Screens untrusted Resources | MIT | Not stated | https://github.com/derkork/godot-safe-resource-loader |
| Questify | Graph quest editor | MIT | "Godot 4"; exact range not stated | https://github.com/TheWalruzz/godot-questify |
| Dialogue Manager | Dialogue | MIT | v4 for 4.6+; v3.10 for 4.4-4.5 | https://github.com/nathanhoad/godot_dialogue_manager |
| Dialogic 2 | Dialogue / characters | MIT | At least 4.5; alpha/beta stage | https://github.com/dialogic-godot/dialogic |
| Expresso Inventory, Modular inventory (alvlp), Antipixel Inventory, EasyBag | Inventory | Not checked | Not checked | https://docsearch.algolia.com/mcp/docs/repo/expressobits/inventory-system ; https://alvlp.codeberg.page/modular-inventory/ ; https://antipixel-games.itch.io/antipixel-inventory-system-godot ; https://store.godotengine.org/asset/newderfolder/easybag/ |

No dedicated, well-known Godot 4 crafting-recipe add-on was found.

---

## Conclusion

The research changes the question from "which crafting system?" to "which *decision* do I want the player to make?" Atelier-style trait slots, Breath of the Wild-style rules, Valheim station tiers and Palia-style level ladders all sit on the same bones, so the real choice is deferrable. Two surprises: the most dangerous choices are not game-design choices at all but plumbing (text IDs, def/instance split, one `craft()` door, a save version), and the most celebrated systems (rotation minigames, modifier-currency crafting, knowledge-point trees) are the ones the notes show costing the most to balance and track, with players leaning on external calculators and trackers. A solo developer gains the most from cheap, readable layers: timers, a wishlisted codex, NPC orders, a trait cap and a pity counter.

One caution applies throughout: evidence on solo-developer cost, on retrofit effort and on Godot 4.7 is thin. Plan to verify the 4.7 checklist in section 7 against the official docs before committing to any engine-specific detail.

## Questions to help you pick

1. Should the player's main decision be **what to put in** (ingredients and traits), **how to execute** (a minigame), or **what to plan** (timers and logistics)?
2. Do you want crafted gear to **compete with dropped gear**, or to cover a separate lane (cosmetics, food, tools, housing)?
3. Is **hidden discovery** (experiment to find recipes) part of the fantasy, or do you want recipes visible with a wishlist?
4. How many **trait slots** per item feel right (the notes show three), and should traits be authored, random, or inherited?
5. Should failure exist at all, or only **opportunity cost** (Stardew-style), or a **visible pity meter**?
6. Do you want crafting to **pull the player outward** (station tiers needing rare regional materials) or stay a home-base activity?
7. Will **real time pass** while the player is away (workers, aging), and if so what offline cap feels fair?
8. Is there any realistic chance of **multiplayer or mods**? If not, keep the single command function and plain-data saves, and skip the rest.

## Sources

Crafting models and process
- https://primagames.com/?p=314653 (Atelier Ryza 2)
- https://www.ginx.tv/en/atelier-ryza-3-synthesis-system-explained
- https://zeldawiki.wiki/wiki/Cooking_in_Breath_of_the_Wild
- https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator
- https://nintendowire.com/guides/the-legend-of-zelda-tears-of-the-kingdom/basics-of-fusing/
- https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds
- https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/
- https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv
- https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv
- https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.
- https://www.gamerguides.com/fantasy-life-i-the-girl-who-steals-time/guide/getting-started/introduction/crafting-system-explained
- https://stardewvalleywiki.com/Artisan_Goods
- https://palia.wiki.gg/wiki/Cooking , https://palia.wiki.gg/wiki/Tools , https://palia.wiki.gg/wiki/Guide:Crafting_Decor
- https://www.corrosionhour.com/how-does-food-work-in-valheim/
- https://gamespot.com/articles/valheim-workbench-upgrades-how-to-enhance-your-crafting-station-to-level-5/1100-6488182/
- https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/
- https://wiki.eveuniversity.org/Blueprint
- https://maxroll.gg/poe/resources/crafting-resources
- https://pathofexile.com/forum/view-thread/55102
- https://www.icy-veins.com/d4/guides/tempering-guide
- https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained
- https://www.blackdesertfoundry.com/upgrading-gearfailstacking-guide
- https://www.blackdesertfoundry.com/workers/
- https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing
- https://www.invenglobal.com/articles/5485/life-skill-mastery-and-new-life-skill-gear-added-in-kr
- https://www.playnews.gg/en/guides/lost-ark-honing-1650-the-complete-strategy-to-hone-your-t4-gear-without-wasting-materials-july-2026
- https://unwinnable.com/2017/04/27/weapon-durability-in-breath-of-the-wild/
- https://wiki.guildwars2.com/wiki/Mystic_Forge
- https://albionmarket.gg/guides/crafting-and-refining-profit
- https://www.exitlag.com/blog/albion-mmo-meaning/
- https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11

Progression, orders, gathering
- https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions
- https://www.wow-professions.com/guides/dragonflight-crafting-system-overview
- https://blizzardwatch.com/2023/05/23/profession-knowledge-points/
- https://warcraft.wiki.gg/wiki/Crafting_orders
- https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future
- https://ffxiv.consolegameswiki.com/wiki/Specialist_System
- https://ffxiv.consolegameswiki.com/wiki/Desynthesis
- https://icy-veins.com/ffxiv/crafting-specialists-for-ffxiv
- https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two
- https://wiki.guildwars.com/wiki/Salvage
- https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing
- https://techraptor.net/gaming/guides/palia-bundles-guide

Data architecture and Godot
- https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/
- https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html
- https://docs.minecraftforge.net/en/latest/resources/server/recipes/
- https://uhiyama-lab.com/en/notes/godot/save-load-system/
- https://uhiyama-lab.com/en/notes/godot/inventory-system/
- https://gdquest.com/library/save_game_godot4
- https://godotengine.org/article/uid-changes-coming-to-godot-4-4/
- https://godotengine.org/releases/4.5/ , https://godotengine.org/releases/4.6/
- https://app.cinevva.com/news/2026-06-19-godot-4-7-released (secondary)
- https://bugnet.io/blog/how-to-fix-godot-resource-default-shared-across-instances
- https://dev.to/pdeveloper/godot-4x-drag-and-drop-5g13
- https://forum.godotengine.org/t/im-trying-to-understand-the-logic-and-use-cases-of-rpcs-in-relation-to-server-authoritative-gameplay-on-a-dedicated-server/86218
- Plugin pages: see section 8
