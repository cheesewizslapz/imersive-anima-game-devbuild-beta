# 26. Teaching children through play

## 1. What it is
Forager children learn mostly by being around adults and older children while they work, by copying them, and by playing at the same tasks with child-sized tools. Direct teaching (an adult changing what they do so a child learns) happens, but it is a small share of all learning and is used most for things that cannot be seen, like sharing rules, and for hard skills in the teens. Skill keeps rising into the twenties and thirties for hard tasks like hunting.

## 2. Why it matters to the sim
- Today a "teach" task picks a random learner aged 6 to 25 and copies a whole discovery at once, at 75 to 100% of the teacher's level (values from current code, untagged there). That is a dial and it skips the years of practice that real skills take.
- Children are a large share of a band. Whether they feed themselves partly (Hadza) or not at all until their teens (Ju/'hoansi) changes how much adults must forage.
- Slow skill growth is why elders and middle-aged hunters matter, why losing them hurts (item 29), and why small bands lose hard skills.
- Over generations, without this, skills either appear fully formed in teenagers or never pass at all.

## 3. Mechanism

**3.1 Skill is a level, built by hours.** Each person holds a level 0 to 1 per skill (L6 already stores `know[k]` as 0..1). Level rises with practice hours and falls slowly without use. A skill is usable for real output above a working threshold per skill. Below it, attempts mostly fail or yield little.

**3.2 Body sets a ceiling.** Output is skill times body capacity. Body capacity (strength, reach, endurance) comes from L4 age and growth, not from skill. A 10-year-old can know how to dig tubers well and still dig fewer than an adult. This keeps "learning" and "being big enough" apart, which the sources say both matter.

**3.3 Four ways to gain skill (all cost something real).**
| Route | Who | What it costs | When it happens |
|---|---|---|---|
| Watching | anyone near someone doing the task | nothing extra, just being there | any day a child is in camp or along on a trip while others work |
| Copying (imitation) | mostly very young children | small time | copying the visible steps of what they watch |
| Play-practice | children with peers, using small or toy tools | time and a little energy; play yields little or no food | when the child is fed by sharing and has free time |
| Taking part | older children helping adults | real work time; some output | carrying, butchering, gathering alongside adults |
| Direct teaching | adult or older child changes their own work to help a learner | the teacher's time and lost output | rare; most for hidden or rule-based knowledge and hard skills in adolescence |

Gain per hour is higher for direct teaching and taking part, lower for watching. Research pass 2 sizes part of this: in a lab test of stone flaking, the chance of a good flake per strike after 5 minutes of learning was 0.04 by imitation, 0.06 with basic teaching, 0.07 with gesture and 0.10 with spoken teaching (Morgan et al. 2015). That gives a starting ratio of about 1 : 1.5 : 2.5 for watching : simple teaching : spoken teaching (ESTIMATE, table). It sets ratios only, not hourly rates, and says nothing about play or taking part. Gains also scale with the model's skill (you learn more watching a good hunter) and with the learner's own curiosity and patience.

**3.4 Why children play, without a "children play" rule.** Decided (B1): each person has an hours budget per day, anyone can do any job, and how they split the day is learned from experience, never assigned. Each person scores uses of their hours by expected benefit. For a small child, real work pays little (low body capacity, low skill), and their food comes through sharing. A mind rule that all people value getting better at what they see others doing (Decided, F3: accepted as a trait that varies between people) makes play-practice the best-scoring use of a fed child's day. As the child grows, real work starts to pay, and the same scoring moves them from play to work. If food runs short, hungry children switch to foraging earlier. This is the play-to-work shift seen in the field.

**3.5 Who children learn from.** A learner gains skill only from the people they are near while those people work (the routes in 3.3). Who a child is near each day is not chosen by a learning rule; it falls out of things the sim already holds: kin (a nursing child is with its mother; households camp together), proximity (who goes on which trip, who works at which hearth, which playgroup is around) and trust (L5 bonds decide whom a young person tags along with or is allowed to join on a hunt). So early learning comes mostly from parents and close kin (vertical) because that is where small children are. Playgroups add older children (horizontal and oblique). In the teens, as a young person joins adult trips, they learn from whoever they go out with most often; if that is a skilled hunter they learn more per hour (3.3). No step picks a mentor. Whether lasting teacher-learner pairs appear is a result to count (section 7), not a rule.

**3.6 Hidden knowledge needs telling.** Some knowledge has steps you cannot see by watching: which plant is poisonous before it is eaten, how to share meat, where a distant flint source is, which sign means a storm. These pass mainly by talk and direct correction. The sources show most observed direct teaching among BaYaka children was about meat-sharing norms.

**3.6a Skills fade without use, but movement skills fade less.** A person who stops practising loses level slowly. Research pass 2 gives the direction and rough size from a meta-analysis of modern trained tasks (Arthur et al. 1998): overall loss d about -0.95; physical tasks lose less than thinking tasks (d -0.75 vs -1.15); speed holds up better than accuracy (d -0.32 vs -1.00); after more than a year without use people sit below 92% of their trained level. So for a motor skill (knapping, scraping) the work rate fades slowly and the hit or success chance fades faster; for a knowledge-type skill (which plant is safe, routes) the fade is about 1.5 times faster (ESTIMATE, table). Stored lazily as "day last used" (item 29).

**3.6b Copying is lossy.** Each time a shape or size is copied by eye, it shifts by a small random amount: about 3% per copy (measured 3.43%, Kempe, Lycett and Mesoudi 2012). In Morgan's chains, even taught skill fell to near-untaught levels by the fifth learner in a chain when the first expert was gone. Both come out of the mechanism if learners copy from their models' actual output; the 3% copy error is an input, the chain decline is a check (section 7).

**3.7 Replacing the current teach task.** The "teach" task stays, but it becomes "work slowly with a learner": the teacher's output falls for the day, the learner gains a step of skill (not a whole discovery), and a discovery is "held" by the learner only once their level crosses the working threshold.

## 4. Plugs into
- **L4 Bodies:** age, growth, strength as the body-capacity ceiling (Decided, D4: real measured strength ranges by sex, overlapping); energy of play; injury risk while practising (design 10).
- **L5 Minds:** curiosity, patience; bonds decide who children are near; trust for told knowledge.
- **L6 Knowledge:** per-person skill levels, gains per hour, decay, working thresholds; replaces the current `_teach`.
- **L7 Society:** sharing feeds children (which frees them to play); mentor bonds.
- **Items 24, 25, 29:** forecasting tables, maps and partial skills all pass through these routes.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Review scope | 58 publications on forager children's learning | SOURCED | [Lew-Levy et al. 2017, Human Nature](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5662667/fullTextXML) |
| Main learning routes | observation, play and participation are common; direct active teaching "rare", most in adolescence for hunting and complex tools | SOURCED | same |
| Ages of competence | hazard understanding by 6 (several groups); own tools at 4 to 5 (Batek, San, Kaytetye); competent food collectors by adolescence at the latest | SOURCED | same |
| Late-learned skills | Gidra bows not skilful until about 14; Cree women learn hide work 11 to 16; Gidra aged 35 to 45 have 4 times the hunting success of teens and young adults | SOURCED | same |
| Imitation by age (BaYaka) | 86% of imitative learning in children under 4; odds of imitating fall 47% per year of age, observing 30% per year | SOURCED | [Lew-Levy et al. 2019, Scientific Reports](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6668464/fullTextXML) |
| Play-practice share (BaYaka) | over 60% of childhood learning events; odds rise 42% per year of age | SOURCED | same |
| Direct teaching share (BaYaka) | 5.6% of learning entries; about 20% of tool-use events (3 of 14); 41% of teaching was about meat sharing | SOURCED | same |
| Time in play (BaYaka boys) | about a third of in-camp hours from age 5 to 12, then declining through the teens; girls shift to work earlier | SOURCED | same |
| Children's self-feeding | Hadza children forage on their own at 4 to 5 and supply up to 50% of their needs; Ju/'hoan children do not forage until early teens | SOURCED | [Kelly 2013, ch.7](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf) |
| Young Hadza foragers | "even very young children are capable of collecting a considerable amount of food" | SOURCED | [Crittenden et al. 2013, Evolution and Human Behavior](https://carta.anthropogeny.org/node/22130) |
| Lifetime balance | by 15, forager children had eaten over 25% of lifetime energy but acquired under 5% | SOURCED | [Kaplan et al. 2000, Evolutionary Anthropology](https://www.unm.edu/~jlancas/KaplanHillLancasterHurtado_2000_LHEvolution.pdf) |
| Skill curves by task | Ache fruit: max rate by about 20; vijulla fruit: 50% of adult rate only at 15; palm hearts asymptotic by 20; hunting returns peak about 35; Hadza women's root returns rise fourfold from 20 to 40 | SOURCED | same |
| Hunting skill by age (40 sites) | peak at about 33; 89% of maximum at 18; below 89% again only after 56; 23,747 records, 1,821 hunters | SOURCED | [Koster et al. 2020, eLife](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC7314517/fullTextXML) |
| Share of craft learning from parents | possibly 70 to 80% (Hewlett and Cavalli-Sforza 1986 and others) | SOURCED (as cited, disputed) | [Henrich 2004, American Antiquity](https://gwern.net/doc/sociology/2004-henrich.pdf), which notes later critiques |
| Gain per hour by route | watching < play < taking part < direct teaching | ASSUMPTION (ordering of play and taking part) | ordering follows the sources' descriptions; no per-hour rates found for play or taking part |
| Flake success per strike after 5 minutes, by route | imitation 0.04; basic teaching 0.06; gestural teaching 0.07; spoken teaching 0.10 (first learner, medians); 184 UK adults | SOURCED (lab, short learning, modern adults) | [Morgan et al. 2015, Nature Communications 6:6029](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC4338549/fullTextXML) |
| Starting ratio watch : simple teaching : spoken teaching | about 1 : 1.5 : 2.5 | ESTIMATE | 0.06 / 0.04 = 1.5; 0.10 / 0.04 = 2.5. Sets ratios only, not hourly rates |
| Knapping: fast-gain phase | first about 30 practice hours | SOURCED (17 modern novices, lab) | [Pargeter, Khreisheh and Stout 2019, J. Human Evolution 133](https://par.nsf.gov/servlets/purl/10109965) |
| Knapping: plateau | median score just under 3.5 of 5 from about 40 h to the end of training (74 to 89 h, median 84 h) | SOURCED | same |
| Knapping: hours to expert level | median 225 h (121 to 441); no novice reached expert in about 90 h | SOURCED (model extrapolation, not observed) | same |
| Knapping: working threshold | about 30 to 40 practice hours | ESTIMATE | end of the fast-gain phase in Pargeter et al. 2019; R8 section 3 |
| Other knapping training studies | 84 to 175 h of training | SOURCED (as cited in Pargeter et al., secondhand) | Hecht et al. 2014; Stout et al. 2015, in [Pargeter, Khreisheh and Stout 2019, J. Human Evolution 133](https://par.nsf.gov/servlets/purl/10109965) Table 1 |
| Complex craft mastery (stone adze making, Langda, New Guinea) | apprenticeships of 5 to 10 years; apprentices' blades mostly 6 in or less, experts' 8 in or more | SOURCED (news report of Stout's field study) | [Bower 2003, "The Stone Masters", Science News](https://sciencenews.org/?p=28423) |
| Copy error copying a size by eye | about 3% per copy (measured 3.43%) | SOURCED | [Kempe, Lycett and Mesoudi 2012, PLoS ONE 7:e48333](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC3493552/fullTextXML) |
| Ache hunting return by age | about 0.3 kg/h at 24 (peak strength), about 0.7 kg/h near 40; archery hits: men 4.2%, youths 0 of 70 | SOURCED (check only) | [Walker, Hill, Kaplan and McMillan 2002, J. Human Evolution 42](https://www.unm.edu/%7Erobwal/achehunt.pdf) |
| First big kill | Ju/'hoansi first buck at 15 to 18; Nunamiut several caribou alone by 15 to 16 | SOURCED (abstract plus extracts; check only) | [MacDonald 2007, Human Nature 18:386](https://link.springer.com/article/10.1007/s12110-007-9019-8) |
| Injury while learning to knap | about 47% of 173 modern knappers hurt themselves "often" or more; 23.1% ever sought medical care; most common session 2 hours | SOURCED (modern hobbyists, 87% wear eye protection) | [Gala, Lycett, Bebber and Eren 2023, American Antiquity](https://core-prod.cambridgecore.org/core/product/38646F8580956D68F2AFFDD9C98DD8B4/core-reader). A check on design 10's practice hazards, not a rate |
| Gain per practice hour, other skills (hide work, atlatl, bow, tracking, friction fire) | not set | ASSUMPTION | no measured hours to competence found (R8 gap 1). Hide scraping took 2 h for a 25 x 40 cm piece in one experiment (Harris 2012), which is a work time, not a learning curve |
| Working threshold, other skills | not set | ASSUMPTION | same |
| Skill decay without use, overall | d about -0.95 (178 effect sizes, 8,719 people) | SOURCED (modern trained tasks, mostly military and industrial: a stand-in) | [Arthur, Bennett, Stanush and McNelly 1998, Human Performance 11(1)](https://Www.Gwern.net/doc/psychology/spaced-repetition/1998-arthur.pdf) |
| Decay, physical vs thinking tasks | d -0.75 vs -1.15 | SOURCED (stand-in) | same |
| Decay, speed vs accuracy | d -0.32 vs -1.00 | SOURCED (stand-in) | same |
| Level after more than a year unused | under 92% of trained level | SOURCED (stand-in) | same, Discussion |
| Motor skill loss in the first unused year | about 8%, slower after | ESTIMATE | from "less than 92%" after more than a year (Arthur et al.) |
| Knowledge-type skill decay relative to motor | about 1.5 times faster | ESTIMATE | 1.15 / 0.75 = 1.53 |

## 6. Cost and performance
- Per person: one level per skill they touch (the catalog has about 20 entries, counted from the current catalog; dict is sparse). No new big storage.
- Per day: for each child, find adults working near them (same camp or same party), add small gains. A band of 40 with 15 children (ASSUMPTION: illustrative make-up, not a set value) is a few hundred small additions a day (ESTIMATE: 15 children x about 25 nearby adults). Cheap.
- Play is a task like others; it uses the existing utility scoring.
- Lock-in: the move from "whole discovery copied at once" to "levels built by hours" changes how fast every skill spreads. Old runs will not compare. Do it before calibrating anything else that depends on skill spread.

## 7. Test / yardsticks
- Plot output by age for each skill. Compare the shape (not the exact values) to Kaplan et al. and Koster et al.: easy gathering near adult levels by the late teens, hunting at about 89% of peak by 18, peaking near 33, above 89% until 56, about two thirds at 80, with some hunters in one band at about half the skill of others (Koster et al. 2020). Ache returns roughly double between 24 and 40 (Walker et al. 2002). First large kill at 15 to 18 (MacDonald 2007). A run where 12-year-olds cannot feed themselves on easy foods, or 25-year-olds out-hunt 35-year-olds, needs tracing back through the mechanism, not tuning.
- Copy chains: a skill passed learner to learner without the first expert should fade toward untaught levels within about five hand-offs (Morgan et al. 2015). Check, do not fit.
- For each teenager, report what share of their hunting and tool-making hours were spent beside one adult, and whether that adult is kin. Lasting one-to-one pairs may or may not appear; either is a result of who travels with whom (3.5).
- Share of children's learning events by route in the sim versus BaYaka: direct teaching should be a small minority; play-practice large.
- Bands in easy, safe, landmark-rich ground should see children forage earlier than bands on flat, dangerous ground (Hadza versus Ju/'hoansi pattern). This must come from risk and map memory, not a rule.
- Children's own food share: from small to large across bands, never set.

## 8. Open problems for the owner
1. **Per-hour learning rates exist only for knapping.** Research pass 2 gives knapping hours (Pargeter et al. 2019: fast gains to about 30 h, plateau near 84 h, expert at a median 225 h) and route ratios from a 5-minute lab task (Morgan et al. 2015). Hide work, atlatl, bow, tracking and friction fire still have no hours: ASSUMPTION. The knapping curve is used as an input (a body-and-mind fact like walking speed), so knapping output by age is no longer an independent test; hunting by age (Koster, Walker) stays a check, never a fit. Lab novices are modern adults: a stand-in.
2. **The current `_teach` code has untagged numbers**: 0.5 x (0.5 + patient) success chance and a 0.75 to 1.0 copy of the teacher's level. These are dials and should be retired.
3. **"Valuing getting better" is a mind rule.** Decided (F3): accepted as a trait.
4. **Hewlett and Roulette 2016** (teaching in Aka infancy) was found but its numbers were not extracted; worth a second pass.
5. **Sex differences in play and work** appear in the sources. They must come from body differences and who children are near, never from a rule. Decided (D4): strength comes from real measured ranges by sex, which overlap; and (B1) anyone can do any job, with the split of hours learned.
6. **Decay numbers are from modern trained tasks.** Arthur et al. 1998 studied mostly military and industrial training; its abstract and table differ slightly (table values used). Forager decay may differ. Keep flagged.

**Changed in research pass 2**
- Route ordering partly sized: watch : simple teaching : spoken teaching about 1 : 1.5 : 2.5 (ESTIMATE from Morgan et al. 2015).
- Knapping: working threshold about 30 to 40 h (ESTIMATE), plateau 84 to 90 h, expert median 225 h (121 to 441) (Pargeter et al. 2019). Was "not set".
- Complex craft mastery: 5 to 10 years (Langda adze makers). New.
- Skill decay: was "not set"; now d about -0.95 overall, physical -0.75 vs thinking -1.15, under 92% after more than a year (Arthur et al. 1998), with ESTIMATE rules (about 8% first-year motor loss; knowledge-type 1.5 times faster).
- Copy error about 3% per copy (Kempe et al. 2012); chain decline as a check (Morgan et al. 2015). New.
- Hunter checks extended: 89% of peak at 18, peak 33, two thirds at 80, twofold spread (Koster et al. 2020); Ache 0.3 to 0.7 kg/h (Walker et al. 2002); first big kill 15 to 18 (MacDonald 2007).
- Knapping injury check (Gala et al. 2023). New.
- Decided items applied: hours budget (B1), self-improvement trait (F3), strength by sex (D4).
- Still ASSUMPTION: hours for hide work, atlatl, bow, tracking, friction fire; per-hour rates for play and taking part; Hewlett and Roulette 2016 still not extracted.
