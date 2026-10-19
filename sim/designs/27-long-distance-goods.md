# 27. Long-distance goods between bands

## 1. What it is
Real things (good stone like obsidian or fine chert, shell, ochre, pyrite, hides) travel between bands, sometimes far from where they came from. Mostly they move hand to hand: one band gives to a neighbour, who gives part on to the next, so the further from the source, the rarer the item. Some people keep long-term gift partners in other bands, like the Ju/'hoansi hxaro system, where gifts flow both ways over years and partners can be visited when times are bad. In the sim none of this is a rule. It happens only when people meet, need something, and trust each other.

## 2. Why it matters to the sim
- Stone quality varies across the region (there is a volcanic field, so obsidian is possible if design 30's seed makes it rhyolitic and young, and other zones with poor stone). On the northern plains, tool stone sits mostly in gravel bars, terraces and lag surfaces, not in bedrock. The best-known regional stone, Knife River flint, comes from terrace gravels in North Dakota, about 400 km from Regina and 630 km from Saskatoon (ESTIMATE, R9): that is off our 220 km map. Bands far from good stone either walk to it, go without, or get it through others.
- Gift partners across bands are a famine insurance: a band in trouble can visit partners elsewhere. Kelly reports that in a bad time half of a Ju/'hoan population went visiting within two weeks, easing pressure at home.
- Exchange is a contact channel that also carries partners, news, skills and words (items 25, 29, language design 01).
- Over generations, without it, every band is a closed box. Knowledge loss (item 29) would be worse, and no artefact would ever be found far from its source.

## 3. Mechanism

**3.1 Goods are objects with an origin.** Every carried item (a stone core, a finished blade, a shell string, a lump of ochre, a pyrite nodule) is a record: kind, mass, quality, source tile, day made, owner. The source tag lets us draw distance-decay curves later. Goods are used up (blades dull and break, ochre is spent), so they leave the system over time.

**3.2 Sources are in the land.** L2 marks where stone of each quality, ochre, pyrite, shell (lake shells now; sea shell only if a coast is added later) can be collected. Someone who knows a source (item 25 map) can walk there and collect, paying travel time and carrying limits.

**3.3 Value is personal and comes from need.** Each person values an item by how much better it is than what they can get locally, how many they already hold, and what it is for. A band sitting on obsidian values it little; a band with only poor quartzite values it a lot. No exchange rate is set anywhere.

**3.4 Exchange happens only at contact.** When people from two bands are together (a chance meeting, a visit, a seasonal gathering, a marriage move), each person may offer a gift. A gift is given when:
- the giver has a surplus item the other values more than the giver does, and
- the giver trusts the receiver enough (bond strength, kin link, past ledger), and
- the giver's temperament allows it (kind and greedy traits shift the threshold).
The receiver's ledger with the giver records a debt. There is no immediate return required.

**3.5 Partnerships form from repeated gifts.** If two people from different bands exchange more than once and both ledgers stay roughly balanced, the bond becomes a lasting cross-band partnership. This uses the bond and generous tit-for-tat ledger already proposed in the Project behaviour research (patterns P13 and P16). Partners:
- remember each other's camp area (item 25);
- may travel to visit when their own band is hungry or in conflict, and are more likely to be fed there;
- pass on items they got from third parties, which is how goods go "down the line".
Children start small partnerships through their parents and inherit them; Kelly reports adults over about forty usually have a dozen or more hxaro partners.

**3.6 Down-the-line emerges.** Each hand-off happens only between people who meet. Each holder uses up some items before passing the rest. So the share of a source's goods falls with the number of hand-offs, which falls with distance. Nothing sets the fall-off rate. It comes out of meeting rates, need, trust and use-up.

**3.7 Direct trips are the alternative.** A band can instead send people to the source. That costs days of travel and carrying, and may cross another band's land (permission or conflict through L7). Travel cost comes from design 32, including snow: the energy terrain factor is T = 1.30 + 0.082 x footprint depth in cm (Pandolf, Haisman and Goldman 1976, Ergonomics 19:683, as quoted in [Knapik et al. 1996, ARL-TR-1175](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf); SOURCED, secondary), and about 1.7 on snowshoes (ESTIMATE in R9 from a field test footprint of about 5 cm). The choice between "walk to it" and "get it from neighbours" falls out of time costs and relationships.

**3.7a Goods from beyond the map edge.** Decided (A5): the map edge is open, with modelled outside populations that send travellers, goods and germs. Off-map stone (such as Knife River flint) can only arrive through those outside people, at a meeting near the edge or through a traveller. The arrival rate is not sourced yet. It must be an openly listed ASSUMPTION in the outside-population design, never set to make far stone appear.

**3.7b Use-up is real.** Stone weapon tips last 10 shots or fewer, and in one 412-shot test most tips or hafts were damaged on the first shot (Buchanan et al. 2022). Broken obsidian tips are usually beyond repair (Loendorf et al. 2019). Each tip carries a per-use break chance (ESTIMATE bracket 10% to 50%, table), raised by hard targets such as bone. Use-life rises with how costly the tool was to make and how carefully it is kept (Shott 1989), so a costly blade gets resharpened and a quick flake is thrown away. This loss is what makes goods thin out down the line.

**3.7c Dogs pass between bands too.** Decided (C1): some bands start with dogs, and dogs can be lost or gained through contact. A dog given or taken at a meeting is handled by this same gift logic (design 22).

**3.8 Bad faith is possible.** A receiver who never returns a gift loses trust with that partner and, through gossip, with the partner's friends. Theft and raids for goods are separate L7 events.

## 4. Plugs into
- **L2 Land:** source tiles and quality for stone, ochre, pyrite, shell.
- **L5 Minds:** per-person valuation from need; bonds and ledgers; trust and gossip.
- **L6 Knowledge:** better stone raises tool output; pyrite enables strike-a-light fire making (item 28); goods can carry the idea of a technique to a band that sees it.
- **L7 Society:** contact, visits, gatherings, marriage moves; cross-band partnerships as a new bond type; famine visiting.
- **Item 23:** boats move heavier loads along rivers. **Item 25:** knowing where sources and partners are.
- **Strands:** materials, space and movement, memory and culture.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Obsidian "supply zone" | areas under 300 km from the source; obsidian over 80% of chipped stone there | SOURCED | Renfrew 1969, as reported in [Tripcevich, MapAspects: quantitative approaches to regional exchange](https://mapaspects.org/book/export/html/1901/index.html) |
| Obsidian "contact zone" | beyond 300 km; share falls with distance | SOURCED | same |
| Interaction zone | where 30% or more of obsidian is from one source (Renfrew); the source notes no ethnographic basis for these thresholds | SOURCED | same |
| Shape of fall-off | abundance decreases steadily with distance ("law of monotonic decrement", Renfrew 1977); the same curve can come from random walks, so the curve alone does not prove a mechanism (Hodder and Orton 1976) | SOURCED | same |
| Oldest long stone transport | stone tool materials from at least 25 to 50 km at Olorgesailie, Kenya, about 295,000 to 320,000 years ago, with pigment use | SOURCED | [Brooks et al. 2018, Science](https://carta.anthropogeny.org/node/316087) |
| Upper Palaeolithic shell transport | a Mediterranean shell species at Poiana Cireșului, Romania, more than 900 km from the nearest source; flint there from about 200 km away | SOURCED | [Nițu et al. 2019, PLoS ONE](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC6481798/fullTextXML) |
| Shell at a site near the sea | Abri Pataud, France, 200 km from the Mediterranean shore, one shell in a level dated 23,010 BP | SOURCED | same |
| Late Palaeolithic obsidian | Melian obsidian on the Greek mainland from 13,000 BCE; Anatolian obsidian in the Levant from 12,500 BCE | SOURCED (Project doc) | research/2026-10-14-sim-era1-stone-to-neolithic.md, citing Wikipedia Obsidian and Franchthi Cave |
| Ochre | Wilgie Mia ochre moved over long distances, the museum says perhaps as far as Queensland (no km given) | SOURCED (vague) | [WA Museum](https://visit.museum.wa.gov.au/learn/news-stories/aboriginal-ochre-mining-midwest) |
| Hxaro partners per adult | a dozen or more for adults over about forty; fewer for children | SOURCED | [Kelly 2013, ch.6, citing Wiessner 1977, 1982](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf) |
| Hxaro partner distance | most within about 40 km; some 75 or even 200 km | SOURCED | same |
| Hxaro start | Ju/'hoan children begin at six months and give gifts on their own by five | SOURCED | same |
| Famine visiting | within two weeks, half the population went visiting relatives to do hxaro | SOURCED | same, Wiessner 1982 |
| Carry limit | about 20 to 25% of body mass all day | SOURCED (Project doc) | research/2026-10-14-sim-survival-numbers.md |
| World size against supply zone | the whole region (decided 220 km across, A2) fits inside one Renfrew supply zone | ESTIMATE | 220 km < 300 km |
| Stone weapon tip life | 10 shots or fewer at most; in one 412-shot test most tips or hafts damaged on the first shot | SOURCED | [Buchanan et al. 2022, J. Arch. Sci. Reports 42:103399](https://par.nsf.gov/servlets/purl/10324773), citing Cheshier and Kelly 2006, Odell and Cowan 1986, Sisk and Shea 2009, Titmus and Woods 1986 |
| Per-use break chance, stone tip | about 10% to 50% | ESTIMATE | bracket from "10 or less" (about 1 in 10 per use) and "most damaged on first shot" (about 1 in 2); R8 section 3 |
| Broken obsidian tips | usually beyond repair; reworked points perform worse | SOURCED (abstract) | [Loendorf et al. 2019, American Antiquity 84:353](https://www.cambridge.org/core/journals/american-antiquity/article/abs/projectile-point-reworking-an-experimental-study-of-arrowpoint-use-life/17DB4E93940AA42F4D3103AD78D76F46) |
| What sets tool use-life | mostly manufacturing cost and care (curation); !Kung San and Ingalik collections | SOURCED (abstract, no numbers read) | [Shott 1989, American Antiquity 54:9](https://www.cambridge.org/core/journals/american-antiquity/article/abs/on-toolclass-use-lives-and-the-formation-of-archaeological-assemblages/97B5CA3BE6EB8780FA824FDB5D1632A2) |
| Core, blade, hide clothing and spear shaft life | not set | ASSUMPTION | not found (R8 gap 8) |
| Knife River flint source | never in bedrock; terrace gravels of the Knife River and Spring Creek and glacial gravels across SW North Dakota; pieces 5 to 40 cm thick; quarried in shallow pits for at least 13,000 years | SOURCED | [Murphy 2014, ND Geo News, Winter 2014 (North Dakota Geological Survey)](https://www.dmr.nd.gov/ndgs/documents/newsletter/2014Winter/Winter2014KnifeRiverFlint.pdf) |
| Knife River flint reach | carried across the western US and as far east as Ohio and Pennsylvania (Yeager 2000, as cited) | SOURCED | same |
| Knife River flint straight-line distances | quarries to Regina about 400 km; to Saskatoon about 630 km; to central Ohio about 1,720 km; to Pennsylvania about 2,040 km | ESTIMATE | great-circle from about 47.35 N, 101.9 W (R9) |
| Local cobble tool stone | quartzite and chert cobbles in the Cypress Hills Formation, typically about 40 m thick, up to 80 m | SOURCED (geology only; archaeological use not sourced) | [Wikipedia: Cypress Hills Formation](https://en.wikipedia.org/wiki/Cypress_Hills_Formation), citing Leckie and Cheel 1989 |
| Fossil-wood chert as a stone class | Rainy Butte chert (ND) is largely fossil wood and was knapped | SOURCED | [Murphy 2014, ND Geo News, Winter 2014 (North Dakota Geological Survey)](https://www.dmr.nd.gov/ndgs/documents/newsletter/2014Winter/Winter2014KnifeRiverFlint.pdf) |
| Gift threshold (trust, surplus) | from existing bond values | ASSUMPTION | uses P16 ledger shape from Project behaviour research; no forager number |

## 6. Cost and performance
- Goods records: a band might hold a few hundred carried items (ASSUMPTION: illustrative, no source). 10 bands x 500 = 5,000 records of about 24 bytes (ASSUMPTION: record format) = about 120 KB (ESTIMATE: 5,000 x 24 B): tiny.
- Exchange checks run only at contact events, which are rare. Cost is near zero on ordinary days.
- Partnerships are extra bond entries; each adult might hold up to a dozen cross-band bonds. Small.
- To draw fall-off curves, log each item's source tile and where it ended. Logging can be sampled.
- Lock-in: goods must be objects with a source tag from the start. If goods are stored as plain counts ("stone: 12"), origin is lost and the main test is impossible.

## 7. Test / yardsticks
- After a long run, plot the share of each source's material in each band's tool stock against distance from the source. Compare its shape, not its scale, to Renfrew's supply and contact zones (real curves fall with distance).
- Because the region is only about 220 km across, the whole world sits inside one real "supply zone". Report the obsidian share of each band's tool stock at 0 to 50, 50 to 100 and 100+ km from the source, and set it beside Renfrew's supply-zone pattern (a high share near the source that falls with distance). Shares near 0% or near the source level far away are findings to explain from the mechanism (meetings, partners, use-up rates); they are not a signal to turn anything up or down.
- Count cross-band partnerships per adult by age and report how the count changes with age. Compare loosely to "a dozen or more" for hxaro, where older adults typically hold more.
- In famine years, measure how many people visit partners in other bands.
- Knife River flint as a yardstick for scale: it reached sites about 1,700 to 2,000 km from its source (R9). Any off-map stone found in a band's stock should show the same thinning with distance from the map edge it entered by; report it, never tune toward it.
- Same seed, same gifts.

## 8. Open problems for the owner
1. **Region scale.** Real exchange spans 200 to 900 km, and Knife River flint up to about 2,000 km. The sim world is 220 km wide (decided, A2), so we can only test the short end of real networks inside the map. The open edge (A5) brings off-map goods in, but only through the outside-population model.
2. **Sources follow geology (design 30).** Stone, obsidian, ochre and pyrite are placed by design 30's seeded rules, not to create exchange. Research pass 2 confirms tool stone on the plains sits in gravels and lag, not bedrock (Knife River flint, Cypress Hills cobbles). Still not found: Swan River chert, Saskatchewan ochre sources, and the archaeological use of Cypress Hills quartzite (R9 gaps).
3. **Item life now partly sourced.** Stone tips: 10 shots or fewer, often broken on the first (Buchanan et al. 2022), giving a 10% to 50% per-use break bracket (ESTIMATE). Core, blade, hide clothing and spear shaft life are still ASSUMPTION; they drive the fall-off curve, so they matter.
4. **Mechanism ambiguity.** Hodder and Orton showed random walks give the same curve as down-the-line exchange. A matching curve will not prove we modelled exchange correctly; also look at partnerships and visits.
5. **Seasonal gatherings** (Section 8 decision: design now) are the main contact channel. This item depends on that design and on the audit's fix to contact distances. Decided (F2): teleport rules are removed in the same change that adds walking and gatherings.
6. **Outside arrival rate (A5).** How often outside travellers bring goods, and which goods, has no source. It must be an openly listed ASSUMPTION.
7. **Knife River flint at 12,000 years ago at 52 N.** It was quarried at least 13,000 years ago, but whether it reached this latitude that early was not checked. Treat its presence in outside goods as an ASSUMPTION until sourced.

**Changed in research pass 2**
- "Item use-up rates: not set" replaced by sourced tip life (10 shots or fewer; Buchanan et al. 2022), an ESTIMATE per-use break bracket of 10% to 50%, obsidian beyond repair (Loendorf et al. 2019), and use-life set by cost and care (Shott 1989).
- Added Knife River flint source, age (at least 13,000 years) and straight-line distances (400 to 2,040 km, ESTIMATE from R9). It sits off the map.
- Added local cobble stone (Cypress Hills Formation) and a fossil-wood chert class.
- Added snow travel cost for direct trips (Pandolf et al. 1976, quoted in Knapik et al. 1996).
- Decided items applied: 220 km map (A2), open map edge (A5), dogs passed through contact (C1), teleport removal (F2).
- Still ASSUMPTION: core, blade, clothing and shaft life; outside arrival rate; gift thresholds.
