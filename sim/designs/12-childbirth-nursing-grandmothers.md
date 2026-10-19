# 12. Childbirth risk, nursing gaps, and the grandmothers' role

## 1. What it is

Giving birth can kill the mother, mostly through bleeding and infection in the first hours and weeks. After a birth, frequent nursing and the energy cost of making milk keep a woman's ovaries quiet, so she cannot conceive again until her body has spare energy. That is what spaces births about 3 to 4 years apart in foragers. Older women past childbearing, especially a child's mother's mother, often gather extra food that keeps weaned children fed while the mother is busy with a new baby.

## 2. Why it matters to the sim

- **Population growth is set here.** If spacing is a fixed number, the band grows at a rate we chose, which is a dial. If spacing comes from energy, good years shorten gaps and hard years lengthen them, so population tracks the land. This is the main way food shortage feeds back into numbers over generations.
- **Maternal death removes adult women at their most useful age** and orphans infants who then depend on others' milk and food. Leaving it out makes bands too stable.
- **Grandmothers are a reason to keep elders.** Without their extra food, the sim has no way for long post-childbearing life to pay off, and elder survival (file 10 care) has no payback beyond knowledge.

## 3. Mechanism

### 3a. Becoming able to conceive (no set interval)
1. Each woman of childbearing age holds `ovarian_state` (cycling, pregnant, lactating-suppressed) and a smoothed **net energy balance** `ebal_30` (food energy in minus energy out over the last 30 days, in kcal/day).
2. Energy out includes her own work, her body, the cost of milk for each nursing child, and pregnancy cost.
3. **Milk cost depends on the child.** A young infant who only drinks milk costs the most; as the child eats more solids (offered by mother, grandmother or anyone), milk cost falls. Nursing frequency falls with it.
4. While `ebal_30` is low or negative, she stays suppressed. Ovulation can return only when `ebal_30` has climbed back to a sustained positive surplus. Research pass 2 firmed this up: among well-fed, heavily nursing Toba women, periods came back at 10.2 +/- 4.3 months, and the timing did **not** track any nursing measure; it followed sustained positive energy balance and a rise in body mass index. So nursing frequency is not a separate brake in the sim; it acts only through milk energy cost. Thin, hard-working mothers (!Kung-like) should go about 2 years or more.
5. Once cycling, each cycle has a chance of conception of about 0.28 to 0.31. About 31% of those are lost after implantation (most before the woman would notice), so about 0.19 to 0.21 per cycle lead to a live birth (Wilcox, modern stand-in). Chances are lower at the youngest and oldest ages (direction sourced, size ASSUMPTION) and scaled by her health. Pregnancy then runs for a fixed term, and its extra energy cost adds to her need. An early loss costs her the cycle time and a small energy cost, then she cycles again.
6. Result: a well-fed band with help at the hearth gets shorter gaps; a hungry band gets longer gaps. No interval is written anywhere.

### 3b. Birth and the days after
1. At term, the birth has a chance of killing the mother and a chance of killing the baby. Both rise with: mother very young or older, first birth, poor health, hunger, sickness, and short gap since the last birth (her body is depleted, which shows in `ebal_30`). Specific multipliers are ASSUMPTION.
2. Most maternal deaths fall in the first day; the rest over about 6 weeks (infection). So the risk is spread across a short window, not one roll.
3. Helpers present at the birth matter only if someone has **discovered** a birth-help skill (for example, how to stop bleeding). Nobody starts with it.

### 3c. Nursing and weaning
1. A baby gets energy from milk first. Its need rises with age (sim uses the calorie table by age in survival-numbers 2.1).
2. Solid food can be offered from a few months; children typically stop nursing around 2 to 2.5 years. In the sim, **weaning is not a date**: it happens when the child can be fed enough without milk and the mother's choice (her energy, a new pregnancy) tips toward stopping.
3. **A young infant ties its mother to it.** !Kung babies nursed about 4 times an hour by day (longest gap about 55 minutes on average) and almost all woke to nurse at night. Most separations from the mother are under 10 minutes; about 1 in 9 lasts over an hour (Aka). So an infant under about 5 months (before solids) is carried on the mother's trips, or left only with another nursing woman. Carrying it counts toward her carry limit and slows her. Older infants can be left longer as solids grow. This is a physical need of the infant, not a rule about mothers.
4. **If the mother dies or her milk fails**, the infant needs another nursing woman. Whether one nurses the child is a choice from bonds and kin (same "tend X" scoring as file 10) and costs her milk energy. Without milk a young infant will usually die from energy shortage. That is physics, not a rule.

### 3d. Grandmothers and other helpers
1. Women past childbearing (no `ovarian_state` any more) keep working. Hadza data show they spend more hours getting food than any other women.
2. Food is shared through the existing household and sharing system. A grandmother's daily choice of whom to feed comes from relatedness and bonds: daughter's children are certain kin; son's children carry paternity doubt. **Decided: the sim tracks both the real father and the believed father.** People act only on the believed father; the real father is kept for genetics and for checking. This alone can produce the measured pattern that maternal grandmothers help more, with no rule saying so.
3. Extra food to a nursing mother's older children lets her eat more herself, raising `ebal_30`. Grandmothering therefore shortens birth gaps and raises child survival together. Both are outcomes to check, not inputs.
4. Fathers and others help the same way through bonds. Studies show fathers help less often than expected; whatever the sim produces is checked, not forced.

### What each thing holds
- Woman: `ovarian_state`, `ebal_30`, pregnancy day, nursing children list, parity (number of births), last birth day.
- Child: nursing yes/no, share of energy from milk, mother id, real father id, believed father id, wet-nurse id if any.
- No new band or cell data.

## 4. Plugs into

| Layer or strand | Reads | Writes |
|---|---|---|
| L4 Bodies | energy intake and spend, health, age | pregnancy, birth, maternal and infant death, milk energy |
| L5 Minds | bonds, kin, kindness | choices to feed, nurse, help |
| L6 Knowledge | birth-help skills if discovered | discovery pressure tag `birth_death` |
| L7 Society | households, sharing | who feeds whom |
| Energy strand | everything | |
| Memory strand | births and deaths remembered (grief: file 13) | |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Maternal deaths, pre-industrial England average | 120 per 10,000 (about 1.2% per birth) | SOURCED | Reid 2024, Cambridge Group (Campop), https://www.campop.geog.cam.ac.uk/blog/2024/09/19/childbirth-in-the-past/ |
| Same, mid-17th century peak | 170 per 10,000 | SOURCED | Same |
| Lifetime risk, married women 1550 to 1800 | about 5.6% (1 in 18) | SOURCED | Same |
| Risk during birth and the following few weeks | about 6 times a woman's normal death risk | SOURCED | Same |
| Window counted | pregnancy up to 42 days after birth | SOURCED | Same (WHO definition) |
| Share of postpartum maternal deaths in the first 24 h | 45% | SOURCED | https://en.wikipedia.org/wiki/Maternal_death (2017 global data) |
| Causes (modern global) | bleeding 15%, high blood pressure 10%, infection 8%, obstructed labour 6% | SOURCED | Same. Modern shape only |
| Maternal death, Hiwi foragers | about 4.4 per 1,000 reproductive-age women per year | SOURCED | Hill, Hurtado and Walker 2007, J Hum Evol, https://www.unm.edu/%7Erobwal/hiwi.pdf (OCR read). The only forager figure found |
| Same, per birth | about 2.6% | ESTIMATE | 4.4 / 1,000 per year divided by 0.17 births per woman-year (5.1 births over 30 years). Hiwi have unusually high adult death, so this is a high bound |
| Forager maternal death per birth, sim range | about 1.2% (England) to 2.6% (Hiwi) | ESTIMATE | The two rows above. Ache and !Kung figures are in books not readable (R3 gap 2). The sim does not set this rate directly; it comes out of the risk factors in 3b, and this range is checked afterwards |
| Infant death in year one, foragers | mean 26.8% (SD 6.9); range about 7 to 37% | SOURCED | Volk and Atkinson 2013, via HRAF summary https://hraf.yale.edu/ehc/hypotheses/3232; group values Kelly 2013 Table 7-7, https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge |
| Infant death in year one, northern groups | Greenland Inuit 20%; Gwich'in (Kutchin) pre-1900 17% | SOURCED | Kelly 2013 Table 7-7 (Roth 1981 and others) |
| Death before 15 | forager mean 48.8% (SD 5.8); Greenland Inuit 45%; Gwich'in pre-1900 35% | SOURCED | Volk and Atkinson 2013 via HRAF; Kelly 2013 Table 7-7 |
| Hiwi death by year of age, male / female | year 0: 0.14 / 0.26; year 1: 0.07 / 0.05; year 2: 0.07 / 0.06; year 3: 0 / 0; year 4: 0.07 / 0.03 | SOURCED | Hill, Hurtado and Walker 2007, Table 2 (small, noisy sample). Shape only |
| Child death higher when the father dies or leaves | yes (Ache, Hiwi, !Kung) | SOURCED | Kaplan, Hill, Lancaster, Hurtado 2000, https://www.unm.edu/~jlancas/KaplanHillLancasterHurtado_2000_LHEvolution.pdf |
| Birth gap, foragers | !Kung 3.7 yr; Hadza 2.8 to 3.3; Ache 37.6 months; Agta 2.8 to 2.85; cross-forager mean 3.0 to 3.3 | SOURCED | Kelly 2013 Table 7-5; Blurton Jones 2024, https://books.openbookpublishers.com/10.11647/obp.0251/ch5.xhtml; Goodman et al. 1985, https://doi.org/10.1080/03014468500007661 |
| Birth gap, northern groups | Gwich'in 3.2 to 3.3 yr; James Bay Cree 2.7 yr; Inuit not found | SOURCED | Roth 1981; Romaniuk 1974, via Kelly 2013 Table 7-5 |
| Age at first / last birth | forager mean 19.7 / 39.0 (!Kung 19.2 / 37; Ache 19.5 / 42.1); Gwich'in 19.8 to 22.8 / 35 to 39 | SOURCED | Kaplan et al. 2000 Table 1; Kelly 2013 Table 7-5 |
| Total births per woman (TFR), foragers | mean 5.7; range under 4 to 8 | SOURCED | Gurven and Kaplan 2007, https://gurven.anth.ucsb.edu/sites/secure.lsit.ucsb.edu.anth.d7_gurven/files/sitefiles/papers/GurvenKaplan2007pdr.pdf |
| TFR, northern groups | 3.5 (Greenland Inuit 1950) to 6.9 (Nunamiut 1960); Netsilingmiut 6.4; Copper Inuit 4 to 5 | SOURCED | Kelly 2013 Table 7-5 |
| Toba time to first period after birth | 10.2 +/- 4.3 months (well fed, heavy nursing); not linked to any nursing measure | SOURCED | Valeggia and Ellison 2004, J Biosoc Sci, https://doi.org/10.1017/s0021932003006382 (abstract) |
| BMI rise before first period, Toba | early resumers +2.6% in the last month; late resumers about +0.9% a month over 5 months | SOURCED | Burke, Valeggia and Ellison 2009, AAPA abstract, https://dash.harvard.edu/server/api/core/bitstreams/7312037c-567e-6bd4-e053-0100007fdf3b/content |
| Weight loss enough to stop ovulation | about 2 kg | SOURCED | Ellison 2001 on Lese farmers, via Kelly 2013 ch. 7. Tropical farmer stand-in |
| Hiwi fertility predicted by | change in net energy intake from the previous season (not weight, work or intake alone) | SOURCED | Hurtado and Hill 1990, via Kelly 2013 |
| !Kung nursing | bouts about every 13 minutes (mean interval 13.19 min); 4.06 bouts an hour of about 1.9 min; mean longest gap 55 min | SOURCED | Konner and Worthman 1980, https://doi.org/10.1126/science.7352291; pattern via Konner 2016, https://www.melvinkonner.com/wp-content/uploads/2009/02/Hunter-Gatherer-Childhood-2016.pdf |
| Night nursing, !Kung | 20 of 21 mothers of infants up to 3 woke to nurse at least once a night | SOURCED | Konner 2016 (same URL) |
| Infant separations from mother, Aka | about 3 a day; 80% under 10 min; 11% over 1 h | SOURCED | Meehan and Hawks 2013, via Konner 2016 |
| Infant holding by people other than the mother | 20 to 50% of holding time (Hadza 30%) | SOURCED | Hewlett 1991 via Kelly 2013; Marlowe 2005 via Konner 2016 |
| !Kung and Gainj nursing | about 40 to 50 bouts a day of about 3 min; no periods up to about 2 years | SOURCED | https://en.wikipedia.org/wiki/Lactational_amenorrhea |
| Women not nursing | cycles back in 1.5 to 2 months | SOURCED | Same |
| Energy availability decides return of ovarian function | yes; insulin and weight rise in months before first period (70 Toba women) | SOURCED | Valeggia and Ellison 2009, PMC3305908, abstract via Europe PMC |
| Surplus needed for ovulation to return | over 0 kcal/day sustained for 30 days | ASSUMPTION | The mechanism is now firmer (Toba rows above) but the kcal threshold and the length of "sustained" are still not sourced |
| Milk energy cost, first 6 months | +505 kcal/day (well fed), +675 (undernourished) | SOURCED | FAO/WHO/UNU, via survival-numbers 2.1 |
| Milk energy cost after 6 months | +460 kcal/day (partial) | SOURCED | Same |
| Pregnancy extra energy, trimester 1 / 2 / 3 | 85 / 285 / 475 kcal per day | SOURCED | FAO, in project `sim-pass2-energy-and-meat.md` A4 (replaces the earlier +300 placeholder). Design 08 reads this value from here |
| Trimester length | about 89 days | ESTIMATE | 266 days / 3 |
| Pregnancy length | about 266 days from conception | ASSUMPTION | Standard obstetric value, not read in this pass |
| Chance of conceiving per cycle once cycling | 0.28 to 0.31 | ESTIMATE | Wilcox et al. 1988, NEJM 319:189, https://doi.org/10.1056/NEJM198807283190401 (198 in 707 cycles); Wilcox, Weinberg, Baird 1995, NEJM 333:1517, https://doi.org/10.1056/NEJM199512073332301 (192 in 625). Modern US women, stand-in |
| Loss after implantation | 31% (22% before the woman would notice) | SOURCED | Wilcox 1988 (above) |
| Chance per cycle that leads to a live birth | about 0.19 to 0.21 | ESTIMATE | 0.28 to 0.31 x (1 - 0.31); Wilcox 1995 two-thirds live births = 0.21. Replaces the 0.2 ASSUMPTION, which it confirms |
| Age effect on conception | small from 20 to 30; largest at youngest and oldest ages | SOURCED (direction only) | Weinstein, Wood, Stoto, Greenfield 1990, Population Studies 44(3), https://pure.psu.edu/en/publications/components-of-age-specific-fecundability/. Size by age is ASSUMPTION |
| Solids introduced | mean 5.0 months (SD 4.0); liquids 4.5 (SD 6.0) | SOURCED | Sellen 2001, 113 non-industrial populations, https://doi.org/10.1093/jn/131.10.2707, abstract via Europe PMC |
| Breastfeeding duration | mean 29.0 months (SD 10.0) | SOURCED | Same |
| Weaning age, foragers | Hadza 30; Ache median 25; Agta about 26; !Kung and Aka 36 to 48 months | SOURCED | Konner 2016 (URL above) |
| Weaning age, northern and cold groups (coded ethnography) | Aleut 12; Dene, Kaska, Micmac 24 to 36; Yukaghir 48; Ainu 48 to 60 months | SOURCED | Barry and Paxson 1971, via Kelly 2013 Table 7-6 |
| Hadza food-getting hours per week | postmenopausal women 36.8; childbearing-age women 27.6; adult men 28.9 | SOURCED | Hawkes, O'Connell, Blurton Jones 1997, Table 1, https://content.csbs.utah.edu/~hawkes/Hawkes_al97HadzaTimeAllocationGrams%20CA.pdf |
| Hadza total work per week | postmenopausal 49.7; childbearing-age 44.9 | SOURCED | Same |
| Hadza weaned child's growth | tracks mother's foraging, but tracks grandmother's work when the mother has a new baby | SOURCED | Same (abstract and findings); also https://www.smithsonianmag.com/science-nature/how-much-did-grandmothers-influence-human-evolution-180976665/ |
| Gambia: kin who improved child nutrition and survival | only maternal grandmothers (besides mothers); fathers and paternal grandmothers negligible | SOURCED | Sear, Mace, McGregor 2000, https://doi.org/10.1098/rspb.2000.1190, abstract |
| Review of 45 studies | fathers helped in only about a third; maternal grandmothers tend to help | SOURCED | Sear and Mace 2008, https://dro.dur.ac.uk/7614/1/7614.pdf (abstract only) |
| Finland, pre-industrial | maternal grandmothers aged 50 to 75 raised grandchild survival after weaning; co-resident paternal grandmothers 75+ lowered it | SOURCED | Chapman et al. 2019, https://doi.org/10.1016/j.cub.2018.12.052, abstract |
| Women's life past 45 in foragers | about 20 more years on average | SOURCED | Gurven and Kaplan 2007, https://gurven.anth.ucsb.edu/sites/secure.lsit.ucsb.edu.anth.d7_gurven/files/sitefiles/papers/GurvenKaplan2007pdr.pdf |
| People living as grandparents | at least a quarter, for 15 to 20 years | SOURCED | Same |
| Hadza grandmother effect | under-5 survival odds ratio 1.65 (1.13 to 2.41) with a living grandmother; alive at 15: 0.63 with grandmother vs 0.45 with no grandparent; gap to next surviving child median 3.0 yr with a senior helper vs 3.67 without | SOURCED | Blurton Jones 2024, Human Evolutionary Demography ch. 5, https://books.openbookpublishers.com/10.11647/obp.0251/ch5.xhtml |
| Maximum births per woman with these gaps | about 6 to 8 | ESTIMATE | Fertile years 19.7 to 39.0 = about 19 to 25 years / 3.0 to 3.3 year mean gap. Matches measured TFR 5.7 (range under 4 to 8) |
| Births per year, band of 40 | about 2.4 to 2.7 | ESTIMATE | About 8 women of childbearing age (survival-numbers 5.2; ASSUMPTION on band make-up) / 3.0 to 3.3 years |
| Risk multipliers (first birth, age, short gap, hunger) | first birth x1.5, under 18 or over 38 x2, hunger x1.5 | ASSUMPTION | Direction is well known; sizes not read |

## 6. Cost and performance

- Per woman: about 6 numbers, updated daily with a running average (one add, one subtract). Per child: 3 numbers. Cheap.
- The costly part is feeding choices, but those already run in the sharing system.
- Lock-in: the energy budget must carry a "milk" line item per mother-child pair. If L4 only tracks one food reserve per person, add the milk flow now. Retrofitting it is hard.

## 7. Test / yardsticks (check only, never tune)

| Check | Real-world range |
|---|---|
| Gap between births | about 2.7 to 3.7 years; forager mean 3.0 to 3.3; northern Gwich'in 3.2 to 3.3, Cree 2.7; should shorten in good years and lengthen in bad ones |
| Time to first period after a birth | well-fed mothers about 10 +/- 4 months; thin hard-working mothers about 2 years or more |
| Age at first birth | about 19 to 21 (forager mean 19.7) |
| Weaning age | about 25 to 36 months typical; northern codes 24 to 60 months |
| Maternal deaths per birth | about 1.2% (England) to 2.6% (Hiwi) |
| Lifetime maternal death risk | about 5 to 6% (England stand-in) |
| Infant death in year one | forager mean 26.8%, range about 7 to 37%; northern 17 to 20% |
| Death before 15 | about 34 to 50% (forager mean 48.8%) |
| Children with a living grandmother vs without | under-5 survival odds about 1.65 times higher; alive at 15 about 0.63 vs 0.45 (Hadza). If no difference appears, check whether grandmothers are actually sharing food |
| Total births per woman (TFR) | forager mean 5.7, range under 4 to 8; northern 3.5 to 6.9. Replaces the untraced 3.4 (which was White 2017 model output, not a measurement) |
| Birth season | births should cluster about 9 months after the season of most food (!Kung, Ache, Hiwi) |

## 8. Open problems for the owner

1. **Current code uses a set interval.** sim.py blocks a birth if the youngest child is under 2.2 years and uses a chance of 1 per 2.8 years. That is a dial and breaks the brief. This design replaces it.
2. **No maternal death at birth exists in sim.py today.** Adding it will lower growth. That is expected, not a bug.
3. **Forager maternal death is still thin.** Only the Hiwi figure was found (about 2.6% per birth by arithmetic, a high bound). Ache and !Kung numbers sit in Hill and Hurtado 1996 and Howell 1979, both lending-only on archive.org. The risk multipliers (first birth, age, short gap, hunger) and pregnancy length are still ASSUMPTION.
4. **Wet nursing** needs a lactating woman nearby. In a band of 40 there may be only about 3 to 6 at a time (ESTIMATE: about 2.4 to 2.7 births a year x about 2.4 years of nursing = 5.8 to 6.5, fewer after infant deaths of about 17 to 27%), and not all will be willing or have milk to spare, so many orphaned infants will die. That matches history but will be noticed by viewers; it is honest.
5. **Ovulation threshold.** The mechanism (sustained positive energy balance) is now well backed; the kcal threshold and how many days count as "sustained" are not. Test sensitivity against the Toba 10 +/- 4 months yardstick, without tuning to it.
6. **No northern data on nursing, birth gaps for Inuit, or seasonal weight change** (R3 gaps 3 and 7). Most nursing numbers are tropical.

Decided (moved out of open problems):
- **Real and believed father:** both tracked. People act on the believed father; the real father is for genetics and checking. This also feeds jealousy (pattern P22).
- **Not raising a newborn:** included only as a person's own choice under real pressure (for example the mother's energy, an older child still nursing, no helper). Never a rule or a rate. The chronicle records it in one plain line, nothing graphic.

### Changed in research pass 2
- Conception: 0.2 per cycle (ASSUMPTION) became about 0.28 to 0.31 conceptions, 31% loss, about 0.19 to 0.21 to a live birth (Wilcox, modern stand-in). Confirms the old value.
- Return of ovulation: now backed as energy-driven, not nursing-driven (Toba 10.2 +/- 4.3 months). Nursing frequency removed as a separate brake.
- Maternal death: added Hiwi about 2.6% per birth; range now 1.2 to 2.6%.
- Births per woman yardstick: the untraced 3.4 was model output; replaced by measured TFR 5.7 (forager), 3.5 to 6.9 (northern).
- Birth gap yardstick widened to 2.7 to 3.7 years (mean 3.0 to 3.3); infant death now 26.8% mean, northern 17 to 20%; added death before 15, Hiwi year-by-year shape, weaning ages, grandmother effect sizes, nursing gaps and infant-carry need (new 3c step 3).
