# 11. Water, salt, vitamin C, other nutrients, and fat shortage

## 1. What it is

Calories alone do not keep a person alive. Each day the body loses water (more in heat and hard work) and some salt, and it slowly uses up its small store of vitamin C. Lean wild meat also has a ceiling: a person can only burn so much protein, so without enough fat or starch they waste away even with a full stomach ("rabbit starvation", the sickness from living on lean meat). This file turns water and these nutrients into body stocks that fill and drain every day, so thirst, salt, scurvy and fat hunger drive where people go and what they eat.

## 2. Why it matters to the sim

- **Water is the tightest leash.** Without it as a hard daily limit, camps can sit anywhere food is, and summer ranges are far too wide. Real foragers in dry seasons cluster at water: Hadza camps sat by perennial water in the dry season and were abandoned once rain filled surface pools (Hawkes, O'Connell, Blurton Jones 1997, p. 554).
- **Fat and vitamin C make late winter the danger season.** Stored dried lean meat can carry calories through winter yet still cause rabbit starvation and scurvy. If we skip these, bands survive winters they should not, and discoveries like pemmican, bone grease, rose-hip tea and eating organs fresh never feel any pressure.
- **Salt and iodine are slow, regional pressures.** They shape where game gathers (salt licks), and iodine shortage quietly lowers child health in inland, glaciated country over generations.

## 3. Mechanism

### 3a. Water (hard daily limit)
1. Each person holds `water_deficit` in litres (0 = fully watered).
2. Each day, loss = **base loss** (cool, at rest) + **sweat** = sweat rate (by air temperature) x hours of work + extra for pregnancy and nursing.
3. Intake happens only where water physically is: drinking at a source the person walked to, or from a container someone carried. **A water container (hide bag, gut bladder or bark vessel) is known at start** (decided). Like any skill it is held per person and can be lost. A container still has to be made (hours and material) and carried (it counts toward the carry limit), so carried water is real weight, not free range.
4. Effects run off deficit as a share of body mass: 2% thinking and work worse; 5% weak and dizzy; 10% cannot work. **Death comes at a loss of 15 to 25% of body water** (settled in research pass 2). Body water is about 58% of body mass in men, 48% in women and up to 75% in newborns, so death falls at about 9 to 15% of body mass for men and 7 to 12% for women. Each person draws a death line inside that range at birth (deterministic seed), so the line is a body trait, not a dial. The 2, 5 and 10% lines are rounded from the sourced ranges in the table; for women the 10% "cannot work" line may sit at or past death for some, which is honest: women run out of body water sooner.
5. **Snow as water.** In winter, where open water is frozen, drinking water means melting snow or ice. That costs fuel: about 0.42 MJ per litre from -20 C snow, or at least 27 g of dry wood per litre at perfect fire efficiency (real fires waste much of it; design 19 owns the fuel side). This is a real daily cost, not a free source.
6. **Range follows thirst, with no fixed radius.** When a person scores a forage or hunt destination, the score subtracts the expected water debt of the trip (distance to the destination and to the nearest water on the way, times that day's sweat rate). In cool weather this barely matters. In a hot summer it pulls every trip toward rivers and lakes. Range shrinking in summer emerges from heat and walking time.
7. **Camp site choice puts water first** because it is physics: a candidate site is only viable if the band's total daily need can be met by walking or carrying at the band's current know-how. Food and shelter are scored only among viable sites.
8. Water quality (stagnant, near latrines) feeds the existing sickness model; no change here.

### 3b. Salt (sodium) and iodine
1. Each person holds `salt_store` (sodium in the body's free pool, in mmol). Food adds sodium (meat and blood carry some, most plants very little). Sweat removes it: lots in heat, almost none in a cool climate at rest.
2. When the store runs low, the person feels a craving (a pressure tag `salt`). That pressure can lead to discovering salt licks, salt springs or eating blood, but only by people who find them.
3. Very low intake alone is survivable. The Yanomamo lived on about 1 mmol a day of urinary sodium. Shortage only bites when heavy sweating meets a plant-heavy diet. **Decided: salt is a balance** (intake minus sweat loss), not a hard daily limit.
4. Iodine: tracked per **cell region** (soil and water iodine), not per person per day. A person's `iodine_status` drifts toward the local level, raised by eating fish roe, marine or lake foods if available. Low status during pregnancy raises the chance of a child born with lasting low ability and growth (congenital iodine deficiency). Adults may develop goitre (a swollen neck gland), which others can see.

### 3c. Vitamin C (scurvy)
1. Each person holds `vitc_pool` in mg. The body can hold at most about 2,000 mg (about 20 mg per kg of body mass). (Corrected in research pass 2: the earlier "full at about 300 mg" was wrong; 300 mg is the scurvy line, not the full pool.)
2. Daily intake comes from what was actually eaten: fresh raw or lightly cooked liver, fish eggs, rose hips, berries, conifer shoots or needle tea. Raw muscle meat and fish flesh carry very little (about 0.5 to 3 mg/100 g). Food loses vitamin C to processing: warm-air drying keeps about 19 to 33%, frying about 15%, boiling vegetables about 40%, ageing animal foods only about 2 to 3%, and frozen stores lose more each month (table).
3. The pool drains by about **2.7% of what is in it each day** (a fixed share, so a full pool falls fast at first and slower later). Scurvy signs (bleeding gums, slow healing, weakness) appear when the pool is **300 mg or less**, and worsen as it falls further. Untreated, it worsens toward death. About 10 mg a day reverses the signs; most recover in about 2 weeks.
4. Starting pool for a well-fed forager: 1,000 to 1,500 mg (ASSUMPTION). With no intake, that reaches 300 mg in about 45 to 60 days. See the timing conflict in open problem 3.
5. Scurvy slows wound healing (file 10) and lowers work.

### 3d. Protein ceiling and fat
1. Each day, the meal is split into protein, fat and carbohydrate kcal (L3 stores already hold food types; each needs a macro split from the pass-2 research).
2. Protein above the ceiling (35% of energy, or about 300 g/day absolute) gives no usable energy. The excess counts as **lean overload**.
3. Days of lean overload accumulate `lean_strain`: nausea, diarrhoea, weakness, then wasting. Fat or starch resets it.
4. Fat sources are physical things: back fat, kidney fat, marrow, brain, tongue, bone grease, fish oil, nuts. Animals are leaner in late winter and after rut; the L3 game stock should carry a fat condition by season.
5. Hunger for fat is a pressure tag that can lead to discovering marrow cracking, bone-grease boiling (needs containers and fire) and pemmican (already in catalog).
6. **Body fat store (decided).** Each person carries a real body-fat store in kg, which replaces the old free +0.5 food. On short days the body burns it; when it is low, the same lean-overload rule bites sooner because the body has no fat of its own to pair with lean meat. This file reads the store; the store itself and its kcal per kg belong to the body layer (L4).
7. **Cold cost.** Working adults in deep cold measured 3,000 to 3,500 kcal/day, and heavy clothing adds 10 to 15% to the cost of walking. This raises the daily fat floor in winter in proportion.
8. **Aged meat (decided: edible with sickness risk).** Meat past its fresh window is still food. For this file it matters that ageing leaves almost no vitamin C (aged narwhal skin fell from 20 to 32 to 0.6 mg/100 g).

### 3e. Knowing a remedy only if discovered
- The **body** effects happen to everyone. **Choices** change only with knowledge: "eat organs fresh at the kill", "eat liver fresh in winter", "rose-hip or needle tea", "salt lick or spring", "render bone grease". Each is a catalog row with a pressure tag (`scurvy`, `salt`, `lean`). A person who happens to eat a fresh liver gets the vitamin C whether or not they know why; the knowledge only makes them seek it on purpose. Superstition-style wrong links (pattern P29) can also form.
- **Decided: eating organs at the kill is learned, not a default.** People who eat organs stay healthier through late winter; others can notice that and copy it. Raw organs and roe are the main animal source of vitamin C, so this choice is where much scurvy risk is won or lost.

### What each thing holds
- Person: `water_deficit`, `salt_store`, `vitc_pool`, `lean_strain`, `iodine_status`, body mass.
- Food item: kcal plus protein, fat, carbohydrate, sodium, vitamin C per kg, and a decay rate for vitamin C.
- Cell: water present, water quality, iodine level, salt lick or spring flag.
- Game stock: seasonal fat condition.

## 4. Plugs into

| Layer or strand | Reads | Writes |
|---|---|---|
| L1 Clock | season, daily temperature | none |
| L2 Land | rivers, lakes, springs, distance to water, iodine and salt cells | none |
| L3 Living nature | food types, fat condition of game, rose hip and berry seasons | food eaten |
| L4 Bodies | body mass, work hours, pregnancy, nursing | the five stocks above, sickness, death |
| L6 Knowledge | remedies known | new pressure tags `scurvy`, `salt`, `lean` |
| L7/L8 | camp site choice, containers, wells | viable sites |
| Water strand | everything above | |
| Space strand | trip scoring | summer range shrink |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Hydration need, average conditions | woman 2.2, man 2.9, child 1.0 L/day | SOURCED | Howard and Bartram 2003 (WHO), via research/2026-10-14-sim-survival-numbers.md 1.1 |
| Hard work in high heat | 4.5 L/day | SOURCED | Same |
| Pregnancy; breastfeeding | 4.8; 5.5 L/day | SOURCED | Same |
| Survival floor | about 3 L/day | SOURCED | Same |
| Sweat rate, desert work | 0.3 to 1.2 L/hour | SOURCED | US Army review, via survival-numbers 1.1 |
| Maximum sweat rate | 2 to 4 L/hour, 10 to 14 L/day | SOURCED | https://en.wikipedia.org/wiki/Perspiration |
| Dehydration effects | 1 to 2% thinking impaired; 5 to 8% fatigue, dizziness; over 10% severe | SOURCED | survival-numbers 1.3 (Dehydration page) |
| Death | 15 to 25% loss of body water | SOURCED | Ashcroft 2000, "Life at the Extremes", via https://en.wikipedia.org/wiki/Dehydration (secondary). Unit confirmed as body water in research pass 2 (R6) |
| Body water share of body mass | men about 58% (plus or minus 8); women about 48% (plus or minus 6); newborns up to 75%; older men about 50%, older women about 45% | SOURCED | Watson et al. 1980, via https://en.wikipedia.org/wiki/Body_water |
| Death line as share of body mass | men about 8.7 to 14.5%; women about 7.2 to 12.0% | ESTIMATE | 0.58 x 15 to 25%; 0.48 x 15 to 25% |
| Days without water, cool, resting, shaded | about 10 days | SOURCED | Adolph, via Natural History magazine (secondary), survival-numbers 1.3 |
| Days without water in heat | hours to 1 or 2 days | SOURCED | Same |
| Obligatory water loss when deprived, cool | about 0.52 to 0.87 L/day (60 kg man) | ESTIMATE | 60 kg x 0.58 = 34.8 L body water; 15 to 25% = 5.2 to 8.7 L; over about 10 days. Recomputed on the body-water basis (was 0.9). The 60 kg body mass is ASSUMPTION |
| Energy to turn -20 C snow into +10 C water | about 0.42 MJ per litre | ESTIMATE | Warm ice 2.1 kJ/kg/K x 20 = 42 kJ; melt 334 kJ (https://en.wikipedia.org/wiki/Enthalpy_of_fusion); warm water 4.19 x 10 = 42 kJ |
| Dry wood to melt 1 L of snow | at least 27 g (perfect efficiency) | ESTIMATE | 0.418 MJ / 15.5 MJ per kg air-dry wood (FAO, in design 19). Real open-fire efficiency not found (ASSUMPTION until sourced) |
| Water need in the cold (breath loss, cold-induced urination) | not found | ASSUMPTION | R6 gap 4. Use the average-conditions rows until sourced |
| Water use falls with walking time | about 12 L/day at 15 min; 3 L/day at 5 h | SOURCED | survival-numbers 1.2 |
| All-day water carry (needs a container) | 10 to 12 L | SOURCED | survival-numbers 1.4 (20% of 50 to 60 kg) |
| Band of 40, drinking only, summer work | about 140 L/day | ESTIMATE | 40 x 3.5 L (between 2.5 average and 4.5 heat) |
| Yanomamo sodium excretion | 0.9 mmol/24 h; 84% under 1 mmol | SOURCED | Mancilha-Carvalho et al. 1989 (INTERSALT), PMID 2810327, abstract via Europe PMC |
| Yanomamo adult men | about 1 mEq/24 h, high renin and aldosterone, no rise of blood pressure with age | SOURCED | Oliver, Cohen, Neel 1975, https://doi.org/10.1161/01.cir.52.1.146 |
| Sodium in sweat | 30 to 65 mmol/L by acclimatisation | SOURCED | Perspiration page |
| Sodium loss per day | extreme heat up to 350 mmol; acclimatised 90; cool and resting under 5 | SOURCED | Same |
| 1 mmol sodium | 23 mg | ESTIMATE | Atomic weight of sodium |
| Sodium in wild meat per kg | not read | ASSUMPTION | Needs a food-table pull (USDA/CNF) |
| Salt springs in region | Manitoba-based sources only | SOURCED | research/2026-10-14-sim-ecosystem-gaps-PARTIAL.md section 7 |
| Iodine need | adults 150, pregnancy 220, breastfeeding 290 micrograms/day | SOURCED | https://en.wikipedia.org/wiki/Iodine_deficiency |
| Goitre counted endemic | over 5% of a population | SOURCED | Same |
| IQ loss from developmental iodine shortage | about 12 points (China) | SOURCED | Same |
| Iodine-poor places | inland, mountains, no marine food | SOURCED | Same |
| Glaciated soils are iodine-poor | yes (leaching, topsoil scraped) | ASSUMPTION | Only an unsourced web page (https://www.icgi.org/?p=26727) says so |
| Vitamin C to prevent scurvy | about 10 mg/day | SOURCED | Sorby (Sheffield) study, https://en.wikipedia.org/wiki/Scurvy and https://www.washington.edu/news/2021/08/16/new-analysis-of-landmark-scurvy-study-leads-to-update-on-vitamin-c-needs/ |
| Vitamin C for full health | WHO 45 mg; reanalysis 95 mg/day | SOURCED | UW news page above |
| Pool at which scurvy signs appear | 300 mg or less | SOURCED | Baker et al. 1971; Hodges 1969, via IOM 2000 DRI vitamin C chapter, https://www.ncbi.nlm.nih.gov/books/NBK225480/ and UK Department of Health 1991, Report 41, section 17, https://www.mv.helsinki.fi/home/hemila/experts/DH_1991.pdf. Corrects the earlier "body pool under 300 mg" row |
| Maximum body pool | about 2,000 mg (about 20 mg per kg body mass) | SOURCED | Kallner et al. 1979, via IOM 2000 (above); Am J Clin Nutr 1979;32(3):530-9, https://pubmed.ncbi.nlm.nih.gov/420145/ (abstract) |
| Daily turnover | about 10 to 45 mg/day (35.7 mg/day in non-smokers) | SOURCED | Kallner 1979, 1981, via IOM 2000 |
| Starting pool, well-fed forager | 1,000 to 1,500 mg | ASSUMPTION | R6 suggestion; no forager measurement. Sits between Iowa and Sheffield timings |
| Days from 1,000 / 1,500 / 2,000 mg to 300 mg, no intake | about 45 / 60 / 70 days | ESTIMATE | ln(start / 300) / 0.027 |
| First signs with no intake | about 4 weeks (Iowa); 6 to 8 months (Sheffield, pre-loaded at 70 mg/day for 6 weeks) | SOURCED | Scurvy page; conflict with the drain rate, see open problem 3 |
| Signs and symptoms at 3 months deprivation | present in all 5 volunteers | SOURCED | Abboud et al. 1970, https://doi.org/10.1172/jci106239 |
| Recovery | most within 2 weeks | SOURCED | Scurvy page |
| Daily pool drain rate | about 2.7% of the pool per day, fixed share (half-life about 26 days) | SOURCED | Baker, Hodges et al. 1971, cited by UK Department of Health 1991 (URL above). Replaces the 1/30 per day ASSUMPTION. Reported half-life range 8 to 40 days, shorter when the pool is larger (Kallner 1979, via IOM 2000) |
| Intake that reverses signs | about 10 mg/day | SOURCED | Iowa, via https://en.wikipedia.org/wiki/Scurvy |
| Rose hips | about 426 mg/100 g | SOURCED | ecosystem-gaps doc (Rose hip page) |
| Saskatoon berry | 3.6 mg/100 g | SOURCED | Same |
| Whitefish eggs raw; caribou liver; seal liver; blueberries | 49.6; 23.8; 23.8; 26.2 mg/100 g | SOURCED | Fediuk et al. 2002, https://doi.org/10.1006/jfca.2002.1053, abstract via Europe PMC |
| White cedar needle tea (Cartier 1536) | about 50 mg/100 g | SOURCED | Scurvy page |
| Raw meat and organs prevent scurvy | yes (Stefansson, a year on meat) | SOURCED | Scurvy page |
| Fresh liver for 10 mg | about 42 g/day | ESTIMATE | 10 / 23.8 x 100 |
| Rose hips for 10 mg | about 2.3 g/day | ESTIMATE | 10 / 426 x 100 |
| Norway spruce new shoots (June); older needles | 407; 183 mg/100 g **dry weight** | SOURCED | Jyske et al. 2020, Molecules 25:4187, https://pmc.ncbi.nlm.nih.gov/articles/PMC7570650 (northern Finland). Dry-weight values; a fresh-weight conversion was not found, so food tables must keep them flagged |
| Conifer shoots, early October | spruce 302; Douglas fir 275; pine 231; fir 159 mg/100 g dry weight | SOURCED | Radulescu et al., cited in Jyske 2020 (secondary). European and planted species, stand-ins for local conifers |
| Raw muscle meat (caribou, seal, walrus, beluga, ptarmigan) | about 0.5 to 4 mg/100 g | SOURCED | Fediuk 2000, McGill MSc thesis, Table 2.1, https://epub.sub.uni-hamburg.de/epub/volltexte/2015/38330/pdf/VitaminCintheInuitdiet.pdf |
| Raw fish flesh (Arctic char); cisco roe | 0.48; 7 mg/100 g | SOURCED | Same |
| Cranberries; mountain sorrel | 17 to 22 (one value 108); 9 to 95 mg/100 g | SOURCED | Same |
| Vitamin C kept after warm-air drying | about 19 to 33% | ESTIMATE | Jyske 2020: freeze-dried spruce had 4 to 7 times the vitamin C of warm-air dried; freeze-dried about 1.3 x fresh; 1.3 / 7 = 0.19, 1.3 / 4 = 0.33. The 1.3 factor may be a dry-weight artefact. Replaces the 20% ASSUMPTION, which sits at the low end |
| Vitamin C kept after ageing animal foods | about 2 to 3% | ESTIMATE | Aged narwhal mattak 0.6 vs raw 20 to 32 mg/100 g (Fediuk 2000 thesis) |
| Vitamin C kept after frying | about 15% | ESTIMATE | Chicken liver raw 17.9 vs fried 2.7 mg/100 g (USDA via https://en.wikipedia.org/wiki/Vitamin_C) |
| Vitamin C kept after boiling vegetables | about 40% | SOURCED | About 60% lost, same Vitamin C page (secondary) |
| Frozen storage loss | plant foods 10 to 20% per year at -18 C; low-level animal foods up to about 50% in 6 months | SOURCED | Fediuk 2000 thesis literature review (URL above). Ties to design 21 |
| Cold-climate daily energy, working adults | 3,000 to 3,500 kcal/day | SOURCED | Institute of Medicine 1996, "Nutritional Needs in Cold and in High-Altitude Environments", https://www.ncbi.nlm.nih.gov/books/NBK232851/ (Welch 1958; Rodahl 1958) |
| Extra walking cost in heavy cold clothing | 10 to 15% | SOURCED | Teitlebaum and Goldman 1972, in the same IOM chapter |
| Protein ceiling | about 35% of energy; about 5 g/kg body mass (about 300 g/day) | SOURCED | research/2026-10-14-sim-pass2-energy-and-meat.md B3 (Ben-Dor 2011; Sci Adv 2025 with Speth) |
| Fat floor at 2,450 kcal | about 177 g/day | ESTIMATE | pass2 B3: 65% of 2,450 / 9 |
| Fat in lean wild muscle | 0.7 to 4 g/100 g | SOURCED | pass2 B3 |
| Fat depots depleted in poor, pregnant, nursing or rutting animals | yes, no kcal | SOURCED | pass2 B3 (Sci Adv 2025) |
| Days of lean overload before illness | about 7 | ASSUMPTION | pass2 B3 suggestion, unsourced |
| Pemmican | about 5,800 to 6,400 kcal/kg | ESTIMATE | Pemmican is roughly half dried lean meat and half rendered fat by weight (pass2 B3). Per kg: fat 500 g x 9 kcal/g = 4,500 kcal. Dried lean 500 g x 4 kcal/g of protein x protein share. If dried lean were pure protein: 2,000 kcal, total 6,500 (upper bound). The 5,800 to 6,400 range matches dried lean that is about 65% to 95% protein by weight, the rest water and ash (500 x 4 x 0.65 = 1,300; 500 x 4 x 0.95 = 1,900). That protein share is ASSUMPTION; drying level varies |

## 6. Cost and performance

- Five floats per person and a few multiply-adds per day. Cheap.
- The only real cost is **trip scoring with water debt**. Precompute a "distance to nearest drinkable water" grid once per season (rivers dry in summer), then each trip costs one lookup.
- Food items need macro and micronutrient columns. Adding them now is cheap; adding them after stores and recipes are built is painful. This is the main lock-in.
- Iodine is per region, updated yearly, nearly free.

## 7. Test / yardsticks (check only, never tune)

| Check | Real-world range |
|---|---|
| Summer camps sit close to water; winter camps can sit further (snow melt) | qualitative; Hadza dry-season camps by perennial water, dispersing when rains came (Hawkes et al. 1997, https://content.csbs.utah.edu/~hawkes/Hawkes_al97HadzaTimeAllocationGrams%20CA.pdf) |
| Deaths from thirst | rare in a temperate region, except when a band is cut off from water in heat |
| Scurvy cases | should appear in late winter only in bands living on stored lean meat with no organs, berries or needle tea; vanish where those are known |
| Scurvy death toll in a cut-off group | sailors on long voyages lost 50 to 90% (Scurvy page); a land band should rarely reach this |
| Rabbit-starvation illness | late winter and early spring, lean prey, no fat store |
| Sodium | survival on very low intake should be possible (Yanomamo about 1 mmol/day) |
| Goitre | under 5% unless a band lives long-term on iodine-poor ground |

## 8. Open problems for the owner

1. **Food tables need sodium and vitamin C columns** for every wild food. Still missing: sodium in wild meat per kg; vitamin C in raw kidney, heart, brain and marrow; fresh-weight values for spruce needles (R6 gap 8).
2. **Existing code:** sim.py thirst is a day counter (`thirst += 1`, death at 2+ days) with untagged numbers (500 m, 2,000 m, 1,500 m water tiers). The litre-based deficit replaces it.
3. **Vitamin C timing conflict (not settled).** At 2.7% a day, even a 1,000 mg pool takes about 45 days to reach 300 mg, a full 2,000 mg pool about 70 days. Iowa men showed first signs at about 4 weeks. Either their pools started lower, or 300 mg is where signs are already clear rather than first showing, or "about 4 weeks" is loose. Only the Hodges 1969 and 1971 full texts can settle it. Default for now: start pools at 1,000 to 1,500 mg (ASSUMPTION), so first signs land at about 6 to 8 weeks, between Iowa (4 weeks) and Sheffield (6 to 8 months, pre-loaded). Flagged for Tyler.
4. **Fire efficiency for snow melting** is not sourced, so the 27 g per litre is a floor. Design 19 owns this.
5. **Water need in the cold** (breath loss, cold-induced urination) not yet read (Freund and Sawka chapter in the IOM 1996 cold book).
6. **Iodine in glaciated soils** is still backed only by an unsourced page.

Decided (moved out of open problems):
- Salt: a balance (intake minus sweat loss), not a hard daily limit.
- Water container (hide, gut, bark): known at start.
- Thirst death line: 15 to 25% of body water (settled by research pass 2).
- Organ eating at the kill: learned, not default (people who eat organs stay healthier; others notice).
- Body fat store replaces the free +0.5 food.
- Aged meat: edible with sickness risk, but near zero vitamin C.

### Changed in research pass 2
- Vitamin C drain: 1/30 per day (ASSUMPTION) became 2.7% per day, fixed share (SOURCED).
- Vitamin C pool: "full at about 300 mg" was wrong. Now max about 2,000 mg; scurvy signs at 300 mg or less; start 1,000 to 1,500 mg (ASSUMPTION).
- Drying keeps about 19 to 33% of vitamin C (ESTIMATE from Jyske 2020), replacing the 20% guess. Added ageing (2 to 3%), frying (about 15%), boiling (about 40%), frozen storage losses.
- Thirst death: unit settled as body water; about 9 to 15% of body mass (men), 7 to 12% (women).
- Obligatory water loss recomputed: 0.52 to 0.87 L/day (was 0.9).
- Added snow melting cost (0.42 MJ/L, at least 27 g wood/L), cold-climate energy 3,000 to 3,500 kcal/day, and new food rows (spruce shoots, raw meat, fish, roe, cranberries).
