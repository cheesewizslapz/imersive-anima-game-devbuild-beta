# 28. Fire as a thing to keep, not just make

## 1. What it is
Fire is two separate abilities. One is using and keeping a fire: feeding it, banking it overnight, and carrying embers when the camp moves. The other is making fire from nothing, by friction (spinning or rubbing wood) or by striking flint on pyrite (an iron mineral that throws sparks) into dry tinder. A band can have the first without the second. Then every fire that goes out is a loss that can only be fixed by getting fire from someone else.

## 2. Why it matters to the sim
- The catalog today has one entry, "fire" = "Making fire", and every band starts with it. That hides the question of whether a lost fire is a nuisance or a disaster.
- Keeping fire costs real time and fuel every day. Carrying it on moves and in rain is a real job. Those costs shape camp life whether or not people can make fire.
- If making fire is a skill like others, it can be lost when its holders die (item 29). A band that loses it, in a cold region, is in mortal danger. That is a story the sim should be able to tell, but only if the evidence supports it.

## 3. Mechanism

**3.1 Hearths are objects.** Each hearth has: cell, state (flame, embers, out), fuel left, and a household. Each day it burns fuel (from the wood task). It goes out if fuel runs out, if no one tends it overnight, or by chance raised by rain, freezing rain and wind when the camp is exposed. Decided (B2): rain, wind and temperature come from the real daily weather generator (R5), not from a season label. On the modern prairie at 52 N there are about 110 to 121 wet days a year, wet days come in short runs (mean 1.8 to 2.0 days), and about 8 days a year bring freezing rain or drizzle (R5, table). The chance per night that a given rain or wind puts out a hearth is still not sourced. A banked hearth (embers covered with ash) lasts the night with little fuel.

**3.2 Carrying fire.** When people leave camp (a move, a hunting party, a boat trip), one person may carry fire: a smouldering brand of slow-burning wood, an ember in a tinder bundle, or a cord slow match. Carrying ties up that person's hands a little, needs the right wood or fibre (known from experience), and has a chance of going out that rises with rain, wind, time and water crossings. Choosing what smoulders well is a skill. The daily weather (B2) decides the conditions; the per-hour survival rate of a carried ember is still not sourced.

**3.2a Dry tinder needs dry days.** Tinder and drill wood dry out only between rains. On the modern prairie, summer dry spells last 3.1 to 3.4 days on average (95th percentile 8 to 9) and winter dry spells 3.6 to 4.2 days (R5). A household that keeps a dry tinder store (in a bag, under a hide) can make fire on a wet day; one that does not depends on the weather. Keeping tinder dry is learned, not given. Note: today's station data are a stand-in for 12,000 years ago, when winds near the map came more from the east and southeast off the distant ice (R5 section E; decision A3 revised).

**3.3 Getting fire back when it is out.** Three ways, in the order a person would try them:
1. Borrow embers from another hearth in camp. Cost: a few minutes.
2. Make fire, if the person holds the skill and the materials:
   - Friction: needs suitable dry wood (spindle and hearth board) and dry tinder; a bow drill also needs cord. Each attempt takes time and energy and succeeds with a chance set by skill and dryness.
   - Strike-a-light: needs a pyrite nodule, a flint, and dry tinder (dry grass, tinder fungus). Same idea.
3. Get fire from another band (travel, contact, a gift), or from a natural fire (lightning, wildfire). Lightning fires are real but uneven: 6 to 25 per 10,000 km2 per year on the northern plains, 73% of them in July and August (Higgins 1984). On the 48,400 km2 map that is roughly 29 to 120 lightning fires a year (ESTIMATE, table), almost none in winter, which is when a lost fire hurts most.
If none works, the household has no fire: no cooking, no warmth bonus, no drying, no night protection. In cold weather this quickly becomes a health risk through L4.

**3.4 Two knowledge entries instead of one.**
| Entry | Meaning | Start state (see verdict) |
|---|---|---|
| fire_keep | use, feed, bank and carry fire | known at start (all bands) |
| fire_make | make fire by friction or strike-a-light | known at start (Decided, C2) |
Both are skills with levels and can be lost (item 29). fire_make also depends on materials known on the person's map (pyrite sources, good drill wood; item 25).

**3.5 How bad losing fire is falls out of the physics.** For a band that can make fire, a lost hearth costs minutes on a dry day, maybe hours or a failure on a wet one. For a band that cannot, a lost fire costs a trip to another band, or the risk of cold, raw food and sickness. No rule sets the danger level.

**3.6 The evidence and the verdict.**

**What the evidence says, in short:**
- **Very early making (debated):** Barnham, England, about 400,000 years ago: two pyrite fragments (pyrite is not local there), fire-cracked handaxes, and sediment heated repeatedly in one spot. Published in Nature, December 2025. One expert (Roebroeks) calls most of the evidence circumstantial.
- **Neanderthals (debated):** Sorensen, Claud and Soressi (2018) found wear on French Neanderthal handaxes from about 50,000 years ago that matches striking pyrite to make sparks: 26 surfaces on 20 handaxes, 34 of 49 surfaces counting flakes. Earlier, Sandgathe and colleagues (2011) argued that long gaps in fire at two French sites (about 90,000 to 50,000 years ago) meant Neanderthals could not make fire at will. The debate is open.
- **Early modern humans in Europe (thin direct evidence):** a Leiden project states that artefact evidence for fire making among the earliest modern humans in Europe (about 45,000 to 20,000 years ago) is "virtually nonexistent", and that their ability is assumed but "never tested". Sorensen et al. note a few Upper Palaeolithic pyrite pieces with fire-making wear, and some ambiguous late Upper Palaeolithic strike-a-lights from the Netherlands and Denmark. Pyrite rots in damp ground, so the record is biased against finding it. Friction kits are wood and almost never survive.
- **After the ice age:** strike-a-lights and pyrite are found at "numerous" Mesolithic, Neolithic and Bronze Age sites. Ötzi (about 3300 BCE) carried tinder fungus, flint and pyrite.
- **Ethnography:** flint-and-pyrite fire making was used from Alaska to Tierra del Fuego, Australia, Melanesia and Siberia. The hand drill is the most widespread friction method. Recorded hand-drill times: 8 to 47 seconds (Apache, Bourke); bow drill under half a minute (Greenland).
- **A modern-human counter-case:** Radcliffe-Brown (1922) wrote that the Andamanese "had no knowledge of any method by which fire could be produced". They kept fires alive in camp, carried smouldering brands on every hunt, kept a fire on a stone in their canoes, and their legends tell of fire nearly lost. The Tasmanian "lost fire" claim (Jones 1977) has no archaeological support and is disputed (Taylor, Aboriginal History vol. 32).

**Verdict (stated plainly):** A modern-human band 12,000 years ago could very probably make fire. The direct evidence at exactly that date is thin and partly ambiguous. But the method existed by about 50,000 years ago and possibly 400,000, it is near universal in recorded foragers, and strike-a-lights become common soon after. So **losing a fire should be an inconvenience with a time cost, not a death sentence**, for a band that holds the skill and has dry tinder and either pyrite or good drill wood.

The danger is conditional, not absent:
- in long wet or freezing spells, making fire can fail repeatedly;
- a band without pyrite and without known drill wood depends on carrying fire;
- the Andaman case shows a modern society can lack fire making, so the skill can be lost (item 29), and then the band is in real danger in our cold region.

**Decided (C2):** fire is split into keeping and making; bands start with both; making can be lost if its knowers die untaught (item 29). Starting with keeping only remains available as a test scenario, not a run setting.

## 4. Plugs into
- **L2 Land:** pyrite and flint sources (placed by design 30's seeded geology); tree species for drill wood (not modelled yet); rain, wind and freezing rain from the real daily weather generator (Decided, B2; R5).
- **L3 Living nature:** fuel from the wood stock; tinder from dry plants and fungus.
- **L4 Bodies:** warmth, cooking, drying all read hearth state, not just "knows fire".
- **L6 Knowledge:** fire_keep and fire_make as skills with levels; materials known through the map (item 25).
- **L7 Society:** borrowing embers, fire as a gift between bands.
- **Items 23, 24, 25, 27, 29.**

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Earliest claimed fire making | about 400,000 years ago, Barnham; pyrite plus repeated heating | SOURCED (debated) | [UCL news on Ashton et al. 2025, Nature](https://www.ucl.ac.uk/news/2025/dec/british-discovery-shows-humans-made-fire-350000-earlier-thought); critique in [Wikipedia: Control of fire by early humans](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans) |
| Neanderthal strike-a-light wear | about 50,000 BP; 26 surfaces on 20 bifaces; 34 of 49 surfaces including flakes | SOURCED (debated) | [Sorensen, Claud and Soressi 2018, Scientific Reports](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6053370/fullTextXML) |
| Counter-argument | fire scarce at Pech de l'Azé IV and Roc de Marsal, about 90,000 to 50,000 years ago; read as no fire making at will | SOURCED (via secondary) | Sandgathe et al. 2011, Paleoanthropology, as summarised in [Wellesley blog](https://blogs.wellesley.edu/vanarsdale/?p=279) and [Sorensen, Springer Nature Communities](https://communities.springernature.com/posts/sparking-controversy-or-putting-out-the-fire) |
| Early modern humans, Europe | artefact evidence for fire making "virtually nonexistent" (45,000 to 20,000 years ago) | SOURCED | [Leiden University project page](https://www.universiteitleiden.nl/en/research/research-projects/archaeology/into-the-cold-the-adaptive-role-of-pyrotechnology-among-the-earliest-modern-humans-in-europe-ca.-45000-20000-years-ago) |
| Later strike-a-lights | numerous at Mesolithic, Neolithic, Bronze Age sites; pyrite decays in humid conditions | SOURCED | Sorensen et al. 2018 |
| Hand drill time to coal | 8 to 47 seconds (Apache); under 20 seconds (Hough, Hupa set) | SOURCED | [Hough, Fire-making apparatus in the US National Museum, about 1928](https://repository.si.edu/server/api/core/bitstreams/1b0c1914-6939-415f-9959-5a3c0c253a2e/content) |
| Bow drill time | "almost less than half a minute" (Greenland) | SOURCED | same |
| Slow match life | braided cedar-bark slow match "often carried for weeks" (Quinaielt) | SOURCED | same |
| Buried fire | Cherokee fire kept in mounds could survive about a year | SOURCED | same |
| A people who carried fire | Andamanese: no fire-making method; fires kept alive and carried by every hunting party; fire kept smouldering on a stone in canoes | SOURCED | [Radcliffe-Brown 1922, The Andaman Islanders (Gutenberg)](https://www.gutenberg.org/ebooks/78356) |
| Tasmania | fire-loss claim (Jones 1977) has no archaeological support; cannot be settled | SOURCED | [Taylor, Aboriginal History 32](https://figshare.utas.edu.au/articles/journal_contribution/The_polemics_of_making_fire_in_Tasmania_the_historical_evidence_revisited/22968803) |
| Hand-drill success per attempt, dry conditions, skilled | about 28% (non-notched embers); 3 to 4 minutes of effort per success; the author had practised about 2 years | SOURCED (Low: one hobbyist, not peer-reviewed; check only, not an input) | [Storm, PrimitiveWays, about 2013](https://www.primitiveways.com/hand_drill.html), 370 wood pairs |
| Friction success rate, wet or poor wood | not set | ASSUMPTION | no source |
| Hours to competence at friction fire | not set | ASSUMPTION | not found (R8 gap 1) |
| Wet days per year (0.2 mm or more), modern 52 N | Saskatoon 109.7; Regina 117.9; Prince Albert 121.3 | SOURCED (modern stand-in) | [ECCC climate normals 1981-2010, Saskatoon](https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120); Regina and Prince Albert via the same API |
| Wet day after a wet day, by month (Saskatoon) | 0.41 to 0.50 | SOURCED (computed from station data) | computed in R5 from [ECCC daily records](https://climate.weather.gc.ca/climate_data/bulk_data_e.html?format=csv&stationID=3328&Year=2000&Month=1&Day=1&timeframe=2), Saskatoon, Regina, Prince Albert 1981-2010 |
| Wet-spell length | mean 1.8 to 2.0 days; 95th percentile 4 to 5; longest 8 to 11 | SOURCED (computed) | same |
| Dry-spell length | summer mean 3.1 to 3.4 days (95th percentile 8 to 9); winter 3.6 to 4.2 (11 to 14) | SOURCED (computed) | same |
| Freezing rain or drizzle days | about 7.9 per year at Saskatoon (January 2.2) | SOURCED | [ECCC climate normals 1981-2010, Saskatoon](https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120) |
| Days with any hour of wind above 40 km/h | Saskatoon 29.6, Regina 74.9, Prince Albert 10.1 per year | SOURCED | same |
| Lightning fires, northern plains | 6.0 to 24.7 per 10,000 km2 per year (pine savanna 91.7); 73% in July and August | SOURCED (abstract; 1940-1981, with suppression) | [Higgins 1984, J. Range Management 37(2):100-103](https://pubs.usgs.gov/publication/1001501) |
| Lightning fires on the map | about 29 to 120 per year | ESTIMATE | 48,400 km2 / 10,000 = 4.84; x 6.0 = 29; x 24.7 = 120. Modern climate, a stand-in |
| Hearth out chance per night, by weather | not set | ASSUMPTION | no source read |
| Carried ember survival per hour, by weather | not set | ASSUMPTION | only "weeks" for slow match; no rate |
| Fuel per hearth per day | 0.02 to 0.2 cord per household per day | SOURCED (Project doc, wide) | research/2026-10-14-sim-survival-numbers.md, section 4.3. Decided (E2): borrowed village figures for now, tagged; a heat-loss model replaces them later (design 19) |
| Heat loss of a felt ger (nearest measured shelter) | about 120 W per degree C | ESTIMATE (low; stand-in for a hide shelter) | R6, from [Braham et al. 2019, UNICEF ger report](https://www.design.upenn.edu/sites/default/files/files/191011_YearTwo_MongolianGer_UNICEF_rev2.pdf): 11,472 kWh / (212 d x 24 h) / 18.4 K = 122 W/K |
| Wood to melt 1 L of snow (at -20 C, to +10 C) | about 27 g air-dry wood at perfect efficiency; real open fire needs several times more | ESTIMATE | R6: 0.42 MJ/L / 15.5 MJ/kg; fire efficiency not found |

## 6. Cost and performance
- One hearth record per household (a few per band). Daily fuel and out-check per hearth: trivial.
- Fire-making attempts only run when a hearth is out and no ember is near. Rare events.
- Carrying is a flag on one person in a moving group plus one daily check.
- Lock-in: splitting "fire" into two entries touches every place the code checks `knows(b, "fire")` (warmth, cooking, drying, water boiling, spear). Do it once, early.

## 7. Test / yardsticks
- Count hearth-out events per band per year and how each was fixed (borrowed, made, fetched from another band, not fixed).
- With fire_make known and dry weather, almost every out-event should be fixed within the day.
- Run a test scenario with fire_make removed from one band: it should depend on carrying and neighbours, and suffer in wet cold winters. That shows the system works; it is not a target.
- Track whether any band loses fire_make through deaths (item 29). It should be rare in bands of 30 to 40 if most adults hold it.

## 8. Open problems for the owner
1. **Decided (C2):** start with both fire_keep and fire_make; making can be lost through item 29.
2. **Weather:** Decided (B2), real daily weather. Research pass 2 gives the modern 52 N wet-day, spell-length, freezing-rain and wind numbers (R5). The rates that turn weather into "hearth out tonight" and "carried ember out this hour" are still ASSUMPTION; no source found. Modern station data are a stand-in for 12,000 years ago.
3. **Materials:** pyrite is placed by design 30's seeded rules. Drill-wood species are still not mapped.
4. **Untagged effects today:** "Warmth +10 C, cooking makes food go 10% further" in the current catalog are dials. Warmth should come from hearth state and a heat-loss model (design 19; R6 gives only a felt-ger stand-in, about 120 W per degree C, low confidence). Until that model exists, use the borrowed village fuel figures, tagged (E2).
5. **Sandgathe et al. 2011** was read only through two summaries; the original should be read before quoting it further.
6. **Friction learning hours and wet-weather success** are not sourced (R8 gap 1). The only number is a hobbyist's 28% per dry attempt, used as a check only.

**Changed in research pass 2**
- fire_make start state: "owner to confirm" became Decided (C2): known at start, losable.
- Weather: hearth-out and ember rows now read real daily weather (B2). Added sourced modern 52 N rows: 110 to 121 wet days a year, wet-after-wet 0.41 to 0.50, spell lengths, freezing rain about 8 days a year, windy days (R5).
- New 3.2a: dry tinder depends on dry spells; keeping it dry is learned.
- Natural fire: added lightning fire density (Higgins 1984) and an ESTIMATE of about 29 to 120 a year on the map, mostly July and August.
- Hand drill 28% moved from "not usable" to a Low-confidence check row; still not an input.
- Fuel row: E2 applied; added ger heat-loss and snow-melting stand-ins (R6).
- Still ASSUMPTION: hearth-out per night by weather, carried ember survival per hour, wet friction success, friction learning hours, drill-wood species.
