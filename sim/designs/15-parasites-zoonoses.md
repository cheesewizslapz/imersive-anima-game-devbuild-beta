# Design 15: Parasites and zoonoses (disease from animals) (DRAFT, not locked)

Layer: L4 Bodies, L3 Living nature, L6 Knowledge. Strands: disease, energy, water.

## 1. What it is

A zoonosis is an infection that lives in animals and sometimes jumps to people. For a band of hunters these are the main infections, because crowd diseases cannot survive in small groups (design 14). People catch them by eating raw or undercooked meat and fish, by skinning and butchering, by drinking water that animals have fouled, and through ticks and lice. Cooking, smoking, freezing and boiling each work on some of these germs and fail on others. That difference is the heart of the design.

## 2. Why it matters to the sim

- It makes cooking, boiling water and careful butchering pay off in health, not only calories. Without it, raw meat costs nothing extra and nobody has a reason to boil water.
- Different prey carry different risks: bear, wolf and other carnivore meat (trichinella; plant-eaters carry none), lake fish (fish tapeworm), hares, beaver and muskrat (tularemia), a bison found dead in an anthrax summer (anthrax). Bands that learn these patterns live longer. Bands that do not, lose people. Over generations this should produce food taboos and preparation habits that nobody wrote as rules.
- Dogs (some bands start with them, decision C1) bring their own risks (Echinococcus tapeworm, rabies).

## 3. Mechanism

### 3.1 Where the germ lives

Each animal species in L3 carries a list of parasites and germs, each with a share of animals infected (prevalence). Animals live as moving groups (decision E1), so prevalence is held per group, not per cell. Each day L3 updates nothing for these unless an animal is killed, found dead, or contacts water. So the cost is paid only at kill or contact.

Prevalence depends hugely on the host species (section 5). Trichinella is a carnivore parasite: grizzly bears 71 to 73%, wolves 52%, black bears 0.4 to 20%, plant-eaters zero. An infected carcass also carries a larval load (larvae per gram of muscle), so a heavy bear can be hundreds of times over the food-safety line.

**Anthrax is an event, not a daily rate.** Each summer the land can start an anthrax outbreak among grazers, using the wood bison record as the template: 12 outbreak years in 47 (1962 to 2008), each lasting 16 to 44 days (mean 25.5), killing 1 to 363 animals (mean 126), worse when it starts in July than June, bulls found dead more often (Salb et al. 2014). Spores stay in the soil for decades, so outbreak sites are fixed places that can flare again. What starts an outbreak in a given year is not sourced (gap); until it is, the yearly chance comes from the 12-in-47 record as a stand-in.

**No brucellosis in the start world.** The well-known 31% brucellosis in Canadian bison traces to 6,673 diseased plains bison moved from cattle country in 1925 to 1928. No source places *Brucella abortus* in North America before European cattle. So bison, elk and moose carry none at 12,000 years ago. Brucellosis appears only if livestock are later kept, or if a native northern *Brucella* in caribou is ever sourced.

### 3.2 Exposure events (only real actions cause exposure)

| Action (existing task) | What it can transmit |
|---|---|
| Kill and butcher (hunt) | tularemia (skinning hares, beaver, muskrat), anthrax (if the animal died of it), rabies (bite from a sick animal), Toxoplasma (handling raw organs) |
| Eat meat or fish | trichinella (bear, wolf, wolverine, fox; never plant-eaters), fish tapeworm (pike, perch, salmon), tularemia (rare by this route), anthrax (gut form), Toxoplasma (raw organs, goose heart and brain) |
| Share one carcass across the band | one infected bear sickens many at once: everyone who eats it is exposed in the same meal |
| Scavenge a carcass found dead | anthrax risk is highest here: animals that die of it die suddenly with dark, unclotted blood |
| Drink or fetch water | Giardia (beaver, other animals, and human waste from design 14) |
| Walk in brush in warm months | ticks (tularemia, Borrelia/Lyme) |
| Share bedding and clothes, crowd in cold | body lice, then louse-borne fevers if the germ is present |

### 3.3 Preparation decides the dose

Each piece of food carries a preparation state set by the actual cooking, smoking or freezing that the person did. Fire, smoking racks and natural winter cold are physical processes with real temperatures and times, so the parasite check reads them:

| Method | Trichinella (bear, boar) | Fish tapeworm (Diphyllobothrium) | Beef/pork tapeworm (Taenia, only with livestock) | Giardia in water | Tularemia, brucellosis bacteria | Anthrax spores |
|---|---|---|---|---|---|---|
| Thorough cooking | T. nativa (northern): killed in 1 min at 67 C core. T. spiralis: 74 C core for 15 s (CDC). Partial boiling can leave the inside raw | Heat is the most reliable method (no temperature in source read) | Kills at 56 C for 5 min | n/a | Cooking advised; no temperature in sources read | Not reliably killed by normal cooking (boiling objects 30 min decontaminates) |
| Freezing | Kills T. spiralis at -15 C for 20 days or -20 C for 3 days. **Does not kill T. nativa (northern bears, wolves), at any tested length** | Kills at -12 C for 96 h or -14 C for 48 h (pike up to 2.5 kg); also -20 C for 7 days, or -35 C for 15 h | -10 C for 5 to 9 days (sources differ) | Cysts survive months in cold water | Not established in sources read | No |
| Smoking, drying, salting | **Does not kill. Dried bear meat (jerky) is the measured danger form** (Saskatchewan 2000: cases had eaten the dried meat, not the boiled) | Cold smoking and marinating **not enough** | Not in sources read | n/a | Not in sources read | No |
| Boiling | Kills if the core reaches 67 C for 1 min | Kills | Kills | **Kills cysts** | Boiling milk protects against brucellosis (livestock era only) | 30 min boiling needed for objects |

What emerges: winter-frozen lake fish become safe to eat raw after four days at -12 C, which a 52 N winter reaches routinely, but frozen bear meat never does. Dried bear meat stays risky, so a band can dry a bear well, store it well, and fall sick from its own good food in the hungry season. Nobody needs a rule for that; it falls out of the parasite records and the weather. Old meat (decision D2: edible with sickness risk) is no safer: T. spiralis stayed infective 11 weeks in a rotting carcass.

**Exposure at a shared meal.** When an infected carcass is shared, each eater of a portion that did not reach the kill temperature is infected with a chance taken from real shared-carcass outbreaks: about 40% for mixed dried and boiled meat (31 of 78 eaters, Saskatchewan 2000), up to 100% for raw or undercooked meat (California 2008). Dose, and so severity, still scales with grams eaten times larvae per gram.

### 3.4 Illness course

Each germ, once caught, has: incubation days, a sick period that cuts working ability, a chance of death, and a chronic tail where the sources give one. Death chance runs through the L4 body model (hunger, thirst, age) and through whether others bring food and water (design 16).

- Trichinella: 1 to 2 days gut phase, then 2 to 8 weeks muscle phase. Severity rises with the number of larvae eaten, so the dose is grams eaten × larvae per gram of that carcass. Untreated, it kills 8.4% (Qullissat 1947) to about 14% (West Greenland 1944 to 1983) of cases. Northern T. nativa often shows as weeks of diarrhoea without fever.
- Fish tapeworm: often silent, lasts up to 25 years, steals about 80% of dietary vitamin B12, so long-term carriers drift into anaemia (weaker work).
- Echinococcus (dog or wolf tapeworm): cysts grow over months to decades. A slow, late killer.
- Tularemia: most cases are the skin-and-gland form (low death rate); a minority are severe forms (high death rate). Before antibiotics the severe North American type killed 5 to 15% overall and 30 to 60% in severe forms (WHO 2007). Hare, beaver and muskrat colonies can have local die-offs, confined to a few ponds or lodges, years apart.
- Anthrax: skin form common, gut form from eating meat much deadlier.
- Toxoplasma: high exposure, little acute harm in adults; real harm in pregnancy. Comes from raw organs of infected prey and much more from carnivore meat.
- Brucellosis: not present at start (see 3.1). Kept in the germ list only for a future livestock era.
- Rabies: once symptoms start, death is nearly certain. Incubation weeks to over a year.
- Lice: no harm alone. They carry louse-borne fevers if those germs are present (see Open problems).

### 3.5 How knowledge forms (no rule says "cook bear meat")

People remember "ate X, got sick" with the day (L5 memory). Because trichinella shows 1 to 8 weeks after eating, the link is hard to see, so learning should be slow. Fast effects (water hemlock, anthrax gut form within days) are learned fast. This is honest: the delay between cause and effect is real biology, and it decides what a band can figure out.

## 4. Plugs into

| Layer | Reads | Writes |
|---|---|---|
| L2 Land | temperature (freezing days), water cells | none |
| L3 Living nature | species, prevalence, carcasses found dead | animal infection status at kill |
| L4 Bodies | portion eaten, preparation state, age, hunger | infection, sickness, chronic anaemia, death |
| L5 Minds | memory of meals and illness | "X made me sick" memories, gossip |
| L6 Knowledge | fire, smoking, pottery for boiling | preparation states available |
| L8 Settlement | dogs, latrines, stored meat | dog-cycle parasites |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Trichinella hosts | bear, wild boar, wildcat, fox, wolf, seal, walrus | SOURCED | CDC clinical overview: https://www.cdc.gov/trichinellosis/hcp/clinical-overview/index.html |
| Trichinella in North America | bear is the most common source; T. nativa in Arctic carnivores | SOURCED | https://en.wikipedia.org/wiki/Trichinosis |
| Trichinella phases | gut 1 to 2 days; muscle 2 to 8 weeks or more | SOURCED | CDC clinical overview |
| Cook to kill trichinella | 74 C (165 F) core for 15 s | SOURCED | https://en.wikipedia.org/wiki/Trichinosis (CDC advice; general, T. spiralis) |
| Cook to kill T. nativa (the northern species) | 1 min at 67 C | SOURCED | Larrat et al. 2012 (full text), via R7: https://europepmc.org/articles/PMC3417525 |
| Trichinella prevalence, grizzly bear | 71% (Yukon, 31 bears); 73% (8 of 11, NWT) | SOURCED | Harms et al. 2021: https://europepmc.org/article/MED/33822166 ; Larter et al. 2011: https://europepmc.org/article/MED/21719845 (abstracts, via R7). Modern stand-ins |
| Trichinella prevalence, wolf | 52% (14 of 27, NWT); T. nativa alone 18.5% | SOURCED | Larter et al. 2011; Malone et al. 2024 review Table 10: https://europepmc.org/article/MED/38651034 (via R7) |
| Trichinella prevalence, black bear | 0.4% (Quebec, 1 of 250) to 5.8% (NWT, 7 of 120) to 20% (Yukon, 33 bears) | SOURCED | Kruckemeier et al. 2026: https://europepmc.org/article/MED/41954332 ; Larter 2011; Harms 2021 (via R7). Which value fits 52 N parkland is not settled; 5.8% is the boreal middle (stand-in) |
| Trichinella prevalence, wolverine; red fox | 78% (263 of 338, Yukon); 36% (14 of 39, Nunavik) | SOURCED | Sharma et al. 2021: https://europepmc.org/article/MED/33685525 ; Nicholas et al. 2018: https://europepmc.org/article/MED/30370219 (via R7) |
| Trichinella in plant-eaters (bison, horse, caribou, elk, moose, deer, hare) | 0 | SOURCED | Malone et al. 2024 review: carried by bears, walrus, wolves, wolverine, foxes, cougar, lynx; not herbivores (via R7) |
| Larvae per gram (LPG), infected bears | black bear mean 401 (max 1,173); grizzly mean 35; wolverine mean 22.6 (0.1 to 295); 90% of infected bears over 1 LPG (the safety line) | SOURCED | Harms et al. 2021; Sharma et al. 2021 (abstracts, via R7) |
| Infection chance per eater, infected shared carcass | about 40% (31 of 78, dried and boiled meat, Saskatchewan 2000); 78% of all who ate bear and 100% of raw or undercooked eaters (California 2008); 50% (3 of 6, jerky, 2024) | SOURCED | Schellenberg et al. 2003: https://europepmc.org/article/MED/12964114 ; Hall et al. 2012: https://europepmc.org/articles/PMC3414567 ; Gowler et al. 2026: https://europepmc.org/article/MED/42365858 (abstracts, via R7) |
| Dried versus boiled bear meat | cases significantly more likely to have eaten the dried meat (p<0.001) | SOURCED | Schellenberg et al. 2003 (via R7) |
| Trichinella survival in a rotting carcass | 11 weeks (T. spiralis, wild boar) | SOURCED | Bessi et al. 2024: https://europepmc.org/articles/PMC11671818 (abstract, via R7) |
| Trichinellosis deaths, untreated | 11 of 131 (8.4%), Qullissat 1947; about 95 of 680 (about 14%), West Greenland 1944 to 1983 | SOURCED | Oksanen et al. 2022 review quoting the originals: https://europepmc.org/articles/PMC9263860 (originals not read) |
| Freezing kills T. spiralis | -15 C for 20 days or -20 C for 3 days (under 15 cm thick) | SOURCED | Same |
| Freezing and T. nativa | survives long-term freezing | SOURCED | Same |
| Curing, drying, smoking | do not consistently kill | SOURCED | Same, quoting CDC |
| Trichinellosis deaths 1986 to 2009 | 42 deaths in 65,818 cases (about 0.06%) | SOURCED / ESTIMATE | Murrell and Pozio 2011: https://wwwnc.cdc.gov/eid/article/17/12/11-0896_article ; the % is arithmetic, and these are mostly treated cases |
| Fish tapeworm hosts | pike, perch (D. latum); salmon (D. nihonkaiense) | SOURCED | CDC DPDx: https://www.cdc.gov/dpdx/diphyllobothriasis/index.html |
| Fish tapeworm duration; symptoms | up to 25 years; mostly no symptoms | SOURCED | Same |
| Fish tapeworm takes dietary B12 | about 80% | SOURCED | https://en.wikipedia.org/wiki/Diphyllobothrium |
| Freezing fish to kill parasites | -20 C for 7 days, or -35 C for 15 h (FDA, Codex, Canada) | SOURCED | Hong Kong CFS review: https://www.cfs.gov.hk/english/committee/files/TCF_51/51TCF_Treatment_to_kill_parasite_e.pdf |
| Freezing that kills fish tapeworm larvae in pike | -12 C for at least 96 h, or -14 C for at least 48 h (fish up to 2.5 kg); -8 and -10 C not declared effective | SOURCED | Baltabay et al. 2025, Parasitol Res (abstract), via R7: https://europepmc.org/articles/PMC12743019 . Experimental, freshwater pike |
| Fish tapeworm larvae in pike | 45 to 57%, mean 50.4% | SOURCED | Baltabay et al. 2025. **Stand-in**: Kazakhstan reservoir, same host species, far south of 52 N. No Canadian figure found |
| Cold smoking, marinating | not enough to kill fish parasites | SOURCED | Same |
| Taenia hosts | cattle (T. saginata), pigs (T. solium) | SOURCED | https://en.wikipedia.org/wiki/Taeniasis |
| Taenia kill | 56 C for 5 min; -10 C for 5 days or 9 days (page gives both) | SOURCED | Same |
| Echinococcus | dogs and wild canids carry adults; people swallow eggs; incubation months to decades | SOURCED | https://en.wikipedia.org/wiki/Echinococcosis |
| Echinococcus in wolves of this region | 42% of 93 wolves (NWT, Manitoba, Saskatchewan); moose, elk and caribou are the intermediate hosts (cysts in organs) | SOURCED | Schurer et al. 2014: https://europepmc.org/article/MED/24135428 ; Garrett et al. 2026: https://europepmc.org/articles/PMC12818080 (abstracts, via R7) |
| Echinococcus cysts in moose, elk, caribou | not set | ASSUMPTION | Gap in R7 (papers blocked). Needed for the "dog eats offal" route |
| Toxoplasma in prey and predators | fox 27 to 44% tissue; wolverine 62% antibody; geese 9% tissue (heart, brain highest); caribou 26% antibody but tissue-negative | SOURCED | Bouchard et al. 2022: https://europepmc.org/articles/PMC8972674 ; Sharma et al. 2019: https://europepmc.org/articles/PMC7034056 ; Bachand et al. 2019: https://europepmc.org/articles/PMC6448294 (abstracts, via R7). Arctic stand-ins |
| Giardia in wild animals | 65% of small-rodent droppings; same in human-free and used areas | SOURCED | Pacha et al. 1987: https://europepmc.org/articles/PMC203912 (abstract, via R7). Beaver share not given |
| Giardia dose; survival | a few cysts; about 3 months in cold water; boiling kills | SOURCED | https://en.wikipedia.org/wiki/Giardiasis |
| Giardia illness | 2 to 6 weeks or longer; failure to thrive in children; beavers and other animals are reservoirs | SOURCED | Same |
| Tularemia dose | 10 to 50 bacteria | SOURCED | https://en.wikipedia.org/wiki/Tularemia |
| Tularemia forms | skin-and-gland form about 75% of cases; severe forms under 10% | SOURCED | Same |
| Tularemia death, untreated | skin-and-gland form about 6%; severe forms up to 50% | SOURCED | Merck Manual: https://www.merckmanuals.com/en-ca/professional/infectious-diseases/gram-negative-bacilli/tularemia |
| Tularemia death, North American type, before antibiotics | 5 to 15% overall; 30 to 60% in severe and lung forms | SOURCED | WHO Guidelines on Tularaemia 2007, sections 4.1.1 and 4.2.4 (partial read), via R7: https://stacks.cdc.gov/view/cdc/6943/cdc_6943_DS1.pdf . Preferred over the Merck rows |
| Tularemia hosts here | beaver and muskrat (Alberta outbreaks, confined to a few ponds or lodges, years apart); hares susceptible, few Alberta hare cases | SOURCED | Alberta tularaemia fact sheet 2014; CWHC fact sheet (via R7) |
| Tularemia prevalence in hare, beaver, muskrat | not set | ASSUMPTION | Gap in R7: only 0 of 67 hares (Yellowstone) and 0 of 380 muskrats (Pennsylvania, non-outbreak year) found |
| Tularemia, winter risk | mostly from skinning rabbits and hares | SOURCED | Same |
| Tularemia incubation | 1 to 14 days, usually 3 to 5 | SOURCED | https://en.wikipedia.org/wiki/Tularemia |
| Anthrax share skin form | over 90% of cases | SOURCED | https://en.wikipedia.org/wiki/Anthrax |
| Anthrax death, untreated | skin about 20 to 24%; gut (from eating meat) 25 to 75%; breathed in near 90% or more | SOURCED | Same |
| Anthrax spores in soil | decades; animal graves infectious after 70 years | SOURCED | Same |
| Signs of an anthrax carcass | sudden death, dark unclotted blood from openings | SOURCED | Same |
| Anthrax outbreak template, wood bison | 12 outbreak years in 47 (1962 to 2008); 1,515 deaths; 1 to 363 carcasses per outbreak year (mean 126); 16 to 44 days (mean 25.5); July starts worse than June; bulls over-represented | SOURCED | Salb et al. 2014, J Wildl Dis (abstract), via R7: https://europepmc.org/article/MED/24779457 . Modern stand-in for Bison antiquus |
| Yearly chance of an anthrax outbreak on a grazer range | about 0.26 | ESTIMATE | 12 ÷ 47. Stand-in until a trigger (weather, soil) is sourced |
| Brucellosis in bison at 12,000 years ago | 0 (absent) | SOURCED | The 31% Wood Buffalo figure traces to 6,673 diseased plains bison moved from cattle country 1925 to 1928: NWT bison disease report https://www.gov.nt.ca/ecc/en/node/1298 (via R7). No source places it in North America before cattle |
| Brucellosis hosts (livestock era only) | bison, elk, caribou, moose, deer, wild boar, cattle, goats, sheep | SOURCED | https://en.wikipedia.org/wiki/Brucellosis |
| Brucellosis death | 2% (Malta forces 1909; treatment status not stated) | SOURCED | Same |
| Brucellosis course | relapsing, can be lifelong; causes abortions in animals | SOURCED | Same |
| Rabies | death virtually certain once symptoms start; incubation under 1 week to over 1 year, usually 1 to 3 months | SOURCED | https://en.wikipedia.org/wiki/Rabies |
| Rabies after a bite, untreated | limb about 5%; head or neck about 45%; many severe wounds about 27.5%; minor bite, unbroken skin about 1% | ASSUMPTION (provisional) | Historical Babes categories for dog bites, carried in a risk matrix in Trop Med Infect Dis 2017;2(2):14, Table 4 (Haiti): https://pmc.ncbi.nlm.nih.gov/articles/PMC6082081/table/tropicalmed-02-00014-t004 (via R7, table only, authors not verified). Not measured for wolf or fox bites |
| Rabies reservoirs in the north | Arctic and red foxes, wolves, bats; less often caribou, beaver, bears, lynx, wolverine | SOURCED | Keatts et al. 2021: https://europepmc.org/articles/PMC8131663 (full text, via R7) |
| Body lice | die within 2 days off a person; 50 C wash kills | SOURCED | https://en.wikipedia.org/wiki/Body_louse |
| Louse-borne fevers, untreated death | typhus about 30% (body louse page) or 10 to 60% (typhus page); relapsing fever 10 to 40%; trench fever under 1% | SOURCED | Same; https://en.wikipedia.org/wiki/Epidemic_typhus |
| Typhus conditions | cold weather, layered clothing, crowding | SOURCED | https://en.wikipedia.org/wiki/Epidemic_typhus |
| Ticks and Borrelia (Lyme) | Borrelia DNA found in Ötzi (about 5,300 years ago) | SOURCED | https://www.sciencedaily.com/releases/2012/02/120228123847.htm |
| Prevalence still missing | tularemia in hare, beaver, muskrat; Giardia in beaver; fish tapeworm in Canadian pike and whitefish; Echinococcus cysts in moose and caribou | ASSUMPTION | R7 gaps 1, 4, 5, 6 |
| Infection chance per exposure, tularemia (skinning) | not set | ASSUMPTION | WHO gives none. Cree hunters 14 to 37% antibody-positive over a lifetime (Sampasa-Kanyinga et al. 2013, https://europepmc.org/articles/PMC3720002) is a yardstick, not a per-exposure rate |

## 6. Cost and performance

- Cost is paid at events (a kill, a meal, a water trip), not every day for every animal. A prevalence roll at the kill marks the carcass. Each portion carries a flag set and a preparation state.
- Each person holds a short list of active infections and one or two chronic counters (B12 drain, cyst growth). A few bytes.
- Freezing needs a "days below X C" counter on stored meat and fish, which L2 temperature already supports.
- Lock-in: preparation states (raw, dried, smoked, cooked, boiled, frozen days) should be stored as physical facts (max core temperature reached, minutes held, days frozen at what temperature), not as labels. Labels would freeze in today's knowledge.

## 7. Test / yardsticks

- Bands that eat raw or dried bear meat should show more trichinella illness than bands that boil or roast it. Untreated deaths should land near 8 to 14% of cases (Greenland, before treatment); the 0.06% figure (Murrell and Pozio 2011) is modern treated care and is too low for this world.
- One infected bear shared by a band should sicken a large share at once (40 to 100% of eaters in real outbreaks), not one person.
- Background exposure yardsticks (lifetime, modern hunting peoples): tularemia antibodies 14 to 37%, Toxoplasma 4 to 12% (Cree) to about 60% (Nunavik), Echinococcus 0 to 4%, Trichinella 0 to 1% (Sampasa-Kanyinga 2013; Bachand 2019).
- Anthrax should show up in roughly a quarter of summers on grazer range, not every year, and kills of people should cluster at found-dead carcasses in those summers.
- Fish tapeworm should fade in bands that keep fish frozen four days or more in deep winter.
- Hare-skinning in winter should be the main tularemia route (Merck).
- Lake-fish bands should carry fish tapeworm at some rate and show more anaemia, unless they freeze fish hard or cook it.
- Scavenging "found dead" animals should be the anthrax hot spot.
- Ethnographic check: food preparation habits that appear should line up with the risk table. A band avoiding raw bear meat is a good sign; a scripted taboo is not allowed.

## 8. Open problems for the owner

1. **Animal prevalence rates: largely closed for Trichinella, Echinococcus (wolf) and Toxoplasma; still open** for tularemia in hare, beaver and muskrat, Giardia in beaver, fish tapeworm in Canadian fish (only a Kazakhstan pike stand-in), and hydatid cysts in moose and caribou. All the prevalence numbers are modern and mostly from further north; 12,000-years-ago hosts (Bison antiquus, horse, camel, caribou) use modern relatives as stand-ins.
2. **Black bear Trichinella spans 0.4% to 20%.** Which value fits a 52 N parkland map is not settled. Options: one value for all black bears (5.8%, boreal middle), or let prevalence build from the carnivore food web (bears eat infected carcasses). The second is more honest but needs a scavenging-transmission rate not sourced.
3. **Louse-borne typhus may not exist yet.** Its germ's deep origin is unclear, and the sources read do not place it in 10,000-year-old hunter bands. Recommend: lice are present from the start (no harm alone); louse fevers only if research places them in the period.
4. **Rabies bite-to-disease rate: provisionally answered** (limb about 5%, head and neck about 45%) from an old dog-bite classification. Keep it ASSUMPTION until a WHO or PHAC source, or wolf and fox bite data, is read directly.
5. **Dogs. Decided:** some bands start with dogs, which can be lost or gained through contact (Tyler, C1; design 22). This is a real hazard choice: 42% of regional wolves carry Echinococcus, so dogs fed moose or caribou offal become a months-to-decades risk for their people.
6. **Taenia (beef and pork tapeworm) needs livestock.** It should not appear until cattle or pigs are kept, unless wild hosts are sourced.
7. **Cooking temperatures for tularemia** in meat still not found (agency sheets say only "thoroughly cook"). Brucellosis is out of the start world, so its cooking number can wait.
8. **What triggers an anthrax summer** (heat, drought, flooding, soil) is not sourced; the 12-in-47 yearly chance is a stand-in.
9. **Organ eating is learned (decision D8).** Toxoplasma and Echinococcus risk sits in raw organs, so the health gain from eating organs must be weighed against these risks by the people themselves, not by a rule.

**Remaining gaps after research pass 2:** tularemia prevalence and per-exposure rate; tularemia kill temperatures (a safety filter blocked this lookup); Giardia in beaver; Canadian fish tapeworm prevalence; moose and caribou cyst prevalence; native northern Brucella; anthrax trigger.

### Changed in research pass 2
- **Trichinella prevalence now by host:** grizzly 71 to 73%, wolf 52%, black bear 0.4 to 20%, wolverine 78%, red fox 36%, plant-eaters 0. Larvae per gram added (black bear mean 401). The old "not set" rows are gone.
- **Trichinella spread at a shared carcass:** 31 of 78 eaters (about 40%), up to 100% raw. Exposure is now one shared-meal event across the band.
- **Trichinella and preparation:** freezing never kills T. nativa; drying does not either and jerky is the measured hazard; heat kills in 1 min at 67 C (added beside the CDC 74 C general figure).
- **Untreated trichinella deaths** 8.4 to 14% replace the modern treated 0.06% as the yardstick.
- **Fish tapeworm freeze kill:** -12 C for 96 h or -14 C for 48 h added; pike prevalence 50.4% added as a Kazakhstan stand-in.
- **Bison brucellosis removed** from the 12,000-years-ago world: introduced from cattle in 1925 to 1928.
- **Anthrax** is now an event generator using the wood bison template (12 outbreak years 1962 to 2008, 16 to 44 days, mean 126 carcasses).
- **Tularemia:** WHO pre-antibiotic death rates added; beaver and muskrat named as the local outbreak hosts.
- **Rabies:** provisional bite-to-disease rates added, still ASSUMPTION.
- Added Echinococcus 42% in regional wolves, Toxoplasma in prey, Giardia in wild animals at equal rates where no people live.
- Dogs moved to Decided (C1). Old meat (D2), learned organ eating (D8) and animals as moving groups (E1) noted.
