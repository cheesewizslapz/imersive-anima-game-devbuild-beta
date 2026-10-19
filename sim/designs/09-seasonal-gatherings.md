# Design 09: Seasonal gatherings between bands (DRAFT, first version kept simple)

Date 2026-10-14. Layers: L3 Living nature (food peaks), L5 Minds (memory of places), L7 Society (contact, pairing, barter), movement strand (physics.py). Links to Design 01 (language), 07 (ritual) and 08 (labour).

## 1. What it is
Now and then several bands come to the same place at the same time because there is so much food there that a crowd can eat for a while: a fish run, a ripe berry or nut patch, a herd that can be driven. While they are together, young people find partners from other bands, people swap goods, stories, words and know-how, and old quarrels flare or get settled. When the food runs low the crowd breaks up again. Nobody sets a date. People go because they remember finding plenty and people there before.

## 2. Why it matters to the sim (the owner's reason)
**The owner's reason, recorded as given:** bands are deliberately spread far apart, so each one is a small, isolated gene pool. Left alone it inbreeds and collapses. Gatherings are the pressure valve: partner exchange keeps bloodlines healthy. They are also the crossing point where language and knowledge pass between bands.

The research backs the size of the problem. In a people-only population model, groups under 40 were not viable over 400 years. The smallest viable size ran from 40 to 140 depending on marriage rules: 40 to 60 was enough only when marriage rules were no stricter than a basic incest taboo, and stricter rules pushed it up toward 140. About 150 was viable even under the strictest rules and harshest death rates tested (White 2017, read 2026-10-14). A band of 30 to 40 is below that line on its own. Real foragers met the line by joining up: periodic aggregations of 150 to 180 recur across 339 societies (Hamilton et al. 2007), which is about the size White found safe. Without gatherings, expect slow inbreeding (the sim already makes children of related parents frailer, `kid.frail`), random band extinctions, and languages that drift apart until no band can talk to another.

## 3. Mechanism (version 1, simple)
**What each person holds (no new store):** memories, already in the private memory list, of type `plenty_place` (a cell, the day of year, the food type, how much) and `met_people` (a cell, the day, which band). A gathering place is any cell that has both in someone's memory. (Storage: these two are kind flags on the person's item 25 place records, as set out in the combined scouting design, item 32 section 3.9; no separate list.)

**What each band holds (new, small):** `places`: the union of its living members' plenty-and-people memories, each with cell, food type, day of year last seen, and how many people were there. Rebuilt when members die or join, so a band can forget a place when its last rememberer dies.

**Steps:**
1. **A place earns a memory (event).** When a forager or scout is in a cell where food far exceeds what their own band could eat (a fish run, a ripe patch), they store `plenty_place`. When they meet people from another band there, they store `met_people`. Nothing is preset; places with real seasonal peaks will be remembered again and again because the peak returns.
2. **Expectation, not calendar.** As the day of year nears a remembered peak, the memory comes to mind (cue: the season and food type). This is the same memory recall already used for "winter hunger". If last year's run failed or nobody came, that memory weakens. A place stays a gathering place only while it keeps paying off.
3. **Can it feed a crowd? (physics, every time).** On arrival, and each day after, the sim checks the real food stock within the daily foraging radius (5.75 km) of the place against what everyone present eats (about 2,450 kcal per person per day). If the stock cannot feed the people present for at least a few days, there is no gathering, just a short visit.
4. **Go or not (task choice, per band and per person).** The trip is scored like any move: expected food at the place, plus social pull (unpaired adults, kin living in other bands, goods to swap, curiosity), minus walking days (band moves about 11 km per day; a party of fit adults about 20 km per day), minus food eaten on the way, minus fear of strangers or enemies. A whole band can move there, or only a party goes (unpaired youths, people with kin elsewhere). That partial split is normal fission-fusion, not a special rule.
5. **While together (each day).** The existing between-band steps run with all bands present treated as overlapping: encounters (`_encounter`), pairing (the `_pair_up` pool includes everyone present who is eligible), barter, teaching between bands (L6), word copying (Design 01, weighted by time together), story and practice sharing (Design 07), conflict. Big communal hunts become possible because many hands are present (Design 08: drives change the task facts).
6. **Where the new pair lives.** After pairing, the pair joins whichever band their utility prefers (kin present, food, bonds). No rule says who moves. (Dyble et al. 2015, already in project research: both sexes choose where to live.)
7. **Break up (emergent).** Each day, if food per head at the place falls below what a person expects back home, bands leave. Length of the gathering falls out of food and crowd size.
8. **Messengers (version 2, not now).** At the Bunya gatherings, message sticks and smoke signals carried invitations. A band that knows another band's camp could send a runner. Deferred: it needs knowledge of where the other band is now.

**What replaces what:** the current `_marriage_migration` step teleports an unpaired person to any friendly known band on the map, with no walking and no knowledge of where that band is. **Decided (Tyler F2): teleport rules are removed in the same change that adds walking and gatherings.** Partners are found where people actually meet.

**Which real food peaks could feed a crowd (from research pass 2, R2, R3, R5).** Nothing below is a gathering rule. These are the stocks that, if the living-nature layer holds them with the right timing, can pass the step 3 crowd check:
- **Fish spawning runs, spring.** Pike spawn when water first reaches about 9 C, walleye at 6 to 10 C running up tributaries, white suckers in April and May; this is just after river break-up (about April 12 to 21 on natural Saskatchewan rivers; lakes clear about May 1 to 15). Spring is the high-return window: boreal Cree net fishing gave 3,180 to 9,680 kcal per hour in spring against 1,060 in winter; a Great Basin spawning-run gill net gave 33,600 to 69,600 kcal per hour. Both figures used nets, which bands do not start with; with spears and bare hands the return will be lower (no number).
- **Fish, autumn.** Lake whitefish spawn September to January at night in 2 to 4 m of water; a boreal Cree net gave about 6,390 kcal per hour in fall, and one Mistassini man dried about 1,000 whitefish for winter. An autumn run feeds both a crowd and the winter store.
- **Bison rut, summer.** Bison groups merge from winter units of 10 to 50 (mean 20) to summer rut groups of 19 to 480 (mean 175) (Yellowstone stand-in). A big summer herd is the one large-animal crowd that pre-horse drives could exploit. At 12,000 years ago the animal is Bison antiquus; modern group sizes are a stand-in.
- **Waterfowl moult.** Flightless moulting ducks can be driven, but the Great Basin return was only 561 to 1,317 kcal per hour, well below single-duck hunting (1,975 to 2,709). Breeding ducks average about 11.6 pairs per km2 in the prairie provinces. No numbers were found for autumn staging flocks or goose density, so whether waterfowl alone can hold a crowd is a GAP.
- **Drives in general.** Pronghorn drives return 1,161 to 1,887 kcal per hour per person and jackrabbit drives 628 to 4,243, far below a single stalk after an encounter (15,725 to 31,450 for pronghorn). Drives pay because they are reliable and use many hands, which is why they pull bands together, not because they are fast.

## 4. Plugs into
- **Reads:** L3 food stocks by cell and season; L1 day of year; L5 memories (plenty_place, met_people), bonds, traits; L7 contacts, relations, unpaired days; physics.py distances and speeds.
- **Writes:** L7 band locations (moves), membership (pairs moving), contacts, relations, barter; L5 memories; L6 knowledge spread; Design 01 word copying; Design 07 practice spread.

## 5. Can bands 15 to 50 km apart actually find a gathering? (reach check)
**Walking is not the problem.** Meeting halfway between two bands 15 to 50 km apart means 7.5 to 25 km each way. A band at 11 km per day needs 0.7 to 2.3 days; a party at 20 km per day needs 0.4 to 1.3 days (ESTIMATE, plain division). Real people went much further: Bunya gatherings drew groups from up to about 450 km away.

**Finding each other is the problem.** I read the current code (`sim.py` `_scout`, lines 572 to 600, and `_contacts_and_encounters`, lines 1291 to 1310):
- Bands meet by chance only when camps are within 2 foraging radii (11.5 km). Bands placed 15 to 50 km apart never meet this way.
- A scout walks a straight line in a random direction, 1 to 3 days out (20 km per day), and checks for other bands **only at the end of each day's march** (at 20, 40 and 60 km). It finds a band only if that point lands within 5.75 km of the other band's camp.

I worked out the chance one scouting trek finds a band at each distance (script in the scratchpad, plain geometry, out-days equally likely 1, 2 or 3):

| Distance to other band | Chance per trek, current code | Chance per trek if the whole path were checked |
|---|---|---|
| 12 km | 0% | 15.9% |
| 15 km | 5.2% | 12.5% |
| 20 km | 9.2% | 9.3% |
| 25 km | 4.0% | 6.3% |
| 30 km | **0%** | 4.1% |
| 35 km | 1.6% | 3.5% |
| 40 km | 3.1% | 3.1% |
| 45 km | 1.4% | 2.1% |
| 50 km | **0%** | 1.2% |

**Gaps flagged:**
1. **Blind rings (a bug in effect).** Because only end-of-day points are checked, bands at 11.5 to 14.25 km, 25.75 to 34.25 km and 45.75 to 54.25 km can never be found by scouts. A band 30 or 50 km away is invisible forever. Fix: check every cell along the day's path (cost is small: about 300 cells per day at 64 m; about 150 at 128 m, since a path is a line and halves its cell count when cells double in width). The fix is now part of the one combined scouting design in item 32, section 3.9 (least-time path, whole-route detection at 5.75 km, sightings written to item 25 place memory).
2. **Even fixed, contact is slow at range.** At 50 km about 1 trek in 80 finds the band (1 / 1.2%); at 30 km about 1 in 24; at 15 km about 1 in 8 (ESTIMATE). How many treks a band makes per year is not set by any source; it comes from the task scores.
3. **A found band moves.** Bands move about 10 times a year, about 27 km each (Binford via Kelly). A camp found in spring is gone by summer. This is exactly why fixed places matter: **a fish run or a nut grove does not move, bands do.** Remembered plenty places are the only stable way for far-apart bands to keep meeting. The design leans on that.
4. **Detection radius.** Using the other band's foraging radius (5.75 km) as "you walk into their land and meet them or their signs" is reasonable, but smoke, tracks and old camps may be noticed further off. No source found; it is the 5.75 km figure reused, ASSUMPTION for this purpose.
5. **Map size. Decided (Tyler A1, A2): 220 km map at 52 N with 128 m cells.** Bands 15 to 50 km apart fit. The check can run once that map is built. With an open map edge (A5), outside populations can also send travellers, so some contact comes from beyond the map.

## 6. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Residential group / winter-camp aggregation / periodic aggregation | 14 to 17 / 50 to 60 / 150 to 180 | SOURCED | Hamilton et al. 2007 via Kelly 2013 ch.7, in project `sim-forager-densities-for-checking.md` section 4 |
| Hadza camps | 20 to 30, over 100 in berry season | SOURCED | Project `sim-believable-human-behaviour.md` 6.1 (Wikipedia: Hadza) |
| Great Basin Shoshone | periodic aggregation for antelope and jackrabbit drives; information exchange and marriages arranged | SOURCED | Kelly ch.7, in project densities doc |
| Jackrabbit drives | several, usually distant, groups; a few dozen people with net fences could take thousands of rabbits | SOURCED | [Oregon History Project, LaLande](https://www.oregonhistoryproject.org/articles/desert-cultures/) |
| Subarctic | several local bands came together in summer at rich fisheries | SOURCED | Canadian Encyclopedia, in project densities doc |
| Bunya nut gatherings, Queensland | bumper crop about every 3 years; groups came up to about 450 km; invitations by message stick and smoke; feasts, marriages, disputes settled, songs and knowledge swapped | SOURCED | [Queensland Museum](https://www.museum.qld.gov.au/learn-and-discover/ask-an-expert/question-of-the-month/giant-pine-nut/) |
| Pre-horse bison drives | about 100 animals per drive at Head-Smashed-In; several hundred people gathered at big kills | SOURCED | Project `sim-pass2-game-and-pre-horse-plains.md` section 3 |
| Minimum viable people-only group | under 40 not viable; 40 to 140 depending on marriage rules (40 to 60 only with rules no stricter than an incest taboo); about 150 viable under all rules tested | SOURCED | [White 2017, JASSS 20(4)9](https://www.jasss.org/20/4/9.html), Discussion and Table 6, re-read 2026-10-14 |
| Wobst 1974 mating network | 79 to 332 people between two partners; mean maximum band 175 to 475 | SOURCED | Same page, describing Wobst |
| Food a crowd of 150 eats per day | about 367,500 kcal | ESTIMATE | 150 x 2,450 (project band average) |
| Same, in bison | about 1.6 bison per day | ESTIMATE | 367,500 / 233,000 kcal per bison (project pass2 energy doc) |
| One 100-bison drive feeds 150 people for | about 63 days, before spoilage | ESTIMATE | 100 x 233,000 / 367,500 |
| Same crowd, in fish | about 650 walleye-sized fish per day | ESTIMATE | 367,500 / 560 kcal (midpoint of 420 to 700 kcal per 1.5 kg fish, project pass2 doc) |
| Foraging radius / band speed / scout speed and days | 5.75 km / 11 km per day / 20 km per day, up to 3 days | SOURCED / ESTIMATE / ESTIMATE | physics.py |
| Camp moves | about 10 per year, about 27 km each | SOURCED | Binford 2001 via Zhu 2021, physics.py |
| Scout find chances | table in section 5 | ESTIMATE | Geometry from physics.py numbers |
| Pike / walleye / white sucker spawning | water first at about 9 C / 6 to 10 C, up tributaries / April to May, shallow water and streams | SOURCED (tertiary) | Wikipedia species pages, via research pass 2 R2 (2.9) |
| Lake whitefish spawning | September to January, at night, 2 to 4 m deep | SOURCED (tertiary) | [Wikipedia: Lake whitefish](https://en.wikipedia.org/wiki/Lake_whitefish), via R2 |
| River ice ends (natural rivers, central Saskatchewan) | about April 12 to 21 (sd about 7 days) | SOURCED | ECCC hydrometric ice flags, North Saskatchewan at Prince Albert 1911 to 2023; South Saskatchewan at Saskatoon before dams, computed in R5 (2.8) |
| Lake ice-free date, central Saskatchewan | about May 1 to 15 | SOURCED | Hydrological Atlas of Canada 1978, Plate 19, read by eye (R5) |
| Cree net fishing return by season | winter 1,060; spring 3,180 to 9,680; summer 2,260 to 5,320; fall 6,390 kcal per hour | SOURCED | Winterhalder 1981, via [Kelly 2013 Table 3-4](https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge) (R2). 20th-century nets: a stand-in |
| Spawning-run fishing, Great Basin | trout by gill net 33,600 to 69,600; minnows by basket scoop 5,200 to 241,000 kcal per hour | SOURCED | Lindström 1996, via Kelly 2013 (R2). Nets and baskets: a stand-in |
| Work-hours for a crowd of 150 to eat from a spawning run | about 5 to 11 net-hours a day (spawning-run gill net); about 38 to 116 hours a day at Cree spring rates | ESTIMATE | 367,500 / 69,600 = 5.3; / 33,600 = 10.9; / 9,680 = 38; / 3,180 = 116. Assumes nets |
| Sustainable fish yield, northern lakes | 1 to 3 kg per ha per year (walleye about 1) | SOURCED | P2-game, via R2 (2.9) |
| Whole-year yield of a 1,000 ha lake, as crowd-days | about 1 to 3 days of food for 150 people | ESTIMATE | 1,000 to 3,000 kg x about 373 kcal/kg (560 kcal per 1.5 kg fish, project pass2 doc) = 0.37 to 1.12 million kcal; / 367,500 = 1.0 to 3.0. Shows a run must draw fish from a big water area; a single small lake cannot hold a long gathering |
| Bison groups, winter vs summer rut | winter 10 to 50 (mean 20); rut 19 to 480 (mean 175) | SOURCED | McHugh 1958 via [Meagher 1973, ch. 4](https://npshistory.com/series/science/1/chap4.htm) (R2). Yellowstone, modern bison: stand-in for Bison antiquus |
| Breeding ducks, prairie provinces | about 11.6 pairs per km2 (10 species); mallard 3.1 | SOURCED | Vermeer 1972, via P2-game (R2) |
| Duck drives during the moult vs single ducks | 561 to 1,317 vs 1,975 to 2,709 kcal per hour | SOURCED | Simms 1987, via Kelly 2013 Table 3-4 (R2) |
| Cree waterfowl hunting | before break-up 720; after break-up 1,980; before freeze-up 1,190 kcal per hour | SOURCED | Winterhalder 1981, via Kelly 2013 (R2) |
| Autumn staging flocks, goose density | not found | ASSUMPTION (gap) | R2 gap 8 |
| Pronghorn drive / jackrabbit drive / pronghorn single stalk after encounter | 1,161 to 1,887 / 628 to 4,243 / 15,725 to 31,450 kcal per hour per person | SOURCED | Simms 1987, via Kelly 2013 Table 3-4 (R2) |
| Person-hours a day for a crowd of 150 on pronghorn-drive returns | about 195 to 317 | ESTIMATE | 367,500 / 1,887 = 195; / 1,161 = 317. About 1.3 to 2.1 hours per person present |
| Nunamiut autumn drying camp | one family plus 15 dogs, 39 days each autumn | SOURCED (check only) | Binford 1978 via [Soulier 2021, PLOS ONE](https://pmc.ncbi.nlm.nih.gov/articles/PMC7806178) (R3). A length check for a food-peak stay, not a gathering size |
| Animals present at 12,000 years ago | Bison antiquus, horse, camel, helmeted muskox, caribou; elk a late arrival | SOURCED | Kooyman 2010; Wilson 2010 (R2, 2.12). Modern species rows above are stand-ins |
| "Several days" of food needed before a crowd stays | unknown | ASSUMPTION | No source; test 2 to 7 days |
| Detection distance for another band's signs | 5.75 km | ASSUMPTION | Reuses foraging radius; no source |

## 7. Cost and performance
- Memory: a few place records per band; memories already exist. Negligible.
- CPU: the crowd-food check is a sum over cells within 5.75 km of one place, about 25,000 cells at 64 m (ESTIMATE: pi x 5.75 squared / 0.0041 km2 per cell); about 6,300 cells at the recommended 128 m (item 34), since each cell covers 4 times the area (ESTIMATE: 104 km2 / 0.0164 km2), done once per day per active gathering. Fine for a few gatherings at once; at coarser cells it is cheaper.
- The between-band pass currently compares every pair of bands every day. At dozens of bands this is fine; at hundreds, index bands by region.
- Lock-in: storing day of year in place memories is needed now. Without it, people cannot expect a peak and gatherings will be pure chance meetings.

## 8. Test / yardsticks (checking only)
- Gathering sizes over a long run: compare with 50 to 60 and 150 to 180 (Hamilton). Report the size distribution, do not tune toward it.
- CHECK, no expected answer: share of pairs formed across bands, and kinship (inbreeding) per band over generations, with gatherings on and with them off. The owner predicts collapse in the off run; that is a hypothesis to test, not a target. Report whatever happens. If the off run does not collapse, record it and look for the reason (for example chance meetings or band merges); do not change any number to make it collapse.
- Word overlap between bands (Design 01) and shared practices (Design 07): higher for bands that share a gathering place.
- Gatherings should cluster at real food peaks (fish runs, nut and berry ripening, herd crossings) and shift when climate shifts the peak. If gatherings happen where no food peak exists, something is steering. At 52 N expect spring runs just after break-up (mid-April to May), summer bison rut groups, and autumn whitefish runs (September onward) to be the main candidates; waterfowl alone probably not (low drive returns).
- Lost knowledge returning through contact: the Inughuit lost boats for about 150 to 250 years and got them back from Baffin Inuit migrants, not by reinventing them (Stern 2009, via R8). In the sim, gatherings should be a main route by which lost skills come back. Check that this happens; do not force it.
- Repeat a seed: identical gatherings.

## 9. Open problems for the owner
1. **Scout blind rings** (section 5): bands at about 30 or 50 km can never be found. This needs a code fix before any gathering test. The fix is specified once, in item 32 section 3.9 (combined scouting design); do not write a separate version here.
2. **First contact is still the bottleneck.** Gatherings keep contact alive, but someone has to find the place and the other people first. At 50 km that takes about 80 treks on average. If that is too slow for bloodlines, the honest answer is that real bands that far apart did not stay in contact, or contact came through chains of intermediate bands. Do not raise scout range to fix it.
3. **Decided (F2): teleporting marriage migration is removed** in the same change that adds walking and gatherings.
4. **Dangerous crowds.** Disease spreads faster in a crowd (link to Design 14). Leave it in.
5. **Version 2 items** held back on purpose: messengers and invitations, who has rights to a place, feasting and ritual timing, and alliances formed at gatherings.
6. **The best crowd-food numbers assume nets.** Spawning-run and Cree return rates are for nets, gill nets or baskets, which bands do not start with. With spears at the start, a spring run may not hold a crowd until nets are discovered. That is a real result, not a bug; do not boost spear fishing to make gatherings happen.
7. **Fish stocks need a run model.** A lake's yearly yield (1 to 3 kg per ha) feeds a crowd of 150 for only 1 to 3 days per 1,000 ha (ESTIMATE). A run concentrates fish from a whole river system for a few weeks. Living nature (L3) needs fish to move into spawning reaches at the sourced water temperatures; a static fish stock per cell will never produce a gathering-scale peak. No northern fish biomass per hectare was found (R2 gap 9).
8. **Ritual at gatherings.** With the ritual bond switch ON (design 07, Tyler F1), shared practices at a gathering nudge opinion between bands a little (attitudes g 0.31, helping g 0.07 with blind experimenters). Run gatherings with the switch on and off.

**Gaps still open:** waterfowl staging and goose densities; northern fish biomass by species; spear (not net) fishing returns at a run; "several days" crowd threshold; detection distance for another band's signs.

**Changed in research pass 2**
- New subsection in section 3 listing the real food peaks that could feed a crowd (spring spawning runs after break-up, autumn whitefish, summer bison rut groups, waterfowl moult as weak), all from R2, R3 and R5.
- New numbers: spawning temperatures, break-up and lake ice-free dates, Cree seasonal net and waterfowl returns, Great Basin spawning-run and drive returns, bison group sizes by season, duck breeding density, Nunamiut drying-camp length, 12 ka animal list.
- New ESTIMATES: net-hours and drive person-hours to feed 150; one lake's yearly yield as crowd-days.
- Open problems 3 and section 5 gap 5 closed by Tyler's decisions F2 (no teleport) and A1/A2 (220 km map, 128 m cells).
