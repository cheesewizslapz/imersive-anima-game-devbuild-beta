# Design 21: Spoilage, storage and the hungry season (DRAFT, not locked)

Date 2026-10-14, research pass 2 folded in the same evening. Layers: L3 Living nature, L4 Bodies, L5 Minds, L6 Knowledge and making, L8 Settlement. Strands: energy, materials, knowledge, memory and culture.

## 1. What it is
Fresh meat rots in days when warm and keeps for months when hard-frozen. Food comes unevenly through the year: autumn brings fat animals, ripe nuts and berries, while late winter and early spring bring lean animals and almost no plant food. People who can make food last (drying, smoking, freezing, pemmican, nut and seed caches) cross that gap; people who cannot lose weight, stop conceiving, and in bad years die.

## 2. Why it matters to the sim
- Survival must depend on whether stores last until spring, not on the yearly average. A band can have plenty of food per year and still starve in March.
- That gap is the felt pressure behind every preservation discovery. If the sim uses averages, storage has no reason to exist and the main road to settled life disappears.
- Stored food also starts inequality (who controls the cache) and reduces moving (Kelly; Project civ-tech doc). Leaving it out removes a driver of hierarchy over generations.
- Seasonal weight loss lowers fertility; this is one of the real brakes on forager population growth.

## 3. Mechanism (emergent; no rule says "store food")
**A. Food items carry their own state.** Each store entry holds: kind (meat, fat, fish, nuts, seeds, berries, roots), method (fresh, dried, smoked, frozen, pemmican, cached), state (sound or aged), kg, kcal, protein, fat and vitamin C, moisture class, starting dirt load, and where it is kept (open, in shelter, pit, raised cache, cold cache).

**B. Daily loss is physics.** Air temperature for each day comes from the real daily weather (decision B2), riding on design 33's slow climate. This design holds no temperature of its own.
- Fresh meat and fish above 0 C: days until slime from the FAO table, shortened by a higher starting dirt load.
- Between 0 and about -9.5 C: very slow spoilage (some cold-loving bacteria grow down to about 0 C; how slow below that is not measured, ASSUMPTION).
- Below about -9.5 C: no microbial growth (weakly sourced). A cache that stays hard-frozen does not rot in a winter. Quality loss frozen is months to years.
- Thaw: freezing kills nothing. On each thaw the FAO clock restarts from the meat's existing load, so each freeze-thaw cycle shortens what is left.
- Past the FAO slime point, meat is not deleted. Decided (D2): it becomes `aged`: still edible, with a sickness risk when eaten. Northern peoples ate meat cached for a winter and summer or longer, and botulism stayed very rare with traditional pits. Eating aged meat is a learned practice, not a default (same principle as Tyler's D6 and D8): people who eat it and stay well are noticed and copied; people who fall sick remember it. Aged meat is always usable as dog food (design 22).
- Dried and smoked foods: slow loss from insects and mould. Rate rises with damp, warmth and poor drying; drops with good drying and salt. Dried and smoked meat could still turn putrid.
- Grain, nuts and seeds: baseline loss plus mould (warm and damp), insects (above 17 C) and rodents (pit or open store).
- Vitamin C falls in store too (design 11 owns the vitamin C pool; this design only marks the loss): frozen plant foods lose 10 to 20% a year, frozen animal foods up to about half in 6 months, warm-air drying keeps only about a fifth to a third.

**B2. Store raids by animals (this design OWNS the mechanism; design 22 only adds dog effects to it):**
- Every store entry has a protection level from how it is kept: open, in shelter, pit, stone-covered cache, raised cache. Building better protection costs hours and material (table in E).
- Each day, a store loses a share of its kg to animals: the base rate (10% per month for an unprotected frozen cache, ASSUMPTION) scaled down by protection and scaled up by how many scavenger groups are near that cell (wolves, foxes, bears, wolverines as moving groups, decision E1; camp-following wolves and loose dogs from design 22).
- Stores are not raided while people are in camp and awake; caches left behind on a move carry the full risk.
- Taken food leaves the human stores and becomes food for the animals in L3, so camp caches feed scavengers and draw more of them in.
- Design 22 may change this only through two inputs: guard dogs lower the raid share at stores in camp, and loose or hungry dogs add to the raiders. It does not keep its own raid rate.

**C. Seasonal supply (from L3 and design 20's plant patches):**
- Plant windows from design 33, section 3.7 (growing degree days: a berry ripens when enough warmth has built up, so the window moves with warm and cold years and places). The calendar dates in the table are checks, not inputs: strawberry late June to July, saskatoon July to mid-August, buffaloberry from early August and sweeter after frost, prairie turnip dug May to July while flower stalks show, goosefoot seed in fall, cattail rhizome sugar lowest in March and highest in August, wapato tubers October to February. Wild rice is absent from the map.
- Boom and bust: berry crops swing hugely from year to year (blueberry 12, then 1.6, then 100 kg/ha in three years); saskatoon good crops every 3 to 5 years; frost, rain and drought can cut lingonberry 30 to 60%. Hazelnut mast swings too. All come from design 20 section D.
- Game fat by season (lean bulls in rut and winter, lean animals in late winter). The snowshoe hare cycle (8 to 11 years, design 20) gives boreal famine years at the hare low.
- Late winter: little plant food, lean game, travel hard in snow; fishing stops for about 10 days at freeze-up.

**D. Bodies (L4). Decided (D1): a real body-fat store replaces the old free food.**
- Each person has a fat reserve. Intake above need adds to it (autumn); below need draws it down (late winter). Lean-meat-only days hit the protein ceiling (owned by design 11; read its value from there, do not copy it): past it, extra lean meat does not help and causes harm.
- Losing body mass lowers ovulation (Lese case; design 12 owns the fertility link) and raises sickness risk; very large loss kills (Project survival doc).

**E. Minds (L5) and discovery (L6):**
- People remember hunger ("winter_hunger" already exists in the code) and rotting food ("spoil" exists too). These memories raise the value of keeping food back in autumn and of trying a new way to keep it.
- Each method below is a discovery with real hours (from the day's hours budget, decision B1), fuel and material costs. Its prerequisites are physical, not scripted:

| Method | Needs first | Hours and material cost | What it changes |
|---|---|---|---|
| Sun and wind drying | knife, racks (poles and cord), dry weather | slicing and turning; several dry days; meat loses most of its water | weight to a third or a quarter; keeps 1 to 2 months home-dried in modern terms, longer if kept dry |
| Smoking | fire, an enclosure or rack, wood | wood per kg food (design 19); tending | faster drying in damp weather; insect losses still possible |
| Freezing caches | sub-zero weather; stones or a raised platform | carrying and covering; guarding against scavengers | no rot while hard-frozen; aged after thaw; risk of loss to animals |
| Pemmican | drying, fat rendering (heat, a container), hide bags, pounding | about 1.8 kg fresh lean and 0.5 kg fat per kg | 5,800 to 6,400 kcal/kg, compact, keeps long; needs fat, which is short in late winter |
| Nut and seed caches | digging tool or granary building | digging pits, lining, sealing; building raised granaries; frozen ground stops digging | low yearly loss if dry and cold; rodent and mould risk |
| Dried berry and root cakes | pounding stone, sun | pounding, 3 to 6 days drying | carbohydrate into winter |

- A discovery happens to a person who has felt the pressure (memory), has the materials, and has a curiosity draw (L6 rules). Once known it is taught or lost like any skill.

## 4. Plugs into
- Reads: real daily weather (temperature, rain) and design 33 slow climate and plant windows; L3 seasonal plant and game supply, game fat by season, scavenger groups; design 20 plant patches and hare colonies; L4 body fat reserves; L5 memories of hunger and spoilage; L6 knowledge; L8 store types.
- Writes: L8 store contents, state (sound or aged) and losses; L4 reserves, sickness, death (fertility via design 12); L5 memories; L6 discovery events; L7 who controls caches (sharing vs hoarding already in code); design 11 vitamin C content of stored food.
- Strands: energy (kcal kept or lost), materials (bags, racks, pits, fuel), knowledge, memory and culture.

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Fresh meat, days before slime at 0 / 1 / 3 / 5 / 10 / 16 C | 10 / 7 / 4 / 3 / 2 / 1 | SOURCED | FAO, Guidelines for slaughtering and meat handling, Table 2 https://www.fao.org/4/T0279E/T0279E03.htm (re-confirmed in research pass 2) |
| Same at 0 C, by starting dirt load (100,000 down to 10 organisms per cm2) | 8 to 18 days | SOURCED | same, Table 1 |
| Lowest growth temperature, ordinary vs cold-loving bacteria | 10 C vs about 0 C (slow growth 0 to 10 C) | SOURCED | same |
| Surface drying below 95% humidity extends shelf life | qualitative | SOURCED | same |
| Fresh meat above 16 C | under 1 day | ESTIMATE | extends the FAO trend (halving per 6 C step from 10 to 16 C) |
| Temperature below which microbes do not grow in food | about -9.5 C | SOURCED (weak) | Wikipedia, Frozen food https://en.wikipedia.org/wiki/Frozen_food (the claim carries no citation) |
| Spoilage rate between 0 and -9.5 C | very slow; slope not set | ASSUMPTION | Nothing read for -1 to -9 C |
| Freezing does not kill bacteria; toxins survive freeze and thaw | qualitative | SOURCED | Speth and Morin 2022, PaleoAnthropology https://paleoanthropology.org/ojs/index.php/paleo/article/download/114/771/1316 |
| Frozen meat quality life at -12 / -18 / -24 C (beef cuts) | 8 / 18 / 24 months | SOURCED (weak) | Engineering ToolBox https://engineeringtoolbox.com/frozen-foods-storage-life-d_1825.html (no original source credited) |
| Loss per freeze-thaw cycle | not set; modelled through the FAO dirt-load row | ASSUMPTION | No measured share found |
| Northern caches eaten after a winter and summer or more | Inuit cache free to anyone once over a winter and a summer old; seal eaten after 2 years buried; deer still in pits after 4 to 8 months | SOURCED | Speth 2017, PaleoAnthropology https://paleoanthropology.org/ojs/index.php/paleo/article/download/752/713/1168 (citing Rasmussen 1931, Diebitsch-Peary 1894, Nelson 1899) |
| Share of putrid cached geese still judged eatable | 36 of 200 (18%) | SOURCED | Mackenzie 1814, via Speth 2017 (one case) |
| Botulism with traditional pit, lake or pond fermentation | "very rare"; cases rose with plastic bags and glass jars | SOURCED | Fagan et al. 2011, Shaffer et al. 1990, via Speth 2017 |
| Sickness chance from eating aged meat | not set | ASSUMPTION | No rate found. Lower for people with the learned practice is the design's choice of mechanism, not a number |
| Dried and smoked meat often became putrid anyway | qualitative | SOURCED | Speth and Morin 2022 (above) |
| Drying meat: weight lost | about 60% | SOURCED | Kelly 2013, worked example https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge |
| Fresh to jerky weight | 3:1 (earlier doc) to 4:1 | SOURCED | Project doc survival-numbers (Wikipedia Jerky); USDA FSIS, Jerky and food safety https://www.fsis.usda.gov/food-safety/safe-food-handling-and-preparation/meat/jerky |
| Jerky keeping time | 1 to 2 months home-dried; 12 months commercial | SOURCED | USDA FSIS (above; modern, hygienic) |
| Nunamiut autumn drying camp | a family and 15 dogs spent 39 days each autumn building dried meat for winter; winter lived on ice-cellar meat plus that dried meat | SOURCED | Soulier 2021, PLOS ONE, from Binford 1978 https://pmc.ncbi.nlm.nih.gov/articles/PMC7806178 |
| Cold season vs warm season keeping | cold season: whole gutted carcasses cached frozen; warm season: drying and finer butchery | SOURCED | Friesen and Stewart 2013, Anthropozoologica 48(1) (abstract) https://sciencepress.mnhn.fr/en/periodiques/anthropozoologica/48/1/congeler-ou-secher-variations-saisonnieres-dans-le-traitement-et-le-stockage-du-caribou-dans-les-barren-lands-du-canada-septentrional |
| Pemmican energy | 5,800 to 6,400 kcal/kg | ESTIMATE | Project doc research/2026-10-14-sim-pass2-energy-and-meat.md (from USDA and CINE values) |
| Pemmican inputs | about 1.8 kg fresh lean plus 0.5 kg fat per kg | ESTIMATE | same doc |
| Pemmican, fur-post era (1800s) | 6 lb lean makes 1 lb powdered meat | SOURCED | Project doc pass2-game (Manitoba Historical Society) |
| Pemmican keeping time | "decades" (one anecdote) | SOURCED (weak) | Project doc survival-numbers (Wikipedia Pemmican); no primary source found in pass 2 |
| Vitamin C loss in frozen store | plant foods 10 to 20% a year at -18 C; low-level animal foods up to about 50% in 6 months | SOURCED | Fediuk 2000, McGill MSc thesis https://epub.sub.uni-hamburg.de/epub/volltexte/2015/38330/pdf/VitaminCintheInuitdiet.pdf |
| Vitamin C kept after warm-air drying | about 19 to 33% | ESTIMATE | R6 arithmetic on Jyske et al. 2020, Molecules 25:4187 https://pmc.ncbi.nlm.nih.gov/articles/PMC7570650 (design 11 owns this value) |
| Dried fish: losses to hide beetles | negligible up to 50% of weight | SOURCED | FAO field guide to insects of cured fish https://www.fao.org/4/T0146E/T0146E04.htm |
| Hide beetle population growth, good conditions | about 30 times a month; life cycle 5 to 7 weeks | SOURCED | same |
| Salt effect on beetle larvae at 30 C | 37 days to develop at 3.5% salt vs 21.5 unsalted; all die at 9.2% salt | SOURCED | same |
| Wood to smoke fish | 1.41 to 1.81 kg per kg fish | SOURCED | Makawa et al. 2019 (see design 19) https://ajfand.net/Volume19/No2/Kapute17205doc.pdf |
| Dry grain store loss, good store | about 5% a year | SOURCED | Project doc pass3-farming (FAO x2230e) |
| Working mid case and bad case | 15% and 25% a year | ESTIMATE | same doc |
| Rodents | up to 20% a year | SOURCED | same doc (FAO w1544e) |
| Insects | grain generally not infested below 17 C | SOURCED | Project doc survival-numbers (Wikipedia Post-harvest losses) |
| Mould in maize | keeps 1 year at 15% moisture and 15 C; badly damaged in 3 months at 30 C | SOURCED | same |
| Seed viability | good 2 springs, poor 3rd, dead 4th (Hidatsa) | SOURCED | Project doc pass3-farming (Wilson) |
| Plains cache pits | 6 to 8 ft deep; 20 to 30 bushels; dry sandy ground kept grain "several years" | SOURCED | same doc (Will and Hyde 1917) |
| Miwok acorn granary | up to about 12 ft high, 5 ft across; a whole winter's acorns | SOURCED | Barrett and Gifford 1933 https://www.yosemite.ca.us/library/miwok_material_culture/acorn_granary.html |
| Ground frost depth near Saskatoon (stops pit digging) | maximum about 1.2 m, deepest in cold low-snow winters | SOURCED | Bam et al. 2019, Earth Syst. Sci. Data 11:553 https://essd.copernicus.org/articles/11/553/2019/essd-11-553-2019.pdf |
| Chokecherry patties drying time | 3 days warm, 5 to 6 days damp | SOURCED | Project doc pass2-plants (Blue Jay 1997) |
| Bog cranberries | kept all winter in a shed unspoiled | SOURCED | same doc (Leighton 1982) |
| Blueberry crop, three straight years | 12.1, 1.57, 100.35 kg/ha | SOURCED | Moola 1997 https://knowledgecommons.lakeheadu.ca/bitstreams/ea968f0d-4612-45be-8b95-20f594dc6c24/download |
| Saskatoon / buffaloberry good crops | every 3 to 5 / 3 to 4 years | SOURCED | FEIS Amelanchier alnifolia; FEIS Shepherdia argentea (see design 20) |
| Lingonberry losses to frost, rain, drought | 30 to 60% of productivity | SOURCED | Holloway 1981, PhD thesis https://uaf.edu/afes/places/gbg/research/files/pdfs/1981.-Holloway.PhD-thesis-ocr.pdf (Alaska, stand-in) |
| Hazelnut mast | boom year vs next year 13,000 vs 44 nuts per acre | SOURCED | Project doc pass2-plants (FEIS) |
| Plant windows (checks for design 33) | strawberry late June to July; buffaloberry fruit early August (Sask.); saskatoon July 10 to Aug 19 (Montana); prairie turnip dug May to July; wapato Oct to Feb; goosefoot seed fall | SOURCED | R1 sources: Alberta ERA strawberry profile; FEIS Shepherdia argentea; FEIS Amelanchier alnifolia; Castle 2006; SFU Halkomelem wapato page https://www.sfu.ca/halk-ethnobiology/html/wapato.htm ; Smith 1987 |
| Cattail rhizome sugars | lowest in March, peak in August | SOURCED | Tursun et al. 2011, Flora 206:731 (abstract; Turkey, direction only) |
| Wild rice | absent from the map (introduced to Saskatchewan in the 1930s) | SOURCED | eSask https://esask.uregina.ca/entry/wild_rice_industry.html |
| Snowshoe hare cycle | peaks every 8 to 11 years; spring peak 1.6 to 2.0 per ha, low 0.01 to 0.1 per ha | SOURCED | Hodges, Krebs et al. 2001 (see design 20). Replaces "about every 10 years" |
| Hare snaring return | about 1,900 kcal per hour even in good years | SOURCED | Kelly 2013, Table 3-4 (Winterhalder 1981) |
| Fishing gap at freeze-up | nets could not be set for about 10 days after late-October freeze-up | SOURCED | Hopper and Power 1991, Arctic 44(4) https://pubs.aina.ucalgary.ca/arctic/Arctic44-4-267.pdf |
| Mistassini Cree hardest season | freeze-up to thaw (November to May); one February net took nearly a whole day to set; one man dried about 1,000 whitefish in fall | SOURCED | Rogers and Rogers, Arctic https://journalhosting.ucalgary.ca/index.php/arctic/article/download/66770/50683 |
| Loss rate of frozen caches to scavengers (unprotected, base for all store raids) | 10% per month | ASSUMPTION | Still no source after pass 2. Nunamiut bone-gnawing (1 to 20% of bones) is not meat loss and must not be used. Owned here; design 22 reads it |
| How much each protection level cuts the raid share | not set | ASSUMPTION | No source read |
| Slicing and rack hours for drying | 1 person-hour per 10 kg fresh meat | ASSUMPTION | No timed source read |
| Hunger-season weight loss, Lese women (horticulturalists, Ituri) | mean 7% of body weight; intake falls 25%; 20% of women below BMI 18.5 | SOURCED | Bentley, Harrigan and Ellison 1998, Eur. J. Clin. Nutr. https://www.nature.com/articles/1600547.pdf (tropical farmer stand-in) |
| Weight loss enough to cut ovulation (Lese) | about 2 kg | SOURCED | Kelly 2013, reproduction chapter (Ellison 2001) |
| Farming groups, pre-harvest vs post-harvest weight | 2 to 5 kg lower | SOURCED | Teokul, Payne and Dugdale, UNU review https://archive.unu.edu/unupress/food/8F084e/8F084E03.htm |
| Yakut (Sakha) summer vs winter body change | "modest"; women gain fat in winter | SOURCED | Levy et al. 2016, Am. J. Hum. Biol. https://doi.org/10.1002/ajhb.22879 (modern mixed economy, not foragers) |
| Ju/'hoansi | thin, hungry all year; hunger adds to deaths, rarely starve outright | SOURCED | Kelly 2013, ch. 1 (Howell) |
| Cold-climate foragers store far more | storage rises sharply where effective temperature is under 14 | SOURCED | Kelly 2013, ch. 3 (Binford 1980, 2001) |
| Inuit | starvation so frequent populations were nearly always recovering | SOURCED | Kelly 2013, population chapter (Smith and Smith 1994) |
| Lean animals as "starvation food"; moose bulls lean from October through winter | qualitative | SOURCED | Kelly 2013, ch. 3 (Honigmann 1949; Savishinsky 1974) |
| Fur-post hunger months (Moose Fort 1783-85) | crises February to April and in summer | SOURCED | Ruten 2017, USURJ https://usurj.journals.usask.ca/article/download/200/pdf |
| Crash winter, Mackenzie District 1888-89 | 47 starvation deaths across the district, the most in any year recorded | SOURCED | HistoricalClimatology.com, "A hungry winter" https://www.historicalclimatology.com/projects/a-hungry-winter-colonialism-in-a-cold-climate (secondary; no population base, so a pattern, not a rate) |
| Body-mass loss lean adults usually survive | up to about 18%; death near 18 to 25% | SOURCED | Project doc survival-numbers (Wikipedia Starvation) |
| Worked example: band of 35, 150 lean days, all from pemmican | about 2,140 kg pemmican from about 3,800 kg fresh lean and 1,070 kg fat | ESTIMATE | 35 x 2,450 x 150 = 12.9 million kcal / 6,000 = 2,140 kg; x 1.78 and x 0.5. The 150 days is an ASSUMPTION for the example only |
| Same in bison (wild cow, about 166 kg boneless) | about 23 cows of lean | ESTIMATE | 3,800 / 166 = 23. Modern bison, stand-in for Bison antiquus |

## 6. Cost and performance
- Stores are per household; a few store entries each (by kind, method and state). Thousands of entries at most. Cheap.
- Daily loss is one lookup per entry using that day's temperature. Freeze-thaw tracking adds one flag per entry. Cheap.
- Body fat reserve already replaces the free food (decision D1); this adds the protein ceiling read from design 11. Cheap.
- Lock-in: the current code keeps only `fresh` and `pres` per household with fixed loss rates (`rot_f = 0.04 ...`, `rot_p = 0.0012`, a `/4` for pemmican, a `/2` for pits). Moving to per-method items with a sound/aged state now is much cheaper than after more systems read `fresh` and `pres`.

## 7. Test / yardsticks (checking only)
- Seasonal weight swings of a few percent (Lese mean 7%; farmers 2 to 5 kg) in normal years; larger in bad years. Northern data are missing, so treat these as loose.
- Births should dip after hungry seasons if the ovulation link works.
- Bands in colder places should end up storing more than bands in milder places (Binford pattern), without being told to. Northern-style bands may spend weeks each autumn drying meat (Nunamiut: 39 days).
- The hungry period should run roughly November to May with the worst in late winter (Mistassini; Moose Fort February to April). Fishing should stall for about 10 days at freeze-up.
- Hungry-season deaths should cluster in late winter and early spring, with occasional crash years tied to hare lows (every 8 to 11 years) or failed autumn hunts. Crash winters should sometimes hit many camps across a region at once (Mackenzie 1888-89 pattern).
- Frozen caches should last a winter without rotting and go bad after thaw; some bands may learn to eat aged meat, others may not.
- Preservation discoveries should come after remembered hunger, not on a fixed date.

## 8. Open problems for the owner
- **Decided (D2):** spoiled meat becomes `aged`, edible with sickness risk; eating it is learned, not default. Still needed: a sickness rate (none found).
- **Decided (D1):** real body-fat store replaces the free food.
- **Decided (B2):** temperatures come from real daily weather, not only design 33's smooth yearly wave.
- **Frozen meat:** "no growth below about -9.5 C" rests on one uncited Wikipedia line. The 0 to -9.5 C slope and the loss per freeze-thaw cycle are not measured.
- **Scavengers at caches:** still unsourced after pass 2 (10% per month base, protection cuts). Best next sources: Binford 1978 Nunamiut caching chapters; Friesen and Stewart 2013 full text; wolverine-raid accounts in Hearne and Stefansson.
- **Labour for drying and rendering** is a guess.
- **Forager (not farmer) seasonal weight data** for northern groups were not found; Lese and farm data are tropical stand-ins.
- **Pemmican keeping time** still rests on one anecdote.
- **Depends on design 33** for plant windows (per-plant GDD thresholds not yet sourced); the calendar dates here are checks.
- **Conflict check:** the protein ceiling and "rabbit starvation" belong to design 11, and vitamin C to design 11; this design reads them from there.
- **Existing code dials** (rot rates, pemmican and pit divisors, `pres_target`) should be replaced by this design.

### Changed in research pass 2
- "Meat below 0 C" ASSUMPTION replaced: no microbial growth below about -9.5 C (SOURCED, weak); 0 to -9.5 C slope stays ASSUMPTION; thaw restarts the FAO clock (SOURCED: freezing kills nothing); frozen quality life 8 to 24 months (weak).
- Open problem "spoiled meat lost or edible" closed by decision D2, backed by Speth's northern cache evidence (winter-and-summer-old caches, 18% of putrid geese eaten, botulism very rare); eating aged meat made a learned practice.
- Jerky 4:1 weight ratio and 1 to 2 month keeping time added (USDA). Vitamin C store losses added (Fediuk 2000; Jyske 2020 via R6).
- Plant windows, blueberry swings, lingonberry losses, cattail sugar timing added from R1; wild rice removed. Hare cycle sharpened to 8 to 11 years with peak and low densities (R2).
- New yardsticks: Nunamiut 39-day drying camps, Mistassini November to May hunger, 10-day freeze-up fishing gap, Mackenzie 1888-89 crash winter.
- Decisions D1, D2, B1, B2, E1 applied. Scavenger loss, protection cuts, drying hours, aged-meat sickness rate and northern weight data remain gaps.
