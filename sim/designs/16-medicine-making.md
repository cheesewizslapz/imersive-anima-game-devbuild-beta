# Design 16: Medicine-making, its own knowledge-and-making branch (DRAFT, not locked)

Layer: L6 Knowledge and making, acting on L4 Bodies. Strands: knowledge, materials, memory and culture.

## 1. What it is

Medicine-making is the techniques people learn for the sick and injured: cleaning and covering wounds, setting and splinting broken bones, scraping a rotten tooth, and trying plants as remedies. Each of these is taught and lost like any other skill; splinting and tooth scraping are known at start, the rest must be discovered. The plain act of caring (spending hours, bringing food and water, keeping warm, carrying) is not a technique; it is owned by design 10, section 3c. Plants are tried for real, with real risk: some help a little, most do nothing, and a few kill.

## 2. Why it matters to the sim

- Most of the benefit of early "medicine" is plain care: someone brings water, food and warmth so a sick or injured person does not die of thirst, hunger or cold while they recover. If the sim skips this, it overstates herbs and understates kindness.
- Without trial-and-error remedies, a band can never build folk medicine, false or true. With it, over generations we should see a mix of a few real remedies, many useless ones that persist, and sharp taboos around plants that killed someone.
- Injured hunters are a large share of adult loss. Splinting and wound care change who survives to teach.

## 3. Mechanism

### 3.1 Care works through the body model, not a care multiplier

The act of caring (who chooses to "tend X", the hours it costs, food shared, carrying on a move) is defined once, in design 10 section 3c. This file does not define it again. What matters here: care acts only through the body model. A sick or injured person still needs water, food and warmth every day (L4); if nobody brings them, the existing water-debt, hunger and cold rules decide whether they live. This file owns only the medical techniques a carer may know (section 3.4) and their physical effects. Together they replace the current sim.py care factor (`1 - 0.4 * care`) and herb factor (`0.6`), which are dials.

### 3.2 Every remedy has a hidden true effect and a visible believed effect

Each candidate remedy (a plant part, a fungus, moss, clay, honey, a procedure) is a catalog entry with:
- **True effect** (hidden from people): taken only from evidence. If there is no good evidence, the true effect is zero. Example rows in section 5.
- **Toxic effect** (hidden): dose and harm, for poisonous plants.
- **Dose and preparation needed**: how much, how prepared (chewed, boiled, poulticed), and the time it costs.

Each person who knows a remedy also holds a **believed effect**, built only from what they saw or were told.

### 3.3 Discovery by trial (each day, for a sick or injured person)

1. A person with an ailment, or someone caring for them, may try something. The chance rises with pain, with the curious trait, and with having seen the plant used before (by a person, or by watching an animal eat it). It falls with memories of bad outcomes from that plant.
2. The candidate must be physically present: the plant grows in that terrain (sim-ecosystem-by-terrain.md lists yarrow, willow, sphagnum, nettle and others by zone) and someone gathers it (task time).
3. The body applies the **true effect** and **toxic effect**. The illness then runs its natural course.
4. The person and onlookers judge by outcome. Recovery after a remedy raises its believed effect even if the remedy did nothing, because most illnesses end on their own. A death soon after lowers it sharply, and that memory spreads by gossip (bad news spreads faster, Project behaviour pattern P19).
5. Over many trials, remedies with a real effect should collect slightly more good outcomes than empty ones. Poisonous ones collect deaths fast because poison acts in hours. So real knowledge forms slowly and noisily. False remedies can persist for generations. That is the intended, honest result.

### 3.4 Procedures

| Procedure | What it physically does | Learned how |
|---|---|---|
| Wound cleaning | Removes dirt; with boiled water (if pottery or hot stones known) also cuts germ dose | Trial; seeing which wounds go bad |
| Wound covering (sphagnum, honey, hide) | Absorbs fluid; honey speeds some burns healing | Trial |
| Setting and splinting a bone | Holds the bone straight so it heals straight and the person can be moved without more damage | Trial; watching malunions |
| Tooth scraping | Removes decayed material from a cavity with a flint point | Trial on pain |

**Decided: setting and splinting a bone, and tooth scraping, are known at start** (decision C3). Each starting person holds them at some skill level; they are taught, and lost if every holder dies untaught. Wound cleaning, covering and all plant remedies still have to be discovered.

Carrying, feeding and warming the sick are not procedures; see design 10 section 3c. A procedure is applied during a "tend X" task from design 10, using that task's hours. Each procedure has a skill level that rises with practice (L6), so outcomes improve with experience. Trepanation in the Project research shows that pattern (about 40% survival Neolithic, up to about 78 to 80% later).

### 3.5 Fractures

A fracture marks a body part. Without splinting, there is a chance the bone heals crooked or not at all (permanent loss of working ability for that limb). With splinting, about 7% of closed long-bone fractures still heal crooked (Giza stand-in, section 5); the unsplinted share is not sourced. Healing time is real: about 6 weeks to callus, about 3 months to most strength. An open fracture (bone through skin) is fatal about half the time without antisepsis, mostly through infection. Wound cleaning, once discovered, can lower that through the germ dose; by how much is not sourced. The work loss from a crooked heal comes from the Tsimane fracture data (section 5).

### 3.6 Wound infection

Every open wound has an infection chance set from measured rates (section 5): about 3% for a cleaned and closed cut, about 2 times that if dirty, about 3 times on the legs or for cuts over 5 cm. Those rates all come from wounds that were cleaned and closed, so an untreated forager wound sits higher by an amount not yet sourced. Wound cleaning, if discovered, moves a wound from the "dirty" to the "cleaned" rate. This is where cleaning earns its value, so its true effect is sourced in direction and size.

## 4. Plugs into

| Layer | Reads | Writes |
|---|---|---|
| L2/L3 | which plants grow where, season | gathering of remedy materials |
| L4 Bodies | sickness, injury, fracture, tooth decay, pain | effects of remedies and procedures, poisoning, death |
| L5 Minds | curious, kind, patient traits; memory | believed effects; good and bad remedy memories |
| L6 Knowledge | catalog of remedies and procedures; teaching | skill levels; knowledge lost when holders die |
| L7 Society | who cares for whom (from design 10's "tend X" choice); kin | status of skilled healers |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Willow bark extract for low back pain | "moderate evidence" of effect at up to 240 mg salicin a day, up to 6 weeks | SOURCED | Vlachojannis, Cameron and Chrubasik 2009, Phytother Res: https://research.usq.edu.au/item/q5vw1/a-systematic-review-on-the-effectiveness-of-willow-bark-for-musculoskeletal-pain |
| Willow bark for osteoarthritis, rheumatoid arthritis | conflicting / no significant effect | SOURCED | Same |
| Salicin in medicinal willow bark | above 1% of dry weight (standards) | SOURCED | https://www.drugs.com/npp/willow-bark.html |
| Dry bark for 240 mg salicin a day | 24 g or less, if all salicin is extracted | ESTIMATE | 240 mg ÷ 1% ; real chewing or boiling extracts an unknown share |
| Share of salicin a hot-water soak or chewing gets out | not set | ASSUMPTION | No source read; trials used ethanol extracts |
| Willow side effects | stomach upset; bleeding risk; allergy in aspirin-sensitive people | SOURCED | https://www.drugs.com/npp/willow-bark.html |
| Willow for fever | not supported by the evidence read | SOURCED | Project doc sim-ecosystem-by-terrain.md (page did not clearly support bark itself) |
| Sphagnum moss absorbency | up to 22 times its weight, about twice cotton | SOURCED | https://www.smithsonianmag.com/science-nature/how-humble-moss-helped-heal-wounds-thousands-WWI-180963081/ |
| Sphagnum stops bacteria | claimed from acidity; no study cited | ASSUMPTION (true effect set to 0 beyond absorbency) | Same page gives no trial |
| Honey on partial-thickness burns | heals about 4.68 days faster than standard dressings (high-quality evidence, 2 trials, 992 people) | SOURCED | Jull et al. 2015 Cochrane: https://www.cochrane.org/evidence/CD005083_honey-topical-treatment-acute-and-chronic-wounds |
| Honey on infected surgical wounds | healing risk ratio 1.69 (1 trial, 50 people, moderate quality) | SOURCED | Same |
| Honey on most other wounds | inconclusive | SOURCED (true effect 0) | Same |
| Water hemlock death rate | 30% of reported poisonings, 1900 to 1975 | SOURCED | CDC MMWR 1994: https://www.cdc.gov/mmwr/preview/mmwrhtml/00026056.htm |
| Water hemlock lethal amount | a 2 to 3 cm piece of root can kill an adult | SOURCED | Same |
| Water hemlock time course | symptoms 15 to 90 min; seizures; death in hours | SOURCED | Same |
| Water hemlock look-alikes | wild parsnip, carrot, celery family | SOURCED | Same; Project doc sim-ecosystem-gaps-PARTIAL.md |
| Yarrow | traditional wound remedy; can be confused with fatal hemlock | SOURCED (use, not effect) | Project doc sim-ecosystem-by-terrain.md; true effect not tested here, so 0 |
| Villabruna tooth | about 14,000 years ago; man about 25; lower right third molar; decay scraped with flint points; polished by later chewing, so he survived it | SOURCED | Oxilia et al. 2015, Sci Rep, via https://www.drbicuspid.com/dental-specialties/smile-design/restorations/article/15371113/study-oldest-dentistry-found-in-14000yearold-tooth |
| Next-oldest dental work | about 13,000 years ago, bitumen, hair and fibre filling (Italy) | SOURCED | Project doc sim-era1-stone-to-neolithic.md, M4 |
| Neanderthal healed major trauma | 79 to 94% of specimens | SOURCED | Project doc sim-era1-stone-to-neolithic.md, M1 |
| Bonn-Oberkassel dog, about 14,000 years ago | survived 2 to 3 bouts of probable distemper of 5 to 6 weeks each; researchers say only possible with warmth, food, water and cleaning | SOURCED | Janssens et al. 2018: https://www.universiteitleiden.nl/en/news/2018/02/emotional-bond-between-humans-and-dogs-goes-back-14000-years |
| Wild orangutan self-treatment | chewed a medicinal vine onto a face wound; wound closed in about 5 days, no infection after a month | SOURCED | Laumer et al. 2024, via https://www.smithsonianmag.com/smart-news/in-a-first-an-orangutan-healed-his-own-wound-using-a-known-medicinal-plant-180984285/ |
| Fracture healing | callus about 6 weeks (adults); about 80% strength by 3 months; full remodelling up to 18 months | SOURCED | https://en.wikipedia.org/wiki/Bone_fracture |
| Open fracture infection | about 30% (with modern treatment) | SOURCED | Same |
| Open fracture death before antisepsis | about 50% | SOURCED | JBJS OrthoBuzz 2016, "JBJS Classics: Antibiotics and Open Fractures", http://orthobuzz.jbjs.org/2016/03/22/jbjs-classics-antibiotics-and-open-fractures/ (historical summary). Used for an open long-bone fracture with no cleaning |
| Closed long-bone fractures healing crooked, with splinting | about 7% (3 of 45) | SOURCED | "Success of long bone fracture healing in ancient Egypt", Acta Med Hist Adriat, https://ojs.srce.hr/amha/article/view/19356 (abstract). Old Kingdom farmers, stand-in |
| Infection of cleaned and closed cuts | 2.6%; legs 7.6%; over 5 cm 6.7%; dirty about 2 times | SOURCED | Quinn, Polevoi, Kohn, Emerg Med J 31(2):96, https://emj.bmj.com/content/31/2/96 (abstract). Modern care |
| Infection of cuts, no-antibiotic trial arms | 1.1% to 15% across 5 trials | SOURCED | BestBETs, https://bestbets.org/bets/bet.php?id=1037 (wounds still cleaned and closed) |
| Femur fracture deaths, WWI | 80% fell to 20% once the Thomas splint was used (1916 to 1918) | SOURCED | https://blog.nationalarchives.gov.uk/thomas-splint (war wounds, with transport; not directly a forager number) |
| Men with spine fracture who stop hunting (Tsimane) | 38% vs 13% without fracture | SOURCED | Stieglitz et al. 2020, eLife: https://cdn.elifesciences.org/articles/62883/elife-62883-v2.pdf |
| Days unable to work (Tsimane; Yora men) | about 10% of days; 11% of days | SOURCED | Same (citing Gurven et al. 2012 and others) |
| Smallpox death: endemic with nursing vs epidemic with collapse of care | 8 to 10% vs 43 to 55% | SOURCED | Project doc sim-survival-numbers.md 6.2 (authors blame missing nursing for part of the gap) |
| Trepanation survival | about 40% Neolithic; up to 78 to 80% later | SOURCED | Project doc sim-era1-stone-to-neolithic.md, M5 |
| Malunion share for an unsplinted long-bone fracture | not set | ASSUMPTION | Still not found after research pass 2. Only the splinted share (about 7%) is sourced |
| Wound infection share with no cleaning at all | not set | ASSUMPTION | All trial arms cleaned and closed wounds (R6 gap 10). Sim uses the dirty-wound rate (about 2 times cleaned) as a floor until sourced |
| How much cleaning lowers open-fracture death | not set | ASSUMPTION | No source separates cleaning from other care |
| Base chance a person tries an unknown plant on an ailment | not set | ASSUMPTION | Behaviour; no source. Must come from traits, not a fixed rate |

## 6. Cost and performance

- Catalog: tens of remedy entries, each a few numbers. Negligible.
- Per person: believed effect for each remedy they know (a small map). A few dozen bytes.
- Trials happen only when someone is sick or hurt, so cost tracks illness, not population.
- Care through the body model costs nothing extra: it reuses the water, food and warmth rules.
- Lock-in risk: if "true effect" is ever tuned to make healers look good, the branch becomes a dial. Keep true effects in a separate file with a source on every row, and default every unsourced remedy to zero.

## 7. Test / yardsticks

- Sick people with carers should survive more often than those without, through fewer thirst and hunger deaths. The gap should look like the endemic vs collapse smallpox contrast (several times), not a fixed percentage.
- After several generations, check the share of known remedies with a non-zero true effect. Expect a minority. If most known remedies are real, learning is too clean.
- Poison taboos (water hemlock) should form faster than useful-remedy knowledge, because poison acts in hours.
- Healed fractures in skeletons of the dead: compare to the Neanderthal 79 to 94% healed-trauma figure.
- Dental scraping, if discovered, should appear after starchy foods raise tooth decay, not before.

## 8. Open problems for the owner

1. **Most recovery numbers are modern, wartime or ancient-farmer stand-ins.** Research pass 2 added open-fracture death (about 50% pre-antisepsis), splinted crooked heals (about 7%, Giza) and cleaned-wound infection (about 3%). Still missing: unsplinted crooked-heal share and infection in wounds never cleaned. The design avoids needing them for care itself, because care acts through water, food and warmth.
2. **Splinting is known at start, so the "unsplinted" rate only matters if the skill is lost** or no holder is present. That lowers the cost of the gap, but it does not remove it.
3. **Salicin extraction by chewing or boiling** is unknown. Willow's true effect in the sim should stay small until this is sourced.
4. **Placebo.** Pain relief from belief is real in trials, but no source read gives a size for it here. Leaving it out is the safe default; it would make useless remedies feel slightly helpful.
5. **Conflict with sim.py:** `herbs` knowledge cutting deaths by 40% and `care` cutting deaths by up to 40% are dials. Replace with this branch.
6. **Who heals** must not be scripted by sex. The Project research notes women often held plant remedies in many cultures; in the sim this should emerge from who gathers plants and who stays with the sick, not from a rule.

Decided (moved out of open problems):
- **Villabruna / tooth care:** tooth scraping is known at start (decision C3), alongside splinting. Both can be lost if untaught.

### Changed in research pass 2
- Open fracture: added about 50% death before antisepsis (SOURCED), used for open long-bone fractures with no cleaning.
- Splinted crooked-heal share: about 7% (SOURCED, Giza stand-in); unsplinted share still ASSUMPTION.
- Added wound infection rates (2.6% cleaned; 1 to 15% in no-antibiotic trials; dirty x2; legs and long cuts about x3) and a new section 3.6 that gives wound cleaning a sourced effect.
- Splinting and tooth scraping moved from "discover or start?" to known at start.
