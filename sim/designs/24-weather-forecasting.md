# 24. Weather forecasting from experience

## 1. What it is
People notice signs in the sky, wind and animals, and remember what weather followed. Over years, a person builds a private sense of "when I see this, that usually comes next". Nobody is told the rules of the sim's weather. They only get as good as their own watching, their memory, and what others tell them. Some of what they learn will be wrong (false signs), especially for young people with few observations.

## 2. Why it matters to the sim
- Weather decides whether a hunting trip, a boat crossing (item 23), a camp move or a meat-drying day succeeds. A band that can see a storm coming loses fewer people and less food.
- It gives old people real value: they have watched more seasons. Losing elders then costs the band something measurable.
- It is a clean test of the sim's "nothing is given" rule. If forecasting skill appears, it appeared because real patterns existed in the sim's weather and people found them.
- Left out, everyone either knows nothing (every storm is a surprise) or the code quietly knows tomorrow's weather for them. Both are wrong.

## 3. Mechanism

**3.1 Precondition: the weather must contain learnable patterns.** **Decided (Tyler B2): real daily weather, with systems that roll across the map.** Research pass 2 (R5) gives a full monthly parameter set for a standard daily weather generator (WGEN type, the usual method for making realistic random daily weather) from 30 years of station records at Saskatoon, Prince Albert and Regina. The weather process in L2/L9 must have:
- each day: temperature, precipitation, wind direction and strength, cloud type and cover, and pressure tendency (rising or falling);
- wet or dry days from a "Markov chain" (tomorrow's chance of rain depends on whether today was wet), with the monthly chances in section 5;
- day-to-day temperature carry-over (strong in winter, about 0.80; weaker in summer, about 0.62);
- moving weather systems. Pressure patterns cross the prairies at about 1,200 to 1,650 km per day, so a front crosses the 220 km map in about 3 to 4.5 hours. Cloud, pressure fall, wind shift and rain must all come from the same moving feature, so the signs are physical and not planted.

**Corrected lead time.** The earlier draft assumed storm signs show "a day or two" ahead. That is wrong for this region. Measured at Saskatoon, thickening cloud and falling pressure carry real information about 3 to 12 hours before precipitation starts and are close to useless at 24 hours. So most storm warning a person can get from the sky is **same-day**: a few hours to half a day. Day-ahead skill comes mainly from two weaker signs: "tomorrow like today" (persistence) and wind direction (an east or southeast wind roughly doubles to triples the chance of next-day precipitation in winter, compared with a west or northwest wind).

**Ice-age winds.** Near the retreating ice sheet, winds near the ground blew from the northeast, east and southeast (off the ice), mainly in winter, spring and fall; Saskatchewan dunes show easterly to southeasterly winds from about 13,000 to 9,000 years ago. Today's prevailing winds are south, west and northwest. This matters here: the modern rule "east wind brings rain" is learned from today's climate. In an ice-age climate where east and southeast winds are common for other reasons, the same sign may carry different, or no, information. People must learn whatever the sim's own weather holds; nothing from the modern sign table is given to them.

**3.2 Signs are things a person can see.** Each day, the weather process exposes a short list of observable signs (about 8 to 12 kinds): wind direction shift, wind strength, cloud type (a few classes), halo around sun or moon, sky colour at dusk and dawn, star twinkle, animal behaviour (birds flying low, game moving downhill, dogs restless once dogs exist). Some signs carry real information for the region, some carry none. Real forecasters used exactly these channels (Inuit: clouds, wind, stars, sun and moon, ravens and dogs; Guatemala: patterned clouds, sun, wind, birds, halo).

**3.3 Each person holds a small count table.** For each sign kind and each outcome class (tomorrow: fair, wet, storm, hard cold), the person keeps counts of how often the outcome followed the sign while they were watching. This is plain counting, not a formula given to them. Counts fade with the existing memory half-life, so old seasons count less than recent ones.

**3.4 Watching costs nothing extra but needs presence.** A person updates the table only on days they were outdoors and awake at the relevant time and paid attention. Curious and patient people attend more often (temperament scaling, a mind trait, not a result dial). Children start attending in play and travel with adults (item 26).

**3.4b Watching at two time scales.** Because the real signal is mostly hours ahead, each person keeps two small tables: "later today" (morning signs against afternoon and evening weather) and "tomorrow" (evening signs against next-day weather). The "later today" table is where cloud thickening and pressure-felt signs pay off; the "tomorrow" table mostly learns persistence and wind direction. The outcome counts still come only from what happened.

**3.5 Making a forecast.** When a decision depends on today or tomorrow (scout, hunt far, cross water, move camp, lay meat to dry), the person looks at today's signs and reads their own table: for each outcome, how often did it follow these signs? They pick the outcome with the most support and form a confidence from how many observations stand behind it. With few observations, confidence is low and the person falls back on "tomorrow like today" (persistence), which is also learned from counts.

**3.6 False signs emerge on their own.** With small counts, a sign that by chance preceded two storms looks strong. This is the omen effect from the Project behaviour research (pattern P29). No extra rule needed. False signs fade only as more observations come in.

**3.7 Telling.** At camp, a person may pass one entry of their table to a listener: "a ring round the moon brings snow". The listener adds a few pseudo-counts to that entry, weighted by trust in the teller and language overlap. Elders with more counts and good past calls are trusted more (prestige). Wrong advice that leads to a disaster can cost the teller trust.

**3.8 Seasonal forecasting.** The same table, kept by season, can pick up slow signals, for example "a dry autumn sky means a hard winter", but only if the weather model has such links. The Andean Pleiades case is a real example: high thin cloud in June dims the star cluster in El Niño years, and farmers use it to judge rains months ahead. Our region has no such teleconnection unless the weather model makes one. Modern records support that: at Saskatoon, Regina and Prince Albert the carry-over of annual mean temperature from one year to the next is about 0.00 to 0.11, close to none (R5). So "a dry autumn means a hard winter" should mostly turn out to be a false sign in the sim, unless the slow climate (design 33) builds a real link.

**3.9 What forecasts change.** Forecasts only shift task scores (go, wait, prepare): bring wood in, delay a crossing, hurry the drying, stay in camp. Outcomes still come from the real weather.

## 4. Plugs into
- **L2/L9 Weather:** needs a new daily weather process with persistence and physical precursors; exposes the daily sign list.
- **L5 Minds:** per-person count table; omen formation; trust and prestige from forecast record.
- **L6 Knowledge:** forecasting is not a catalog discovery; it is accumulated personal counts. Telling moves counts between people.
- **L7 Society:** elders' value; leader choice can read forecast record.
- **Items 23 (boats), 25 (memory), 26 (teaching), 29 (knowledge loss).**

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Day-to-day temperature persistence, Baker Lake, June | lag-1 autocorrelation near 0.8 for decades, then dropped in the last 15 to 20 years | SOURCED | [Weatherhead, Gearheard and Barry 2010, Global Environmental Change](https://www.gcseglobal.org/sites/default/files/inline-files/Changes%20in%20weather%20persistence%20Insight%20from%20Inuit%20knowledge.pdf) |
| Persistence, global satellite temperatures | 0.90 to 0.95 lag-1 at most latitudes | SOURCED | same |
| Inuit cloud forecasting vocabulary | eleven distinct cloud formations used for forecasting | SOURCED | Henshaw 2006, cited in Weatherhead et al. 2010 |
| Inuit forecasting signs | clouds, wind direction and speed, stars (Sirius reddish before extreme cold), sun, moon, ravens and dogs | SOURCED | same |
| Inuit forecasters' own view | forecasts "used to work"; skills began to fail in the 1990s as weather became less persistent | SOURCED | same |
| Farmers' traditional rain forecasts, Sololá, Guatemala | 22% of rainfall events correctly called (app: about 25%); best single signs patterned clouds 37%, sun 35%, wind 29%, birds 24%, halo 20% | SOURCED (secondary, magazine article; method strict: right day AND right amount band) | [Wikifarmer, Ligthart](https://wikifarmer.com/library/en/article/traditional-weather-indicators-forecasting-guatemala) |
| Seasonal forecast by star visibility | Andean farmers judge Oct to Feb rain from the Pleiades in June; practice documented at least 400 years; "surprisingly accurate" (no number) | SOURCED | [Columbia University release on Orlove, Chiang and Cane 2000, Nature](https://www.columbia.edu/cu/pr/00/01/pleiades.html) |
| Speed of weather patterns across the prairies | about 1,200 (warm season) to 1,650 (cold season) km per day; Edmonton to Saskatoon 7 h (Oct to Mar) and 9 h (Apr to Sep) | SOURCED (computed from ECCC hourly pressure, 2001 to 2006) | Research pass 2 R5 (2.10) |
| Time for a front to cross the 220 km map | about 3.2 to 4.4 hours | ESTIMATE | 220 / 1,650 x 24 = 3.2; 220 / 1,200 x 24 = 4.4 |
| Lead time of sky signs before precipitation | useful about 3 to 12 h ahead; little value at 24 h | SOURCED (computed, Saskatoon hourly 1991 to 2010) | R5 (2.10). **Replaces the earlier "a day or two" ASSUMPTION** |
| Sky cloudy or mostly cloudy before a cold-season precipitation start | 3 h before 0.76; 6 h 0.65; 12 h 0.54; 24 h 0.45; all hours 0.39 | SOURCED (computed) | R5 (2.10) |
| Same, warm season | 3 h 0.89; 6 h 0.79; 12 h 0.62; 24 h 0.53; all hours 0.47 | SOURCED (computed) | R5 |
| Pressure falling (more than 0.1 kPa in 12 h) before a start | 0.55 at 3 to 6 h; 0.46 to 0.51 at 12 h; 0.43 to 0.46 at 24 h; all hours 0.39 to 0.41 | SOURCED (computed) | R5 |
| Chance of 1 mm or more tomorrow by noon wind direction, cold season | E 0.29; SE 0.22; NE 0.18; S 0.14; SW 0.11; N, W, NW 0.08 to 0.09; base 0.14 | SOURCED (computed) | R5 (2.10). E or SE vs W or NW: about 2.4 to 3.6 times (ESTIMATE: 0.22 / 0.09 = 2.4; 0.29 / 0.08 = 3.6) |
| Same, warm season | SE 0.32; E 0.30; NE 0.25; SW 0.22; W 0.21; N and S 0.20; NW 0.16; base 0.23 | SOURCED (computed) | R5 |
| Chance of 1 mm or more tomorrow after a noon 24 h pressure fall over 0.8 kPa | warm 0.30 (base 0.23); cold 0.18 (base 0.14) | SOURCED (computed) | R5 |
| Persistence of wet days ("tomorrow like today"), 1 mm threshold | warm: 0.35 if today wet, 0.19 if dry; cold: 0.27 vs 0.12 | SOURCED (computed) | R5 |
| Cold-front sign: Tmax drops 10 C or more next day, cold season | base 0.029; after a pressure fall over 0.8 kPa 0.047 | SOURCED (computed) | R5. A weak sign |
| Wet-day Markov chances, Saskatoon (0.2 mm), P(wet after wet) / P(dry after dry) | Jan 0.50/0.75; Apr 0.42/0.77; Jun 0.50/0.65; Jul 0.43/0.66; Oct 0.44/0.81; Dec 0.46/0.76 (all 12 months in R5) | SOURCED (computed, ECCC daily 1981 to 2008) | R5 (2.1). Prince Albert for parkland and boreal edge: Jan 0.47/0.75; Jul 0.52/0.60 |
| Wet days a year (0.2 mm or more) | Saskatoon 109.7; Regina 117.9; Prince Albert 121.3 | SOURCED | ECCC 1981 to 2010 normals, via R5 |
| Day-to-day carry-over of daily mean temperature, Saskatoon | Jan 0.80; Apr 0.76; Jul 0.62; Oct 0.73 | SOURCED (computed) | R5 (2.2) |
| Carry-over of annual mean temperature, year to year | 0.00 to 0.11 | SOURCED (computed, 30 years only) | R5 |
| Cold spells (Tmax -20 C or colder) | 10 to 13 days a year; mean run 2.6 to 2.8 days; longest 14 to 19 | SOURCED (computed) | R5 |
| Sudden winter warm-ups (Tmax up 10 C or more and above 0 C) | about 1.4 to 1.9 a winter | SOURCED (computed); a stand-in, not a true chinook count | R5 (2.5). Do not plant chinooks at 52 N |
| Ice-age near-ground winds near the ice sheet | from NE, E and SE, mainly winter, spring and fall; within about 150 km of the ice margin, about 15,000 to 9,000 years ago; Saskatchewan dunes easterly to southeasterly 13,000 to 9,000 years ago | SOURCED | [Conroy, Karamperidou and Grimley 2025, Quaternary Research](https://core-cms.cambridgecore.org/core/services/aop-cambridge-core/content/view/B3F7672CDF24E4368A0064CBE4EE11F1/S0033589424000620a.pdf/near-surface-winds-at-the-southern-laurentide-ice-margin-through-the-last-deglaciation.pdf); [Wolfe et al. 2007, GSC Current Research 2007-B4](https://download-telecharger.services.geo.ca/pub/nrcan_rncan/publications/STPublications_PublicationsST/223/223690/cr_2007_b04.pdf), via R5 |
| Ice-edge wind strength at the map, 12,000 years ago | not known | ASSUMPTION | Only Last Glacial Maximum model values exist (above 14 m/s monthly mean at the margin, Bromwich et al. 2004), for much larger ice |
| UK folklore checked by the Met Office | "red sky at night" largely correct; pine cones open in dry air correct; cows lying down before rain false; no accuracy numbers | SOURCED (verdicts only) | [Met Office 2017](https://www.metoffice.gov.uk/about-us/news-and-media/media-centre/weather-and-climate-news/2017/do-cows-really-lie-down-when-its-about-to-rain), via R5 |
| Number of sign kinds exposed per day | 8 to 12 | ASSUMPTION | sized from the real channels listed above; not a measured count |
| Outcome classes | 4 (fair, wet, storm, hard cold) | ASSUMPTION | design choice for cost; open to change |
| Count fade | existing L5 memory half-life (sim default 6 years) | ASSUMPTION (inherited) | sim.py Memory.recall default; not sourced |
| Weight of a told entry | a few pseudo-counts x trust | ASSUMPTION | no source on how much people weigh told weather lore |
| Accuracy a person can reach | whatever the sim weather allows; must not be set | (emerges) | see Test |

## 6. Cost and performance
- Per person: about 10 signs x 4 outcomes x 2 seasons-of-use x 2 time scales ("later today" and "tomorrow") = 160 small counts, under 400 bytes. For a few thousand people, about 1 MB.
- The weather process must run at least a few steps per day (morning, noon, evening) so that same-day lead-ins of 3 to 12 hours exist. A front crosses the map in about 3 to 4.5 hours, so the whole map is nearly in step within a day; one region-wide pattern moving across the map is enough, not a per-cell weather.
- Daily update: one pass over today's signs for people who were outside, about 10 additions each. Cheap.
- A forecast is a lookup when a weather-sensitive decision is made, not every day for everyone.
- The expensive part is the daily weather process itself, but it is one process for the whole region (or a few zones), not per cell. Cheap if kept regional.
- Lock-in: the list of sign kinds is baked into the weather process. Adding a sign later means old people never learned it. Fix the list before long runs.

## 7. Test / yardsticks
- **Information check first:** before any people, run the weather alone and measure how well each sign predicts tomorrow (using the sim's own data). If no sign beats persistence, people cannot learn anything and the weather model needs work.
- **Learning check:** compare each person's forecast hit rate to (a) always saying "like today" and (b) the best possible from the signs. Elders should sit closer to (b) than children. Nothing should beat (b).
- **Weather generator check (before people):** after 100 synthetic years, the generator should give back the R5 numbers: wet days about 110 to 121 a year; summer dry-spell 95th percentile 8 to 9 days; January daily mean temperature spread about 8.9 C with carry-over about 0.80; July 3.2 C with carry-over about 0.62.
- **Local information targets (Saskatoon, modern climate, a stronger yardstick than Guatemala):** persistence moves the chance of a wet tomorrow from 0.19 to 0.35 in summer; an east or southeast noon wind raises it from a base 0.14 to 0.22 to 0.29 in winter; a fast pressure fall lifts it only from 0.23 to 0.30 in summer; cloud and pressure signs lose most value between 12 and 24 hours ahead. In the modern-climate version, a good elder should do about this well and no better. In the ice-age version, measure the sim's own sign values first; they may differ.
- **Real-world comparison only:** traditional short-range rain calls around 20 to 37% under a strict test (Guatemala, magazine summary); day-to-day persistence about 0.8 to 0.95 (Weatherhead et al.). Our numbers do not need to match; they should be in a believable range.
- **False signs:** count signs people believe in that carry no real information. Expect some, more among the young and in bands with few elders.
- **Loss:** if elders die in an epidemic, band forecast skill should drop and recover slowly.

## 8. Open problems for the owner
1. **Decided (B2): real daily weather with systems rolling across the map.** R5 supplies the parameter set (Markov wet/dry chances, temperature spread and carry-over, wind, system speed). The generator is still its own design job and must be built before this one.
2. **How to make precursors without steering.** Unchanged and more important now: the lead-ins must come from one moving weather feature that brings cloud, pressure fall and wind shift a few hours before rain. "Storm tomorrow, so show sign X today" is planting answers. The measured lead time is 3 to 12 hours, so a generator that shows clear signs a full day ahead would be wrong as well as steering.
3. **Weak forager accuracy sources.** The Guatemala numbers come from a magazine summary. Weatherhead et al. is primary but has no hit rates. R5 adds strong local station numbers for what the signs physically carry, but no Plains or Cree ethnographic forecast accuracy was found (R5 gap 6).
4. **Told-lore weight and the 6-year memory half-life** are both ASSUMPTION.
5. **Climate drift.** Weatherhead et al. show forecasters losing skill when persistence changed. If the sim's climate drifts (end of ice age), elders' tables should go stale on their own. Good, but it needs the weather model to drift too.
6. **Ice-age winds versus the distant ice.** Tyler's revised A3 puts the ice edge 400 to 700 km north of the map, with no live ice. The off-ice winds in R5 were strongest within about 150 km of the ice margin, yet Saskatchewan dunes at the map's latitude still show easterly to southeasterly winds from 13,000 to 9,000 years ago. So the direction is sourced at the map, but the strength is not. This conflict is not settled here; the ice-edge wind strength stays ASSUMPTION, and design 33 (slow climate) should own it.
7. **Blizzards.** Sources conflict: about 15 to 25 blizzard hours a year (PARC map) against about 4 hours a year computed from Saskatoon hourly data (R5 gap 1). Whether "storm" outcomes include blizzards at a sourced rate is open.

**Gaps still open:** Plains or Cree weather-sign accuracy; ice-edge wind strength at 12 ka; daily weather spread in the Late Glacial (none found, so keep the modern spread); blizzard rate; told-lore weight; memory half-life.

**Changed in research pass 2**
- **Lead time corrected:** sky signs give about 3 to 12 hours of warning, not 1 to 2 days. Systems cross the map in about 3 to 4.5 hours (1,200 to 1,650 km per day).
- Added a "later today" sign table beside the "tomorrow" table, so same-day warning can be learned.
- New sourced rows from R5: cloud and pressure before precipitation by hours ahead; next-day precipitation by wind direction (east or southeast roughly doubles to triples it in winter compared with west or northwest); persistence; monthly Markov wet/dry chances; temperature carry-over; year-to-year carry-over near zero; cold spells; warm-up stand-in for chinooks; ice-age NE, E and SE winds.
- Test section: added the generator check and Saskatoon information targets as the main yardstick.
- Open problem 1 closed by Tyler's decision B2; new problems 6 (ice-age wind strength vs distant ice) and 7 (blizzard conflict).
