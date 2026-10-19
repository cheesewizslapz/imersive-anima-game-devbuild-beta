# 23. Boats, navigation and water travel

## 1. What it is
People can cross and travel on the region's rivers, lakes and wetlands with craft they build themselves: a log raft, a dugout canoe (a hollowed log) or a hide boat (a skin stretched over a bent-wood frame). Each craft is a real object that costs wood, hide, cord and many hours to make, wears out, and can be lost. Being on water also brings new dangers: capsizing, cold water and drowning. Sea-level rise at the end of the ice age is NOT part of this design. It is parked as a later slow climate event (stage S9) and will be designed separately.

## 2. Why it matters to the sim
- Rivers and lakes are already in the land layer, but today they are only a water source and a fish stock. Without craft, a big river is a wall: bands on either side never meet, and the far side's food is unreachable.
- Water is the cheapest way to move heavy loads before animals are tamed. A dugout carries far more than a person can (see Numbers), so boats change how far a band can move stores, stone and people.
- Over generations, leaving boats out means: no river-linked contact networks, no lake-centre fishing, no downstream trips for stone, and no drowning deaths. Lake and river bands would look like dry-land bands that happen to live near water.
- Today the sim fakes boats as one catalog entry ("boat", fishing x1.3, "faster travel along water"). That multiplier is a dial. This design replaces it with access and physics.

## 3. Mechanism

**3.1 Craft are objects, not knowledge alone.** A person may KNOW how to make a craft (L6 knowledge, with a skill level 0 to 1). A craft only exists once someone spends the time and materials. Each craft record holds: kind, owner household, length, capacity (kg), condition (0 to 1), cell where it lies.

**3.2 The three early kinds (all emerge; none is given).**
| Kind | Needs known | Materials taken from cells | Labour |
|---|---|---|---|
| Log raft | cordage | 4 to 8 dry logs (wood stock; ASSUMPTION, no raft hull survives and no experiment was read), cord | ASSUMPTION (see table) |
| Dugout | flint (chipped stone) tools, fire for burn-out; must still be discovered (Tyler C5) | one straight trunk big enough; fuel | SOURCED range (see table) |
| Hide boat (bull-boat type) | sewing or lashing, hide working | one large hide, bendable saplings (willow) | ASSUMPTION |

A dugout can only be started where the wood layer holds a trunk of the needed size. Tree size per cell is not modelled yet (Open problems).

**3.3 Building is a long task.** "build" already exists as a task. A boat build is a multi-day job that keeps its progress (person-hours done / person-hours needed). Several people can work at once. Unfinished work stays at the site. Dugout burn-out uses the fire task and fuel. Felling cost is not in the sourced hours and must be added from the wood-cutting rate.

**3.4 Using a craft.**
- Crossing: a person or party at a river cell with a craft crosses in one short step instead of the river blocking the path. Without a craft, a person can wade where depth allows, or swim (risk, below).
- Travel: a party paddles along water cells. Speed on still water is the paddling speed. Downstream adds the current, upstream subtracts it. If the current exceeds paddling speed, upstream travel is impossible and the party must walk or line the boat from the bank.
- Carrying: load is capped by craft capacity, not by body carry limits. This is what makes boats worth the labour.
- Fishing from a craft: the fisher can reach open-water cells (lake centre, deep pools) whose fish stock shore fishers cannot reach. There is no catch multiplier. The gain comes only from reaching more, and fresher, fish stock.

**3.5 Wear and loss.** Condition falls each day of use and each season left out (rate ASSUMPTION; sourced lifespans exist only for later bark and skin boats). A craft at condition 0 is gone. A hide boat can be punctured (Pryor's bull boats served about two weeks before one was holed; see Numbers). A capsized craft may be lost downstream.

**3.6 Danger on water.** Each day on water, a capsize chance applies. It rises with wind (read from the daily weather, Tyler B2), current speed, load, and falls with the paddler's boat skill. Research pass 2 gives the shape, not a forager rate:
- Capsizing caused 57% of deaths in modern Canadian unpowered boats; cold was a factor in at least 38% of all boating immersion deaths (R8). So the capsize itself matters less than how cold the water is.
- Boaters with under about 20 hours of experience were at higher risk (Ohio, R8). So boat skill below about 20 practice hours should carry much higher capsize risk.
- Wind comes from the daily weather generator (R5): Saskatoon hourly wind is mostly 13 to 15 km/h (median), 99th percentile 35 to 44 km/h, highest in April and May; about 30 days a year have at least one hour above 40 km/h (Regina 75, Prince Albert 10, so open prairie is far windier than parkland). A round hide boat (bull boat) is the craft most at risk from wind; a dugout less so. No measured wind-to-capsize link exists for any of these craft (ASSUMPTION).
- Modern whitewater deaths (0.86 per 100,000 user-days, about 1 in 116,000 per day) are a **floor only**: they come with helmets, flotation vests and rescue. Pre-contact risk should come out clearly higher.
On capsize, each person rolls in this order:
1. Cold shock in the first minute (gasping, inhaling water). Risk rises as water temperature falls.
2. About 10 minutes of useful movement before cold disables the limbs. A swimmer near shore or able to right the craft survives.
3. If still in the water, about 1 hour before cold-water unconsciousness.
Swimming is a skill learned by practice and play (see item 26). The Andamanese, who used light canoes, "easily right an overturned canoe, bale it out, and get in again, even in a rough sea" (Radcliffe-Brown 1922). Skill, not luck, should decide most outcomes.

**3.6b Open-water season.** Boats work only on open water. Natural rivers at about 52 to 53 N are ice-affected from about November 5 to 9 until about April 12 to 21 (155 to 168 days); lakes freeze over about mid-November to early December and clear about May 1 to 15 (R5, ECCC gauges and Hydrological Atlas). Rivers freeze later and clear earlier than lakes. Just after freeze-up, nets could not be set for about 10 days (Ojibwa, R3), because ice is too thin to walk on and too thick to paddle through. Spring and autumn water is coldest, so the sourced cold-water steps above are most deadly then. Ice dates should come out of the daily weather and an ice model (design 32), not be set; the dates here are checks.

**3.6c Knowledge can be lost.** The Inughuit (NW Greenland) lost kayaks and umiaks around the 17th century when cut off, and got them back about 150 to 250 years later from Baffin Inuit migrants, not by reinventing them (Stern 2009, via R8). Boat-making knowledge lives in people like any other skill (design 29); if its holders die untaught, it goes.

**3.7 Navigation.** On rivers and lakes no special skill is needed beyond knowing the route. Routes and landing places are stored in spatial memory (item 25). Open-sea navigation is out of scope until the coast exists.

**3.8 How boats get invented.** The existing discovery rule applies: prerequisites known, materials present, felt pressure. Pressures that point at craft: a band whose scouts saw people or rich ground across a river they could not cross (memory of "blocked by water"), fish seen out of reach, a heavy load to move along a river. No rule says "build boats".

## 4. Plugs into
- **L2 Land:** reads river cells, discharge, slope (for current speed), lake cells, water temperature (needs a seasonal water-temperature field; see Open problems).
- **L3 Living nature:** reads wood (trunk size), game (hides), fish stock by cell; boat fishing draws from open-water cells.
- **L4 Bodies:** cold-water injury and drowning deaths; paddling energy cost.
- **L5 Minds:** memory events "blocked by water", "capsized", "drowned (who)"; fear of water as a learned omen.
- **L6 Knowledge:** raft, dugout, hide boat, swimming as skills with levels.
- **L7 Society:** river travel widens contact and gathering range; boats are household property and can be lent or exchanged.
- **Strands:** energy (paddling cost), materials (wood, hide, cord), space and movement, memory.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Earliest dated dugout | Pesse, Netherlands, 8040 to 7510 BC (about 10,000 years ago) | SOURCED | [Wikipedia: Pesse canoe](https://en.wikipedia.org/wiki/Pesse_canoe) |
| Pesse size and wood | 298 cm long, 44 cm wide, one Scots pine log; tool marks likely flint or antler | SOURCED | same |
| Pesse works as a boat | replica built 2001 by J. Beuker was paddled successfully | SOURCED | same |
| Dugout labour (20 ft white pine) | at least 3 people, 6 to 8 h/day, 17 days = 306 to 408 person-hours, plus about 40 h to grind 5 adzes; excludes felling | SOURCED (Project doc) | [PA Historical and Museum Commission](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/), via research/2026-10-14-sim-survival-numbers.md |
| Dugout labour (16 ft pine) | about 450 person-hours | ESTIMATE (Project doc) | 10 people x 3 h x 15 days, same Project doc |
| Burn-out pace | burns of 2 to 4 h each morning; under 0.75 inch of char removed per day | SOURCED (Project doc) | PA experiment, via research/2026-10-14-sim-era1-stone-to-neolithic.md |
| Paddling speed, large dugout | up to 5.5 km/h paddling; 5.4 km/h average over all stretches | SOURCED | [Tichý 2025, EXARC Journal](https://exarc.net/ark:/88735/10786) |
| Paddling speed, 7.5 m dugout, 5 crew, open sea | about 5 km/h | ESTIMATE | 225 km in "more than 45 hours" = 225/45 = 5.0 km/h or less; [Reuters via Baird Maritime, Kaifu et al. 2025](https://www.bairdmaritime.com/work-boat-world/research-environment-training/feature-scientists-replicate-ancient-seafaring-with-rudimentary-canoe) |
| Paddling hours per day | 6 h | ASSUMPTION | no source read for sustained daily paddling; flagged |
| Still-water day range | about 30 km | ESTIMATE | 5 km/h x 6 h |
| Capacity, 11.5 m dugout | at least 1,500 kg (the source's figure) | SOURCED, VERIFY | Tichý 2025 states "at least 1500kg" at 70 kg per person. Its parts do not add up to that total: 20 crew x 70 kg = 1,400 kg, and the extra load is described both as "at least 400kg" and as "at most 400kg" (6 persons x 70 kg = 420 kg). Crew plus 400 kg would be 1,800 kg. Use 1,500 kg as the safe floor; 1,800 kg is an unconfirmed upper reading |
| Capacity, umiak (skin boat) | 7.3 m, about 68 kg, up to 15 people; skins last 2 to 3 years | SOURCED (Project doc) | era1 doc citing [Wikipedia: Umiak](https://en.wikipedia.org/wiki/Umiak) |
| Capacity, Pesse-size dugout | 1 person plus small load | ASSUMPTION | Judgement from the sourced 44 cm beam (fits one seated paddler); no arithmetic and no load test found |
| Hide boat (bull boat) | one bull bison hide on a willow frame; about 4 ft across, 18 in deep, about 30 lb; "serviceable for short trips" | SOURCED | [Wikipedia: Bullboat](https://en.wikipedia.org/wiki/Bullboat) |
| Hide boat use | Mandan "compact" model carries one or two persons across a river | SOURCED | [lewis-clark.org](https://lewis-clark.org/?p=980) |
| Hide boat life | Pryor's two bull boats (7 ft 3 in across) ran rapids dry, then one was holed after about two weeks | SOURCED | same |
| Hide boat build time | 1 day for 2 people once the hide is prepared | ASSUMPTION | no source gives build time; flagged |
| Raft build time | 1 to 2 days for 2 people | ASSUMPTION | no hull survives; no experiment read |
| Cold shock / incapacitation / hypothermia | about 1 minute / about 10 minutes / about 1 hour (the 1-10-1 rule) | SOURCED | [McGill OSS on Giesbrecht](https://www.mcgill.ca/oss/article/medical-did-you-know/professor-popsicles-physiological-proof) |
| Submersion to heart and breathing stop | about 130 s; resuscitation near zero by 27 min, about 66 min if water below 6 C | SOURCED | [Tipton 2019, Proc Physiol Soc 44](https://www.physoc.org/?p=81700), citing Tipton and Golden 2011 |
| Capsize chance per day | function of wind, current, load, skill, water temperature | ASSUMPTION (shape partly sourced, below) | no forager or pre-modern capsize rate found (R8 gap 10) |
| Canoe share of recreational boating deaths, Canada 1991 to 2008 | 566 of 2,572 (22%); kayak about 3.5% | SOURCED, modern gear stand-in | [Canadian Red Cross and Transport Canada 2011](https://cdn.redcross.ca/prodmedia/crc/documents/3-3-4_2011_boating_fnl.pdf) (R8). Flotation vests, modern boats |
| Cause of death in unpowered boats | capsizing 57%; falling overboard 15% | SOURCED, modern stand-in | Same |
| Cold as a factor in boating immersion deaths | at least 38% | SOURCED, modern stand-in | Same |
| Deaths wearing a flotation vest properly | 16% | SOURCED, modern stand-in | Same |
| Season of boating deaths | 87% May to October; unpowered boats 9% in March and April | SOURCED, modern stand-in | Same. Reflects modern use season as much as risk |
| Whitewater death rate | 0.86 per 100,000 user-days (about 1 in 116,000 per day) | SOURCED (rate); ESTIMATE (1 in 116,000 = 100,000 / 0.86) | American Whitewater, Wittmann 2000 data, via R8. Floor only: helmets, vests, rescue |
| All boating, Ohio | 0.9 fatal incidents per million boat-operator hours; canoes and small craft higher than motorboats; under 20 h experience riskier | SOURCED (abstract), modern stand-in | [Molberg et al. 1993, Public Health Rep. 108:340](https://pmc.ncbi.nlm.nih.gov/articles/PMC1403385/) (R8) |
| Inexperience threshold for higher risk | about 20 hours | SOURCED (direction), modern | Same. Use as the skill level below which capsize risk is much higher |
| Hourly wind, Saskatoon | median 13 to 15 km/h; 90th percentile 24 to 32; 99th 35 to 44 (highest April and May); Weibull shape k 1.95 to 2.23 | SOURCED (computed from ECCC hourly data 1991 to 2010) | R5 (2.3) |
| Days with any hour above 40 km/h | Saskatoon 29.6; Regina 74.9; Prince Albert 10.1 a year | SOURCED | [ECCC normals](https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120), via R5 |
| Wind's effect on hide boat or dugout capsize | not found | ASSUMPTION | No source links wind speed to capsize for any craft |
| River ice-affected season, natural rivers | starts about Nov 5 to 9, ends about Apr 12 to 21; 155 to 168 days | SOURCED (computed from ECCC gauge flags) | R5 (2.8): North Saskatchewan at Prince Albert 1911 to 2023; Carrot River; South Saskatchewan before dams |
| Lake freeze-over / ice-free, central Saskatchewan | about Nov 15 to Dec 1 / about May 1 to 15 | SOURCED (map read by eye, about plus or minus 1 week) | Hydrological Atlas of Canada 1978, Plate 19, via R5 |
| No net-setting after freeze-up | about 10 days | SOURCED | [Hopper and Power 1991, Arctic 44(4)](https://pubs.aina.ucalgary.ca/arctic/Arctic44-4-267.pdf) (R3) |
| Boat knowledge lost and regained, Inughuit | lost about 17th century; back about 150 to 250 years later by contact | SOURCED (encyclopedia) | Stern 2009 via [Wikipedia: Inughuit](https://en.wikipedia.org/wiki/Inughuit) (R8) |
| Water temperature by season | not set | ASSUMPTION | No water temperature series read. Spawning cues (pike about 9 C, walleye 6 to 10 C; R2) show spring water passes through these values after break-up |
| Craft wear per day / per idle season | not set | ASSUMPTION | only later bark/skin lifespans sourced (bark canoe about 2 years; umiak skins 2 to 3 years, Project era1 doc) |
| Current speed | from L2 discharge and slope | ASSUMPTION (method only; no value yet) | needs a channel formula and roughness; open problem |

## 6. Cost and performance
- Craft count is small (a few per band). A list of craft records per band costs almost nothing.
- Capsize and crossing checks run only for people on water that day.
- Current speed per river cell can be computed once at world build and stored as one float per river cell (cheap).
- Lock-in risk: if travel is later done on a coarse "region graph" instead of cells, water routes must be edges in that graph. Design the route memory (item 25) to hold water legs from the start.
- Removing the current "boat x1.3 fishing" multiplier changes fishing results. Old runs will not match new ones.

## 7. Test / yardsticks
- First craft appear only in bands that live by water and felt a water pressure. Count how many bands ever build one and when.
- Dugout builds should take a band a week or more of spare labour (Project survival doc: a canoe eats 3 to 7 days of a 40-person band's spare time).
- River-linked bands should show more contacts and longer goods chains (item 27) than dry-land bands.
- Drownings should cluster in spring and autumn cold water and among people with little boat practice (direction from the Canadian and Ohio data, R8), and no boat trips should happen on frozen water.
- Drowning deaths should exist but stay a small share of deaths. Modern global drowning data (64% of drowning deaths under age 30, 25% under age 5; Tipton 2019) are a pattern check for age, not a target.
- Determinism: same seed gives the same capsizes.

## 8. Open problems for the owner
1. **Sea-level rise is parked** to S9 as a later climate event. The region has no coast yet, so open-sea travel is out of scope.
2. **Decided (Tyler B2): real daily weather, with systems rolling across the map.** Daily wind now has sourced numbers (R5) and open-water dates exist as checks. Still missing: a seasonal water-temperature series, and an ice-growth model (design 32).
3. **Tree size per cell is not modelled.** Dugouts need a trunk of a given diameter. Without it, any forest cell would do, which is too easy.
4. **Current speed is not computed.** **Decided (Tyler A6): rivers are exact lines.** Current speed can be stored per river line segment, but turning discharge and slope into metres per second still needs a channel formula with a roughness number that would be an ASSUMPTION.
5. **Big unsourced rows:** raft and hide-boat build time, capsize rate, wind-to-capsize link, craft wear. The capsize data found are modern Canadian and US figures with flotation vests and rescue; they give the shape (cold water and inexperience matter most) and a floor, not a rate.
6. **Decided (Tyler C5): a dugout needs flint tools and fire, and must still be discovered.** No ground adze required, matching Pesse's flint or antler marks.
7. **The existing catalog entry "boat"** (dugout, fishing x1.3) is a dial and should be retired when this is built.
8. **Ice-age winds.** Saskatchewan dune evidence shows easterly to southeasterly winds from about 13,000 to 9,000 years ago, reversing today's south, west and northwest winds (R5). This changes which shore of a lake gets the waves. The ice edge is 400 to 700 km north of the map (decisions, A3 revised), and the strongest off-ice winds were found within about 150 km of it, so the strength at the map is unknown (ASSUMPTION).

**Gaps still open:** pre-modern capsize or drowning rate (try Greenland demography 1700 to 2000, R8 gap 10); wind-to-capsize link; water temperature series; raft and hide-boat build hours; craft wear rates; tree size per cell; channel roughness.

**Changed in research pass 2**
- Capsize row: still ASSUMPTION, but now with sourced shape from modern Canadian data (canoes 22% of boating deaths, capsizing 57% in unpowered boats, cold a factor in at least 38%), Ohio (under 20 h experience riskier) and a whitewater floor (0.86 per 100,000 user-days). All marked modern-gear stand-ins.
- Wind inputs sourced from R5 (hourly percentiles, Weibull shape, windy-day counts).
- New open-water season section (river and lake ice dates, 10-day freeze-up gap) and knowledge-loss note (Inughuit).
- Open problems 2, 4 and 6 updated or closed by Tyler's decisions B2, A6 and C5; new problem 8 on ice-age winds.
