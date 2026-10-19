# Raw research notes for report 1: MMORPG systems and feature ideas

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-1-mmorpg-systems.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: architecture_and_world.md

# MMORPG architecture and world layout (for a solo dev new to code)

Scope note: ~20 tool calls. Well covered: WoW sharding/phasing/layering, GW2 megaserver, ESO megaservers, FFXIV server tiers, EVE single shard, OSRS tick, New World, Godot dedicated-server backend advice, indie scope warnings. Thin or missing: Albion, Black Desert, Lost Ark, Ultima Online, data-driven content pipelines, expansion layering, travel systems, official Godot docs (two fetches blocked). See Gaps.

## 1. What are the main structural layers every MMORPG has, and how do they depend on each other?

### Takeaway
Sources show the same stack repeatedly: a world/simulation layer (zones, instances, tick), a persistence layer (database holding state), a connection/front-door layer (proxies/entry points), and a social grouping layer (worlds, data centers, guilds, parties). Progression, economy and live-ops are not covered by a single source here; they are inferences below.

### Cited Findings
- EVE: public-facing "proxy blades" accept player connections; "SOL blades" run game nodes (about 90-100 blades, 2 nodes each; a node is a CPU-heavy server process pinned to one core); a database cluster (SQL Server) holds most game state. Stackless Python runs server and client logic. — [High Scalability: EVE Online Architecture](https://highscalability.com/eve-online-architecture/)
- EVE scale figures quoted (old page, may be outdated/incomplete): ~300K active users, up to 40K concurrent, ~250M transactions/day. — [High Scalability](https://highscalability.com/eve-online-architecture/)
- New World: clients connect to one of 4 "remote entry points" per world (the only public IPs); behind them, compute-unit "hubs" each cover two non-consecutive subdivisions of the world grid; DynamoDB stores game state (~800,000 writes every 30 seconds); about 2,500 players per world; game state processed ~30x/sec vs ~5x/sec for a "traditional MMO" (Amazon's own claim). — [AWS Game Tech blog](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)
- New World: temporary "session" adventure content draws from a separate shared pool of hubs and returns them to the pool when a quest ends. — [AWS Game Tech blog](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)
- OSRS: the "game tick" (server cycle) is ~0.6 s; every action needing server processing is governed by it; client-only actions (menus, tabs) run on a separate 20 ms rate; walking = 1 square/tick, running = 2; stat boosts decay 1 level per 100 ticks. Busy worlds can have slightly longer ticks (e.g. ~0.616 s). — [OSRS Wiki: Game tick](https://oldschool.runescape.wiki/w/Game_tick)
- Godot backend advice: keep network identity (peer ID) separate from account identity; durable progression belongs in a backend, not the match process; use versioned documents for compact player state; big world snapshots in blob storage with metadata in a DB; pick checkpoint frequency from tolerable rollback window. — [Supercraft: Godot 4 dedicated server backend guide](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/) (vendor blog selling a hosting product; treat as opinion)

### Inferences
- Dependency order: account/character data (database) is the foundation; world simulation reads/writes it; economy (items, currency) is just rows in that database plus rules; social (guilds, parties) groups characters; progression (levels, gear, collections) is data attached to a character; live-ops (patches, events) is changing the rules and content data without wiping the database. If character data is wrong or unversioned, everything above breaks.
- A fixed server "tick" (OSRS) is a simple way to make all actions deterministic and cheap to simulate; it fits a small team.

### Gaps
- No source found laying out economy/live-ops layers explicitly; no primary dev talk fetched (GDC Vault not accessed).

## 2. Zones, instancing, phasing, sharding: how they work and the trade-offs

### Takeaway
Big games solve crowding by making copies of space (shards/instances/channels) and solve story pacing by showing different versions of the same space (phasing). Single-shard (EVE) is the exception and needs heavy hardware.

### Cited Findings
- WoW definitions: Sharding = when an outdoor area is crowded the game creates a copy (a "shard") and sends new players there; each shard has its own NPCs/rare spawns/herbs; party members in the leader's zone move to the leader's shard. Phasing = world appearance changes by story progress (e.g. Wrathgate area); players in different phases cannot see each other; Party Sync shares the leader's phase. Layering = like sharding but realm-wide across all zones (used at WoW Classic launch, then removed). Cross-realm zones (CRZ) work in reverse: merge players of several realms into one zone when population is low. — [Warcraft Wiki: Sharding (term)](https://warcraft.wiki.gg/wiki/Sharding_(term))
- GW2 megaserver: players in a region share "map instances"; the game creates new copies as maps fill; placement uses heuristics (party, guild, language, home world); you can join a party member's instance, with a queue if full (Map Queue Beta, April 2023); rollout completed April 21, 2014; replaced the older Overflow mechanic. — [GW2 Wiki: Megaserver](https://wiki.guildwars2.com/wiki/Megaserver)
- GW2 motivation: ArenaNet aimed to populate quieter zones. — [PC Gamer](https://www.pcgamer.com/au/guild-wars-2-moving-to-megaserver-system-arenanet-aim-to-populate-quieter-zones) (title/snippet only; not fetched)
- ESO: megaservers are separated by platform and region, characters cannot move between them; zones/dungeons split into shards/channels; you cannot manually pick a shard; you can travel to a group leader's shard; quest-driven phasing can leave groupmates in different phases, and completed phases usually cannot be re-entered; different megaservers can run different game versions. — [UESP: Online:Megaservers](https://pt.uesp.net/wiki/Online:Megaservers)
- FFXIV: three tiers — physical data centers (Japan, NA, EU, Oceania), logical data centers (1-4 per physical; handle matchmaking, party recruitment, cross-world linkshells, PvP teams), and worlds (5-11 per logical DC; home world hosts Free Company, linkshells, retainers, housing). Data Center Travel lets a character use another logical DC. — [Console Games Wiki: Data Center](https://consolegameswiki.com/wiki/Data_Center)
- EVE: one cluster for the whole universe (no player-splitting shards); some blades dedicated to busy systems (Jita, Motsu, Saila). — [High Scalability](https://highscalability.com/eve-online-architecture/)
- WoW layering has social downsides noted in a German outlet headline (new content not released while layering active) — [mein-mmo.de](https://mein-mmo.de/wow-classic-layering-kein-neuer-content/) (headline only, unverified)

### Inferences
- Trade-offs: sharding/megaservers = fewer empty zones, cost is you cannot see everyone, and grouping needs a "join friend's copy" feature. Phasing = cheap storytelling, cost is players split across versions and cannot help each other (ESO example). Single shard = shared economy/politics, cost is hardware and engineering.
- For a solo dev: an "instance" is just a separate copy of a scene running with its own list of players. A game with a few hub/zone scenes plus instanced dungeons maps onto this directly. Phasing can be a per-player flag choosing which version of a scene's objects to load, which is cheap in a single-player or small-co-op setting.

### Gaps
- Albion Online, Black Desert, Lost Ark, Ultima Online structure not obtained (Albion search returned only marketing/forum pages; UO search returned lore pages). I did not verify claims about them, so none are stated.

## 3. How is content layered so features can be added later (data-driven design, pipelines)?

### Takeaway
Little direct sourcing found. Only supporting evidence is that live games keep distinct versions/regions and change content through patches; the data-driven approach itself is unsourced here.

### Cited Findings
- ESO megaservers can run different game versions because maintenance schedules differ — [UESP](https://pt.uesp.net/wiki/Online:Megaservers)
- New World scaled from test servers to 500+ in production "without code changes" (per AWS) — [AWS Game Tech blog](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)
- Godot guidance: versioned documents for player state so schema can change — [Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)

### Inferences
- (General design knowledge, not from fetched sources) Put items, quests, zones, skills, enemies in data files/resources (Godot `Resource` .tres/JSON) keyed by stable IDs; saves store only IDs and numbers, never copies of definitions. Add a `version` number to saves with migration steps. Expansions then become new data plus new zones layered on the same systems. Phasing is a clean way to retire old content states without deleting them.

### Gaps
- No fetched source on expansion/patch layering history (WoW expansions, FFXIV patch cadence) or content pipelines. Needs a follow-up search.

## 4. What decisions lock you in early?

### Takeaway
From sources plus inference: where authority lives (server vs client), identity (peer ID vs account ID), and save format/versioning.

### Cited Findings
- Run an authoritative headless server process rather than listen-server/P2P; this limits what modified clients can decide but "does not make a game cheat-proof by itself"; branch code with `OS.has_feature("dedicated_server")`. — [Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)
- Separate network identity from account identity; never ship server credentials in the client. — [Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)
- ESO: characters cannot move between megaservers; Crown Store purchases stay on the megaserver where bought — an example of data partitioning that is hard to undo. — [UESP](https://pt.uesp.net/wiki/Online:Megaservers)
- WoW Classic layering was introduced at launch then removed, showing population-handling choices get revisited. — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Sharding_(term))

### Inferences
- Single-player-first then adding multiplayer typically forces rewriting anything that trusts the player (stats, loot rolls, damage). Cheapest hedge: keep all game rules in code that does not touch rendering/input, and have the player "ask" for actions (move, attack, use item) that a rules layer approves, even in single-player. That makes later server-authority a relocation, not a rewrite. (Inference; no source tested this.)
- Save by IDs + version number; keep account data separate from character data from world data.

### Gaps
- No postmortem found specifically describing single-player to multiplayer rebuilds.

## 5. Cheap vs expensive routes for a solo dev

### Takeaway
Sources warn firmly that MMO scope kills solo projects; recommended path is finish a small vertical slice. Godot supports dedicated servers, so co-op/small-server is technically feasible, but operation (hosting, backend, security) is the cost.

### Cited Findings
- Solo/indie MMO advice: the main obstacle is unmanageable scope; build a vertical slice, write a design doc, prioritize ruthlessly, use existing assets, finish a small game first. — [Wayline: Don't build an MMO](https://www.wayline.io/blog/dont-build-an-mmo-scaling-indie-game-project) (opinion blog, no data)
- Godot: one project for client and server; export Linux dedicated-server build or run `--headless`; default transport ENet over UDP (example port 7777); `MAX_CLIENTS` is a server setting; tick rate and replication load are game-specific and should be measured; self-managed hosting (Docker, Agones) means you must operate and capacity-plan it. — [Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)
- Godot docs meta description: running a dedicated server without GPU/display needs a headless display server and driver (text truncated) — [Godot docs: Exporting for dedicated servers](https://docs.godotengine.org/pt_BR/stable/tutorials/export/exporting_for_dedicated_servers.html)
- OSRS-style tick (0.6 s) demonstrates a low-update-rate model; New World cites 30 Hz as heavier than the traditional ~5 Hz MMO norm. — [OSRS Wiki](https://oldschool.runescape.wiki/w/Game_tick); [AWS](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)

### Inferences (labelled, not sourced)
- Cost ladder, cheapest first: (1) single-player with MMO-style systems (levels, gear, collections, hubs, fast travel, a fake "town population" of NPCs); (2) drop-in co-op 2-4 players, host-as-server via Godot ENet; (3) small dedicated-server world with accounts and database (tens of players, instances per dungeon); (4) full persistent MMO (matchmaking, sharding, live ops, anti-cheat, moderation) — not realistic solo.
- Cheap in Godot: RPC/replication basics, host-based co-op, tick-based simple rules. Expensive: authoritative combat feel (lag), account system, database, security, moderation, hosting uptime, patching without breaking saves.
- A low tick rate (OSRS style) lowers server and netcode cost a lot.

### Gaps
- Official Godot docs (high_level_multiplayer, dedicated server export) blocked by permission prompts; MultiplayerSpawner/Synchronizer, WebSocket/WebRTC, and Godot 4.7-specific changes unverified. Capacity numbers (players per Godot server) not found.

## 6. Hubs, regions, travel systems (waypoints, mounts, flight)

### Takeaway
Not researched adequately.

### Cited Findings
- GW2 wiki references a "Taxi" talk page and map queue features, but nothing on waypoints was fetched. 
- New World's server grid divides a world into subdivisions handled by hubs (server-side zoning, invisible to players). — [AWS](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)
- OSRS movement is tick-based (walk 1, run 2 squares/tick; balloon transport 5 ticks). — [OSRS Wiki](https://oldschool.runescape.wiki/w/Game_tick)

### Inferences
- Design pattern (unsourced): hubs (cities) connect to regions via a fast-travel network that doubles as a loading/streaming boundary; mounts/flight raise traversal speed and require more aggressive scene streaming.

### Gaps
- No sources for WoW flight paths, GW2 waypoints, Lost Ark/Black Desert travel, or Ultima Online world layout. Needs follow-up.

## Source list
- https://warcraft.wiki.gg/wiki/Sharding_(term)
- https://wiki.guildwars2.com/wiki/Megaserver
- https://highscalability.com/eve-online-architecture/
- https://oldschool.runescape.wiki/w/Game_tick
- https://consolegameswiki.com/wiki/Data_Center
- https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world
- https://pt.uesp.net/wiki/Online:Megaservers
- https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/
- https://www.wayline.io/blog/dont-build-an-mmo-scaling-indie-game-project
- https://docs.godotengine.org/pt_BR/stable/tutorials/export/exporting_for_dedicated_servers.html (only meta description read)


---

## NOTES FILE: economy_crafting_life_skills.md

# Economy, Crafting, Gathering and Life-Skill Systems in Large MMORPGs

Scope note: ~20 tool calls were used. Fetched pages were read as data only; no links were clicked on pages and no instructions in page content were followed. Two later fetches (GW2 Trading Post wiki, WoW Token wiki) were blocked by a permission timeout, so GW2 market tax rates, WoW Token details, anti-bot/anti-RMT specifics, EVE industry specifics, RuneScape skill-system details, FFXIV crafting-rotation details, and solo-dev reference games (Stardew etc.) are NOT sourced here. They are listed under Gaps. Anything under "Inferences" is my reasoning or general design knowledge, not a verified citation.

## 1. What are the distinct crafting/profession/gathering models and how do they differ (skill-tree, recipe discovery, node-based, worker-based, passive)?

### Takeaway
There are at least six distinct models: (a) quality-skill crafting with specialization knowledge and player commission orders (WoW Dragonflight), (b) hidden-recipe discovery/gamble crafting (GW2 Mystic Forge), (c) return-rate/focus refining chains with city bonuses (Albion), (d) worker-based passive production on connected nodes (Black Desert), (e) community-contribution crafting toward a shared server goal (FFXIV Ishgard Restoration), and (f) item-as-currency crafting-by-use (Path of Exile orbs). They differ mainly in where the "decision" lives: in the crafter's skill stats, in player discovery, in logistics/geography, or in the shared community.

### Cited Findings

**WoW Dragonflight (quality + specialization + orders)**
- Crafted equipment has five quality tiers; many consumables and gathered items have three. Quality is separate from rarity; for gear it mainly shifts item level slightly per tier, for consumables it usually strengthens the effect — [Blizzard: Dragonflight, Making It with Professions](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)
- Final Crafting Skill is compared with Recipe Difficulty; skill at or above difficulty gives max quality. Skill comes from base skill, reagent quality, finishing reagents, gear, consumables and specialization, with small random variation — same Blizzard source
- Specialization: after reaching enough skill, crafters/gatherers earn "specialization knowledge" via activities and spend it to permanently improve areas of the profession — same source (the article does not describe an explicit tree layout)
- Crafting Orders: players post orders for nearly any Dragon Isles recipe through an AH-style interface; orders can be public, guild, or personal; requester sets a commission and pays a small posting fee; crafter fills missing reagents; item is mailed. Optional Reagents let the requester specify secondary stats — same source
- Recrafting: add/remove/swap Optional Reagents on crafted gear, needs the original item, some tradeable reagents and "Artisan's Mettle"; replaced optional reagents are destroyed; quality can be raised if skill is now higher — same source
- Proc-style crafting stats: Inspiration (bonus skill chance), Resourcefulness (reagent-saving chance), Multicraft (extra items on stackables), Crafting Speed — same source

**GW2 Mystic Forge (discovery/gamble crafting)**
- All Mystic Forge recipes are unlocked automatically but not listed in-game; players must find and test combinations themselves ("left for the players to discover") — [GW2 Wiki: Mystic Forge](https://wiki.guildwars2.com/wiki/Mystic_Forge)
- Four same-rarity equipment items combine into one item of equal or higher quality of the same type; output level is 3-12 above input average; roughly 20% chance of a higher-quality/tier result (tier upgrades only for Rare and below) — same source
- Four universal upgrades of the same rarity combine regardless of tier; ~20% chance of next tier; gemstone/medal outcomes roughly equal, doubloons ~5% — same source
- Material promotion uses dust piles, Philosopher's Stones, Mystic Crystals; Symbols/Charms: three of a kind plus a Philosopher's Stone yields a random symbol/charm; Gift recipes have a 33% chance to yield Mystic Clovers — same source
- Ascended prefix change replaces the item with a different attribute set; the old item, skin and upgrade components are destroyed, so players must extract components first — same source
- The wiki states several recipes are probabilistic and results often have less value than inputs, making the forge a gold/material sink; players nickname it the "Mystic Toilet" — same source

**Albion Online (return-rate refining + focus + city specialization)**
- Chain: gather raw (ore, wood, hide, fiber, rock) -> refine (bars, planks, leather, cloth, stone blocks) -> craft -> sell; refining's biggest lever is the resource return rate — [AlbionMarket.gg guide, 2026](https://albionmarket.gg/guides/crafting-and-refining-profit) (third-party guide; numbers are the guide's, not Sandbox Interactive's)
- Return rate formula RRR = bonus/(1+bonus): ~15.3% at base station, ~36.7% in the resource's bonus city, ~53.9% with bonus city plus Focus (the guide's stated ceiling) — same source
- Focus roughly doubles return rate where spent; leveling a craft T4->T8 reduces its focus cost; premium accounts listed at 10k focus/day (free amount not given) — same source
- Item value roughly doubles with every tier and enchant level, which raises station fees, repair and reroll costs; crafted quality adds item power and resale value and can be rerolled upward — same source
- Journals turn crafting fame into free resources via laborers; Transmutation buys a tier/enchant level instead of gathering it — same source (no numbers given)

**Black Desert Online (workers on connected nodes = passive production)**
- A worker can only gather from a node once the node, its subnode and the route from the worker's town are connected and invested; only one worker per node; materials go straight to storage — [Black Desert Foundry: Workers](https://www.blackdesertfoundry.com/workers/)
- Node tick = 10 minutes, crafting tick = 5 minutes; ticks = ceil(Workload / Work Speed); travel time = (Distance / Move Speed) x 2 — same source (the page contains an internal 41:59 vs 41:39 inconsistency)
- Workers have Work Speed, Move Speed, Stamina, Luck; each job costs 1 stamina; fed with cheap food (e.g., Grilled Bird Meat recommended for value); auto-feed triggers at stamina 3 from Family Inventory; bonus drops depend on Luck — same source
- Progression: max level 40; promotion tests at 10/20/30/40 take 8 hours with 90%/70%/50% success (General->Skilled->Professional->Artisan); promotion resets worker to level 1 and clears skills; up to 10 skills; rerolling skill costs 20% EXP — same source
- Each town allows 1 worker by default; more need lodging bought with Contribution Points — same source
- Money-for-time sink: "Complete Now" for worker crafting costs silver by remaining time (<=10 min = 10M, <=60 min = 60M, <=720 min = 380M, <=2160 min = 700M); cancelling a task does not refund consumed materials — same source
- Worker exchange prices: Skilled Lv1 100k silver; Professional Lv1 1M; Artisan Lv1 5M; Artisan Lv40 100M; Named Workers need 500 amity + 500k contract, are Professional grade and bound to one node — same source

**FFXIV Ishgard Restoration (community-goal crafting)**
- Server-wide progress: each server restores Ishgard at its own pace based on player contributions; a board shows progress — [Aywren: Restoring Ishgard, Patch 5.11](https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11)
- Crafters turn in specific collectable items (five tiers for levels 20/40/60/70/80); exceeding a collectability threshold earns more scrips; gatherers supply "Skybuilders'" materials (or buy via Market Board) — same source
- Turn-ins are unlimited but scrips accrue to a cap; scrips buy cosmetics, emotes, minions, a mount — same source
- When a server stockpile hits a set level a zone-wide crafting FATE ("Concerted Works") starts; the zone visibly changes afterward — same source (recurrence of ~8h is the author's belief)
- Cross-server visitors overloaded the Firmament during FATEs; developers blocked world visitors from entering — same source
- Author reports strong participation, especially from people who rarely crafted — same source (single-blogger opinion)

**Path of Exile (item-currency, "crafting by spending")**
- Each orb performs a concrete action on an item or character, so it is consumed rather than hoarded and is its own sink; devs set four barter-currency criteria: homogeneity, utility, scarcity, handleability — [GGG Dev Diary: Rethinking Gold as a Currency](https://pathofexile.com/forum/view-thread/55102)
- Costly actions like rerolling became orbs found in play or traded, instead of gold costs — same source

### Inferences
- Models differ on "what is scarce": WoW = specialization knowledge/skill and reagent quality; Albion = focus and geography (bonus cities); BDO = logistics (node connections) and time; GW2 = information (hidden recipes); FFXIV Restoration = collective effort; PoE = the currency items themselves.
- For a solo-dev game, the worker/passive model and the community-goal model both translate cleanly to "NPC townsfolk working nodes while you adventure" and "town rebuild meter filled by turn-ins", with no server needed (my reasoning, not sourced).
- The hidden-recipe discovery model is cheap to implement (a recipe lookup table) and pairs well with in-game hints/journals (my reasoning).

### Gaps
- Not covered by sources: RuneScape/OSRS skill system details (levels, XP curves, resource depletion, skill-gated content), EVE industry/manufacturing/blueprints/research, FFXIV crafting rotations/Delineations/gathering-node mechanics (Ishgard article covers only the restoration), WoW classic profession leveling.
- No verified details of GW2 crafting disciplines/refinement discovery system beyond the Mystic Forge.

## 2. What economy structures exist (AH, player shops, NPC vendors, bazaars, barter) and what are pros/cons?

### Takeaway
Observed structures: server-wide listing boards with taxes (FFXIV Market Board, WoW AH, Albion market), commission order boards (WoW Crafting Orders), direct trade windows (Diablo 4, PoE), NPC shops as the baseline/price-floor, and pure barter with item-currency (PoE). Taxes on listing boards double as sinks; no-gold barter shifts friction onto players but removes mandatory gold sinks.

### Cited Findings
- FFXIV Market Board: buyers pay listed price plus fixed 5%; sellers pay 0-5% tax depending on the city where their retainer is stationed (rates change daily; the three starting cities always 5%, others usually 3%); the page says these taxes help control inflation by removing Gil — [FFXIV Console Games Wiki: Market Board](https://ffxiv.consolegameswiki.com/wiki/Market_Board)
- FFXIV: listing is done through retainers (NPC proxies); each world has one shared market across cities; World Visit lets you buy from other servers but list only at home world; players use external uploaded price data (Universalis) — same source
- Albion (third-party guide): sales tax 8%, halved to 4% with premium; sell order adds 2.5% setup fee; instant-selling avoids it; station use fee ~ item value x 0.1125 x station fee rate — [AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)
- WoW Crafting Orders: AH-style interface with public/guild/personal orders, commission plus small posting fee — [Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)
- Diablo 4 (third-party guide, may be outdated; check Blizzard): Rare and Magic items tradable (rares without imprinted Aspects), gold transferable, crafting materials generally tradable; Legendaries and Uniques not tradable; seasonal currencies and cosmetics account-bound; trade is done by meeting in town, joining the same party, and using a trade window; confirmed trades cannot be reversed; Seasonal and Eternal realm economies are separated — [ExitLag: Diablo 4 Trading Guide](https://www.exitlag.com/blog/diablo-4-trading-guide/)
- PoE: no gold, no repair, currency orbs found in play or traded; not sold in the microtransaction store; items should not bind on equip so high-value gear can be traded; subjective, fluctuating orb values make barter feel fair — [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)
- GGG's stated downsides of gold: needs many mandatory sinks, "generally an unnecessary obligation"; easy to farm for resale (bots/farmers); ties wealth to time-per-minute (treadmill); shared price makes rip-offs obvious — same source
- OSRS: bots camped shops buying restocked stock, so Jagex raised chaos and death rune store prices (NPC-vendor pricing used as an anti-bot lever) — [OSRS Wiki: Economy](https://oldschool.runescape.wiki/w/Economy)

### Inferences
- Pros/cons (my synthesis from the above): Global AH = high liquidity, price transparency, easy RMT/bot funnel, needs server. Direct trade/barter = high friction, harder to bot-scale, discourages casual play. Commission orders = lets non-crafters get custom-spec items and gives crafters demand signal. NPC shops = price floor/ceiling and a faucet/sink control dial.
- For a solo/co-op game, NPC shops with dynamic prices (supply/demand per shop, restock timers) replicate market feel with zero server cost (my reasoning).

### Gaps
- GW2 Trading Post fee/tax numbers, WoW AH 5%/cut numbers, EVE market (broker fee, sales tax, skills-reduced), BDO Central Market (pre-orders, bidding) — not retrieved (fetch blocked or not attempted).
- Player-run shops (Albion player-owned markets, RuneScape player-owned shops, BDO Marketplace) not researched.

## 3. How do games control inflation (sinks, taxes, durability, repair costs, enhancement failure)?

### Takeaway
Layered control: transaction taxes, convenience/time-skip fees, consumables and item destruction (including probabilistic crafting), enhancement failure/destruction, player death, and in OSRS an automatic item sink that deletes items via player buy orders. Academic/design guidance: balance faucets and sinks toward net-zero, hide sinks inside gameplay, and when supply is high add attractive sinks instead of cutting income.

### Cited Findings
- OSRS gold faucets named: High Alchemy and PvP drops (major sources after 2011 changes), monster drops and skilling production — [OSRS Wiki: Economy](https://oldschool.runescape.wiki/w/Economy)
- OSRS gold sinks: shop purchases, banned accounts, abandoned drops, player-owned house construction, Barrows repairs, crystal bow/powered staff recharging, Sawmill fees, consumables, death; construction (sawmill, butler fees) called one of the largest — same source
- OSRS "Grand Exchange Tax & Item Sink": tax on most GE transactions; part funds a virtual coffer that periodically fills player buy orders, deleting those items; purpose was to "help address the rate at which the quantity of prestigious items in the game increases"; page notes item sinks are inflationary in effect while gold sinks are deflationary, so net effect unclear — same source (tax rate and coffer share not given)
- FFXIV: market board seller tax up to 5% plus buyer 5% described as inflation control — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Market_Board)
- BDO: money-for-time "Complete Now" fees (10M-700M silver by remaining time) act as a large silver sink — [Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)
- BDO enhancement: each failed attempt adds a "failstack" raising later success chance; failing lowers weapon/armor durability (accessories can be destroyed outright); gear cannot be enhanced below 20% durability; restore at the Forge or with a Memory Fragment; stacks can be built on cheap gear/alt characters and transferred; some community stack targets cited (e.g., +15 to Pri 20-26 stacks, Duo to Tri 42-56) as estimates, not verified data — [Inven Global: BDO enhancement stacks](https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing)
- GW2 Mystic Forge as lossy conversion/gold sink — [GW2 Wiki](https://wiki.guildwars2.com/wiki/Mystic_Forge)
- Albion: item value doubles per tier and enchant level, raising fees, repair and reroll costs — [AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)
- PoE removed repair, reduced flask purchasing, and stopped taxing currency on death; each orb use is its own sink — [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)
- EVE: monthly reports track faucets, destruction value, money supply/velocity, and price indices (CPI, Mineral Price Index +9% MoM in April 2026); April 2026 faucets fell, destruction rose due to two large battles, and mining and production values fell as battle activity rose (specific values are in downloadable data, not on page text) — [EVE Online: Monthly Economic Report, April 2026](https://www.eveonline.com/news/view/monthly-economic-report-april-2026)
- Design guidance (Lehdonvirta & Castronova, as summarized by one reader): faucets generate, sinks remove, crafting is a transformation that is both; rate sinks by efficacy, adjustability and user acceptance (the most effective are often least accepted); disguise sinks as gameplay (recycling, lottery trade-ins); heavy-handed fees feel punitive; target net-zero flow and track money supply per active user; if supply is too high, add expensive desirable sinks (cosmetics, mounts) instead of cutting income; mild inflation is healthier than deflation (hoarding); dual soft/hard currency allows price discrimination; planned obsolescence preserves demand for new gear — [Antoine Buteau: Virtual Economies summary](https://www.antoinebuteau.com/virtual-economies-book-summary/) (a reader's highlights, not the book itself)

### Inferences
- Note the OSRS point: gold sinks and item sinks are different instruments; a solo game with few tradable items mostly needs gold sinks plus item decay.
- Enhancement systems with pity (failstacks) convert a random sink into a skill-expressive "plan and save" system, but BDO shows the cost: complexity, alt-character stack tricks, and community-estimated opaque numbers (my interpretation).
- Single-player economies can use a simple money-supply tracker (total gold earned vs spent per hour) in dev telemetry, mirroring EVE's reports (my suggestion).

### Gaps
- No verified numbers on WoW repair costs/gold sinks, GW2 trading tax, EVE ISK sink breakdown (taxes, broker fees, NPC bounty proportion), BDO enhancement exact odds.
- No data on whether the OSRS item sink met its quotas.

## 4. Which are cheap for a solo dev and which require large server-side infrastructure?

### Takeaway
Everything that needs only local state is cheap: recipes/discovery tables, quality rolls, worker/idle production, durability, enhancement with pity, NPC price curves, community-goal meters (as a local town meter), item sinks and caps. Things needing authoritative servers: global AH/order boards, cross-player trading, anti-bot/anti-RMT, real-money tokens, economy telemetry and live tuning.

### Cited Findings
- BDO worker mechanics are pure formulas (ticks = ceil(workload/speed), travel time formula, EXP per job = minutes x 1.2 + 10) with no player interaction required — [Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)
- Ishgard Restoration needed server-level aggregation and had to block cross-world visitors due to population limits — [Aywren](https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11)
- Diablo 4 trade is player-to-player with irreversible trades and realm separation, i.e., a server-authoritative concern — [ExitLag guide](https://www.exitlag.com/blog/diablo-4-trading-guide/)
- GGG cites gold as a bot/farming magnet, which is why avoiding gold altogether is a design choice for anti-farm — [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)
- Castronova summary: markets form whenever people value things differently, so RMT cannot be prevented, only structured; offering exit paths (e.g., charity) lets leavers delete wealth — [Antoine Buteau](https://www.antoinebuteau.com/virtual-economies-book-summary/)

### Inferences (my reasoning, not sourced)
- Cheap (local): worker/idle production with offline catch-up (compute elapsed ticks on load, cap at N hours); BDO-style stamina via food items; recipe discovery log; quality tiers from skill vs difficulty (WoW formula is trivially portable); Albion-style return-rate/focus (a single formula with a regional bonus); durability + repair NPC; BDO-style failstack enhancement; mystic-forge-style 4-in-1 gamble that doubles as a sink; town-rebuild milestones (Ishgard-style) unlocked by cumulative turn-ins; NPC shops with demand-based prices and restock; "orders" board generated by NPCs (WoW crafting orders analog); capped weekly currencies enforced locally.
- Moderate: co-op trade windows (host-authoritative in Godot high-level multiplayer); small shared stash.
- Expensive: global AH, cross-session player markets, anti-cheat/bot detection, RMT enforcement, live economy monitoring (EVE-style reports).

### Gaps
- No sources on Godot-specific multiplayer cost, and no sourced solo-dev economy postmortems (e.g., Stardew Valley, Recettear, Potion Craft, Moonlighter, Atelier series) were retrieved.

## 5. Which choices lock a design in and are painful to change later?

### Takeaway
The big lock-ins are: gold vs no-gold, binding rules (BoP/BoE/account-bound), item-level inflation/tier scale, and whether crafting competes with or feeds loot. Changing these later invalidates existing player wealth and creates inflation shocks.

### Cited Findings
- GGG explicitly chose a no-gold barter economy and no bind-on-equip, so the entire loop (crafting, trading, sinks) is built on currency items — [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)
- Diablo 4 split Seasonal and Eternal economies so items cannot cross; Legendaries/Uniques non-tradable; imprinting removes tradability — [ExitLag guide](https://www.exitlag.com/blog/diablo-4-trading-guide/) (third-party; verify)
- OSRS had to add an item sink later (GE Tax & Item Sink) after the prestige-item quantity kept growing; the page frames item sinks as inflationary in effect, so the net effect is unclear — [OSRS Wiki](https://oldschool.runescape.wiki/w/Economy)
- Castronova/Lehdonvirta summary: planned obsolescence (new standards devalue old items) sustains demand; unchecked wealth erodes prestige of positional goods — [Antoine Buteau](https://www.antoinebuteau.com/virtual-economies-book-summary/)
- Albion: item value doubles with each tier/enchant, so economic scale is baked into the tier ladder (fees, repair, reroll costs scale with it) — [AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)
- WoW Dragonflight added recrafting and crafting orders as a retrofit on top of the old profession system — [Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)

### Inferences
- Hard to change later: currency model (gold vs item-currency), binding model (affects whether crafting has a market), tier-scaling factor (how fast prices grow per tier), recipe discoverability model (hidden vs listed), worker/idle production rates (players optimize around them; nerfs feel like theft), account-vs-character scope of resources (Diablo 4/BDO family storage), and whether premium/real money touches progression.
- Easy to tweak later: tax rates, repair costs, drop rates (data-table values), as long as save data stores quantities not derived values (my reasoning).
- Design hedge for solo dev: store all economy constants in one data file and log all faucet/sink events so inflation can be tuned (my suggestion).

### Gaps
- Real postmortems on lock-in regrets (e.g., GW2's, WoW's changes to BoP/BoE, Diablo 3 Auction House removal) were not retrieved in this session.

## Quick Feature Catalogue (each tied to the game evidenced in the sources above)

| Feature | Best example | Source |
|---|---|---|
| Quality tiers from skill vs recipe difficulty | WoW Dragonflight | Blizzard blog |
| Specialization knowledge currency | WoW Dragonflight | Blizzard blog |
| NPC/player commission orders | WoW Crafting Orders | Blizzard blog |
| Recraft / swap optional reagents | WoW Dragonflight | Blizzard blog |
| Proc stats (Inspiration, Resourcefulness, Multicraft) | WoW Dragonflight | Blizzard blog |
| Hidden recipes + 4-for-1 gamble sink | GW2 Mystic Forge | GW2 Wiki |
| Return-rate refining with city bonus and focus | Albion Online | AlbionMarket.gg |
| Worker-based idle production with stamina/food | Black Desert | Black Desert Foundry |
| Pay-to-skip timers as sink | Black Desert "Complete Now" | Black Desert Foundry |
| Pity-based enhancement (failstacks) with durability risk | Black Desert | Inven Global |
| Community/server restoration meter with FATE events | FFXIV Ishgard Restoration | Aywren |
| Collectable turn-ins with thresholds and capped scrips | FFXIV | Aywren |
| Retainer-proxy market with city-based tax | FFXIV Market Board | FFXIV wiki |
| Item sink via tax-funded buy orders | OSRS GE Tax and Item Sink | OSRS Wiki |
| NPC shop price changes to counter bots | OSRS | OSRS Wiki |
| No-gold barter currency that doubles as crafting | Path of Exile | GGG Dev Diary |
| Realm separation and bind-on-account rules | Diablo 4 | ExitLag guide |
| Monthly economic telemetry (money supply, velocity, destruction, price indices) | EVE Online | EVE MER |

## Source list
- [Blizzard: Dragonflight Making It with Professions](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)
- [GW2 Wiki: Mystic Forge](https://wiki.guildwars2.com/wiki/Mystic_Forge)
- [AlbionMarket.gg: Crafting Profit guide (2026)](https://albionmarket.gg/guides/crafting-and-refining-profit)
- [Black Desert Foundry: Workers](https://www.blackdesertfoundry.com/workers/)
- [Inven Global: BDO Enhancement Stacks](https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing)
- [Aywren: FFXIV Restoring Ishgard 5.11](https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11)
- [FFXIV Console Games Wiki: Market Board](https://ffxiv.consolegameswiki.com/wiki/Market_Board)
- [OSRS Wiki: Economy](https://oldschool.runescape.wiki/w/Economy)
- [GGG Dev Diary: Rethinking Gold as a Currency](https://pathofexile.com/forum/view-thread/55102)
- [EVE Online Monthly Economic Report April 2026](https://www.eveonline.com/news/view/monthly-economic-report-april-2026)
- [Antoine Buteau: Virtual Economies summary](https://www.antoinebuteau.com/virtual-economies-book-summary/)
- [ExitLag: Diablo 4 Trading Guide](https://www.exitlag.com/blog/diablo-4-trading-guide/)

## Recommended follow-up research (not done)
- WoW Token and AH cut (sanctioned RMT as anti-RMT), GW2 Trading Post tax, EVE industry/blueprints/market fees, RuneScape skill/XP systems and bond system, anti-bot practices, Albion official page, FFXIV crafting rotations and gathering, plus solo-dev economy references (Stardew Valley, Recettear, Potion Craft, Atelier).


---

## NOTES FILE: gapfill_anime_indie_godot.md

# Gap-fill: Anime/indie MMO-lite games, Albion/BDO/Lost Ark/UO, and Godot specifics

Research status: ~30 tool calls. Several fetches returned thin or no body text (official Godot docs page returned navigation only; Dialogue Manager docs fetch was blocked by a permission prompt). Anything not cited below is marked as inference or gap. No installs are recommended; plugins are candidates for the user to approve.

## 1. What do anime-style MMOs/open-world games do that feels distinctive and is feasible solo?

### Takeaway
The distinctive, cheap-to-borrow pieces are structural, not technical: a co-op "visit" model (Genshin, Wuthering Waves) instead of a persistent shared world, weapon-bound skills and swap-triggered attacks (Tower of Fantasy), multiple lightweight traversal toys (bike, jetpack, hoverboard, glide), and collection/progress hubs (Lost Ark Tome). The most-criticised parts (Star Resonance's fetch-quest busywork, floaty combat, monetisation prompts) are what a solo dev should avoid copying.

### Cited Findings
- Genshin's Serenitea Pot is a separate loaded area you enter by interacting with the Pot; three realm styles at start (Floating Abode, Emerald Peak, Cool Isle), differing only cosmetically; more unlock with Trust Rank. — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/), [GamerJournalist](https://gamerjournalist.com/genshin-impact-serenitea-pot-a-guide-to-the-realm-within/) (article dated April 2021, may be outdated)
- Pot economy: a teapot spirit (Tubby) manages the realm and collects realm currency generated by "Adeptal Energy"/rank; his storage cap depends on trust rank, which forces regular check-ins; furniture crafting is timed with limited slots, uses blueprints, and some materials (wood) must be gathered in the main world, tying home to exploration. — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/), [GamerJournalist](https://gamerjournalist.com/genshin-impact-serenitea-pot-a-guide-to-the-realm-within/)
- Pot co-op is async-ish and light: visit a friend's realm via "Request to visit Serenitea Pot"; visitors can buy from the host's vendor (stock varies), and interacting with a friend's Tubby speeds up their crafting; a travelling salesperson (Chubby) appears on weekends with rare items. — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/), [GamerJournalist](https://gamerjournalist.com/genshin-impact-serenitea-pot-a-guide-to-the-realm-within/)
- Wuthering Waves co-op is visit-based (pre-launch dev comments per Prima): visitors help in battles and can see the host's displayed characters and collected Echoes, but cannot complete the host's puzzles or take uncollected treasure; it is not an MMO persistent world. — [Prima Games](https://primagames.com/tips/does-wuthering-waves-have-co-op-answered) (based on pre-launch comments; verify current behaviour)
- Tower of Fantasy traversal: summonable glowing bike (one button), a jetpack relic (vertical, cooldown, heavy stamina drain), a hoverboard for water, and Genshin-like stamina climbing. — [Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)
- Tower of Fantasy combat: skills belong to weapons not characters; carry 2-3 weapons and switch mid-fight; charging a weapon gauge then switching triggers a weapon-specific "discharge"; weapon resonance rewards lineups (2+ DPS weapons boost damage, 2+ support boost healing); Simulacra unlock signature weapons but have no skills/stats of their own (cosmetic-style identity layer). — [Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)
- Tower of Fantasy multiplayer menu: two-player challenges, four-player world bosses, Joint Operations, Dimensional Trials, Interstellar Exploration, crews (guilds), and a Spiral-Abyss-like Bygone Phantasm; reviewer criticised gacha banner complexity. — [Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)
- Blue Protocol: Star Resonance (one review): anime action MMO, PC+mobile cross-play; travel slow and world "large for its own sake" with few hidden rewards; combat "floaty", one button auto-optimises combos; quests are fetch/marker running; many interlocking currencies; premium passes and frequent purchase prompts; derivative of Genshin/Honkai Star Rail; "left no lasting impression". — [RPG Site](https://www.rpgsite.net/feature/18919-blue-protocol-star-resonance-pleasantly-repetitive-experience-that-leaves) (single reviewer opinion)
- Palia (cozy MMO): no combat by design; 8 interconnected skills (foraging feeds housing decor, gardening/fishing feed cooking, etc.); group projects give every participant the full output rather than splitting it; climbing and gliding for verticality and quick travel; cosmetics-only cash shop; content roughly every two weeks. — [MassivelyOP interview, Aug 2023](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Palia housing: every player gets a plot early (tent, then cottage/house/mansion), multiple plots with private or communal permissions, intuitive building tools, some functional decor (playable arcade cabinet). — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Palia population approach: world copies capped at 25 players each at launch to avoid overcrowding; matchmaking tries to put like-minded players together; friends list syncs across servers. — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Wynncraft (Minecraft-mod MMO): class choice at start with skill trees, ~10 servers, nine custom dungeons built with command blocks, emeralds as quest/dungeon currency, teleport scrolls to cities reached on foot, item rarity + stat rolls + identify mechanic; devs cite RuneScape as design influence. — [PC Gamer](https://www.pcgamer.com/uk/welcome-to-wynncraft-a-full-fat-minecraft-mmo-mod)

### Inferences
- "Visit a friend's home/world" (Genshin, Wuthering Waves) is the cheapest multiplayer shape: host-authoritative, 2-4 players, no persistent world server needed. Matches a single-player-first plan.
- The Pot pattern (separate home scene + caretaker NPC + capped passive collection + timed crafting slots + materials gathered outside) is a ready-made loop that ties a home hub to world exploration; it needs only a scene, a save-data list of placed items, and timers.
- A "caretaker spirit" with a storage cap is a gacha-free, energy-free way to drive return visits.
- Weapon-bound skills + swap-triggered discharge + resonance gives build depth with few assets (cosmetic skins can be a separate layer, as Simulacra are).
- Avoid: busywork fetch quests, many stacked currencies, floaty auto-combo combat (all named negatively in the Star Resonance review).
- Toram Online, Mabinogi, Dragon Nest, Fantasy Life: search returned only generic wiki/aggregator pages (Giant Bomb, TV Tropes, SourceForge listings); I did not retrieve usable design details.

### Gaps
- No usable sourced detail for Toram Online, Mabinogi, Dragon Nest, Fantasy Life i, or Wuthering Waves' own systems beyond co-op (searches returned aggregators or unrelated pages; not fetched).
- Star Resonance specifics (lifestyle/life skills, Imagine system, float/glide) not verified; only a title in search results ("How To Unlock Float", Deltias Gaming) was seen, not fetched.
- Wuthering Waves co-op source is pre-launch; current live behaviour unverified.

## 2. Games the first round couldn't source (Albion, Black Desert, Lost Ark, Ultima Online)

### Takeaway
Albion's colour-coded zone risk tiers, Black Desert's worker/node/CP "idle empire", Lost Ark's regional collection tomes and points-to-token weekly task board, and UO's early sandbox + PvP/PvE world split are all cheap-to-borrow designs; the risk-tier and worker-timer ideas translate directly to single-player systems.

### Cited Findings
- Albion zone tiers: Blue = no player combat, no loot loss; Yellow = flagged PvP, knockdown only, durability damage, no item loss; Red and Black = open PvP with equipped gear and inventory lootable. — [AlbionMarket.gg zones guide](https://www.albionmarket.gg/guides/zones-and-flagging)
- Albion reward scaling: best gathering/loot/higher-tier resources sit in red/black zones; blue zones let new players build a silver buffer. Red zones add a reputation penalty for attacking unflagged players (deterrent, not barrier); black zones have none; flagging means intent to attack, not protection. — [AlbionMarket.gg](https://www.albionmarket.gg/guides/zones-and-flagging)
- Black Desert workers: hired from a Worker Supervisor NPC; one worker per node, nodes must be connected/invested from the worker's town; Contribution Points buy lodging (worker slots, default 1 per town) and workshops; node jobs tick every 10 min, crafting every 5 min; job ticks = Workload / Work Speed rounded up; travel time = (Distance / Move Speed) x 2 seconds; workers spend 1 stamina per job and auto-feed at stamina 3; max level 40; promotion exams 8 h with 90%/70%/50% success rates; max 10 skills; named workers unlock via amity plus contract. — [Black Desert Foundry workers guide](https://www.blackdesertfoundry.com/workers/)
- Black Desert: crafted items sit in the worker's home-town storage; "Complete Now" speed-ups are priced extremely high in silver (10M for <=10 min, 700M for <=2160 min). — [Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)
- Lost Ark Adventurer's Tome: given by an NPC (Neria) in the Prideholme tavern; tracks places, items, monsters and story; one Tome per region, 13 in total; the Codex lists items needed for each Tome and hints where to find them. (Rewards not described on the page.) — [Lost Ark Fandom wiki](https://lostark.fandom.com/wiki/Adventurer%27s_Tome)
- Lost Ark Una's Tasks: unlocks level 50; categories Daily (up to 3 completed per day), Weekly (more points), Reputation (raises NPC standing), Guild Requests; points convert to tokens at thresholds (25/35/45/55/70 points); full week = 180 tokens; unclaimed tokens mailed at weekly reset; tokens exchange for gold sacks/chests with rare jackpot drops; each task shows the area to visit. — [Exputer](https://exputer.com/guides/lost-ark-unas-tasks/) (guide site, secondary source)
- Ultima Online: persistent player housing at launch, craft-based player economy from the start, skill-based (not level/class) advancement at launch; Renaissance (May 2000) cloned the world into Felucca (PvP) and Trammel (no non-consensual PvP, monster-focused); Age of Shadows added custom-designed houses; first MMORPG to reach 100,000 subscribers. — [Wikipedia: Ultima Online](https://en.wikipedia.org/wiki/Ultima_Online)

### Inferences
- Albion's tier idea can be single-player "risk zones": safe hub, mid-risk (lose durability only), high-risk (lose carried loot on defeat) with better rewards, giving stakes without PvP.
- BDO's workers = a timer-based idle layer; as single-player it is just a save-file list of jobs with end-timestamps (cheap, no server). Mind: BDO's design pushes monetised speed-ups, which a gacha-/pay-free game would replace with time-only.
- Lost Ark's Una's Tasks shows a "board" pattern: a bounded daily list (max 3), weekly bonus, reputation track, and a points-to-reward ladder; it deliberately sends the player to an area. A single-player version is a "daily commissions board".
- The Tome is a regional collection checklist with in-game hints; low-cost (data list + UI) and gives exploration goals.
- UO's world split is evidence that offering a separate safe copy/mode for non-PvP players was a long-lived design answer.

### Gaps
- Lost Ark islands (Island Souls, Mokoko-seed style collectibles) and isometric content structure: search returned Icy Veins and Maxroll island pages but I did not fetch them; no sourced detail.
- Black Desert life skills beyond cooking (gathering, alchemy, processing, trading) not covered by the fetched page.
- Albion architecture (cluster/zone server design) not sourced; only zone/risk rules.
- UO player vendors and history details not covered by the Wikipedia fetch.

## 3. Small/indie MMO and MMO-lite examples; cheapest architecture keeping multiplayer open

### Takeaway
Project Gorgon shows the cost of a true MMO even for veteran devs (two-person core, 8-10k hours, zone-based engine, explicit warning to gain years of experience first). For a solo dev, the cheaper path is single-player-first with host-based small co-op and optionally instance-capped shared spaces (Palia's 25-per-copy, Gorgon's zone-based model), with a dedicated server added later.

### Cited Findings
- Project Gorgon: Elder Game effectively two people (fluctuating with funds); Heimburg estimated 8,000-10,000 hours; zone-based engine (like EverQuest 2) with limited instancing and no phasing, accepted so they could build tools to add systems quickly; deliberately "undirected" design built around many activities rather than a single gameplay loop; he advises first gaining years of broad programming and MMO experience and calls it the most ambitious thing he has attempted. — [MassivelyOP, 2015](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/)
- Project Gorgon had tutorial-design lessons: an over-punishing tutorial curse (turned players into cows) caused rage-quits and was softened; Kickstarter scope was reduced and focused on visual improvements rather than an ambitious housing system. — [MassivelyOP, 2015](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/)
- Gorgon developer news: a co-developer (Sandra Powers) died in January 2025; a MassivelyOP piece and a mein-mmo item suggest community concern about the project's future (not fetched, titles only). — [MassivelyOP obituary](https://massivelyop.com/2025/01/28/obituary-project-gorgon-developer-sandra-powers-has-passed-away/)
- Godot dedicated server export (via Gameye's blog, vendor-written): set the Linux export preset's mode to "Dedicated Server" (strips textures/audio), optionally Embed PCK, export with `godot --headless --export-release "Linux" ./build/game_server.x86_64`; run with `--headless` (separate from export mode; want both); uses ENetMultiplayerPeer + RPCs + MultiplayerSpawner; WebSocketMultiplayerPeer for browser clients; default physics tick 60/s and article says tick rate x concurrent sessions drives CPU cost more than player count. — [Gameye](https://gameye.com/blog/godot-dedicated-server-hosting/) (vendor claims, unverified independently)
- Palia caps each world copy at 25 players and syncs friends across copies. — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)

### Inferences (not directly sourced; from general Godot knowledge, verify before relying)
- Cheapest forward-compatible architecture: (1) keep all gameplay state in a single serialisable world/player data layer separate from nodes; (2) route every player action through a command/intent function (even in single-player), so it can later become an RPC; (3) use Godot's high-level multiplayer with the listen-server (player-hosted) model first, where the host is authoritative and single-player is just "host with no peers"; (4) later export the same project as a headless dedicated server (mode above).
- Realistic solo scope: 2-4 player co-op instances, friend visiting, and async features (leaderboards, shared home visits). A persistent many-player world needs accounts, database, anti-cheat and ops; Gorgon's team size and hours are the warning.
- Monster Hunter-style hub co-op, Diablo-like hub games and Deep Rock Galactic-style small-team co-op map to: hub scene (single-player friendly) + mission instances for 1-4 players. No sourced detail was retrieved for these.

### Gaps
- No postmortems retrieved for Wynncraft (team/structure), Monster Hunter hub, Diablo-likes or Deep Rock Galactic.
- Official Godot docs "High-level multiplayer" page fetch returned navigation only ([page](https://docs.godotengine.org/en/stable/tutorials/networking/high_level_multiplayer.html)); the only description visible was that it "explains the differences of high- and low-level networking... as well as some fundamentals". Authority/RPC/Spawner/Synchronizer details are therefore unverified here.
- Whether Godot 4.7 changed multiplayer APIs: not checked.

## 4. Godot tools/plugins, dye/tint shaders, modular building

### Takeaway
Mature MIT-licensed community plugins exist for dialogue and inventory; quests and crafting candidates were not verified. Dye/tint approaches found are 2D palette shaders; a 3D mask-based tint is likely needed and is an inference.

### Cited Findings
- Dialogic: open-source (MIT), GDScript conversation system with Timelines, Characters, Definitions (variables/glossary), Themes; 1.0 released April 2021 (article is old; later versions are not covered by this source). — [GameFromScratch](https://gamefromscratch.com/dialogic-new-conversation-system-for-the-godot-game-engine/)
- GLoot (Universal Inventory System): listing says for Godot 4.2 and newer (listing shows 4.4 as current), MIT licence; repo named as github.com/peter-kish/gloot. — [Godot Asset Library entry](https://godotengine.org/asset-library/asset/edit/8663)
- Dialogue Manager (Nathan Hoad) appears in search results with an itch.io page and Asset Library entry named "Dialogue Manager 3"; features/licence not retrieved (docs fetch blocked). — [itch.io page](https://nathanhoad.itch.io/godot-dialogue-manager), [Asset Library entry](https://godotengine.org/asset-library/asset/edit/15368)
- Other inventory results in search: "Inventory" Asset Library entries and a paid itch.io "Inventory for Godot 4" (not evaluated). — [Asset Library](https://godotengine.org/asset-library/asset/edit/19551), [itch.io](https://thunderplugins.itch.io/inventory-for-godot-4)
- Advanced Palette (Godot 4): a canvas_item (2D) shader using a palette texture; requires recolouring the sprite so red channel stores the palette index; supports palette cycling; shader code CC0, page assets not. — [Godot Shaders](https://godotshaders.com/shader/advanced-palette-godot-4/)
- Other palette-swap resources found in search (not fetched): [Palette Swap (no recolor / recolor)](https://godotshaders.com/shader/palette-swap-no-recolor-recolor/), [LUT-based palette swap pack](https://sglmnaz.itch.io/paletteswap-with-luts), [Godot Forums 2D character creator colour-swap tutorial](https://godotforums.org/d/35486-tutorial-how-to-make-a-2d-character-creator-with-color-swap).

### Inferences
- For 3D anime characters/items, the usual dye approach is a mask texture (R/G/B channels = dye zones) multiplied by 2-3 tint parameters on a ShaderMaterial; the 2D palette shaders show the same idea (data stored in colour channels). This is general technique, not sourced above.
- Candidate list for user approval (none installed): Dialogic or Dialogue Manager (dialogue), GLoot (inventory). Quest and crafting plugins: not verified; Questify was searched but no result confirmed it.

### Gaps
- Quest plugin, crafting plugin, modular-building (snap/grid) plugin availability and Godot 4.7 compatibility: not verified.
- Godot 4.7 compatibility of every plugin above is unverified.
- 3D-specific dye shader source: none found.

## 5. Feature menu ideas possibly missed earlier

### Takeaway
All items below are drawn from the cited games above; solo-dev cost is my estimate.

### Cited Findings (idea -> source game)
- Regional collection/adventure tome with hints (13 regional tomes) — [Lost Ark wiki](https://lostark.fandom.com/wiki/Adventurer%27s_Tome)
- Daily/weekly commission board with points ladder, reputation track and "go to area" prompts — [Exputer](https://exputer.com/guides/lost-ark-unas-tasks/)
- Caretaker spirit with capped passive collection and timed crafting slots at a home realm — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/)
- Weekly traveling merchant with rare stock — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/)
- Visit-a-friend's-home co-op with light shared effects (speed up their crafting, buy from their shop) — [VGC](https://www.videogameschronicle.com/guide/serenitea-pot/)
- Idle worker/node empire with timer ticks — [Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)
- Colour-coded risk zones with reward scaling — [AlbionMarket.gg](https://www.albionmarket.gg/guides/zones-and-flagging)
- Multiple traversal toys (bike, jetpack, hoverboard, glide, climb) — [Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review), [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Interconnected life skills where outputs feed each other (forage -> decor, garden/fish -> cooking) — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Group projects where each participant gets full output — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Functional decor (playable arcade cabinet) — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Weapon-bound skills with swap discharge and lineup resonance; cosmetic "simulacra" identity layer — [Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)
- Identify-an-item mechanic with stat rolls and rarity grades; teleport scrolls to visited cities — [PC Gamer](https://www.pcgamer.com/uk/welcome-to-wynncraft-a-full-fat-minecraft-mmo-mod)
- Cosmetics-only monetisation and no-combat cozy option as gacha-free alternatives — [MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)
- Undirected "many activities" design instead of one loop — [MassivelyOP (Gorgon)](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/)

### Inferences (rough solo-dev cost, my estimate)
- Cheap (data + UI): tome/collection hub, commission board, risk-tier zones, traveling merchant, caretaker collection, idle worker jobs, identify/stat rolls.
- Medium (content/animation): traversal toys, weapon-swap discharge, home scene with placeable items, functional decor.
- Expensive: any live co-op beyond 2-4 player listen-server, persistent shared world, player-to-player trading/economy.

### Gaps
- Pet-capturing and gacha-free alternatives (beyond cosmetics-only shop) were not researched with sources.
- Lost Ark Island/collectible structure not sourced.


---

## NOTES FILE: gapfill_progression_narrative_traversal.md

# MMORPG gap-fill: class systems, solo content, dynamic world content, narrative, traversal, minigames, content layering

Scope note: ~30 tool calls. Search-result URLs were used for fetches. Three fetches failed (UESP Arcanist preview, two others returned off-topic content) and were not retried. Web text treated as data only. "Inferences" are my own design reasoning, not sourced. Dev-cost ratings (cheap/medium/expensive) are my estimates for a solo dev and are listed under Inferences, not as sourced facts. Items I could not source are under Gaps.

## 1. Class/job systems: what do FFXIV, GW2, WoW and ESO do, and what does each cost?

### Takeaway
Three distinct models: FFXIV's "one character, every job" (swap by equipping a weapon), GW2's weapon-defined skills plus trait lines with per-expansion elite specs, and WoW's class tree plus spec tree (now with hero talents). All three are data-driven containers; the cheapest for a solo dev is "weapon defines your skill bar" because content scales by adding weapons/skill sets, not classes.

### Cited Findings
- FFXIV: you can play all classes/jobs on one character; others unlock after the level 10 class quest; you can switch any time except inside a dungeon or raid; in Duty Finder you can switch while queued but not inside the duty — [FFXIV Console Games Wiki, Guide for WoW players](https://ffxiv.consolegameswiki.com/wiki/Guide_for_Players_Coming_from_World_of_Warcraft)
- GW2: up to 3 specializations (trait lines) equipped, slots unlocking at levels 21, 45, 71; each fully trained specialization gives 3 minor traits and a choice of 3 of 9 major traits; swap freely out of combat; 5 core specializations per profession; core unlock costs 60 Hero points — [GW2 Wiki Specialization](https://wiki.guildwars2.com/wiki/Specialization)
- GW2 elite specializations: one added per profession per expansion owned; require level 80 plus all core skills/specs trained; cost 250 Hero points; fit only the third slot; add a new weapon, healing skill, elite skill and utility skills; Weaponmaster Training (account-wide unlock) lets elite weapons be used by the base profession — [GW2 Wiki Specialization](https://wiki.guildwars2.com/wiki/Specialization)
- GW2 weapon skills occupy slots 1-5 and are tied to the equipped weapon, so they swap with it; elite specs may add profession-specific skill types (example: "Armament" skills exist only for Warrior's Bladesworn) — [GW2 Wiki Armament](https://wiki.guildwars2.com/wiki/Armament)
- WoW Dragonflight talent redesign: goals were "increase player agency over your character's progression and build," reward players while leveling, and strengthen class/spec ties; trees chosen because they show paths, dependencies and magnitude without extra rules — [Blizzard WoW talent preview](https://worldofwarcraft.blizzard.com/en-gb/news/23797209)
- Dragonflight structure: a class tree (shared core abilities and utility, can take other-spec abilities for hybrid builds) plus a spec tree (main-role power); first class point at level 10, first spec point at 11, alternating; 31 class + 30 spec = 61 points at level 70 versus 7 points in Shadowlands; prototype gating: row 5+ needs 8 spent points, row 8+ needs 20 — [Blizzard WoW talent preview](https://worldofwarcraft.blizzard.com/en-gb/news/23797209). Prototype numbers "subject to change" per the article.
- Most abilities in the new system are earned via the tree instead of automatic level-up grants (exception: abilities before level 10) — [Blizzard WoW talent preview](https://worldofwarcraft.blizzard.com/en-gb/news/23797209)
- ESO (from prior notes, UESP): class/weapon/armor/world skill lines, two bars of five plus ultimate, morph choice for one skill point — see [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills). New ESO class (Arcanist) design details were not retrieved (fetch failed).

### Inferences
- The GW2 "weapon = skill bar" model plus FFXIV "weapon = job" model means swapping role is just equipping an item; for a solo dev this removes class-select screens and lets one character experience everything (also reduces need for alts/replay content).
- GW2's elite-spec pattern (new weapon + new heal/utility/elite skills per expansion, unlocked via a currency) is a good template for adding classes later without touching the core.
- WoW's class-tree + spec-tree split lets one tree data format serve every class; points-per-level and row-gates are just numbers.
- Estimated solo-dev cost: weapon-defined skill sets = medium (animation/VFX per weapon); job-swap on one character = cheap on top of that (gear-set save/load plus level per job); trait/tree UI = medium UI, cheap data; balancing is the hidden cost.

### Gaps
- FFXIV details (per-job level tracking, Soul Crystals, gear sets) were not retrieved; the cited wiki page does not cover them.
- WoW hero talents and the post-launch revisions to the Dragonflight tree not retrieved.
- ESO Arcanist/hybrid details not retrieved.

## 2. Solo and roguelike content: Torghast, Delves, Follower Dungeons, Trust/Duty Support, seasonal ladders

### Takeaway
Blizzard and Square Enix both converted group content into solo-capable content using NPC companions. Torghast is the roguelike template (fixed floors, procedural spawns, pick-one temporary powers), Delves are its shorter, tiered successor. ARPG seasons (Diablo 4, PoE leagues) refresh content by resetting characters with a new mechanic layer, rather than rebuilding the game.

### Cited Findings
- Torghast: instanced, 1-5 players, roguelike; climb floors until death; each floor's layout fixed but creature spawns procedural; recurring events such as a boss every sixth floor; each floor harder — [Den of Geek preview](https://www.denofgeek.com/games/world-of-warcraft-shadowlands-torghast-dungeon-preview-impressions-gameplay/)
- Torghast Anima Powers: temporary upgrades usable only inside; choose one after each floor; they stack (small effects snowball); too many deaths on a floor summons a chasing Tarragrue; alpha per-floor death caps 3 solo to 11 for five players — [Den of Geek preview](https://www.denofgeek.com/games/world-of-warcraft-shadowlands-torghast-dungeon-preview-impressions-gameplay/). Alpha numbers; the author found solo play "pretty slow going."
- Wowhead alpha preview: wings re-randomize layout each entry; Jailer's commands alter enemy types and available powers; higher floors add traps, puzzles, keys from enemies; Brokers sell items for Phantasma (a currency lost when you leave) — [Wowhead preview](https://www.wowhead.com/news=312069/blizzards-shadowlands-preview-of-torghast-tower-of-the-damned). Note conflict: Wowhead says layouts re-randomize each entry, Den of Geek says fixed floor layouts with procedural spawns; both were alpha previews.
- Delves: solo or up to 5 players; 10-15 min averages; companion Brann with a talent tree; 11 difficulty tiers; each season brings a new companion with its own tree; temporary powers from chests; Blizzard page doesn't confirm procedural generation — [Blizzard Delves news](https://worldofwarcraft.blizzard.com/en-us/news/24104270)
- Follower Dungeons (Dragonflight "Seeds of Renewal"): NPC followers fill tank/healer/DPS roles; works with all eight normal Dragonflight dungeons; difficulty scales with number of human players; Blizzard's stated reason is letting players learn dungeons or roles "at their own pace" without pressure from others — [GameSpot](https://www.gamespot.com/articles/wow-dragonflight-will-soon-let-players-run-dungeons-with-npc-companions/1100-6519243/)
- FFXIV Duty Support (originally Trust): NPC party members fill automatically in supported dungeons/trials, chosen by player job; patch 6.1 converted some 8-player content to 4-player or solo quest battles — [Siliconera](https://www.siliconera.com/ffxiv-a-realm-reborn-duty-support-trust-system-and-6-1-changes-detailed/) (from prior notes)
- FFXIV rollout was incremental: Trust added to ARR dungeons in 6.1, then Heavensward dungeons in 6.2/6.3, then Stormblood in 6.4/6.5, alongside Criterion dungeons and Island Sanctuary — [RPGamer, FFXIV producer letter](https://rpgamer.com/2022/02/letter-from-the-producer-details-future-final-fantasy-xiv-plans/)
- Diablo 4 seasons: three months each, four per year; each has a theme, a seasonal questline, season-specific features retired at season end (some may later join the base game), a Season Journey with chapters, and a Battle Pass (free track 27 unlocks; premium about $9.99) — [Maxroll](https://maxroll.gg/d4/news/diablo-4-post-launch-update-seasons-and-more)
- Diablo 4 season end: characters move to the Eternal Realm; seasonal and eternal characters/items can't cross; account-wide carryover includes Altars of Lilith, map discovery, mounts, transmog; Blizzard's rationale is adding features without balancing against an ever-growing game — [Prima Games](https://primagames.com/gaming/diablo-4-season-reset-what-resets-every-season-renown-altars-map-and-more)
- Path of Exile leagues: a league runs until the next major patch (length not fixed); each usually adds a new mechanic, new items and changes; successful mechanics can become core; most players start fresh characters; softcore characters/items move to Standard at league end — [GuildOrder PoE2 wiki](https://guildorder.com/games/poe2/wiki/league-cycle-content) (third-party wiki, not official)

### Inferences
- Roguelike delve = reusable "run" framework: room/floor templates + a pool of temporary power cards + a difficulty-tier number + a companion with a small tree. Seasonal companions/pools are data swaps.
- A companion-role system (tank/heal/damage chosen by a setting) covers both Duty Support and Delves with the same AI.
- Seasons are a monetization-and-retention structure for live games; for a single-player game the transferable part is "challenge mode with a rotating modifier set and a reset character," not the battle pass.
- Estimated dev cost: delve/roguelike run = medium (template + powers data); companion AI = medium; seasonal rotation = cheap if designed as data modifiers.

### Gaps
- Follower Dungeon level range/rewards unspecified in source. Trust/Duty Support exact rules (FFXIV) came from prior notes only.
- No PoE ladder or race-event specifics found; PoE data is a third-party wiki.

## 3. Open-world dynamic content: Hunts and hunt trains, meta events, rifts/invasions

### Takeaway
Hunt marks are timer-spawned rare monsters; players self-organize "trains" to chase them, so the community layer is free content. GW2 metas chain events across a zone on a timer. Both reuse a spawn-timer + reward-currency pattern. Rifts/invasions in other MMOs: not found.

### Cited Findings
- FFXIV Hunt train: group moves from mark to mark led by a conductor who calls out stops; A-Ranks respawn 4-6 hours after defeat (from Heavensward), despawn 24 hours after spawning; trains use tracking sites, in-game flags, macros and relay channels; attendance rises with patches because of tome gear and relic weapons that need hunt currency — [Hunt Train guide (community, Aether DC)](https://hunttrain.carrd.co/)
- Hunt trains are player-organized with external tools (timers, Discord); the game provides the marks, spawn timers and currency — [Hunt Train guide](https://hunttrain.carrd.co/)
- GW2 meta example: Battle for the Jade Sea runs every two hours, requires splitting players across the map then merging for a boss, and is a prerequisite for the siege turtle mount; critique that difficulty was harder than other open-world content — [MassivelyOP Flameseeker Chronicles](https://massivelyop.com/2022/03/30/flameseeker-chronicles-guild-wars-2s-open-world-is-not-the-place-for-hardcore-content/) (opinion column)
- Same column's lessons: don't gate essential rewards behind hard open-world content; offer alternative unlocks (ArenaNet added 200 Writs as an alternate egg unlock) — [MassivelyOP](https://massivelyop.com/2022/03/30/flameseeker-chronicles-guild-wars-2s-open-world-is-not-the-place-for-hardcore-content/)
- GW2 dynamic events and FFXIV FATEs (state machines, types, chains) — see prior notes `progression_quests_exploration.md` section 3.

### Inferences
- A solo version of hunts: rare "marks" in a world list with spawn timers, a hunt log, and tiered rewards. The train (social) layer isn't needed; a "hunt log" achievement list captures the appeal.
- Meta events can be scripted timelines on a timer; reuse the dynamic-event state machine.
- Estimated dev cost: marks = cheap (rare spawn + log); meta event = medium to expensive (scripting, multi-stage encounter).

### Gaps
- No sourced info on rifts/invasions (Rift, WoW invasions, ESO Dark Anchors) — searches did not surface a usable source.
- Official FFXIV hunt rank/currency rules not retrieved.

## 4. Narrative delivery

### Takeaway
Fully voiced, cinematic choice dialogue (SWTOR) is the most expensive; GW2 used a cheaper personal story with simplified cutscenes and clickable choices; books/text boxes (LOTRO) are cheapest. Sourcing for ESO, FFXIV MSQ and codex/lore systems was not found.

### Cited Findings
- GW2 personal story: tailored to character-creation background choices; installments fully voiced but cutscenes simplified (two characters facing each other on a painted background); some decisions are clickable text boxes without animated voice-over; dynamic events have no dialogue (shown on a tracker) — [Ten Ton Hammer](https://www.tentonhammer.com/articles/epic-storytelling-guild-wars-2-vs-its-contenders.amp)
- SWTOR: class stories are the same regardless of race/background/advanced class; dialogue has branching choices with multiple outcomes; fully voiced and animated like a movie — [Ten Ton Hammer](https://www.tentonhammer.com/articles/epic-storytelling-guild-wars-2-vs-its-contenders.amp)
- LOTRO: epic books tell the same story to everyone with minor variations; quests delivered through text boxes, described as an older system — [Ten Ton Hammer](https://www.tentonhammer.com/articles/epic-storytelling-guild-wars-2-vs-its-contenders.amp)
- WoW quest text limited to 511 characters; long stories in quest text called a "huge mistake" — [Game Developer GDC](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes) (from prior notes)

### Inferences
- Cost ladder: text box < still/painted cutscene with voice < animated cinematic dialogue with branching. Choice branches multiply asset cost; a "flag now, consequence later" approach (store choice, reference in later text) is cheaper than branching scenes.
- Estimated dev cost: text/codex = cheap; voiced still-cutscene = medium; animated branching cinematics = expensive (avoid for solo).

### Gaps
- Voice acting scale numbers (e.g. SWTOR line counts), ESO, FFXIV MSQ cutscene scale, codex/lore book systems, and phasing were not sourced.
- Article is dated (circa 2012 comparison); newer GW2 story changes not retrieved.

## 5. Traversal and travel

### Takeaway
Fast travel (FFXIV aetherytes, GW2 waypoints) is attune-then-pay; GW2 treats traversal as a progression track (masteries, glider, mounts with unique movement abilities), and designs/restricts maps around it.

### Cited Findings
- FFXIV aetheryte: first interaction attunes you and unlocks teleport there; teleport costs Gil; up to 3 favored destinations (4 with mobile app) at reduced cost; one destination can be marked free; tickets replace Gil cost; Return goes to home point — [GGRecon aetheryte guide](https://www.ggrecon.com/guides/ffxiv-aetheryte-explained/)
- GW2 Path of Fire mounts: each has its own movement ability (Raptor long leap; Springer high ledges) rather than just speed; unlocked via mount-camp renown hearts with a try-before-unlock; each mount has a mastery track — [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)
- GW2 world-design implications: team reviewed older maps as for gliders; added no-mount zones in places like jumping puzzles; challenges allow multiple approaches; designer Roy Cronacher said mounts should be "companions to the player" and "a fun toy to explore Tyria" — [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)
- GW2 gliding was introduced with Heart of Thorns, which also laid the groundwork for masteries — [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)
- GW2 waypoints are a map-completion requirement (from prior notes) — [GW2 Wiki Map completion](https://wiki.guildwars2.com/wiki/Map_completion)

### Inferences
- If movement abilities (glide, dash, climb) unlock progressively, level geometry must be designed with vertical layers and gating, and retrofitting needs a map review pass (GW2 had to).
- Estimated cost: fast-travel network = cheap; mount with single speed = cheap; movement-ability mounts, gliding, grappling = medium-expensive due to level design and physics testing.

### Gaps
- Swimming/diving, grappling, flying mount design (WoW Dragonriding) were not sourced; search results were forum/blog-level only.

## 6. Minigames and side activities

### Takeaway
FFXIV shows most side systems are small data-driven rule sets (Triple Triad, chocobo racing, fishing conditions) tied into the main reward economy. Palia is an example of a life-sim built as the core loop.

### Cited Findings
- FFXIV big fish: reward is the catch itself (no crafting value); each fish's habitat, weather, time windows and diet are planned from lore first, and catch conditions fitted to the lore; later-patch fish have harder conditions; spearfishing is harder to extend because it has no bait or weather; new fish arrive in Patch 7.55 on July 28, 2026 — [Icy Veins interview write-up](https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/)
- FFXIV Chocobo Racing: released with Gold Saucer in patch 2.51; breeding/training/racing loop; rating = sum of stat caps / 500 x (10 + rank); five stats; rank up to 50; chocobos run automatically while player controls speed and steering; up to eight players; hazards from R-60 class; weather affects speed — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Chocobo_race). The source did not mention any newer kart-style racing.
- WoW Pet Battles (Mists of Pandaria): teams of three pets with four abilities each; 100+ existing pets organized into eight families with strengths/weaknesses; wild critters to capture, rarity tiers, NPC trainers — [Computerwoche/PCWorld](https://www.computerwoche.de/article/2707209/world-of-warcraft-s-pet-battle-system.html). Article gave no developer quotes.
- Palia (Singularity 6): life-sim MMO; crops with perks, cooking with timing minigames, skills (fishing, cooking, gardening, mining, hunting, bug catching, foraging, furniture), friendship/romance with NPCs, housing on grid, NPC day/night schedules, quests often advance via mail — [Game Informer preview](https://www.gameinformer.com/preview/2023/08/02/building-a-new-life)
- Triple Triad: see prior notes (Icy Veins). Reused as a content hook: cards drop from existing content and complete-the-set gives a mount.
- GW2 jumping puzzles: no-mount zones added to protect them from mount skipping — [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)

### Inferences
- Shared framework: "collection + conditions + log" — fish, cards, pets, chocobos, hunts, vistas all fit {entity, unlock/spawn conditions (time, weather, location), reward, collection log entry}.
- Estimated dev cost: fishing with conditions = cheap-medium; card game = medium (AI opponents) but data-heavy; pet battles = medium-expensive (separate combat system); racing = medium; life-sim farming = medium-expensive (many interlocking systems).

### Gaps
- Island Sanctuary, Black Desert/RuneScape fishing, Gwent/Hearthstone-style in-MMO, rhythm games, GW2 skiff/races: not sourced.
- Palia source is a 2023 preview; no 2026 update.

## 7. Content layering over time and the shared "activity framework"

### Takeaway
FFXIV is the best evidence of layering: ~4-month patches with multi-part series (raids, Criterion dungeons, Trust) retrofitting older content; Diablo 4 adds seasonal modules that can graduate into the base game; GW2 expansions add elite specs/masteries. Most of the surveyed systems reuse a small number of underlying frameworks.

### Cited Findings
- FFXIV 6.x plan: five major patches (6.1-6.5) at roughly four-month cadence between expansions; each adds main-scenario quests leading to next expansion; content comes in multi-part series spread across patches; Trust expanded backward through older dungeons — [RPGamer](https://rpgamer.com/2022/02/letter-from-the-producer-details-future-final-fantasy-xiv-plans/)
- Diablo 4: seasonal features retire at season end, some may join base game; main story kept for expansions — [Maxroll](https://maxroll.gg/d4/news/diablo-4-post-launch-update-seasons-and-more)
- PoE: successful league mechanics can become core — [GuildOrder](https://guildorder.com/games/poe2/wiki/league-cycle-content)
- GW2: each expansion adds one elite spec per profession plus masteries (gliders in HoT, mounts in PoF) — [GW2 Wiki Specialization](https://wiki.guildwars2.com/wiki/Specialization), [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)
- Layering has cost: adding map points later forced revisits for world completion in GW2 (from prior notes) — [GW2 Wiki Map completion](https://wiki.guildwars2.com/wiki/Map_completion)

### Inferences (shared frameworks, which systems reuse the same underlying system)
- **Spawn/condition/reward "world entity" framework:** hunt marks, FATE/dynamic events, rare fish, vistas, jumping-puzzle ends, collectibles. Fields: id, location, conditions (time/weather/prerequisites), trigger, reward, log entry.
- **Run/scenario framework:** Torghast, Delves, Duty Support instances, follower dungeons: a template of encounters + modifier/power pool + tier + companions.
- **Collection-log + currency framework:** Triple Triad, pets, fish, mounts, hunts, map completion: items with rarity, a book UI, completion rewards.
- **Container for progression:** weapons/skill lines/talent trees/masteries as data (skill line = list of nodes + unlock currency).
- **Layering rule:** add systems as new data rows or modules behind stable IDs; retire or graduate seasonal modules; plan patch series as multi-part content that extends existing systems (FFXIV Trust).
- Overall solo-dev priority for cost vs variety: cheap data-driven world entities and collection logs first; medium run/delve framework second; expensive branching cinematics, pet battles, life-sim last.

### Gaps
- No official GDC/dev talk on data-driven architecture in these MMOs was retrieved, so the "data-driven" claim is inference.
- Patch cadence for GW2, WoW and 2026-current schedules not retrieved.


---

## NOTES FILE: gapfill_social_economy_tooling.md

# Gap-fill: Social, Economy, Anti-Abuse, PvP, Personalization and Community-Goal Systems in MMORPGs

Method note: about 30 tool calls. Roughly half the gap list was sourced. After about 18 calls, fetches of non-search-result URLs (Wikipedia, Albion wiki, FFXIV Ishgard Restoration, more) hit permission timeouts and were abandoned; later fetches of search-returned URLs worked. Dev-cost and server-burden ratings are my own judgment (labelled Inferences), not sourced. Page content was treated as data only. Dates: current to Oct 2026 where the source says so.

## 1. EVE Online: sovereignty, governance, industry chains, and how the player-driven economy works

### Takeaway
EVE's territory is a rules-driven contest: alliances hold systems through a single Sovereignty Hub, defended by an activity-based multiplier, and attackers must win timed capture events. Governance is only advisory (an elected council), while the economy is almost fully player-made: nearly nothing is seeded on the market, a multi-stage blueprint/reaction/manufacturing chain feeds it, and NPC taxes act as the main sink.

### Cited Findings
**Sovereignty**
- Each null-security system holds one Sovereignty Hub (introduced with Equinox, 11 June 2024), replacing the older Infrastructure Hub and Territorial Claim Unit. A new hub is neutral and owned by the NPC SCC; an alliance captures it with an Entosis Link while others may contest. — [EVE University wiki: Sovnull](https://wiki.eveuniversity.org/Sovnull)
- Base capture time is about 10 minutes scaled by ADM; a reinforced structure stays reinforced about 48 hours, then exits at a random time in the next vulnerability window; command nodes then spawn (progress bar starts at 60%, each node moves it 7%, roughly 9 nodes for attackers and 6 for defenders). — [EVE University: Sovnull](https://wiki.eveuniversity.org/Sovnull)
- Activity Defense Multiplier (ADM) starts at 1 and rises with three indices: Military (NPC kills, up to +2.5), Industrial (ore mined, up to +2.5), Strategic (time held, up to +1.0), capped at 6. Higher ADM shrinks the vulnerability window from 18 hours (ADM 1) to 3 hours (ADM 6). The Strategic index needs 7 days to reach level 1 and 100 days to reach level 5. — [EVE University: Sovnull](https://wiki.eveuniversity.org/Sovnull)
- Upgrades need power and workforce, harvested from planets by Skyhooks; only one upgrade per family per system; installed upgrades cannot be uninstalled, only taken offline (restart costs the startup fee again) or self-destructed. If an attacker wins, hub and upgrades are destroyed. — [EVE University: Sovnull](https://wiki.eveuniversity.org/Sovnull)

**Governance**
- The Council of Stellar Management (CSM) is a player-elected body with ten representatives. It has "no formal authority inside CCP; a voice inside CCP". Voting is single transferable vote; each Omega account active for 30 consecutive days gets one anonymous ballot. Terms are 12 months; since CSM 15 members are limited to three terms. Candidates must be 18+, account held more than 60 days, identity-verified, and able to travel to Iceland. — [EVE University: CSM](https://wiki.eveuniversity.org/Council_of_Stellar_Management)
- CCP's original 2008 post described the CSM as advisory with "no formal power", members sign an NDA, and meet CCP in Iceland. Note this is a 2008 post describing that cycle only. — [CCP: The Council of Stellar Management](https://www.eveonline.com/news/view/the-council-of-stellar-management-1)

**Industry chain**
- Industry covers mining, gas harvesting, manufacturing, research, invention, reprocessing, reverse engineering. "Virtually none of these items are seeded on the market", so players build nearly everything. — [EVE University: Industry](https://wiki.eveuniversity.org/Industry)
- Blueprints: originals (BPO) can be used directly for T1, researched (material efficiency ME, time efficiency TE), copied, or used for invention; copies (BPC) are limited-run and keep ME/TE. Invention turns T1 BPCs into T2 BPCs and needs datacores and decryptors from data sites. Reactions turn moon ore/gas into manufacturing inputs, vital for T2. — [EVE University: Industry](https://wiki.eveuniversity.org/Industry)
- Simplified chain: gather, reprocess/react, research/copy/invent, manufacture in a station or Upwell structure with service modules. — [EVE University: Industry](https://wiki.eveuniversity.org/Industry)

**Market mechanics**
- Each region has its own market; any station or Upwell structure with a market module can access it. Order slots: 5 with no Trade skills, up to 305 with all skills at level 5. — [EVE University: Market](https://wiki.eveuniversity.org/Market)
- Sales tax 7.5% base (about 3.37% at Accounting V), paid to NPC corp SCC; broker's fee 3% base at NPC stations (not refunded if order is cancelled/expires); player structure fees are 0.5% SCC surcharge plus owner's rate. A trader with no standings pays roughly 5.1% to 11% in fees and taxes; maxed about 4.6%. — [EVE University: Market](https://wiki.eveuniversity.org/Market)
- The Market page itself does not discuss ISK sinks as a topic; fees go to NPC corporations or structure owners. — [EVE University: Market](https://wiki.eveuniversity.org/Market)

### Inferences
- Pattern worth borrowing at small scale: "territory strength comes from activity" (ADM) rewards inhabitants, not zergs; a solo dev can fake this as a plot/zone "prosperity" stat driven by player actions.
- Fees paid to NPC entities are the easy money sink; non-refundable listing fees punish spam orders. Cheap to implement (percentage on a trade).
- Sovereignty, timers and an elected council are expensive (large persistent shared world, 24/7 timers, moderation of politics). For a solo dev: skip sovereignty; if wanted, a simple elected "advisory poll" is cheap but only meaningful with an active community.
- Blueprint copy/original and ME/TE research is a cheap, data-driven way to add a deep crafting chain without new code paths.

### Gaps
- No sourced EVE data on the broader economy health (total ISK destroyed, PLEX, monthly economic reports); not fetched.
- No source on EVE's anti-botting/RMT measures.

---

## 2. RuneScape / OSRS: skill system, Grand Exchange, bonds, player-owned houses; plus anti-bot and anti-RMT

### Takeaway
OSRS has 24 skills on a single 1-99 exponential XP curve with a 200M XP cap; the Grand Exchange is an asynchronous order-matching market with buy limits, a 2% tax used as a deliberate sink, and anti-bot gating on new accounts; bonds let real money fund membership while keeping the currency loop inside the game (an anti-RMT strategy). Houses are an instanced, skill-driven (Construction) customisation hub.

### Cited Findings
**Skills**
- 24 skills (15 free, 9 members-only) grouped by Jagex into Combat (7), Gathering (5), Production (6), Utility (6). Level cap 99; XP caps at 200,000,000. Each level needs about 10% more XP than the last; level 92 needs about half the XP of 99. Sailing (released 19 Nov 2025) is the newest skill and the only one exclusive to OSRS. Other proposed skills (Artisan, Warding, Shamanism, Taming) did not pass a poll. — [OSRS Wiki: Skills](https://oldschool.runescape.wiki/w/Skills)

**Grand Exchange**
- Members get 8 offer slots, free players 3. A trade completes when a buy offer meets or exceeds a sell offer, priced at whichever offer was placed first (buyer refunded the difference). Coins/items are collectable from any bank. Buying is capped per item in a 4-hour window (selling is not). — [OSRS Wiki: Grand Exchange](https://oldschool.runescape.wiki/w/Grand_Exchange)
- Most trades carry a 2% tax, capped at 5M coins per item; trades under 50 coins are not taxed. Jagex uses the tax to buy and delete certain items to control supply. — [OSRS Wiki: Grand Exchange](https://oldschool.runescape.wiki/w/Grand_Exchange)
- Guide prices are automated from trade history; Jagex can set prices directly to counter manipulation or scams. New free-to-play accounts cannot sell certain common items (logs, ores, runes) until playtime, quest point and total level requirements are met, to keep botted goods out. — [OSRS Wiki: Grand Exchange](https://oldschool.runescape.wiki/w/Grand_Exchange)

**Bonds**
- Bonds pay for membership in OSRS and RS3; they can be bought with real money (about US$9.99 each) or with in-game coins (about 11.71M on the GE, buy limit 100). 1 bond = 14 days of membership, 20 bonds = 12 months. The wiki calls them the only item purchasable with real money that can also be obtained in game. Prices changed several times, most recently in March 2026. — [OSRS Wiki: Bond](https://oldschool.runescape.wiki/w/Bond)
- Bond bought from Jagex is tradeable; once traded/sold/donated it becomes untradeable; converting back costs 10% of GE value (about 1.17M). Bonds are kept on death even in the Wilderness and cannot be dropped, alched or sold to shops. — [OSRS Wiki: Bond](https://oldschool.runescape.wiki/w/Bond)

**Player-owned houses**
- Bought for 1,000 coins from an estate agent (or free via a miniquest); start in Rimmington and can be moved to eight other cities by Construction level. Entered via portals; rooms placed on a grid growing from 3x3 to 7x7 (24 rooms at level 1 to 38 at level 99). Free rearranging via the House Viewer; only one level above or below ground. — [OSRS Wiki: Player-owned house](https://oldschool.runescape.wiki/w/Player-owned_house)
- Visiting: players without account restrictions can visit any house; ironmen cannot enter others' houses. — [OSRS Wiki: Player-owned house](https://oldschool.runescape.wiki/w/Player-owned_house)

**Anti-bot / anti-RMT history**
- 2007: removing free trade greatly reduced bots, but many changes were reversed in 2011 after better detection. 2011 "ClusterFlutterer" update targeted injection bots (Jagex said it believed these were 98% of bots seen; over 1.5M bots banned recently). Botwatch (Sept 2012) auto-bans macros. Isolating suspected bots on "bot worlds" 385/386 was dropped because bots hopped back. Jagex can roll back skill levels and bank value before banning. — [OSRS Wiki: Macroing](https://oldschool.runescape.wiki/w/Macroing)
- Bots and RTW update: improved detection, 19,075 accounts banned under Rule 7; players buying gold face action under Rule 12 with no warning; 2,300 banned for it in the past week; Jagex says it has "reliable ways to trace this now". Lending items to friends is not counted. — [OSRS Wiki: Bots and Real-World Trading Update](https://oldschool.runescape.wiki/w/Update:Bots_and_Real-World_Trading_Update) (no date shown in the fetched text)
- 16 Sept 2025 post on real-world trading: two-sided approach, supply side (anti-cheat staff versus gold-farming bots) and demand side (harsher on buyers: bans even for a first offence, item confiscation). — [OSRS Wiki: A Message about Real World Trading](https://oldschool.runescape.wiki/w/Update:A_Message_about_Real_World_Trading)

### Inferences
- Bonds are the clearest "legitimise the black market" design: RMT demand is routed into a sanctioned, tradeable item so the real-money price is sunk into membership, not into gold sellers. For a solo dev with no subscription, the equivalent is an optional supporter item; rating medium on design, cheap on code.
- Buy limits, tax-as-deletion, and "new account can't sell commodity items" are cheap anti-bot economy levers (a few config tables). Detection software and ban waves are an ongoing, expensive operational burden; a solo dev should lean on structural limits, not detection.
- The OSRS skill curve (exponential XP, 99 cap, 200M XP) is trivially cheap to replicate (one formula); the content per skill is the expensive part.

### Gaps
- Did not source other RS3-specific details (Ports/Player-owned ports) or the OSRS sailing system's detail; unsourced.
- No fetched numbers on how GE guide price is computed, only that it is automated.

---

## 3. Player shops, vendors, bazaars, barter, trading safeguards

### Takeaway
Sourced evidence in this round is limited to the GE-style asynchronous market (above) and EVE's market fees; direct-trade safeguards (trade windows, confirmation, trade history) and player vendor/bazaar models were not source-backed because fetches were blocked.

### Cited Findings
- OSRS GE: order matching, per-item buy limits, 2% tax, collection at any bank (async trading with no need to meet). — [OSRS Wiki: Grand Exchange](https://oldschool.runescape.wiki/w/Grand_Exchange)
- EVE market: regional orders, non-refunded listing fee, order-slot limits via skills, remote-order skills. — [EVE University: Market](https://wiki.eveuniversity.org/Market)
- Earlier note (already in repo) covers FFXIV retainers as public vendors on large FC estates and ESO guild stores/traders; see the existing files, not repeated here. — see `social_pvp_guild_territory.md`

### Inferences
- A solo dev can get most of the value with one asynchronous auction-house table (listing, tax, buy limit, collect-anywhere) instead of live player shops; cheap to medium, with a small server database but few anti-cheat concerns beyond duplicate-item exploits and listing spam (fees fix spam).
- Barter and direct trade need a two-sided confirm/lock step to prevent bait-and-switch scams: unverified general design knowledge.

### Gaps
- No sourced details on FFXIV retainer markets, WoW/ESO trade confirmation UIs, Black Desert/Ultima Online vendor models, or barter systems.

---

## 4. PvP: FFXIV Frontlines/Crystalline Conflict, WoW rated PvP, Albion faction warfare, GW2 WvW; async/ghost PvP; duels

### Takeaway
FFXIV Crystalline Conflict uses a simple star ladder with a win-streak catch-up and cumulative abandonment penalties; GW2 WvW uses weekly matchups of three worlds with tick-based scoring; Albion faction warfare is voluntary with PvE points. WoW rated PvP, Frontlines specifics, async/ghost PvP and duels were not source-backed.

### Cited Findings
**FFXIV Crystalline Conflict**
- Ranks run Bronze to Ultima; Bronze 3, Silver 3, Gold 4, Platinum 4, Diamond 5 numbered tiers; Crystal/Omega/Ultima use Crystal Points. A win gives a Victory Star, a loss removes one; from the third consecutive win each win grants two stars (not at Crystal). Safety nets exist at Diamond 5 and Crystal 0 points. At Crystal gains depend on the gap versus opponents' average. — [PlayNews: CC Season 21 guide](https://www.playnews.gg/en/guides/final-fantasy-xiv-crystalline-conflict-season-21-guide-rank-reset-and-jobs-reworked-in-7-55)
- Season 21 (patch 7.55) reset: drop five tiers from Season 20 and keep one star; Omega/Ultima restart at Crystal with 100 points. Matchmaking uses a logical data center per region. Abandonment penalties are cumulative (30 min, 90, then 180) and two minutes inactive counts as abandonment. Top 300 (100 in Oceania) get automatic rewards; others claim rewards from an NPC. — [PlayNews: CC Season 21 guide](https://www.playnews.gg/en/guides/final-fantasy-xiv-crystalline-conflict-season-21-guide-rank-reset-and-jobs-reworked-in-7-55) (third-party guide, not an official post)

**GW2 WvW**
- Three worlds fight across four maps (three Borderlands plus Eternal Battlegrounds). Every 15 minutes held structures are totaled into war score: camp 5, tower 10, keep 25, Stonemist Castle 35. Weekly winner has highest war score; matchups use a modified Glicko rating; reset Fridays. Joining auto-levels the character to 80. Rewards include World Experience, Badges of Honor, and Power of the Mists bonuses tied to home-world war score. Siege weapons are player-supplied from stockpiles; respawn is 5 minutes. The wiki has internal inconsistencies (map count, UTC conversion), so treat details with caution. — [GW2 Wiki: World versus World](https://wiki.guildwars2.com/wiki/World_versus_World)

**Albion faction warfare**
- Players join one faction; open-world PvP anywhere; participation voluntary and can leave anytime; faction points also come from PvE (gathering, fishing, AI kills, capturing outposts) and are spent in a faction store (e.g., baby animals raised as mounts). Source is a 2018 launch-era article; later revamps exist (not read). — [GamingOnLinux (2018)](https://gamingonlinux.com/2018/07/the-mmo-albion-online-has-detailed-how-factional-warfare-is-going-to-work)
- A guide site says faction warfare needs no guild, schedule, or expensive gear; safe zones host it, outside is higher reward with full loss on death. It says mechanics change across updates. — [Guild Order: Faction Warfare and the Outlands](https://guildorder.com/games/albion/wiki/faction-warfare-and-the-outlands)

### Inferences
- Star ladder with streak bonus and floor safety nets is trivial to build (a small integer state machine) and avoids needing an MMR model; server burden is matchmaking plus abandon tracking. Rated PvP is only meaningful with enough concurrent players; a solo-dev server likely cannot fill queues.
- Async/ghost PvP (a player's saved build fights as an AI opponent) is my suggestion as the solo-dev-friendly alternative to live queues: no concurrent players needed; main costs are recording builds, deterministic simulation and anti-cheat via server-side resolution. I found no source for named precedents this round (unverified).
- Faction warfare with PvE-earned points (Albion) is a low-friction way to give PvP-curious players a role without forcing open PvP.

### Gaps
- WoW rated PvP (rating brackets, Conquest, seasonal titles), FFXIV Frontlines details, ghost/replay arena examples and duel systems: no sourced material (fetches blocked; one source for WoW pet duels in section 6).

---

## 5. Social tooling: mentor/buddy, chat and social spaces, visiting homes, party/group finders, report/block/moderation

### Takeaway
FFXIV's mentor and Novice Network system is a well-documented model: earned mentor status, a capped shared chat channel with self-policing kicks, and tangible rewards for both sides. Visiting homes is supported in OSRS via portals. Group-finder and reporting tooling were not sourced.

### Cited Findings
- FFXIV Mentors: Battle Mentor needs a defined set of achievements (dungeon, story, etc.); Trade Mentor needs gathering/crafting achievements; register with an NPC. Types: Mentor, PvE Mentor, Trade Mentor, PvP Mentor. — [FFXIV Console Games Wiki: Mentor System and Novice Network](https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network)
- Novice Network: capacity 512 (100 mentors, 412 new adventurers). New adventurers must be invited by a mentor. Mentors can kick others (3-hour ban for mentors, 30 minutes for newcomers) and the kicker, target and reason are visible to the whole channel; repeated misuse can revoke mentor status. — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network)
- "New Adventurer" (Sprout) status ends at 300+ hours and after a story milestone, "Returner" is granted to players away 45+ days with a level 50+ job. Mentor and newcomer in the same area each get 50% bonus adventuring EXP until level 90. Duty Roulette: Mentor is a solo queue for Battle Mentors (level 100, item level 755 as of patch 7.5); roulette milestones give titles ("Mentor", "Mentor of Mentors") and cosmetic items. — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network)
- OSRS house visiting: players without account restrictions can visit any house; ironmen cannot enter others' houses. — [OSRS Wiki: Player-owned house](https://oldschool.runescape.wiki/w/Player-owned_house)

### Inferences
- The Novice Network pattern (earned status, capped channel, public accountable kicks, EXP bonus, titles) is small to build: one chat channel, a flag, a bonus rule. Moderation is delegated to peers, which lowers the solo dev's burden but still requires a report path for abuse.
- Home visiting is cheap if homes are instanced (load the owner's saved layout); open-world plots cost more (scarcity, policing). See `housing_cosmetics_collections_companions.md`.

### Gaps
- No sourced basics on report/block/mute tooling, chat filters, or group-finder (Duty Finder, LFG) implementations.

---

## 6. Personalization: emotes, titles, photo mode, museums/trophy displays, character creation, pet battles, minions, mounts

### Takeaway
Sourced: WoW pet battles (a self-contained mini-game with a type chart and account-wide collection) and GW2's mount system (unique movement abilities unlocked through mastery progression, with account-wide cosmetic skins). Emotes, photo mode, museums and FFXIV minions were not sourced.

### Cited Findings
**WoW pet battles**
- Teams up to three pets; ten families, each is strong against one family (it takes only 67% damage from it) and weak to another (takes 150%); each family has a passive (e.g., Mechanical revives once at 25% health). Pet level cap 25; pets unlock abilities at 1, 2, 4, 10, 15, 20 but bring only three. Qualities poor to rare (upgradeable with Battle-Stones). — [Warcraft Wiki: Pet Battle System](https://warcraft.wiki.gg/wiki/Battle_Pets)
- Wild pets can be captured below 35% health, one capture per battle. PvP queue needs a full living team; queued battles and duels don't alter the real pets' health; duels give no XP. — [Warcraft Wiki: Pet Battle System](https://warcraft.wiki.gg/wiki/Battle_Pets)
- Collection cap was 650 pets as of patch 5.1.0 (old figure; current cap not verified). — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Battle_Pets)

**GW2 mounts**
- Eight mounts (Raptor, Springer, Skimmer, Jackal, Griffon, Roller Beetle, Warclaw, Skyscale), each with a unique traversal ability (Springer-style vaulting, Skyscale flies and hovers and climbs walls, Warclaw is WvW-only). Unlocked through story missions, collections, ranch work and Trade Contracts; abilities gated by Mastery points. — [GW2 Wiki: Mount](https://wiki.guildwars2.com/wiki/Mount)
- Skins from the Gem Store unlock account-wide and are cosmetic only; no mounting in combat; mount health, endurance and damage are independent of gear; any character on the account can use unlocked mounts. — [GW2 Wiki: Mount](https://wiki.guildwars2.com/wiki/Mount)
- Mastery-gated utility skills on all mounts (Bond of Life, Vigor, Faith, Stealth) with recharge times of 30 to 180 seconds. — [GW2 Wiki: Mount](https://wiki.guildwars2.com/wiki/Mount)

### Inferences
- GW2-style mounts are good design for exploration games: each mount unlocks new terrain traversal, which makes the world itself the reward. For a solo dev in Godot, traversal mounts with distinct movement controllers are medium cost (animation plus controller per mount), but they require level design that rewards each ability.
- WoW pet battles show a small, self-contained turn-based layer: cheap-to-medium to implement (a type chart, three-slot teams, deterministic turn resolution) and cheap on the server (can be resolved entirely offline or server-side). A good place for async PvP: duels that don't affect real pets.
- Photo mode, emote wheels, titles and nameplates are standard low-cost features (camera detach, UI) with no anti-cheat burden: unsourced general design knowledge.

### Gaps
- No sourced material for emotes, titles/nameplates, photo mode, museums/galleries/trophy displays, character creation depth, FFXIV minions/companion limits.

---

## 7. Cooperative non-raid goals: community goals and server-wide projects

### Takeaway
Helldivers 2's Major Orders are developer-authored, time-limited community goals with shared rewards; FFXIV Ishgard Restoration (already referenced in the economy note) could not be re-sourced here.

### Cited Findings
- Helldivers 2 Major Orders: time-sensitive community goals (liberating planets, defend campaigns, etc.) that all players work toward; completing one rewards everyone; created manually by the developer to shape the narrative (the article says there is no automated system). Rewards are usually Medals (often 30 to 50) or Requisition Slips, or new content such as mechs; they can take up to a couple of days to arrive. Progress may not register under server strain. The article does not say what happens on failure. — [GamesRadar: Helldivers 2 Major Orders](https://gamesradar.com/helldivers-2-major-orders)

### Inferences
- A community goal is cheap in tech terms (one global counter incremented by player actions, threshold reward), but costly in live-ops/authoring if hand-written like Helldivers. Server burden: a single aggregated counter plus anti-cheat on what counts as contribution (rate limits, per-player caps).
- Passing the goal through a single curated "narrative" gives the dev a free story beat; a solo dev can pre-script a list of goals and rotate them.

### Gaps
- FFXIV Ishgard Restoration mechanics: fetch blocked. See `economy_crafting_life_skills.md` for what was already found.
- No sourced consequences/failure design for community goals.


---

## NOTES FILE: housing_cosmetics_collections_companions.md

# Personalization, Collection and Companion Systems in Large MMORPGs

Research note: coverage is partial. About 20 tool calls were used; several fetches were blocked or returned thin pages. Gaps are listed explicitly. Inferences are marked as such and are not sourced facts.

## How do the best games structure housing/base building (instanced plots, open-world plots, apartments, ships)? Costs and trade-offs?

### Takeaway
Three models appear in the sources. FFXIV uses scarce open-world plots in shared wards, with a lottery and demolition for inactivity. WoW (Midnight) uses persistent instanced neighborhoods, so there is no scarcity. ESO uses instanced homes with a strict per-home furnishing cap, which ZOS tied to memory limits. The trade-off is consistent: open-world plots give social presence but create scarcity and policing; instancing removes scarcity and lets limits be tuned per home tier.

### Cited Findings
**FFXIV (open-world plots, scarce)**
- Four districts (Goblet, Lavender Beds, Mist, Shirogane). Each ward is split into a main division and subdivision with 30 homes each, 60 per ward. 24 wards per district gives 1,440 houses per district and 5,760 per server. — [Icy Veins FFXIV housing guide](https://icy-veins.com/ffxiv/housing-guide)
- Three plot sizes. Plot prices are roughly 3-3.75M gil (cottage), 16-20M (house), 40-50M (mansion), plus permits of 450k / 1M / 3M gil. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Requirements: level 50 in one class, Second Lieutenant Grand Company rank, FC Rank 6 for an FC plot. One personal plot per world and one per Free Company. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Purchases use a lottery (5 days to enter, 4 to confirm). Losing entries are refunded in full. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Relocating costs 30% less than the original plot minimum, and furnishings must be cleared first. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Furnishing limits (indoor / outdoor / vendors / crafting facilities / garden patches): Cottage 200/20/6/4/1; House 300/30/8/6/2; Mansion 400/40/10/8/3. Storeroom limits equal the indoor/outdoor furnishing limits for each plot size; apartments and private rooms get 100 indoor, 0 outdoor. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Cheap tiers exist alongside plots: Free Company Private Chambers (300,000 gil) and apartments (500,000 gil, over 15,000 per server, can be owned alongside a house). — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Estate feature set: Miniature Aetheryte (teleport), Chocobo Stable (FC only), Summoning Bell, Armoire, Orchestrion (changes estate background music), housing vendors, Company Workshop (airships and submersibles for voyages), garden patches that grow crafting materials and cosmetic items, and sharing with up to three friends. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Anti-squatting: estates inactive for 45 days are relinquished, with warnings at 30 and 35 days. Former owners can reclaim 80% of the plot price within 35 days. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)

**WoW Midnight (instanced neighborhoods, no scarcity)**
- Alliance district is Founder's Point; Horde district is Razorwind Shores. Each district is split into multiple persistent instanced neighborhoods. Phasing makes "infinite slots" possible, so every player can have a house. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- Public neighborhoods are the default; players are placed randomly where plots are open. Charter neighborhoods need at least 10 accounts and the owner manages members. Guild neighborhoods need at least 10 accounts and are tied to a guild; leaving the guild loses the house there. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- One house per player per district, shared across the warband. A second house costs 1,000 gold. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- House Level (max 12 as of patch 12.1.0) is driven by housing XP from obtaining new decor. Exterior decor budget runs 200 (Lv1) to 350 (Lv7-12); interior decor budget 910 (Lv1) to 5,975 (Lv12); room budget 19 to 134. Level unlocks include new room shapes (Lv2-5), medium exteriors (Lv8), a weekly "Treasures from Distant Lands" Arcanostorage Sphere (Lv10), and large exteriors (Lv12). — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- Release timeline: early access in patch 11.2.7 (2025-12-02, max level 5); full release in 12.0.0 (2026-01-20, charter neighborhoods, max level 9); 12.1.0 (page dated 2026-08-11) raised max to 12. The 12.0.7 patch raised exterior limits and added outdoor lighting; 12.1.0 lets the entry room move anywhere in the house. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- Interiors use drag-and-place. Default exteriors are racially styled; extra exteriors come from vendors or the Battle.net Shop. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)

**ESO (instanced homes, strict caps tied to performance)**
- Update 49 (released 2026-03-09) was the first furnishing-capacity increase since housing launched in 2017. It applied to Staple (inn rooms, apartments) and Classic (small/medium) homes only; Notable homes (large/manors) were excluded because of memory limits on lower-end platforms. — [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)
- New base / ESO Plus limits for traditional furnishings: Staple 75/150, Classic 250/500, Notable 350/700. ESO Plus doubles base limits. Separate caps exist for "special" items, collectible furnishings, and a population cap (6 / 12 / 24). — [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)
- Source conflict: the article's table lists Notable collectible limits as 55/110 while its comparison text lists Large/Manor as 20/40. Treat the Notable collectible number as unverified. — [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)

**Black Desert (housing as a node/economy layer)**
- Buying a property costs Contribution Points (example 5 CP). Properties are connected in the town map; grey houses unlock only after buying the linked house. Each property has one usage at a time (lodging for workers, storage, workshops, etc.), changing usage costs silver and loses levels, and "Residence" properties are capped at 5. — [Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/)
- Lodging (max level 5) lets you hire extra workers. Storage (max level 5) adds regional warehouse space. Workshops craft goods; upgrading takes time during which the property is unusable. — [Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/)
- Interior decoration uses a "Place Mode" with rotate/move/place. Some furniture gives buffs, and furniture with interior points raises a residence ranking; rank #1 unlocks specialty production nodes. A Star of Nostos item teleports you to your residence. Visiting others uses an Owner List at the door. — [Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/)
- Note: this guide is from 2015; current numbers may differ. Not re-verified for 2026.

**Historical open-world housing**
- Ultima Online had persistent player housing from launch. Malas added space for 1,500 new homes, Age of Shadows let players custom-design homes and doubled housing available per server area, and later expansions added housing tile sets (Samurai Empire, 9th Anniversary "Crystal" and "Shadow" sets). — [Wikipedia: Ultima Online](https://en.wikipedia.org/wiki/Ultima_Online)
- UO's Renaissance (May 2000) split the world into mirrored Trammel and Felucca rulesets, so the same map supports two risk profiles. — [Wikipedia: Ultima Online](https://en.wikipedia.org/wiki/Ultima_Online)

### Inferences
- A single-player or small-scale game gets the benefit of WoW's model (instanced, no scarcity) without needing the server cost, and ESO's tiered caps show a per-home budget is a normal, accepted limit.
- WoW's "decor budget grows with a house level earned by collecting decor" ties housing progression to the collection loop, a design worth copying because it needs only one integer per house.
- FFXIV's cap table scales linearly (200/300/400 indoor), a simple design for tier-based limits.

### Gaps
- Star Wars Galaxies housing, player cities and harvester details: the Wikipedia fetch was blocked and no other source was retrieved. Not covered.
- LOTRO housing (kinship halls, neighborhoods): not retrieved.
- GW2 home instance (nodes, Gold/Hearth): not retrieved. Only wardrobe and dye pages were fetched.
- Actual costs (dev effort, server memory) of these systems: no developer post-mortems found. Only ESO's memory-based reasoning is cited.

## How are cosmetics/transmog/dye systems architected so they scale (data-driven slots, shader tint masks)?

### Takeaway
The scalable pattern is: unlock appearances (not items) per account, apply them as separate layers over stat gear, and treat dye as a separate unlockable with a few channels. GW2 and WoW both made unlocks account-wide; FFXIV added a bulk glamour store plus saved plates.

### Cited Findings
- GW2 Wardrobe: unlocked account-wide at level 6, skins unlock once per account and are then available to every character. Equipping a skin, using it in the Mystic Forge, salvaging it, or storing a consumable all unlock it. The Wardrobe replaced the old transmutation system in the April 2014 Feature Pack; applying a skin still costs a transmutation charge (usually 1), but legendary, achievement and Hall of Monuments rewards are free. — [GW2 Wiki: Wardrobe](https://wiki.guildwars2.com/wiki/Wardrobe)
- GW2 skins apply to a specific item, not an equipment slot. Dyes can be previewed in the Dyes tab before committing. — [GW2 Wiki: Wardrobe](https://wiki.guildwars2.com/wiki/Wardrobe)
- GW2 dyes: an item takes up to four colors, results vary by material (cloth, leather, metal). Dyes are unlocked, not collected as vials, and are shared across the account. 642 dyes total (21 starter, 382 standard, 239 exclusive). Dyes also apply to back items, gliders and mounts. Players can favorite up to eight dyes. Gem Store dye kits contain a random dye from a 25-color pool (19 standard, 6 exclusive). — [GW2 Wiki: Dye](https://wiki.guildwars2.com/wiki/Dye)
- FFXIV Glamour Dresser holds up to 800 glamours (200 at launch, 400 in 5.0, 800 in 6.2). Glamour Plates (saved outfits) are capped at 20 (10 at launch, 15 in 5.0, 20 in 6.1). Plates apply with no extra Glamour Prisms. — [FFXIV Console Games Wiki: Glamour Dresser](https://ffxiv.consolegameswiki.com/wiki/Glamour_Dresser)
- FFXIV mechanics: a Glamour Prism turns gear into a stored glamour, which is then unavailable as gear until restored. Dyes on plate items are applied only when the plate is saved, and outfit glamours lose their dyes when stored. — [FFXIV Console Games Wiki: Glamour Dresser](https://ffxiv.consolegameswiki.com/wiki/Glamour_Dresser)
- WoW collections are account-wide at the Battle.net level for mounts and pets (since Mists of Pandaria), toys (Warlords of Draenor), and transmog appearances (Legion), with Retail and Classic kept separate. — [Warcraft Wiki: Account-wide](https://warcraft.wiki.gg/wiki/Account-wide)
- Godot community resources for palette/color-swap shaders exist, including a "Godot 4.x Color Swap for 3D Mesh Models" (Spatial) and image-driven palette-swap shaders. The listing gives titles and shader types only, not code or quality. — [Godot Shaders: palette swap tag](https://godotshaders.com/shader-tag/palette-swap/)
- Godot grid building add-ons exist (for example Grid Placement for Godot 4). Listing-level only; not evaluated. — [itch.io: Grid Placement](https://chris-tutorials.itch.io/grid-building-godot)

### Inferences
- The pattern implied by GW2 (separate skin from item, up to four dye channels, dye as an account unlock) maps to a data table of appearance IDs plus per-slot channel colors, with a shader that reads an RGBA or channel mask texture to tint regions. This is an inference from the GW2 description, not a documented GW2 implementation.
- FFXIV's growth of dresser and plate caps over patches (200 to 800; 10 to 20) suggests the original caps were a storage and UI decision that could be raised later, so starting small is safe.
- Account-wide unlock plus "unlock on equip" is the cheapest completionism driver: no new currency is needed.

### Gaps
- Real dye-channel texture/shader implementation details from any shipped MMO: not found.
- FFXIV Mirage Prismatic/stain system, WoW dyes: not retrieved.
- Tested Godot tint-mask shader code: only listings were found, not content.

## How do collection/achievement systems drive engagement, and how are they structured technically?

### Takeaway
Tiered, long-tail achievement ladders tied to account-wide collections are the common hook. WoW's pet series is the clearest sourced example.

### Cited Findings
- WoW "Master of Minions" requires 1,000 unique pets and awards 10 achievement points and the Hearthy pet. The series has 17 achievements, with named tiers before and after it (for example Can I Keep Him?, Plenty of Pets, Plethora of Pets, So. Many. Pets., Pet Emporium). — [Warcraft Wiki: Master of Minions](https://warcraft.wiki.gg/wiki/Master_of_Minions)
- WoW ties housing to collecting: House Level XP comes from obtaining new decor. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- ESO has a Housing Catalogue showing limits and furnishings (referenced in the Update 49 article). — [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)
- GW2 shares unlocks account-wide, which makes collections progress shared across alts. — [GW2 Wiki: Wardrobe](https://wiki.guildwars2.com/wiki/Wardrobe)

### Inferences
- A reward at collection milestones (a pet, a title, a decor item) that feeds back into the personalization loop is a cheap way to make completion feel meaningful.
- Technically, a collection can be a set of IDs with unlock flags and an event hook on "acquired"; this follows from the descriptions above but is not a documented implementation.

### Gaps
- Codex/bestiary systems, trophies, museums/galleries (for example FFXIV Island Sanctuary, WoW Archaeology), and photo modes: not retrieved.
- Engagement or retention metrics for collection systems: none found.

## What companion/pet/mount models exist (cosmetic, combat, autonomous, trainable) and what do they cost to build?

### Takeaway
Only limited findings. WoW pets and mounts are account-wide collectibles, and WoW has a 1,000-pet achievement. Most pet, minion and mount design details could not be retrieved.

### Cited Findings
- WoW mounts and pets are account-wide since Mists of Pandaria (some mounts can be character-specific). — [Warcraft Wiki: Account-wide](https://warcraft.wiki.gg/wiki/Account-wide)
- GW2 dyes apply to mounts and gliders, so those are tintable cosmetic layers. — [GW2 Wiki: Dye](https://wiki.guildwars2.com/wiki/Dye)
- FFXIV garden patches in housing grow crafting materials and cosmetic items; the FC Chocobo Stable is estate-only. — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- Black Desert maids and workers are housing-linked NPCs (maids from the cash shop, workers from lodging). — [Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/)

### Inferences
- Cosmetic-only companions are the cheapest tier (follow behavior, idle animations); worker-style autonomous companions (Black Desert) and trainable ones (Companion Chocobo) are costlier because they need state, stats and AI. These costs are reasoned, not measured.

### Gaps
- WoW pet battles rules, FFXIV minion count and Companion Chocobo, GW2 mount mastery abilities: fetches failed or returned nothing relevant.
- Real build-cost data for any of these systems: none found.

## What player-made content and expression systems exist (music, emotes, titles, photo, towns, character creation)?

### Takeaway
LOTRO has the best-documented music system in the sources. Other items were not retrieved.

### Cited Findings
- LOTRO: any class can play instruments, only Minstrels get all of them. Players enter music mode with /music and play ABC-notation files stored locally (/play filename). — [LOTRO Wiki: Music](https://lotro-wiki.com/wiki/Music)
- LOTRO ensemble play: fellowship members each type /play filename sync, then one types /playstart so everyone starts together. Different players can use different instruments and different parts of the song. — [LOTRO Wiki: Music](https://lotro-wiki.com/wiki/Music)
- LOTRO modifier keys (Shift/Control) extend the playable range; Minstrels can mentor others, and Scribe Stance lets them create instruction manuals. — [LOTRO Wiki: Music](https://lotro-wiki.com/wiki/Music)
- FFXIV Orchestrion can change estate background music (an estate-level audio option). — [Icy Veins](https://icy-veins.com/ffxiv/housing-guide)
- FFXIV Bard Performance mode: search results point to community tooling such as MIDI converters (midi2ffxiv, TBbard), and a community guide; official details and limits were not retrieved. — [pkg.go.dev: midi2ffxiv](https://pkg.go.dev/github.com/m13253/midi2ffxiv), [GitHub: TBbard](https://github.com/isalin/TBbard) (listing-level only)

### Inferences
- Both LOTRO and FFXIV use outside-game files (ABC / MIDI) as the input format, which means players can create content without the developer building a composition UI.

### Gaps
- Emotes, titles and nameplates, photo mode, player-run cities, SWG details, and character creation depth: not researched in the time allowed.

## What can be built cheaply first and expanded later without a rebuild? (solo dev, Blender -> GLB -> Godot)

### Takeaway
Everything in this section is inference from the findings above plus general knowledge; there is no sourced solo-dev case in this note. The recurring design lesson is that caps and tiers were raised later in live games (FFXIV dresser and plates; ESO furnishing limits), so start with small numbers behind data.

### Cited Findings
- FFXIV raised dresser capacity from 200 to 800 and plates from 10 to 20 over several patches. — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Glamour_Dresser)
- ESO's furnishing caps stayed fixed from 2017 to 2026 and were tied to memory on low-end platforms. — [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)
- WoW uses a numeric decor budget per house level instead of a flat item count. — [Warcraft Wiki: Housing](https://warcraft.wiki.gg/wiki/Housing)
- Godot has community palette-swap and grid-building resources (listing-level). — [Godot Shaders](https://godotshaders.com/shader-tag/palette-swap/), [itch.io](https://chris-tutorials.itch.io/grid-building-godot)

### Inferences (cheap-to-expensive ladder; not sourced)
1. Cheapest: one instanced home, a grid-snapped placement list saved as an array of {item_id, position, rotation}, and a per-home budget integer (FFXIV/WoW pattern).
2. Data-driven cosmetics: a table of appearance IDs per slot, unlocked flags per save, and one tint shader reading a mask for up to four channels (GW2 pattern).
3. Collections: ID sets with unlock flags and tiered achievements that grant decor or titles (WoW pattern).
4. Mid: saved outfit slots (FFXIV plates), cosmetic follower companions, and mounts as a tintable layer.
5. Expensive: open-world plots with scarcity, worker/autonomous companions (Black Desert style), player-run towns, and sharing/visiting, which need networking or heavy state.
6. Avoid for a solo project first: scarcity systems (lotteries, demolition), cash-shop dye kits, multi-faction neighborhoods.

### Gaps
- No verified Godot 4.7-specific information was retrieved (GridMap, MultiMesh, shader performance with many placed items).
- No cost estimates (hours, art budget) from any developer source.


---

## NOTES FILE: liveops_retention_qol.md

# Live-ops, retention, seasons, QoL and accessibility in large MMORPGs / live-service games

(Research date 2026-10-11. Project-neutral design notes. Source quality varies; weak sources are flagged. Several searched topics returned only headlines, so those are listed in Gaps rather than guessed.)

## 1. Which retention structures are healthy vs predatory, and what do players respond well to? (seasons, leagues, passes, dailies/weeklies, community goals)

### Takeaway
Players respond best to seasonal "fresh start" structures that fork off the permanent game (PoE leagues, OSRS Leagues), to non-expiring or purely cosmetic passes (Helldivers 2 Warbonds, Deep Rock Galactic), and to short self-contained sessions. They resent expiring passes, hard weekly gates that waste playtime, and decay/FOMO systems that punish absence (Destiny 2, ranked Apex, WoW weekly crest caps / Vault).

### Cited Findings
**Seasonal / league models**
- PoE challenge leagues are a "fork, not a wipe": characters/items migrate to permanent Standard when a league ends; each league starts at zero supply so item/currency signal value is restored, and balance changes land for everyone from a common start. New mechanics are trialled in a league and only the validated ones get merged (Abyss cited as a success). Stated goal: content people return to "every few months". (Opinion piece, no retention numbers.) — [Game Wisdom](https://game-wisdom.com/general/design-philosophy-behind-poe-2s-seasonal-model-resetting-everything-works)
- PoE league mechanics are decided case by case at league end whether they enter the base game. Bestiary (2018) was NOT kept: GGG cited ongoing interface/support burden, mismatch with core gameplay (would need tutorial text for new players), and crafting rebalancing upkeep. Players were largely relieved. (2018 article.) — [Mein-MMO](https://mein-mmo.de/en/this-is-why-the-bestiary-league-from-path-of-exile-is-leaving-and-how-fans-are-reacting,233010/)
- PoE co-founder Chris Wilson: economic integrity first; progression should not be "purchased, botted, exploited, or obtained by socially engineering" customer support; resetting games create short-term economies so fairness matters more; roll back economy-breaking bugs and compensate with cosmetics rather than power; pay-to-win makes quick money but hurts live-service longevity; he called letting paid streamers skip login queues at an expansion launch a mistake. — [Notebookcheck](https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html)
- OSRS seasonal Leagues: self-contained alternate world, ~6 weeks (per one fan guide), mechanics differ every iteration (Twisted 2019, Trailblazer 2020, Shattered Relics 2022, Trailblazer Reloaded 2023, Raging Echoes 2024), announced 2-3 months ahead; rewards carried to main account are cosmetic (trophies, untradeable outfits, pets) plus reward-shop currency. — [Guild Order](https://guildorder.com/games/osrs/wiki/seasonal-leagues) (secondary fan guide; ~6 weeks conflicts with the wiki below)
- Raging Echoes League ran 27 Nov 2024 to 22 Jan 2025 (8 weeks), all Ironman; XP multiplier 5x rising to 8x/12x/16x by tier; drop-rate and minigame-point boosts by tier; relic choices unlocked at League Point thresholds (0/750/1,500/2,500/5,000/8,000/16,000/25,000); start in two regions and unlock up to three more at 90/200/400 completed tasks. — [OSRS Wiki](https://oldschool.runescape.wiki/w/Raging_Echoes_League)
- Seasonal Deadman (OSRS): temporary separate server; early seasons ~4-5 weeks; later named modes (Reborn 2021, Apocalypse 2023, Armageddon 2024, Annihilation Jan-Feb 2026) ~2-3 weeks and roughly annual; top 2,000 invited to a finale on fresh accounts; finale formats shrank from open-world fog/safe-zone to 1v1 arenas; sigils/breaches added as per-season twists; cash prizes (final survivor $20,000 in early era). — [OSRS Wiki Deadman Seasonal](https://oldschool.runescape.wiki/w/Deadman_Seasonal)
- WoW Midnight Season 2 (live 18 Aug 2026 per source): Great Vault fills via M+/raid/other content, pick ONE reward at weekly reset, rest vanish; per-track crest currency with a weekly cap that starts at 100 and rises by 100 each week; catch-up exists for alts/latecomers but only to the "floor" of current content. Player complaints: progress feels capped, bad vault rolls waste a week, extra playtime can't speed upgrades. Source also sells boosting services, so treat its framing as commercially motivated. — [AllClash](https://www.allclash.com/wow-midnight-season-2s-gearing-treadmill-why-progress-feels-capped/)
- Diablo 4 Reliquary (battle pass): time-limited per season, cosmetic rewards; players say they skip it because they can't guarantee finishing; many cite non-expiring models (Marvel Rivals, Helldivers 2, Arc Raiders) as preferable; old pass armor often unusable by new classes. Community discussion, Blizzard hasn't responded. — [Icy Veins](https://www.icy-veins.com/d4/news/diablo-4-battle-pass-model-questioned/)

**Battle pass ethics**
- Non-predatory pass rules: price against value, no manufactured urgency, player-paced, finishable through normal play, don't exploit sunk cost/"unfinished" discomfort, keep optional. (Qualitative, no numbers.) — [Bugnet](https://bugnet.io/blog/how-to-design-a-battle-pass-thats-not-predatory)
- Busy-adult analysis: passes often assume 150-200 hours in a 60-90 day season; at three 45-min sessions/week a player finishes ~30-40%. Helldivers 2 Warbonds never expire; Deep Rock Galactic cosmetic seasons don't affect gameplay; DRG/Warframe have no decaying ranked mode; Destiny 2 and ranked Apex rank worst (accumulating seasonal content, rank decay). Its three tests: catch up in ~5 minutes, core loop satisfying without seasonal goals, quitting mid-session costs nothing. (Opinion/listicle source; the 150-200h figure is unsourced within it.) — [Two Average Gamers](https://www.twoaveragegamers.com/live-service-games-busy-adults-2026/)

**Community goals / server-wide projects**
- Helldivers 2 Major Orders: hand-authored (not automated) community-wide objectives that drive the galactic-war narrative; everyone gets a reward (often 30-50 Medals) when the community completes it; Personal Orders are separate dailies. Known issues: progress display lags under server strain, rewards can take up to a couple of days. — [GamesRadar](https://gamesradar.com/helldivers-2-major-orders)
- Arrowhead later changed Major Order rewards so only players who logged in during the campaign get them (previously anyone who launched later got them), to "align reward distribution with active participation". — [FRVR](https://frvr.com/blog/helldivers-2-makes-huge-major-order-change/) (secondary)

### Inferences
- Healthy pattern = reset/fork with permanent-account consolation (cosmetic titles, shop currency, merged mechanics) so time is never "lost". Predatory pattern = expiring paid progress + weekly gates that pay out only if you show up on schedule.
- Cheap-for-solo variants: a "season" can be a modifier ruleset + fresh-character ladder + cosmetic trophies, 6-8 weeks, announced 2+ months ahead. Mechanic experiments can be tested in seasons and merged only if they survive, which doubles as a content-validation pipeline (PoE).
- Good community-goal design: cooperative threshold goal, hand-authored fiction, reward for everyone who participated, unlockable permanent content as the prize; avoid rewarding absentees AND avoid punishing late joiners (the Helldivers change shows tension; a "participated at least once during window" check is simplest).
- Weekly caps should be soft (diminishing returns / rested-style banking) rather than hard walls, because the WoW complaints are about wasted extra play and wasted bad rolls (bad-luck protection would address this).

### Gaps
- No primary source found on WoW rested XP rules/numbers or WoW's official stated seasons philosophy (search returned only forum/news headlines).
- No hard retention data from any studio on league/season effects; all claims are qualitative.
- FFXIV daily/weekly cap design (tomestone caps, Challenge Log) not researched in this pass.
- Warframe, GW2 and Destiny daily/weekly systems only touched via the busy-adult article.

## 2. What is a realistic live-ops cadence and content plan for a solo developer?

### Takeaway
Plan in phases (stabilize, QoL, one major update, then a sustainable rhythm), publicly commit to a slow-but-regular cadence like "every 4-6 weeks", favor high-impact low-effort content (modifiers, cosmetics, challenge modes) and move to maintenance mode when updates stop driving re-engagement.

### Cited Findings
- Suggested indie phases: Month 1 daily review/forum checks, hotfix within a day or two, 1-2 stability patches; months 2-3 settings/control/UI QoL and small optional content; months 4-6 one meaningful update timed to a sale; months 7-12 monthly or bi-monthly patches plus one more content update. — [StraySpark](https://www.strayspark.studio/blog/liveops-indie-developers-post-launch)
- Same source: favor difficulty modifiers, cosmetics, item variants, challenge modes, photo mode; avoid engine upgrades/ports mid-cycle; use a beta branch for 2-5 days before promoting a major patch; prioritize feedback by (players affected x severity) in a spreadsheet; batch community replies to morning/evening; schedule no-work days; set public expectation like "updates every 4-6 weeks"; low-effort events = reskinned holiday cosmetics, timed challenges, modifier weekends; go to maintenance mode when retention plateaus or revenue per update falls. (Single commercial blog; reasonable but unverified.)
- Valheim (small studio, Iron Gate): updates slow because systems are tightly coupled (one creature touches drops, resources, crafted items); team deliberately stays small; pacing is a balance since too fast burns players out and too slow feels stale; devs apologize openly for slowness; promised players can keep saves/worlds at 1.0. — [PCGamesN](https://www.pcgamesn.com/valheim/updates-slow)
- FFXIV runs on a major-patch rhythm with free-login campaigns for lapsed players around patch releases (e.g. October 2024 campaign ahead of 7.1). — [Esports.net](https://www.esports.net/news/gaming/ffxiv-2024-free-login-campaign) (headline only; details not fetched)
- OSRS announces Leagues 2-3 months ahead (see Q1) and runs an annual calendar of community-focused events (25th anniversary calendar). — [Jagex news](https://www.jagex.com/news/old-school-runescape-celebrates-franchise-s-25th-anniversary-with-a-packed-calendar-of-community-focused-content-and-event) (headline only)

### Inferences
- Realistic solo order of ship: (1) stability + telemetry + QoL; (2) cosmetic/title/trophy sink and collections; (3) one repeatable "season" wrapper (modifier + ladder) reusing existing content; (4) community goal framework; (5) new zones/story only as occasional big drops. Ship tools that generate content (modifiers, procedural events, data-driven quests) before hand-authored content.
- Data-driven content (JSON/resource files for quests, items, events) is the single largest multiplier for solo cadence and also enables modding (Q5).
- Keep a "kill list": like PoE's Bestiary, don't merge a mechanic that creates permanent UI/tutorial/balance upkeep.

### Gaps
- No verified solo-dev postmortem with actual hours-per-update or revenue found (Vampire Survivors / Valheim searches returned only roadmap news).
- No primary FFXIV or WoW cadence data (patch length in weeks) retrieved.

## 3. Which QoL / accessibility / onboarding features are cheap early but expensive to retrofit?

### Takeaway
Remappable input, scalable UI/text, settings persistence, not relying on color or sound alone, separate audio buses, and data-driven UI should be designed in from day one; Godot 4.5+ adds experimental AccessKit screen-reader support. Onboarding systems for newcomers and returners (mentors, duty-support-style NPC help, free-login events) are proven retention levers.

### Cited Findings
**Game Accessibility Guidelines (basic tier)**
- Starting points: remapping, readable default text size, don't convey essential info by color alone, clear subtitles/captions for all important speech, wide difficulty choice, high contrast text/UI. — [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/)
- Motor: adjustable game speed, haptics toggle/slider, large well-spaced targets, sensitivity options, all UI reachable with the same input as gameplay, simple controls or a simpler alternative. Cognitive: avoid flicker, let players advance text at their own pace, interactive tutorials, simple language, quick start without deep menus. Hearing: don't rely on sound alone; separate volume for effects/speech/music. General: save and remember all settings, explain accessibility features in-game, solicit feedback. — same source.

**Godot**
- Godot 4.5 added screen-reader support via AccessKit (Control nodes expose accessible descriptions; still experimental, editor coverage incomplete), SDL3 gamepad driver, `focus_behavior_recursive` / `mouse_behavior_recursive` on Control, FoldableContainer, stacked Label effects. — [Godot 4.5 release](https://godotengine.org/releases/4.5/) (the user's project is 4.7; check current 4.x notes for later changes, not retrieved)

**QoL examples from big games (as found)**
- Auto-loot, bank search/filter, UI customization: no authoritative source retrieved in this pass; see Gaps.

**New player / returner / mentor**
- FFXIV Mentor System (Patch 3.2, Feb 2016): mentor status is earned (e.g. level 60 in tank, healer and DPS, 1,000+ dungeons/trials, 300+ commendations, or crafting/gathering equivalents); Novice Network chat channel on each world open only to mentors and players with under 40 hours played, invites only by mentors (blocks real-money traders); shared bonus EXP in party; Duty Roulette: Mentor with matching priority; crown/sprout icons; modest rewards (titles/achievements) on purpose so people don't mentor for prizes; no in-game rating, encourage thanks. — [PlayStation Blog](https://blog.playstation.com/?p=169035)
- FFXIV free login campaign example: 4 free days for owners with no active sub and 30+ days inactive; paired with patch 6.1 extending Duty Support (NPC party) to A Realm Reborn dungeons so returners could enter immediately; earlier launch influx forced server closures. — [PCGamesN](https://www.pcgamesn.com/final-fantasy-xiv/free-login-event)
- GDC RuneScape talk summary: retention is as much winning back lapsed players as preventing churn; covers content, community events and communications for returners (details only in the video). — [Game Developer](https://gamedeveloper.com/design/video-retaining-player-retention-in-i-runescape-i-)
- Busy-player test: "catch up on changes in ~5 minutes" (see Q1). — [Two Average Gamers](https://www.twoaveragegamers.com/live-service-games-busy-adults-2026/)

### Inferences
- Cheap early / costly retrofit: input abstraction with action names (Godot InputMap), rebind UI with save; UI built with Control containers and theme-based font scaling; colorblind-safe palette plus shape/icon redundancy (not a post-hoc filter); subtitle/caption system routed through a single "speak/sfx event" call; audio buses; hold-vs-toggle options for every held input; text/tutorial pacing; "what's new since you left" panel; inventory search/sort/auto-stack designed into the data model; autosave and settings persistence; localization-ready strings (Godot translation preview exists).
- Returner systems for a solo dev: "welcome back" summary + catch-up currency/boost that expires only on use, not on a timer; scaling/help-NPC for old content (Duty Support analog); a mentor channel can start as a simple tagged global chat with a title reward.
- Newcomer chat gating (hours-played limit) is a cheap anti-RMT trick.

### Gaps
- Intermediate/advanced accessibility guideline list could not be fetched (permission timeout); aim assist, UI scaling specifics unverified here.
- No primary sources found for macros/addons-as-QoL, controller support best practice in MMOs, WoW rested XP, or inventory/bank design patterns.
- Official 4.6/4.7 Godot accessibility changes not checked.

## 4. Which monetization / sustainability models fit a small indie online game, and what are the risks/lock-ins?

### Takeaway
Buy-to-play with cosmetic-only extras (GW2 model) or a one-time purchase plus optional cosmetic seasons fit small teams; pay-to-win and expiring paid passes are the main player-hostility triggers. A paid entry price also helps moderation/anti-cheat.

### Cited Findings
- GW2 went buy-to-play on 29 Aug 2015: core game free, expansions paid, gem store described as mostly cosmetic and unchanged; free accounts get limited storage, whisper throttle (~30 s between new conversations) and WvW locked until level 60. ArenaNet's goal: players "just have to buy one thing." — [PC Gamer](https://www.pcgamer.com/uk/guild-wars-2-core-game-is-now-free)
- Wilson (PoE): pay-to-win trades long-term health for short-term revenue; compensate with cosmetics, never power. — [Notebookcheck](https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html)
- Players accept: cosmetic passes that never expire (Helldivers 2 Warbonds, DRG). Players resent: expiring passes in a full-price game (Diablo 4 Reliquary). — [Icy Veins](https://www.icy-veins.com/d4/news/diablo-4-battle-pass-model-questioned/)
- WoW addon policy: addons must be free and cannot solicit donations in-game or show ads (since Patch 3.1). — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Addons)
- Anti-cheat link: a paid entry raises the cost of creating new accounts after a ban. — [Mirror docs](https://mirror-networking.gitbook.io/docs/faq/cheating)
- FFXIV subscription / free-login model: see Q3 (sub exists; lapsed owners get time-limited free logins).

### Inferences
- Lock-ins: subscription needs a steady content treadmill (hard for solo); F2P needs large player base for conversion; selling anything with gameplay power makes later removal impossible; refunds/chargebacks and payment/tax compliance add admin; server costs are recurring so one-time pricing needs an eventual cost plan (optional supporter pack, cosmetic expansion).
- Healthy ladder for a small game: one-time price -> cosmetic packs/supporter tiers -> paid expansions; never sell power, never expire what was bought, no loot-box randomness.
- Cost-vs-performance flag: cosmetics reuse existing art pipelines (palette swaps, accessories) so cost per sale is low.

### Gaps
- No quantitative conversion/ARPU benchmarks for small online games retrieved.
- No source on Steam/payment-platform fee changes or regional pricing/loot-box law as of 2026.
- Subscription economics (FFXIV, WoW) not sourced.

## 5. How do modding / UGC systems extend a game's life and what do they cost to support?

### Takeaway
Mods/addons multiply content and fix UX gaps for free, but need a stable data-driven API, versioning policy, and a distribution channel; discovery and quality control become the problem, and large modding changes can produce community conflict (WoW Midnight combat-data restrictions).

### Cited Findings
- WoW addons are Lua + XML that augment or replace the UI; "taint" protection blocks addons that interfere with Blizzard's protected UI (since Patch 2.3, with a taint log to find culprits); addons not updated for the latest minor patch show "out of date" and don't load by default (players must opt in, reset each client patch); policy since 3.1: free only, no ads/donation solicitation. Claim (unsourced on the page): in Midnight addons can no longer access most combat data inside instances, causing community debate about boss mods/WeakAuras. — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Addons)
- Garry's Mod: Garry Newman said Steam Workshop would remove a roughly $7,000/month website cost and make installs easier for both devs and players (fewer zip-file support issues); Wiremod cited as a community project that changed the game and inspired official additions. — [PCGamesN](https://www.pcgamesn.com/article/garry-steam-workshop-will-save-me-seven-thousand-pounds-month)
- 2012 PC Gamer view: Workshop gives one-click install, ratings, tags, collections, creator comment threads; small mods (balance tweaks, dungeons, reskins) matter as much as total conversions; main problems are proliferation and discovery; Valve said top TF2 modelers earned "hundreds of thousands of dollars"; paid mods predicted. — [PC Gamer](https://pcgamer.com/modding-is-amazing-again) (2012, dated)
- The Steam paid-mods experiment of 2015 drew backlash (headline only retrieved). — [Cinemablend](https://cinemablend.com/games/Steam-Now-Charges-Mods-71519.html)

### Inferences
- Cheap enablers for a Godot solo dev: keep game content in loadable resources/JSON, use Godot's PCK/resource pack loading for mod bundles, version the data schema, expose a documented mod folder, ship a "mods disabled" safe mode and a log of loaded mods.
- Cost drivers: API stability promises, breaking changes every patch, security (sandboxed data-only mods are far safer than script mods), curation/moderation of workshop content, and legal/IP terms for user content.
- For an online game, allow mods client-side only for UI/cosmetics (WoW addon model, taint/secure boundary) and keep gameplay authoritative on the server; data-only content mods suit single-player/private servers.
- Free-only addon policy (WoW 3.1) avoids creating a paid-mod ecosystem to moderate.

### Gaps
- No sourced figures on support cost, mod counts or retention impact from mods.
- Godot-specific mod-loading docs not retrieved.
- Bugnet "support game modders" page returned no content.

## 6. Analytics/telemetry, moderation and anti-cheat/security basics for a small online game

### Takeaway
Track a handful of retention/funnel/crash metrics with minimal, pseudonymized, opt-out-able data; keep the server authoritative and validate every client command; detect silently, act later; add report buttons and chat tools before worrying about heavy anti-cheat.

### Cited Findings
**Telemetry**
- Core metrics: DAU/MAU, session length, sessions per user, D1/D7/D30 retention (called the most important), feature usage, completion rates, time to first key action; technical: crash rate, load time, frame rate, device/OS distribution, latency. Track few metrics tied to goals, avoid vanity metrics, segment. — [Wayline](https://www.wayline.io/blog/essential-game-analytics-metrics-track)
- Privacy: treat IP, hardware fingerprints, persistent IDs, platform IDs and device names as personal data; choose legitimate interest (documented, with working opt-out) or explicit opt-in consent (no pre-ticked box; don't init SDK before consent); hash IDs with a server-side salt; minimize fields; delete raw reports with personal data after ~90 days; add in-game opt-out; keep privacy policy specific and updated; not legal advice. — [Bugnet GDPR](https://bugnet.io/blog/crash-reporting-gdpr-indie-games)
- Live-ops note: watch D1/D7/D30 and where players quit; pair numbers with feedback. — [StraySpark](https://www.strayspark.studio/blog/liveops-indie-developers-post-launch)

**Anti-cheat / security**
- "Never trust the client"; validate every command (slot exists, amount <= owned); minimize client authority; server-side speed checks with ~10-15% tolerance; interest management vs wall hacks; make reverse engineering costly not impossible; detect silently and delay punishment; look for bot patterns (nonstop play, identical routes), report button, honeypot monsters; paid entry as friction. — [Mirror Networking docs](https://mirror-networking.gitbook.io/docs/faq/cheating)
- Economy protection: roll back and compensate with cosmetics; purge cheater-acquired items/accounts; don't give paid advantages at launch (queue skipping mistake). — [Notebookcheck](https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html)
- FFXIV Novice Network restricts invites to mentors specifically to block real-money traders (see Q3).
- GW2 free-account whisper throttle (~30 s) deters spam (see Q4).

### Inferences
- Moderation minimum viable set: report button with chat log snapshot, mute/block, newcomer-gated or rate-limited chat, profanity filter option, ban/shadow-mute admin command, audit log of economy transactions for rollbacks.
- Cheap telemetry stack: log events locally/server-side, aggregate, discard raw IDs; no third-party SDK needed to start.

### Gaps
- No source on moderation tooling, community-management staffing, or report-handling workflows specific to MMOs.
- No source on anti-cheat middleware options (EAC, etc.) or their costs for indie use.
- No verified Godot-specific netcode security guide retrieved.


---

## NOTES FILE: progression_quests_exploration.md

# MMORPG progression, quest, exploration and open-world content systems (solo-dev lens)

Scope note: ~27 tool calls. Several URLs fetched successfully came from search results. Four fetches (GW2 wiki /Dynamic_event, FFXIV FATE, EVE University Skills_and_Skill_Training, Triple_Triad wiki) were blocked by a permission prompt when the URL had not appeared in search results; I re-ran searches and fetched the surfaced URLs instead. Anything under "Inferences" is my own design reasoning, not sourced. Items I could not source are in "Gaps". Page text was treated as data only.

## 1. What are the main progression/skill models and their trade-offs for balance and content cost?

### Takeaway
Four models dominate: (a) use-to-level skills (RuneScape, ESO skill lines), (b) time-gated passive training (EVE), (c) point-buy trees/boards (PoE tree, ESO morphs and skill points), and (d) level-scaling/sync layered over any of them (FFXIV, GW2). Use-to-level is cheapest to author but exponential curves and per-skill content needs drive hidden cost; trees are cheap in content but expensive in balance; sync systems are what let one piece of content serve many levels.

### Cited Findings
**Use-to-level (RuneScape / OSRS)**
- OSRS XP curve is exponential: early levels need ~10% more XP than the previous; from about level 30 XP needed doubles roughly every 7 levels; level 92 (6,517,253 XP) is about half of level 99 (13,034,431 XP) — [OSRS Wiki Experience table](https://oldschool.runescape.wiki/w/Experience_table)
- XP per skill is stored as a 32-bit signed integer with one decimal place, capping at 200,000,000 XP; players track "virtual levels" past 99 (level 126 = 188,884,740 XP) — [OSRS Wiki Experience table](https://oldschool.runescape.wiki/w/Experience_table)
- Level 85 needs only about a quarter of the XP of level 99, so the last stretch is a long-term sink — [OSRS Wiki Experience table](https://oldschool.runescape.wiki/w/Experience_table)

**ESO skill lines (use-to-level + point-buy hybrid)**
- Skill lines advance by using their skills; at least one active skill from the line must be slotted on the bar in use when XP is gained — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)
- Line categories: Class (3 per class), Weapon (6; must hold the matching weapon), Armor (3; more pieces worn = faster), Racial (1 per race, tied to character XP level), World (6, unlocked via quests/items), Guild, Alliance War (PvP), Crafting (7), Dungeon (temporary) — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)
- Active skills rank up through use over four ranks, then can be Morphed into one of two versions for one skill point, then gain four more ranks — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)
- Loadout is limited: two bars of five active skills plus one ultimate each; weapon swapping at level 15 adds the second bar — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)
- Skill points come from many content types (level-up 64, main quest 11, skyshards 113 base + 68 DLC/chapters, Alliance War ranks 50, dungeon completions); the page totals about 533 — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills). This means exploration collectibles feed progression directly.
- Respec: Rededication Shrine at 50 gold per point (cost scales with total points acquired) or a Crown Store scroll — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)

**EVE time-based training**
- Skills train in real time, even logged off; one queue, next skill auto-starts — [EVE University Skills](https://wiki.eveuniversity.org/Skills)
- Skill cost = rank multiplier x base (Level I of a 1x skill = 250 SP, Level V = 256,000 SP; a 2x skill needs 500 SP for Level I) — [EVE University Skills](https://wiki.eveuniversity.org/Skills)
- Each skill has primary and secondary attributes; speed is roughly Primary + Secondary/2 SP per minute; attributes change via implants and limited neural remaps — [EVE University Skills](https://wiki.eveuniversity.org/Skills)
- Diminishing returns: later levels give less benefit per time, so the guide suggests stopping at III or IV for many skills; alpha clones are capped in skills and training speed — [EVE University Skills](https://wiki.eveuniversity.org/Skills)
- Skill points can be extracted/injected as items (Skill Extractor / injectors) — [EVE University Skills](https://wiki.eveuniversity.org/Skills)

**Albion Online Destiny Board (limited source)**
- Developer stated rationale (2014): previous progression was too linear (finish tasks, rush to next); the Board lets players go deeper into a chosen area such as combat or a craft — [Engadget 2014](https://www.engadget.com/2014-06-04-albion-online-redefines-character-progression-through-the-destin.html). Mechanics (mastery, fame, node rules) were not in that article; see Gaps.

**Path of Exile passive tree**
- 2015 change: open jewel sockets on the tree (about 24 at the time) let players modify the tree; jewels can have radius effects, thresholds (e.g. 60 intelligence in radius), and redirect radius passives to minions — [MassivelyOP 2015](https://massivelyop.com/2015/04/10/path-of-exile-reveals-act-iv-opens-the-passive-tree-to-modification/)
- Chris Wilson's stated intent: make the tree dynamic; players look for nodes "that could apply to you with the right twist" — [MassivelyOP 2015](https://massivelyop.com/2015/04/10/path-of-exile-reveals-act-iv-opens-the-passive-tree-to-modification/)
- That change was tested with fresh characters so balance could be judged progressively — [MassivelyOP 2015](https://massivelyop.com/2015/04/10/path-of-exile-reveals-act-iv-opens-the-passive-tree-to-modification/)

**Level scaling / sync (FFXIV)**
- Level Sync lowers level and removes actions above the synced level (Role Actions remain), scales HP/damage/healing, caps item level (class level 50 caps item level at 130), strips materia melds, and never scales up — [FFXIV Console Games Wiki Level Sync](https://ffxiv.consolegameswiki.com/wiki/Level_Sync)
- Rationale: consistent difficulty at any level so mixed-level groups can play together; unsyncing lets over-leveled players solo old duties quickly — [FFXIV Console Games Wiki Level Sync](https://ffxiv.consolegameswiki.com/wiki/Level_Sync)
- Applies to duties, instanced quest combat, FATEs (sync to 5 levels above FATE level), and Eureka via an Elemental Level cap — [FFXIV Console Games Wiki Level Sync](https://ffxiv.consolegameswiki.com/wiki/Level_Sync)
- Some zones (Bozjan Southern Front, Zadnor) scale all characters to level 80 in both directions — [FFXIV Console Games Wiki Level Sync](https://ffxiv.consolegameswiki.com/wiki/Level_Sync)

**GW2 event/reward scaling**
- Players 10+ levels below an event's level cannot participate; players at the event's level get 7% of their next-level XP from one dynamic event — [GW2 Wiki Dynamic event](https://wiki.guildwars2.com/wiki/Event)

### Inferences
- Use-to-level has the lowest authoring cost (one XP table plus per-action XP hooks) but needs every action to be "trainable" and balanced for XP/hour; the exponential curve (OSRS) is mostly a pacing knob that can be one formula in data.
- ESO shows a cheap hybrid: two-stage ranking (use-to-rank, point-buy morph) gives builds without authoring many unique trees; categories (weapon/armor/world/crafting) are reusable "skill line" containers.
- EVE-style real-time training is nearly free to build (timestamps + queue) but is an offline/monetization mechanic; for a single-player game it is likely unwanted. A cheap analog is "downtime/expedition timers".
- Sync/scaling is the single biggest content-reuse lever; implement stats as a layered modifier stack computed from (base + level curve + gear + sync cap) so scaling is a recomputation, not a rewrite.
- Trees/boards (PoE) are cheap in content but expensive in balance testing; jewels that alter radius effects explode combinatorics, so for a solo dev a smaller node set with tagged modifiers is safer.

### Gaps
- Albion Destiny Board mechanics (mastery, fame, node rules), FFXIV job-swapping details, GW2 weapon-skill/specialization details, and WoW talent tree design were not retrieved from primary sources in the budget.
- No 2026-specific updates retrieved for these systems.

## 2. What quest and exploration structures give the most replayable content per hour of developer effort?

### Takeaway
Collectible-style exploration (GW2 map completion, FFXIV Sightseeing Log, ESO skyshards) is data-driven and cheap per entry: a position, a trigger and a reward. Quests are costlier; Blizzard's own design talk argues for clear tasks, short text, multiple routes, and strong feedback UI.

### Cited Findings
**Exploration checklists**
- GW2 map completion requires visiting all points of interest, vistas and waypoints, and completing all renown hearts and hero challenges; repeatable hearts need one completion; reward is a bonus chest scaled by zone level; world completion gives 2 Gifts of Exploration, a gold star, a title, and 20 achievement points; each zone achievement is worth 25 points — [GW2 Wiki Map completion](https://wiki.guildwars2.com/wiki/Map_completion)
- Zones that later gain waypoints/POIs require revisits to keep world completion, causing support issues; some players missed rewards and needed to revisit maps — [GW2 Wiki Map completion](https://wiki.guildwars2.com/wiki/Map_completion). This is a content-versioning lesson.
- FFXIV Sightseeing Log: unlocked by a level 20 quest; each expansion adds its own NPC and minimum level (50, 60, 70, 80, 90); player stands at coordinates and uses a specific emote; ARR vistas often need weather plus Eorzea time windows, later ones usually do not; some need facing direction or jumping — [FFXIV Console Games Wiki Sightseeing Log](https://ffxiv.consolegameswiki.com/wiki/Sslog)
- Weather changes at 12 AM, 8 AM, and 4 PM Eorzea time; 1 real minute = 20 Eorzea minutes — [FFXIV Console Games Wiki Sightseeing Log](https://ffxiv.consolegameswiki.com/wiki/Sslog)
- Patch 7.5 added chat-log hints showing the needed emote and whether weather/time was wrong — [FFXIV Console Games Wiki Sightseeing Log](https://ffxiv.consolegameswiki.com/wiki/Sslog). Hidden-condition entries generated enough friction that the devs added hinting later.
- ESO skyshards (113 base) give skill points, tying exploration to power — [UESP ESO Skills](https://en.m.uesp.net/wiki/ESO:Skills)

**Quest structure (WoW, Jeffrey Kaplan GDC)**
- WoW's early target was 600 quests; an empty quest log "felt very broken", so launch shipped with 2,600 (5,300 by Burning Crusade, 7,650 by Wrath) — [Game Developer GDC WoW quest lessons](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Quest text limited to 511 characters; long stories in quest text called a "huge mistake" — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Mystery belongs in the story, not in the required action; state what to kill or collect — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Quest hubs with many simultaneous quests let players ignore progression; four kill then four collect quests in sequence is bad flow; recommended multiple routes to each goal — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Collection quests: problems with density, quantity, and variety; progressive drop chance (about 16% rising to 100%) removed bad streaks but also good ones, so base rate had to rise — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Early quests sent players too far, leading to "breadcrumbing"; combat target about one minute per fight — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- XP and gold rewards were "the most important thing"; robust quest log, quest-giver markers and instant progress feedback reduced log checking — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Gimmick (vehicle) quests are "more fun for the designer than for the player" when the engine isn't built for them — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)

**Godot tooling for data-driven quests**
- Nexus Forge (free MIT plugin, Godot 4.4+, open beta 0.1.1): graph dialogue editor, quests with stages/objectives and success/failure follow-ups, items with rarity and multi-currency, headless runtime that communicates via signals, modules can be disabled; docs partly outdated — [Nexus Forge on itch.io](https://ketei.itch.io/nexus-forge-godot-plugin)
- Other Godot options surfaced by search (not evaluated): Dialogic, Dialogue Creator — [GameFromScratch Dialogic](https://gamefromscratch.com/dialogic-new-conversation-system-for-the-godot-game-engine/), [Godot asset store Dialogue Creator](https://store.godotengine.org/asset/hexadotz/dialogue-creator/)

### Inferences
- Best effort-to-replay ratio: a typed "collectible" template (id, position, trigger type, reward, hint text) lets a solo dev place hundreds of entries with level-design time only. Vistas/POIs/emote-spots/jumping-puzzle ends can all share one schema.
- Quest data should be a small set of objective types (kill, collect, talk, reach, interact, emote-at) with stages, plus a branching flag set; this mirrors Nexus Forge's stage/objective model and avoids per-quest scripting.
- Copy WoW's lessons: a 1-line objective, a short blurb, tracker UI with live progress, and quest-giver markers cost little and carry large UX value.
- Hint systems (FFXIV 7.5) are worth building from day one for any hidden-condition content.

### Gaps
- No sourced data on exact developer-hour costs of quest/collectible content.
- Heart/renown task design and treasure maps, jumping puzzles were not separately sourced beyond the map-completion wiki.
- GW2 and FFXIV daily/weekly quest structure and branching quest design were not retrieved.

## 3. What open-world dynamic content works without a big live team?

### Takeaway
Dynamic events (GW2) and FATEs (FFXIV) are rule-driven spawners with typed templates, scaling, and chain prerequisites, all of which can be implemented as data plus a few archetype scripts; the player-count scaling parts can be dropped for single-player.

### Cited Findings
- GW2 events trigger by exploration, interaction or conditions like weather/night, progress whether or not players attend, and outcomes can trigger new events (cascades); states: Active, Success, Fail, Ready, Preparation — [GW2 Wiki Dynamic event](https://wiki.guildwars2.com/wiki/Event)
- Failure can stop later chain links; meta events chain events to tell a zone's story; conquest-style metas have enemies retake locations unless enough players show — [GW2 Wiki Dynamic event](https://wiki.guildwars2.com/wiki/Event)
- Reward tiers: gold/silver/bronze = 100/85/75% of reward on success; failure pays 50/42.5/37.5% with no karma; events "never encourage player conflict" — [GW2 Wiki Dynamic event](https://wiki.guildwars2.com/wiki/Event)
- Scaling: events scale with nearby players (most to 10; the Shatterer to 100) by raising enemy levels, adding abilities/elites, increasing counts or objectives — [GW2 Wiki Dynamic event](https://wiki.guildwars2.com/wiki/Event)
- FFXIV FATE types: Kill Enemies, Kill Boss (incl. large-scale world bosses, Eureka Notorious Monsters, Chase), Collect, Defend, Escort, Quest, Rebuild — [FFXIV Console Games Wiki FATE](https://ffxiv.consolegameswiki.com/wiki/FATE)
- FATE world bosses unlock via weather or a number of prerequisite FATEs (e.g. Behemoth: 1 FATE; Archaeotania: 6 FATEs; Odin: Tension weather) — [FFXIV Console Games Wiki FATE](https://ffxiv.consolegameswiki.com/wiki/FATE)
- FATE ratings (gold etc.) derive from tagging, damage, healing, tanking; "Twist of Fate" Forlorn Maiden gives +15% EXP / +25% Bicolor Gemstones, rare Forlorn +250% EXP / +300% gems; markers spawn randomly on the map and joining is just entering the radius, with no player cap — [FFXIV Console Games Wiki FATE](https://ffxiv.consolegameswiki.com/wiki/FATE)
- Rebuild FATEs are non-combat, limited-time, server-milestone events, one-time per server — [FFXIV Console Games Wiki FATE](https://ffxiv.consolegameswiki.com/wiki/FATE)
- Bonus-reward rotation: some FATEs give a 50% EXP bonus (Stormblood onward) — [FFXIV Console Games Wiki FATE](https://ffxiv.consolegameswiki.com/wiki/FATE)

### Inferences
- A single-player version: event = (trigger, state machine, spawn list, win/lose condition, reward, chain-next). Seven archetypes (kill, boss, collect, defend, escort, chase, non-combat) cover FFXIV's whole catalogue.
- "Prerequisite chain to unlock a boss" (FFXIV) is a cheap way to make a world boss feel earned with no scheduler; weather- or time-of-day gating reuses the weather system.
- Scaling to nearby player count can be replaced by scaling to player level/gear tier, reusing the sync/stat-layer from section 1.
- Random event markers with a bonus-reward "lucky" spawn give variance without new content.

### Gaps
- Hunt trains, rifts/invasions, and Diablo/PoE seasonal ladder specifics were not retrieved.
- No source on how big the GW2/FFXIV teams were for these systems.

## 4. Which mini-games/side systems add the most variety for the least dev cost?

### Takeaway
Triple Triad is the best-documented example: one small ruleset, a card table in data, card collecting spread across every activity, and daily-changing rules produce huge side-content variety for little code.

### Cited Findings
- Triple Triad: 3x3 board, cards with four side values 1-9 plus A (10), 1-5 star rarity, factions; deck of five with at most two 4-star+ and one 5-star; 326 cards, more added per patch — [Icy Veins Triple Triad guide](https://www.icy-veins.com/ffxiv/guide-to-triple-triad)
- Cards come from MGP purchase, NPC opponents (some only at certain Eorzean times), and dungeon/raid/trial drops; cards can't be traded; extras convert to MGP; completing cards 1-312 unlocks a mount — [Icy Veins Triple Triad guide](https://www.icy-veins.com/ffxiv/guide-to-triple-triad)
- Rule variants rotate daily by region and apply to NPC matches: Same, Plus, Combo, Reverse, Fallen Ace, Ascension, Descension, Random, Swap, Draft, Order, Chaos, Sudden Death, Roulette, All Open, Three Open — [Icy Veins Triple Triad guide](https://www.icy-veins.com/ffxiv/guide-to-triple-triad)
- Tournaments: Regular, Open (Draft ruleset, 3 matches, NPCs fill empty slots below 8), Invitational (no rewards) — [Icy Veins Triple Triad guide](https://www.icy-veins.com/ffxiv/guide-to-triple-triad) (page last updated Nov 2021 per the fetch note; card count may be outdated)

### Inferences
- Cost drivers: core rules are tiny; card art can be reused/recolored; the main work is the NPC opponent roster (data). Rule modifiers are independent toggles, giving combinatorial variety.
- Tying card drops to existing combat/exploration (as FFXIV does) is the cheapest way to make a collection feel integrated.
- Fishing, racing, rhythm, puzzle minigames were not sourced; they should be evaluated individually.

### Gaps
- No sourced coverage of fishing, racing, rhythm or other minigames, nor Gwent-like comparisons, nor dev-cost data.

## 5. Solo-play companions, mentor/story instances, roguelike delves, and narrative

### Takeaway
FFXIV Duty Support and WoW Delves both convert group content into solo-capable content using NPC companions plus a talent/progression layer; Delves are explicitly short (10-15 minutes), tiered, and seasonal.

### Cited Findings
- FFXIV Duty Support (renamed from Trust) fills NPC party members automatically when running supported 2.0 main-scenario dungeons/trials alone; NPCs are chosen based on the player's job; goal quoted as making it easier to play alone and complete tasks; patch 6.1 converted some 8-player content to 4-player or solo quest battles — [Siliconera](https://www.siliconera.com/ffxiv-a-realm-reborn-duty-support-trust-system-and-6-1-changes-detailed/)
- WoW Delves: solo or up to 5 players; "bite-sized world instances" averaging 10-15 minutes with combat, puzzles, platforming and bosses; companion Brann Bronzebeard with a talent tree (healer or damage), warband-shared level, upgradeable Curios — [Blizzard news](https://worldofwarcraft.blizzard.com/en-us/news/24104270)
- Delves have 11 difficulty tiers (1-3 at launch, 4+ with Season 1; completing a tier unlocks the next for the Warband); appear in multiple zones; rewards include XP, transmog, gear, Great Vault progress, and a mount; each season introduces a new companion with its own talent tree — [Blizzard news](https://worldofwarcraft.blizzard.com/en-us/news/24104270)
- In-delve chests and supplies provide temporary powers/abilities — [Blizzard news](https://worldofwarcraft.blizzard.com/en-us/news/24104270)
- Blizzard's page does not confirm procedural generation of Delves — [Blizzard news](https://worldofwarcraft.blizzard.com/en-us/news/24104270)

### Inferences
- Companion AI with a role setting (healer/DPS) plus a small talent tree is a compact design; seasonal replacement of the companion is a cheap way to refresh content.
- Short, tiered, repeatable scenarios in existing zones with temporary powers are a roguelite structure feasible for solo devs (room templates + modifier list).

### Gaps
- Torghast, Follower Dungeons, narrative delivery (cutscenes, codex, phasing, choice) were not researched in this pass.
- Fast travel/waypoints and traversal (mounts, gliding, grappling) have only incidental coverage (GW2 waypoints in map completion).

## 6. Keeping different playstyles engaged, endgame loops, and what would force rebuilds later

### Takeaway
Bartle's four types give a checklist (achievement, exploration, social, competition); the cited MMOs already map to it: collection logs and map completion for achievers/explorers, scaled events for socials. Lock-ins to avoid: hard-coded stats, per-content scaling, and versioned world collectibles.

### Cited Findings
- Bartle types: Achievers (points, levels, equipment), Explorers (discover, immerse), Socializers (interaction with players and NPCs), Killers (powergaming, outperforming others); axes: players vs world, interacting vs acting — [Wikipedia Bartle taxonomy](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- Critiques: dichotomous test questions; Nick Yee's component framework; a factor analysis of about 7,000 MMO players did not find an Explorer factor — [Wikipedia Bartle taxonomy](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- Bartle's extension to eight types adds an implicit/explicit axis; Radoff's alternative: immersion, cooperation, achievement, competition — [Wikipedia Bartle taxonomy](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- GW2 world completion adds new-content versioning problems (revisits for new waypoints; support cases for missed rewards) — [GW2 Wiki Map completion](https://wiki.guildwars2.com/wiki/Map_completion)
- Rewards/title/mount for completing collections (cards 1-312 -> mount; GW2 world completion -> title/star) supply long-term goals — [Icy Veins](https://www.icy-veins.com/ffxiv/guide-to-triple-triad), [GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)
- OSRS 200M XP cap with 32-bit storage is an example of a numeric limit baked into the save format — [OSRS Wiki Experience table](https://oldschool.runescape.wiki/w/Experience_table)

### Inferences (rebuild risks for a solo-dev Godot game)
- Store stats as base values plus a modifier stack (source id, stat, op, value), not computed fields; otherwise sync/scaling/buffs force a rewrite.
- Use stable string IDs for quests, collectibles, items, skills in saves; never array indexes. Version the save file and add migration steps (GW2's revisit issue shows added collectibles break completion logic).
- Keep quest data as resources/JSON with typed objectives and a flags dictionary; keep logic out of per-quest scripts.
- Choose integer width and XP storage deliberately (OSRS cap).
- Decide early whether skills use a unified "skill line" container (weapon, magic, crafting, exploration) so new lines are data.
- Per-system hint/tracker UI should be generic, since every collectible type will want it.
- Build achiever (collection logs, titles), explorer (collectibles, hidden spots with hints), and social-substitute (companion NPCs) first; competitive content can be leaderboards/time trials.

### Gaps
- No sourced figures on player-type proportions or 2026 trends.
- Endgame loop details (Diablo/PoE seasons, Great Vault beyond Delves) were not researched.


---

## NOTES FILE: social_pvp_guild_territory.md

# Social, Guild, PvP, Faction and Territory Systems in Large MMORPGs

Research method note: about 24 tool calls. Fetches of Wikipedia, GW2 guild hall wiki and several other pages were blocked by a permission timeout, so EVE governance, FFXIV Crystalline Conflict ranking, GW2 guild halls, mentor systems, bounty systems (beyond UO) and async-PvP precedents are NOT source-backed here. They are listed in Gaps, and anything from general knowledge is explicitly labelled "unverified" in Inferences. Dates: current as of Oct 2026 where sources allow; several sources are older (noted).

## 1. Guild / clan / Free Company structures: what exists, and what keeps players engaged

### Takeaway
Successful guild systems pair a shared progression track (guild rank/XP) with concrete unlocks (chest tabs, buffs, housing, bank, store) and thresholds that reward bigger groups. Cost control matters: FFXIV, ESO and GW2 all gate features by member count or guild level. Long-term retention evidence is thin in sources; mechanism descriptions are solid.

### Cited Findings
- FFXIV Free Company: one FC per player, cap 512 members, founding needs level 25, three signatures from characters on the same server, and a 15,000 gil fee; name change once per 30 days. — [FFXIV Console Games Wiki: Free Company](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- FFXIV FC has 30 ranks (up from 8 in patch 5.2). Rank rises through members' ordinary activity (combat, gathering, crafting, leves, quests), which also earns Company Credits. XP needed per rank scales with member count. — [FFXIV wiki: Free Company](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- FFXIV unlock ladder: rank 1 Company Chest; rank 2 limited crest; rank 4 crest on armor; rank 5 Company Actions; rank 6 land purchase in residential districts; rank 7 full crest customization; chest tabs grow to 3 (rank 3), 4 (rank 10), 5 (rank 15); action slots expand at ranks 8, 12, 18, 20. — [FFXIV wiki: Free Company](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- FFXIV Company Actions are passive group buffs bought with Company Credits: each lasts 24 hours, only 2 active at once, same-buff actions do not stack. Grade 1 examples: +5% EXP-type bonuses, 10% gear wear reduction, 20% teleport discount; Grade 2 roughly double; Grade 3 up to +15-20% EXP and 40% teleport discount. Aetherial Wheels (crafted) let you use actions without spending credits. — [FFXIV wiki: Free Company](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- FFXIV FC estate (small/medium/large) is the guild hall; large estates let 3 retainers sit outside as public vendors. FC Workshop crafting makes airships and submersibles that run timed voyages for rare items (an idle/async cooperative loop). — [FFXIV wiki: Free Company](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- ESO: a player can be in up to 5 guilds but lead only 1; guild chat channels /g1-/g5. — [ESO Hub: Player Guilds](https://eso-hub.com/en/ingame-help/player-guilds)
- ESO member-count thresholds: Guild Bank unlocks at 10 members, Guild Store at 50. If membership drops below, deposits/new listings stop but withdrawals/purchases continue (soft-fail, no lost items). — [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)
- ESO Guild Traders: guilds bid blind weekly for a trader NPC slot in a city; service lasts one week and must be re-won (a recurring guild gold sink and competition). Guild Mail: 5 outstanding, expire in 14 days. Permissions are per-rank (invite, manage applications via Guild Finder, manage blacklist, send mail). — [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)
- GW2 WvW "super guild" demand: Alliances (several guilds acting as one WvW team unit, planned cap 500, same as one guild) were deprioritized in Sept 2023; the studio instead gave players a sixth guild slot, with no current plan to release Alliances. — [GW2 Wiki: Alliances](https://wiki.guildwars2.com/wiki/Alliances)
- WoW Warbands (The War Within): shared account-wide Warband Bank (up to 5 tabs of 98 slots, bought with gold), shared reputation/renown, achievements and currencies. This reflects a design trend of making the "small group" the player's own alts/account rather than a guild. — [Blizzard: Get the Band Together for Warbands](https://worldofwarcraft.blizzard.com/news/24115313)

### Inferences
- Pattern worth copying: guild "level" driven by member activity (FFXIV) rather than a purchased or grinded-by-leader currency spreads the work and makes every member's play contribute.
- Soft-fail thresholds (ESO) and passive timed buffs (FFXIV) are cheap to build: they are just numeric flags on a guild record.
- Unverified (general knowledge, not fetched): GW2 guild halls with influence/favor/merits and guild missions, and ESO/FFXIV housing visit systems. See Gaps.
- Retention claim ("which actually keep players engaged long-term") is not proven by any fetched source; the likely drivers from the mechanics are shared goals, recurring timed loops (weekly bidding, 24-hour buffs, voyages), and cosmetic identity (crest, tabard).
- Solo-dev version: an NPC guild/"party camp" with ranks, a shared chest, passive buffs and a timed expedition loop reproduces FFXIV's structure with no networking.

### Gaps
- No fetched source on guild retention data or GW2 guild hall details (blocked fetch).
- FFXIV Company Chest permission model not described on the page.

## 2. Friends / party / matchmaking / group finder / chat / social spaces / mentors

### Takeaway
Very little verified material was retrieved for this area. The only sourced items are ESO's Guild Finder applications and WvW's guild-based team assignment.

### Cited Findings
- ESO has a Guild Finder; applications are managed by a permission ("Manage Applications") separate from inviting, plus a blacklist permission. — [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)
- GW2 World Restructuring forms WvW teams by predicted participation, putting members who nominated the same WvW guild on the same team; teams are fixed for a four-week match; unguilded active players are auto-placed; new unguilded players pick a world with limited capacity. — [GW2 Wiki: World Restructuring](https://wiki.guildwars2.com/wiki/World_Restructuring)
- WoW Warbands: Warband Bank Distance Inhibitor opens a personal portal to the bank for 10 minutes with a 4-hour cooldown (a convenience-with-cooldown pattern). — [Blizzard](https://worldofwarcraft.blizzard.com/news/24115313)

### Inferences
- Unverified general knowledge: FFXIV Novice Network mentor/newcomer chat, Party Finder, and Death Stranding-style asynchronous "strand" cooperation are well-known models, but I did not retrieve sources. A search surfaced an academic paper on Death Stranding's passive collaboration ([Vilnius Tech journal](https://journals.vilniustech.lt/index.php/NTCS/article/view/19412)) but I did not read it.
- Solo-dev: asynchronous cooperation (left-behind helper objects, shared-structure contributions, ghost-visit housing) needs only a small key-value server or even a local file for offline seeding with NPC "other players".

### Gaps
- Mentor/veteran/buddy systems, chat hubs, emotes, housing visits, group-finder implementation: not sourced.

## 3. PvP models: flagged, opt-in, open-world, instanced, asynchronous, with costs and risks

### Takeaway
Sourced evidence shows two lessons: (a) zone-based risk tiers with reputation penalties (Albion), opt-in flags with PvE-equivalent rewards (New World), and instanced modes (Outpost Rush, Crystalline Conflict) are the mainstream containment strategies; (b) Ultima Online's unbounded open PvP is the cautionary tale: it drove away huge numbers of players and was resolved by splitting the world into rulesets.

### Cited Findings
- Albion Online zone tiers: Blue (no player combat), Yellow (flagged PvP, defeat downs you and damages gear but no looting), Red (full loot, attacker loses reputation for hitting an unflagged player, a large loss for killing), Black (full loot, no flagging/reputation, anyone outside party/guild/alliance is attackable). Flagging controls whether you can attack; it does not protect you. — [AlbionMarket.gg: Zones and Flagging (2026)](https://www.albionmarket.gg/guides/zones-and-flagging)
- New World: players are never required to flag for PvP; entering territory forts is the exception. Design goal stated as equal reward for equal time across PvP and PvE so players can move between them. Data is from April 2021 alpha-era post and may have changed. — [New World: PvP Vision & New Features](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)
- New World Outpost Rush: instanced 20v20, level 60+, solo or groups up to 5; three outposts; 1 point per 3 seconds per outpost held and 1 per kill; first to 1,000 wins; boss every 10 minutes freezes enemy score for 3 minutes (rubber-band/comeback mechanic); deposits of 500 Azoth Essence unlock a portal objective. — [New World PvP Vision](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)
- FFXIV Crystalline Conflict: 5v5, no role restrictions, unlock at level 30 via Grand Company quest chain; 7 maps listed; PvP currencies Wolf Marks and Trophy Crystals, Series Malmstones (a PvP battle-pass-like track) added in 6.1. A season-21 guide exists (rank reset and job rework in patch 7.55) showing seasons still run in 2026. — [FFXIV wiki: PvP (Ranked)](https://ffxiv.consolegameswiki.com/wiki/PvP_(Ranked)); [PlayNews CC Season 21](https://www.playnews.gg/en/guides/final-fantasy-xiv-crystalline-conflict-season-21-guide-rank-reset-and-jobs-reworked-in-7-55) (title seen in search only, not fetched)
- UO launch (1997): only guards policed crime; attacking set a few-minute criminal flag; thieves, trap chests (one player reportedly caused 3,000+ deaths), house break-ins and guild-war exploits followed. Koster: cost was "the loss of many hundreds of thousands of players". — [Game Developer: A Brief History of Murder in Ultima Online](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- EverQuest's opt-in PK switch worked because EQ had far fewer exploitable systems (no item dropping, theft, houses) — same Game Developer article.
- UO Trammel/Felucca split (circa 2000): world cloned, Felucca keeps full PvP, Trammel bans attacking players; user base reportedly doubled but Trammel's economy collapsed because goods were safe. — [Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- Black Desert node war structure (Nov 2020 Global Lab proposals): territory-based battles replace one-node-per-weekday; battles can occur anywhere except safe areas; one guild may hold up to 10 nodes per territory; participant limit removed at all but tier 1 nodes; node wars scheduled by weekday per territory. Source does not mention flagging/karma. — [Black Desert Foundry](https://blackdesertfoundry.com/?p=23161)

### Inferences
- Risk model ladder, cheapest to most expensive to build and moderate: (1) none/PvE only; (2) instanced PvP; (3) opt-in flag; (4) zone-tiered; (5) full open PvP with crime system. Row 5 needs authoritative server, anti-cheat, moderation, plus dozens of interacting rules (UO's lesson).
- Asynchronous/ghost PvP is unsourced here (the search returned game listings only, nothing authoritative). Mark as unverified: recorded loadouts/AI-controlled "ghost" opponents avoid live latency and let a solo dev run PvP with a flat file or tiny database; trade-off is that players don't feel the opponent's presence and cheaters can still upload tampered builds if the client is trusted.
- Rebuild risks (reasoned, not sourced): any system that trusts client-reported damage, inventory or position forces a rewrite if you later want competitive PvP; design data as server-authoritative records (ids, not client-computed results) from day one.

### Gaps
- No sourced details on: EVE (all), Black Desert flagging/karma, Albion faction warfare and Hellgates, Ultima bounty numbers, FFXIV Frontlines, WoW rated PvP, arena designs, duels, or async PvP products. Blocked fetch / search returned only titles.

## 4. Territory control, sieges, node wars, alliances

### Takeaway
Territory systems work by tying material benefits (taxes, buffs, merchants) to who holds the node and by running contests on a schedule. Three-faction maps and alliance structures add emergent politics but also balance/population problems.

### Cited Findings
- New World territory: faction with most players inside a fort starts capture, speed scales with count; owning faction gets +5% XP and +20% influence in the territory, a unique faction-wide buff per fort, linked storage across settlements and a resource cart in towns; bonuses suspend if the territory's taxes go unpaid. — [New World PvP Vision](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)
- Black Desert nodes: tax now paid at a set time daily while the node/territory is held (instead of instantly on capture); successful captors can buy from an exclusive merchant (better stock at tier 2+); guild leader gets strengthened crown/armor (crown defense 19-25 to 90); tier 2+ winners pick one exclusive guild-funded item valid 7 days; guilds can chain-expand to connected nodes and others may challenge. — [Black Desert Foundry](https://blackdesertfoundry.com/?p=23161)
- ESO Cyrodiil: three alliances share one map, so fights get interrupted by a third side and coalitions form informally; campaigns score over a period then reset; large population imbalances make outcomes predictable; big fights strain server and client. Source gives no numbers. — [GuildOrder: Cyrodiil and the Alliance War](https://guildorder.com/games/eso/wiki/cyrodiil-and-the-alliance-war)
- GW2 WvW: 27 teams as of July 2024 (15 EU, 12 NA); matches last four weeks; always-on beta since June 14, 2024; Alliances deprioritized. — [GW2 Wiki: World Restructuring](https://wiki.guildwars2.com/wiki/World_Restructuring)
- GW2 Alliance plan: alliance of guilds counts as one unit for team placement, initial cap 500. — [GW2 Wiki: Alliances](https://wiki.guildwars2.com/wiki/Alliances)

### Inferences
- The three-faction structure (ESO) is a known fix for "snowballing" two-sided wars; for a solo dev, NPC factions contesting a map with your player as a swing force reproduces it without other players.
- Solo-dev territory: nodes with an owner field, a daily tick for "tax" income and a weekly "war" event simulated against NPC factions (data = node id, owner, tier, tax rate, last_tick).

### Gaps
- EVE sovereignty and player politics (CSM, alliances): searches returned only forum archive links; not read, so nothing reliable here.
- Siege/castle mechanics in detail (Lineage, Aion): not searched.

## 5. Faction / reputation systems and data implementation

### Takeaway
Reputation is typically a per-faction numeric score with named thresholds that gate rewards. WoW's modern take makes it account-wide and shared. UO shows notoriety can be split into behavior axes (fame/karma) with decaying crime counters.

### Cited Findings
- WoW Warbands: reputation and Renown progress is shared across the account; the highest Renown reached on any character applies account-wide; warband-wide rewards are granted once while some rewards stay per-character; some reputations (e.g., Aldor, Scryer, Covenants) were not converted. — [Blizzard Warbands article](https://worldofwarcraft.blizzard.com/news/24115313)
- UO Reputation (1998): two hidden axes, fame (decays over time) and karma (behavior). Players appear Blue (innocent), Gray (temporarily attackable, wears off in two minutes) or Red (Murderer). Murder count rises per unjustified kill, decays about one per eight hours, five makes you Murderer. — [Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- UO murder-system detail: short-term count decays 1 per 8 hours of playtime, long-term count 1 per 40 hours; red at 5 long-term counts; red players cannot buy from NPC merchants, guards do not protect them, healers will not resurrect them, anyone may attack them without penalty; removed by Forged Pardon (one count) or Forged Royal Pardon (all). — [UO.com: The Murder System](https://uo.com/?p=6746)
- Albion: reputation penalty is small for hitting unflagged players in Yellow zones and large for killing unflagged players in Red zones. — [AlbionMarket.gg](https://www.albionmarket.gg/guides/zones-and-flagging)
- New World: faction control points give faction-wide buffs (e.g., reduced taxes, lower Azoth fast-travel costs). — [New World](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)

### Inferences
- Minimal data model (reasoned): faction table {id, name}; player_standing {player, faction, value, last_change}; threshold table {faction, min_value, tier_name, unlocks[]}; event log {player, faction, delta, reason, timestamp} so values can be recomputed or audited. Account-wide (Warband-style) means standing lives on the account record rather than the character record, which is cheaper than syncing per-character.
- Decay (UO) is implemented as a stored value plus last-updated timestamp and computed lazily at read time, avoiding tick jobs. Unverified design suggestion.

### Gaps
- GW2 and Elder Scrolls faction details, WoW reputation legacy tables (paragon, etc.): not sourced.

## 6. Crime, bounty, justice, safety, anti-toxicity

### Takeaway
UO is the best-documented case: escalating rules (notoriety, shields, reports/bounties, reputation, finally world split) shows that self-policing failed and that admin/moderation burden shifted to the developer.

### Cited Findings
- UO steps: cosmetic notoriety titles, name colors added Oct 1997, Virtue Guard shields (faction shields), murder reports with bank confiscation and bounties, then fame/karma. Killers timed kills under the report threshold and used alts to collect bounties on themselves. — [Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- Koster quotes: "The dream of letting players police themselves was over" and "Instead, it was now the admin's job." — [Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- Opt-in PvP via switch (EverQuest) and world-ruleset split (Trammel/Felucca) are the two proven containment patterns. — [Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)
- ESO guild blacklist permission lets officers blacklist accounts when denying applications or removing members (a lightweight block tool). — [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)

### Inferences
- For a solo dev, safety tooling can be: no free-text chat (emotes/presets only), a mute/block list, opt-in PvP only, and a report button writing to a log. Unverified recommendation, not sourced.

### Gaps
- Sourced reporting/ban tooling from large MMOs was not retrieved.

## 7. Cooperative systems that are not raids; world projects; player economy factions

### Takeaway
Little sourced material. The best sourced cooperative loops are FFXIV FC passive buffs and airship/submersible voyages, New World's linked territory storage, and ESO's weekly trader bidding.

### Cited Findings
- FFXIV FC voyages: airships and submersibles run timed exploratory trips for rare items (idle-style cooperative payoff). — [FFXIV wiki](https://ffxiv.consolegameswiki.com/wiki/Free_Company)
- New World territory owners get linked storage across settlements and a resource cart in each town. — [New World](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)
- ESO Guild Traders create a guild-funded economy (weekly bids). — [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)

### Inferences
- Solo-dev "server-wide project" can be simulated: a community-goal progress bar fed by the player's own deliveries plus NPC contributors on a timer, with milestones unlocking world changes. Unverified.

### Gaps
- EVE player-run economy, community goals in FFXIV/WoW/GW2, mentor programs: not sourced.

## 8. Cheapest solo-dev versions and what forces a rebuild

### Takeaway
Reasoned from the sources above; no source speaks to solo-dev costs directly.

### Cited Findings
- FFXIV FC, ESO guild thresholds, and Albion zone tiers are all rules driven by numeric fields (rank, member count, zone tier), so they can be implemented as data tables with no real-time networking. — [FFXIV wiki](https://ffxiv.consolegameswiki.com/wiki/Free_Company); [ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds); [AlbionMarket.gg](https://www.albionmarket.gg/guides/zones-and-flagging)
- GW2 spent from 2018 to 2024 on restructuring WvW because fixed worlds gave uneven populations, illustrating how expensive late matchmaking/population rebuilds are. — [GW2 Wiki: World Restructuring](https://wiki.guildwars2.com/wiki/World_Restructuring)

### Inferences
- Cheapest tier list (unverified, design reasoning): NPC guild with rank/chest/buffs; NPC factions with reputation and a territory map; duel/boss-rush "ghost" PvP using recorded opponent builds; co-op for 2-4 friends on a player-hosted session; only later small private dedicated servers.
- Decisions that force a rebuild later: (1) client-trusted combat or inventory, (2) IDs and save data not designed as server records, (3) reputation stored per character instead of account, (4) hard-coding "one player" assumptions into world state (e.g., global flags rather than per-world/per-player scopes), (5) no event log for faction/economy changes.

### Gaps
- No sourced Godot networking specifics (Godot 4.x high-level multiplayer, authority model); not searched in this task.
