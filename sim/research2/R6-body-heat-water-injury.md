# R6: Body limits in the cold (shelter heat and fuel, water, vitamin C, injury)

Checked first: Project doc `research/2026-10-14-sim-survival-numbers.md` (called "survival-numbers" below) and design files 10, 11 and 19. This file does not repeat their numbers except where it corrects or extends them.

Labels used in tables:
- **Read: full** = I read the page or paper text. **Read: abstract** = only the abstract or a summary page. **Read: secondary** = the number came from a later work citing the original.
- **ESTIMATE** = my arithmetic from sourced numbers, working shown. Not a measurement.

## 1. Summary

- **Vitamin C now has a sourced drain rate.** The body breaks down about 2.7% of its vitamin C pool per day, at a fixed share whatever the pool size (Baker, Hodges et al. 1971, cited by UK Department of Health 1991). Scurvy signs show when the pool falls to 300 mg or less. Maximum pool is about 2 g. This replaces design 11's 1/30-per-day ASSUMPTION (3.3%). The two Iowa timings (about 4 weeks to first signs) and this drain rate do not fit together cleanly if the pool starts full; see 3.3.
- **Drying kills most vitamin C.** Warm-air drying at 35 C left Norway spruce shoots and needles with only 1/4 to 1/7 of the vitamin C of freeze-dried material (Jyske et al. 2020). Aged narwhal mattak dropped from 20 to 32 mg/100 g to 0.6. This supports design 11's 20% retention guess and suggests it may be high.
- **The thirst death line is set by body water, not body mass.** The 15 to 25% figure is a share of body water (Ashcroft 2000, via Wikipedia). Body water is about 58% of body mass in men and 48% in women, so death comes at about 9 to 15% of body mass lost (men) or 7 to 12% (women). This settles design 11's open problem.
- **Melting snow costs about 0.42 MJ per litre** at -20 C (physics, ESTIMATE), equal to about 27 g of air-dry wood at perfect efficiency. Real open-fire efficiency was not found, so the real figure is several times higher.
- **Shelter heat:** no measured heat loss of a hide tipi was found. The nearest measured shelter is the Mongolian felt ger: modelled heating load 11,472 kWh a year, and a stove makes the ger leak 2 to 3 times more air. From that I estimate a ger loses about 120 W per degree of inside-outside difference (ESTIMATE, stand-in).
- **Cold adds less food than people think:** Arctic soldiers and Inuit hunters measured 3,000 to 3,500 kcal/day, and heavy clothing adds 10 to 15% to the cost of walking (NAS review). Already in survival-numbers; re-read and confirmed.
- **Fur clo values were not found.** A 2020 thermal-imaging study of real caribou-skin parkas (about 40 mm thick) found them equal to or slightly better than modern retail winter clothing at -22 C, but reports surface temperatures, not clo.
- **Injury rates per hour or per year by task were not found in any source I could read.** What exists: share of days unable to work (Tsimane about 10%), accident share of deaths (Hadza 1%, other foragers 4 to 13%, all foragers pooled 8.1%), a 173-person survey of modern flint knappers (about 47% hurt themselves "often" or more), and wound-infection rates (2.6% with modern care; 1.5 to 15% in no-antibiotic trial arms; about 50% death from open fractures before antisepsis).
- **Biggest gaps:** tipi heat loss and wood use per day; fur clo; cold-weather water loss; Hodges 1969/1971 full text; injury per hour of hunting, climbing, travel, knapping.

## 2. Findings tables

### 2A. Shelter heat, fuel, clothing and the cold's food cost

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Tipi pole length (historical) | 3.7 to 7.6 | m | Plains, 19th century ethnography | Wikipedia "Tipi" https://en.wikipedia.org/wiki/Tipi | full (summary page) | medium |
| Tipi (Morgan's frames) | 13 to 15 poles, 4.6 to 5.5 m tall, base circle about 3.0 m across | count, m | Plains, Lewis H. Morgan, 19th century | same | full (summary page) | medium |
| Tipi liner height | 1.2 to 1.5 m above ground; a winter feature that insulates and stops draughts | m | Plains, historical | same | full (summary page) | medium (no thermal number) |
| Ger (felt yurt) modelled heating load, plain 2-felt-layer ger, electric heat | 11,472 | kWh per year | Ulaanbaatar, Mongolia, 2018 to 2019 | Braham, Oskierko-Jeznacki, Hakkarainen 2019, "Designing the 21st Century Ger", UNICEF report https://www.design.upenn.edu/sites/default/files/files/191011_YearTwo_MongolianGer_UNICEF_rev2.pdf | full | medium (model, checked against monitoring) |
| Same ger, coal stove | 13,980 | kWh per year | same | same | full | medium |
| Ger average inside temperature, plain ger, electric | 6.6 | C | same | same | full | high (measured) |
| Ger, fully upgraded (3 felt layers, door and roof hole sealed) | about 45% less heat, inside 11 C | % | same | same | full | medium |
| Where the plain ger loses heat (coal stove) | air leakage 36%, floor edge 20%, walls 17%, roof 16%, roof hole 6%, door 5% | % of loss | same | same | full | medium (model) |
| Air changes per hour, ger, no stove, roof hole covered | 0.8 to 1.5 | per hour | Philadelphia test ger | same | full | high (tracer gas) |
| Air changes, coal stove burning | 2.2 to 3.9 (2 to 3 times higher) | per hour | same | same | full | high |
| Air changes, door and roof hole open | 5 to 12 | per hour | same | same | full | high |
| Each extra insulating layer | cuts heat loss 10 to 20% | % | same | same | full | medium |
| Ulaanbaatar typical-year outdoor mean in heating season; heating season length | -11.8 C; 212 days | C, days | Mongolia | Switch Off Air Pollution / GERES / BEEC 2020, Winter Monitoring Report 2019-2020 https://www.switch-asia.eu/site/assets/files/2829/winter_monitoring_report_2019-2020_final.pdf | full | high |
| Fuel in small houses (not gers) in ger districts, stove only | about 12 to 35 kg coal-based fuel per house per day, 20 to 80 m2 houses, inside 23 C average | kg/day | Ulaanbaatar, Jan to Mar 2020, outside average -15.5 C | same (my division of its Table 9 totals by days) | full | medium (houses, coal) |
| Ger heat loss per degree | about 120 W per degree C | W/K | ESTIMATE | 11,472 kWh / (212 d x 24 h) = 2.25 kW average; inside 6.6 C minus outside -11.8 C = 18.4 K; 2,250 / 18.4 = 122 W/K. Mixes two reports for the same city; treat as rough | n/a | low |
| Fuel to hold a ger 25 C above outside | about 3 kW = about 263 MJ/day = about 17 kg air-dry wood/day at 100% efficiency | kg/day | ESTIMATE | 122 W/K x 25 K = 3.05 kW; x 86,400 s = 263 MJ; / 15.5 MJ/kg (FAO, in design 19). Real open fire is less efficient, so more wood | n/a | low |
| Caribou-skin parka and trousers, outer surface at -22 C still air | -22.7 to -22.1 C (modern retail winter clothing -21.6 C; army uniform -18.9 to -20.0 C, so worse) | C | Lab arena, Canada, 2 subjects, 2020 | Hill, Tattersall, Campbell et al. 2020, "Thermal Imaging and Physiological Analysis of Cold-Climate Caribou-Skin Clothing", Arctic 73(1):40-52 https://journalhosting.ucalgary.ca/index.php/arctic/article/download/69909/53930 | full | high (but no clo) |
| Thickness of inner plus outer caribou parka at chest | 39 to 41 (outer fur 55 to 62% of it) | mm | same | same | full | high |
| Arctic soldiers marching at -20 C wore | 5 to 6 clo | clo | LeBlanc 1957, in NAS review | Institute of Medicine 1996, "Nutritional Needs in Cold and in High-Altitude Environments", chapter on cold https://www.ncbi.nlm.nih.gov/books/NBK232851/ | full | medium (secondary) |
| Extra cost of walking in heavy cold clothing | 10 to 15% (about 200 kcal extra on a 24 km walk) | % | Teitlebaum and Goldman 1972, in NAS review | same | full | medium |
| Daily energy use, Canadian Arctic soldiers (24 h measured) | 3,300 to 3,500 | kcal/day | Welch et al. 1958 | same | full | medium (secondary) |
| Inuit hunters with dog teams, living in igloos | about 3,000 (about 3,500 scaled to 70 kg) | kcal/day | Rodahl 1958 | same | full | medium (secondary) |
| Antarctic expedition, mostly indoors | about 3,500 | kcal/day | Milan and Rodahl 1961 | same | full | medium |
| Arctic snowmobile travel | about 4,400 (self-report, likely too high) | kcal/day | Kark et al. 1948 | same | full | low |
| Inuit resting metabolism higher than Europeans | yes on a high-protein diet; same on a mixed diet | qualitative | Rodahl 1952 to 1955 | same | full | medium |

### 2B. Water

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Death from dehydration | 15 to 25% loss **of body water** | % body water | Ashcroft 2000, "Life at the Extremes", pp. 134-138 | Wikipedia "Dehydration" https://en.wikipedia.org/wiki/Dehydration | full (summary page) | medium (secondary; the book itself not read) |
| Total body water, adult men | about 58% (plus or minus 8) of body mass | % | Watson et al. 1980, Am J Clin Nutr | Wikipedia "Body water" https://en.wikipedia.org/wiki/Body_water | full (summary page) | medium-high |
| Total body water, adult women | about 48% (plus or minus 6) | % | same | same | same | medium-high |
| Total body water, newborns; elderly men; elderly women | up to 75%; about 50%; about 45% | % | Guyton 1976; uncited coefficients | same | same | medium |
| Death line as share of body mass, men | about 8.7 to 14.5 | % body mass | ESTIMATE | 0.58 x 15% = 8.7; 0.58 x 25% = 14.5 | n/a | medium |
| Death line as share of body mass, women | about 7.2 to 12.0 | % body mass | ESTIMATE | 0.48 x 15 to 25% | n/a | medium |
| Days without water, cool (under 21 C), inactive, shaded, starting hydrated | about 10 | days | Adolph's desert team, 1940s | Natural History magazine reprint https://nhmag.com/picks-from-the-past/181950/thirst?page=2 | full (text; the table by temperature is an image and unreadable) | medium |
| Implied unreplaced loss per day for a 60 kg man, cool | about 0.52 to 0.87 | L/day | ESTIMATE | 60 kg x 0.58 = 34.8 L body water; 15 to 25% = 5.2 to 8.7 L; over 10 days. 60 kg is an ASSUMPTION | n/a | low-medium |
| Energy to melt snow and warm it | 0.334 MJ per kg to melt (333.55 kJ/kg) | MJ/kg | physical constant | Wikipedia "Enthalpy of fusion" https://en.wikipedia.org/wiki/Enthalpy_of_fusion | full | high |
| Snow at -20 C to water at +10 C | about 0.42 MJ per litre | MJ/L | ESTIMATE | warm ice 2.1 kJ/kg/K x 20 = 42 kJ; melt 334 kJ; warm water 4.19 x 10 = 42 kJ; total 418 kJ. The two specific heats are standard textbook values not re-read this pass | n/a | high (physics) |
| Wood to melt 1 L of snow | about 27 g air-dry wood at 100% efficiency | g/L | ESTIMATE | 0.418 / 15.5 MJ/kg (FAO air-dry wood, in design 19) = 0.027 kg | n/a | high for the floor; real value higher |
| Band of 40 drinking 2.5 L each from snow, wood at perfect efficiency | about 2.7 kg/day | kg/day | ESTIMATE | 40 x 2.5 L x 27 g = 2.7 kg; divide by real fire efficiency (not found) | n/a | low (efficiency unknown) |
| Drinking need by temperature and work | see survival-numbers 1.1 (2.5 L base, 4.5 L hard work in heat) | L/day | Howard and Bartram 2003 | survival-numbers doc | n/a | (already sourced) |

### 2C. Vitamin C

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Share of body pool broken down per day | about 2.7%, fixed share whatever the pool size (first-order loss) | % per day | Baker, Hodges et al. 1971 (Iowa) and one other study, cited by UK DH | UK Department of Health 1991, "Dietary Reference Values", Report 41, section 17 https://www.mv.helsinki.fi/home/hemila/experts/DH_1991.pdf | full (section) | medium-high (secondary for the original) |
| Half-life implied by 2.7%/day | about 25.7 | days | ESTIMATE | ln 2 / 0.027 | n/a | medium |
| Half-life range reported | 8 to 40, shorter when the pool is larger | days | Kallner et al. 1979 | IOM 2000, DRI for vitamin C chapter https://www.ncbi.nlm.nih.gov/books/NBK225480/ | full (section) | high |
| Pool at which scurvy signs appear | 300 mg or less | mg | Baker et al. 1971; Hodges 1969 | IOM 2000 (above); UK DH 1991 (above) | full (section) | high |
| Maximum body pool | about 2 g | g | Kallner et al. 1979 | IOM 2000 | same | high |
| Pool can be raised to | about 20 mg per kg body mass | mg/kg | 1979 isotope study | Am J Clin Nutr 1979;32(3):530-9 abstract https://pubmed.ncbi.nlm.nih.gov/420145/ | abstract | medium |
| Daily turnover | about 10 to 45 mg/day (35.7 mg/day in non-smokers) | mg/day | Kallner 1979, 1981 | IOM 2000 | same | high |
| Time to first scurvy signs, Iowa prisoners on zero vitamin C | about 4 weeks | days | Iowa, late 1960s | Wikipedia "Scurvy" https://en.wikipedia.org/wiki/Scurvy and "Vitamin C" https://en.wikipedia.org/wiki/Vitamin_C | full (summary pages) | medium (Hodges full text not read) |
| Time to first signs, British wartime volunteers (pre-loaded 70 mg/day for 6 weeks) | 6 to 8 months | months | Sheffield, 1940s | same | same | medium |
| Signs present after about 3 months of deprivation | all 5 volunteers; plasma 0.178 mg/100 ml | | Iowa, Abboud, Hood, Hodges, Mayer 1970 | J Clin Invest https://jci.org/articles/view/106239/pdf | abstract | high |
| Signs reversed by | 10 mg/day | mg/day | Iowa | Wikipedia "Scurvy" | same | medium |
| Days from full 2 g pool to 300 mg at 2.7%/day | about 69 | days | ESTIMATE | ln(2000/300) / 0.0274 | n/a | medium |
| Days from 1,000 mg to 300 mg | about 44 | days | ESTIMATE | ln(1000/300) / 0.0274 | n/a | medium |
| Wild rose hips ("Northern Plains Indians" sample) | 426 | mg/100 g | USDA SR28 2016 entry | Wikipedia "Rose hip" https://en.wikipedia.org/wiki/Rose_hip citing USDA FDC 168998 (USDA page itself failed to load) | secondary | medium-high |
| Rose hips and products, HPLC | 0.03 to 1.3% (30 to 1,300 mg/100 g); fresh vs dried not stated | % w/w | Ziegler 1986, Planta Medica | same | secondary | medium |
| Norway spruce new shoots, fresh | 406.7 | mg/100 g **dry weight** | Rovaniemi, northern Finland, late June 2017 | Jyske et al. 2020, Molecules 25:4187 https://pmc.ncbi.nlm.nih.gov/articles/PMC7570650 | full | high |
| Norway spruce older needles, fresh | 182.5 | mg/100 g dry weight | same | same | full | high |
| Spruce shoots after 2 years frozen at -20 C | 350 down to 290 (about 17% loss) | mg/100 g dry weight | same | same | full | high |
| Conifer shoots, early October | Norway spruce 301.5; Douglas fir 275.1; black pine 231.3; silver fir 158.8 | mg/100 g dry weight | Radulescu et al., cited in Jyske 2020 | same | secondary | medium |
| Warm-air drying (35 C, about 46 h) vs freeze-drying | freeze-dried had 4 times (shoots) and 7 times (needles) more vitamin C | ratio | same | same | full | high |
| Vitamin C kept after warm-air drying, vs fresh | about 19 to 33% | % | ESTIMATE | freeze-dried about 1.3 x fresh (same paper); 1.3 / 7 = 0.19; 1.3 / 4 = 0.33. The 1.3 factor is odd (drying should not add vitamin C) and may be a dry-weight artefact | n/a | low-medium |
| White cedar tea (Cartier 1536) | about 50 | mg/100 g | | Wikipedia "Scurvy" | secondary | medium |
| Caribou liver, raw; ringed seal liver, raw; whitefish eggs, raw | 23.8; 23.8; 49.6 | mg/100 g fresh | Canadian Arctic, Fediuk et al. 2002 | already in design 11 (J Food Compos Anal, doi 10.1006/jfca.2002.1053) | abstract | medium |
| Ringed seal liver, raw (older published values) | 7 to 35 | mg/100 g fresh | circumpolar, literature table | Fediuk 2000, McGill MSc thesis "Vitamin C in the Inuit diet: past and present", Table 2.1 https://epub.sub.uni-hamburg.de/epub/volltexte/2015/38330/pdf/VitaminCintheInuitdiet.pdf | full (excerpt) | medium (author calls older values of limited reliability) |
| Raw muscle meat: caribou; ringed seal; walrus; beluga; ptarmigan | 0.76 to 3; 0.52 to 4; 1 to 3; 0.5 to 3; under 2 | mg/100 g | same | same | same | medium |
| Arctic char flesh, raw; cisco roe, raw | 0.48; 7 | mg/100 g | same | same | same | medium |
| Beluga mattak (skin and fat) raw; narwhal mattak raw; narwhal mattak aged | 2 to 25; 20 to 32; 0.6 | mg/100 g | same | same | same | medium |
| Beluga meat raw vs dried | 0.5 to 3 vs under 1 | mg/100 g | same | same | same | medium |
| Ringed seal meat boiled | 0.47 | mg/100 g | same | same | same | medium |
| Cranberries; mountain sorrel; kelp | 17 to 22 (one value 108); 9 to 95; 9 to 50 | mg/100 g | same | same | same | medium |
| Frozen storage losses | plant foods 10 to 20% per year at -18 C; low-level animal foods up to about 50% in 6 months | % | same (literature review in thesis) | same | same | medium |
| Raw chicken liver vs fried | 17.9 vs 2.7 (about 85% lost) | mg/100 g | USDA, via Wikipedia | Wikipedia "Vitamin C" https://en.wikipedia.org/wiki/Vitamin_C | secondary | medium |
| Cooking vegetables | about 60% lost | % | | same | secondary | medium |

### 2D. Injury, fracture healing, wound infection

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Accidental deaths, all foragers pooled (3,328 deaths) | 8.1% (violence 12.5%; homicide 6.3%; war 5.2%) | % of deaths | 21 small-scale societies | Gurven and Kaplan 2007, Pop Dev Rev 33:321-365 https://gurven.anth.ucsb.edu/sites/secure.lsit.ucsb.edu.anth.d7_gurven/files/sitefiles/papers/GurvenKaplan2007pdr.pdf | full (table garbled) | medium |
| Accidental deaths, Hadza | 1% (one death) | % of deaths | Tanzania | same | same | medium |
| Accidental deaths, other groups | 4 to 13% | % of deaths | same | same | same | medium |
| Accident kinds | falls, river drowning, animal predation, accidental poisoning, burns, getting lost | | same | same | same | high |
| Ache post-contact | 14% violent plus accidental; 68% illness | % of deaths | Paraguay | same | same | medium |
| Ache forest period | over 40% of adult deaths and over 60% of child deaths from violence | % | Hill and Hurtado 1996 era | Wikipedia "Aché" https://en.wikipedia.org/wiki/Ach%C3%A9 | secondary (no inline cite for this number) | low-medium |
| Adult death rate, foragers | about 1% per year from maturity to about 40, doubling every 7 to 10 years after | per year | 21 societies | Gurven and Kaplan 2007 | full | high |
| Tsimane adults bedridden by illness or injury at least once in 3 months | 75% | % | Bolivia | Gurven, Stieglitz, Hooper, Gomes, Kaplan 2012, Exp Gerontol 47:807-813, as cited in Stieglitz et al. 2021 eLife https://cdn.elifesciences.org/articles/62883/elife-62883-v2.pdf | secondary | medium |
| Tsimane days unable to work (illness and injury together) | about 10% of all days | % | same | same | secondary | medium |
| Yora men unable to forage | 11% of days | % | Peru, Sugiyama and Chacon 2000 | same | secondary | medium |
| Shiwiar with an impairment (fracture, cut, infection, bite, sting, burn, pain) stopping work for 1 month | over 60% of individuals (time window not stated in the citing text) | % | Ecuador, Sugiyama 2004 | same | secondary | low-medium |
| Modern flint knappers who hurt themselves "every time", "very often" or "often" | 12.7%, 17.9%, 16.2% (about 47% in all); never 2.3% | % of 173 | US and other, survey 2023 | Gala, Lycett, Bebber, Eren 2023, "The Injury Costs of Knapping", American Antiquity https://core-prod.cambridgecore.org/core/product/38646F8580956D68F2AFFDD9C98DD8B4/core-reader | full | high (but modern hobbyists, 87% wear eye protection) |
| Knappers who sought medical care for a knapping injury | 23.1% (40 of 173) | % ever | same | same | full | high |
| Knapper injury reports | 687 injuries; lacerations over 30%; fingers and hands most common; flake in eye 20.2% of people (1 real eye injury) | count, % | same | same | full | high |
| Most common knapping session | 2 hours; most common frequency under once a week | | same | same | full | high |
| Fracture callus visible | about 6 weeks (sooner in children) | weeks | modern clinical | Wikipedia "Bone fracture" https://en.wikipedia.org/wiki/Bone_fracture | full (summary page) | medium |
| Bone strength after fracture | about 80% of normal by 3 months; full remodelling up to 18 months | months | same | same | same | medium |
| Long-bone fractures healed in good alignment, ancient population with splinting | about 42 of 45 (93%); 3 of 45 misaligned | count | Giza, Egypt, Old Kingdom skeletons (204 adults) | "Success of long bone fracture healing in ancient Egypt", Acta Med Hist Adriat https://ojs.srce.hr/amha/article/view/19356 | abstract | medium (not a forager group; splinting known) |
| Infection of open fractures | about 30% with modern care; closed fractures with internal fixation 1 to 2% | % | modern | Wikipedia "Bone fracture" | same | medium |
| Open fractures before antisepsis (Hippocrates to after the US Civil War) | about 50% fatal | % | historical summary | JBJS OrthoBuzz 2016, "JBJS Classics: Antibiotics and Open Fractures" http://orthobuzz.jbjs.org/2016/03/22/jbjs-classics-antibiotics-and-open-fractures/ | full (summary) | medium |
| Infection of cleaned and sutured cuts, emergency departments | 2.6% (69 of 2,663); legs 7.6%; cuts over 5 cm 6.7%; contaminated wounds 2 times the risk | % | 3 US hospitals, 2008-2009 | Quinn, Polevoi, Kohn, "Traumatic lacerations: what are the risks for infection...", Emerg Med J 31(2):96 https://emj.bmj.com/content/31/2/96 | abstract | high (with modern cleaning) |
| Infection of cuts in no-antibiotic trial arms | 1.5% (Beesley 1975), 7.7% (Haughey 1981), 1.1% (Grossman 1981), 12% (Roberts 1977), 15% (Whitaker 2005) | % | UK and US trials | BestBETs "Prophylactic antibiotics are not indicated in uncomplicated hand lacerations" https://bestbets.org/bets/bet.php?id=1037 | full (summary) | high (but all wounds were cleaned and closed) |

## 3. How the sim should use it

### Design 11 (water, salt, nutrients)
- **"Death 15 to 25% loss of body water, unit unclear"** (open problem): unit is body water. Replace with: death line = 15 to 25% of body water, which is body mass x 0.58 (men) or x 0.48 (women), x 0.75 for newborns. A 60 kg man dies after losing about 5 to 9 L.
- **"Obligatory water loss when deprived, cool, about 0.9 L/day" (ESTIMATE)**: recompute as 0.52 to 0.87 L/day for a 60 kg man (body-water basis). The 0.9 sits at the top of that range.
- **"Daily pool drain rate 1/30 per day" (ASSUMPTION)**: replace with 2.7% per day, first-order (UK DH 1991 citing Baker et al. 1971). Pool cap 2,000 mg; scurvy signs at 300 mg; signs cleared by 10 mg/day intake (pool refill rules unchanged). Note the conflict in 3.3 below.
- **"Vitamin C kept after drying or long cooking, 20%" (ASSUMPTION)**: now supported as about 19 to 33% for warm-air drying of conifer shoots (ESTIMATE from Jyske 2020), under 33% for dried beluga meat, and about 2% for aged mattak. Suggest drying 20 to 30%, ageing or fermenting of animal foods about 5%, frying about 15% (chicken liver).
- **New food rows**: spruce shoots (June) 407 mg/100 g dry weight; older spruce needles 183 dry weight; raw caribou muscle 0.76 to 3; raw fish flesh about 0.5; cisco roe 7; whitefish roe 50. Meat-only diets protect only if organs and roe are eaten raw. A dry-to-fresh conversion for needles was not found, so keep needles as dry-weight values or flag them.
- **Frozen caches**: plant vitamin C loses 10 to 20% a year at -18 C; low-vitamin animal foods up to 50% in 6 months. Ties to design 21.

### Design 19 (fuel limits)
- **"Comfort temperature and heat-loss slope by shelter type, not set" (ASSUMPTION)**: still not sourced for a tipi. Stand-in: felt ger about 120 W per degree C (ESTIMATE, low confidence). A tipi with an open smoke hole should leak more air than a ger with a stove (2.2 to 3.9 air changes/hour) and closer to a ger with door and roof hole open (5 to 12/hour), so a tipi slope above 120 W/K is plausible. That is reasoning, not a measurement; keep it ASSUMPTION, but the ger numbers give a checkable starting point and the 10 to 20% per added layer gives a liner effect.
- **Snow melting**: add a fuel job, 0.42 MJ per litre, 27 g wood per litre at perfect efficiency, divided by fire efficiency (ASSUMPTION until sourced).
- **Cross-check**: per-day winter wood near 4.3 kg per person (Lahaul, already in design 19) for a band household of 8 is about 35 kg/day; the ger ESTIMATE of about 17 kg/day at perfect efficiency to hold 25 C above outside is consistent if an open fire delivers about half its heat to the room. Use this as a sanity range, not a parameter.

### Design 10 (sleep, injury, care)
- **"Hazard per hour for each task and injury type, not found" (ASSUMPTION)**: still not found. Calibration targets now available: share of days unable to work about 10% (Tsimane) to 11% (Yora); accidents 1 to 13% of all deaths (8.1% pooled); adult death about 1% per year to age 40. For knapping, a modern survey says about half of experienced knappers hurt themselves often, mostly hand cuts, and 23% needed medical care at least once over a mean of 16.7 years of knapping. Use these as checks on guessed hazards.
- **"Infection, open fracture, about 30% with modern care; without care higher" (ASSUMPTION)**: add the pre-antisepsis figure, about 50% of open fractures fatal. Use 50% death for open long-bone fractures without care.
- **"Cut or minor wound off work 3 to 10 days" (ASSUMPTION)**: no forager source. Add infection chance per cut: about 3% if cleaned (Quinn), 1 to 15% in trial arms without antibiotics, about 2 times higher if dirty, about 3 to 4 times higher on the legs or if over 5 cm.
- **Fracture healing**: keep callus 6 weeks, 80% strength 3 months. Add: about 7% of closed long-bone fractures heal crooked even with splinting (Giza), which can become a permanent work penalty.

### Cold food cost (survival-numbers 2.1, design 11)
- Confirmed: use 3,000 to 3,500 kcal/day for working adults in deep cold and add 10 to 15% to the cost of walking in heavy clothing. No source for a shivering cost per hour was read.

### 3.3 Conflict to flag (vitamin C)
At 2.7% per day, a full 2 g pool needs about 69 days to reach 300 mg, and a 1 g pool about 44 days. Iowa men showed first signs at about 4 weeks. Either their starting pools were lower than 1 g, the 300 mg line is a level where signs are already established rather than first appearing, or "about 4 weeks" is loose. Without the Hodges 1969 and 1971 full texts this cannot be settled. Suggested sim default: start pools at 1,000 to 1,500 mg for a well-fed forager (ASSUMPTION) and drain at 2.7% per day; first signs land at roughly 6 to 8 weeks, which is between the Iowa (4 weeks) and Sheffield (6 to 8 months, pre-loaded) results. Re-check once Hodges is read.

## 4. GAPS

1. **Tipi heat loss and wood use per day.** Nothing measured was found. The 2013 paper "Surviving the Winter in Northern Forests: An Experimental Study" (Arctic, Antarctic, and Alpine Research 45(3):372, doi 10.1657/1938-4246-45.3.372) was blocked by bot protection on BioOne twice and failed on Taylor and Francis. Next: try Semantic Scholar or a university repository copy; the Laubins' book "The Indian Tipi" (1957) for liner and fire practice; Sami lavvu or goahti energy studies; Hudson's Bay Company post journals for cords burned per winter.
2. **Firewood use in northern forager or trapper winter camps.** Not found (search budget ran out). Next: Winterhalder 1983 (Cree boreal foraging); Rogers 1963 (Mistassini Cree); Helm or Smith on Chipewyan; Binford's Nunamiut ethnoarchaeology.
3. **Fur clo values.** Not found. Next: Scholander, Walters, Hock, Irving 1950 "Body insulation of some arctic and tropical mammals and birds", Biol Bull 99:225 (insulation per cm of fur); Hammel 1955; US Army Natick studies of caribou clothing; Oakes and Riewe on Inuit clothing.
4. **Water need in the cold (breath loss, cold-induced urination).** Not read. Next: Freund and Sawka, "Influence of cold stress on human fluid balance", a chapter in the same 1996 IOM cold book (NBK232851 is one chapter of it).
5. **Days to death without water by temperature (Adolph's table).** The table is an image on the Natural History page. Next: Adolph et al. 1947 "Physiology of Man in the Desert" on archive.org.
6. **Fire efficiency for melting snow and heating a tent.** Not found. Next: open-fire and three-stone-fire efficiency tests (Aprovecho Research Center; Bailis on cookstove water-boiling tests).
7. **Hodges et al. 1969 and 1971 full texts** (Am J Clin Nutr 22:535-548; 24:432-443 and 444-454). PubMed listed them with no abstracts, then rate-limited me; Oxford Academic failed to load. These give starting pool, day-by-day signs and turnover per person.
8. **Vitamin C in raw kidney, heart, brain, marrow of caribou or moose; fresh-weight spruce needles.** Not found. Next: Kuhnlein's Canadian Arctic food composition tables (CINE, McGill); USDA "Alaska Native" entries; Canadian Nutrient File.
9. **Injury per hour or per year by task (hunting, climbing, travel, knapping) for Ache, Hadza, !Kung, Tsimane.** Not found in what I could read. Gurven et al. 2012 (Exp Gerontol) is about transfers and gives only bedridden and days-lost figures. Next: Hill and Hurtado 1996 "Ache Life History" chapter on mortality causes (snakebite, jaguar, falls); Howell 1979/2010 on !Kung; Bennett et al. 1973 "a note on injuries" among the Hadza (Human Biology 45:2); Sugiyama 2004 (Am J Phys Anthropol 123:371) for Shiwiar injury counts; Stieglitz and Gurven papers on Tsimane fractures (2019 eLife, already in design 10).
10. **Untreated wound infection in people with no wound cleaning at all.** All trial arms cleaned and closed the wounds, so they understate. Next: pre-1940 war surgery statistics (US Civil War Medical and Surgical History; the PMC copy was blocked by a check page).
11. **Shivering energy cost per hour.** Not in the NAS chapter read. Next: Haman and colleagues on shivering metabolism.

Search note: the shared web-search limit for this turn ran out partway through Part A, and PubMed rate-limited one request. Gaps 1 to 3 are where more searching would help most.
