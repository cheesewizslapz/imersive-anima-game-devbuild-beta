# Design 20: Overuse of land: overhunting, over-digging, cleared forest and tired soil (DRAFT, not locked)

Date 2026-10-14, research pass 2 folded in the same evening. Layers: L3 Living nature, L5 Minds, L8 Settlement. Strands: energy, space and movement, memory and culture.

## 1. What it is
Land gives back only as fast as it regrows. Hoofed game adds at most a quarter or so of the herd a year even in the best conditions, and much less under hunting; kill more and the herd shrinks. Hunted animals also learn: they watch more, flee sooner and drift away from camps, so a camp's hunting gets worse even before the herd is gone. Root patches take years to regrow, cut forest takes about a century to grow back to tall trees, and cropped soil gives less each year until it rests.

## 2. Why it matters to the sim
- Without it, a band can sit in one good place forever. With it, staying has a rising cost, so moving, splitting, spreading out, conflict over good ground, and later fallowing and manuring all have a reason to appear.
- Real overuse is slow and patchy: a ring of poor hunting and dug-out root patches around camps, not a sudden empty map. If the sim gets this wrong, bands either never move or wipe out game everywhere in a few years.
- Over generations it decides whether a region can carry a growing population, and whether farming bands clear more forest than grows back.

## 3. Mechanism (emergent)
**A. Game populations (L3). Decided (E1): every animal species lives as real moving groups (herds, flocks, local hare colonies) with a count, a location, movement and memory, not as a smooth density field.**
1. Each group has its species' sourced maximum growth rate r_max (table) and a carrying limit from the forage it can reach (amount and quality, design 18). Group sizes by season are sourced (table) so herds split and merge as real ones do: bison winter units of about 20, merging to a mean of about 175 at the rut; elk small in forest and large on open winter range; moose mostly alone.
2. Each season a group grows toward the limit (slower near it), loses animals to predators (wolf groups, design 22) and hard winters (deep snow, design 32 and daily weather), and loses whatever people kill. Nothing caps the human kill except the animals themselves.
3. Groups move between cells following forage, snow and fear (below). Hunted ground is refilled by groups walking in from unhunted ground, so depletion shows as a halo around camps first.
4. Which animals exist: at 12,000 years ago the plains held Bison antiquus (ancestor of modern bison), horse, camel, helmeted muskox and caribou; elk (wapiti) arrived late from the north. All growth, survival and density numbers below are from modern animals and are stand-ins.
5. Snowshoe hares live as colonies. Their famous 8 to 11 year cycle must come out of hare growth, lynx and other predators, and browse, not be scripted. The sourced cycle is a yardstick (section 7).

**B. Fear and wariness (per group, per place)**
1. Each hunt attempt, kill, or wounding raises the fear of the groups that saw it, and of that place in the group's memory. Fear fades day by day.
2. Higher fear means more of the animals' time spent watching (vigilance), less time feeding, flight at longer range, and drifting toward low-fear ground (elk move from open grassland into forest and change routes). So the chance a hunter gets close enough to strike falls, and game in the area falls even if no more are killed. Sourced end points: elk vigilance about 48% where unhunted, about 88% on hunted land in season.
3. Fear is a property of the animals, not a number the people see. People only see their own hunting returns falling, and they remember that.

**C. Local depletion around camps (emergent)**
- Plant food, wood (design 19) and game near camp are taken first. Return per hour falls with camp age because people walk farther. The existing move decision reads those falling returns. No extra "deplete" rule.

**D. Wild plant patches (replaces the one fixed plant regrowth rate)**
- Berries: no stock carried between years. Each year's crop on a cell = the habitat's typical crop x that year's multiplier, and blueberry swings hugely (12.1, then 1.6, then 100.4 kg/ha in three straight years). Shrub berries have good years every 3 to 5 years (saskatoon) or 3 to 4 (buffaloberry). Shade matters: deep shade gives no blueberries, partial shade gives the most. Picking does not lower next year's crop (no source says it does).
- Prairie turnip: a stock of countable roots (about 1.2 plants per m2, over 10 in dense patches). A root needs at least 3 years to reach eating size. A patch can lose under 3% of its plants a year without shrinking (under 7% if digging spreads seed). Over-digging empties a patch for years.
- Cattail: about 19 t/ha of dry rhizome and root. Stock never runs short; digging hours are the limit. A dug patch regrows in one season if no more than about a quarter is taken; more than that, slower (rate not sourced).
- Goosefoot: an annual that comes up on disturbed floodplain and camp ground (camps make their own goosefoot patches), seed ripening in fall.
- Wild rice: absent from the map. It was introduced to Saskatchewan in the 1930s.

**E. Cleared forest (per cell)**
- A cell has `forest_age` in years. Felling, fire (design 18) or clearing for fields resets it.
- Regrowth: sprouting trees (aspen, birch) send up dense sprouts in a few years; browsing by elk and moose can hold them down; tall woodland takes about a century. Living wood stock and deadfall input (design 19) rise with `forest_age`.

**F. Tired soil (per field cell)**
- Two soil pools: a fast pool (nutrients freed by clearing and burning, used up in a few crops) and a slow pool (soil organic matter, changes over decades).
- Each harvest removes part of both. Yield per hectare follows the pools. Resting (fallow) refills the fast pool over a few years; manure and legumes add to it; the slow pool drifts down under continuous cropping toward a low but not zero level.
- People do not see the pools. They see yields fall, remember it, and may try resting land or adding manure if someone discovers it (L6). Nothing tells them to.

## 4. Plugs into
- Reads: L2 real daily weather and snow depth; L3 forage, plant patches, wood; L5 memory of returns; L6 hunting skill, tools, knowledge of fallow and manure; L8 fields and camp locations; design 22 wolf groups; design 33 growing seasons.
- Writes: L3 animal group counts and positions, fear, plant patch stocks, `forest_age`, soil pools; L5 memories ("hunting poor here", "patch dug out", "field tired"); L7 pressure that can lead to splits, raids or moves.
- Strands: energy (returns per hour), space and movement (halo, moves), memory and culture (which places are worn out).

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Robinson and Redford maximum sustainable harvest | MSH = h x (e^rmax - 1) x D; production taken at D = 0.6 K | SOURCED | van Vliet and Nasi 2008, Oryx https://www.cambridge.org/core/journals/oryx/article/why-do-models-fail-to-assess-properly-the-sustainability-of-duiker-cephalophus-spp-hunting-in-central-africa/676D69AB7F5C4B3ADDDB546D74C35593 |
| Share of production that can be taken (h) | 0.6 if lifespan under 5 years; 0.4 if 5 to 10; 0.2 if over 10 | SOURCED | same. The authors warn it is a rough screen, not a true measure |
| Moose r_max | about 0.25 (far north) to 0.30 (centre of range); 0.35 only in unusual conditions | SOURCED | Van Ballenberghe 1983, Alces 19:98 https://alcesjournal.scholasticahq.com/article/157051.pdf (read by OCR) |
| Elk r_max | 0.27 | SOURCED | Murphy 1963, as cited in Van Ballenberghe 1983 (second-hand) |
| Caribou and reindeer r_max | mean 0.26 (0.21 to 0.29); theoretical 0.31 | SOURCED | Heard 1990, Rangifer Special Issue 3:169 https://septentrio.uit.no/index.php/rangifer/article/download/851/814/3246 |
| Bison growth, protected herds | about 18% a year (r 0.17); 16% Yellowstone 1968-81 | SOURCED | Project doc research/2026-10-14-sim-pass2-game-and-pre-horse-plains.md (Flores 1991; NRC); r = ln 1.18 = 0.166 (ESTIMATE) |
| Wood bison growth, wild, with wolves | about 12% a year (r about 0.11) | SOURCED | WRRB and GNWT 2025 https://wrrb.ca/sites/default/files/FINAL%20WRRB%20Management%20Proposal%20MackBisonHarvest_2025v.2.pdf |
| Wood bison sustainable harvest used by managers | 2 to 3% of population a year | SOURCED | same (management rule) |
| Pronghorn growth | 12 to 15% a year (r 0.11 to 0.14); fell 42% in two hard winters | SOURCED | Project doc pass2-game (Alberta survey 2021) |
| Feral horse r_max (stand-in for the extinct horse) | 0.19 | SOURCED | Eberhardt et al. 1982, as cited in Van Ballenberghe 1983 |
| White-tailed and mule deer r_max | not set | ASSUMPTION | Still not found (gap) |
| Elk growth per day at low density | about 0.00074 | ESTIMATE | 0.27 / 365 |
| Snowshoe hare growth, increase years | lambda about 2.3 to 2.4 a year (r about 0.84 to 0.87) | ESTIMATE | 67 to 76 fold in 5 years (Keith and Windberg via Sullivan 1995, FEIS https://research.fs.usda.gov/feis/species-reviews/leam); 67.4^(1/5) = 2.32 |
| Bison MSH, protected-herd growth | about 3.6% of the herd a year | ESTIMATE | h 0.2 x 0.18 = 0.036 |
| Bison MSH, wild wood bison growth | about 2.3% a year | ESTIMATE | h 0.2 x (e^0.11 - 1 = 0.116) = 0.023. Matches the managers' 2 to 3% |
| Moose / elk / caribou MSH | about 5.7 to 7.0% / 6.2% / 5.9% a year | ESTIMATE | h 0.2 x (e^0.25 - 1 = 0.284; e^0.30 - 1 = 0.350); x (e^0.27 - 1 = 0.310); x (e^0.26 - 1 = 0.297) |
| Lifespan class h for the big grazers | 0.2 (over 10 years) | ASSUMPTION | Moose life expectancy after year 1 is 7.0 to 7.8 years and unhunted elk bulls usually live under 10 (Innes 2010, 2011 FEIS), which could put them in the 0.4 class and double the MSH. Not settled |
| Bison: removal of breeding cows above which herds decline | 7% of herd; all predation threshold 10%; sustainable human kill 8.2% | SOURCED | Project doc pass2-game (Flores; Epp and Dyck 2002) |
| Bison eaten per person per year | 6 (7 with waste) | SOURCED | same doc (Krech 1999 via Epp and Dyck) |
| Herd a band of 35 needs if kill stays at MSH | about 5,800 to 6,800 (protected growth) or 9,000 to 10,500 (wild growth) bison | ESTIMATE | 35 x 6 = 210 and 35 x 7 = 245; / 0.036 or / 0.0233 |
| Range that herd needs at 5 to 10 bison per km2 | about 580 to 2,100 km2 | ESTIMATE | 5,800 / 10 = 580; 10,500 / 5 = 2,100. Compare band territory 750 to 2,000 km2 (same doc). Modern density, stand-in |
| Bison group size | winter 10 to 50 (mean 20); rut 19 to 480 (mean 175); bulls alone or 2 to 5 in winter | SOURCED | Meagher 1973, NPS Monograph 1, ch. 4 https://npshistory.com/series/science/1/chap4.htm |
| Elk group size | mean 7.2 in openings, 2.5 in forest; winter herds hundreds to over 5,000; stay small where wolves are | SOURCED | Innes 2011, FEIS Cervus elaphus https://research.fs.usda.gov/feis/species-reviews/ceel |
| Moose group size | 58% alone, 26% in twos, 16% three or more | SOURCED | Innes 2010, FEIS Alces americanus https://research.fs.usda.gov/feis/species-reviews/alam |
| Deer group size | family groups 2 to 12; merge into winter yards | SOURCED | Innes 2013, FEIS Odocoileus virginianus https://research.fs.usda.gov/feis/species-reviews/odvi |
| Adult survival: moose / elk prime cows / caribou | 75 to 95% / mean 97% / 84 to 96% a year | SOURCED | Innes 2010 FEIS; Harris, Kauffman, Mills 2008, J. Wildl. Manage. 72:1143 https://doi.org/10.2193/2007-277 ; Luensmann 2007 FEIS https://research.fs.usda.gov/feis/species-reviews/rata |
| Elk survival, hunted vs unhunted | 55% vs 91% a year (New Mexico) | SOURCED | Innes 2011, FEIS (above). Yardstick for the whole hunting system, not an input |
| Elk group vigilance, unhunted vs hunted | 47.9% (park, summer) to 88.3% (hunted land, in season) of time watching; elk near busy roads feed at least 20% less | SOURCED | Ciuti et al. 2012, PLoS ONE 7:e50611 https://doi.org/10.1371/journal.pone.0050611 (SW Alberta) |
| Vigilance near cover vs in the open | 58.7% within 10 m of trees vs 70.4% over 500 m from trees | SOURCED | same |
| Hunting pushes elk out of grassland into forest, changes migration routes | qualitative | SOURCED | Innes 2011, FEIS |
| Elk daytime movement before vs during hunting seasons | 120 m/h baseline; 162 to 224 m/h in seasons | SOURCED | Rumble, Benkobi and Gamo 2005, Intermountain J. Sci. https://arc.lib.montana.edu/ojs/index.php/IJS/article/view/1872/1534 |
| Same as a ratio | 1.35 to 1.87 times more movement | ESTIMATE | 162 / 120 = 1.35; 224 / 120 = 1.87 |
| Distance at which people on foot set elk to flight | about 300 m | SOURCED | same (citing Ward and Cupal 1979) |
| Unhunted-type tolerance: share of sika deer groups that fled, and of those, share fleeing under 40 m | 48%; 86% | SOURCED | Borkowski 2001, Acta Theriologica https://link.springer.com/article/10.1007/BF03192428 |
| Daily rise and decay of fear per hunt event | not set | ASSUMPTION | No source gives how fast animals forget; vigilance end points are sourced, the timing is not |
| Hunting effort near a village vs the most remote zone | 37 times higher (285 vs 8 km walked per km2 per year) | SOURCED | Siren, Hamback and Machoa 2004 (Amazon) https://pmc.ncbi.nlm.nih.gov/articles/PMC7202275 |
| Catch per effort counted as overharvest | below about 60% of the maximum; seen in zones nearest the village | SOURCED | same |
| Copper Inuit winter seal hunting | hunt an 8 km radius, then move about 16 km | SOURCED | Kelly 2013, Lifeways of Hunter-Gatherers, ch. 4 https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge |
| Wolves' effect on elk | could reduce elk 5 to 20% | SOURCED | Project doc pass2-game (NRC Yellowstone) |
| Snowshoe hare peak and low | spring peak 1.6 to 2.0 per ha (autumn up to 3.1); low 0.01 to 0.1 per ha; peaks every 8 to 11 years | SOURCED | Hodges, Krebs et al. 2001, Kluane book ch. 8 https://www.zoology.ubc.ca/~krebs/downloads/Kluane%20Book%20-%20Ch08%20-%20Hare%20Demography.pdf . Yardstick |
| Blueberry fresh fruit, same plots, 3 straight years | 12.1, 1.57, 100.35 kg/ha (64 fold swing; CV about 1.4) | SOURCED | Moola 1997, MSc thesis, Lakehead https://knowledgecommons.lakeheadu.ca/bitstreams/ea968f0d-4612-45be-8b95-20f594dc6c24/download (NW Ontario) |
| Blueberry by shade | uncut forest 0; partial cut 21.6; clearcut 1.4 kg/ha | SOURCED | same |
| Shape of the yearly berry draw | heavy-tailed, spread matching CV about 1.4 | ASSUMPTION | Only 3 years measured; the spread is sourced, the curve shape is not. Better later: tie to weather (frost, drought) if a source links them |
| Saskatoon / buffaloberry good crop years | every 3 to 5 / 3 to 4 years | SOURCED | FEIS Amelanchier alnifolia https://www.fs.usda.gov/database/feis/plants/shrub/amealn/all.html ; FEIS Shepherdia argentea https://www.fs.usda.gov/database/feis/plants/shrub/shearg/all.html |
| Prairie turnip density | mean 1.2 plants per m2; over 10 in dense patches | SOURCED | Castle 2006, PhD diss., Univ. of Kansas https://ematerials.ulethbridge.ca/bitstreams/9efa9c07-f853-45a1-84d3-9ee5e1df3ba8/download (Kansas, south of our region) |
| Prairie turnip time to edible root | at least 3 years | SOURCED | same |
| Prairie turnip sustainable take | under 3% of adults a year; under 7% if digging spreads seed; or 30% every 5 years | SOURCED | same (matrix models) |
| Prairie turnip root weight | not set | ASSUMPTION | Not found; roots per hectare cannot yet become kcal |
| Cattail rhizome and root, dry | about 1,936 g/m2 (about 19 t/ha) | SOURCED | Peterson 2015, MSc thesis, Univ. of Manitoba https://mspace.lib.umanitoba.ca/bitstreams/9326ddd3-27ae-4f04-bf51-b44bf46802f3/download (modern hybrid cattail; stand-in) |
| Cattail regrowth after digging | grows back in one season if no more than 25% of an area is taken | SOURCED | USDA NRCS Plant Guide Typha latifolia https://plants.sc.egov.usda.gov/DocumentLibrary/plantguide/pdf/pg_tyla.pdf (low confidence; no source given in the guide) |
| Cattail regrowth when more than 25% is dug | not set | ASSUMPTION | No source |
| Goosefoot seed, wild stands | 276 to 2,854 kg/ha (conservative 750 to 1,500); stripping 0.41 to 1.6 kg clean seed per hour | SOURCED | Smith 1987, J. Ethnobiol. 7:29 https://ethnobiology.org/sites/default/files/pdfs/JoE/7-1/Smith1987.pdf (eastern US stands) |
| Wild rice | absent; introduced to Saskatchewan in the 1930s | SOURCED | eSask, Wild rice industry https://esask.uregina.ca/entry/wild_rice_industry.html ; Peden 1982, Arctic 35:307 |
| Wheat field fenced and left wild (Broadbalk Wilderness) | fenced 1882; by 1984 half is woodland about 20 m tall | SOURCED | Rothamsted Guide 1984 https://era.rothamsted.ac.uk/eradoc/OCR/guide1984-9-18 |
| Time from bare field to tall woodland | about 100 years | ESTIMATE | 1984 - 1882 = 102 years |
| Aspen sprouts 4 years after fire | 15,655 to 31,930 per ha, 25 to 58 cm tall; 58% browsed | SOURCED | Keyser, Smith and Shepperd 2005 https://www.fs.usda.gov/rm/pubs_other/rmrs_2005_shepperd_w001.pdf |
| Height aspen must reach to escape browsing | at least 2 m | SOURCED | same (management advice) |
| Hidatsa gardens | year 1 best, year 2 nearly as good, year 3 worse, then falling; rested 2 years then replanted | SOURCED | Project doc research/2026-10-14-sim-pass3-farming-numbers.md (Wilson) |
| Slash-and-burn emmer at Butser | by the 4th season harvest equalled seed sown (a drought year coincided) | SOURCED | same doc (Reynolds) |
| Wheat with no manure since 1843 (Broadbalk) | about 1.6 t/ha continuous, 2.8 t/ha in rotation | SOURCED | Rothamsted Guide 1984 |
| Manured and fertilised Broadbalk plots | 7 to 8 t/ha | SOURCED | same |
| Slow decline time constant, unmanured vs manured wheat (Sanborn Field) | about 64 vs 117 years | SOURCED | Project doc pass3-farming (arXiv 1505.05121 fit) |
| Yield gain from manure | about 1.2 to 1.5 times | SOURCED | same doc |
| First wheat crop on freshly cleared and burnt forest; seed rate | 1,500 to 4,000 kg/ha; about 100 kg/ha seed | SOURCED | same doc |
| Upper bound on fast-pool loss per crop (Butser case) | 59 to 71% per crop | ESTIMATE | (1/15)^(1/3) = 0.41 kept, (1/40)^(1/3) = 0.29 kept. Drought-hit, so an upper bound |
| Fast-pool loss per crop used in the model | 30% | ASSUMPTION | No source. A plain guess inside the bracket |
| Fast-pool refill per fallow year | 45% of the gap | ASSUMPTION | No source. Framed with the Hidatsa 2-year rest in view, so the Hidatsa account is not a clean test |
| Sensitivity test for both soil rates | loss 15%, 30%, 60%; refill 25%, 45%, 70% (9 runs) | ASSUMPTION | Report how farming outcomes shift across the grid |

## 6. Cost and performance
- Decided (E1): animals as groups. A few thousand big-game groups is cheap. Hares are the hard case: individual hares would be tens of millions at peak, so they live as local colonies with a count each (decision note E1). At the decided 128 m cells there are about 2.95 million cells; colonies should sit on a coarser grid (for example 1 km, about 48,000 colonies) to keep the count manageable.
- Fear lives on the groups and as a small place memory per group, not per cell: almost free.
- Plant patches: berry crop is one draw per patch type per region per year; prairie turnip and cattail need a stock per patch cell where they grow (a small share of cells).
- `forest_age` as `uint16` per cell: about 6 MB at 128 m (ESTIMATE: 2 bytes x 2.95 million).
- Soil pools only exist on cells that have ever been cropped; nearly free until farming spreads.
- Lock-in: today `world_big.regrow` grows game with one fixed rate (`0.006`) for all game, and plants with one rate. Splitting by species later is a rewrite of every hunt and forage call; the group decision (E1) is now made, so build species groups first.

## 7. Test / yardsticks (checking only)
- Over a century, a band's yearly bison kill should stay under about 7 to 10% of the herd it hunts unless numbers crash; if bands routinely wipe herds out, growth or movement is wrong.
- Hunting effort and catch around long-used camps should show a falling ring, with catch per effort near camp below about 60% of far-out catch (Amazon pattern).
- Hunted elk-type herds should end up near 55% yearly survival and unhunted ones near 91%; vigilance near 48% unhunted and 88% hunted. Elk movement should rise about 1.3 to 1.9 times after hunting starts.
- Hare colonies should cycle on their own with peaks every 8 to 11 years and swings of 5 to 25 fold (spring peak 1.6 to 2.0 per ha). If no cycle appears, the predator or browse side is missing; do not script it.
- Dug prairie turnip patches near long camps should thin out for years; cattail stands should not run out.
- An abandoned clearing should carry 20 m trees after about a century, and sprouts should be held short where elk and moose are dense.
- Cropped cells with no rest should fall to a low steady yield, not zero (Broadbalk). The Hidatsa check is NOT independent of the refill guess; run the 9-run sensitivity grid.

## 8. Open problems for the owner
- **Decided (E1):** all animals as moving groups (herds, flocks, hare colonies). The old "herds or density field" question is closed.
- **Lifespan class h** for the big grazers is unsettled: 0.2 (used) vs 0.4 (if life expectancy, not maximum lifespan, sets the class). This doubles or halves every MSH number.
- **Deer r_max** still missing. **Bison antiquus** growth and density are unknown; modern bison stand in. Moose and deer presence at 12,000 years ago is not confirmed in anything read; elk arrived late.
- **Fear decay** (how fast hunted animals forget) is still a guess. Vigilance end points are now sourced.
- **Hare cycle** needs a predator side (lynx) and a browse side to emerge; neither is designed yet. Without them hares will either boom forever or be steady.
- **Plant patches:** berry year draw shape, prairie turnip root weight, cattail regrowth above 25% taken, and grass-seed yields per hectare are all gaps.
- **Soil pools are thin** (two ASSUMPTION rows; Hidatsa check not independent). A Finnish swidden study was blocked and would give an independent check.
- **Existing code dials:** `world_big.regrow` uses fixed rates for game, fish, forage and wood; `farmed` triples forage cap. These conflict with the no-dials rule and should be replaced by this design.

### Changed in research pass 2
- r_max now sourced for moose (0.25 to 0.30), elk (0.27), caribou (0.26), horse stand-in (0.19), wild bison (about 0.11); bison MSH falls from 3.6% to about 2.3% with wild growth, so a band needs a herd of up to about 10,500 and up to about 2,100 km2. New MSH rows for moose, elk, caribou.
- Fear: vigilance 48% to 88% end points and hunted vs unhunted elk survival (55% vs 91%) added; decay time still ASSUMPTION.
- New section D: per-food plant rules replace the single plant regrowth rate (blueberry swings, shade, prairie turnip density and under-3% take, cattail 19 t/ha and 25% rule, goosefoot yields and picking rate, wild rice absent).
- Hare cycle numbers added as a yardstick; group sizes and adult survival added.
- Decision E1 applied (groups, not density fields); 12,000-year-ago fauna noted, all modern densities marked as stand-ins; costs re-done at 128 m.
