# 13. Mental health, grief, and boredom

## 1. What it is

People who lose someone close carry that loss for months. It colours their mood, how well they sleep, how much they want to work, and whom they seek out. People cut off from friends and kin wear down in a similar, slower way. On the other side, when bellies are full and work is done, idle hours turn into talk, play, music, making things for their own sake, and wandering to see what is over the hill. This file gives each person a few mood numbers that respond to these events and lets them nudge daily choices. It never labels anyone with a diagnosis.

## 2. Why it matters to the sim

- **Grief changes who leaves and who stays.** Real mourning customs include abandoning the camp where someone died (Rosenblatt 1976). A widower's higher risk of dying in the following months is one of the best-measured effects in this area. Without grief, deaths are just subtractions.
- **Isolation pushes people to join or split.** People with few bonds are more likely to drift to another band or to a lone camp, which moves genes and knowledge between bands.
- **Idle time is where culture and discovery come from.** Firelight hours carry stories, songs and teaching (Wiessner 2014). Children learn foraging largely through play. Curious people wander and find new places. If spare hours are wasted on nothing, discovery and teaching rely on chance alone. Over generations, bands with more spare time (good land, good tools) should invent and remember more, and that should emerge, not be set.

**Honesty note.** Science gives very few usable numbers here, almost none from foragers. Most measured effects come from modern populations. Rows without a source are tagged ASSUMPTION, and their sizes should be kept small and tested for how much they change outcomes.

## 3. Mechanism

Builds on patterns already proposed in research/2026-10-14-sim-believable-human-behaviour.md: P2 (fast mood plus slow strain, a break only when both are high), P27 (mood as a stack of labelled reasons that fade), P28 (mood spreads through close bonds), P29 to P32 (omens and ritual).

### 3a. What each person holds
- `mood` (fast, days) and `strain` (slow, months): from P2/P27.
- A short list of **loss entries**: who died or left, how close they were (bond strength, kin), day of the loss. Weight of a loss = closeness of the bond. This uses the memory list the sim already has (`grief` events).
- `belonging`: how many living inner-ring and middle-ring bonds the person has nearby.
- `sameness`: how many recent days were the same task in the same place (from the habit record, P6).

### 3b. Grief (each day)
1. **At the loss, each mourner draws a grief path** (deterministic seed), with shares from modern studies: about 56% resilient (a small, short dip), about 34% recovering (a large dip that eases over 1 to 2 years) and about 10% chronic (stays high for years). The chance of the chronic path rises with how much the person depended on the one they lost (Bonanno 2002: chronic grief linked to dependency before the loss) and with closeness of the bond. Most adults' closest bonds are a partner or child, so those losses lean chronic without a separate rule.
2. **Grief builds, then fades.** A close loss does not hit hardest on day one. In the modern data, disbelief is highest at about 1 month, yearning peaks about 4 months, anger about 5 and low mood about 6; acceptance keeps rising through 2 years. So for the recovering path, the push to `strain` climbs to a peak at about 4 to 6 months, then fades over 1 to 2 years. The fast `mood` hit still comes at once (shock). The resilient path is the same shape, much smaller and shorter. The chronic path rises the same way and does not fade within the person's next few years. (Research pass 2 replaced the earlier 60-day half-life starting at the death, which was far too fast for close losses.)
3. Effects while grief is high, all small: sleep loss (feeds file 10 `sleep_debt`), lower appetite (eats less of own share), lower utility for long-horizon tasks (building, preserving), higher utility for being near kin and close friends. These take hours from the person's own hours budget (decided: the day is an hours budget, split by learned habit, never assigned).
4. **Widowhood:** losing a partner is the biggest single loss for most adults. The measured rise in death risk (higher in the first 6 months, higher for men) and the longer tail for chronic grievers (about 1.9 times the death risk over 10 years) should come out of the pieces above (less sleep, less food, less care from a partner, file 10), not from a death multiplier. They are yardsticks to check.
5. **Mourning practices are not given.** Things like leaving the camp, avoiding the dead person's name, destroying their things, or holding a later ceremony start as individual reactions (avoid the place: omen pattern P29). If several people share a reaction it can harden into a band ritual (P32). How a ritual changes strain is defined once, in design 07 (section 3, "Effects on people"); this file only supplies the grief and strain it acts on. Decided: the ritual bond effect is an on/off switch, and runs are made and reported both ways. Different bands should end up with different customs.

### 3c. Isolation
1. Each day, low `belonging` adds a small push to `strain`.
2. High strain raises the utility of seeking bonds: visiting another band, joining a foraging party, courting.
3. If strain stays high and the person's temperament matches, a "break" choice from P27 can happen: withdraw (stay at camp), wander off alone, or pick a fight. These are rare, short, and logged with a reason.

### 3d. Boredom and idle time
1. **Free hours** = awake hours (file 10) minus work hours. Long winter nights by the fire add free hours; hungry seasons remove them.
2. Free hours go to whichever idle activity scores best for that person: talk by the fire (spreads gossip, reputation and knowledge), play (children: practice tasks, raising skill tallies in the soul record), making things for their own sake (beads, carving, decoration: real material and hours spent), music and dance (group bond gain), or roaming (short trips to unseen cells).
3. `sameness` and the curious trait raise the score of anything new: a new place, a new material, a new way of doing a task. This is the "boredom as a seeking state" effect: people who are bored choose novel experiences even if they are worse.
4. Payoffs are real but not guaranteed: roaming reveals cells (resource memory), fiddling with materials is a discovery roll with no hunger pressure, firelight stories can teach a known skill to listeners at a slower rate than direct teaching (ASSUMPTION).
5. Art, ornaments, music and ritual cost hours and materials and give no food. Their mechanism, costs and effects (copying, bonding, memory cues) live in design 07; this file only supplies the free hours they use.

### 3e. Guard rails
- No diagnosis labels on anyone. The viewer can show "grieving", "lonely", "restless" as states with a reason line (pattern P1), the same way it shows "grieving" today.
- No cap is placed on mood or strain to block an outcome. What limits a spiral is physical: a grieving or strained person still gets hungry and thirsty (L4), still needs sleep (file 10), and has only so many awake hours (time budget), so need-driven tasks keep winning the task score as hunger and thirst rise. Whether that is enough to stop a "tantrum spiral" (the Dwarf Fortress warning, P2) is unknown. The size of every mood effect is ASSUMPTION and must be tested with mood effects on and off (open problem 1).

## 4. Plugs into

| Layer or strand | Reads | Writes |
|---|---|---|
| L1 Clock | night length (file 10) | free hours |
| L4 Bodies | sleep, appetite | sleep debt, food eaten |
| L5 Minds | bonds, memory, temperament, habit | mood, strain, loss list, belonging, sameness |
| L6 Knowledge | catalog | discovery rolls from idle making; story teaching |
| L7 Society | band membership, rituals, norms | visits, joins, splits, shared mourning customs |
| Memory and culture strand | everything above | rituals, place avoidance |
| Space strand | unseen cells | roaming trips |

## 5. Numbers table

| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Death risk after losing a spouse, first 6 months | relative risk 1.41 (95% CI 1.26 to 1.57) | SOURCED | Moon et al. 2011, meta-analysis of 15 cohorts, 2.26 million people, https://doi.org/10.1371/journal.pone.0023465 (abstract). Modern populations |
| Same, after 6 months | 1.14 | SOURCED | Same |
| By sex | men 1.23; women 1.04 (not significant) | SOURCED | Same |
| Depressive symptoms in recent widows | higher by about 0.7 standard deviations | SOURCED | Vable et al. 2015, https://doi.org/10.1016/j.jagp.2014.05.004 (abstract). US adults over 50 |
| Survival with stronger social ties | odds ratio 1.50 (complex measures 1.91; living alone vs with others 1.19, not significant) | SOURCED | Holt-Lunstad, Smith, Layton 2010, 148 studies, https://doi.org/10.1371/journal.pmed.1000316 (abstract). Modern populations |
| Mourning across societies | women cry more and self-harm more in mourning; men show more anger; ritual specialists linked to less anger; final ceremonies linked to less prolonged grief; specialists less likely where camps are abandoned after a death | SOURCED | Rosenblatt, Walsh, Jackson 1976, https://hraf.yale.edu/documents/176. Counts not given on the page |
| Forager sleep trouble | regular trouble 1.5 to 2.5% | SOURCED | Yetish et al. 2015 (file 10) |
| Day vs night talk, Ju/'hoansi (174 conversations) | day: work matters and gossip; night: stories, singing, dancing, ritual | SOURCED | Wiessner 2014, https://doi.org/10.1073/pnas.1404212111 (abstract read; percentages not read) |
| Share of night conversations that were stories | more than 80% | ASSUMPTION (VERIFY) | Secondhand via Dunbar 2014; full texts not readable. Same row in design 07 |
| Day talk with praise or criticism | 63% (criticism 56%, praise 7%) of 308 conversations | SOURCED | Wiessner 2005, via research/2026-10-14-sim-believable-human-behaviour.md 3.4 |
| Boredom drives novelty seeking, even toward worse experiences | yes (lab studies) | SOURCED | Bench and Lench 2019, https://doi.org/10.1037/emo0000433 (abstract). Students, not foragers |
| How forager children learn | multi-age playgroups, play and watching; most proficient food collectors by end of middle childhood; teaching of complex skills from adolescence | SOURCED | Lew-Levy et al. 2017, 58 publications, https://doi.org/10.1007/s12110-017-9302-2 (abstract) |
| Children's play themes follow their society's work split | yes (Hadza, BaYaka) | SOURCED | Lew-Levy et al. 2020, https://doi.org/10.1111/cdev.13306 (abstract) |
| Hadza work per week (adults) | about 44 to 50 h | SOURCED | Hawkes et al. 1997, Table 1, https://content.csbs.utah.edu/~hawkes/Hawkes_al97HadzaTimeAllocationGrams%20CA.pdf |
| Free awake hours per day | about 10 h (more in winter, fewer in hunger) | ESTIMATE | File 10: 24 minus 7.7 h sleep window minus about 6.3 h work |
| Size of a loss in mood | close kin or partner = 1.0, friend = 0.5, band member = 0.1 (scaled by bond) | ASSUMPTION | No usable source for forager grief size |
| Grief path shares | resilient 55%, recovering 33%, chronic 10% (averages over 12 to 13 analyses) | SOURCED | Eisma et al. 2026, Anxiety Stress Coping, systematic review of 12 longitudinal studies, https://doi.org/10.1080/10615806.2026.2705416 (abstract). Mostly Western, modern |
| Grief path shares used by sim | 56% / 34% / 10% | ESTIMATE | The sourced shares sum to 98%; scaled to 100% (55/0.98, 33/0.98, 10/0.98, rounded) |
| Prolonged grief after non-violent deaths | 9.8% (95% CI 6.8 to 14.0), higher with older age | SOURCED | Lundorff et al. 2017, J Affective Disorders, meta-analysis of 14 studies, https://doi.org/10.1016/j.jad.2017.01.030 (abstract). Cross-check on the chronic share |
| Chronic grief and dependency | resilience is the most common pattern in widows and widowers; chronic grief linked to dependency on the spouse before the loss | SOURCED | Bonanno et al. 2002, JPSP 83:1150, https://doi.org/10.1037//0022-3514.83.5.1150 (abstract; shares not in abstract) |
| How much dependency raises the chronic share | not found | ASSUMPTION | Direction sourced (row above), size not |
| Grief timing | disbelief highest at 1 month; yearning peaks 4 months; anger 5; low mood 6; acceptance rises through 24 months | SOURCED | Maciejewski et al. 2007, JAMA 297:716, 233 bereaved, Connecticut, https://doi.org/10.1001/jama.297.7.716 (abstract). Modern, natural deaths |
| Grief shape, recovering path | rise to peak at 4 to 6 months, fade over 1 to 2 years | ESTIMATE | From the timing row above. Replaces the 60-day / 20-day half-life ASSUMPTION, which was too fast |
| Grief shape, resilient path | small dip, gone within weeks | ASSUMPTION | Studies say "small, short"; no duration read |
| Grief for a band member who was not close | small, fades in weeks | ASSUMPTION | No source; the path studies cover close losses |
| High-grief group long-term effects | 6% high-grief path; more doctor visits for up to 7 years; death risk 1.88 times (1.1 to 3.2) over 10 years | SOURCED | Nielsen et al. 2025, Front Public Health, 1,735 Danish bereaved relatives, https://doi.org/10.3389/fpubh.2025.1619730 (abstract). Yardstick only |
| Work utility drop at peak grief | minus 15% on long-horizon tasks | ASSUMPTION | Still no source after research pass 2 (R8 gap 6) |
| Sleep lost at peak grief | 1 h per night | ASSUMPTION | Still no source after research pass 2 (R8 gap 6) |
| Strain push from low belonging | small, so a lone person takes about a season to reach a break | ASSUMPTION | No source |
| Story teaching rate vs direct teaching | one third | ASSUMPTION | No source |
| Idle making as discovery roll | same base chance as other discoveries, no pressure multiplier | ASSUMPTION | Keeps knowledge.py rates as the only rate source |

## 6. Cost and performance

- Per person: about 4 numbers plus a short loss list (3 to 5 entries of 6 bytes). Daily cost is a few multiply-adds and a fade step.
- Idle-time choice reuses the task utility code with a handful of extra options; it runs on the same re-think schedule (P7), not every day.
- Roaming adds scout-like trips; cost is the same as current scouting.
- Lock-in: keep all mood effects as small additive terms in task scores. Do not add a separate "mental state machine"; it would be hard to keep consistent and easy to over-tune.

## 7. Test / yardsticks (check only, never tune)

| Check | Real-world range |
|---|---|
| Widowed men's death risk in the 6 months after loss, vs married men of same age | about 1.2 to 1.4 times; women close to 1.0 |
| Grief paths among close mourners | about 55% resilient, 33% recovering, 10% chronic (modern). These are drawn at the loss, so only check that the drawn shares land as expected; the real check is the next two rows |
| Timing of the worst grief after a close loss | peak at about 4 to 6 months, not at the death |
| Chronic grievers' later death risk | about 1.9 times over 10 years (modern Danish); should come out of sleep, food and care effects, not a multiplier |
| People with many bonds vs few, survival | stronger ties about 1.5 times better odds (modern) |
| Band collapse after mood spirals | CHECK only, no target: count runs where a band dies out or splits soon after a run of high strain, and trace whether the deaths came through hunger, cold, sleep or fights. Compare runs with mood effects on and off |
| Mourning customs | should differ between bands; some bands should avoid death places, others not |
| Evening activity | free hours in winter should go mostly to talk, story, song and making, not to work |
| Children | skill tallies should rise through play before any direct teaching |
| Discovery timing | bands with more free hours should, on average, discover more; if no difference, idle time is not doing anything |

## 8. Open problems for the owner

1. **Almost every effect size here is an ASSUMPTION.** Forager studies describe grief and play but rarely measure them. The modern numbers (widowhood, social ties) are yardsticks only. Before building, run a sensitivity test: switch grief and isolation effects off and on and see whether band survival changes much. If it does, these guesses are steering results and need more research.
2. **Existing code:** sim.py adds `grief` memories of 1.5 (death of kin) and 3.0 (plague cull), and shows "grieving" when recall is over 3. All untagged. This design keeps the memory events but replaces the fixed weights with bond-scaled ones.
3. **Free hours need file 10 sleep first.** Without a sleep window, idle time cannot be counted.
4. **Art, music and ritual** are designed in design 07 (belief, ritual, art, burial), including ritual's strain relief and bond effects. This file does not define them again.
5. **Wiessner 2014 percentages** (how much of night talk is stories) were not read; only the abstract (retried 2026-10-14, full text still blocked). The "over 80%" figure is tagged ASSUMPTION (VERIFY) here and in design 07.
6. **Sensitive content:** self-harm in mourning is reported cross-culturally (Rosenblatt). I recommend leaving it out of the sim and the viewer. Decide.
7. **NEW: grief data are modern and Western.** The path shares and timing come from modern bereaved adults, mostly after natural deaths. Forager mourning may differ (more deaths, more kin, more ritual). They are the best available, not a forager measurement.
8. **NEW: conflict on age.** Research pass 2's summary suggests raising the chronic share for younger adults, but the one source row given (Lundorff 2017) says prolonged grief is higher with **older** age. I could not settle which; the full texts were not read. The design therefore sets no age effect on the grief path until it is checked.
9. **Grief now lasts much longer** (peak at 4 to 6 months, 1 to 2 year fade). With strain building for months, the mood-spiral risk in open problem 1 is larger than before. The on/off sensitivity test matters more.

Decided (moved out of open problems):
- Ritual bond effect: an on/off switch; runs are made and reported with it on and off (decision F1).
- Day model: hours budget, learned split; grief effects act inside it.

### Changed in research pass 2
- Grief fade: 60-day half-life from the death (ASSUMPTION) replaced by a build-then-fade shape: peak at about 4 to 6 months, fade over 1 to 2 years (ESTIMATE from Maciejewski 2007).
- Added grief paths drawn at the loss: resilient 56%, recovering 34%, chronic 10% (Eisma 2026, scaled to 100%; Lundorff 2017 cross-check 9.8%). Chronic share rises with dependency (Bonanno 2002, direction only).
- Added chronic grievers' long-term death risk 1.88 (Nielsen 2025) as a yardstick only.
- Work drop and sleep lost at peak grief: still ASSUMPTION.
