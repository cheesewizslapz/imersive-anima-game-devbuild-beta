# R4. Ice sheet edge and climate of the Canadian prairies, 13,000 to 8,000 years ago

Research date: 2026-10-14. Checked first: Project doc `research/2026-10-14-sim-biome-shares-ice-age-to-holocene.md` (it already holds Dalton 2020 continental ice areas and CO2; not repeated here except where needed) and design `33-slow-climate.md` (it already holds the Viau 2006 July series; this file re-reads the raw data and extends it).

**Dating note (important).** Ice-margin maps (Dyke 2004, Dalton 2020) are labelled in radiocarbon years ("14C ka"), which run younger than calendar years at this age. Dalton et al. 2020 Table 1 gives the conversion used throughout this file: 13.0 14C ka = about 15.5 cal ka; 12.0 = 14.2; 11.5 = 13.5; 11.0 = 12.8; 10.5 = 12.1; 10.25 = 11.8; 10.0 = 11.5; 9.6 = 11.0; 9.5 = 10.9; 9.0 = 10.3; 8.5 = 9.6; 8.0 = 9.0; 7.7 = 8.7; 7.6 = 8.5. "cal ka" = thousand calendar years before 1950. When a source does not say which kind of years it uses, this file says so.

## 1. Summary

- By the sim's start (about 12 cal ka) the ice edge in Saskatchewan was already roughly 400 to 700 km north of 52 N. The 52 N belt was ice-free by about 14 cal ka in the west and about 13 cal ka in the east (Dalton 2020 maps, read by eye). So a 220 km map at 52 N in central Saskatchewan at 12 ka would NOT contain the live ice edge. It could contain stagnant buried ice, drained lake floors, fresh spillways, and (near the Manitoba border) the western shore of Lake Agassiz.
- Retreat rate: about 340 to 380 m per year (34 to 38 km per century) across the Interior Plains in the warm Bolling-Allerod (14.9 to 13 ka), then 160 m per year or less (16 km per century or less), or standstill, in the Younger Dryas (Norris et al. 2020, cosmogenic dating plus ice model). Average over the whole run: more than 1,200 km in about 2,500 years.
- Lake Agassiz: largest single-stage area more than 260,000 km2 and more than 22,700 km3 (about 10.8 cal ka); at least 18 sudden drops of 8 to 110 m; final combined Agassiz-Ojibway lake 841,000 km2 and 163,000 km3 drained about 8.4 to 8.5 cal ka. Saskatchewan lakes (Regina, Indian Head, Saskatchewan) are mapped but have few published numbers: Lake Regina lasted under 1,000 years and drained catastrophically; Lake Saskatchewan existed for about 2,000 years.
- Spillways: 1 to 4 km wide, 25 to 150 m deep (Kehew and Lord); the Qu'Appelle spillway is 400 km long, 2,500 m wide, 160 m relief (Christiansen 1977).
- Climate: Canadian-prairie July mean (141 pollen sites) 11.3 C at 13 ka, 13.8 at 12 ka, 14.9 at 11 ka, 15.2 at 10 ka, 16.8 at 9 ka, 17.6 at 8 ka, 17.6 today. No Younger Dryas dip and no 8.2 ka dip shows in that series. A second pollen synthesis for central boreal Canada (50 to 70 N) says the opposite sign for 11 to 9 ka (July and January 1.8 to 2.8 C WARMER than today, annual precipitation 44 to 130 mm drier). This conflict is real and unresolved.
- Modern baseline (Saskatoon airport, 52.17 N, ECCC 1981 to 2010): July 18.46 C, January -15.45 C, annual precipitation 354 mm; year-to-year s.d. July 1.34 C, January 4.79 C, annual precipitation 82.8 mm; hottest day on record 40.6 C, coldest -50.0 C; frost-free season 117 days.
- Still missing: any chironomid (midge-fossil) temperature record from Saskatchewan or Manitoba for 13 to 8 ka; areas and depths for Lakes Regina, Souris and Saskatchewan as numbers; a prairie winter series for 13 to 11 ka; a direct interior temperature size for the Younger Dryas and the 8.2 ka event; Prince Albert normals.

## 2. Findings tables

Read column: "full" = I read the whole text (or the whole data file); "abstract" = abstract or summary page only; "fig" = value read by eye from a published figure; "data" = computed by me from the published data file.

### 2.1 Ice margin positions (Saskatchewan and Manitoba)

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Ice margin at 12 14C ka (about 14.2 cal ka) | runs from about 53 to 54 N at the Alberta border down to about 50 to 51 N across southern and south-eastern Saskatchewan | degrees N | Fig. 12 panel "12 ka", Canadian Prairies | Dalton et al. 2020, QSR 234:106223, [PDF with maps](https://www.glyfac.buffalo.edu/Faculty/briner/buf/pubs/Dalton_et_al_2020_w_maps.pdf) | fig | Medium-low (my eye reading; map not meant for scales finer than 1:1,000,000, per the authors) |
| Ice margin at 11 14C ka (about 12.8 cal ka) | about 55 to 57 N in western Saskatchewan, an elongated ice lobe reaching about 54 N in central Saskatchewan, about 52 N at the Manitoba border | degrees N | Fig. 12 panel "11 ka" | Dalton et al. 2020, same | fig | Medium-low |
| Ice margin at 10 14C ka (about 11.5 cal ka) | from about 59 N at 110 W to about 56 N near 102 W (north-east Saskatchewan); Saskatchewan south of about 56 N ice-free | degrees N | Fig. 12 panel "10 ka" | Dalton et al. 2020, same | fig | Medium-low |
| Ice margin at 9 14C ka (about 10.3 cal ka) | about 58 to 59 N in north-east Saskatchewan | degrees N | Fig. 12 panel "9 ka" | Dalton et al. 2020, same | fig | Medium-low |
| Ice margin at 13 14C ka (about 15.5 cal ka) | across far southern Saskatchewan near the US border | - | Fig. 12 panel "13 ka" | Dalton et al. 2020, same | fig | Medium-low |
| Main Dalton changes for the prairies vs Dyke 2003 | shifts mostly under 50 km; Alberta 12, 11.5, 11 ka margins moved up to about 200 km; 11 ka elongated lobe in central Saskatchewan; Manitoba 10 to 9.5 ka margins moved 50 to 100 km north of Lake Winnipeg | km | Canadian Prairies, Section 3.14 | Dalton et al. 2020, same | full | High (as text) |
| Ice margins "not prescriptive for determining outlets, spillways or pinch points for proglacial lakes" | rule | - | whole continent | Dalton et al. 2020, Section 2.2.1 | full | High |
| Younger Dryas (YD) ice position, south-western Laurentide | Cree Lake Moraine (north-west Saskatchewan), formed by 12.7 +/- 0.9 ka (10Be, n = 5); western upper Clearwater moraine 12.3 +/- 0.9 ka; moraine system over 600 km long | cal ka (10Be exposure ages) | Interior Plains, Canada | Norris, Margold, Gosse, Hidy, Froese 2020 (accepted MS), "Rapid retreat of the southwestern Laurentide Ice Sheet driven by Bolling-Allerod warming", Geology, [OSTI LLNL-JRNL-808330](https://www.osti.gov/pages/servlets/purl/1837631) | full | Medium-high; CONFLICTS with 14C dates from the same moraines (10.7 to 10.3 14C ka, i.e. about 12.5 to 12.1 cal ka), which the authors treat as too young |
| Earlier view of the YD moraines | The Pas moraine (Manitoba) and Cree Lake, High Rock Lake and Slave moraines (Saskatchewan, Alberta); ice probably at Cree Lake moraine by 10 14C ka; alternative view (Thorleifson 1996) puts the 10 14C ka Manitoba margin at Riding Mountain | - | Saskatchewan, Manitoba | Dyke 2004, "An outline of North American deglaciation with emphasis on central and northern Canada", in Ehlers and Gibbard (eds), Quaternary Glaciations Part II, [PDF](https://www.lakeheadu.ca/sites/default/files/uploads/53/outlines/2014-15/NECU5311/Dyke_2004_DeglaciationOutline.pdf) | full | Medium (contested) |
| Ice margin along the Qu'Appelle line | Crater Lake (near 102 W, 51 N) dated 13,600 yr BP (radiocarbon) at the ice edge in Christiansen's map | 14C yr | south-east Saskatchewan | Christiansen 1972, reproduced as Fig. 7 in Christiansen 1977, "Glacial Spillways in the Prairies", E.A. Christiansen Consulting, [PDF (scan, OCR'd)](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Spillways-in-the-Prairies-0004-002.pdf) | fig | Low-medium (older bulk 14C date) |
| First ice-free corridor / detachment of Laurentide from Cordilleran ice | began about 15.0 ka (14.9 +/- 0.9 ka) | cal ka | Alberta foothills | Norris et al. 2020, same | full | Medium-high |
| Ice in Saskatchewan at about 8,000 years BP | only in the far north-east corner; last ice gone by about 6,000 years BP | years BP (type not stated) | Saskatchewan | Dale, "Glaciation", Encyclopedia of Saskatchewan, [esask](https://esask.uregina.ca/entry/glaciation.html) | full (short entry) | Medium (encyclopedia, secondary) |
| Ice thickness at maximum (about 18,000 BP) | about 1 km | km | most of Saskatchewan | Dale, same | full | Medium (secondary) |
| Glacial drift (till and related deposits) thickness south of the Shield | 50 to 300 | m | southern Saskatchewan | Dale, same | full | Medium (secondary; a primary drift-thickness map would be better) |
| North American ice area (incl. Greenland) | 13.98 (14.2 cal ka); 11.88 (12.8); 11.02 (12.1); 9.99 (11.8); 9.71 (11.5); 9.10 (11.0); 8.18 (10.3); 6.97 (9.6); 6.12 (9.0); 4.24 (8.5) | million km2 | continent | Dalton et al. 2020, Table 1 | full | High |

### 2.2 Retreat rate

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Retreat rate, Bolling-Allerod (after about 14.9 ka to about 13.0 ka) | 340 to 380 m per year (= 34 to 38 km per century); "reaching retreat rates of about 350 m a-1" | m/yr | south-western Laurentide margin, 49 to 60 N, 105 to 125 W (model transects every 100 km, constrained by 10Be ages) | Norris et al. 2020, [OSTI](https://www.osti.gov/pages/servlets/purl/1837631) | full | Medium-high (model output nudged to dated margins) |
| Retreat rate, Younger Dryas (about 13 to 11 ka) | 160 m per year or less (16 km per century or less), or standstill | m/yr | same | Norris et al. 2020, same | full | Medium-high |
| Total retreat | more than 1,200 km in about 2,500 years (2,500 years or less) | km | ice-sheet join to Cree Lake Moraine | Norris et al. 2020, same | full | Medium-high |
| Average over that run | about 48 | km per century | ESTIMATE: 1,200 / 2,500 x 100 | derived | - | Medium |
| 10Be-based retreat vs 14C maps | up to about 60% faster than the 14C-based Dalton 2020 maps imply | % | Interior Plains | Norris et al. 2020, same | full | Medium-high |
| Retreat implied by Dalton maps along about 105 W, 14.2 to 11.5 cal ka | about 670 km in 2,700 years, about 25 km per century | km/century | ESTIMATE: (56.5 - 50.5 degrees) x 111 km / 27 centuries, positions read by eye from Fig. 12 | Dalton et al. 2020 | fig | Low (eye reading; Norris says 14C maps understate speed) |
| Continental pattern | ice area fell nearly linearly from 14 to 7 14C ka, interrupted by slower retreat in the later half of the YD and faster retreat as Hudson Bay cleared; area 14.9 to 11.5 million km2 during meltwater pulse IA (13 to 11 14C ka), 10.5 to 4.2 million km2 during pulse IB (10.5 to 8.5 14C ka) | million km2 | North America | Dyke 2004, [PDF](https://www.lakeheadu.ca/sites/default/files/uploads/53/outlines/2014-15/NECU5311/Dyke_2004_DeglaciationOutline.pdf) | full | Medium-high |
| Ice volume loss | 10.8 million km3 at 5,400 km3/yr (13 to 11 14C ka); 11.7 million km3 at 5,600 km3/yr (10.5 to 8.5 14C ka) | km3 | North America (crude, area-volume scaling) | Dyke 2004, same | full | Low-medium (author calls it crude) |
| Earliest postglacial ice front sites | moraines with stagnation phases; Des Moines Lobe readvances 13 to 12 14C ka formed high-relief hummocky areas (minimum age 12.43 14C ka) | - | Minnesota, North Dakota (stand-in for prairie lobes) | Dalton et al. 2020, Section 3.13 | full | Medium |

### 2.3 Proglacial lakes

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Lake Agassiz maximum single-stage area and volume | more than 260,000 km2; more than 22,700 km3; at about 9,400 14C yr BP (about 10.8 cal ka, ESTIMATE by Dalton conversion) | km2, km3 | Manitoba, Ontario, Minnesota, ND; study window 11,000 to 9,300 14C BP (about 13,000 to 10,300 cal BP) | Leverington, Mann and Teller 2000, Quaternary Research 54:174-181, [abstract](https://www.cambridge.org/core/journals/quaternary-research/article/abs/changes-in-the-bathymetry-and-volume-of-glacial-lake-agassiz-between-11000-and-9300-14c-yr-bp/21D446BD9526439597CAE955CFD8FA90) | abstract | High |
| First large drainage (eastern route, around YD start) | about 9,500 km3; volume fell by more than 85% | km3 | same | Leverington et al. 2000, same; also Dyke 2004 (9,500 km3 at YD start vs 163,000 km3 at 8.2 ka) | abstract; full | High |
| Second large drainage (Kaiashk outlet) | 2,500 to 7,000 km3; volume fell more than 10% | km3 | same | Leverington et al. 2000, same | abstract | High |
| Nipigon phase (about 9,200 to 7,700 14C BP; about 10,300 to 8,400 cal BP) | area 254,000 to 151,000 km2; volume 19,200 to 4,600 km3; four releases of 1,600 to 2,300 km3 each | km2, km3 | Agassiz basin | Leverington, Mann and Teller 2002, Quaternary Research 57(2):244-252, [abstract via TTU](https://scholars.ttu.edu/en/publications/changes-in-the-bathymetry-and-volume-of-glacial-lake-agassiz-betw) | abstract | High |
| Combined Agassiz-Ojibway before final drainage | 841,000 km2; 163,000 km3; drained about 7,700 14C BP (8.4 cal ka per Teller and Leverington; Dyke 2004 gives Tyrrell Sea incursion at 7.6 +/- 0.1 14C ka) | km2, km3 | Hudson Bay lowland | Leverington et al. 2002, same; Dyke 2004 | abstract; full | High |
| Lake Agassiz lifetime and drawdowns | about 4,000 14C years (5,000 calendar years); at least 18 abrupt drawdowns of 8 to 110 m; outbursts of 1,600 to 9,500 km3 to Gulf of Mexico, Arctic, North Atlantic; "about 1.5 million km2" (the summary did not make clear whether this is total area ever flooded; it is far larger than any single stage, so treat as cumulative) | yr, m, km3, km2 | whole basin | Teller and Leverington, INQUA 2003 abstract, [GSA confex](https://gsa.confex.com/gsa/inqu/webprogram/Paper55084.html) | abstract (via summary tool) | Medium-high |
| Lake Agassiz evidence area | 365,000 square miles (about 945,000 km2, ESTIMATE conversion x 2.59); never all flooded at once | sq mi | whole basin | Bluemle, North Dakota Notes No. 5, [NDGS](https://www.dmr.nd.gov/ndgs/ndnotes/ndn5_h.htm) | full | Medium (survey popular note) |
| Lake Agassiz in North Dakota | about 11,700 to 9,000 years ago (type of years not stated); level fell in steps 11,200 to 9,900; refilled 9,900 to 9,500 after an ice readvance | yr BP | Red River Valley | Bluemle, same | full | Medium |
| Water depth over Winnipeg at times | about 213 | m | Winnipeg | Buchner 1990, Manitoba History 19, [MHS](https://mhs.mb.ca/docs/mb_history/19/lakeagassiz.shtml) | full | Medium (older popular source) |
| Max area at one time (older estimate) | no more than 200,000 km2 | km2 | Agassiz | Buchner 1990, same | full | Low (superseded by Leverington 2000: more than 260,000) |
| Campbell beach stage | about 11,100 to 10,900 years ago (type not stated, probably 14C) | yr BP | south-west Manitoba | Buchner 1990, same | full | Medium |
| Lake Agassiz low-water phase in the YD | level fell abruptly about 12.9 cal (11 14C) ka; large areas of lake floor exposed for more than 1,000 years; outlets east (Great Lakes to St Lawrence) and north-west (Clearwater-Athabasca-Mackenzie to the Arctic) | cal ka | Agassiz basin | Teller 2013, Quaternary Research 80:361-369, [Cambridge abstract](https://www.cambridge.org/core/journals/quaternary-research/article/lake-agassiz-during-the-younger-dryas/BE52C4E3891001ED29377309E85E7BD6) | abstract | Medium-high (contested timing: 10Be vs 14C differ by more than 1.5 ka, per Dalton 2020) |
| North-west (Clearwater) outlet | Clearwater spillway carried wood by 10.3 14C ka; dried about 9.91 14C ka; Agassiz briefly drained north via Lake McConnell around 10 14C ka | 14C ka | north-west Saskatchewan | Dyke 2004, same | full | Medium |
| Lake Agassiz in east-central Saskatchewan | Campbell level 423 m asl fell below 370 m between about 9,000 and 8,100 years ago (type not stated); ice left Cree Lake moraine close to 9,000 years ago | m asl | La Ronge area, about 55 N | Wilson 1981, PhD thesis, U. Saskatchewan, [HARVEST record](https://harvest.usask.ca/items/a0c28593-fea1-405f-8566-4b1820156144/full) | abstract | Low-medium (older chronology) |
| Glacial Lake Regina | lasted less than 1,000 years; drained quickly and catastrophically, cutting the channel now holding the Souris River | yr | Regina plain | Dale, "Proglacial Lakes", Encyclopedia of Saskatchewan, [esask](https://esask.uregina.ca/entry/proglacial_lakes.html) | full | Medium (secondary) |
| Glacial Lake Regina extent and level | shoreline mapped at about 2,000 ft (about 610 m asl); lake reached from south-east of the South Saskatchewan elbow past Regina toward the Souris spillway, roughly 49.8 to 50.9 N, 103.8 to 106.5 W; Lake Indian Head beside it, also about 2,000 ft | ft asl | southern Saskatchewan | Christiansen 1972, Fig. 7 in Christiansen 1977 [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Spillways-in-the-Prairies-0004-002.pdf) | fig | Low-medium (my eye reading of a schematic map) |
| Glacial Lake Saskatchewan | basin area grew and shrank over almost 2,000 years; began south-west of Saskatoon, moved north-east past Prince Albert, eventually joined Lake Agassiz | yr | central Saskatchewan | Dale, esask "Proglacial Lakes" | full | Medium (secondary) |
| Prince Albert delta | formed where North and South Saskatchewan rivers entered glacial Lake Saskatchewan about 11,500 years ago (type not stated, Christiansen used 14C, so about 13.5 cal ka, ESTIMATE) | yr BP | Prince Albert, about 53.2 N | Christiansen and Schmid 2005, "Glacial Geology of Southern Saskatchewan", Hardy Lecture, [PDF (scan, OCR'd)](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Geology-of-Southern-Saskatchewan.pdf) | full (OCR) | Medium |
| Desiccation after Lake Saskatchewan drained | upper 40 m of Battleford till and Haultain clays show preconsolidation from drying after drainage | m | Saskatoon Low | Christiansen and Schmid 2005, same | full (OCR) | Medium |
| Other named Saskatchewan proglacial lakes | Melfort, Meadow Lake, Cree, Athabasca, Saltcoats, Indian Head (no numbers given) | - | Saskatchewan | Dale, esask; Christiansen 1977 | full | - |
| Proglacial lakes in general | "covered thousands of square kilometres of Saskatchewan" | km2 | Saskatchewan | Dale, esask | full | Low (no number) |
| Why lakes formed and failed | land slopes north and was pressed down by the ice; dams of ice and sediment; most lakes unstable and drained suddenly; triggers: dam failure, a lower outlet opened by ice retreat, overflow from an upstream lake outburst | - | prairies, US and Canada | Kehew and Lord, SERC vignette, [Carleton SERC](https://serc.carleton.edu/vignettes/collection/36631.html) | full | Medium-high |

### 2.4 Meltwater spillways

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Spillway width and depth (typical) | width 1 to 4 km; depth 25 to 150 m; trench-shaped, steep sides, near-uniform width | km, m | Saskatchewan, ND, Manitoba spillways | Kehew and Lord, SERC vignette (citing Kehew et al. 2009; Kehew and Lord 1986, 1987), [SERC](https://serc.carleton.edu/vignettes/collection/36631.html) | full | High |
| Scoured upland beside the inner channel | about 10 km wide (Souris spillway) | km | south-east Saskatchewan | same | full | Medium-high |
| Qu'Appelle spillway | length 400 km; floor width 2,500 m; relief 160 m; cut in drift and bedrock; drained meltwater and river runoff | km, m | Saskatchewan | Christiansen 1977, inventory sheet p. 1, [PDF](https://wsask.ca/wp-content/uploads/2026/02/Glacial-Spillways-in-the-Prairies-0004-002.pdf) | full (OCR and checked against page image) | High |
| Qu'Appelle valley depth | some 130 m | m | Saskatchewan | Dale, esask "Glaciation" | full | Medium |
| Qu'Appelle valley fill | alluvium up to 90 m thick | m | Qu'Appelle valley | Christiansen 1977, p. 8 | full (OCR) | Medium-high |
| Milk River spillway | 240 km long, 1,200 m wide, 150 m relief | km, m | Alberta | Christiansen 1977, inventory | full (OCR, not image-checked) | Medium |
| Battle spillway | 290 km long (width not legible in OCR) | km | Alberta-Saskatchewan | Christiansen 1977, inventory | full (OCR) | Medium |
| Number of well-developed prairie spillways evaluated | 21 (Qu'Appelle, Milk River, Battle, Pembina, Assiniboine, Clearwater, Big Muddy, Souris, Tramping Lake, Sounding Creek, Etzikom, Thunder Creek, Whitebear, Chin, Pipestone, Cutarm, Lewis, Neidpath, Spruce Creek, Crawling Valley, Pass Creek) | count | Prairie Provinces | Christiansen 1977, Table 1 | full (OCR) | High |
| Two kinds | spillways along the ice edge (Pipestone) and spillways far from it (Souris), split by uplands such as Moose Mountain | - | south-east Saskatchewan | Christiansen 1977 | full (OCR) | High |
| Today | spillways are "out of equilibrium": underfit streams, marshes, lakes on the floor; valleys filling with sediment | - | prairies | Christiansen 1977 | full (OCR) | High |
| North Saskatchewan River alluvium | deposition began about 11,000 years ago (radiocarbon on wood), continuing at 2.4 mm per year | mm/yr | Saskatoon area | Christiansen and Schmid 2005 | full (OCR) | Medium |

### 2.5 Land near the ice: dead ice, first plants, spruce

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Stagnant (dead) ice under debris | dead-ice moraine formed between about 12,000 and 9,000 years ago; buried ice lasted until about 9,000 years ago, nearly 3,000 years after active ice left; thin-debris areas ice-free by 12,000 | yr BP (type not stated) | Missouri Coteau, North Dakota (stand-in: same ice lobe system as south-west Saskatchewan Coteau) | Bluemle, "Buried glaciers", NDGS, [NDGS](https://www.dmr.nd.gov/dmr/buried-glaciers) | full | Medium (survey popular article) |
| Forest on top of buried ice | about 10,000 years ago: spruce, tamarack, birch, poplar and aquatic mosses on the debris; fish and clams in lakes; mammoth and elk present | - | same | Bluemle, same | full | Medium |
| First plants after the ice | a non-analog plant community (no modern match) colonised the northern Great Plains immediately after deglaciation | - | northern Great Plains | Yansa, INQUA 2003 abstract, [GSA confex](https://gsa.confex.com/gsa/inqu/webprogram/Paper54712.html) | abstract | Medium |
| White spruce parkland | Picea glauca with prairie herbs in south-east North Dakota by 11,500 14C BP (about 13.4 cal ka, ESTIMATE), replaced by grassland about 11,000 14C BP (about 12.8 cal ka); spruce parkland 10,300 to 10,000 14C BP (about 12.1 to 11.5 cal ka) further north in Saskatchewan | 14C BP | ND and Saskatchewan | Yansa 2003, same | abstract | Medium |
| White spruce cones and needles | wood dated 10,200 14C BP (about 11.9 cal ka, ESTIMATE) | 14C BP | Andrews site, southern Saskatchewan | "The Landscape Context for Early Postglacial Paleoindian Occupation on the Northern Plains", CAA abstract, [CAA](https://canadianarchaeology.com/caa/node/10098) | abstract (authors not shown) | Medium |
| Aspen and other wood | 10,150 to 9,800 14C BP | 14C BP | Jenner and Webb sites, south-east Alberta | same | abstract | Medium |
| Open, probably arid landscape | 12,000 to 10,000 14C BP | 14C BP | northern Montana pollen | same | abstract | Medium |
| Treeless zone at the ice front | before about 9,000 years BP no tree pollen near La Ronge (ice stagnant, polar air); tree pollen important by about 8,500; alder then pine 8,000 to 6,700 | yr BP | La Ronge, about 55 N | Wilson 1981 thesis, [HARVEST](https://harvest.usask.ca/items/a0c28593-fea1-405f-8566-4b1820156144/full) | abstract | Low-medium (older chronology) |
| Spruce forest near Lake Agassiz | open forest of spruce and deciduous trees with sagebrush openings by about 11,500 years ago; spruce and marsh on newly exposed lake floor 11,200 to 9,900 | yr BP | North Dakota shore of Agassiz | Bluemle, North Dakota Notes No. 5 | full | Medium |
| Spruce migration speed | about 70 m per year (macrofossil) | m/yr | general | Feurdean et al. 2013 (already in 33-slow-climate.md) | - | - |

### 2.6 Climate, 13 to 8 cal ka

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| July mean, Canadian prairies (CANPR, 141 pollen sites, 100-yr steps) | 13.0 ka 11.26; 12.9 ka 11.88; 12.5 ka 13.44; 12.0 ka 13.77; 11.7 ka 15.06; 11.0 ka 14.85; 10.5 ka 15.74; 10.0 ka 15.16; 9.5 ka 16.52; 9.0 ka 16.84; 8.5 ka 16.95; 8.2 ka 17.23; 8.0 ka 17.60; 0 ka 17.62 | C | Canadian prairies, cal yr BP | Viau, Gajewski, Sawada and Fines 2006, JGR 111:D09102, [NOAA data file](https://www.ncei.noaa.gov/pub/data/paleo/pollen/recons/northamerica/viau2006namerica-temp.txt) | data (full file) | Medium (method: modern analogue technique) |
| Same, as offset from 0 ka | 13 ka -6.4; 12 ka -3.9; 11 ka -2.8; 10 ka -2.5; 9 ka -0.8; 8 ka 0.0 | C | ESTIMATE: value minus 17.62 | derived | - | Medium |
| Earliest CANPR values | 13.1 to 13.6 ka: 6.8 to 9.7 C, jumping between neighbouring centuries | C | same | same | data | Low (few deglaciated sites then; treat as noise) |
| Century-to-century noise in CANPR | swings of about 0.5 to 1.2 C between adjacent 100-yr steps (e.g. 10.6 ka 15.41, 10.7 ka 16.57, 10.8 ka 15.43) | C | same | same | data | - |
| Central boreal Canada (50 to 70 N, 80 to 120 W; includes central Saskatchewan and Manitoba sites) July anomaly vs 0 ka | 11.9 ka +0.9; 11.0 ka +1.8; 10.0 ka +2.8; 9.0 ka +1.9; 8.0 ka +0.7 | C | pollen, cal yr BP; site density 6 to 25 | Viau and Gajewski 2009, J. Climate 22:316, [NOAA data file](https://www.ncei.noaa.gov/pub/data/paleo/pollen/recons/northamerica/viau2009boreal-canada.txt) | data (full file) | Low-medium (few sites before 10 ka) |
| Central boreal Canada January anomaly | 11.8 ka +4.5; 11.0 ka +3.0; 10.0 ka +2.8; 9.0 ka +1.2; 8.0 ka +1.4 | C | same | same | data | Low-medium |
| Central boreal Canada annual precipitation anomaly | 11.3 ka -133; 11.0 ka -62; 10.2 ka -131; 10.0 ka -99; 9.0 ka -44; 8.0 ka -4 | mm | same | same | data | Low-medium |
| CONFLICT | Viau 2006 prairie July: 2.5 to 3.9 C COLDER than today at 12 to 10 ka. Viau and Gajewski 2009 central boreal: 1.8 to 2.8 C WARMER in July and about 3 C warmer in January at 11 to 10 ka, and drier. Different regions and site sets (prairies vs 50 to 70 N boreal) and both use the same method, so both can be "right" for their area; neither should be used blindly for one 52 N cell | - | - | both files above | data | - |
| Early Holocene continental annual temperature | more than 2 C below last two millennia | C | North America and Europe | Marsicek et al. 2018 (already in 33-slow-climate.md) | - | - |
| Pollen-based 6 and 21 ka global reconstructions (Bartlein et al. 2011) | cover only 6 ka and 21 ka, so give nothing for 13 to 8 ka | - | global | Bartlein et al. 2011, Climate Dynamics, [Reading record](https://centaur.reading.ac.uk/29667/) | title only | High (on scope) |
| Chironomid (midge fossil) July temperatures, nearest found | late glacial minimum 12.5 C (about 2 C below modern inferred); YD cooling up to about 3 C; early Holocene (10.5 to 8 cal ka) 16 to 18 C, 2 to 3 C above modern | C | Lake Stowell, coastal British Columbia (stand-in; Pacific climate, NOT prairie) | Lemmen and Lacourse 2018, J. Paleolimnology 59:427, [UVic record](https://dspace.library.uvic.ca/items/69c91b67-bd74-4ea0-93f7-0af0570cf8f6/full) | abstract | Low as a prairie stand-in |

### 2.7 Younger Dryas (12.9 to 11.7 ka) and the 8.2 ka event in the interior

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| YD signal in prairie July series | none: CANPR rises from 11.88 C (12.9 ka) to 15.06 C (11.7 ka) | C | Canadian prairies | Viau et al. 2006 data file | data | Medium (100-yr pollen steps can smooth; pollen lags) |
| YD spatial pattern | cooling pronounced in north-east US, muted in north-central US | qualitative | eastern North America pollen | GRL 2020, doi 10.1029/2020GL090031, [USGS record](https://pubs.usgs.gov/publication/70224302) | abstract | Medium (no number for the midcontinent in the abstract) |
| YD effect on the ice edge | retreat slowed to 160 m/yr or less or stopped; Cree Lake moraine built over 600 km | m/yr | Interior Plains | Norris et al. 2020 | full | Medium-high |
| YD effect on lakes | Lake Agassiz fell abruptly about 12.9 cal ka; floor exposed over 1,000 years | - | Agassiz | Teller 2013 abstract | abstract | Medium |
| YD in pollen elsewhere in Canada | clearest reversal in Nova Scotia: shrub tundra back to herb tundra, boreal woodland back to shrub tundra | qualitative | Nova Scotia (NOT interior) | Dyke 2004 | full | High (for that place) |
| 8.2 ka event size vs YD | about one-third the duration and temperature amplitude of the YD (Greenland-based comparison) despite about 17 times the freshwater (163,000 vs 9,500 km3) | ratio | North Atlantic / Greenland | Dyke 2004 | full | Medium |
| 8.2 ka signal in prairie July series | none clear: 8.4 ka 16.89, 8.3 ka 17.22, 8.2 ka 17.23, 8.1 ka 17.35, 8.0 ka 17.60 C | C | Canadian prairies | Viau et al. 2006 data file | data | Medium |
| 8.2 ka in central boreal series | July anomaly drops from +2.03 (8.3 ka) to +0.50 (8.1 ka); but similar drops occur at 8.6 to 8.7 ka, so within noise | C | central boreal Canada | Viau and Gajewski 2009 data file | data | Low |
| 8.2 ka in Minnesota | about 8.2 cal ka Elk Lake switched from a wind-protected lake in boreal forest to a well-mixed lake in open prairie savanna, with north-westerly wind-blown dust probably from the dry Agassiz floor; read as a lasting change in atmospheric circulation (start of the mid-Holocene dry period), not a short cold pulse | qualitative | Elk Lake, north-west Minnesota (varved) | QSR 21:1763-1775 (2002), [USGS record](https://pubs.usgs.gov/publication/70207733) | abstract | Medium-high |

### 2.8 Modern baseline: Saskatoon Diefenbaker International Airport (52.17 N, 106.72 W), ECCC

Source for all rows unless marked: Environment and Climate Change Canada climate normals 1981 to 2010, station 4057120, via the MSC GeoMet API, [api.weather.gc.ca climate-normals](https://api.weather.gc.ca/collections/climate-normals/items?CLIMATE_IDENTIFIER=4057120&f=json&limit=2000). Read: data (full). Confidence: High.

| Month | Mean daily T (C) | s.d. of monthly mean T (C) | Mean daily max (C) | Mean daily min (C) | Total precip (mm) | s.d. precip (mm) | Rain (mm) | Snow (cm) | Mean snow depth (cm) |
|---|---|---|---|---|---|---|---|---|---|
| Jan | -15.45 | 4.79 | -10.14 | -20.70 | 14.77 | 9.50 | 0.86 | 17.50 | 13.72 |
| Feb | -12.54 | 4.08 | -7.19 | -17.84 | 8.83 | 4.96 | 0.60 | 10.19 | 13.92 |
| Mar | -5.37 | 3.43 | -0.25 | -10.47 | 15.64 | 9.78 | 3.30 | 14.60 | 6.89 |
| Apr | 4.68 | 2.04 | 11.20 | -1.87 | 22.74 | 17.43 | 15.51 | 7.95 | 0.48 |
| May | 11.18 | 1.65 | 18.24 | 4.07 | 42.96 | 31.65 | 40.20 | 2.27 | 0.04 |
| Jun | 15.83 | 1.69 | 22.41 | 9.19 | 65.79 | 38.35 | 65.79 | 0 | 0 |
| Jul | 18.46 | 1.34 | 25.26 | 11.61 | 60.33 | 25.68 | 60.33 | 0 | 0 |
| Aug | 17.63 | 2.07 | 24.87 | 10.34 | 42.57 | 25.15 | 42.57 | 0 | 0 |
| Sep | 11.40 | 1.58 | 18.27 | 4.47 | 35.44 | 25.74 | 34.07 | 1.20 | 0.02 |
| Oct | 3.96 | 1.67 | 10.20 | -2.30 | 18.78 | 16.47 | 10.64 | 8.32 | 0.72 |
| Nov | -5.96 | 3.82 | -1.22 | -10.67 | 13.03 | 8.51 | 1.71 | 13.37 | 2.89 |
| Dec | -13.16 | 4.57 | -8.02 | -18.25 | 12.86 | 6.33 | 1.08 | 15.91 | 7.79 |
| Year | 2.56 | 1.16 | 8.64 | -3.54 | 353.74 | (see below) | 276.66 | 91.31 | - |

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Frost dates | mean last spring frost day-of-year 141 (about 21 May); mean first autumn frost day 258 (about 15 Sep); frost-free period 117 days | day | Saskatoon, 1981 to 2010 | ECCC normals, same | data | High |
| Growing degree-days above 5 C | 1,645.7 per year | C-days | same | ECCC normals | data | High |
| Days with min below -30 C | 14.3 per year (Jan 6.4) | days | same | ECCC normals | data | High |
| Diurnal range | July 13.65 C (25.26 - 11.61); January 10.56 C | C | ESTIMATE from normals | derived | - | High |
| Annual mean T, year to year (1981 to 2010, years with 25+ days each month, n = 29) | mean 2.47, s.d. 1.17; coldest 1996 -0.52; warmest 1987 5.08 | C | computed from ECCC daily data | ECCC climate-daily, [api.weather.gc.ca climate-daily](https://api.weather.gc.ca/collections/climate-daily/items?CLIMATE_IDENTIFIER=4057120&datetime=1981-01-01/2010-12-31&limit=11000&f=json) | data | High |
| July mean, year to year (n = 30) | mean 18.34, s.d. 1.36; range 15.2 (1993) to 21.0 (2007) | C | same | same | data | High |
| January mean, year to year (n = 30) | mean -15.43, s.d. 4.57; range -26.5 (1982) to -8.2 (2006) | C | same | same | data | High |
| Annual precipitation, year to year (n = 27) | mean 351.6, s.d. 82.8 (coefficient of variation 0.24, ESTIMATE); driest 2001 160 mm; wettest 2005 523 mm | mm | same | same | data | High |
| Hottest day each year | mean 35.2; range 31.1 to 40.6 | C | same, 1981 to 2010 | same | data | High |
| Coldest night each year | mean -38.0; range -44.9 to -26.5 | C | same | same | data | High |
| Record high (whole station record, 1892 onward) | 40.6 C on 1988-06-05 | C | Saskatoon | ECCC climate-daily, sorted query | data | High |
| Record low | -50.0 C on 1893-02-01 | C | Saskatoon | same | data | High |
| Wettest day | 96.6 mm on 1983-06-24 | mm | Saskatoon | same | data | High |
| Prevailing wind (most frequent direction) | SW (225) Dec to Feb; S (180) Apr, May, Oct, Nov; W to NW (270 to 315) Jun to Sep | degrees true | Saskatoon normals | ECCC normals | data | High |

## 3. How the sim should use it

Design files are in `/home/claude/livingsim/designs/`. Nothing there was edited.

**33-slow-climate.md**
- Open problem 1 ("Which region and which start?"): the Dalton maps show 52 N in Saskatchewan ice-free by about 14 cal ka (west) to 13 cal ka (east), and the live ice edge 400 to 700 km north by 12 cal ka. Options for the owner: (a) keep the map at 52 N and model the ice only as stagnant buried ice, kettle lakes and drained proglacial lake floors (true to place); (b) slide the map to about 55 to 57 N if a live ice edge on screen is wanted at 12 ka (then climate rows must use the central boreal series, not the prairie one); (c) put the map at the Saskatchewan-Manitoba border near 52 N to include the Lake Agassiz western shore (Agassiz was present there through 12 to 9 ka). This is a design decision, not a research one.
- Section 3.2 table: confirmed against the raw NOAA file (11 ka -2.77 C and 10 ka -2.47 C match). The series can be extended back to 13 ka (11.26 C, offset -6.4), but values before 12.9 ka come from few sites and swing wildly; recommend using 12.9 ka onward only.
- Section 3.3 (YD and 8.2 ka): research supports the current rule "no extra cold offset". Neither event shows in the prairie July series; the YD is described as muted in the north-central US; the 8.2 ka signal in Minnesota is a shift in wind and dryness, not a sourced temperature drop. Suggest making the 8.2 ka `event` row a dryness and wind change (dust from the Agassiz floor, lake mixing) rather than cold, tagged as qualitative.
- Section 3.4 rain (`p_mult`, ASSUMPTION): Viau and Gajewski 2009 give a sourced early Holocene series for central boreal Canada: annual precipitation 44 to 133 mm below today from 11.3 to 9 ka, near today by 8 ka. Against Saskatoon's 352 mm that is about 0.62 to 0.87 of modern (ESTIMATE). Could replace the unsourced curve shape for 12 to 8 ka, with the regional caveat.
- Row "Year-to-year spread (`noise_t`, `noise_p`) ... s.d. 3.5 C and 0.25, ASSUMPTION": replace with Saskatoon 1981 to 2010 values: monthly s.d. from 1.34 C (July) to 4.79 C (January), annual 1.16 to 1.17 C; annual precipitation s.d. 82.8 mm, coefficient of variation 0.24 (so 0.25 was close). Temperature noise should be month-dependent, not one 3.5 C number.
- Row "Modern Saskatoon airport July / January ... SOURCED (secondary)": upgrade to primary ECCC normals (18.46 / -15.45 C); the wave mean and half-swing become M about 1.5 C, A about 17.0 C (ESTIMATE: (18.46 - 15.45) / 2 = 1.51; (18.46 + 15.45) / 2 = 16.96).
- Row "First frost stand-in (daily mean below 0 C), ASSUMPTION": ECCC gives mean daily min and max for every month and mean first autumn frost day 258 and last spring frost day 141 (117 frost-free days). A diurnal half-range (about 6.8 C in July, 5.3 C in January, ESTIMATE) can turn the daily mean into a daily minimum, and the frost dates give a check for section 7.
- Row "Winter offset 12,000 to 10,900 years ago held at -3.53 C, ASSUMPTION": the only regional winter series found (central boreal) says January was WARMER than today (+3 to +4.5 C) at 11.8 to 11 ka. This conflicts with the hemisphere series now used. Flag to the owner; do not swap silently.

**30-seeded-geology.md**
- Row "Till thickness on plains, seed draw, range to be sourced": drift 50 to 300 m south of the Shield in Saskatchewan (Encyclopedia of Saskatchewan, secondary). Usable as the draw range until a survey drift-thickness map is read. Christiansen and Schmid 2005 also give local section numbers (e.g. up to 110 m of Battleford till in the Saskatoon Low).

**31-living-map.md** (rivers, floods, lakes)
- Spillways as seed features: 1 to 4 km wide, 25 to 150 m deep, with a scoured upland strip up to about 10 km wide; a big one like the Qu'Appelle is 400 km long, 2.5 km wide, 160 m deep, now half filled (up to 90 m alluvium) with underfit streams, marshes and lakes on the floor. On a 220 km map that is a 20-cell-wide (128 m cells) trench crossing the whole map.
- Proglacial lake outbursts: Agassiz had at least 18 sudden drops of 8 to 110 m; single releases 1,600 to 9,500 km3. Lake Regina lasted under 1,000 years and ended in one catastrophic drainage. These can be dated `event` rows in the 33 driver or one-off map changes.
- River aggradation rate (row "Bed aggradation rate per reach, ASSUMPTION"): one sourced value, North Saskatchewan River alluvium accumulating 2.4 mm per year since about 11,000 years ago (Christiansen and Schmid 2005).

**32-barriers-travel-cost.md**
- Spillways are the main long barriers on a deglaciated prairie map: steep walls 25 to 160 m high, 1 to 4 km floors with marshes and lakes. Lake Agassiz shoreline and drained lake floors (flat, wet, dusty when dry) also matter for travel.

**18-fire-land-management.md, 20-overuse-of-land.md** (vegetation)
- First cover after ice: a non-analog open community, then white spruce parkland with prairie herbs (Saskatchewan about 12.1 to 11.5 cal ka; south-east ND about 13.4 cal ka), then grassland in the south. Dead-ice uplands could carry spruce, tamarack, birch and poplar on debris for up to about 3,000 years after the ice left.

## 4. GAPS

1. **Chironomid temperature records for Saskatchewan or Manitoba, 13 to 8 ka**: none found (only a coastal BC stand-in). Next: search Porinchu, Walker, Pienitz chironomid Holocene prairie; Lake of the Woods; Alberta foothill lakes; Journal of Paleolimnology and Quaternary Science Reviews 2005 to 2024. My web search allowance for this session ran out before I could run this search (a follow-up session could continue).
2. **Christiansen 1979, CJES 16:913-938 ("The Wisconsinan deglaciation of southern Saskatchewan and adjacent areas")**: the primary source for Lakes Regina, Souris, Indian Head and Saskatchewan (stages, levels, dates). The cdnsciencepub page failed to load. Next: a library copy, or the Saskatchewan Research Council reports on wsask.ca (e.g. "Geology and Groundwater Resources of the Regina Area, Report No. 2", 1961).
3. **Lake Souris numbers** (area, depth, outburst volume): not found. Leads: Lord 1988 "Glacial Lake Souris" (UND thesis/NDGS), Kehew and Clayton 1983 (GAC Special Paper 26), Kehew and Lord 1986/1987 (GSA Bulletin). Search ran out.
4. **Lake Agassiz maximum depth** at named stages: only "Winnipeg under about 213 m at times" (1990 popular source). Leverington 2000/2002 full text (bathymetry maps) would give depth fields; the Smithsonian repository returned "temporarily unavailable".
5. **Glacial Lake Saskatchewan area and depth**: only "almost 2,000 years" and the Prince Albert delta date. Lead: Christiansen, Sauer and Schreiner 1995, CJES 32:334-348 (Nipawin delta).
6. **Calendar vs radiocarbon confusion** in older sources (Bluemle, Buchner, Wilson, Christiansen): they give "years ago" without saying which. I converted only where the source is clearly radiocarbon.
7. **Interior Younger Dryas and 8.2 ka magnitudes in degrees**: none found as a number. Leads: Yu and Wright 2001 (Earth-Science Reviews, Agassiz flood effects on climate), Fastovich et al. 2020 GRL full text (blocked), Hou et al. Hawk Lake? (not checked).
8. **Viau 2006 vs Viau and Gajewski 2009 sign conflict** for 11 to 9 ka: needs the papers' site lists for the CANPR region to see which sites drive each. CANPR region bounds are not stated in the data file.
9. **Prince Albert normals** (the second requested station): not fetched. Same API, station climate identifier for Prince Albert A (not looked up).
10. **Ice-margin positions as numbers**: I read latitudes by eye from Dalton Fig. 12. For map work, download the Dalton 2020 shapefiles (Appendix; Durham repository [worktribe](https://durham-repository.worktribe.com/output/1268675)) and Norris et al. 2020 supplement, and intersect with 52 N.
11. **Bartlein et al. 2011** covers only 6 and 21 ka; no gridded pollen climate for 13 to 8 ka was found for this region beyond the two Viau series.
12. **First pioneer plants by name** (e.g. Dryas, Shepherdia, Artemisia, Salix) and their timing in Saskatchewan: only "non-analog vegetation" found. Lead: Yansa 2006 QSR 25:263 full paper; Ritchie 1976 Can. J. Bot.
