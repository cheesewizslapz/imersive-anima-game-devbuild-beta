# Growing settlements: research and decision sheet (world-build, Oct 13 2026, 3:30 pm)

Source: two helper reports Tyler asked for. One looked at how other games do it (web), one did a read-only audit of the v4.1 code. Nothing in the game was changed. Idea from `handoffs/2026-10-13-village-decisions-handoff.md` (Idea B).

## Bottom line
Doable, if each settlement is mostly **numbers** (people, food, wood, housing, tier) that tick once per in-game day, with real villagers shown only near the player. No shipped game simulates every villager everywhere: the ones that tried paid for it in CPU (Dwarf Fortress, Ultima Online, Victoria 3).

## Two things to settle before building
1. **The calendar.** Our clock follows the PC's real time of day. There is no day counter, no months and no saved world time. "4 in-game months" needs a game calendar first. Mount & Blade Bannerlord squashes a whole year into 12 weeks so players see change.
2. **Where people come from.** With real ageing, births alone can't grow a tribe two tiers in 4 months, because a pregnancy is 9 months. Growth needs newcomers joining (Banished's nomads), a squashed calendar, or both.

## What we already have (code audit)
| Ready to reuse | Partly reusable | Missing |
|---|---|---|
| **Saves:** stable IDs, version 4 with step-by-step upgrades, an empty `building` slot reserved | **Day/night:** real-time only | **World calendar** with saved time |
| **Waypoints:** "discovered" trigger | **City townsfolk schedules:** good job model, but scene nodes with no IDs | **Settlement records and villager records** as plain data |
| **Village layouts as data** (today's `villages.json` and builder) | **Gathering data:** yields, levels, regrow times (the code is wired to the player) | **Daily sim tick** that can catch up time you were away |
| **Item IDs, money and shops:** no buy-sell loop to farm | **Skills XP curve** | **Building and upgrade logic, plus more kit pieces** for higher tiers |
| **Crowd mover** (`herd_manager`): many villagers cheaply | **Background thread use:** only for loading maps | **Population, tier ladder, threats, village trade** |
| **Event line** for "village grew", "raid" and similar messages | | |

Risks in today's code:
- NPCs are scene objects, and far-away things freeze. The settlement sim must live in an always-loaded script as plain data, not in the map scenes.
- Only one region is loaded at a time.
- The gathering code is tied to the player, so reuse its data, not its code.

## Proven patterns from other games
- **Housing caps population:** Minecraft's rule, beds = population cap.
- **Tier-up = basic needs met + key buildings + a stock of materials:** Anno 1800 and Age of Empires II. It matches the 10-tier ladder almost exactly.
- **Houses upgrade one by one:** Manor Lords. Growth stays visible.
- **Near the player = full detail, far away = cheap numbers:** S.T.A.L.K.E.R. ("online" within about 150 m). Kingdom Come: Deliverance II ran about 2,400 NPCs at 60 frames per second using this kind of tiering.
- **A light "storyteller" to pace drama** (raids, harvests, plagues): RimWorld. But don't scale threats by wealth, or growing gets punished.
- **Pitfalls:**
  - Closed resource loops collapse when players hoard (Ultima Online).
  - Dead villagers bloat saves (RimWorld), so summarise them into history.
  - Results must be repeatable (same seed gives the same world) for testing and the friends server.

## Routes
| Route | What it is | Effort (estimate) | Performance risk | Locks in |
|---|---|---|---|---|
| **Cheap: "living numbers"** | 3–5 settlements as data records. One tick per in-game day. Growth from births plus newcomers, capped by housing. Tier rules in a table. Buildings swap to the next premade model on preset plots. Villagers near you are spawned from the numbers. | about 2–4 weeks | very low | almost nothing; upgrades cleanly |
| **Medium: named people near you, numbers far away** | Cheap route plus persistent named villagers (skills, needs, family). Their decision-making runs only within 100–200 m. Catch-up in daily steps. Background threads. | about 2–4 months | moderate (keeping the near and far versions in sync) | the villager data format |
| **Expensive: every villager a full agent everywhere** | Dwarf Fortress style across 8 km | 6–12+ months | high | the whole game's design and the server |

**Recommended:** start Cheap and grow into Medium.

The **first proof** has no art and no 3D:
- a calendar
- a settlement data store and save version 5
- a daily tick with catch-up
- food, housing and population rules
- a debug panel

Then run it fast-forward and check that a tribe reaches about tier 3 in 4 simulated months. Rough size: a few focused sessions.

## Cheap to prepare now, costly later
- Stable IDs for every settlement, person and building.
- A save version number, with an upgrade step for each change.
- A world seed, with its own random stream per settlement.
- Sim data kept out of scene objects.
- The daily tick as the only clock.
- The tier ladder as a data table.
- A history log that summarises old events.
- A sim debug panel.

## Decision for Tyler
Now, tonight or tomorrow? This touches the clock and the save format, both shared by the whole game, so it should be its own focused session with its plan agreed first. It shouldn't be squeezed in between other jobs.

Sources (from the research helper): Dwarf Fortress Wiki (World generation, Lag); Game Developer (Dwarf Fortress in 2013; Inside the AI of S.T.A.L.K.E.R.; How Townscaper Works); RimWorld Wiki (AI Storytellers); TaleWorlds Bannerlord Dev Blog 12; TechRaptor (Bannerlord economy); Kenshi Wiki (World States); Wikipedia (Banished; Utility system); Minecraft Wiki (Village); GGRecon (Manor Lords burgage plots); Anno 1800 Wiki (Population); ageofempires.com (Advancing, AoE2); Victoria 3 Wiki (Pops) and Dev Diary 142; Raph Koster (UO ecology); GDC 2026 (Kingdom Come: Deliverance NPCs); Orkin, GDC 2006 (F.E.A.R. AI); SIGGRAPH (Parish & Müller; Lechner et al.); Godot docs (WorkerThreadPool, thread-safe APIs, saving games); Godot Forum (GDScript vs C# performance).

Neutrality scan: no trading/past-project wording found.
