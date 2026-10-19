# 32. Barriers as real walls: one travel-cost field for the whole sim

## 1. What it is
Every move in the sim (foraging, hauling water, hunting, scouting, moving camp, visiting another band) is costed in real walking time and energy over the actual ground. Slopes slow people by a measured hiking rule; brush, bog, mud, sand and snow slow them by measured terrain factors; rivers can be waded only where water is shallow and slow enough for that person's body; lakes and rivers can be walked on only when the ice has grown thick enough. Spillway walls, wide rivers, marshes and deep snow are not drawn as walls; they become walls because crossing them costs hours, kcal and risk. One travel-cost field, built from `physics.py` numbers, is shared by every system.

## 2. Why it matters to the sim
- Today the land changes what people eat but not where they can go. Real geography splits people: across 4 world regions, landscape roughness and river density were the only 2 of 14 environmental variables tied to language diversity everywhere (Axelsen and Manrubia 2014).
- On this map (52 N, freshly deglaciated) the main barriers are meltwater spillways (trenches 1 to 4 km wide with walls 25 to 160 m high and marshy floors), big rivers in open water season, kettle-pond country, and winter snow. Winter also opens routes: frozen lakes, rivers and bogs become roads.
- Without this, contact, marriage, disease and ideas all spread by straight-line distance, so no "people across the river" can form. With it, hard country thins contact, and trails worn by use make the next trip cheaper, so routes emerge.

## 3. Mechanism

**3.1 Walking speed on a slope (Tobler's hiking function).** Speed in km/h = 6 x exp(-3.5 x |S + 0.05|), with S the rise over run in the direction of travel. Peaks at 6 km/h on a gentle downhill, about 5.04 km/h on the flat, asymmetric up and down. Off a beaten path, multiply by 0.6.

**3.2 Ground cover (terrain factor T).** The energy cost of walking is multiplied by a measured terrain factor T. Each cell gets T for its state that day:
| Ground | T |
|---|---|
| Dirt track | 1.1 |
| Light brush | 1.2 (1.07 to 1.37) |
| Heavy brush | 1.5 (1.40 to 1.94) |
| Hard (wind-packed) snow | 1.6 (tentative) |
| Mud, wet clay, slippery ice | 1.7 |
| Swampy bog | 1.8 (1.64 to 2.28) |
| Loose sand (dunes, delta sand) | 2.1 |
| Very soft swamp | 3.5 |
| Soft snow | 1.30 + 0.082 x D, with D the footprint depth in cm |
| Snowshoes in soft snow | about 1.7 (footprint held to about 5 cm), plus a foot-load cost (3.4) |
- Which cells get which: zone and plant cover (L3), wetness, `surface_kind` (item 30: drained lake clay is mud when wet, dirt when dry; dune and delta sand is loose sand), and snow from item 33.
- Footprint depth D: for soft new snow, D = snow depth (ASSUMPTION: a foot on soft snow sinks to the ground; overstates cost on settled snow, where hard snow 1.6 applies instead). Example: Saskatoon's mean January snow depth 13.7 cm gives T = 2.42.
- Open grass, tundra and bare ground off-path use T = 1.0 and only the Tobler off-path 0.6 (ASSUMPTION, to avoid counting rough ground twice; see 8.1).

**3.3 Speed from both (corrected).** The Pandolf walking term is T x (body + load) x 1.5 x V^2 on the flat. So at a fixed effort, speed scales with 1/sqrt(T), not 1/T:
speed = Tobler(S) x path factor x 1 / sqrt(T)
(path factor 1.0 on a trail, 0.6 off it). This is an ESTIMATE derived from the sourced equation; it ignores the small standing and load terms. Example speed factors: T 1.2: 0.91; 1.5: 0.82; 1.8: 0.75; 2.5: 0.63; 3.3: 0.55; 4.1: 0.49. The old rule (divide by T) cut speed in 35 cm snow to 24%; the corrected rule gives 49%. Energy per metre is computed separately by L4 from body mass, load, T and the Pandolf cost, so slow ground costs more energy per km AND more time.

**3.4 Snowshoes (a discovery, not a start item).** With snowshoes, footprint depth stays about 5 cm in soft snow, so T is about 1.7. Weight on the feet adds 7 to 10% energy per kg, and a pair weighs 2 to 3 kg (modern military; bentwood and rawhide shoes will differ). Net effective factor about 1.95 to 2.22, so in 25 cm snow energy roughly drops from 3.35 to about 2.0 to 2.2, and the speed factor rises from 0.55 to about 0.67 to 0.72 (ESTIMATE). Pandolf runs 3 to 16% low on snowshoes, so energy uses the upper end.

**3.5 Water crossings (per person, not per band).**
- **Wade** if the water at the spot is under the depth limit and depth x current is under that person's stability limit: about 0.4 m2/s safe for children of 25 to 50 kg-m (height x mass), 0.6 m2/s moderate hazard for adults, 0.8 for trained adults, above 1.2 extreme for all adults. Still water over 1.2 m, or current over 0.8 m/s in shallows, makes wading difficult and dangerous. Depth and current come from the reach's flow that day (item 31). Babies and small children are carried, which adds load.
- **Ice.** Each water cell grows ice from the day of freeze-up: h (cm) = alpha x sqrt(AFDD), where AFDD is the sum of daily degrees below 0 C since freeze-up (from item 33's daily temperature). alpha by water type: windy lake with no snow 2.7; lake with snow 1.7 to 2.4; river with snow 1.4 to 1.7; sheltered small stream 0.7 to 1.4. White snow-ice counts as half its thickness. Load capacity P (tonnes) = h^2 / 100. One person needs 10 to 15 cm of clear ice by public guidance (Minnesota DNR 10 cm; Canadian Red Cross 15 cm alone, 20 cm for a group). The engineering minimum for one 91 kg person is only 3 cm (P = 0.09 t). So: under 3 cm closed; 3 cm up to the safe line a risk zone where break-through chance rises as ice thins (curve shape ASSUMPTION); above the safe line open. A band crossing together uses the 20 cm group line. Ice melt in spring: no sourced decay rule (ASSUMPTION); break-up dates are the check.
- **Swim or boat** per item 23.
- Otherwise that edge is closed for that person that day; the path search goes round to a ford, a narrows or a frozen stretch. A band is limited by its weakest member unless it splits or carries.

**3.6 Frozen ground.** Bog and wet clay cells with frozen ground count as hard ground (dirt track T about 1.1 to 1.2) in deep winter (ASSUMPTION: no human trial on frozen muskeg). Frost depth follows the same square-root-of-AFDD form as ice; its soil coefficient is not sourced. Deepest frost near Saskatoon today is about 1.2 m (check). Frozen ground also stops digging (item 30).

**3.7 Ice-age landforms as barriers (from items 30 and 31).**
- Spillway walls: their cost comes only from Tobler on the cell heights (25 to 160 m drops). A 150 m drop over one or two 128 m cells is a 60% to 120% grade (ESTIMATE: 150/256 to 150/128), so going up it speed falls to about 0.08 to 0.65 km/h on a trail, 0.05 to 0.4 km/h off-path (ESTIMATE: 6 x exp(-3.5 x (S + 0.05)) at S = 1.17 and 0.59; x 0.6). Real wall profile is a gap, so this is sensitive to item 30's wall rule.
- Spillway floors: marsh and lakes (bog 1.8 to 3.5) with a small underfit stream that is usually easy to wade.
- Drained lake floors: flat, fast when dry (1.1), mud when wet (1.7), especially after snowmelt.
- Dead-ice country: many kettle ponds force detours in open water season and become shortcuts in winter.

**3.8 The field itself.** Store per cell a static ground class and a seasonal cover T (float16). Snow and ice change daily, but weather crosses the 220 km map in 3 to 4.5 hours (R5), so one regional snow depth per day is enough to set snow T map-wide (cell-level drifting is a gap). Ice thickness per water cell is exact and lazy: it needs only the cell's alpha and freeze-up day plus one shared AFDD series. Slope is direction-dependent and added per step from the two heights. A per-cell trail counter rises each time people walk the cell and decays slowly; above a threshold the cell counts as on-path.

**3.9 How each system uses it.**
| User | Today (straight line) | With the field |
|---|---|---|
| Foraging range | 5.75 km circle | cells within 1.9 h walk from camp (5.75 km flat open ground at 3.02 km/h off-path) |
| Water hauling | distance to water | walking time there and back, with load |
| Scout trek | 20 km per day in a straight line | least-time path, daily walking budget 6.6 h (keeps 20 km a day on flat open ground) |
| Camp move search | 25 km circle | cells within the time a 25 km flat move takes |
| Contact between bands | camps within 2 foraging radii | overlap of walking-time catchments |
| Marriage, disease, knowledge spread | band distance | travel time between camps |

**3.10 Computing it cheaply.** A least-time search runs on a coarse copy of the field around a camp, only when a band picks a new camp or sends a scout, and is cached per camp site and season. Full-resolution paths only for people the viewer follows.

**3.11 Scouting (one combined design for items 09, 25 and 32; replaces `_scout`).** Unchanged from the first pass, summarised: scouting is a task chosen by the normal utility score; the goal comes from the scout's own place memory or a seeded bearing toward the least-known side; the scout walks a least-time path with the daily budget for up to 3 days out, then home; another band is found if any point of the walked path comes within 5.75 km of its camp; every 1 km tile crossed is written to the scout's own memory (item 25); a find runs the existing encounter step; others learn only through evening telling. `_scout`, `_site_score`, far-site choice and the contact check in `sim.py` all read this field instead of straight lines (design only; no code changed).

## 4. Plugs into
- **physics.py:** Tobler 6, 3.5, 0.05; off-path 0.6; terrain factor table; snow 1.30 and 0.082; snowshoe footprint 5 cm and foot load 7 to 10% per kg; wading 1.2 m, 0.8 m/s, 0.4 / 0.6 / 0.8 / 1.2 m2/s; ice alpha table, h^2/100, 3 / 10 / 15 / 20 cm lines.
- **L2 and items 30, 31:** heights, `surface_kind`, `glacial_form`, water cells, reach depth and current, kettle ponds.
- **Item 33:** daily temperature (AFDD), daily snow depth, wetness.
- **L3:** plant cover. **L4:** body mass and height for energy and wading; carried children. **L5/L7, item 25, item 23:** contact, trails, fords, boats.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Tobler hiking function | v = 6 exp(-3.5 abs(S + 0.05)) km/h | SOURCED (secondary for the written formula) | Tobler 1993, NCGIA TR 93-1, [PDF](https://escholarship.org/content/qt05r820mz/qt05r820mz.pdf), shown only as a figure fitted to Imhof 1950; formula as in [movecost docs](https://www.rdocumentation.org/packages/movecost/versions/3.0.0/topics/mc_cost_functions) |
| Off-path multiplier | 0.6 | SOURCED (secondary) | attributed to Tobler in [Wikipedia](https://en.wikipedia.org/wiki/Tobler%27s_hiking_function) and movecost; not found in the report text (R9) |
| Flat speed on path / off path | 5.04 / 3.02 km/h | ESTIMATE | 6 x exp(-0.175); x 0.6 |
| Pandolf load-carriage equation | M = 1.5W + 2.0(W+L)(L/W)^2 + T(W+L)(1.5V^2 + 0.35VG) | SOURCED | Pandolf, Givoni and Goldman 1977, as written in [Knapik et al. 1996, ARL-TR-1175](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf) |
| Terrain factors | blacktop 1.0; dirt road 1.1; light brush 1.2; heavy brush 1.5; swampy bog 1.8; loose sand 2.1 | SOURCED | Soule and Goldman 1972, tabled in Knapik 1996 |
| Spread by speed and load | swamp 1.64 to 2.28; light brush 1.07 to 1.37; heavy brush 1.40 to 1.94 | SOURCED | Richmond, Potter and Santee 2015, [PDF](https://jhp-ojs-tamucc.tdl.org/jhp/article/view/67/pdf_17) |
| Very soft swamp; mud or slippery ground; hard snow | 3.5; 1.7; 1.6 (tentative) | SOURCED | same, Table 11 |
| Soft snow factor | T = 1.30 + 0.082 x D (D footprint depth, cm); gives 2.53 / 3.35 / 4.17 at 15 / 25 / 35 cm, within 2% of Soule and Goldman's 2.5 / 3.3 / 4.1 | SOURCED | Pandolf, Haisman and Goldman 1976, quoted in Knapik 1996 |
| Footprint depth = snow depth for soft snow | rule | ASSUMPTION | no source for sinkage vs depth in natural snow; Richmond et al. 2019 density formula is a later option |
| Speed at equal effort | scales with 1 / sqrt(T) | ESTIMATE | from the T x 1.5 x V^2 term of the sourced Pandolf equation; no measured free-speed study read |
| Snowshoe footprint | 4.9 to 5.6 cm mean in 8 cm new powder over 60 cm base | SOURCED | Knapik 1996 |
| Snowshoe T | about 1.7 | ESTIMATE | 1.30 + 0.082 x 5 |
| Foot load cost | +7 to 10% energy per kg on the feet; snowshoe pair 2 to 3 kg; Pandolf 3 to 16% low on snowshoes | SOURCED | Knapik 1996 |
| Snowshoe effective factor | 1.95 to 2.22; speed factor 0.67 to 0.72 | ESTIMATE | 1.71 x 1.14 and 1.71 x 1.30; 1/sqrt of each |
| Flat walking energy | 1.64 J/kg/m (about 23.5 kcal/km at 60 kg) | SOURCED / ESTIMATE | Herzog 2016 in movecost docs; 1.64 x 60 x 1000 / 4184 |
| Foot march | 32 km in 8 h at 4 km/h on roads; about 2 km less per 6 h for each 4.5 kg above 18 kg load; porters up to 54 kg at about 20 km/day | SOURCED | US Army [FM 21-18, 1990](https://elon.edu/assets/docs/rotc/FM%2021-18%20Foot%20Marches.pdf) |
| Wading limits | still water over 1.2 m or current over 0.8 m/s in shallows dangerous; D x V 0.4 (children 25 to 50 kg-m), 0.6 (adults moderate), 0.8 (trained), above 1.2 extreme | SOURCED | [ARR people stability](https://arr.ga.gov.au/__data/assets/pdf_file/0006/40488/ARR_People_and_Vehicles_stability.pdf) |
| Ice growth | h = alpha x sqrt(AFDD) | SOURCED | US Army Corps of Engineers EM 1110-2-1612 (2002, Change 1 2005), Eq 2-10, [PDF](https://www.damtoolbox.org/images/8/8a/Ice_Engeering_USACE_Document.pdf) |
| alpha (cm, C-days) | windy lake no snow 2.7; lake with snow 1.7 to 2.4; river with snow 1.4 to 1.7; sheltered small river 0.7 to 1.4 | SOURCED | same, Table 2-2 |
| Bearing capacity | P = h^2 / 100 (t, cm), clear ice below 0 C | SOURCED | same, Eq 8-8 |
| One 91 kg person, engineering minimum | 3 cm | SOURCED | same, worked example (no safety margin) |
| Safe ice for one person | 10 cm (Minnesota DNR); 15 cm alone, 20 cm group (Canadian Red Cross); white ice counts half | SOURCED | [MN DNR 2023](https://dnr.state.mn.us/news/2023/12/01/caution-paramount-ice-season-gets-underway); [Canadian Red Cross](https://redcross.ca/blog/2016/1/is-that-ice-safe) |
| Frost degree-days to reach 10 / 15 cm | windy lake 14 / 31; snowy lake (1.7) 35 / 78; river (1.4) 51 / 115; sheltered stream (0.7) 204 / 459 | ESTIMATE | (h / alpha)^2 |
| Same as days at -5 C (snowy lake, 10 cm) | about 7 days | ESTIMATE | 34.6 / 5 |
| Break-through chance between 3 cm and the safe line | not set | ASSUMPTION | shape of risk curve unsourced |
| Ice decay in spring | not set | ASSUMPTION | no melt rule read; check against break-up dates |
| River ice season (natural rivers, check) | about Nov 5 to Apr 12-21; 155 to 168 days | SOURCED (computed from gauge flags) | ECCC hydrometric data, R5 2.8 |
| Lake freeze-over and clearing (check) | about Nov 15 to Dec 1; May 1 to 15 | SOURCED (map, by eye) | Hydrological Atlas of Canada 1978 Plate 19 (R5 2.8) |
| Deepest ground frost, Saskatoon area | about 1.2 m | SOURCED | Bam et al. 2019 (via R9) |
| Frozen bog as hard ground | T 1.1 to 1.2 | ASSUMPTION | no trial on frozen muskeg |
| Spillway wall drop | 25 to 160 m | SOURCED | Kehew and Lord; Christiansen 1977 (via R4) |
| Wall grade at 128 m cells | about 60% to 120% for a 150 m drop over 2 or 1 cells | ESTIMATE | 150 / 256; 150 / 128 |
| Weather crosses the map | 3 to 4.5 h (1,200 to 1,650 km/day) | ESTIMATE from SOURCED | R5 2.10 (computed from ECCC hourly pressure) |
| Open ground off-path uses T = 1.0 | rule | ASSUMPTION | avoids double counting with the 0.6 off-path factor |
| Foraging radius in time | 1.9 h one way | ESTIMATE | 5.75 km (Kelly 2013) / 3.02 km/h |
| Trek walking hours per day | 6.6 h | ESTIMATE | 20 km / 3.02 km/h; 20 km/day supported as reasonable by FM 21-18 (32 km on roads) |
| Geography and language diversity | roughness and river density significant in all 4 regions | SOURCED | [Axelsen and Manrubia 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC4043078) |
| Trail threshold and decay | not set | ASSUMPTION | gap |

## 6. Cost and performance
Measured on this build machine (numpy plus scikit-image `MCP_Geometric`): 240 x 240 cells 22 ms; 480 x 480 98 ms; 940 x 940 402 ms; 1,760 x 1,760 1,688 ms. The whole 128 m map is 1,719 x 1,719, so about the last case.
- Never search the whole map per decision. Search a coarse window when a band moves (about 10 times a year, ESTIMATE: 365 / 35-day stay) or scouts, and cache per camp site and season. Item 34 handles far bands on the 1 km grid.
- Snow: one regional number per day changes snow T; cache keys include a snow class (5 cm bands, ASSUMPTION: format choice) so cached fields are reused across days.
- Ice: exact and lazy (shared AFDD series per freeze-up day), no per-cell daily work.
- Memory: four seasons x 2 B x 2.95 M = about 24 MB at 128 m (ESTIMATE).
- **Lock-ins:** (1) direction-dependent slope (two-height step rule); (2) the coarse-field merge method, pick once and test; (3) the 1/sqrt(T) rule changes every travel time, so set it before any yardstick runs.

## 7. Test / yardsticks
- Coarse-window travel times vs full-resolution on random pairs: small, unbiased gap (method check).
- Contact and marriages across spillways and big rivers vs within one basin: expect fewer across; no target.
- Winter vs summer: report how many band pairs gain a route over ice in winter.
- Ice: in a modern-climate run, the first day each water type passes 10 cm should fall near the real freeze-up dates (mid-November to early December for lakes), and break-up near mid-April (rivers) and early to mid-May (lakes). Check only.
- Scouting on a flat test map should reproduce item 09's whole-path find rates (12.5%, 4.1%, 1.2% at 15, 30, 50 km); code check.
- Language and lineage maps should show more groups where land is rough or cut by rivers (weak check at this map size).

## 8. Open problems for the owner
1. **Off-path factor and terrain factors may double count.** Tobler's 0.6 (secondary source) and Soule and Goldman's T both describe rough ground. The design uses T = 1.0 on open ground and T only for brush, bog, mud, sand and snow. A measured free-walking-speed study would settle it (Pandolf 1976 full text is the next read).
2. **Footprint depth vs snow depth** is an ASSUMPTION; settled prairie snow is often wind-packed (hard snow 1.6). Snow age and wind packing per day would need the daily weather generator.
3. **Ice break-through curve and spring ice decay** are not sourced. River ice over current (weaker) is not yet extracted from EM 1110-2-1612.
4. **Traditional snowshoes** (bentwood and rawhide) have no measured data; military numbers stand in.
5. **Spillway wall cost** depends on the wall profile, which is not sourced (item 30).
6. **Code changes needed** (not made here): `_scout`, `_site_score`, far-site choice and contact checks must read the field.

**Decided (moved out of open problems):** ice thickness now has a sourced growth rule and bearing rule (was open problem 2); snowshoes now have a sourced factor (was open problem 3); 20 km/day trek is supported as reasonable by FM 21-18 (was open problem 4, kept as ESTIMATE); rivers get real size from item 31 vector rivers (A6); 128 m cells (A1); no live ice on the map (A3 revised).

**Changed in research pass 2**
- Speed rule corrected from speed / T to speed / sqrt(T) (35 cm snow: 24% became 49% of normal speed).
- Snow factor now T = 1.30 + 0.082 x D for any depth (was three table points).
- Added hard snow 1.6, mud 1.7, very soft swamp 3.5, and ranges for brush and swamp.
- Snowshoes: T about 1.7 plus 7 to 10% per kg of foot load.
- Ice: h = alpha x sqrt(AFDD), P = h^2 / 100, 3 cm engineering minimum, 10 to 15 cm one person, 20 cm group, white ice counts half.
- Tobler formula and 0.6 off-path retagged SOURCED (secondary).
- Ice-age barriers added (spillway walls and floors, drained lake floors, kettle country); memory recomputed for 128 m.

**Build spec for S2**
- *Inputs:* heights (after item 30 carving and item 31 routing), `surface_kind`, `glacial_form`, zone and cover, water cells with reach width, depth and current, item 33 daily temperature and snow depth; 128 m grid; coarse 1 km grid.
- *Per-cell fields S2 must output:* static ground class; seasonal cover T (float16, four seasons); water type for ice (windy lake, snowy lake, river, sheltered stream) to pick alpha; trail counter (starts 0).
- *Rules:* speed = 6 exp(-3.5 |S + 0.05|) x (1.0 trail or 0.6 off-path) / sqrt(T); T table as in 3.2; snow T = 1.30 + 0.082 x snow depth (cm); snowshoes T 1.7 with +7 to 10% per kg foot load; wading limits 1.2 m, 0.8 m/s, D x V 0.4 / 0.6 / 0.8 / 1.2; ice h = alpha x sqrt(AFDD) with alpha 2.7 / 1.7 to 2.4 / 1.4 to 1.7 / 0.7 to 1.4, white ice half; P = h^2 / 100; crossing lines 3 cm (closed below), 10 to 15 cm (one person), 20 cm (group).
- *Sourced numbers to hard-code in physics.py with tags:* all rows marked SOURCED above.
- *Stays ASSUMPTION (flag in run log):* footprint = snow depth, T = 1.0 on open ground, break-through curve, ice decay, frozen bog T, trail threshold.
- *S2 checks:* modern-climate ice dates near the gauge dates; a test path across a spillway costs more than the same distance on the plain; no negative or infinite costs except closed water edges.
