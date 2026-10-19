# Design 14: Crowd diseases once settlements get big (DRAFT, not locked)

Layer: L4 Bodies, with the disease and water strands. Replaces the single generic "sickness" in sim.py with named germs whose behaviour comes from their biology.

## 1. What it is

A "crowd disease" is an infection that makes people immune for life after one bout and runs fast (days, not years). Measles is the classic case. Such a germ burns through everyone it can reach, then has nobody left to infect, so it only survives where enough babies are born to keep feeding it. That minimum population is called the critical community size (CCS). This design also covers dirt-borne illness from human waste, which rises with how long a camp or village stays put, and the germs that come from living beside animals.

## 2. Why it matters to the sim

- Without it, farming and villages look like pure gain. In reality, sedentary life brought worms, dysentery and later epidemics. Leaving it out would let villages grow without the real brake that slowed them.
- The rule "move every month or so" (Binford mean camp stay about 35 days) has a hidden health payoff. If waste does not build up, the sim cannot show why mobile bands stayed healthier, and why villages got sicker the longer they stood.
- Over generations, a world with crowd diseases shows: long quiet spells, then sudden epidemics when a germ arrives from outside or jumps from animals; age-patterned deaths (children in endemic places, everyone in places that have not seen the germ for a generation).
- The current sim.py uses `crowd = (n - 25) / 25`, a typed threshold. That is a dial and should go.

## 3. Mechanism

### 3.1 Each germ is a record of biology, not a script

Each germ type carries only real traits:

| Trait | Example (measles) |
|---|---|
| Route | breath, close contact (or: faecal-oral, waterborne, vector, animal-only) |
| Latent days (infected, not yet infectious) | about 8 |
| Infectious days | about 5 |
| Immunity after recovery | lifelong |
| Hides in the body and reactivates? | no (yes for the chickenpox/shingles virus) |
| Animal reservoir | none once fully human |
| Survival outside the body | not needed for measles; days to years for gut germs and worm eggs |
| Death rate when sick, by age and body state | read from the disease tables already in the Project |

### 3.2 Person-level states (the standard SEIR chain)

Each person, for each germ that is present in the world, is in one state: **S**usceptible, **E**xposed (latent), **I**nfectious, **R**ecovered and immune. Plain words: not had it, caught it but not spreading yet, spreading it, immune. Most people in most bands hold "S" for germs that have never reached them. Store only non-S states to save memory.

Each day:
1. For each infectious person, count real contacts that day: same hearth, same task group, visitors, barter meetings, gatherings. Contact lists already exist in L5/L7.
2. Each contact with a susceptible person transmits with a per-contact chance. That chance is derived from R0 (people one case infects in a fully susceptible group) divided by contacts per infectious period. It is not a free number. See the table.
3. Exposed people move to infectious after the latent days, then to recovered (or dead) after the infectious days. Death chance comes from the germ's death rate, scaled by the existing L4 body state (hunger, thirst, age) and by whether anyone is bringing food and water.

### 3.3 The CCS is never typed in. It falls out of births

A germ with lifelong immunity needs a steady flow of new susceptibles. In this world the only source is births (plus newcomers). If an infection chain breaks (zero infectious people on a day), the germ is gone from that group. It returns only by import (a visitor, a returning barter party, a jump from animals). So:

- In a band of 40, the germ sweeps through in weeks and then dies out. Nothing tells it to.
- In a linked network of villages, it can survive by hopping between places, which is called the rescue effect.
- Whether a region reaches the measles CCS depends on real births and real contact, not a threshold.

### 3.4 Which germs need crowds and which persist in small bands

| Germ behaviour | Persists in a band of 30 to 50? | Why (biology) | Examples |
|---|---|---|---|
| Fast, lifelong immunity, humans only | No, fades out | Runs out of susceptibles | measles, rubella, whooping cough, mumps, smallpox |
| Hides in the body and reactivates later | Yes | An old person can reactivate it and infect babies decades later | chickenpox virus (shingles), herpes viruses |
| Chronic or slow, no lasting immunity | Yes | Infected people stay infectious for months or years | gut worms, lice, yaws, staph |
| Animal reservoir | Yes, regardless of human numbers | Animals keep it alive | tularemia, trichinella, rabies (see design 15) |

At the start (12,000 to 10,000 years ago), only the last three rows should exist in the world. Crowd germs must come from animal spillover later or never.

### 3.5 Faecal contamination grows with time and people

Each cell holds a **waste load** for each gut germ: eggs, cysts or bacteria.

1. Each day, each person adds faeces (about 128 g wet) to the cell they live in, or to a latrine cell if one exists. A carrier adds germs in proportion.
2. Each germ in the load **ages**. Some need time in soil before they can infect (roundworm eggs: up to about 2 weeks). Each dies off at its own rate (roundworm eggs up to 6 years; Giardia cysts about 3 months in cold water).
3. Rain and slope move part of the load downhill into water cells (L2 already has rivers and lakes).
4. People drinking from or washing in a cell take in a dose. The chance of infection comes from that germ's dose-response (Giardia: a few cysts are enough).

What emerges, with no rule saying so:
- A band that leaves before eggs ripen (about 2 weeks) leaves most of its worm risk behind. A band that stays 35 days starts catching its own worms near the end. A village that stays 50 years sits on a growing pile of eggs that last for years.
- Load scales with **people × days stayed**, minus die-off, so a bigger, older settlement is sicker. Latrines, upstream water, wells and boiling (if discovered) cut the dose, through physics.
- Returning to an old campsite within months brings back the risk.

### 3.6 What changes when people live beside animals

- **Dogs** (decided: some bands start with dogs, design 22): share food and space. They carry Echinococcus tapeworm eggs (design 15; 42% of regional wolves carry the adult worm, Schurer et al. 2014) and their own morbilliviruses (germs in the measles family, such as distemper).
- **Wild animals already foul the water.** A watershed study found Giardia in 65% of small-rodent droppings, with no difference between places people used heavily and places they never used (Pacha et al. 1987). So a "pristine" pond is not clean water at the start; human waste adds to an animal load that is already there (design 15).
- **Herded or penned animals** (if domestication is discovered): each species holds a list of animal germs (Wolfe stage 1 and 2: "in animals, sometimes infects people, does not spread person to person"). Each day of close contact (milking, birthing, sharing a house, butchering) gives a spillover chance. Most jumps go nowhere. Rarely a germ gains person-to-person spread and becomes a new human disease.
- **Animal products and dust** carry anthrax and Q fever. Brucellosis belongs here only once livestock are kept: the bison brucellosis known today came from cattle in the 1920s (design 15). Stored grain draws rodents, which carry their own germs and fleas.
- Herds also bring more contact with wild animals, because the herd acts as a bridge (Wolfe 2007).

Germ evolution (a jump becoming a human crowd disease) is the hardest part to source. See Open problems.

## 4. Plugs into

| Layer or strand | Reads | Writes |
|---|---|---|
| L2 Land | slope, rain, rivers, lakes, temperature | waste load moved into water cells |
| L3 Living nature | animal species present, herd sizes | spillover events |
| L4 Bodies | age, hunger, thirst, existing sickness | infection state, death, days unable to work |
| L5 Minds | daily contacts, memory | memories of epidemics, "this water made us sick" |
| L6 Knowledge | latrine, well, boiling, pottery | lower dose by physics |
| L7 Society | visits, barter, gatherings, marriage moves | carries germs between groups |
| L8 Settlement | how long a site has stood, population, latrines | waste load per cell |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Measles critical community size | about 250,000 to 500,000 people | SOURCED | Conlan et al. 2009, J R Soc Interface (abstract): https://rohanilab.ecology.uga.edu/wp-content/uploads/2013/12/Conlan_etal_2009.pdf |
| England and Wales estimate | 250,000 to 300,000 (Bartlett 1957) | SOURCED | Same, introduction |
| Island estimate | above 500,000 (Black 1966) | SOURCED | Same; also https://en.wikipedia.org/wiki/Epidemiology_of_measles (says about 250,000) |
| Older textbook figure | about 1,000,000 (Cockburn) | SOURCED | Armelagos, Barnes and Lin 1996: https://moodle2.units.it/pluginfile.php/315068/mod_resource/content/0/Disease%20in%20Human%20Evolution-%20The%20Re-Emergence%20of%20Infectious%20Disease%20in%20the%20Third%20Epidemiological%20Transition.pdf |
| Measles latent / infectious period | about 8 / about 5 days, tightly spread | SOURCED | Conlan et al. 2009 |
| Measles, rubella, whooping cough need | "several hundred thousand" people | SOURCED | Wolfe, Dunavan and Diamond 2007, Nature: https://pmc.ncbi.nlm.nih.gov/articles/PMC7095142 |
| Measles split from cattle rinderpest | about 528 BCE (range 1174 BCE to 165 CE) | SOURCED | Düx et al. 2020 Science, via https://www.aaas.org/news/measles-diverged-cattle-infecting-relative-earlier-thought |
| Cities first passed about 250,000 | about 300 BCE | SOURCED | Same |
| Crowd germs linked to domestic animals | diphtheria, flu A, measles, mumps, whooping cough, rotavirus, smallpox, TB | SOURCED | Wolfe et al. 2007 |
| What lets a germ persist in small groups | animal reservoir, incomplete or short immunity, slow or chronic course | SOURCED | Wolfe et al. 2007 |
| Germs of early small groups | lice, pinworm, yaws; zoonoses: tularemia, trichinosis, leptospirosis, others | SOURCED | Armelagos et al. 1996 |
| Chickenpox virus lies dormant for years or decades | yes | SOURCED | https://en.wikipedia.org/wiki/Robert_Edgar_Hope-Simpson |
| R0 measles; smallpox; flu | 12 to 18; 3.5 to 6; about 1.3 | SOURCED | Project doc research/2026-10-14-sim-survival-numbers.md, section 6.1 |
| Faeces per person per day | 128 g wet (median) | SOURCED | Rose et al. 2015, quoted at https://forum.susana.org/wastewater-characterisation/13521-characterization-of-feces-and-urine-review-paper-cranfield-university-2015 (paper itself not opened) |
| Waste left by a band of 40 in one 35-day stay | about 179 kg | ESTIMATE | 40 × 0.128 kg × 35 days |
| Roundworm eggs: time in soil to become infective | up to about 2 weeks | SOURCED | PHAC Ascaris data sheet: https://www.canada.ca/en/public-health/services/laboratory-biosafety-biosecurity/pathogen-safety-data-sheets-risk-assessment/ascaris-pathogen-safety-data-sheet.html |
| Roundworm egg survival in soil | up to 6 years (mild climate); 40 days at -18 to -27 C | SOURCED | Same |
| Giardia cysts in cold water | nearly 3 months | SOURCED | https://en.wikipedia.org/wiki/Giardiasis |
| Giardia dose needed | "only a few" cysts | SOURCED | Same |
| Foragers vs farmers, worm load | foragers carried fewer helminths; worm levels rose before one village was abandoned | SOURCED | Reinhard, Hevly and Anderson 1987: https://digitalcommons.unl.edu/natresreinhard/6 |
| Sedentism and waste near water | raised parasite spread | SOURCED | Armelagos et al. 1996 |
| Handwashing / sanitation / closer water | about 48% / 36% / 17% less diarrhoea | SOURCED | Project doc sim-survival-numbers.md, 6.3 |
| Births per year, band of 40 | about 2 (about 50 per 1,000) | ESTIMATE | Project doc sim-survival-numbers.md, 5.2 |
| Average measles cases alive at once if it were endemic in a population P | P × 0.05 births/yr ÷ 365 × 5 days | ESTIMATE | Every birth eventually becomes one case; cases alive = cases per day × infectious days |
| Same for the whole start world (about 400 people) | about 0.27 at any time (chain breaks at once) | ESTIMATE | 400 × 0.05 ÷ 365 × 5. The 400 start population is ASSUMPTION (about 10 to 13 bands of 30 to 40; band count not yet fixed) |
| Same for 300,000 people | about 205 at any time | ESTIMATE | 300,000 × 0.05 ÷ 365 × 5 |
| Region population at Iceland 1703 density (0.49/km²) | about 23,700 | ESTIMATE | 48,400 km² (220 km × 220 km, decided map) × 0.49 (density from project doc sim-pass3-density-by-stage.md) |
| Region population at Sweden 1750 density (4.0/km²) | about 194,000 | ESTIMATE | 48,400 × 4.0 |
| Giardia in wild small mammals of a watershed | 65% (469 of 722) of rodent droppings; same in human-free and heavily used areas; also in elk and beaver droppings (no beaver share) | SOURCED | Pacha et al. 1987, Appl Environ Microbiol (abstract), via research pass 2 R7: https://europepmc.org/articles/PMC203912 . Washington Cascades, a stand-in region |
| Giardia antibodies, subsistence-hunting people | 19% (men 21.8%, women 15.5%) | SOURCED | Miernyk et al. 2019 (abstract), via R7: https://europepmc.org/articles/PMC10874833 . Modern Alaska; lifetime exposure, yardstick only |
| Cell size | 128 m (about 1.6 ha) | Decided | Tyler, decisions A1. Waste load is still stored per square metre so it survives any later change |
| Spillover chance per human-animal contact-day | not set | ASSUMPTION | No source read gives a rate. Needs research or an honest guess (see Open problems) |
| Share of a cell's waste load washed into water per rain day | not set | ASSUMPTION | Needs a hydrology source. Research pass 2 did not cover it. Real daily weather (decision B2) now supplies the rain days; only the washed-off share is missing |
| Germs and travellers arriving across the open map edge | not set | ASSUMPTION | Decision A5 makes the edge open with modelled outside populations "at researched rates", but no arrival rate was researched in pass 2 |

The ESTIMATE rows show why no threshold is needed. The birth arithmetic alone says that a world of a few hundred people cannot hold measles, and a region of 48,000 km² stays near or below the CCS even at 1750 European densities. Crowd diseases should mostly arrive from outside or not at all.

## 6. Cost and performance

- Per person: one small record per active germ (state plus day counter). Store only non-susceptible states. A world of 500 people with 5 germ types is a few kilobytes.
- Transmission uses the contact lists L5 already builds. Cost is roughly (infectious people × contacts) per day, which is near zero most days.
- Waste load: a few numbers per occupied cell, decayed each day. Only cells with people or recent people need updating. Use a "last touched day" stamp and decay lazily when read (cheap).
- Lock-in risk: cell size is now decided at 128 m, but waste load should still be stored in grams per square metre, not per cell, so a later change does not break it.
- Open map edge (decision A5): the outside populations can be summary records (size, which germs they currently carry, how often they send travellers). They cost almost nothing until a traveller crosses the edge.
- Expensive later: germ evolution (new human germs from animals) and many villages linked by travel. Start with fixed germ types; add evolution only if the owner wants it.

## 7. Test / yardsticks (check after a run, never tune to these)

- A fully human, lifelong-immunity germ introduced into one band should die out within one or two outbreaks. If it persists in a world of a few hundred people, the code is wrong.
- Mobile bands should show fewer gut-worm infections than a village of the same size. Reinhard 1987 is the comparison.
- Worm prevalence in a village should climb with years of occupation (Reinhard: rising before abandonment).
- Iceland comparison: 1707 smallpox killed about one third of an isolated population of about 50,000 that had not seen it for a while (project doc sim-pass3-density-by-stage.md). A germ arriving after a long gap should hit all ages.
- Endemic setting: deaths fall mainly on children (Sweden smallpox 8 to 10%, mostly children; project doc sim-survival-numbers.md 6.2).

## 8. Open problems for the owner

1. **Outside world. Decided:** open map edge with modelled outside populations that send travellers, goods and germs at researched rates (Tyler, decision A5). Still open: the arrival rates and the germ load of those outside groups were not researched in pass 2, so they stay ASSUMPTION. The outside groups must follow the same biology: at 12,000 to 10,000 years ago they are also small forager networks and cannot hold crowd germs either. A scripted epidemic is still not allowed.
2. **Germ evolution has no sourced rate.** Wolfe 2007 describes the five stages but gives no per-contact rates. Options: (a) fixed list of germs that can jump, each with an ASSUMPTION spillover rate; (b) leave crowd germs out until research finds rates.
3. **Waste-to-water transfer** needs a hydrology number. Currently ASSUMPTION.
4. **Measles itself is anachronistic** before about 500 BCE (Düx 2020). Use "measles-like" germ traits for any crowd germ, and say so in the viewer.
5. **Conflict with sim.py:** the current sickness uses invented numbers (`0.12 * k / n`, `crowd = (n - 25) / 25`, sick length 8 to 20 days, immunity 2 years). These are dials and should be replaced, not kept beside this design.
6. **Contact counts** are the real driver. If L5 contact lists are coarse (whole band equals everyone), R0 will be too high in big villages. Contacts need to come from households and work groups, not from "everyone in the settlement".
7. PMC and PubMed pages were blocked by a bot check this pass; Wolfe 2007 was read, but Keeling and Grenfell 1997 and Black 1966 were read only through Conlan 2009.
8. **Contact from the day model.** Decision B1 (hours budget, anyone can do any job) means contacts should come from who actually spent hours together that day (same task, same hearth), which fixes problem 6 at its source if L5 records it that way.

**Remaining gaps after research pass 2:** spillover rate per contact-day; waste washed into water per rain day; arrival rate and germ load across the open edge. Research pass 2 (R7) did not target crowd diseases, so the crowd-germ numbers above are unchanged.

### Changed in research pass 2
- Map area updated to 48,400 km² (220 km square, decision A2); the two density ESTIMATE rows recomputed (23,700 and 194,000).
- Open problem 1 (no outside world) moved to Decided (A5, open edge); arrival rates added as an ASSUMPTION row.
- Added: wild animals carry Giardia at the same rate in human-free areas (Pacha 1987), so water is not clean before people arrive. Added the Alaska 19% Giardia antibody yardstick (Miernyk 2019).
- Brucellosis removed from the "animal products" list for the start world: it reached North American bison from cattle in the 1920s (R7, NWT bison disease report). It can appear only with livestock.
- Dogs marked as present in some bands at start (decision C1); wolf Echinococcus share 42% added (Schurer 2014).
- Cell size 128 m (A1) and real daily weather (B2) noted where they touch waste load.
