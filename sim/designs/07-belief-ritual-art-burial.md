# Design 07: Belief, ritual, art, music and burial (DRAFT, not locked)

Date 2026-10-14. Layers: L5 Minds, L6 Knowledge and making, L7 Society. Strand: memory and culture. Links to Design 01 (language) and to research patterns P29 (omens) and P32 (shared ritual) in `research/2026-10-14-sim-believable-human-behaviour.md`.

## 1. What it is
People who lose someone, or live through something big, sometimes spend spare time and materials on acts that do not feed anyone: covering a body, putting a tool in a grave, rubbing red earth on the dead, cutting marks into rock, carving a figure, singing, playing a bone pipe. Nobody is told to do this. A grieving person picks an act they can afford, others copy it, and a copied act repeated by enough people becomes what an outsider would call a custom. A remembered cause-and-effect guess that the whole band shares ("the dead tree brings death") is what an outsider would call a belief.

## 2. Why it matters to the sim
- **Memory outlives people.** Without marks and stories, everything a band knows dies with its holders (L6 already loses knowledge on death). A rock mark or a retold story lets a place or event stay known for generations.
- **It costs real food and tools.** A grave with 100 tools in it (Anzick, below) is 100 tools nobody can use. Bands that spend heavily on the dead in a bad year can starve. Leaving this out makes every band look perfectly thrifty, which is not human.
- **It makes bands different from each other.** Two bands with different customs and stories read as strangers at a gathering (Design 09). Shared customs are a sign of shared history, the same way shared words are (Design 01).
- **Storytellers matter.** Among the Agta, skilled storytellers were chosen as campmates about twice as often and had more surviving children (Smith et al. 2017, numbers below). Leaving story out removes one route by which some people gain standing without strength.

## 3. Mechanism (step by step, all emergent)
**What each person holds (new):**
- `acts`: a short list of acts they have done or seen, each with kind, cue (what triggered it), place and day. Kept in the existing private memory, no new store.
- `beliefs`: at most a few hardened omens (P29): a cue, an outcome, and a strength. Already proposed in P29.

**What each band holds (new):** a list of shared practices (P32): kind, cue, how many living people have done it, last day done. A few entries per band.

**What the world holds (new):** made objects that outlast their maker: grave (cell, who, goods list), rock mark (cell, subject memory id), carried object (figure, pipe; held by a person, passed on at death). Each has a material and a decay rule.

**Daily and event steps:**
1. **Death (event).** Close kin and inner-ring friends get a grief memory (already in sim.py, lines 866 and 1087). Each griever with grief above their own threshold picks one act from what they know, scored like any task: grief strength times bond, minus cost in hours and material, minus food urgency. Options and their costs:
   - leave the body (no cost);
   - cover it with stones or dig a pit (hours, needs a digging tool for a pit);
   - place one of the dead person's things with them (that item leaves use for good);
   - put ochre on the body (needs ochre already held; ochre comes from clay cuts and river banks, see dye research);
   - share food at the grave (a feast: stores eaten at once instead of spread out).
   Nothing in the list is unlocked by a "religion" step. Burial needs no prior discovery (catalog O4, needs first: none). Ochre needs O1.
2. **Copying.** Anyone who witnesses an act stores it. Next time the same cue happens to them, the witnessed act enters their options, weighted by the prestige of whoever they saw do it (P35). When 3 or more living band members have done the same act for the same cue, it becomes a band practice (P32 threshold, ASSUMPTION). A practice that no living person has done fades when the last one dies, exactly like a word (Design 01, step 7).
3. **Making marks and objects (spare time).** On a day where a person's food and warmth needs are met and they hold a strong memory (a dead person, a big kill, a disaster, an omen), "make" joins their task options with a small score from that memory's strength times curiosity. It costs hours (see table), a material they can reach (stone face, bone, antler, ivory, charcoal, ochre), and craft skill. The object stores which memory it is about.
4. **Objects as memory cues.** When someone passes a rock mark, handles a figure, or stands at a known grave, they recall the linked memory. If they never lived it, they get a weak secondhand copy ("story") from whoever is with them. This is how an event reaches people born after it. Rock marks do not decay in human time scales (Creswell engravings are at least 12,800 years old); wooden or skin objects do (decay rate ASSUMPTION).
5. **Evening talk and music.** If the band has fire and wood to spare, it gains firelight hours after dark. Firelight can add up to about 4 hours to the day (Dunbar 2014, on Wiessner's data). Night talk among the Ju/'hoansi centred on stories, song, dance and ceremony, while day talk centred on work and gossip (Wiessner 2014 abstract). The share "over 80% of night talk is stories" is ASSUMPTION (VERIFY): the figure that reached us came secondhand and neither paper's full text could be read. It is not used as an input; story telling is one evening act among the others. Each evening, one person tells one charged memory to the people at the fire; listeners get a weak copy. Singing or clapping costs nothing but those hours. A bone pipe needs a hollow bird or animal bone plus holes (craft). The fuel is real: the evening fire burns wood from the band store.
6. **Belief.** An omen (P29) that more than half the band holds, and that is told at the fire, is a shared belief. It biases choices (avoid a place, do an act before a hunt). It can be wrong and costly. Nothing removes it except it failing often enough in front of enough people.

**Effects on people (all small, all tagged):**
- Doing a grief act, or taking part in a shared band practice for a death, lowers the doer's grief strain faster than doing nothing: ASSUMPTION (no measured size found). **This is the only place the strain-relief effect of ritual is defined.** Design 13 (grief and strain) reads it from here.
- Doing a practice together nudges bonds among those present. **Decided (Tyler F1): this is an on/off switch; run and report both.** The size is now read from the research (Rennung and Göritz 2016, a meta-analysis, which means a study that pools many experiments; "g" is its effect-size scale, where 0.2 is small and 0.5 medium):
  - all 60 experiments, all outcomes: g 0.48;
  - helping behaviour only, when the experimenter did NOT know which group a person was in ("blind"): g 0.07, which cannot be told from zero;
  - liking and closeness (attitudes), blind experimenter: g 0.31.
  So when the switch is ON, a shared practice raises people's **opinion** of those who took part with them a little, and does **not** directly change who shares food or helps. Any change in sharing must then come only through the existing opinion-to-sharing link, not from a separate ritual push. The size of that opinion nudge on the sim's own opinion scale is still ASSUMPTION (there is no way to convert g into the sim's units without a choice).
- Painful or costly shared acts were followed by more giving among performers and onlookers in one field study (Xygalatas et al. 2013, 86 men, Mauritius). One study; no size usable as a number.
- Storytelling skill raises the chance of being chosen as a campmate (SOURCED, Smith et al. 2017, correlational).

## 4. Plugs into
- **Reads:** L4 deaths; L5 grief memory, bonds, traits (curious, kind), omens; L6 known materials and craft skill; L3 cells with ochre, stone faces, bone from kills; L1 day and fire hours; band food stores.
- **Writes:** L5 memories (story copies, practice acts), small bond and strain changes; L6 tool and material stock (goods withdrawn into graves); L3/L2 world objects (graves, marks) on cells; L7 band practice list; L10 chronicle lines ("X was buried with her spear and red earth").
- **Language (Design 01):** stories carry names of the dead, places and things. Telling a story is a word-copying event, so evening talk speeds word spread inside a band. Rock marks keep place names alive as cues.
- **Gatherings (Design 09):** shared practices between bands show up as similarity; gatherings are where practices and stories jump between bands.

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Ivory figure (Lion Man, 31 cm, about 40,000 years old): time to make with stone tools | more than 400 hours | SOURCED | Experimental replica by Wulf Hein, via [British Museum blog](https://www.britishmuseum.org/blog/lion-man-ice-age-masterpiece) |
| Anzick child burial, Montana, about 12,990 to 12,840 BP: grave goods | more than 115 tools (about 100 stone, 15 antler), all with the child coated in red ochre; tools show use-wear (used, not made for the grave) | SOURCED | [Wikipedia: Anzick-1](https://en.wikipedia.org/wiki/Anzick-1) |
| Upward Sun River, Alaska, about 11,500 cal BP: two infants (about 6 weeks; late-term fetus) | 4 antler rods, 2 lanceolate points, 1 biface, all ochre-coated, pit about 40 cm under a hearth in a house; summer occupation (mid-July to early August) | SOURCED | [Potter et al. 2014 PNAS, accepted manuscript](https://researchonline.ljmu.ac.uk/653/1/PNAS%20accepted.pdf) |
| Same site: a 3-year-old cremated in the house hearth | no grave goods | SOURCED | Same |
| Hilazon Tachtit funeral feast (12,400 to 12,000 BCE) | 86 tortoises, at least 3 aurochs | SOURCED | Project doc `sim-era1-stone-to-neolithic.md` O4, citing [Wikipedia: Natufian](https://en.wikipedia.org/wiki/Natufian_culture) |
| Food value of that feast, using bison as an aurochs stand-in | about 700,000 kcal, about 285 person-days | ESTIMATE | 3 x 233,000 kcal per bison (project `sim-pass2-energy-and-meat.md`) = 699,000; / 2,450 kcal per person-day (brief's band average) = 285. Tortoises not counted. Aurochs size is a proxy, flagged |
| Bonn-Oberkassel double burial (man, young woman, dog), about 14,000 BP | elk-antler carving, carved bone, a second dog's tooth; the puppy had survived distemper, needing weeks of care | SOURCED | [Wikipedia: Bonn-Oberkassel dog](https://en.wikipedia.org/wiki/Bonn%E2%80%93Oberkassel_dog) |
| Bird-bone flutes, Eynan-Mallaha, about 12,000 years old | 7 pipes (1 whole, 6 broken) from teal and coot wing bones; make falcon-like calls | SOURCED | Davin et al. 2023, Sci. Rep. 13:8709, via [Sci.News](https://www.sci.news/archaeology/natufian-flutes-11991.html) |
| Rock engravings, Creswell Crags, England | at least 12,800 years old (uranium-series on crust over the marks); bison and other figures | SOURCED | [University of Bristol 2005](https://www.bristol.ac.uk/news/2005/690.html) |
| Hours added to the day by firelight | up to about 4 | SOURCED | Dunbar 2014 PNAS commentary on Wiessner, [PMC4191795](https://pmc.ncbi.nlm.nih.gov/articles/PMC4191795) |
| Ju/'hoansi night vs day talk (174 conversations plus 68 texts) | night: stories, singing, dancing, ceremony; day: work matters and gossip | SOURCED | Wiessner 2014 PNAS 111:14027, https://doi.org/10.1073/pnas.1404212111 (abstract read, PMC4191796) |
| Share of Ju/'hoansi night conversations that were stories | more than 80% | ASSUMPTION (VERIFY) | Secondhand; Wiessner 2014 and Dunbar 2014 full texts could not be read (checked 2026-10-14). Same row in design 13 |
| Agta: skilled storytellers chosen as campmates | odds ratio 1.95 | SOURCED | [Smith et al. 2017, Nat. Commun. 8:1853](https://pmc.ncbi.nlm.nih.gov/articles/PMC5717173) (correlational) |
| Agta: extra living children of skilled storytellers | 0.53 (95% CI 0.10 to 0.96) | SOURCED | Same |
| Agta camps: share given away in a sharing game per 1% more storyteller nominations | +2.2 percentage points | SOURCED | Same (18 camps, about 290 players) |
| Stories about social behaviour, 89 stories, 7 forager groups | about 70% | SOURCED | Same |
| Firelight evening talk among foragers, recorded conversations total | not retrieved | gap | Wiessner 2014 full text blocked |
| Hours to dig a burial pit with a digging stick | unknown | ASSUMPTION | No measured digging rate found; derive from body effort later or test 2 to 8 hours as a range and report sensitivity |
| Hours to make a bird-bone pipe | unknown | ASSUMPTION | Potengowski et al. 2023 (J. Music Archaeology 1) describes reconstructions but the times were not readable |
| Hours to grind ochre per body coating | unknown | ASSUMPTION | No experiment found |
| Hours per rock engraving | unknown | ASSUMPTION | No experiment found |
| Practice threshold: people who must share an act before it is a band practice | 3 | ASSUMPTION | From P32 in project research; no source; test 2 to 5 |
| Grief relief from a grief act | unknown size | ASSUMPTION | Run on and off |
| Moving in sync, effect on cooperation, all 60 experiments | g 0.48 (0.39 to 0.56) | SOURCED | [Rennung and Göritz 2016, Z. Psychol. 224:168](https://opus.bibliothek.uni-augsburg.de/opus4/files/97119/2151-2604_a000252.pdf), via research pass 2 R8 |
| Same, helping behaviour only | g 0.45 (0.30 to 0.60), k 35; 0.31 after a publication-bias fix (trim-and-fill) | SOURCED | Same |
| Same, helping behaviour, blind experimenter | g 0.07 (-0.19 to 0.33), k 9; not different from zero (aware experimenter 0.63) | SOURCED | Same |
| Same, liking and closeness (attitudes), blind experimenter | g 0.31 (0.13 to 0.48), k 11 (aware 0.60) | SOURCED | Same |
| Share of sync studies where the experimenter knew the group | about 75% | SOURCED | [Atwood, Schachner and Mehr 2022, Open Mind 6:280](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC9987344/fullTextXML), via R8 |
| Mogan, Fischer and Bulbulia 2017 meta-analysis | "weak to moderate"; exact size not read | SOURCED (wording only) | Via Atwood et al. 2022; gap for the number |
| Bond nudge from a shared practice, in sim opinion units | switch OFF: 0. Switch ON: a small opinion-only nudge, size not set | ASSUMPTION (switch decided, F1) | Direction and ratio from the rows above: attitudes yes (0.31), helping no (0.07). Converting g to sim opinion units has no source; report the size used |
| Costly ritual and later giving | direction only | SOURCED (direction) | Xygalatas et al. 2013 Psych. Sci., 86 men, via [PsyPost](https://www.psypost.org/painful-and-extreme-rituals-enhance-social-cohesion-and-charity/) |

## 6. Cost and performance
- Memory: practices are a few entries per band; acts and beliefs live in the existing private memory. World objects grow without limit if never removed: graves and marks are at most about 200 per band per century (ESTIMATE: a stable band of 40 has about 2 births a year in the project survival doc, so about 2 deaths a year; 2 x 100 = 200 deaths, and only some get an act). Keep objects in one list with a cell index. Cheap.
- CPU: work happens on deaths (rare), on "make" days (rare), and once per evening per band (one story). The cue check (passing a mark) is a lookup of objects in the current cell, cheap if objects are indexed by cell.
- Lock-in: objects linked to memory ids means memory ids must stay stable for the life of the run. Decide that now; it is cheap now and painful later.
- Evening hours: **Decided (Tyler B1): the day is an hours budget open to everyone.** Evening talk, singing and making simply take hours from that budget (firelight adds up to about 4 hours after dark), so no separate step is needed.

## 7. Test / yardsticks (checking only, never tuning)
- Burials should be uneven: many deaths get no act; a few get heavy goods. Real late Ice Age burials in North America are very rare (the Upward Sun River authors call the infants the youngest Late Pleistocene people known for the Americas). We have no sourced share of deaths that got burial, so report the sim's share and do not judge it.
- Graves with goods should cost visible tool stock. Check that tool counts dip after a rich burial.
- Practices should differ between bands that never meet and converge between bands that meet often (same test shape as Design 01).
- Storytellers: check whether people with high story counts get chosen as campmates or partners more. Compare to the Agta odds ratio of about 2 as a direction check, not a target.
- Repeat a seed: identical graves, marks and practices.

## 8. Open problems for the owner
1. **Most costs are unmeasured.** Grave digging, ochre grinding, engraving and pipe making have no measured hours. They are ASSUMPTION rows. Only the ivory figure (400+ hours) is measured.
2. **Decided (F1): the ritual bond effect is an on/off switch, run and report both.** Research pass 2 settles the direction: with blind experimenters, moving together changes liking (g 0.31) but not helping (g 0.07). So the ON setting nudges opinion only. The size in sim units is still ASSUMPTION.
3. **Decided (B1): hours budget per day.** Evening talk and music use firelight hours from the same budget.
4. **"Make" score.** The make option needs a score scale like every other task. Its weights would be new untagged numbers; they must enter the constants ledger as ASSUMPTION.
5. **Belief can kill.** A wrong shared omen can starve a band (avoid the best hunting ground). This is realistic and should be allowed (plan item 12, honest failure), but the owner should know it can happen.
6. **Prestige copying (P35) has no source** in the project research; the copying step leans on it.
7. **Grief timing link.** Design 13 now has grief rising over 4 to 6 months, not fading from day 1 (R8, Maciejewski 2007). Grief acts in step 1 are still triggered at the death; whether a later act (a visit to the grave, a story at the fire) happens at the grief peak months later falls out of the grief curve. No change needed here, but the grief-relief size is still ASSUMPTION.

**Gaps still open:** hours to dig a pit, grind ochre, engrave rock, make a bone pipe; practice threshold (3); grief-relief size; opinion-nudge size; Mogan 2017 exact effect; share of Ju/'hoansi night talk that was stories.

**Changed in research pass 2**
- Ritual bond row: "unknown, may be zero" replaced by sourced effect sizes (Rennung and Göritz 2016: 0.48 overall, 0.07 behaviour with blind experimenters, 0.31 attitudes with blind experimenters; Atwood 2022: about 75% of studies not blind).
- Mechanism: the ON setting now nudges opinion only, not food sharing or help directly.
- Open problems 2 and 3 closed by Tyler's decisions F1 (switch) and B1 (hours budget).
