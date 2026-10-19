# Layer small loops on seven shared engines

**The "always something to do" feel is not one feature. It is many small, parallel loops with different lengths and intensities, plus one surface (a board, a log, a landmark) that always points at the next thing, so the player never has to hunt for a task.** The sources show the same pattern in different clothes: Breath of the Wild (BotW) hides most points of interest behind terrain so the world never shows a "massive field of things to do" ([GMTK](https://gmtk.substack.com/p/how-nintendo-solved-zeldas-open-world)); Final Fantasy XIV's (FFXIV) Challenge Log puts combat, crafting, gathering and minigames on one weekly board ([FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log)); Guild Wars 2's (GW2) Wizard's Vault exists to "help you find things to do" ([GW2 news](https://www.guildwars2.com/news/discover-the-wonders-within-the-wizards-vault-in-guild-wars-2-secrets-of-the-obscure)). The failure side is also documented: daily quests are both motivating and a source of obligation and fear of missing out (FOMO) ([UniversityXP summary of Frommel and Mandryk](https://www.universityxp.com/research/2024/2/24/daily-quests-or-daily-pests-the-benefits-and-pitfalls-of-engagement-rewards-in-games)). For a solo developer, the key finding is that most of the menu below (about 70 ideas) is **data rows on seven reusable engines**, not seventy features: a collection log, a board, a timer/job table, a world-entity table with conditions, a run framework, a minigame framework and relationship tables. That seven-engine map is this report's inference, not an industry standard. The cheapest-first order is: collection log, then world-entity table, then board, then timers, then runs, then minigames and relationships. Expensive items cluster in three places: creature behaviour/battles, bespoke hand-built content (shrines, heart-event scenes), and anything that needs a server (uploads, true community totals). Large parts of the evidence are guides, wikis and opinion; the gaps section lists what the research could not confirm.

## How to read this report

Three labels are used throughout. **Sourced** facts carry a link. **Inference** means this report's judgment built from the sourced facts. **Cost (est.)** is a rough solo-developer estimate for Godot 4.7 plus Blender (cheap, medium, expensive); no source gave real development hours. In every menu table below, the Appeal, Cost, Engines and Risks columns are inference unless a link sits in the cell; the "Seen in" column is sourced except where a cell says Inference. This builds on two earlier reports, referred to by section rather than repeated: the **MMORPG report** (*MMORPG systems and feature ideas.md*, Parts A-G, "Shared frameworks", "Early decisions that lock you in") and the **Crafting report** (*Elaborate crafting system bones.md*, sections 3-5 on the data model, Godot choices and rebuild triggers).

Plain-English glossary for terms used below:
- **POI**: point of interest, any map spot worth visiting.
- **Daily / weekly**: a task list that resets on a clock.
- **Stamina**: a refilling meter that limits how much of a rewarding activity you can do.
- **Roguelike run**: a short run where you gather temporary powers and start over next time.
- **Roguelike "Heat"**: optional difficulty toggles that stack for better rewards.
- **Engine**: here, a reusable data-plus-code system, not a game engine.
- **Condition table**: rows saying "this appears only at night, in rain, in autumn".
- **Faucet / sink**: where an item or currency enters or leaves the game.
- **Lock-in**: a decision that is costly to undo later.
- **Affix / mutator**: a random or optional extra rule added to a fight (more enemy damage, a new ability).
- **Greybox**: a plain untextured test level used to check layout and sightlines.
- **PvP**: player versus player.

## Principles: parallel tracks, a "next thing" surface, and a hard stop

### Many goals with different clocks, few visible at once

The documented games run several time horizons together. Delves in World of Warcraft (WoW) are **10-15 minute** runs, solo-capable, with **11 tiers** as the long ladder ([Blizzard](https://news.blizzard.com/en-us/article/24104270)). Monster Hunter Wilds separates mandatory story Assignments, repeatable Optional Quests, generated Investigations, rotating Event Quests, speed-ranked Arena quests and always-active Limited Bounties ([Monster Hunter Wiki](https://monsterhunterwiki.org/wiki/MHWilds/Quests)). FFXIV's Challenge Log has **14 category groups**, many tiered I/II/III, resetting weekly ([FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log)). Rationing what is visible matters as much as how much content exists: BotW usually shows only one or two Sheikah towers (its map-unlocking lookout towers) at a time while terrain hides dozens of smaller landmarks ([GMTK](https://gmtk.substack.com/p/how-nintendo-solved-zeldas-open-world)); Lost Ark's Una's Tasks shows **3 dailies** and up to 3 weeklies ([Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks)); Wuthering Waves shows **7 semi-random daily activities** worth 10 or 20 points, with 100 points unlocking all daily rewards ([Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-systems)). **Inference:** the shared pattern is "many entry points, few visible at a time"; ration visibility by location, level and time of day instead of deleting content.

### The board points at content and holds none of its own

Boards work by turning "what could I do?" into a bounded menu. GW2's Bounty Board lists contracts, reveals the location when one is picked, allows one at a time, gives a 10-minute kill timer, and pays everyone who participates ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Bounty)). The FFXIV Hunt Board posts regular bills daily and elite bills weekly ([FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Hunt)). Kaplan's WoW quest talk (via the MMORPG report, E7) says WoW aimed for 600 quests and shipped about 2,600 because an empty quest log felt broken ([Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)). Real examples also show boards fed by other engines: Delves feed the Great Vault ([Blizzard](https://news.blizzard.com/en-us/article/24104270)), and Una's Tokens pool across all characters ([Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks)). **Inference:** let every engine emit "progress events" that one board counts, and let any activity count, as the Albion Online praise in the 2019 dailies column suggests ([MassivelyOP](https://massivelyop.com/2019/10/31/massively-overthinking-the-problem-with-mmo-dailies/), columnists' opinion; that column predates Wizard's Vault, which later took the same approach).

### Intensity variety comes from separate activity types

No source gave a ratio of short to long or intense to chill content. What the sources show is structure: FFXIV puts combat, PvP, crafting, gathering, retainer ventures and the Gold Saucer (its minigame hub) in one weekly list ([FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log)). Flow theory says relaxation-oriented games set challenge well below skill while tense games set it above ([Wikipedia, Flow](https://en.wikipedia.org/wiki/Flow_(psychology))). Banked effort helps short sessions: Wuthering Waves stamina regenerates 1 per 6 minutes, stores **240**, then overflows into a second pool capped at **480** ([Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-systems)); WoW's rested bonus accrues offline, **5% per 8 hours** in an inn up to 150% of a level ([Icy Veins](https://icy-veins.com/wow/rested-xp-a-detailed-overview)). Genshin's 1.1 resin patch is a sizing lesson: the cap (raised 120 to 160) sat against a 60-resin boss reward, so committed players burned their stock fast and then waited hours ([PC Gamer](https://www.pcgamer.com/genshin-impact-resin-patch-changes)). **Inference:** tag every activity with intensity (chill, medium, intense) and length (2, 15, 60 minutes), and check that the board always offers at least one of each. This is a design check, not a sourced ratio.

### Always-available versus gated, and the failure modes

The documented failures are chores driven by FOMO, too many separate lists, hard caps that make progress "feel capped", and progression locked behind dailies. Fixes with evidence behind them:

| Problem | Documented fix | Source |
|---|---|---|
| Two daily lists feel daunting | Honkai: Star Rail 1.6 removed one list so the Interastral Guide is the only daily list; daily target 500 points, login gives 100; the author finished in about five minutes | [Siliconera](https://www.siliconera.com/how-much-has-daily-training-improved-in-honkai-star-rail-version-1-6/) (author's reasoning, official line only "ease the completion difficulty") |
| Login streak and generic dailies feel like chores | GW2 Wizard's Vault replaced daily login rewards and generic Dailies; expiring cosmetics move to a costlier legacy tab | [GW2 news](https://www.guildwars2.com/news/discover-the-wonders-within-the-wizards-vault-in-guild-wars-2-secrets-of-the-obscure) |
| Alts multiply workload | Una's Tasks pools roster points; a task done manually on one character can be instantly completed on others | [Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks) |
| Chores obligate the player | Columnists propose optional dailies, hard stops, never gating story or endgame behind them, rewarding any activity, small bonuses | [MassivelyOP](https://massivelyop.com/2019/10/31/massively-overthinking-the-problem-with-mmo-dailies/) (opinion) |
| Stacked checklists feel like tick-boxes | Tears of the Kingdom critique: wells, murals, Zonaite and more feel like "grinding through checklists" when rewards are weak | [TheGamer](https://www.thegamer.com/legend-of-zelda-tears-of-the-kingdom-too-many-collectibles/) |
| Missed seasonal items | Stardew crop bundles are split by season, so a miss means waiting a year | [ExitLag guide](https://www.exitlag.com/blog/stardew-valley-community-center/) (third-party) |

**Inference, "healthy loop" test:** the player can skip a day or week and lose nothing permanent; every reward is reachable a second way; the list is finishable in minutes; a hard stop exists. A solo game has no live-ops pressure to import, so prefer "available until done" over calendar expiry; where rotation exists, keep a permanent archive path as the Wizard's Vault legacy tab does.

### Motivation models: use them as checklists, not as truth

Self-determination theory (SDT) found enjoyment and wish to keep playing track felt **autonomy, competence and relatedness**, with competence the strongest predictor of choosing to keep playing; the study had lab-setting and measurement limits ([Ryan, Rigby, Przybylski via Rochester](https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf)). A design reading says to offer real choices, make progress reflect skill not elapsed time, and be cautious with mechanics that reward without meeting a real need ([Game Developer](https://www.gamedeveloper.com/design/why-do-we-really-play-)). Bartle's four types (Achievers, Explorers, Socializers, Killers) are contested: a factor analysis of about 7,000 MMO players found no Explorer factor ([Wikipedia](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)). Flow needs clear goals, immediate feedback and challenge-skill balance ([Wikipedia](https://en.wikipedia.org/wiki/Flow_(psychology))). **Inference:** treat Bartle only as a quick check that the map contains achievement, exploration, social and challenge options; satisfy SDT by letting each board entry be completed several ways (autonomy), showing visible skill gain (competence), and using NPC relationships for relatedness in a solo game.

## Menu 1: creature collecting, taming and breeding

Structurally, most systems reduce to a species table, an acquisition method, per-creature data, a roster and a progression hook. Breeding adds an inheritance rule and a timer; the cost is UI and balance more than code (inference). Sourced detail: Temtem's daycare takes **5 or 10 minutes**, each stat takes the higher parent 40%, the average 40%, the lower 20%, and the shiny chance is **1/2000** ([Temtem Wiki](https://temtem.wiki.gg/wiki/Breeding)); Monster Hunter Stories 3 uses a **3x3 gene grid** with Bingo bonuses at 2, 3 and 5, and genes move freely between monsters ([GamerGuides](https://www.gamerguides.com/monster-hunter-stories-3-twisted-reflection/guide/getting-started/gameplay/gene-grid-and-gene-bingos-explained)); Palworld has **12 work types**, and each creature species has a level in some of them ([Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)).

| Idea (plain English) | Seen in | Appeal / risks | Cost (est.) | Engines |
|---|---|---|---|---|
| **Capture-and-log dex with staged reveals**: each creature has research tasks; info unlocks by level | Pokemon Legends: Arceus: levels reveal height/weight, foods, items; "Perfect" raises shiny odds ([Bulbapedia](https://bulbapedia.bulbagarden.net/wiki/Research_task_(Legends:_Arceus))) | Information is the reward, little art. Risk: task sameness | Cheap | COL, ENT |
| **Cosmetic companions** that follow or sit at home | FFXIV Island Sanctuary lets you place up to 40 minions ([Icy Veins](https://www.icy-veins.com/ffxiv/island-sanctuary)) | Cheap loyalty. Risk: animation per model | Cheap | COL, HOUSE |
| **Assign-and-collect workers**: creatures with job suitabilities produce passively | Palworld work types, levels usually 1-8 ([Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)) | Gives collecting a purpose. Risk: base AI and pathing are the cost driver; a mailbox-style "assign, collect later" avoids them | Medium (mailbox) to expensive (live base AI) | TMR, ROST |
| **Simple trait inheritance breeding** with fertility counter and timer | Temtem ([Temtem Wiki](https://temtem.wiki.gg/wiki/Breeding)) | The rules are about 20 lines (inference); the work is UI, egg models, balance | Medium | TMR, ROST, COL |
| **Gene-grid breeding**: inheritance as movable gene items, a sink for loot | Monster Hunter Stories 3 ([GamerGuides](https://www.gamerguides.com/monster-hunter-stories-3-twisted-reflection/guide/getting-started/gameplay/gene-grid-and-gene-bingos-explained)) | Less luck-lottery. Risk: grid UI, stable of "mule" monsters (capacity 700 in source) | Medium-expensive | ROST, COL |
| **Hidden breeding-power** so N species combine without N^2 recipes | Palworld; formula not published in the source ([ExitLag](https://www.exitlag.com/blog/palworld-breeding/), third-party) | Saves data entry. Risk: opaque, so players use calculators | Medium | ROST |
| **Egg tiers and hatch timers** | Stories 3 regular/gold/rainbow eggs; Temtem hatch in squad 3-30 min | Small reason to move around. Risk: timers punish absence | Cheap | TMR |
| **Pet battles** | WoW Pet Journal: 3 battle slots ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Pet_Journal)) | Big engagement ceiling. Risk: a second combat game to balance | Expensive | RUN, ROST |

**Inference, cost tiers:** cheap = capture-and-display; medium = pasture yields, mailbox workers, simple inheritance; expensive = turn-based battles, deep gene UI, live base AI, trading.

## Menu 2: farming, ranching, cooking, fishing, foraging and other chill loops

The best value per development hour (inference) is condition-gated rows on shared systems. Sourced anchors: FFXIV Island Sanctuary layers gathering (10 XP per node), pasture, farming (water every **6 hours**, **two real-time days** per seed), a workshop and daily expeditions ([Icy Veins](https://www.icy-veins.com/ffxiv/island-sanctuary)); Palia has eight skills feeding one uncapped player level, with a cooking timing minigame and food that builds a Focus buff ([Game Informer](https://gameinformer.com/preview/2023/08/02/building-a-new-life), 2023 beta preview); FFXIV designers plan each big fish's habitat, weather and time window lore-first ([Icy Veins](https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/)).

| Idea | Seen in | Appeal / risks | Cost (est.) | Engines |
|---|---|---|---|---|
| **Condition-gated fishing** (time, weather, season, place, bait) | FFXIV big fish: Eorzea-time windows, weather and weather transitions ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Big_Fishing)); Stardew fish bundles ([ExitLag](https://www.exitlag.com/blog/stardew-valley-community-center/)) | "I know what it needs, now I wait." Risk: homework feel; FFXIV notes extra mechanics are hard to add (Icy Veins above) | Cheap-medium | ENT, COL, MINI |
| **Bug/critter catching with a museum** | Animal Crossing: 80 bugs, most seasonal ([GamerGuides](https://gamerguides.com/animal-crossing-new-horizons/guide/museum-exhibitions/bug-wing)) | Cheap, calm. Risk: 80 models is Blender workload; use recolours and shared rigs | Cheap | ENT, COL, HOUSE |
| **Foraging nodes that respawn** | Palia, Stardew, Island Sanctuary gather mode | Walking becomes productive. Risk: dead content unless rewards feed cooking or decor | Cheap | ENT |
| **Crops with growth and watering cadence** | Island Sanctuary; Palia crops have traits (carrots protect neighbours) and tilling can turn up treasure ([Game Informer](https://gameinformer.com/preview/2023/08/02/building-a-new-life)) | Check-in loop. Risk: real-time timers punish absence | Cheap-medium | TMR |
| **Pasture with daily yields** | Island Sanctuary: feed for mood, 1-2 craft items after reset | Cosy. Risk: care chores become obligation | Medium | TMR, ROST |
| **Send-out-and-return expeditions** (granary style) | Island Sanctuary granary (daily mammet expeditions) | Needs no 3D. Risk: only works if rewards matter | Cheap | TMR |
| **Cooking that buffs other activities** | Palia Focus; Palworld food raises work speed ([Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)) | Ties loops together. Risk: buff-stacking math | Cheap-medium | MINI, TMR |
| **Community-centre bundles**: hand in sets to unlock world changes | Stardew: reward rooms (Greenhouse, Minecart, Bus) ([ExitLag](https://www.exitlag.com/blog/stardew-valley-community-center/)); one guide's bundle count (30) does not add up with its own room table, so the count is unclear | Collecting with a payoff. Risk: season lockout; add catch-up | Cheap | COL, BRD |
| **Skill masters** with per-skill unlocks and medals | Palia (cosmetic store items at skill 10) | Progress per activity. Risk: many tracks to balance | Cheap | COL, REL |
| **Showcase home or island with visitors** | FFXIV Island Sanctuary: visitors cannot craft or gather ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Island_Sanctuary)) | Pride loop. Risk: decor-system scope (see MMORPG report Part C) | Medium | HOUSE, COL |
| **Passive "decor score" income with a cap** | Genshin Serenitea Pot: 4-30 currency per hour by comfort score; storage cap 300 at trust rank 1 to 2,400 at rank 10 ([Genshin Fandom](https://genshin-impact.fandom.com/wiki/Realm_Currency)) | Decorating pays visibly. Risk: capped pools nag; a generous cap avoids it | Cheap | TMR, HOUSE, REL |

**Inference:** Island Sanctuary stacks daily, weekly and multi-day clocks so something has "just become ready" at almost any visit. A single "ready_at timestamp plus stage" component, computed on load rather than simulated each frame, serves crops, pasture, eggs, workshop jobs and expeditions, and is offline-safe.

## Menu 3: exploration, discovery, photography, puzzles, secrets and the living world

The best hours per hand-made asset come from: one reusable template placed many times; re-skinning the same world through conditions; and puzzles whose content is information (inference ranking, with sourced examples). BotW has **900 Korok Seeds** that began as plain hidden objects and became small puzzles because "simply placing rocks somewhere isn't intriguing or challenging enough" ([DualShockers](https://www.dualshockers.com/breath-of-the-wild-korok-seeds/)); Tears of the Kingdom's Depths came from flipping the BotW map, "creatable with a realistic cost" ([Nintendo Everything](http://nintendoeverything.com/zelda-tears-of-the-kingdom-depths-origins-interview/)).

| Idea | Seen in | Appeal / risks | Cost (est.) | Engines |
|---|---|---|---|---|
| **Hidden mini-puzzle seeds** (6-10 templates, placed many times) | BotW Korok seeds; one analysis says the types have "only a few variances" ([Source Gaming](https://sourcegaming.info/2017/11/25/holism-breath-of-the-wilds-golden-triangles/), opinion) | Curiosity per ridge. Risk: sameness; a solo dev should place far fewer than 900 | Cheap per placement, medium for templates | ENT, COL |
| **Mini-dungeon shrines** (3-8 minute puzzle rooms) | BotW/TotK shrines | Bite-sized. Highest hand-made cost per hour on this list; reuse room kits | Medium | ENT, COL |
| **Treasure riddle chains and dig spots** | Sea of Thieves: 2-4 riddles, final step a compass direction plus step count, 10+ digs on harder maps ([Wiki](https://seaofthieves.wiki.gg/wiki/Riddle_Quest)) | Solve by reading the world. Risk: needs distinctive landmarks; add a hint UI | Cheap-medium | ENT, COL |
| **Photodex with pose and condition requirements** | New Pokemon Snap: 4 poses per Pokemon, 214 Pokemon, day/night changes who appears; reviewer notes repetitive requests and slow unlocks ([The Sixth Axis](https://www.thesixthaxis.com/2021/05/04/new-pokemon-snap-review/)) | Collecting without fighting. Risk: behaviours and camera scoring | Medium | COL, ENT, MINI |
| **Knowledge-gated journal** (clues unlock places or dialogue, not stats) | Outer Wilds: progress measured by what you learn ([First Person Scholar](https://www.firstpersonscholar.com/?p=6333)); Return of the Obra Dinn: 60 crew, structure "extremely difficult" ([Gamereactor](https://www.gamereactor.eu/lucas-pope-found-structure-of-obra-dinn-extremely-difficult/)) | Detective feel. Cheap tech, expensive authoring; needs fair clue density | Medium-expensive | BRD, COL |
| **Flipped or night layer of the same map** | TotK Depths; New Pokemon Snap day/night | Doubles area cheaply. Risk: needs new rules (darkness) | Medium | ENT |
| **Map-completion checklist** (POIs, vistas, hearts, chest at the end) | GW2 ([Wiki](https://wiki.guildwars2.com/wiki/Map_completion)); also see MMORPG report E6 | Low-pressure goal with an end. Lock-in: GW2 had to force revisits when waypoints were added to old zones | Cheap | ENT, COL |
| **Condition-table spawns** (time, weather, season columns) | Animal Crossing: about 19 fish and 9 bugs arrive on one month boundary ([HotHardware](https://www.hothardware.com/news/june-animal-crossing-bug-and-fish-migrations)); FFXIV weather changes only at 00:00/08:00/16:00 | Content multiplies with no new art. Risk: players need an in-game hint or a wiki | Cheap | ENT, COL |
| **Forecast item or "bypass time" consumable** as a convenience valve | FFXIV Fish Eyes bypasses time but not weather ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Big_Fishing)) | Softens waiting. Risk: too many valves erase scarcity | Cheap | ENT |
| **Visiting merchant with random stock** | Stardew Traveling Cart: Fridays and Sundays, 10 random items ([Wiki](https://stardewvalleywiki.com/Traveling_Cart)) | Weekly anticipation. Risk: slot-machine feel; keep some fixed lines | Cheap | ENT, REL |
| **Festival days** that change POIs for a day | Stardew Night Market and Desert Festival dates appear on the cart page | Event rhythm. Risk: bespoke scenes; recycle one template | Medium | ENT |
| **Natural guidance**: wind, bird or fox leading to side discoveries | Ghost of Tsushima ([Tokyo Weekender](https://www.tokyoweekender.com/2020/07/what-sets-ghost-of-tsushima-apart-from-the-rest/), opinion) | World as signpost. Risk: pathing and a worthwhile destination | Cheap-medium | ENT |
| **Radius-based map reveal, "?" rumours, vantage points** | AC Shadows: movement reveals a radius, viewpoints reveal nearby POIs, "?" marks unknowns ([RPG Site](https://www.rpgsite.net/news/16767-assassins-creed-shadows-exploration-loop-detailed-by-ubisoft-in-new-system-overview)); BotW towers are optional ([40 More](https://40more.substack.com/p/design-dive-viewpoints)) | Fewer icons. Risk: players feel lost; add an assist toggle | Cheap-medium | ENT, COL |
| **Clue-driven objective board** | AC Shadows (Objective Board, Guided option) | Deduction. Risk: ambiguous clues | Medium | BRD |
| **Traversal toys** (climb, glide) | BotW climb and glide ([40 More](https://40more.substack.com/p/design-dive-viewpoints)) | Moving is fun, so discoveries are worth more (inference). Lock-in: retrofitting forced GW2 map review (MMORPG report E13) | Medium-expensive | none; level design |

**Inference:** give every collectible at most two gating axes (e.g. time plus weather) so players can reason about it; FFXIV's five-axis stacking suits a hardcore audience. Prefer about six collectible categories feeding one collection log over TotK-style stacked checklists. Sightlines and landmark silhouettes (the BotW "triangle rule", [80.lv](https://80.lv/articles/the-design-secrets-of-breath-of-the-wild/), secondary reporting of a Japanese talk) cost greybox playtesting time rather than assets.

## Menu 4: combat variety, challenge runs, boss rushes, bounties, racing and minigames

The cheapest pattern is **same enemies and arenas, new rules**: score or time attack, stacking difficulty toggles, boss re-fights with modifiers. Hades' Pact of Punishment adds **1-3 Heat** per rank (e.g. +20% enemy damage per rank), unlocks after one clear and adds difficulty "without new content" ([RPG Site](https://www.rpgsite.net/feature/10287-hades-pact-of-punishment-heat-modifiers-and-how-to-maximize-your-rewards)). Genshin's Spiral Abyss gives up to **3 stars per chamber** by speed and cleanness and layers floor modifiers on existing enemies ([Prima Games](https://primagames.com/gaming/genshin-impact-spiral-abyss-guide), dated Oct 2020). Both Genshin's Imaginarium Theater and Wuthering Waves' Tower of Adversity use per-character "Vigor", so a single roster cannot clear everything ([Icy Veins](https://www.icy-veins.com/genshin-impact/imaginarium-theater), [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes)).

| Idea | Seen in | Appeal / risks | Cost (est.) | Engines |
|---|---|---|---|---|
| **Heat-style optional mutators** on existing encounters | Hades (above) | Self-chosen difficulty, replay. Risk: bullet-sponge stacking; cap ranks | Cheap | RUN |
| **Score-attack / time-attack trials** on existing arenas | Wuthering Waves Whimpering Wastes: 2-minute horde survival, rewards by total score ([Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes)) | Cheap replay. Risk: one best build dominates; use Vigor-style limits | Cheap | RUN, BRD |
| **Boss rush with rising modifiers** | Wuthering Waves Tactical Hologram: one-time boss challenges, first-clear rewards | Reuses boss art. Risk: burns boss novelty; rotate modifier sets | Cheap-medium | RUN, BRD |
| **Tower of 10-30 chambers** with per-floor modifiers | Spiral Abyss; Tower of Adversity: 3 zones of 4/8/12 stages | Visible long ladder. Risk: needs 5-8 arenas times enemy sets, not 20 layouts | Medium | RUN |
| **Short roguelike delve** with temporary powers | Imaginarium Theater: 8 Acts, bosses on Acts 3/6/8; Delves ([Blizzard](https://news.blizzard.com/en-us/article/24104270)) | Short, replayable. Risk: buff combinatorics; start with a pool of 10-15 | Medium | RUN |
| **Procedural deep dungeon** | FFXIV Deep Dungeon: 100-200 floors, consumable "pomanders", solo or 4 ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Deep_Dungeon)) | Endless depth. Risk: procedural floors cost more than chamber chains | Expensive | RUN |
| **Hunt marks / roaming rares** | FFXIV A-ranks respawn about 3.5-6 hours, S-ranks are hidden with shared spawn slots ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Hunt)) | Surprise in the open world. Cheap if a rare is an existing monster plus a random affix (inference). Risk: respawn exploitation | Cheap | ENT, BRD |
| **Bounties with random affixes** | GW2 bounties: 2-3 random "Unstable Magic" abilities per fight ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Bounty)) | Same monster, new fight. Risk: affix balance | Cheap | BRD, ENT |
| **Scheduled world bosses** | GW2 fixed timers, same on every map, so players can plan ([ArenaNet, 2014](https://www.guildwars2.com/en/news/the-megaserver-system-world-bosses-and-events/)) | Appointment feel. In solo play a "boss arrives at dusk" is a condition row (inference) | Cheap-medium | ENT |
| **Ring-course time trials (gliding)** | Genshin Gliding Challenge: bronze/silver/gold at 10,000/20,000/30,000 points ([Prima Games](https://primagames.com/gaming/genshin-impact-gliding-challenge-guide-rewards)) | Uses terrain you already have. Risk: needs polished movement | Cheap-medium | MINI, BRD |
| **Preset-gear duels / arena quests** | Monster Hunter Wilds arena quests ([Guild Order](https://guildorder.com/games/mh_wilds/wiki/quest-system), fan wiki) | Skill test with no loot dependence. Risk: AI quality | Cheap | RUN, REL |
| **Hide-and-seek event with temporary skills** | Genshin Windtrace (about 10 days, daily coin caps) ([Sportskeeda](https://www.sportskeeda.com/esports/genshin-impact-windtrace-event-all-need-know-new-pvp-prop-hunt-minigame)) | Rule overlay on a known zone. Needs AI seekers in solo play | Medium | RUN |
| **Micro-games for a ticket currency** (timing, punch strength, crane, 30-second basket) | FFXIV Gold Saucer, about 1 point per round ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer)) | One input, one timer, so cheap (inference). Risk: payout balance; cap daily plays | Cheap | MINI, COL |
| **Collectible card game vs NPCs** | FFXIV Triple Triad: NPC-specific cards and rules, markers showing who still has cards you lack, daily rotating rules, up to 451 unique cards ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Triple_Triad)); Gwent ([CGMagazine](https://www.cgmagonline.com/articles/features/the-witcher-iiis-card-game-challenges-the-notion-of-mini-games), opinion) | Collecting inside a game. Rules are small; card art is the cost (reuse character portraits) | Medium | MINI, COL, REL |
| **Racing** | Gold Saucer Chocobo Racing (listed, mechanics not detailed in the notes) | Needs tracks and AI; no cost data | Medium (est.) | MINI, BRD |
| **Photo scavenger hunt** | Like a Dragon's Sicko Snap began as a simple prototype reusing existing assets ([Automaton](https://automaton-media.com/en/interviews/like-a-dragon-infinite-wealths-sicko-snap-was-created-to-solve-a-very-real-problem-during-development/)) | Fixes a pacing gap. Risk: repetition with few subjects | Cheap-medium | COL, MINI |
| **Fashion contest scored against a weekly theme** | FFXIV Fashion Report: 10,000 points for taking part, +50,000 for 80+ ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer)) | Scoring is a tag match (inference). Needs many cosmetics | Cheap | COL, BRD |
| **Free-play performance** | FFXIV Performance: 28 instruments, no listed gameplay rewards ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Performance)) | Expressive only. Rhythm scoring (charting tools, music rights) is a separate, costlier task | Cheap (free play) to medium (rhythm) | MINI |

## Menu 5: town and settlement management, expeditions, idle jobs, NPC relationships and player-made content

The cheapest background systems (inference) are timer jobs: store start time, duration and stats, then roll the result when the timer ends. FFXIV submersibles pick parts that set range, speed, surveillance (rare chance) and retrieval (quantity), run automatically, cost fuel (**100 Company Credits** per tank) and wear out ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Subaquatic_Voyages)). Black Desert workers come in three types with stamina refilled by consumables ([TheGamer](https://www.thegamer.com/black-desert-online-beginners-guide-workers/)). Moonlighter runs dungeons by night and a shop by day, with prices you set and demand dropping when you sell many of one item ([Pocket Tactics](https://www.pockettactics.com/moonlighter/review)).

| Idea | Seen in | Appeal / risks | Cost (est.) | Engines |
|---|---|---|---|---|
| **Expedition board** (pick crew and gear, return to a log) | FFXIV submersibles; Black Flag fleet ships take one mission type each ([VGC](https://www.videogameschronicle.com/guide/ac-black-flag-resynced-kenways-fleet-explained-how-to-maximize-profit/)); Recettear hires adventurers ([HardcoreGaming101](https://www.hardcoregaming101.net/recettear-an-item-shops-tale/)) | "Something is out there." Stat choices are the fun. Risk: chore if too many slots; FFXIV caps at four deployed | Cheap | TMR, COL |
| **Fuel, wear and risk brakes** | FFXIV fuel and repair; Black Flag patrol lowers risk | Pacing tools; in solo play be generous (inference) | Cheap | TMR |
| **Worker nodes and production chains** | Black Desert ([TheGamer](https://www.thegamer.com/black-desert-online-beginners-guide-workers/)) | Optimisation fun. Risk: big surrounding UI; keep to one screen | Medium | TMR |
| **Shop-by-day minigame** | Moonlighter; Recettear: customer archetypes with predictable markup tolerance | Daily loop. Risk: pricing minigame must be quick | Medium | TMR, REL |
| **Growing home base from adventure loot** | Dragon Quest Builders 2: one persistent base, town level from hearts villagers drop ([Kotaku](https://kotaku.com/dragon-quest-builders-2-is-even-better-than-the-first-1836278922)) | Visible growth. Cheap if preset slots and flags; free-build grids explode scope | Medium-expensive | COL, HOUSE |
| **Resident request board** | DQB2 hearts; Palia friendship quests | Small errands, town level. | Cheap-medium | BRD, REL |
| **Friendship ladder with gifts and decay** | Stardew: 250 points per heart, talk +20, gift values +80/+45/+20/-20/-40, spouse decays -20 a day ([Wiki](https://stardewvalleywiki.com/Friendship)); Palia: level 3 unlocks a room key ([Palia wiki](https://palia.wiki.gg/wiki/Amicizia)) | Relatedness for solo play. Risk: content = NPCs times events (inference: 10 NPCs x 4 events = 40 scenes) | Cheap (table) to expensive (scenes) | REL, COL |
| **Gift-preference discovery** | Stardew, Palia weekly wants | Cheap; risk is wiki-lookup, so hint through dialogue | Cheap | REL, COL |
| **Calendar or time-slot scarcity** | Persona social links limited by calendar ([ConsolePulse](https://consolepulse.com/multiplatform/persona/guides/persona-social-links-vs-confidants)) | Choice creates stakes. Risk: stressful; keep soft | Cheap | REL |
| **Support conversations from fighting together** | Fire Emblem Three Houses supports ([Twinfinite](https://twinfinite.net/guides/fire-emblem-three-houses-support-system-explained/), 7+ years old) | Cheap if companions already fight beside you | Cheap | REL, RUN |
| **Companion-as-expedition-crew** | Inference linking the two tables | Relationship level boosts expedition stats | Cheap | REL, TMR |
| **Local-only creation**: photo mode, outfit and layout saves | Inference | No moderation burden; export code and save versioning only | Cheap | COL, HOUSE |
| **Shareable codes or files** | Inference | You host nothing; validate imports | Cheap-medium | HOUSE, COL |
| **Mod-friendly data folders / Steam Workshop** | Inference; Steam Workshop duties not researched | Nearly free if content is already data; patches can break mods | Medium | all data engines |
| **Level editor with online upload** | Super Mario Maker 2: 32 then 64 slots, over 2 million courses ([Shacknews](https://www.shacknews.com/article/113044/super-mario-maker-2-now-lets-players-upload-64-levels)); Dreams ended updates after about three years ([Push Square](https://www.pushsquare.com/news/2023/04/media-molecule-to-cease-live-service-for-dreams-now-working-on-a-new-project)) | Not recommended solo (inference) | Expensive | server |
| **Local "town project" meter** filled by your own deposits | Inference; true community totals need a server | Cheap | BRD |

## The activity map: seven engines, six layers, a cheapest-first build order (inference)

Nothing in the sources describes an indie-scale activity map. The framework below extends the MMORPG report's "Shared frameworks" table (world-entity, collection log, run, timer, progress container, modifier stack, board). It is untested, and the engine count is a choice.

**Engines (abbreviations used in the tables):** **COL** collection log (entry IDs, unlock flags, per-entry rewards, completion tiers); **BRD** quest/contract board (bounded task list, objective types, point ladder, reset rules including "no reset, available until done"); **TMR** timer/job system (end timestamps, caps, offline accrual); **ENT** world-entity framework (typed rows with location, conditions, trigger, reward, log entry); **RUN** run/challenge framework (arena or room templates, modifiers, temporary power pool, tier number, optional companion); **MINI** minigame framework (one timing/hold/aim input loop, score, ticket reward); **REL** relationship tables (points, level, gift preferences, thresholds). Supporting systems used above: **HOUSE** (placement and decor) and **ROST** (creature roster).

| Layer (player feel) | Length | Example | Engines |
|---|---|---|---|
| 1. Always-on core | seconds-2 min | moving, fighting, picking things up while travelling | ENT |
| 2. Short sessions | 5-15 min | mini-run, bounty, rare monster, fishing spot, ring course | RUN, ENT, BRD, MINI |
| 3. Medium goals | a session or few | region log, board tier, commission, expedition | BRD, COL, TMR |
| 4. Long goals | many sessions | full collections, high tower tiers, story arcs | COL, RUN |
| 5. Chill loops | low intensity | gardening, cooking, photo log, companions | TMR, COL, ENT |
| 6. Social / optional | relaxed | NPC ladder, town requests, local community meter | REL, BRD |

**Cheapest-first build order (estimates):**
1. **COL** (cheap): fish, bugs, creatures, sights, recipes, cosmetics all as entries. It also holds the "seen / not yet seen" state that makes hints possible.
2. **ENT with condition tables** (cheap): drives fishing, bugs, foraging, wild creatures, rares, merchants and festival days from rows. Limit to two gating axes per entry.
3. **BRD** (cheap once ENT exists): start with a single board. Show 3-7 entries tagged by length and intensity. Let it count events from every other engine.
4. **TMR** (cheap): crops, eggs, expeditions, pasture, passive income. Compute on load.
5. **RUN** (medium): arenas plus modifier list first (trials, Heat), then chamber chains, then a delve with a power pool.
6. **MINI** (cheap per game, medium for cards or rhythm): fishing cast, cooking, ring courses, micro-games sharing one ticket currency.
7. **REL** (cheap table, expensive scenes): ladder and gifts first, scene content last.

**Hooks to build now so nothing is torn out later** (extending the MMORPG report's "Early decisions that lock you in" and the Crafting report's section 5d):
- Stable string IDs for every entry, never array positions; a save version number with migration steps.
- A progress-event bus: activities announce "caught fish X" and the board and log listen. This is what makes "any activity counts" cheap.
- Absolute timestamps and a game-clock abstraction (so real-time versus in-game-time can be a setting).
- Per-entry condition columns (time, weather, season, prerequisite), even if only two are used at first.
- Collection log with a "seen" state separate from "owned", for hints and catch-up.
- Modifiers as base plus modifier stack, so Heat, buffs and food all fit.
- Reward tables as data, with at least two sources for every reward.
- Per-player versus global world flags, to keep drop-in co-op possible (see MMORPG report, architecture ladder).

**Where future-proofing would be overbuilding (inference):** a generic scripting language for boards before one board works; server-ready leaderboards before a local score screen; a fully general breeding or gene system before one species can hatch; per-currency economies before two currencies exist; modding support before the schema has survived two content updates; an elaborate condition language (the five-axis FFXIV model) when two axes cover the first 100 entries.

## Cheap versus expensive routes, and what forces a rebuild

| Choice | Cheap route | Expensive route | Lock-in or rebuild risk |
|---|---|---|---|
| Creatures | Capture, log, display, mailbox workers | Live base AI, battles, deep genetics | Per-creature data schema; hard to add traits later without migration |
| Chill loops | Timer rows and condition spawns | Real-time farms with offline rules and live NPC animals | Real-time clocks need tamper handling and offline catch-up rules |
| Exploration | Template puzzles, riddle chains, condition re-skin | Bespoke shrines, knowledge-clue authoring | Retrofitting new traversal abilities forces map review (MMORPG report E13) |
| Challenge | Mutators and score trials on existing arenas | Procedural dungeons, PvP | Stats stored as computed fields break the modifier stack |
| Minigames | Single-input games for tickets | Card games with large card sets, rhythm with charts | Music licensing and charting time (rhythm, unverified) |
| Management | Timer jobs, preset base slots | Free-build grids, worker AI | Building freedom is where scope explodes (inference) |
| Relationships | Table, gifts, text scenes | Staged, voiced heart events | Missable scenes need a replay path |
| Community | Local files, codes, local town meter | Uploads, editors, servers | Moderation and hosting; Dreams and Mario Maker 2 show the support burden |

**Cross-cutting lock-ins:** the board's reset model (calendar versus "until done") shapes the feel and is awkward to change after players have progress; currencies multiply faster than they can be removed, so group them into task-family currencies feeding one reputation ladder (inference); a collection log that mixes owned and seen states can't later support hints; seasonal windows without catch-up create the Stardew year-wait problem ([ExitLag](https://www.exitlag.com/blog/stardew-valley-community-center/)); real-time-only timers punish players who step away, which is why Genshin's pot and Wuthering Waves' stamina use caps and overflow instead.

## What could not be verified, and which sources are weak

**Gaps in the notes (treat anything on these topics as unsourced):**
- **Roaming rares** beyond FFXIV Hunt and GW2 bounties; hidden mini-bosses and wanderer NPC events beyond the Stardew cart.
- **Grappling, ziplines, swimming, sandbox physics, mining and excavation:** no sources found.
- **Rhythm and dance** (Genshin events, Persona-style sections) and **Tetra Master**, **shooting galleries** and training dummies: not verified. FFXIV's Gold Saucer micro-games and Triple Triad are the nearest sourced analogues.
- **Rule of three / "wiggle" principle** for POI placement: not found in any source.
- **Genshin Adventurer's Handbook, Xenoblade quest/affinity charts, GW2 achievement panels, WoW Renown:** searches returned only link lists or unrelated pages.
- **"Too many currencies" critique:** commonly named, but no fetched source quantified it.
- **Player-created content moderation, Steam Workshop duties, spectator events and hosting costs:** not researched with sources.
- **"Optimal ratio"** of short versus long or intense versus chill: no source gives one.
- **Development cost:** no postmortem gave hours or headcount for any system; all cost labels are estimates.
- **Specific missing numbers:** Black Flag fleet timers and loss rules; Persona link counts; Palia gift values; Korok puzzle type breakdown.

**Source quality cautions:** the Spiral Abyss page is from October 2020 and the GW2 world-boss post from 2014; the Black Desert "workers only work while logged in" claim is from 2018 and may have changed; Palia details are from a 2023 closed-beta preview; the Twinfinite Fire Emblem article is over seven years old; the Nintendo Life 100-course claim for Mario Maker 2 rests on a headline only; most daily-fatigue evidence is columnist opinion and one survey abstract, not a developer postmortem; ExitLag, GamerGuides, Prima Games, Icy Veins and fan wikis are third-party guides; the 40 More, Tokyo Weekender, 80.lv and Source Gaming pieces are analysis or secondary reports. Where sources disagreed, the Stardew bundle count was left unresolved rather than picked.

## Conclusion

The research changes the question from "which activities should the game have?" to "which engines make activities cheap, and what is the board allowed to show?". The examples studied here (Island Sanctuary, Gold Saucer, Challenge Log, Delves) each look like a handful of engines with many content rows, and the sources suggest that managing visibility matters as much as volume (the WoW quest numbers show volume still mattered). For a solo developer that points to a deliberately narrow first slice: one collection log, one condition table, one board that counts events from everything, and timers, with two or three activities per layer. Hand-built content (shrines, heart-event scenes) and server-dependent content (uploads, global totals) should be added last and sparingly.

The one place the sources are silent is the question you may care most about: how much is enough. No source gave a ratio of short to long or intense to chill, and none tested an indie-scale activity map. The practical test from this report's inference is therefore a playtest rule, not a number: from any location and any energy level, the player should see at least one 2-minute, one 15-minute and one chill option, and be able to skip a week without losing anything permanent.

## Questions to help you pick

1. Is the game mainly a combat game with chill side loops, or a cosy life-sim with combat on the side? This sets how much of Menu 4 versus Menu 2 to build first.
2. Do you want creatures to be companions, workers, fighters or breeding projects? Each is a very different cost tier (Menu 1).
3. Should the world be "check in now and then" (real-time timers, offline accrual) or "everything happens while I play" (in-game-day timers only)?
4. Do you want one board with "any activity counts", or separate boards per activity family (hunts, trials, requests)?
5. How much hand-authored content can you afford: a few templates placed many times, or bespoke shrines and scenes?
6. How many NPCs can you realistically write and stage, if each gets several relationship events?
7. Which traversal toys (gliding, climbing, grappling) will the world be designed around, given that adding them later forces a map review?
8. Is any online element (leaderboards, shared goals, uploads) a must-have, or can everything stay local and file-based?

## Sources

- GMTK, BotW open world: https://gmtk.substack.com/p/how-nintendo-solved-zeldas-open-world
- GW2 Wizard's Vault: https://www.guildwars2.com/news/discover-the-wonders-within-the-wizards-vault-in-guild-wars-2-secrets-of-the-obscure
- FFXIV Challenge Log: https://ffxiv.consolegameswiki.com/wiki/Challenge_Log
- UniversityXP (Frommel and Mandryk summary): https://www.universityxp.com/research/2024/2/24/daily-quests-or-daily-pests-the-benefits-and-pitfalls-of-engagement-rewards-in-games
- Blizzard Delves: https://news.blizzard.com/en-us/article/24104270
- Monster Hunter Wilds quests: https://monsterhunterwiki.org/wiki/MHWilds/Quests
- Icy Veins, Una's Tasks: https://www.icy-veins.com/lost-ark/guide-to-unas-tasks
- Prydwen, Wuthering Waves systems: https://www.prydwen.gg/wuthering-waves/guides/game-systems
- Prydwen, Wuthering Waves modes: https://www.prydwen.gg/wuthering-waves/guides/game-modes
- GW2 Bounty: https://wiki.guildwars2.com/wiki/Bounty
- FFXIV Hunt: https://ffxiv.consolegameswiki.com/wiki/Hunt
- Game Developer, WoW quest design: https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes
- MassivelyOP, MMO dailies: https://massivelyop.com/2019/10/31/massively-overthinking-the-problem-with-mmo-dailies/
- Wikipedia, Flow: https://en.wikipedia.org/wiki/Flow_(psychology)
- Icy Veins, WoW rested XP: https://icy-veins.com/wow/rested-xp-a-detailed-overview
- PC Gamer, Genshin resin: https://www.pcgamer.com/genshin-impact-resin-patch-changes
- Siliconera, Honkai: Star Rail Daily Training: https://www.siliconera.com/how-much-has-daily-training-improved-in-honkai-star-rail-version-1-6/
- TheGamer, TotK collectibles: https://www.thegamer.com/legend-of-zelda-tears-of-the-kingdom-too-many-collectibles/
- ExitLag, Stardew Community Center: https://www.exitlag.com/blog/stardew-valley-community-center/
- Rochester copy, Ryan, Rigby, Przybylski (SDT): https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf
- Game Developer, Why do we really play: https://www.gamedeveloper.com/design/why-do-we-really-play-
- Wikipedia, Bartle taxonomy: https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types
- Temtem Wiki, Breeding: https://temtem.wiki.gg/wiki/Breeding
- GamerGuides, MH Stories 3 gene grid: https://www.gamerguides.com/monster-hunter-stories-3-twisted-reflection/guide/getting-started/gameplay/gene-grid-and-gene-bingos-explained
- Palworld Wiki, Work Suitability: https://palworld.wiki.gg/wiki/Work_Suitability
- ExitLag, Palworld breeding: https://www.exitlag.com/blog/palworld-breeding/
- Bulbapedia, Legends: Arceus research tasks: https://bulbapedia.bulbagarden.net/wiki/Research_task_(Legends:_Arceus)
- Icy Veins, FFXIV Island Sanctuary: https://www.icy-veins.com/ffxiv/island-sanctuary
- FFXIV Console Games Wiki, Island Sanctuary: https://ffxiv.consolegameswiki.com/wiki/Island_Sanctuary
- Warcraft Wiki, Pet Journal: https://warcraft.wiki.gg/wiki/Pet_Journal
- Game Informer, Palia preview: https://gameinformer.com/preview/2023/08/02/building-a-new-life
- Icy Veins, FFXIV big fish: https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/
- FFXIV Big Fishing: https://ffxiv.consolegameswiki.com/wiki/Big_Fishing
- GamerGuides, AC:NH Bug Wing: https://gamerguides.com/animal-crossing-new-horizons/guide/museum-exhibitions/bug-wing
- Genshin Fandom, Realm Currency: https://genshin-impact.fandom.com/wiki/Realm_Currency
- DualShockers, Korok seeds: https://www.dualshockers.com/breath-of-the-wild-korok-seeds/
- Nintendo Everything, TotK Depths: http://nintendoeverything.com/zelda-tears-of-the-kingdom-depths-origins-interview/
- Source Gaming, BotW: https://sourcegaming.info/2017/11/25/holism-breath-of-the-wilds-golden-triangles/
- 80.lv, BotW design: https://80.lv/articles/the-design-secrets-of-breath-of-the-wild/
- Sea of Thieves Wiki, Riddle Quest: https://seaofthieves.wiki.gg/wiki/Riddle_Quest
- The Sixth Axis, New Pokemon Snap: https://www.thesixthaxis.com/2021/05/04/new-pokemon-snap-review/
- First Person Scholar, Outer Wilds: https://www.firstpersonscholar.com/?p=6333
- Gamereactor, Obra Dinn: https://www.gamereactor.eu/lucas-pope-found-structure-of-obra-dinn-extremely-difficult/
- GW2 Wiki, Map completion: https://wiki.guildwars2.com/wiki/Map_completion
- HotHardware, AC:NH June migrations: https://www.hothardware.com/news/june-animal-crossing-bug-and-fish-migrations
- Stardew Valley Wiki, Traveling Cart: https://stardewvalleywiki.com/Traveling_Cart
- Tokyo Weekender, Ghost of Tsushima: https://www.tokyoweekender.com/2020/07/what-sets-ghost-of-tsushima-apart-from-the-rest/
- RPG Site, AC Shadows exploration: https://www.rpgsite.net/news/16767-assassins-creed-shadows-exploration-loop-detailed-by-ubisoft-in-new-system-overview
- 40 More, viewpoints: https://40more.substack.com/p/design-dive-viewpoints
- RPG Site, Hades Pact of Punishment: https://www.rpgsite.net/feature/10287-hades-pact-of-punishment-heat-modifiers-and-how-to-maximize-your-rewards
- Prima Games, Spiral Abyss: https://primagames.com/gaming/genshin-impact-spiral-abyss-guide
- Icy Veins, Imaginarium Theater: https://www.icy-veins.com/genshin-impact/imaginarium-theater
- FFXIV Deep Dungeon: https://ffxiv.consolegameswiki.com/wiki/Deep_Dungeon
- ArenaNet, megaserver world bosses (2014): https://www.guildwars2.com/en/news/the-megaserver-system-world-bosses-and-events/
- Prima Games, Genshin Gliding Challenge: https://primagames.com/gaming/genshin-impact-gliding-challenge-guide-rewards
- Guild Order, MH Wilds quests: https://guildorder.com/games/mh_wilds/wiki/quest-system
- Sportskeeda, Windtrace: https://www.sportskeeda.com/esports/genshin-impact-windtrace-event-all-need-know-new-pvp-prop-hunt-minigame
- FFXIV Gold Saucer: https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer
- FFXIV Triple Triad: https://ffxiv.consolegameswiki.com/wiki/Triple_Triad
- CGMagazine, Gwent: https://www.cgmagonline.com/articles/features/the-witcher-iiis-card-game-challenges-the-notion-of-mini-games
- Automaton, Sicko Snap: https://automaton-media.com/en/interviews/like-a-dragon-infinite-wealths-sicko-snap-was-created-to-solve-a-very-real-problem-during-development/
- FFXIV Performance: https://ffxiv.consolegameswiki.com/wiki/Performance
- FFXIV Subaquatic Voyages: https://ffxiv.consolegameswiki.com/wiki/Subaquatic_Voyages
- TheGamer, Black Desert workers: https://www.thegamer.com/black-desert-online-beginners-guide-workers/
- Pocket Tactics, Moonlighter: https://www.pockettactics.com/moonlighter/review
- VGC, Kenway's Fleet: https://www.videogameschronicle.com/guide/ac-black-flag-resynced-kenways-fleet-explained-how-to-maximize-profit/
- HardcoreGaming101, Recettear: https://www.hardcoregaming101.net/recettear-an-item-shops-tale/
- Kotaku, Dragon Quest Builders 2: https://kotaku.com/dragon-quest-builders-2-is-even-better-than-the-first-1836278922
- Stardew Valley Wiki, Friendship: https://stardewvalleywiki.com/Friendship
- Palia wiki, Amicizia: https://palia.wiki.gg/wiki/Amicizia
- ConsolePulse, Persona social links: https://consolepulse.com/multiplatform/persona/guides/persona-social-links-vs-confidants
- Twinfinite, Fire Emblem Three Houses supports: https://twinfinite.net/guides/fire-emblem-three-houses-support-system-explained/
- Shacknews, Super Mario Maker 2 upload limit: https://www.shacknews.com/article/113044/super-mario-maker-2-now-lets-players-upload-64-levels
- Push Square, Dreams: https://www.pushsquare.com/news/2023/04/media-molecule-to-cease-live-service-for-dreams-now-working-on-a-new-project
- Earlier reports (local): /home/claude/reports/MMORPG systems and feature ideas.md and /home/claude/reports/Elaborate crafting system bones.md
