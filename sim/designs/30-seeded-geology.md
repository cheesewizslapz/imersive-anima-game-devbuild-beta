# 30. Seed-driven geology (buried resources from one seed plus real rules)

## 1. What it is
The world generator writes a short geological history from the seed, then places every rock, loose cover and buried resource only where that history says the process that makes it actually happened. The template is now fixed by Tyler's decisions: a 220 km map at 52 N on the Saskatchewan plains, 12,000 years ago, with NO live ice. So the story is: deep old rock, soft sea-laid layers, a thick blanket of ice-age till, and on top of it the fresh marks the ice left as it melted away to the north (drained glacial-lake floors, meltwater spillway valleys, dead-ice ground with kettle ponds, deltas and dune sand). Nothing is painted by hand, and the same seed always gives the same rocks, in the same places, at the same depths.

## 2. Why it matters to the sim
- Today `world_big.py` places resources with noise masks per zone (for example `flint = prairie & noise > 0.12`). That gives flint on 22% of cells (ESTIMATE: 58,112 / 262,144 in `wb_out.txt`), far more than real tool stone on these plains.
- On the real Saskatchewan plains the best tool stones are NOT on the map. Knife River flint comes from North Dakota, about 400 km from Regina and 630 km from Saskatoon. Local stone is mostly cobbles in till and gravel. So who sits near good gravel, salt or clay, and who is linked to the open map edge (decision A5), decides who must travel, exchange or raid. If resources follow geology, routes and gathering places form around real features on their own.
- Depth matters: a resource you can pick up differs from one you must dig 3 m for, and frozen ground (down to about 1.2 m) stops digging in winter.
- The ice-age landforms decide the shape of the land people live on: flat clay plains where lakes drained, deep trench valleys with small streams, pothole country full of ponds. Leaving them out gives a generic plain that never existed here.

## 3. Mechanism

**3.1 The geological story (run once at world build, from the seed).** Each step draws from its own named random stream (3.7).
1. **Basement.** Old crystalline rock (granite and gneiss, a banded metamorphic rock) at depth everywhere. It is buried far below the plains and never outcrops on this map (the Shield lies to the north; drift is 50 to 300 m thick south of it).
2. **Layer cake (laid down in time order, kind set by process).** A stack of 4 to 8 sedimentary layers, oldest first. The seed writes a short history per layer (water depth at the old shore as a random walk, shoreline location, arid or wet flag), and the kind at each place follows from process rules:
   | Setting when the layer formed | Rock it makes |
   |---|---|
   | Near shore, shallow, high-energy water | sandstone |
   | Further offshore, quiet water | shale |
   | Clear, shallow, warm water, little mud | limestone |
   | Clear, deeper open water far from land | chalk |
   | Cut-off basin, evaporation beats inflow, arid flag | evaporite salt |
   | Low wet land at sea level, wet flag | peat, buried to coal or lignite |
   - Saskatchewan reality check: the real deep salt (Prairie Evaporite) is over 200 m thick near Saskatoon but lies below about 500 m and is nowhere exposed. So in this template any evaporite layer is placed deep and can never outcrop. It matters only for salty springs (3.3).
   - Chert or flint beds form inside limestone and chalk, 5 to 10 m below the old sea floor. On this map those layers are deep, so chert reaches the surface only as cobbles carried by ice (step 4).
3. **Mountain belt and volcanic field: OFF for this template.** The real 52 N Saskatchewan plains have neither. The rules stay in the code for other seeds or templates (plutons, tin roof zones, obsidian only in young rhyolite, hot springs), but the Saskatchewan template does not run them. This conflicts with the original brief's list of "highlands, volcanic ground and snow peaks"; see 8.1.
4. **Ice-age blanket (till).** Glacial till (mixed clay, sand, cobbles and boulders) covers the bedrock, with a thickness drawn per area from 50 to 300 m. Bedrock shows only where the till is cut through: spillway walls and deep river cuts. Till and outwash carry cobbles from far away (erratics), so local tool stone is cobble chert and quartzite in gravel bars, outwash and wind-scoured lag surfaces, never in a bedrock outcrop on this map.
5. **What the ice left behind (deglaciation layer, new).** The ice edge is 400 to 700 km north at the start, so none of these processes is active; they are already finished landforms, aged by a seeded deglaciation history:
   - **Glacial lakes and their floors.** The seed places 1 to N former glacial lakes (count is an ASSUMPTION) in low ground. A lake's extent is the area below its seeded water level, which can be large: Lake Regina reached across roughly 120 by 190 km (ESTIMATE from its mapped bounds), and glacial Lake Saskatchewan covered about 217 km of the North Saskatchewan valley. Each lake is drained before the start (most lakes failed suddenly; Lake Regina lasted under 1,000 years). Its floor becomes `surface_kind = lake clay` (silt and clay settled in calm water), smoothed flat. Where a river entered the lake, a sand delta is laid (the real Prince Albert delta formed this way about 13.5 cal ka).
   - **Spillways (meltwater trench valleys).** Each drained lake cuts one outlet spillway from its rim to lower ground off the map or into another basin (Lake Regina's drainage cut the channel now holding the Souris River). The trench is 1 to 4 km wide and 25 to 150 m deep, steep-sided and near-uniform in width, with a scoured upland strip up to about 10 km wide beside it. A very large case, the Qu'Appelle, is 400 km long, 2.5 km wide and 160 m deep. Walls cut through the till into bedrock, so the spillway wall is the main place on the map where bedrock layers outcrop.
   - **Dead-ice moraine.** Patches where debris-covered ice stagnated: hummocky ground with buried ice that melts out over centuries. Each patch stores a buried ice thickness and a melt-out year. In the real Missouri Coteau (a stand-in), thin-debris areas were ice-free by 12,000 years ago and buried ice lasted until about 9,000 years ago. As ice melts, the ground above sinks and a kettle pond forms (item 31 runs this over time). Forest grew on top of buried ice there by about 10,000 years ago.
   - **Wind-blown sand.** Exposed delta and outwash sand can be blown into dunes. More than 120 dune fields exist on the Canadian northern Great Plains; relict post-glacial dunes (17,000 to 11,000 years old) survive in forest north of about 53 N. The formative winds came from the east and south-east 13 to 9 ka (item 33, ice winds). Dune sand gets `surface_kind = aeolian sand`.
6. **Outcrop map.** The rock at the surface of each cell is the layer whose top and bottom bracket that cell's ground height after carving (this makes outcrop bands follow valleys). On this map that only happens where drift is thinner than the cut: spillway walls and deep river cuts.
7. **Living-surface deposits (refreshed by item 31).**
   - Clay: glacial lake clay on drained floors (sourced kinds: glacial lake silts and clays, as Lake Agassiz and Lake Saskatchewan left), overbank mud on floodplains. White kaolin clay (Whitemud Formation, up to 23 m thick) is sourced only for southern Saskatchewan; it is placed on this map only if a seeded layer of that kind is cut by a spillway wall (no source places it at 52 N; gap).
   - Peat: in waterlogged cold wetlands, about 1 mm a year (kettles and spillway floor marshes are prime places).
   - Bog iron: at spring lines into wetland; re-forms within a few years once dug.
   - Salt (decision D3 makes salt a body balance, so salt kind matters):
     (a) crusts on closed-basin lakes and drained floors where evaporation beats inflow. Real Saskatchewan saline lakes are mostly sodium-magnesium sulphate (bitter, poor for curing meat; Little Manitou about 180 g/L). Each crust carries a `salt_kind`: sulphate or chloride. On this template closed-basin crusts default to sulphate (ASSUMPTION drawn from the real lakes, see table);
     (b) brine springs where groundwater has dissolved deep salt at the edge of the salt beds. Real ones are in Manitoba (west of Lake Winnipegosis) and are chloride, strong enough to preserve meat; in Saskatchewan they are only an inference. Placed only where a seeded dissolution edge exists (rule ASSUMPTION);
     (c) animal licks at springs and crusts (game drawn year-round, as at the Manitoba springs).
   - Ochre: iron oxide earth from oxidised till, bog iron and rotted pyrite. Saskatchewan ochre sources not found (gap).
   - Pyrite: in shale, coal and lignite, chalk nodules, and veins. On this template these layers are deep, so pyrite reaches the surface only at fresh spillway and river-cut exposures, and it rots there to ochre stain.
   - Fossil-wood chert (silicified wood) is a real tool-stone class (Rainy Butte chert in North Dakota is mostly fossil wood and was knapped). Saskatchewan occurrence not found; placed only as rare erratic cobbles (rate ASSUMPTION).
   - Freshwater shell: a living L3 stock (river mussels need a stable sand or gravel bed and host fish). Lakes, bed density and shell yield remain gaps.

**3.2 Far tool stone arrives only through the map edge (decision A5).** Knife River flint is never found in bedrock; it is dug from terrace and glacial gravels in North Dakota, has been quarried for at least 13,000 years, comes in pieces 5 to 40 cm thick, and travelled about 1,700 to 2,000 km at the extreme. It is not placed on the map. It enters through the open edge as goods carried by modelled outside populations (item 27 owns the rates).

**3.3 Rare rules (kept rare by the process, not by a dial).** Native copper (old flood basalt altered by hot water), tin (late granite with a greisen roof) and iron rock (old banded iron in the basement) all need steps that the Saskatchewan template does not run (step 3 OFF, basement buried). So on this template the map holds no copper, tin or iron rock; float copper in till is possible only if the seed's ice path crossed a copper source off-map (chance ASSUMPTION). Bog iron is the only iron.

**3.4 Building stone** is a property of the rock unit: hardness, splitting into slabs, burns-to-lime flag. On this template the usable building stone is boulders from till and spillway walls.

**3.5 What a person sees and does.** Surface rock and deposits with depth 0 are visible to anyone who walks there (spatial memory, item 25). Deeper deposits are found by digging, by a river or flood exposing them, or by signs (an animal lick, red seep water, a flint scatter in a stream). Digging costs time and kcal per tonne or cubic metre moved; the only sourced figure is a deep-shaft stand-in (3.6 table). Digging is impossible in frozen ground; the deepest frost near Saskatoon today is about 1.2 m (item 33 supplies frost).

**3.6 Data layout.** Per cell:
| Field | Type | Meaning |
|---|---|---|
| `rock_unit` | uint8 | bedrock unit directly under the drift |
| `drift_m` | float16 | thickness of loose cover (till, lake clay, alluvium, peat, sand) in m |
| `surface_kind` | uint8 | till, outwash gravel, alluvium clay, alluvium sand, lake clay, delta sand, aeolian sand, peat, bare rock |
| `glacial_form` | uint8 | none, lake floor, spillway floor, spillway wall, scoured upland, dead-ice moraine, delta, dune |
| `dead_ice_m` | float16 | buried ice still in the ground (0 when melted out) |
| `ice_out_year` | int16 | sim year when this cell's buried ice is gone |

Unit table (under 64 rows), sparse deposit list (about 40 bytes per record, adds `salt_kind`), and a spillway list (centreline in metres, width, depth, source lake id) and glacial-lake list (outline level, drain year) as objects.

**3.7 Same seed, same world, even after we add rules.** One master seed split into named sub-streams (numpy `SeedSequence(master).spawn` keyed by stage name: "layers", "till", "glacial_lakes", "spillways", "dead_ice", "dunes", "salt", "pyrite"). Adding a new kind later gets a new stream and does not shift anything already placed.

## 4. Plugs into
- **L2 Land:** reads height, slope, flow, wetness, temperature; writes the fields above. Replaces the `res`, `stone` and `clay` noise masks in `world_big.py`. The glacial steps run BEFORE river routing, because spillways and lake floors shape where rivers go.
- **Item 31 (living map):** dead-ice melt-out and kettle ponds over time, underfit streams in spillways, floods laying clay, peat growth.
- **Item 32 (travel):** lake clay (mud when wet), loose sand, spillway walls, kettle ponds.
- **Item 33 (climate):** ice winds for dune direction; frost depth for digging.
- **L3:** salt licks draw game; peat and bog iron in wetlands; spruce, tamarack, birch and poplar on dead-ice ground. **L6:** recipes ask for materials by kind and quality. **Item 27:** far tool stone through the map edge.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Glacial drift thickness, southern Saskatchewan (south of the Shield) | 50 to 300 m | SOURCED (secondary) | Dale, "Glaciation", Encyclopedia of Saskatchewan, [esask](https://esask.uregina.ca/entry/glaciation.html) (via R4) |
| Local till example | up to 110 m of Battleford till in the Saskatoon Low | SOURCED | Christiansen and Schmid 2005, Hardy Lecture, [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Geology-of-Southern-Saskatchewan.pdf) (via R4) |
| Drying of drained lake floor | upper 40 m of till and Haultain clays preconsolidated by drying after Lake Saskatchewan drained | SOURCED | same |
| Ice edge distance from 52 N at 12 cal ka | about 400 to 700 km north | SOURCED (fig read by eye) | Dalton et al. 2020, QSR 234:106223, [PDF](https://www.glyfac.buffalo.edu/Faculty/briner/buf/pubs/Dalton_et_al_2020_w_maps.pdf) (via R4) |
| Spillway width and depth | 1 to 4 km; 25 to 150 m; trench-shaped, steep, near-uniform width | SOURCED | Kehew and Lord, [SERC vignette](https://serc.carleton.edu/vignettes/collection/36631.html) (via R4) |
| Same in 128 m cells | 8 to 31 cells wide | ESTIMATE | 1,000 / 128 = 7.8; 4,000 / 128 = 31.3 |
| Scoured upland beside the channel | up to about 10 km (Souris) | SOURCED | same |
| Qu'Appelle spillway | 400 km long, 2,500 m floor, 160 m relief; alluvium up to 90 m today | SOURCED | Christiansen 1977, [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Spillways-in-the-Prairies-0004-002.pdf) (via R4) |
| Well-developed prairie spillways | 21 named | SOURCED | same, Table 1 |
| Glacial Lake Regina | lasted under 1,000 years; drained catastrophically, cutting the Souris channel | SOURCED (secondary) | Dale, "Proglacial Lakes", [esask](https://esask.uregina.ca/entry/proglacial_lakes.html) (via R4) |
| Lake Regina extent (bounding box) | about 120 x 190 km | ESTIMATE | 1.1 deg lat x 111 = 122 km; 2.7 deg lon x 111 x cos 50.35 = 191 km; bounds read by eye from Christiansen 1972 map (R4, Low-medium) |
| Glacial Lake Saskatchewan | about 2,000 years; covered about 217 km of the North Saskatchewan valley | SOURCED (secondary, old) | Dale, esask; Upham 1895 via [Wikipedia Lake Agassiz](https://en.wikipedia.org/wiki/Glacial_Lake_Agassiz) (via R4, R9) |
| Prince Albert delta | formed about 11,500 14C yr BP (about 13.5 cal ka) where rivers entered Lake Saskatchewan | SOURCED | Christiansen and Schmid 2005 (via R4) |
| Dead ice | buried ice lasted until about 9,000 BP, nearly 3,000 years after active ice left; thin-debris areas ice-free by 12,000; forest on it by 10,000 | SOURCED (stand-in: North Dakota Missouri Coteau) | Bluemle, "Buried glaciers", [NDGS](https://www.dmr.nd.gov/dmr/buried-glaciers) (via R4) |
| Post-glacial dunes | over 120 dune fields; relict 17,000 to 11,000-year dunes survive north of about 53 N | SOURCED (abstract) | Wolfe, Ollerhead and Huntley 2004, [GSA](https://gsa.confex.com/gsa/2004AM/webprogram/Paper76312.html) (via R5) |
| Deep salt (Prairie Evaporite) | over 200 m thick near Saskatoon; intact salt usually below 500 m; never at the surface | SOURCED (secondary) | [Wikipedia Prairie Evaporite](https://en.wikipedia.org/wiki/Prairie_Evaporite_Formation) (via R9) |
| Saline lakes | Little Manitou about 180 g/L, 15.2 km2, no outlet; Quill Lakes about 635 km2; Saskatchewan saline lakes mainly sodium-magnesium sulphate | SOURCED (secondary) | [Little Manitou Lake](https://en.wikipedia.org/wiki/Little_Manitou_Lake), [Quill Lakes](https://en.wikipedia.org/wiki/Quill_Lakes), Hammer and Cushing 1986 via [Geography of Saskatchewan](https://en.wikipedia.org/wiki/Geography_of_Saskatchewan) (via R9) |
| Closed-basin crusts default to sulphate on this template | rule | ASSUMPTION | drawn from the real lake chemistry above; a chloride share per basin is not sourced |
| Brine springs (Manitoba) | brine pits 4 to 5 ft deep; 30 gal brine to 1 bushel salt; 2 bushels per kettle-day; brine preserves meat; animals drawn year-round | SOURCED | Petch 2006, [Manitoba History 51](https://www.mhs.mb.ca/docs/mb_history/51/saltmaking.shtml) (via R9) |
| Solar salt at springs | crusts in hot dry summers; one "an inch thick" | SOURCED | same |
| Brine springs in Saskatchewan | inference only | ASSUMPTION | not found (R9 gap) |
| Knife River flint | never in bedrock; terrace and glacial gravels in ND; pieces 5 to 40 cm thick; quarried at least 13,000 years; carried to Ohio and Pennsylvania | SOURCED | Murphy 2014, [NDGS newsletter](https://www.dmr.nd.gov/ndgs/documents/newsletter/2014Winter/Winter2014KnifeRiverFlint.pdf) |
| Knife River flint distances | to Regina about 400 km; Saskatoon about 630 km; central Ohio about 1,720 km; Pennsylvania about 2,040 km | ESTIMATE | great-circle from about 47.35 N, 101.9 W (R9) |
| Related ND tool stones | Rainy Butte chert (much of it fossil wood), Taylor Bed silcrete, HS Bed flint | SOURCED | same NDGS newsletter |
| Cypress Hills quartzite and chert cobble gravel | typically 40 m, up to 80 m thick; SW Saskatchewan, off this map | SOURCED (secondary) | [Wikipedia Cypress Hills Formation](https://en.wikipedia.org/wiki/Cypress_Hills_Formation) (via R9) |
| Whitemud kaolin clay | up to 23 m thick; southern Saskatchewan | SOURCED (secondary) | [Wikipedia Whitemud Formation](https://en.wikipedia.org/wiki/Whitemud_Formation) (via R9) |
| Digging, deep shaft stand-in | about 0.67 t of chalk per person-day including hoisting from 14 m; about 142 antler picks per shaft | ESTIMATE from SOURCED (secondary, Low) | 2,000 t / (20 people x 150 days); [Wikipedia Grime's Graves](https://en.wikipedia.org/wiki/Grime%27s_Graves) (via R9) |
| Deepest ground frost, Saskatoon area | about 1.2 m, in cold winters with little snow | SOURCED | Bam et al. 2019, [ESSD](https://essd.copernicus.org/articles/11/553/2019/essd-11-553-2019.pdf) (via R9) |
| Flint formation depth | 5 to 10 m below the sea floor in soft chalk | SOURCED | Clayton, [Humberside Geologist 10](https://hullgeolsoc.co.uk/HG10-14.htm) |
| Bog iron renewal | workable again "within a few years" | SOURCED | [USGS OFR 03-346](https://pubs.usgs.gov/of/2003/of03-346) |
| Peat growth | about 1 mm per year | SOURCED (Project doc) | research/2026-10-14-sim-ecosystem-by-terrain.md |
| Rock-class shares, world (CHECK only) | sedimentary 68.1, metamorphic 13.9, volcanic 12.3, plutonic 5.6% | SOURCED | Wilkinson et al. 2001, [GSA](https://gsa.confex.com/gsa/2001AM/webprogram/Paper21256.html) |
| Transgression, evaporite, pyrite host rules | rules | SOURCED | [Transgression](https://en.wikipedia.org/wiki/Transgression_(geology)), [Evaporite](https://en.wikipedia.org/wiki/Evaporite), [Pyrite](https://en.wikipedia.org/wiki/Pyrite) |
| Limestone, chalk, coal setting rules | rules | ASSUMPTION | textbook geology, no source read |
| Number of sedimentary layers; sea-level history draws | 4 to 8; not set | ASSUMPTION | no regional source read |
| Number of former glacial lakes on the map; their levels | not set | ASSUMPTION | no count per area sourced; "thousands of km2" of Saskatchewan (Dale, no number) |
| Spillway width and depth draw within 1 to 4 km and 25 to 150 m | uniform draw | ASSUMPTION (shape only; range SOURCED) | no source links lake size to spillway size |
| Spillway wall slope profile | not set | ASSUMPTION | "steep sides" only; no angle sourced |
| Dead-ice patch share, buried ice thickness, kettle depth, kettle density | not set | ASSUMPTION | gap; Bluemle gives dates, not sizes |
| Melt-out year per dead-ice cell | between start and about 9 ka, earlier where debris is thin | ASSUMPTION (shape; endpoints SOURCED) | Bluemle (row above) |
| Lake-floor smoothing | not set | ASSUMPTION | drained floors are "flat"; no relief number |
| Chert-bearing share, pyrite amounts, fossil-wood chert rate, chance of off-map copper source | not set | ASSUMPTION | gaps |

## 6. Cost and performance
- Build: outcrop step is one comparison per cell per layer (ESTIMATE: 8 x 2.95 M = 24 M comparisons at 128 m, under a second in numpy; 2.95 M = (220,000 / 128)^2). Glacial steps are a few distance and fill passes on 2.95 M cells (ESTIMATE: seconds).
- Memory per cell: 1 + 2 + 1 + 1 + 2 + 2 = 9 bytes; about 27 MB at 128 m (ESTIMATE: 2.95 M x 9 B).
- Runtime near zero: deposits change only on dig events and item 31's slow ticks; dead-ice melt-out is a yearly check on a sparse list.
- **Lock-ins:** (1) named sub-stream seeding from day one; (2) glacial steps before river routing (changing the order later changes every river); (3) depth in metres, never cells; (4) 128 m cells (decision A1): a 1 km spillway is only 8 cells wide, so wall steepness is smoothed (see 8).

## 7. Test / yardsticks
- Spillway widths, depths and lengths on 100 seeds should all lie in the sourced ranges; bedrock outcrop should occur almost only on spillway walls and deep cuts.
- Tool stone on the plains should sit mostly in gravel bars, outwash and lag, not spread evenly; the share of cells with any tool stone should be far below the prototype's 22%. Report the number; no target.
- Dead ice should be gone everywhere by about 9 ka; forest-capable ground on dead-ice patches should exist by about 10 ka if climate allows (L3, item 33).
- Surface salt should be mostly sulphate crusts; chloride only at springs.
- Rock-class shares at the surface: report beside the world figures. On this template they will be almost all drift, which is a finding, not a fault.
- Far stone: Knife River flint found in camps should fall off with distance from the entry edge (archaeology: common at hundreds of km, rare at about 2,000 km). Check only.

## 8. Open problems for the owner
1. **Terrain list conflict.** Decision A4 (hard reality) plus A7 (52 N) plus revised A3 (no live ice) give a real Saskatchewan template with no mountains, volcano or snow peaks. The original brief listed "highlands, volcanic ground and snow peaks". Decide: keep the hard-reality plains (then the volcanic and mountain rules are off), or move or widen the template. Highest ground on a real 52 N map would be uplands such as moraine hills and plateaus, not peaks.
2. **Which longitude along 52 N?** Central Saskatchewan (no Lake Agassiz on the map) or near the Manitoba border (Agassiz's western shore on the east edge, 12 to 9 ka). Changes clay, wetland and travel. Not a research question.
3. **Local tool stone is scarce and cobble-only.** That is real. Combined with knowledge loss (item 29), some bands may lose good stone. The cobble abundance in till is not sourced (gap).
4. **Digging cost** has only a deep-shaft stand-in (Low). Erasmus 1965 or Ashbee and Cornwall 1961 are the next reads.
5. **Gaps:** Swan River chert, Saskatchewan ochre, Saskatchewan silicified wood, Saskatchewan brine springs, kettle and dead-ice sizes, glacial lake count and levels, spillway wall profile, Whitemud at 52 N.
6. **128 m cells smooth spillway walls.** A 150 m wall over one or two cells is about a 50 to 100% grade; the real profile is not sourced. Item 32 reads slope from cell heights, so wall cost depends on this.
7. **Freshwater shell** remains a gap.

**Decided (moved out of open problems):** template region (Saskatchewan plains, 52 N, A4 and A7); map edge open, so far stone and metal can arrive from outside (A5); no live ice, only what it left (A3 revised); 128 m cells (A1).

**Changed in research pass 2**
- Till thickness: ASSUMPTION replaced by 50 to 300 m (secondary) plus a 110 m local example.
- New deglaciation layer (3.1 step 5): drained lake floors, spillways, dead ice, deltas, dunes, with sourced sizes and dates.
- Mountain and volcanic steps switched off for this template; copper, tin and iron rock absent on this template.
- Salt: deep evaporite never exposed; crusts now carry `salt_kind` (sulphate vs chloride); Manitoba brine yields added.
- Knife River flint moved off-map: arrives only through the open edge; distances and 13,000-year quarrying added.
- Digging: Grime's Graves stand-in added (Low); frozen ground stops digging (1.2 m max frost).
- Memory recomputed for 128 m cells.

**Build spec for S2**
- *Inputs:* master seed; map 220 x 220 km; cells 128 m (1,719 x 1,719 = 2.95 M); latitude 52 N; start 12.0 cal ka; template "saskatchewan_plains"; `east_edge_agassiz` (on/off, Tyler's choice, default off).
- *Order:* basement (buried) then 4 to 8 seeded layers, then till (draw 50 to 300 m per area), then deglaciation layer (glacial lakes, spillways, dead ice, deltas, dunes), then river routing (item 31), then outcrop map, then surface deposits.
- *Rules:* evaporite placed below 500 m, never outcrops; mountain and volcanic steps off; spillway width uniform in 1 to 4 km, depth 25 to 150 m, scoured strip up to 10 km, one per drained lake from rim to lower ground; lake floors `lake clay`, flattened; delta sand where a river met a lake; dead-ice cells get `dead_ice_m` and `ice_out_year` between start and 9 ka (thin debris first); dune sand on exposed delta or outwash sand under the item 33 wind directions; crust salt `salt_kind = sulphate` by default; tool stone only as cobbles in till, outwash and gravel bars; no Knife River flint on the map.
- *Sourced numbers to use:* 50 to 300 m drift; 1 to 4 km, 25 to 150 m spillways; 10 km scoured strip; Qu'Appelle 400 km / 2.5 km / 160 m as the upper size check; Lake Regina under 1,000 years; dead ice gone by about 9 ka; frost 1.2 m; salt yields 30 gal per bushel, 2 bushels per kettle-day.
- *Stays ASSUMPTION (flag in the run log):* lake count and levels, spillway size draw shape, wall profile, dead-ice share and thickness, kettle depth, cobble abundance, sulphate default.
- *Output fields:* `rock_unit`, `drift_m`, `surface_kind`, `glacial_form`, `dead_ice_m`, `ice_out_year`, deposit list, spillway list, glacial lake list.
