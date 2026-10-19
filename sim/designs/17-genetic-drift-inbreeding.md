# Design 17: Genetic drift and inbreeding (DRAFT, not locked)

Layer: L4 Bodies (inheritance, child deaths), L5 Minds (attraction), L7 Society (pairing, contact between bands). Strand: memory and culture (who meets whom).

## 1. What it is

Everyone carries a few hidden harmful gene copies that do nothing unless a child gets the same one from both parents. Related parents share more of these, so their children die more often. That is **inbreeding depression**. In a small group, which gene copies get passed on is partly luck, so the group's gene mix wanders over time. That is **genetic drift**. A band that only pairs within itself slowly becomes one big family, and its children start dying of it.

## 2. Why it matters to the sim

- The brief starts bands far apart with no overlapping land. If isolation costs nothing, the sim will happily run isolated bands for centuries, which real human groups could not do.
- With a real genetic cost, staying apart has a cost paid in dead children one or two generations later. Contact, visiting, seasonal gatherings and moving to marry into another band then matter for survival. The point is that nobody is told to do this. It should emerge because people want partners and the only good partners are elsewhere.
- Drift also lets small bands lose or keep harmful copies by chance, so two bands with the same size can have different fates. That is realistic variety, not noise.

## 3. Mechanism

### 3.1 Each person carries a tiny genome (cheap version)

- Pick a fixed set of **L gene places** (loci), at least 5,000. Standard load simulations use 20,000 genes; the effect stays "substantial" with 5,000 and is "greatly diminished" with 1,000 (Kyriazis et al. 2021). Each person has two copies of each place (one from each parent), stored as two short lists of the places where they carry a harmful copy. Almost everyone carries 0 to 3 harmful copies, so storing only the harmful places keeps this cheap even at 5,000 or 20,000 places.
- **Two kinds of harmful copy** (a two-class mix, the same shortcut Kyriazis et al. used because the full version was too slow):
  - **Lethal copies:** doubled up, the child dies or is sterile. Founders carry on average **0.29 per inherited copy** (Gao et al. 2015, 95% interval 0.10 to 0.84).
  - **Mild copies:** doubled up, they raise the child's death chance by a fraction. They carry the rest of the measured total of 0.7 lethal equivalents per inherited copy (Bittles and Neel 1994), that is about 0.41 lethal equivalents. How that 0.41 splits into number of copies times severity is not sourced (ASSUMPTION; table).
  - "Lethal equivalent" means enough harmful copies to cause, on average, one death if all were doubled up: one fully lethal copy, or two copies each with a 50% chance of killing.
- **New mutations:** each inherited copy gains a new lethal copy with a small chance per generation, from the measured target size (table). Without this, purging only ever goes one way.
- **A child** gets, at each harmful place either parent carries, the mother's or the father's version by a 50/50 draw from the seeded random generator (same seed, same result).
- If a child has a lethal copy from **both** parents at the same place, the child dies at a random age between birth and about 10 years (the age window in Bittles and Neel). A doubled mild copy adds its fraction to the child's death chance over the same window. The death goes through L4 like any other death.

Nothing here mentions cousins, rules or thresholds. Related parents share more harmful places only because they got them from the same grandparents. Drift happens because 50/50 draws in a small band change which places are common. Purging happens because children who die take their harmful copies with them. The Habsburg royal line shows purging is real and fast: its inbreeding load for child survival fell from about 4.0 to about 0.9 lethal equivalents within a few generations of repeated close marriage (Ceballos and Alvarez 2013). The most recessive, most harmful copies hide in large groups and show up when a group shrinks, so a band that splits off a big healthy network should look fine for a generation and then get worse.

**Founders.** Proposed from the research, needs Tyler's yes: founders share substantial **background** relatedness (one source population, many distant shared ancestors) but almost no **close-kin** relatedness. Real forager genomes before 10,000 years ago all show this pattern (Ringbauer et al. 2021, table). One way to build it without a dial: generate founders from a simulated source population of a stated size run for some generations before the start, then check the result against the forager yardstick (section 7). The source-population size is an ASSUMPTION (table).

**Outside people.** With the open map edge (decision A5), travellers and partners from the modelled outside populations bring their own genomes, drawn the same way as founders. Marriage into the outside is therefore a real route out of inbreeding.

### 3.2 Who pairs with whom (L5 and L7)

Pairing already exists in the sim. This design changes only what feeds it:
1. **Candidate pool**: unpaired adults of the other sex whom the person has actually met (same band, visits, barter meetings, gatherings).
2. **Attraction** comes from minds, not rules. There is NO rule banning kin. Incest avoidance must emerge from the Westermarck effect: people who lived in the same household during early childhood (before about age 6) lose sexual interest in each other.
   - Each person keeps a small tally per housemate: days spent in the same household while either one was under about 6. This is written by L7 households each day; nobody looks up a family tree.
   - When two people meet as adults, attraction is lowered in proportion to that tally. Full siblings raised together get the biggest drop. Siblings raised apart get none, so they CAN pair, as in real cases of separated siblings.
   - Parent and child: the parent cared for the child in the same household through the child's early years, so the same tally applies. The existing age preference also makes such pairs rare. How strongly the effect works from the parent's side is less well supported (see table).
   - The size of the drop is an ASSUMPTION (table): the evidence shows the effect exists, not its exact strength.
   - Everything else (temperament fit, standing, age) stays as the existing sim has it.
3. **Pressure** builds when a person stays unpaired (sim.py already counts `unpaired_days`). It raises interest in meeting outsiders and in attending gatherings.
4. **Moving to marry**: when two people from different bands pair, one moves (either sex, chosen by household and kin pull, since men and women in foragers are about equally likely to move: Hill et al. 2011).

### 3.3 What should emerge, without being told

- In a band of 40 that meets nobody, the pool of non-co-reared, age-matched partners is tiny. People either stay unpaired (fewer births) or pair with cousins raised in another household (more child deaths a generation later). Both are real costs of distance.
- Bands that meet others at seasonal food gluts (a berry season or fish run that can feed 100+ people for a while, as Hadza camps do) give their young people a bigger pool. Gatherings exist because food allows them, not because a rule calls them.
- Marriage moves between bands spread harmful copies thin again, so child deaths from inbreeding fall. The offset appears as a result, and the sim can measure it.

### 3.4 Relatedness for other systems

The same genome gives a real relatedness number between any two people (share of places with the same inherited copy). This can replace the rough `kin_r` in sim.py (0.5 / 0.125 / 0) for kin loyalty and sharing, but kin loyalty should still use **known** kin (raised together, told who is family), not hidden genes. People cannot see genes.

## 4. Plugs into

| Layer | Reads | Writes |
|---|---|---|
| L4 Bodies | births | child genome; inbreeding child deaths (birth to about 10) |
| L5 Minds | who was raised together; unpaired days; curiosity, boldness | attraction; interest in outsiders |
| L7 Society | contacts, visits, gatherings, marriage moves, splits, merges | pairings across bands; person moves |
| L10 Viewer | genomes | per-band inbreeding level (F), gene-place counts, a "how related is this band" chart |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Extra deaths in children of first cousins | about 3.5% more than in children of unrelated parents | SOURCED | Bittles and Black 2010, PNAS (abstract): https://researchportal.murdoch.edu.au/esploro/outputs/journalArticle/Consanguinity-human-evolution-and-complex-diseases/991005541422807891 |
| Same, from birth (incl. late miscarriage) to about age 10 | 4.4% (± 4.6) lower survival | SOURCED | Bittles and Neel 1994, Nature Genetics (abstract): https://researchportal.murdoch.edu.au/esploro/outputs/journalArticle/The-costs-of-human-inbreeding-and/991005542790107891 |
| Lethal equivalents per person, acting birth to about 10 | about 1.4 | SOURCED | Same |
| Lethal equivalents per inherited copy (gamete), total of all harmful copies | about 0.7 | SOURCED | Bittles and Neel 1994, as quoted by Gao et al. 2015 (full text, via R7): https://europepmc.org/articles/PMC4391560 . Also 1.4 ÷ 2 copies |
| Outright recessive lethals per inherited copy | 0.29 (95% credible interval 0.10 to 0.84) | SOURCED | Gao et al. 2015, Genetics (full text, via R7), Hutterite pedigree, 1,642 genotyped people. "Lethal" means death or sterility by reproductive age when doubled. Replaces the earlier design value of 0.7 for fully lethal copies |
| Mild (partial) load per inherited copy | about 0.41 lethal equivalents | ESTIMATE | 0.7 − 0.29. Gao says outright lethals are a "substantial fraction" but not all of the inbreeding burden |
| How the mild load splits (number of copies × chance each kills when doubled) | not set (for example 0.82 copies at 50% each) | ASSUMPTION | No source read gives the split. The example is arithmetic only (0.82 × 0.5 = 0.41) |
| Mutational target, fully recessive lethals | 6.8 × 10^4 base pairs (2.4 × 10^5 for nearly recessive) | SOURCED | Gao et al. 2015 (via R7) |
| New lethal copies per inherited copy per generation | about 0.0008 | ESTIMATE | 6.8 × 10^4 bp × 1.2 × 10^-8 per bp per generation (the mutation rate Gao used) = 8.2 × 10^-4 |
| Inbreeding coefficient F of a first-cousin child | 1/16 = 0.0625 | ESTIMATE | Standard pedigree arithmetic (chance both copies at a place came from one shared grandparent) |
| Check: predicted extra death for F = 1/16, all harmful copies | about 4.3% | ESTIMATE | 1 − e^(−0.7 × 0.0625). Matches the sourced 3.5 to 4.4% |
| Same, from the lethal copies alone | about 1.8% | ESTIMATE | 1 − e^(−0.29 × 0.0625). Shows why the mild class must exist: lethals alone give under half the measured cousin effect |
| Purging in a closed royal line | inbreeding load for child survival 3.98 (1450 to 1600) to 0.93 (1600 to 1800); mean kinship 0.0628 | SOURCED | Ceballos and Alvarez 2013, Heredity (abstract, via R7): https://europepmc.org/articles/PMC3716267 |
| Founder lethal lost by chance in a small pedigree | 68.7% of simulation runs (neutral copies 60.0%) | SOURCED | Gao et al. 2015 gene-dropping (via R7). Yardstick for purging plus drift |
| Global share in unions of second cousins or closer | about 10.4% | SOURCED | Bittles and Black 2010 |
| Ancient genomes with the long-ROH signature of close-kin parents | 54 of 1,785 (3.0%, CI 2.3 to 3.9), last 45,000 years | SOURCED | Ringbauer, Novembre and Steinrücken 2021, Nat Commun 12:5425, https://doi.org/10.1038/s41467-021-25289-w ; full text via R7: https://europepmc.org/articles/PMC8440622 . ROH (runs of homozygosity) are long stretches where both copies match, a trace of related parents. This is an **upper bound** on first-cousin unions, not a rate of them |
| Same signature from a small mating pool with no cousin unions | 34% of people in a randomly mating pool of 250; 8% in a pool of 500 | SOURCED | Same (simulation in the paper). First-cousin children cross the threshold 88% of the time, second cousins 20% |
| Background relatedness, foragers before 10,000 years ago | median short-ROH total 54.5 cM (all 43 individuals non-zero); western Eurasian foragers 13 to 66 cM | SOURCED | Same. cM (centimorgan) is a genetic length unit; short ROH reflect the mating pool over the previous 10 to 30 generations |
| Background relatedness, early farmers | about 17 cM; fell in all 8 regional transects with both | SOURCED | Same |
| Human long-term effective population size | 20,000 (species-wide working value, not regional) | SOURCED | Gao et al. 2015 (via R7). No Paleolithic regional Ne found |
| Size of the simulated source population that founders come from | not set | ASSUMPTION | Choose it so the founders' background relatedness lands near the forager 13 to 66 cM range; that range is a check, so the size must be argued from population evidence, not tuned to it |
| Sunghir, about 34,000 years ago | four people no closer than second cousins; inbreeding apparently avoided | SOURCED | Sikora et al. 2017, Science, via https://www.cam.ac.uk/research/news/prehistoric-humans-are-likely-to-have-formed-mating-networks-to-avoid-inbreeding |
| Typical forager structure | groups of about 25 loosely linked to perhaps 200 people | SOURCED (press summary) | Same page |
| Australian dialect tribe | equilibrium population "approximates 500 persons" | SOURCED | Birdsell, Current Anthropology: https://www.journals.uchicago.edu/doi/10.1086/201347 |
| White 2017 model | about 150 nearly safe from chance extinction; 40 to 60 survive only with loose marriage rules; under 40 failed; 500 not supported as a minimum | SOURCED | https://www.andywhiteanthropology.com/blog/how-few-hunter-gatherers-is-too-few-spoiler-alert-its-probably-a-lot-less-than-500 ; Project doc sim-survival-numbers.md 5.3 |
| White's model leaves out | space, distance, finding partners (would raise the minimum, author doubts by 2 to 3 times) | SOURCED | Same |
| Wildlife rule | Ne 50 (inbreeding) and Ne 500 (long-term), revised to 100 and 1,000; Ne is often 0.1 to 0.2 of head count | SOURCED | Project doc sim-survival-numbers.md 5.3 (Frankham et al. 2014) |
| Forager co-residence | 32 societies, over 5,000 people; bands include unrelated people; both sexes about equally likely to move | SOURCED | Hill et al. 2011 Science, via https://news.asu.edu/20110310_hunter-gatherers |
| Westermarck effect | raised together before about age 6 means low attraction; 14 of nearly 3,000 kibbutz marriages between peers | SOURCED | Project doc sim-believable-human-behaviour.md 3.6 |
| Westermarck effect strength (attraction drop per unit of early co-residence) | full drop after about 6 years of shared household before age 6; linear in between | ASSUMPTION | The kibbutz figure shows peers raised together rarely marry, but not how attraction scales with time together, nor how it works from the parent's side. Not researched further this pass. The kibbutz data are also non-kin peers, so they show the mechanism keys on co-rearing, not on kinship |
| Seasonal camps | Hadza usually 20 to 30, over 100 in berry season | SOURCED | Project doc sim-survival-numbers.md 5.4 |
| Rise in F per generation in a closed group | about 1 ÷ (2 × Ne) | ESTIMATE | Standard drift result for an idealised population (textbook formula, not read this pass) |
| A closed band of 40 | Ne about 4 to 8, so F rises about 6 to 12% per generation | ESTIMATE | Ne = 0.1 to 0.2 × 40 (wildlife ratio above); 1 ÷ (2 × 8) to 1 ÷ (2 × 4) |
| Extra child deaths after one closed generation (F about 0.06 to 0.12) | about 4 to 8% | ESTIMATE | 1 − e^(−0.7 × F) |
| Generation length | about 30 years | ESTIMATE | First birth about 19, births every 3.6 to 3.7 years to the early 40s (Project doc sim-survival-numbers.md 5.2); midpoint (19 + 42) ÷ 2 ≈ 30. Reviewer corrected from 28, which the shown arithmetic did not give; deaths of mothers would pull the real mean somewhat lower |
| Number of gene places L | at least 5,000; 20,000 is standard practice | SOURCED | Kyriazis, Wayne and Lohmueller 2021, Evol Letters (full text, via R7): https://europepmc.org/articles/PMC7857301 . Effect "remains substantial with as few as 5000 genes", "greatly diminished" at 1,000 |
| Chance unrelated parents share a lethal place, per child | about 0.0841 ÷ L (0.000017 at L = 5,000) | ESTIMATE | L × (0.29/L)² |
| Harmful copies as two classes (lethal and mild) | yes | SOURCED practice | Kyriazis et al. 2021 used a two-class mix because a continuous version was "extremely computationally intensive". Replaces the earlier ASSUMPTION "all harmful copies fully lethal" |
| Founders unrelated to each other | replaced: background-related, not close kin | SOURCED (pattern) | Ringbauer et al. 2021; Sikora et al. 2017. The level of background relatedness is a check, the source-population size is ASSUMPTION (row above) |

The ESTIMATE rows are the point: a band of 40 cut off for one generation reaches roughly first-cousin levels, which costs a few percent more child deaths every generation after, piling up. The sim needs no rule to show this.

## 6. Cost and performance

- Per person: two short lists of harmful places (usually 0 to 3 numbers each, a few more once the mild class is added). Under 100 bytes per person. 10,000 people is about 1 MB. L of 5,000 or 20,000 costs nothing extra, because only harmful places are stored.
- Building founders from a simulated source population is a one-off cost at world creation (seconds).
- Checking against the forager ROH yardstick needs real shared-segment tracking, which this cheap genome does not hold. The viewer can instead report pedigree F and share of children with near-kin parents; a true ROH check is an expensive later add-on (linked blocks).
- Per birth: merge two parents' lists with seeded 50/50 draws. Microseconds.
- Relatedness between two people is cheap from the lists, but only roughly (harmful places are few). If kin loyalty needs exact relatedness, use the pedigree (sim.py keeps parents and grandparents in `anc`; deeper ancestry costs more memory).
- Lock-in: the founders' harmful load and L are set once at world creation. Changing them later changes every lineage. Decide before the first long run.
- Expensive later: real linkage (genes inherited in blocks) and mild-effect genes. Not needed for the sourced effect.

## 7. Test / yardsticks

- After runs, compute F for every child born. Children of first cousins should die before 10 about 3.5 to 4.4% more often than children of unrelated parents. If not, the code is wrong. This is a check, not a tuning target.
- Share of children with first-cousin-or-closer parents (from the pedigree): the 3% in ancient genomes (Ringbauer 2021) is an **upper bound** on that rate, so a run well **under** 3% is not a fault. A run well **over** 3% is a warning sign, but not proof of loose attraction rules: the same ROH signature appears in 34% of a randomly mating pool of 250 and 8% of a pool of 500 with no cousin pairing at all. With a start world of a few hundred people, high background inbreeding is expected from pool size alone, and the test must compare pedigree cousin unions, not ROH-like F, against the 3% bound.
- Background relatedness at the start date should look like foragers (median about 54.5 cM short-ROH, range 13 to 66), not early farmers (about 17 cM). This needs the linked-block add-on (section 6); until then, compare mean pedigree kinship within and between bands.
- Purging: an inbred lineage's child-death excess should fall over a few generations (Habsburg load 3.98 to 0.93). A load that stays constant means purging is broken.
- Connected networks of linked bands should settle somewhere between White's 150 and Birdsell's 500. Fully isolated bands of 30 to 50 should drift into rising child deaths and some should die out.
- When F in a band rises, does that band's contact with others (visits, gatherings, marriage moves) rise in the next generation? It should, through unpaired pressure, not through any rule.

## 8. Open problems for the owner

1. **Kin avoidance now emerges; it is not a rule. Decided:** Westermarck-only kin avoidance (Tyler, D7). The earlier "known parents and siblings are not candidates" line was a cultural rule and is removed. Only the Westermarck effect (co-rearing lowers attraction) stands, and its strength is an ASSUMPTION. Real societies also add cultural marriage rules on top; in this design those would have to be discovered (L6), not built in. **Flag:** White 2017 found the strictness of marriage rules changes the minimum viable group size by 2.25 to 3.25 times. A looser, emergence-only setup may let small bands survive more easily than a rule-bound one. Decide before long runs whether learned marriage rules belong in L6.
2. **Gene place count L: closed** (at least 5,000, Kyriazis 2021). **Founder relatedness: needs a decision.** Research says founders should share background relatedness but not close kinship; the size of the source population used to build them is ASSUMPTION.
2b. **Lethal load conflict, settled by two classes.** Gao 2015 (0.29 outright lethals) is lower than the design's old 0.7. Using 0.7 with every copy fully lethal roughly doubles real lethal deaths; using 0.29 alone gives only about 1.8% extra death for cousin children, under half the measured 3.5 to 4.4%. Keeping both classes (0.29 lethal plus about 0.41 mild) matches both sources. The split of the mild class into copies and severity is ASSUMPTION and needs a decision before long runs.
3. **Wobst 1974** (minimum mating network size, often quoted as 175 to 475) was located but the paper was paywalled; its numbers are not used here.
4. **Ne for humans.** The 0.1 to 0.2 ratio is from wildlife. Human bands may differ. In the cheap genome version Ne is never typed in, so this only affects the ESTIMATE rows, not the sim.
5. **Seasonal gatherings depend on other designs.** Food gluts big enough to feed 100+ people at one spot must exist in L3 (berry seasons, fish runs, game drives). If L3 has no such pulses, gatherings cannot emerge, and isolated bands will suffer more than real ones did.
6. **Conflict with sim.py:** `kin_r` gives fixed 0.5 / 0.125 / 0 values. That is fine for kin loyalty but must not be used for genetic effects.
7. Several sources (Sunghir, Hill) were read through press pages or abstracts, not the full papers. Ringbauer 2021 and Gao 2015 were read in full in research pass 2.
8. **Open map edge (A5).** Partners from outside populations need genomes. Drawing them from the same source population as founders is the simple choice; how related the outside is to the map's bands is ASSUMPTION.

**Remaining gaps after research pass 2:** regional Paleolithic or Mesolithic Ne; the mild-load split; source-population size for founders; Westermarck strength; Wobst 1974; Ringbauer Supplementary Note 4 (formulas to turn ROH into a mating-pool size, not read).

### Changed in research pass 2
- **Lethal genes:** founders now carry 0.29 outright recessive lethals per inherited copy (Gao 2015), down from 0.7. The remaining 0.41 of the 0.7 total lethal-equivalent load becomes a mild class, so the cousin check still lands near 4.3%.
- **Gene places:** L is at least 5,000, following SLiM practice (Kyriazis 2021); was an ASSUMPTION "5,000 to 20,000".
- Two-class harmful copies replace "all fully lethal".
- New rows: mutational target 6.8 × 10^4 bp and new lethals about 0.0008 per copy per generation; Habsburg purging; Gao gene-dropping loss rates.
- **Ringbauer 3% test fixed:** it is an upper bound; small random-mating pools reach 34% (250 people) or 8% (500) with no cousin unions. The test now compares pedigree cousin unions, not ROH-like F.
- Added the forager background-relatedness yardstick (median 54.5 cM, 13 to 66 cM; farmers about 17 cM).
- Founders changed from "unrelated" to "background-related, not close kin" (proposal, needs Tyler's yes).
- Westermarck-only kin avoidance marked Decided (D7). Open map edge (A5) noted for outside partners.
