# Measured forager population densities and home ranges, by environment

Purpose: reality-check data for judging simulation output after the fact. Not for tuning. Units: persons per 100 km2 (Kelly and Kroeber convention). Divide by 100 for persons per km2.

Source shorthand used below:
- **KELLY** = Kelly, R.L. 2013, The Lifeways of Hunter-Gatherers: The Foraging Spectrum (the 2nd-edition-style text of the book). I read the full PDF text: https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf . Table 7-3 (densities), Table 4-1 (mobility), Table 7-2 (group size). Kelly's table cites Binford 2001 and Kroeber 1939 for many rows; so Kelly, Binford and Kroeber are not independent samples.
- **KROEBER** = Kroeber, A.L. 1939, Cultural and Natural Areas of Native North America, Tables 7-10 (tribal estimates from Mooney and others, mapped territory): https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf . Kroeber says his tribal map is NOT one date: it shows territory "at the time of first occupation by Europeans... from the early sixteenth to the early nineteenth century". So Plains numbers there are mostly horse-era, late 1700s to early 1800s, and mix in some epidemic effect. Treat every Plains/Subarctic Kroeber figure as post-contact.

---

## 1. Binford and Kelly density relationships (effective temperature, NPP, terrestrial vs aquatic)

### Takeaway
I could NOT retrieve Binford's (2001) regression equations or biome medians for persons/100 km2 versus effective temperature (ET); the book is not openly readable and the fetchable papers did not print them. What I did verify: the Binford dataset overall median is about 4.4 persons/100 km2 (mean 12.2); NPP alone explains under 30% of density variance; density is highest in temperate/subtropical NPP and far lower and more meat-dependent in short-growing-season (cold) places; aquatic/coastal foragers sit 5 to 10 times denser than interior foragers. Kelly's Table 7-3 gives the group-by-group numbers that stand in for the ET relationship.

### Cited Findings
- Binford hunter-gatherer dataset, overall: mean 0.1223 persons/km2 (12.2 per 100 km2), median 0.0444 persons/km2 (4.4 per 100 km2). Wikipedia attributes this to Gautney and Holliday 2015 using Binford's compiled data. Secondary source, moderate confidence. — [Wikipedia: Prehistoric demography](https://en.wikipedia.org/wiki/Prehistoric_demography)
- Binford's dataset covers 339 forager societies (per Kelly) / "over 300 societies" (per Zhu et al.). — [Kelly (archive.org PDF above)](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf); [Zhu et al. 2021 Nature Ecol Evol (author manuscript)](https://pmc.ncbi.nlm.nih.gov/articles/PMC7611941)
- Zhu et al. 2021: contemporary forager density correlates positively with annual NPP, but NPP alone explains less than 30% of variance, and density per unit NPP varies about 1,000-fold (3 orders of magnitude). Short growing seasons push diet toward meat, which cuts density through trophic inefficiency ("seasonal carnivory bottleneck"). Boreal forest shows a lower fraction of NPP consumed than other biomes. — [Zhu et al. 2021, via Europe PMC full text of PMC7611941](https://pmc.ncbi.nlm.nih.gov/articles/PMC7611941)
- Same paper: model grid cells with modelled density under 0.2 per 100 km2 were treated as effectively uninhabitable and excluded. — [Zhu et al. 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC7611941)
- Density peaks in temperate and subtropical climates where NPP is about 1,400 g/m2/yr and declines above about 1,500 g/m2/yr (summary of Tallavaara et al. 2018 PNAS by the author; the PNAS paper itself would not load). — [Springer Nature Communities post](https://communities.springernature.com/posts/ecological-drivers-of-hunter-gatherer-abundance)
- Kroeber's continental grouping (mapped, tribal estimates): Pacific coast nonfarmers 25.2 per 100 km2; farming areas (East plus Southwest) 10.1; "remainder, north of Mexico" (nonfarming interior: Plains, Subarctic, Basin, Plateau, Arctic) 2.2. Coastal living gave 5 to 10 times the interior density among nonfarmers. — [Kroeber 1939, Tables 9-10 and text](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf)
- Kroeber culture-area densities (per 100 km2): Arctic coast 4.02 (Eastern Eskimo 2.05, Western 8.13); Northwest Coast 28.3 (sub-areas 8.98 to 63.7); California 43.3; Great Basin 2.47; Columbia-Fraser (Plateau) 7.15; Plains 3.61 (13,978 units, 50,500 people); Prairies 4.53 (includes village farmers); Eastern Subarctic 1.11; Western Subarctic 0.87. — [Kroeber 1939, Table 8](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf)
- Kelly: density rises with food abundance (Birdsell showed Australian density rising exponentially with rainfall); Kelly cautions carrying-capacity models assume equilibrium; Hayden's argument that foragers sit at 20 to 50% of carrying capacity is quoted. — [Kelly p.177 and p.185](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- D-PLACE variable B008 (population density, persons/km2) is from Binford 2001; the public page showed only two extreme values (0.0025 and 3.887 persons/km2) and an empty table, so it gives no usable distribution. — [D-PLACE B008](https://d-place.org/parameters/B008)

### Kelly Table 7-3 summarised by Kelly's biome headings (persons/100 km2; midpoints of ranges used only for my tallies)

| Biome heading in Kelly | Typical range of group values | Notable values | Source | Confidence |
|---|---|---|---|---|
| Arctic | 0.2 to 8 (most under 5) | Caribou Inuit 0.2; Netsilik, Iglulingmiut, Polar Inuit 0.5; Copper Inuit 1.2; Nunamiut 2; Mackenzie Delta 3.5; Kotzebue 4.2 to 19; Aleut 65 (marine) | [Kelly Table 7-3](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf) | Medium (dates vary, many post-contact) |
| Subarctic / cold forest (interior, non-salmon) | 0.1 to 5, ESTIMATED median about 1 (tally of about 26 groups) | Naskapi 0.1 to 0.4; Chipewyan 0.4; Waswanipi Cree 0.4; Grand L. Victoria Cree 0.7; Attawapiskat Cree 1.4; Kutchin 0.5 to 1.7; Dogrib 0.4 to 0.8; Hare 0.3; Slave 1.4; Sekani 1; Ojibwa 3 to 5; Berens R. Ojibwa 4.8; Carrier 7.6 | same | Medium |
| Subarctic with salmon (interior BC) | 13 to 24 | Chilcotin 13; Lillooet 23.5 | same | Medium |
| Temperate desert (Great Basin) | 1 to 19 | Gosiute 1.5; Wind River Shoshone 1; Kaibab Paiute 3 to 4; Reese R. Shoshone 10; Wadadika 13.4; Tosawihi 15; Pyramid L. Paiute 18; Owens Valley Paiute 19; Las Vegas Paiute 1.3; Panamint 2.1; Kidutokado 1.1 | same | Medium |
| Temperate forest/Plateau | 1.3 to 38 | Shoshone-Bannock 1.31; Coeur d'Alene 1.5; Kutenai 2; Umatilla 4.5; Shuswap 4.5 to 15; Nez Perce 8.9; Tenino 18; Thompson 33; Sanpoil 38 | same | Medium |
| Plains (all horse-era, from Kroeber) | 0.75 to 5.9 | Sarsi 0.75; Kiowa 1.4; Plains Cree 1.9; Crow 2.6; Arapaho and Cheyenne 3; Blackfoot 4.3; Comanche 5; Assiniboine 5.8; Teton Dakota 5.9 | same, [Kroeber Table 7](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf) | Medium-low (post-horse, date-mixed) |
| Tropical/subtropical desert (Australia, Kalahari) | 0.3 to 8 for arid core | Yolngu 0.3 to 0.6; Pintupi 0.5; Mardudjara 0.6; Walpiri 1; Dieri 1.9; Aranda 3; Kariera 7.6; G/wi 8; Dobe Ju/'hoansi 10 to 16; Hadza 15 to 24 | same | Medium |
| Northwest Coast | 10 to 195 | Tlingit 10 to 40; Haida 62 to 96; Makah 86; Chinook 148.6; Puyallup 195 | same | Medium |
| California | 12 to 900 | Chumash 843 to 900 (that is 8 to 9 persons/km2); Pomo 196 to 633; Yurok 180; Hupa 197; interior/desert 12 to 40 (Kawaiisu 11.9, Serrano 39) | same | Medium |

### Inferences
- The overall Binford median of about 4.4 per 100 km2 is above almost all interior cold-grassland and boreal groups, so a simulated prairie/boreal result should sit below that global median (ESTIMATE basis: the Plains entries average about 3.4, the boreal median about 1).
- There is a stable ordering to check against: coast and salmon rivers >> temperate interior ≈ Plains/parkland > Great Basin ≈ boreal > Arctic interior and dry deserts.

### Gaps
- Binford's actual ET-density regression (slope, r2, biome medians, terrestrial vs aquatic split) was not retrievable. Needs the book itself (Binford 2001, ch. 5 and 8) or Tallavaara et al. 2018 PNAS full text (fetch of pnas.org and PubMed failed with bot-checks).
- Binford's explicit statement of persons/100 km2 for "grassland" versus "boreal" biomes: not found.

---

## 2. Specific measured groups

### Takeaway
Plains pedestrian-and-horse bison hunters ran about 1 to 6 persons/100 km2, parkland Cree/Assiniboine/Plains Ojibwa about 2 to 6, boreal Cree and Dene about 0.3 to 5 with a median near 1, Great Basin 1 to 19, Hadza 15 to 24, Kalahari 2 to 16, Australian deserts 0.3 to 8, Inuit 0.2 to 8 (interior) and much higher on rich coasts, Northwest Coast and California 10 to 900.

### Cited Findings: mobility and range (Kelly Table 4-1; per group per year as reported)
Source for all rows: [Kelly Table 4-1](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf). "Area" is the total area used in a year. Kelly warns the figures come from specific bands in specific years, some are normative or inferred, and counts may be inflated for boreal and horse-equipped Plains groups.

| Group (environment) | Density per 100 km2 | Camp moves per year | Mean km per move | Total km per year | Annual area km2 | Logistical foray (days) | Notes / era | Confidence |
|---|---|---|---|---|---|---|---|---|
| Mistassini Cree (boreal, Quebec) | n/a (Rogers: no density) | 10 | not given | 510 | 3,385 | n/a | 20th c., Rogers 1963-72 | Medium |
| Waswanipi Cree (boreal) | 0.4 | n/a | n/a | n/a | 4,870 | n/a | Rogers 1969 | Medium |
| Grand L. Victoria Cree | 0.7 | n/a | n/a | n/a | 2,890 | n/a | Rogers 1969 | Medium |
| Montagnais (boreal/subarctic) | 0.1 to 0.4 (Naskapi) | 50 | 64 (table value; looks high vs. 27 km norm, flag) | n/a | 2,700 | n/a | LeJeune 1633-34: 23 moves between 12 Nov and 22 Apr (about 7 days per camp, ESTIMATE: 161 days / 23) | Medium |
| Nunamiut (Arctic inland) | 2 | 10 | 69.5 | 725 | 4,200 to 20,500 | n/a | Binford/Amsden | Medium |
| Netsilingmiut (Arctic) | 0.5 | 14 | 16.8 | 237 | 6,000 | n/a | Balikci 1970 | Medium |
| Copper Inuit seal hunting (Arctic) | 1.2 | n/a | about 16 (2 x the 8 km hunting radius) | n/a | n/a | n/a | Damas | Medium |
| Baffinland Inuit | n/a | 60 | 12 | 720 | 25,000 | n/a | Hantzsch | Medium-low |
| Klamath (Oregon lake/marsh) | 25 | 11 | 7.5 | 84 | 1,058 | 27 | Gatschet, Spier | Medium |
| Kidutokado Paiute (Great Basin) | 1.1 | 40 | n/a | n/a | n/a | 29 | Kelly 1932 | Medium |
| Kaibab Paiute | 3 to 4 | n/a | n/a | n/a | 706 | n/a | Leland 1986 | Medium |
| Owens Valley Paiute | 19 | n/a | n/a | n/a | 1,964 | n/a | Steward 1933 | Medium |
| Washo | 28 | n/a | n/a | n/a | 2,327 | n/a | Downs 1966 | Medium |
| Sanpoil (Plateau, salmon) | 38 | 10 | n/a | n/a | n/a | n/a | Ray 1932 | Medium |
| Nez Perce (Plateau, horse-era) | 8.9 | n/a | 16 to 24 | n/a | 2,000 | n/a | Haines 1955 | Medium-low |
| Blackfoot / Siksika (Plains, horse-era) | 4.3 | n/a | 16 to 24 | n/a | 700 listed (conflicts with tribal area 346,400 km2 in Kroeber; unresolved) | n/a | Ewers 1955 | Low |
| Crow (Plains, HORSE-era) | 2.6 | 38 | 19.2 (text: median 15, range 5 to 38; 47 moves in 76 days in 1805) | 640 | 61,880 | 32 | Nabokov 1967; Larocque 1805 | Medium-low |
| Cheyenne (Plains, horse-era) | 3 | 33 | 12 | 396 | n/a | n/a | Gussow 1954 | Medium-low |
| Pawnee winter hunt 1834-35 (HORSE) | 7.7 (Pawnee, Kroeber) | 33 camps in 156 days | about 20 | 640 | n/a | n/a | Dunbar, via Roper 1991 | Medium-low |
| Hadza (older, Tanzania) | 15 to 24 | 27 | 8 | 216 | 2,520 | 3 to 4 | O'Connell/Hawkes/Blurton Jones, Woodburn | Medium |
| Hadza (Marlowe 2010) | same | 4 to 20 (mean 6.5) | 11 to 12 | n/a | 78 listed (as printed; looks like a camp-area figure, flag) | n/a | Marlowe | Medium-low |
| Dobe Ju/'hoansi (Kalahari) | 10 to 16 | 6 | 23.6 | 142 | 260 to 2,500 | 10 | Lee 1979; Hitchcock | Medium |
| G/wi (Kalahari) | 8 | 11 | 25 | 275 | 782 | 8 to 24 | Silberbauer | Medium |
| =Kade G/wi | 5 | 17 | 25 | 300 | 906 | 10 | Tanaka 1980 | Medium |
| Ngadadjara (Australian Western Desert) | n/a (Ngaanyatjarra region very low) | 37 | 43 | 1,600 | 2,600 | 8 to 16 | Gould 1968-69 | Medium |
| Pintupi / Alyawara / Aranda (Australia) | 0.5 / 2.5 / 3 | n/a / n/a / 10 | n/a | n/a | n/a / 1,500 / 260 | 5 to 6 / 7 / n/a | Myers, Peterson, O'Connell, Spencer & Gillen | Medium |
| Makah, Yurok, Wiyot, Nuuchahnulth (coast) | 86 / 180 / 103 to 430 / 66 to 77 | 2 / 0 to 2 / 0 to 2 / over 3 | 7.3 / n/a / n/a / 10 | 15 / n/a / n/a / 5 to 55 | 190 / 35 / 32 / 370 | n/a | Schalk 1978 | Medium |
| Chumash (California coast) | 843 to 900 | semi-sedentary (not tabulated) | n/a | n/a | n/a | n/a | Keeley 1988; Arnold 2001 | Medium-low |

Aggregate mobility facts:
- Binford's cross-cultural means: about 27 km per residential move and about 280 km total moved per year (so roughly 10 moves per year, ESTIMATE: 280/27 = 10.4). — [Zhu et al. 2021 citing Binford 2001](https://pmc.ncbi.nlm.nih.gov/articles/PMC7611941)
- Kelly: foragers in tropical forest and extreme Arctic move often over short distances; Plains bison hunters "moved short distances frequently" (with horses); groups heavily dependent on aquatic food have few moves; boreal groups (Micmac, Montagnais, Selk'nam) "move frequently" (Montagnais about once a week in winter). — [Kelly ch.4](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)

### Cited Findings: other source checks
- Kroeber tribal rows (population / area in 100 km2 / density): Plains Cree 3,000 / 1,567 / 1.91; Plains Ojibwa 2,000 / 470 / 4.25; Assiniboine (part) 8,000 / 1,371 / 5.84; Blackfoot-Blood-Piegan 15,000 / 3,464 / 4.33; Sarsi 700 / 937 / 0.75; Crow 4,000 / 1,527 / 2.61; Teton Dakota 10,000 / 1,700 / 5.88; Comanche 7,000 / 1,400 / 5.00; Kiowa 2,300 / 1,682 / 1.36; Chipewyan 2,250 / 6,194 / 0.36; Eastern Cree (non-Plains) 17,000 / 11,885 / 1.43; Montagnais-Naskapi 5,500 / 12,550 / 0.44; Beaver 1,250 / 524 / 2.38; Slave 1.40; Dogrib 0.88. — [Kroeber Table 7](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf)
- Kroeber's California note: densities on his map ranged from 0 to 5 per 100 km2 in desert/mountain up to over 2 persons/sq mi (roughly 80 per 100 km2) in the best areas; his California culture-area mean was 43.3 per 100 km2. (Cross-check note: another reading of Kroeber's California map via the Berkeley text, ucas050-005, is consistent.) — [Kroeber 1939](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucp038-001.pdf); [Berkeley ucas050-005](https://digitalassets.lib.berkeley.edu/anthpubs/ucb/text/ucas050-005.pdf)
- Hadza: roughly 1,000 people in the Eyasi basin; Hadza density in Kelly 15 to 24 per 100 km2. ESTIMATE of what 2,520 km2 holds at that density: 2,520 x 0.15 to 0.24 = about 380 to 600 people. — [Open Book Publishers Hadza demography chapter](https://books.openbookpublishers.com/10.11647/obp.0251/ch5.xhtml); [Kelly](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Mistassini Cree aboriginal region about 15,000 sq mi; present-day bands range over about 40,000 sq mi. Feit states there is "almost no data on aboriginal demography". — [Feit 1969 McGill thesis](https://escholarship.mcgill.ca/downloads/5712m938x)
- Subarctic overall: communities of about 25 to 30 people; whole-Subarctic pre-contact estimates "as few as 60,000" (contested); "densities were modest because game was thinly spread". Dane-zaa hunted bison on Peace River parkland. — [Canadian Encyclopedia: Subarctic](https://www.thecanadianencyclopedia.ca/en/article/aboriginal-people-subarctic)
- Sanity check ESTIMATE, boreal: Mistassini 3,385 km2 x 0.4 to 1.4 per 100 km2 = about 14 to 47 people, consistent with 15 to 45-person winter groups. Waswanipi 4,870 km2 x 0.4% = about 19.

### Inferences
- Annual territory scales inversely with density: arid or cold interior groups use 2,500 to 25,000 km2 per band; rich-coast groups use 30 to 700 km2.
- Home range per band for dry-prairie, parkland and boreal analogues: hundreds to a few thousand km2 for non-horse groups (Mistassini 3,385; Waswanipi 4,870; Netsilik 6,000), but tens of thousands for horse-riding Crow (61,880). The Crow figure should NOT be used for a pedestrian sim.

### Gaps
- Pre-horse Plains Cree, Assiniboine, Blackfoot band-level range data: not found (Ewers 1955 "700 km2" conflicts with tribal-scale area; needs Ewers directly).
- Chumash density source (Arnold 2001, Keeley 1988) not independently read.
- Inuit and Northwest Coast per-group band sizes were taken from Kelly only.

---

## 3. Archaeological population estimates, northern Plains and parkland (pre-1700) and Paleoindian

### Takeaway
I found NO published archaeological persons-per-km2 estimate for the northern Plains or parkland before 1700. What exists: mapped historic-period tribe estimates (Kroeber, mostly late 1700s to early 1800s), a Blackfoot 1780 estimate (Mooney, 15,000), an Early Paleoindian band-size estimate (about 30 people at La Prele, Wyoming), and radiocarbon-based "bison presence" studies that do not give human counts.

### Cited Findings
- La Prele site, Wyoming (Clovis-age mammoth kill and camp, about 12,940 cal BP): occupation by about 30 people, from bucket-auger testing over about 4,500 m2, a simulation of artifact density, and ethnographic analogy (30 to 33 from all cases; 29 to 33 using arid Africa and Australia). They note Kelly/Binford typical residential groups are 15 to 17 people and aggregation phases 50 to 58; 30 would be at the high end. — [Pelton et al. 2024, J Archaeol Method Theory](https://par.nsf.gov/servlets/purl/10544211) (doi 10.1007/s10816-024-09662-9)
- Mooney (via Steward chapter on the Blackfoot): about 15,000 Blackfoot in 1780 (before the 1781-82 smallpox); about 9,000 "warriors" in 1801 (Mackenzie, likely over-count basis unclear); McClintock claimed 30,000 to 40,000 "earlier". All HORSE-era and pre- or early-epidemic; not archaeological. — [NPS: Blackfoot chapter, Steward](https://npshistory.com/series/berkeley/steward/stewardc.htm)
- Knight 1977, "Subsistence and population patterns on the North American Plains" (Lambda Alpha Journal of Man 8(2):72-94) addresses Clovis and pre-Clovis Plains population with a "population model", but the abstract and numbers were not accessible. — [Wichita State SOAR record](https://soar.wichita.edu/items/35223aa9-699e-4f74-befd-52b11a49c628)
- Radiocarbon summed-probability study of bison in northern Colorado and southern Wyoming (272 sites, 291 dates): about bison presence, not human density. — [McKetta 2014 CSU thesis](https://mountainscholar.org/items/978d0a9d-fe65-424f-9721-fb6eac4bcfd5)
- Wikipedia's Sahul figure for pre-LGM Australia/New Guinea is 0.005 persons/km2 (0.5 per 100 km2), but its source is unclear and it is a model, not a measurement. — [Wikipedia: Prehistoric demography](https://en.wikipedia.org/wiki/Prehistoric_demography)

### Inferences
- ESTIMATE only: using Kroeber's Plains 3.6 per 100 km2 as a horse-era upper-middle bound and the Binford global median of 4.4, a pedestrian Archaic/Paleoindian plains density at or below about 1 to 4 per 100 km2 is plausible, but it is an inference, not a measurement.
- Paleoindian residential group of about 30 is compatible with the ethnographic range (15 to 30, aggregations 50 to 60).

### Gaps
- No northern Plains / parkland pre-1700 density estimate with method (needs Hamilton and Buchanan on Clovis radiocarbon demography, Peck's Alberta work, Kornfeld/Frison Plains Archaic regional summaries, or Goodyear's radiocarbon-population studies; searches returned no usable hits).
- Pre-horse bison-jump population models (Head-Smashed-In, Alberta) not found.

---

## 4. Band size, aggregation, move frequency, distances, foraging radius

### Takeaway
Nomadic forager residential groups are small: about 10 to 30 people (Binford 10 to 17 for plant-dependent, about 15 terrestrial hunters, about 18 aquatic; Marlowe median 30). Cree winter groups 15 to 50, Athapaskans 20 to 75. Aggregations of 50 to 60 (winter) and 150 to 180 (periodic) recur. Moves are 4 to 60 per year, typically 5 to 25 km each (Binford mean 27 km). Daily foraging radius is about 3 to 6 km for gatherers and up to 10 km or more for tethered Ju/'hoansi.

### Cited Findings
- Group sizes (Kelly Table 7-2): Ju/'hoansi 25, Hadza 18 (1950s) and 30 (1990s), Birhor 27, Athapaskans 20 to 75, Cree 25 to 50, Iglulingmiut 35, Copper Inuit 15, Mistassini 15, Ngadadjara 20, Pume 61; sedentary coast villages far larger. — [Kelly Table 7-2](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Binford (2001) residential groups: 10 to 17 persons for nomadic plant-dependent peoples, about 18 for aquatic, about 15 for terrestrial hunters. Marlowe: median 30. Hill et al. 2011: weighted mean 28. Upper limit for pedestrian nomadic groups about 25. — [Kelly ch.7](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Hamilton et al. 2007 reanalysis of Binford's 339 societies: groups scale by a factor of about 4: families 4 to 5; residential group 14 to 17; winter-camp type aggregations 50 to 60; periodic aggregations 150 to 180; ethnic population 730 to 950, regardless of environment. — [Kelly ch.7](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Great Basin Shoshone aggregated periodically for communal antelope and jackrabbit drives, exchanging information and arranging marriages. — [Kelly ch.7](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Subarctic: several local bands often came together in summer when food was plentiful (salmon rivers, coast, fisheries); bands moved often; territories well defined but not exclusive, shared in shortages. — [Canadian Encyclopedia](https://www.thecanadianencyclopedia.ca/en/article/aboriginal-people-subarctic)
- Mistassini winter hunting groups of 5 to 45 (Rogers via Feit; the thesis wording is internally inconsistent, check original). — [Feit 1969](https://escholarship.mcgill.ca/downloads/5712m938x)
- Daily foraging radius and camp-move trigger: Birhor moved when hunting within a 5 to 6 km radius fell below acceptable; Mbuti move when foraging is difficult within 5 km; =Kade women gather within 1 to 2 km at first, move when round trip exceeds about 10 km; Ju/'hoansi forage 10 km or more from camp while G/wi forage up to 5 km; Hadza move about 11 km per camp on average; Copper Inuit seal-hunt radius 8 km and move about 16 km. Effective radius in Kelly's model is about 5.75 km at 50% dietary dependence and about 1.5 km at 100% (2,000 kcal/hr return). — [Kelly ch.4](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Beaver Indian hunters could travel 20 to 30 miles (32 to 48 km) on a first day without food but were exhausted by day 3 to 4 in cold. — [Kelly ch.4 quoting Goddard 1917](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Residential (move camp) vs logistical (out-and-back) mobility: Binford's foragers move camp to resources; collectors send parties out. Logistical forays get longer in the Arctic/with large-game dependence (Netsilik, Nunamiut). Dependence on aquatic resources is almost always tied to low residential mobility. — [Kelly ch.4](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)

### Inferences
- For a pedestrian prairie/parkland/boreal sim: expect residential bands of roughly 15 to 30 (up to 50 for Cree winter), 10 to 40 camp moves per year, 5 to 25 km per move (Binford mean 27), daily radius 3 to 6 km for gatherers and more for hunters. Horse-era Plains figures (15 to 20 km per move) can be used only as an upper-ish comparison and are not pedestrian.
- Summer aggregations of 50 to 180 people are normal and should not be read as the resident band.

### Gaps
- Pedestrian (pre-horse) Plains camp-move frequency and distances: not found (all Plains move data in Kelly are horse-era: Crow, Cheyenne, Pawnee, Blackfoot, Kiowa).
- Plains Cree and Assiniboine band sizes before 1700: not found.

---

## 5. Famines and crashes

### Takeaway
I did NOT find quantified famine frequency per generation or typical death tolls for northern foragers, and I will not invent them. The qualitative record: starvation events were occasional but could be severe in Arctic caribou economies and boreal Subarctic; comparative cross-cultural work finds foragers have LESS famine than agriculturalists; most firm, dated death-toll evidence for the Plains is post-contact (1877-1884).

### Cited Findings
- Cross-cultural test (HRAF, Berbesque et al. 2014): hunter-gatherers did NOT show more famine than other subsistence types; 5 of 8 famine measures were significantly LOWER in hunter-gatherers than in agriculturalists. Sample size not shown on the page I could read. — [HRAF: Hunter-gatherers have less famine than agriculturalists](https://hraf.yale.edu/hypotheses/2898)
- Inuit: Kelly, paraphrasing Smith and Smith (1994), says devastating periods of starvation "probably reduced population so much and so frequently that Inuit populations were nearly always in a recovery phase", and that female infanticide is inadequate as a short-term control on such Arctic catastrophes. (Kelly's wording; no frequency figure given.) — [Kelly ch.7](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Ihalmiut (Keewatin inland Inuit, caribou-dependent): caribou "probably never a truly reliable source of food"; famine likely occurred before contact in "occasional tragic years"; winter 1949-50 an unknown number of Garry Lake people starved (post-contact). — [Arctic journal review of Mowat's The Desperate People](https://journalhosting.ucalgary.ca/index.php/arctic/article/download/66821/50734/188374)
- Boreal Cree (Mistassini): Feit models "feast or famine" as a density-regulating mechanism, with periodic fire and budworm loss of forest and game linked to abandonment, starvation and migration; no frequency figures in the portion read. — [Feit 1969](https://escholarship.mcgill.ca/downloads/5712m938x)
- Subarctic general: "Others died of starvation during periods of disease and game scarcity" (post-contact context). — [Canadian Encyclopedia](https://www.thecanadianencyclopedia.ca/en/article/aboriginal-people-subarctic)
- Ju/'hoansi: hunger is chronic and contributes to deaths from infection, though "it is rare for anyone simply to starve to death" (Howell via Kelly). — [Kelly ch.1](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Lillooet (interior BC): salmon variability and periods of starvation, which caused Hayden to revise his view that complex foragers have reliable resources. — [Kelly ch.9 note 11](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf)
- Plains, POST-CONTACT: "Black Winter" 1877-78 (drought, prairie fires, buffalo decline); Blackfoot "1884 was one of great famine"; scarlet fever killed 30 at Fort Walsh in 1880. These are not pre-contact baselines. — [gladue.usask.ca](https://gladue.drc.usask.ca/node/2658); [NPS Blackfoot chapter](https://npshistory.com/series/berkeley/steward/stewardc.htm)
- Blackfoot food stress 1790 to 1890: evidence from archaeological faunal remains (Antelope Hill tipi rings) is limited, whereas ethnographic accounts show strong food stress; the thesis abstract gives no frequencies or death counts. — [University of Calgary thesis abstract](https://prism.ucalgary.ca/items/d1eb77ab-a928-4cd6-826b-32b474e4c8f6)

### Inferences
- For a sim: crash years in boreal and Arctic-interior settings should exist and be locally severe, and absence of any crash over many simulated generations would be unrealistic; but I cannot supply a calibrated per-generation rate.
- ESTIMATE: none; no numbers were found to compute from.

### Gaps
- Famine frequency per generation and typical death tolls (pre-contact) for Plains, Cree, Dene: not found. Candidate sources not fetched: Krech 1978 "Disease, starvation, and northern Athapaskan social organization" (American Ethnologist 5:710-32), Smith and Smith 1994, Burch's Iñupiaq ethnohistory; Berbesque et al. full text (PMC3917328) blocked.
- Pre-horse bison failure events: no documented examples found.

---

## 6. Sim use (comparison ranges for a result checked after the fact)

All ranges persons per 100 km2 (divide by 100 for per km2). These are reality envelopes for sanity checking, drawn from the tables above. They are historic/ethnographic (mostly post-contact; Plains values horse-era), so a pedestrian pre-1700 result may legitimately sit at the low end.

| Sim terrain | Realistic envelope | Central value | Basis | Confidence |
|---|---|---|---|---|
| Dry prairie (shortgrass / mixed-grass, bison) | 0.75 to 6 (flag anything above about 10 or below 0.3) | about 3 (ESTIMATE: median of 10 Kroeber Plains rows = (3.07+3.68)/2 = 3.4) | Kroeber 1939 Table 7; Kelly 7-3 | Medium-low (horse-era) |
| Parkland (aspen / grassland edge, Canadian prairie) | 2 to 6 | about 4 | Plains Cree 1.9, Plains Ojibwa 4.25, Assiniboine 5.8; Kroeber Prairies 4.53 | Medium-low |
| Foothill forest (Rocky Mountain front, Plateau) | 1.3 to 9 (up to 15 with strong fish) | about 3 | Sarsi 0.75, Shoshone-Bannock 1.3, Kutenai 2, Umatilla 4.5, Nez Perce 8.9, Shuswap 4.5 to 15; Columbia-Fraser 7.15 | Medium-low |
| Lake-river boreal / forest (Cree-Dene-Ojibwa type, no salmon) | 0.2 to 5 | about 1 (ESTIMATE: tally of about 26 Kelly rows) | Kelly Table 7-3 cold forests; Kroeber Subarctic 0.87 to 1.43 | Medium |
| Salmon-run or rich-fishery river country | 13 to 40, higher at river mouths | about 25 | Lillooet 23.5, Chilcotin 13, Sanpoil 38, Thompson 33 | Medium |
| Great Basin-type dry basin (if sim has desert) | 1 to 19 | about 2.5 (Kroeber area mean) | Kelly; Kroeber 2.47 | Medium |

Band and range envelopes to check against: residential band 15 to 30 (Cree winter up to 50); periodic aggregation 50 to 180; camp moves 10 to 40 per year; 5 to 25 km per move; daily radius 3 to 6 km (gatherers) to 10 km (tethered, Ju/'hoansi); annual territory about 2,000 to 6,000 km2 per boreal band, with pedestrian-prairie figure unmeasured.

## Gaps (overall)
1. Binford 2001 regression of density on ET, NPP, terrestrial vs aquatic: not retrieved (book paywalled; Tallavaara 2018 PNAS fetch blocked).
2. Any pre-1700 northern Plains or parkland human density estimate with archaeological method: none found.
3. Pre-horse Plains move frequency, band size, annual territory: none found; all measured Plains figures are horse-era.
4. Famine frequency per generation and death tolls pre-contact: not found, only qualitative statements and post-contact events.
5. Ewers 1955 Blackfoot "700 km2" territory contradicts tribal-scale area; Hadza "78 km2" from Marlowe in Kelly's table looks like a camp-scale figure; Montagnais "64 km per move" in Kelly's table looks high against Binford's 27 km mean; these three table values should be treated as unreliable until checked at source.
6. Kroeber/Mooney dates are heterogeneous (16th to 19th century) and may include epidemic-depleted populations; true pre-contact densities could be higher.
7. Per-group Inuit, Northwest Coast, Chumash numbers rely on Kelly's secondary compilation only.
