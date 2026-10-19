# 10. Sleep, injury recovery, and care for the weak or disabled

## 1. What it is

Every person needs a block of sleep each night, and that sleep eats into the hours left for work, talk and play. People also get hurt: they fall, get cut, get gored on a hunt, or break bones. A hurt person works less or not at all for days to months, and some never fully recover. Whether anyone feeds, carries or tends them is not a rule. It falls out of who they are bonded to, who owes them, and each carer's temperament.

## 2. Why it matters to the sim

- **Without sleep as a time cost**, people have 24 working hours. Winter nights (long) and summer nights (short) then make no difference to work, and the evening fire hours that feed talk, teaching and story (file 13) do not exist.
- **Without injury**, hunting has no hidden price, old hunters never slow down, and the band never faces the hard choice of moving camp with someone who cannot walk.
- **Without care that can fail**, either everyone is always saved (too kind, numbers too high) or nobody is (too cruel). Real archaeology shows both survival with severe disability and, by implication, many who did not survive. Over generations, bands whose people are bonded and kind should keep more skilled elders alive; that should change how much knowledge survives (L6), not because we told it to.

## 3. Mechanism

### 3a. Sleep (each person, each night)
1. Each person holds `sleep_debt` in hours (starts 0).
2. At the day tick, the sim computes **night length** from latitude (decided: 52 N) and day of year (standard sun formula). People fall asleep about 3.3 h after sunset and wake about 1 h before sunrise (Yetish 2015), so the **sleep window** is that span. Warning: this rule was measured at 2 to 20 degrees from the equator. At 52 N it gives a window of only about 3 h at midsummer and about 12 h at midwinter (see table and open problem 1), so it cannot be used unchanged.
3. Sleep actually gained = the window, minus disturbances. Disturbances come from the body and the camp, not from a dial: cold below shelter comfort, empty stomach, a sick or nursing infant waking the mother, grief (file 13), night fire-tending or guard duty the person chose.
4. Need is about 6.4 h of actual sleep (Yetish range 5.7 to 7.1 h). Shortfall adds to `sleep_debt`; extra sleep pays it off (capped at 0).
5. **Awake hours** for the day = 24 minus time spent in the sleep window. This is the person's **hours budget** (decided: anyone can do any job, and how they split the day is learned from experience, never assigned). Work tasks draw from it; what is left is free time (fire talk, play, craft, exploring: file 13).
6. Debt effect: work output and injury risk scale with debt (numbers are ASSUMPTION, see table). Rare short naps happen only in hot afternoons and repay a little debt.

### 3b. Injury (each person, each working day)
1. Each task carries a **hazard per hour of exposure** for each injury type: fall (slope, ice, climbing for honey or eggs), cut (knapping, butchering), animal wound (hunting large game at close range), fracture (falls on hard ground, large animal), burn (fire work), drowning (water and ice crossings).
2. Hazard is raised by things that physically raise it: tiredness (`sleep_debt`), darkness, ice season, steep cells, prey size, and boldness choosing closer range. It is lowered by skill (soul tally) and by tools such as spears that keep distance.
3. An injury writes to the person: `injury_type`, `severity` (0 to 1), `day_hurt`, `mobility` (can walk, can walk slowly, cannot walk), `work_capacity` (0 to 1), and an `infection_risk` for open wounds.
4. **Healing runs on the body's clock.** Soft cuts close in days; a broken bone forms callus over weeks and regains most strength in about 3 months (sources below). Healing is slowed by hunger, cold, sickness and movement of the broken part. A fracture with no progress by 6 months becomes a **nonunion**: the person keeps a permanent `work_capacity` loss. A bent heal (**malunion**, a bone that knits crooked) also leaves a permanent loss.
5. Open wounds roll for infection until closed. The chance per wound is anchored to measured rates: about 3% for a cleaned cut, 1 to 15% in trials without antibiotics (all cleaned), about 2 times higher if dirty, about 3 times higher on the legs or for cuts over 5 cm (section 5). An open fracture (bone through skin) without care is fatal about half the time (pre-antisepsis records). Infection feeds the existing sickness system (L4).
6. Old injuries never fully vanish. A healed fracture leaves a lifelong flag that matters for later age and work (Tsimane men with spine fractures quit hunting far more often).

### 3c. Care (emerges, never commanded)
This section owns the act of caring: who chooses to tend, the hours, the food shared, and carrying. Medical techniques (wound cleaning, splinting, remedies) and their effects are owned by design 16; a carer who knows one applies it inside the "tend X" task.
1. A hurt or disabled person has **needs others can see**: food they cannot fetch, water, warmth, wound tending, and, if they cannot walk, carrying when the band moves.
2. Each day, people who know the hurt person (inner and middle bond rings, kin) score a **"tend X"** task through the normal task utility. The score reads only things the person already holds: relatedness, bond opinion, the favour ledger (has X helped me before?), the person's own kindness and patience, and their own hunger and workload. No band-wide rule says "care for the injured".
3. Tending costs the carer real hours (removed from their awake time) and real food shared from their household store.
4. **Moving camp** is where care gets expensive. If someone cannot walk, each member weighs: carry them (energy and slower march), stay behind with them (lose the band), delay the move (eat out the current catchment), or leave them. The band's move decision (L7) then reads how many people want to delay. The outcome is whatever those choices add up to.
5. What others **saw** feeds memory and reputation (file pattern P18 in sim-believable-human-behaviour). Someone seen abandoning kin may lose standing, but only if the band has formed a sharing norm. Ache hunters say fear of their own future disability is a reason they keep to need-based sharing (cited in Stieglitz 2019), so self-interest can also support care.
6. Splinting and tooth care are **known at start** (decided). Like any skill they are held per person, taught, and can be lost if every holder dies untaught. Their effect on heal time and malunion is defined in design 16 (sections 3.4 and 3.5), not here.

### What each thing holds
- Person: `sleep_debt`, injury list (type, severity, day, mobility, capacity, infection risk), lifelong old-injury flags.
- Band: nothing new except reading members' mobility in the move decision.
- Cell: slope, ice flag, prey size already exist; drowning needs a "crossing" flag on water cells.

## 4. Plugs into

| Layer or strand | Reads | Writes |
|---|---|---|
| L1 Clock | day of year, latitude (night length) | none |
| L2 Land | slope, ice season, water crossings | none |
| L4 Bodies | hunger, cold, sickness (slow healing) | injury state, `work_capacity`, infection into sickness, death |
| L5 Minds | bonds, kindness, patience, boldness, memory | memories of injury, of care given or refused |
| L6 Knowledge | splinting (known at start), wound cleaning if discovered | skill use |
| L7 Society | favour ledger, norms, move decision | delayed or split moves, reputation |
| Energy strand | carer's food and hours | carrying cost |
| Space strand | march speed with a carried person | slower moves |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Actual sleep per night, foragers | 5.7 to 7.1 h | SOURCED | Yetish et al. 2015 (Hadza, San, Tsimane, actigraphy), https://teams.semel.ucla.edu/sites/default/files/publications/15_hunter-gatherer_yetish_siegel_et_al_final_version_0.pdf |
| Sleep window (onset to wake) | 6.9 to 8.5 h | SOURCED | Same, Table S2 |
| Winter vs summer sleep | about 53 to 56 min longer in winter | SOURCED | Same |
| Sleep onset | about 3.3 h after sunset (group means 2.5 to 4.4 h) | SOURCED | Same |
| Wake time | about 1 h before sunrise (Hadza, Tsimane) | SOURCED | Same |
| Afternoon naps | about 3% of days in summer (up to 22% by visual scoring), none in winter; about 32 min | SOURCED | Same |
| Regular sleep trouble | 1.5% (falling asleep), 2.5% (staying asleep) | SOURCED | Same |
| Sleep need used by sim | 6.4 h actual | ESTIMATE | Middle of 5.7 to 7.1 h above: (5.7 + 7.1) / 2 = 6.4 |
| Night length at 52 N (sunset to sunrise) | about 7.3 h (midsummer) to 16.3 h (midwinter); 11.8 h at equinox | ESTIMATE | Standard sunrise equation with 0.833 degree refraction: day length 16.7 h (June), 7.7 h (December); night = 24 minus day |
| Sleep window from the Yetish rule at 52 N | about 3.0 h (midsummer) to 12.0 h (midwinter) | ESTIMATE | Night length minus 3.3 h (onset after sunset) minus 1 h (wake before sunrise). Falls outside the measured 6.9 to 8.5 h window both ways, so the rule does not carry to 52 N (open problem 1) |
| Work output per hour of sleep debt | minus 3% per hour of debt, floor 60% | ASSUMPTION | No forager data read. Modern sleep-loss studies not read in this pass. Test sensitivity. |
| Injury risk multiplier from debt | x(1 + 0.05 per hour of debt) | ASSUMPTION | Same gap |
| Hadza adult work week (all work incl. processing, upkeep, making) | men 44.3 h, women of childbearing age 44.9 h, postmenopausal women 49.7 h | SOURCED | Hawkes, O'Connell, Blurton Jones 1997, Table 1, https://content.csbs.utah.edu/~hawkes/Hawkes_al97HadzaTimeAllocationGrams%20CA.pdf |
| Free awake hours per day | about 10 h | ESTIMATE | 24 minus 7.7 h sleep window (middle of 6.9 to 8.5) minus 44.3/7 = 6.3 h work = 10.0 |
| Days unable to work, Tsimane | about 10% of all days | SOURCED | Gurven et al. 2012, as cited in Stieglitz et al. 2021, https://cdn.elifesciences.org/articles/62883/elife-62883-v2.pdf |
| Adults bedridden at least once in 3 months, Tsimane | about 75% | SOURCED | Same |
| Days men cannot forage, Yora | 11% | SOURCED | Sugiyama and Chacon 2000, as cited in Stieglitz 2021 (same URL) |
| Shiwiar with an impairment stopping work for 1 month | over 60% of individuals | SOURCED | Sugiyama 2004, as cited in Stieglitz 2021 (same URL) |
| Spine (thoracic) fracture, age 40+, Tsimane | men 36%, women 19% (US: 11%, 11%) | SOURCED | Stieglitz et al. 2019, https://cdn.elifesciences.org/articles/48607/elife-48607-v1.pdf |
| Men who stopped hunting, fracture vs none | 38% vs 13% | SOURCED | Same |
| Unable to walk a full day, fracture vs none | 69% vs 38% | SOURCED | Same |
| Hunting lost to a spine fracture | about 261 kcal/day average (ages 40 to 74), peak 481 | SOURCED | Same |
| Deaths from violence plus accidents, 3,328 forager deaths | about 20% (illness 70%, degenerative 9%) | SOURCED | Gurven and Kaplan 2007, https://gurven.anth.ucsb.edu/sites/secure.lsit.ucsb.edu.anth.d7_gurven/files/sitefiles/papers/GurvenKaplan2007pdr.pdf |
| Accident share of deaths, all foragers pooled | 8.1% (violence 12.5%: homicide 6.3%, war 5.2%) | SOURCED | Same, as read in research pass 2 (R6) |
| Accident share of deaths by group | Ache pre-contact 13.1%; Hadza about 1%; other groups 4 to 13% | SOURCED | Same (table text garbled, read with care) |
| Accident kinds listed | falls, drowning, animal attack, poisoning, burns, getting lost | SOURCED | Same |
| Adult death rate, foragers | about 1% per year from maturity to about 40, doubling every 7 to 10 years after | SOURCED | Same |
| Hazard per hour for each task and injury type | not found | ASSUMPTION | Still not found after research pass 2 (R6 gap 9). Owner must accept openly guessed starting hazards, then check results against the yardsticks in section 7 (days unable to work, accident share of deaths). Using those yardsticks to set the hazards would be tuning |
| Modern flint knappers who hurt themselves "often" or more | about 47% (every time 12.7%, very often 17.9%, often 16.2%); never 2.3% | SOURCED | Gala, Lycett, Bebber, Eren 2023, "The Injury Costs of Knapping", American Antiquity, https://core-prod.cambridgecore.org/core/product/38646F8580956D68F2AFFDD9C98DD8B4/core-reader. Modern hobbyists, 87% wear eye protection, so a stand-in for direction and injury kind only |
| Knappers who ever needed medical care for it | 23.1% (40 of 173), over a mean of 16.7 years knapping | SOURCED | Same |
| Knapping injury kinds | 687 injuries; cuts over 30%; fingers and hands most common; flake in eye reported by 20.2% of people | SOURCED | Same |
| Inflammation phase of a fracture | done by about 7 days | SOURCED | https://en.wikipedia.org/wiki/Bone_healing |
| Callus peak | about day 14 | SOURCED | Same |
| Callus visible, adult | about 6 weeks | SOURCED | https://en.wikipedia.org/wiki/Bone_fracture |
| Strength regained | about 80% by 3 months | SOURCED | Same |
| Full remodelling | up to 18 months (other page: 3 to 5 years) | SOURCED | Same; Bone healing page. Sources differ. |
| Nonunion threshold | no progress by 6 months | SOURCED | Bone healing page |
| Infection, open fracture | about 30% (with modern care) | SOURCED | Bone fracture page |
| Open fracture death, before antisepsis | about 50% | SOURCED | JBJS OrthoBuzz 2016, "JBJS Classics: Antibiotics and Open Fractures", http://orthobuzz.jbjs.org/2016/03/22/jbjs-classics-antibiotics-and-open-fractures/ (historical summary, Hippocrates to after the US Civil War). Used as the no-care death chance for an open long-bone fracture. Replaces the earlier "higher" ASSUMPTION |
| Closed long-bone fractures healing crooked, with splinting | about 7% (3 of 45) | SOURCED | "Success of long bone fracture healing in ancient Egypt", Acta Med Hist Adriat, https://ojs.srce.hr/amha/article/view/19356 (abstract). Old Kingdom Giza farmers, not foragers; a stand-in. Crooked heal gives a permanent work loss |
| Infection of cleaned and closed cuts | 2.6% overall; legs 7.6%; cuts over 5 cm 6.7%; dirty wounds about 2 times the risk | SOURCED | Quinn, Polevoi, Kohn, Emerg Med J 31(2):96, https://emj.bmj.com/content/31/2/96 (abstract). Modern emergency care; understates a forager wound |
| Infection of cuts in trials with no antibiotics | 1.1% to 15% across 5 trials | SOURCED | BestBETs, https://bestbets.org/bets/bet.php?id=1037. All wounds were cleaned and closed, so still an understatement |
| Infection of an uncleaned, unclosed wound | not found | ASSUMPTION | R6 gap 10. Sim uses the trial range above times the 2x dirty factor until sourced |
| Cut or minor wound off work | 3 to 10 days | ASSUMPTION | No forager source read |
| All-day carry limit | about 20% of body mass; burst about 40% | SOURCED | research/2026-10-14-sim-survival-numbers.md 1.4 (Lloyd 2010 and others) |
| Extra oxygen cost of 15 to 20% body-mass load | about 20 to 21% | SOURCED | Same, Lloyd et al. 2010 |
| Carriers for a 50 kg adult over a day | 3 (litter or turns) | ESTIMATE | 50 kg / (20% x 55 kg = 11 kg) = 4.5 carrier-loads; at the 40% burst limit, 50 / 22 = 2.3, so 2 to 3 sharing in turns. Carrier body mass 55 kg and carried adult 50 kg are ASSUMPTION (typical forager adult, no source read) |
| March speed carrying someone | 60% of normal (about 6.6 km/day vs 11) | ASSUMPTION | No source; physics.py has 11 km/day band move |
| Hours a fully dependent person needs from others | 2 to 4 h/day (feeding, washing, turning, water) | ASSUMPTION | Man Bac source lists the tasks but gives no hours |
| Neanderthal specimens with healed major trauma | 79 to 94% | SOURCED | research/2026-10-14-sim-era1-stone-to-neolithic.md M1 |
| Man Bac Burial 9 (Vietnam, about 3,500 to 4,000 years ago) | paralysed from congenital spine fusion, lived at least 10 years, died about 25; needed help to eat, drink and stay clean | SOURCED | https://www.nbcnews.com/id/wbna32318818 (Tilley and Oxenham) |
| Romito 2 (Italy, burials 18,000 to 11,000 BP) | dwarfism with limited arm movement, reached late adolescence | SOURCED | https://en.wikipedia.org/wiki/Romito_Cave |
| Shanidar 1 (Neanderthal, aged about 30 to 45) | face blow, likely deafness, withered arm, healed leg breaks | SOURCED | research/2026-10-14-sim-era1-stone-to-neolithic.md M1 |

## 6. Cost and performance

- Sleep: 1 float per person, a few operations per day. Night length is one lookup per band per day. Cheap.
- Injury: one hazard check per working person per day (the task is already chosen). An injury record is about 12 bytes; most people have none.
- Care: the "tend X" score is only computed for people who know an injured person, so it scales with injuries, not with band size squared.
- Move-with-invalid is the only expensive moment, and it is rare.
- Lock-in risk: storing injuries as a list per person is flexible. Avoid hard-coding injury types into task code; keep a small table of type, hazard source, heal clock.

## 7. Test / yardsticks (check only, never tune)

| Check after a run | Real-world range |
|---|---|
| Share of adult person-days unable to work | about 10% (Tsimane), 11% (Yora men) |
| Accidents as share of deaths | about 1% (Hadza) to 13% (pre-contact Ache), 8.1% pooled; with violence, about 20% overall |
| Adult death rate age 20 to 40 | about 1% per year (all causes) |
| Long-bone fractures that heal crooked | about 7% with splinting (Giza stand-in); higher if splinting knowledge is lost |
| People 40+ carrying a healed fracture flag | spine alone: men about 36%, women about 19% (Tsimane); all-bone rate unknown |
| Mean sleep per night, winter vs summer | 5.7 to 7.1 h, winter about an hour longer |
| At least some people living 5+ years with a severe disability | Man Bac, Romito 2, Shanidar 1 show it happened; frequency unknown |
| Care should vary between bands | bands with more kin ties and kinder people should keep more disabled members alive; if every band does the same, care has become a hidden rule |

## 8. Open problems for the owner

1. **NEW: the sleep window rule breaks at 52 N.** The Yetish rule (asleep 3.3 h after sunset, up 1 h before sunrise) gives about 3 h of window at midsummer and 12 h at midwinter. Both are outside anything measured. Yetish found sleep timing followed the night-time temperature drop, not light alone, but no study of foragers at 50 N or higher was read. Decision needed: (a) cap the window at the measured 6.9 to 8.5 h with sleep shifted into the darkest, coldest hours (ASSUMPTION), or (b) fund a search for northern sleep data (Inuit or Sami actigraphy). Until then, option (a) is the safer stand-in, tagged.
2. **Hazard rates by task are still guesses.** Research pass 2 found no per-hour or per-year rates. It did add checks: days unable to work (10 to 11%), accident share of deaths (8.1% pooled), adult death about 1% a year to 40, and a modern knapper survey. Likeliest sources if more search is funded: Hill and Hurtado 1996 (Ache), Sugiyama 2004 (Shiwiar), Bennett et al. 1973 (Hadza injuries).
3. **Sleep-debt effects are guesses.** Modern sleep-loss science exists but was not read; it is also mostly on students and shift workers.
4. **Current code conflicts.** sim.py sets `injured = 15` days and `health -= 0.3` on a hunting injury, and `injured = 20` after a fight, all UNTAGGED in the ledger. These should be replaced by the type-and-heal-clock model.
5. **Wording risk:** reputation loss for abandoning someone must only apply if a sharing norm has emerged in that band. Otherwise it would be a disguised "care rule".
6. **Uncleaned wound infection** has no source; every trial cleaned and closed the wound. Pre-1940 war surgery records are the next place to look.

Decided (moved out of open problems):
- Latitude: 52 N.
- Splinting and tooth care: known at start, can be lost if untaught.
- Day model: hours budget, open to everyone, split learned from experience.

### Changed in research pass 2
- Open fracture without care: "higher than 30%" (ASSUMPTION) became about 50% death (SOURCED, pre-antisepsis).
- Added cut infection rates (2.6% cleaned; 1 to 15% no-antibiotic trials; dirty x2; legs and long cuts about x3).
- Added crooked-heal share with splinting about 7% (Giza stand-in).
- Added pooled accident share 8.1%, adult death about 1% a year, and the knapper injury survey.
- Added night length at 52 N and found the Yetish sleep window rule does not transfer (new open problem 1).
- Splinting changed from "nobody knows it at start" to known at start (Tyler's decision C3).
