# Grow a living town from tiny bones

**A solo developer can build the first world as one village that runs on six small systems: a clock, a table of residents, plots, a market with stock-driven prices, a route graph and a data-defined world file.** Every mechanic in the menu below (about 50 entries) is a data row on those systems or on the seven shared engines from the earlier reports. Residents move in by a cheap rule: an unlocked person, an empty valid home, and a visible reason when it fails. The Terraria model is the best-documented version ([Terraria Wiki](https://terraria.wiki.gg/wiki/Valid_house)). Real-feeling trade needs only one base price, a per-town stock number that moves price a few percent per unit, and a fixed buy/sell gap. The Mount & Blade wiki documents that pattern ([M&B Wiki](https://mountandblade.fandom.com/wiki/Trade)). A recruitable team is mostly authored scenes at relationship thresholds, not simulation. Kingdoms can start as one standing number per faction, one law table per region and a peace/tense/war flag. Multiversal travel costs almost nothing now if a "world" is a typed data file and a portal is a route that loads it. **The expensive part later is each world's gimmick and art, not the data**, a pattern Genshin's multi-year regional rollout shows ([Wikipedia](https://en.wikipedia.org/wiki/Genshin_Impact)). Evidence is mostly wikis and guide sites. Many named games had no usable source, and no Godot 4.7 compatibility could be confirmed (see "Gaps"). The staged plan favours simple and says where to stop.

## How to read this report

Labels: **Sourced** = has a link. **Inference** = this report's judgment. **Cost (est.)** = rough solo-dev guess (cheap, medium, expensive), never sourced. Table columns for appeal, cost, reuse and risk are inference unless a link sits in the cell.

Plain-English glossary:
- **Level of detail (LOD)**: nearby things get full simulation, far things get a cheap stand-in.
- **Tick**: one step of the simulation clock.
- **Event bus**: a central mailbox where systems announce "this happened" without knowing who listens.
- **Ledger**: an append-only list of every trade (who, what, how many, price).
- **Agent-based simulation**: every character is a little decision-maker with its own stuff. Accurate but costly.
- **Data-driven**: content lives in table files, not code, so adding a thing is adding a row.
- **Catch-up**: fast-forwarding the world for time the player was away.
- **Lock-in**: a choice that is costly to undo.

Engine abbreviations, from the earlier reports (referred to by section, not repeated): **COL** collection log, **BRD** quest/contract board, **TMR** timer/job system, **ENT** world-entity table with conditions, **RUN** run framework, **MINI** minigame framework, **REL** relationship tables (all defined in *Always something to do activity ideas*, "The activity map"). Also **ItemDef/ItemInstance, tags, recipes, modifier stack** (*Elaborate crafting system bones*, 3a) and **progress container, world copies** (*MMORPG systems and feature ideas*, "Shared frameworks", Part A).

## The menu: about 50 mechanics in five areas

### Area 1. Town building and immigration

Six distinct immigration models appear in the sources, from a scripted unlock to simulation-driven waves ([Terraria Wiki](https://terraria.wiki.gg/wiki/Valid_house)). The cheap ones win for a hand-authored cast.

| Mechanic (plain English) | Done well by (sourced) | Why players like it (inf.) | Cost (est.) | Reuses | Risks / lock-ins |
|---|---|---|---|---|---|
| **Unlock + empty valid home**: a named person appears when a condition is met and moves into a free valid house | Terraria; a homeless NPC will not respawn until a valid house exists ([Terraria Wiki](https://terraria.wiki.gg/wiki/Valid_house)) | Clear goal: build the house, get the person | Cheap | ENT, REL | Unique-vs-generic residents is hard to retrofit |
| **Room checklist with a failure message**: size, enclosure, light, table, chair, door; a query says why it fails | Terraria ([wiki](https://terraria.wiki.gg/wiki/Valid_house)) | Fair, learnable | Cheap on a grid; medium in 3D (inf.: use designer-placed home volumes with required prop tags) | Tags | Invisible rules frustrate |
| **Housing slot + approval controls rate** | Manor Lords: immigration needs living space and approval ([Hooded Horse wiki](https://wiki.hoodedhorse.com/Manor_Lords/Beginner's_Guide)) | Town health matters | Medium | Modifier stack | Hidden maths; population spirals |
| **Timed "accept the newcomers" pop-up** | Foundation: weekly wave, leaves if timer expires; wave size from unemployment and happiness ([Foundation wiki](https://wiki.polymorph.games/foundation/Immigration)) | Player keeps control | Cheap-medium | TMR, BRD | Wave tuning |
| **Visitor, invite, limited plots** | Animal Crossing: campsite visitor chance rises daily; plots cap residents ([StrategyWiki](https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers)) | Collecting people | Cheap-medium | TMR, COL | A random move-out feels unfair |
| **Wealth/fear-driven waves** | Dwarf Fortress seasonal waves; deaths raise fear and shrink waves ([DF Wiki](https://dwarffortresswiki.org/index.php/DF2014:Migrant)) | Emergent stories | Expensive to tune | Ledger | Death spirals |
| **Guest earns a personal house** | Spiritfarer: one unique house per spirit; improving it raises happiness ([Spiritfarer Wiki](https://spiritfarer.fandom.com/wiki/Boat_Buildings)) | Emotional hook | Cheap-medium | REL | Authoring per person |
| **Breeding capped by beds** | Minecraft ([Minecraft Wiki](https://minecraft.wiki/w/Village_mechanics)) | Systemic | Expensive (pathing/claims) | none | Poor fit for a hand-authored cast |
| **Purchasable plots, extra land** | Palia: first extra plot 50,000 gold, then +25,000 each, caps of 30 modules / 3,500 objects per plot ([Playnews guide, secondary](https://www.playnews.gg/en/guides/palia-building-your-dream-house-blueprints-decor-and-garden-2026)) | Visible ladder | Cheap | BRD | Numbers unverified; the per-plot object budget is the reusable idea |
| **Tiered house/town upgrades** | Stardew farmhouse tiers ([wiki](https://stardewvalleywiki.com/Farmhouse)); Kingdom Two Crowns 7 town tiers, each unlocking new vendors and walls ([Kingdom Wiki](https://kingdomthegame.fandom.com/wiki/Town_center)); Anno houses upgrade when needs are met ([Anno Wiki](https://anno1800.fandom.com/wiki/Population?oldid=3313)) | Progress you can see | Cheap (money-gated) to medium (needs-gated) | Progress container | Needs-gated needs a supply system |
| **Gratitude from use**: residents using furniture earns town points | Dragon Quest Builders 2 ([Pixel Poppers](https://pixelpoppers.com/2019/08/gratitude-points/)) | Stops decor spam | Medium (use-object routines) | Tags | Needs NPC routines |

Inference: the best fit is unlock + valid home + a personal request (a mix of the first and seventh rows), with an approval band on top later for anonymous background villagers. A town where residents can leave should send them to a "homeless wanderer" state rather than deleting them (the Terraria behaviour), which keeps their data and allows return.

### Area 2. NPC life and team-building

The cheapest convincing life model is a time-of-day schedule table plus one visible mood number. Heavier models add stories but also content ([Stardew Wiki](https://stardewvalleywiki.com/Modding:Schedule_data)).

| Mechanic | Done well by | Why (inf.) | Cost (est.) | Reuses | Risks |
|---|---|---|---|---|---|
| **Schedule table with priority keys** (rain, festival, hearts, default) | Stardew: first matching key wins ([Stardew Wiki](https://stardewvalleywiki.com/Modding:Schedule_data)); Skyrim AI packages ([Nexus](https://www.nexusmods.com/skyrimspecialedition/articles/2467)) | Town looks alive | Cheap | ENT | Robotic if all loops match; shared spots crowd |
| **Idle markers (sandbox)** | Skyrim sandbox packages ([Nexus](https://www.nexusmods.com/skyrimspecialedition/articles/2467)) | Variety from places, not code | Cheap | ENT | Crowding |
| **Smart objects + needs scoring** | The Sims: objects advertise, NPCs pick among top scores ([GMTK transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)) | New objects need no AI change | Medium | Tags | Hard to debug |
| **Mood/thought stack** | RimWorld mood 0-100 ([wiki](https://rimworldwiki.com/wiki/Mood)); Dwarf Fortress thoughts ([wiki](https://dwarffortresswiki.org/index.php/DF2014:Thoughts_and_preferences)) | Stories emerge | Medium-expensive | Modifier stack | Content grows with every system |
| **Hearts + gifts + decay** | Stardew: 250 points/heart, gift tiers ([wiki](https://stardewvalleywiki.com/Friendship)); Palia weekly wants ([wiki](https://palia.wiki.gg/wiki/Gifting)) | Learning a person | Cheap | REL, COL | Decay punishes absence |
| **Rank-ups gated by choices and stats** | Persona 5 confidants ([Gamer Guides](https://gamerguides.com/persona-5/guide/extras)) | Scarce time makes choices matter | Cheap-medium | REL, BRD | Calendar pressure |
| **Pairwise supports** | Fire Emblem Awakening: C/B/A/S ranks, battle bonuses ([Gamer Guides](https://gamerguides.com/fire-emblem-awakening/guide/intro-and-gameplay/gameplay/support-relationships)) | Team chemistry | Medium (pairs grow quadratically) | REL | Writing volume |
| **Approval with reactions** | Baldur's Gate 3: -50 to 100, leaves at -50 ([BG3 Wiki](https://bg3.wiki/wiki/Approval)) | Companions have values | Medium-expensive | REL | Combinatorial reactivity; prefer soft consequences (inf.) |
| **Recruit-them-all hub with service roles** | Suikoden: 108 recruits, non-fighters run shops and services ([RPG Site](https://www.rpgsite.net/guide/16941-suikoden-1-recruitment-guide-all-108-recruitable-characters-how-to-get-them)) | Collection goal, base grows | Medium | COL | Missables with no checklist |
| **Skill-based role assignment** | Bannerlord companions as governors/caravan leaders ([Gamer Guides](https://gamerguides.com/mount-and-blade-ii-bannerlord/guide/companions)) | Matching person to job | Medium | TMR | Min-max flattens personality |
| **Rotating party + free-time loop** | Trails of Cold Steel hub, free days, outings, party changes each trip ([RPGSite](https://dev.rpgsite.net/review/4701-the-legend-of-heroes-trails-of-cold-steel-review)) | Anime-show rhythm | Medium | BRD, REL | Needs level sync |
| **Travel banter** | Dragon Age Inquisition (triggers can silently fail) ([Gaming Trend](https://gamingtrend.com/news/bioware-looking-dragon-age-inquisition-party-banter-silence)) | Found-family warmth | Medium-expensive | ENT | Repetition |
| **Detail tiers for crowds** | AC Unity: 40 full-AI agents, about 10,000 crowd ([GDC Vault](https://gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s)); KCD II about 2,400 NPCs with AI LOD ([GDC](https://schedule.gdconf.com/session/supporting-thousands-of-npcs-in-kingdom-come-deliverance-kingdom-come-deliverance-ii/915120)) | Big world cheaply | Medium | Clock | Retrofitting is costly ("set limits early") |

Inference on cast size: authoring, not simulation, is the limit. Realistic solo capacity is 4-8 hero companions with arcs, 10-25 named townsfolk, 20-60 role-card recruits and a template crowd. Suikoden's trick is that most recruits do one job and get one scene.

### Area 3. Trade economy and business

The smallest model that rewards smart play is base price x town modifier x spread, with stock moving price 2-3% per unit ([M&B Wiki](https://mountandblade.fandom.com/wiki/Trade)).

| Mechanic | Done well by | Why (inf.) | Cost (est.) | Reuses | Risks |
|---|---|---|---|---|---|
| **Stock-driven town price**: buy at base x 112%, sell at 89%; about 20-30 modifier points per unit | Mount & Blade ([wiki](https://mountandblade.fandom.com/wiki/Trade)) | "Iron is cheap in the north" knowledge | Cheap | ItemDef, ledger | Exploit if curves overlap |
| **Stock as % of equilibrium, slow recovery** | Elite Dangerous (community analysis, not official) ([forum post](https://forums.frontier.co.uk/goto/post?id=8395846)) | Actions matter | Cheap | TMR | Numbers are third-party |
| **Visible demand bars / supply text** | Port Royale 4 ([SteamAH](https://steamah.com/port-royale-4-soup-to-nuts-the-economy-guide/)) | Fair-feeling | Cheap | UI | None notable |
| **Bounded price band + scarce premium** | Black Desert 70-130%, limited 250% deliveries ([Inven, 2017](https://www.invenglobal.com/blackdesertonline/articles/1810/bdo-guide-50-markup-with-one-single-buff-a-way-to-become-a-magnate-with-the-desert-trade-buff)) | Caps exploits | Cheap | BRD | May be outdated |
| **Scheduled caravans** | Dwarf Fortress seasonal caravans; haggling drains merchant mood ([DF Wiki](https://dwarffortresswiki.org/index.php/Trading)) | "Caravan day" | Cheap-medium | TMR | Camped schedule; add jitter (inf.) |
| **Producer/consumer chains** | M&B villages make raw goods, towns process ([wiki](https://mountandblade.fandom.com/wiki/Trade)); Anno ([PC Gamer](https://www.pcgamer.com/anno-1800-tips-guide/)) | Readable systems | Medium | Recipes | Cascading starvation |
| **Macro orders market, no stockpiles** | Victoria 3 ([dev diary](https://admin-forum.paradoxplaza.com/forum/developer-diary/victoria-3-dev-diary-9-national-markets.1484917)) | Cheap for a whole kingdom | Medium | Ledger | Nothing tangible to haul |
| **Merchant cash limits** | Skyrim: about 750 gold, refill about 2 days ([UESP](https://app.uesp.net/wiki/Skyrim:Commerce)) | Blocks infinite sell | Cheap | Save state | Save-scum reset; store restock by date (inf.) |
| **Passive workshop** | Bannerlord: about 13,000 gold, capped by rank, can be lost in war (early-access figures) ([Prima Games](https://primagames.com/?p=313354)) | Passive income | Cheap-medium | TMR, recipes | Money printer without cap |
| **Hired caravan** | Bannerlord 15,000 gold, led by a companion, can be destroyed ([Prima](https://primagames.com/?p=313354)) | Companions get jobs | Medium | TMR, REL | Needs route risk |
| **Player-run shop with customer types** | Recettear price tolerances and active hours ([wiki](https://recettear.fandom.com/wiki/Girl)); Moonlighter Cheap/Perfect/Expensive/Overpriced ([Prima](https://primagames.com/tips/moonlighter-2-shop-guide-pricing-furniture-perks-explained)) | Customers double as characters | Medium | MINI | UI and balance |
| **Percent fees as sinks** | EVE raised sales tax and broker fee ([EVE news](https://www.eveonline.com/news/view/updates-to-sales-taxes-and-brokers-fees)) | Drains surplus | Cheap | Ledger | Over-taxing |
| **Randomised markups per save** | Kenshi ([Almar's Guides](https://almarsguides.com/Computer/Games/Kenshi/Misc/MoneyMaking/Trading/)) | Blocks memorised routes | Cheap | Seed | Feels arbitrary |
| **Black market / fence** | Elite black markets; Skyrim fences ([Elite Wiki](https://elite-dangerous.fandom.com/wiki/Commodities), [UESP](https://app.uesp.net/wiki/Skyrim:Commerce)) | Risk and reward | Medium | Law table | Little else sourced |

### Area 4. Kingdoms, magic and multiverse structure

| Mechanic | Done well by | Why (inf.) | Cost (est.) | Reuses | Risks |
|---|---|---|---|---|---|
| **Per-region law: bounty, witnesses, jail** | Skyrim holds ([UESP](https://en.uesp.net/wiki/Skyrim_talk:Crime/Archive_3)) | One code, many micro-politics | Cheap | ENT | Needs explicit reset rules; Skyrim had edge-case bugs |
| **Faction standing tiers** | General; Bannerlord clans and minor factions ([Wikipedia](https://en.wikipedia.org/wiki/Mount_%26_Blade_II:_Bannerlord)) | Gates shops and quests | Cheap | REL | Menu-only numbers read as "static world" ([Game Informer](https://gameinformer.com/games/kingdoms_of_amalur_reckoning/b/ps3/archive/2012/02/06/reckoning-review-revolt-against-fate-remain-bound-by-convention)) |
| **War/peace with a price** | Bannerlord peace offers 10k-30k, influence votes ([Gamer Empire](https://gamerempire.net/mount-blade-2-bannerlord-how-to-make-peace/)) | Politics as transactions | Cheap-medium | Ledger | Single secondary source |
| **Treaty rows** (truce, tribute, tariff, expiry) | Inference built on Bannerlord tribute | Visible effects | Cheap-medium | Ledger | None sourced |
| **Regions as content drops** | Genshin nations added over years ([Wikipedia](https://en.wikipedia.org/wiki/Genshin_Impact)); Mario Odyssey kingdoms with own gimmicks ([Tulsa](https://sites.utulsa.edu/csg/?p=30)) | Steady novelty | Expensive per gimmick | WorldDef | Gimmick code |
| **Hub + portal worlds** | Hades hub with permanent vs reset currencies ([Wikipedia](https://en.wikipedia.org/wiki/Hades_(video_game))); Warframe relays ([wiki](https://wiki.warframe.com/w/Hub)) | One home, many trips | Cheap to start | World copies, RUN | Shared save schema |
| **Level/world scaling** | Genshin World Level steps ([Wikipedia](https://en.wikipedia.org/wiki/Genshin_Impact)) | Keeps old worlds relevant | Medium | Modifier stack | Power creep |
| **Stacked layers on one footprint** | Zelda TotK Sky/Surface/Depths ([Wikipedia](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Tears_of_the_Kingdom)) | Cheap "extra worlds" | Medium | ENT | Level design care |
| **Knowledge as progression** | Outer Wilds ship log ([Wikipedia](https://en.wikipedia.org/wiki/Outer_Wilds)) | Travel has no power creep | Cheap | COL | Needs good clues |
| **Element tags + reaction table** | Genshin reactions ([Dot Esports](https://dotesports.com/genshin-impact/guides/elemental-reactions-explainer)); Divinity surfaces ([Fextralife](https://divinityoriginalsin.wiki.fextralife.com/Ground+surface+effects)) | Depth from small data | Cheap-medium; VFX per pair is the cost | Tags | N-squared testing |
| **Modular spell slots** | Noita wands ([wiki](https://noita.wiki.gg/wiki/Draw)) | Build-crafting | Medium (hard slot cap, inf.) | Recipes | Balance |
| **Rules-first magic with a taboo** | Sanderson's First Law ([site](https://brandonsanderson.com/sandersons-first-law/)); Fullmetal Alchemist equivalent exchange ([Wikipedia](https://en.wikipedia.org/wiki/Fullmetal_Alchemist)) | Understandable, costly magic | Cheap | Tags, ledger | Hard rules limit story surprises |

### Area 5. Anime-show layer and architecture

| Mechanic | Done well by | Why (inf.) | Cost (est.) | Reuses | Risks |
|---|---|---|---|---|---|
| **Location-triggered optional two-person scene with a choice** | Xenoblade Heart-to-Heart: map-marked, affinity-gated, two answers +4/-4 ([iMore](https://imore.com/xenoblade-chronicles-definitive-edition-heart-heart-guide)) | Cheap, charming | Cheap | ENT, REL, COL | Writing per pair |
| **Episode block** (title card, main goal, 2-4 free scenes, recap) | Inference from Cold Steel loop | Show rhythm | Cheap-medium | BRD, event log | Untested |
| **Generated recap from the event log** | Inference | Almost free | Cheap | Event bus | Needs good event names |
| **Systems-driven stories** | RimWorld: story from interacting tuned systems ([Game Developer](https://gamedeveloper.com/design/how-i-rimworld-i-fleshes-out-the-i-dwarf-fortress-i-formula)) | Emergent | Medium | ENT | Tuning |
| **Event storyteller with categories** | RimWorld ([same](https://gamedeveloper.com/design/how-i-rimworld-i-fleshes-out-the-i-dwarf-fortress-i-formula)) | Pacing | Medium | ENT | Later stage only (inf.) |
| **Fixed clock, state objects, command function, event bus, catch-up** | Stardew schedule data; Bannerlord continuous economy ([TaleWorlds](https://www.taleworlds.com/en/Games/Bannerlord/Blog/14)); catch-up cap per frame ([Bugnet](https://bugnet.io/blog/how-to-fix-fast-forward-catch-up-freezing-the-game-after-returning)) | Scales | Low-moderate to prepare | all | Untested at your sizes |
| **Behaviour trees for richer NPCs** | LimboAI, candidate ([docs](https://limboai.readthedocs.io/)) | Visual debugging | Medium | none | 4.7 unconfirmed |
| **Dialogue tools (candidates only; nothing recommended)** | Dialogic 2 ([entry](https://awesome.ecosyste.ms/projects/github.com%2Fdialogic-godot%2Fdialogic)), Dialogue Manager ([docs mirror](https://mintlify.wiki/nathanhoad/godot_dialogue_manager/installation)), Yarn Spinner ([docs](https://yarnspinner.dev/docs/godot/)) | Writing speed | n/a | n/a | Licences and 4.7 support unconfirmed |
| **AI-assisted dialogue (candidates only)** | Convai, NVIDIA ACE, local models; hybrid with fixed output flags as in Where Winds Meet ([Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)) | Texture lines | Per-turn cost or hardware | n/a | Cost, latency, lore drift, player text leaving device |

## Bones blueprint: one village, ten entities, six ticking systems

This is inference throughout, assembled from the sourced patterns above.

### Entities (collapsed where the notes suggest)

| Entity | Collapses into | Key fields |
|---|---|---|
| **Person** (Resident, Settler, Companion) | One record with flags | id, unique/generic, unlock conditions, state {unmet, visiting, resident, homeless, left}, home plot, job, schedule id, mood, likes tags, recruit state |
| **Plot** (Plot + Building) | Plot holds one building slot | id, price, object budget, building def id, tier, tags provided, capacity |
| **Business** | A building with a recipe/workshop tag | recipe, input pulled from market stock, weekly output, wage, owner |
| **Market** (per settlement) | One stock table | stock, equilibrium, produce/consume per day, price multiplier, merchant cash |
| **Good** | `ItemDef` from the crafting report | base price, weight, tags (including "world-bound") |
| **Route** (and Portal) | A graph edge; a portal is an edge with a type that loads another world | distance days, risk, toll, legal list |
| **Faction** (Kingdom) | One table | standing, tier, law table per region, relation state peace/tense/war |
| **World** | A typed data file (WorldDef) | id, scenes, day length, goods table, faction list, rule flags, event table |
| **Calendar/Event** | WorldClock plus ENT rows | integer minutes; day, season derived |
| **Ledger** | Append-only trade log | day, actor, good, qty, price, fee |

Relationships: Person -lives in-> Building on Plot; Person -works at-> Business; Business -buys/sells-> Market (shares stock with the town); Market -linked by-> Route to another Market; Route -crosses-> Faction territory (toll, law); Faction -belongs to-> World; Portal -connects-> World to World; events on the bus (day_started, item_sold, resident_arrived, scene_seen) feed the board, log and recap.

### What ticks

Minutely (or coarser): the clock and nearby NPC positions. Daily: market recovery toward equilibrium, workshop output, mood drift, immigration check, caravan departures and arrivals, event rolls. Weekly: wages, rents, fees, board refresh. Everything else is on demand. The Sims updates off-screen people once a day ([GMTK transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)), a model worth copying.

### Smallest first slice

One village scene; 5 residents (home, job, 3 schedule keys, 3 needs, 2 relationship values); 4 plots; 1 market with about 6 goods; 1 trade route to a second location that exists only as a node with a daily aggregate and a caravan record; 1 recruitable companion (relationship threshold plus one location-triggered scene, 5-10 banter lines); one 7-day "episode" with title card, 3 optional scenes, one outing and a generated recap. Two factions with one standing number each, and the world defined by a WorldDef file even though there is only one.

| Test | Pass | Fail |
|---|---|---|
| Reload mid-day | World identical | Any resident, price or stock differs |
| Sleep 30 days by catch-up | Finishes in about 1-2 seconds with plausible results (target is a proposal) | Freeze, or negative stock |
| Add a 6th resident by data row | Appears with no code change | Code edit needed |
| Change a good's price rule | Works from a data file | Code edit needed |
| Immigration | Valid empty home plus unlock yields a move-in; invalid home shows a readable reason | Silent failure |
| Anti-loop check | For every good and town pair, max sell is below min buy | Any round trip profits ([Bugnet](https://bugnet.io/blog/how-to-fix-buy-low-sell-high-vendor-arbitrage-loop)) |
| Companion | Scene fires once at threshold; party slot fills | Scene never triggers or fires twice |
| Portal stub | Entering loads a second empty WorldDef and returns with state intact | Save corruption |

### Staged expansion and the hooks to build now

| Stage | Adds | Hook needed in stage 1 | Retrofit pain if skipped |
|---|---|---|---|
| 1 | The slice above | Stable IDs, save version, integer clock, state objects, one `execute(command)`, event bus, WorldDef | Very high for IDs and state |
| 2 | Second village, two-way route with price gaps | Market stock table per settlement; route graph | Low |
| 3 | About 30 residents, detail tiers | NPCs as records; position = location id plus coordinates | High if NPCs are nodes |
| 4 | Workshops, hired caravans, shop mini-game | Business as tagged building; ledger | Low |
| 5 | Faction laws, treaties, tolls | Law table per region | Low |
| 6 | Events, seasons, element tags | ENT conditions; world-clock resource | Low |
| 7 | Second world via portal | Namespaced IDs and per-world flags in save | Moderate-high |
| 8 | Optional mods or co-op | Command log; JSON for mod-facing data | Moderate |

The lock-in table from the notes backs the stage-1 hooks: state in data not scenes, one command function, stable namespaced IDs, integer time, save versions with migrations, stacks as counts, text keys for dialogue. Preparing is low to low-moderate effort; retrofitting is rated high to very high (the "now vs later" column is judgment, not measured). Stardew's lesson applies directly: NPCs added to an existing save do not follow schedules until the player sleeps once, so add a version-triggered first-time initialise step.

## Cheap versus expensive, safety and what forces a rebuild

| Decision | Cheap route | Expensive route | Where simple is better |
|---|---|---|---|
| Immigration | Unlock + valid home | Wealth/fear waves | Hand-authored cast: cheap wins |
| Home validity | Tagged home volumes | Mesh enclosure detection | Cheap wins |
| NPC life | Schedules + one mood | Needs scoring, thought stacks | Add only if schedules feel flat |
| Economy | Stock-driven prices | Every NPC an agent (no shipped full-scale example in the notes) | Cheap wins first; revisit only if play feels flat |
| Kingdoms | Standing + law + war flag | AI-vs-AI wars on a map | Build the second only after the first is fun |
| Worlds | Data file + scene swap | Unique gimmick per world | Data first, gimmicks per world later |
| Dialogue | Authored text, optionally drafted offline then human-edited | Runtime AI | Offline drafting is the lowest-risk option (inf.); if AI drafts text that ships in the game, Steam asks you to disclose it (see the roadmap report) |

Safety and risk notes. Hidden approval maths and random evictions frustrate players, so always show the reason. Price-only happiness (Terraria) is safer than happiness that empties the town. Economy loops need a hard spread, bounded bands, merchant cash caps and an automated test. Past warnings: Ultima Online's shopkeepers printed money and caused hyperinflation, and demand-based pricing alone could not balance a dominant item in Counter-Strike: Source ([Game Developer column](https://www.designer-notes.com/game-developer-column-3-game-economics/comment-page-1/)). Do not load shared or modded `.tres` files from untrusted sources because they can run code ([safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader)). Cross-world abuse (inference): tag items "world-bound" or "export-restricted" and namespace quest flags per world.

What forces a rebuild: nodes as the source of truth, floats in rules, renameable string IDs, a single global currency baked in, a save without version, and a global (not per-region) crime or standing table. Future possibilities (inference, none sourced as shipped): co-op via the command log, mod packs, per-world currencies with money changers, layered worlds on one footprint, AI chatter for side characters with fixed output flags.

## What could not be verified: gaps and weak sources

- **No sourced findings:** Banished, Medieval Dynasty settlers (only a thin Steam thread on prices), Rune Factory, Kenshi's NPC internals, Genshin companion systems, Octopath, Crusader Kings, Dragon Quest and Dragon Quest XI, Destiny, Pokemon, Kingdom Hearts, Persona calendar and tone, Fire Emblem Three Houses, Spiritfarer story structure, Fantasy Life, Fallout New Vegas reputation, Xenoblade numeric affinity rules.
- **Topics with no usable source:** exchange rates between kingdom currencies, smuggling beyond Elite and Skyrim legality, rent and land purchase beyond Port Royale 4 and Bannerlord workshops, day/night and seasons as systems, NPC-to-NPC trade implemented per agent, town-failure outcomes in other builders, solo-dev cutscene templates. Designs for these in this report are inference.
- **Conflicting numbers:** Manor Lords gives 55 approval for the first immigrant on the wiki versus 50% on Siliconera, and 75% versus a higher band for two families; neither is the developer, so treat thresholds as unverified. Minecraft bed headroom is internally inconsistent across guides.
- **Early-access or single-thread sources:** Bannerlord figures (Prima, written for early access), Medieval Dynasty prices (one Steam thread), Patrician behaviour (one forum thread), Farthest Frontier arrivals (anecdotal forum), Black Desert (2017), Palia numbers (secondary guide), Elite recovery rates (community analysis).
- **Godot:** Godot 4.7 compatibility is unconfirmed for every plugin named (LimboAI, Dialogic 2, Dialogue Manager, Yarn Spinner, Beehave). Licences for Dialogue Manager and Yarn Spinner are not stated on the pages read. No Godot benchmark of agent counts exists in the notes; measure your own.
- **Intent:** no developer interviews were retrieved, so every "why players like it" is inference.

## Conclusion

The research changes the question from "how many features?" to "how few tables?". Nearly all of the menu is rows on a clock, a state object, a stock table and a world file, so the first world's job is to prove that adding a resident, a good or a world needs no code. Simple is better in four places: authored residents over simulated ones, stock-driven prices over agents, a faction standing number over wars on a map, and offline-drafted dialogue over runtime AI.

The costly mistakes are structural, not featureful. Scenes that own state, unstable IDs and a missing save version are cheap to avoid now and very expensive later. Content and gimmicks per world are the real long-term bill, so the portal can stay a stub until village one is fun.

## Questions to help you pick

1. Do you want residents to be hand-made characters only, or also anonymous background villagers?
2. Should a failed home or low mood only change prices and scenes, or can residents leave for good?
3. Is the player's main trade income hauling goods, running a shop, owning workshops, or all three in stages?
4. Do you want kingdoms to be mostly flavour (laws, tolls, prices) or an active war and peace game?
5. How many companions with full arcs can you realistically write, and which two pairs get authored chemistry?
6. Should the world keep running while you are away (catch-up), or pause when you quit?
7. Will other worlds share one currency and gear power, or reset and re-scale at each portal?
8. Will you write dialogue by hand in text files or in a visual editor, which decides which tool to test first?

## Sources

- https://terraria.wiki.gg/wiki/Valid_house
- https://wiki.hoodedhorse.com/Manor_Lords/Beginner's_Guide
- https://www.siliconera.com/how-to-attract-new-villagers-in-manor-lords/
- https://wiki.polymorph.games/foundation/Immigration
- https://forums.crateentertainment.com/t/one-time-per-game-there-will-arrive-20-migrants-how-does-that-work/129484
- https://dwarffortresswiki.org/index.php/DF2014:Migrant
- https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers
- https://thespike.gg/minecraft/all-villager-jobs-guide/how-to-breed-villagers-minecraft
- https://minecraft.wiki/w/Village_mechanics
- https://spiritfarer.fandom.com/wiki/Boat_Buildings
- https://kingdomthegame.fandom.com/wiki/Town_center
- https://www.playnews.gg/en/guides/palia-building-your-dream-house-blueprints-decor-and-garden-2026
- https://stardewvalleywiki.com/Farmhouse
- https://anno1800.fandom.com/wiki/Population?oldid=3313
- https://pixelpoppers.com/2019/08/gratitude-points/
- https://xgamingserver.com/blog/terraria-npc-happiness-guide/
- https://www.nexusmods.com/skyrimspecialedition/articles/2467
- https://giantbomb.com/wiki/Concepts/Radiant_A_I
- https://schedule.gdconf.com/session/supporting-thousands-of-npcs-in-kingdom-come-deliverance-kingdom-come-deliverance-ii/915120
- https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt
- https://rimworldwiki.com/wiki/Mood
- https://dwarffortresswiki.org/index.php/DF2014:Thoughts_and_preferences
- https://gamerguides.com/mount-and-blade-ii-bannerlord/guide/companions
- https://stardewvalleywiki.com/Friendship
- https://palia.wiki.gg/wiki/Gifting
- https://gamerguides.com/persona-5/guide/extras
- https://gamerguides.com/fire-emblem-awakening/guide/intro-and-gameplay/gameplay/support-relationships
- https://bg3.wiki/wiki/Approval
- https://www.xenoserieswiki.org/wiki/Affinity_Chart_(disambiguation)
- https://www.rpgsite.net/guide/16941-suikoden-1-recruitment-guide-all-108-recruitable-characters-how-to-get-them
- https://gamingtrend.com/news/bioware-looking-dragon-age-inquisition-party-banter-silence
- https://gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s
- https://limboai.readthedocs.io/
- https://app.cinevva.com/guides/ai-npcs-dialogue
- https://mountandblade.fandom.com/wiki/Trade
- https://forums.frontier.co.uk/goto/post?id=8395846
- https://www.pcgamer.com/au/elite-dangerouss-trading-systems-detailed-by-frontier
- https://gog.com/forum/patrician_series/captain_trading_for_a_loss
- https://en.wikipedia.org/wiki/The_Patrician_(video_game)
- https://steamah.com/port-royale-4-soup-to-nuts-the-economy-guide/
- https://www.invenglobal.com/blackdesertonline/articles/1810/bdo-guide-50-markup-with-one-single-buff-a-way-to-become-a-magnate-with-the-desert-trade-buff
- https://admin-forum.paradoxplaza.com/forum/developer-diary/victoria-3-dev-diary-9-national-markets.1484917
- https://www.pcgamer.com/anno-1800-tips-guide/
- https://dwarffortresswiki.org/index.php/Trading
- https://app.uesp.net/wiki/Skyrim:Commerce
- https://almarsguides.com/Computer/Games/Kenshi/Misc/MoneyMaking/Trading/
- https://steamcommunity.com/app/1129580/discussions/0/3267933887518539106
- https://recettear.fandom.com/wiki/Girl
- https://primagames.com/tips/moonlighter-2-shop-guide-pricing-furniture-perks-explained
- https://bugnet.io/blog/how-to-fix-buy-low-sell-high-vendor-arbitrage-loop
- https://www.eveonline.com/news/view/updates-to-sales-taxes-and-brokers-fees
- https://www.designer-notes.com/game-developer-column-3-game-economics/comment-page-1/
- https://researchers.mq.edu.au/en/publications/crafty-dynamic-vendor-pricing-in-computer-role-playing-games/
- https://elite-dangerous.fandom.com/wiki/Commodities
- https://primagames.com/?p=313354
- https://mountandblade.fandom.com/wiki/Merchant_Caravan
- https://gamerempire.net/mount-blade-2-bannerlord-how-to-make-peace/
- https://en.wikipedia.org/wiki/Mount_%26_Blade_II:_Bannerlord
- https://en.uesp.net/wiki/Skyrim_talk:Crime/Archive_3
- https://gameinformer.com/games/kingdoms_of_amalur_reckoning/b/ps3/archive/2012/02/06/reckoning-review-revolt-against-fate-remain-bound-by-convention
- https://en.wikipedia.org/wiki/Genshin_Impact
- https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Tears_of_the_Kingdom
- https://en.wikipedia.org/wiki/Hades_(video_game)
- https://en.wikipedia.org/wiki/Outer_Wilds
- https://wiki.warframe.com/w/Hub
- https://sites.utulsa.edu/csg/?p=30
- https://uhiyama-lab.com/en/notes/godot/custom-resource-data-driven/
- https://dotesports.com/genshin-impact/guides/elemental-reactions-explainer
- https://divinityoriginalsin.wiki.fextralife.com/Ground+surface+effects
- https://noita.wiki.gg/wiki/Draw
- https://brandonsanderson.com/sandersons-first-law/
- https://en.wikipedia.org/wiki/Fullmetal_Alchemist
- https://dev.rpgsite.net/review/4701-the-legend-of-heroes-trails-of-cold-steel-review
- https://imore.com/xenoblade-chronicles-definitive-edition-heart-heart-guide
- https://stardewvalleywiki.com/Modding:Schedule_data
- https://www.taleworlds.com/en/Games/Bannerlord/Blog/14
- https://dwarffortresswiki.org/index.php/23a:Maximizing_framerate
- https://gamedeveloper.com/design/how-i-rimworld-i-fleshes-out-the-i-dwarf-fortress-i-formula
- https://technical.ly/brooklyn/2014/05/21/dwarf-fortress-adams/
- https://bugnet.io/blog/how-to-fix-fast-forward-catch-up-freezing-the-game-after-returning
- https://problemchild1500.itch.io/kenshi-virtual-simulation-engine/devlog/1461553/devblog-6-process
- https://github.com/derkork/godot-safe-resource-loader
- https://awesome.ecosyste.ms/projects/github.com%2Fdialogic-godot%2Fdialogic
- https://mintlify.wiki/nathanhoad/godot_dialogue_manager/installation
- https://yarnspinner.dev/docs/godot/
