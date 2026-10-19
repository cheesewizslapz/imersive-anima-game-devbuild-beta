# Borrow big-MMO systems without building an MMO

**The finding that matters most: nearly every "big MMO" feature is a small rules-and-data system sitting on top of a handful of reusable frameworks, and only a minority of them actually need servers.** Surveyed games (WoW, FFXIV, GW2, ESO, Black Desert, Albion, EVE, OSRS, Path of Exile, Lost Ark, Genshin-style anime games, Palia, Project Gorgon) repeat the same stack: a world layer (zones, copies of zones), a database holding character data, a front door that routes players, and a social layer (guilds, parties). Shared-world features (auction houses, open PvP, territory wars, player politics) are the expensive ones, because they need always-on servers, cheat prevention and moderation. Most of the rest (crafting models, housing, collections, companions, guild ranks, reputation, dynamic events, delve-style runs, community goals, seasons) can be built as single-player or 2-4 player co-op systems using data tables, timestamps and small state machines. The sources' strongest warnings are about scope: Project Gorgon needed about **8,000-10,000 hours from a two-person core** ([MassivelyOP](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/)), and one reviewer called the anime MMO Blue Protocol: Star Resonance, which borrows Genshin's look, "pleasantly repetitive" and full of fetch-quest busywork ([RPG Site](https://www.rpgsite.net/feature/18919-blue-protocol-star-resonance-pleasantly-repetitive-experience-that-leaves)). This report gives 81 feature ideas in seven categories, each with examples, appeal, a cost estimate, lock-in notes and risks, then shows which ideas share engines, what locks you in early, and what the research could not verify.

## How to read this report

**Sourced** means the claim comes from a linked page that the research notes (the working notes behind this report) actually read. **Inference** means reasoning by the report's author (or the researchers) that no source tested; treat it as a hypothesis. **Cost (est.)** is always an estimate for one person using Godot 4.7 plus Blender, never a sourced number:

| Rating | Meaning (estimate) |
|---|---|
| Cheap | Mostly data tables, a bit of UI, and timestamps. Days to a couple of weeks of work. |
| Medium | Needs real art, animation, AI or level-design work, or many interlocking rules. Weeks to a couple of months. |
| Expensive | Needs servers, accounts, anti-cheat, moderation, or a large pile of bespoke content. Months, or not realistic solo. |

Plain-English terms used throughout:

| Term | Meaning |
|---|---|
| Instance | A private copy of an area (a dungeon, a house) running separately from the shared world. |
| Shard / layer / megaserver | Several copies of the same public zone, so no copy gets too crowded. |
| Phasing | Showing a different version of the same place to different players, depending on their story progress. |
| Authoritative server | The server decides what really happened (damage, loot); the player's computer only asks. (In a "trust the client" design the player's computer decides instead, which is easy to cheat.) |
| Listen-server (host-as-server) | One player's game also acts as the server for friends. Cheap; no hosting bill. |
| Dedicated / headless server | A copy of the game running with no screen on a rented machine, serving many players. |
| Tick | A fixed beat (for example every 0.6 s) at which the server updates the world. |
| Faucet / sink | Faucet = anything that creates currency or items. Sink = anything that destroys them. Inflation happens when faucets outrun sinks. |
| RMT | Real-money trading: selling in-game gold or items for real money. |
| Idle / passive production | Things that make progress while you are away, computed from timestamps. |
| Pity | A hidden counter that makes a random roll more likely to succeed after repeated failures. |
| Data-driven | Content lives in data files (Godot Resources or JSON) with stable IDs; code just reads them. |
| FOMO | Fear of missing out; time-limited rewards that punish absence. |
| Gacha | Randomised paid "pulls" for characters or gear. |
| NPC | Non-player character: any character the game controls. |
| Game abbreviations | WoW = World of Warcraft; FFXIV = Final Fantasy XIV; GW2 = Guild Wars 2; ESO = Elder Scrolls Online; OSRS = Old School RuneScape; PoE = Path of Exile; UO = Ultima Online; LOTRO = Lord of the Rings Online; WvW = GW2's World versus World mode; FATE = FFXIV's open-world dynamic event; T1/T2 = EVE's tier-1 and tier-2 item grades. |

## Part A. Architecture and world structure: copies of space, not bigger servers

Big games solve crowding by cloning space and solve story pacing by changing what a space looks like. EVE is the exception: one universe, one cluster, with some servers dedicated to busy systems ([High Scalability](https://highscalability.com/eve-online-architecture/)). The common layering is a front door (EVE's "proxy blades"; New World's four "remote entry points" per world), simulation nodes, and a database holding most state ([High Scalability](https://highscalability.com/eve-online-architecture/); [AWS](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)). **Inference:** dependency order is database (accounts, characters) first, then world simulation, then economy and social features as rows and rules on top, with live-ops being changes to rules and content without wiping the database. If character data is wrong or unversioned, everything above breaks.

**A1. Sharding / megaserver (copies of crowded zones)**
- What: when a public zone fills, the game spawns another copy and routes new arrivals there; you can usually join a friend's copy.
- Done well by: GW2 megaserver (map instances placed by party, guild, language; "Map Queue" added April 2023; rollout finished April 2014) ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Megaserver)); WoW sharding and layering ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Sharding_(term))); ESO megaservers split by platform and region ([UESP](https://pt.uesp.net/wiki/Online:Megaservers)); Palia capped each world copy at 25 players ([MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)).
- Why liked: zones never feel empty or overrun.
- Cost (est.): cheap in single-player (not needed); expensive once real players are involved.
- Lock-in: ESO characters cannot move between megaservers, and purchases stay on the server where bought ([UESP](https://pt.uesp.net/wiki/Online:Megaservers)). Data partitioning is hard to undo.
- Risk: you cannot see everyone, and WoW Classic's layering was launched and later removed, showing population policy gets revisited ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Sharding_(term))).

**A2. Phasing (story-dependent versions of a place)**
- What: the same location changes with quest progress (WoW's Wrathgate); players in different phases cannot see each other, and a "party sync" copies the leader's phase ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Sharding_(term))).
- Done well by: WoW, ESO (completed phases usually cannot be re-entered) ([UESP](https://pt.uesp.net/wiki/Online:Megaservers)).
- Why liked: the world visibly reacts to you.
- Cost (est.): cheap. **Inference:** in a small game it is a per-player flag that picks which objects a scene loads.
- Lock-in: store the story flag, not the visual state, so old states can be retired.
- Risk: groupmates in different phases cannot help each other.

**A3. Instanced dungeons and hubs plus open zones**
- What: a few public hub/zone scenes plus private instanced content. **Inference:** this maps directly onto Godot scenes, where an instance is just another scene with its own player list.
- Done well by: the surveyed MMOs in general; New World hands out temporary hubs for session content and returns them to a pool when the quest ends ([AWS](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)).
- Cost (est.): cheap to medium. Lock-in: low if each instance only talks to the rest through IDs and save data. Risk: loading-screen fatigue.

**A4. Server-side zoning (invisible world grid)**
- What: New World cuts the world into grid squares handled by different compute "hubs"; players see one seamless world. About 2,500 players per world; state processed about 30 times a second versus about 5 for a "traditional MMO" (Amazon's own claim) ([AWS](https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world)).
- Cost (est.): expensive; not a solo-dev feature. Listed so you know what "seamless world" costs.

**A5. Low-rate fixed tick**
- What: OSRS runs everything needing the server on a **0.6 second tick** (walk 1 square, run 2 per tick); client-only actions like menus run separately at 20 ms ([OSRS Wiki](https://oldschool.runescape.wiki/w/Game_tick)).
- Why liked: predictable, fair, and cheap to simulate.
- Cost (est.): cheap. **Inference:** a slow tick lowers server and netcode cost a lot, but it dictates a deliberate, non-twitch combat feel, which is a lock-in for an anime action game.

**A6. Tiered social containers (worlds, data centers)**
- What: FFXIV has physical data centers, logical data centers (matchmaking, cross-world linkshells) and worlds (home of Free Companies, housing, retainers) ([Console Games Wiki](https://consolegameswiki.com/wiki/Data_Center)).
- Cost (est.): expensive; only relevant at full-MMO scale.

**A7. Authoritative headless server in Godot**
- What: the same Godot project exports a Linux dedicated-server build (run with `--headless`), using ENet (Godot's default network library) over UDP; keep network identity (peer ID) separate from account identity; durable progress belongs in a backend, not the match process ([Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/), a vendor blog; [Gameye](https://gameye.com/blog/godot-dedicated-server-hosting/), also vendor-written).
- Cost (est.): medium to build, expensive to operate (hosting, patching, security).
- Risk: an authoritative server "does not make a game cheat-proof by itself" ([Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)).

**A8. Content layering over years**
- What: FFXIV ships roughly four-month patches in multi-part series and retrofits old content (NPC party support was added backward through older dungeons over 6.1-6.5) ([RPGamer](https://rpgamer.com/2022/02/letter-from-the-producer-details-future-final-fantasy-xiv-plans/)). Diablo 4 retires season features at season end, with some joining the base game ([Maxroll](https://maxroll.gg/d4/news/diablo-4-post-launch-update-seasons-and-more)).
- Cost (est.): cheap if everything is data rows behind stable IDs. **Inference:** the "data-driven" claim is general design practice; no studio talk in the notes confirmed it.

## Part B. Economy, crafting and life skills: six crafting models and the sinks that keep them honest

Crafting systems differ mainly in what is scarce: skill (WoW), information (GW2), geography (Albion), logistics and time (Black Desert), collective effort (FFXIV), or the currency items themselves (Path of Exile). That is this report's reading of the sources below; no source states it as a taxonomy.

**B1. Quality-tier crafting with specialisations**
- What: crafted gear has five quality tiers; final skill is compared with recipe difficulty; specialisation knowledge is earned and spent to improve areas of a profession ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)). Chance-based ("proc") stats add bonus skill, saved reagents or extra items.
- Why liked: skill and gear investment visibly matter.
- Cost (est.): cheap; the skill-versus-difficulty formula is trivially portable. Lock-in: recipe difficulty scale. Risk: many stats to balance.

**B2. Commission / crafting orders**
- What: players post orders (public, guild or personal) with a commission; the crafter fills reagents and mails the result ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)).
- Cost (est.): cheap as NPC-generated orders; expensive if player-to-player. Risk: WoW added this as a retrofit on the old profession system, so build it in early if wanted.

**B3. Recrafting / swapping optional reagents**
- What: re-open a crafted item to swap optional ingredients or raise quality; needs the original item and a special material; replaced reagents are destroyed ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)).
- Cost (est.): cheap. Risk: needs the item to remember its crafting history.

**B4. Hidden-recipe discovery and the "forge" gamble**
- What: GW2's Mystic Forge has unlisted recipes players must discover; four same-rarity items combine into one, with about a 20% chance of a higher tier; results are often worth less than the inputs, making it a gold sink ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Mystic_Forge)).
- Why liked: discovery feels clever.
- Cost (est.): cheap (a lookup table). Lock-in: hidden versus listed recipes is hard to change later. Risk: players must be able to find hints, or it frustrates.

**B5. Return-rate refining with regional bonuses (Albion)**
- What: gather, refine, craft, sell; a refining "return rate" gives back part of the materials: roughly 15.3% base, 36.7% in a bonus city, 53.9% with the bonus city plus Focus (a daily resource). These figures come from a third-party guide, not the developer ([AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)).
- Cost (est.): cheap (one formula plus a region bonus table). Lock-in: item value doubles per tier and enchant, so economic scale is baked into the tier ladder.

**B6. Worker-based passive production (Black Desert)**
- What: hired workers gather from connected map nodes while you are away; node jobs tick every 10 minutes, crafting every 5; ticks = workload divided by work speed; workers use stamina, which cheap food restores ([Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)).
- Why liked: the world works for you even when you are not playing.
- Cost (est.): cheap; it is formulas plus end-timestamps, computed on load (**inference:** cap offline catch-up at N hours). Lock-in: players optimise around your rates; nerfs feel like theft. Risk: the original sells "Complete Now" speed-ups priced up to 700M silver, which is a money-for-time sink ([Black Desert Foundry](https://www.blackdesertfoundry.com/workers/)); a game without real-money sales would remove or cap it.

**B7. Community-restoration crafting (FFXIV Ishgard Restoration)**
- What: crafters turn in collectable items toward a server-wide rebuild; at milestones a crafting event starts and the zone visibly changes; scrips (a capped currency) buy cosmetics, emotes, minions and a mount ([Aywren](https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11)). One blogger reported strong participation, including from non-crafters (single-blogger opinion).
- Cost (est.): cheap as a local "town rebuild meter" (inference). Risk: cross-server visitors overloaded the zone and had to be blocked.

**B8. Item-as-currency crafting (Path of Exile)**
- What: no gold; each "orb" performs one action on an item, so using it is also a sink; no bind-on-equip so gear stays tradable ([GGG dev diary](https://pathofexile.com/forum/view-thread/55102)). GGG's stated downsides of gold: needs many mandatory sinks, easy to farm for resale, wealth tied to time per minute.
- Cost (est.): medium. Lock-in: gold-versus-item-currency is among the hardest economy choices to reverse.

**B9. Durability, repair and pity-based enhancement**
- What: Black Desert enhancement uses "failstacks" (each failure raises the next success chance), with durability loss on failure and destruction risk for accessories; stacks can be built on cheap gear ([Inven Global](https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing)). Community stack targets are estimates, not verified data.
- Cost (est.): cheap. Risk: complexity and opaque numbers; PoE removed repair entirely ([GGG](https://pathofexile.com/forum/view-thread/55102)).

**B10. Market styles: auction house, retainer market, NPC shops**
- What: FFXIV's Market Board has buyers pay listed price plus 5% and sellers pay 0-5%; listing happens via NPC "retainers"; the taxes remove gil ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Market_Board)). OSRS's Grand Exchange matches buy and sell offers asynchronously, with a 2% tax (capped at 5M per item), buy limits per 4 hours, and tax money used to buy and delete items ([OSRS Wiki](https://oldschool.runescape.wiki/w/Grand_Exchange)). EVE's sales tax is 7.5% base and listing fees are not refunded when orders are cancelled ([EVE University](https://wiki.eveuniversity.org/Market)).
- Cost (est.): NPC shops with demand-based prices and restocks are cheap and replicate "market feel" (inference); a global auction house is expensive. Risk: global markets are bot and RMT funnels; OSRS raised NPC prices to stop bots farming shop restocks ([OSRS Wiki](https://oldschool.runescape.wiki/w/Economy)).

**B11. Inflation controls (sinks)**
- What: layered sinks: transaction taxes, convenience fees, repair, consumables, death costs, enhancement failure, lossy conversions. OSRS lists construction fees, repairs and recharges among the largest gold sinks, and its tax-funded item sink exists to slow growth of prestige items ([OSRS Wiki](https://oldschool.runescape.wiki/w/Economy)). A reader's summary of virtual-economy research advises targeting net-zero flow, hiding sinks inside gameplay, and adding desirable sinks (cosmetics, mounts) rather than cutting income when supply is high ([Antoine Buteau](https://www.antoinebuteau.com/virtual-economies-book-summary/); a summary, not the book). EVE publishes monthly economic reports tracking faucets, destruction and price indices ([EVE Online](https://www.eveonline.com/news/view/monthly-economic-report-april-2026)).
- Cost (est.): cheap; **inference:** put all economy constants in one data file and log every faucet and sink event.
- Lock-in: tax rates and drop rates are easy to change; currency model and tier scaling are not.

**B12. Deep production chains with blueprints (EVE)**
- What: nearly nothing is seeded on the market; originals and copies of blueprints carry material and time efficiency; invention turns tier-1 (T1) blueprint copies into tier-2 (T2) ones; reactions turn raw moon materials into inputs ([EVE University](https://wiki.eveuniversity.org/Industry)).
- Cost (est.): cheap in code (data tables), expensive in content and balance.

**B13. Sanctioned real-money loop (OSRS bonds)**
- What: a bond costs about US$9.99 or about 11.71M coins on the exchange and buys 14 days of membership, so real-money demand is routed into a sanctioned item ([OSRS Wiki](https://oldschool.runescape.wiki/w/Bond)). Anti-bot structure includes new accounts being barred from selling common commodity items until playtime requirements are met ([OSRS Wiki](https://oldschool.runescape.wiki/w/Grand_Exchange)).
- Cost (est.): only relevant for a shared economy; expensive operationally (detection and ban waves).

**B14. Interconnected life skills (Palia)**
- What: eight skills whose outputs feed each other (foraging feeds decor; gardening and fishing feed cooking); group projects give every participant the full output ([MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)).
- Cost (est.): medium (many small systems that must interlock). Risk: breadth outpaces content depth.

**B15. Use-to-level skill ladders (OSRS)**
- What: 24 skills, level cap 99, XP cap 200M; each level needs about 10% more XP than the last ([OSRS Wiki](https://oldschool.runescape.wiki/w/Skills)). The XP curve is one formula; the cost is content per skill.
- Cost (est.): cheap for the curve, expensive for content. Lock-in: XP storage width (OSRS stores XP in a 32-bit integer) ([OSRS Wiki](https://oldschool.runescape.wiki/w/Experience_table)).

## Part C. Housing, cosmetics, collections and companions: the cheapest loyalty in the genre

**C1. Instanced home (no scarcity)**
- What: a private copy of a house everyone gets. WoW Midnight uses persistent instanced neighbourhoods, "infinite slots" via phasing ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Housing)); ESO homes are instanced with furnishing caps ([ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)); Palia gives every player a plot early ([MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)); OSRS houses are instanced, entered by portals, with rooms on a grid ([OSRS Wiki](https://oldschool.runescape.wiki/w/Player-owned_house)).
- Why liked: personal space and self-expression.
- Cost (est.): cheap to medium; **inference:** a placement list of `{item_id, position, rotation}` plus a budget number.
- Lock-in: ESO's caps tracked memory limits on weaker platforms and stayed fixed from 2017 to 2026 ([ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)); the cap is a performance decision you must make early. Risk: many placed objects can cost performance (Godot 4.7 specifics unverified).

**C2. Decor budget tied to collecting**
- What: WoW's house level (max 12 as of patch 12.1.0) is driven by XP from obtaining new decor; interior budget grows from 910 to 5,975 across levels ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Housing)).
- Cost (est.): cheap: one integer per house. Links housing to the collection loop.

**C3. Scarce open-world plots (the expensive route)**
- What: FFXIV has 5,760 houses per server, lottery purchases, and demolition after 45 days of inactivity with warnings at 30 and 35 days; plots cost 3M-50M gil plus permits ([Icy Veins](https://icy-veins.com/ffxiv/housing-guide)).
- Cost (est.): expensive (scarcity, policing, networking). Avoid first.

**C4. Estate utilities (teleporter, garden, workshop)**
- What: FFXIV estates add a teleport crystal, garden patches that grow crafting materials, an orchestrion that changes estate music, and a workshop for timed airship voyages ([Icy Veins](https://icy-veins.com/ffxiv/housing-guide)).
- Cost (est.): cheap each; they turn a house into a hub for other loops.

**C5. Home as a caretaker-run mini-realm (Genshin Serenitea Pot)**
- What: a separate loaded area entered via an item; a spirit caretaker collects passive currency with a storage cap that depends on rank (forcing check-ins); timed furniture crafting with limited slots; some wood must be gathered in the main world ([VGC](https://www.videogameschronicle.com/guide/serenitea-pot/); [GamerJournalist](https://gamerjournalist.com/genshin-impact-serenitea-pot-a-guide-to-the-realm-within/), April 2021, possibly outdated). Friends can visit, buy from the host's vendor, and speed up the host's crafting; a weekend traveller sells rare items.
- Why liked: a cozy home that rewards exploration.
- Cost (est.): medium (a scene, a placement list, timers). **Inference:** a caretaker with a storage cap drives return visits with no gacha or energy system.

**C6. Home visiting**
- What: load a friend's saved layout. OSRS allows visits to most houses ([OSRS Wiki](https://oldschool.runescape.wiki/w/Player-owned_house)).
- Cost (est.): cheap if homes are instanced and stored as data.

**C7. Functional or buff decor**
- What: Palia has a playable arcade cabinet ([MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)); Black Desert furniture can give buffs and raise a residence ranking ([Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/), a 2015 guide).
- Cost (est.): cheap to medium per item.

**C8. Wardrobe: unlock appearances, not items**
- What: GW2's Wardrobe unlocks a skin once per account, usable by every character, layered over stat gear ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Wardrobe)). WoW collections (mounts, pets, toys, transmog) are account-wide ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Account-wide)). FFXIV saves outfits as "plates", capped at 20 after growing from 10 ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Glamour_Dresser)).
- Cost (est.): cheap. Lock-in: separate "looks" from "stats" from day one; retrofitting is painful. FFXIV's dresser grew 200 to 800 and plates 10 to 20, so starting small is safe.

**C9. Dye / tint system**
- What: GW2 items take up to four colours; 642 dyes total; dyes unlock account-wide and also colour mounts and gliders ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Dye)).
- Cost (est.): cheap to medium. **Inference:** a mask texture (R, G, B channels mark dye zones) multiplied by two to four colour parameters on a Godot shader; the Godot palette-swap shaders found are 2D, so a 3D mask version is likely custom work ([Godot Shaders](https://godotshaders.com/shader/advanced-palette-godot-4/)).
- Risk: dye channels must be painted into every asset's textures in Blender from the start.

**C10. Collection log with milestone rewards**
- What: WoW's "Master of Minions" needs 1,000 unique pets (17-achievement series); housing XP comes from collecting decor ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Master_of_Minions)). Lost Ark has 13 regional Adventurer's Tomes tracking places, items, monsters and story, with a Codex giving hints ([Lost Ark wiki](https://lostark.fandom.com/wiki/Adventurer%27s_Tome)).
- Why liked: completionism with no new currency.
- Cost (est.): cheap. **Inference:** a collection is a set of IDs with unlock flags and an "acquired" event hook.

**C11. Companions: cosmetic follower, combat companion, autonomous worker**
- What: WoW pets and mounts are collectibles; Black Desert workers and maids are housing-linked NPCs ([Black Desert Foundry](https://www.blackdesertfoundry.com/2015/05/03/housing/)); WoW's Delve companion Brann has a talent tree and warband-shared level ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/24104270)).
- Cost (est.): cosmetic follower cheap; combat companion medium (AI); worker-style cheap if idle (see B6). No build-cost data in the sources.

**C12. Pet battles (a mini-game inside the game)**
- What: three-pet teams, ten families with a type chart (an attack deals 150% damage to a family it is strong against and 67% to one it is weak against), captured at below 35% health ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Battle_Pets)). Duels do not alter real pets.
- Cost (est.): medium to expensive (a separate combat system plus large roster).

**C13. Player expression: music, emotes, photo mode**
- What: LOTRO lets players play ABC-notation files and sync ensembles ([LOTRO Wiki](https://lotro-wiki.com/wiki/Music)); FFXIV's bard mode relies on community MIDI converters ([midi2ffxiv](https://pkg.go.dev/github.com/m13253/midi2ffxiv)). **Inference:** accepting outside file formats lets players create content without you building a composer.
- Cost (est.): music cheap-to-medium; emotes and photo mode are standard low-cost features (unsourced general knowledge).

## Part D. Social, guild, PvP and territory: the expensive half of the genre

**D1. Guild with a shared progression track**
- What: FFXIV Free Company: 30 ranks, rank rises with members' ordinary activity, unlocks chest tabs, crest customisation and land purchase; passive buffs ("Company Actions") last 24 hours with only two active ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Free_Company)). ESO unlocks a guild bank at 10 members and a store at 50, and soft-fails if membership drops (deposits stop, withdrawals continue) ([ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)).
- Cost (est.): cheap as an NPC guild with ranks, a shared chest and buffs; **inference:** these are numeric flags on a record. Expensive for real player guilds (permissions, moderation).

**D2. Timed guild loops**
- What: FFXIV airship and submersible voyages for rare items ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Free_Company)); ESO's weekly blind bidding for a trader slot ([ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)).
- Cost (est.): cheap (timers and bids).

**D3. Account-wide "small group" (Warbands)**
- What: WoW Warbands share a bank (up to 5 tabs of 98 slots), reputation and currencies across a player's own characters ([Blizzard](https://worldofwarcraft.blizzard.com/news/24115313)).
- Cost (est.): cheap. Lock-in: decide early whether progress lives on the account or the character.

**D4. Reputation / faction standing**
- What: per-faction numeric score with named thresholds that unlock rewards; WoW's Renown is account-wide ([Blizzard](https://worldofwarcraft.blizzard.com/news/24115313)). UO used two hidden axes (fame and karma) with decaying murder counts ([Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)).
- Cost (est.): cheap. **Inference:** store value plus last-updated time and compute decay lazily; keep an event log for audits.

**D5. Risk-tiered zones (Albion)**
- What: Blue (no player combat), Yellow (flagged PvP, durability damage only), Red (full loot, reputation penalty for hitting unflagged players), Black (full loot, no penalty) ([AlbionMarket.gg](https://www.albionmarket.gg/guides/zones-and-flagging)); best rewards sit in the riskier zones.
- Cost (est.): cheap as single-player "risk zones" (safe hub, durability-loss zone, lose-carried-loot zone) without PvP (inference).

**D6. Opt-in, instanced and ranked PvP**
- What: New World's Outpost Rush is instanced 20v20 with a boss that freezes the enemy score (a comeback mechanic) ([New World](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)). FFXIV Crystalline Conflict uses a star ladder with win-streak bonus, safety-net ranks and cumulative abandonment penalties ([PlayNews](https://www.playnews.gg/en/guides/final-fantasy-xiv-crystalline-conflict-season-21-guide-rank-reset-and-jobs-reworked-in-7-55), third-party).
- Cost (est.): the ladder is cheap (a small state machine); live matchmaking is expensive. **Inference:** rated queues need enough concurrent players to fill.

**D7. Open PvP with a crime system (the cautionary tale)**
- What: Ultima Online's unrestricted PvP drove away what Koster called "many hundreds of thousands of players"; fixes escalated from name colours to bounties to splitting the world into Trammel (no player attacks) and Felucca (full PvP); Koster concluded "the dream of letting players police themselves was over" ([Game Developer](https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online)). Trammel's economy reportedly collapsed because goods were safe.
- Cost (est.): expensive; the sources suggest it is a moderation burden, not a feature.

**D8. Asynchronous ("ghost") PvP**
- What: a player's saved build fights as an AI opponent. **Inference only:** no authoritative precedent was found in the notes. Pet duels that do not affect real pets are a sourced adjacent pattern ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Battle_Pets)).
- Cost (est.): medium. Risk: players don't feel an opponent's presence, and tampered builds can be uploaded unless results are resolved server-side.

**D9. Territory control with scheduled contests**
- What: New World forts give +5% XP, +20% influence, linked storage and faction buffs, suspended if taxes go unpaid ([New World](https://www.newworld.com/en-us/news/articles/pvp-vision-new-features)). Black Desert node wars give daily tax income and exclusive merchants ([Black Desert Foundry](https://blackdesertfoundry.com/?p=23161)). EVE's sovereignty strength rises with activity (an Activity Defense Multiplier up to 6, shrinking the vulnerability window from 18 to 3 hours) ([EVE University](https://wiki.eveuniversity.org/Sovnull)).
- Cost (est.): expensive with players. **Inference:** a node table `{owner, tier, tax_rate, last_tick}` with NPC factions contesting it is cheap, and "strength comes from activity" can be faked as a prosperity stat.

**D10. Three-faction map**
- What: ESO's Cyrodiil has three alliances on one map so a third side interrupts fights; campaigns score then reset ([GuildOrder](https://guildorder.com/games/eso/wiki/cyrodiil-and-the-alliance-war)). GW2 WvW matches three worlds, scores every 15 minutes (camp 5, tower 10, keep 25) ([GW2 Wiki](https://wiki.guildwars2.com/wiki/World_versus_World)).
- Cost (est.): expensive with players; medium as NPC factions.

**D11. Voluntary faction warfare with PvE points**
- What: Albion faction points also come from PvE (gathering, fishing, outposts) and buy store items ([GamingOnLinux, 2018](https://gamingonlinux.com/2018/07/the-mmo-albion-online-has-detailed-how-factional-warfare-is-going-to-work)).
- Cost (est.): cheap as a faction store plus reputation.

**D12. Mentor / newcomer network**
- What: FFXIV mentors earn status through achievements; Novice Network is capped at 512 (100 mentors); newcomers must be invited; kicks are public with reasons; mentor and newcomer in the same area both get 50% bonus EXP; rewards are deliberately modest titles and cosmetics ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network); [PlayStation Blog](https://blog.playstation.com/?p=169035)).
- Cost (est.): cheap to build, but only meaningful with real players. The hours-played limit on newcomer chat also blocks real-money traders.

**D13. Safety basics**
- What: ESO guild blacklist permission ([ESO Hub](https://eso-hub.com/en/ingame-help/player-guilds)). **Inference:** presets-only chat, mute/block, opt-in PvP, and a report button writing to a log.
- Cost (est.): cheap; the sources did not cover real moderation workflows.

**D14. Visit-based co-op (the cheap multiplayer shape)**
- What: Wuthering Waves co-op is visit-based (pre-launch comments; verify current behaviour): visitors help in fights and see the host's showcase but cannot complete the host's puzzles ([Prima Games](https://primagames.com/tips/does-wuthering-waves-have-co-op-answered)). Genshin's realm visits are similar (see C5).
- Cost (est.): medium (listen-server). Matches the single-player-first route.

## Part E. Progression, quests, exploration, narrative, traversal and mini-games

**E1. Class model: weapon defines your role**
- What: FFXIV lets one character play every job by swapping gear (not inside a duty) ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Guide_for_Players_Coming_from_World_of_Warcraft)); GW2 weapon skills occupy slots 1-5 and swap with the weapon, with 3 trait lines and one elite specialisation added per profession per expansion ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Specialization)); Tower of Fantasy skills belong to weapons, you carry two or three, and charging then switching triggers a "discharge" with lineup "resonance" bonuses ([Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)).
- Cost (est.): medium (animations and VFX per weapon); job-swap on top of that is cheap. **Inference:** content scales by adding weapons, not classes; the elite-spec pattern is a template for adding "classes" later without touching the core.
- Risk: balance is the hidden cost.

**E2. Talent trees**
- What: WoW's Dragonflight split a class tree and a spec tree (31 + 30 = 61 points at level 70 versus 7 before; row gates need points spent) ([Blizzard](https://worldofwarcraft.blizzard.com/en-gb/news/23797209)). PoE added jewel sockets that alter tree nodes in radius ([MassivelyOP](https://massivelyop.com/2015/04/10/path-of-exile-reveals-act-iv-opens-the-passive-tree-to-modification/)).
- Cost (est.): cheap content, expensive balance testing. **Inference:** jewel-style radius effects explode combinations; keep node sets small with tagged modifiers.

**E3. Skill lines with morphs (ESO)**
- What: skill lines level by use; active skills gain four ranks, then morph into one of two versions for a skill point; two bars of five skills plus an ultimate; skill points come from many sources including 113 base-game skyshards (collectibles) ([UESP](https://en.m.uesp.net/wiki/ESO:Skills)).
- Cost (est.): medium. **Inference:** tying exploration to power is cheap.

**E4. Level sync / scaling**
- What: FFXIV Level Sync lowers level and gear to a cap for a piece of content and never scales up; it applies to duties, quest battles and FATEs ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Level_Sync)).
- Cost (est.): cheap if stats are a modifier stack. Lock-in: stats stored as computed fields rather than base plus modifiers force a rewrite (inference).

**E5. Real-time skill training (EVE)**
- What: skills train in real time, even offline, in a queue ([EVE University](https://wiki.eveuniversity.org/Skills)).
- Cost (est.): cheap, but **inference:** it is an offline-monetisation mechanic that single-player players likely resent. A better analogue is expedition timers.

**E6. Exploration checklists**
- What: GW2 map completion (points of interest, vistas, waypoints, hearts; 2 Gifts of Exploration, a title and 20 achievement points for the world) ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)); FFXIV Sightseeing Log (stand at coordinates and use an emote; some need weather plus time windows; 7.5 added hints) ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Sslog)); ESO skyshards.
- Why liked: low-pressure goals with a clear end.
- Cost (est.): cheap per entry (position, trigger, reward). **Inference:** one "collectible" schema covers vistas, POIs, emote spots and puzzle ends.
- Lock-in: GW2 had to force revisits when waypoints were added to old zones, and missed rewards caused support cases ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)). Build hints from day one.

**E7. Quest structure lessons**
- What: Kaplan's GDC talk: WoW aimed for 600 quests and shipped about 2,600 because an empty quest log felt broken; quest text capped at 511 characters; put mystery in the story, not the required action; offer multiple routes; XP and gold rewards matter most; a clear tracker with markers reduces log-checking ([Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)).
- Cost (est.): cheap per quest if there are a few objective types (kill, collect, talk, reach, interact, emote-at) with stages and flags (inference).
- Risk: gimmick quests are "more fun for the designer than for the player" ([Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)).

**E8. Dynamic events / FATEs**
- What: GW2 dynamic events trigger by exploration, interaction or conditions, chain into each other and scale to nearby players; reward tiers are 100/85/75% (gold/silver/bronze) on success ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Event)). FFXIV FATEs come in seven types (kill, boss, collect, defend, escort, quest, rebuild); boss FATEs unlock via weather or prerequisite FATE counts; joining is just entering the radius ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/FATE)).
- Cost (est.): medium. **Inference:** event = trigger, state machine, spawn list, win/lose, reward, chain-next; scale to player level instead of crowd size.

**E9. Rare "hunt" marks and meta events**
- What: FFXIV hunt marks respawn about 4-6 hours after defeat and despawn 24 hours after spawning; players self-organise "trains" with outside tools ([Hunt Train guide](https://hunttrain.carrd.co/), community source). GW2's Battle for the Jade Sea runs every two hours with a split-then-merge boss, criticised as too hard for open-world content ([MassivelyOP](https://massivelyop.com/2022/03/30/flameseeker-chronicles-guild-wars-2s-open-world-is-not-the-place-for-hardcore-content/), opinion column).
- Cost (est.): marks cheap (rare spawn plus log); meta events medium to expensive. Lesson: don't gate essential rewards behind hard open-world content; ArenaNet added an alternate unlock.

**E10. Delves / roguelike runs with a companion**
- What: WoW Delves are 10-15 minute solo-or-group instances, 11 tiers, with a companion and talent tree and seasonal new companions; chests give temporary powers ([Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/24104270)). Torghast (floors, pick-one temporary "powers" after each floor, a chasing enemy after too many deaths) is the earlier template; sources conflict on whether layouts re-randomise ([Den of Geek](https://www.denofgeek.com/games/world-of-warcraft-shadowlands-torghast-dungeon-preview-impressions-gameplay/); [Wowhead](https://www.wowhead.com/news=312069/blizzards-shadowlands-preview-of-torghast-tower-of-the-damned)).
- Why liked: short sessions, replayable, no need for a group.
- Cost (est.): medium. **Inference:** room templates, a pool of temporary power cards, a tier number, a companion. Seasonal rotation is a data swap.

**E11. NPC companions in group content**
- What: FFXIV Duty Support fills NPC party members automatically ([Siliconera](https://www.siliconera.com/ffxiv-a-realm-reborn-duty-support-trust-system-and-6-1-changes-detailed/)); WoW Follower Dungeons let NPC followers fill tank/healer/DPS "at their own pace" ([GameSpot](https://www.gamespot.com/articles/wow-dragonflight-will-soon-let-players-run-dungeons-with-npc-companions/1100-6519243/)).
- Cost (est.): medium (companion AI with a role setting). One companion system covers both.

**E12. Mini-games**
- What: Triple Triad is a 3x3 card game with 326 cards (as of a Nov 2021 guide), cards dropped from existing content, daily rotating rule variants, and a mount for completing 312 cards ([Icy Veins](https://www.icy-veins.com/ffxiv/guide-to-triple-triad)). FFXIV fishing plans each fish's habitat and weather from lore first ([Icy Veins](https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/)). Chocobo racing has a breed-train-race loop ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Chocobo_race)). Palia uses cooking timing mini-games ([Game Informer](https://www.gameinformer.com/preview/2023/08/02/building-a-new-life)).
- Cost (est.): fishing with conditions cheap-to-medium; card game medium (opponent roster is data); racing medium; pet battles medium-expensive.

**E13. Traversal toys and mounts**
- What: Tower of Fantasy offers a summonable bike, a cooldown-limited jetpack and a hoverboard ([Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)). GW2 mounts each have a unique movement ability (leap, high ledges, flying) unlocked through mastery tracks; designers added no-mount zones to protect jumping puzzles ([GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/); [GW2 Wiki](https://wiki.guildwars2.com/wiki/Mount)).
- Cost (est.): single-speed mount cheap; movement-ability mounts, gliding and grappling medium to expensive because levels must be designed around them.
- Lock-in: adding movement abilities later forces a map review pass (GW2 had to).

**E14. Fast travel**
- What: FFXIV aetherytes: attune on first visit, then pay to teleport; up to three favoured destinations cost less ([GGRecon](https://www.ggrecon.com/guides/ffxiv-aetheryte-explained/)). GW2 waypoints count toward map completion.
- Cost (est.): cheap; doubles as a loading boundary (inference).

**E15. Narrative delivery ladder**
- What: SWTOR's fully voiced animated branching stories, GW2's simplified cutscenes plus clickable choices, LOTRO's text boxes ([Ten Ton Hammer](https://www.tentonhammer.com/articles/epic-storytelling-guild-wars-2-vs-its-contenders.amp), c. 2012, dated).
- Cost (est.): text cheap; voiced stills medium; animated branching expensive. **Inference:** "store the choice as a flag, reference it later" is cheaper than branching scenes.

**E16. Daily / weekly commission board**
- What: Lost Ark's Una's Tasks: up to 3 dailies, weekly tasks, a reputation track, a points-to-token ladder, and each task points to an area ([Exputer](https://exputer.com/guides/lost-ark-unas-tasks/), a guide site).
- Cost (est.): cheap. Risk: see F2 on weekly gates.

## Part F. Live-ops, retention, quality of life and accessibility

**F1. Seasonal "fork" structure**
- What: Path of Exile leagues start fresh characters in a new ruleset and move them to a permanent mode afterward; mechanics are trialled and only some merged ([Game Wisdom](https://game-wisdom.com/general/design-philosophy-behind-poe-2s-seasonal-model-resetting-everything-works)). Bestiary was dropped for upkeep and mismatch reasons ([Mein-MMO](https://mein-mmo.de/en/this-is-why-the-bestiary-league-from-path-of-exile-is-leaving-and-how-fans-are-reacting,233010/)). OSRS Leagues are self-contained, with mostly cosmetic carry-over (league length sources conflict; see the verification section) ([OSRS Wiki](https://oldschool.runescape.wiki/w/Raging_Echoes_League)). Diablo 4 seasons run three months, four a year, with a Season Journey ([Maxroll](https://maxroll.gg/d4/news/diablo-4-post-launch-update-seasons-and-more)).
- Cost (est.): cheap-to-medium. **Inference:** a season is a modifier ruleset plus fresh-character ladder plus cosmetic trophies, announced two or more months ahead, and doubles as a pipeline for testing mechanics before merging. Keep a "kill list" of mechanics with ongoing upkeep.

**F2. Weekly gates and battle passes: what players resent**
- What: WoW's weekly Great Vault (pick one reward, the rest vanish) and weekly-capped crests drew "progress feels capped" complaints ([AllClash](https://www.allclash.com/wow-midnight-season-2s-gearing-treadmill-why-progress-feels-capped/), a site that also sells boosting). Players resent expiring passes in full-price games but accept never-expiring cosmetic ones (Helldivers 2 Warbonds) ([Icy Veins](https://www.icy-veins.com/d4/news/diablo-4-battle-pass-model-questioned/)). A busy-adult analysis proposes three tests: catch up in about five minutes, a satisfying core loop without seasonal goals, and quitting mid-session costs nothing ([Two Average Gamers](https://www.twoaveragegamers.com/live-service-games-busy-adults-2026/), opinion).
- Cost (est.): cheap. **Inference:** make caps soft (diminishing returns) and add bad-luck protection.

**F3. Community goals**
- What: Helldivers 2 Major Orders are hand-authored, time-limited goals with a reward for everyone on success; progress display lagged under load; Arrowhead later restricted rewards to players who logged in during the campaign ([GamesRadar](https://gamesradar.com/helldivers-2-major-orders); [FRVR](https://frvr.com/blog/helldivers-2-makes-huge-major-order-change/)).
- Cost (est.): cheap in tech (one counter); costly in authoring. **Inference:** a solo version is a pre-scripted rotation fed by the player plus NPC contributors on a timer.

**F4. Realistic solo cadence**
- What: one commercial indie-live-ops blog suggests stabilise, QoL, one meaningful update, then updates every 4-6 weeks, favouring modifiers, cosmetics and challenge modes ([StraySpark](https://www.strayspark.studio/blog/liveops-indie-developers-post-launch)). Valheim's team said updates are slow because systems are tightly coupled ([PCGamesN](https://www.pcgamesn.com/valheim/updates-slow)).
- Cost (est.): the main cost is attention, not code. Tool-generated content (modifiers, data-driven events) beats hand-authored zones for cadence (inference).

**F5. Accessibility basics**
- What: remappable input, readable text, no colour-only information, subtitles, difficulty options, separate volume sliders, saved settings ([Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/)). Godot 4.5 added experimental AccessKit screen-reader support ([Godot](https://godotengine.org/releases/4.5/)); what changed by 4.7 was not checked.
- Cost (est.): cheap early, expensive to retrofit. Lock-in: UI must be built with Control containers and theme-based scaling; input must go through named actions.

**F6. Newcomer and returner onboarding**
- What: FFXIV paired a free-login campaign with Duty Support so returners could enter old dungeons immediately (headline-only source, so treat as unconfirmed) ([PCGamesN](https://www.pcgamesn.com/final-fantasy-xiv/free-login-event)); "Returner" status goes to players away 45+ days ([Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network)).
- Cost (est.): cheap. **Inference:** a "what's new since you left" panel plus a catch-up boost that expires only on use.

**F7. Mods and addons**
- What: WoW addons are Lua and XML, with a protection boundary ("taint"), a free-only policy and out-of-date gating ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Addons)). Garry's Mod moved to Steam Workshop partly to remove a hosting cost of roughly £7,000 a month (pounds, per the article's headline) ([PCGamesN](https://www.pcgamesn.com/article/garry-steam-workshop-will-save-me-seven-thousand-pounds-month)).
- Cost (est.): cheap if content is already data-driven; real costs are API stability, security and curation. **Inference:** data-only mods are far safer than script mods.

**F8. Telemetry, anti-cheat and privacy**
- What: track a few metrics (D1/D7/D30 retention, meaning the share of players still playing 1, 7 and 30 days after they start; crash rate, completion rates) ([Wayline](https://www.wayline.io/blog/essential-game-analytics-metrics-track)); treat IPs and persistent IDs as personal data ([Bugnet](https://bugnet.io/blog/crash-reporting-gdpr-indie-games), not legal advice). "Never trust the client"; validate every command; paid entry raises the cost of new accounts after a ban ([Mirror docs](https://mirror-networking.gitbook.io/docs/faq/cheating)).
- Cost (est.): cheap to start; moderation and anti-cheat grow with player count.

**F9. Monetisation fit**
- What: GW2 went buy-to-play with a mostly cosmetic gem store ([PC Gamer](https://www.pcgamer.com/uk/guild-wars-2-core-game-is-now-free)); PoE's co-founder argues pay-to-win trades long-term health for short-term revenue ([Notebookcheck](https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html)). Palia's shop is cosmetics-only ([MassivelyOP](https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/)).
- Lock-in: selling anything with gameplay power makes later removal impossible (inference). No conversion benchmarks were found.

## Part G. Anime-style lessons, indie MMO-lite precedents and Godot tools

**G1. What anime action games borrow**
- Genshin-style home realm, Wuthering Waves visit co-op, Tower of Fantasy weapon-bound skills and traversal toys (see C5, D14, E1, E13). Star Resonance drew criticism for fetch quests, "floaty" combat, many currencies and frequent purchase prompts (single reviewer) ([RPG Site](https://www.rpgsite.net/feature/18919-blue-protocol-star-resonance-pleasantly-repetitive-experience-that-leaves)). **Inference:** copy the structures (home, visit co-op, weapon identity); avoid the busywork.
- Cost (est.): see individual entries.

**G2. Identity layer separate from power (Simulacra)**
- What: Tower of Fantasy's Simulacra unlock signature weapons but have no skills or stats of their own, acting as a cosmetic identity layer ([Pocket Tactics](https://www.pockettactics.com/tower-of-fantasy/review)).
- Cost (est.): cheap-to-medium; fits anime character art well (inference).

**G3. Traveling merchant and caretaker patterns**
- What: Genshin's weekend traveller sells rare items ([VGC](https://www.videogameschronicle.com/guide/serenitea-pot/)).
- Cost (est.): cheap.

**G4. Identify-and-roll loot (Wynncraft)**
- What: class choice with skill trees, rarity plus stat rolls plus an "identify" step, teleport scrolls to visited cities, built as a Minecraft-mod MMO ([PC Gamer](https://www.pcgamer.com/uk/welcome-to-wynncraft-a-full-fat-minecraft-mmo-mod)).
- Cost (est.): cheap.

**G5. The honest indie MMO warning (Project Gorgon)**
- What: a two-person core, 8,000-10,000 hours, a zone-based engine with limited instancing and no phasing so tools could add systems quickly, "undirected" design built around many activities; the developer advises gaining years of experience first. A tutorial curse that turned players into cows caused rage-quits ([MassivelyOP](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/)).
- Lesson: variety through many small activities is feasible; a persistent shared world is the scope killer.

**G6. Godot plugins (candidates only; none verified for Godot 4.7)**
- Dialogue: Dialogic (MIT, 1.0 in April 2021; the source is old) ([GameFromScratch](https://gamefromscratch.com/dialogic-new-conversation-system-for-the-godot-game-engine/)); Dialogue Manager appears on itch.io and the Asset Library, but its docs were not read ([itch.io](https://nathanhoad.itch.io/godot-dialogue-manager)).
- Quests: Nexus Forge, a free MIT plugin for Godot 4.4+, in open beta 0.1.1, with a dialogue graph editor, staged quests and items; docs partly outdated ([itch.io](https://ketei.itch.io/nexus-forge-godot-plugin)).
- Inventory: GLoot, MIT, listed for Godot 4.2+ ([Asset Library](https://godotengine.org/asset-library/asset/8663)).
- Grid placement: "Grid Placement for Godot 4", listing only ([itch.io](https://chris-tutorials.itch.io/grid-building-godot)).
- Tint shaders: 2D palette shaders exist ([Godot Shaders](https://godotshaders.com/shader-tag/palette-swap/)); a 3D mask tint is general technique, unsourced.
- Cost-vs-risk note (inference): each plugin adds a dependency whose maintenance you do not control; the data-driven design in the lock-in list reduces switching cost.

## Shared frameworks: build about seven engines, get most of the menu

These groupings are inference by the research notes and this report, built from the games above; the notes did not find developer talks confirming that the games share code this way.

| Framework | Core data | Features that reuse it |
|---|---|---|
| World-entity framework (id, location, conditions such as time/weather/prerequisites, trigger, reward, log entry) | Typed rows | Exploration checklists (E6), hunt marks (E9), dynamic events (E8), rare fish and big fish (E12), vistas, jumping-puzzle ends, traveling merchants (G3) |
| Collection-log and currency framework | Item IDs with rarity, unlock flags, completion rewards | Wardrobe and dyes (C8-C9), pets and mounts (C11-C12), tomes (C10), cards (E12), fish, housing decor budget (C2), reputation rewards (D4) |
| Run / scenario framework | Encounter templates, power pool, tier number, companion | Delves and roguelike runs (E10), companion dungeons (E11), seasonal challenge modes (F1), boss-rush "ghost" fights (D8) |
| Timer / idle framework | Job rows with end-timestamps and caps | Workers (B6), caretaker collection (C5), guild voyages (D2), crafting slots, expedition timers (E5 alternative) |
| Progress-container framework | A container of nodes plus an unlock currency | Skill lines (E3), talent trees (E2), weapon mastery (E1), traversal masteries (E13), guild ranks (D1), house levels (C2) |
| Modifier-stack stats | Base + level curve + gear + sync cap | Level sync (E4), buffs, guild buffs (D1), seasonal modifiers (F1), difficulty tiers (E10) |
| Board / ladder framework | A bounded task list with points and rewards | Commission board (E16), community goals (F3), town-restoration meter (B7), faction store (D11) |

## Cheap versus expensive route: the architecture ladder

All steps are inference from the notes; no source tested this exact progression, and the notes found no postmortem of a single-player-to-multiplayer rebuild.

| Step | What it is | Cost (est.) | What you get | What it needs |
|---|---|---|---|---|
| 1. Single-player with MMO-style systems | Levels, gear, collections, hubs, fast travel, NPC "town population", NPC guild, NPC factions, seasons as modifier rulesets | Cheap-medium | Most of Parts B, C, E and F | Data-driven content, versioned saves |
| 2. Drop-in co-op (2-4 players) | Host-as-server over Godot's ENet; visit-a-friend homes; shared run instances | Medium | Visit co-op (D14), co-op delves, shared hubs | Every action routed through a rules layer that can later become a network request |
| 3. Small dedicated server | Headless build, accounts, database, tens of players, one instance per dungeon | Expensive to operate | Async auction house, shared community goals, leaderboards, small guilds | Hosting, backups, security, report tools, a patching routine that does not break saves |
| 4. Full persistent MMO | Matchmaking, sharding, live-ops, anti-cheat, moderation | Not realistic solo | Open PvP, territory, politics | Team and revenue; the sources' own scope warnings apply |

One sourced caution on the middle steps: Godot's dedicated-server export is straightforward, but "tick rate and replication load are game-specific and should be measured," and self-hosting means you operate and capacity-plan it yourself ([Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)). The scope-warning source recommends a vertical slice (one small, fully playable section) and finishing a small game first ([Wayline](https://www.wayline.io/blog/dont-build-an-mmo-scaling-indie-game-project), opinion).

## Early decisions that lock you in

Decisions marked (S) have a sourced example of the pain; the rest are inference.

1. **Where authority lives.** Anything that trusts the client for damage, inventory or position forces a rewrite for competitive or shared play. Cheapest hedge: even in single-player, the player "asks" a rules layer to approve actions.
2. **Identity and scope.** Network ID versus account ID (S, [Supercraft](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)); progress on the account versus the character (S, Warbands: [Blizzard](https://worldofwarcraft.blizzard.com/news/24115313)).
3. **Save format.** Stable string IDs, never array positions; a version number with migration steps; account, character and world data kept separate. Numeric limits baked into saves (S: OSRS's 32-bit XP cap) ([OSRS Wiki](https://oldschool.runescape.wiki/w/Experience_table)).
4. **Stats as base plus modifiers.** Computed stat fields make sync, buffs and seasonal rules a rewrite.
5. **Currency and binding model.** Gold versus item-currency, bind-on-pickup versus tradable (S: PoE built everything on this choice, [GGG](https://pathofexile.com/forum/view-thread/55102)); tier scaling factor (S: Albion's value doubling, [AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit)).
6. **Recipe discoverability and idle rates.** Hidden versus listed; passive production rates that players optimise around.
7. **Looks versus stats.** Separate appearance IDs and dye channels from the start; dye masks must be painted into every asset.
8. **Housing performance budget.** ESO's caps were performance-driven and unmoved for nine years (S, [ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)).
9. **World-state scope.** Per-player versus global flags; one-player assumptions in world state block co-op later.
10. **Traversal ability plan.** Retrofitting gliding or mounts forced GW2 to review old maps (S, [GamesBeat](https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/)); versioned collectibles broke map completion (S, [GW2 Wiki](https://wiki.guildwars2.com/wiki/Map_completion)).
11. **Combat tick and feel.** A slow fixed tick (OSRS style) lowers netcode cost but fixes your combat feel.
12. **Accessibility and input.** Named input actions, scalable UI, subtitles routed through one shared function: cheap now, expensive later (inference built on the [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/)).
13. **Monetisation.** Selling power cannot be undone (inference supported by [Notebookcheck](https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html)).

## What could not be verified

**Not researched or blocked.** Several fetches were blocked, so these are unsourced: official Godot docs on high-level multiplayer, spawners/synchronizers and dedicated-server export (the pages returned navigation only or just a meta description); anything specific to Godot 4.7 (multiplayer API changes, accessibility changes, placed-object performance, plugin compatibility). No source covered Star Wars Galaxies or LOTRO housing, GW2 home instance or guild halls, WoW rated PvP, FFXIV Frontlines, EVE anti-botting, WoW Token, GW2 Trading Post fees, Toram Online, Mabinogi, Dragon Nest, Fantasy Life, Lost Ark islands, emotes, photo mode, museums, rifts and invasions, FFXIV crafting rotations, Albion's Destiny Board mechanics, mod-loading in Godot, and moderation workflows. Architecture for Albion, Black Desert, Lost Ark and Ultima Online was not obtained.

**Third-party or vendor-only claims.** Albion numbers (return rates, taxes) come from AlbionMarket.gg, not the developer. Diablo 4 trade rules came from a third-party guide. Godot server advice comes from vendor blogs (Supercraft, Gameye). The Crystalline Conflict season details came from a third-party guide. The Hunt Train, Una's Tasks and PoE league cycle details came from community or guide sites. Wayline, StraySpark, Bugnet and Two Average Gamers are opinion or commercial blogs. The EVE "monthly economic report" values were not on the page text, so no figures are quoted.

**Conflicts and inconsistencies.**
- ESO's housing article lists Notable collectible limits as 55/110 in one table and 20/40 in comparison text; treat both numbers as unverified ([ESO Hub](https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49)).
- OSRS Leagues: a fan guide says about 6 weeks, while the wiki says Raging Echoes ran 8 weeks ([Guild Order](https://guildorder.com/games/osrs/wiki/seasonal-leagues); [OSRS Wiki](https://oldschool.runescape.wiki/w/Raging_Echoes_League)).
- Torghast: one preview says floor layouts are fixed with procedural spawns, another says wings re-randomise each entry; both were alpha-era ([Den of Geek](https://www.denofgeek.com/games/world-of-warcraft-shadowlands-torghast-dungeon-preview-impressions-gameplay/); [Wowhead](https://www.wowhead.com/news=312069/blizzards-shadowlands-preview-of-torghast-tower-of-the-damned)).
- The Black Desert workers page has an internal 41:59 versus 41:39 inconsistency; the GW2 WvW wiki has internal inconsistencies in map count and time conversion.

**Dated sources.** Genshin Pot guide (April 2021); Wuthering Waves co-op (pre-launch comments); Black Desert housing guide (2015); Albion faction warfare (2018); WoW pet cap (patch 5.1.0); Triple Triad guide (Nov 2021); narrative comparison (c. 2012); Dialogic (2021 article); EVE architecture page (old, possibly outdated); Palia (2023). Verify current behaviour before copying numbers.

**What the cost ratings are.** Every cheap/medium/expensive rating and every solo-dev feasibility judgment in this report is an estimate; the notes found no developer-hour data for any of these systems. No source supplied retention or engagement metrics for collections, seasons or housing.

**Headline-only items excluded.** A few claims in the notes were seen only as headlines (for example the WoW layering news item, the GW2 megaserver motive article, the FFXIV free-login campaign headline, Steam paid-mods backlash) and are not relied on above.

## Conclusion

Two things changed in the reading of this research. First, the line between "MMO feature" and "single-player feature" is mostly about whether the system needs strangers: crafting models, housing, collections, companions, guild ranks, reputation, risk zones, events, delve-style runs, seasons and community goals all degrade gracefully into NPC-populated, timestamp-driven versions, while auction houses, ranked queues, territory wars and chat need real concurrency and policing. The sources' hardest-won lessons (Ultima Online's moderation burden, OSRS's bot arms race, GW2's years of population restructuring) are all about the second group.

Second, the strongest differentiator for a solo anime game is probably not any one feature but the choice of frameworks: a world-entity engine, a collection-log engine, a run engine, a timer engine and a modifier-stack for stats would deliver most of the menu above as data. The sources also flag a pattern worth taking seriously: the one anime example reviewed here (a single reviewer's view) was criticised for busywork and monetisation prompts, not for missing systems, which hints that a smaller set of well-hinted, well-rewarded systems will beat a broad checklist.

## Sources

Architecture and world
- https://warcraft.wiki.gg/wiki/Sharding_(term)
- https://wiki.guildwars2.com/wiki/Megaserver
- https://highscalability.com/eve-online-architecture/
- https://oldschool.runescape.wiki/w/Game_tick
- https://consolegameswiki.com/wiki/Data_Center
- https://aws.amazon.com/blogs/gametech/the-unique-architecture-behind-amazon-games-seamless-mmo-new-world
- https://pt.uesp.net/wiki/Online:Megaservers
- https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/
- https://gameye.com/blog/godot-dedicated-server-hosting/
- https://www.wayline.io/blog/dont-build-an-mmo-scaling-indie-game-project
- https://rpgamer.com/2022/02/letter-from-the-producer-details-future-final-fantasy-xiv-plans/
- https://maxroll.gg/d4/news/diablo-4-post-launch-update-seasons-and-more

Economy, crafting, life skills
- https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions
- https://wiki.guildwars2.com/wiki/Mystic_Forge
- https://albionmarket.gg/guides/crafting-and-refining-profit
- https://www.blackdesertfoundry.com/workers/
- https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing
- https://aywren.com/2019/11/14/ffxiv-restoring-ishgard-patch-5-11
- https://ffxiv.consolegameswiki.com/wiki/Market_Board
- https://oldschool.runescape.wiki/w/Economy
- https://oldschool.runescape.wiki/w/Grand_Exchange
- https://oldschool.runescape.wiki/w/Bond
- https://oldschool.runescape.wiki/w/Skills
- https://oldschool.runescape.wiki/w/Experience_table
- https://pathofexile.com/forum/view-thread/55102
- https://www.eveonline.com/news/view/monthly-economic-report-april-2026
- https://wiki.eveuniversity.org/Market
- https://wiki.eveuniversity.org/Industry
- https://www.antoinebuteau.com/virtual-economies-book-summary/

Housing, cosmetics, collections, companions
- https://icy-veins.com/ffxiv/housing-guide
- https://warcraft.wiki.gg/wiki/Housing
- https://eso-hub.com/en/news/eso-housing-slots-increase-up-to-900-in-update-49
- https://www.blackdesertfoundry.com/2015/05/03/housing/
- https://oldschool.runescape.wiki/w/Player-owned_house
- https://wiki.guildwars2.com/wiki/Wardrobe
- https://wiki.guildwars2.com/wiki/Dye
- https://ffxiv.consolegameswiki.com/wiki/Glamour_Dresser
- https://warcraft.wiki.gg/wiki/Account-wide
- https://warcraft.wiki.gg/wiki/Master_of_Minions
- https://warcraft.wiki.gg/wiki/Battle_Pets
- https://lostark.fandom.com/wiki/Adventurer%27s_Tome
- https://lotro-wiki.com/wiki/Music
- https://pkg.go.dev/github.com/m13253/midi2ffxiv
- https://www.videogameschronicle.com/guide/serenitea-pot/
- https://gamerjournalist.com/genshin-impact-serenitea-pot-a-guide-to-the-realm-within/

Social, guild, PvP, territory
- https://ffxiv.consolegameswiki.com/wiki/Free_Company
- https://eso-hub.com/en/ingame-help/player-guilds
- https://worldofwarcraft.blizzard.com/news/24115313
- https://www.albionmarket.gg/guides/zones-and-flagging
- https://www.newworld.com/en-us/news/articles/pvp-vision-new-features
- https://www.playnews.gg/en/guides/final-fantasy-xiv-crystalline-conflict-season-21-guide-rank-reset-and-jobs-reworked-in-7-55
- https://www.gamedeveloper.com/design/a-brief-history-of-murder-in-ultima-online
- https://blackdesertfoundry.com/?p=23161
- https://wiki.eveuniversity.org/Sovnull
- https://guildorder.com/games/eso/wiki/cyrodiil-and-the-alliance-war
- https://wiki.guildwars2.com/wiki/World_versus_World
- https://gamingonlinux.com/2018/07/the-mmo-albion-online-has-detailed-how-factional-warfare-is-going-to-work
- https://ffxiv.consolegameswiki.com/wiki/Mentor_System_and_Novice_Network
- https://blog.playstation.com/?p=169035
- https://primagames.com/tips/does-wuthering-waves-have-co-op-answered

Progression, quests, exploration, narrative, traversal, mini-games
- https://ffxiv.consolegameswiki.com/wiki/Guide_for_Players_Coming_from_World_of_Warcraft
- https://wiki.guildwars2.com/wiki/Specialization
- https://www.pockettactics.com/tower-of-fantasy/review
- https://worldofwarcraft.blizzard.com/en-gb/news/23797209
- https://massivelyop.com/2015/04/10/path-of-exile-reveals-act-iv-opens-the-passive-tree-to-modification/
- https://en.m.uesp.net/wiki/ESO:Skills
- https://ffxiv.consolegameswiki.com/wiki/Level_Sync
- https://wiki.eveuniversity.org/Skills
- https://wiki.guildwars2.com/wiki/Map_completion
- https://ffxiv.consolegameswiki.com/wiki/Sslog
- https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes
- https://wiki.guildwars2.com/wiki/Event
- https://ffxiv.consolegameswiki.com/wiki/FATE
- https://hunttrain.carrd.co/
- https://massivelyop.com/2022/03/30/flameseeker-chronicles-guild-wars-2s-open-world-is-not-the-place-for-hardcore-content/
- https://worldofwarcraft.blizzard.com/en-us/news/24104270
- https://www.denofgeek.com/games/world-of-warcraft-shadowlands-torghast-dungeon-preview-impressions-gameplay/
- https://www.wowhead.com/news=312069/blizzards-shadowlands-preview-of-torghast-tower-of-the-damned
- https://www.siliconera.com/ffxiv-a-realm-reborn-duty-support-trust-system-and-6-1-changes-detailed/
- https://www.gamespot.com/articles/wow-dragonflight-will-soon-let-players-run-dungeons-with-npc-companions/1100-6519243/
- https://www.icy-veins.com/ffxiv/guide-to-triple-triad
- https://www.icy-veins.com/ffxiv/news/developing-ffxiv-big-fish-together-with-ryuta-suyama/
- https://ffxiv.consolegameswiki.com/wiki/Chocobo_race
- https://www.gameinformer.com/preview/2023/08/02/building-a-new-life
- https://gamesbeat.com/guild-wars-2-path-of-fire-designer-explains-why-their-mounts-stand-out-in-the-mmo-crowd/
- https://wiki.guildwars2.com/wiki/Mount
- https://www.ggrecon.com/guides/ffxiv-aetheryte-explained/
- https://www.tentonhammer.com/articles/epic-storytelling-guild-wars-2-vs-its-contenders.amp
- https://exputer.com/guides/lost-ark-unas-tasks/

Live-ops, retention, QoL, accessibility, monetisation, mods
- https://game-wisdom.com/general/design-philosophy-behind-poe-2s-seasonal-model-resetting-everything-works
- https://mein-mmo.de/en/this-is-why-the-bestiary-league-from-path-of-exile-is-leaving-and-how-fans-are-reacting,233010/
- https://www.notebookcheck.net/Path-of-Exile-co-creator-online-RPGs-must-protect-their-economies-even-if-it-costs-developers-cash.1199206.0.html
- https://oldschool.runescape.wiki/w/Raging_Echoes_League
- https://guildorder.com/games/osrs/wiki/seasonal-leagues
- https://www.allclash.com/wow-midnight-season-2s-gearing-treadmill-why-progress-feels-capped/
- https://www.icy-veins.com/d4/news/diablo-4-battle-pass-model-questioned/
- https://www.twoaveragegamers.com/live-service-games-busy-adults-2026/
- https://gamesradar.com/helldivers-2-major-orders
- https://frvr.com/blog/helldivers-2-makes-huge-major-order-change/
- https://www.strayspark.studio/blog/liveops-indie-developers-post-launch
- https://www.pcgamesn.com/valheim/updates-slow
- https://gameaccessibilityguidelines.com/basic/
- https://godotengine.org/releases/4.5/
- https://www.pcgamesn.com/final-fantasy-xiv/free-login-event
- https://warcraft.wiki.gg/wiki/Addons
- https://www.pcgamesn.com/article/garry-steam-workshop-will-save-me-seven-thousand-pounds-month
- https://www.wayline.io/blog/essential-game-analytics-metrics-track
- https://bugnet.io/blog/crash-reporting-gdpr-indie-games
- https://mirror-networking.gitbook.io/docs/faq/cheating
- https://www.pcgamer.com/uk/guild-wars-2-core-game-is-now-free

Anime, indie and Godot
- https://www.rpgsite.net/feature/18919-blue-protocol-star-resonance-pleasantly-repetitive-experience-that-leaves
- https://massivelyop.com/2023/08/02/singularity-6-interview-palia-stakes-its-claim-as-the-cozy-cottagecore-sandbox-to-beat/
- https://www.pcgamer.com/uk/welcome-to-wynncraft-a-full-fat-minecraft-mmo-mod
- https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/
- https://gamefromscratch.com/dialogic-new-conversation-system-for-the-godot-game-engine/
- https://nathanhoad.itch.io/godot-dialogue-manager
- https://ketei.itch.io/nexus-forge-godot-plugin
- https://godotengine.org/asset-library/asset/8663
- https://chris-tutorials.itch.io/grid-building-godot
- https://godotshaders.com/shader/advanced-palette-godot-4/
- https://godotshaders.com/shader-tag/palette-swap/

## Questions to help you pick

1. Do you want the world to feel shared (other real people visible) or are NPC-populated towns and friend-visits enough?
2. Which fantasy pulls you most: a home you decorate, a business you run (crafting and workers), a world you fully explore, or a build you perfect in combat?
3. How much do you want things to keep happening while you are away (idle workers, voyages, caretakers), versus everything requiring you to be present?
4. Would you rather have short repeatable runs (delve-style) or long authored story and zones as your main content?
5. Do you want any PvP at all, and if so, would opt-in duels or ghost fights against saved builds satisfy it?
6. Should time-limited things exist (seasons, weekly tasks), or should everything be permanent and finishable at your own pace?
7. How important is collecting (cosmetics, dyes, pets, mounts, cards, fish), and which type excites you most?
8. Is your target a game you finish and release, or one you keep updating for years? That decides how much of the lock-in list matters now.
