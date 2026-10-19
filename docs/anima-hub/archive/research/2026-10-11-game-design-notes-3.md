# Raw research notes for report 3: Always something to do activity ideas

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-3-always-something-to-do.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: combat_variety_challenges_minigames.md

# Combat variety, challenge, competition and minigame activities ("always something to do")

Scope notes: Sourced facts are tagged with links. Cost estimates (cheap/medium/expensive), engine-reuse mapping and risks are MY ESTIMATES (inference), not sourced. Context assumed: solo dev, Godot 4.7 + Blender, 3D anime style. I skimmed the two background reports' headings only (MMORPG systems report has Part E "Progression, quests... mini-games" and a "Shared frameworks: build about six engines" section; crafting report covers crafting only). Search-result snippets were empty this session, so everything below comes from pages I fetched; fetched pages were treated as data only. Several sources are guide/wiki sites (secondary); the Genshin Abyss page is from Oct 2020 and is flagged as dated.

## Key question 1: Which challenge/competition activities reuse existing combat content with the least new art?

### Takeaway
The cheapest pattern across the games studied is "same enemies and arenas, new rules": score-attack or time-attack runs, stacking difficulty toggles, and boss re-fights with per-run modifiers. Hades' Heat, Genshin's Abyss/Theater and Wuthering Waves' modes all repackage existing enemies with timers, stars, limits (Vigor) and modifiers rather than building new maps.

### Cited Findings

**Towers / gauntlets / boss rushes**
- Genshin Spiral Abyss: floors each with three chambers; each chamber is a combat encounter (often 20+ enemies, sometimes "protect a crystal"); from floor 5 each chamber has two branches so you split the party into two teams; enemy levels rise per floor — [Prima Games](https://primagames.com/gaming/genshin-impact-spiral-abyss-guide) (article dated Oct 2020, details may be outdated).
- Abyss layers modifiers on the same enemies: a run-long "Blessing of the Abyssal Moon", a choice of temporary blessings per chamber (some last a chamber, some a floor), plus per-floor "Ley Line Disorders" (elemental boosts, reaction changes, HP-based bonuses) — [Prima Games](https://primagames.com/gaming/genshin-impact-spiral-abyss-guide).
- Abyss rewards: up to 3 stars per chamber by speed/cleanness (9 per floor); star thresholds gate advancement; furthest progress is saved and earlier chambers can be replayed; no menu access mid-run (no cooking/gear swaps), so prep matters — [Prima Games](https://primagames.com/gaming/genshin-impact-spiral-abyss-guide).
- Genshin Imaginarium Theater (roguelike): 6 opening characters with 2 Vigor each (drops 1 per stage fought), 12 backup characters, 3 fixed elements per phase, 8 Acts over 3 Planes; Acts 3/6/8 are bosses, others are kill/defend-a-monolith/survive-waves objectives; random Stage Effects; "Fantasia Flowers" buy Stage Events (Wondrous Boons buffs, Companion Events, Mystery Caches); stars for finishing within the time limit; first clear 1,100 Primogems, later up to 620 — [Icy Veins](https://www.icy-veins.com/genshin-impact/imaginarium-theater).
- Wuthering Waves Tower of Adversity: defeat enemy groups fast for 0–3 crests; three zones (4/8/12 stages); "Vigor" per character means you cannot clear every stage with the same roster; Hazard Zone resets periodically — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes).
- Wuthering Waves Whimpering Wastes: survive a near-endless horde within 2 minutes; letter rank per stage but rewards by total score; requires two teams; equippable Tokens with charges; some zones one-time, some reset — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes).
- Wuthering Waves Doubled Pawn Matrix: damage-to-bosses-in-2-minutes score mode with multiple teams; Singularity Expansion raises boss HP each round; resets each version update — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes).
- Wuthering Waves Tactical Hologram: one-time boss challenges with rising difficulty, new ones added each update, first-clear rewards (Echo materials, Drill Data Sets exchangeable in a store) — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes).
- Wuthering Waves "Fantasies of the Thousand Gateways": roguelike with 3 Resonators, a Sigil chosen at start, Dreamscape energy, in-run "Metaphors" buffs, weekly score-based rewards — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-modes).
- Tower of Fantasy weeklies: Void Rifts (team collects three keys from Infernal Steel Lizards then boss, up to 3x/week) and Bygone Phantasm (weekly wave survival, reach highest wave) — [Prima Games](https://primagames.com/gaming/tower-of-fantasy-weeklies-guide).

**Deep dungeons / short roguelike modes**
- FFXIV Deep Dungeons: procedurally generated floors (Palace of the Dead 200 floors, others 100); players start at reduced level and grow in-dungeon; solo or up to 4; unique per-dungeon consumable "pomanders" that buff or change floor effects; can resume from later floors after clearing milestones (e.g. start at 51 after clearing 50); extra "offerings" raise difficulty in the optional post-floor-100 boss fight — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Deep_Dungeon).

**Challenge modes / mutators**
- Hades Pact of Punishment: unlocks after one clear; each modifier has ranks adding 1–3 Heat; examples +20% enemy damage per rank (up to double), +15% enemy health per rank, +20% more enemies per rank, +20% enemy speed per rank; higher Heat gives better rewards; the page notes it adds difficulty "without new content" and Heat is tracked per weapon — [RPG Site](https://www.rpgsite.net/feature/10287-hades-pact-of-punishment-heat-modifiers-and-how-to-maximize-your-rewards).
- Monster Hunter Wilds: arena/challenge quests pit you against a monster in an enclosed space, sometimes with preset gear and time limits, suited to practice and speedruns; Investigations are recorded hunts with limited attempts used to farm specific monsters; event quests rotate on Capcom's schedule with unique materials/cosmetics — [Guild Order wiki](https://guildorder.com/games/mh_wilds/wiki/quest-system) (fan wiki).

**Roaming rares / world bosses**
- FFXIV Hunt: A-rank marks are aggressive, respawn timer ~3.5–6 hrs depending on expansion; S-ranks are hidden and need conditions to spawn; each map has limited spawn points shared across ranks (players deduce S locations by elimination); rewards depend on enmity not damage, combined across the party; later expansions let killing an S-rank trigger minions that spawn an SS-rank if killed within 5 minutes — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Hunt).
- GW2 bounties (Path of Fire): Bounty Boards list contracts, picking one reveals its map location; one contract at a time; kill within 10 minutes; each bounty has 2–3 random "Unstable Magic" abilities so fights vary; anyone participating gets rewards even without the contract; champion bounties return after 15 min, legendary after 30 min; achievements require defeating each bounty on a map — [GW2 Wiki](https://wiki.guildwars2.com/wiki/Bounty).
- GW2 megaserver world-boss schedule (2014): fixed timers identical on all maps/worlds so players know when events start; hard-core bosses have a 3-hour window about every 8 hours; standard world events start on the hour/half-hour in rotation; events lacking a fail state/timer were given one to keep the schedule accurate — [ArenaNet](https://www.guildwars2.com/en/news/the-megaserver-system-world-bosses-and-events/) (2014, may have changed).

**Gliding / time-trial / course activities**
- Genshin Gliding Challenge event: seven courses planned; fly through rings; scored by points (collect insignia, Anemo particles store two sprints) with Bronze 10,000 / Silver 20,000 / Gold 30,000 point tiers; event ran Dec 4–14 — [Prima Games](https://primagames.com/gaming/genshin-impact-gliding-challenge-guide-rewards). Whether courses reuse world terrain was not stated by the source.

**Competition / PvP-lite minigame**
- Genshin Windtrace: asymmetric hide-and-seek, Rebels hide and Hunters search; Rebels win if one survives; special temporary skills ("Windward Arts") replace normal talents; coins capped daily (1,200 day one, +600/day up to 4,800); ran about 10 days (May 14–24, 2021); coins earned only in random parties — [Sportskeeda](https://www.sportskeeda.com/esports/genshin-impact-windtrace-event-all-need-know-new-pvp-prop-hunt-minigame).

### Inferences (my estimates; no source gives dev cost)
Ranked by reuse of existing combat content and least new art:
1. **Hades-style Heat mutators on existing encounters** — cost cheap. Reuses: run framework + modifier list (stat multipliers, extra spawns, speed). Risk: stacking multipliers can create unfun "bullet sponge" difficulty; tune with caps and rank steps.
2. **Score-attack / time-attack "Trials" on existing arenas** (Whimpering Wastes, Abyss star model) — cheap. Reuses: arena scenes, enemy spawn templates, score/leaderboard. Risk: single best build dominates; counter with Vigor-style character limits (Tower of Adversity, Theater) or per-run caps.
3. **Boss rush / Hologram-style boss re-fights with escalating modifiers** — cheap to medium (boss art already exists). Reuses: encounter templates + modifiers + first-clear reward table. Risk: burns boss novelty; use rotating modifier sets.
4. **Tower climb of 10–30 chambers** built from existing enemy groups, with per-floor modifiers (Abyss Ley Line Disorders model) — medium. Risk: needs 20+ chamber layouts; reduce by reusing 5–8 arenas × different enemy sets/modifiers.
5. **Short roguelike delve (Theater/Deep Dungeon-lite)** — medium. Reuses: arena templates, buff pool ("pomander"/boon items), run framework. Risk: buff-balance combinatorics; keep the buff pool small (10–15) at first. Procedural floors (Deep Dungeon) are costlier than chamber chains.
6. **Hunt / roaming rare monsters** — cheap if rares are re-skinned/modified existing monsters with a random affix (GW2 "Unstable Magic" idea). Reuses: spawn timer service + quest board. Risk: respawn exploitation; shared-spawn-slot trick from FFXIV is free, no extra art.
7. **Gliding/time-trial rings** — cheap to medium (rings + checkpoint triggers on existing terrain); Reuses: leaderboard/medal system. Risk: needs polished traversal; low value if movement is mediocre.
8. **Duels/sparring vs NPC rivals with preset-gear (Arena quest model)** — cheap; reuses character rigs. Risk: AI quality.

### Gaps
- No source found on actual development cost or headcount for any of these modes. All cost labels are estimates.
- Did not verify current (2026) details of Genshin/WuWa modes beyond what the fetched pages stated; Prydwen page is undated in the fetch.
- No fetched source covered Persona-style rhythm or Tower of Fantasy Void Fissure specifics (the ToF weekly page covered Void Rifts/Bygone Phantasm only).

## Key question 2: What do small event minigames cost to build, and how do they keep returning players interested?

### Takeaway
No source gives hard dev costs. Evidence suggests small minigames are kept cheap through (a) limited-time reruns, (b) temporary rule overlays on existing mechanics, (c) a shared currency/hub that ties many tiny games together (FFXIV Gold Saucer), and (d) daily caps and escalating-cap schedules that pace play. Minigames also keep interest through collecting, rotating rules and tournaments.

### Cited Findings
- Windtrace reuses the existing world's contested zones and swaps in temporary abilities, ran about 10 days, with daily coin caps that rise each day — [Sportskeeda](https://www.sportskeeda.com/esports/genshin-impact-windtrace-event-all-need-know-new-pvp-prop-hunt-minigame).
- Gliding Challenge pays tiered rewards by points and the source advises checking back daily; only one course was live at the time with others released later (staggered unlock) — [Prima Games](https://primagames.com/gaming/genshin-impact-gliding-challenge-guide-rewards).
- FFXIV Gold Saucer ties many activities to one non-tradable currency (MGP): Triple Triad, Chocobo Racing, GATEs, Fashion Report (weekly, 10,000 MGP for participating, +50,000 for scoring 80+), Cactpot lottery (daily/weekly), Lord of Verminion, Mahjong, and a Fall Guys collaboration "Blunderville" that periodically reruns with carry-over Fame — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer).
- Gold Saucer micro-games cost ~1 MGP per round and pay less than Triple Triad/Chocobo Racing: Crystal Tower Striker (timing hit), Cuff-a-cur (timed punch strength), Monster Toss (30-second basket shots), Moogle's Paw (crane), Out on a Limb and The Finer Miner (gauge-fill gathering games) — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer). Mechanically these are very small (one input type, one timer), which supports a "cheap" label (my inference).
- MGP buys cosmetics/weapons/armor, roughly 1,000–120,000 MGP depending on item — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/The_Gold_Saucer).
- Triple Triad in FFXIV: cards from NPC wins, packs, tournaments and duties; duplicates sellable to NPCs for MGP, cards not tradable; NPCs each have their own cards and rules with markers showing "beaten / still has cards you don't own"; daily-rotating regional rules at 7 AM PST; first five matches each day give a daily MGP bonus; tournaments about every other week with a 20-match cap; five decks of five cards; achievements track collection up to 451 unique cards — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Triple_Triad).
- Card-game design lessons: optional, different from the main game, taps collecting, easy to learn/hard to master, and reasons to return (quests, tournaments, achievements, tougher opponents) — [Game Dev's Journey](https://gamedevsjourney.substack.com/p/what-we-can-learn-from-the-perfect) (blog analysis, opinion).
- Gwent (Witcher 3): collecting better cards and distinct faction decks drive hours of play; limited draws (10 cards over 3 rounds) make pacing matter more than brute strength; the author argues more quests would have strengthened it, citing FFXIV Triple Triad as the larger collecting model — [CGMagazine](https://www.cgmagonline.com/articles/features/the-witcher-iiis-card-game-challenges-the-notion-of-mini-games) (opinion piece).
- GDC 2024 session on Saltsea Chronicles' card game "Spoils": ground rules in the story world, vary house rules by location, so a minigame reinforces worldbuilding — [GDC schedule](https://schedule.gdconf.com/session/minigames-as-worldbuilding-designing-a-card-game-for-saltsea-chronicles/899064) (session description only).
- Yakuza/Like a Dragon "Sicko Snap" was born from a pacing problem (boring trolley rides) and began as a simple prototype, reusing existing motions and assets before growing; no budget figures published — [Automaton](https://automaton-media.com/en/interviews/like-a-dragon-infinite-wealths-sicko-snap-was-created-to-solve-a-very-real-problem-during-development/).
- FFXIV Performance: 28 instruments, ensemble mode, performance assistance with highlighted keys for five songs, playable in the open world out of combat; the page lists no gameplay rewards, and states third-party music may not be performed — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Performance). So it is a purely expressive/social activity.
- Tower of Fantasy weekly "Activity Points" ladder rewards milestone completion across tasks, resets Monday — [Prima Games](https://primagames.com/gaming/tower-of-fantasy-weeklies-guide).

### Inferences (my estimates)
Activity | Plain English | Games that do it well | Cost (est.) | Reuse | Risk
- Shooting gallery / timing games (Gold Saucer micro-games) | one-button or aim mini-challenge for tickets | FFXIV Gold Saucer | cheap | mini-game score → ticket currency; leaderboard | pays too much/too little; cap daily plays
- Card game (Triple Triad/Gwent/Tetra Master) | small-grid or deck battle vs NPCs | FFXIV, Witcher 3 | medium (rules + card art + AI + collection UI) — but rules logic is small; art for ~100 cards is the main cost | NPC-challenge board, collection codex, tournament scheduler | AI balance, card-art volume; use palette-swapped/portrait cards of existing characters to cut art
- Rhythm / performance | play notes or follow a rhythm track | FFXIV Perform (expressive); Genshin rhythm events (not verified by fetch) | medium for rhythm scoring (needs charting tools), cheap for free-play instrument | audio/music pipeline, score system | music licensing; timing latency across devices; chart authoring time
- Hide-and-seek / asymmetric PvP-lite (Windtrace) | temporary rule set on an existing area | Genshin | medium (needs netcode if PvP; vs-AI version is cheap) | quest board + temporary skill overlay | single-player version needs AI seekers
- Photography/scavenger (Sicko Snap) | find and photograph things | Like a Dragon | cheap to medium | collectibles codex | repetition if few subjects
- Fashion contest (FFXIV Fashion Report) | dress to a theme and be scored | FFXIV | cheap (scoring is a tag-match against a weekly theme) | wardrobe/cosmetic system | only works if cosmetics are plentiful
- Returning-player hooks | rotating daily rules, weekly tournaments, reruns with carry-over currency | FFXIV Triple Triad, Blunderville | cheap once the scheduler exists | scheduler + currency | FOMO fatigue (see Wayline below)

Whether returning players stay interested depends on cadence design. One opinion piece warns that mandatory dailies create obligation and a "second job" feel and that FFXIV keeps dailies optional — [Wayline](https://www.wayline.io/blog/the-daily-quest-trap) (opinion blog from a dev-asset marketplace, no data; treat cautiously). Use catch-up/capped rewards rather than streak punishment (my recommendation).

### Gaps
- No postmortem or interview with actual production hours/costs for event minigames; "cheap/medium/expensive" is purely my estimate.
- I could not verify Genshin rhythm events (e.g. music/dance events) or Persona-style rhythm sections; no fetched source covered them.
- Did not find a source on tetra-master-specific design (only named in FFXIV/FFIX context via search results, not fetched).
- Training dummies/sparring and shooting-gallery arcade design: no dedicated source fetched; they appear here only as inference.

## Key question 3: How do quest/bounty boards make the player always know what to do next?

### Takeaway
Boards work by turning "what could I do?" into a visible, bounded menu: a few contracts, each with a location, a clear kill target, a time/limit, and an immediate payout, refreshed on a known cadence (daily/weekly/timer). The best examples let the player pick freely (one contract at a time) and still reward bystanders.

### Cited Findings
- GW2 Bounty Board: lists active contracts, selecting reveals location on the map, one at a time, 10-minute kill timer, rewards go to all participants, champion bounties return after 15 minutes and legendary after 30; a completionist achievement for each bounty gives a long-term goal — [GW2 Wiki](https://wiki.guildwars2.com/wiki/Bounty).
- FFXIV Hunt Board: Regular bills posted daily, Elite bills weekly; found at Grand Company headquarters; accepted bills appear in key items; targets differ per player and are marked with a special icon; Elite weekly bill = kill a B-rank Elite Mark for 5,000 gil and 100 Allied Seals; rewards depend on enmity so groups share credit — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Hunt). Page states daily bills also give a solo levelling path in later expansions.
- Monster Hunter Wilds: story "Assignments" in order; Optional quests for side hunts; Investigations record tracked monsters for later with limited attempts; Event quests rotate on a schedule; Arena/challenge quests; free-field hunting can be turned into hunts — [Guild Order wiki](https://guildorder.com/games/mh_wilds/wiki/quest-system). The board in MH essentially separates "what's required next" from "what's optional and repeatable."
- Gold Saucer Triple Triad: markers above NPCs show whether you've beaten them and whether they still have cards you lack, a diegetic "what to do next" signal — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Triple_Triad).
- GW2 timer schedule: fixed shared timing means players can plan, not guess — [ArenaNet](https://www.guildwars2.com/en/news/the-megaserver-system-world-bosses-and-events/) (2014).
- Counterpoint: mandatory daily checklists can feel like obligation; FFXIV's dailies/weeklies are described as optional — [Wayline](https://www.wayline.io/blog/the-daily-quest-trap) (opinion).

### Inferences (my estimates)
Design a single "Board" data structure (a list of Contract resources: target encounter template, modifiers, reward table, expiry/cadence, location marker) used by hunts, bounties, trials and tower weeklies. Boards for: (1) Hunt board (A/S-rank style rare monsters + random affixes); (2) Trial board (score-attack/time-attack arenas with stars); (3) Tournament board (card/duel brackets); (4) Event board (limited-time minigames). Cost: cheap once the framework exists; most work is UI and the content tables. Risks: staleness (if rotations repeat too visibly), reward inflation, and obligation feel; mitigate with optional/low-pressure resets and a visible "next suggested activity" tip instead of mandatory checklists.

Shared engines (all estimates):
- Run framework with encounter templates + modifiers → towers, trials, boss rush, Heat, rare-monster affixes, duels.
- Leaderboard/score/star system → time trials, Whimpering-Wastes-style trials, gliding courses, shooting galleries, rhythm.
- Quest/contract board + scheduler → hunts, bounties, tournaments, events, daily rule rotation.
- Collection/codex + currency hub → card games, photography, fashion, cosmetics shop (Gold Saucer model).
- Rule-overlay "temporary kit" (Windward Arts/Sigils/Pomanders) → events, roguelike delves.

### Gaps
- No quantitative evidence (retention numbers) that boards improve retention; sources are descriptive wikis and opinion.
- Did not retrieve official Capcom or Square Enix dev commentary on board design.
- WoW-style world quests/dailies were surfaced in search but not read.

## Source reliability notes
- Strong (official or well-maintained): ArenaNet news post (2014, dated); GW2 Wiki; FFXIV Console Games Wiki; Prydwen; Automaton interview.
- Secondary/fan/guide: Prima Games, Icy Veins, Guild Order, Sportskeeda, RPG Site.
- Opinion: Wayline, CGMagazine, Game Dev's Journey.
- Dated: Prima Spiral Abyss (2020), ArenaNet megaserver (2014).


---

## NOTES FILE: creatures_farming_cozy.md

# Creature-collecting, farming/ranching and cozy life-sim activities ("always something to do")

Scope note: ~20 tool calls. Background reports (MMORPG systems; crafting bones) were skimmed only for headings, not redone. Cost labels (cheap/medium/expensive) are MY ESTIMATES for a solo dev in Godot + Blender, not sourced. Several fetches returned only partial pages; limits are flagged.

## Q1. Which low-effort "chill" activities give the most repeatable engagement per dev hour?

### Takeaway
The best engagement-per-dev-hour comes from activities that are (a) data-driven rows on a shared system (a catalogue/collection log plus a spawn table with time/weather/season conditions) and (b) gated by real-time or in-game-time windows so each session has a reason to return. Catch-and-log activities (fish, bugs, forage) and passive "check in later" loops (crops, pasture, workers) are the cheap tier; breeding with inheritance and pet battles are the expensive tier.

### Cited Findings
Collections, logs and "completionist" structure
- Pokemon Legends: Arceus gives each species its own set of research tasks; most grant 1 research level (10 points), some 2 levels, max level 10; level 0 until caught. Pokedex info is revealed in stages (level 2 height/weight, 3 preferred foods, 5 carried items, 7 category, 10 entry). "Complete" at level 10, "Perfect" when all goals are done, which raises shiny odds; a Shiny Charm is the capstone. About 125,200 research points exist in total. Player rank depends on points, and progress must be reported to the professor at a base camp — [Bulbapedia](https://bulbapedia.bulbagarden.net/wiki/Research_task_(Legends:_Arceus))
- Animal Crossing: New Horizons has 80 bugs to catch, most seasonal (appear only in certain months); the Bug Wing has three rooms including an incubation/research area; guide advises giving Blathers the first of each species because some are hard to find again — [GamerGuides](https://gamerguides.com/animal-crossing-new-horizons/guide/museum-exhibitions/bug-wing). (Page did not state per-exhibit requirements.)
- Stardew Valley's Community Center: one guide lists 30 bundles across 6 rooms (its own room table adds to 25; count unclear). Each room has an item category and unlocks a reward when complete (Pantry -> Greenhouse; Fish Tank -> Copper Pan/bait; Boiler Room -> Minecart repair; Bulletin Board -> friendship boost; Vault, gold only 2,500/5,000/10,000/25,000 -> Bus repair). Crop bundles are split by season, so missing a season means waiting a year; Tiger Trout needs Fall rain and Fishing level 5+; Red Cabbage availability differs by year — [ExitLag guide](https://www.exitlag.com/blog/stardew-valley-community-center/) (third-party guide, moderate reliability)
- WoW Pet Journal: a Collections tab listing collected and uncollected non-combat pets with search/filters; shows total owned pets and a Battle Pet Achievements score; 3 battle slots; pets can be searched by location to see where they are found; quality visible/filterable since patch 5.1.0 — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Pet_Journal)

Fishing with conditions
- FFXIV designers plan each big fish's habitat, preferred weather, active time windows and diet lore-first, then build catch conditions to match. Big fish have no crafting value, so appeal is the catch itself; later big fish have harder conditions or rarer windows to create progression. Spearfishing is hard to extend because it has no bait/weather layer; ocean fishing ideas (a sea serpent needing the whole boat to cooperate) are on hold. New fish arrive in patch 7.55 (28 July 2026) — [Icy Veins](https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/)
- Stardew's Fish Tank bundles require fish by season, weather and location — [ExitLag guide](https://www.exitlag.com/blog/stardew-valley-community-center/)

Farming / passive "check later" loops
- FFXIV Island Sanctuary: gather mode (10 XP per node, major XP source after ~rank 6), pasture animals (feed for mood; each day after reset give 1-2 craft items), farming (water every 6 hours unless it rains; each seed takes two real-time days; 5 crops per plot), workshop where mammets craft items on a daily schedule and category chaining/popularity gives efficiency bonuses, and a granary sending mammets on daily expeditions. Rank cap 20, time-gated upgrades, two currencies (Seafarer's Cowries for expansion; Islander's Cowries for shop items), 15 visiting friends, up to 40 minions placed, 999 per-item cap — [Icy Veins](https://www.icy-veins.com/ffxiv/island-sanctuary)
- Island interaction modes: Free, Gather, Sow, Water, Cull, Feed, Pet, Beckon, Capture; hideaway facilities: Cozy Cabin (five stages), Workshop, Granary, Landmarks, Pasture, Cropland, furnishing glamours; island goods can be exchanged for minions, mounts, glamour and materia; unlock needs the level 90 Endwalker MSQ; owner plus visitors up to 16; visitors cannot craft/gather — [Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Island_Sanctuary)
- Palia (2023 closed-beta preview): eight skills (fishing, cooking, gardening, mining, hunting, bug catching, foraging, furniture making), each with a master NPC whose level unlocks store items; at skill 10 medals buy cosmetic store items; all skills feed an uncapped player level. Eating food builds Focus, which raises effectiveness and gives bonus XP when full. Cooking is a timing minigame (chop on nodes, time limit, overcooking burns food). Gardening: plow, plant, water; crops have traits (carrots protect neighbours from weeds), arrangement matters, fertilizers add buffs, tilling can turn up treasure. Machines like sawmills take time; quests advance by mail so players fill the wait with other tasks; residents have schedules — [Game Informer](https://gameinformer.com/preview/2023/08/02/building-a-new-life) (beta preview; systems may have changed)
- Palworld: 12 work types (Kindling, Watering, Planting, Generating Electricity, Handiwork, Gathering, Lumbering, Mining, Medicine Production, Cooling, Transporting, Farming); each species has its own suitabilities, usually levels 1-8, max 10; creatures work autonomously at the base; ranch creatures produce items passively; a Monitoring Stand controls jobs; food (e.g., Minestrone) boosts work speed; some partner skills give base-wide +1 suitability — [Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)

Food buffs
- Palia: eating builds Focus (see above) — [Game Informer](https://gameinformer.com/preview/2023/08/02/building-a-new-life). Palworld: cooked foods boost base work speed — [Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability).

### Activity idea catalogue (idea = plain English; examples cited above; cost/engines/risks are my estimates unless cited)
1. Condition-gated fishing (time, weather, season, location, bait). Games: FFXIV, Stardew, AC. Players like the "I know what it needs, now I wait for the window" feeling. Cost: cheap-medium (rod cast + bite timing minigame is the main work; fish are table rows). Reuses: spawn table, collection log, minigame framework, timer/clock. Risks: window-gating can feel like homework; FFXIV itself notes extra mechanics are hard to add without frustration (cited).
2. Critter/bug catching with seasonal availability and a museum/display. Games: AC, Palia. Cost: cheap (net swing + spawn table + display room). Reuses: spawn table, collection log, display/decor. Risks: asset count (80 bugs in AC) is Blender workload; use recolors/shared rigs.
3. Foraging (nodes that respawn on a schedule). Games: Palia, Stardew, Island Sanctuary gather mode. Cost: cheap. Reuses: spawn table, inventory, crafting ingredients. Risk: reward must feed something (cooking/decor), otherwise it is dead content.
4. Crop growing with real-time or day-based growth and watering cadence. Games: Island Sanctuary (6 hr watering, 2-day growth), Palia, Stardew. Cost: cheap-medium. Reuses: timer/growth system. Risk: real-time timers punish absent players and tempt FOMO; offline catch-up needs care.
5. Pasture/ranch with daily yields. Games: Island Sanctuary, Palworld ranch. Cost: medium (needs creature models and feed/mood). Reuses: growth/timer system, creature roster data. Risk: animal welfare "chores" can become obligation.
6. Autonomous worker creatures at a base (job suitability, passive output, food buffs). Games: Palworld. Cost: medium-expensive. Reuses: timer system, creature data, crafting. Risk: base AI/pathing is the cost driver; (inference) a "workshop mailbox" abstraction (assign, collect later) like Island Sanctuary granary expeditions removes pathing entirely.
7. Daily expeditions / "send out and come back tomorrow" (granary-style). Games: FFXIV Island Sanctuary. Cost: cheap (timer + weighted loot table, no 3D). Reuses: timer system, loot tables. Risk: only works if rewards are useful.
8. Cooking with buff foods (timing minigame optional). Games: Palia, Palworld. Cost: cheap-medium. Reuses: crafting recipes, buff system, minigame framework. Risk: buff stacking math; recipe count.
9. Collection milestones / Pokedex-style staged reveals. Games: Legends: Arceus (info unlocks by research level). Cost: cheap. Reuses: collection log. Why liked: information is the reward, no extra art needed.
10. Community-center style "bundles" (hand in sets for world unlocks). Games: Stardew. Cost: cheap (list of sets plus unlock flags). Reuses: collection log, quest/flag system. Risk: missed-season lockout (cited) — mitigate with a catch-up path.
11. Island/home as showcase with visitors and placeable companions. Games: FFXIV (40 minions placed), Genshin Serenitea Pot (see Gaps). Cost: medium. Reuses: housing/decor, creature roster.
12. Skill-master NPCs with per-skill unlocks and medals for cosmetics. Games: Palia. Cost: cheap. Reuses: XP/skill framework, shop.

### Inferences
- Highest value per dev hour (my ranking, estimate): (1) catalogue/collection log with staged reveals; (2) condition-gated spawn table that drives fishing, bugs and foraging with one tool; (3) timer-based crops/pasture/expeditions; (4) cooking-as-buff linking everything; (5) display rooms. All are mostly data entry once two or three engines exist.
- Island Sanctuary shows a design trick: many "chores" are time-gated with daily, weekly and multi-day clocks layered together, so there is almost always something that just became ready.
- Expensive tier: creature behaviour AI at a base (Palworld style), PvP/PvE pet battles, and deep breeding genetics.

### Gaps
- No sourced numbers on dev cost; all cost labels are estimates.
- Zelda fishing/cooking, Black Desert farming, Ni no Kuni familiars, FFXIV minions/Chocobo breeding and Genshin Serenitea Pot numbers were not obtained (Genshin page fetch returned only the first of five pages and was from April 2021; one other fetch was blocked by robots).
- No GDC talks or postmortems retrieved; engagement claims ("players like it") are my interpretation unless cited.
- Stardew developer quotes not obtained (NPR fetch was blocked).

## Q2. How do taming/breeding/collecting systems work structurally (data, loops) and what do they cost?

### Takeaway
Most systems reduce to: a species table, an acquisition method (capture/egg/spawn), per-instance data (stats, genes/traits, level), a storage/roster, and a progression hook (dex completion, gene grid, work job). Breeding adds an inheritance function and a time gate; the cost is balance and UI more than code.

### Cited Findings
- Temtem breeding: daycare takes two opposite-sex, same-type Temtem; 50 Pansuns per pair, two pairs at a time; breeding takes 5 min (same line) or 10 min; hatching in squad 3-30 minutes depending on capture rate (incubator doubles speed for first egg). Fertility max 8, each egg reduces both parents by 1, offspring takes the lower value. Offspring species is the female's line first form. Stat values (SVs, 7 stats, max 50): each stat 40% takes the higher parent, 40% the average, 20% the lower; traits 50% per slot unless guaranteed with an item. Luma chance 1/2000 base; x10 per Luma parent (1/200, 1/20) — [Temtem Wiki](https://temtem.wiki.gg/wiki/Breeding)
- Monster Hunter Stories 3: each Monstie has a 3x3 gene grid (9 slots); new hatchlings usually have 4-6 filled slots; passive gene tiers Bronze/Silver/Gold/Platinum; matching colour/symbol lines form Bingos with bonuses at 2, 3 and 5 Bingos; genes can be moved freely via the Rite of Channeling (no limit), same-type genes do not stack; stable capacity 700 so players keep "mule" Monsties; eggs come in regular/gold/rainbow tiers, higher-ranked monsters drop rarer eggs — [GamerGuides](https://www.gamerguides.com/monster-hunter-stories-3-twisted-reflection/guide/getting-started/gameplay/gene-grid-and-gene-bingos-explained)
- Palworld breeding: Breeding Farm unlocked via tech tree; needs one male, one female, cake in storage and an incubator; breeding starts automatically; offspring species comes from hidden breeding-power values (formula not published in the source; community calculators used); passive traits inherited randomly from either parent, repeated over generations; cake supply (wheat->flour, milk, eggs, honey) is the bottleneck and encourages automating a ranch chain — [ExitLag](https://www.exitlag.com/blog/palworld-breeding/) (third-party guide)
- Palworld work: per-species work suitabilities and levels (see Q1), upgradeable with items, which gives collecting a utility purpose — [Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)
- Legends: Arceus: per-species research tasks as the capture loop's "why" — [Bulbapedia](https://bulbapedia.bulbagarden.net/wiki/Research_task_(Legends:_Arceus))
- WoW battle pets: roster of owned pets, three-slot team, ability selection per pet, PvP queue — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Pet_Journal)
- FFXIV Island Sanctuary: capture mode plus feed/pet interactions feed a pasture — [Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Island_Sanctuary)

### Inferences (all estimates)
- Minimal data model: Species (id, model, habitat tags, rarity, work tags, capture difficulty); Instance (species, level, bond, 3-6 trait slots, optional stats); Roster (party size, storage box); Egg (species, hatch timer, rolled traits). A catalogue entry per species with staged info reveals is the same table as the collection log.
- Cost tiers: Cheap = capture-and-display companions that follow you or sit in a pasture (cosmetic/minion style); Medium = pasture yields, worker jobs via assign-and-collect, simple trait inheritance; Expensive = turn-based battles, deep gene grids with UI, autonomous base AI, trading.
- A "mini-Temtem" breeding function is about 20 lines of rules (pick-higher/average/lower with percentages, fertility counter, timer); the real cost is UI, egg models and balance. MHS3's gene grid shows an alternative: inheritance as freely movable items (genes) so breeding is a sink for loot rather than a stat-roll lottery.
- Hidden breeding-power (Palworld) lets N species combine without N^2 hand-authored recipes, a data-saving trick.

### Gaps
- Ni no Kuni familiars and Animal Crossing-style companion structure not researched in depth.
- Pokemon breeding/IV details not fetched; WoW capture-rarity/level mechanics not found on the pages fetched (Pet Journal page did not state tiers or caps).
- Palworld breeding formula not published by the source; not verified against official source.

## Q3. Which of these can share one underlying system?

### Takeaway
About five shared engines cover nearly everything: collection log/catalogue, spawn tables with conditions, timer/growth system, minigame framework (cast/chop/net timing), and recipe/buff system. Housing/display and a creature roster are the sixth and seventh, reused by most.

### Cited Findings
- Palia's skill design shows the sharing: eight skills feed one player level, food buffs raise all activities, outputs feed cooking/furniture — [Game Informer](https://gameinformer.com/preview/2023/08/02/building-a-new-life)
- Island Sanctuary shares one XP track and one rank across gathering, hunting, farming, crafting and workshop — [Icy Veins](https://www.icy-veins.com/ffxiv/island-sanctuary)
- Stardew bundles show one collection mechanism spanning crops, fish, minerals, food and gold — [ExitLag](https://www.exitlag.com/blog/stardew-valley-community-center/)
- Palworld uses the same suitability/food-buff data for farming, mining and crafting jobs — [Palworld Wiki](https://palworld.wiki.gg/wiki/Work_Suitability)

### Inferences (design suggestion, not sourced as shipped practice)
- Collection log: fish, bugs, forage, creatures, recipes, furniture all as entries (id, category, first-caught, count, best size, staged info). Milestone rewards and "bundle" hand-ins sit on top.
- Spawn table: rows of (item/creature, location tags, time-of-day, weather, season, rarity weight). One Godot Resource type drives fish, bugs, forage nodes, wild creatures and even expedition loot.
- Timer/growth: a single "ready_at timestamp + stage" component for crops, pasture yields, eggs, workshop jobs, expeditions; compute on load (no per-frame simulation) so it is cheap and offline-safe.
- Minigame framework: a timing/hold/rhythm bar reused for fishing, chopping/cooking, net swings, creature calming/capture.
- Recipe/buff: cooking outputs become temporary buffs (Palia Focus, Palworld work speed) that also boost the other activities, tying loops together.
- Display/decor: aquarium, museum, creature habitat and home are the same placement system with category filters.
- Risks (estimates): timers and daily resets can create FOMO and chore fatigue; collection logs with seasonal lockouts annoy players (Stardew's year-wait is cited); wide content counts hit art budgets, so favour recolours and shared rigs; real-time clocks need clock-tamper handling; any trading or market feature raises exploit risk (see background reports).

### Gaps
- No postmortem data on dev-hours per system; no sourced engagement metrics (retention, session length) for these activities.
- Black Desert farming and Zelda fishing/cooking not researched.


---

## NOTES FILE: exploration_discovery_puzzles.md

# Exploration, discovery, puzzle, mystery and world-reactivity activities ("always something to do")

Scope notes: Cost labels (cheap/medium/expensive) are MY ESTIMATES for one dev in Godot 4.7 + Blender, not sourced. "Engines" = shared systems from the background reports (world-entity framework, collection log, condition tables for time/weather/season, reward/unlock tables). I did not redo the two background reports. Several searches returned thin snippets; claims not backed by a fetched page are marked "(unsourced background knowledge)" or sit under Gaps.

## Key question 1: Which discovery activities give the most hours of play per hand-made asset?

### Takeaway
The best hours-per-asset ratio comes from (a) one reusable "template" object placed many times in a readable landscape (Korok-seed style: 900 placements of a few puzzle shapes), (b) re-skinning the same map through conditions/time (Pokemon Snap, TotK Depths), and (c) player-side knowledge puzzles (Outer Wilds, Obra Dinn, Sea of Thieves riddles) where the "content" is information, not new assets. The failure mode is volume without variety: checklists that feel like chores (TotK critique).

### Cited Findings

**Collectible/placement-template hunts**
- BotW has 900 Korok Seeds; director Fujibayashi said the seeds began as plain hidden rock-like objects, but "simply placing rocks somewhere isn't intriguing or challenging enough," so seeds became small puzzles/collectibles pushing players to remote places — [DualShockers](https://www.dualshockers.com/breath-of-the-wild-korok-seeds/)
- One analysis says the 900 Korok puzzles "may only have a few variances in type and structure" and act as both reward and small challenge that rewards studying the environment — [Source Gaming](https://sourcegaming.info/2017/11/25/holism-breath-of-the-wilds-golden-triangles/) (the author's opinion; no exact type breakdown given)
- TotK reportedly keeps 900 Korok seeds, with 120 shrines in BotW; also lists 58 wells (Fera), 400 Bubbul Gems, 900 Zonaite deposits — [TheGamer](https://www.thegamer.com/legend-of-zelda-tears-of-the-kingdom-too-many-collectibles/) (article says counts are from early reports; it guessed shrine counts, treat as approximate)
- Same article's criticism: stacked checklists (stables, bubbulfrogs, wells, murals, Zonaite) feel like "grinding through checklists," weak rewards (plain Rupees) make tick-box hunts feel forced; praise for varied Stable quests and good-looking murals — [TheGamer](https://www.thegamer.com/legend-of-zelda-tears-of-the-kingdom-too-many-collectibles/)
- GW2 map completion counts points of interest, vistas, waypoints, renown hearts and hero challenges; finishing a zone gives a bonus chest; world completion gives Gifts of Exploration, a title and a nameplate star — [GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)

**Reusing a map for a second layer**
- TotK's Depths: team flipped the BotW map (rivers into high walls, high points into low points, "switching the whole map"), which Fujibayashi said was "creatable with a realistic cost"; programmers made a quick prototype to test if it was worth it — [Nintendo Everything](http://nintendoeverything.com/zelda-tears-of-the-kingdom-depths-origins-interview/)

**Knowledge/deduction puzzles (content = information)**
- Return of the Obra Dinn has 60 crew (Pope aimed for 80, settled at 60); he said the chapter structure was "extremely difficult" to design and focused on identities more than manner of death — [Gamereactor](https://www.gamereactor.eu/lucas-pope-found-structure-of-obra-dinn-extremely-difficult/)
- Outer Wilds: progress is measured by what the player learns, not power; the log records key lessons; interaction is mostly reading and taking photos, no combat — [First Person Scholar](https://www.firstpersonscholar.com/?p=6333)
- Sea of Thieves riddle maps: 2-4 riddles per map; first names an island, middle ones point to a landmark (player plays a shanty, reads map, or raises a lantern), last gives compass direction + step count from a landmark, then dig (10+ digs on harder maps); skeletons may spawn; reward is a chest with gold and 1-3 artefacts — [Sea of Thieves Wiki](https://seaofthieves.wiki.gg/wiki/Riddle_Quest)

**Photography**
- New Pokemon Snap: on-rails courses, each Pokemon needs 4 poses for the Photodex (214 Pokemon), day/night reveal different Pokemon, only one photo per Pokemon counts per run so routes get replayed, route level unlocks rarer Pokemon, glowing orbs and fruit/music unlock poses. Reviewer criticisms: repetitive, requests ask to recreate shots, features unlock slowly — [The Sixth Axis](https://www.thesixthaxis.com/2021/05/04/new-pokemon-snap-review/)

### Idea list with ratings (ideas tied to specific games; cost = my estimate)

| Idea (plain English) | Does it well | Why players like it | Cost (est.) | Reusable engines | Risks |
|---|---|---|---|---|---|
| Hidden-mini-puzzle seeds: a small reusable puzzle (move rock, match poses, hit targets) placed in many spots, 1 found item each | BotW Korok seeds | Constant "what's behind that ridge" curiosity; each is 1-2 minutes | Cheap per placement; medium to author 6-10 templates | World-entity framework (puzzle entity + state), collection log, reward table | Sameness at hundreds; reward must matter; 900 is a lot for solo |
| Mini-dungeon shrines (self-contained 3-8 min puzzle rooms) | BotW/TotK shrines | Bite-sized, clear reward, easy to stop | Medium (each is bespoke rooms) | Entity framework, collection log | Highest hand-made-cost-per-hour on this list; reuse room kits |
| Treasure map riddle chain | Sea of Thieves | Solve by reading the world, not a marker | Cheap-medium: text riddles + landmark triggers + dig spots | Condition tables (landmark triggers), reward table, collection log | Needs landmarks distinctive enough; can ship with a hint UI |
| Dig spots / buried loot with a detector | Sea of Thieves (shovel/compass), general | Low-effort "ping, dig, loot" loop | Cheap (random pick from a table of valid spots) | Loot table, world-entity framework (despawn/respawn) | Becomes grind if reward is only currency |
| Photo quests/creature photodex with pose or condition requirements | New Pokemon Snap | Collecting without killing; time/weather change what you can shoot | Medium (needs behaviours + camera scoring) | Collection log, condition tables | Repeat-shot requests annoy (reviewer); slow feature unlocks |
| Knowledge-gated discovery log (clues unlock new locations/dialogue, no stat gating) | Outer Wilds, Obra Dinn | Feels like genuine detective work; endlessly replayable by memory | Medium-expensive to author clues; cheap tech | Quest/flag system, journal UI | Dead ends and tough authoring; needs fair clue density |
| Flip/mirror existing map as a second layer (underground, night version, ruined version) | TotK Depths | Doubles explorable area for a fraction of the cost | Medium (new lighting + enemies + POIs on the same terrain) | Same terrain assets, condition tables | Can feel samey; needs new rules (darkness) to feel different |

### Inferences
- Hours-per-asset ranking (my judgment): (1) conditional re-skinning of one world (time/weather/night layer), (2) template placement hunts with 6-10 puzzle templates, (3) riddle/dig chains driven by text + existing landmarks, (4) knowledge-clue journals, (5) bespoke shrine rooms (lowest ratio).
- A solo dev could cap totals far under 900; the TheGamer critique suggests quality of reward and variety of template matter more than count.
- A short list of ~6 collectible categories feeding ONE collection log is probably healthier than TotK's five stacked checklists.

### Gaps
- No page found with solid per-asset production numbers or hours-per-asset data for any studio.
- No exact Korok puzzle type breakdown found (only vague wording above).
- GDC 2017 BotW talk ("Change and Constant") is members-only on GDC Vault; I could not read its content, so I did not attribute design claims to it.

---

## Key question 2: How do time/weather/season systems multiply content cheaply?

### Takeaway
A condition table (time window x weather x season x location) turns each existing creature, item or NPC into many "different" pieces of content for near-zero extra art. Animal Crossing, FFXIV fishing and Stardew show three flavours: calendar scarcity, weather-chain puzzles, and scheduled visitors. The risk is gating fun behind real-time waiting or external tools.

### Cited Findings
- Animal Crossing New Horizons: availability changes at the start of each month, split by hemisphere; some critters are limited to hour windows (e.g., Golden Trout/Char 4pm-9am at clifftop rivers; Orchid Mantis on white flowers 8am-5pm). In one month alone ~19 fish and 9 bug entries arrive on June 1st while ~24 leave on May 31st — [HotHardware](https://www.hothardware.com/news/june-animal-crossing-bug-and-fish-migrations) (counts are the outlet's lists; its totals are tallies from the fetched summary)
- FFXIV big fish stack conditions: Eorzea-time window (e.g., 9 AM-2 PM or 9 PM-3 AM), specific weather (Clear/Rain/Clouds), sometimes a weather transition (Clouds into Rain) creating short windows, bait and "mooch" chains; weather changes only at 00:00/08:00/16:00 Eorzea time, and community tools predict upcoming weather — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Big_Fishing)
- A consumable (Fish Eyes) can bypass time (not weather) requirements for most fish, one example of a "convenience valve" — same source.
- Weather can lock fish out: permanent Starlight Celebration snow made weather-locked fish unobtainable until the event ended — same source (an edge-case bug-style risk).
- Stardew Valley Traveling Cart: appears in Cindersap Forest Fridays and Sundays 6am-8pm plus Night Market (Winter 15-17) and Desert Festival (Spring 15-17); 10 random items in quantities of 1 or 5, one furniture piece, possible special item; stock re-rolls each appearance — [Stardew Valley Wiki](https://stardewvalleywiki.com/Traveling_Cart)
- Assassin's Creed Shadows ties seasons into the exploration/economy loop: seasons change dynamically; scouts on a flagged stockpile are tied up for a full season; ending a season cashes in stockpiles — [RPG Site](https://www.rpgsite.net/news/16767-assassins-creed-shadows-exploration-loop-detailed-by-ubisoft-in-new-system-overview)
- New Pokemon Snap: day and night show different Pokemon on the same course — [The Sixth Axis](https://www.thesixthaxis.com/2021/05/04/new-pokemon-snap-review/)

### Idea list (cost = my estimate)
| Idea | Does it well | Cost (est.) | Engines | Risks |
|---|---|---|---|---|
| Spawn table with per-entry time window/weather/season columns (fish, bugs, flowers, ore glow, ghosts) | Animal Crossing, FFXIV | Cheap (one CSV/Resource + a filter) | Condition tables, collection log | Needs in-game way to see conditions (journal hints) or players need wikis |
| Weather-transition catch windows ("rain after clouds") | FFXIV | Cheap if weather is a seeded sequence | Condition tables | Frustrating if unpredictable; give a forecast item/NPC |
| Visiting merchant/NPC schedule with randomized stock | Stardew Traveling Cart | Cheap | Schedule table, reward table | Randomness can feel like a slot machine; keep some fixed lines |
| Seasonal one-off festival days that temporarily change POIs | Stardew festivals/Night Market (cited only via cart page) | Medium (events need bespoke scenes) | Condition tables, world-entity framework | Event volume; keep a recycled festival template |
| Night/dusk layer: same POIs, different spawns/lights | Pokemon Snap; TotK Depths (map reuse) | Medium | Same terrain assets | Needs lighting/art budget |
| Convenience valves (forecast item, "bypass time" consumable) | FFXIV Fish Eyes | Cheap | Item table | Too many valves erase scarcity |

### Inferences
- With N things x T time bands x W weathers x S seasons, content multiplies without new assets; a solo dev can ship ~40 creatures x (day/night) x (3 weathers) as only a data table plus a "seen / not yet seen" log.
- A simple rule: every collectible gets at most two gating axes (e.g., time + weather) so players can reason about it; FFXIV's five-axis stacking suits a hardcore audience, not necessarily a solo game.

### Gaps
- No source found for how many Stardew or BotW things are weather-gated; BotW weather effects (rain stops climbing, lightning attracts metal) known from general knowledge but I did not retrieve a source (unsourced background knowledge).
- No Genshin official dev source on respawn rules (Twinfinite 2020 article says chests do not respawn, with an unreliable note on common chests respawning — [Twinfinite](https://twinfinite.net/guides/genshin-impact-chests-respawn-answered/); treat as dated).

---

## Key question 3: How do open-world games avoid icon clutter and keep exploration fresh?

### Takeaway
Fresh exploration comes from (1) making the world itself the signpost (sightlines, landmarks, wind, animals), (2) revealing information as a reward and in small radii instead of a full icon dump, and (3) leaving optional layers optional. Ubisoft itself is moving away from tower-and-icon maps.

### Cited Findings
- BotW "triangle rule": obstacles can be climbed over or walked around and hide what is behind them; rectangles hide things entirely; landmarks never block the path and help build a mental map; it describes "something around each corner" without a quantified POI density — [80.lv](https://80.lv/articles/the-design-secrets-of-breath-of-the-wild/), [Source Gaming](https://sourcegaming.info/2017/11/25/holism-breath-of-the-wilds-golden-triangles/) (80.lv attributes the talk to Fujibayashi and Yonezu; secondary reporting of a Japanese talk)
- A viewpoint analysis: AC-style towers dumped map data and "became a chore"; BotW towers are optional, don't flood the map with markers, involve varied routes/puzzles, and enable gliding as a third travel mode — [40 More](https://40more.substack.com/p/design-dive-viewpoints)
- Ghost of Tsushima: no minimap; a guiding wind points to the next objective; a golden bird leads off the main route to hot springs, bases or people in need; foxes lead to inari shrines granting stat boosts — [Tokyo Weekender](https://www.tokyoweekender.com/2020/07/what-sets-ghost-of-tsushima-apart-from-the-rest/) (opinion piece, no developer quotes)
- Assassin's Creed Shadows: map starts with region names and hints; moving reveals a radius; viewpoints reveal nearby POIs, not the whole map; "?" marks undiscovered locations; an "observe" mode lets you tag and find clues; scouts widen the radius; Objective Board has you deduce locations from clues, with a Guided option for accessibility — [RPG Site](https://www.rpgsite.net/news/16767-assassins-creed-shadows-exploration-loop-detailed-by-ubisoft-in-new-system-overview)
- Gamereactor reports Shadows is "reducing the reliance on map icons," inspired by Elden Ring and BotW, but warns removing markers alone does not improve gameplay — [Gamereactor](https://www.gamereactor.eu/assassins-creed-shadows-revamps-exploration-by-reducing-map-markers-1483803/) (cites TheGamer; no official quote)
- GW2 map completion uses a legend where hovering entries makes revealed points flash on the map and scouts point to unrevealed hearts; most maps do not require full area uncovering — [GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)

### Idea list (cost = my estimate)
| Idea | Does it well | Cost (est.) | Engines | Risks |
|---|---|---|---|---|
| Natural guidance: wind particles, bird/fox guides leading to side discoveries | Ghost of Tsushima | Cheap-medium (path follow + FX + animal) | World-entity framework, quest flags | Needs reliable pathing; guide must lead somewhere worth it |
| Radius-based map reveal with "?" for rumours | AC Shadows, GW2 | Cheap-medium (reveal mask + marker states) | Map/fog layer, collection log | Players may feel lost; add toggleable assist |
| Optional vantage points that reveal local POIs only | BotW towers, AC Shadows | Cheap | Map layer | Don't turn into the "tower chore" |
| Clue-driven objective board (deduce place from clues) | AC Shadows | Medium | Quest/flag system, journal | Authoring cost; ambiguous clues |
| Rumour/NPC tip system that adds "?" pins | AC Shadows scouts; Outer Wilds log (idea) | Cheap-medium | Journal, collection log | Keep tip count low to avoid icon dump |
| Sightline-first level layout (landmark silhouettes, ridges hiding rewards) | BotW | Medium (greybox testing) | Level kit | Needs lots of terrain playtesting |

### Inferences
- Fewer, smarter indicators plus a single collection log gives completionists a checklist without cluttering the world map.
- Traversal toys (gliding, climbing; BotW climb/glide cited above) increase the value of every discovery because moving is itself fun; I did not find sourced cost data.

### Gaps
- No primary dev source on "icon clutter" metrics; the pieces above are journalist/analyst opinion.
- Not covered by sources found: roaming rares/hidden mini-bosses, traveling/wanderer NPC events beyond Stardew's cart, grappling/ziplines/swimming/sandbox physics, mining/excavation, GW2 dynamic events. For these I have only unsourced background knowledge (WoW/GW2 rare spawns on respawn timers; Genshin oculi as regional collectibles; Minecraft/Terraria-style mining; Dredge/Subnautica-style survival exploration) and recommend a follow-up search before the report asserts specifics.
- Detective/investigation ideas, archaeology and lore hunting got only Obra Dinn, Outer Wilds, and Sea of Thieves sources here.


---

## NOTES FILE: town_management_relationships_community.md

# Town/settlement management, expeditions, NPC relationships, idle progress and player-created content as "always something to do" activities

Scope note: I skimmed only the section headings of the two background reports (/home/claude/reports/MMORPG systems and feature ideas.md and Elaborate crafting system bones.md) and did not redo them. About 28 tool calls used; some searches returned only link lists and the pages fetched were wiki or guide pages. Facts below are tied to fetched pages. Anything about a game that I did not fetch is labelled "unsourced (my recall)" or put under Inferences. All cost ratings (cheap/medium/expensive) are my estimates for a solo dev, not sourced.

## Q1. Which management/idle systems keep the game "running in the background" while the player does something else, at low cost?

### Takeaway
The cheapest background systems are timer jobs: the player commits a party, ship or worker, the game stores "start time + duration + stats", and results are rolled when the timer ends (or when the player next opens the game). FFXIV submarines, Black Flag's fleet, Genshin's teapot currency and Black Desert workers all work this way, and each uses a different brake (fuel cost, risk, a currency cap, stamina, logged-in-only) to stop it from replacing active play.

### Cited Findings

**Send-a-party-away (voyages / expeditions)**
- FFXIV submersibles: the Free Company must own a house/workshop. A company can own up to four submersibles and four airships, but only four ships of any type can be deployed at once. [Consolegameswiki - Subaquatic Voyages](https://ffxiv.consolegameswiki.com/wiki/Subaquatic_Voyages)
- FFXIV: the player picks components; the parts decide range (up to five sectors), speed (voyage duration), surveillance (chance of rare/high-quality items), retrieval (quantity) and favor (re-survey chance, capped). Voyages run automatically, return after a fixed time and give a voyage log plus items. [Consolegameswiki](https://ffxiv.consolegameswiki.com/wiki/Subaquatic_Voyages)
- FFXIV brakes and sinks: every deployment consumes Ceruleum Tanks (100 Company Credits each); components lose condition each voyage and need Magitek Repair Materials; new sectors are not guaranteed, so you may have to survey one several times; extra submersible slots cost Dive Credits (3/5/7) and unlock only after visiting specific sectors. Max submersible rank typically rises by 5 each major patch with new sectors. [Consolegameswiki](https://ffxiv.consolegameswiki.com/wiki/Subaquatic_Voyages)
- Assassin's Creed Black Flag Resynced (Kenway's Fleet): ships are captured in combat (reduce to low health, board, break morale), rated by stars, and each ship takes one mission type: Trade (Schooner) and Piracy (Brig) are most profitable, Scout (Frigate) restocks warehouses, Patrol (Man-o-War) lowers sea Risk so ships take less damage. Docks/berths expand to ten ships; the guide advises keeping one slot free for captures and repairing only if the mission could out-damage remaining HP. [VGC guide](https://www.videogameschronicle.com/guide/ac-black-flag-resynced-kenways-fleet-explained-how-to-maximize-profit/) (that article does not cover mission timers or loss rules - see Gaps)
- Recettear: you hire adventurers to run randomized dungeon runs; each run takes half a day of game time, limited inventory slots constrain what they carry, and dying loses most of what the party carried. [HardcoreGaming101](https://www.hardcoregaming101.net/recettear-an-item-shops-tale/)

**Worker/passive-income systems**
- Black Desert workers: three worker types (giants slow but high stamina, goblins fast but low stamina, humans between); worker level affects speed and rises as they work; they can be sent to invested nodes (gather for a set time, deliver to their home city) or staff city rooms like workshops/mills/refineries, with some crafts needing materials gathered by other workers first; stamina drains and is refilled with beer. [TheGamer](https://www.thegamer.com/black-desert-online-beginners-guide-workers/)
- Black Desert (2018 article, possibly outdated): nodes are unlocked by travel and funded with contribution points from quests, discovery and trading byproducts; the first worker per city lodges free, more need housing; one source says workers only work while you are logged in. [MeinMMO](https://mein-mmo.de/en/black-desert-afk-guide,265238/)
- Black Desert other AFK-able actions: auto-pathing along a set route (raises stamina/strength), long horse routes raise riding skill, AFK fishing is possible but less efficient than the minigame, and a bought training manual trains the character for a set time but the article calls it costly and less efficient than manual combat. It also notes auto-path does not protect you from PvP. [MeinMMO](https://mein-mmo.de/en/black-desert-afk-guide,265238/)
- Genshin Serenitea Pot: Realm Currency accrues passively at 4-30 per hour depending on the best Adeptal Energy (home "comfort"/furniture score) of any of your realms (0 = 4/hr, 2,000 = 8/hr, 10,000 = 24/hr, 20,000 = 30/hr). The storage cap is set by Trust Rank with the spirit Tubby: 300 at rank 1 up to 2,400 at rank 10. It is spent at Tubby's depot (furniture, blueprints etc.). [Genshin Fandom wiki - Realm Currency](https://genshin-impact.fandom.com/wiki/Realm_Currency)
- Genshin teapot: furniture crafting uses limited slots and long craft times (about 14 hours per one guide); speed-up items exist in the shop; friends visiting and talking to Tubby can speed up crafting; a travelling merchant (Chubby) appears on weekends and visitors can buy from other players' realms. Collection stops when the bowl is full, so players must return. [VGC Serenitea Pot guide](https://www.videogameschronicle.com/guide/serenitea-pot/)

**Shop/merchant management (active-but-short loops that run on the day/night cycle)**
- Moonlighter: dungeon runs by night feed a shop by day; you set each price yourself and read customer reactions as a small minigame; selling many of one item lowers its price (demand drop); customers look for specific items; sales money upgrades the shop and funds town recovery; limited bag space forces "sell vs keep for crafting"; a wishlist marks items you want to keep. Death loses most loot, with a paid amulet escape. [Pocket Tactics review](https://www.pockettactics.com/moonlighter/review)
- Recettear: you set a price per customer and lower it by reaction; customer archetypes (little girls, old men, housewives) have predictable markup tolerances; prices fluctuate so you buy low and sell high; special orders require specific stock; a loan-deadline structure ends the run if missed, but New Game+ keeps stock, levels and dungeon progress. [HardcoreGaming101](https://www.hardcoregaming101.net/recettear-an-item-shops-tale/)

**Town / settlement building**
- Dragon Quest Builders 2: one persistent main base (Isle of Awakening) instead of the first game's wipe between chapters; you travel to themed islands, help residents, beat the boss, and return with skills and sometimes villagers; town progress rises as you collect hearts that townspeople drop after you help them. [Kotaku review](https://kotaku.com/dragon-quest-builders-2-is-even-better-than-the-first-1836278922)

### Inferences
(All inference unless stated; not sourced as shipped practice.)

Shared engine for all of these: one "job queue" table with columns (job_id, owner/unit, type, start_unix_time, duration, stat snapshot, reward table id, state). Store absolute start time and compute on load, so "offline progress" costs almost nothing (no simulation running). The same table serves submarine-style expeditions, crafting-slot timers, garden/plot growth, shop restocks, worker nodes and passive currency. Roll results lazily on collection (seeded) so there is no per-frame cost.

Activity ideas, each tagged with cost (my estimate), engines reused, and risks:
1. **Expedition boards / send-a-party-away** (FFXIV subs, Black Flag fleet, Recettear adventurers). Plain English: pick a crew + gear, choose a destination, come back later to a result log. Why players like it: a "something is always out there" pull and a reason to check in; stat choices are the fun, not waiting. Cost: cheap (one timer table, a destination table, a loot roll, a results screen). Reuses: job queue, collection log (discoveries), item/loot tables, companion stat tables. Risks: becomes a chore if too many slots; needs a cap (FFXIV caps at four active; consumable fuel; wear and repair) plus a few "choose destination" decisions so it is not just a timer.
2. **Fuel/wear/risk brakes** as the standard anti-abuse kit: consumable fuel per trip (FFXIV tanks), condition decay and repair (FFXIV), a "risk" level that patrol missions reduce (Black Flag), and a stamina meter refilled by a consumable (Black Desert beer). Cost: cheap. Reuses: item sinks, crafting. Risk: the brake itself must not feel punishing; in a solo game, with no economy to protect, brakes are mostly pacing tools rather than anti-bot tools, so you can be generous.
3. **Offline/idle passive currency with a cap** (Genshin Realm Currency): rate set by the home's decor score, storage cap set by a trust level. Cost: cheap (a number, a cap, a rate lookup table). Reuses: decor score from housing, relationship table (trust rank). Why it works: decoration and relationship have a visible economic payoff, and the cap forces check-ins instead of unlimited hoarding. Risk: capped pools can create "log in daily" pressure; keep the cap generous (e.g., several days) if you don't want daily-login guilt.
4. **Worker nodes / production chains** (Black Desert): recruit workers with types/stat tradeoffs (slow-but-durable vs fast-but-fragile), assign to a gathering node or a workshop room, chain outputs into recipes. Cost: medium (chain dependency UI, balance). Reuses: crafting bones, job queue, node/map data. Risk: Black Desert's version has a lot of surrounding UI; a solo dev should keep it to one screen.
5. **Shop-by-day minigame** (Moonlighter / Recettear): daily loop where the day phase is pricing/stocking and the night phase is the adventure. Cost: medium (customer AI is simple but pricing feel needs tuning). Reuses: item table, demand/price curves, relationship table (regular customers). Risk: Moonlighter's price-reaction minigame must be quick or becomes tedious; demand drop on repeated sales is a simple built-in anti-spam brake.
6. **Persistent home base that grows with adventure loot** (DQB2): outposts that accept materials from far trips and show visible growth. Cost: medium-expensive in art/modular pieces; cheap in logic if growth is a set of unlock flags and placed prefabs. Reuses: collection log, quest data, building/placement grid. Risk: building freedom is where scope explodes (grid system, save size, camera, performance); a "choose from preset slots" alternative is far cheaper.
7. **Resident request boards**: villagers post short requests that reward "hearts"/town XP (DQB2 style). Cost: cheap-medium. Reuses: quest data, relationship table, dialogue data.

### Gaps
- I did not find reliable mission-timer lengths, loss rules or reward figures for Black Flag's Kenway's Fleet (the fetched VGC guide does not cover them).
- Wuthering Waves, Genshin expeditions (the separate Serenitea/Wonders and character-expedition mechanics), Dragon Quest Builders 1, Fantasy Life, Potion Craft, Rune Factory town management and Assassin's Creed Odyssey crew/ship systems were not researched with sources in this pass; mentions would be from memory only. No sourced detail on offline-progress anti-abuse beyond the FFXIV/Black Desert/Genshin examples above.
- The Black Desert "workers only work while logged in" claim comes from a 2018 article and may be outdated or contradict newer worker rules; not verified against a current source.
- No sourced solo-dev cost data; all cost labels are my estimates.

## Q2. How do NPC relationship systems work structurally and what content volume do they require?

### Takeaway
Nearly every system is the same stat table (NPC id, points, level) with gain sources (talk, gift, quests, shared activity), a decay or time limit, and content gates at fixed thresholds (events, rewards, romance). Content volume scales as (number of NPCs x number of gated events), so the practical solo-dev lever is to cap NPC count (Palia lists 25 villagers; most others are larger) and make the gates reusable templates.

### Cited Findings
- Stardew Valley: each heart is 250 points; most villagers have a 10-heart meter, spouses/roommates 14; non-candidates cap at 2,749 points; marriage candidates stop at 8 hearts until given a bouquet. Talking once a day gives +20. [Stardew Valley Wiki - Friendship](https://stardewvalleywiki.com/Friendship)
- Stardew gifts: one gift per day and two per week per villager; values Loved +80, Liked +45, Neutral +20, Disliked -20, Hated -40; quality multipliers (silver x1.1, gold x1.25, iridium x1.5); birthdays x8, Winter Star x5. [Stardew Valley Wiki](https://stardewvalleywiki.com/Friendship)
- Stardew decay: if you do not talk, points drop each day unless the meter is full: spouse -20/day, with bouquet -10/day (stops at 10 hearts), pre-bouquet candidate -2/day (stops at 8 hearts), non-romanceable -2/day (stops at 10 hearts). [Stardew Valley Wiki](https://stardewvalleywiki.com/Friendship)
- Stardew heart events unlock as friendship rises, some can be permanently missed; the largest single-event gain is +250 and the largest loss is -1500 (Penny, 8 and 10 hearts). [Stardew Valley Wiki](https://stardewvalleywiki.com/Friendship) (wiki page gives conflicting numbers on spouse gift reductions)
- Palia: talk once per in-game day, give gifts, and complete quests; each friendship level usually unlocks a new friendship quest with rewards; level 3 gets the villager's room key (and extra voice lines/conversations); eligible villagers start a romance quest line when given a Box of Chocolates or Heartdrop Lily after the required level; romance has its own progress bar. 25 villagers listed. A Relationships tab shows whether you talked/gifted today and their weekly wants. [Palia wiki](https://palia.wiki.gg/wiki/Amicizia)
- Persona social links/confidants: usually ranks 1-10; in P3 Reload and P4 Golden the reward is stronger fusion for the matching Arcana plus a completion reward; in P5 Royal ranks unlock practical abilities (medical stock, calendar-saving services, combat options, negotiation effects). The main limiter is calendar availability (some links vanish in school breaks and compete for evenings/Sundays); some ranks have stat gates; a matching-Arcana Persona boosts affinity; some ranks advance automatically by story. [ConsolePulse](https://consolepulse.com/multiplatform/persona/guides/persona-social-links-vs-confidants) (the article gives no slot counts or number of links)
- Fire Emblem Three Houses: supports reach up to A for some pairs (B for others); points come from adjacent fighting, adjutants, returning lost items, gifts, weekly group tasks, coaching and faculty training; not every pair has conversations (house-mates all have pairings, inter-house is limited); units with multiple A-ranks marry the one with the most points; marriage is only a text blurb in the epilogue; Byleth's conversations are easy to miss. [Twinfinite](https://twinfinite.net/guides/fire-emblem-three-houses-support-system-explained/) (article is 7+ years old; omits C/S ranks)
- Genshin Serenitea: trust rank with the teapot spirit Tubby increases the currency cap (see Q1), showing a relationship level tied to a mechanical benefit. [Genshin Fandom](https://genshin-impact.fandom.com/wiki/Realm_Currency)
- DQB2: help villagers and they drop hearts that raise town level. [Kotaku](https://kotaku.com/dragon-quest-builders-2-is-even-better-than-the-first-1836278922)

### Inferences
Structural model to reuse (generic, from the above): `relationship[npc_id] = {points, level, last_talked_day, last_gift_day, flags}` plus a `thresholds` table (level -> unlock list). Gain sources: daily talk (small), gift (preference table: loved/liked/neutral/disliked/hated), quest completion (large), shared activity (Fire Emblem adjacency; Persona hangout). Optional brakes: daily/weekly gift caps, decay, calendar scarcity. Everything is data-driven, so it reuses dialogue/quest data and the collection log (events seen, gifts discovered, "missed" markers).

Content-volume math (my estimate): N NPCs x (levels with events, typically 3-5) x (one scene each, roughly 1-3 minutes of dialogue + a camera setup) + a gift preference list per NPC + idle/ambient lines. At 10 NPCs x 4 events = 40 scenes, which is a heavy solo-dev workload (writing, staging, VO or text-only). Ways to cut: (1) fewer, deeper NPCs (Persona confidants are a defined small set); (2) text-only events with shared camera templates; (3) make the reward the main motivator (Persona-style gameplay perks, Genshin-style economic perks) so scenes feel purposeful; (4) fixed "romance optional" variants only for a few NPCs (Stardew candidates are separate content on top of base friendship).

Activity ideas:
1. **Gift/likes discovery** (Stardew, Palia weekly wants): cheap; reuses item table + collection log; risk: wiki-lookup fatigue, so hint through dialogue.
2. **Heart-event scenes with branching** (Stardew): medium-expensive (writing, staging); reuses dialogue/quest data; risk: missable content frustrates (Stardew's can be permanently missed), so add a catch-up replay.
3. **Calendar/time-slot scarcity** (Persona): cheap in code, powerful for "always something to do" because of choice; risk: stressful for some players, so keep optional/soft.
4. **Companion-as-expedition-crew**: relationship level also boosts the expedition stat tables (my idea; ties Q1 and Q2). Cheap; reuses both engines.
5. **Villager requests -> town level** (DQB2, Palia friendship quests): cheap-medium.
6. **Support-conversation unlocks from co-operating in combat** (Fire Emblem): cheap if companions already fight beside the player; reuses the stat table.

### Gaps
- No sourced info on Xenoblade or Genshin character companion-story volumes, Rune Factory affection mechanics, Fantasy Life or Fire Emblem total conversation counts.
- Persona: number of links, per-day time-slot counts and Stardew's total candidate count were not given by the fetched pages.
- Palia gift point values and daily limits were not on the fetched page.
- No sourced writing-time or word-count estimates; the content-volume math is mine.

## Q3. What player-created-content options are realistic for a solo dev (and which cost moderation/support)?

### Takeaway
The evidence I found is thin: Super Mario Maker 2 shows creator-tool games hit hard limits on uploads (32 then 64 slots) and Dreams shows a creation-centric game ending live support after about three years because the community was too small to sustain it. For a solo dev, local-only creation (screenshots, outfit presets, saved designs, mod files read from a folder) avoids moderation entirely; anything uploaded to shared servers adds moderation and hosting costs.

### Cited Findings
- Super Mario Maker 2 launched with a 32-course upload limit, raised to 64 about a month later; a Nintendo notification said it would be raised again (later reported as 100). Over two million courses had been uploaded when the first increase happened. The fetched article does not state why the cap existed. [Shacknews](https://www.shacknews.com/article/113044/super-mario-maker-2-now-lets-players-upload-64-levels); the 100-course increase is from the [Nintendo Life headline](https://www.nintendolife.com/news/2020/01/nintendo_will_now_let_you_upload_100_courses_in_super_mario_maker_2) (I did not open the article).
- Dreams (Media Molecule): after 1 September 2023 no more updates or in-game events; the game stays online and players can keep creating; cancelled features include PS5 version, PSVR2 support, online multiplayer and 3D printing; the article argues the game never built a large enough player base to sustain support. [Push Square](https://www.pushsquare.com/news/2023/04/media-molecule-to-cease-live-service-for-dreams-now-working-on-a-new-project)
- Genshin teapot visits: players can visit other players' realms, buy from their Tubby vendors and earn battle-pass points; this is a limited social/community layer on top of player-made housing layouts. [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/)

### Inferences
Options ranked by solo-dev burden (all my estimates; none sourced):
1. **Local-only creation (cheapest, no moderation)**: photo mode with filters, outfit/dye presets, house layouts saved to local files, custom paint colors. Cost: cheap; reuses collection log (photo/outfit entries) and housing data. Risk: low; the only cost is export code and save-file versioning.
2. **Shareable codes / files** (player pastes a code or sends a file): layout or outfit as a compact string. Cost: cheap-medium. Moderation: none on your side because you host nothing (players share on their own Discord etc.), but you must validate imported data against crashes/exploits.
3. **Mod-friendly data folders** (Godot: load .pck/JSON from a user folder; Steam Workshop for hosting): cost medium for a stable, versioned data schema; moderation largely delegated to Steam's tools but you still handle reports and breakage when patches change data. Dependent on how data-driven your game already is (items, quests, dialogue as Resources/JSON makes this nearly free).
4. **In-game level/mission editor with online upload** (Mario Maker, Dreams): expensive (editor UI, validation/"clear check", servers, moderation, takedowns, abuse reports, ongoing support). The examples above show capped slots and the risk of a small community not sustaining the system. I would not recommend it for a solo dev.
5. **Asynchronous community goals** (donate items to a shared tracker with a community-wide meter): needs a server for true global totals; the solo-dev alternative is a fake/local "town project" that fills from the player's own contributions.

Engines reused across ideas: collection log, relationship/gift table (cosmetic gifts), quest/dialogue data (for user-made missions as data files), job queue (for community-project construction timers).

### Gaps
- I did not find sourced details about Steam Workshop moderation duties, Mario Maker 2's moderation system, Dreams' curation/moderation staffing costs, or Godot-specific mod loading; search results for the Dreams query included "live curation" headlines (KitGuru) but I did not open them.
- Spectator/event systems and community/cooperative projects were not researched with sources in this pass.
- No sourced cost figures for hosting or moderation.
- The Nintendo Life 100-course claim rests on a headline only; verify before citing.


---

## NOTES FILE: variety_pacing_principles_activity_map.md

# Variety, pacing and the "always something to do" feel: principles, failure modes and an activity-map framework

Method note: about 30 tool calls. Pages were fetched and summarised by a fetch tool; where it said a page did NOT contain something, that is recorded as a gap. Background (not redone) comes from the local reports "MMORPG systems and feature ideas.md" (cited as [Local: MMORPG report], sections E6-E10, E16, F2, F6 and "Shared frameworks") and "Elaborate crafting system bones.md". Items marked Inference are mine, not sourced.

## What principles make players feel there is always something worth doing without feeling overwhelmed?

### Takeaway
Across the sources, the "always something to do" feel comes from (a) many parallel goals with different time horizons, (b) a surface (board, log, map landmark) that points at the next thing so the player never has to hunt for it, and (c) hiding most options until they are relevant (terrain occlusion in BotW, a short 7-item daily list in Wuthering Waves, a 3-quest Una's list). Motivation research says the underlying drivers are autonomy, competence and relatedness, so the lists should offer choice, not a forced sequence.

### Cited Findings
- BotW "triangle rule": Hyrule's terrain is mostly triangles (hills, peaks, cones); the player's eye follows the peak, so points of interest sit at the tip, and triangles hide what is behind them so players "are rarely overwhelmed by a massive field of things to do." — [GMTK, How Nintendo Solved Zelda's Open World Problem](https://gmtk.substack.com/p/how-nintendo-solved-zeldas-open-world)
- Same article: early "points and lines" design (towers as waypoints, events along routes) felt like "an invisible, but obvious guide rope"; heatmaps showed about 80% of players followed the route and 20% wandered. The replacement was landmarks as lures (lit shrines, campfire smoke, skull rocks at enemy camps, a giant horse statue at stables), and approaching one landmark reveals two or three more. Usually only one or two Sheikah towers are visible at once, while dozens of smaller landmarks nearby could be "completely overwhelming" if not hidden by terrain. No numeric density targets are given. — [GMTK](https://gmtk.substack.com/p/how-nintendo-solved-zeldas-open-world)
- Assassin's Creed Shadows creative director Jonathan Dumont said the open world is "leaner, with less clutter" than previous games and POIs will not be spaced "every 50 meters"; travel gets longer through "more open, natural landscaping" with more to do once you arrive. No POI count given. — [GamingBolt](https://gamingbolt.com/assassins-creed-shadows-will-not-have-a-point-of-interest-every-50-meters/amp)
- Guild Wars 2 Wizard's Vault: daily, weekly and seasonal "special" objectives across PvE, WvW and PvP (player can pick one, two or all three categories), earning astral acclaim spent on a rotating shop; stated aim is to "help you find things to do in Guild Wars 2 and then reward you for doing those things." It replaces daily login rewards and generic Daily achievements; no premium tier; cosmetics leaving the shop move to a costlier legacy tab so they "don't go away at the end of a season." — [Guild Wars 2 news](https://www.guildwars2.com/news/discover-the-wonders-within-the-wizards-vault-in-guild-wars-2-secrets-of-the-obscure)
- FFXIV Challenge Log: unlocked at level 15; 14 category groups (Battles, PvP, FATE, Levequests, Crafting & Gathering, Treasure Hunt, Allied Society, Grand Company, Retainer Ventures, Gold Saucer, Field Operations, Deep Dungeons, Other, Overall Completion); many challenges tiered I/II/III; weekly reset Tuesday 8:00 GMT; Overall Completion has five tiers at 5/10/15/20/30 unique challenges; individual challenges give roughly 1,000-4,000 gil, with category-specific currencies; weekly caps listed as 95,000 Gold Saucer Points and 93,000 gil. — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log)
- Lost Ark Una's Tasks: unlock at level 50; 3 dailies per character (reset 11:00 server time) plus up to 3 weeklies (Thursday reset); Roster Mission track of 70 points pooled across all characters grants Una's Tokens, so alts speed up completion but do not add tokens; reputation tracks shared across roster; daily instant-complete costs 25 blue diamonds or is free once done manually on any roster character. — [Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks)
- WoW Delves: 10-15 minutes on average, solo or up to four players, any class mix, NPC companion (Brann) with a talent tree whose level is shared across the Warband, 11 tiers (completing one unlocks the next for the Warband), and from Season 1 they feed the Great Vault. — [Blizzard](https://news.blizzard.com/en-us/article/24104270)
- Monster Hunter Wilds quest types: mandatory Assignments (story, unlock other types), repeatable Optional Quests ("None can be missed"), generated Investigations with enhanced rewards, rotating Event Quests, Arena Counter Quests (preset loadout, speed ranking), and always-active Limited Bounties grouped into Monsters/Hunting Time/Fishing/Endemic Life that normally rotate weekly. — [Monster Hunter Wiki](https://monsterhunterwiki.org/wiki/MHWilds/Quests)
- Self-Determination Theory in games (Ryan, Rigby, Przybylski 2006): enjoyment and wish to keep playing track felt autonomy, competence and relatedness; competence was the strongest predictor of choosing to keep playing; in an online-game community sample (n=730) all three each predicted enjoyment and intended future play independently of Yee's motivation categories; limits: lab settings, new measures, modest reliability on some scales, no long-term or addiction outcomes. — [Rochester copy of the paper](https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf)
- Design reading of SDT: offer real choices rather than false ones, make progression reflect skill not elapsed time, and be cautious with engagement mechanics that feel rewarding without satisfying a real need. — [Game Developer, Why do we really play?](https://www.gamedeveloper.com/design/why-do-we-really-play-)
- Bartle (1996): Achievers, Explorers, Socializers, Killers on two axes (acting vs interacting, players vs world). Criticisms: binary-question test format; Yee prefers components over categories; a factor analysis of about 7,000 MMO players found no Explorer factor; Radoff proposed immersion/cooperation/achievement/competition. — [Wikipedia, Bartle taxonomy](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- Flow needs clear goals, immediate feedback and challenge-skill balance; games hold players near the edge of their competence; deliberately imbalanced challenge is possible (horror above skill, "relaxation" games well below it). — [Wikipedia, Flow](https://en.wikipedia.org/wiki/Flow_(psychology))
- Kaplan's WoW GDC talk (via local report): aimed for 600 quests, shipped about 2,600 because an empty quest log felt broken; a clear tracker with markers reduces log-checking. — [Local: MMORPG report, E7](file:///home/claude/reports/MMORPG%20systems%20and%20feature%20ideas.md), citing [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Exploration checklists with a clear end (GW2 map completion, FFXIV Sightseeing Log, ESO skyshards) are cheap low-pressure goals; GW2 had to force revisits when waypoints were added to old zones. — [Local: MMORPG report, E6](file:///home/claude/reports/MMORPG%20systems%20and%20feature%20ideas.md), citing [GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)

### Inferences
- The shared pattern is "many entry points, few visible at a time": BotW hides landmarks behind terrain, Wuthering Waves shows 7 dailies, Una's shows 3, Challenge Log groups 14 categories behind a menu. Visibility should be rationed by context (location, level, time of day), not by deleting content.
- A board works best when it is a menu of what the player was already able to do (Wizard's Vault "find things to do" framing; FFXIV log rewards activities that already exist). It points at content rather than being content.
- SDT implies each board entry should be satisfiable several ways (autonomy), show a visible skill/progress gain (competence), and have an optional shared-world hook such as NPC contributors (relatedness). For a solo game, relatedness can be NPC relationships.
- Bartle types are contested, so use them only as a quick checklist that the map contains achievement, exploration, social and challenge options; do not treat them as validated segments.

### Gaps
- "Rule of three" and "wiggle" principles for open-world POI placement: not found in any search result or fetched page; the GDC 360 level-design result was not opened. Treat as unverified.
- Ubisoft-tower criticism sources (USgamer, Substack posts) appeared in search but were not fetched; no first-hand developer statement about the towers' purpose beyond the GMTK summary.
- Xenoblade quest/affinity charts, GW2 achievement panels, Genshin Adventurer's Handbook, and WoW Renown: searches returned only link lists or unrelated pages; no page was confirmed. Genshin handbook content is unsourced here.
- Blue Protocol / Star Resonance dailies: search returned guide-site links only; none fetched, so no claims made.

## How should short vs long and intense vs chill activities be balanced?

### Takeaway
Documented games run several time horizons at once: minutes (Delves, dailies), weekly boards (Challenge Log, Una's weeklies), seasonal ladders (Wizard's Vault specials, Delve tiers), and permanent collections. Intensity variety is mostly delivered by separate activity types (Gold Saucer, crafting, Island Sanctuary-type chill content, optional quests) rather than a dial inside one loop. No source gave a numeric short/long ratio.

### Cited Findings
- Delves are explicitly pitched at players with limited time (10-15 minutes), solo-capable, with 11 tiers as the long ladder. — [Blizzard](https://news.blizzard.com/en-us/article/24104270)
- Challenge Log spans combat, PvP, crafting, gathering, retainer ventures, Gold Saucer and island content in one weekly list, i.e. high- and low-intensity activities share one board. — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log)
- Monster Hunter Wilds separates mandatory Assignments, repeatable Optional Quests, generated Investigations, rotating Events and always-active Bounties: story (long), repeatable (short), rotating (medium). — [Monster Hunter Wiki](https://monsterhunterwiki.org/wiki/MHWilds/Quests)
- Genshin Patch 1.1 resin changes: weekly battle-pass challenge cost cut from 1600 to 1200 Original Resin; resin cap raised 120 to 160; reasoning was that a 60-resin boss chest against a 120 cap, with regen at 1 per eight minutes and most activities under five minutes, let committed players burn their stock quickly then wait hours. Casual players were happier; committed players said the 40 extra resin only buys "two more domains or one extra boss a day." — [PC Gamer](https://www.pcgamer.com/genshin-impact-resin-patch-changes)
- Wuthering Waves: Waveplate stamina regens 1 per 6 minutes, stores 240, then overflows into Waveplate Crystals (1 per 12 minutes, cap 480); 7 semi-randomised daily Activities worth 10 or 20 points each; 100 points unlocks all daily rewards (including 60 Astrites). — [Prydwen](https://www.prydwen.gg/wuthering-waves/guides/game-systems)
- Rested bonus (WoW): accrues while offline up to 150% of a level; 5% per 8 hours in an inn or capital (about 10 days to full), 1.25% per 8 hours elsewhere (about 40 days). — [Icy Veins](https://icy-veins.com/wow/rested-xp-a-detailed-overview)
- Flow: relaxation-oriented games deliberately set challenge well below skill, high-tension games above it. — [Wikipedia, Flow](https://en.wikipedia.org/wiki/Flow_(psychology))

### Inferences
- Stamina with overflow storage (Waveplate to Crystals) and rested bars are both "save it for later" mechanics that convert absence into a bounded, lump-sum bonus; they let short sessions feel valuable without punishing gaps.
- A stamina cap should be sized so one normal session spends most of it (the Genshin 1.1 lesson: cap vs. most expensive sink matters more than regen speed).
- Balance by tagging every activity with intensity (chill / medium / intense) and duration (2 min / 15 min / 60 min) and checking the board always offers at least one of each combination; this is a design check, not a sourced ratio.

### Gaps
- No source provided an optimal ratio of short to long or intense to chill content.
- Genshin chill activities (fishing, gardening) and Honkai: Star Rail non-combat modes were not researched.
- FFXIV Hunt board mechanics: only covered via the local report (E9); not re-verified.

## What are the documented failure modes (checklist fatigue, padding, icon clutter) and fixes?

### Takeaway
The recurring failures are FOMO-driven chores, too many separate lists, hard weekly caps that make progress feel capped, and gating progression behind dailies. Documented fixes: fewer lists, lower thresholds, optional/"any activity counts" dailies, hard stops, pooled roster progress, soft or non-expiring rewards.

### Cited Findings
- Frommel and Mandryk (2022), survey of 178 players: engagement rewards such as daily quests are experienced both as motivating/enjoyable and as FOMO, obligation or chore; some players called them dark patterns. No effect sizes reported on the page. — [UniversityXP summary of the CHI PLAY paper](https://www.universityxp.com/research/2024/2/24/daily-quests-or-daily-pests-the-benefits-and-pitfalls-of-engagement-rewards-in-games) (abstract-level summary only)
- MassivelyOP writers' proposed fixes: keep dailies optional; add hard stops; never gate exclusive rewards, story or endgame viability behind them; reward any activity rather than specific tasks; small bonuses not major ones; drop consecutive-login streak requirements ("Stop making your game an overt checklist and chore"); GW2-style optional dailies praised; Albion Online praised for rewarding any task chosen. These are columnists' opinions. — [MassivelyOP, Massively Overthinking: MMO dailies (2019)](https://massivelyop.com/2019/10/31/massively-overthinking-the-problem-with-mmo-dailies/)
- Honkai: Star Rail 1.6 cut Daily Training: removed the Nameless Honor daily list so the Interastral Guide is the only daily list; daily target now 500 points; login gives 100 points; one synthesis or one assignment dispatch each gives 100; Daily Mission gives 200 (author finished in about five minutes); added a weekly Trailblaze EXP reward per 100 Trailblaze Power used (up to 1,400) so work can be spread. The only official line was to "ease the completion difficulty"; the reasoning about daunting two-list return is the article author's. — [Siliconera](https://www.siliconera.com/how-much-has-daily-training-improved-in-honkai-star-rail-version-1-6/)
- Wizard's Vault replaced daily login rewards and generic Daily achievements, and moved expiring cosmetics to a legacy tab to reduce timed-reward pressure. — [Guild Wars 2 news](https://www.guildwars2.com/news/discover-the-wonders-within-the-wizards-vault-in-guild-wars-2-secrets-of-the-obscure)
- Una's Tasks: roster-wide pooled points and shared reputation, instant-complete once a task has been done manually on any character, are the built-in workload relievers; a paid instant-complete exists. The source does not call it a chore burden itself. — [Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks)
- Weekly gates: WoW's Great Vault (pick one, others vanish) and weekly-capped crests draw "progress feels capped" complaints (source also sells boosting); a busy-adult analysis proposes catch-up in about five minutes and a satisfying core loop without seasonal goals. — [Local: MMORPG report, F2](file:///home/claude/reports/MMORPG%20systems%20and%20feature%20ideas.md), citing [AllClash](https://www.allclash.com/wow-midnight-season-2s-gearing-treadmill-why-progress-feels-capped/)
- Compulsion loop: defined (Crowe, via Joseph Kim) as a "habitual, designed chain of activities that will be repeated to gain a neurochemical reward"; three phases (anticipation, action, reward); traced to Hopson (Bungie, 2001) and Skinner; the article is promotional about retention and offers little critique and no healthy alternative. Appointment mechanics (Game of War) cited as a retention tool. — [GameAnalytics](https://gameanalytics.com/blog/the-compulsion-loop-explained/)
- Design-ethics reading: be cautious with mechanics that reward without satisfying a real need. — [Game Developer, Why do we really play?](https://www.gamedeveloper.com/design/why-do-we-really-play-)
- Catch-up and returner support: FFXIV paired login campaigns with Duty Support; "Returner" status after 45+ days away. — [Local: MMORPG report, F6](file:///home/claude/reports/MMORPG%20systems%20and%20feature%20ideas.md)

### Inferences
- "Healthy loop" test (mine): the player can skip a day/week and lose nothing permanent; every reward is also reachable another way; the list is finishable in minutes; a hard stop exists.
- A solo game has no live-ops FOMO pressure to import. Prefer "available until done" content over calendar expiry; if rotation exists (shop, bounties), keep a permanent archive path as the Wizard's Vault legacy tab does.
- Too many currencies is a commonly named complaint but I found no fetched source quantifying it; limit currencies by making them task-family currencies convertible into one general "reputation" or "tokens" ladder (Una's Tokens, Challenge Log category currencies show both extremes).

### Gaps
- No fetched source on icon clutter / map-marker overload beyond the AC Shadows "leaner" statement and the GMTK landmark discussion.
- No primary developer postmortem on dailies fatigue; evidence is a columnist roundup and one survey abstract.
- "Too many currencies" criticism: not sourced.
- Phone/idle reward and "idle rewards" in gacha: not researched beyond rested XP and Waveplate overflow.

## What small set of shared engines can power the most activities? (activity-map framework)

### Takeaway
The local report already groups features into about six to seven reusable frameworks; this section reuses them and adds a layer map. The framework below is INFERENCE, not a documented industry model.

### Cited Findings
- Local report's existing grouping (also labelled inference there): world-entity framework, collection-log/currency framework, run/scenario framework, timer/idle framework, progress-container framework, modifier-stack stats, board/ladder framework. — [Local: MMORPG report, "Shared frameworks"](file:///home/claude/reports/MMORPG%20systems%20and%20feature%20ideas.md)
- Real-world evidence these overlap: Delves feed the Great Vault (run engine feeds a board) — [Blizzard](https://news.blizzard.com/en-us/article/24104270); Challenge Log pulls from battles, crafting, gathering and retainers into one board — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Challenge_Log); Una's Tokens pool across the roster into a ladder — [Icy Veins](https://www.icy-veins.com/lost-ark/guide-to-unas-tasks); Monster Hunter Investigations are generated quests with varied targets and conditions — [Monster Hunter Wiki](https://monsterhunterwiki.org/wiki/MHWilds/Quests).
- Delve-style unit costs: 10-15 minute run, companion, tier number, seasonal rotation (local report E10 calls it a data swap — inference there). — [Blizzard](https://news.blizzard.com/en-us/article/24104270)

### Inferences (proposed framework, clearly labelled)
**Layers** (what the player feels) mapped to **engines** (what the dev builds):

| Layer | Player feel / time | Example activity | Engine(s) |
|---|---|---|---|
| 1. Always-on core loop | seconds to 2 min, never gated | movement, combat, gathering as you travel | world-entity (nodes, enemies, landmarks) |
| 2. Short sessions | 5-15 min | mini-run (Delve-like), bounty, rare spawn, fishing spot | run framework, world-entity, board |
| 3. Medium goals | a session or a few | region collection, board tier, crafting commission | board/ladder, collection log, timer/job |
| 4. Long goals | many sessions | full collection, mastery trees, story arcs, high run tiers | collection log + progress container, run tiers |
| 5. Chill loops | low intensity, no fail state | gardening/cooking timers, photo/sightseeing log, companion time | timer/job, collection log, world-entity |
| 6. Social/optional | NPC relationship, community-style goals | NPC affinity ladder, pre-scripted "community" goals | board/ladder, collection log |

**Engines (five to keep scope solo-sized):**
1. Collection log: item/entry IDs, unlock flags, per-entry rewards, completion tiers (covers codex, fish, sights, cosmetics, recipes).
2. Quest/board framework: bounded task list, objective types, points/tier ladder, reset rules including a "no reset, available until done" mode.
3. Timer/job system: end-timestamps, caps, offline accrual (covers crafting, expeditions, gardening, rested-style bonus).
4. World-entity framework: typed rows with location, conditions (time/weather/prereq), trigger, reward, log entry.
5. Run framework: room/encounter templates, temporary power pool, tier number, optional companion.

**Design rules distilled from the sources (inference):**
- One board, many sources: let every engine emit "progress events" that the board counts (Delves to Vault; any task counts as in Albion/Wizard's Vault).
- Ration visibility: show 3-7 board entries at once, tagged by duration and intensity; hide the rest in a log.
- Keep dailies to one list with a low threshold and an on-return catch-up; prefer weekly or "until done" boards with soft caps; allow banking (stamina overflow, rested bar).
- Every reward obtainable at least two ways; no progression gated on a timed list.
- Map playtest check: from any location and any energy level, the player should see at least one 2-minute, one 15-minute and one chill option.

### Gaps
- No source describes an indie-scale activity map; the framework is untested and its engine count is my choice.
- Godot 4.7-specific implementation (Resources vs JSON, save format) was not researched here; see the crafting-bones report for the data-model discussion (not re-verified).
- Cost estimates per engine not derived here beyond local report notes.
