# Design 08: Division of labour by age and sex (DRAFT, not locked)

Date 2026-10-14. Layers: L4 Bodies, L5 Minds (task choice), L6 Knowledge (skill), L7 Society (sharing). Strand: energy.

## 1. What it is
Who does which work should fall out of what each body can do on that day, never from a rule like "women gather". A person who is pregnant, nursing, carrying a baby, very young, old, or not strong enough for a task gets a lower expected return or a higher risk from that task, and picks something else. Skill that grows with practice pulls people back to what they are good at. Over time the familiar patterns appear, and so do the exceptions, such as Agta women who hunt.

## 2. Why it matters to the sim
- **Food supply and survival.** Real bands depend on two kinds of food: steady close-to-camp foods and big, risky, far-away kills. If everyone chases the same food, the band either starves in lean weeks or misses the big payoffs.
- **Children survive or not.** An infant needs milk from a nursing woman for years (births among foragers are about 3.0 to 3.3 years apart on average, 2.7 to 3.7 across groups; R3 via Kelly 2013; see Design 12). Choices that put nursing mothers at long range or high risk kill infants. If the sim ignores this, child deaths and population growth come out wrong.
- **Elders have a job.** Hadza women past childbearing forage more than 7 hours a day (below). Ache hunting returns peak near age 40, long after strength peaks at 24. Leaving age out loses grandmothers' food and skilled middle-aged hunters, both of which shape band survival.
- **No steering.** The current task score in sim.py has no sex term at all (checked: `sex` is used only for pairing and births). That is good. But it also has no body state (pregnancy, nursing, carrying), so it cannot produce any pattern. This design adds body state, not roles.

## 3. Mechanism (step by step)
**New body state per person (L4):**
- `pregnant_day` (or none): from conception to birth. Adds the sourced energy cost by trimester. Design 12 owns pregnancy, birth, milk and weaning; this file only reads those body states.
- `nursing`: list of own infants not yet weaned. Each infant needs feeding from a lactating body. Milk is physics: only a lactating person can feed an infant. Weaning is not a set age here: it emerges in Design 12 (section 3c).
- `carrying`: whether an infant is with them today (if no one else in camp can care for it).
- `strength`: **Decided (Tyler D4): drawn from real measured ranges by sex, which overlap** (sourced difference below), rising with age to a peak and then falling.
- Skills are already per person (the soul tally). Hunting skill grows with practice per task, not with age directly. The age curve that comes out is checked against Koster et al. 2020 (section 7), never fitted to it.

**New task facts (L5/L6), the same for everyone:**
- `range_km`: how far from camp the task usually takes you (gathering 3 to 6 km, hunting further, from the density research).
- `burst`: whether success needs running, throwing or drawing a bow hard (upper-body strength).
- `risk`: injury or death chance per day (charge of a large animal, falls).
- `interruptible`: can you stop and tend an infant, then carry on (gathering yes; a chase no).
- `carry_load`: what you bring back.

**Each day, task score per person (extends the existing `_decide`):**
1. **Expected return** = what the land offers (already there) times skill, times a strength factor if the task has `burst`.
2. **Carrying cost.** If carrying an infant, walking costs rise by the sourced 17 to 21%, and the extra hours eat into foraging hours. Long-range tasks lose most.
3. **Feeding tether.** If nursing and the infant stays in camp, the person must come back to feed it. The feeding gap comes from Design 12: !Kung infants nursed about every 13 minutes (Konner and Worthman 1980), about 4 bouts an hour, with a mean longest daytime gap of about 55 minutes; Ache gaps were about 30 minutes; 20 of 21 !Kung mothers also fed at night (R3, via Konner 2016). Among the Aka, 80% of mother-infant separations were under 10 minutes and about 1 in 9 lasted over an hour (Meehan and Hawks 2013, via Konner 2016). So an infant under about 5 months (before solid food, design 12) left in camp ties the nursing person to tasks with a round trip near an hour, unless another lactating person is present. These are observed gaps, not a measured safety limit; the true limit is still ASSUMPTION (see open problems). Tasks whose round trip is longer than the gap are not possible that day. If the infant is carried, a task that is not `interruptible` loses its value (you cannot stop mid-chase to feed).
4. **Risk weighed by who depends on you.** Expected loss from dying = own life plus the lives that depend on you right now (an unweaned infant dies without a lactating carer; ASSUMPTION on how often another nursing woman takes over). This is the existing Hamilton-style weighting (P11) applied to risk. A nursing mother therefore weighs a dangerous task heavier than a man of the same strength without an infant. A man whose partner nurses an infant also carries some of that weight, through the infant's dependence on the household food.
5. **Habit and skill pull** (already in sim: the soul tally bonus). Whoever has hunted most hunts best and is pulled back to it. Small early differences grow into specialisation. This is the main route by which patterns harden, and it is not a rule.
6. **Age.** Children up to about 4 are carried, not walking, on long forage walks (Ju/'hoan women walked up to 20 to 25 km carrying children; Blurton Jones via Kelly 2013, R3). Older children's `range_km` limit is short (ASSUMPTION on walking range after 4) and their skill is low, so they forage close. Elders lose strength but keep skill, so returns on skill-heavy, low-burst tasks (tuber digging, teaching, tool making, healing) stay high while chases fall off.

**What should come out (not coded, just expected):**
- Pregnant and nursing women choose short-range, interruptible tasks most days.
- Strong young adults without infants take long-range, risky chases.
- Where game is dense close to camp and hunting is interruptible (dogs, nets, forest near camp), women's hunting rises. That is the Agta case, and it must appear from the same rules.
- Middle-aged skilled hunters out-produce strong young ones.
- Women past childbearing work long hours on hard digging.

## 4. Plugs into
- **Reads:** L4 age, sex (only through pregnancy, lactation and the strength draw), energy reserve, health; L3 food by distance and type; L6 skill and tools (dogs, nets, bow change `burst` and `interruptible`); L7 who else in camp can mind an infant.
- **Writes:** L5 daily task; L4 energy spent, injury and death; L7 food into household and band stores (sharing already handles who eats).
- **Gatherings (Design 09):** big communal hunts and drives change the task facts (many hands, short burst per person, close range for drivers), so more people of all ages and both sexes join. This is how ethnographic drives involved whole families without a special rule.
- **Ritual (Design 07):** spare time comes from whatever work does not need doing; the task model decides how much spare time each person has.

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Pregnancy extra energy, trimester 1 / 2 / 3 | 85 / 285 / 475 kcal per day | SOURCED | FAO, in project `sim-pass2-energy-and-meat.md` A4. Owned by Design 12; see design 12 |
| Lactation extra energy, first 6 months | 505 to 675 kcal per day | SOURCED | Same |
| Median gap between births, !Kung | 3.7 years | SOURCED | Konner 1978 via project `sim-survival-numbers.md` 5.2 |
| Gap between births, forager mean and range | mean about 3.0 to 3.3 years; groups 2.7 (James Bay Cree) to 3.7 (!Kung) | SOURCED | Kelly 2013 Table 7-5; Marlowe via Kelly (R3). !Kung is the long end, not typical |
| Cost of walking while carrying an infant-sized load (10.6 kg baby, sling) | +17.4% back, +21.1% front, about +20% side (cost per metre) | SOURCED | [Wall-Scheffler 2022, Evol. Hum. Sci. 4:e36](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC10426031/fullTextXML) (9 women, 6 men) |
| Women carry that load more cheaply than men | significant (p = 0.011 per metre) | SOURCED | Same |
| Female upper-body strength as share of male | 50 to 60% (lower body 60 to 70%) | SOURCED | Nuzzo 2023, cited in [Smith and Hagen 2025, Evol. Hum. Behav.](https://anthro.vancouver.wsu.edu/documents/782/SmithHagen2025.pdf) |
| Grip strength overlap | about 90% of men stronger than about 90% of women | SOURCED | Smith et al. 2022, same source |
| Ache men: age at peak hunting return | about 37 (1980s data) to 42 (1990s to 2000) | SOURCED | [Walker et al. 2002, J. Hum. Evol. 42:639](https://www.unm.edu/%7Erobwal/achehunt.pdf) |
| Ache men: return rate from age 24 (peak strength) to 40 | 0.3 to 0.7 kg meat per hour | SOURCED | Same |
| Ache: body size effect on kill after an encounter | not significant (skill, not size) | SOURCED | Same |
| Ache boys start hunting | ages 12 to 15 | SOURCED | Same |
| Ache men's hunting time | about 7 hours per day | SOURCED | [Hill et al. 1987, p.11](https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf) |
| Ache women nursing infants | significantly lower foraging return rates; women carry game and move camp | SOURCED | Same, citing Hurtado 1985 |
| Hadza girls (not yet pregnant) foraging time | just under 3 hours per day | SOURCED | [Hawkes, O'Connell, Blurton Jones 2018, AJPA](https://content.csbs.utah.edu/~hawkes/KH.JOC.NBJ.AJPA100.REcorrected.kh.pdf) |
| Hadza childbearing-age women | about 4.5 hours per day | SOURCED | Same |
| Hadza women past menopause | more than 7 hours per day, mostly deep tuber digging; returns not lower | SOURCED | Same |
| Hadza weekly work | men about 50 h, women about 40 h | SOURCED | Kraft et al. 2021, in project `sim-survival-numbers.md` 2.3 |
| Other foragers weekly work | men about 33 h, women about 28 h | SOURCED | Same |
| Agta (359 people, 10 camps, 6 am to 6 pm spot checks) | out-of-camp work about 24 h, domestic about 20 h, daylight leisure about 30 h per week; women less out-of-camp work, more domestic and childcare; leisure lowest near age 30 | SOURCED | Dyble et al. 2019 Nat. Hum. Behav., via [Cambridge news](https://www.cam.ac.uk/research/news/farmers-have-less-leisure-time-than-hunter-gatherers-study-suggests); per-sex hours not retrieved |
| Ju/'hoansi time allocation by sex | not retrieved | gap | Lee 1979 (eHRAF access only). Project has: forage radius 10 km or more (Kelly), adult work about 6.5 h/day across forager and horticulture societies (Sackett 1996) |
| Gathering range from camp | 3 to 6 km typical; Ju/'hoansi 10 km or more | SOURCED | Kelly 2013 ch.4, in project `sim-forager-densities-for-checking.md` section 4 |
| Nursing interval, young infant | about every 13 minutes (mean 13.19 min) | SOURCED | Konner and Worthman 1980; see design 12 |
| Nursing pattern, !Kung | 4.06 bouts per hour, about 1.9 min each; mean longest daytime gap 55 min; 20 of 21 mothers nursed at night | SOURCED | Konner and Worthman 1980, via [Konner 2016](https://www.melvinkonner.com/wp-content/uploads/2009/02/Hunter-Gatherer-Childhood-2016.pdf) (research pass 2 R3) |
| Nursing gap, Ache | about 30 min | SOURCED | Hill and Hurtado 1996, via Konner 2016 (R3) |
| Mother-infant separations, Aka | about 3 a day; 80% under 10 min, 55% under 5 min, 11% over 1 h | SOURCED | Meehan and Hawks 2013, via Konner 2016 (R3) |
| Longest a young nursing infant can safely wait | not measured; observed gaps above are the only guide | ASSUMPTION | Observed behaviour, not a tested limit |
| Infant holding by people other than the mother | 20 to 50% of holding time (Hadza 30%; Agta mothers just over 50% of care) | SOURCED | Hewlett 1991 via Kelly 2013; Konner 2016 (R3). Check only: must emerge from bonds |
| Hadza birth gap with and without a senior helper | median 3.0 vs 3.67 years to a surviving child | SOURCED | [Blurton Jones 2024, ch. 5](https://books.openbookpublishers.com/10.11647/obp.0251/ch5.xhtml) (R3). Check only |
| Chance another lactating woman feeds an orphaned infant | unknown | ASSUMPTION | Not found; make it emerge: only if a lactating, willing band member exists |
| Children carried on long forage walks | until about age 4; women walked up to 20 to 25 km carrying them | SOURCED | Blurton Jones, via Kelly 2013 ch. 7 (R3) |
| Child walking range after age 4 | unknown | ASSUMPTION | Not found |
| Children's food collecting | most proficient by the end of middle childhood (about 12); direct teaching of hunting mostly in adolescence | SOURCED (check only) | [Lew-Levy et al. 2017, Human Nature](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5662667/fullTextXML), 58 studies (R8) |
| First large kill | Ju/'hoansi 15 to 18; Nunamiut several caribou alone by 15 to 16 | SOURCED (check only) | [MacDonald 2007, Human Nature 18:386](https://link.springer.com/article/10.1007/s12110-007-9019-8) (R8) |
| Hunting skill by age, 40 forager societies, 1,821 hunters | 89% of peak at 18; peak at about 33 (site peaks 24 to 45); above 89% until 56; about two thirds at 80; some hunters have about half the skill of others in the same community | SOURCED (check only) | [Koster et al. 2020, eLife](https://pmc.ncbi.nlm.nih.gov/articles/PMC7314517) (R8) |
| Ache archery contest hits | men 4.2% (81 of 1,934 shots); youths 0 of 70 | SOURCED | Walker et al. 2002 (R8) |
| Gidra hunters 35 to 45 vs late teens | about 4 times the return, same grip strength | SOURCED (secondhand) | Ohtsuka 1989, via Walker et al. 2002 (R8) |
| Drive vs single-animal hunt return | pronghorn drive 1,161 to 1,887 kcal/h per person vs single stalk 15,725 to 31,450 kcal/h after encounter; jackrabbit drive 628 to 4,243 | SOURCED | Simms 1987, via Kelly 2013 Table 3-4 (R2). Drives: low per hour but many hands and close range |
| Weaning age | not an input; emerges (yardstick: mean 29 months, SD 10) | SOURCED (yardstick) | Sellen 2001; see design 12 |

**Women's hunting, presented fairly:**
| Claim | Value | Tag | Source |
|---|---|---|---|
| Agta (Nanadukan, 185 days, 55 trips): women-only teams | 22.2% of prey killed; 30.4% success rate | SOURCED | [Griffin, Cultural Survival Quarterly 8-2](https://www.culturalsurvival.org/publications/cultural-survival-quarterly/agta-forager-women-philippines) |
| Agta mixed men-and-women teams | 35.0% of all meat; 41% success | SOURCED | Same. Women used dogs, knives, bows |
| Anderson et al. 2023 (PLoS ONE 18:e0287101) | 50 of 63 societies (79%) had documentation of women hunting | SOURCED | [HRAF summary](https://hraf.yale.edu/hypotheses/5131) |
| Venkataraman et al. 2024 (Evol. Hum. Behav.), recoding the same sources | 16 of the 50 (32%) false positives; across 63: no evidence 51%, never 10%, rarely 25%, sometimes 10%, frequently 5% | SOURCED | [Venkataraman et al. 2024](https://par.nsf.gov/servlets/purl/10625982) |
| Regular big-game hunting by women | 9/63 (14%) in the recoding vs 17/63 (27%) claimed | SOURCED | Same |
| Women's share of hunting across foragers | about 7% (Gurven and Hill 2009, as cited by the critics) | SOURCED (secondhand) | Same |
| Critics' other points | sample drawn partly outside D-PLACE (22 of 63, 18 of those coded "yes"); fishing coded as hunting; no frequency threshold; duplicate groups (!Kung and Ju/'hoansi; Agta and Ayta) | SOURCED | Same |

Fair reading: both sides agree women in many foraging societies sometimes hunt, and the Agta are a real, measured case. They disagree on how common and how regular it is. The 2024 critique argues Anderson et al. overstate it and that a gendered division of labour is still the usual pattern. I did not read any reply by Anderson et al. to the critique. For the sim this does not need settling: the design must be able to produce both outcomes from body limits and local conditions.

## 6. Cost and performance
- Memory: about 4 small fields per person (pregnancy day, nursing list, carrying flag, strength). Negligible.
- CPU: the task score gains 3 to 4 terms per option per person on re-think days. Small.
- **Decided (Tyler B1): hours budget per day, open to everyone.** Anyone can do any job; how people split their day is learned from experience, never assigned. This removes the one-task-per-day lock-in: a nursing mother can gather 4 hours near camp, then mind children, then fetch water. The feeding tether (step 3) becomes a limit on how long each block away from the infant can be.
- The strength draw by sex is a sourced body difference, not a role. Keep it in L4 with the source, and nowhere else.

## 7. Test / yardsticks (checking only)
- Hours by life stage should look like the Hadza shape: girls under 3 h, mothers about 4.5 h, older women more than 7 h of food work (Hawkes et al. 2018). Use as a direction check.
- Hunting output by age should rise into the late 30s, not peak at 24 (Walker et al. 2002).
- Hunting skill by age across many seeds: about 89% of peak by 18, peak near 33, still above 89% at 56, about two thirds at 80, and a twofold spread between hunters in one band (Koster et al. 2020). A run where 25-year-olds out-hunt 35-year-olds, or where 12-year-olds cannot feed themselves on easy foods, is off (Lew-Levy 2017). First large kill around 15 to 18 (MacDonald 2007).
- Infant care by others: 20 to 50% of holding by non-mothers (Hewlett 1991); birth gaps a little shorter where a senior helper exists (Hadza 3.0 vs 3.67 years).
- Women's share of hunting across many seeds and terrains: expect low in open plains with long chases and higher where game is near camp and dogs or nets exist. Compare loosely to about 7% overall (Gurven and Hill via critics) and to the Agta mixed-team pattern. Never tune toward either.
- Leisure should dip in the late 20s to early 30s (Agta: lowest near age 30).
- Repeat a seed: identical task histories.

## 8. Open problems for the owner
1. **Feeding gap edge and child walking range.** Narrowed by research pass 2: observed gaps are about 13 to 30 minutes between feeds and about 55 minutes at most in the day (!Kung), with 11% of Aka separations over an hour; children are carried until about 4. Still ASSUMPTION: the true safe limit for leaving a young infant, and how far children over 4 walk.
2. **Decided (B1): hours budget per day.** See section 6.
3. **Existing untagged task weights.** The current `_decide` has many hand numbers (1.4 spear, 0.55 winter, 0.7 + 0.6 x bold, 30 + 25 x patient). They are not from this design but they will shape who does what. They need tagging in the ledger before results from this design can be trusted. Research pass 2 (R2) also flags the flat 1.4 spear bonus for replacement by hit chance by distance (Milks et al. 2019).
4. **Decided (D4): strength from real measured ranges by sex, overlapping.** It stays the one place sex enters work choice directly (pregnancy and lactation are the others).
5. **Wet-nursing and care by others.** Whether another woman feeds an orphan, or grandmothers mind infants, changes the pattern a lot. This should come from bonds and kindness (existing traits), not a rule. Research pass 2 adds check numbers only (non-mothers hold infants 20 to 50% of the time). Confirm.
6. **Ju/'hoansi time data** could not be read (book behind eHRAF). Gap noted, not filled with remembered numbers.
7. **Hunter skill sources are modern foragers with later weapons.** Walker 2002 (Ache) is bow hunting; R8 did not record which weapons Koster's 40 sites used. The sim starts with spears. Use the age shape as a check; do not expect absolute returns to match.

**Gaps still open:** safe infant-wait limit; child walking range after 4; orphan wet-nursing chance; Ju/'hoansi time by sex; per-sex Agta hours; hours to competence for hide work, tracking and atlatl (R8 gap).

**Changed in research pass 2**
- Birth spacing reference changed from "3.6 to 3.7 years" to forager mean 3.0 to 3.3 (range 2.7 to 3.7); !Kung is the long end (R3).
- Feeding tether: added !Kung longest gap 55 min, Ache 30 min, night feeds, Aka separation shares (R3).
- Child walking: under 4 now SOURCED as carried (R3); over 4 still ASSUMPTION.
- New check rows: Koster 2020 hunter skill by age (89% at 18, peak about 33), Lew-Levy 2017, MacDonald 2007, Ache archery hits, Gidra ratio (R8); drive vs stalk returns (R2); non-mother holding and Hadza helper effect (R3).
- Open problems 2 and 4 closed by Tyler's decisions B1 (hours budget) and D4 (strength by sex).
