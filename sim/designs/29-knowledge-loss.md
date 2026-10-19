# 29. Knowledge loss

## 1. What it is
Skills live only in people. If the few people who can do something well die before others have practised enough, the band loses it. Small, isolated groups are most at risk because they have few skilled people to learn from and no neighbours to relearn from. Lost skills can come back through contact with others who still hold them, or by slow rediscovery.

## 2. Why it matters to the sim
- The sim's bands are small (30 to 40) and deliberately far apart. That is exactly the setting where real groups have lost skills.
- Today knowledge is all-or-nothing and is only reported lost when the last holder in the WHOLE world dies (the check in sim.py looks at every living person, not the band). A band can quietly lose a skill with no event, and a skill held by one child counts the same as one held by twenty experts.
- Over generations, partial skill, apprenticeship time and group size decide which skills a band keeps. Without this, technology only ever accumulates, which the record says is not how small groups behave.

## 3. Mechanism

**3.1 Skill is held at a level.** Uses the skill levels from item 26: each person has 0 to 1 per skill. A skill is "working" for a person above a per-skill threshold. Below it they hold partial knowledge: they know roughly what it is and how it goes, but cannot do it well.

**3.2 A band "has" a skill while someone holds it at working level.** The band's strength in a skill is a small summary computed when needed: how many members are at working level, and the best level among them. The sim logs a band-level loss when the last working holder in that band dies or falls below working level, and a world-level loss when the last holder anywhere goes.

**3.3 Learning needs a model.** Through item 26, a learner gains by watching, playing, taking part and being taught. Gains from others are bounded by the level of the people the learner actually spends time near. Practice alone can push a person slightly above their models (individual innovation), slowly. This means:
- with many skilled people around, a learner is likely to be near a good one;
- with one skilled person, everything depends on that person living long enough and having learners nearby;
- with none, only slow individual practice remains.
No rule says "small groups lose skills". The effect, if it shows, comes from how many good models a learner meets.

**3.4 Skills decay without use.** A person who stops doing a skill loses level slowly. Skills used every day (gathering, butchery) stay sharp. Skills used rarely (building a dugout every few years, a seasonal fish weir, kayak building in a band that stopped needing boats) fade between uses. Rarely used, hard skills are the ones most at risk. This matches what the Polar Inuit lost: boats, bows and fish spears, not everyday skills. Research pass 2 gives the size and shape from modern trained tasks (Arthur et al. 1998): physical skills fade less than thinking skills (d -0.75 vs -1.15), the success or accuracy part fades faster than the speed part (d -1.00 vs -0.32), and after more than a year unused people sit below 92% of trained level. The decay rule itself lives in item 26 (3.6a).

**3.5 Apprenticeship time is the real cost.** Each skill has an hours-to-working-level. For stone knapping research pass 2 gives real numbers: fast gains for about 30 practice hours, a plateau near 84 to 90 hours, and expert level at a median of 225 hours (121 to 441) (Pargeter, Khreisheh and Stout 2019). Complex craft takes years: Langda stone adze makers trained for 5 to 10 years. Other skills still have no hours (item 26). A long apprenticeship means a skill needs a learner to start years before the master dies. If the band's age structure has a gap (few teenagers, or an epidemic that kills the middle-aged), long-apprenticeship skills fall through it.

**3.6 Partial skill speeds recovery.** Someone who holds a skill below working level, or who has only seen it done, relearns or rediscovers it faster than a person who never saw it. In the discovery system, a person with partial level gets a higher daily chance of re-finding a lost skill than someone with none. This lets "half-remembered" knowledge survive a loss for a generation. How large that bonus is has no source. What evidence exists says reinvention is rare: the Inughuit (Polar Inuit) went about 150 to 250 years without boats and bows, and got them back by contact, not reinvention; and a model by Lewis and Laland (2012) finds copying fidelity matters far more than new invention. So the rediscovery chance must start small (ASSUMPTION) and contact is expected to be the main way back. That expectation is a check, not a rule.

**3.7 Contact restores.** A band that meets another band holding the skill (gathering, visit, marriage move, exchange partner from item 27) gains watching and teaching opportunities, and may gain a holder outright when someone marries in. This is how the Polar Inuit got kayaks, bows and leisters back. Decided (A5): the open map edge has modelled outside populations whose travellers can also bring skills back in; their arrival rate is not sourced (ASSUMPTION).

**3.7a Copying loses detail at each hand-off.** In a lab chain experiment, a taught flaking skill sank to near-untaught levels by the fifth learner once the first expert was out of the chain (Morgan et al. 2015). Copying a size by eye shifts it about 3% per copy (Kempe et al. 2012; item 26, 3.6b). So a skill whose last expert dies can survive a few learner-to-learner hand-offs only in a worn-down form. This is the reason to retire the current 0.75 to 1.0 copy factor: the loss should come from learners copying real output, not from a fixed factor.

**3.7b Skills known at start that can be lost.** Decided: fire making and fire keeping (C2), splinting and tooth care (C3), and a water container of hide, gut or bark (C4) are known at start. All of them are held as levels by people and can be lost through this item like any other skill. Dugouts (C5) are not known at start and must be discovered.

**3.8 Group size and connectedness are not set, they are measured.** Band size, how many bands meet, and how often are all outcomes of other systems. The knowledge-loss result is read off them. This avoids building in Henrich's assumption that everyone copies the single best person (a key point of the critiques below).

## 4. Plugs into
- **L4 Bodies:** deaths, ages, epidemics (who dies decides what is lost).
- **L5 Minds:** who spends time with whom (decides models).
- **L6 Knowledge:** skill levels, working thresholds, decay, partial-skill rediscovery bonus, band-level loss events.
- **L7 Society:** contact, gatherings, marriage moves, splits (a split can leave all holders on one side).
- **Items 24 to 28:** forecasting tables, maps, boat building, fire making and exchange all lose and regain through this system.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Tasmania cut off | between 12,000 and 10,000 years ago, by rising seas over a 200 km strait | SOURCED | [Henrich 2004, American Antiquity 69](https://gwern.net/doc/sociology/2004-henrich.pdf) |
| Bone tools, Tasmania | stone to bone ratio 3:1 then 15:1 three thousand years later; bone tools gone about 3,500 years ago | SOURCED | same, citing Jones and others |
| Fish, Tasmania | fish bones declining by 5000 BP, gone from middens by 3800 BP | SOURCED (disputed) | same; Bassett 2004 (cited there) argues the fish may be seal gut contents |
| Toolkit at contact | about 24 items | SOURCED | same |
| Population used in the model | about 4,000 (Jones's estimate); model contrasts N = 4,000 with 1,000 | SOURCED | same |
| Share of craft learning from parents | 70 to 80% in some small-scale studies; disputed | SOURCED | same, citing Hewlett and Cavalli-Sforza 1986, Ohmagari and Berkes 1997 |
| Critique: copying rule | Henrich's result depends on everyone copying the best ("Best"); conformist, unbiased or strictly vertical copying gives no robust population-size effect | SOURCED | [Vaesen et al. 2016, PNAS](https://abdn.elsevierpure.com/files/100834691/PNAS_2016_Vaesen_E2241_7.pdf) |
| Critique: tests | of 8 studies testing population size alongside another driver, only 2 supported it (Kline and Boyd 2010; Collard et al.); 4 found environmental risk instead | SOURCED | same |
| Critique: Tasmania | bone points were simple; no reason to believe Tasmanians lost cultural complexity overall | SOURCED | same |
| Tasmanian fire loss | claim (Jones 1977) has no archaeological support | SOURCED | [Taylor, Aboriginal History 32](https://figshare.utas.edu.au/articles/journal_contribution/The_polemics_of_making_fire_in_Tasmania_the_historical_evidence_revisited/22968803) |
| Polar Inuit losses | lost kayaks and umiaks; bows and arrows, leisters (fish spears) and boats reintroduced by Baffin Inuit in the mid 19th century | SOURCED | [Wikipedia: Inughuit](https://en.wikipedia.org/wiki/Inughuit) |
| Polar Inuit numbers | 100 to 200 people before 1880; about 140 when the migrants arrived; migrants up to 19 (about 1863); over one third of later Polar Inuit descend from them | SOURCED | same; [Explorersweb on Qitdlarssuaq](https://explorersweb.com/great-explorers-the-inuit-shaman-qitdlarssuaq/) |
| Cause of Polar Inuit loss | isolation (Explorersweb); an epidemic that killed knowledgeable elders (as told in Boyd, Richerson and Henrich 2011, citing Rasmussen) | SOURCED (isolation); epidemic version NOT VERIFIED | the PNAS paper could not be fetched; treat the epidemic version as unverified |
| Lab test of group size | 366 people in groups of 2, 4, 8, 16, 15 rounds each; groups of 8 and 16 ended with tools as good as or better than the demonstration | SOURCED (secondary) | [Science News Explores on Derex et al. 2013, Nature](https://snexplores.org/?p=1755) |
| Viable group size (demography) | groups of 40 to 60 survive 400 years with loose marriage rules; under 40 failed (one model) | SOURCED (Project doc) | research/2026-10-14-sim-survival-numbers.md, citing White 2017 |
| Ages for hard skills | hunting at 89% of peak by 18, peak about 33, about two thirds at 80, some hunters half as skilled as others in the same community (Koster et al. 2020); Gidra bows skilful about 14 | SOURCED | see item 26 |
| Knapping: fast gains, plateau, expert | fast gains to about 30 h; plateau from about 40 h (median end 84 h); expert median 225 h (121 to 441) | SOURCED (modern lab novices; expert hours extrapolated) | [Pargeter, Khreisheh and Stout 2019, J. Human Evolution 133](https://par.nsf.gov/servlets/purl/10109965) |
| Knapping: working level | about 30 to 40 practice hours | ESTIMATE | end of the fast-gain phase (Pargeter et al. 2019) |
| Complex craft apprenticeship (Langda adze makers) | 5 to 10 years | SOURCED (news report of Stout's field study) | [Bower 2003, Science News](https://sciencenews.org/?p=28423) |
| Hours to working level, other skills | not set | ASSUMPTION | not found for hide work, atlatl, bow, tracking, friction fire (R8 gap 1) |
| Skill decay without use | overall d about -0.95; physical -0.75, thinking -1.15; speed -0.32, accuracy -1.00; under 92% of trained level after more than a year | SOURCED (modern trained tasks: a stand-in) | [Arthur, Bennett, Stanush and McNelly 1998, Human Performance 11(1)](https://Www.Gwern.net/doc/psychology/spaced-repetition/1998-arthur.pdf) |
| First-year loss, unused motor skill | about 8% | ESTIMATE | from "less than 92%" (Arthur et al.) |
| Taught skill along a copy chain | falls to near-untaught levels by the fifth learner; spoken teaching 0.10 vs imitation 0.04 good flakes per strike for the first learner | SOURCED (lab, 184 adults, 5-minute learning) | [Morgan et al. 2015, Nature Communications 6:6029](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC4338549/fullTextXML) |
| Copy error copying a size by eye | about 3% per copy (measured 3.43%) | SOURCED | [Kempe, Lycett and Mesoudi 2012, PLoS ONE 7:e48333](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC3493552/fullTextXML) |
| Inughuit gap without boats and bows | about 150 to 250 years (lost around the 17th century; restored mid 19th century by contact) | SOURCED (encyclopedia, citing Stern 2009) | [Wikipedia: Inughuit](https://en.wikipedia.org/wiki/Inughuit) |
| Invention vs copying fidelity | small rises in copying fidelity give cumulative culture; new invention "unimportant" to ratcheting; combining existing traits mattered more | SOURCED (abstract; model only) | [Lewis and Laland 2012, Phil. Trans. R. Soc. B 367:2171](https://doi.org/10.1098/rstb.2012.0119) |
| Partial-skill rediscovery bonus | not set; start small | ASSUMPTION | no forager rate found; evidence above says reinvention is rare |
| Current teach copy factor | 0.75 to 1.0 of teacher's level | ASSUMPTION (in current code, untagged there) | sim.py `_teach`; to be retired. Morgan's chains agree with a loss per hop in direction, but the loss should come from copying, not a factor |

## 6. Cost and performance
- No new per-person storage beyond item 26's skill levels.
- Band-level "who holds what at working level" can be recomputed only at deaths, coming-of-age crossings and season ends. A band of 40 x about 20 skills is 800 checks (ESTIMATE: 40 x 20; 20 is the current catalog size). Cheap.
- Decay can be lazy: store "day last used" per skill and compute the current level when read.
- Fix the world-wide check at death (today it loops over every living person in the world for each skill of the dead person) to a band-level count; it gets cheaper, not dearer.
- Lock-in: once skills are levels, every "knows X" check becomes "level of X above threshold". Do it with item 26 in one change.

## 7. Test / yardsticks
- Log every band-level loss and regain: which skill, how many holders just before, age of the last holder, and how it came back (rediscovery, contact, marriage).
- Report how often each skill is lost at band level against how often it is practised and how long it takes to learn. The real-world pattern for comparison is that rare, hard, slow-to-learn skills are lost more often than daily ones. If daily skills vanish, trace why in the log (holders, practice hours, deaths) before changing anything; a change needs a sourced reason, not the mismatch itself.
- Compare isolated and connected bands in the same run: count skills held over time. Real cases (Tasmania, Polar Inuit) suggest isolated groups can lose some skills, but the critiques say the link to size is not reliable. So the sim may or may not show a strong effect. Either result is acceptable if it comes from the mechanism. Report it; do not tune toward it.
- Epidemic test: kill most people over 30 in one band (as a test scenario, not a run rule) and watch which skills survive.
- Loss length: when a band loses a skill, log how long until it returns and by which route. The one real case (Inughuit, about 150 to 250 years, back by contact) is for comparison only.
- Copy chain check: a skill passed on without an expert should wear down within a few hand-offs (Morgan et al. 2015).

## 8. Open problems for the owner
1. **The science is unsettled.** Henrich's population-size story is contested (Vaesen et al. 2016). The design deliberately does not assume the "copy the best" rule. Owner should know the sim may NOT show a strong group-size effect, and that is a valid outcome.
2. **Polar Inuit cause:** the epidemic-of-elders account could not be verified (Boyd, Richerson and Henrich 2011 not readable here). The loss and the regain through contact are sourced.
3. **Big ASSUMPTION rows, after research pass 2:** decay now has a sourced stand-in (Arthur et al. 1998) and knapping has hours (Pargeter et al. 2019). Still ASSUMPTION: hours to working level for every other skill, and the rediscovery bonus. These decide most outcomes and need sensitivity tests until sourced.
4. **Current code issues:** the death check scans the whole world and reports only world-level loss; the teach copy factor (0.75 to 1.0) and success chance are untagged dials.
5. **Derex and Boyd 2016** (partial connectivity and accumulation) and Kline and Boyd 2010 (Oceania) were found but not readable in full; worth reading before building contact effects.
6. **Outside populations (A5)** can restore skills too. Their arrival rate and what skills they carry are not sourced: ASSUMPTION.
7. **Stand-ins:** decay numbers are from modern military and industrial training; knapping hours from modern lab novices. Forager values may differ. Arthur et al.'s abstract and table differ slightly; table values used.

**Changed in research pass 2**
- Hours to working level: knapping now sourced (fast gains about 30 h, plateau 84 to 90 h, expert median 225 h, range 121 to 441; Pargeter et al. 2019); complex craft 5 to 10 years (Langda). Others still ASSUMPTION.
- Decay without use: was "not set"; now d about -0.95 overall, physical -0.75 vs thinking -1.15, under 92% after more than a year (Arthur et al. 1998).
- Rediscovery: still ASSUMPTION, but now bounded by evidence that reinvention is rare (Inughuit 150 to 250 years, back by contact; Lewis and Laland 2012).
- Copy factor: Morgan et al. 2015 chain decline and Kempe et al. 2012 3% copy error added; the factor is to be replaced by copying real output.
- Hunter ages extended (Koster et al. 2020).
- Decided items applied: start-known losable skills (C2, C3, C4), dugouts discovered (C5), outside populations (A5).
