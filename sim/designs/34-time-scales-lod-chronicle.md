# 34. Time-scale layering, level of detail (LOD), and the chronicle

## 1. What it is
The sim must run hours inside a day (people splitting their day, a grass fire racing), days (people choosing what to do), years (floods, births), centuries (rivers moving, dead ice melting, forests spreading) and millennia (climate) in one world, on one machine, for about 12,000 years on a 220 km map. This design runs every rule at the coarsest timing that still gives the same answer, keeps full day-by-day detail only for bands chosen by world-state rules, and steps the other bands with band-level summaries that call the SAME rule functions on grouped inputs. Every person always exists as a record. The world writes its own history as compact event records that can be read back as a story.

## 2. Why it matters to the sim
- Measured cost today: about 130 microseconds per person per day plus 2.7 ms per day of regrowth on 262,144 cells. A 12,000-year run is 4.38 million days. One 40-person band at full detail for that long is about 6.3 hours of CPU; 2,000 people is about 13 days (ESTIMATE). Full detail everywhere is not possible.
- Tyler's climate decision (F5) and the ice-wind switch mean at least two, and up to four, runs per seed. That doubles or quadruples every cost below, so the budget matters more, not less.
- Without a plan, the only ways out are a smaller map, a shorter run or hidden shortcuts that change outcomes. Each breaks a ground rule.

## 3. Mechanism

**3.1 Clock layers (all driven by one day counter).**
| Layer | Tick | What runs | Detail rule |
|---|---|---|---|
| Within day | event sub-steps | only fast processes that cross many cells in hours: grass fire spread (2 to 6 km/h head fire, crossing a 128 m cell in about 1.3 to 4 minutes); the hours budget split of full-detail people (decision B1) | only while a fire burns; only full-detail bands |
| Day | 1 day | one regional weather draw (decision B2; systems cross the map in 3 to 4.5 h, so one draw per day plus a travel-time offset is enough); full-detail people: task choice, foraging, eating, talking, travel | weather everywhere; people only in full-detail bands |
| Season | 91 days (ESTIMATE: 365 / 4 rounded down) | far bands: grouped budget step; animal groups move (decision E1); outside populations at the open map edge send travellers, goods and germs (decision A5) | all far bands; edge populations |
| Month | 1 month | climate driver row in monthly mode (item 33) | everywhere |
| Year | 365 days | floods and lakes (item 31), dead-ice melt-out (item 31), births and ageing bookkeeping, band summaries to chronicle | everywhere |
| Decade | 10 years | river bends (31), valley-floor fill (31), vegetation re-zone (33), soil and peat, trail decay (32) | everywhere |
| Century | 100 years | chronicle compaction; ancestor pruning (3.8) | everywhere |
| Millennium | none | long trends are just the climate table | none |
Rare scheduled things (a scout returning, a pregnancy ending, a cache spoiling) go in one event queue (a heap ordered by day and hour).

**3.2 Land: lazy, exact catch-up (the big saving).** Plant food regrows toward its cap by a fixed fraction per day. Over many days with known daily rates this has an exact closed form: stock now = cap - (cap - stock then) x product of (1 - g) over the days between. Keep one shared table of running log-products per day, and per cell only "last day brought up to date". Identical to daily stepping (checked to 2e-16) at a cost that scales with touched cells, not map size. The same trick now covers two more fields:
- **Ice on water (item 32):** h = alpha x sqrt(AFDD). Keep one shared series of accumulated freezing degree-days per day (the weather is regional); a water cell needs only its alpha and freeze-up day. Exact, no per-cell daily work.
- **Climate per cell (item 33):** regional offset plus a per-cell lapse correction, evaluated only when read.

**3.3 People: one roster, two engines (decided: F4).**
- **Every person always exists as a record** (decision A8): name, sex, birth day, mother id, real father and believed father ids (D5), band, skills, knowledge, top relationships, health, fat store, hours-split habits. A few KB each; thousands alive. CPU is the limit, not memory.
- **Full-detail engine:** each person splits the day's hours by the learned habits (B1) and acts on cells.
- **Band-summary engine (far bands):** once per season, task shares come from the SAME choice function for each member on the band's state; the season's food, water, wood and hazards come from the SAME yield and cost functions on the lazily updated cells of the band's catchment; results are written back to each person (kcal and fat store, skill gain by time share, injury, sickness, death, birth drawn per person from the SAME hazard functions; relationship changes by expected meeting counts).
- **Switching** is a change of engine; nobody is created or destroyed.
- **Rule (F4):** the engines give the same distributions, not identical results. Twin-run checks decide. If a check fails, fix the summary engine; never tune the full one to match.

**3.4 Who gets full detail (decided: world rules, A8).** The detail policy is a deterministic rule of world state only: a band is in full detail while it is in contact with another band or an edge traveller, on a scout or move, in a crisis (starving, sick, raided, fire nearby), in its first years at a new site, or on a fixed rota. The viewer never changes it, so watching never changes history.

**3.5 Zooming in and "watch closely" (decided: A8).** Tyler must be able to fly anywhere and get right in with any band.
- **Zoom into a summary band:** show its people as they are (every record exists), with their current state, kin and memories. Nothing is simulated for the view.
- **Watch closely (optional replay):** the band's state is saved at checkpoints (each season step already produces one). A replay runs that band in the full-detail engine from the last checkpoint, with the same per-entity random streams, in a separate side branch. Nothing from the replay is written back to the main history.
- **Honest label:** the replay is "a possible close-up consistent with the record", not the record itself. Because the engines match in distribution only, the replay can show a different hunt day or even a different death than the summary history. The viewer must say so on screen.

**3.6 Random numbers that survive switching.** Each band, person and cell-process draws from its own stream keyed by (master seed, entity id, day). The climate version and ice-wind switch get their own named streams (item 33), so runs A and B share every non-climate draw and differ only through climate. Today `sim.py` uses one shared `random.Random(seed)`, so any change reshuffles everything after it.

**3.7 Space: three grids, one set of units (decided: 128 m, A1).**
| Grid | Use | Size for 220 km |
|---|---|---|
| Base land grid | height, water, rock, glacial forms, climate, stocks | 128 m: 1,719 x 1,719 = 2.95 M cells |
| Coarse region grid | far-band catchments, far-band travel fields, map summaries | 1 km: 220 x 220 = 48,400 cells |
| Objects in metres | camps, huts, stores, deposits, river centrelines (A6), spillways, people | no grid |
Rivers as vector lines and settlements as objects mean the base grid need not be finer. The viewer can draw finer seeded detail for looks only. Known cost of 128 m: a 1 km spillway is 8 cells wide, so wall steepness is smoothed (items 30, 32).

**3.8 The chronicle.** Every event is one fixed 32-byte binary record: `day (int32), kind (uint16), importance (uint8), flags (uint8), band (uint32), actor1, actor2, actor3 (uint32), place (uint32 cell index), value (float32), cause (uint32 id of the event that led to it)`. Text is made on demand from a template per kind. Causes link events into chains, so the viewer can answer "why".
- **Importance** comes from rules on the event itself (first discovery, death of a well-connected person, split, extinction, first contact, a flood that destroyed stores, a lost fire-making skill). Routine events are low.
- **Dated climate markers** (Younger Dryas end, 8.2 ka shift, item 33) and land markers (last dead ice gone, an oxbow cut) are chronicle events too, so the story shows the world changing.
- **Notable people** are promoted when they appear in high-importance events; they keep their full record forever (F6).
- **Compaction each century:** low-importance events older than 100 years fold into one yearly summary row per band (64 bytes). High-importance events are kept.
- **Ancestors (decided: F6):** dead ordinary people older than about 4 generations have their records trimmed, but their kin links (mother, real father, believed father ids) are kept, so family trees stay whole. Each person's inbreeding value (item 17) is computed at birth and stored.

## 4. Plugs into
- **L1 Clock:** layer table, event queue, cal BP calendar (item 33).
- **L2/L3:** lazy cells, lazy ice, decade re-zone, yearly dead-ice list, coarse grid.
- **L4 to L7:** both engines call the same rule functions; per-entity random streams.
- **L9:** events are queue entries; the climate table drives markers.
- **L10 Viewer:** reads the chronicle, zooms, runs labelled replays; never changes detail.
- **Items 18, 30 to 33:** fire sub-steps; slow ticks; lazy ice and climate. **Item 32:** travel fields cached per camp site and season; coarse grid for far bands.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Current regrowth cost, 262,144 cells | 2.72 ms per day | SOURCED (measured here) | `world_big.World(7).regrow`, 20 runs |
| Current world build, 262,144 cells | 4.1 s | SOURCED (measured here) | `world_big.World(7)` |
| Current sim, 6 bands, 120 days | 10.3 ms per day; 177 microseconds per person-day incl. regrowth | SOURCED (measured here) | `Sim(seed=7, cfg=dict(bands=6))` |
| People-only cost | about 130 microseconds per person-day | ESTIMATE | (10.3 - 2.7) ms / 58 people |
| Synthetic regrowth, eager | 5.8 ms (262 k), 26.5 ms (1.05 M), 76 ms (3.1 M), 329 ms (11.8 M) per day | SOURCED (measured here) | scratchpad bench.py |
| Eager regrowth at 128 m, real code | about 31 ms per day; about 11 s per year; about 37 h per 12,000 years | ESTIMATE | 2.72 ms x 11.3 (2.95 M / 262,144); x 365; x 12,000 |
| Lazy catch-up of 15,000 touched cells | 13.8 ms per day; exact to 2e-16 | SOURCED (measured here) | scratchpad bench2.py |
| Base grid at 128 m | 1,719 x 1,719 = 2.95 M cells | ESTIMATE | 220,000 / 128 |
| Memory per cell (23 B static + 38 B dynamic) | about 180 MB at 128 m | ESTIMATE | bench2.py field list x 2.95 M |
| Daily foraging radius | 5.75 km = 45 cells at 128 m | ESTIMATE | physics.py (Kelly 2013) / 128 m |
| Weather system speed across the region | 1,200 to 1,650 km/day; crosses 220 km in 3 to 4.5 h | SOURCED (computed from ECCC hourly pressure) | R5 2.10 |
| Grass fire head speed | about 2 to 6 km/h at 20 km/h wind, fully cured | SOURCED (models) | Cheney et al. 1998 via CSIRO; Canadian FBP O-1 (R9) |
| Time for a head fire to cross a 128 m cell | about 1.3 to 4 minutes | ESTIMATE | 0.128 km / 6 and / 2 km/h (R9) |
| One 40-person band, full detail, 12,000 years | about 6.3 h CPU | ESTIMATE | 40 x 130 microseconds x 4.38 M days |
| Runs per seed under F5 and the ice-wind switch | 2 to 4 | ESTIMATE | 2 climate versions x (1 or 2) ice-wind settings |
| Crusader Kings 3 | daily updates for the player, monthly for AI: about 1/30 the cost | SOURCED | [CK3 dev diary 36](https://admin-forum.paradoxplaza.com/forum/developer-diary/ck3-dev-diary-36-gotta-go-fast.1408620/page-6) |
| Dwarf Fortress | populations as numbers; only historical figures tracked in full | SOURCED | [DF wiki: Historical figure](https://dwarffortresswiki.org/index.php/Historical_figure) |
| RimWorld | off-map pawns kept or garbage-collected; long saves bloat | SOURCED (weak, mod page) | [Better GC mod](https://top-mods.com/mods/rimworld/other/15411-better-gc-mothballed-and-world-pawns.html) |
| Simulation LOD for virtual humans | full detail 5 to 10% CPU vs 0.1 to 0.5% one level down | SOURCED | [Šerý, Brom et al., IVA 2007](https://artemis.ms.mff.cuni.cz/main/papers/IVE_IVA07.pdf) |
| Chronicle record | 32 bytes per event; 64 bytes per band-year summary | ASSUMPTION | format choice |
| Events per band-year | about 20 | ESTIMATE | 41 events in 120 days for 6 bands (crash-phase run) |
| Chronicle size, 50 bands, 12,000 years | about 380 MB uncompacted; about 77 MB compacted | ESTIMATE | 50 x 12,000 x 20 x 32 B; 50 x 12,000 x (2 x 32 + 64) B |
| Ancestor trim depth | about 4 generations, kin links kept | Decided (F6); depth ASSUMPTION | enough for first-cousin checks; item 17 to confirm |
| Checkpoint for replay | one per band per season step | ASSUMPTION | format choice; size about band size x a few KB |

## 6. Cost and performance
**Budget (ESTIMATES, to be measured once built):**
- Land: lazy regrowth and ice; monthly climate a few ms per month; decade re-zone about 0.12 s x 1,200; yearly dead-ice and flood ticks on sparse lists. Minutes per 12,000 years.
- Weather: one regional draw per day, negligible. Fire sub-steps only while fires burn.
- Far bands: if one season step costs about 1 ms per band (ASSUMPTION: target), 50 bands x 4 x 12,000 years is about 40 minutes.
- Full-detail bands: about 5.2 ms per 40-person band-day; 1 band on average costs about 6.3 h per 12,000 years, 3 bands about 19 h. A headless fast mode sets the rota to zero.
- Multiply all of the above by 2 to 4 runs per seed (F5 and ice wind).
- Replays: cost only when Tyler asks; one season of one band is about 91 x 5.2 ms, under 0.5 s (ESTIMATE).
**Choices that lock us in:**
1. Base cell size 128 m (decided).
2. Rivers and settlements as metre-based objects (decided for rivers, A6).
3. Per-entity random streams keyed by id and day, with named climate streams.
4. Detail policy by world state (decided, A8); replays never write back.
5. Lazy cells, lazy ice: every rule that reads a stock goes through one accessor.
6. Chronicle binary format and event kinds table (append-only).
7. Season length 91 days for far-band steps.
8. Calendar in cal BP with the radiocarbon table (item 33).

## 7. Test / yardsticks
- **Twin-run test (F4):** same seed twice for 200 years, all full detail vs far bands in summary. Compare per band: population, births, deaths by cause, kcal balance, discoveries, splits. Pass rule set before running (for example the summary run inside the spread of 20 full-detail runs with different noise). If it fails, fix the summary engine.
- **Lazy exactness:** for 1,000 random cells, lazy regrowth and lazy ice equal daily-stepped values to float precision after 10 years.
- **Determinism:** same seed, same climate version and switch, same policy give byte-identical chronicles. Zooming and replays must not change any byte of the main history.
- **Climate isolation:** runs A and B on one seed should match exactly until the first climate-dependent draw differs (checks the named streams).
- **Speed:** full 12,000-year headless run, CPU and peak memory per 1,000 years.
- **Chronicle:** every high-importance event explained by its cause chain.

## 8. Open problems for the owner
1. **Replays can disagree with the record.** A close-up replay of a summary band is a valid possible history, not the one recorded. Decide how the viewer shows that (a clear label is the minimum).
2. **2 to 4 runs per seed** multiply CPU. Decide whether every seed runs all climate versions, or a few seeds run all versions as a comparison set.
3. **Shared random stream in `sim.py`** must be replaced by per-entity streams before any saved run matters (a rewrite of every random call).
4. **Measured setup hang:** `Sim(seed=7)` with 10 bands did not finish setup in about 13 minutes; `_seed_bands` (sim.py line 203) has no attempt limit. Likely cause, not proven.
5. **Event rates and the 1 ms far-band step are targets, not measurements.** The timing run is from a crash phase.

**Decided (moved out of open problems):** cell size 128 m (A1); 220 km map now (A2); detail by world-state rules, with zoom and an optional replay that never changes the main history (A8); two engines with twin-run checks, fix the summary engine and never tune the full one (F4); keep notables forever, trim ordinary ancestors after about 4 generations and keep kin links (F6); real daily weather (B2) and an hours budget per day (B1) placed in the clock table; open map edge populations on the season tick (A5).

**Changed in research pass 2**
- Clock table gains a within-day sub-step for fire (2 to 6 km/h head fire, 1.3 to 4 min per cell) and the hours budget; a monthly climate row; dead-ice and valley-fill ticks.
- Daily weather is one regional draw per day, because systems cross the map in 3 to 4.5 h.
- Lazy exact trick extended to river and lake ice (alpha x sqrt(AFDD)) and to per-cell climate.
- Cost rows recomputed for 128 m (eager regrowth about 31 ms per day); runs per seed noted (2 to 4).
- Replay ("watch closely") design added with its honesty label; ancestor pruning keeps kin links.

**Build spec for S2**
- *Inputs:* master seed; map 220 km; cell 128 m; coarse grid 1 km; start 12,000 cal BP; `climate_version`; `ice_wind`.
- *S2 must provide:* the 1,719 x 1,719 base grid and the 220 x 220 coarse grid with a fixed merge rule (coarse cell value = mean of its about 7.8 x 7.8 base cells for stocks, ASSUMPTION; the travel-field merge method is chosen once and tested, item 32); every stock behind one accessor that supports lazy catch-up; a shared per-day log-product table (regrowth) and a shared per-day AFDD series (ice); named random sub-streams ("layers", "till", "glacial_lakes", "spillways", "dead_ice", "dunes", "climate_A", "climate_B", "ice_wind", "weather"); the cal BP calendar.
- *Ticks S2 wires (land only):* month (climate row), year (lakes, floods, dead-ice melt-out), decade (meanders, valley fill, re-zone). People ticks come later (S4).
- *S2 checks:* lazy vs eager regrowth and ice equal to float precision on 1,000 cells over 10 years; world build time and memory at 2.95 M cells recorded; same seed gives a byte-identical land build.
