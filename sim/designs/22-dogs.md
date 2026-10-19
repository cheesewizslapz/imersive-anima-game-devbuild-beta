# Design 22: Dogs, the first domestic animal (DRAFT, not locked)

Date 2026-10-14. Layers: L3 Living nature (wolves), L4 Bodies (food, disease), L5 Minds, L6 Knowledge, L7 Society, L8 Settlement. Strands: energy, disease, space and movement, memory and culture.

## 1. What it is
Dogs came from grey wolves, long before any farming. The best-known early proof is a puppy buried with two people at Bonn-Oberkassel, Germany, about 14,200 years ago, which had survived a deadly dog disease, probably with human nursing. Dogs help find and hold game, carry loads on a pole frame (travois), warn of danger and may add warmth. They also eat a lot and bring diseases.

## 2. Why it matters to the sim
- Dogs change hunting returns, how much a band can carry when it moves, and how safe a camp is at night. Each of those shifts who hunts, how far bands move, and how often camps are surprised.
- They are a real food cost: a working dog eats about as much as a person (table). In a lean winter that is a hard choice, which makes dog-keeping a culture that can grow or collapse.
- They are the clearest test of "never scripted": the route from wolves at the rubbish heap to dogs at the hearth must come out of food, fear and choice.

## 3. Mechanism (emergent)
**A. Wolves in the world (L3).**
- Wolves live as packs (agents) with a home range, hunting the same game as people. Each wolf carries a heritable trait `wariness` (how close it lets people come before fleeing). Pups take the parents' average plus a small random change (seeded).
- **How many wolves.** Wolf numbers are not typed in per biome. They follow prey: at world creation each area starts with the wolves its starting prey can carry, from the Kuzyk and Hatter (2014) curve, wolves per 1,000 km² = 5.40U − 0.166U², where U is an ungulate weight index (per km²: deer 1, caribou 2, elk 3, moose 6, bison 8). After that, packs grow, starve, split and die from their own kills. The curve then becomes a check, not a setting. Measured boreal densities near this latitude are 6 to 16 per 1,000 km² (Serrouya et al. 2015).
- Packs are about 5 to 9 in early winter and 4 to 6 by March, with territories of about 150 to 560 km². Kill rates are sourced (about 1 deer per wolf per 21 days in winter; 0.019 moose per wolf per day), and deep snow raises them (table).
- Wolves carry their own parasites into the dog and human story: 52% carry Trichinella and 42% carry Echinococcus in this region (design 15).

**B. Camp waste is food.**
- Butchering, eating and spoilage leave `refuse` in the camp cell: bones with scraps, guts, hides, spoiled meat (design 21), and in lean times lean meat people cannot use past their protein ceiling (design 11). Refuse is counted in kcal and rots like other food.
- Wolves smell refuse within their range. A wolf weighs the food against the danger it feels, set by its `wariness` and its memory of being chased or hurt near people.

**C. People react by temperament (L5), not by rule.**
- A wolf seen near camp is a memory event. Bold or fearful people may chase or kill it (especially if it took stores or a child was near). Kind or curious people may ignore it or toss scraps. Each act changes the wolf's memory and that person's.
- Less wary wolves get more refuse, so they are better fed and raise more pups. Over wolf generations, local wolves near long-used camps can drift less wary. Or they can be killed off if the band is hostile. Both are allowed.

**D. From camp wolf to dog.**
- A pup born near camp, or found when its mother dies, can be picked up by a curious or kind person (a chance from their traits and memory). If fed and handled, it bonds to that household: it sleeps in camp and follows the band when it moves. That state is "dog". No date, no switch for the whole band.
- Dogs breed with dogs that stay with the band, so tameness can build up further. Dogs that bite people or raid stores may be driven off or killed.

**E. What dogs do (physical effects only).**
- Hunting: a dog with a hunter raises the chance of **finding** game that hides or burrows, and helps hold game at bay, but adds chase time. Measured in Nicaragua (Koster 2008): with dogs, encounters with small burrowing prey rose up to 9 times (agouti 0.346 vs 0.038 per hour; armadillo about 6 times), while encounters with deer and peccary were about the same with or without dogs; 30% of hunting time went into chases and handling with dogs, against 7% for rifle hunters; and overall kg per hunter-hour barely changed once rare tapir kills were taken out (dogs only 0.90, rifle only 1.03, dogs plus rifle 1.03). Dogs found 6 of 8 tapirs that people then killed. So in the sim, dogs change **which** animals are met and add time, rather than adding food for free. Dogs get better with age to about 3 years and many die young.
- **Start state. Decided:** some bands start with dogs; dogs can be lost (starved, eaten, killed, run off) or gained through contact with dog-keeping bands (Tyler, C1). The emergent wolf-to-dog route in D stays for bands without dogs.
- Hauling: only if someone discovers the travois (two poles and a frame; needs cord and poles). Each dog drags a sourced load; useless in thick bush and in heat.
- Guarding: dogs notice predators and strangers before people do. A night raid or predator visit is spotted earlier. For animal raids on food stores, guard dogs in camp lower the raid share in design 21's store-raid mechanism (21, section B2); the size of that cut is not set (ASSUMPTION, table).
- Warmth: dogs sleeping beside people lose some body heat to them (size unsourced, see table).

**F. What dogs cost.**
- Food every day by body size and work (table), drawn from household stores or refuse. In hunger, a household may stop feeding a dog, let it go, or eat it; all allowed, chosen by traits and need.
- Disease: dogs carry tapeworm and rabies risk (design 15) and get their own diseases (distemper). Dogs fed raw moose, elk or caribou organs can pick up Echinococcus, and dogs fed wolf or bear meat can pick up Trichinella; both then reach their people.
- Theft: loose or hungry dogs count as extra raiders in design 21's store-raid mechanism (21, section B2). This design keeps no raid rate of its own; the base rate (10% per month, ASSUMPTION) lives in 21.

**G. Knowledge.** "Dogs help hunt", "dogs pull a travois", "dogs can be bred" are L6 knowledge items held by people who have seen them work, taught and lost like others.

## 4. Plugs into
- Reads: L3 game, wolf packs; L4 hunger and stores; L5 traits and memories; L6 knowledge (travois, cord); L7 household and raids; L8 camp refuse and stores; design 11 protein ceiling; design 15 disease; design 21 spoilage.
- Writes: L3 wolf numbers and `wariness`; L4 food spent on dogs, bites, disease exposure; L5 memories ("wolf took meat", "dog warned us"); L6 knowledge; L7 status of dog owners (allowed to emerge); L8 carry capacity on moves.

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Bonn-Oberkassel dog | 14,223 +/- 58 years old; ill with distemper at 19 to 23 weeks; buried at 27 to 28 weeks with two adults; survival "unlikely" without intensive human care | SOURCED | UCL news on Janssens et al. 2018, J. Archaeol. Sci., doi 10.1016/j.jas.2018.01.004 https://www.ucl.ac.uk/human-evolution/news/bonn-oberkassel-dog-death-disease-feb-2018 |
| Most accepted early dog; disputed older claims | Erralla, Spain, 17,400 to 17,100 years ago; Goyet about 36,000 and Razboinichya about 33,000 disputed; genetic splits 11,000 to 41,500 years ago | SOURCED | Project doc research/2026-10-14-sim-era1-stone-to-neolithic.md, item T8 (Wikipedia) |
| Dog genomes in western Eurasia | Pinarbasi (Turkey) 15,800 and Gough's Cave (UK) 14,300 years ago; one dog population widespread by 14,300 | SOURCED | Marsh et al. 2026, Nature (abstract read via Europe PMC) https://pmc.ncbi.nlm.nih.gov/articles/PMC13017512 |
| Domestication place and time from people-dog genetics | Siberia by about 23,000 years ago; dogs entered the Americas with people from about 15,000 years ago | SOURCED | Perri et al. 2021, PNAS (abstract) https://pmc.ncbi.nlm.nih.gov/articles/PMC8017920 |
| Puppy buried with an elderly person, Ain Mallaha | about 12,000 BCE | SOURCED | Project doc era1, T8 (Wikipedia Natufian) |
| Theory: excess lean protein in Ice Age winters fed to wolves | wolves thrive on lean meat for months; hunters had lean surplus | SOURCED | Lahtinen et al. 2021, Sci. Rep. https://pmc.ncbi.nlm.nih.gov/articles/PMC7790815 |
| Arctic hunters' protein share in some seasons | up to 45% of energy | SOURCED, VERIFY | same (citing others; the original study was not read). How it fits design 11's 35% ceiling: 45% is a measured share eaten for some seasons, while 35% is the most the body can use safely over the long run. Both can hold if the 45% spells are short and paid for: in the sim, protein above 35% gives no usable energy and counts as lean overload (design 11), and the unused lean meat is the surplus that could go to wolves or dogs. VERIFY the original source before relying on the 45% figure |
| Theory: wolves feeding on human refuse (modern test) | Iran: 170 of 312 feeding sites were scavenging; most at dumps and poultry farms; garbage in 23.7% of scats | SOURCED | Mohammadi et al. 2019, PLoS ONE https://pmc.ncbi.nlm.nih.gov/articles/PMC6576759 |
| Wolf pack size, North America | about 8 on average | SOURCED | Project doc research/2026-10-14-sim-ecosystem-by-terrain.md (Wikipedia Gray wolf) |
| Wolf pack size by season | 5 to 9 in Nov-Dec, 4 to 6 in March (Minnesota); boreal BC 4 to 17, most 5 to 9 | SOURCED | Fuller 1989 (abstract): https://wrrb.ca/sites/default/files/Fuller%201989.pdf ; Serrouya et al. 2015 (full) (both via R2, R8) |
| Wolf density from prey | wolves per 1,000 km² = 5.40U − 0.166U² (r² = 0.85); U weights per animal per km²: bison 8, moose 6, elk 3, caribou 2, deer 1 | SOURCED | Kuzyk and Hatter 2014, Wildl Soc Bull 38:878-883 (full, via R2): https://wrrb.ca/sites/default/files/Kuzyk%202014.pdf . 26 North American study areas, modern |
| Peak of that curve | about 44 per 1,000 km² at U about 16 | ESTIMATE | U = 5.40 ÷ (2 × 0.166) = 16.3; 5.40² ÷ (4 × 0.166) = 43.9 (R2). Do not extrapolate past the data: bison plains at 5 bison per km² give U = 40 |
| Measured boreal density near this latitude | 6.4 to 15.6 per 1,000 km² (Calendar 6.4 to 7.0; Chinchaga 13.3 to 15.6) | SOURCED | Serrouya, van Oort and DeMars 2015, aerial census, NE British Columbia (full, via R8): https://wildlifescience.ca/wp-content/uploads/2022/11/Serrouya-et-al-2015-Wolf-census-in-three-boreal-caribou-ranges-in-British-Columbia-results-from-2015-1.pdf . About 57 to 60 N, modern stand-in |
| Parkland wolf density, example | about 26 per 1,000 km² | ESTIMATE | Moose 0.46 × 6 + elk 0.75 × 3 + deer about 1.0 × 1 gives U = 6.0; 5.40 × 6.0 − 0.166 × 36 = 26.5 (R2). Modern prey mix; at 12,000 years ago elk had not yet arrived and Bison antiquus, horse, camel and caribou were present |
| Wolves on the whole map, for scale | about 310 to 760 (boreal range); about 1,280 at the parkland example | ESTIMATE | 48.4 × 6.4 = 310; 48.4 × 15.6 = 755; 48.4 × 26.5 = 1,283 (48,400 km² map) |
| U weights for horse and camel | not set | ASSUMPTION | Not in Kuzyk and Hatter; needed for the 12,000-years-ago fauna |
| Wolf territories | 54 to 555 km² (Minnesota); 154 to 556 km² (Yukon Flats) | SOURCED | Snyder 1991, FEIS Canis lupus (full, via R2): https://research.fs.usda.gov/feis/species-reviews/calu ; Lake et al. 2009 |
| Wolf kill rates | 1 deer per wolf per 21 days (Jan-Feb, 2.0 kg per wolf per day); 0.019 moose per wolf per day (CI 0.011 to 0.028) at 0.08 moose per km² | SOURCED | Fuller 1989; Lake et al. 2009, USFWS (full, via R2): https://www.adfg.alaska.gov/static/home/library/pdfs/wildlife/research_pdfs/wolves_yukon_flats.pdf |
| Deep snow and wolf kills | about 3 times more moose killed per day in deep-snow winters (Isle Royale); elk calves dominate kills at 50 to 60 cm snow | SOURCED | Innes 2010, 2011, FEIS (full, via R2) |
| Wolf population growth | λ 1.02 a year stable; 2.06 to 2.53 in recovery after control | SOURCED | Fuller 1989; Hayes and Harestad 2000 (via R2). Yardstick for pack agents |
| Trichinella; Echinococcus in wolves | 52%; 42% | SOURCED | Larter et al. 2011; Schurer et al. 2014 (via R7; see design 15) |
| Selection for tameness, Novosibirsk foxes | started 1959 with 130 foxes; tamest bred; 18% "extremely tame" by generation 10 | SOURCED | Kukekova lab history page https://publish.illinois.edu/kukekova-lab/?p=8. Yardstick only: humans chose breeders there |
| Wariness inheritance (how much of a parent's wariness passes on) | not set | ASSUMPTION | Fox result shows a strong response; no number for wild wolves read |
| Dogs' share of game, Mayangna (Nicaragua) | about 85% of harvested mammals taken with dogs | SOURCED | NSF news on Koster's work https://www.nsf.gov/news/older-better-hunting-dogs |
| Dog hunting peak and lifespan there | best near 3 years; few reach 8 to 9; snakebite and jaguars kill many | SOURCED | same; Koster and Tankersley 2012, PNAS https://pmc.ncbi.nlm.nih.gov/articles/PMC3286926 |
| Dogs differ a lot in skill; high dog deaths make dog-reliant households risky | qualitative | SOURCED | Koster and Tankersley 2012 |
| Return rate with and without dogs | dogs only 1.04, rifle only 1.33, dogs plus rifle 2.39 kg per hunter-hour; without tapir 0.90, 1.03, 1.03 | SOURCED | Koster 2008, Current Anthropology 49:935 (full, via R8): https://webcentral.uc.edu/eProf/media/attachment/eprofmediafile_52.pdf . **Stand-in:** tropical Nicaragua, with guns |
| Encounter rate with vs without dogs | agouti 0.346 vs 0.038 per h (about 9×); paca 0.181 vs 0; armadillo 0.049 vs 0.008 (about 6×); peccary and deer about equal | SOURCED | Same |
| Hunt time spent in pursuit and handling | 30% with dogs vs 7% rifle only | SOURCED | Same |
| Large prey found by dogs, then killed by people | 6 of 8 tapirs | SOURCED | Same |
| Which local animals take the "small, hiding or burrowing" multiplier (hare, beaver, porcupine, ground squirrel) and how large (3 to 9×) | not set | ASSUMPTION | Mapping tropical prey onto local prey is a judgement; R8 suggests 3 to 9× for small game and no change for deer-sized herd animals. Lupo 2017 review still not read |
| Dog travois load | about 27 kg (60 lb); 2 dogs to carry one tipi cover | SOURCED | Project doc pass2-game (Encyclopedia of the Great Plains; Ewers 1960) |
| Dogs per household, Plains dog days | 2 to 4 | ESTIMATE | same doc (its own estimate from the loads above) |
| Travois limits | works on grassland, useless in bush or gullies; dogs overheat on warm days | SOURCED | same doc (Henderson) |
| Dog energy, maintenance | 130 kcal per kg^0.75 per day (range 87 to 173) | SOURCED | Hill 2024 slides summarising NRC 2006 https://conference.ifas.ufl.edu/nutrition/documents/1500-Hill.pdf |
| Dog energy, hunting dogs / heavy-load sled dogs | 240 (200 to 280) / 270 (250 to 290) kcal per kg^0.75 per day | SOURCED | same |
| Body mass of an early camp dog | 25 kg | ASSUMPTION | No early-dog weight read this pass |
| Daily food for a 25 kg dog: resting / hunting / hauling | about 1,450 / 2,680 / 3,020 kcal | ESTIMATE | 25^0.75 = 11.18; x 130 = 1,453; x 240 = 2,683; x 270 = 3,019 |
| Same as share of a person's day (2,450 kcal) | about 0.6 to 1.2 | ESTIMATE | 1,453 / 2,450 = 0.59; 3,019 / 2,450 = 1.23 |
| Food for a household's 3 dogs over a 150-day winter, resting | about 650,000 kcal, about 270 person-days | ESTIMATE | 3 x 1,453 x 150 = 653,850; / 2,450 = 267. The 3 dogs and 150 days are ASSUMPTION for the example |
| Diseases dogs bring | Echinococcus tapeworm, rabies (see design 15); distemper in dogs | SOURCED | design 15; UCL news above |
| Warmth from a sleeping dog | not set | ASSUMPTION | No source read |
| Early warning of predators or raiders | not set | ASSUMPTION | No measured effect read |
| Cut in store-raid share from guard dogs in camp | not set | ASSUMPTION | No source read. Applied to design 21's raid rate, not a separate rate |

## 6. Cost and performance
- Wolves as packs (agents): about 40 to 160 packs on the 48,400 km² map (310 to 1,280 wolves in packs of about 8, ESTIMATE from the density rows), each with a location, size and a list of wolves' `wariness`. Cheap. This fits decision E1 (all animals as moving groups).
- Only packs near camps need daily updates; far packs can update weekly.
- Dogs are a small list per household (a few each). Cheap.
- Refuse is one more store kind per camp cell; it reuses the spoilage code (design 21).
- Lock-in: if wolves are a density field rather than agents, inherited wariness cannot exist and dogs would have to be scripted. Decide on wolf agents before building predators.

## 7. Test / yardsticks (checking only)
- Over many runs, some bands should end up with dogs and some not; never all on a fixed date.
- Dog-keeping bands should take more small, hiding game (hare, beaver) than bands without dogs, but their overall food per hunting hour should be close to dogless bands (Koster 2008: near zero gain without the rare big finds). If dogs make hunting much more productive across the board, the code is wrong. Share of game taken with dogs can be compared loosely to the Mayangna 85%. Bands should move heavier camps on grassland only after travois is discovered.
- Wolf numbers after the first decades should sit near the Kuzyk and Hatter curve for the simulated prey, and within 6 to 16 per 1,000 km² where prey looks boreal. Wolf numbers should rise and fall with prey, with yearly growth no faster than about 2 to 2.5 times in recovery.
- Wolves near long-used, tolerant camps should become less wary over wolf generations; near hostile camps they should become rarer or more wary.
- In famine years, dog numbers should fall first (released, starved or eaten).

## 8. Open problems for the owner
- **Dogs at start. Decided:** some bands start with dogs; dogs can be lost or gained through contact (Tyler, C1). The emergent wolf-to-dog route stays for bands that lose them. Still open: which bands and how many dogs per household at start. The Plains 2 to 4 per household is an ESTIMATE from the travois era and travois must still be discovered, so it does not fit the start; this is a decision for Tyler.
- **Wolf density: closed as a method** (prey-driven Kuzyk and Hatter curve, boreal 6 to 16 per 1,000 km² as a check). Still open: U weights for horse and camel, and how to treat Bison antiquus plains where U runs past the data (the curve must not be extrapolated). Pre-contact plains wolf density was not found.
- **Hunting gain per dog: sourced, with a stand-in caveat** (tropical, with rifles). The mapping of local prey to the "small, hiding" class is ASSUMPTION.
- **Still unsourced:** wariness inheritance, warmth and warning effects, guard-dog cut to store raids, early dog weight.
- **Lupo 2017** (when dogs raise hunting returns) and the original Janssens 2018 paper were not read in full.
- **Rabies from dog and wolf bites** uses design 15's provisional bite-to-disease rates (limb about 5%, head or neck about 45%), still ASSUMPTION.
- **Marsh et al. 2026** is very recent; read through an abstract only.
- **Conflict check:** refuse and lean-meat surplus depend on design 11's protein ceiling and design 21's spoilage; scavenger raids on caches are now one mechanism owned by design 21 (section B2); this design only feeds it guard and loose-dog effects.
- **Hours budget (B1):** the 30% of hunt time lost to chases with dogs must come out of the hunter's daily hours, so dog-keeping has a time cost as well as a food cost.

**Remaining gaps after research pass 2:** start dog numbers; horse and camel U weights; pre-contact plains wolf density; wariness inheritance; warmth, warning and guard effects; early dog weight; Lupo 2017.

### Changed in research pass 2
- **Wolf density:** "not set" replaced by the prey-driven curve 5.40U − 0.166U² (Kuzyk and Hatter 2014) with the boreal 6 to 16 per 1,000 km² check (Serrouya 2015); map totals 310 to 1,280 wolves (ESTIMATE). Pack sizes, territories, kill rates, deep-snow effect and growth limits added.
- **Dogs and hunting:** "not set" replaced by Koster 2008 numbers: kg per hunter-hour (1.04, 1.33, 2.39; without tapir 0.90, 1.03, 1.03), up to 9 times more small-prey encounters, no change for deer-sized prey, 30% vs 7% of time in chases. The mechanism now says dogs change which prey are met and cost time, not that they add food for free.
- Dogs at start moved to Decided (C1).
- Wolf parasite shares added (Trichinella 52%, Echinococcus 42%) and the dog offal route noted.
