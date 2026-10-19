# Raw research notes for report 5: Anime town and trade world design

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-5-town-trade-world.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: anime_layer_and_architecture.md

# Anime-show storytelling layer and living-world simulation architecture (Godot 4.x, solo dev)

Research status: ~27 tool calls. Background files skimmed (crafting data architecture, anime/indie gap-fill, activity-ideas report) and not redone; the crafting report's Resource-vs-JSON findings are referenced, not repeated. Nothing installed; plugins are LIST ONLY. Web search returned mostly bare link lists, so many claims rest on a single fetched page. Nothing here is confirmed for Godot 4.7 unless stated. Large areas could NOT be sourced (Persona, Genshin, Fire Emblem Three Houses, Spiritfarer, Dragon Quest XI, Kingdom Hearts, Fantasy Life, GDC talks on Stardew/Kenshi internals); they are in Gaps rather than filled from memory. Plain-English glossary: "tick" = one step of the simulation clock; "catch-up" = fast-forwarding the world to account for time the player was away; "event bus" = a central mailbox where systems announce things happened without knowing who listens; "command" = a small data record describing an action ("player 1 buys item X") that one function executes.

## Q1. What story-delivery techniques give the strongest anime-show feel for the least production cost?

### Takeaway
The sourced evidence supports a cheap, repeatable structure: a recurring loop (routine stretch, free time for relationship scenes, then an outing to somewhere new), optional location-triggered two-character "talk scenes" with a small choice that shifts a relationship number, and a rotating party. Everything else I'd suggest for "episode" feel (recaps, opening/ending moments, banter) is inference or unsourced and listed as such.

### Cited Findings
- Trails of Cold Steel (reviewer description): repeating loop of school time, then a free day to "mess around with friends" and build social links while doing some quests, then a field study to a new location; the school is the main hub; bonding on free days advances characters' personal story threads and unlocks combat "Link" abilities; the party changes each field study (reviewer rarely travels with the same member twice in a row), the game keeps party levels in line with the player's and auto-unequips gear on leaving so swaps are cheap. The review does not itself call the game anime-like or describe named chapters. — [RPGSite review](https://dev.rpgsite.net/review/4701-the-legend-of-heroes-trails-of-cold-steel-review)
- Xenoblade Chronicles DE "Heart-to-Heart": an optional two-character cutscene tied to a specific map location (marked on the map), gated by an Affinity requirement (sometimes a story event/level, sometimes a time of day such as night); the player picks one of two dialogue answers (+4 Affinity if right, -4 if wrong); found ones are listed under Collectables, unfound ones show on maps. — [iMore guide](https://imore.com/xenoblade-chronicles-definitive-edition-heart-heart-guide)
- Stardew Valley NPCs use per-day schedule scripts with priority keys (season+day, weekday, hearts thresholds, rain, then fallbacks); this is a data-only way to make a town feel alive and to stage "scene" positions. See Q2 for details. — [Stardew Wiki: Schedule data](https://stardewvalleywiki.com/Modding:Schedule_data)
- RimWorld's designer frames story as emerging from "interactions between tuned systems" ("the real engine of story"), with personality traits that each affect gameplay, generated family ties meant to give mechanics emotional weight, and a small cast so the player gets to know each colonist. — [Game Developer](https://gamedeveloper.com/design/how-i-rimworld-i-fleshes-out-the-i-dwarf-fortress-i-formula)
- Dwarf Fortress's Tarn Adams: stripped-down graphics help because "people are able to create their own stories"; the brothers' ideas grew from telling each other stories. — [Technical.ly](https://technical.ly/brooklyn/2014/05/21/dwarf-fortress-adams/)
- Dialogue-tool candidates (LIST ONLY, not installed): see table below.

| Candidate | What it is | Licence | Godot version | Source |
|---|---|---|---|---|
| Dialogic 2 | Plugin for dialogs, visual novels, RPGs and character management; timeline-based | MIT | "at least Godot 4.3" (per an aggregator page; 4.7 compatibility NOT confirmed) | [ecosyste.ms entry](https://awesome.ecosyste.ms/projects/github.com%2Fdialogic-godot%2Fdialogic) |
| Dialogue Manager (Nathan Hoad) | Text-file dialogue with built-in editor and syntax highlighting; installs into res://addons | Not stated on the page I read (verify on repo; I have not confirmed it) | Godot 4.4+ for current version; v3.3 for 4.3; v2.x for 4.3 and earlier; v1.x for Godot 3 (4.7 NOT confirmed) | [install docs mirror](https://mintlify.wiki/nathanhoad/godot_dialogue_manager/installation) |
| Yarn Spinner for Godot | Write dialogue in Yarn language, run in Godot; GDScript or C#, feature parity | Not stated on page read | Not stated on page read | [Yarn Spinner docs](https://yarnspinner.dev/docs/godot/) |
| Others seen in search result titles only (not opened): YADS, Bonnie Dialogue Manager for 4.0, Clyde Dialogue | unknown | unknown | unknown | [Asset Library edit page: Bonnie](https://www.godotengine.org/asset-library/asset/edit/8035), [Clyde](https://www.godotengine.org/asset-library/asset/edit/8793), [YADS](https://swampguru.itch.io/yads) |

### Inferences
- Cheapest strongest "anime feel" stack (inference from the sourced loop above plus general practice, not tested): (1) an "episode" = a calendar block with one title card, one main objective, and 2-4 optional "free time" scenes; (2) scenes are data rows (who, where, when, requirement, 2 choices, relationship delta) played by ONE reusable cutscene template (fixed camera rigs: two-shot, over-shoulder, wide establishing; portrait/expression swaps; a music cue field); (3) a rotating companion slot so every outing has a different banter set; (4) a recap screen generated from the event log (list of flags set this episode) rather than hand-written, which also costs almost nothing; (5) "opening" = a 20-30 second montage of already-existing scene camera flythroughs plus a song, played on new-game or season start.
- Because both Xenoblade and Cold Steel scenes are location/condition-triggered and number-driven, the scene system and the Stardew-style schedule system can share one "condition" evaluator (flags, relationship value, time of day, season, weather).
- Tone mix (slice-of-life plus adventure): alternate "routine days" (low-cost schedule-driven town life) with "outing days" (bounded dungeon/trade run); this mirrors the Cold Steel loop and is the cheapest way to get both moods.
- Dialogic (timeline editor, visual-novel oriented) fits a non-coder best; Dialogue Manager/Yarn (text-script) fits data-driven mod-friendly writing; choice depends on how much the user wants to write in text files versus click in an editor. Unresolved: the 4.7 compatibility of each.

### Gaps
- No sourced detail found for: Persona (calendar, social links, tone), Genshin (story quests, cutscene tooling), Fire Emblem Three Houses (monastery routine, month structure), Spiritfarer, Dragon Quest XI, Kingdom Hearts, Fantasy Life. Searches returned calendar-spam pages or guides. These need a second pass if the user wants them.
- No sourced solo-dev cutscene-template write-up found (camera rigs, timeline-driven scenes in Godot AnimationPlayer). Not searched beyond dialogue plugins.
- Licences for Dialogue Manager and Yarn Spinner for Godot, and Godot 4.7 compatibility for all, are unconfirmed.
- The existing background file on anime MMOs (gapfill) covers Genshin Serenitea Pot, Palia etc., not story structure.

## Q2. What simulation architecture (tick, calendar, schedules, event bus, offscreen catch-up) keeps a living world cheap and scalable?

### Takeaway
Shipped games split the world into cheap data-driven schedules for routine behaviour, aggregate (non-individual) economic simulation for far-away things, and a small number of fully simulated actors near the player; performance problems in big sims come from per-actor pathfinding, item counts, and environment simulation (temperature/weather/fluids). For time away, the one sourced pattern is: cap ticks per frame, and use closed-form/aggregate math for big gaps.

### Cited Findings
- Stardew schedules (modding wiki): schedule keys are checked in a fixed order and the first match wins (special > marriage > festival/date > day-of-week and hearts variants > rain > season > default); hearts keys match if any player meets the threshold and the highest threshold wins; `spring` is a mandatory fallback; times are 24h integers; `a`-prefixed times mean "arrive by"; each stop is (location, tile coords, facing, animation, optional dialogue); a locked location falls back to alternates; `GOTO` chains to another key; bad targets can crash the game. Known limitation: NPCs added to an existing save do not follow schedules until the player sleeps once (a save-versioning lesson). The page does not describe the pathfinding algorithm. — [Stardew Wiki: Schedule data](https://stardewvalleywiki.com/Modding:Schedule_data)
- Bannerlord (dev blog): year shortened to twelve weeks; seasons change weather and landscape; the economy "runs continuously": peasants move goods between villages and towns, towns process them into secondary goods, and "since everything is simulated this way, no matter what you do, it has a knock-on effect"; caravans assess conditions to maximise profit per route; AI lords create problems for rivals. The post does not discuss performance. — [TaleWorlds Dev Blog 12](https://www.taleworlds.com/en/Games/Bannerlord/Blog/14)
- Dwarf Fortress FPS notes (community wiki, 0.23a-era page labelled for v50 editors): dwarves are the main CPU cost (suggested population cap, e.g. 40); pets/wildlife cost much less per head; narrow corridors force repeated route recalculation; blocking areas with removable obstacles causes serious pathfinding problems; very large designated areas slow things; food stockpiles are the worst item offenders (item-count effect itself marked unverified); temperature and weather are major costs (disabling gives large speedups at the cost of mechanics); liquid floods lag until they settle. — [DF Wiki: Maximizing framerate](https://dwarffortresswiki.org/index.php/23a:Maximizing_framerate)
- RimWorld storyteller: described as an "algorithm that generates events from a categorized database"; incidents are built to last long and overlap (fallout, fires, sieges over days) so they interact; it eases off as colony population drops. The article does not discuss architecture or performance. — [Game Developer](https://gamedeveloper.com/design/how-i-rimworld-i-fleshes-out-the-i-dwarf-fortress-i-formula)
- Catch-up simulation (one article, not an industry authority): freezes on return come from replaying the whole backlog of ticks in one frame; fixes are to cap ticks processed per frame and carry the rest forward, to use closed-form/aggregate math (economy, needs) once the gap exceeds a threshold, then resume fine ticks, and to show progress feedback. Determinism is not discussed (the coarse path will likely differ from a full replay). — [Bugnet](https://bugnet.io/blog/how-to-fix-fast-forward-catch-up-freezing-the-game-after-returning)
- Off-screen NPC state without full fidelity (a hobbyist engine for a Kenshi-like game, still in development, not Kenshi itself): off-screen fights update persistent state (limb damage, scars, toughness gain), NPC traits influence decisions, and a grudge NPC may ambush on a threshold; the post says nothing about update frequency or detail tiers. — [Kenshi Virtual Simulation Engine devblog 6](https://problemchild1500.itch.io/kenshi-virtual-simulation-engine/devlog/1461553/devblog-6-process)
- Godot-specific: loading text-format resources from untrusted sources can run embedded scripts immediately on `ResourceLoader.load`, with no chance to intercept; a MIT-licensed "safe resource loader" addon exists for that (Godot version not stated on page). — [derkork/godot-safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader)

### Inferences
- Recommended layering (my synthesis, labelled inference): 
  1. Master clock owned by one "WorldClock" object holding an integer count of minutes since day 1; calendar (day, season, year, weekday) is derived from it by arithmetic, never stored separately. Integers, not floats, so saves and any future multiplayer agree.
  2. Fixed tick (e.g. 1 in-game minute or 10 minutes per step) decoupled from rendering frames; all systems register to the tick or to coarser "hourly/daily" signals. Systems that matter once per day (crop growth, prices, relationship decay, event rolls) run on the daily signal only.
  3. NPCs are plain data records (id, home, job, schedule id, needs, relationships) living in a state object, not scene nodes. Three levels of detail: near player = nodes + real movement; same-area but out of sight = "teleport along schedule" (position computed from the schedule and time, no pathfinding); far/away = only counters and daily outcomes (aggregate economy like Bannerlord's villages-to-towns flow).
  4. Schedules as data with a priority-ordered key list and fallbacks (the Stardew pattern is the best documented example), shared with the cutscene condition evaluator.
  5. Event bus: Godot signals on one autoload object (e.g. `Events.day_started`, `Events.item_sold`); systems emit facts, listeners react; the story layer (quests, recaps, achievements) listens only. Not sourced; standard Godot practice, to be verified in the docs.
  6. Offscreen catch-up: on load, compute elapsed in-game time; if short, run normal ticks capped per frame; if long, run a per-day aggregate step (crops, stock, prices, NPC outcomes) and never replay per-minute movement. Record-only events ("what happened while you were away") feed a recap screen. This mirrors the Bugnet pattern; whether to simulate continuously instead (Bannerlord does, while the player plays) is a cost trade-off: continuous is simpler to reason about but pays CPU every frame; catch-up is cheaper but needs aggregate formulas that must be kept consistent with the live rules.
- Cost drivers to watch, taken from the DF evidence: number of pathfinding actors, repeated route recalculation, number of item entities (store stacks as counts, not one object each), and environmental simulation (keep weather as a daily roll with a visual layer on top, not physics).
- Save-compat lesson from Stardew: adding new NPCs/content to an existing save needs a "first-time initialise" step triggered by version, not by an in-game event.

### Gaps
- No primary source on Kenshi's own offscreen simulation (the search found only a fan-built engine devblog). No sourced talk on Stardew's internal NPC pathfinding or save structure, or Mount & Blade's party update frequency.
- No GDC talk or developer write-up located for Dwarf Fortress's world-generation/offscreen history architecture (the interview page had little technical content).
- No Godot-documentation-sourced material on signals, autoloads, or Timer vs `_physics_process` for ticks; the official docs pages returned navigation text in an earlier round. No 4.7-specific confirmation.
- No quantitative numbers for how many agents Godot/GDScript can tick per frame; this must be measured in the user's own test.

## Q3. Which decisions lock you in and force rebuilds later, and what does preparing now cost vs later?

### Takeaway
The sourced lock-in evidence is thin but consistent: identity tied to file paths or renameable strings, text Resources as an untrusted-input risk, and saves that cannot initialise new content. Most other lock-ins below are my inference from those cases and the architecture above, and should be treated as a checklist, not as research conclusions.

### Cited Findings
- File-path-as-ID in the Resource inventory pattern means moving or renaming a file changes identity — [uhiyama-lab Inventory System](https://uhiyama-lab.com/en/notes/godot/inventory-system/) (via the earlier crafting report).
- Strings as tag/ID keys "will break as soon as you need to rename a tag"; use stable IDs and hide them behind an editor tool — [GameDev.net thread](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/) (via the earlier crafting report).
- JSON loses int/float distinction on load (numbers come back as floats); custom Resources keep Godot types — [uhiyama-lab save/load](https://uhiyama-lab.com/en/notes/godot/save-load-system/) (via the earlier crafting report).
- Loading shared savegames or mods as .tres is a code-execution risk — [derkork/godot-safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader).
- Stardew: NPCs added to an existing save do not follow schedules until the player sleeps once — [Stardew Wiki](https://stardewvalleywiki.com/Modding:Schedule_data).
- Dwarf Fortress: its developers report roughly a third of original notes done after 10+ years, an example of scope lock-in for sim-heavy design — [Technical.ly](https://technical.ly/brooklyn/2014/05/21/dwarf-fortress-adams/)

### Inferences
| Decision | Lock-in if wrong | Cost to prepare now | Cost to fix later |
|---|---|---|---|
| Game state lives in plain data objects, scenes only display it | Everything (saving, offscreen catch-up, multiplayer) assumes nodes; rebuild | Low-moderate: one State class tree and a rule "scenes read state, never own it" | Very high: rewrite of every NPC/building |
| All player actions go through one `execute(command)` function (command = small record: actor, action id, parameters) | Actions scattered across button scripts; can't replay, validate, undo, or send over network | Low: ~1 function plus a record type per action | High: hunting scattered logic; also needed for single-player undo/replay/tests |
| Stable string IDs on every definition, plus namespaced IDs (`base:iron_ore`) | Renames break saves and mods | Very low | High: migration of all saves |
| Integer game-time (minutes), deterministic RNG seeded and stored in save, no floats in rules | Desync, unreproducible bugs, impossible catch-up replay | Low | High |
| Save file has a `version` number and ordered migration functions from day one | Old saves break on every schema change | Very low (one field + empty list) | Moderate-high; saves become unreadable |
| Definitions as data files (JSON or Resources) with a loader abstraction | Content hard-coded; no mods; balance needs code edits | Low-moderate | High |
| Stack counts instead of item objects; NPCs as records not nodes | Performance cliff (DF's item/actor costs) | Low | High |
| Position as location id + coordinates | Hard to simulate offscreen | Low | Moderate |
| Localisation: text keys instead of literal strings in dialogue data | Retrofit of all dialogue | Low | Moderate-high |
- Mod-friendly choice: JSON for mod-facing definitions (safe to parse, no script execution), Resources for developer-only assets; if mods ever ship .tres, use a safe loader or never load untrusted Resource text (see the cited warning).
- Multiplayer-readiness is mostly the command function plus deterministic, state-centric design; true netcode (authority model, replication) can be deferred. Not sourced for Godot 4.7 specifically.
- Biggest meta lock-in (inference): scope. Build the engine (clock, state, commands, events, schedules, save) first on a tiny world, then add content as rows.

### Gaps
- No source quantified the actual cost of retrofits; the "now vs later" column is my judgment.
- No Godot-4.7-specific release note or migration guide for Resources/UIDs was obtained.
- No sourced mod-system case study for Godot games.

## Proposed "first world test" slice and staged expansion (INFERENCE, not sourced)

### Takeaway
A one-village test that proves every engine at miniature size, built in dependency order so each stage is playable and costs little. This is a proposal from the findings above; no source describes this exact slice.

### Cited Findings
- None specific. Building blocks come from the cited Stardew (schedules), Bannerlord (goods flow between villages and towns, caravans), Cold Steel (hub plus outings, rotating party), Xenoblade (location-triggered scenes) and RimWorld (event categories) findings above.

### Inferences
Slice (all numbers are proposals):
- 1 village scene, 5 NPC residents with: home, job, 3 schedule keys each (default, rain, one scripted festival/day), 3 needs, 2 relationship values.
- 4 farm/craft plots using a growth-per-day data row; 1 market with ~6 goods and a price formula (base price adjusted by stock); 1 trade route to a second location represented only as a travel node and a daily aggregate (no second full scene), with a caravan record that departs and returns, and a simple risk event.
- 1 recruitable companion: a relationship threshold plus one location-triggered talk scene (Xenoblade-style) that unlocks a party slot with 5-10 banter lines.
- Systems: WorldClock + calendar; State object; one `execute(command)`; event bus; save with version number and one migration test; catch-up that fast-forwards N in-game days using the daily aggregate step; recap screen built from the event log.
- Story layer: one "episode" of 7 in-game days with title card, 3 optional talk scenes, one outing, one recap; dialogue via one candidate plugin, picked after confirming 4.7 compatibility.
Pass/fail tests: (1) quit and reload mid-day, world identical; (2) sleep 30 days via catch-up in under about 1-2 seconds and with plausible results (target is a proposal); (3) add a 6th NPC by data row only; (4) change a good's price rule without touching code.
Staged expansion: Stage 2 add a second village scene and make the trade route two-way with price differences; Stage 3 raise NPCs to ~30 using the three detail levels, profile pathfinding; Stage 4 events (RimWorld-style category database with cooldowns and overlap); Stage 5 episodes/seasons, recaps, opening montage; Stage 6 modding via JSON packs; Stage 7 optional co-op using the command log. Do each stage's performance check before the next.

### Gaps
- Real performance headroom for GDScript with these sizes is untested.
- Whether Godot 4.7 changes any recommended pattern (e.g. Resource handling, new UI/camera tools) is unconfirmed.

## Source list (all fetched or surfaced by search this round)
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


---

## NOTES FILE: kingdoms_magic_multiverse.md

# Kingdoms, factions, magic systems and multiverse/portal world structure in games

Scope note: web search returned mostly link lists; claims below under "Cited Findings" come only from pages actually fetched. Anything from general design knowledge (not fetched this session) is labelled as such under "Inferences" and should be treated as the researcher's estimate, not sourced fact. Solo-dev cost labels (cheap/medium/expensive) are my estimates.

## Q1. What is the cheapest kingdom/faction model (reputation tables, treaties, simple war/peace state) that feels political?

### Takeaway
Political feel comes from a few cheap, legible state variables (per-region crime/bounty, per-faction standing, a war/peace flag with a price to end it) that visibly change what NPCs and guards do. Bannerlord shows war/peace can be a pride/tribute/vote system rather than a full simulation; Skyrim shows per-region bounties plus witnesses is enough for a crime-and-law feel.

### Cited Findings
- Bannerlord peace as an economic/political transaction: an independent clan pays an offer (typically 10k-30k, sometimes 100k+) to enemy lords; joining a faction as vassal or mercenary also ends war with that faction; an expired mercenary contract puts you back at war — [Gamer Empire](https://gamerempire.net/mount-blade-2-bannerlord-how-to-make-peace/)
- Bannerlord vassals/kings propose peace by spending Influence (100 for a vassal, 50 for a king); vassals then vote Peace/War/Abstain, the vote can fail, extra Influence improves odds, and terms may include daily tribute — [Gamer Empire](https://gamerempire.net/mount-blade-2-bannerlord-how-to-make-peace/)
- That article claims AI factions decide on war from "pride, not strength": capturing lords alive and raiding villages encourages peace, while conquering castles/towns, or taking nearly all of a kingdom's settlements, makes it refuse peace (single secondary source; treat as player-reported) — [Gamer Empire](https://gamerempire.net/mount-blade-2-bannerlord-how-to-make-peace/)
- Bannerlord has eight major kingdoms made of clans plus minor factions hireable as mercenaries; persuasion is a progress-bar dialogue minigame, with bartering as fallback and repeated failures damaging relations; War Sails reworked alliances and trade agreements — [Wikipedia: Bannerlord](https://en.wikipedia.org/wiki/Mount_%26_Blade_II:_Bannerlord)
- Critics said Bannerlord's kingdom/diplomacy gameplay lacked depth; one IGN reviewer argued traders, bandits and peasants mainly exist to be raided — [Wikipedia: Bannerlord](https://en.wikipedia.org/wiki/Mount_%26_Blade_II:_Bannerlord)
- Skyrim crime: bounties are tracked separately per hold; only witnessed crimes create bounties (unwitnessed kills usually add none); stolen-item bounties depend on items seen stolen; surrender sends you to jail with a sentence scaling with bounty up to a 7-day cap; Civil War quests clear a hold's bounty when your side takes it — [UESP Skyrim talk:Crime](https://en.uesp.net/wiki/Skyrim_talk:Crime/Archive_3) (editor-tested notes; some behaviors flagged as possibly bug/mod-caused)
- Skyrim's per-hold system had known edge-case bugs (guards turning hostile with no bounty, fleeing guards blocking fast travel, inconsistent stolen-flag clearing) — [UESP](https://en.uesp.net/wiki/Skyrim_talk:Crime/Archive_3)
- Kingdoms of Amalur: zones linked by quest lines, lengthy faction quests, and the Travelers act as the thieves-guild analogue; a reviewer found the world barely reflects player choices (static world) and the faction/main stories forgettable — [Game Informer review](https://gameinformer.com/games/kingdoms_of_amalur_reckoning/b/ps3/archive/2012/02/06/reckoning-review-revolt-against-fate-remain-bound-by-convention)
- Genshin: seven nations, each tied to an Archon and (per page) a single element; at launch only two of the main areas existed and regions were added over years via updates (e.g., Dendro largely absent until Sumeru in 3.0) — [Wikipedia: Genshin Impact](https://en.wikipedia.org/wiki/Genshin_Impact)
- Zelda TotK: regions/peoples (Zora, Rito, Goron, Gerudo) each supply allies and dungeons with regional character; dungeons can be done in any order — [Wikipedia: TotK](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Tears_of_the_Kingdom)

### Inferences
- Cheapest "feels political" kernel (my design, built from the above): (1) per-region law table: bounty number + witness rule + jail/fine/flee options (Skyrim model); (2) per-faction standing integer with 4-5 named tiers that gate shops, quests, prices, guard behavior; (3) a kingdom-pair relation state in {peace, tense, war} flipped by a few events (raids, captured envoys, tribute paid) with a "price to end war" (Bannerlord model); (4) one visible consequence per state (border guards, tariffs, caravans stop, quest givers change). Estimate: cheap (a few data tables + one tick function), medium if you add AI-vs-AI wars on a map.
- Per-region (not global) crime and standing is the key cheap trick: it lets one world have many micro-politics from the same code. Estimate: cheap.
- Treaties can be modelled as rows: {parties, type (truce/tribute/trade pact/alliance), terms (gold per day, tariff %), expiry}. Bannerlord's tribute and trade-agreement ideas map directly. Estimate: cheap-medium.
- Lock-ins/risks: Amalur's "static world" critique and Bannerlord's "lacks depth" critique both say players notice when politics have no visible effect; avoid faction systems that only change a number in a menu. Do not build AI-vs-AI simulation until a single faction-standing loop is fun. Skyrim's bug list shows per-region crime needs explicit reset rules (conquest, pardon, expiry).
- General-knowledge (unsourced this session) reference designs worth checking later: Crusader Kings-lite abstractions (opinion modifiers, claims, vassal levies), Fallout New Vegas faction reputation (fame/infamy per faction), Dragon Age Inquisition war table. Not verified here.

### Gaps
- No fetched source on Crusader Kings, Dragon Quest, Chrono Trigger era structure, Elder Scrolls Oblivion/Radiant AI, or Fallout NV reputation; the search results were link lists only and fetches were limited by the call budget.
- Daggerfall reputation page fetch failed; no data on its per-region reputation model.
- No sourced detail on Bannerlord relation scores or influence formulas.

## Q2. What world-hopping structure lets a solo dev add worlds incrementally, and what must be shared vs per-world?

### Takeaway
Successful hub-and-portal games use one persistent "home" layer (meta progress, hub, relationships, knowledge) and self-contained destination modules, then add destinations over time (Genshin regions, Warframe relays/open worlds, Mario Odyssey kingdoms). In Godot the natural way to author a world is a typed Resource definition file plus a scene, so adding a world is adding data/content, not changing code.

### Cited Findings
- Hades: the House of Hades is the overworld hub; Zagreus returns there after every death; run loot feeds a meta-game (unlock/upgrade abilities and weapons, order new Underworld features that appear in later runs); some currencies are permanent, others (Obols) reset; relationship progress carries over and can trigger narrative events and hub improvements — [Wikipedia: Hades](https://en.wikipedia.org/wiki/Hades_(video_game)); the game has Metacritic 93 and sold over a million copies — same source
- Outer Wilds: a small solar system of distinct planets; a 22-minute loop resets everything physical; progression is knowledge only and the ship log keeps discoveries across loops; the player carries one object at a time — [Wikipedia: Outer Wilds](https://en.wikipedia.org/wiki/Outer_Wilds)
- Warframe relays: hub stations (one per planet, some destroyed) holding up to 50 players per instance, hosting trading, syndicates and vendors; a visiting trader rotates between relays; Cetus, Fortuna, Necralisk are listed as open-world hubs; progress like relay status and the visiting trader's inventory syncs across platforms via the Star Chart — [Warframe Wiki: Hub](https://wiki.warframe.com/w/Hub)
- Mario Odyssey: fifteen kingdoms, nearly a thousand moons plus unique collectibles/outfits per kingdom; each kingdom has its own gimmick (e.g., lava-surfing in Luncheon) and moon placement uses landmarks and branching paths to blend exploration with a linear path — [Univ. of Tulsa game analysis](https://sites.utulsa.edu/csg/?p=30)
- Genshin: regions added over years via updates; World Level steps at Adventure Ranks 20/25/30/35/40/45/50/55/58, raising enemy strength and reward rarity; Original Resin is a regenerating capped currency gating valuable bosses, which critics call friction — [Wikipedia: Genshin Impact](https://en.wikipedia.org/wiki/Genshin_Impact)
- Zelda TotK: three layers (Sky, Surface, Depths) reuse one map footprint for multiple "worlds"; Zonai device limits were balanced against exploitation — [Wikipedia: TotK](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Tears_of_the_Kingdom)
- Godot custom Resources: extend `Resource` with `class_name` and `@export` properties, save as `.tres`, use base classes (e.g., ItemData -> WeaponData); one general script becomes many variants from data files; pitfalls: shared instances across nodes (use `duplicate()`), shallow copies (use `duplicate(true)` for nested); JSON suits external tools, CSV bulk records, SQLite large queryable sets — [Uhiyama Lab](https://uhiyama-lab.com/en/notes/godot/custom-resource-data-driven/)
- Kingdom Hearts gummi-ship travel between worlds is one of several results found, but no content was fetched — search only returned titles ([khwiki](https://khwiki.com/Odin_(Gummi_Ship)))

### Inferences
- Shared vs per-world split (my design): SHARED = player stats/level, skills/spells known, inventory categories, universal currency (or per-world currencies with a fixed exchange), companions roster, home/hub buildings, codex/knowledge log, global flags. PER-WORLD = map/scenes, biomes, faction list and standings, NPC roster, local goods/prices, local quest state, local rules (magic allowed? gravity? day length?), local currency. Hades' split (permanent vs reset currencies) is the cleanest sourced template for deciding which resources cross the boundary. Estimate: the split is free; enforcing it later is expensive, so decide early.
- Safest "world hop" for a solo dev: portal = scene change + load of a WorldDef resource; everything per-world saved under a world-id key in the save file; a hub scene is just world #0. Estimate: cheap to start, medium once multiple worlds share a save.
- A minimal WorldDef resource (my sketch): id, display_name, scene paths, biome list, day_length/season table, faction list (with starting standings and relation matrix), goods table (item id, base price, local demand modifier), NPC roster (ids, schedules), rule flags (magic allowed, level cap/scaling, imports allowed), quest/event table, music/ambience. Each is an @export on a typed Resource so the Inspector is the "world editor." Godot guidance above supports this approach; the specific schema is unsourced design.
- Rules to prevent breakage (my recommendations, motivated by sourced tools): level-scale or cap per world (Genshin's World Level shows scaling is an accepted pattern); import tags on items (e.g., "export-restricted", "world-bound") so economy goods cannot be arbitraged between worlds; a "tourist" rule where items brought in are converted or capped; quest state namespaced by world id so one world's flags cannot corrupt another's; gear gets a power-budget (item level) rather than stat free-for-all. TotK's explicit limits on building parts is a sourced example of designing against exploits.
- Incremental release plan: ship world 1 as a complete vertical slice with the WorldDef schema locked, then add world N by authoring new data + art, not new systems. Genshin's multi-year regional rollout is the sourced precedent. Risk: Genshin-style per-region "mechanic gimmick" (an element or traversal tool per region) is the expensive part, not the data.
- Lock-in risks: save-file schema (breaks every world if shared fields change), a global economy that assumes one currency, and per-world gimmicks that need new code. Version the save and WorldDef schemas from day one.

### Gaps
- No fetched sources on Destiny destinations, Pokemon regions, Honkai multi-world, Doctor Strange-style multiverse games, isekai structures, or Chrono-style eras; no confirmed details for Kingdom Hearts (what carries over between Disney worlds).
- No sourced data on economy-import abuse cases in real games.
- Whether Mario Odyssey has a hub was not answered by the fetched page.

## Q3. Which magic-system designs give depth cheaply (elemental interactions, tags) and how do they connect to crafting and economy?

### Takeaway
The cheapest depth is a small tag/element interaction table (Divinity's surfaces, Genshin's auras and reactions) where spells apply tags and the world responds, plus a bounded rule layer (Sanderson's first law, Fullmetal Alchemist's equivalent exchange) that makes magic understandable and costly. Noita's wand-as-program shows freeform composition is possible but costly to balance.

### Cited Findings
- Genshin: each character is locked to one element; Pyro/Hydro/Electro/Cryo leave an aura; Anemo and Geo do not and instead spread/shield; Dendro reacts with only the four reactive elements; when multiple reactions possible, priority is Pyro > Hydro > Electro > Cryo; reaction order sets multiplier (Vaporize Hydro-on-Pyro 2.0x, Pyro-on-Hydro 1.5x; Melt Pyro-on-Cryo 2.0x, Cryo-on-Pyro 1.5x); amplifying reactions multiply damage, transformative ones deal their own fixed damage; Elemental Mastery scales reactions; named reactions include Superconduct (Cryo+Electro, -40% Physical RES 12s), Electro-Charged, Overloaded (knockback), Frozen (immobilize) and Shatter, Swirl, Crystallize (shield shard), Burning, Bloom (Dendro Cores), Hyperbloom, Burgeon, Quicken/Aggravate/Spread — [Dot Esports](https://dotesports.com/genshin-impact/guides/elemental-reactions-explainer)
- Genshin's elemental design is tied to world structure: each nation maps to an element and Dendro was effectively unavailable until Sumeru shipped — [Wikipedia: Genshin Impact](https://en.wikipedia.org/wiki/Genshin_Impact)
- Divinity: Original Sin 2 surfaces: fire + oil ignites; water/blood + electric stuns creatures standing in it; water/blood freezes to slippery ice and fire melts it; Hydrosophist on fire makes steam; Pyrokinetic on ooze makes it explode; oil slows, ooze poisons, lava destroys anything without 100%+ fire resistance and cannot be extinguished; Tornado removes several surface types — [Fextralife wiki](https://divinityoriginalsin.wiki.fextralife.com/Ground+surface+effects)
- Noita wands: spells live in Deck/Hand/Discard piles; Spells/Cast sets how many spells are drawn per cast; modifiers draw one spell and alter a shared "shot state" (damage, spread, crit) applied to all projectiles in that cast; multicasts draw several; spells lacking mana or charges are discarded and the next is drawn; wands reload when the deck empties and recharge/cast delay run concurrently; trigger spells get their own shot state — [Noita wiki: Draw](https://noita.wiki.gg/wiki/Draw)
- Sanderson's First Law: ability to solve conflict with magic is directly proportional to how well the reader understands it; soft magic should mostly create problems, hard magic lets characters solve them; most works sit in between (Sanderson says his own is about 80% hard); hard/soft is about known abilities, not realism — [Brandon Sanderson](https://brandonsanderson.com/sandersons-first-law/)
- Fullmetal Alchemist rules: transmutation circles; Law of Equivalent Exchange (cannot create from nothing; fails if materials lack required parts); human transmutation is the taboo; "Truth" takes a body part from failed attempts; circle-less transmutation requires surviving the Gate of Truth — [Wikipedia: Fullmetal Alchemist](https://en.wikipedia.org/wiki/Fullmetal_Alchemist)
- Amalur: "destinies" are stat-boosting roles unlocked by spending skill points across mage/warrior/rogue trees and swappable at any time; mixing trees is as viable as specializing; fate meter fills by kills and rewards combos — [Game Informer](https://gameinformer.com/games/kingdoms_of_amalur_reckoning/b/ps3/archive/2012/02/06/reckoning-review-revolt-against-fate-remain-bound-by-convention)
- TotK: Fuse combines materials with weapons (a rocket on a shield enables flight), Ultrahand builds; the team deliberately limited building to prevent exploitation; critics noted some abilities felt like "gaming the system" — [Wikipedia: TotK](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Tears_of_the_Kingdom)
- Outer Wilds shows rules-and-knowledge as progression: no stat items, only discoveries logged in the ship log — [Wikipedia: Outer Wilds](https://en.wikipedia.org/wiki/Outer_Wilds)

### Inferences
- Cheap-depth recipe (my design, from Divinity + Genshin): give every spell and every world object 1-3 tags (fire, water, oil, wind, earth, frost, lightning, plant, holy/dark optional). A single interaction table maps (spell tag, surface/aura tag) -> result (new surface, status, damage multiplier, knockback). With 6 tags that is at most ~21 pair rows, but only fill ~10-12 meaningful ones. Estimate: cheap-medium; the table is data, the cost is VFX and testing each pair.
- Two proven models to pick between: surface-based (Divinity; interactions happen in the world, intuitive, needs a terrain/decal layer, medium cost) vs aura-on-target (Genshin; interactions happen on enemies, easy in 3D action combat, needs a status/timer component, cheap). For a 3D anime action game, aura-on-target is the cheaper path and lets you add a small number of ground surfaces (oil/water/ice) later. Both are my recommendation, not a sourced verdict.
- Priority rules and ordering (Genshin's PHEC priority, "second element triggers") show you need explicit tie-break rules from the start; write them in the interaction table itself.
- Magic economy link (my design, with FMA's equivalent exchange as the sourced inspiration): spells or enchants cost reagents tagged by element; crafting recipes consume the same tags; shops and regions carry element-biased goods, so world/biome decides which magic is cheap; mana as a regenerating resource plus reagent costs for strong effects prevents spam. This ties the faction/trade layer (Q1) to magic and to world definitions (Q2). Estimate: medium.
- Spell crafting options: (a) fixed spell list with upgrades (cheapest); (b) modular slots — core + modifier tags (Noita-lite; medium); (c) full programmable wands (expensive to balance; Noita's draw/shot-state logic shows the complexity). Recommended solo path is (b) with a hard cap on slots.
- Rules-based vs freeform: Sanderson's first law suggests a solo game should be hard/rules-based for the player's spell kit (so players can plan) and soft for lore and world mystery. FMA's taboo model is a reusable device: one big forbidden rule with a visible cost can drive a questline for little code.
- Enchanting/items: Fuse-style "attach an element-tagged material to a weapon to grant an on-hit tag" gives enchanting through the same tag table with almost no new systems. Needs an item power budget to avoid power creep when worlds are added.
- Day/night, seasons, events (sourced coverage is thin, see gaps): link time to the tag system, e.g., season or time-of-day modifies tag strengths or spawns surfaces (rain applies water, winter freezes water). My design, unsourced; estimate cheap if driven by a single world-clock resource that WorldDef defines.
- Risks: combinatorial explosion (testing N^2 pairs), VFX/animation cost per reaction, reaction math becoming a build-meta that hides the fantasy (Genshin needs a stat just for reactions), and TotK-style exploit surfaces from freeform combos.

### Gaps
- No fetched sources on Magicka, Elden Ring (spell scaling/Sorceries vs Incantations), Mistborn's Allomancy specifics, or Divinity's source-point economy.
- No sourced content on day/night, seasonal, or world-event systems (the Genshin Wikipedia page did not discuss day/night); the "Always something to do" background doc was not read, so overlap with its world-entity framework is unchecked.
- No sourced solo-dev cost data; all costs are estimates.
- Wiki sources (Fextralife, Dot Esports) are community-written; Gamer Empire is a single secondary guide.


---

## NOTES FILE: npc_life_and_team_building.md

# NPC life simulation, relationships and recruitable team-building in games

Scope notes: about 26 tool calls. Search returns were mostly link lists, so facts below come from pages I fetched (wikis, guides, GDC listings). Anything not fetched (Kenshi, Animal Crossing, Octopath, Genshin/Honkai, Monster Hunter Stories, Dragon Quest recruits, Persona point values, Xenoblade affinity numbers, Dragon Age banter internals) is NOT presented as sourced: it is listed under Gaps or labelled "my recall". All cost labels (cheap/medium/expensive), content-per-NPC numbers and risks are my estimates for a solo dev unless cited. Existing background reports were not redone. Descriptions are in words only; no characters are reproduced.

## Q1. What are the cheapest NPC-life models that still feel alive (schedule tables, needs bars, mood), and what do they cost in content?

### Takeaway
The cheapest convincing model is a time-of-day schedule table (place + activity per time block, with weather/day overrides) plus one or two light state layers (a needs/mood number, a "last talked to" memory). Heavier models (Sims-style utility scoring, RimWorld/Dwarf Fortress thought stacks) add emergent stories but cost more tuning and more authored "thought" content. A proven trick is to keep NPC AI simple and let the world (objects, places, markers) carry the variety.

### Cited Findings

**Schedule tables / packages (cheap)**
- Skyrim's "Radiant AI" is built from AI packages: sequences/branches/procedures with conditions, priority top to bottom in a stacked tree. Packages can be assigned on the NPC, delivered by quest alias (best mod compatibility), or by script. — [Nexus Mods, AI Overhaul article](https://www.nexusmods.com/skyrimspecialedition/articles/2467)
- Skyrim "sandbox" packages are roughly Oblivion's "wander": NPCs pick idle markers (places to interact) near their location. Sandbox sleep happens at random times, so a fixed routine needs a fixed sleep package. Conditions like IsRaining let NPCs shelter in bad weather; a 50/50 branch lets an NPC randomly pick inn or home; a multi-location template starts with 7 areas (4 for "Sandbox Working"). — [Nexus Mods](https://www.nexusmods.com/skyrimspecialedition/articles/2467)
- Oblivion's Radiant AI debuted because Morrowind's AI was "too simplistic", and had out-of-context side effects such as guards attacking each other. Skyrim reworked it so townspeople each follow a unique schedule and adapt when pulled off it; "Radiant Story" separately rewrites optional side quests based on player actions. — [Giant Bomb, Radiant A.I.](https://giantbomb.com/wiki/Concepts/Radiant_A_I)
- Kingdom Come: Deliverance NPCs follow daily routines and react to the player even when far away; KCD II has about 2,400 NPCs (about half in one city) and added AI level-of-detail so scripting stays largely unaware of LOD changes (GDC 2026, Petr Smrcek, Warhorse). — [GDC 2026 session page](https://schedule.gdconf.com/session/supporting-thousands-of-npcs-in-kingdom-come-deliverance-kingdom-come-deliverance-ii/915120)

**Needs bars and utility scoring (medium)**
- The Sims (1) tracks eight motives (hunger, hygiene, fun, energy, bladder, social, comfort, room) on a -100 to 100 scale; each decays at its own rate; combined value is happiness. — [GMTK "Genius AI Behind The Sims" transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Smart objects: the object stores what it offers ("advertisements"), so new objects can be added without changing the core AI. Sims score nearby advertised interactions against current needs, then pick randomly among the top scorers so behaviour is not robotic and needs are never perfectly met (which leaves the player something to do). — [same transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Sims 3 replaced personality sliders with traits (5 slots, 60+ traits); each trait adds its own motives, producing huge variety from small data. The Sims Medieval work motives apply only during shifts. — [same transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Town-level goals: the neighbourhood has its own motives (e.g. about 80% employment, balanced genders, checked at midnight) and lots have motives (a restaurant wants about eight diners at meal time). — [same transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Off-screen Sims are simulated coarsely: once a day they score possible life events (get a job, marry); when promoted to the foreground their needs snap to time-of-day charts. — [same transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Design restraint lessons: some behaviours were cut as too predictable; autonomy follows "yes, and" (builds on player choices, never undoes them). — [same transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)

**Mood and thought stacks (medium, content-heavy)**
- RimWorld mood is 0-100%. Mood target = base mood + sum of thoughts; the bar moves toward the target at up to +12/hour rising and -8/hour falling. Base mood by difficulty: Peaceful 42, Adventure story 37, Strive to survive 32, Blood and dust 27. Example: 42 + 18 (low expectations) - 6 (hungry) = 54%. — [RimWorld Wiki, Mood](https://rimworldwiki.com/wiki/Mood)
- RimWorld break thresholds for a normal colonist: minor below 35%, major below 20%, extreme below 5%; traits shift them. Passion for an assigned job gives a significant boost; high mood triggers inspirations; very low mood for long enough makes colonists leave. — [RimWorld Wiki, Mood](https://rimworldwiki.com/wiki/Mood)
- Dwarf Fortress: thoughts are colour-coded, positive thoughts lower stress and negative raise it; pink thoughts are memories that can shift personality facets and values over time. Stressed dwarves may cancel jobs to "space out"; temporary breaks can turn permanent. Preferences (materials, colours, animals, drinks) make exposure produce stronger thoughts, and dwarves make higher-quality goods with preferred materials. Needs affect focus (productivity), and unmet long enough become negative thoughts. Facets change how strongly a dwarf reacts to an event. — [Dwarf Fortress Wiki, Thoughts and preferences](https://dwarffortresswiki.org/index.php/DF2014:Thoughts_and_preferences)

**Jobs/assignments as mood hooks**
- RimWorld: passion for the assigned job lifts mood ([RimWorld Wiki](https://rimworldwiki.com/wiki/Mood)). Dwarf Fortress: preferences improve craft quality ([DF Wiki](https://dwarffortresswiki.org/index.php/DF2014:Thoughts_and_preferences)). Mount & Blade II recruitable "Wanderer" companions have default skills tied to their epithet and are slotted into governor/party/caravan-leader roles by skill. — [Gamer Guides, Bannerlord companions](https://gamerguides.com/mount-and-blade-ii-bannerlord/guide/companions)

### Cheap-to-expensive ladder (my estimate; builds on the cited mechanics)
| Layer | What it is | Solo-dev cost | Content per NPC | Main risk |
|---|---|---|---|---|
| Schedule table | 4-8 time blocks, each = place + activity animation; overrides for rain/festival/day-of-week | Cheap | 1 table row set + 3-6 idle spots in the world | Feels robotic if every NPC walks the same loop; collisions at shared spots |
| Idle markers/sandbox | NPC picks a random free marker near the block's place | Cheap | Markers authored once per place, reused by all | Crowding on a few markers |
| One mood/need number | e.g. "Rested" or "Content" that rises with good events, decays slowly | Cheap-medium | 5-10 events that move it, 3-5 barks per band | Number nobody can see = no effect; needs a visible readout |
| Likes/dislikes list | 3-8 item/activity tags per NPC feeding gifts and mood | Cheap | About 6-10 tags | Needs a shared tag vocabulary |
| Utility scoring + smart objects | Objects advertise, NPCs score and pick among top results | Medium | Per-object advertisement data, not per-NPC | Tuning time; hard to debug when behaviour is odd |
| Thought/memory stack | Typed events with weights and expiry (RimWorld, DF style) | Medium-expensive | Dozens of thought types, shared across all NPCs | Content grows with every new system; death-spiral balance |
| Full needs + GOAP planning | Planner chooses action chains | Expensive | Action library | Debugging and performance; overkill for a town |

### Inferences
- The best value for a solo dev is: schedule table + markers + a single visible mood value + a small likes/dislikes tag list. Variety then comes from tags, weather and festival overrides, not from per-NPC code.
- The Sims "yes, and" and "random among top results" lessons are the cheapest way to avoid robotic feel without adding more content.
- Skyrim's package system shows the failure mode of heavy hand-built logic: logic errors crash and out-of-order edits are fragile. Prefer data-driven tables over bespoke trees per NPC.

### Gaps
- No fetched source for Stardew's NPC schedule file format (only friendship numbers), Animal Crossing villager scheduling/moving-out rules, Palia's NPC schedules, Kenshi's NPC job/needs behaviour, or Dwarf Fortress need examples (the DF page gave no numbers). My recall only: Stardew uses per-NPC, per-day/season/heart-level schedule entries; Animal Crossing villagers follow simple roaming plus fixed-time activities. Unverified.
- No actual numbers for how fast RimWorld/DF content grows per new thought type.

## Q2. How do the best recruitable-companion and relationship systems create attachment and anime-style team chemistry?

### Takeaway
Attachment is built by a loop of (a) a visible meter or rank that the player grows by choosing how to spend scarce time, (b) a payoff of authored scenes, perks or personal quests at set thresholds, and (c) mechanical consequences (combat bonuses, base services, romance or leaving the party). Chemistry between companions comes from pairwise relationships (Fire Emblem supports, Xenoblade affinity charts, BG3 approval cross-reacting to other companions' views) rather than only player-to-NPC links.

### Cited Findings

**Heart/affinity meters with numbers**
- Stardew Valley: each heart = 250 points; most villagers have 10 hearts (spouse/roommate 14); talking once a day = +20; gifts: love +80, like +45, neutral +20, dislike -20, hate -40; Winter Star gifts x5, birthday x8; quality multiplies loved/liked gifts (silver 1.1, gold 1.25, iridium 1.5); limits are 1 gift/day and 2/week per villager (birthday gifts always allowed). — [Stardew Valley Wiki, Friendship](https://stardewvalleywiki.com/Friendship)
- Stardew decay and gates: non-romanceable villagers lose 2/day (stops at 10 hearts); candidates stop at 8 hearts until a bouquet; married spouse loses 20/day if not talked to; bedrooms unlock at 2 hearts; max heart event loss is -1500. Other point sources include the introductions quest (+100 each of 28 starting townspeople), item delivery quest (+150), movie invite (+200 if loved), festival dance partner (+250). — [Stardew Valley Wiki, Friendship](https://stardewvalleywiki.com/Friendship)
- Palia: each villager takes one gift per day, "Weekly Wants" up to four requested items per week (likes/loves tiers), resets Monday; more wants are revealed as friendship grows; gifts at max friendship yield nothing; first gift later triggers a wallpaper reward; accomplishments track generosity (e.g. 100 gifts). — [Palia Wiki, Gifting](https://palia.wiki.gg/wiki/Gifting)
- Persona 5 confidants: rank up by choosing correct responses (up to three yellow notes per hangout); not enough notes means no rank-up; some confidants need a Social Stat rank (example: Charm 3), come available gradually across the calendar, or depend on weather/Mementos requests; paying money can skip non-ranking hangouts. — [Gamer Guides, Persona 5](https://gamerguides.com/persona-5/guide/extras)
- Fire Emblem Awakening supports: ranks C, B, A, S; rank-up talks unlock outside battle once characters fight together; adjacent or paired units with a support get small stat boosts and higher Dual Strike/Guard chance, bigger at higher ranks; only compatible pairs can support; S rank marries (opposite gender, unrelated); a character can have any number of supports but only one S; children of married couples join after Chapter 13 and inherit stats and skills. — [Gamer Guides, FE Awakening supports](https://gamerguides.com/fire-emblem-awakening/guide/intro-and-gameplay/gameplay/support-relationships)
- Baldur's Gate 3 approval: per companion, -50 to 100, categories (Very Low -49 to -40 ... Exceptional 81-100); typical changes +/-1, 5, 10; companions must be near for the event; at -50 they leave permanently (taking equipment, leaving inventory in a backpack) with warnings at -20 and -40; approval changes dialogue, persuasion DC, romance and some personal quest outcomes; Charm Person-type spells lower approval by 10 when they end; value visible in dialogue corner and character sheet. — [BG3 Wiki, Approval](https://bg3.wiki/wiki/Approval)
- Xenoblade: affinity charts exist as separate systems in XC1, XC2/Torna, XC3 and others, plus NPC "Community" charts in Torna and Future Redeemed and an "Affinity Growth" chart that improves party members. (Only the existence is confirmed; mechanics not fetched.) — [Xeno Series Wiki, Affinity Chart disambiguation](https://www.xenoserieswiki.org/wiki/Affinity_Chart_(disambiguation))

**Recruit-them-all castle building**
- Suikoden I: 108 recruits via story joins (cannot be missed), talk triggers in a specific place/time, item chains, mini-games or payments (e.g. win at least $5,000; pay a $10,000 tab or $20,000 fee), forced duels (one fight must be won or the recruit is lost), and conditions (main character level 25; at least 80 recruits for one). Optional recruits can be missed and there is no in-game checklist. — [RPG Site, Suikoden 1 recruitment guide](https://www.rpgsite.net/guide/16941-suikoden-1-recruitment-guide-all-108-recruitable-characters-how-to-get-them)
- By the guide's role labels about 77 recruits fight and 31 do not (guide's own count of mine; labels incomplete). Non-combat recruits run the base: tavern/party organizer, tool/armor shops, warehouse, inn/save, hint-giving gossip, gambling, teleport services, item appraisal, blacksmith upgrade tiers (to levels 12/15/16), library, music and painting. Some recruits require headquarters upgrades first. — [RPG Site](https://www.rpgsite.net/guide/16941-suikoden-1-recruitment-guide-all-108-recruitable-characters-how-to-get-them)
- Mount & Blade II: recruitable wanderer companions exist in each campaign with names that vary; stats tie to epithet; some come in strong/weak versions at random; governors, party leaders and caravan leaders are chosen by skill values. — [Gamer Guides, Bannerlord companions](https://gamerguides.com/mount-and-blade-ii-bannerlord/guide/companions)

**Banter**
- Dragon Age Inquisition: party members talk to each other while the player travels; players reported far less banter than earlier games and BioWare investigated by requesting save files. This shows banter is trigger-driven and can silently fail. — [Gaming Trend](https://gamingtrend.com/news/bioware-looking-dragon-age-inquisition-party-banter-silence)

### Why these work (my synthesis, labelled estimates)
| Mechanic | Games | Why players like it | Solo cost | Content per NPC | Risks |
|---|---|---|---|---|---|
| Visible rank/hearts with gates | Stardew, Persona, Palia | Clear progress; scarcity of time makes choices matter | Cheap | 3-5 rank scenes (about 300-600 words each) | Grind feel; decay punishes absence |
| Gift tastes (love/like/neutral/dislike/hate) | Stardew, Palia | Learning a person by trial; gifting is a puzzle | Cheap | One taste list (about 20 entries or tag set) | Players use wiki lookups; one tag vocabulary needed |
| Weekly requests | Palia | Gives a small goal each week, drives gathering | Cheap-medium | 4 request lines per NPC per rotation | Repetitive without variety |
| Pairwise supports | Fire Emblem | Chemistry between companions, not just with the player | Medium | Pairs grow quadratically; limit to 2-4 canonical pairs per character | Writing volume; unbalanced pairs |
| Approval + reactions to the player's choices | BG3 | Companions feel like they have values | Medium-expensive | A reaction per major choice per companion | Combinatorial reactivity; bugs (BG3 wiki notes some should-trigger changes don't) |
| Recruit-everyone hub with service roles | Suikoden | Collection goal, a base that visibly grows; non-fighters have value | Medium | 1 recruit scene + 1 service + 2-3 hub barks | Missables with no checklist frustrate; many near-empty characters |
| Skill-based role assignment | Bannerlord, RimWorld | Matching person to job feels smart | Medium | Skill/trait set per person | Min-max flattens personality |
| Travelling banter | Dragon Age | Found-family warmth during dead time | Medium-expensive | Many short lines, triggered by location/state | Repetition; silent failure of triggers |

### Inferences
- Attachment is created by authored scenes at thresholds, so a small cast with real arcs beats a large cast with thin content. Suikoden's trick is that most of the 108 do one job and get one scene, not a full arc; the "star" cast is a handful.
- Pairwise relationships are the main anime-feel lever. Since pairs grow quadratically, authoring only a few designated pairs per character and letting the rest use shared template banter by tag is the cheap route.
- Heart gates with a hard story payoff (BG3 leave-at-minus-50, Stardew event loss) make choices feel consequential, but a solo dev should prefer soft consequences (missed scene, reduced perk) over permanent loss.

### Gaps
- Not fetched/sourced: Octopath Traveler (party chapters and travel banter), Genshin/Honkai companion quests and friendship levels, Monster Hunter Stories bonding, Dragon Quest recruits, Xenoblade numeric affinity rules, Mass Effect loyalty missions, Dragon Age Origins approval numbers. My recall (unverified): Octopath gives each character a self-contained chapter plus optional party "Travel Banter" scenes; Genshin has per-character friendship levels with Hangout events. Writer should treat these as unconfirmed.
- No source on retention data or player-survey evidence on why attachment forms; the "why players like it" column is my reasoning.

## Q3. How many NPCs can a solo dev realistically author and simulate, and what are the cheap simulation techniques (including in Godot)?

### Takeaway
Simulation count is not the limit; authoring is. A schedule-plus-LOD model can simulate hundreds or thousands of NPCs cheaply (AAA examples run thousands), but a solo dev can only write meaningful content for roughly 8-20 named NPCs with full arcs, plus a larger pool of template-driven background NPCs (my estimate).

### Cited Findings
- Assassin's Creed Unity (GDC 2015, Francois Cournoyer): AI level-of-detail with NPC recycling through a pool; limits of 40 full AI agents and 120 high-resolution models, with about 10,000 crowd NPCs on screen driven by a simplified "brain". — [GDC Vault](https://gdcvault.com/play/1022141/Massive-Crowd-on-Assassin-s)
- Kingdom Come: Deliverance II: about 2,400 NPCs, new AI LOD, advice: set limits early, multithread, move standardized logic into code and strip unneeded parts per use case (GDC 2026). — [GDC schedule](https://schedule.gdconf.com/session/supporting-thousands-of-npcs-in-kingdom-come-deliverance-kingdom-come-deliverance-ii/915120)
- The Sims: off-screen Sims are updated with coarse daily life-event scoring and then "snap" needs to time-of-day charts when they enter view — a cheap off-screen abstraction. — [GMTK transcript](https://amara.org/subtitles/cVoJS4OdmVql/en/1/download/The%20Genius%20AI%20Behind%20The%20Sims.en.txt)
- Godot 4: LimboAI is an open-source C++ module providing behavior trees and hierarchical state machines, with a tree editor, built-in docs and visual debugger, GDScript support for custom tasks (Godot 4 only; license not stated on the page). — [LimboAI docs](https://limboai.readthedocs.io/)
- A Godot search also surfaced Beehave (behavior-tree addon) in listings, but I did not fetch a page for it; Godot-native tools for GOAP/utility AI were not confirmed. — [search listing via GameFromScratch](https://gamefromscratch.com/limboai-for-godot-4-x/)

### Level-of-detail simulation tiers (my synthesis from the above)
1. Near player (about 5-20 NPCs): full animation, navigation, idle markers, dialogue.
2. Mid distance: position follows the schedule on a coarse path, simple animation, no per-frame decision.
3. Far/off-screen: no body; store only "where would they be now" from the schedule table, and run a daily (or on-load) catch-up that applies needs, mood and jobs results.
4. Cheapest catch-up: on loading a scene, compute NPC place from clock + schedule; on sleep/new day, roll offscreen outcomes (jobs earn, expeditions resolve, moods drift).

### Solo-dev capacity (my estimate)
| Tier | Count | Content each | Notes |
|---|---|---|---|
| Hero companions with arcs | 4-8 | 8-15 scenes, personal quest, banter set, gift list | Core of attachment |
| Named townsfolk | 10-25 | 3-5 scenes, schedule, likes list, 10-20 barks | Stardew-style |
| Role-card recruits (Suikoden style) | 20-60 | 1 portrait-able design, 1 service, 1 recruit scene, 3 barks | Reuse body parts/templates |
| Background crowd | 100+ | Procedural look, tag-based barks | Template only |

### Inferences
- Designing every system on tags (item tags, activity tags, trait tags) lets small authored lists drive many interactions, matching the Sims "objects advertise" pattern.
- Keep the simulation tier-based from day one; retrofitting LOD is what AAA talks describe as costly ("set limits early").
- For Godot: a plain data table (Resource/JSON) for schedules, a simple state machine per NPC, and optional LimboAI for richer behaviour is likely enough. GOAP is rarely needed for town life.

### Gaps
- No Godot-specific benchmark of how many AI agents run at 60 FPS; no verified Godot 4.7 notes for LimboAI compatibility.
- No source on Kenshi's or Dwarf Fortress's cost of simulating many agents; their large simulation sizes are widely known but unverified here.
- Beehave and GOAP addons not verified.

## Q4. What AI-assisted dialogue approaches exist, with costs, privacy and consistency risks (list only; no recommendation to install)?

### Takeaway
Candidates range from hosted character platforms to local small models to a hybrid where an LLM only fills "texture" lines within hand-authored story rails. Main risks are per-line cost, latency, lore drift and the player's text going to a third party.

### Cited Findings
- Hosted character platform: Convai (dialogue, voice, memory, engine plugins; usage-based pricing; a cited Indie plan of $29/month for 3,000 interactions). Cinevva's engine plugin list names Unity, Unreal, three.js and web APIs; Godot not mentioned. — [Cinevva guide](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Middleware: NVIDIA ACE (Audio2Face facial animation, Riva speech recognition, plus a language model of your choice). — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Inworld now targets B2B infrastructure; text-to-speech price cited as about $25 to $5 per million characters depending on tier. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Roll your own: call an LLM API or run a small local model with your own prompt and guardrails; most flexible, guardrails are on you. Local options cited: on-device small models (inZOI uses one built with NVIDIA ACE), WebLLM in-browser via WebGPU, Ollama for local development. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Ubisoft's Neo NPCs is a closed playtest, not a product. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Cost: generated lines cost every time they are produced, unlike hand-written lines (paid once); treat the number of AI turns as a budgeted design cost. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Latency: responses under about 800 ms feel conversational; cloud round trip typically adds 1-2 seconds. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Consistency: unconstrained models can invent facts, drift from lore or spoil quests; "character consistency matters more than raw intelligence". — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)
- Hybrid: Where Winds Meet limits LLM chat to side NPCs, output restricted to text plus a fixed set of flags such as affinity changes; main story stays hand-authored. Suggested guardrails: limit knowledge, cap length, reserve generation for barks and small talk; sometimes a branching tree is better. — [Cinevva](https://app.cinevva.com/guides/ai-npcs-dialogue)

### Candidate approaches (list only; costs are rough/mine where not cited)
| Approach | Cost | Privacy | Consistency risk |
|---|---|---|---|
| Offline AI-assisted writing (author uses an LLM to draft lines, human edits, ships static text) | Cheap, one-time | Dev-side only | Low after human edit; tone drift across NPCs |
| Template + slot barks (tags fill sentences) | Cheap | None | Low, repetitive |
| Cloud LLM at runtime | Per-turn cost, scales with players | Player text leaves the device | Medium-high |
| Local small model at runtime | No per-turn cost; hardware and download size | Stays on device | Medium; weaker quality |
| Hosted NPC platform | Subscription/usage | Third party stores chats | Medium; vendor lock-in |
| Hybrid rails (LLM output limited to text + flags) | Medium | Depends on host | Lowest of runtime options |

### Inferences
- For a single-player solo game, offline-assisted drafting plus human editing is the lowest-risk option; runtime generation is a later optional layer limited to side NPC chatter.
- The Where Winds Meet pattern (LLM text + fixed output flags) is the safe shape if runtime generation is ever used.

### Gaps
- Pricing and plugin support change fast; figures above are from one 2026 guide and not cross-checked with vendors. No sourced Godot integration found. Privacy/legal rules (e.g. data protection for player text) were not researched.


---

## NOTES FILE: town_building_and_immigration.md

# Town/settlement building and NPC immigration in games

Scope note: ~28 tool calls used. Well-sourced: Terraria, Dwarf Fortress, Manor Lords, Foundation, Farthest Frontier (forum), Animal Crossing NH, Kingdom Two Crowns, Anno 1800, Minecraft, Spiritfarer, Palia (plots), Stardew (house upgrades), DQB2 (gratitude only). Thin or unsourced: Banished, RimWorld wanderer rules, Medieval Dynasty, Rune Factory, Fantasy Life, Black Desert, Stardew immigration (the game has none), DQB2 town levels. See Gaps in each section. All "cost" ratings are my estimates for a solo dev.

## Q1. What are the distinct models for "people move into your town", and which are cheapest to build?

### Takeaway
Six distinct models show up: (1) scripted/condition unlock (Terraria NPC conditions, Spiritfarer quests), (2) housing-slot plus mood/approval rate (Manor Lords, Foundation, Farthest Frontier), (3) wealth/population-driven waves (Dwarf Fortress), (4) visitor/recruit-and-invite with limited plots (Animal Crossing campsite), (5) breeding limited by beds (Minecraft), (6) pay-to-recruit (Kingdom). Scripted unlock plus an empty valid home is cheapest; simulation-driven waves are the most expensive to balance.

### Cited Findings
**Model A: Scripted unlock, then move into an empty valid house (Terraria)**
- Terraria NPCs appear when spawn conditions are met; at that point the NPC moves into a random empty, suitable house. Players can also assign NPCs manually via the housing menu. A few NPCs (Old Man, Traveling Merchant, Skeleton Merchant) need no house. Angler, Goblin Tinkerer, Tavernkeep, Mechanic, Stylist, Wizard, Tax Collector and Golfer appear regardless of housing, but after first appearance each needs a valid house to respawn. — [Terraria Wiki: Valid house](https://terraria.wiki.gg/wiki/Valid_house)
- Move-in speed depends on empty wall area in the house; Sandstone Brick Walls cut it to a 1/4 chance versus 1/1 for other valid walls. An NPC will not spawn inside a house currently visible on screen. — same source
- A homeless NPC that is killed will not respawn until a valid house exists. — same source

**Model B: Housing slot + mood/approval controls the rate (Manor Lords, Foundation, Farthest Frontier)**
- Manor Lords wiki: immigration only happens when living space is available; approval is the decisive factor. Monthly population change by approval: 0-4 = -3, 5-19 = -1, 20-54 = 0, 55-79 = +1, 80-94 = +2, 95-100 = +3. Each family eats 1 food/month; each burgage plot uses 1 fuel/month. — [Hooded Horse wiki: Manor Lords Beginner's Guide](https://wiki.hoodedhorse.com/Manor_Lords/Beginner's_Guide)
- Siliconera describes it differently: need an open housing slot; at 50%+ approval one new family per month, above 75% two per month; below 25% families leave; low approval driven by unmet housing/food, higher taxes, unburied dead; very low Public Order can turn families into bandits. Early approval driven by food variety and housing; later by church, clothing, tavern; effect can take 30+ in-game days to show. — [Siliconera](https://www.siliconera.com/how-to-attract-new-villagers-in-manor-lords/). The two sources' thresholds differ (55 vs 50 for first immigrant; Siliconera is a guide site, the wiki is likely closer to current numbers but neither is the developer). Treat exact numbers as unverified.
- Foundation: a wave of Newcomers arrives weekly and walks to the Village Centre; the player accepts via a timed pop-up, and they leave if the timer expires. Wave size depends on unemployment and average happiness: at 100%+ happiness and no unemployed, about 4-6 per wave; immigration stops at about 10 unemployed. Immigration can be switched off in a panel. — [Foundation wiki: Immigration](https://wiki.polymorph.games/foundation/Immigration)
- Farthest Frontier (forum thread, anecdotal): normal arrivals are 0-2 people, or 4-6 in good times; one large group of about 20-25 reportedly arrives once per game; playtest groups never exceeded 6 in Tier IV. Players are unsure why. — [Crate forum thread](https://forums.crateentertainment.com/t/one-time-per-game-there-will-arrive-20-migrants-how-does-that-work/129484)

**Model C: Wealth/population-driven waves with a fear penalty (Dwarf Fortress)**
- Migrant groups arrive once per season, normally one wave. The first two waves are 1-10 regardless of wealth; later waves depend on created wealth and population as reported by the last caravan. Formula given: desired = last reported created wealth/1000 + deaths/32 - fear - last reported population. Fear is a weighted sum of deaths, insanities and noble deaths over five years. Wave size is capped by the unit count (max 10 at 1000 units, declining to none at 3000). POPULATION_CAP stops immigration; becoming a mountainhome triggers an extra wave. Skills are weighted toward fort needs; groups include children and pets. A siege postpones a wave to the next season. Unwanted migrants can be expelled from their preferences screen. — [DF Wiki: Migrant](https://dwarffortresswiki.org/index.php/DF2014:Migrant)

**Model D: Visitor + invite + limited plots (Animal Crossing: New Horizons)**
- Start with two villagers; the player places plots for three more (from mystery islands or completing plot furniture), then a campsite villager. After the first six, the player places four more plots (10,000 Bells in the source) to unlock further move-ins. — [StrategyWiki ACNH Villagers](https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers)
- Campsite visitor chance climbs with days since last visitor: 0% days 1-2, 5% day 3, 10% day 4, 15% day 5, 20% day 6+. Invite outcome: 10% accept, 50% card game, 40% initial refusal. If no plot is free, a random villager is picked to move out (except via amiibo, where the player chooses). Random move-ins into empty plots can also happen. — same source

**Model E: Breeding capped by beds (Minecraft)**
- Breeding needs more unclaimed beds than villagers, a path to the bed, and 12 food points per villager (bread = 4, carrot/potato/beetroot = 1). Villagers compare population to beds periodically; no free bed means no baby. — [thespike.gg](https://thespike.gg/minecraft/all-villager-jobs-guide/how-to-breed-villagers-minecraft) (guide site; bed headroom conflicts internally: two blocks vs one)
- Wiki: Java defines a village by claimed beds, bells and job sites per chunk section (no fixed centre/radius); each villager claims up to three points of interest (bed, bell, job site). Bedrock: beds drive population, capped by housing. — [Minecraft Wiki: Village mechanics](https://minecraft.wiki/w/Village_mechanics)

**Model F: Quest-driven guests who earn a house (Spiritfarer)**
- Spirit Houses are unlocked through spirit character requests; each is unique and can't be built twice (Guest House is the exception); houses can't be dismantled but can be moved; improving a house permanently raises that spirit's happiness. — [Spiritfarer Wiki: Boat Buildings](https://spiritfarer.fandom.com/wiki/Boat_Buildings)

**Model G: Pay-to-recruit (Kingdom)**
- Vagrants start around an unlit campfire; paying to light it founds the kingdom. Further recruitment mechanics not retrieved. — [Kingdom Wiki: Town center](https://kingdomthegame.fandom.com/wiki/Town_center)

### Inferences
- Cheapest (my estimate): Model A (a list of NPCs, each with an unlock flag and a "needs a valid empty house" check). Cost: cheap. Data needed: NPC definition with unlock condition, house validity flag, assignment field.
- Model D (campsite/invite) is cheap-to-medium: one timer-based random visitor and a slot count. It also creates a built-in "who gets evicted" problem you must design out.
- Model B is medium: needs a happiness/approval number that is actually computed from needs, plus a rate table. Manor Lords' table is a drop-in design (approval band maps to population delta).
- Model C is the most expensive to tune (wealth, fear, caps, per-skill weighting). Foundation's "player accepts a timed pop-up" is a cheap middle ground and gives the player control.
- Model E needs a full pathing/claim system for beds and jobs; expensive for little gain in an NPC-light game.
- For a handful of hand-authored anime-style residents with personalities, Model A plus F (unlock via a personal request, then house) fits best; Model B can sit on top later for anonymous "background" villagers.

### Gaps
- Banished, RimWorld wanderer/refugee rules, Medieval Dynasty settler rules: fetches failed or returned no usable detail (RimWorld page truncated: wanderer-joins and wild-man events are "Good" random events on the colony map per [RimWorld Wiki: Events](https://rimworldwiki.com/wiki/Wildman), no conditions retrieved).
- Fantasy Life, Rune Factory, Palia (NPC residents arrival), Black Desert: no usable sources retrieved.
- Stardew Valley has no player-driven immigration in the retrieved material; I did not verify this claim from a source.
- Kingdom vagrant recruitment details not retrieved.

## Q2. How do games structure plots, houses and town growth tiers so the town feels earned?

### Takeaway
Earned feel comes from (a) gating land or building slots behind visible, purchasable steps, (b) tiered upgrades that each visibly change the world and unlock something, and (c) a clear "what is the next step and its price" display. Tiers are keyed either to money/materials (Kingdom, Stardew, Palia) or to the population you actually keep fed and housed (Anno).

### Cited Findings
**Plot ownership, land purchase, pricing**
- Palia: every account starts with one default plot; up to eight more can be unlocked. First extra plot costs 50,000 gold, each subsequent adds 25,000. Each plot is independent with its own Harvest House and Landscape. Only a small buildable area is unlocked at first; buying Writs at the Town Hall unlocks more land. 30 housing modules per plot (attachments excluded); 3,500 placeable objects per plot (build 0.191). Module footprints range from 3x3 m hallway to 25x15 m Grand Harvest House; Harvest House is 11x11 m. Blueprints come from merchants, quests, friendship rewards, crafting unlock chances. Free Placement option disables decor collisions. — [Playnews Palia guide](https://www.playnews.gg/en/guides/palia-building-your-dream-house-blueprints-decor-and-garden-2026) (secondary guide; numbers not verified against official Palia wiki)
- Animal Crossing: player-placed villager plots; extra plots cost 10,000 Bells in the source; plots are the hard cap on residents. — [StrategyWiki](https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers)
- Manor Lords: personal treasury (taxes) is separate from regional wealth (villagers' money); the treasury is used to settle a new region; influence and King's Favor drive claims. Settlement level and requirements are shown in-game on hover (not listed). — [Hooded Horse wiki](https://wiki.hoodedhorse.com/Manor_Lords/Beginner's_Guide)

**House upgrading**
- Stardew farmhouse: Tier 1 = 10,000g + 450 wood (kitchen, bedroom, double bed, marriage); Tier 2 = 65,000g + 100 hardwood (two new rooms incl. crib/child beds, larger kitchen, renovations, painting); Tier 3 = 100,000g (cellar, 33 casks default up to 189). Robin takes three days per upgrade. Buying wood costs 4,500g year 1 or 22,500g year 2+. — [Stardew Valley Wiki: Farmhouse](https://stardewvalleywiki.com/Farmhouse)
- Spiritfarer: improving a spirit's house permanently raises that spirit's happiness; one unique house per spirit. — [Spiritfarer Wiki](https://spiritfarer.fandom.com/wiki/Boat_Buildings)
- Anno 1800: residences upgrade when full, all basic needs met, and materials are available; happiness not required. Costs (Old World): Farmers to Workers 4 Timber; Workers to Artisans 6 Timber, 2 Bricks, 2 Steel beams; Artisans to Engineers 8 Timber, 3 Bricks, 2 Steel beams, 2 Windows; Engineers to Investors 10 Timber, 4 Bricks, 3 Steel beams, 3 Windows, 3 Reinforced concrete. Upgradable houses show green arrows. — [Anno 1800 Wiki: Population](https://anno1800.fandom.com/wiki/Population?oldid=3313)

**Town growth tiers**
- Kingdom Two Crowns town center: 7 tiers (Classic/New Lands 6). Costs in Two Crowns: 3, 6, 9, 12, 15, 18, 20 coins. Each tier unlocks things: T1 hammer/bow vendors; T3 wooden fortifications and scythe vendor; T4 town hall (needs stone tech) and banker; T5 stone fortifications, free innermost towers, siege workshop; T6 castle keep (iron tech), shields, Gem Keeper; T7 iron keep, bomb and forge. Walls upgrade automatically with the town centre, and there is a cooldown after each upgrade that grows by tier. — [Kingdom Wiki: Town center](https://kingdomthegame.fandom.com/wiki/Town_center)
- Anno 1800 island levels depend on count of highest-tier inhabitants: Settlement (none), Village (100 Farmers), Port Town (150 Workers), City (500 Artisans), Capital (500 Engineers); New World Town 200 Jornaleros, Colony 600 Obreros. — [Anno 1800 Wiki](https://anno1800.fandom.com/wiki/Population?oldid=3313)
- Animal Crossing: 9+ villagers gives 15 development points toward the island evaluation needed to progress. — [StrategyWiki](https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers)
- Dragon Quest Builders 2: villagers generate Gratitude when they use things you built (beds, kitchens, tables, bars, baths); gratitude is the resource spent to level the town; rooms themselves carry no points. This replaced the original game's room-based point scoring, which the source author calls "a bit broken". Level thresholds and unlocks not retrieved. — [Pixel Poppers: Gratitude Points](https://pixelpoppers.com/2019/08/gratitude-points/)

### Inferences
- Pattern for "earned": a visible ladder of 5-7 named tiers, each with (1) a price, (2) one new service/NPC, (3) a visible change in the world. Kingdom does all three; DF and AC do not.
- Using DQB2's model (value comes from residents using furniture, not from furniture existing) avoids "spam cheap decor" exploits and ties town growth to NPC behaviour. Cost: medium (NPCs need use-object routines).
- Anno-style "house upgrades when needs are met" (not money-gated) gives free automatic visual progression. Cost: medium (needs a needs-supply system); a cheap variant is a single "supplies delivered" flag per house.
- Per-plot caps (Palia's 30 modules / 3,500 objects) are an explicit performance guard worth copying for a solo-dev engine budget.

### Gaps
- DQB2 level thresholds, and Palia/Rune Factory/Fantasy Life/Medieval Dynasty/Black Desert plot and tier details: not retrieved.
- Official sources for Palia numbers: only a secondary guide.

## Q3. Room validity, happiness/town stats, and what happens when residents leave or the town fails

### Takeaway
Terraria's checklist validation (size, enclosure, light/table/chair/door) is the best-documented cheap-to-build "room requirement" system and it gives players an explanatory failure message. Happiness systems that only change prices (Terraria) are lower risk than ones that can empty the town (Manor Lords, Foundation).

### Cited Findings
**Room validity (Terraria)**
- Size: at least 60 and fewer than 750 tiles including frame; max 100 wide/tall; non-rectangular allowed. Frame fully enclosed (solid blocks, platforms, closed doors, trap doors, tall gates). Wall coverage rules; 5+ missing-wall tiles in a row invalidates. Needs one each of light source, table, chair, door (cheapest: Torch, Work Bench, Chair, Wood Platform). Occupancy: one NPC per house. Evil score (corruption nearby) of 300+ invalidates. Needs a valid home tile to stand on. A "housing query" tool tells the player exactly why a house fails (e.g. "This room is missing a wall"). Decoration/appearance does not affect happiness. — [Terraria Wiki: Valid house](https://terraria.wiki.gg/wiki/Valid_house)
- Invalid or lost house: occupant moves out and wanders until another suitable house is available. — same source

**Happiness (Terraria)**
- Happiness changes only shop prices and whether vendors sell biome pylons. Multipliers from biome, neighbours and crowding stack and are clamped: buying 75%-150%, selling 67%-133%. Loved ~88% buy, Liked 94%, Disliked 106%, Hated ~112%. Examples: Mechanic likes Snow; Dryad likes Jungle; Goblin Tinkerer and Mechanic love each other; Goblin Tinkerer hates Stylist; Princess is liked by everyone. Solitude bonus: at most 2 other NPCs within 25 tiles and 3 between 25-120. Pylons need 2+ housed NPCs in range. — [XGamingServer: Terraria NPC Happiness Guide](https://xgamingserver.com/blog/terraria-npc-happiness-guide/) (secondary; crowding numbers not verified on the wiki)

**Town stats that drive growth/loss**
- Manor Lords approval table (above) moves population both up and down; families leave below 25% (guide) and unburied dead and taxes hurt approval. — [Hooded Horse wiki](https://wiki.hoodedhorse.com/Manor_Lords/Beginner's_Guide); [Siliconera](https://www.siliconera.com/how-to-attract-new-villagers-in-manor-lords/)
- Foundation: average happiness drives wave size; bonuses from fairs, tavern meals, delighted visitors, Belfry Awe; penalties from unmet needs, eviction, failed fairs. — [Foundation wiki](https://wiki.polymorph.games/foundation/Immigration)
- Dwarf Fortress: "fear" from deaths/insanity/noble deaths over five years shrinks future waves; labels at 10+ "dangerous", 50+ "cursed death trap". — [DF Wiki](https://dwarffortresswiki.org/index.php/DF2014:Migrant)
- Minecraft: Java 1.14 replaced village popularity (-30 to 30, killing a villager -2, golem -5, golems hostile at -15) with per-villager reputation; defeating a raid grants Hero of the Village (trade discounts/gifts). Zombie sieges: 10% chance at midnight. Iron golem spawn (Bedrock): 20+ beds and 10 villagers. — [Minecraft Wiki](https://minecraft.wiki/w/Village_mechanics)
- Animal Crossing: villagers only move out when a new one needs a slot (campsite/random picks random; amiibo lets player choose). — [StrategyWiki](https://strategywiki.org/wiki/Animal_Crossing:_New_Horizons/Villagers)

### Inferences
- Terraria model is cheap (my estimate): a flood-fill + checklist + a human-readable failure string. Medium for 3D (enclosure detection in a mesh world is harder than a tile grid; consider designer-placed "home volumes" with required prop tags instead).
- Safe failure pattern: residents become "homeless wanderers" and can return (Terraria) rather than being deleted. Stores their data, avoids permanent loss.
- Price-only happiness is safest for a solo dev; population-loss happiness needs recovery rules or players spiral.
- Spiritfarer-style per-resident happiness tied to their one personal house is a cheap emotional hook.

### Gaps
- No source found on town-failure/ghost-town outcomes in Banished, RimWorld, Medieval Dynasty.
- Visual feedback of growth: only Kingdom's auto-upgrading walls/towers and Anno's green upgrade arrows are cited; no dedicated sourced analysis of growth visuals.

## Q4. Minimal data model and lock-in choices

### Takeaway
All cited games reduce to four records: Resident (with home and mood), Plot/Slot (the constraint), Building (functional tags and tier), Town (counters and tier). The big lock-in choices are what the cap is counted in and whether residents are unique characters or interchangeable units.

### Cited Findings (design facts supporting the model)
- Minecraft villagers hold up to three claimed points (bed, bell, job site), i.e. residents reference their buildings. — [Minecraft Wiki](https://minecraft.wiki/w/Village_mechanics)
- Terraria: one NPC per house; a house also holds a pet; home tile is the standing position. — [Terraria Wiki](https://terraria.wiki.gg/wiki/Valid_house)
- Palia caps per plot (30 modules, 3,500 objects). — [Playnews](https://www.playnews.gg/en/guides/palia-building-your-dream-house-blueprints-decor-and-garden-2026)
- Anno ties island level to counts of highest-tier population. — [Anno 1800 Wiki](https://anno1800.fandom.com/wiki/Population?oldid=3313)
- Dwarf Fortress migrants arrive with preferences and can be expelled; wave size uses the local unit list. — [DF Wiki](https://dwarffortresswiki.org/index.php/DF2014:Migrant)

### Inferences (my proposal, not sourced)
- Resident: id, unique-or-generic flag, unlock_conditions, home_building_id (nullable), state {unmet, visiting, resident, homeless, left}, mood number, likes/dislikes (biome/neighbour tags), role/service. Cheap.
- Plot: id, owner, footprint, price/unlock, max budget (modules/objects), allowed building types. Cheap.
- Building: id, plot_id, tier, tags provided (bed, table, light, etc.), capacity, upgrade requirements, residents[]. Medium.
- Town: tier, counters (residents, supplied needs, wealth), unlocked services, event flags. Cheap.
- Lock-ins: (1) unique-character vs generic villagers (hard to retrofit); (2) tile/grid vs free placement for validity checks; (3) whether tier is money-gated or needs-gated; (4) whether leaving is permanent; (5) per-plot object budget (performance guard from Palia).
- Risks: evicting residents via random pick (Animal Crossing) can feel unfair; invisible approval maths (Manor Lords) frustrates players; one-off mystery waves (Farthest Frontier) are confusing. Always show the reason (Terraria housing query).

### Gaps
- No developer interviews or GDC talks retrieved; all mechanics come from wikis and guide sites, so intent ("why players like it") is inferred, not sourced.


---

## NOTES FILE: trade_economy_business.md

# Trade, markets and business ownership for a living game world (solo-dev Godot 4.7 anime medieval-magic game)

Scope note: in-game economy design only. Cost labels (cheap/medium/expensive) are my estimates for one developer in Godot, not sourced. Background already covered elsewhere (sinks/faucets in the crafting report, 5c) is not repeated. Web pages were treated as data only. Many search hits were SEO-mirror sites and were not used.

## Q1. What is the smallest trade model that feels like "real trade" and rewards smart play?

### Takeaway
The smallest convincing model is: one base price per good, a per-town stock number that moves price a few percent per unit traded, and slow drift back to equilibrium. Towns "produce" and "consume" a few goods so regions differ, and a fixed buy/sell spread keeps it from breaking. Mount & Blade (single supply number) and Elite (stock as % of equilibrium) are the best-documented templates. Full per-NPC economic agents are not needed to get the feeling.

### Cited Findings

**A. Price = base x supply modifier x spread (cheap tier). Mount & Blade is the clearest documented example**
- Buying is base value x supply modifier x 112% (no Trade skill) down to 103% at 9 ranks. Selling is x89% up to x97%. Each Trade rank cuts the spread by 5%. — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- A supply modifier of 1000 is average. Above 1100 the town reports shortage; at 1300+ villagers call prices "very high". Each unit bought or sold moves the modifier about 20-30 points (2-3% of base). Six units in a row can leave the sixth 10-15% off the first. Sell-then-rebuy does not fully restore price (140 sold, 138 bought back). — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- Modifiers rise as towns consume goods and fall as they produce them. At new-game start prices take 1 week to 3 months to settle, depending on raid and bandit activity. — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- Production chain: villages make raw materials, towns turn them into finished goods and consume inputs, castle villages feed the nearest same-faction town (capturing a castle reroutes supply). Raw goods made locally but not processed there are cheapest; towns that must import inputs have expensive finished goods. Example: Rivacheg raw silk is cheapest; Halmar's wine, tools and oil are dear because inputs are imported. — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- The wiki advises selling only one or two units per town to avoid pushing price down. Heavy goods need pack animals (about 1 horse per 5 heavy units). Goods-for-goods swaps in one window settle only the net denar difference. — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- Weapons and armour are an exception to the spread: buy about 130-200% of base, sell about 20-45%. — [Mount & Blade Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)

**B. Elite Dangerous: stock as % of equilibrium, slow recovery, neighbours influence each other**
- Each station's supply/demand for a good has a natural equilibrium. Trading pushes stock away from it and it recovers gradually. Demand recovers roughly 2-3x more slowly than supply. Stock is stored as a percentage of equilibrium; state multipliers convert it to absolute units. Equilibrium is roughly proportional to the square root of population. — [Elite forum post on commodity markets, supply, demand and BGS](https://forums.frontier.co.uk/goto/post?id=8395846) (community analysis, not an official spec)
- Recovery is slower for expensive goods, estimated "2 days + 1 minute per credit of galactic average price" (author notes this is uncertain for very expensive goods). Only a Boom state meaningfully boosts production (about +80% supply quantity). — [same post](https://forums.frontier.co.uk/goto/post?id=8395846)
- Design intent per Frontier (2014): thousands of markets, each system has an economy type (Agricultural, Industrial, Hi-tech, Extraction, Refining, Service); most markets produce few goods so players hunt rare goods and low prices; a background simulation lets trade between nearby systems affect starting supply and demand; small economies are easily moved by one player; government type sets what is legal. — [PC Gamer on Elite trading](https://www.pcgamer.com/au/elite-dangerouss-trading-systems-detailed-by-frontier)

**C. Patrician: "weeks of supply" price tiers and reputation as a supplier**
- Player-reported Patrician 2/3 behaviour: under 1 week of supply = prices rise, citizens unhappy, your supplier reputation rises; 1-2 weeks = moderate; 2+ weeks = low price, no reputation gain. One Beer example: max non-event sell price 62, 1-week price about 22% lower, 2-week/production-cost level about 33% lower. — [GOG forum thread](https://gog.com/forum/patrician_series/captain_trading_for_a_loss) (single player-reported source, one difficulty)
- Rarely visited cities show inflated prices that fall once you trade there consistently; frequent trading saturates a market. Auto-trade captains buy one unit at a time up to your max price, each action costs about half a day, crew wages count as costs. Holding grain for winter was a viable strategy. — [GOG forum thread](https://gog.com/forum/patrician_series/captain_trading_for_a_loss)
- Patrician 4 reportedly: repeatedly buying high and selling low makes a town poorer; helping towns grow earns popularity that matters for elections; pirates and burglars are encounters. — [Wikipedia, The Patrician](https://en.wikipedia.org/wiki/The_Patrician_(video_game))

**D. Port Royale 4: demand bar thresholds**
- Selling past a threshold (e.g. 2 to 3 green demand bars) makes the price drop; buy prices rise as town stock falls (metal 88 gold/barrel with 2,000 in stock). A town producing 64 corn/day and consuming 12 absorbed about 1,537 corn before the bar changed. A Market Hall raises the absorbable amount with no upkeep. Decimals are tracked internally but rounded on screen. — [SteamAH Port Royale 4 economy guide](https://steamah.com/port-royale-4-soup-to-nuts-the-economy-guide/)
- Production efficiency (aim 110%+) decides whether produced goods lose money on Very Hard; a 110%-efficient metalware cost 208 vs base 170. — [same guide](https://steamah.com/port-royale-4-soup-to-nuts-the-economy-guide/)

**E. Black Desert: bounded price band + scarce premium slots**
- General trade prices fluctuate 70%-130% of base. "Imperial Delivery" goods fixed at 250% but limited and first-come first-served. Distance (especially by sea) gives a bonus (no formula published in the source). — [Inven Global BDO guide (2017, may be outdated)](https://www.invenglobal.com/blackdesertonline/articles/1810/bdo-guide-50-markup-with-one-single-buff-a-way-to-become-a-magnate-with-the-desert-trade-buff)

**F. Victoria 3: the "no stockpile" abstraction (cheap macro layer)**
- Local consumption creates buy orders, production creates sell orders; price starts at a design-set base and rises when buy > sell. Market Access blends market price with local price (e.g. 73.1% market + 26.8% local gives about 39.8). No goods stockpiles: goods sell instantly. — [Victoria 3 Dev Diary 9](https://admin-forum.paradoxplaza.com/forum/developer-diary/victoria-3-dev-diary-9-national-markets.1484917)

**G. Anno 1800: demand-driven chains and routes**
- Chains (potato farm -> distillery -> schnapps). Seven population tiers with basic and luxury needs; houses fill and upgrade by need satisfaction; houses (not people) pay income at intervals. Trading post lets you set each good to buy/sell/balanced; routes carry specific goods between locations with multi-stop pickup; charter routes spawn AI ships for a small ongoing fee; pirates target unescorted ships. — [PC Gamer Anno 1800 guide](https://www.pcgamer.com/anno-1800-tips-guide/)

**H. Dwarf Fortress: scheduled caravans, barter, merchant mood**
- Caravans arrive on a fixed seasonal schedule (dwarves autumn, elves spring, humans summer) and bypass you if they can't reach the depot. Merchants only accept trades that profit them. Mood starts at 50 (0-100); each counteroffer costs 10 x current failure count, so haggling burns mood fast. High merchant profit raises "trade sentiment", which grows next year's caravan. Goods-for-goods, no currency. Elves refuse wood/animal items; humans pay double for certain weapons/armour. Caps: 15,000 weight per wagon, 100 items per wagon/pack animal. — [Dwarf Fortress Wiki, Trading](https://dwarffortresswiki.org/index.php/Trading)

**I. Skyrim / Kenshi / Kingdom Come simple versions**
- Skyrim: most merchants hold about 750 gold, stall vendors about 25; buying adds to their gold, selling drains it, so you can't extract more than they hold; gold and stock reset after roughly 2 in-game days. Sell value starts about 33% of base, buy cost about 300%; Speech adjusts both; merchants never sell below base or buy above base; stolen goods refused unless a fence. — [UESP Skyrim:Commerce](https://app.uesp.net/wiki/Skyrim:Commerce)
- Kenshi: shop prices vary by location so players run fixed loops (buy in Swamp, sell in Flats Lagoon); shops run out of cash; the markup "changes from game to game" (randomised per world). — [Almar's Guides, Kenshi trading](https://almarsguides.com/Computer/Games/Kenshi/Misc/MoneyMaking/Trading/)
- Medieval Dynasty (player-reported Steam thread, thin source): each item has one base price everywhere; without Barter you buy at 150% and sell at 50%; Barter skill (Diplomacy tree) adjusts it; inventories show only base price; a village merchant may sell at half base regardless. Unanswered in thread: whether Barter affects village shops. — [Steam discussion](https://steamcommunity.com/app/1129580/discussions/0/3267933887518539106). Kingdom Come: Deliverance haggling figures were not found.

**J. Shop-keeping as the player's trade (Recettear, Moonlighter)**
- Recettear customers have price tolerances: Girl 105-112% (just 112%), Woman 116-119%, Man up to about 130% (just 125%), Old Man up to about 123% (108% "just right"); each has a budget range, active times of day and preferred item categories; red (marked-up) items can sell at 270%. — [Recettear Wiki](https://recettear.fandom.com/wiki/Girl)
- Moonlighter (guide for Moonlighter 2, early access): you price unknown items yourself; reactions Cheap / Perfect / Expensive / Overpriced; Cheap and Perfect fill a perk meter; Overpriced = no sale; ideal price is saved once found; Codex orders relics by value as a hint; a 6-day popularity calendar multiplies chosen items (example +30%); furniture gives passive boosts; quality multiplies final price. — [Prima Games Moonlighter 2 shop guide](https://primagames.com/tips/moonlighter-2-shop-guide-pricing-furniture-perks-explained)

### Cataloged systems (what / games / why liked / cost / data / risks)
(Cost labels are my estimates; descriptions and games are supported by findings above.)

| System | Plain English | Games | Why players like it | Solo-dev cost (est.) | Data needed | Main risks |
|---|---|---|---|---|---|---|
| Regional price table + drift | Each town has a price multiplier per good; it wanders slowly with a seeded random walk and pulls back to a mean | M&B base/modifier, Kenshi random markup, BDO 70-130% band | "I know that iron is cheap in the north" knowledge reward | Cheap | `base_price[good]`, `region_mult[town][good]`, `drift_state` | Static tables get solved; needs drift or events |
| Stock counter per town | Selling a unit lowers price a few %; production/consumption refill/drain per day | M&B (+-20-30 pts/unit), Port Royale demand bars, Elite % of equilibrium | Player feels their actions matter; natural diminishing returns | Cheap | `stock`, `equilibrium`, `prod/day`, `cons/day`, `elasticity` | Exploit if buy and sell curves overlap; tune spread |
| Scheduled caravans (NPC trade) | Timed visitors that bring/take goods and bump stock | DF seasonal caravans, M&B guild caravans | Predictable events, "caravan day" | Cheap-medium | schedule, manifest, origin, risk | Static schedule gets camped; add jitter |
| Producer/consumer chain | Villages make raw, towns process, prices follow shortages | M&B, Anno | Systems readable; you can fill gaps | Medium | recipe graph, buildings, input stocks | Cascading starvation bugs |
| Demand-needs population | Population tiers want goods; satisfaction unlocks growth/income | Anno 1800, Port Royale | Clear goals | Medium | needs per tier | Balancing many goods |
| Orders-based macro market | Prices from buy vs sell order balance, no stockpiles | Victoria 3 | Cheap to run for whole kingdoms | Medium | per-region order totals | Abstract; no tangible goods to haul |
| Every NPC an agent | Individual NPCs hold inventory, money, decisions | none documented in my sources at full scale | Emergent | Expensive | per-NPC ledger/AI | Performance, debugging, balance |

### Inferences
- Smallest model that "rewards smart play": (1) 6-10 goods, 3-5 towns; (2) each town has `produces`, `consumes`, and a stock; (3) price = base x region_mult x f(stock/equilibrium) with a clamp (e.g. 0.6-1.6); (4) each trade moves stock so ~2-4% per unit (M&B scale); (5) stock recovers a % toward equilibrium per day (Elite style, slower for expensive goods); (6) buy/sell spread fixed (e.g. buy x1.10, sell x0.90) shrinking with a Trade skill; (7) a visible "market trend" arrow so knowledge is learnable. That is about 150-250 lines of GDScript plus a data resource.
- Reward comes from information and logistics (which town is short of what, carrying capacity, travel time/risk), not from number-grinding. M&B and Kenshi both rely on "know your map" plus carrying limits.
- Show the player one supply number or bar (Port Royale demand bars, M&B "shortage" text) instead of hidden formulas; it makes the model feel fair.
- Recettear/Moonlighter-style price-reaction is a cheap, very satisfying player-as-seller loop; it can be the shop mini-game while the town market runs the simple stock model.
- Because the first world is a test bed, build it data-driven (goods, recipes, towns as Godot Resources) so the same code serves later kingdoms.

### Gaps
- No primary source on Patrician's actual formula; only player-reported behaviour (GOG forum).
- Anno, Kenshi and Elite recovery numbers are third-party estimates; Kenshi page gave no figures for cash limits or restock.
- Black Desert distance bonus formula not found in the source.
- I found no source describing a full "every NPC is an agent" implementation in a shipped game; Dwarf Fortress/Bannerlord NPC parties are only partially covered.

---

## Q2. How do games stop trade exploits (buy-low/sell-high loops, infinite money) while staying fun?

### Takeaway
The standard toolkit is: a hard spread where max sell < min buy (Skyrim 33% sell vs 300% buy; Medieval Dynasty 50% vs 150%), merchant cash limits that reset slowly, per-trade price movement (diminishing returns), bounded price bands, taxes/fees as sinks, and scarce premium opportunities. Add an automated regression test so later tuning cannot reopen a loop.

### Cited Findings
- Spread-first rule: derive vendor sell price as a fixed fraction (suggested 25-50%) of the canonical buy price so resale always loses; check that the highest sell price for any item is below the lowest buy price anywhere; keep a guaranteed gap on dynamic prices; add a test asserting `maxSell < minBuy` for every item (watch rounding at 1-gold items). — [Bugnet, fixing vendor arbitrage loops](https://bugnet.io/blog/how-to-fix-buy-low-sell-high-vendor-arbitrage-loop) (blog, practitioner advice)
- Merchant gold cap: Skyrim merchants hold limited gold (about 750; stalls about 25), can't pay more than they hold, and refill after about two in-game days; reloading/saving resets most inventories (known workaround); price floors: never buy above base, never sell below base. — [UESP](https://app.uesp.net/wiki/Skyrim:Commerce)
- Price movement per unit: M&B ~2-3% per unit; sell and rebuy leaves you slightly down. — [M&B Wiki](https://mountandblade.fandom.com/wiki/Trade)
- Trade-skill narrows the spread but never removes it (M&B 112%/89% to 103%/97%; max skill still loses ~6% round-trip). — [M&B Wiki](https://mountandblade.fandom.com/wiki/Trade)
- Bounded band + scarce premium: BDO 70-130% band; fixed 250% Imperial Delivery with limited quantity first-come-first-served. — [Inven](https://www.invenglobal.com/blackdesertonline/articles/1810/bdo-guide-50-markup-with-one-single-buff-a-way-to-become-a-magnate-with-the-desert-trade-buff)
- Fees as sinks: EVE raised sales tax (max 2%->5%, min 1%->2.25%) and NPC broker fee (max 3%->5%); skills (Accounting, Broker Relations) reduce them. The source gives no stated purpose. — [EVE Online news](https://www.eveonline.com/news/view/updates-to-sales-taxes-and-brokers-fees)
- Trade must be time-costly: Patrician auto-captains trade one unit per action at about half a day each; DF caps wagon weight/items. — [GOG thread](https://gog.com/forum/patrician_series/captain_trading_for_a_loss), [DF Wiki](https://dwarffortresswiki.org/index.php/Trading)
- Merchant satisfaction limiter: DF merchants refuse unprofitable trades and haggle mood drains quadratically (10 x failures). — [DF Wiki](https://dwarffortresswiki.org/index.php/Trading)
- Pitfalls from industry: Ultima Online crafting rewarded every item and NPC shopkeepers "printed money" to buy goods, causing hyperinflation, and hoarding emptied the world; Counter-Strike Source demand-based weekly pricing drove Desert Eagle to $16,000 and Glock to $1 (prices alone can't balance dominant options). Rise of Nations rises cost per unit bought; Puerto Rico gives subsidy gold to unchosen roles; Power Grid uses a visible price track. EVE bug let players make about a third of a mineral's supply. — [Game Developer column via designer-notes.com](https://www.designer-notes.com/game-developer-column-3-game-economics/comment-page-1/)
- Academic: "Crafty" proposes vendors that track player demand and set prices to maximise their own profit; playtesters saw such vendors as characters not vending machines. — [Macquarie University researchers' page](https://researchers.mq.edu.au/en/publications/crafty-dynamic-vendor-pricing-in-computer-role-playing-games/)
- Randomised markup per playthrough (Kenshi) prevents a memorised walkthrough route. — [Almar's Guides](https://almarsguides.com/Computer/Games/Kenshi/Misc/MoneyMaking/Trading/)
- Black market exposure: Elite restricts illegal/stolen goods to stations with a Black Market; legality set by government; Skyrim restricts stolen goods to fences. — [Elite Wiki Commodities](https://elite-dangerous.fandom.com/wiki/Commodities), [UESP](https://app.uesp.net/wiki/Skyrim:Commerce)
- Known exploit patterns visible in sources: reload to reset merchant gold (Skyrim), selling units one at a time across towns (M&B advice is to sell one or two per town), sell/rebuy loops (M&B shows slight loss), book-merchant arbitrage by NPC.

### Inferences
- Layered defence for the solo game, cheapest first: (1) global sell ratio 0.35-0.5 of base for vendor buy-back, (2) regional multipliers clamped to a 0.7-1.4 band so best round-trip margin between towns stays below spread + travel cost, (3) per-unit price slope plus slow recovery (diminishing returns), (4) merchant gold cap with daily refill, (5) tolls/market fees, (6) premium contracts with limited quantity, (7) auto-test across all goods and town pairs: `max over town pairs (sell_B - buy_A) <= max_allowed_margin`.
- Margin target: pick a designed "good run" profit (e.g. 15-25% net of tolls and spoilage) and let skill/perks add on the order of single digits, so skill does not turn the loop infinite.
- Save-scum protection: store merchant cash and stock in the save file and advance restock by in-game date, not by loading a scene.
- Don't over-correct: Rise of Nations/CS:S show that rising costs on a favourite item feels punitive; use it only when a loop actually harms the game.

### Gaps
- No source found describing exploit-fixes patched in M&B Bannerlord or Kenshi specifically.
- Skyrim page extraction did not name the exact transaction types that ignore price adjustments.
- No GDC/postmortem found for solo-dev anti-exploit practice; the best sources are wiki and practitioner blogs.

---

## Q3. How do business-ownership systems work (income, upkeep, staff) and what do they cost to build and balance?

### Takeaway
Owned businesses split into two designs: (a) passive "workshop" income tied to local supply (Bannerlord), cheap to build, and (b) active shop-keeping loops with pricing and customers (Recettear, Moonlighter), medium. The key balance levers are purchase cost, a fixed or input-limited output, a cap on number of owned businesses, and a risk that can strip ownership.

### Cited Findings

**Bannerlord workshops and caravans (best documented, early-access figures)**
- Workshop: about 13,000 gold to open; changing type costs 2,000; passive income shown in the Clan menu; number capped by clan rank (rank 5 example: 6); value reportedly rises to 25,000-30,000 within weeks so you can sell and rebuy; boosts from settlement buildings, kingdom policies and Trade perks; bandits can't destroy it but war with the owning kingdom (or former liege) removes ownership. — [Prima Games, Bannerlord workshops, caravans, companion parties](https://primagames.com/?p=313354) (written for early access)
- Type matching: grain -> beer (Brewery), grapes -> wine, olives -> oil, cotton -> velvet, flax -> linen, wool -> wool cloth, clay -> pottery, rawhide -> leather (Tannery), hardwood -> bows/arrows/shields, iron/hardwood -> weapons/tools (Smithy), silver -> jewelry. — [same](https://primagames.com/?p=313354)
- Caravan: 15,000 gold, led by a companion with guards, income unreliable, can be destroyed by bandits and armies, no auto-follow. — [same](https://primagames.com/?p=313354)
- Mount & Blade (original) workshop: a player-owned Productive Enterprise has fixed output regardless of town prosperity (e.g. 2 iron -> 2 tools); best sites are towns with cheap input but no local processing (Dhirim cheap grain/no breweries; Curaw cheap iron/no tool production); velvet weavery at Rivacheg up to about 1,300 denars/week. — [M&B Wiki, Trade](https://mountandblade.fandom.com/wiki/Trade)
- Original M&B guild caravans are quest-linked escorts (one master plus guards; failure drops relations 3); With Fire & Sword lets the player send a caravan with chosen goods (loads of 5/10/15/20) that is lost if all guards die. — [M&B Wiki Merchant Caravan](https://mountandblade.fandom.com/wiki/Merchant_Caravan)

**Shop-keeping loops**
- Recettear: customer archetypes with price tolerance, budget, active hours, taste for item categories (see table in Q1-J). — [Recettear Wiki](https://recettear.fandom.com/wiki/Girl)
- Moonlighter: discover ideal price by stepping up until "Expensive"; perks from happy customers; showcases and furniture give passive boosts; popularity calendar. — [Prima Games](https://primagames.com/tips/moonlighter-2-shop-guide-pricing-furniture-perks-explained)

**City-builder style income**
- Anno 1800: income comes from houses (not individuals) at intervals, upgrades raise it; no unemployment penalty so over-housing is cheap; need satisfaction gates growth; upfront material costs for colonies; small recurring fee for charter routes. — [PC Gamer](https://www.pcgamer.com/anno-1800-tips-guide/)
- Port Royale 4: trade licenses start at 10,000 gold and building permissions at 25,000, scaling with wealth and fame; warehouses accrue daily storage cost, administrator roughly doubles maintenance; raw-material businesses within 2 tiles of homes cut resident satisfaction 10%. — [SteamAH](https://steamah.com/port-royale-4-soup-to-nuts-the-economy-guide/)
- Patrician: captain and crew wages are explicit running costs; rank/election system ties wealth to political progression; buildings include public works, houses, industries. — [GOG thread](https://gog.com/forum/patrician_series/captain_trading_for_a_loss), [Wikipedia](https://en.wikipedia.org/wiki/The_Patrician_(video_game))

### Cataloged systems (est. cost, data, risks)
| System | Plain English | Games | Cost (est.) | Data | Risks |
|---|---|---|---|---|---|
| Passive workshop | Buy a building; each week it converts local inputs to goods or gold | Bannerlord/M&B | Cheap-medium | `owned_buildings[]`, recipe, weekly yield, cap by rank | Income too high vs trading; "solved" best site |
| Hired caravan | Pay NPC to haul your goods on a route | Bannerlord, Anno charter, M&B WF&S | Medium | route, guards, manifest, risk roll | Needs pathing, bandit encounters, UI to track |
| Player shop (active) | You set prices, serve customer types | Recettear, Moonlighter | Medium | customer table, price reaction, shelves | Needs UI and balance of price discovery |
| Land/rent/license | Pay to own or operate; scales with wealth | Port Royale 4 licenses/permissions | Cheap | cost curve vs wealth | Gate becomes irrelevant if money is abundant |
| Employees | Wages as running cost; staff set output | Patrician crews, Anno workers per building | Medium | `staff`, wage, skill | Needs wage upkeep sink to stay meaningful |
| Population needs | Residents buy via needs | Anno, Port Royale | Medium-expensive | tier needs | Many-goods balancing |

### Inferences
- Cheapest satisfying version for the test world: one "workshop" slot type (Bannerlord model) = recipe + input pulled from the town's stock + a weekly output sold into the same town stock. It then competes with the town and moves prices, tying the player to the market model for free.
- Add a cap (reputation/rank slots) and a way ownership can be lost (war, tax default, rival event) so it is not strictly a money printer; output should be fixed per week, not scaled by prosperity (M&B does this).
- Wages/rent as a recurring sink: with staff, upkeep should be a % of potential output (e.g. 30-50% to wages, 5-10% tax) so profit is positive but modest; the numbers are my suggestion, not sourced.
- Active shop (Recettear/Moonlighter) is a good fit for an anime town: customers with personalities double as NPC characters; a price-reaction scale (Cheap/Perfect/Expensive/Overpriced) is a tiny state machine.
- Taxes, tolls: not found in my sources for Bannerlord/M&B specifically (see gaps); EVE-style percentage fee on sales is the clean pattern to copy.

### Gaps
- No usable sources found for: Medieval Dynasty business/tax/village income mechanics; Kingdom Come haggling/vendor money (page fetched had none); Potion Craft shop pricing; Kenshi shop cash numbers; Anno upkeep figures.
- Multi-currency/kingdom exchange rates, barter-only economies, and smuggling mechanics (beyond Elite black-market legality and Skyrim fences) had no good sources in this pass; the one search returned only irrelevant pages. Suggested design (inference, unsourced): one internal "base value" unit; each kingdom coin has a fixed weight/metal ratio plus a small random walk; money changers take a spread; guards check contraband per town "legal list" like Elite governments.
- Player-to-NPC vs NPC-to-NPC trade: only partially covered (M&B Book Merchant arbitrage, Elite background simulation, DF caravans). No source on NPC-NPC trade implemented per-agent.
- Rent/land purchase mechanics other than Port Royale 4 licenses/permissions and Bannerlord workshop costs were not found.
- Data-structure examples (ledger/market) are not sourced beyond what is implied above; suggested minimal structures (inference): `Good{id,base,weight,tags}`, `Market{town,stock[good],equilibrium[good],prod[good],cons[good],price_mult[good]}`, `Ledger{day,actor,good,qty,unit_price,fee}` append-only, `Contract{origin,dest,good,qty,price,deadline}`.
