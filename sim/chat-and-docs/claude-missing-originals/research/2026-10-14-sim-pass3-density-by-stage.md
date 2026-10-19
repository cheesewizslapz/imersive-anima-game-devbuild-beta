# Human population density by stage, hunter-gatherers to about 1750 CE (pass 3)

Purpose: reality-check numbers for a civilization simulation. They are for comparing a finished run against, never for tuning the run. Units are persons per km2 unless stated. To convert the per-100-km2 convention used by Kelly and Kroeber, divide by 100.

Conventions used below:
- ESTIMATE means I did the arithmetic myself, and the arithmetic is shown.
- Where an area figure (England 130,279 km2, Iceland about 103,000 km2, mainland Norway about 323,800 km2, Sweden about 450,000 km2, Finland about 338,000 km2, Europe incl. European Russia about 10.18 million km2) is used in an ESTIMATE, that area is a standard reference value I did NOT fetch from a source in this pass. Treat those densities as one confidence level lower than the population figure they come from.
- "Global land" for HYDE means 13,037 Mha = 130.37 million km2 (Antarctica excluded), printed in the HYDE paper itself.
- Pages I read in full or by text extraction are marked READ. Pages where only a summariser tool returned text (publisher pages blocked by bot checks) are marked SUMMARISED and carry lower confidence.
- Existing pass notes in this folder (forager_densities.md) already hold the mobile-forager data and the Kroeber/Kelly tables. I reuse a few of those rows and cite the primary source URL.

---

## 1. Density by stage (persons per km2), with region and date

### Takeaway
Measured regional densities climb from about 0.01 to 0.1 (mobile foragers) to about 0.3 to 0.4 (Northwest Coast and California foragers on a culture-area basis; up to 8 to 9 in the richest Chumash coast), about 0.4 to 0.6 for the first LBK farmers across a 38,000 km2 Rhineland block, 11 to 26 for Roman-period Rhineland and Italy, and 13 to 37 for medieval England. Whole-continent and world averages are far lower than good-farmland regional peaks: global 0.03 at 10,000 BCE, about 1.8 at 1 CE, about 3.9 at 1500 (HYDE), about 5.5 at 1750 (McEvedy and Jones via Kremer). Settlement-footprint densities (14 to 28 inside the land one LBK village used) are an order of magnitude above the regional average, so a sim must say which scale it is reporting.

### Cited Findings

#### Master table

| Stage | Region | Date range | Persons per km2 | Source URL | Confidence |
|---|---|---|---|---|---|
| Mobile foragers | Binford dataset, world | recent ethnographic | median 0.044, mean 0.12 | see forager_densities.md; Kelly 2013 PDF https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf | Medium (secondary compilation; user already knows 0.01 to 0.1) |
| Whole world, Epipalaeolithic | Global average (HYDE) | 10,000 BCE | 0.03 (range 0 to 0.07); 4.4 M people (range <0.01 to 8.9 M) | https://essd.copernicus.org/articles/9/927/2017/essd-9-927-2017.pdf | Medium-low (model, wide range) |
| Complex foragers (delayed return) | Northwest Coast culture area | contact era, c. 1774-1850 (Boyd's pre-contact total 183,661) | 0.283 area mean; sub-areas 0.09 to 0.64 | https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf (Kroeber 1939 Table 8, via forager_densities.md); Boyd total in review https://ojs.library.ubc.ca/index.php/bcstudies/article/download/185158/184537/191787 | Medium |
| Complex foragers | California culture area | contact era | 0.433 area mean; Pomo 1.96 to 6.33; Chumash coast 8.4 to 9.0; interior/desert 0.12 to 0.40 | same Kroeber URL; Chumash/Pomo rows via Kelly in forager_densities.md | Medium (Chumash row Medium-low) |
| Complex foragers | Jomon Japan | Initial to Final Jomon, peak Middle Jomon (c. 5000 to 4000 cal BP) | numbers not retrieved. Only the pattern: Koyama (1978, 1984) site-count estimates show population rising fast Initial to Middle Jomon, peaking in Middle Jomon, then declining; densest in NE Japan (Chubu, Kanto, Tohoku) | https://anthropology.berkeley.edu/sites/default/files/habu_growth_decline.pdf | Pattern only. No density number found (see Gaps) |
| Early Neolithic farmers, single site | Anatolia, Catalhoyuk | heyday c. 8600 years ago | 600 to 800 people on a site of "nearly 26 US football fields" (about 13 ha). Earlier estimates 2,800 to 10,000 | https://sciencenews.org/?p=3139707 (SUMMARISED, citing Kuijt and Marciniak 2024, J Anthropological Archaeology 74) | Medium-low (secondary news summary of the study) |
| Early Neolithic farmers, regional | Central Europe, Rhineland (Geschichtlicher Atlas block, 37,989 km2), LBK | 51st century BCE | 0.42 (6 persons per house); 0.6 +/- 0.1 (8.5 per house). Older suggestions 1.5 to 2.0 | https://dendrolabor.phil-fak.uni-koeln.de/fileadmin/ufg/pdf/labore/AZG/Zimmermann_Wendt_Frank_Hilpert_PPS_75_LA.pdf (READ) | High for the method and arithmetic; Medium for the house-size input |
| Early Neolithic farmers, settlement footprint | Slovakia, Vrable LBK | settlement active c. 250 years, mid to late 51st century BCE end (authors: about 300 houses, about 30 in use at once, 8.5 per house) | about 250 people on a footprint of 9 to 18 km2 = 14 to 28 per km2 (ESTIMATE: 250/18 = 13.9; 250/9 = 27.8) | https://macau.uni-kiel.de/servlets/MCRFileNodeServlet/macau_derivate_00001840/0959683619857239.pdf (READ). Authors assume 3 to 6 ha per person of arable plus forest grazing | Medium (footprint is the authors' land-use model, not a measured territory) |
| Plains village farmers (maize), cold short season | Mandan (North Dakota), Missouri River | 1750 | 9,000 people (1750), about 4,400 by 1780, 1,000 to 1,500 after the 1781 smallpox. ESTIMATE of broad density: 9,000 / 48,562 km2 = 0.19. Area = the 12 million acres (x 0.00404686 = 48,562 km2) later recognised as Mandan, Hidatsa and Arikara hunting-and-use land (1851), so this is a lower bound for Mandan alone and the territory is horse-era | https://dice.missouri.edu/assets/docs/siouan/Mandan.pdf (READ) | Low-Medium (the 1750 figure is a modern estimate; area mismatched in date and in the tribes it covers) |
| Plains village, village scale | Mandan villages, before 1781 | pre-1781 | 75 to 130 lodges per village at about 10 people per lodge = 750 to 1,300 per village | same Mandan.pdf URL | Medium-low (10 per lodge is an estimate) |
| Prairie culture area (includes village farmers) | North American Prairies | contact era | 0.0453 | Kroeber 1939 Table 8 URL above, via forager_densities.md | Medium-low (mixed with hunter groups; horse and epidemic era) |
| Mississippian | Cahokia, American Bottom | c. 1050 to 1200 (Stirling phase 1100 to 1200) | site only: 10,000 to 25,000 people at the peak ("most estimates" 10,000 to 20,000). No regional km2 density found | https://scalar.usc.edu/works/archaeology-of-complex-societies/media/the-mississippian-world (course page, READ) | Low (teaching page, not primary) |
| Bronze Age | Southern Mesopotamia, Egypt, Indus | 3000 to 1200 BCE | not retrieved (see Gaps). Global average context: 50 M people at 1000 BCE on 130.37 M km2 land = 0.38 (ESTIMATE; Kremer's figure over my land area) | https://gwern.net/doc/economics/1993-kremer.pdf (READ) | Low for regional numbers: none found |
| Iron Age | Central Europe, lower Rhine | late Bronze to Iron Age | no density retrieved. The Rhineland team notes open fields and pasture only became general from the late Bronze or early Iron Age, and that the Roman density is several times the LBK density | Zimmermann PPS URL above | Qualitative only |
| Roman, Rhineland | Roman Rhineland west of the Rhine (22,848 km2) | 2nd century CE | 10.8 to 17.9 (247,437 to 408,773 people). Check: 247,437/22,848 = 10.83; 408,773/22,848 = 17.89 | Zimmermann PPS URL above (READ) | Medium-high for method; wide range |
| Roman, Germania inferior south | 7,000 km2, loess 2,000 km2 | Roman | 20 to 25.7 (140,000 to 180,000 people, no military); grave-based estimate only 4 in the Julicher Borde | same Zimmermann URL (READ; cites Rothenhofer 2005 and Gaitzsch 2002) | Medium |
| Roman, Italy | peninsular Roman Italy | 14 CE and mid-1st century | Scheidel: 5 to 6 M non-metropolitan people on Beloch's 100,000 km2 cultivable = 50 to 60 per km2 cultivable, or 20 to 24 per km2 of all land. Witcher survey near Rome: 49 per km2 cultivable (36 per km2 all land) preferred, up to 97 (72 all land) generous. Italy total 6 M (Beloch) up to 14 to 16 M (Lo Cascio high school); empire 45.5 M (14 CE) to 61.4 M (164 CE) in the Beloch-Brunt-Frier family | https://homepages.uc.edu/~martinj/Latin/Roman_Population/Scheildel%20-%20Roman%20population%20Size.pdf (READ) | Medium (the debate is open; low and high schools differ by 2 to 3 times) |
| Whole world | Global average (HYDE) | 5000 BCE | 19 M (range 2 to 36 M) = 0.15 per km2 (ESTIMATE: 19/130.37) | HYDE ESSD URL above | Low |
| Whole world | Global average (HYDE) | 1 CE | 232 M (range 58 to 406; literature 170 to 330) = 1.78 (ESTIMATE: 232/130.37) | HYDE URL | Medium-low |
| Early medieval | Global (HYDE) | 500 CE | 253 M = 1.94 (ESTIMATE) | HYDE URL | Low |
| Early medieval | Iceland, settlement phase | 870 to 1100 | population rose; one model gives about 0.05% to 0.59% a year growth for comparable ethnographic populations, and Iceland was calculated in the same range for 970 to 1095 | https://www.eaglehill.us/JONAonline/articles/JONA-Sp-7/11-Lynnerup.shtml (READ) | Low (no absolute density; Iceland later 40,000 to 60,000 for centuries) |
| High medieval | England | 1086 (Domesday) | 1.71 M = 13.1 per km2 (ESTIMATE: 1.71e6/130,279). Other Domesday-based estimates 1.11 M (Russell), 1.45 to 1.60 M (Darby), 1.87 M (Harvey) = 8.5 to 14.4 | https://warwick.ac.uk/fac/soc/economics/seminars/seminars/conferences/venice3/programme/english_medieval_population.pdf (READ) | Medium |
| High medieval | England | 1315 | 4.69 M = 36.0 per km2 (ESTIMATE) | Broadberry, Campbell, van Leeuwen (Warwick URL above) | Medium (Russell 3.7 M and Postan 6 M bracket it, so 28 to 46) |
| High medieval | England | 1348 peak | 4.81 M = 36.9 per km2 (ESTIMATE) | same | Medium |
| Post-plague | England | 1351 / 1377 / 1450 | 2.60 M = 20.0; 2.50 M = 19.2; 1.90 M = 14.6 (ESTIMATE) | same | Medium |
| High medieval | Europe incl. European Russia | 1000 | 40 M = 3.9 (ESTIMATE: 40/10.18) | https://www.economics.utoronto.ca/munro5/02POPME.docx (READ, lecture notes) | Low-Medium |
| High medieval | Europe | 1300 | 80 to 100 M = 7.9 to 9.8 (ESTIMATE) | same Munro URL | Low-Medium |
| Early modern | Europe | 1400 / 1500 | 52 to 60 M = 5.1 to 5.9; 61 M = 6.0 (ESTIMATE) | same Munro URL | Low-Medium |
| Early modern | World (HYDE) | 1500 | 503 M = 3.86 (ESTIMATE) | HYDE URL | Medium |
| Early modern | World (HYDE) | 1700 | 592 M (literature 410 to 680; HYDE range 444 to 740) = 4.54 (ESTIMATE) | HYDE URL | Medium |
| Early modern | World (McEvedy and Jones via Kremer) | 1750 | 720 M = 5.5 (ESTIMATE: 720/130.37) | Kremer URL above (READ) | Medium |
| Early modern | Europe | 1750 | 97 M = 9.5 (ESTIMATE: 97/10.18) | Munro URL | Low-Medium |
| Cold-winter, short season | Norway | 1750 | 641,980 people (Statistics Norway) = 1.98 per km2 on mainland Norway (ESTIMATE; area unsourced here). Dip in 1741-43: 637,769 (1740) to 613,379 (1743) = -3.8% | https://www.ssb.no/folketellinger/tabeller/3-13.html (READ) | Medium (population High; area Medium) |
| Cold-winter | Sweden within present borders | 1750 | about 1.78 M = 4.0 (ESTIMATE; area unsourced). Sweden's first reliable counts start 1749 | https://tacitus.nu/historical-atlas/population/scandinavia.htm (READ, table text garbled on the page, so I matched the 1750 column by position) | Medium-low |
| Cold-winter | Finland | 1750 | about 0.422 M = 1.25 (ESTIMATE; area unsourced) | same tacitus URL | Low-Medium (column matching) |
| Cold-winter | Iceland | 1703 and 1707-09 | 50,358 (1703 census; 50,140 after review) = 0.49 per km2 on 103,000 km2 (ESTIMATE; area unsourced). After the 1707 smallpox about 33,000 = 0.32; one-third died (about 18,000). Inhabited land is a small share of the island, so density on the settled lowland is several times this | https://mortality.org/File/GetDocument/hmd.v6/ISL/Public/InputDB/ISLcom.pdf (READ); 50,140 correction in https://septentrio.uit.no/index.php/1700/article/download/8416/9146/39699 (READ) | Medium (population High; density Medium) |
| Cold-winter | Norse Greenland | AD 1000 to 1500 | 1,500 to 2,000 people at peak (churchyard burial counts; Lynnerup 1998); founding population 300 to 800 (Keller 1986) | Lynnerup URL above (READ) | Medium for count; no km2 density found |
| Subarctic foragers | Eastern Subarctic (boreal Cree, Ojibwe, Montagnais) | contact era | 0.0111 (1.11 per 100 km2); Western Subarctic 0.0087 | Kroeber URL above, via forager_densities.md | Medium |

#### Further facts for Question 1
- The HYDE paper notes its own framework: deforestation by farming is fastest at aggregate densities of about 50 to 100 persons per km2, using logistic per-capita land use fitted to European history. — [Klein Goldewijk et al. 2017](https://essd.copernicus.org/articles/9/927/2017/essd-9-927-2017.pdf)
- HYDE: cropland was under 1% of global land until 1 CE (146 M ha at 1 CE), 2.2% in 1700 (293 M ha, range 220 to 367 M ha). Agriculture was 0.3% of land in 5000 BCE, 2.6% at 1 CE, 5.9% at 1500, 7.3% at 1700. — same URL, Table 6.
- Zimmermann et al. say that "not all areas suitable for use were in fact incorporated into settlement areas" in prehistory, so a carrying-capacity ceiling cannot be assumed to have been reached; many good areas were empty. — [Zimmermann et al. 2009](https://dendrolabor.phil-fak.uni-koeln.de/fileadmin/ufg/pdf/labore/AZG/Zimmermann_Wendt_Frank_Hilpert_PPS_75_LA.pdf)
- Domesday-era England: Domesday records households, converted with multipliers of 4.5 to 5; Russell's 1.11 M was too low, Broadberry et al. find 1.71 M. — Warwick URL above.

### Inferences
- A rule of thumb for scale: regional densities of the first farmers (0.4 to 0.6) sit only 4 to 10 times above rich foragers (0.3 to 0.4 on the Northwest Coast, 8 to 9 at the best Chumash coast). The big jump comes later with plough, manure and fallow-cropping systems (Roman 11 to 26; medieval England 13 to 37).
- Settlement-footprint figures (Vrable, 14 to 28 per km2) and regional figures (LBK 0.4 to 0.6) differ by 30 to 60 times in the same culture. A simulation that reports per-village footprint should compare to the footprint figure and a map-wide average to the regional figure.
- Pre-1750 Plains village densities (Mandan at about 0.2 across a 12 M acre area) are only about 1 to 2 times the Northwest Coast forager mean, which fits the idea that cold short-season farming adds little per km2 until stored surplus and trade are in place.

### Sim use: comparison bands by tech stage
(These are comparison ranges for judging a finished run, taken from the table above. Never feed them back in as targets. Each is a regional average over land the people use, unless stated.)

| Tech stage in sim | Region-wide band to compare to (persons per km2) | Footprint band (own territory only) | Evidence behind it |
|---|---|---|---|
| Mobile foraging | 0.01 to 0.1; median about 0.04 | n/a | Binford median 0.044; user's known range |
| Complex or delayed-return foraging (coast, salmon, acorn) | 0.1 to 0.7 culture-area; peaks of 8 to 9 on one rich coast | up to about 9 | Kroeber NW Coast 0.09 to 0.64, California mean 0.43, Chumash 8 to 9 |
| Early farming (first millennium of agriculture in an area) | 0.4 to 0.6 regionally (LBK); allow 1.5 to 2.0 as the old, higher guess | 14 to 28 (Vrable footprint) | Zimmermann 2009; Vrable footprint figure (The Holocene 29(10) 2019 paper) |
| Cold-season maize village farming (95 to 125 frost-free days) | 0.05 to 0.2 over the whole range including hunting land | village of 750 to 1,300 people on its fields | Mandan 1750 (0.19 on 12 M acres), Kroeber Prairies 0.045 |
| Bronze Age river-valley or plough farming | no regional number retrieved; world average 0.15 (5000 BCE) to 0.38 (1000 BCE) | n/a | HYDE and Kremer averages only |
| Iron Age farming with open fields | between LBK and Roman, no retrieved number | n/a | qualitative only |
| Classical-era plough agriculture, roads, towns | 10 to 25 for a provincial block (Rhineland 10.8 to 17.9; Germania inferior 20 to 25.7); Italy 20 to 24 over all land; 36 to 72 near Rome | n/a | Zimmermann 2009; Scheidel 2007 |
| Early medieval | world average about 1.9 (500 CE); England 1086 Domesday 13 (8.5 to 14.4 by author) | n/a | HYDE; Broadberry |
| High medieval to the Malthusian peak | England 36 to 37 at 1315-1348 (28 to 46 across schools); Europe average about 8 to 10 at 1300 | n/a | Broadberry; Munro |
| Post-plague trough | England 19 to 20 (1351 to 1377), 14.6 (1450) | n/a | Broadberry |
| Early modern 1500 to 1750 | world average 3.3 to 3.9 (1500), about 5.5 (1750); Europe about 9.5 (1750); Norway about 2.0, Sweden about 4.0, Finland about 1.2, Iceland 0.3 to 0.5 (1750) | n/a | HYDE; Kremer; SSB; tacitus |

### Gaps
- Jomon density: the only open Jomon sources fetched (Habu, Berkeley PDF; Japanese Journal of Archaeology vol 12 PDF with unreadable Japanese fonts; minpaku SES02_002 and SES09_003 PDFs, with font errors) gave pattern, not persons per km2. Koyama 1978 headline numbers (a total near 261,000 at the Middle Jomon peak) are widely repeated but I could not read them in a primary open text this pass.
- Early Neolithic Near East regional density (PPNA/PPNB Levant, Anatolia): no persons-per-km2 found. Only the single-site Catalhoyuk figure.
- Mississippian regional density and Plains village (Hidatsa, Arikara, Pawnee) area/density at village scale: Cahokia site count only.
- Bronze Age and Iron Age regional densities (Mesopotamia, Egypt, Indus, Aegean, Iron Age Europe): not found as numbers. See consolidated routes at the end.
- Frost-free-day counts for Bismarck/Knife River: not retrieved (see Question 4).

---

## 2. Global and regional population series

### Takeaway
All the long series agree on shape (about 4 M at 10,000 BCE, 5 to 19 M at 5000 BCE, 50 to 100 M at 1000 BCE, 170 to 232 M at 1 CE, 265 to 323 M at 1000 CE, 425 to 503 M at 1500, 600 to 720 M by 1700 to 1750) but disagree sharply in the deep past: 5000 BCE differs fourfold (Kremer 5 M versus HYDE 19 M) and HYDE's own uncertainty at 1 CE is 58 to 406 M. HYDE builds its pre-1950 numbers largely on McEvedy and Jones (1978), Livi-Bacci (2007) and similar, so the series are not independent.

### Cited Findings

| Year | Kremer 1993 Table I (from McEvedy and Jones 1978, Deevey 1960 for pre-10,000 BCE) | HYDE 3.2 (Klein Goldewijk et al. 2017), best estimate and range | Notes |
|---|---|---|---|
| 10,000 BCE | 4 M | 4.4 M (<0.01 to 8.9 M); literature 1 to 20 M, most under 6 M | HYDE density 0.03/km2 |
| 5000 BCE | 5 M | 19 M (2 to 36 M); literature 5 to 20 M | The 4x gap is the biggest in the table |
| 1000 BCE | 50 M | not printed in the text I extracted | Kremer rate 0.14% per year here |
| 1 CE | 170 M | 232 M (58 to 406 M); literature 170 to 330 M | |
| 500 CE | 190 M at 400 CE, 200 M at 600 CE (no 500 CE row) | 253 M (101 to 406 M); literature 190 M | |
| 1000 CE | 265 M | 323 M (176 to 568 M); literature 253 to 345 M | |
| 1500 CE | 425 M | 503 M | |
| 1700 CE | 610 M | 592 M (444 to 740 M); literature 410 to 680 M | |
| 1750 CE | 720 M | (HYDE text prints 1700 and 1800 only) 1800: 943 M, literature 890 to 1000 M | |

- Kremer Table I, exact values: 1,000,000 BCE 0.125 M; 300,000 BCE 1 M; 25,000 BCE 3.34 M; 10,000 BCE 4 M; 5000 BCE 5 M; 4000 BCE 7 M; 3000 BCE 14 M; 2000 BCE 27 M; 1000 BCE 50 M; 500 BCE 100 M; 200 BCE 150 M; 1 CE 170 M; 200 CE 190 M; 400 CE 190 M; 600 CE 200 M; 800 CE 220 M; 1000 CE 265 M; 1100 320 M; 1200 360 M ("Mongol Invasions"); 1300 360 M ("Black Death" column label); 1400 350 M; 1500 425 M; 1600 545 M ("30 years war, Ming collapse"); 1650 545 M; 1700 610 M; 1750 720 M; 1800 900 M. — [Kremer 1993](https://gwern.net/doc/economics/1993-kremer.pdf)
- Kremer says the pre-1900 figures are from McEvedy and Jones, and notes McEvedy and Jones fit exponential interpolation between data points. — same URL
- HYDE says its pre-1950 numbers are largely taken from McEvedy and Jones (1978) and Livi-Bacci (2007), among others, and that for pre-1700 it set deliberately wide bounds, "often outside the literature estimates." — [Klein Goldewijk et al. 2017](https://essd.copernicus.org/articles/9/927/2017/essd-9-927-2017.pdf)
- HYDE Table 6 global population (M): 5000 BCE 19.0; 1 CE 232; 500 CE 253; 1000 CE 323; 1500 CE 503; 1700 CE 592; 1850 CE 1271; 2015 CE 7301. — same URL
- Europe (Munro's lecture table, source series not named in the text I read): 1000 CE 40 M; 1150 60 to 70; 1300 80 to 100; 1350 75 to 90; 1400 52 to 60; 1450 50; 1500 61; 1550 69; 1600 78; 1650 74; 1700 84; 1750 97; 1800 122. — [Munro, Toronto](https://www.economics.utoronto.ca/munro5/02POPME.docx)
- Europe city sizes 528 to 1483 CE from McEvedy are tabulated in the Internet Medieval Sourcebook but without totals. — [Fordham sourcebook](https://sourcebooks.web.fordham.edu/Halsall/source/europe-populationurbanareas500-1500.asp)
- England (Broadberry, Campbell, van Leeuwen): 1086 1.71 M; 1315 4.69 M; 1325 4.12 M; 1348 4.81 M; 1351 2.60 M; 1377 2.50 M; 1450 1.90 M; 1541 2.83 M (Wrigley et al. 1997). — [Warwick PDF](https://warwick.ac.uk/fac/soc/economics/seminars/seminars/conferences/venice3/programme/english_medieval_population.pdf)
- Nordic: Iceland 50,358 (1703); Norway 641,980 (1750), 739,180 (1769); Sweden about 1.78 M and Finland about 0.42 M (1750); Iceland believed to be 40,000 to 60,000 from the 10th to mid-19th century. — [Statistics Norway](https://www.ssb.no/folketellinger/tabeller/3-13.html); [tacitus.nu](https://tacitus.nu/historical-atlas/population/scandinavia.htm)

### Inferences
- The Kremer 5000 BCE value (5 M) is the McEvedy and Jones figure; HYDE's 19 M is a model output. A sim should compare its world total at 5000 BCE with the full 2 to 36 M band, not either point.
- Maddison, Biraben and Klein Goldewijk 2010 tables were not retrieved this pass. The HYDE paper explicitly lists McEvedy-Jones and Livi-Bacci as its roots, so I treat HYDE, Kremer and Livi-Bacci as one family with one set of ancestors, not three independent checks.

### Gaps
- Biraben, Livi-Bacci (2007) and Maddison numbers by year: not retrieved (see consolidated list).
- HYDE regional (continent) series for the same years: HYDE Table S7 supplementary data not downloaded.
- 1000 BCE and 1750 HYDE values: the text prints 1700 and 1800 only.

---

## 3. Transition dynamics and growth rates

### Takeaway
Pre-agricultural world growth was close to zero (under 0.00073% a year), the Holocene farming-era average was about 0.037% a year (doubling in about 1,900 years), and from 1 CE to 1600 about 0.073% (doubling about 950 years). Faster local episodes are well documented: England 1086 to 1315 grew 2.74 times (about 0.44% a year, doubling in about 157 years); Iceland and Greenland settlement-era models use 0.6% a year for a few centuries. The Neolithic demographic transition shows up as a rise in juvenile burials (about two extra births per woman), slow in the Levant (over 2,600 years of data) and 3 to 4 times faster in peripheral Europe and North Africa. Black Death and famine produce one-off cuts of 12% to 67% that are not seen in smooth series.

### Cited Findings

#### Growth-rate table

| Period / place | Rate (per year) | Doubling time (ln 2 / r) | Source URL | Notes |
|---|---|---|---|---|
| World, 200,000 to 10,000 BCE | under 0.00073% | over 95,000 years | https://gwern.net/doc/economics/1993-kremer.pdf | Kremer's text |
| World, 10,000 BCE to 1 CE | 0.037% | about 1,870 years | same | Kremer's text; ESTIMATE check: ln(170/4)/10,000 = 0.037% |
| World, 5000 to 4000 BCE | 0.034% (Kremer column 0.000336) | about 2,060 years | same | Kremer Table I |
| World, 4000 to 3000 BCE | 0.069% (0.000693) | 1,000 years | same | |
| World, 1000 to 500 BCE | 0.139% (0.001386) | 500 years | same | Highest ancient rate in the table |
| World, 1 to 1600 CE | 0.073% | about 950 years | same | Kremer's text |
| World, 1000 to 1100 CE | 0.189% | about 370 years | same | |
| World, 1500 to 1600 CE | 0.25% (ESTIMATE: ln(545/425)/100 = 0.00248) | about 280 years | same | |
| World, 1750 to 1800 CE | 0.575% | about 120 years | same | Kremer Table I (0.005754) |
| Europe, 1000 to 1300 CE | about 0.27% (ESTIMATE: ln(90/40)/300 = 0.00270, mid of 80 to 100 M) | about 256 years | https://www.economics.utoronto.ca/munro5/02POPME.docx | Using Munro's 40 M and 80 to 100 M |
| England, 1086 to 1315 | about 0.44% (ESTIMATE: ln(2.74)/229 = 0.0044) | about 157 years | https://warwick.ac.uk/fac/soc/economics/seminars/seminars/conferences/venice3/programme/english_medieval_population.pdf | Authors say "at most threefold" over the period |
| England, 1086 to 1348 | about 0.39% (ESTIMATE: ln(4.81/1.71)/262 = 0.00395) | about 176 years | same | |
| Norse Greenland, c. 1000 to 1300 | 0.62% needed to go from 400 to 500 to at least 2,000 in 300 years | about 112 years | https://www.eaglehill.us/JONAonline/articles/JONA-Sp-7/11-Lynnerup.shtml | Model requirement, not an observed series. Also: ethnographic range 0.05% to 0.59% (Hassan 1981, cited there) |
| Agricultural populations (typical) | 0.1% to 0.2% (1 to 2 per 1,000) | 350 to 690 years | https://www.journals.uchicago.edu/doi/10.1086/659243 (SUMMARISED) | Reported in a summary of Bocquet-Appel 2011 |

#### Neolithic demographic transition (Bocquet-Appel)
- Bocquet-Appel's 2011 Science summary: cemetery data worldwide show an abrupt increase in the proportion of juvenile skeletons at the foraging-to-farming shift, read as a major demographic shift with an estimated increase in total fertility of two births per woman. — [HAL abstract of Bocquet-Appel 2011 Science 333:560](https://hal.archives-ouvertes.fr/hal-00834316) (READ the abstract)
- Summary (not full text) of Bocquet-Appel 2011 Current Anthropology: about 200 cemeteries; Levant total fertility estimated rising from 4.5 to 10 children per woman, about 2.1 more per millennium; the Near East tempo exceeds 2,800 years while Europe and North Africa show 400 to 800 years, 3 to 4 times faster; 133 cemeteries for the northern hemisphere; North American Southwest transition around the middle of the first millennium AD; epicentres in the 12 to 5 thousand years BP window. — [Current Anthropology 52 (S4)](https://www.journals.uchicago.edu/doi/10.1086/659243) (SUMMARISED. Treat the exact fertility values as unverified until the paper itself is read.)
- Kohler and Reese 2014 (PNAS): in the US Southwest, birth rates rose slowly from about 1100 BCE to about 500 CE, stayed high with fluctuation, then fell rapidly from about 1300 CE; farmers took about two millennia (roughly 1100 BCE to 1000 CE) to fill the carrying capacity of the agricultural niche. Maize arrived about 2000 BCE; by 400 BCE it supplied 80% of calories; the northern Southwest reached as many as 40,000 people in the mid-1200s and was empty within about 30 years. — [PNAS abstract summary, WSU repository](https://rex.libraries.wsu.edu/esploro/outputs/journalArticle/Long-and-spatially-variable-Neolithic-Demographic/99900547791801842) (SUMMARISED), [WSU press release](https://archive.news.wsu.edu/press-release/2014/06/30/ancient-baby-boom-holds-a-lesson-in-over-population/) (SUMMARISED); source paper doi 10.1073/pnas.1404367111.
- The Czech paper on palaeodemography notes Bocquet-Appel's method (share of children among the dead tracks crude birth rate) and that the infant-component of published samples is likely under-counted, a caution for using it for absolute rates. — [Historicka demografie 45 (2021)](https://historickademografie.avcr.cz/archiv/HD45-1_2021.pdf) (READ, Czech)

#### Time taken for the foraging-to-farming shift in specific places
- US Southwest: about 2,000 years from first maize (c. 2000 BCE) to full maize dependence (80% calories by 400 BCE), and about 2,000 years of growth to carrying capacity (Kohler and Reese above). — WSU URLs above.
- Levant: the demographic signal runs over about 2,600 years of the cemetery record. — Bocquet-Appel summary above.
- Europe and North Africa: about 400 to 800 years for the demographic transition tempo. — same.
- Early LBK farms: Vrable houses used about 25 years each, settlement occupied about 250 years, then abandoned over decades; the "low and relatively constant" environmental impact in the later LBK. — [Vrable LBK paper, The Holocene 29(10), 2019](https://macau.uni-kiel.de/servlets/MCRFileNodeServlet/macau_derivate_00001840/0959683619857239.pdf)

#### Boserup and Malthus
- Boserup (1965) as summarised in an EH.net review by Federico: population growth drives intensification (anti-Malthusian); the sequence is forest fallow (15 to 20 years), bush fallow (6 to 10 years), short fallow (1 to 2 years), annual cropping, multi-cropping; land productivity rises while labour productivity falls. The review gives no density thresholds. — [EH.net review](https://eh.net/book_reviews/the-conditions-of-agricultural-growth-the-economics-of-agrarian-change-under-population-pressure/)
- Late medieval Malthusian debate: some historians argue England had 6 to 7 M by 1300 (vs 4 to 4.5 M in other schools) and Europe 75 to 100 M at its 1300 peak; Tuscany shows decline before the Black Death (Prato urban -30% 1300-1339, rural -39%; Pistoia -36% to 1344). — [Munro](https://www.economics.utoronto.ca/munro5/02POPME.docx)
- England: Great Famine took the population from 4.69 M (1315) to 4.12 M (1325), a 12% fall; the Black Death took 4.81 M (1348) to 2.60 M (1351), a fall of 46% in three years (ESTIMATE: 1 - 2.60/4.81 = 45.9%); 2.50 M by 1377, an aggregate 48% reduction; 1.90 M by 1450. — [Warwick PDF](https://warwick.ac.uk/fac/soc/economics/seminars/seminars/conferences/venice3/programme/english_medieval_population.pdf)
- Iceland: 1402 plague killed about two-thirds (Ziegler 1969 cited); 1707 smallpox killed about one-third (about 18,000), leaving 33,000, the lowest since settlement; 1783 Laki eruption: 9,336 deaths in 1784-85, about one-fifth of the population; climate worsened from the late 13th century, with 1270-1390 a high-frequency harsh period. — [Human Mortality Database Iceland documentation](https://mortality.org/File/GetDocument/hmd.v6/ISL/Public/InputDB/ISLcom.pdf)
- Norway: 1741 deaths 25,907 vs births 16,981 and 1742 deaths 32,457 (crude death rates 41 and 52 per 1,000 against about 25 normal); population fell 637,769 (1740) to 613,379 (1743), -3.8%. — [Statistics Norway](https://www.ssb.no/folketellinger/tabeller/3-13.html)
- Mandan: 1750 about 9,000; 1750 to 1780 fell to about 4,400 (a 51% fall); 1781 smallpox left 1,000 to 1,500; 1837 smallpox left fewer than 150. — [Mandan.pdf](https://dice.missouri.edu/assets/docs/siouan/Mandan.pdf)

### Inferences
- Average ancient growth (0.03 to 0.07% a year) hides local bursts of 0.4% to 0.6% a year for 150 to 300 years. A sim whose farming regions double faster than about 150 years should be flagged as outside observed medieval England and settlement-era Iceland and Greenland.
- Crashes in the record: 12% (famine), about 46% in three years (plague, England), about 67% (Iceland 1402), about 33% (Iceland 1707), about 51% in 30 years (Mandan 1750-80, before the 1781 epidemic), 75% to 90%+ in the next epidemic. These give a bound for what a "crash event" should look like in a sim, once the event is built from first principles.
- Population rebound after a plague is slow: England at 1.90 M in 1450 was still 11% above the 1086 level and 60% below the 1348 peak.

### Gaps
- Bocquet-Appel's full Current Anthropology table (growth rates by region, onset dates) was blocked by bot checks; HAL file not deposited; the figures above come from a summariser tool and must be labelled unverified.
- Doubling time for the first farmers in Europe: no direct number found.
- Famine mortality for the 1315-17 Great Famine on the Continent (city-level), 1695-97 Finland/Estonia famine, 1740-41 Ireland: not retrieved. The Finnish file found was about the 1860s, outside the target period.
- Black Death continental mortality percentages: search returned only secondary or irrelevant pages; I did not cite any.

---

## 4. Cold-climate and short-season cases (95 to 125 frost-free days)

### Takeaway
No source in this pass states density for a 95 to 125 frost-free-day farming region with a measured population, but the nearest hard numbers are: Mandan 1750 population 9,000 (about 0.19 per km2 over a 48,562 km2 shared area), Iceland 0.49 per km2 (all-island) falling to 0.32 after the 1707 smallpox, Norway 1.98, Finland 1.25, Sweden 4.0 per km2 in 1750 (areas unsourced), and boreal foragers at 0.011. Hidatsa maize was planted May to mid-June and threshed in early October, a season of about 4 to 5 months.

### Cited Findings
- Hidatsa (Buffalobird-woman, recorded by G. L. Wilson): sunflower planted first, corn planting "began the second month after sunflower-seed was planted, that is in May; and it lasted about a month," sometimes into June but not later; corn threshing was in "the first part of October"; frost-damaged seed is a noted risk, and chapters cover frost in the gardens; the field at Like-a-fishhook had ten Indian acres (na'xu), each nine rows of corn. — [Wilson, Agriculture of the Hidatsa Indians, Project Gutenberg](https://gutenberg.org/cache/epub/60313/pg60313-images.html) (READ)
- Mandan population, village size, 1781 and 1837 epidemics, 12 M acre treaty hunting land: see table above. Mandan villages sat in bottomlands; gardens were marked out and worked by women; corn dried and stored in pits about eight feet deep. — [Mandan.pdf](https://dice.missouri.edu/assets/docs/siouan/Mandan.pdf) (READ)
- Wood and Thiessen (North Dakota History 1985) summary: the Knife River Mandan and Hidatsa villages were the commercial hub of the northern Great Plains; 1781 smallpox cut the Mandan from multiple large villages to two by 1804. — [Lewis and Clark Research Database page](https://research.lewisandclarktrust.org/research-articles/the-mandan-and-hidatsa-on-the-upper-missouri-an-archaeological-and-historical-analysis) (summary page only, READ)
- Norse Greenland: peak 1,500 to 2,000 people from churchyard burial densities (Lynnerup 1998); founding group 300 to 800; the author argues carrying capacity was approached by about AD 1200 and discusses emigration and climate as causes of the decline. — [Lynnerup 2014](https://www.eaglehill.us/JONAonline/articles/JONA-Sp-7/11-Lynnerup.shtml)
- Iceland: 1703 census 50,358 (50,140 after a source check); 1707 smallpox about -33%; Black Death 1402 about -67%; population 40,000 to 60,000 for centuries, so growth was held flat by fodder and climate. — [HMD documentation](https://mortality.org/File/GetDocument/hmd.v6/ISL/Public/InputDB/ISLcom.pdf); [Septentrio review](https://septentrio.uit.no/index.php/1700/article/download/8416/9146/39699)
- Nordic 1750: Norway 641,980; Sweden about 1.78 M; Finland about 0.42 M; Iceland about 0.05 M. — [Statistics Norway](https://www.ssb.no/folketellinger/tabeller/3-13.html); [tacitus.nu](https://tacitus.nu/historical-atlas/population/scandinavia.htm)
- Boreal foragers (Hudson Bay region, Eastern Subarctic): 1.11 persons per 100 km2 area mean (0.0111 per km2); Western Subarctic 0.87 per 100 km2. — [Kroeber 1939](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf) via forager_densities.md

### Inferences
- With measured numbers only, short-season farming rises from 0.011 (boreal foragers) to about 0.2 (Mandan over a wide area) to 0.3 to 0.5 (Iceland) to 1 to 4 (Fennoscandia 1750). That is a plausible order-of-magnitude ladder for the sim at cold sites, with the caveat that the Fennoscandian areas include southern, longer-season land.
- Mandan in particular supports a "village fixed, hinterland wide" picture: villages of 750 to 1,300 and a few thousand square km of use land per nation. A sim with Plains maize villages will be easiest to check against village size and recorded losses, not density.

### Gaps
- Frost-free day counts (95 to 125) for Knife River/Bismarck, Scandinavia, Iceland: not sourced in this pass.
- Maize yield per area for Hidatsa gardens and the area of land per person: the Wilson text has "Indian acre" row counts but no direct yield-per-acre figure was extracted.
- Anishinaabe wild rice plus maize density, Finland slash-and-burn (svedjebruk) population density, Hudson Bay Cree farming (none existed): not found. Greenland Norse area per person: not found.

---

## Consolidated list: what was not found, with routes tried

1. Jomon persons per km2 (Koyama 1978/1984 numbers): routes tried (a) Habu Berkeley PDF read, pattern only; (b) minpaku.repo.nii.ac.jp SES02_002 and SES09_003 and KH_009 PDFs, which have no extractable text (Japanese font errors); (c) Japanese Journal of Archaeology vol 12 PDF, font errors; (d) web searches with Koyama and the headline numbers. Not tried: scans through OCR, JSTOR/Cambridge book chapters.
2. Near East PPNA/PPNB regional density (Kuijt, Bocquet-Appel, Rosen): routes tried: web search, Science News article on Catalhoyuk (site number only). Not found as persons per km2.
3. Bronze Age Mesopotamia/Egypt/Indus: routes tried: web search for Adams/Uruk countryside (ISAC PDF returned an HTML bot page, not the PDF); Marchetti et al. 2024 JARE PDF read for density lines (no persons per km2 text found); Butzer 1976 ISAC PDF (HTML bot page). Not found.
4. Iron Age density: only the qualitative Zimmermann note. No numbers.
5. Biraben, Livi-Bacci 2007, Maddison, McEvedy and Jones original tables, Klein Goldewijk 2010 regional tables: routes tried: HYDE paper (names the sources), Kremer (reproduces McEvedy and Jones), Munro lecture table. Original books are not open. HYDE Table S7 supplement not downloaded.
6. Bocquet-Appel 2011 Current Anthropology full text: routes tried: uchicago epdf/doi pages (bot challenge), HAL (no deposited file), PMC/Europe PMC for the Kohler paper (bot challenge, 500 error, Cloudflare page). Only abstract and summariser output obtained.
7. Black Death and famine percentages for continental Europe, 1315-17 and 1695-97: routes tried: three web searches. Results were encyclopaedia or popular pages and are not cited.
8. Cahokia and Mississippian regional density: only a teaching page; no archaeology paper read.
9. Frost-free season numbers for the sites in Question 4: not searched past one search for Hidatsa; the Wilson text gives May to October dates only.
10. Area values used in the ESTIMATE rows (England, Iceland, Norway, Sweden, Finland, Europe): not fetched; flagged in the header.
11. HYDE 1000 BCE and 1750 values: not printed in the extracted text; only Kremer's McEvedy-Jones numbers for those years.
12. Any figure labelled SUMMARISED needs a read of the underlying paper before the sim result is judged against it.
