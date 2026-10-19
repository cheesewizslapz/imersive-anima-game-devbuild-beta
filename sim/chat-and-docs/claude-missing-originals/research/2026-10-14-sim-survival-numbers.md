# Survival Numbers for a Living-World Simulation: Water, Food, Storage, Warmth, People, Disease and Labour

**Purpose.** A starting set of real-world figures for a simulation of ten bands of 30 to 50 non-player characters (NPCs) on a bare map. Each band has a survive-and-carry-on drive and Neanderthal-level know-how: fire, stone tools, spears, hides and simple shelter. This report only gathers numbers. It builds nothing.

**How to read it.**
- Every figure has a source link. "Source" means the number is stated in that page. "Arithmetic" means I worked it out from sourced numbers (the working is shown). "Estimate" means a judgement call with no direct source, and it is labelled as such.
- Where sources disagree, both are shown.
- Several pages were reached through summaries of the source (for example a Wikipedia article quoting a paper). Where the paper itself was not opened, the table says so.
- The "Sim use" column or note gives a plain-English way a per-day loop could use the number. No code is written.
- Terms used: *kcal* is a food calorie. *Ne* is "effective population size" (how many breeders a population behaves like). *PAL* is physical activity level. *R0* is how many people one sick person infects in a fully susceptible crowd. *CFR* is case fatality rate (share of people who catch it and die).

## 0. Corrections and extensions to the earlier research document

The earlier document (research/2026-10-14-civilization-tech-and-npc-identity.md) already had water at 15 L/day, medieval calories, FAO grain losses, firewood and plague history. This report does not repeat them except where it corrects or extends them.

| Earlier claim | What this research found | Verdict |
|---|---|---|
| "Cold heavy labour much higher" calories (marked estimate) | A US National Academies review of cold-weather studies says cold itself adds little to food needs. Arctic soldiers needed about 3,300 to 3,500 kcal/day, and bulky clothing adds about 10 to 15% to the cost of exercise. ([NAS, Nutritional Needs in Cold Environments](https://www.ncbi.nlm.nih.gov/books/NBK232851/)) | **Correct downward.** Use about +10 to 20% for cold, plus extra only for hard labour. The fur-trade "6 lb of meat at one supper" is a gorging meal, not a daily need. |
| "~1 acre of barley feeds 1 adult" | A model of dryland ancient wheat gives about 700 kg/ha raw, 441 kg/ha usable after seed and pest losses ([Cucuteni-Trypillia study](https://arxiv.org/pdf/1505.05121)). One adult eating 1 kg of grain a day needs 365 kg, which is about 0.8 ha, or 2 acres, on grain alone. 1 acre per adult implies about 900 kg/ha. | **Extend.** 1 acre per adult is the optimistic end. Use 0.4 to 0.8 ha (1 to 2 acres) per adult on grain alone. |
| Group splits near 100 on poor land; bands 30 to 50 | A 2017 simulation found groups of 40 to 60 can survive 400 years if marriage rules are loose, and groups under 40 fail ([White 2017](https://jasss.soc.surrey.ac.uk/20/4/9.html)). The "50/500 rule" is about genetics and is argued over (section 5.3). | **Extend.** Your 30 to 50 bands sit on the edge, so they need contact with other bands. |
| First-contact epidemic deaths about 30% | Smallpox death rates from historical records range from 8 to 10% (endemic, mostly children) to 43 to 55% (Iceland 1707 to 09, adults also susceptible) ([LSE working paper](https://researchonline.lse.ac.uk/id/eprint/130496)). The Black Death estimate is 25 to 60% of Europe ([Black Death](https://en.wikipedia.org/wiki/Black_Death)). | **Keep 30% as a middle, but widen the range.** Make it depend on age mix and care, not one fixed rate. |
| Carry 20 L per trip | Head-carrying studies disagree on whether 20% of body weight is "free" (section 1.3). | **Extend.** Cap loads at about 20 to 25% of body mass for all-day carrying. |

## 1. Water

### 1.1 How much a person needs

Drinking need and total need are different. Total need adds cooking, washing and (for a settlement) crafts and animals. Sphere's 15 L/day (already in the earlier document) is a relief-camp target for total use.

| Figure | Value | Source | Note |
|---|---|---|---|
| Absolute survival floor, adult, most conditions | about 3 L/day | White et al. 1972 and Gleick 1996, quoted in [Howard and Bartram 2003 (WHO)](https://www.arctic.gov/uploads/assets/watersan6-water-quantity.pdf) | Survival, not health |
| Hard work in extreme heat | up to about 25 L/day total (all uses) | Same, citing White et al. | Upper bound for a hot-climate worker |
| Hydration need, average conditions | woman 2.2, man 2.9, child 1.0 L/day | [Howard and Bartram 2003](https://www.arctic.gov/uploads/assets/watersan6-water-quantity.pdf), Table 2 | Authors' blend of earlier sources |
| Hydration need, manual labour in high heat | 4.5 L/day (adults and children alike) | Same | |
| Pregnancy; breastfeeding | 4.8; 5.5 L/day | Same | |
| Fluid intake in normal conditions; at 32 C; moderate activity | 1.0 to 2.4; 2.8 to 3.4; 3.7 L/day | IPCS 1994, quoted in the same paper | Three separate sources agree on roughly +1 L per hot day |
| US total water intake, adults 19 to 50 (includes water in food) | man 3.7, woman 2.7 L/day | [Dietary Reference Intake](https://en.wikipedia.org/wiki/Dietary_Reference_Intake) | These are median intakes, not strict needs |
| Minimum for drinking and food prep | 7.5 L per person per day | [Howard and Bartram 2003](https://www.arctic.gov/uploads/assets/watersan6-water-quantity.pdf) | Fits inside the 20 L basic level |
| Sweat rate, soldiers working in the desert | 0.3 to 1.2 L per hour | [US Army review](https://apps.dtic.mil/sti/tr/pdf/ADA307206.pdf) | With protective clothing 1 to 2 L/hour; hard athletic effort in heat up to 2.5 L/hour |

**Sim use.** Give each NPC a base drinking need of about 2.5 L/day, +1 L on hot days, up to 4.5 L/day for hard work in heat, and a separate household pool for cooking and washing so a band of 40 needs roughly 100 L/day for drinking and food prep (arithmetic: 40 x 2.5) and 600 to 800 L/day at the 15 to 20 L comfort level (arithmetic: 40 x 15 to 20).

### 1.2 What access does to use, and to health

| Access level | Litres per person per day | Health concern | Source |
|---|---|---|---|
| No access (more than 1 km or over 30 min) | usually under 5 | Very high | [Howard and Bartram 2003](https://www.arctic.gov/uploads/assets/watersan6-water-quantity.pdf) |
| Basic access | average unlikely above 20 | High (hygiene limited) | Same |
| Intermediate (tap in the yard) | about 50 | Low | Same |
| Optimal (taps in the home) | 100 and above | Very low | Same |

Real examples from the same paper: a standpipe within 15 minutes gave 12.3 L/person/day in Mozambique, but where collection took more than 5 hours it was 3.24 L. In Jinja, Uganda, people used about 15.8 L/day from traditional sources and 155 L/day with a house connection.

**Sim use.** Make water use fall with walking time: roughly 12 L/day at a 15-minute trip and 3 L/day at 5 hours. This is the strongest quantitative case for digging a well close to camp.

### 1.3 Time without water, and what dehydration does

| Fact | Value | Source | Confidence |
|---|---|---|---|
| Body-water loss that is mild, with thinking impaired | 1 to 2% | [Dehydration](https://en.wikipedia.org/wiki/Dehydration) | Source |
| Loss most people tolerate | 3 to 4% | Same | Source |
| Fatigue and dizziness | 5 to 8% | Same | Source |
| Severe deterioration | over 10% | Same | Source |
| Death | 15 to 25% loss of body water | Same | Source |
| "Rule of threes": days without water | 3 days (popular rule) | [Rule of threes](https://en.wikipedia.org/wiki/Rule_of_threes_(survival)) | The article calls it "not scientifically accurate". It may trace to a 1944 test that stopped at 3 to 4 days |
| Longest recorded survival without water | 18 days | Same (BBC, Beall 2020) | One extreme case |
| One reported desert survivor | 7 days in the desert, 6 without water; he was in a stage of dehydration that is 80 to 90% fatal | Same (Broyles et al. 1988) | Upper limit in heat |
| Cool, resting, in shade (below 70 F / 21 C) | about 10 days for a man starting hydrated | Adolph's desert team, as summarised by [Natural History magazine](https://nhmag.com/picks-from-the-past/181950/thirst?page=2) | Secondary summary. The table of times at higher temperatures was an image and could not be read |
| In heat | death can come within hours to a day or two, usually from heat stroke | [Rule of threes](https://en.wikipedia.org/wiki/Rule_of_threes_(survival)) | Source, imprecise |
| Heat exhaustion in a 38 C desert walk | 2% of soldiers who drank water vs 16 to 21% of those who did not | [US Army review](https://apps.dtic.mil/sti/tr/pdf/ADA307206.pdf) (Adolph) | Source |

**Sim use.** Track a "water debt" as a percent of body weight. Add about 1.5 to 2.5% of body weight a day of unreplaced loss at rest in cool weather (arithmetic: 15 to 25% death threshold spread over the roughly 10-day cool figure; estimate) and several times that in heat or hard work. Apply penalties at 2%, 5% and 10%. Death at 15 to 20%.

### 1.4 How much a person can carry, and how far

| Figure | Value | Source | Note |
|---|---|---|---|
| Load many sources call "free" for head-carrying | up to 20% of body weight with no extra energy | [Head-carrying](https://en.wikipedia.org/wiki/Head-carrying); [Cosmos](https://cosmosmagazine.com/biology/porters-plod-no-fancy-tricks) (Kikuyu and Luo women) | Often repeated |
| Test of that claim | No support for a general "free ride". Head-loading raised oxygen use about 20 to 21% at 15 to 20% of body mass | [Lloyd et al. 2010](https://eprints.leedsbeckett.ac.uk/id/eprint/326/1/LloydEurJourApplPyhsioAuthor2010.pdf) | **Sources disagree.** Individuals vary a lot; a few women got a "free ride" |
| Maximum loads reached in that test | head 39 to 42% of body mass; back 52 to 63% | Same | Short test, not all-day |
| Luo women, head loads | up to 70% of body weight | [Head-carrying](https://en.wikipedia.org/wiki/Head-carrying) | Extreme, trained |
| Porters in Nepal | pack heavier than their own weight, at 3 to 4 km/h with frequent rests | [Cosmos](https://cosmosmagazine.com/biology/porters-plod-no-fancy-tricks) | |
| Rural Ethiopian women | 2 to 3 trips a day with 20 L containers (earlier document) | [Frontiers 2024](https://www.frontiersin.org/journals/public-health/articles/10.3389/fpubh.2024.1409535/pdf) | |

**Sim use.** For all-day water hauling use 20% of body mass (about 10 to 12 L for most adults; arithmetic on 50 to 60 kg), with a burst limit around 40%. Slower and more tired in the second half of the day. The earlier document's 20 L per trip suits a strong adult and is near the burst limit.

## 2. Food

### 2.1 Calories needed, by age, sex and activity

These are modern US planning figures, rounded to the nearest 200 kcal, from the Dietary Guidelines for Americans 2010, which are based on Institute of Medicine equations ([table on K-State site](https://www.k-state.edu/fns/assets/course_3/busy_family/appendices/APPENDIX%207%20-%20Estimated%20Calorie%20Needs%20Per%20Day.pdf)). "Sedentary" means only light daily-life movement. "Moderately active" adds 1.5 to 3 miles of walking a day at 3 to 4 mph. "Active" adds more than 3 miles. A forager or farmer working all day is at or above "active", so read the right-hand column as the floor for adults in the sim.

| Age | Male: sedentary / moderate / active (kcal/day) | Female: sedentary / moderate / active (kcal/day) |
|---|---|---|
| 2 | 1,000 / 1,000 / 1,000 | 1,000 / 1,000 / 1,000 |
| 5 | 1,200 / 1,400 / 1,600 | 1,200 / 1,400 / 1,600 |
| 8 | 1,400 / 1,600 / 2,000 | 1,400 / 1,600 / 1,800 |
| 10 | 1,600 / 1,800 / 2,200 | 1,400 / 1,800 / 2,000 |
| 13 | 2,000 / 2,200 / 2,600 | 1,600 / 2,000 / 2,200 |
| 15 | 2,200 / 2,600 / 3,000 | 1,800 / 2,000 / 2,400 |
| 18 | 2,400 / 2,800 / 3,200 | 1,800 / 2,000 / 2,400 |
| 21 to 25 | 2,400 / 2,800 / 3,000 | 2,000 / 2,200 / 2,400 |
| 31 to 35 | 2,400 / 2,600 / 3,000 | 1,800 / 2,000 / 2,200 |
| 41 to 45 | 2,200 / 2,600 / 2,800 | 1,800 / 2,000 / 2,200 |
| 51 to 55 | 2,200 / 2,400 / 2,800 | 1,600 / 1,800 / 2,200 |
| 61 to 65 | 2,000 / 2,400 / 2,600 | 1,600 / 1,800 / 2,000 |
| 76 and over | 2,000 / 2,200 / 2,400 | 1,600 / 1,800 / 2,000 |

| Extra need | Value | Source |
|---|---|---|
| Breastfeeding, first six months, well-fed mother | +505 kcal/day (2.1 MJ) | [FAO/WHO/UNU energy report, section 7](https://www.fao.org/4/y5686e/y5686e0b.htm) |
| Breastfeeding, undernourished mother or poor pregnancy weight gain | +675 kcal/day (2.8 MJ) | Same |
| Breastfeeding after six months (partial) | +460 kcal/day | Same |
| Pregnancy | Extra energy is advised in the last two trimesters; the number was not retrievable | Same (gap) |
| Medieval peasant, mostly bread (earlier document) | man 2,900, woman 2,150 | Earlier document |
| Arctic soldiers, 24 h | about 3,300 to 3,500 kcal/day | [NAS cold review](https://www.ncbi.nlm.nih.gov/books/NBK232851/) (Welch 1958) |
| Inuit hunters in igloos, about 60 kg | about 3,000 kcal/day (about 3,500 kcal if 70 kg) | Same (Rodahl 1958) |
| Extra cost of bulky clothing when working | +10 to 15% on exercise cost | Same |

**Sim use.** Average an all-ages band at about 1,900 kcal per head per day (estimate: children and elders need less, 15 to 45-year-olds 2,200 to 3,000). A band of 40 then needs about 76,000 kcal/day (arithmetic), or about 27.7 million kcal a year. Add +10 to 20% in deep cold, +500 for nursing mothers, and use the "active" column for anyone doing a work task.

### 2.2 Time without food

| Fact | Value | Source | Note |
|---|---|---|---|
| Typical survival with water but no food | about 2 months | [Starvation](https://en.wikipedia.org/wiki/Starvation) | Based on one news story about a 44-day fast, so approximate |
| "Rule of threes" figure | 3 weeks | [Rule of threes](https://en.wikipedia.org/wiki/Rule_of_threes_(survival)) | Far below documented fasts; many people have fasted over 40 days |
| Longest documented fast | 382 days, medically supervised with vitamins and electrolytes | Same | Not usable for a sim with no medicine |
| Body-mass loss lean adults usually survive | up to about 18% | [Starvation](https://en.wikipedia.org/wiki/Starvation) | Heavier people may tolerate over 20% |
| Women vs men | women may last longer at the same body mass index | Same | More body fat |
| Brain fuel switch | ketones supply about 30% of the brain's energy by day 3 and 70% or more by day 4 | Same (Coffee 2004) | |
| Protein broken down in a fast | about 20 to 30 g/day to make 10 g of glucose | Same | Marked "citation needed" in the article |

All of these assume rest and shelter. Cold, hard work, illness and children are estimated to shorten the time, but no source quantified that, so treat it as an assumption.

**Sim use.** Treat "weeks" as the clock for a fed adult at rest and "days to a couple of weeks" for a hard-working or cold person (estimate). Apply penalties as a percent of body mass lost: weakness from about 10%, death near 18 to 25%. Kids, elders and nursing mothers move faster.

### 2.3 Forager gather and hunt rates

"Return rate" means kcal obtained per hour of work. Definitions differ between studies, which is why numbers range by ten times or more. Read each row's note.

| Population and food | Return rate (kcal/hour) | What it counts | Source |
|---|---|---|---|
| Ache (Paraguay), all adult men's foraging | 1,339 mean (women 1,221) | Per hour, including processing | [Hill et al. 1987](https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf) |
| Ache, peccary (collared / white-lipped) | 6,120 / 5,323 | After the animal is found, includes processing | Same |
| Ache, paca; coati; deer | 4,705; 7,547; 15,398 | Same | Same |
| Ache, nine-banded armadillo | 13,782 on the surface; 2,662 if dug from burrow | Same | Same |
| Ache, capuchin monkey | 1,370 | Same | Same |
| Ache, honey (three types) | 8,666 to 22,411 | Same | Same |
| Ache, palm fibre starch | 3,219 men; 2,246 women | Same | Same |
| Ache, fruit | 2,549 to 10,078 | Same | Same |
| Ache, bamboo larvae | 936 | Same | Same |
| Ache, palm starch (revised estimate) | 850 to 1,200 (mean 1,050) | Includes search time | [Hawkes et al. 2010](https://content.csbs.utah.edu/~hawkes/Hawkes_al10notJustprovisioningG&Hcorrec.pdf), from Gurven and Hill 2009 |
| Ache, large-game hunting (revised) | 830 | Includes search time | Same |
| Ache, what reaches the hunter's own family after sharing | hunting 67 to 91; palm starch about 300 | Estimate from sharing rates | Same |
| World sample, plant gathering | 1,443 mean (95% range 1,025 to 1,861; 105 cases) | Kelly 2013 data | [Frontiers in Nutrition 2025](https://www.frontiersin.org/journals/nutrition/articles/10.3389/fnut.2025.1585182/pdf) |
| World sample, hunting medium-sized prey | 19,227 (range 13,846 to 24,608; 25 cases) | Same | Same |
| World sample, all hunting | 14,877 (129 cases) | Gross calories, maximum | Same (Morin et al. 2021) |
| Bow or spear in rainforest | 3,342 | Same | Same |
| Bow or spear, prey over 100 kg | about 15,509 | Same | Same |
| Whole sample of hunter-gatherers, net return | about 982 (the authors mark it as mostly rainforest, part-time farmers) | Net of energy spent | Same (Kraft et al. 2021) |
| Cross-cultural: hunter-gatherers vs horticulturalists | about 729 vs 2,162 kcal/hour (difference only borderline significant, P = 0.052) | Kraft 2021 sample | [Kraft et al. 2021](https://www.gurven.anth.ucsb.edu/sites/default/files/sitefiles/papers/kraft%20et%20al.%202021.pdf) |

**Why the figures disagree (an important caution).** Hill's Ache figures (thousands of kcal/hour) count only time after a prey animal is found, while the revised Hawkes figures (about 830) include searching. The Frontiers numbers (about 15,000) are gross calories, call themselves maximum theoretical values, and mostly reflect big prey and guns in the sample. The Kraft net figures (about 700 to 1,000) subtract the energy spent and include travelling. For a sim loop that counts the whole day's foraging time, **use the 700 to 1,400 kcal/hour band as the all-in average and the thousands as the payoff of a single lucky kill**.

| Daily totals | Value | Source |
|---|---|---|
| Hunter-gatherers: energy produced per day (per person working) | about 3,061 kcal (horticulturalists 7,520) | [Kraft et al. 2021](https://www.gurven.anth.ucsb.edu/sites/default/files/sitefiles/papers/kraft%20et%20al.%202021.pdf) |
| Time on subsistence per day | hunter-gatherers about 4.5 h (range 2.6 to 7.0); horticulturalists about 4.1 h (1.8 to 8.5) | Same |
| Weekly work, Hadza | men about 50 h, women about 40 h | Same |
| Weekly work, other foragers | men about 33 h, women about 28 h | Same |
| Adult work time in forager/horticulture societies (all tasks) | about 6.5 h/day vs 8.8 h in farming and industrial societies. Critics say it leaves out firewood and food preparation | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer) (Sackett 1996) |
| Hadza meat per consumer per day | 0.7 kg | [Hawkes et al. 2010](https://content.csbs.utah.edu/~hawkes/Hawkes_al10notJustprovisioningG&Hcorrec.pdf) |
| Group of 25 people needs per day (implied) | about 2,000 to 2,100 kcal each | Arithmetic from the game table below |

**Sim use.** One day's gather for one adult: roll 3 to 5 hours at about 700 to 1,000 kcal/hour, which gives 2,100 to 5,000 kcal on a normal day. Plants about 1,000 to 1,400 kcal/hour, large game a rare payoff. Remember that one successful hunter's return is shared, so the family's own take can be only 5 to 11% of the kill (Hawkes).

### 2.4 What a kill is worth

From a table of African game weights and calories (Ledger 1968, shown in [Frontiers 2025](https://www.frontiersin.org/journals/nutrition/articles/10.3389/fnut.2025.1585182/pdf)). The "kcal per kg" column is my arithmetic. "Days" is the source's estimate of how long the animal feeds a group of 25.

| Prey | Weight (kg) | Calories (kcal) | kcal per kg (arithmetic) | Feeds 25 people for |
|---|---|---|---|---|
| Hippopotamus | 1,277 | 1,093,457 | 856 | 22 days |
| Buffalo | 753 | 525,022 | 697 | 10 days |
| Eland | 508 | 406,518 | 800 | 8 days |
| Oryx | 161 | 141,299 | 878 | 3 days |
| Topi | 104 | 57,127 | 549 | 1 day |
| Impala | 57 | 32,539 | 571 | 0.5 day |
| Thomson's gazelle | 25 | 14,741 | 590 | 0.3 day |

The Frontiers text also uses 550,000 kcal for a buffalo (versus 525,022 in its own table), so the numbers are not exact. Bison, the nearest prairie animal, weigh 400 to 1,270 kg, and one source says about 400 lb (about 181 kg) of usable meat per animal ([Bison](https://en.wikipedia.org/wiki/Bison)). That meat figure is for ground products only and is not a full carcass yield.

### 2.5 Calories in common foods

| Food | kcal per 100 g | Note | Source |
|---|---|---|---|
| Wheat grain, raw (red winter wheat) | 327 | Hulled emmer or einkorn are likely similar (estimate) | [Wheat](https://en.wikipedia.org/wiki/Wheat) |
| Acorns, raw | 387 | Must be leached of tannin: several days cold, under an hour with boiling water changes | [Acorn](https://en.wikipedia.org/wiki/Acorn) |
| Hazelnuts, raw | 628 | | [Hazelnut](https://en.wikipedia.org/wiki/Hazelnut) |
| Honey | 300 | Keeps indefinitely at 18% water or less | [Honey](https://en.wikipedia.org/wiki/Honey) |
| Beef tallow (fat) | 902 | | [Beef tallow](https://en.wikipedia.org/wiki/Beef_tallow) |
| Potato, boiled with skin | 87 | Raw value was not on the page | [Potato](https://en.wikipedia.org/wiki/Potato) |
| Pemmican | at least 451 (arithmetic) | Half tallow by weight at 902 kcal/100 g gives 451 kcal per 100 g from the fat alone, before counting the dried meat | [Pemmican](https://en.wikipedia.org/wiki/Pemmican); [Beef tallow](https://en.wikipedia.org/wiki/Beef_tallow) |
| Jerky vs fresh meat | about 3 g fresh lean meat per 1 g jerky | Fresh weight to dried weight | [Jerky](https://en.wikipedia.org/wiki/Jerky) |

**Gap.** I could not read meat, fish, tuber, berry or bone-marrow calories from a trusted table (the venison page gave no numbers). The game table above (about 550 to 880 kcal/kg whole carcass) is the best sourced meat figure.

### 2.6 Farming: seed ratios, yields and land

| Figure | Value | Source | Note |
|---|---|---|---|
| Seed share in a harvest, hulled wheats | 12% of the grain harvested is kept as seed (about 8 harvested per 1 sown, arithmetic) | [Cucuteni-Trypillia study](https://arxiv.org/pdf/1505.05121) | Study's chosen value; a general guide of about 10% or more (Hillman and Davies 1990) |
| Sowing rates, kg/ha | emmer 76 to 100; spelt 67 to 100; einkorn about 72 | Same | |
| Return per seed in early medieval Europe | 1:2.5 (9th century, parts of Europe); 1:14 (Low Countries, about 14th century, after three-field system) | [Crop yield](https://en.wikipedia.org/wiki/Crop_yield) | Minimum agronomists consider needed to sustain life: 1:3 |
| Medieval documentary range | 1:3 to 1:10, "widely quoted but minimally sourced" | [Medievalists.net, on Reynolds](https://www.medievalists.net/2011/02/mediaeval-cereal-yields-in-catalonia-and-england-an-empirical-challenge/) | Disputed |
| An English barley case | 3.75 to 3.86 per seed (Alciston, 1378) | [Crop Yields Database](https://www.bahs.org.uk/crop-yields-database/the-data/) | Auditor and later calculation differ by measure |
| Earlier document | about 4:1, 8:1 at best | Earlier document | Agrees |
| Slash-and-burn test, Butser | return fell to about 1:1 by the fourth season | [Slash and Burn Experiment](https://core.tdar.org/document/414460/slash-and-burn-experiment) | A field on cleared woodland wore out |
| Nominal yield, dryland hulled wheat | 700 kg/ha/year (plausible 700 to 1,200) | [Cucuteni-Trypillia study](https://arxiv.org/pdf/1505.05121) | |
| Usable after seed and 25% pest/other loss | 441 kg/ha/year | Same | 25% from Hall 1905; net usable share 63% |
| Other measures of old-style wheat | Romania 800 to 1,400; S. Ukraine emmer 390 to 1,140 (median 750); Near East/Africa about 500 (range 400 to 3,700); Germany 757 to 1,045; Turkey 814 to 1,391; Butser emmer about 2,080; wild stands 500 to 1,000 kg/ha | Same | **Wide range. Use 500 to 1,100 for Stone Age plots.** |
| UK cereals, medieval | about 500 kg/ha | [Crop yield](https://en.wikipedia.org/wiki/Crop_yield) | Industrial era about 2,000; modern about 8,000 |
| Germination of kept seed | falls from about 95% to about 75% after three years; mostly dead by about seven | [Butser](https://www.butser.org.uk/cerealyields.html) | |

**Calories per hectare (arithmetic).** 441 kg usable x 3.27 kcal/g = about 1.44 million kcal/ha/year. One adult at 2,400 kcal/day needs 876,000 kcal/year. So one hectare feeds about 1.6 adults at the usable rate (about 2.6 at the raw 700 kg rate). That is about 0.6 ha per adult, or 1.5 acres, with no fallow. Add fallow and it is nearer 1 ha per person (estimate). A band of 40 on pure grain needs about 19 ha (arithmetic: 40 x 1,900 x 365 = 27.7M kcal, divided by 1.44M), and nearer 30 to 40 ha once fallow is added (estimate). The sim's start has no farming, so this is the cost that makes farming a labour decision.

**Labour for a hectare of grain (hand tools).** The same study lists work rates per person-hour: digging by hand 15 m2, ard (scratch plough, two people) 260 m2, reaping 30 m2, threshing and winnowing 30 m2. My arithmetic gives per hectare:

| Task | Person-hours per hectare |
|---|---|
| Dig by hand | about 667 |
| Plough with an ard | about 38 |
| Reap | about 333 |
| Thresh and winnow | about 333 |
| **Total with hand digging** | **about 1,330** (plus sowing and weeding, which the source did not give) |
| **Total with an ard** | **about 700** |

I worked these out from the paper's rates. The paper's own per-person yearly totals look lower than this arithmetic, so the paper's Table 9 should be read directly before use. Not read in full.

**Sim use.** A hectare costs 700 to 1,400 person-hours a year and yields about 1.4 million kcal. That is about 1,000 to 2,000 kcal per hour of work, higher than the foraging average of 700 to 1,000 and consistent with Kraft's finding that horticulture pays more per hour. Weigh that against the risk of crop failure and the cost of storage.

## 3. Storage and spoilage

**The honest summary.** Reliable numbers exist for grain, honey, roots and the safe-handling time of fresh food. Numbers for dried, smoked, salted and fermented meat and fish were not found in a readable source (see Gaps). The "shelf life multiplier" column below is labelled as estimate wherever it is mine.

| Food and method | Shelf life or loss | Conditions | Source | Confidence |
|---|---|---|---|---|
| Fresh perishable food (meat, fish, cooked food) | safe limit 2 hours at room temperature, 1 hour above 32 C (90 F); bacteria grow between 4 C and 60 C (40 to 140 F) | Food-safety rule, not a spoilage time | [US Food Safety (FSIS)](https://www.fsis.usda.gov/food-safety/safe-food-handling-and-preparation/food-safety-basics/leftovers-and-food-safety) | Source |
| Fresh meat, unrefrigerated, actual days to spoil | hours in hot weather to a few days when cool | | none found | **Estimate** |
| Drying | earliest known food-preservation practice, about 12,000 BC | | [Food preservation](https://en.wikipedia.org/wiki/Food_preservation) | Source |
| Jerky | "months" without refrigeration; sealed lasts longer than loose | Exact figure not given | [Jerky](https://en.wikipedia.org/wiki/Jerky) | Source, vague |
| Drying weight loss | 3 g fresh lean meat to 1 g jerky | | [Jerky](https://en.wikipedia.org/wiki/Jerky) | Source |
| Pemmican (dried meat plus fat, 1:1) | "decades" in one Boer War-era note; varies with ingredients and storage | Rawhide bag, cooled and hardened | [Pemmican](https://en.wikipedia.org/wiki/Pemmican) | Anecdote only |
| Honey | indefinite while water is 18% or less; ferments from around 25% | Sealed, away from humid air | [Honey](https://en.wikipedia.org/wiki/Honey) | Source |
| Sauerkraut (salted, fermented cabbage) | "several months" airtight at 15 C or cooler; mild fermentation 3 to 7 days | | [Sauerkraut](https://en.wikipedia.org/wiki/Sauerkraut) | Source |
| Roots, squash in a cellar | cellar air near 0 to 2 C and 90 to 95% humidity suits many crops; summer squash about 3 months, pumpkins about 6, butternut-type squash about 8 months at room temperature | | [Root cellar](https://en.wikipedia.org/wiki/Root_cellar) | Source |
| Potatoes | cure at 10 to 16 C for skin to set; hold near 4 C; up to 10 to 12 months in modern warehouses; sprouts and sugar problems below 4 C | | [Potato](https://en.wikipedia.org/wiki/Potato) | Source (modern) |
| Buried rice (Odisha, India) | 3 to 6 months in the dry season | | [Food preservation](https://en.wikipedia.org/wiki/Food_preservation) | Source |
| Grapes in clay vessels (Afghanistan) | up to 6 months | | Same | Source |

| Grain-store losses | Value | Source | Note |
|---|---|---|---|
| Traditional store, general | around 5% a year; loose grain up to 15% to insects in 3 months; rats up to 20% a year | [FAO](https://www.fao.org/4/w1544e/W1544E05.htm) (earlier document) | West African millet and sorghum |
| Africa, maize, harvest to market | 10 to 20% lost; about 40% of that happens in storage at farm and market (arithmetic: about 4 to 8% of the harvest) | [Post-harvest losses (grains)](https://en.wikipedia.org/wiki/Post-harvest_losses_(grains)) | |
| Small-scale producers, worst common case | 40% (World Food Programme figure) | Same | No time period stated |
| Pest and other losses in the ancient-wheat model | 25% of the grain | [Cucuteni-Trypillia study](https://arxiv.org/pdf/1505.05121) (Hall 1905) | Whole-crop figure |
| Moulds, maize | 15% moisture and 15 C: keeps 1 year. At 30 C: badly damaged within 3 months | [Post-harvest losses (grains)](https://en.wikipedia.org/wiki/Post-harvest_losses_(grains)) | Heat and damp drive loss |
| Insects | grain is generally not infested below 17 C | Same | Cold stores are much safer; the earlier document guessed the same |
| Mites | 3 to 30 C and above 12% moisture | Same | |
| Rodents | house mouse, black rat and brown rat do most of the damage; no percentages given | Same | |
| Seed viability | about 95% germination falls to about 75% after 3 years; mostly dead by 7 years | [Butser](https://www.butser.org.uk/cerealyields.html) | Seed cannot be banked for long |

**Sim use.** Give each store three numbers. (1) A baseline decay, about 5% a year for dry grain in a cool, dry, raised store (source); 4 to 8% if you use the African maize split (arithmetic). (2) A hot-and-damp multiplier that can reach about 25% a year or more (sources above, estimate for the exact scaling). (3) A pest event (rats, 15 to 20% in the earlier document). Fresh meat should become unsafe in about a day or two unless cool (estimate); dried, smoked or salted foods should last months (supported only by vague sources); honey and fat-rich pemmican very long. Preservation takes labour and fuel, which is the real price, as the labour table in section 7 shows.

## 4. Warmth

### 4.1 Hypothermia and cold exposure

| Fact | Value | Source |
|---|---|---|
| Hypothermia means core temperature under | 35.0 C (95 F) | [Hypothermia](https://en.wikipedia.org/wiki/Hypothermia) |
| Mild: awake, shivering, confused | 32 to 35 C | Same |
| Moderate: drowsy, shivering stops | 28 to 32 C | Same |
| Severe: unconscious, risk of cardiac arrest, "paradoxical undressing" | 20 to 28 C | Same |
| Profound | under 20 C | Same |
| Adult in 10 C water | can die in as little as 1 hour | Same |
| Near-freezing water | death possible in 15 minutes; Titanic victims mostly dead within 15 to 30 minutes | Same |
| Freezing seas | about 20% die in 2 minutes from cold shock; about 50% in 15 to 30 minutes from cold incapacitation | Same |
| Wind chill, -20 C air | feels like -24 at 5 km/h wind and -33 at 30 km/h | [Wind chill](https://en.wikipedia.org/wiki/Wind_chill) (Environment Canada) |

**Sim use.** Track body temperature in four bands. Falling from 35 to 32 C is the warning stage where an NPC can still act; below 32 stops useful work; below 28 they need rescue. Wet clothing and wind speed up the fall. Wet plus wind plus no fire should be able to kill a healthy adult in hours, not days (the source gives hours for cold water; this extends to wet cold, estimate).

### 4.2 Insulation from clothing and shelter

One clo is the insulation a resting person needs to stay comfortable at 21 C in a still room. It equals about 0.155 m2K/W ([Clo](https://en.wikipedia.org/wiki/Clo_(unit))).

| Item | Clo | Source |
|---|---|---|
| Shorts and short-sleeve shirt | 0.36 | [Clo](https://en.wikipedia.org/wiki/Clo_(unit)) |
| Trousers and long-sleeve shirt | 0.61 | Same |
| Trousers, shirt, sweater, T-shirt | 1.01 | Same |
| Insulated coveralls over thermal underwear | 1.37 | Same |
| Light down jacket | 2.72 | Same |
| Medium down parka | 6.83 | Same |
| Heavy down parka | 11.15 | Same |
| Arctic soldiers marching at -20 C in 5 to 6 clo | felt heat stress, not cold, while moving | [NAS cold review](https://www.ncbi.nlm.nih.gov/books/NBK232851/) |

Fur and hide values were not found, so the down-parka rows are only a guide to what thick, trapped-air insulation can do.

| Shelter | Temperatures | Source |
|---|---|---|
| Igloo, outside as low as -45 C | inside -7 to +16 C from body heat alone | [Igloo](https://en.wikipedia.org/wiki/Igloo) |
| Central Inuit skin-lined igloo | lining raised inside from about 2 C to 10 to 20 C | Same |
| Large igloo | up to 5 rooms, about 20 people | Same |
| Wigwam (Mi'kmaq birch-bark) | 12 to 15 people in the largest cone type; bigger families used a longer type with two fireplaces | [Benoit First Nation](https://www.benoitfirstnation.ca/bfn_housing.html) |
| Hadza grass shelter | built in a few hours, most possessions carried on the back | [Hadza people](https://en.wikipedia.org/wiki/Hadza_people) |

### 4.3 Fire and firewood

| Figure | Value | Source | Note |
|---|---|---|---|
| Cord (stacked wood) | 128 cubic feet (3.62 m3) | [Cord](https://en.wikipedia.org/wiki/Cord_(unit)) | A face cord is a third |
| Energy in a cord of seasoned red oak | about 22.1 million BTU (23.3 GJ), equal to about 159 US gallons of fuel oil | Same | |
| Weight of a cord | about 1.4 tonnes (earlier document) | Not re-checked here | Green wood is heavier than dry |
| Modern, tight 1,500 sq ft home, northern New England, per winter | 4 to 5 cords (about 2 to 2.5 if wood gives half the heat) | [Farmers' Almanac](https://www.farmersalmanac.com/?p=441869) summarising UNH extension | |
| Great Lakes / Upper Midwest (Iowa) | 3 to 7 cords per year | Same (Iowa State) | |
| Mountain West, medium modern home fully on wood | 2 to 4 cords | Same (Montana State) | More for drafty or large homes |
| Very cold regions | no figure; start at the top of the regional range | Same | |
| Colonial New England household, open fires | 30 to 40 cords a year, a local-history writer's estimate with no source | [Exeter Historical Society](https://www.exeterhistory.org/historically-speaking/2022/1/13/wood-fire-days) | **Weak source.** Compare 6 to 12 cords in the earlier document (mild England) |
| One colonial case | 4 cords a year supplied to a son, cut, split and hauled | Same (1798) | |
| Cost of keeping a fire going, as body energy | "high hundreds" of kcal per hour of the tender's time | [Frontiers 2025](https://www.frontiersin.org/journals/nutrition/articles/10.3389/fnut.2025.1585182/pdf) (Henry 2017) | Means fire-tending is a real food cost |
| Gain from cooking | meat about 1,200 kcal/hour of foraging value; plants "a few hundred" | Same | Cooking pays back the fuel |

**Spread, and the arithmetic.** Per day over a season of about 180 to 200 days, 3 to 7 cords a year is 0.015 to 0.04 cord/day for an efficient modern house; 30 to 40 cords is 0.15 to 0.2 cord/day for a leaky open-fire house (arithmetic with a 200-day season; the two differ by about ten times). The earlier document's gathering rate of about 250 kg of fallen wood per day is about 0.18 cord/day (arithmetic with 1.4 t/cord). So **one person-day of gathering feeds one open-fire household for one day, but a tight stove house for about five to ten days.**

**Sim use.** Treat shelter quality as the multiplier on firewood, the biggest lever in the whole warmth loop. A sensible sim range per household is 0.02 cord/day (well-sealed, with a stove) up to 0.2 cord/day (open fire, drafty). That is about 4 to 40 cords for a 200-day winter (arithmetic), and a hunter-gatherer band moving to follow game can leave the wood bill behind. No source gave wood use for a skin tent or lodge heated by one fire, so this is the largest gap in this section.

## 5. Population

### 5.1 Survival by age

Two survival tables for foragers, both from one summary of Gurven and Kaplan's 2007 study of 21 small-scale societies ([Do the Math, UCSD](https://dothemath.ucsd.edu/?p=9492)). The paper's abstract is at [HRAF](https://hraf.yale.edu/ehc/documents/1294) and says about seven decades seems to be the natural lifespan. The !Kung column is measured. **The "prehistoric" column is the blog author's own reconstruction from the paper's plot, not measured data, and the author says not to take it literally.**

| Measure | !Kung (measured) | Prehistoric (author's reconstruction) |
|---|---|---|
| Survive to age 1 | 79% | 89% |
| Survive to age 5 | 66% | 70% |
| Survive to age 15 | 59% | 56% |
| Survive to age 65 | 19% | 0.4% |
| Life expectancy at birth | 29 years | 20 years |
| Life expectancy at 15 | 55 years | 34 years |
| Most common age at death, for those past childhood | 66 | 32 |
| Safest age (lowest yearly death risk) | age 10, 98.9% survive the year | age 11, 98.0% |

**Per-year death risks worked out from the !Kung column (arithmetic).**

| Age span | Chance of dying in the span | About per year | About per day (for a loop) |
|---|---|---|---|
| Birth to 1 | 21% | 21% | about 0.07% |
| Age 1 to 5 | 16.5% (66/79 survive) | about 4.4% | about 0.012% |
| Age 5 to 15 | 10.6% (59/66 survive) | about 1.1% | about 0.003% |
| Age 15 to 65 | 68% (19/59 survive) | about 2.2% average, rising with age | about 0.006% average |

**Other sources on the same question (they disagree on the low end).**

| Figure | Value | Source |
|---|---|---|
| Hunter-gatherer share reaching age 15 | about 57%; of those, 64% reach 45 | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer) |
| Hunter-gatherer life expectancy at birth | 21 to 37 years (another page: Paleolithic 22 to 33, modern foragers about 33) | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer); [Life expectancy](https://en.wikipedia.org/wiki/Life_expectancy) |
| Causes of forager deaths | about 70% disease, 20% violence or accidents, 10% degenerative | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer) |
| Infant mortality, hunter-gatherer average | 26.8%; about 49% die before puberty | [Our World in Data](https://ourworldindata.org/child-mortality-in-the-past) (Volk and Atkinson 2013) |
| Survival to 15 across 22 societies | foragers 0.45 to 0.60 (mean about 0.54); farming and mixed groups 0.48 to 0.76 (mean about 0.64); some mixed groups as low as 0.33 | [Walker et al. 2006](https://www.unm.edu/%7Erobwal/growth.pdf), means worked out by the summarising tool |
| Hadza | infant mortality 21%; life expectancy at birth about 33; at age 20 about 39 more years | [Hadza people](https://en.wikipedia.org/wiki/Hadza_people) |
| Indian Knoll, Kentucky (about 2500 BCE, skeletons) | 30% die in year one, 56% before puberty | [Our World in Data](https://ourworldindata.org/child-mortality-in-the-past) |
| Sweden 1750 to 1780 | about 40% die before 15 | Same |
| France 1600 to 1850 | 40 to 50% die in childhood | Same |
| Bavarian village study | 5.6 children per married woman, about 2.8 die before 15 | Same (Knodel 1970) |
| Late medieval English nobility | about one-third of infants die in year one | [Life expectancy](https://en.wikipedia.org/wiki/Life_expectancy) |
| Roman Empire | 55 to 65% survive to 5; those who do live another 40 to 45 years | Same |
| Early modern Britain, life expectancy at 15 | about 33 more years (15th to 16th century) rising to about 42 (18th century) | Same |
| London, share of births dead before age 5 | 74.5% (1730 to 49) to 31.8% (1810 to 29); the source says it overstates | Same (earlier document had 75% to 32%) |

**Sim use.** A good default: about 20 to 25% of babies die in year one, half of all children die before 15 (range 35 to 55%), and life expectancy at birth is about 25 to 35 years but a person who reaches 15 can expect another 30 to 45. The long tail matters: a few reach their sixties and seventies, which gives a band its elders.

### 5.2 Births and spacing

| Figure | Value | Source |
|---|---|---|
| Median gap between births, !Kung | 3.7 years (44 months) | [Birth spacing](https://en.wikipedia.org/wiki/Birth_spacing) |
| Median gap, Gainj (New Guinea) | 3.6 years (43 months) | Same |
| Average across countries today (all women) | 2.7 years (32.1 months) | Same |
| Age at first birth, foragers | 18.5 to 20.5 (mean about 19). Farming and mixed groups 16.2 to 25.7 (mean about 19) | [Walker et al. 2006](https://www.unm.edu/%7Erobwal/growth.pdf) |
| Breastfeeding delays the next birth | yes, but the page gives no numbers | [Birth spacing](https://en.wikipedia.org/wiki/Birth_spacing) |
| Hutterites (well-fed, no birth control), children per woman | 10.57 (1940), 9.83 (1950), 7.22 (1970) | [Hutterites](https://en.wikipedia.org/wiki/Hutterites) |
| Hutterite growth, Canada 2016 to 2021 | about 2% a year | Same |
| Simulated forager population (White 2017) | total fertility 3.4 to 4.5 births per woman, infant mortality 17 to 20%, gap between births 5.9 to 6.1 years | [White 2017](https://jasss.soc.surrey.ac.uk/20/4/9.html), model output not measurement |
| Model inputs in the same study | fertility peaks at ages 21 to 40, marriage eligible from 15, maximum age 86, post-partum pause up to 72 weeks, weaning at 3 | Same |
| Farming vs foraging birth rate | birth rates rose abruptly with settlement and more food; mortality later rose with animals, crowding and water disease | [Neolithic demographic transition](https://en.wikipedia.org/wiki/Neolithic_demographic_transition) (no numbers) |

**Gap.** A measured total fertility rate for foragers was not read directly. Birth gaps of 3.6 to 3.7 years over a fertile span of about 25 years (age 19 to 44) allow at most 6 to 7 births per woman (arithmetic). The White model produces only 3.4 to 4.5 births because it assumes gaps of nearly 6 years. **The two differ by about 50%; the true forager figure sits somewhere between them (estimate).** With 55 to 60% surviving to 15, the surviving children per woman would be about 2 (model) to 4 (maximum gaps), with the low end only just replacing the population, which shows why forager growth is slow.

**Sim use.** A woman can conceive again about 3.5 years after the last birth while breastfeeding. A band of 40 with about 8 women of child-bearing age will see roughly 2 births a year (arithmetic: 8 / 3.7), of which 0.4 to 0.5 die in year one. That is a slow growth rate (under 2%), so one bad winter can erase years of growth.

### 5.3 The "50/500" rule and its critics

| Claim | Number | Source |
|---|---|---|
| Original rule: effective population at least 50 to avoid inbreeding damage and at least 500 to keep long-term adaptability | Ne 50 and Ne 500, from Franklin and Soule, 1980 | [Conservation Bytes](https://conservationbytes.com/2014/01/28/were-sorry-but-50500-is-still-too-few/) |
| Revision | Ne 100 and Ne 1,000 | Same (Frankham et al. 2014) |
| Counting heads instead of breeders | Ne is usually only 0.1 to 0.2 of the head count. So Ne 50 means 250 to 500 people, Ne 500 means 2,500 to 5,000 people | Same |
| Revised rule in head count | 500 to 1,000 (inbreeding) and 5,000 to 10,000 (adaptability) | Same |
| The rule does not hold across many species | Frankham et al. 2014 | [Minimum viable population](https://en.wikipedia.org/wiki/Minimum_viable_population) |
| Median minimum viable population, vertebrates | 4,169 (range 3,577 to 5,129) | Same (Traill et al. 2007) |
| The rule was written for wildlife, not people | No human estimate on that page | Same |
| A people-only model (White 2017) | a group of about 150 is nearly safe from chance extinction (9 extinctions in 67,614 runs above 150); minimum viable sizes 40 to 140 depending on marriage rules; 40 to 60 can survive with only a basic incest taboo; under 40 failed; strict marriage divisions raise the minimum 2.25 to 3.25 times | [White 2017](https://jasss.soc.surrey.ac.uk/20/4/9.html) |
| Why the human "500" is shaky | the number is linked to Birdsell and Wobst but was never meant as a hard minimum; real hunter-gatherer systems exist well below 500 | [Andy White's blog](https://www.andywhiteanthropology.com/blog/how-few-hunter-gatherers-is-too-few-spoiler-alert-its-probably-a-lot-less-than-500) |
| What the people-only model leaves out | space, distance between camps and information flow; which would raise the number, though the author doubts it would double or triple it | Same |

**Where the sources disagree.** The wildlife genetics view says hundreds to thousands of people are needed over the long run. The people-only model says 150 is enough for 400 years if bands can marry each other freely. The difference is that people move between camps and share mates, so a "population" is a web of linked bands rather than one isolated band.

**Sim use.** Ten bands of 30 to 50 add up to 300 to 500 people, which is above the people-only model's 150 and inside the old Ne 50 range. But a single band of 30 to 50 is at the edge (White: under 40 failed, 40 to 60 survives only with loose marriage rules), so each band should have partners in neighbouring bands. If bands are cut off from each other, expect slow inbreeding trouble and random extinctions of small bands.

### 5.4 Band, village and split sizes

| Group | Size | Source |
|---|---|---|
| Hunter-gatherer band (Dunbar's small category) | 30 to 50 | [Dunbar's number](https://en.wikipedia.org/wiki/Dunbar%27s_number) |
| Larger cultural lineage group | 100 to 200 | Same |
| Tribe | 500 to 2,500 | Same |
| Dunbar's replication check | estimates of 69 to 109 and 16 to 42, with ranges so wide (for example 4 to 520) that no single figure is meaningful | Same |
| Large survey of personal networks | mean about 290 (median 231), roughly double Dunbar's 150 | Same (Bernard and Killworth) |
| Early Paleo-Indian bands | 25 to 50, an extended family | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer) |
| Hadza camp | usually 20 to 30; over 100 in berry season; camps split to settle conflicts | [Hadza people](https://en.wikipedia.org/wiki/Hadza_people) |
| Hutterite colony today | 10 to 20 families (60 to 250 people); historically 75 to 150 | [Hutterites](https://en.wikipedia.org/wiki/Hutterites) |
| Hutterite split | when numbers near the upper limit; two roughly equal halves; costs about C$20 million (2008) because land and buildings are needed | Same |
| Group splits (earlier document) | about 100; mostly from quarrels, then scarce resources | Earlier document |
| Home range per band | !Kung about 10,000 ha (100 km2); an English township about 900 ha (9 km2) | [Hunter-gatherer](https://en.wikipedia.org/wiki/Hunter-gatherer) |
| Highest recorded forager density (Chumash) | about 21.6 people per square mile | Same |

**Age structure.** The only measured number found: among !Kung, about 1 infant (age 0 to 1) per 32.8 people, about 3% of the population ([Do the Math, UCSD](https://dothemath.ucsd.edu/?p=9492)). A full age pyramid was not found in a readable source. **Estimate** for a stable forager population: about 40% under 15, about 45% aged 15 to 44, and 15% or fewer aged 45 and older, with elders over 60 under about 8%. These shares are my estimate from the survival table above and general stable-population reasoning, not sourced.

**Sim use.** For a band of 40 expect about 16 children, 18 adults of 15 to 44, and 6 aged 45 and up (all estimates). Only 2 to 3 are over 60.

## 6. Disease

### 6.1 How easily diseases spread

| Disease | R0 (people each case infects in a fully susceptible group) | Share needing immunity to stop spread | Source |
|---|---|---|---|
| Measles | 12 to 18 | 92 to 94% | [Basic reproduction number](https://en.wikipedia.org/wiki/Basic_reproduction_number) |
| Chickenpox; mumps | 10 to 12 | 90 to 92% | Same |
| Whooping cough | 12 to 17 | 92 to 94% | Same |
| Norovirus | about 7 (2 to 14) | about 86% | Same |
| Polio | 5 to 7 | 80 to 86% | Same |
| Smallpox | 3.5 to 6.0 | 71 to 83% | Same |
| Diphtheria | about 2.6 (1.7 to 4.3) | about 62% | Same |
| Common cold | 2 to 3 | 50 to 67% | Same |
| Seasonal flu | about 1.3 (1.2 to 1.4) | about 23% | Same |
| Tuberculosis | 0.57 to 10 | 0 to 90% | Same |

Plague and cholera are not in that table. Cholera passes through contaminated water and food, not directly between people ([Cholera](https://en.wikipedia.org/wiki/Cholera)).

**Sim use.** In a band of 40 where everyone shares a fire, any disease with R0 above about 2 is expected to reach most people within a few weeks. Measles-like diseases will sweep a naive band in days. Disease that confers lasting immunity needs a pool of new babies to survive, which is why such diseases die out in small isolated bands (a standard result; a quantitative threshold was not found in a source I could read).

### 6.2 How deadly

| Disease and setting | Death rate among the sick | Source | Note |
|---|---|---|---|
| Cholera, untreated | about 50 to 60% | [Cholera](https://en.wikipedia.org/wiki/Cholera) | Under 1% with prompt fluids; 10 to 20 L of diarrhoea a day, so death by dehydration can come in hours |
| Cholera infectious dose | about 100 million bacteria in a healthy adult; less if stomach acid is low | Same | Children 2 to 4 are most at risk |
| Bubonic plague, untreated | about 80% die within 8 days | [Black Death](https://en.wikipedia.org/wiki/Black_Death) | Pneumonic 90 to 95%; septicaemic near 100% |
| Smallpox, endemic (Sweden, 18th century) | 8 to 10% | [LSE working paper](https://researchonline.lse.ac.uk/id/eprint/130496) | Mostly children |
| Smallpox, epidemic where adults also susceptible (Iceland 1707 to 09) | 43 to 55% | Same | The authors call the older "20 to 30%" figure implausible as an inherent rate and blame social disruption (no one to nurse the sick) |

| Historical outbreak | Population lost | Source | Note |
|---|---|---|---|
| Black Death, Europe | 25 to 60% overall. Benedictow about 60%; papal agents about 31%; Daileader 45 to 50% over four years | [Black Death](https://en.wikipedia.org/wiki/Black_Death) | **Sources disagree.** Regions ran from under 15% (Bohemia) to about 75 to 80% (Mediterranean, Daileader) |
| Black Death, Florence | up to 80% in four months (tax records) | Same | A city |
| Black Death recovery | Europe's 14th-century population was not regained until the 16th century | Same | |
| Eyam, England 1665 to 66 (self-isolated village) | 260 to 273 of about 350, or 74 to 78%; an alternative estimate of 800 people gives about 46% | [Eyam](https://en.wikipedia.org/wiki/Eyam) | Sealing the village protected neighbours but cost the village |
| Venice plague 1630 | about one-third | Earlier document | |
| Famines (shares of population lost) | Karamoja 1980: 21% (60% of infants); Ethiopia 1888 to 92: about one-third; Bengal 1770: about one-third; Finland 1696: one-third; Persia 1870 to 72: 20 to 25%; Iceland after 1783: about one-fifth; Scotland 1690s: at least 15%; Czech lands 1770: about 10% | [Famine](https://en.wikipedia.org/wiki/Famine) | Famine and epidemic usually arrive together; the page gives no split |

Virgin-soil outbreaks (a first meeting between a population and a disease) are partly explained by missing immunity, but several historians argue that disruption, enslavement and exploitation did as much damage as missing immunity ([Virgin-soil epidemic](https://en.wikipedia.org/wiki/Virgin-soil_epidemic)).

### 6.3 What drives illness: crowding, water, hunger, and what helps

| Driver or fix | Effect | Source |
|---|---|---|
| Handwashing with soap | about 48% less diarrhoea (most consistent estimate) | [Cairncross et al. 2010](https://web-archive.lshtm.ac.uk/www.shareresearch.org/file/2806/Cairncross%20et%20al,%202010%20-%20WASH%20for%20the%20Prevention%20of%20Diarrhoea.pdf) |
| Safe disposal of waste (sanitation) | about 36% less; weak evidence, long-standing consensus | Same |
| Improved water supply within a 30-minute round trip | about 17% less | Same |
| Treating water at home | 43 to 44% in unblinded trials, but only about 7% in the four blinded trials, so the authors suspect bias | Same |
| Cholera spread | one sick person can raise the bacteria in the environment about a million-fold; cloth filters cut cholera nearly in half in rural Bangladesh | [Cholera](https://en.wikipedia.org/wiki/Cholera) |
| Hunger and infection feed each other | malnutrition weakens every part of the immune system; infections (diarrhoea, pneumonia, malaria, measles) raise nutrient needs and cause losses | [Malnutrition](https://en.wikipedia.org/wiki/Malnutrition) |
| Child deaths tied to undernutrition | about 45% of child deaths in 2021 (WHO estimate); half of all child deaths involve malnutrition | Same |
| Crowding | "urbanisation and overcrowding, for example refugee camps" raise outbreak likelihood; no thresholds given | [Epidemic](https://en.wikipedia.org/wiki/Epidemic) |
| Quarantine (historical) | isolate sick brigades (1782), 30 days (1377), 40 days (1448); Venice still lost a third in 1630 | Earlier document |
| Distance from the sick, airing clothes | protective against smallpox, which clings to cloth (earlier document) | Earlier document |
| Cold-season hygiene | disease rises where hot water is lacking (Nepal) | [Howard and Bartram 2003](https://www.arctic.gov/uploads/assets/watersan6-water-quantity.pdf) |

**Gap.** A source with a clear measure of death-rate increase from crowding, or from malnutrition on a specific infection (a relative risk), was not found. The relative size of the effects above (handwashing 48%, sanitation 36%, water supply 17%) is the best sourced set.

**Sim use.** Make each of three levers cut diarrhoea-type illness by the percentages above. A sick person's water and food needs rise (cholera loses 10 to 20 L/day, so water becomes the first medicine). Tie the chance of a new infection to (a) contact in the camp, (b) how many people share one water source, (c) average hunger. Use R0 from 6.1 to set how fast it travels, and the death rates in 6.2 to set the damage, scaled by age and by how many healthy people are left to feed and nurse the sick (the Iceland versus Sweden gap shows nursing alone can swing the death rate several times).

## 7. Labour: person-hours for big jobs

Hours are person-hours (one person working one hour) unless stated. "Arithmetic" rows multiply a reported crew, hours and days. Where a source gave only days and crew, I assumed 8-hour days and say so.

| Job | What was reported | Person-hours | Source | Confidence |
|---|---|---|---|---|
| Birch-bark wigwam, Mi'kmaq cone type | about 2 hours to assemble the frame and bark covers | about 2 per helper (crew size not given) | [Benoit First Nation](https://www.benoitfirstnation.ca/bfn_housing.html) | Source. Does **not** include gathering poles and bark |
| Mongolian-type yurt | 30 minutes to 3 hours to set up or take down | crew not given | [Yurt](https://en.wikipedia.org/wiki/Yurt) | Source |
| Hadza grass shelter | a few hours | not stated | [Hadza people](https://en.wikipedia.org/wiki/Hadza_people) | Source |
| Log cabin, 16 to 20 ft by 10 to 16 ft, logs already cut | crew of 4 or more raised it in about 4 days (earlier document) | about 128 (arithmetic: 4 x 4 days x 8 h) | Lowell Public Library, in earlier document | One account |
| Timber-framed Neolithic house frame, Butser | about 1 day to build one complete truss frame; a 500 kg A-frame raised in 10 minutes; crew and total hours not given | not stated | [Wessex Archaeology](https://www.wessexarch.co.uk/news/building-butsers-neolithic-house) | Partial |
| Boring a 2.5 cm hole through 13 cm green timber with a bone tool | about 1.5 hours | 1.5 | [The Past](https://the-past.com/feature/reimagining-the-past-experiments-in-construction-at-butser-ancient-farm/) | Source |
| Cloth, warp-weighted loom, whole cloth | team of 6 spinners and a weaver: 500 to 600; one person alone: about 1,000; spinning about 4.8 m of thread per hour | 500 to 1,000 | [EXARC Journal](https://exarc.net/sites/default/files/2026-02/Weaving%20Production%20in%20Butser%20Ancient%20Farm%20Roundhouses%20in%20the%20South%20of%20England%20_%20The%20EXARC%20Journal.pdf), in earlier document | Source |
| Grinding one flint axe smooth | around 60 hours | 60 | [The Past, "Testing times"](https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology) | General statement, no named experiment |
| Grinding a greenstone or microdiorite axe | about half of flint, so about 30 hours (the article's comparison; the 30 is my inference) | about 30 | Same | Inference |
| Grinding one basalt adze | 8 hours | 8 | [Pennsylvania Historical and Museum Commission](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/) | Source |
| Felling a 20 cm willow with a replica stone axe | 30 to 60 minutes | 0.5 to 1 | [Palafittes (French heritage site)](https://archeologie.culture.gouv.fr/palafittes/en/felling-trees) | Source |
| Felling a 20 cm ash with a replica stone axe | 1 to 1.5 hours | 1 to 1.5 | Same | Source |
| Felling a 4.6 cm oak sapling with stone | best case 1.3 minutes (107 strokes); least experienced up to 515 strokes; stone needs about 75 more strokes on average than steel | well under 0.1 | [Forests 2023](https://www.mdpi.com/1999-4907/14/2/202) | Source; small trees only |
| Felling with steel vs stone | steel took a few strokes; bronze about as good as steel | n/a | Same; [Penn Museum](https://www.penn.museum/sites/expedition/a-tree-falls-in-philadelphia/) | Source |
| Clearing a field of forest | **not found.** The Danish Draved experiments were located but their numbers were not readable | n/a | none | Gap |
| Dugout canoe, 20 ft white pine log, fire and adzes | at least 3 people, 6 to 8 hours a day, over 17 days | 306 to 408 (arithmetic), plus about 40 for grinding the 5 adzes | [Pennsylvania Historical and Museum Commission](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/) | "At least 3" so a minimum; excludes felling |
| Dugout canoe, 16 ft white pine log | 9 students and 1 instructor, 3 weeks | not stated; if 10 people worked 3 hours a day over 15 working days, about 450 (estimate) | [North Country Now](https://www.northcountrynow.com/stories/archaeology-students-in-potsdam-hone-16-foot-canoe-from-pine-log,57799) | Estimate |
| Birch-bark canoe | 2 people about 2 weeks (earlier document) | about 220 (arithmetic assuming 8 h x 14 days x 2) | [Métis Museum](https://www.metismuseum.ca/media/document.php/00728.M%C3%A9tis%20Transportation%202.pdf), in earlier document | Estimate for hours |
| Hand-dug well | maximum about 1 m per day at best, "difficult to achieve consistently, especially at greater depths"; diameter 1 to 2 m (usually 1.2 to 1.5); a worker below, others hauling buckets, 3 to 5 workers to lift a person | 8 to 13 m deep (Cyprus, earlier document) means at least 8 to 13 days of digging by a crew of about 3 to 5 (arithmetic: 24 to 65 person-days) | [FAO well manual](https://www.fao.org/3/x5567e/x5567e06.htm) | Crew size is my estimate |
| One bloomery iron smelt (crew of about 4) | 48 kg charcoal + 43.9 kg ore gives 12.3 kg bloom (8.8 kg after compacting) in about 7 hours | about 28 (arithmetic: 4 people x 7 h) | [Wareham Forge, experiment 50](https://warehamforge.ca/ironsmelting/smelt/smelt12.html) | Source. Crew size is from the earlier document |
| Same, other runs | 49 kg charcoal + 31.8 kg ore gives 11.1 kg in about 5.5 h; 50 kg maple charcoal + 24 kg ore gives 7.1 kg in about 6 h | | Same | Source |
| Charcoal per kg of bloom | about 4 kg (experiment 50, uncompacted) to 7 kg (experiment 52) of charcoal per kg of bloom | | Arithmetic from the three runs | Arithmetic |
| Wood to make that charcoal | about 30 kg charcoal from 100 kg hardwood, so about 13 to 23 kg of wood per kg of iron bloom | | [Charcoal pile](https://en.wikipedia.org/wiki/Charcoal_pile) with the row above | Arithmetic |
| Burning a charcoal pile | days to weeks of attendance by a burner; cools at least 12 hours; no hour counts | not stated | [Charcoal pile](https://en.wikipedia.org/wiki/Charcoal_pile) | Gap |
| Forging a finished tool from a bloom (axe, knife) | **not found** | n/a | none | Gap |
| Gathering firewood (earlier document) | about 250 kg a day carrying 20 to 25 kg per trip | 8 (a day) | Earlier document ([Thunder Said Energy](https://thundersaidenergy.com/downloads/energy-history-how-much-wood-can-be-cut-in-a-day/)) | Source |
| Felling and splitting with a steel axe (earlier document) | about 2 cords a day for a professional cutter | 8 | [Pyramid](https://www.sjgames.com/pyramid/sample.html?id=5655), in earlier document | Estimate, game-design source |

**Sim use.** Treat these as costs in person-hours that must be paid before a building or tool exists. Examples for a bare-hands start: a wigwam-style shelter costs a few hours of labour plus gathering time for poles and bark (not measured); a flint or stone axe costs 30 to 60 hours of grinding (and a steel or bronze one changes felling from tens of minutes to seconds per small tree); a dugout canoe is about 350 to 450 person-hours; a well is dozens of person-days; one bloomery smelt gives about 7 to 12 kg of iron for 28 person-hours of smelting plus 50 kg of charcoal (about 170 kg of wood, arithmetic); a cloth is 500 to 1,000 hours. A band of 40 has perhaps 15 to 20 working adults (estimate) with 4 to 6 hours of productive labour each after food, water and fire chores, so about 60 to 120 free person-hours a day. A canoe therefore eats the whole band's spare time for 3 to 7 days.

## 8. Quick-reference starting values (all rows point back to a section)

| Quantity | Starting value | Section | Status |
|---|---|---|---|
| Drinking need per person per day | 2.5 L; +1 L hot; up to 4.5 L hard work in heat | 1.1 | Source |
| Total water use, comfort level | 15 to 20 L per person per day | 1.2 | Source |
| Water by walking time to source | about 12 L/day at 15 min; about 3 L/day at 5 hours | 1.2 | Source |
| Time without water | about 3 days typical; 10 days cool and still; hours to 1 or 2 days in heat | 1.3 | Source/estimate |
| Safe carry load, all day | about 20% of body mass; burst up to about 40% | 1.4 | Sources disagree |
| Calories per day, all-ages band average | about 1,900 per head (range 1,000 to 3,200 by age) | 2.1 | Estimate from source tables |
| Extra calories | nursing +505; cold +10 to 20%; hard labour use "active" column | 2.1 | Source/estimate |
| Time without food | weeks at rest (about 2 months typical); death near 18 to 25% body mass lost | 2.2 | Source |
| Forager return, all-in average | 700 to 1,400 kcal/hour | 2.3 | Source (range) |
| Forager subsistence time | about 4.5 hours/day (2.6 to 7.0) | 2.3 | Source |
| One large kill | 550 to 880 kcal per kg of carcass; a 750 kg buffalo feeds 25 people for 10 days | 2.4 | Source |
| Wheat, kcal | about 327 per 100 g | 2.5 | Source |
| Grain yield | 500 to 1,100 kg/ha; 700 nominal; 441 usable; about 8:1 seed return in the model and 3 to 4:1 medieval | 2.6 | Source |
| Land per adult on grain | 0.4 to 0.8 ha (1 to 2 acres), more with fallow | 2.6 | Arithmetic |
| Farm labour per hectare | about 700 (ard) to 1,300 (hand) person-hours, excluding sowing and weeding | 2.6 | Arithmetic |
| Grain store loss | about 5% a year baseline; up to 25% or more when hot, damp or pests | 3 | Source/estimate |
| Fresh meat | unsafe after about 1 to 2 days unless cool | 3 | Estimate |
| Hypothermia | under 35 C core; useless below 32; rescue below 28 | 4.1 | Source |
| Firewood per household | 0.02 (tight stove house) to 0.2 cord/day (open fire, drafty) | 4.3 | Arithmetic, wide |
| Babies dying in year one | 20 to 25% | 5.1 | Source |
| Reaching age 15 | about 55 to 60% (range 45 to 76% across societies) | 5.1 | Source |
| Birth gap | about 3.6 to 3.7 years | 5.2 | Source |
| Viable group | about 150 safe; 40 to 60 marginal; under 40 failed in the model | 5.3 | Source (one model) |
| Band size | 20 to 50; camps up to 100+ in seasonal bursts | 5.4 | Source |
| Epidemic spread | R0 12 to 18 measles; 3.5 to 6 smallpox; about 1.3 flu | 6.1 | Source |
| Sickness deaths | cholera 50 to 60% untreated; smallpox 8 to 55% by population; bubonic plague about 80% untreated | 6.2 | Source |
| Hygiene benefit | soap 48%; waste disposal 36%; closer water 17% | 6.3 | Source |
| Labour | stone axe grind 30 to 60 h; dugout canoe 350 to 450 h; cloth 500 to 1,000 h; well 24 to 65 person-days | 7 | Source/arithmetic |

## Gaps: what I could not confirm

1. **Clearing forest for a field.** The Danish Draved experiments (Iversen) were identified but their hours and areas could not be read. Only felling times for individual trees were found.
2. **Forging a finished tool.** No hours for turning a bloom into an axe or blade. Only smelting runs were found.
3. **Roundhouse, longhouse and pit-house person-days.** Wigwam (2 hours) and yurt (0.5 to 3 hours) assembly times were found, but not the hours to gather poles, hides and bark.
4. **Fresh meat and fish spoilage in days; shelf life of smoked, salted and fermented meat and fish.** Safe-handling rules and plant foods were found, but no readable source gave days or months for these. The "months" figures are vague, and the multipliers are my estimate.
5. **Firewood for a tent, lodge or hide shelter in a cold climate.** All numbers come from houses. A journal paper on a winter-survival experiment in northern forests (Arctic, Antarctic, and Alpine Research, 2013) was blocked by a bot check, so it could not be read.
6. **Fur and hide insulation (clo).** Only modern clothing and down parkas were found.
7. **Pregnancy calorie add-on.** The FAO chapter was found only for lactation.
8. **A measured total fertility rate for foragers and a full age pyramid.** Only birth gaps, survival tables, the !Kung infant ratio and a model were found. The age shares in 5.4 are my estimate.
9. **The Adolph desert survival-time table by temperature.** The summarised page showed only the cool-weather figure (10 days under 70 F).
10. **Wild food calories by item** (tubers, berries, fish, marrow, small game). Only a few foods were found; the game table is the best sourced meat figure.
11. **Measurable effect of crowding or malnutrition on infectious death rates**, and the minimum community size an infection needs to persist. Only qualitative statements and the handwashing/sanitation percentages were found.
12. **Well digging person-days.** Only a maximum rate of 1 m/day and a worker description; the crew size and total days are my estimate.
13. **Forager hour-by-hour firewood and water collection time** (the 6.5 h/day work figure is criticised for leaving these out).
14. **Reading depth.** Several numbers (Gurven and Kaplan survival tables, Walker et al. means, Kelly's return rates) reached me through a summary or a later citing paper, not the original text. They are marked in the tables.

## Notes for the main session

- All figures are paraphrased and linked. No page text was copied.
- Pages that could not be reached or were blocked (bot checks, errors): PubMed Central R0 table, one winter-survival paper, FAO fish technical pages, and a few Wikipedia addresses that did not resolve. The substitutes are cited above.
