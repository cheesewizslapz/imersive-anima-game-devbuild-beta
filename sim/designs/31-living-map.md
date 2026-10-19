# 31. A living map (rivers that move, floods, shifting lake shores, melting dead ice)

## 1. What it is
The land layer stops being frozen after world build. Rivers slowly eat into the outside of their bends and drop sand on the inside, so loops creep across the valley and now and then cut through and leave an oxbow lake. Each year the spring flood is sized by that year's snow and rain. Closed-basin lakes rise in wet runs of years and shrink in dry ones. New for the ice-age start: the map begins as freshly deglaciated ground, so buried dead ice keeps melting for up to about 3,000 years and the ground sinks into new kettle ponds, small streams wander on the floors of huge meltwater valleys far too big for them, and valley floors slowly fill with river sediment.

## 2. Why it matters to the sim
- Floodplains are the richest ground (clay, fish, silt, willow, game at water). If they never flood, people can camp and store there with no risk, which is false.
- A river that moves erases fords, weirs and camp sites people remember. Spatial memory (item 25) and knowledge loss (item 29) need the land to change under them.
- The first 3,000 years after the ice are the period of fastest land change: kettle ponds appear, spillway floors turn to marsh and lakes, drained lake floors dry and crack. A map frozen at 12 ka would hand people a stable landscape that did not exist.
- Without this layer the same few riverbank cells stay best forever, and settlement patterns lock in for reasons that are artefacts of a static map.

## 3. Mechanism
All changes run on slow ticks. People never wait on them.

**3.1 River reaches (decided: rivers are exact lines, decision A6).** After the glacial steps of item 30, flow routing cuts the network into reaches. Each reach stores: its centreline as points in metres (not cells), mean yearly flow, bankfull width and depth, bankfull flow, a bend list with curvature, and a bed-raising counter (kept for later, see 3.6). Small creeks below a size threshold stay as plain cells and do not migrate.

**3.2 Underfit streams in spillways (no special rule).** A spillway is a trench 1 to 4 km wide cut by a glacial lake's outflow that no longer exists (item 30). At the start, the stream on its floor is sized only by its own catchment's runoff through the same width and depth rules as any reach (3.3). So it comes out far smaller than the valley: an underfit stream. Low spots on the near-flat floor become lakes and marsh through the normal depression filler. This is what the real spillways show today (underfit streams, marshes and lakes on the floor).

**3.3 Bankfull size from the river's own floods (self-consistent, no dial).** During a climate spin-up (item 33), each reach's yearly peak flow is recorded. Bankfull flow is the flow reached or beaten on average every 1.5 years in that record. Width and depth scale with flow by Leopold and Maddock exponents.

**3.4 Yearly tick: the spring flood.**
1. From the year's snowpack and spring rain (item 33), each reach gets a peak flow (the snow-to-peak rule is open, 8.1).
2. If peak flow beats bankfull, the stage over bankfull is depth x ((peak / bankfull) ^ 0.40 - 1).
3. Flooded cells: those whose height above nearest drainage (HAND, a per-cell lookup) is below that stage.
4. Effects: silt and clay laid down (refresh clay deposits, item 30; fertility pulse); standing plant food lost that season; stores, huts and fields damaged; anyone camped there faces item 32's wading rules. A band whose camp flooded gets a memory "flood here". No rule says "avoid floodplains".
5. River ice: the flood comes after break-up. Real break-up on Saskatchewan rivers is about 12 to 21 April (item 32 grows and melts ice from daily temperature); these dates are a check.

**3.5 Yearly tick: lakes and drained floors.** Every closed basin keeps a level-to-area-to-volume table built once. Each year: volume change = runoff in + rain on the lake - evaporation. When a lake spills it becomes an outlet lake capped at its rim. When a salty basin shrinks, the exposed bed becomes a salt crust deposit (item 30, sulphate by default). Drained glacial-lake floors (item 30) are not lakes: they are flat clay plains whose many shallow hollows fill and dry each year through the same basin rule.

**3.6 Yearly tick: dead ice melts out (new).** Item 30 gives each dead-ice cell a buried ice thickness and an `ice_out_year`. Each year, cells whose year has come lose their ice: the ground height drops by the ice thickness, the depression filler re-runs locally, and a new kettle pond or wetland appears. Its water comes from the normal basin rule. All buried ice is gone by about 9 ka (Bluemle, North Dakota stand-in). Kettles then fill slowly with peat (about 1 mm a year) and mud. This is the main source of new lakes in the first millennia.

**3.7 Decade tick: meander migration and cutoff.**
1. Outward migration per bend in m/yr = 0.057 x width ^ 0.75 for plant-held banks, or 0.20 x width ^ 0.71 for bare banks (Greenberg and Ganti 2024). Bank plants come from L3. Fresh deglaciated banks start bare until L3 vegetation arrives.
2. Each bend apex moves outward by 10 years of that rate; the centreline is smoothed and re-rasterised only where it crosses into a new cell.
3. Cutoff when two parts of the centreline come closer than about one channel width; the old loop becomes an oxbow lake.

**3.8 Decade tick: valley-floor filling.** Valley floors and spillway floors rise by alluvium. One sourced rate exists: the North Saskatchewan River alluvium has built up at 2.4 mm per year since about 11,000 years ago. Apply it to big trunk valley floors only (where the source measured it), about 0.24 m per century. Smaller valleys: rate not sourced.

**3.9 Avulsion (whole-course jumps): OFF (decision E4).** An avulsion needs the river BED to build up about one channel depth above the floodplain beside it. The 2.4 mm/yr value measures valley-floor fill, not bed rise relative to the floodplain, so it does not unlock avulsion. The code path and counter stay, switched off, until a bed sediment source is read. Bends still migrate.

**3.10 Glacial lake drainings and Lake Agassiz (history, not live events).** At 52 N with the ice 400 to 700 km north, the ice-dammed lakes on the map have already drained before the start (item 30 places their floors and spillways). No outburst floods run on the map during play. One exception, only if Tyler places the map at the Manitoba border (item 30, open problem 2): the western shore of Lake Agassiz on the east edge. Agassiz was present there through about 12 to 9 ka; its level fell in at least 18 sudden drops of 8 to 110 m; it fell abruptly about 12.9 cal ka and left its floor exposed for over 1,000 years; the final combined Agassiz-Ojibway lake (841,000 km2) drained about 8.4 to 8.5 cal ka. With that option on, the shore is a lake whose level follows dated drops; only the 12.9 and 8.4 to 8.5 cal ka dates are sourced, so the others would be seeded within the sourced count and size range (ASSUMPTION).

**3.11 After any change.** Re-derive only in a window around changed cells: water fraction, distance to water, zone, fish capacity, travel-cost field (item 32). Mark changed fords and sites "stale" so remembered places can turn out wrong.

## 4. Plugs into
- **L2 Land:** reads height, flow, slope; writes centrelines, water cells, lake levels, wet ground, clay and salt deposits, ground lowering from dead ice.
- **Item 30:** spillways, lake floors, dead-ice fields and their melt years are its outputs; this item makes them change.
- **Item 33:** yearly snow and rain; daily temperature for ice.
- **L3:** flood losses, fertility pulse, new kettle and oxbow ponds, bank plants.
- **L5 / item 25:** "flood here" memories; remembered places that no longer exist.
- **L8:** damage to stores, huts, fields. **L9:** floods as caused events.
- **Item 32:** river width, depth and speed for crossings; kettle ponds and marsh as obstacles.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Meander migration, vegetated banks | 0.057 x B^0.75 m/yr (B = width, m) | SOURCED | Greenberg and Ganti 2024, EPSL 634:118674, [NSF PAR](https://par.nsf.gov/servlets/purl/10503961) |
| Meander migration, bare banks | 0.20 x B^0.71 m/yr; vegetated about 4 times slower | SOURCED | same |
| Range across 139 rivers | 0.0037 to 0.31 widths/yr; 0.21 to 53.5 m/yr | SOURCED | same |
| 30 m river, vegetated | about 0.73 m/yr | ESTIMATE | 0.057 x 30^0.75 |
| Years to cross one 128 m cell at that rate | about 175 years | ESTIMATE | 128 / 0.73 |
| Sacramento check | 5.5 m/yr, width 250 m | SOURCED | [Larsen 2007](https://humanecology.ucdavis.edu/sites/g/files/dgvnsk161/files/inline-files/31%20Predicting%20Modes%20and%20Magnitude%20of%20River%20Channel%20Migration%20and%20Chute%20Cutoff.pdf) |
| Bankfull flood recurrence | median 1.5 yr (1.0 to 4.4), 41 sites | SOURCED | [USGS western Montana](https://www.usgs.gov/publications/determination-channel-morphology-characteristics-bankfull-discharge-and-various-design) |
| Hydraulic geometry exponents | at-a-station width 0.26, depth 0.40, velocity 0.34; downstream width 0.5, depth 0.4 | SOURCED | [Leopold and Maddock 1953](https://www.arlis.org/docs/vol1/AK_Heritage/USGS/ProfPaper/2/ProfPaper-252.pdf) |
| Flood stage above bankfull | depth x ((peak / bankfull)^0.40 - 1) | ESTIMATE | depth exponent 0.40 |
| Spillways today | underfit streams, marshes, lakes on the floor; out of equilibrium, filling with sediment | SOURCED | Christiansen 1977, [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Spillways-in-the-Prairies-0004-002.pdf) (via R4) |
| Spillway size | 1 to 4 km wide, 25 to 150 m deep; Qu'Appelle 400 km, 2.5 km, 160 m | SOURCED | Kehew and Lord [SERC](https://serc.carleton.edu/vignettes/collection/36631.html); Christiansen 1977 (via R4) |
| Valley alluvium build-up, North Saskatchewan River | 2.4 mm/yr since about 11,000 BP (radiocarbon on wood) | SOURCED | Christiansen and Schmid 2005, [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Geology-of-Southern-Saskatchewan.pdf) (via R4) |
| Same per century | 0.24 m | ESTIMATE | 2.4 mm x 100 |
| Qu'Appelle valley fill today | alluvium up to 90 m | SOURCED | Christiansen 1977 (via R4) |
| Dead ice duration | buried ice until about 9,000 BP, about 3,000 years after active ice; thin-debris areas ice-free by 12,000 | SOURCED (stand-in: ND Missouri Coteau) | Bluemle, [NDGS buried glaciers](https://www.dmr.nd.gov/dmr/buried-glaciers) (via R4) |
| Life on dead ice | spruce, tamarack, birch, poplar, aquatic mosses by about 10,000; fish and clams in the lakes | SOURCED (stand-in) | same |
| Kettle depth and density; melt rate within a cell | not set | ASSUMPTION | gap: no size or rate sourced |
| Lake Agassiz drops | at least 18 sudden drops of 8 to 110 m; outbursts 1,600 to 9,500 km3 | SOURCED (abstract) | Teller and Leverington 2003, [GSA](https://gsa.confex.com/gsa/inqu/webprogram/Paper55084.html) (via R4) |
| Agassiz Younger Dryas low stage | fell about 12.9 cal ka; floor exposed over 1,000 years | SOURCED (abstract) | Teller 2013, [Quaternary Research](https://www.cambridge.org/core/journals/quaternary-research/article/lake-agassiz-during-the-younger-dryas/BE52C4E3891001ED29377309E85E7BD6) (via R4) |
| Agassiz final drainage | combined lake 841,000 km2, 163,000 km3; about 8.4 to 8.5 cal ka | SOURCED (abstract) | Leverington et al. 2002 (via R4) |
| Lake Regina | under 1,000 years; one catastrophic drainage | SOURCED (secondary) | Dale, [esask](https://esask.uregina.ca/entry/proglacial_lakes.html) (via R4) |
| River ice-affected season (natural rivers) | South Saskatchewan at Saskatoon 1911 to 1960: Nov 9 to Apr 12; North Saskatchewan at Prince Albert: Nov 6 to Apr 19-21; Carrot River: Nov 5 to Apr 21 | SOURCED (computed from gauge flags) | ECCC hydrometric API, R5 section 2.8 |
| Avulsions, Cumberland Marshes | about every 200 to 1,300 years since about 5,400 BP | SOURCED | [Morozova and Smith](https://www.searchanddiscovery.com/abstracts/html/2000/annual/abstracts/0458.htm) |
| Cumberland Lake infill | over 6 m to under 1.5 m since the 1870s (about 3 cm/yr, ESTIMATE) | SOURCED (secondary) | [Saskatchewan River Delta](https://en.wikipedia.org/wiki/Saskatchewan_River_Delta) |
| Closed-lake swing (Devils Lake) | +4.6 m in 3 years; 11.4 m record range | SOURCED | [USGS FS-189-96](https://pubs.usgs.gov/publication/fs18996) |
| Peat growth | about 1 mm/yr | SOURCED (Project doc) | research/2026-10-14-sim-ecosystem-by-terrain.md |
| Snowpack, Saskatoon | mean season deepest 21.5 cm (8 to 56); max snow water equivalent about 62 mm (St. Denis) | SOURCED | R5 2.9 (ECCC); Bam et al. 2019 (via R9) |
| Cutoff distance | about one channel width | ASSUMPTION | no trigger distance sourced |
| Snow-and-rain-to-peak-flow rule | not set | ASSUMPTION | gap: needs a degree-day melt source |
| Bed rise above floodplain (for avulsion) | not set | ASSUMPTION | gap; avulsion OFF |

## 6. Cost and performance
- Yearly flood and lake ticks touch reaches and basins, not cells: a few thousand reaches and a few hundred basins (ASSUMPTION: count not measured), well under 10 ms a year (ESTIMATE from item 34 benchmarks).
- Dead-ice melt-out: a sorted list of cells by `ice_out_year`; each year pops only the cells due, then a local depression fill in a small window. Over the 3,000 melt years this is cheap (ESTIMATE: sparse).
- Flood extent as a raster only where people or the viewer are; elsewhere store "reach flooded to stage X".
- Decade planform tick: a few bend points per reach; the local re-derive in a window is the main cost. A 30 x 30 km window at 128 m is about 55,000 cells (ESTIMATE: 234^2), a few tens of ms.
- **Lock-ins:** (1) rivers as vector centrelines in metres (decided, A6); pure cells cannot show migration slower than one 128 m cell per 175 years. (2) HAND, basin tables and depression filling must be rebuildable in a window. (3) Dead-ice lowering changes heights after build, so every height-derived field must be windowed too.

## 7. Test / yardsticks
- Migration per reach after 1,000 years within the 139-river spread (0.0037 to 0.31 widths/yr).
- Streams on spillway floors should be far narrower than the floor (underfit), with lakes and marsh on the floor. Report the width ratio; no target.
- New kettle ponds should appear mostly in the first 3,000 years and none after about 9 ka.
- Big valley floors should rise by about 0.24 m per century (code check, since the rate is an input).
- Flood frequency is NOT a world check: bankfull is defined as the 1.5-year flood, so it is a code check only (steady climate must match the spin-up record).
- Break-up before the spring flood, and break-up dates near mid-April in a modern-climate run (check).
- Closed lakes swing by metres over decades. Bands that lose stores to floods should, over generations, camp or store higher. Count it; do not force it.

## 8. Open problems for the owner
1. **The snowmelt rule.** Turning snowpack and spring rain into peak flow needs a degree-day melt factor. Not researched.
2. **Avulsion stays off** (E4) until a bed sediment source is read. The one valley-fill rate found does not measure it.
3. **The prototype's rivers are too small.** Maximum discharge 1.94 m3/s in `world_big.py`; at 220 km with real runoff the trunk river will be far larger. Runoff per km2 for the region is not yet sourced; `3 x sqrt(Q)` width is untagged and should be replaced by the sourced exponents.
4. **Dead-ice sizes are gaps:** share of the map, ice thickness, kettle depth and spacing. The dates are sourced from a North Dakota stand-in only.
5. **Agassiz option** depends on the longitude choice (item 30, open problem 2).
6. **Conflict with item 33:** flood sizes need monthly or daily temperature and snow, which the current sim does not hold. Item 33's build spec now supplies them.

**Decided (moved out of open problems):** rivers as exact vector lines that move (A6); avulsion off until sediment numbers are sourced, bends still migrate (E4); no live ice, ice-dammed lakes already drained at the start (A3 revised); 128 m cells (A1).

**Changed in research pass 2**
- Cell-crossing time recomputed for 128 m (175 years for a 30 m river).
- New 3.2 underfit streams in spillways (emerges from normal rules), 3.6 dead-ice melt-out and kettle ponds, 3.8 valley-floor filling at 2.4 mm/yr, 3.10 Lake Agassiz and glacial lake drainings as pre-start history.
- Bed aggradation row: one sourced valley-fill rate added, but avulsion still OFF because it measures the wrong thing.
- River ice dates and snowpack added as checks.

**Build spec for S2**
- *Inputs:* item 30 outputs (heights after glacial carving, `glacial_form`, `dead_ice_m`, `ice_out_year`, spillway and glacial lake lists); item 33 spin-up climate (yearly peak flows need its snow and rain); 128 m grid.
- *Build steps:* depression fill; flow routing; cut reaches; store centrelines in metres; bankfull from a climate spin-up (1.5-year flood); width and depth by Leopold and Maddock (at-a-station 0.26 / 0.40 / 0.34; downstream 0.5 / 0.4); HAND per reach; basin level-area-volume tables for every closed basin including drained lake floors and spillway floor hollows.
- *Rules to wire (can stay switched off in S2 itself):* yearly flood stage depth x ((peak / bankfull)^0.40 - 1); yearly lake balance; yearly dead-ice melt-out lowering ground by `dead_ice_m` and refilling locally; decade migration 0.057 x B^0.75 (vegetated) or 0.20 x B^0.71 (bare); cutoff at one width; trunk valley floor +2.4 mm/yr; avulsion OFF; Agassiz shore only if `east_edge_agassiz` is on.
- *Stays ASSUMPTION or gap:* snow-to-peak rule, runoff per km2, cutoff distance, kettle sizes, Agassiz drop dates other than 12.9 and 8.4 to 8.5 cal ka.
- *S2 checks:* no river wider than its valley; streams in spillways underfit; no lake above its rim; all dead ice gone by about 9 ka in a fast-forward test.
