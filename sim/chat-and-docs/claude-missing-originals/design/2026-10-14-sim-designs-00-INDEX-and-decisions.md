# 00. Index of designs and the decisions Tyler must make

Date 2026-10-14. Covers design 01 (language, in `../design-language.md`), designs 07 to 34, and the honest-failure audit (35). Other agents are fixing small number conflicts between files at the same time, so this page tracks decisions and status, not exact numbers.

How to read it:
- **Layer** means the part of the sim a design lives in (L1 Clock, L2 Land, L3 Living nature, L4 Bodies, L5 Minds, L6 Knowledge and making, L7 Society, L8 Settlement, L9 Events, L10 Viewer).
- **Build step** is the step in the master build plan (S2 land, S3 nature, S4 connect, S5 bodies, S6 catalog, S7 discovery pace, S8 settlement, S9 events, S10 stress test, S11 viewer, S12 later).
- **Status:** "Designed" means ready to build. "Designed with gaps" means it can be built, but some numbers are open guesses (tagged ASSUMPTION) or need more research. "Blocked by a decision" means the core cannot be built until Tyler answers a question in section 2.

## 1. Index

| # | Name | Layer(s) | Step | One-line summary | Status |
|---|---|---|---|---|---|
| 01 | Language | L5, L7 | S12 | Each person holds words learned from people they spend time with; copy errors make bands drift apart when they stop meeting. | Designed with gaps (all rates still need research) |
| 07 | Belief, ritual, art, burial | L5, L6, L7 | S12 | Grief plus spare time and materials leads to burials, marks and songs; copied acts become customs. | Designed with gaps |
| 08 | Division of labour | L4, L5, L6, L7 | S5 | Who does which work falls out of body limits on the day (nursing, carrying, strength, age), never a rule. | Blocked by a decision (one task per day; strength by sex) |
| 09 | Seasonal gatherings | L3, L5, L7 | S4 | Bands meet where they remember a food glut big enough to feed a crowd; partners, goods and words cross there. | Blocked by a decision (map size), plus scout bug fix |
| 10 | Sleep, injury, care | L1, L4, L5 | S5 | Sleep eats hours; injuries heal on a clock by type; who cares for the hurt comes from bonds. | Designed with gaps |
| 11 | Water, salt, nutrients, fat | L2, L4 | S5 | Water, salt, vitamin C and a protein ceiling become body stocks that fill and drain daily. | Designed with gaps |
| 12 | Childbirth, nursing, grandmothers | L4, L5 | S5 | Birth can kill; milk costs energy and spaces births; grandmothers can feed weaned children. | Designed with gaps |
| 13 | Mental health, grief, boredom | L4, L5 | S5 | Grief and isolation lower mood; free hours turn into play, talk and wandering. | Designed with gaps (almost all effect sizes guessed) |
| 14 | Crowd diseases | L2, L3, L4 | S8 / S9 | Named germs with lifelong immunity need a minimum population; waste in water rises with camp age. | Blocked by a decision (outside world) |
| 15 | Parasites and zoonoses | L3, L4, L6 | S3 / S5 | Disease from animals through raw meat, butchering, water and lice; cooking and freezing stop some. | Designed with gaps (animal infection rates missing) |
| 16 | Medicine-making | L6, L4 | S6 | Care, wound cleaning, bone-setting, tooth scraping and plant remedies are discovered, taught and lost. | Designed with gaps |
| 17 | Genetic drift, inbreeding | L4, L5, L7 | S5 | Hidden harmful gene copies kill more children of related parents; small isolated bands drift. | Designed with gaps |
| 18 | Fire on the land | L2, L3, L5, L6, L9 | S3 / S9 | Burns grow fresh shoots that draw game; fires can escape and burn camps. | Designed with gaps (no spread model) |
| 19 | Fuel limits | L3, L4, L6, L8 | S3 / S8 | Easy wood near camp runs out, so the walk for fuel grows; prairie bands burn dung. | Designed with gaps (shelter heat need) |
| 20 | Overuse of land | L3, L5, L8 | S3 | Game regrows at real rates and learns to flee; cut forest and cropped soil recover slowly. | Blocked by a decision (herds vs density fields) |
| 21 | Spoilage, storage, hungry season | L3, L4, L5, L6, L8 | S5 / S8 | Food rots by temperature; drying, smoking, freezing and caches carry people through late winter. | Designed with gaps |
| 22 | Dogs | L3, L4, L5, L6, L7, L8 | S6 | Dogs help hunt, haul and warn, but eat and carry disease. | Blocked by a decision (dogs at start) |
| 23 | Boats and water travel | L2, L6 | S6 | Rafts, dugouts and hide boats are real objects that cost wood, hide and hours, and can capsize. | Designed with gaps (needs daily weather) |
| 24 | Weather forecasting | L5 | S9 | People learn sky and animal signs from their own watching and what others tell them. | Blocked by a decision (daily weather) |
| 25 | Spatial memory | L5 | S4 | Each person holds a fading mental map of places and routes, shared by talk at camp. | Designed with gaps |
| 26 | Teaching through play | L5, L6 | S6 / S7 | Children learn by copying and child-sized play; direct teaching is a small share. | Designed with gaps (no per-hour learning rates) |
| 27 | Long-distance goods | L2, L7 | S4 / S6 | Good stone, shell and ochre move hand to hand and through gift partners; rarer with distance. | Designed with gaps |
| 28 | Fire keeping | L4, L6 | S6 | Keeping a fire and making one from nothing are separate skills; a band can lose the second. | Blocked by a decision (fire skills at start) |
| 29 | Knowledge loss | L6 | S7 | Skills die with their holders; return through contact or slow rediscovery. | Designed with gaps |
| 30 | Seeded geology | L2 | S2 | A short rock history from the seed places flint, clay, ochre, salt and metals only where real processes made them. | Blocked by a decision (template region, map edge) |
| 31 | Living map | L2, L9 | S2 / S9 | Rivers bend and cut oxbows, floods vary by year, lake shores move. | Blocked by a decision (vector rivers, cell size) |
| 32 | Barriers and travel cost | L2, all movement | S2 / S4 | One walking-time field over real ground; slopes, bog, snow and rivers become walls by cost. | Designed with gaps |
| 33 | Slow climate | L2, L3, L9 | S2 / S9 | Year-by-year warmth and wetness from pollen and ice-core records; land re-zones slowly. | Blocked by a decision (ice sheet on the map) |
| 34 | Time scales, detail, chronicle | all | S2 / S10 / S11 | Run each rule at the coarsest timing that gives the same answer; full detail only near watched bands. | Blocked by a decision (cell size) |
| 35 | Honest-failure audit | all (code) | S0 / S4 | 47 findings in today's code: hidden rescues, dials, teleports and bugs. | Blocked by a decision (map size before the placement fix) |

## 2. Decisions Tyler must make

Most blocking first. "Rec" is the recommendation from the designs.

### Group A. World shape and engine (blocks S2, so blocks everything after)

**A1. Cell size.** How big is one grid square?
- Options: 64 m (most detail, slowest), 128 m (4 times cheaper), 256 m (16 times cheaper).
- Rec: **128 m**, with rivers drawn as lines (vectors) and settlements as objects. Reason: at the 220 km target, 64 m means 11.8 million cells and hours per run from regrowth alone.
- Blocks: S2 land, 31, 32, 34, every full-map step. Very expensive to change later.

**A2. Map size versus number of bands.** The code map is 32.8 km a side; the target is 220 km.
- Options: (a) build the 220 km map and keep about 10 bands; (b) keep a small map and run fewer bands.
- Rec: **(a)**. Reason: at real spacing only 7 to 10 bands fit on the small map, and the placement loop hangs forever when they do not fit.
- Blocks: the placement fix (audit row 45), 09 gatherings, 27, the S10 stress test.

**A3. Retreating ice sheet on the map?** At 12,000 years ago much of a Saskatchewan-like region was under or beside ice.
- Options: (a) an ice-free southern slice; (b) include the ice margin and meltwater lakes.
- Rec: none made yet; (b) is truer to the date but needs the Dyke 2004 maps read first. Reason: the choice changes biomes, rivers and where bands can live.
- Blocks: 33, S2 land, 31 flood sizes.

**A4. Which real region is the rock template?**
- Options: keep the true northern-plains geology (little good tool stone, mostly in gravel) or pick a template with more chert.
- Rec: keep the hard reality. Reason: no steering; scarce stone is a real pressure.
- Blocks: 30, S2, early tool supply (links 29).

**A5. Outside world at the map edge (disease and exchange).**
- Options: (a) an "outside" that sends travellers, goods and germs in; (b) a closed map.
- Rec: no firm pick; both are honest, a scripted epidemic is not. Note: closed means crowd diseases may never appear and copper or tin may never arrive.
- Blocks: 14, 27, 30 metals.

**A6. Rivers as lines (vector rivers).** Rec: yes, before S2. Reason: lets rivers move and be the right width at any cell size. Blocks: 31, 32 river barriers.

**A7. One latitude for day length.** Rec: pick one in the 50 to 55 N range. Blocks: 10 sleep, 13 free hours.

**A8. Viewer detail versus same seed, same result.** Rec: detail set by world-state rules, not by what the viewer is looking at. Reason: keeps every run repeatable. Blocks: 34.

### Group B. How a day works (blocks S5)

**B1. One task per day or mixed days?**
- Options: (a) keep one whole-day task; (b) an hours budget per day (gather 4 hours, mind children, fetch water).
- Rec: **(b)**, decided before S5. Reason: one task forces a nursing mother into "hunt all day or not at all" and exaggerates the split; cheap now, a rebuild later.
- Blocks: 08, 07 evening talk, 13 free hours, 10 sleep.

**B2. A daily weather process?**
- Options: (a) build daily wind, rain and temperature from simple physics (pressure systems passing); (b) keep yearly numbers only.
- Rec: **(a)**, and never plant signs tied to a known future ("storm tomorrow, show sign today"). Reason: forecasting, capsizing, wet tinder and floods all need it.
- Blocks: 24, 23, 28, 31.

### Group C. Starting kit (blocks S6)

**C1. Dogs at the start?**
- Options: (a) some bands start with dogs; (b) none, must emerge; (c) tame-leaning wolves near some camps.
- Rec: **(a)**. Reason: evidence says dogs lived with people by about 14,000 years ago, before our start. Bands that lose dogs can still regain them.
- Blocks: 22, 15 dog-borne disease.

**C2. Fire: keeping and making as two skills?**
- Options: start with keeping only, or with both.
- Rec: **split into fire keeping and fire making, start with both.** Reason: evidence leans that way; loss then happens honestly through deaths (29). Keeping-only is a test case.
- Blocks: 28, 19, 21 cooking and smoking.

**C3. Splinting and tooth scraping: known at start or discovered?**
- Rec: lean "known", since tooth scraping is about 14,000 years old (older than the start); the brief's kit does not list them, so Tyler must say.
- Blocks: 10, 16.

**C4. A water container discovery (hide bag, bark bucket, gut bladder)?** Rec: add one. Reason: without it nobody can carry water and summer ranges become impossibly tight. Blocks: 11.

**C5. Does a dugout need a ground stone adze?** Rec: no, stone tools plus fire (Pesse marks point to flint or antler). Blocks: 23 catalog row.

### Group D. Bodies and families (blocks S5)

**D1. Remove the free food top-up only together with the fat store.** Rec: **ship both in one patch.** Reason: today the +0.5 a day top-up is the only way reserves refill; removing it alone starves every band fast. Blocks: audit row 1, 21, 12 fertility.

**D2. Spoiled meat: lost, or edible with sickness risk?** Rec: **edible with sickness risk.** Reason: foragers ate aged meat (Speth, not yet read in full). Blocks: 21, 15.

**D3. Salt: hard daily limit or a balance?** Rec: **a balance** (intake minus sweat loss), deadly only with heavy sweating on a plant-heavy diet. Reason: the Yanomamo lived on almost no salt. Blocks: 11.

**D4. Strength by sex from sourced ranges?** Rec: yes. Reason: a body fact, and the only place sex enters work choice directly besides pregnancy and nursing. Blocks: 08.

**D5. Believed father versus real father?** Rec: yes, let them differ. Reason: it is how the gap between mother's-mother and father's-mother help can emerge, and it feeds jealousy. Blocks: 12, 17.

**D6. Infanticide in scope?** Options: out, or in but only from parents' energy and choices, never a rule. Rec: none made; sensitive. Blocks: 12 child death yardsticks.

**D7. Known kin ruled out as partners?** Rec: keep raised-together aversion (sourced); Tyler to say whether known parents and siblings are always excluded. Reason: marriage strictness changes the safe band size 2 to 3 times. Blocks: 17, 09.

**D8. Other choices from bonds, not rules.** Confirm: wet-nursing and grandmother childcare come from bonds and kindness (08, 12); organs eaten at a fresh kill by default (11); self-harm in mourning left out of sim and viewer (13). Low blocking.

### Group E. Nature (blocks S3)

**E1. Big game as herds or density fields?** Rec: **herds as objects** for the three big grazers. Reason: realistic movement, cheap, and herds can learn sheltered valleys. Blocks: 20, S3, 18 game drawn to burns.

**E2. Shelter heat need.** Options: (a) use sourced village house fuel numbers as is; (b) a heat-loss model per shelter type. Rec: (a) now, tagged, (b) when a source is found. Blocks: 19.

**E3. Fire on the land only after a lightning fire is seen?** Rec: yes, accept it may take generations. Blocks: 18.

**E4. River avulsion off until sediment rates are sourced.** Rec: off. Blocks: 31.

### Group F. Minds and society

**F1. Ritual bond effect on or off?** Rec: **build as a switch and report both runs.** Reason: the evidence for its size is contested. Blocks: 07.

**F2. Retire the two teleport rules.** Rec: yes, but only once gatherings (09) and walking (32) exist. Reason: removing them first just kills small bands with no honest way to reach others. Blocks: audit rows 2 and 3.

**F3. "Valuing getting better" as a mind rule?** Rec: accept; it is about the person, not the outcome. Blocks: 26.

**F4. Two engines (full and summary) give "same distributions", not identical runs?** Rec: accept, checked by twin runs; fix the summary engine, never tune the full one. Blocks: 34.

**F5. Climate source choice.** Pick Viau or Bartlein for the mid-Holocene, with a stated reason, and convert radiocarbon years to calendar years. Blocks: 33.

**F6. Keep notable people forever, prune other ancestors?** Rec: yes. Blocks: 34 memory size.

## 3. Biggest research gaps still open

Ranked by how much they decide who lives and dies.

| Rank | Gap | Designs | Why it matters to survival |
|---|---|---|---|
| 1 | Wild food return rates and regrowth: plant yield per hectare, elk, moose and deer growth rates, hunt success versus game density | 20, 35, S3 | Sets how much food exists at all; today this is the ECO dial |
| 2 | Winter keeping: sub-zero meat and frozen cache losses, northern forager seasonal weight | 21 | Decides whether bands cross late winter |
| 3 | Fertility and birth: conception chance, pregnancy cost, forager maternal death rate, how long an infant can be left | 12, 08 | Sets band growth and replaces the birth-interval dial |
| 4 | Heat and fuel: fuel need of a tent with one fire, share of hand-sized deadwood | 19 | Winter cold and the fuel walk |
| 5 | Winter climate: winter temperature series, year-to-year spread, Younger Dryas size, deglaciation maps | 33, 31 | Hard winters and floods; ties to A3 |
| 6 | Thirst death line (body water or body mass, about 40% apart), vitamin C drain | 11 | Days to death without water or fresh food |
| 7 | Injury hazard per hour of hunting, climbing, knapping | 10 | Adult deaths and lost work days |
| 8 | Animal infection rates (trichinella, tularemia, fish tapeworm), rabies bite rate | 15 | Main disease load for small bands |
| 9 | Skill rates: hours to working level, decay, rediscovery; discovery odds per attempt | 26, 29, S7 | Whether key skills survive deaths |
| 10 | Frozen ground and river ice growth, walking speed in bog and snow | 32 | Where people can travel in winter |
| 11 | Fire spread on grass; plant and berry response to burning | 18 | Escaped fires and burn benefit |
| 12 | Regional geology (till, chert), digging cost | 30 | Tool stone supply |
| 13 | Gene count and founder relatedness | 17 | Speed of inbreeding harm |
| 14 | Lower survival weight: grief and ritual effect sizes, memory half-lives, wolf density and dog gains, capsize rates, item use-life, forecast skill, word change rates | 07, 13, 25, 22, 23, 27, 24, 01 | Shape behaviour more than survival; run on/off sensitivity tests first |

## 4. New problems found in the existing code

From the audit (35) and the designs. These are fixes, not design choices, except where noted.

| Problem | What happens today | Fix | Source |
|---|---|---|---|
| Scout blind rings | Scouts only look for other bands at the end of each day's march, so bands at about 12 to 14, 26 to 34 and 46 to 54 km can never be found | Check every cell along the day's path; do not raise scout range | 09 section 5 |
| Teleport rules | Bands under 10 are folded into a friendly band; unpaired adults jump to any friendly band; camp moves and splits are instant with no walking or eating on the road | Walk and carry by design 32; partners from gatherings (09); host band decides | 35 rows 2, 3, 26, 28 |
| Shared random stream | One stream drives weather, choices, hunts and births; one extra draw changed which bands survived | A separate stream per purpose, band, person and day | 35 row 46, 34 |
| Map size | The code map is 32.8 km a side (1,075 km²), not 220 km (about 48,000 km²); every test so far ran on a throwaway prototype | Build the full map in S2 after decision A2 | 35, small-world audit |
| Placement hang | The band placement loop has no attempt limit; seed 7 with 10 bands never finishes | Cap attempts and stop with a clear message; never shrink spacing quietly | 35 row 45, 34 |
| Hidden rescues | Free daily reserve top-up; game and fish regrow from zero; pots, pits and wells appear with no labour; a "share more when small" push | Remove; replace with real costs (see D1) | 35 rows 1, 4, 5, 10, 22, 23 |
| Remaining dials | `greed_dial`, `ECO = 0.17`, knowledge RATE tuned to a timeline, yearly rain clamp | Remove; source or tag | 35 rows 7, 8, 9, 37 |
| Unfair order | Band 0 always harvests first on shared land | Shuffle order daily or split shared cells fairly | 35 row 44 |
| Tiny rivers, too much flint | Biggest river is 1.94 m³/s (a 4 m creek); flint on 22% of cells | Resize rivers (31); place stone by geology (30) | 31, 30 |
