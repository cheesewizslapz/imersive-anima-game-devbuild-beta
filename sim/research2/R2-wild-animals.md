# R2: Wild animal populations for a northern plains, parkland and boreal region (about 12,000 years ago)

Helper report for the Living World sim. Written 2026-10-14. Builds on, and does not repeat, the Project docs `research/2026-10-14-sim-pass2-game-and-pre-horse-plains.md` (called **P2-game** below), `research/2026-10-14-sim-pass2-energy-and-meat.md` (**P2-meat**), `research/2026-10-14-sim-ecosystem-by-terrain.md` and `research/2026-10-14-sim-ecosystem-gaps-PARTIAL.md`.

Method notes, read first:
- The main new backbone is the US Forest Service **Fire Effects Information System (FEIS)** species reviews. These are government literature reviews: each number below that comes from FEIS is the review's summary of an original study (the original author is named where FEIS names one). I read the full review text for moose, elk, white-tailed deer, mule deer, pronghorn, caribou, snowshoe hare, beaver, muskrat, ruffed grouse, sharp-tailed grouse, wolf and lynx. FEIS has no bison, jackrabbit, spruce grouse or ptarmigan review at the addresses tried.
- Several full texts (Kelly 2013, Milks et al. 2019, Ciuti et al. 2012, Harris et al. 2008, O'Connell et al. 2024) were read from copies another helper had already saved in the shared scratch folder this session. I read the text myself; the URL given is the publisher or DOI address printed inside the document.
- The shared web-search budget for this session ran out part way through. Topics I could not search after that point are listed under GAPS with the best next sources. Nothing below is from memory.
- "ESTIMATE" means my own arithmetic on cited numbers, shown in the row. Unit conversions: 100 acres = 0.4047 km2; 1 lb/acre = 1.121 kg/ha; 1 mile = 1.609 km.
- Plain words: **r** = yearly growth rate on the exponential scale (r = 0.18 means about 20% more animals next year); **lambda (λ)** = the plain yearly multiplier (λ = 1.20 means 20% more). λ = e^r. **r_max** = the fastest growth a species can manage with plenty of food and few predators.

---

## 1. Summary

- **Growth ceilings are now sourced for the big grazers:** moose r_max about 0.25 to 0.30 (theoretical 0.35), elk 0.27, caribou 0.26 (range 0.21 to 0.29, theoretical 0.31), bison 0.17 (18% a year in protected herds; wild Mackenzie wood bison 11 to 12% a year). Pronghorn 12 to 15% a year observed. White-tailed and mule deer r_max is still missing.
- **Survival is sourced for most big game:** adult moose 75 to 95% a year, prime adult elk cows mean 97% (range 87 to 99.8%), adult caribou 84 to 96%. Young die far more and swing wildly: elk calves 4 to 93% survival (mean 43%), caribou calves 14 to 77% mortality in year one (over 90% where wolves or grizzlies are dense), mule deer fawns about 66% average mortality.
- **Wolves:** wolf density follows prey weight. Kuzyk and Hatter (2014) give wolves per 1,000 km2 = 5.40 x U - 0.166 x U^2, where U is an ungulate weight index (deer 1, caribou 2, elk 3, moose 6, bison 8 per animal per km2). A parkland mix gives about 26 wolves per 1,000 km2; the curve tops out near 44, and Yellowstone reached 54. Packs average about 5 to 9 in early winter. Kill rates: 1 deer per wolf every 21 days in Minnesota (2.0 kg deer per wolf per day), 0.019 moose per wolf per day at low moose density in Alaska.
- **Snowshoe hare cycle:** peaks every 8 to 11 years, swings 5 to 25 fold (Kluane) and about 67 to 76 fold (central Alberta, 1965 low to 1970 peak). Kluane spring peak 1.6 to 2.0 hares per ha, low 0.01 to 0.1 per ha. Adult hare yearly survival falls from 32% (increase years) to 0.5% (decline years). Lynx, ruffed grouse and ptarmigan cycle with it.
- **Seasonal movement and group size** are sourced for moose, elk, deer, pronghorn, caribou, bison (Yellowstone and Wood Buffalo) and wolves, including snow-depth thresholds that stop movement (elk calves at 50 cm, adults at 60 cm; deer at 40 cm; moose shrink to tiny "yards" at 80 to 100 cm). These plug straight into daily weather.
- **Hunting with pre-bow tools:** experimental hand-thrown spear hit rates are 58% at 5 m, 25% at 10 to 15 m, 17% at 20 m, 0% at 25 m (Milks et al. 2019). No direct ethnographic kills-per-hunter-day exists for spear or atlatl hunters in the sources read. Bow-hunting stand-ins: Hadza camps took about 0.03 to 0.04 large animals per active hunter per day; forager hunting trips succeed 16 to 75% of the time (Kelly 2013 table).
- **Hunting changes behaviour:** elk group vigilance rose from 48% in an unhunted park in summer to 88% on hunted land in the hunting season; hunted elk survive 55% a year against 91% unhunted; hunting shifts elk into forest and changes migration routes.
- **12,000 years ago the fauna was not today's:** southern Alberta sites dated 11,000 to 11,300 radiocarbon years ago hold Bison antiquus (the ancestor of modern bison), horse, camel, helmeted muskox, mammoth tracks and caribou. Elk (wapiti) arrived late from the north. Modern-day densities below are stand-ins and must be read that way.
- **Still missing:** waterfowl fall-migration numbers and goose density; fish biomass per hectare by species in northern lakes and rivers; lake trout spawning time; jackrabbit, ground squirrel, sharp-tailed grouse and ptarmigan densities as numbers; deer r_max; bison survival by age; direct spear or atlatl kill rates.

---

## 2. Findings tables

Column "Read" = full text or abstract. Confidence: H high, M medium, L low.

### 2.1 Growth ceilings (r_max) and observed growth

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Moose r_max | about 0.30 near the centre of the range, about 0.25 in the far north; could approach 0.35 (λ 1.49) only with unstable age structure, adult survival about 0.95 and calf survival about 0.8 | r per year | North American review | Van Ballenberghe 1983, "Rate of increase in moose populations", Alces 19:98-117. https://alcesjournal.scholasticahq.com/article/157051.pdf | full (scanned; read by OCR, so "0.30" and "0.25" were read through OCR noise) | M |
| Elk r_max | 0.27 (λ 1.31) | r per year | Murphy 1963, as cited | same Van Ballenberghe 1983 | full | M (second-hand) |
| Feral horse r_max (for comparison) | 0.19 (λ 1.21) | r per year | Eberhardt et al. 1982, as cited | same | full | M |
| Moose in a high-productivity Alberta population with dispersal | λ only 1.03 to 1.12 despite calves 44% of winter herd and 0.78 to 1.46 calves per cow | λ per year | Rochester, Alberta (Rolley and Keith 1980, as cited) | same | full | M |
| Reindeer and caribou intrinsic r | mean 0.26 (6 populations, 0.21 St Paul Island to 0.29); Belcher Islands reindeer 0.28; Southampton Island caribou 0.23; theoretical maximum 0.31 | r per year | Island introductions, arctic and oceanic | Heard 1990, "The intrinsic rate of increase of reindeer and caribou populations in arctic environments", Rangifer Special Issue 3:169-173. https://septentrio.uit.no/index.php/rangifer/article/download/851/814/3246 | full | H |
| Bison, protected herds | 18% a year (P2-game, Flores 1991); Yellowstone 16% a year 1968-81 | % per year | Plains; Yellowstone | P2-game | (see P2-game) | M-H |
| Bison, same as r | 0.166 | r per year | | ESTIMATE: ln(1.18) = 0.166 | | M |
| Wood bison, wild, after anthrax die-off | about 12% a year (2013 to 2018 estimate), r about 0.11 since 2013; population 1,945 (95% CI 1,327 to 2,849) | % per year | Mackenzie bison, NWT, boreal, with wolves | WRRB and GNWT 2025, Joint Proposal on Increased Harvest of Mackenzie Wood Bison. https://wrrb.ca/sites/default/files/FINAL%20WRRB%20Management%20Proposal%20MackBisonHarvest_2025v.2.pdf | full | H |
| Wood bison sustainable harvest used by managers | 2 to 3% of population a year | % | same | same | full | H (management rule, not a biological limit) |
| Pronghorn observed growth | 12 to 15% a year (r 0.11 to 0.14) | % per year | Alberta 2011 to 2017 | P2-game; r is ESTIMATE ln(1.12) = 0.113, ln(1.15) = 0.140 | | H |
| Snowshoe hare, low-to-peak growth | 42 to 74 hares in 1965 to 2,830 to 5,660 in Nov 1970 (same area unit); ratio 67 to 76 fold in 5 years | count ratio | Central Alberta (Keith and Windberg, as cited by FEIS) | Sullivan 1995, FEIS Lepus americanus. https://research.fs.usda.gov/feis/species-reviews/leam | full | M (FEIS labels the unit "per 100 acres", which gives impossible peaks of 70 to 140 per ha; the unit is probably per square mile. The ratio does not depend on the unit) |
| Hare yearly multiplier in the increase phase | λ about 2.3 to 2.4 (r about 0.84 to 0.87) | λ per year | same | ESTIMATE: 67.4^(1/5) = 2.32; 76.5^(1/5) = 2.38 | | M |
| Wolf population growth | λ 1.02 a year (Minnesota, stable); λ 2.06 to 2.53 in recovery after control (Yukon) | λ per year | Minnesota 1980-86; Yukon 1983-96 | Fuller 1989, Wildlife Monographs 105 (abstract): https://wrrb.ca/sites/default/files/Fuller%201989.pdf ; Hayes and Harestad 2000, Can. J. Zool. 78:36-48: https://wrrb.ca/sites/default/files/Hayes%202000%20Demography.pdf | abstract; full | H |

### 2.2 Density by habitat (adds to P2-game section 2)

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Moose, all habitats | 0.04 to 9.3; highest in "park situations" with no hunting and few predators | per km2 | North America review | Innes 2010, FEIS Alces americanus. https://research.fs.usda.gov/feis/species-reviews/alam | full | H |
| Moose after a burn | about 0.1 before fire; 5 to 6 fold more use 1 year after a 500 km2 fire; densities peak 10 to 30 years after fire | per km2; ratio | NE Alaska boreal (and general pattern) | same | full | H |
| White-tailed deer, aspen parkland | 12 ("prime" habitat) | per km2 | Southern Alberta parkland | Innes 2013, FEIS Odocoileus virginianus. https://research.fs.usda.gov/feis/species-reviews/odvi | full | M (much higher than P2-game aerial counts of 0.3 to 0.7; probably a best-patch figure) |
| White-tailed deer, arid open country | seldom above 4; 16 to 39 when crowded into winter yards | per km2 | review | same | full | H |
| White-tailed deer winter yard | 43,000 deer in a 930 km2 yard (about 46 per km2); 11,000 died in one severe mid-1980s winter | animals | Upper Peninsula, Michigan | same | full | H |
| Mule deer, open northern prairie | 0.6 to 3.3 in spring | per km2 | Prairie County, Montana | Innes 2013, FEIS Odocoileus hemionus. https://research.fs.usda.gov/feis/species-reviews/odhe | full | H |
| Mule deer, prairie breaks and badlands | 1.4 to 4.4 in spring | per km2 | Missouri River Breaks, Montana | same | full | H |
| Mule deer, all habitats | under 0.1 to over 29; mountain winter concentrations up to 130 | per km2 | review | same | full | H |
| Pronghorn, best range | densest where rain is 254 to 381 mm a year; 95% of animals within 6 km of water (Wyoming) | mm; km | Great Basin, Wyoming | Howard 1995, FEIS Antilocapra americana. https://research.fs.usda.gov/feis/species-reviews/anam | full | M |
| Caribou home range and herd range | individual 84 to 90 km2 (Newfoundland); herd ranges 25,000 km2 (Labrador), 45,000 km2 (Alaska), about 160,000 km2 (Ontario) | km2 | various | Luensmann 2007, FEIS Rangifer tarandus. https://research.fs.usda.gov/feis/species-reviews/rata | full | M |
| Wolves vs prey weight (model) | wolves per 1,000 km2 = 5.40 U - 0.166 U^2 (r2 = 0.85), U = ungulate biomass index per km2 with weights bison 8, moose 6, elk 3, caribou 2, deer and sheep and goats 1 | wolves per 1,000 km2 | 26 North American study areas (Fuller et al. 2003 data, heavily hunted and recolonizing wolf areas removed) | Kuzyk and Hatter 2014, Wildl. Soc. Bull. 38:878-883. https://wrrb.ca/sites/default/files/Kuzyk%202014.pdf | full | H |
| Wolves, BC regional densities from that model | 4 to 15 (provincial 7 to 13) | per 1,000 km2 | British Columbia 2000-2011 | same | full | H |
| Prey weight explains wolf numbers | 64% (Keith, 7 studies), 72% (Fuller 1989, 25 studies), 81% with Yellowstone added; Yellowstone wolves 54 per 1,000 km2 at about 2,600 lb of elk per km2 | % variation; wolves per 1,000 km2 | North America | Mech 2021, "Do wolves control their own numbers?", International Wolf, Winter 2021. https://wolf.org/wp-content/uploads/2023/03/DoWolvesControlTheirOwnNumbers.pdf | full | M-H |
| Wolves, deer system | 39 to 59 in Nov-Dec, 29 to 40 in March (16% lone wolves) | per 1,000 km2 | North-central Minnesota 1980-86, white-tailed deer prey | Fuller 1989 (link above) | abstract | H |
| Wolf parkland density for the sim | about 26 | per 1,000 km2 | | ESTIMATE: Moose Mountain parkland (P2-game) moose 0.46 x 6 = 2.76, elk 0.75 x 3 = 2.25, deer about 1.0 x 1 (assumed mule plus white-tailed) gives U = 6.0; 5.40 x 6.0 - 0.166 x 36 = 26.5 | | M |
| Ceiling of the wolf curve | about 44 at U about 16 | per 1,000 km2 | | ESTIMATE: peak at U = 5.40 / (2 x 0.166) = 16.3; y = 5.40^2 / (4 x 0.166) = 43.9. Bison plains at 5 bison per km2 give U = 40, far outside the data; cap there, do not extrapolate | | M |
| Muskrat, maximum breeding density | 5 pairs per ha | pairs per ha | review | Snyder 1993, FEIS Ondatra zibethicus. https://research.fs.usda.gov/feis/species-reviews/onzi | full | M |
| Snowshoe hare, Kluane control areas | spring peak 1.6 to 2.0 per ha (autumn max 3.1); spring low 0.01 to 0.1 per ha (1993); food added: peak 5.1 to 6.6 per ha | hares per ha | SW Yukon boreal, 1986-96 | Hodges, Krebs et al. 2001, "Snowshoe hare demography", ch. 8 in Krebs, Boutin, Boonstra (eds), Ecosystem Dynamics of the Boreal Forest: the Kluane Project. https://www.zoology.ubc.ca/~krebs/downloads/Kluane%20Book%20-%20Ch08%20-%20Hare%20Demography.pdf | full | H |
| Hare cycle size | densities fluctuate 5 to 25 fold; peaks every 8 to 11 years | fold; years | boreal North America | same | full | H |
| Hare cycle timing | 7 to 17 years between peaks, mean about 10; abundance lasts 2 to 5 years; 1931-48 synchronized within 1 to 2 years across most of Canada | years | review | Sullivan 1995, FEIS (link above) | full | H |
| Ruffed grouse | fall 4.9 to 28.6 and spring 1.4 to 7.4 birds per 100 acres (12 to 71 fall, 3.5 to 18 spring per km2); drumming males 2 to 9 per 100 acres in Wisconsin and Minnesota (5 to 22 per km2) | per km2 | review (Great Lakes and general) | Meyer 2011, FEIS Bonasa umbellus. https://research.fs.usda.gov/feis/species-reviews/boum ; per km2 ESTIMATE /0.4047 | full | H |
| Spruce grouse, breeding | under 0.1 to 83 | birds per km2 | range-wide (Boag and Schroeder, as cited) | Martin, Doyle, Hannon, Mueller 2001, "Forest grouse and ptarmigan", ch. 11 of the Kluane book. https://www.zoology.ubc.ca/~krebs/downloads/Kluane%20Book%20-%20Ch11%20-%20Grouse%20and%20Ptarmigan.pdf | full | H |
| Forest grouse across one hare cycle | all forest grouse 0.28 to 3.33 birds per 10 ha (2.8 to 33 per km2); spruce grouse 0.28 to 2.5 per 10 ha; ruffed grouse 0 to 2.2 per 10 ha; lowest in 1991, two years before hare low | birds per 10 ha | Kluane control plots, 1990-97 | same | full | H |
| Beaver and muskrat densities | see P2-game section 5 (0.4 to 0.8 colonies per km of stream; muskrat 2.1 to 3.6 houses per ha) | | | P2-game | | |

### 2.3 Group size by season

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Bison cow (mixed) groups, winter | 10 to 50, mean 20 | animals | Lamar Valley, Yellowstone, 1950s (McHugh 1958, as cited) | Meagher 1973, The Bison of Yellowstone National Park, NPS Scientific Monograph 1, ch. 4. https://npshistory.com/series/science/1/chap4.htm | full | H |
| Bison groups, rut (summer) | 19 to 480, mean 175 | animals | Hayden Valley, Yellowstone | same | full | H |
| Bison basic unit | about 11 to 20 animals (Fuller 1960, Wood Buffalo, as cited); bulls alone, in pairs, or 4 to 5 together, especially in winter; summer groups over 100 rare at 1960s numbers | animals | Wood Buffalo; Yellowstone | same | full | M-H |
| Elk | largest herds in winter and early spring; nursery herds a few to 100 in summer; bull groups up to 20 in spring; migratory herds after the rut over 5,000 | animals | review | Innes 2011, FEIS Cervus elaphus. https://research.fs.usda.gov/feis/species-reviews/ceel | full | H |
| Elk, open vs forest | mean 7.2 in openings, 2.5 in forest | animals | Sun River herd, Montana | same | full | H |
| Elk with wolves present | herds stay small at all distances from cover; large mixed herds shrink | | Gallatin Canyon, Montana | same | full | H |
| Moose | least social deer; 58% seen alone, 26% in twos, 16% in threes or more; groups up to 60 recorded; cows with calves alone 99% of the time outside the rut; aggregations peak in the rut (75% of groups mixed-sex) | animals; % | Jackson Hole, Wyoming; Denali, Alaska | Innes 2010, FEIS (link above) | full | H |
| White-tailed deer | family groups 2 to 12; buck groups 2 to 5; fuse into winter yards in the north | animals | review | Innes 2013, FEIS (link above) | full | H |
| Mule deer | female family groups of 2 or more generations; bucks alone or in groups; larger groups in open grassland and in early spring green-up | qualitative | review | Innes 2013, FEIS (link above) | full | M |
| Sharp-tailed grouse, winter | flock when snow is under 18 cm deep; break up to burrow in snow when deeper; flocks shrink as ground food runs out | cm | Wisconsin | Tesky 1994, FEIS Tympanuchus phasianellus. https://research.fs.usda.gov/feis/species-reviews/typh | full | M |
| Wolf packs | mean 5 to 9 in Nov-Dec, 4 to 6 in March | wolves | Minnesota | Fuller 1989 (link above) | abstract | H |
| Wolf traveling packs | 2 to 10, mean 5.5 | wolves | Yukon Flats, Alaska, Feb-Mar 2009 | Lake et al. 2009, USFWS Yukon Flats NWR Report 2009-01. https://www.adfg.alaska.gov/static/home/library/pdfs/wildlife/research_pdfs/wolves_yukon_flats.pdf | full | H |

### 2.4 Survival of adults and young

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Moose adult survival | 75 to 95% a year (review); unhunted Isle Royale 87% males, 88% females | % per year | North America | Innes 2010, FEIS (link above) | full | H |
| Moose adult survival, Alberta | 0.84 unhunted with no predators (Mytton and Keith 1981); 0.75 hunted and wolf-preyed, NE Alberta (Hauge and Keith 1981) | per year | Alberta | Van Ballenberghe 1983 (link above) | full (OCR) | M |
| Moose calves | survival 61% in first 30 days, then 95% to age 1 (NE Alberta, wolves and bears); predators up to 80% of newborn deaths; Isle Royale mortality over 60% under age 1 | % | NE Alberta; Isle Royale | Innes 2010, FEIS | full | H |
| Moose calf yearly survival, NE Alberta | about 58% | per year | | ESTIMATE: 0.61 x 0.95 = 0.58 | | M |
| Moose life expectancy after year 1 | 7.0 (males) and 7.8 (females) years; oldest 15.5 and 19.5 years | years | Isle Royale, unhunted | Innes 2010, FEIS | full | H |
| Elk vital rates (compiled ranges) | calf survival 0.039 to 0.931 (mean 0.431); yearling and prime adult female 0.867 to 0.998 (mean 0.969); old age 0.564 to 0.943 (mean 0.788); senescent 0.443 to 0.838 (mean 0.663) | per year | literature compilation used in a model | Harris, Kauffman, Mills 2008, J. Wildl. Manage. 72:1143-1151. https://doi.org/10.2193/2007-277 | full | H |
| Elk calf yearly mortality | 44 to 98% (Washington, Wyoming, Idaho review); northern Yellowstone: predation 44% of calf deaths, winter starvation 23% | % | review | Innes 2011, FEIS | full | H |
| Elk calf survival by sex | annual 66% female vs 50% male; to mid-July 90% vs 74% | % | Jackson herd, Wyoming | same | full | H |
| Elk calves vs herd size | 56 calves per 100 cows at 5,000 elk vs about 30 at 15,000; winter calf mortality under 1% vs over 50% | ratio; % | northern Yellowstone, 23 years | same | full | H |
| Elk unhunted lifespans | bulls usually under 10 years unhunted, under 5 years hunted; oldest bull 14, oldest cow 21 | years | review | same | full | H |
| Mule deer fawns | 25 to 30% dead by fall, 50% more by early winter, up to 75% or more by spring; average annual fawn mortality 66% (Colorado, Idaho, Montana) | % | review | Innes 2013, FEIS Odocoileus hemionus | full | H |
| White-tailed deer adult pregnancy | 85 to 96% of adult does; fawns 0 to 77% | % | Northeast; reviews | Innes 2013, FEIS Odocoileus virginianus | full | H |
| Caribou | calf mortality 14 to 77% in year one, over 90% where wolves or grizzlies are dense; adult natural mortality 4 to 16% a year (one small BC herd 24%) | % per year | review | Luensmann 2007, FEIS | full | H |
| Pronghorn fawns | high survival on Alberta shortgrass; 90% died (18 of 20) in Trans-Pecos Texas, all to predators | % | Alberta; Texas | Howard 1995, FEIS | full | M |
| Snowshoe hare adults | 30-day survival 0.64 in decline (about 0.5% a year) to 0.91 in increase (about 32% a year) | per 30 days; per year | Kluane, 1988-96 | Hodges, Krebs et al. 2001 (link above) | full | H |
| Snowshoe hare leverets | 30-day survival 46%, 15% and 43% for litters 1, 2 and 3; 2.7 to 3.3 litters a year in Alberta, 3 to 5 young per litter | % | Yukon; Alberta | Sullivan 1995, FEIS | full | H |
| Ruffed grouse | adults 30 to 60% a year (range-wide males about 34%; northern Minnesota males 11 to 47%); chicks to about 90 days 28.5 to 31.8% (northern Michigan) | % per year | review | Meyer 2011, FEIS | full | H |
| Willow ptarmigan | 30 to 64% a year | % per year | review (Hannon et al. 1998, as cited) | Martin et al. 2001 (link above) | full | M |
| Spruce grouse local survival over the hare cycle | 27% in hare decline years to 54% at the hare low | % per year | Kluane | same | full | H |
| Lynx after a hare crash | population cut about 90% one year after the hare decline near Whitehorse; kitten mortality up to 100% for 1 to 2 years | % | Yukon | Ulev 2007, FEIS Lynx canadensis. https://research.fs.usda.gov/feis/species-reviews/lyca | full | H |
| Muskrat | lifespan up to 4 years; breeds March to October | years | review | Snyder 1993, FEIS | full | M |

### 2.5 Natural predation

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Wolf kill rate on deer | 1 deer per wolf per 21 days (Jan-Feb, minimum); 2.0 kg deer per wolf per day (6% of wolf weight); beaver important in summer | days per kill; kg per day | Minnesota | Fuller 1989 (link above) | abstract | H |
| Wolf kill rate on deer, per year if constant | about 17 deer per wolf | per year | | ESTIMATE: 365 / 21 = 17.4. Winter rate; summer differs | | L-M |
| Wolf kill rate on moose | 0.019 moose per wolf per day (95% CI 0.011 to 0.028; packs 0.012 to 0.048) at 0.08 moose per km2; kills were 71% adult cows aged 9 to 14 and 29% calves | moose per wolf per day | Yukon Flats, Alaska, Feb-Mar 2009, snow 69 cm | Lake et al. 2009 (link above) | full | H |
| Same over a winter | about 3.5 moose per wolf per 184-day winter | | ESTIMATE: 0.019 x 184 = 3.5 | | M |
| Wolf territories | 54 to 555 km2 (Minnesota); 194 to 388 km2 (West); 154 to 556 km2 (Yukon Flats, Feb-Mar); smaller in winter where ungulates gather | km2 | as stated | Snyder 1991, FEIS Canis lupus https://research.fs.usda.gov/feis/species-reviews/calu ; Lake et al. 2009 | full | H |
| Deep snow and wolf kills | in deep-snow winters on Isle Royale wolves hunted in larger packs and killed 3 times more moose per day; calves rise in the kill when snow exceeds 76 cm | ratio; cm | Isle Royale | Innes 2010, FEIS | full | H |
| Snow and elk vulnerability | calves and adults equal in wolf diet at 0 to 50 cm snow; calves dominate at 50 to 60 cm; only adults killed above 60 cm | cm | Banff, Alberta | Innes 2011, FEIS | full | H |
| Wolves pick old elk | wolves killed elk over 11.5 years old at 47% vs 26 to 27% for younger | % | Riding Mountain NP, Manitoba | same | full | M |
| Wolf effect on elk numbers | could reduce elk 5 to 20% | % | Yellowstone model | P2-game | | M |
| Bears and calves | bears are major predators of moose and elk calves in spring and summer, none in winter (hibernation) | qualitative | review | Innes 2010, 2011, FEIS | full | H |
| Hare predators | 30-day survival tracking: most hares die from predation, most as juveniles; lynx main predator | qualitative | Kluane | Hodges, Krebs et al. 2001 | full | H |
| Ruffed grouse | about 80% of nest losses to predators; avian predators cause 44 to 77% of deaths | % | review | Meyer 2011, FEIS | full | H |

### 2.6 Seasonal movement distances and snow limits

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Moose migration | 2 to 94 km (9-study review); 19 to 196 km (E Alaska, W Yukon); 2 to 26 km on flat Michigan ground; 22 to 38% of moose migrate on flat terrain, over 70% in mountains | km; % | as stated | Innes 2010, FEIS | full | H |
| Moose snow yards | home range 15 km2 at 40 to 65 cm snow shrinks to 5.8 km2 at 80 to 100 cm; one cow stayed in 2.4 ha for a month at 89 to 132 cm | km2; cm | Isle Royale; Minnesota | same | full | H |
| Moose home range | 0.8 to 1,932 km2 overall; seasonal ranges stay at or under about 51 km2 between 40 and 60 degrees N | km2 | 16-study and 13-study reviews | same | full | H |
| Elk migration | under 3 to over 150 km, up to 322 km (Wyoming); spring moves mostly in May, fall moves September to December | km | review | Innes 2011, FEIS | full | H |
| Elk snow limits | movement reduced above about 40 cm; calves hindered above 0.5 m, adults above 0.6 m; loose snow over 1.0 m stops adults (0.8 m calves) | m | review; Flathead, Montana | same | full | H |
| Elk late-winter range | as little as 4% of annual range (11 vs 247 km2) | % | Columbia Mountains, BC | same | full | H |
| White-tailed deer migration | 6 to 89 km means; mostly under 16 km | km | review | Innes 2013, FEIS | full | H |
| White-tailed deer snow limit | snow over about 40 cm (70% of chest height) makes travel hard; deer keep to trails in yards | cm | review | same | full | H |
| Mule deer migration | 2 to 160 km; 11 to 140 km for males and 12 to 26 km for females in open prairie (Prairie County, Montana); prairie mule deer of the northern US and southern Canada tend to be non-migratory with local shifts | km | review; Montana | Innes 2013, FEIS Odocoileus hemionus | full | H |
| Mule deer snow limit | above 46 cm, over 90% of a Colorado winter range unusable; deer used under 20% of year range in winter (Bridger Mountains) | cm; % | Colorado; Montana | same | full | H |
| Pronghorn | up to 320 km or more to leave deep snow; 8 to 350 km one way in the northern sagebrush steppe | km | review; Saskatchewan and Montana | Howard 1995, FEIS; P2-game | full | H |
| Caribou | spring migration mid-February to June; forested winter grounds up to 1,300 km from tundra summer range; mountain herds move by elevation instead | km | review | Luensmann 2007, FEIS | full | H |
| Bison | herd units shift between valleys; "great numbers" overwintered on the northern Plains in sheltered broken ground | qualitative | Yellowstone; Plains | Meagher 1973 ch. 7 https://npshistory.com/series/science/1/chap7.htm ; P2-game (Brink) | full | M |
| Beaver | subadults leave at 2 to 3 years, average 8 to 16 km, up to 236 km; adults do not migrate | km | review | Tesky 1993, FEIS Castor canadensis. https://research.fs.usda.gov/feis/species-reviews/caca | full | M |
| Snowshoe hare | home range 5.9 to 10 ha; wander up to 8 km when food is short | ha; km | review | Sullivan 1995, FEIS | full | M |
| Ruffed grouse | home range 2 to 14 ha; young disperse 2.4 to 4.9 km; adult males in Alberta shift territory under 200 m year to year (93.5%) | ha; km | review | Meyer 2011, FEIS | full | H |
| Wolves | do not follow migrating moose or caribou outside pack territory (south-central Alaska); in the West they follow elevational ungulate moves | qualitative | review | Snyder 1991, FEIS | full | M |

### 2.7 Edible meat per animal (summary; full detail and sources in P2-meat)

| Animal | Live weight | Edible boneless meat | kcal per animal (lean basis unless noted) | Source | Confidence |
|---|---|---|---|---|---|
| Bison cow / bull (wild) | 473 kg / 816 kg | 166 to 218 kg / 286 to 376 kg | cow about 180,000 to 240,000 | P2-meat (ESTIMATE range from feedlot and cervid ratios) | M |
| Moose bull / cow | 486 / 452 kg | about 179 / 161 kg | bull about 196,000 | P2-meat (ESTIMATE) | M |
| Elk bull / cow | about 281 / 218 kg | 99 / 77 kg | 153,000 / 157,000 (meat with its own fat) | P2-meat (Wyoming meat lab); live weight ESTIMATE: field-dressed 437 / 339 lb x 1.42 = 620 / 481 lb | H |
| Mule deer buck / doe | | 24.8 / 20.1 kg | 55,000 / 41,500 | P2-meat | H |
| White-tailed deer buck / doe (Great Lakes and Northeast) | 100 / 66 kg | about 34 / 22 kg | about 41,000 / 27,000 | ESTIMATE: weights from Innes 2013, FEIS Odocoileus virginianus; x 0.338 (mule deer boneless share of whole weight, P2-meat); x 1,200 kcal/kg venison (USDA, P2-meat) | M |
| Pronghorn male | about 49 kg | 16.7 kg | about 30,000 | P2-meat | M |
| Caribou bull | 159 to 182 kg | 56 to 64 kg | 71,000 to 81,000 | P2-meat (ESTIMATE) | L-M |
| Beaver | 17 to 32 kg | 6.8 to 12.7 kg meat plus 0.6 to 1.2 kg fat | 13,000 to 25,000 | P2-meat | M |
| Snowshoe hare | 1.4 kg | about 0.5 kg | about 600 | P2-meat (ESTIMATE, hare dressing not measured) | L |
| Mallard | 1.15 kg | about 0.45 kg with skin | about 950 | P2-meat (ESTIMATE) | L |

### 2.8 Waterfowl

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Breeding ducks, 10 species | about 30 pairs per sq mi (11.6 per km2); mallard 8 per sq mi (3.1 per km2); Alberta parkland highest | pairs | Prairie Provinces, 1960s | P2-game (Vermeer 1972) | | M |
| Duck hunting return, one at a time | 1,975 to 2,709 | kcal per hour | Great Basin (Simms 1987) | Kelly 2013, The Lifeways of Hunter-Gatherers, Table 3-4, p. 54-56. https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge | full | M |
| Duck drives during the moult (flightless) | 561 to 1,317 | kcal per hour | Great Basin | same | full | M |
| Cree waterfowl hunting by season | before break-up 720; after break-up 1,980; before freeze-up 1,190 | kcal per hour | Boreal forest, northern Ontario Cree (Winterhalder 1981) | same | full | M (20th-century tools) |
| Eider duck, Arctic | 3,200 to 5,200 | kcal per hour | Inujjuamiut (E. Smith 1991) | same | full | M |
| Fall migration numbers, goose densities | not found | | | see GAPS | | |

### 2.9 Fish

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Total fish standing crop in lakes | 46 lb/acre (stunted perch lakes) to 182 lb/acre (stunted bluegill lakes); lakes with normal fish averaged 88 lb/acre (52, 204 and 99 kg/ha) | kg/ha | 64 Michigan lakes and ponds (stand-in: warmer, more southern lakes with sunfish and bass) | Schneider 1973, Michigan DNR Fisheries Research Report 1794. https://www2.dnr.state.mi.us/publications/pdfs/DNRFishLibrary/ResearchReports/RR1701-RR1800/RR1794.pdf ; kg/ha ESTIMATE x 1.121 | full | M (stand-in) |
| Sustainable yields (not biomass) | lakes 1 to 3 kg/ha/yr; walleye about 1 kg/ha/yr | kg/ha/yr | Lake Winnipeg; Alberta | P2-game | | M |
| Lake whitefish spawning | September to January, at night, 2 to 4 m deep | months | general | Wikipedia "Lake whitefish" (also in Project ecosystem-by-terrain doc). https://en.wikipedia.org/wiki/Lake_whitefish | full (tertiary) | M |
| Northern pike spawning | spring when water first reaches about 9 C | C | general | Wikipedia "Northern pike". https://en.wikipedia.org/wiki/Northern_pike | full (tertiary) | M |
| Walleye spawning | late winter to early spring, adults run up tributaries to gravel and rock (some spawn on lake shoals); water 6 to 10 C | C | general | Wikipedia "Walleye". https://en.wikipedia.org/wiki/Walleye | full (tertiary) | M |
| White sucker spawning | April and May in shallow water or streams, perhaps set off by warming and snow-melt runoff | months | general | Wikipedia "White sucker". https://en.wikipedia.org/wiki/White_sucker | full (tertiary) | M |
| Cree net fishing return by season | winter 1,060; spring 3,180 to 9,680; summer 2,260 to 5,320; fall 6,390 | kcal per hour | Boreal forest Cree (Winterhalder 1981) | Kelly 2013, Table 3-4 (link above) | full | M (20th-century nets) |
| Spawning-run fishing stand-in | trout by gill net 33,600 to 69,600; minnows by basket scoop 5,200 to 241,000 | kcal per hour | Great Basin (Lindström 1996) | same | full | M |

### 2.10 Hunting and fishing success with pre-bow tools

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Hand-thrown spear hit rate vs distance | 5 m: 58%; 10 m: 25% (17% at a ground-level target, 33% at a standing target); 15 m: 25%; 20 m: 17%; 25 m: 0% (102 aimed throws, 6 trained javelin throwers, replica Schöningen-type spears) | % hits | Experimental, UK | Milks, Parker, Pope 2019, Scientific Reports 9:820. https://doi.org/10.1038/s41598-018-37904-w | full | H for the experiment; M as a hunting rate (inexperienced at aiming, still targets) |
| Spear impact speed and momentum | release 11.8 to 20.1 m/s; momentum 10 to 17 kg m/s in aimed throws | m/s | same | same | full | H |
| Ethnographic hand-spear accuracy | mean of literature estimates 5 to 10 m; skilled throwers at least 15 to 20 m; Tasmanian light spears reported beyond 50 m | m | literature review in the same paper | same | full | M |
| Atlatl vs bow | both most accurate and effective at 10 to 25 m; atlatl throws up to about 180 m vs about 100 m for a simple bow; atlatl needs the hunter standing and moving in the open | m | experiments (Yu 2006, as cited) | Kelly 2013 (link above), ch. 5 | full | M |
| Hunting trips that kill anything | 16 to 75% (e.g., Ju/'hoansi 23%, Hadza 27%, G/wi archery 16%, snares 20%, Agta 17 to 63%, Pumé 75%) | % of trips | ethnographic, mostly tropical, mostly bow, snare or gun | Kelly 2013, Table 3-6, p. 71-72 | full | H (as data); L as a direct stand-in |
| Meat per hunter-day | Hadza 4.6 kg; Ju/'hoansi 2.6; Mbuti net hunters 2.6; G/wi archery 2.9; G/wi snares 0.48 | kg per hunter per day | same | same | full | H |
| Meat per hunter-hour by tool | Ache: bow 0.53, by hand 0.27, shotgun 1.60 kg/hr; Mbuti spears 0.63 kg/hr | kg per hunter-hour | Paraguay; Congo | same | full | H |
| Hadza large-game take | 56 large carcasses in 188 days of camp records, 8 to 10 active hunters; one 43-day run with no big game; focal men took 2 large animals in 40 follow-days | carcasses | Tanzania, 1985-86, bow and poisoned arrow | O'Connell, Hawkes, Blurton Jones 2024, PaleoAnthropology 2024(1):112-138. https://doi.org/10.48738/2024.iss1.1084 | full | H |
| Large animals per active hunter-day (bow stand-in) | about 0.030 to 0.037 | kills per hunter-day | | ESTIMATE: 56 / (188 x 10) = 0.030; 56 / (188 x 8) = 0.037 | | M |
| Return rates, North American game taken one at a time | deer and bighorn 17,971 to 31,450; pronghorn 15,725 to 31,450; jackrabbit 13,475 to 15,400; ground squirrels 2,837 to 6,341 | kcal per hour after encounter | Great Basin (Simms 1987, experimental and ethnographic) | Kelly 2013, Table 3-4 | full | M |
| Return rates, drives | pronghorn drive 1,161 to 1,887; jackrabbit drive 628 to 4,243 | kcal per hour per person | Great Basin | same | full | M |
| Boreal Cree, moose and caribou | winter 6,050; spring 11,950; summer and fall 5,920; fall rut 11,280 | kcal per hour | Northern Ontario Cree (Winterhalder 1981) | same | full | M (20th-century tools) |
| Boreal small game | hare snaring 1,900; muskrat spring trapping 250 to 2,500, fall hunting 1,330 to 2,370; beaver winter trapping 1,640 to 5,280; ptarmigan (Arctic) 2,700 to 3,500 | kcal per hour | Cree; Inujjuamiut | same | full | M |
| Small-mammal hunting by spear vs net | spear 3,044 to 6,769; nets 106 to 215 | kcal per hour | Central African forest foragers | same | full | M |
| Late Pleistocene hunting near the study area | people killed helmeted muskox and some horses; hunting probably ambushed single animals near easy access points into the St. Mary River valley | qualitative | Wally's Beach, SW Alberta, 11,000 to 11,300 radiocarbon years ago | Kooyman 2010, "Contributions from the Wally's Beach site, Alberta", GeoCanada 2010 abstract. https://old.cseg.ca/assets/files/resources/abstracts/2010/0966_GC2010_Contributions_from_the_Wallys_Beach_Site.pdf | full (abstract) | M |

### 2.11 How hunting pressure changes behaviour

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Elk group vigilance | 47.9% (national park, summer) to 88.3% (public land, hunting season), an 84% rise; human factors and herd size explain over 80% of vigilance; elk near busy roads feed at least 20% less | % of time watching | SW Alberta, 424 groups, 870 focal elk | Ciuti et al. 2012, PLoS ONE 7:e50611. https://doi.org/10.1371/journal.pone.0050611 | full | H |
| Vigilance vs cover | 58.7% within 10 m of trees vs 70.4% over 500 m from trees | % | same | same | full | H |
| Elk survival, hunted vs unhunted | 55% vs 91% a year (New Mexico); hunted bulls 60% vs lightly hunted cows 89% (Idaho); bulls 41 to 44% in roaded vs 78 to 79% in roadless areas | % per year | as stated | Innes 2011, FEIS | full | H |
| Elk habitat and route shifts | hunting pushes elk out of grassland into forest, changes migration routes and the share that migrates, and shifts elk into unhunted areas | qualitative | Wyoming, Montana, Utah | same | full | H |
| Elk movement and flight | movement 1.35 to 1.87 times higher in hunting seasons; people on foot set elk to flight at about 300 m | ratio; m | South Dakota | design 20 (Rumble et al. 2005) | | H |
| Moose sex ratio under heavy bull hunting | as low as 2 bulls per 100 cows | ratio | Alaska | Innes 2010, FEIS | full | H |
| Elk under wolf risk | shift into conifer forest, more vigilance, less feeding, smaller herds; bulls in poor condition do not change and are killed more | qualitative | Yellowstone; Gallatin | Innes 2011, FEIS | full | H |
| Bison wariness | sight causes flight more than sound; a person on foot disturbs more than a rider; skiers seen a mile or more away; solitary bulls stand their ground | qualitative | Yellowstone | Meagher 1973, ch. 4 (link above) | full | M |

### 2.12 What lived here about 12,000 years ago

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Animals dated at Wally's Beach | extinct horse, helmeted muskox, Bison antiquus, modern-type bison, caribou (Rangifer tarandus tarandus); tracks of mammoth, camel and horse; mammoth footprints show few young (declining herd) | species | SW Alberta, 11,000 to 11,300 radiocarbon years ago (about 13,000 calendar years) | Kooyman 2010 (link above) | full (abstract) | M |
| Northern plains late-glacial fauna | Bison antiquus (ancestor of modern plains and wood bison, mtDNA), mammoth, helmeted muskox, large bighorn, camel, horse; caribou present (it was already south of the ice at the glacial maximum); elk (wapiti) a late arrival from the north, new to the midcontinent after the glaciation; steppe with riverside woods; a narrow band of conifer forest close to the retreating ice front | species | Bighill Creek Formation (about 11,500 to 9,800 radiocarbon years ago) and Wally's Beach, Alberta | Wilson 2010, "Latest Pleistocene vertebrates in western Canada", GeoCanada 2010 abstract. https://old.cseg.ca/assets/files/resources/abstracts/2010/0727_GC2010_Latest_Pleistocene_Vertebrates.pdf | full (abstract) | M |

---

## 3. How the sim should use it

Design files are in `/home/claude/livingsim/designs/`. I did not edit them.

**A. Design 20 (overuse of land), section 5 and section 8.**
- Open problem "Maximum growth rates for elk, moose, deer were not found": use r_max moose 0.25 to 0.30, elk 0.27, caribou 0.26, bison 0.166 (protected) to 0.11 (wild boreal), pronghorn 0.11 to 0.14 (table 2.1). Deer stay a gap. Feed these into the Robinson and Redford screen already in design 20 (h x (e^r_max - 1) x D). Example: moose with h = 0.2 (lifespan over 10 years) gives about 0.2 x (e^0.27 - 1) = 6.2% of the herd a year (ESTIMATE, r = 0.27 midpoint).
- ASSUMPTION "Lifespan class for bison (h = 0.2)": still not sourced for bison, but moose life expectancy after year one is 7.0 to 7.8 years and elk bulls usually live under 10 years unhunted (table 2.4). That supports the long-lived class for the big grazers in general; bison itself remains open.
- ASSUMPTION "Daily rise and decay of fear": Ciuti et al. 2012 gives the size of the effect (vigilance 48% to 88%, feeding down at least 20%) but not the decay time. Use 48% and 88% as the low-fear and high-fear end points of vigilance. Decay time stays a gap.
- Code dial `world_big.regrow` (game grows at 0.006 per tick for all game, fish at 0.01): replace with per-species r from table 2.1 and the hare cycle below. A daily tick needs r/365 per day (for example elk 0.27 / 365 = 0.00074 per day at low density).
- Herds as objects (design 20 decision): sourced group sizes are in table 2.3. Bison: winter units of about 10 to 50 (mean 20), merging to a mean of 175 (up to 480) at the rut. Elk: under 10 in forest, 7 in openings, hundreds to thousands on open winter range. Moose: single or 2 to 3. Deer: 2 to 12, merging in winter yards.

**B. Design 22 (dogs and wolves), ASSUMPTION "Wolf density in the map's biomes": not set.** Replace with the Kuzyk and Hatter prey-weight curve (table 2.2): wolves per 1,000 km2 = 5.40 U - 0.166 U^2, capped at about 44 (and at most about 54, the Yellowstone record). A parkland mix gives about 26 per 1,000 km2; on a 48,400 km2 map (220 km square) that is about 1,280 wolves, or about 160 packs of 8 (ESTIMATE). Packs of 5 to 9 in early winter, 4 to 6 by March; territories 150 to 560 km2. Kill rates for the wolf agents: 1 deer per wolf per 21 days, 0.019 moose per wolf per day, both higher in deep snow (3 times more moose kills per day in deep-snow winters on Isle Royale).

**C. Design 21 (spoilage, hungry season), "Hare-cycle starvation about every 10 years".** Now quantifiable: peak 1.6 to 2.0 hares per ha in spring (up to 3.1 in autumn), low 0.01 to 0.1 per ha, 8 to 11 years between peaks (range 7 to 17), increase years at λ about 2.3 a year, decline years with adult survival of 0.5% a year. Ruffed and spruce grouse fall 1 to 2 years ahead of hares; lynx crash 1 to 2 years after. Hare snaring returns only about 1,900 kcal per hour even in good years (Kelly table), so a hare-low winter is a real famine trigger.

**D. Daily weather link (designs 32 and 33).** Use the sourced snow thresholds: deer movement restricted above 40 cm; elk calves above 50 cm, adults above 60 cm, adults stopped above 1 m; mule deer range mostly unusable above 46 cm; moose ranges shrink about 3 fold at 80 to 100 cm; sharp-tailed grouse flock below 18 cm and burrow above it. Deep snow also raises wolf success. These let winter severity emerge from snow depth rather than a dial.

**E. Hunting returns in `sim.py` (line 389 `hunt_mult` 1.4 for spear, line 515 `_take("game", ..., 8.0 * eff)`, line 391 and 524 fish-net 1.6, boat 1.3; all UNTAGGED in `constants_ledger.csv`).**
- Replace the flat spear bonus with a hit chance by throw distance from Milks et al. 2019 (58% at 5 m, 25% at 10 to 15 m, 17% at 20 m, 0% at 25 m for unskilled aimers), multiplied by the chance of getting that close, which falls with the prey's fear (design 20).
- Yardstick, not input: a skilled band should average roughly 2.6 to 4.6 kg of meat per hunter-day and succeed on 16 to 75% of trips, with long dry spells (the Hadza had a 43-day run with no big game). Expect pre-bow hunting to sit at or below these bow-based figures for stalking, and above them for drives and ambushes at chokepoints (Wally's Beach ambush pattern; Head-Smashed-In drives in P2-game).
- Fish: the Cree seasonal net returns (1,060 kcal per hour in winter to 9,680 in spring) and the spawning-run figures (trout gill nets 33,600 to 69,600 kcal per hour) show that spring runs are the high-return window; tie the run timing to water temperature (pike about 9 C, walleye 6 to 10 C, suckers April to May) and whitefish to September to January.

**F. Design 08 (division of labour) and design 09 (gatherings).** The Kelly table gives per-hour returns for drives vs single-animal hunts (pronghorn: 1,161 to 1,887 by drive vs 15,725 to 31,450 by single stalk after encounter). Drives are low per hour but reliable and need many hands, which is the mechanism that pulls bands together in design 09.

**G. World setup for 12,000 years ago.** Do not copy modern species lists. Sourced: Bison antiquus, horse, camel, helmeted muskox and caribou were on the southern Alberta plains about 13,000 calendar years ago; elk arrived late from the north; conifer forest hugged the ice front. Modern densities in this file are stand-ins for analogous animals, with Bison antiquus taking the bison rows and caribou the near-ice rows.

---

## 4. GAPS

The shared web-search budget ran out mid-task, so the items below were not searched further. Best next sources are listed.

1. **White-tailed and mule deer r_max.** Next: McCullough 1979, The George Reserve Deer Herd (6 deer in 1928 to about 160 by 1933); Caughley and Krebs 1983 (Oecologia 59:7-17, table of r_max by body size).
2. **Bison survival by age and seasonal movement distances; bison density in parkland or boreal winter range.** Next: Fuller et al. 2007 (Yellowstone bison survival, J. Wildl. Manage.); Gates and Larter 1990 (Mackenzie bison, Arctic 43:231-238; the Arctic journal PDF link returned HTTP 500 twice); GNWT Mackenzie bison survey reports (gov.nt.ca returned 504).
3. **Caribou density on barren-ground winter range in the boreal edge; caribou group size by season.** Next: Thomas and Gray 2002 COSEWIC report; Beverly and Qamanirjuaq Caribou Management Board reports (arctic-caribou.com); Canadian Wildlife Service report CW66-1599 (downloaded, under 20 kB, not read).
4. **Pronghorn group size by season and adult survival.** Next: O'Gara and Yoakum 2004, Pronghorn: Ecology and Management; Alberta pronghorn survival studies (Jakes et al.).
5. **White-tailed jackrabbit density.** Only winter aggregations of 30 to 150 animals in one field were found (Blue Jay notes, Brunton; Lahrman 1980; not tabled as density). Next: Lim 1987, Mammalian Species 288 (smith.edu PDF failed on TLS); Rogowitz 1997.
6. **Richardson's ground squirrel density per ha.** Proulx et al. 2012 (Canadian Field-Naturalist 126:103-110) gives counts only in figures. Next: Michener's long-term Alberta studies; Saskatchewan agriculture pest surveys.
7. **Sharp-tailed grouse lek density and ptarmigan breeding density as numbers per km2.** Next: Connelly et al. 1998 (Birds of North America account); Hannon, Eason and Martin 1998 (willow ptarmigan account).
8. **Waterfowl fall migration (birds per km2 at staging lakes) and goose breeding density.** Next: USFWS and CWS Waterfowl Breeding Population and Habitat Survey reports (strata 26 to 40); Prairie Habitat Joint Venture; Saskatchewan fall goose staging counts (Quill Lakes, Last Mountain Lake).
9. **Fish biomass per hectare by species in northern lakes and rivers** (whitefish, pike, walleye, sucker, lake trout); **lake trout spawning time.** Only a warm-water Michigan total (52 to 204 kg/ha) was found. Next: Hanson and Leggett 1982 (fish biomass vs phosphorus, Can. J. Fish. Aquat. Sci.); Alberta Fall Walleye Index Netting reports; Saskatchewan Fish Species at Risk and fact sheets; Scott and Crossman 1973, Freshwater Fishes of Canada (archive.org).
10. **Direct spear or atlatl kills per hunter-day.** No ethnographic study of foot hunters with spear or atlatl only was found. Next: Churchill 1993 (Archeological Papers of the AAA 4:11-24, weapon type vs prey and method across 96 groups); Hutchings and Brüchert 1997 (atlatl velocity); Inuit kayak dart hunting data in E. Smith 1991.
11. **Wolf kill rates on bison and on elk in parkland.** Next: Carbyn, Oosenbrug and Anions 1993, Wolves, Bison and the Dynamics Related to the Peace-Athabasca Delta (rcin.org.pl link dropped the connection); Hebblewhite et al. 2003 (Banff elk kill rates).
12. **How long hunted animals stay wary after a hunt (fear decay).** Next: Stankowich 2008 meta-analysis (Biol. Conserv. 141:2159-2173); Proffitt et al. 2009 (elk refuge use during hunting).
13. **Moose and white-tailed deer presence 12,000 years ago.** The two late-glacial abstracts name deer (Odocoileus) only for the San Juan Islands and do not mention moose. Next: Burns 2010 and related Alberta late Pleistocene faunal lists; Neotoma database.
14. **Snowshoe hare density unit in FEIS (central Alberta 1965 to 1970).** The cited unit "per 100 acres" gives impossible peak densities; check Keith and Windberg 1978 (Wildlife Monographs 58) directly before using absolute values. The growth ratio used above is unaffected.
