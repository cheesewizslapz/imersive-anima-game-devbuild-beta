# Era 2 Tech Tree: Bronze Age and Iron Age through the Early Middle Ages (about 3000 BC to 1000 AD)

Research for the living-world simulation (Immersive Anima). Scope: copper, bronze, iron and steel, fire-heated crafts, transport, farming and water, food, cloth and leather, building and machines, writing and money, chemistry and medicine. It builds on the earlier report (`research/2026-10-14-civilization-tech-and-npc-identity.md`) and does not repeat its tables; where the earlier report already gave a one-line fact, this one adds the process, the numbers and the prerequisites.

## How to read this

- **Entry IDs** (A1, B3...) are used as prerequisites. Era 1 items are referred to by name only: *knapping, fire (kept and made), hides and sewing, cordage and basketry, pit-fired pottery, hafting, grinding stones and flat bread, early farming and herding, granaries, lime plaster, hand-dug wells, kiln (basic closed pottery kiln, ~6000 BC)*.
- Every entry has seven fields: **In** (materials in), **Needs** (prerequisite entries), **Pressure** (the felt need that drives it), **Does** (the payoff), **Unlocks**, **Difficulty** (easy / medium / hard, with the reason) and **Earliest** (date and place).
- **BIG JUMP** marks an entry where two separate branches had to meet. **DEBATED** marks a date or origin that experts argue about.
- Facts carry an inline source link. Text marked **[inference]** is my own reading (the "Pressure" and "Difficulty" fields are mostly inference, since history rarely records why something was tried). Text marked **[no source fetched]** is common knowledge I could not tie to a page in this research pass.
- Dates: BC/AD, "ka" = thousand years ago. Sources are mostly Wikipedia summaries of the scholarly record; the Gaps section lists where better primary sources are needed.
- Entries are written for a sim where a person can only discover something if they know the prerequisites, have the materials nearby, and feel the need. Pressures are therefore listed concretely (cold, hunger, thirst, sickness, spoilage, defence, trade, status).

## Outline of chains

1. **Chain A. Metal**: ore and fuel, native copper, smelting, casting, alloys, iron, steel, and the smith's trade.
2. **Chain B. Fire-heated earth**: kilns, potter's wheel, lime, glaze, glass, brick.
3. **Chain C. Animals, wheels and roads**: traction, wheel, cart, chariot, riding, harness, roads, bridges.
4. **Chain D. Boats**: reed boats to rigged, keeled, planked ships.
5. **Chain E. Farming and water**: ploughs, rotation, irrigation, lifting water, storing water.
6. **Chain F. Food and drink**: milling, bread, brewing, wine, cheese, oil, salt, vinegar.
7. **Chain G. Cloth and leather**: spinning, looms, fibres, dyes, fulling, tanning.
8. **Chain H. Building and machines**: brick, mortar, arches, concrete, timber joints, lathe, pulleys, cranes, screws.
9. **Chain I. Records and money**: tokens, writing, numbers, measures, calendars, coins, paper.
10. **Chain J. Chemistry and medicine**: alkali, soap, alum, early healing.
11. **Cross-chain BIG JUMP table**, **Sim design notes**, **Gaps**.

---

## Chain A. Metal

The spine of this era. The shape: *fire and ore knowledge* -> *smelting* -> *casting and alloys* -> *iron* -> *steel*. Fuel (charcoal) caps the whole chain.

```
A1 Native copper hammering ─► A5 Ore recognition ─► A6 Mining (fire-setting) ─► A7 Crush/wash ─┐
A2 Charcoal ─┐                                                                                 │
A3 Bellows + tuyere ─► A4 High-heat furnace ──────────────────────────────────────────────────┴► A9 COPPER SMELTING (BIG JUMP)
                                                                                                   │
A9 ─► A10 Casting ─► A11 Lost-wax ;  A9 ─► A12 Arsenical copper ─┐
A7 ─► A13 Tin finding/smelting ───────────────────────────────────┴► A14 TIN BRONZE (BIG JUMP) ─► A15 Tin trade
A8 Lead smelting ─► A17 Cupellation (silver) ─► (I11 bullion, I12 coins) ;  A9 + zinc ore ─► A16 Brass
A18 Meteoritic iron (hammer skill)
A4 + A7 + iron ore ─► A19 IRON BLOOMERY (BIG JUMP) ─► A20 Wrought iron ─► A21 Carburizing ─► A22 Quench ─► A23 Temper
                                                          ├─► A24 Forge/pattern welding  (A20 + A21)
                                                          ├─► A25 Cast iron ─► A26 Blast furnace + water bellows (with F3)
                                                          ├─► A27 Crucible steel (A21 + A25)
                                                          └─► A28 Iron tools ─► E3 share, H4 joinery, C11 horseshoe, C12 stirrup
```

**A1. Native copper hammering**
- **In:** nuggets of nearly pure copper from river gravel or surface outcrops; a stone hammer and anvil.
- **Needs:** knapping, fire (heat softens work-hardened metal; annealing is [inference]).
- **Pressure:** a shiny, odd "stone" that bends instead of shattering; ornaments and status.
- **Does:** gives small awls, beads and blades without any furnace. Cold-hammering of near-pure copper dates to about 6500 BC at the North American Old Copper complex in the Great Lakes region ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)).
- **Unlocks:** A5 (recognising copper ore), A9.
- **Difficulty:** easy. It looks and behaves like a strange, workable stone.
- **Earliest:** about 6500 BC, Great Lakes (cold-worked); tools from local copper ore at Mehrgarh (Pakistan) between 7000 and 3300 BC ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)).

**A2. Charcoal making**
- **In:** hardwood logs, turf or moist clay for a cover, a chimney of stakes.
- **Needs:** fire, woodcutting with stone or metal axes.
- **Pressure:** a fuel that burns hotter and cleaner than raw wood in a small furnace [inference].
- **Does:** logs stood on end in a cone, covered with turf or wet clay and lit from a central flue, slowly turn to charcoal. A British clamp took about 5 days. Under average conditions wood yields about 60% charcoal by volume, or 25% by weight ([Charcoal](https://en.wikipedia.org/wiki/Charcoal)). Charcoal made at high temperature is hard and does not ignite until about 700 C, which suits a forge ([Charcoal](https://en.wikipedia.org/wiki/Charcoal)).
- **Unlocks:** A4, A9, A19 (charcoal is the traditional smith's fuel, and in a bloomery it is both heat and the gas that strips oxygen from ore, at about 1:1 with ore by weight ([Bloomery](https://en.wikipedia.org/wiki/Bloomery))).
- **Difficulty:** medium. The idea is simple, but a clamp that gets too much air burns to ash, so it takes practice. A full-time collier job emerges (colliers often lived alone in huts beside the pile ([Charcoal](https://en.wikipedia.org/wiki/Charcoal))).
- **Earliest:** charcoal-fuelled iron work in Proto-Hittite layers at Kaman-Kalehoyuk, about 2000 BC ([Charcoal](https://en.wikipedia.org/wiki/Charcoal)). Earlier date for the technique itself: not confirmed (see Gaps).

**A3. Blowpipe, pot bellows and tuyere**
- **In:** reed or clay pipe, a leather bag or pot with a valve, a clay nozzle (tuyere).
- **Needs:** hides and sewing (bag), pit-fired pottery (nozzle), fire.
- **Pressure:** a charcoal fire needs forced air to get past ordinary hearth heat [inference].
- **Does:** pot bellows are known in the Levant and ancient Egypt, a tuyere protects the ends of the air pipes from the heat, and the Chinese Mozi (4th century BC) describes two-pot ox-hide bellows ([Bellows](https://en.wikipedia.org/wiki/Bellows)). Double-acting piston bellows give a steady, stronger blast and probably originated with Southeast Asian (Austronesian) peoples before Han Chinese refined them ([Bellows](https://en.wikipedia.org/wiki/Bellows)).
- **Unlocks:** A4, A9, A19, A26 (water-powered bellows).
- **Difficulty:** medium. Valves that keep air flowing one way are the tricky part.
- **Earliest:** pot bellows by the Bronze Age in the Levant and Egypt (exact date: [no source fetched]); piston bellows: Han China, with water power from 31 AD ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A4. High-heat furnace (crucible pit and shaft furnace)**
- **In:** clay, charcoal, air blast.
- **Needs:** kiln (era 1), A2, A3.
- **Pressure:** pottery kilns reach only about 900 C; metal needs more ([Kiln](https://en.wikipedia.org/wiki/Kiln)).
- **Does:** a shaft or pit furnace fed with charcoal and a blast reaches copper-melting heat (copper melts at 1,085 C) and iron-working heat (iron smelting runs near 1,250 C) ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)).
- **Unlocks:** A9, A19.
- **Difficulty:** medium. Every part is known from pottery; the new skill is airflow control.
- **Earliest:** copper smelting furnaces by about 5000 BC in the Balkans (see A9).

**A5. Ore recognition (green and blue copper stones)**
- **In:** surface outcrops of malachite, azurite, copper-stained rock.
- **Needs:** A1 (people who know copper), grinding stones (pigment use is [inference]).
- **Pressure:** curiosity, pigment and ornament; later, a need for more metal.
- **Does:** lets a band find new copper. Mehrgarh toolmakers worked local copper ore between 7000 and 3300 BC, and the Timna Valley shows copper mining from 7000 to 5000 BC ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)).
- **Unlocks:** A6, A9.
- **Difficulty:** easy once A1 exists; hard if no one has handled copper.
- **Earliest:** 7th millennium BC, Pakistan and Israel (above). Note: the Timna "7000-5000 BC" mining date comes from a summary page and may depend on how mining is defined [DEBATED, see Gaps].

**A6. Mining: open pits, shafts and fire-setting**
- **In:** stone and antler picks, wood fuel, water.
- **Needs:** A5, fire.
- **Pressure:** surface ore runs out.
- **Does:** fire-setting lights a fire against a rock face, then douses it so thermal shock cracks the stone ([Fire-setting](https://en.wikipedia.org/wiki/Fire-setting)). Smoke makes it deadly underground without ventilation, so it works best in open cuts, and long adits (drainage tunnels) at the Roman Dolaucothi gold mine likely cleared smoke ([Fire-setting](https://en.wikipedia.org/wiki/Fire-setting)). The oldest European traces are in Hérault, southern France, in the Copper Age; Bronze Age cases include Schwaz-Brixlegg (Tyrol) and Co. Cork ([Fire-setting](https://en.wikipedia.org/wiki/Fire-setting)).
- **Unlocks:** A7, A9, A13, mining deaths and a "miner" job.
- **Difficulty:** medium. The idea is easy; staying alive underground is not.
- **Earliest:** Copper Age (about 5th-4th millennium BC), France and Alps. First written description: Diodorus Siculus, about 60 BC, about Egyptian gold mines ([Fire-setting](https://en.wikipedia.org/wiki/Fire-setting)).

**A7. Crushing, sorting and washing ore**
- **In:** hammerstones, grinding stones, running water.
- **Needs:** grinding stones, A6.
- **Pressure:** raw rock wastes fuel in the furnace [inference].
- **Does:** cassiterite (tin ore) is hard, heavy and chemically tough, so it collects in river gravels and can be panned much like gold ([Tin](https://en.wikipedia.org/wiki/Tin)). Bloomery ore is typically roasted and crushed first ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)).
- **Unlocks:** A9, A13, A19.
- **Difficulty:** easy-medium. Panning is intuitive once someone sees heavy dark grains settle.
- **Earliest:** by the Bronze Age (about 3000 BC) for tin ([Tin](https://en.wikipedia.org/wiki/Tin)).

**A8. Lead smelting**
- **In:** galena (lead sulphide) and charcoal.
- **Needs:** A2, fire, ore recognition.
- **Pressure:** curiosity; lead is soft and easily cast for weights, beads.
- **Does:** lead melts at only 327 C, so it is easy to smelt ([Cupellation](https://en.wikipedia.org/wiki/Cupellation)). Lead may have been the first ore smelted, but whether early lead beads (Catalhoyuk, Yarim Tepe) were smelted or just native lead or ore is uncertain ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)) **DEBATED**.
- **Unlocks:** A17, glazes (B10).
- **Difficulty:** easy. Low melting point.
- **Earliest:** 7th-6th millennium BC claims, Anatolia and Mesopotamia, debated (above).

**A9. Copper smelting (BIG JUMP: furnace heat + ore knowledge)**
- **In:** copper ore (oxide or carbonate), charcoal, air blast, clay crucible or furnace.
- **Needs:** A4 (furnace heat branch) + A5 and A7 (ore knowledge branch).
- **Pressure:** native copper is rare; people want much more metal for tools and display.
- **Does:** turns common copper ore into metal that can be melted and cast, not just hammered.
- **Unlocks:** A10, A12, A13, A14, A17, A18.
- **Difficulty:** hard. Two skills must meet: reaching heat and reducing ore with carbon. Probably first seen by accident in pottery or pigment firing [inference].
- **Earliest:** a copper axe at Prokuplje, Serbia (about 5500 BC) is the oldest securely dated copper-making; Belovode, Serbia (about 5000 BC) is the oldest securely dated high-temperature smelting. Which counts as "first" depends on definitions **DEBATED** ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)). Independent invention in the Andes (date not given in source) and the Air Mountains, Niger (3000-2500 BC), and Hongshan culture, China (4700-2900 BC) ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)). Whether smelting was invented in the Americas north of Mexico is disputed; many scholars assume cold-working only.

**A10. Casting in open and piece moulds**
- **In:** stone, clay or sand moulds; crucible; tongs [no source fetched for tongs].
- **Needs:** A9, pit-fired pottery (clay work).
- **Pressure:** a molten metal that can be poured wants a shape.
- **Does:** repeatable axe heads, blades and ornaments. For Chinese bronze vessels, piece-mould casting (clay moulds built from several parts) was the main technique ([Lost-wax casting](https://en.wikipedia.org/wiki/Lost-wax_casting)).
- **Unlocks:** A11, A14 (bronze is a casting alloy), coin dies (I-chain).
- **Difficulty:** medium. Porous or damp moulds cause explosive spitting and gas holes [inference].
- **Earliest:** Chalcolithic Balkans and Near East (about 5th-4th millennium BC) [no source fetched for a specific date].

**A11. Lost-wax casting**
- **In:** beeswax or tallow model, clay shell, crucible, copper or bronze.
- **Needs:** A10, beeswax or fat (herding, honey).
- **Pressure:** shapes a two-part mould cannot make: hollow forms, fine detail, one-off jewellery.
- **Does:** a wax model is coated in clay, the wax is melted out, and metal fills the space. It gives fine detail, hollow casting that saves metal, and exact copies ([Lost-wax casting](https://en.wikipedia.org/wiki/Lost-wax_casting)).
- **Unlocks:** statues, tools with sockets, fine gold work.
- **Difficulty:** hard. Several steps must succeed together, and the wax and shell have to be properly dried [inference].
- **Earliest:** cast gold ornaments at Varna, Bulgaria (about 4550-4450 BC) are thought oldest; a copper amulet from Mehrgarh (about 4000 BC) is the oldest copper example; Nahal Mishmar hoard (about 3500 BC or earlier) **DEBATED** between Varna and Mehrgarh as "first" depending on metal ([Lost-wax casting](https://en.wikipedia.org/wiki/Lost-wax_casting)). Northern China did not get lost-wax until the 6th century BC.

**A12. Arsenical copper and bronze**
- **In:** copper ore with arsenic minerals (or added arsenic ore), furnace.
- **Needs:** A9.
- **Pressure:** pure copper is soft; a harder edge helps tools and weapons [inference].
- **Does:** 0.5-2% arsenic raises hardness and tensile strength by roughly 10-30% over pure copper, and the alloy work-hardens more ([Arsenical bronze](https://en.wikipedia.org/wiki/Arsenical_bronze)). In archaeology the name needs over 1% arsenic. Nahal Mishmar objects hold 4-12% ([Arsenical bronze](https://en.wikipedia.org/wiki/Arsenical_bronze)). **Hazard:** arsenic fumes harm nerves, eyes, lungs and skin; chronic poisoning may have inspired lame-smith legends ([Arsenical bronze](https://en.wikipedia.org/wiki/Arsenical_bronze)).
- **Unlocks:** A14 (tin bronze replaces it), health-risk events for smiths.
- **Difficulty:** easy to stumble into (arsenic in the ore), hard to control.
- **Earliest:** 5th millennium BC, Iranian plateau; eastern Turkey (Degirmentepe, Norsuntepe) before 4000 BC, Degirmentepe about 4200 BC ([Arsenical bronze](https://en.wikipedia.org/wiki/Arsenical_bronze)). Norsuntepe slag holds no arsenic, so arsenic was added separately ([Chalcolithic](https://en.wikipedia.org/wiki/Chalcolithic)).

**A13. Tin finding and smelting**
- **In:** cassiterite gravel, charcoal.
- **Needs:** A7, A9.
- **Pressure:** arsenic poisons smiths and varies with the ore; a second hardening metal is wanted [inference]. The tin page notes arsenical bronze's health risks drove the search for tin ([Tin](https://en.wikipedia.org/wiki/Tin)).
- **Does:** produces metallic tin, which must be smelted separately before it is added to hot copper ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)). Tin melts at 232 C ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)). Tin occurs in few places, which made it scarce ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)). Major early sources included Devon and Cornwall ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)).
- **Unlocks:** A14.
- **Difficulty:** medium. Easy to smelt once found; the hard part is finding the ore.
- **Earliest:** around 3000 BC, the start of the Bronze Age ([Tin](https://en.wikipedia.org/wiki/Tin)).

**A14. Tin bronze (BIG JUMP: copper branch + tin branch)**
- **In:** copper plus about 10-12% tin by weight (a source gives "12%" ([Tin](https://en.wikipedia.org/wiki/Tin))).
- **Needs:** A9 (copper) + A13 (tin), A10 (casting).
- **Pressure:** a stronger, more castable, safer alloy than arsenical copper.
- **Does:** adding a second metal hardens copper, lowers the melting point and improves casting ([Tin](https://en.wikipedia.org/wiki/Tin)). Tin can be added in measured amounts and gives castings of similar strength without extra work-hardening, which is why it spread ([Arsenical bronze](https://en.wikipedia.org/wiki/Arsenical_bronze)).
- **Unlocks:** better axes, swords, armour, tools for carpentry (H-chain), the tin trade (A15), the first cities' metal economies.
- **Difficulty:** hard. It needs two ore sources and the idea of mixing.
- **Earliest:** a tin-bronze foil at Plocnik, Serbia, about 4650 BC, plus 14 other items from Serbia and Bulgaria before 4000 BC, but the dating is disputed and the Vinca culture is not usually called "Bronze Age" **DEBATED**; the complex tin bronze lasted about 500 years in the Balkans and then disappeared ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)). Mesopotamian Bronze Age conventionally starts about 3500 BC ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)).

**A15. Long-distance tin and charcoal trade**
- **In:** pack animals or boats, a trade partner, a way to count and weigh.
- **Needs:** A14, D-chain boats or C-chain pack animals, I-chain weights.
- **Pressure:** the tin is far from the copper.
- **Does:** an Aegean trade network imported tin and charcoal to Cyprus, where copper was alloyed ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)). Isotope studies suggest some Mediterranean bronzes used tin from Bronze Age Britain ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)).
- **Unlocks:** formal trade, merchants, traders' weights and seals; vulnerability to collapse when routes break.
- **Difficulty:** medium (social, not technical).
- **Earliest:** Bronze Age (about 3000-1200 BC). **DEBATED:** the Late Bronze Age collapse (around 1200 BC) has been linked to drought and famine in Anatolia, disrupted trade, and the Sea Peoples; Cypriot charcoal making could have emptied that island's forests in under 50 years; and iron may have removed the point of the tin trade. The "bronze shortage pushed people to iron" idea is contested since no clear archaeological evidence shows a shortage ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age); [Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A16. Brass (cementation)**
- **In:** copper, zinc ore (calamine), charcoal, sealed crucible.
- **Needs:** A9, A4.
- **Pressure:** a golden-looking metal for status and coins [inference].
- **Does:** copper and zinc ore heated together; zinc vapour reacts with solid copper. Early Roman brass held roughly 20-28% zinc. By the 4th century AD brass made up about 40% of Roman copper alloys ([Brass](https://en.wikipedia.org/wiki/Brass)). Plato's orichalkos was nearly as valuable as gold ([Brass](https://en.wikipedia.org/wiki/Brass)).
- **Unlocks:** coins (I12), instruments, fittings.
- **Difficulty:** hard. Zinc boils off easily, so it has to be captured as vapour.
- **Earliest:** small copper-zinc items from the 3rd millennium BC (Aegean, Iraq) may be natural alloys from zinc-rich ores ([Brass](https://en.wikipedia.org/wiki/Brass)); deliberate cementation attested by Roman crucibles of the 1st century BC. Brass was not understood as an alloy until the post-medieval period ([Brass](https://en.wikipedia.org/wiki/Brass)).

**A17. Cupellation (silver from lead)**
- **In:** argentiferous lead (smelted from galena), a bone-ash or lime-lined hearth, bellows.
- **Needs:** A8, A3.
- **Pressure:** silver for jewellery, exchange and, later, coins.
- **Does:** lead melts, oxidises to litharge (melts at 888 C) and soaks into the hearth lining, leaving silver (melts at 960 C) behind. Run at 960-1000 C. Litharge cakes about 15 cm across are the usual archaeological trace ([Cupellation](https://en.wikipedia.org/wiki/Cupellation)). Small-scale cupels became the basis of the fire assay (metal testing) ([Cupellation](https://en.wikipedia.org/wiki/Cupellation)).
- **Unlocks:** silver currency (I12), assay (testing purity).
- **Difficulty:** hard. The idea that the "lead" hides silver is non-obvious.
- **Earliest:** silver use in the 4th and 3rd millennia BC in Anatolia and Mesopotamia ([Cupellation](https://en.wikipedia.org/wiki/Cupellation)). A specific first cupellation date: not confirmed (see Gaps).

**A18. Meteoritic iron working**
- **In:** fallen iron-nickel meteorites, hammer, fire.
- **Needs:** A1 (the skill of hammering metal).
- **Pressure:** a rare "sky metal" for status [inference].
- **Does:** produces a few knives, beads and spear tips. Meteoritic iron may have been worth more than gold ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)). Telling it from early smelted iron containing nickel can be hard **DEBATED** ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).
- **Unlocks:** the idea that iron is a metal (not a dead end for A19).
- **Difficulty:** easy once a meteorite is found; supply is the limit.
- **Earliest:** 4th millennium BC, Egypt and Sumer ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A19. Iron bloomery smelting (BIG JUMP: furnace/blast branch + common-ore branch)**
- **In:** iron ore (bog ore, hematite, magnetite), charcoal at about 1:1 by weight, clay shaft furnace with tuyere, bellows or natural draught.
- **Needs:** A2, A3, A4, A7. A9 knowledge makes it easier (people already reduce ore with carbon).
- **Pressure:** [inference] iron ore is much more widespread than tin; the tin trade is costly and fragile.
- **Does:** ore is reduced to spongy iron without melting, sinks into a slag bowl and sinters into a "bloom". Pre-Roman European blooms were around 2 kg; Roman-era blooms reached 10-15 kg ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). A recreated L'Anse aux Meadows smelt gave at best a 20% yield from good ore, an estimated 3 kg bloom ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). A bloomery is self-fluxing, so no limestone is needed ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). Running temperature is about 1,250 C ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age)), well below iron's melting point, which is why iron cannot be cast at this stage.
- **Unlocks:** A20, A21, A25, A28; large charcoal demand (forest loss).
- **Difficulty:** hard. Atmosphere control inside the furnace (too much air gives rust instead of iron) is the skill, and failures look like worthless slag.
- **Earliest:** the place and time are not known. Attested smelting: Middle East in the 3rd millennium BC (rare); Anatolia, Mesopotamia and Egypt more common around 1500 BC ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)). West Africa: Lejja, Nigeria about 2000 BC; Obui, Central African Republic 2136-1921 BC; Tchire Ouma, Niger 1895-1370 BC **DEBATED** whether sub-Saharan iron was independent ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)). India: iron implements in the Gangetic plains 1800-1200 BC. China: two Mogou fragments (14th century BC, one bloomery) then the 9th century BC; widespread iron use in the West from about 1200 BC ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). The old idea of a Hittite iron monopoly is no longer mainstream ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A20. Bloom consolidation (wrought iron)**
- **In:** the hot bloom, hammer, anvil, forge hearth.
- **Needs:** A19, forge (A3 + A2).
- **Pressure:** a raw bloom is full of slag and gaps.
- **Does:** repeated hammering and reheating at welding heat squeezes out slag and compacts the metal into wrought iron ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). This is the first step of the blacksmith's trade.
- **Unlocks:** A21, A24, A28.
- **Difficulty:** medium. A bad heat cracks the bloom.
- **Earliest:** with A19 (see above).

**A21. Carburizing (making steel)**
- **In:** wrought iron, hot charcoal bed, time.
- **Needs:** A20, A2.
- **Pressure:** soft wrought iron holds a poor edge; bronze still beats it [inference].
- **Does:** carbon soaks into the iron. Bloomery products ranged from near-pure iron to steel with about 0.2-1.5% carbon, and smiths could carburise low-carbon pieces or the surface of a finished item ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). Middle Eastern smiths hardened wrought iron by heating it in charcoal ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)). Carbon above roughly 2-4% gives cast iron ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)).
- **Unlocks:** A22, A24.
- **Difficulty:** hard. Smiths had no way to measure carbon; they worked by colour, spark and feel [inference].
- **Earliest:** the Iron Age (about 1200 BC onward). A precise first date: not confirmed. Carbon steel in western Tanzania about 300 BC or soon after ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A22. Quenching**
- **In:** a pail of water or oil, a hot steel piece.
- **Needs:** A21.
- **Pressure:** [inference] smiths notice a piece cooled quickly is much harder.
- **Does:** rapid cooling forms martensite, a much harder structure, from steel heated to roughly 815-900 C. Water gives the greatest hardness but can crack or distort the piece; oil cools more slowly ([Quenching](https://en.wikipedia.org/wiki/Quenching)). Hot carburised pieces quenched in water or oil get a hard steel skin over a tough iron core ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).
- **Unlocks:** A23, hard-edged tools and blades.
- **Difficulty:** medium. Easy to do, easy to crack a blade.
- **Earliest:** middle of the Iron Age; the Odyssey is often cited as an early text but its meaning is debated; a 4th-century BC quenched chisel from Al Mina is a possible early example **DEBATED** ([Quenching](https://en.wikipedia.org/wiki/Quenching)).

**A23. Tempering**
- **In:** a quenched piece, a gentle reheating fire.
- **Needs:** A22.
- **Pressure:** quenched steel snaps.
- **Does:** reheating below the critical temperature and air cooling increases toughness at some cost in hardness ([Quenching](https://en.wikipedia.org/wiki/Quenching)). Quenching and tempering were not commonly combined in Europe until the 15th century ([Quenching](https://en.wikipedia.org/wiki/Quenching)).
- **Unlocks:** springy blades, files, saws, chisels.
- **Difficulty:** hard. Control by colour needs experienced judgement [inference].
- **Earliest:** the combined practice is dated in Europe to the 15th century per that source, but earlier tempering elsewhere is likely; not confirmed here (see Gaps).

**A24. Forge welding and pattern welding**
- **In:** bars of iron and steel of different carbon content, a flux such as sand [inference], a hot forge.
- **Needs:** A20, A21.
- **Pressure:** bloomery iron was too soft for a good blade ([Pattern welding](https://en.wikipedia.org/wiki/Pattern_welding)), and steel is brittle, so smiths laminated hard steel and tough iron.
- **Does:** folding and twisting bars, forge welded together, makes layered blades with visible patterns. High-quality sword steel could need folding up to 15 times ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)). Twisting two bars in opposite directions gives a chevron pattern ([Pattern welding](https://en.wikipedia.org/wiki/Pattern_welding)). By the 6th-7th centuries, thin patterned layers were laid over a soft iron core ([Pattern welding](https://en.wikipedia.org/wiki/Pattern_welding)).
- **Unlocks:** swords, axes, status weapons.
- **Difficulty:** hard (forge welding needs the right heat and clean surfaces).
- **Earliest:** first millennium BC (Celts), common by the 2nd-3rd centuries AD; gone by the end of the Viking Age. **DEBATED** whether the patterning made Anglo-Saxon swords stronger or was mostly show ([Pattern welding](https://en.wikipedia.org/wiki/Pattern_welding)).

**A25. Cast iron**
- **In:** iron smelted hot enough to melt and absorb carbon (2-4%+), moulds.
- **Needs:** A19, A3 (strong blast), A10.
- **Pressure:** [inference] big, cheap castings (ploughshares, pots) rather than hand-forged items.
- **Does:** Chinese metalworkers reached about 1,130 C around 500 BC, enough to melt iron into moulds ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)). Early European bloomeries sometimes made pig iron by accident and treated it as waste until blast furnaces arrived in the 14th century ([Bloomery](https://en.wikipedia.org/wiki/Bloomery)).
- **Unlocks:** A26, iron ploughshares (E-chain), cast tools, pots.
- **Difficulty:** hard (needs sustained high heat); once it works it's easier than forging.
- **Earliest:** 5th century BC, China. The Mongol-diffusion explanation for European cast iron is unproven ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A26. Blast furnace with water-powered bellows**
- **In:** tall furnace, waterwheel, piston bellows.
- **Needs:** A25, A3, F-chain waterwheel (F3).
- **Pressure:** more iron per person; charcoal and labour costs.
- **Does:** Han engineer Du Shi (died 38 AD) is credited with using a waterwheel to drive double-action piston bellows for blast furnaces; water power on furnace bellows is recorded in 31 AD ([Bellows](https://en.wikipedia.org/wiki/Bellows); [Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).
- **Unlocks:** mass cast-iron output; later steel.
- **Difficulty:** hard (needs capital, labour, a stream).
- **Earliest:** Han China, early 1st century AD. Ayyubid and Mamluk blast furnaces from the 11th century probably reflect Chinese influence; Swedish sites Lapphyttan and Vinarhyttan made cast iron between 1150 and 1350 AD ([Ferrous metallurgy](https://en.wikipedia.org/wiki/History_of_ferrous_metallurgy)).

**A27. Crucible steel (wootz)**
- **In:** wrought iron or steel, pig iron, flux (sand, glass, ash), clay crucible, charcoal.
- **Needs:** A21 and A25 (pig iron), A4.
- **Pressure:** a better blade than pattern-welded steel [inference].
- **Does:** wrought iron or steel is soaked in molten pig iron, which melts at a lower temperature, so carbon diffuses in. Wootz typically holds 1.5-2.0% carbon and shows a watery pattern ([Crucible steel](https://en.wikipedia.org/wiki/Crucible_steel)). Ancient fires could not melt iron or steel directly, so the process relies on pig iron's lower melting point ([Crucible steel](https://en.wikipedia.org/wiki/Crucible_steel)).
- **Unlocks:** "Damascus" blades; trade in steel cakes.
- **Difficulty:** hard (a long, exact recipe).
- **Earliest:** middle of the 1st millennium BC in southern India and Sri Lanka; Indian material as early as 300 BC ([Crucible steel](https://en.wikipedia.org/wiki/Crucible_steel)). Merv (Turkmenistan) 9th-early 10th century AD; Central Asia (Ferghana) 9th-12th centuries AD ([Crucible steel](https://en.wikipedia.org/wiki/Crucible_steel)). Al-Biruni (973-1050) gives the earliest reference to Damascus steel production.

**A28. Iron tools and the toolmaker's trade**
- **In:** wrought iron or low steel, forge.
- **Needs:** A20, A21.
- **Pressure:** iron ore is common, so tools become cheap enough for ordinary households [inference]; bronze depended on traded tin.
- **Does:** iron axes, adzes, saws, sickles, knives, chisels (carpentry and farm effects across H and E chains). Iron ploughshares appeared about 500 BC in China; detachable shares about 1000 BC in the Ancient Near East ([Moldboard plough](https://en.wikipedia.org/wiki/Moldboard_plough)).
- **Unlocks:** E3, H4, H7, C11, C12.
- **Difficulty:** medium once A20 works.
- **Earliest:** from about 1200 BC (West) per [Bloomery](https://en.wikipedia.org/wiki/Bloomery).

---

## Chain B. Fire-heated earth: kilns, lime, glass, brick

```
(kiln, era 1) ─► B1 Updraft kiln ─► B12 Dragon kiln / stoneware
pottery ─► B2 Tournette ─► B3 Fast wheel
B4 Lime burning ─► B5 Lime mortar ─► (H3 Roman concrete, F15 nixtamal)
B6 Faience ─┐
sand + ash + furnace ─► B7 GLASS (BIG JUMP) ─► B8 Glass ingots ─► B9 Glassblowing
A8 lead + B1 ─► B10 Lead/alkali glaze ─► B11 Tin glaze
B13 Mudbrick ─► B14 Fired brick ─► B15 Glazed brick ; B16 Hypocaust (fire + masonry)
```

**B1. Updraft kiln and chimney**
- **In:** clay, fuel, pots.
- **Needs:** kiln (era 1, closed pottery kiln), pit-fired pottery.
- **Pressure:** pit-fired pots are weak and uneven.
- **Does:** a trench filled with pots and fuel grew baffles, a stoking hole and a chimney for a stronger draught. Neolithic kilns could exceed 900 C; Chinese updraft kilns before 2000 BC reached about 1,000 C ([Kiln](https://en.wikipedia.org/wiki/Kiln)).
- **Unlocks:** A4 (furnace design), B4, B10, B14.
- **Difficulty:** medium. Draught control is the learned skill.
- **Earliest:** about 6000 BC, Yarim Tepe, Iraq ([Kiln](https://en.wikipedia.org/wiki/Kiln)).

**B2. Tournette (slow wheel)**
- **In:** a turntable of wood or stone, clay.
- **Needs:** pit-fired pottery, coil building.
- **Pressure:** faster, rounder pots.
- **Does:** the potter turns a turntable slowly by hand or foot while coiling a pot. Used for only a narrow range of vessels ([Potter's wheel](https://en.wikipedia.org/wiki/Potter%27s_wheel)).
- **Unlocks:** B3.
- **Difficulty:** easy.
- **Earliest:** about 3500 BC, Near East ([Potter's wheel](https://en.wikipedia.org/wiki/Potter%27s_wheel)).

**B3. Fast potter's wheel (throwing)**
- **In:** a heavy stone or clay flywheel, an axle, clay.
- **Needs:** B2, C3 (axle concept), a flywheel stone.
- **Pressure:** demand for many standard pots (storage jars, trade goods).
- **Does:** the heavy wheel stores spin energy, so the potter can "throw" thin-walled, varied shapes, many more pots per hour. It is called a first step toward industrialisation ([Potter's wheel](https://en.wikipedia.org/wiki/Potter%27s_wheel)).
- **Unlocks:** mass pottery, amphorae for trade (F7, F12), standard measures (I9).
- **Difficulty:** hard (needs both a wheel and a skilled thrower).
- **Earliest:** **DEBATED.** A wheel from the Cucuteni-Trypillia culture, western Ukraine (mid-5th millennium BC) is called the oldest ever found; a stone wheel from Ur is about 3129 BC; the fast wheel developed in the mid to late 3rd millennium BC; Egypt, southeast Europe and China have all been proposed ([Potter's wheel](https://en.wikipedia.org/wiki/Potter%27s_wheel)).

**B4. Lime burning and slaking**
- **In:** limestone or shell, abundant fuel, water.
- **Needs:** B1 (or any hot fire), lime plaster (era 1).
- **Pressure:** plaster for floors, sealing storage and cisterns, and a stronger binder than mud.
- **Does:** limestone calcines from about 840 C, generally at 900 C, kilns run near 1,000 C; overheating gives dead-burned lime. Quicklime plus water makes slaked lime. Early batch kilns burned 0.5 tonne or more of coal per tonne of lime ([Lime kiln](https://en.wikipedia.org/wiki/Lime_kiln)). Lime plaster sites in Jordan, Israel and Syria date to about 7500-6000 BC ([Lime kiln](https://en.wikipedia.org/wiki/Lime_kiln)).
- **Unlocks:** B5, H3, E-chain cisterns (E12), F15, J-chain soap with lime.
- **Difficulty:** medium (the fire and the dangers of quicklime).
- **Earliest:** lime plaster in the Near East about 7500-6000 BC (era 1 had lime plaster ~12 ka; see earlier report).

**B5. Lime mortar**
- **In:** slaked lime, sand, water.
- **Needs:** B4, stone or brick.
- **Pressure:** loose stone walls fall; mud mortar washes out.
- **Does:** mud was the oldest mortar, then clay, then lime in the 6th millennium BC at Catalhoyuk ([Lime kiln](https://en.wikipedia.org/wiki/Lime_kiln)). Slaked lime mortars harden by carbonation and are not hydraulic ([Roman concrete](https://en.wikipedia.org/wiki/Roman_concrete)).
- **Unlocks:** H1 (arches), H3 (Roman concrete).
- **Difficulty:** easy once B4 exists.
- **Earliest:** 6th millennium BC, Catalhoyuk, Anatolia.

**B6. Faience (self-glazing paste)**
- **In:** crushed quartz, alkali (natron or plant ash), lime, copper colorant.
- **Needs:** B1, B4 (lime knowledge), A1/A9 (copper colour).
- **Pressure:** a bright blue-green "stone" for beads and amulets [inference].
- **Does:** a non-clay paste that forms a glaze layer while fired. Natron was a flux in Egyptian faience and Egyptian blue ([Natron](https://en.wikipedia.org/wiki/Natron)). Glazes first appeared on stone materials in the 4th millennium BC ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))).
- **Unlocks:** B7.
- **Difficulty:** medium.
- **Earliest:** 4th millennium BC, Egypt and Near East.

**B7. Glass (BIG JUMP: faience/glaze branch + metallurgical furnace branch)**
- **In:** quartz sand, plant-ash soda (from saltwort) or natron, lime, metal oxides for colour, a hot furnace.
- **Needs:** B6 (alkali-sand-fire chemistry) + A4 (a high-heat furnace and crucibles).
- **Pressure:** [inference] gems are rare; coloured beads and vessels sell.
- **Does:** the earliest glass objects were beads, perhaps by-products of metalworking slag or faience; true glass was made in north Syria, Mesopotamia or Egypt. Core-forming wound glass around a clay-and-sand core on a rod, which was scraped out afterwards ([History of glass](https://en.wikipedia.org/wiki/History_of_glass)).
- **Unlocks:** B8, B9, optical and lab uses (later).
- **Difficulty:** hard (recipes, furnaces, controlling colour).
- **Earliest:** earliest glass objects mid-3rd millennium BC; a lump from Eridu may be 21st century BC or earlier; extensive production in Western Asia, Crete and Egypt by the 15th century BC ([History of glass](https://en.wikipedia.org/wiki/History_of_glass)). The alkali in Syrian and Egyptian glass was plant-ash soda per that source; natron became the Roman flux ([History of glass](https://en.wikipedia.org/wiki/History_of_glass); [Natron](https://en.wikipedia.org/wiki/Natron)).

**B8. Glass ingots and glass trade**
- **In:** large furnaces, moulds.
- **Needs:** B7, A15 (trade routes).
- **Pressure:** only palace workshops had the fusing recipes.
- **Does:** workshops outside the main centres relied on cast ingots, such as those from the Ulu Burun shipwreck ([History of glass](https://en.wikipedia.org/wiki/History_of_glass)). The fusing methods were a closely guarded palace secret.
- **Unlocks:** wide spread of beads and vessels.
- **Difficulty:** medium (social/economic).
- **Earliest:** Late Bronze Age, about 14th century BC.

**B9. Glassblowing**
- **In:** a blowpipe, furnace, molten glass.
- **Needs:** B7, A3 (blowing air).
- **Pressure:** cheaper, faster vessels.
- **Does:** blown glass vessels became common and cheap. The article dates its discovery to the 1st century BC on the Syro-Judean coast, with evidence from Jerusalem ([History of glass](https://en.wikipedia.org/wiki/History_of_glass)).
- **Unlocks:** bottles, windows, lenses (later).
- **Difficulty:** medium-hard.
- **Earliest:** 1st century BC, Syro-Judean coast.

**B10. Lead and alkali glazes on pottery**
- **In:** lead oxide or plant ash, pottery.
- **Needs:** B1, A8 (lead) or ash knowledge.
- **Pressure:** porous pots leak, especially for liquids [inference].
- **Does:** pottery glazing followed glass invention about 1500 BC in the Middle East and Egypt, using alkali and ash glazes; China used ground feldspar ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))). Lead glazes fire at about 800 C and were used for about 2,000 years in China, the Mediterranean and Europe ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))). Lead-glazed earthenware was probably made in China in the Warring States period (475-221 BC); by about 100 BC lead glazing was widespread in the Old World ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))). **Hazard:** lead glazes poison food in acidic use [inference; no source fetched].
- **Unlocks:** B11, watertight storage and tableware.
- **Difficulty:** medium.
- **Earliest:** about 1500 BC (alkali), Warring States China (lead).

**B11. Tin-opacified glaze**
- **In:** tin oxide, lead glaze, pottery.
- **Needs:** B10, A13.
- **Pressure:** cheaper white pottery that imitates porcelain [inference].
- **Does:** an opaque white glaze. It was one of the earliest new technologies of Islamic potters; the first opaque glazes appear on blue-painted ware at Basra about the 8th century ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))). Passed to Europe (maiolica, faience, Delftware).
- **Unlocks:** decorated tableware.
- **Difficulty:** hard.
- **Earliest:** 8th century AD, Basra.

**B12. Dragon kiln and high-fired stoneware**
- **In:** long sloped tunnel kiln, wood, kaolin or stoneware clay.
- **Needs:** B1, B3.
- **Pressure:** harder, non-porous vessels.
- **Does:** by about 200 AD, the dragon kiln (southern China, long, narrow, up slope, wood fired) reached 1,300 C or more, enough for porcelain; the mantou kiln of the northern plains did similarly ([Kiln](https://en.wikipedia.org/wiki/Kiln)). Stoneware originated in 9th-century Iraq per another account ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))). Ancient Roman and medieval Chinese potters fired tens of thousands of pieces in a single firing ([Kiln](https://en.wikipedia.org/wiki/Kiln)).
- **Unlocks:** porcelain trade.
- **Difficulty:** hard.
- **Earliest:** high-fired proto-celadon in Shang China (1600-1046 BC) ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))); dragon kilns by 200 AD.

**B13. Mudbrick**
- **In:** clay-rich mud, chopped straw or chaff, a mould, sun.
- **Needs:** early farming (straw), settled village.
- **Pressure:** wood is scarce on the plains; walls last longer than wattle.
- **Does:** straw-tempered bricks dried in the sun build houses. Mudbricks are known from as early as 9000 BC; Jericho dwellings were mudbrick; Tel Tsaf (Jordan Valley) bricks date to 5200 BC ([Mudbrick](https://en.wikipedia.org/wiki/Mudbrick)). Mesopotamian bricks were often plano-convex (flat bottom, curved top) ([Mudbrick](https://en.wikipedia.org/wiki/Mudbrick)).
- **Unlocks:** B14, H1 (arches in brick).
- **Difficulty:** easy.
- **Earliest:** about 9000 BC, Levant.

**B14. Fired brick**
- **In:** brick, a kiln or clamp, lots of fuel.
- **Needs:** B13, B1.
- **Pressure:** rain, floods, salt damp wear away mudbrick.
- **Does:** from about 5000-4000 BC, fired brick is stronger and more durable. Mesopotamian walls sometimes used a few fired courses at the base to above the splash line. Fired bricks were less practical where timber to fuel a kiln was scarce ([Mudbrick](https://en.wikipedia.org/wiki/Mudbrick)). Fired bricks appear in the Indus Valley's mature Harappan phase.
- **Unlocks:** drains, wells and cisterns lined with brick, B15, big city walls.
- **Difficulty:** medium. Fuel is the cost.
- **Earliest:** 5000-4000 BC; Indus mature Harappan about 2600 BC (dates from [Mudbrick](https://en.wikipedia.org/wiki/Mudbrick) loosely; Indus phase date: [no source fetched]).

**B15. Glazed brick**
- **In:** brick, glaze, kiln.
- **Needs:** B14, B10.
- **Pressure:** weatherproofing and prestige on temples and gates.
- **Does:** glazed brick appears at the Elamite temple at Chogha Zanbil, 13th century BC ([Glaze](https://en.wikipedia.org/wiki/Glaze_(ceramics))).
- **Unlocks:** monumental decoration.
- **Difficulty:** hard.
- **Earliest:** 13th century BC, Elam (Iran).

**B16. Hypocaust (underfloor heating)**
- **In:** brick pillars, tiles, a furnace outside the room, flues in the walls.
- **Needs:** B14, B5, fuel supply.
- **Pressure:** cold in bathhouses and big villas.
- **Does:** hot air flows under the floor and up wall flues. It was expensive and labour-intensive, with large fuel use, so it was mostly in baths and large villas ([Hypocaust](https://en.wikipedia.org/wiki/Hypocaust)). Korean ondol uses similar principles with cooking smoke ([Hypocaust](https://en.wikipedia.org/wiki/Hypocaust)).
- **Unlocks:** public baths, heated houses.
- **Difficulty:** medium.
- **Earliest:** the Temple of Ephesus about 350 BC (earliest reference); Vitruvius credits Sergius Orata about 80 BC ([Hypocaust](https://en.wikipedia.org/wiki/Hypocaust)) **DEBATED** (Ondol's date not given).

---

## Chain C. Animals, wheels and roads

```
(herding, era 1) ─► C1 Ox traction + yoke ─► E1 Ard
                 └► C2 Donkey packing ─► C9 Camel caravans
carpentry + B3 axle ─► C3 Wheel & axle ─► C4 Cart ─► C5 Spoked wheel ──┐
C6 Horse domestication ─► C7 Bit ─────────────────────────────────────┴► C8 CHARIOT (BIG JUMP)
C6 ─► riding ─► C12 Stirrup ; A28 iron + C6 ─► C11 Horseshoe ; C10 Padded collar
C13 Tracks/roads ─► C17 Milestones/relay ; C14 Beam bridge ─► C15 Arch bridge ; C16 Pontoon/rope
```

**C1. Draught oxen and the yoke**
- **In:** castrated cattle, a wooden yoke, rope.
- **Needs:** early farming and herding (cattle), cordage.
- **Pressure:** more land to plough; heavy hauling [inference].
- **Does:** oxen were the main farm animals before the collar, since they could use yokes without injury ([Horse collar](https://en.wikipedia.org/wiki/Horse_collar)). The Secondary Products model puts traction, milk, wool and riding in the 4th-3rd millennia BC in the Near East and reaching Europe by the early 3rd millennium BC, with zooarchaeology (joint damage, herd age profiles) supporting it in many studies ([Secondary products](https://en.wikipedia.org/wiki/Secondary_products_revolution)). The model is disputed in dating because iconography and waterlogged remains cover limited places and times ([Secondary products](https://en.wikipedia.org/wiki/Secondary_products_revolution)).
- **Unlocks:** E1, C3-C4.
- **Difficulty:** medium (handling bulls, training).
- **Earliest:** by 4th millennium BC, Near East **DEBATED** (above).

**C2. Donkey packing and caravans**
- **In:** donkeys, pack frames, rope.
- **Needs:** herding.
- **Pressure:** trade goods need to cross rough ground without wheels.
- **Does:** donkeys were domesticated in Africa 5,000-7,000 years ago, probably first by Nubian pastoralists; the earliest Egyptian remains are 4th millennium BC at Ma'adi ([Donkey](https://en.wikipedia.org/wiki/Donkey)). They don't need to chew cud, which gave pastoralists more mobility. Wealthy Egyptians owned over 1,000 donkeys in Dynasty IV (2675-2565 BC) ([Donkey](https://en.wikipedia.org/wiki/Donkey)). A male donkey and a mare make a mule ([Donkey](https://en.wikipedia.org/wiki/Donkey)).
- **Unlocks:** A15, C9, mules.
- **Difficulty:** medium.
- **Earliest:** 5,000-7,000 years ago, northeast Africa.

**C3. Wheel and axle (solid disk wheels)**
- **In:** planks or log slices, an axle, grease [no source fetched], bearing holes.
- **Needs:** woodworking with metal or stone tools (A28 or hard stone), C1.
- **Pressure:** moving heavy loads (grain, ore, timber).
- **Does:** wheels move sliding friction into the bearing. A source's example: dragging 100 kg for 10 m needs about 4,905 J; four wheels need about 123 J ([Wheel](https://en.wikipedia.org/wiki/Wheel)). Wheels cut from planks are stronger than slices of trunk ([Wheel](https://en.wikipedia.org/wiki/Wheel)).
- **Unlocks:** C4, B3 (potter's wheel link), H-chain gearing.
- **Difficulty:** hard. The wheel alone is useless without a round axle in a matching hole, and needs good carpentry.
- **Earliest:** Poland's Bronocice pot (about 3631-3380 BC), Mesopotamian pictographs (3500-3350 BC), Ljubljana Marshes wheel (3340-3030 BC); invention origin is **DEBATED** (Europe and the Near East appear near-simultaneously; miniature wheels north of the Black Sea may predate 4000 BC) ([Wheel](https://en.wikipedia.org/wiki/Wheel)). Chinese wheel tracks about 2200 BC.

**C4. Cart and wagon**
- **In:** wheels, axle, frame, a draught team.
- **Needs:** C3, C1.
- **Pressure:** harvest hauling; trade goods.
- **Does:** moves several times the load an animal can pack [inference]. Early European types included axle-turning and fixed-axle designs about 3200-3000 BC ([Wheel](https://en.wikipedia.org/wiki/Wheel)).
- **Unlocks:** C5, long roads, C13.
- **Difficulty:** medium once C3 exists.
- **Earliest:** about 3500-3000 BC.

**C5. Spoked wheel**
- **In:** lighter wood, felloes, hubs.
- **Needs:** C4, good joinery (H4), bronze tools (A14).
- **Pressure:** speed, and a light vehicle for horses.
- **Does:** lighter, faster vehicles; enabled horse-drawn war chariots ([Wheel](https://en.wikipedia.org/wiki/Wheel)). Celtic chariots added iron rims in the 1st millennium BC.
- **Unlocks:** C8.
- **Difficulty:** hard (precision joinery).
- **Earliest:** Sintashta culture, about 2000 BC, Krivoye Lake ([Wheel](https://en.wikipedia.org/wiki/Wheel)).

**C6. Horse domestication and riding**
- **In:** wild steppe horses, corrals, ropes.
- **Needs:** herding, cordage.
- **Pressure:** meat and milk first; mobility and war later.
- **Does:** mares' milk, meat, then riding and driving. **DEBATED** hard: Botai (north Kazakhstan, 3700-3500 BC) shows bit wear and milk residues, but critics argue Botai horses were hunted wild; a 2021 genome study of 264 horses puts the source of all modern domestic horses on the Volga-Don steppe around 2200 BC; one scholar argues true domestication came about 2000 BC ([Horse domestication](https://en.wikipedia.org/wiki/Domestication_of_the_horse)). Definitions drive the date (zoological about 2500-2000 BC; cultural about 4300-4000 BC).
- **Unlocks:** C7, C8, C12, mounted war.
- **Difficulty:** hard (horses are hard to catch and control).
- **Earliest:** see debate above.

**C7. Bit and cheekpieces**
- **In:** rope, bone, antler or bronze.
- **Needs:** C6.
- **Pressure:** control of a strong animal.
- **Does:** bit wear on teeth at Botai is early but disputed; the clearest control evidence is Sintashta and Petrovka chariot burials (2100-1700 BC) with paired horses and antler cheekpieces with studs ([Horse domestication](https://en.wikipedia.org/wiki/Domestication_of_the_horse)).
- **Unlocks:** C8.
- **Difficulty:** medium.
- **Earliest:** 2100-1700 BC (clearest).

**C8. War chariot (BIG JUMP: spoked light wheel + controlled horses)**
- **In:** spoked wheels, light frame, a paired team with bits, a bow.
- **Needs:** C5 + C6 + C7, A14 (bronze tools to build it).
- **Pressure:** military advantage and status.
- **Does:** chariots spread rapidly after 2000 BC: Greece, Egypt and Mesopotamia within about 500 years, China in about another 500 years ([Horse domestication](https://en.wikipedia.org/wiki/Domestication_of_the_horse)).
- **Unlocks:** elite warriors, large-scale conflict, roads.
- **Difficulty:** hard.
- **Earliest:** about 2100-1700 BC, Sintashta and Petrovka (Eurasian steppe).

**C9. Camel domestication and caravans**
- **In:** dromedaries, pack saddles, wells.
- **Needs:** herding, C2.
- **Pressure:** crossing deserts.
- **Does:** a camel can lose over 30% of its body water, drink up to 114 L at once, and need water only every 10-15 days at 30-40 C (every 4-7 days in the hottest conditions) ([Dromedary](https://en.wikipedia.org/wiki/Dromedary)). After the Islamic conquest of North Africa, imported dromedaries enabled large-scale trans-Saharan trade. Draught camels plough about 2.5 km/h for no more than six hours a day.
- **Unlocks:** desert trade, long caravans.
- **Difficulty:** medium.
- **Earliest:** southern Arabia about 4000-3000 BC, with origin uncertain; a jawbone from Saudi Arabia dated 8,200 BC would be far earlier **DEBATED** ([Dromedary](https://en.wikipedia.org/wiki/Dromedary)).

**C10. Padded horse collar**
- **In:** leather and straw pad, wooden hames.
- **Needs:** C6, hides and sewing, leatherwork.
- **Pressure:** a girth-and-throat harness restricts breathing and pull.
- **Does:** moves the load to the shoulders. Earliest clear image: Dunhuang cave 257 (477-499 AD); clearly in use in Europe by 1000 AD ([Horse collar](https://en.wikipedia.org/wiki/Horse_collar)). **DEBATED:** the claim of a threefold gain (one horse in a collar pulls 1.5 tonnes versus half a tonne for two in older harness) has been criticised; later studies argue older systems could pull nearly as much and the collar's main edge was a lower attachment point for ploughing ([Horse collar](https://en.wikipedia.org/wiki/Horse_collar)).
- **Unlocks:** horse ploughing, heavy carts.
- **Difficulty:** medium (needs a leaf of insight about pressure points).
- **Earliest:** China, 5th century AD (depiction); Europe by 1000 AD.

**C11. Nailed iron horseshoe**
- **In:** iron, nails, forge.
- **Needs:** C6, A28.
- **Pressure:** wet ground softens hooves; loads wear them ([Horseshoe](https://en.wikipedia.org/wiki/Horseshoe)).
- **Does:** protects hooves; the Romans used strap-on hipposandals. Earliest clear written record is 910 AD; a nailed shoe was found in the tomb of Childeric I (5th century AD) ([Horseshoe](https://en.wikipedia.org/wiki/Horseshoe)).
- **Unlocks:** horses on stony roads and wet ground, farrier trade.
- **Difficulty:** medium.
- **Earliest:** 5th century AD (find) to 910 AD (text), Europe.

**C12. Stirrup**
- **In:** rope loops, then iron.
- **Needs:** C6, saddle (leather work).
- **Pressure:** balance in fighting.
- **Does:** more stable riders. Earliest paired stirrups: Jin China (302 AD figurine; about 322 AD full stirrup); widespread in China by 477 AD; carried west by Avars; common in Europe by the 8th century ([Stirrup](https://en.wikipedia.org/wiki/Stirrup)). **DEBATED:** Lynn White's claim that stirrups caused feudalism is disputed ([Stirrup](https://en.wikipedia.org/wiki/Stirrup)).
- **Unlocks:** stronger cavalry.
- **Difficulty:** medium (the idea is simple, rarely thought of).
- **Earliest:** 4th century AD, China (toe loops in India possibly from the 2nd century BC).

**C13. Tracks, causeways and engineered roads**
- **In:** logs, gravel, stone, labour crews, surveying.
- **Needs:** C4, H-chain basics, state labour.
- **Pressure:** carts bog down; armies and mail need speed.
- **Does:** Roman roads: a trench filled with rubble and gravel, then paving, with concrete layers on major roads, crowned for drainage. More than 400,000 km of road, more than 80,500 km of it stone paved. Horse-drawn carts covered about 40-50 km a day, walkers 20-25 km ([Roman roads](https://en.wikipedia.org/wiki/Roman_roads)). The simplest Roman road type was a corduroy (log) road ([Roman roads](https://en.wikipedia.org/wiki/Roman_roads)). Pre-Roman tracks such as the Ridgeway existed.
- **Unlocks:** C17, wheeled trade, standing armies.
- **Difficulty:** medium (labour and organisation).
- **Earliest:** Roman earthen tracks around 500-361 BC; paved Via Appia before 250 BC ([Roman roads](https://en.wikipedia.org/wiki/Roman_roads)).

**C14. Log and beam bridge**
- **In:** logs, stone piers.
- **Needs:** woodworking.
- **Pressure:** creek and wetland crossing.
- **Does:** wooden boardwalks and logs; pilings used in Switzerland about 4000 BC supported stilt houses over water ([Bridge](https://en.wikipedia.org/wiki/Bridge)).
- **Unlocks:** C15.
- **Difficulty:** easy.
- **Earliest:** by about 4000 BC.

**C15. Corbel and true-arch bridge**
- **In:** cut stone, mortar, timber centering.
- **Needs:** H1 or H2, C14.
- **Pressure:** floods wash out beams.
- **Does:** Mycenaean corbel-arch bridges around the 13th century BC (Arkadiko Bridge still exists); Roman semicircular arch bridges (Alcantara, Pont du Gard); Trajan's Danube bridge (about 105 AD) was over 900 m long; Anji Bridge in China (595-605 AD) is the oldest surviving open-spandrel segmental stone arch bridge ([Bridge](https://en.wikipedia.org/wiki/Bridge)).
- **Unlocks:** permanent trade crossings.
- **Difficulty:** hard.
- **Earliest:** 13th century BC, Greece.

**C16. Pontoon and rope bridges**
- **In:** boats or floats, rope, planks; or plant-fibre ropes.
- **Needs:** D1, cordage.
- **Pressure:** army crossing or deep gorges.
- **Does:** Xerxes' Hellespont bridge used two rows of 360 boats; Inca rope bridges crossed Andean gorges ([Bridge](https://en.wikipedia.org/wiki/Bridge)). Ancient China used cantilever, rope and floating-boat bridges.
- **Unlocks:** crossings for armies; quick bridging.
- **Difficulty:** medium.
- **Earliest:** Hellespont crossing (Persian war, 5th century BC per general knowledge, [no source fetched for the date]).

**C17. Milestones and relay posts**
- **In:** carved stone columns, horses and riders.
- **Needs:** C13, writing (I2) and numbers (I4).
- **Pressure:** state needs to move mail and armies.
- **Does:** a Roman milestone was a column about 1.5 m tall carrying a mile number and distances; a Roman mile was about 1,476 m. A relay of horses carried a letter about 80 km a day ([Roman roads](https://en.wikipedia.org/wiki/Roman_roads)).
- **Unlocks:** state control, tax and mail systems.
- **Difficulty:** easy once the state exists.
- **Earliest:** Via Appia numbered by miles before 250 BC; most roads after 124 BC.

---

## Chain D. Boats and ships

```
(cordage, dugout) ─► D1 Reed/bitumen boat ─► D2 Sail ─► D7 Lateen ; D8 Crab-claw + outrigger
D3 Sewn plank boat ─► D4 Mortise-and-tenon shell hull (BIG JUMP: joinery + planks) ─► D5 Clinker ─► D6 Sternpost + rudder
```

**D1. Reed and bitumen boats**
- **In:** bundled reeds, bitumen or pitch.
- **Needs:** cordage, waterside reeds.
- **Pressure:** river and marsh crossing, fishing, transport.
- **Does:** Mesopotamian sailing boats of the 6th-5th millennia BC were bundled reeds coated in bitumen ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)).
- **Unlocks:** D2.
- **Difficulty:** easy-medium.
- **Earliest:** 6th-5th millennium BC, Mesopotamia.

**D2. Sail (square sail)**
- **In:** woven cloth or mats, mast, yard, rope.
- **Needs:** D1, G1/G3 (cloth), cordage.
- **Pressure:** upstream travel with a river current against you, long trade hauls.
- **Does:** Egyptian reed boats sailed upstream against the Nile current about 3200 BC. Sail use before the 5th millennium BC is not accepted by many scholars **DEBATED**; evidence from Ubaid-period Mesopotamia (about 6000-4300 BC) and Cucuteni-Trypillia pottery is cited ([Sail](https://en.wikipedia.org/wiki/Sail)). A sail works as an airfoil; displacement sailboats mainly use lift from close-hauled to broad reach, about 40 to 135 degrees off the wind ([Sail](https://en.wikipedia.org/wiki/Sail)).
- **Unlocks:** D7, D8, sea trade.
- **Difficulty:** medium. Sailing downwind is easy; sailing across or against the wind needs the idea that a sail makes lift.
- **Earliest:** about 3200 BC (Egypt, Sumer); older claims debated.

**D3. Sewn plank boats**
- **In:** planks, woven straps or cord, reeds or grass for sealing.
- **Needs:** woodworking, cordage.
- **Pressure:** bigger, stronger boats than dugouts or reeds.
- **Does:** the Abydos boats in Egypt had planks lashed with woven straps and sealed with reeds ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)). Early Austronesian boats used a hollowed log with lashed side planks (lashed-lug construction) ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)).
- **Unlocks:** D4.
- **Difficulty:** medium.
- **Earliest:** Abydos boats, early Egypt (date not given in the source; see Gaps).

**D4. Mortise-and-tenon planked hull, shell-first (BIG JUMP: bronze/iron tools + joinery)**
- **In:** cut planks, pegs (treenails), pitch for caulking, bronze tools.
- **Needs:** D3, H4 (mortise and tenon), A14.
- **Pressure:** seagoing, load-carrying ships.
- **Does:** the 43.6 m Khufu ship near the Great Pyramid (about 2500 BC) was built with mortise-and-tenon joints and treenails and caulked with pitch ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding); [Mortise and tenon](https://en.wikipedia.org/wiki/Mortise_and_tenon)). Egyptian and classical Mediterranean builders used a shell-first method where the planking defined the hull and frames were inserted afterwards. Joints also appear in the 14th century BC Uluburun wreck ([Mortise and tenon](https://en.wikipedia.org/wiki/Mortise_and_tenon)).
- **Unlocks:** D5, D6, big merchant ships.
- **Difficulty:** hard.
- **Earliest:** about 2500 BC, Egypt.

**D5. Clinker (overlapping-plank) hulls**
- **In:** split planks, iron rivets.
- **Needs:** A28 (iron rivets), woodworking.
- **Pressure:** light, flexible hulls for rough northern seas.
- **Does:** northern European tradition. The Sutton Hoo ship (26 m) had nine overlapping strakes per side, fastened with rivets ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)).
- **Unlocks:** longships, D6.
- **Difficulty:** hard.
- **Earliest:** Sutton Hoo is early 7th century AD; earlier clinker boats exist (Nydam, about 4th century AD) but not in the source fetched.

**D6. Sternpost and rudder**
- **In:** a straight sternpost, iron pintles and gudgeons.
- **Needs:** D5, A28.
- **Pressure:** steering large ships without steering oars.
- **Does:** northern European ships developed straight sternposts about the 12th century, allowing rudders to be mounted ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)). Chinese southern junks had keeled V-hulls influenced by Austronesian designs, while northern junks were flat bottomed ([Shipbuilding](https://en.wikipedia.org/wiki/Shipbuilding)).
- **Unlocks:** cogs, later deep-sea trade.
- **Difficulty:** medium.
- **Earliest:** 12th century AD (Europe). Chinese rudders earlier: [no source fetched].

**D7. Lateen sail**
- **In:** triangular cloth, long yard.
- **Needs:** D2, G-chain cloth.
- **Pressure:** [inference] cheaper, easier sails to handle.
- **Does:** lateen sails appeared in the Mediterranean about the 2nd century AD and were common by the 5th. Studies found square and lateen rigs performed about equally, so the lateen was cheaper without losing speed ([Sail](https://en.wikipedia.org/wiki/Sail)).
- **Unlocks:** Indian Ocean dhow trade (Arab lateen use is undocumented before 1500 AD in the Western Indian Ocean per that source).
- **Difficulty:** medium.
- **Earliest:** about the 2nd century AD, Mediterranean.

**D8. Crab-claw sail and outrigger**
- **In:** woven mat sails, lashed outriggers.
- **Needs:** D2, D3.
- **Pressure:** open-ocean voyaging across the Pacific.
- **Does:** Austronesian peoples developed fore-and-aft crab-claw sails (also tanja and junk rigs) that enabled long open-ocean voyages with catamarans and outriggers. Proto-Austronesian terms for sail date to about 3000 BC; the shunting technique was developed to tack with single outriggers ([Sail](https://en.wikipedia.org/wiki/Sail)).
- **Unlocks:** settlement of remote islands.
- **Difficulty:** hard (navigation).
- **Earliest:** about 3000 BC (language evidence), Austronesian world.

---

## Chain E. Farming and water

```
C1 Oxen ─► E1 Ard ─► E2 Cross-ploughing ; A28 ─► E3 Iron share ─► E4 Heavy mouldboard plough ─► E5 3-field (BIG JUMP: iron + collar + rotation)
E6 Terraces ; E7 Canals ─► E8 Basin irrigation ; E9 Shaduf ─► E11 Saqiya/noria ; E10 Qanat ; E12 Cistern ─► E13 Aqueduct ─► E14 Archimedes screw
```

**E1. Ard (scratch plough)**
- **In:** a wooden share, draft pole, stilt, a pair of oxen.
- **Needs:** C1, hardwood tools.
- **Pressure:** hoeing cannot keep up with food needs.
- **Does:** cuts a shallow furrow without turning the soil. Best on light loams and sands, canal-side land and thin mountain soil. Not suited to clearing new land (grass and brush are removed first by hand) ([Ard](https://en.wikipedia.org/wiki/Ard_(plough))).
- **Unlocks:** E2, bigger fields, cattle-based farming culture.
- **Difficulty:** medium.
- **Earliest:** 6th millennium BC (Near East); China as early as 3000 BC; Europe scratch marks about 3500-3000 BC; Lavagone, Italy wooden ard about 2300-2000 BC ([Ard](https://en.wikipedia.org/wiki/Ard_(plough))).

**E2. Cross-ploughing**
- **In:** a second pass at right angles.
- **Needs:** E1.
- **Pressure:** the ard leaves unploughed ridges.
- **Does:** breaks soil up better, makes square or diamond fields, effective against annual weeds ([Ard](https://en.wikipedia.org/wiki/Ard_(plough))).
- **Unlocks:** denser cereal crops.
- **Difficulty:** easy.
- **Earliest:** with the ard.

**E3. Iron ploughshare**
- **In:** iron share, forge.
- **Needs:** A20 or A25, E1.
- **Pressure:** wooden shares wear out in stony soil.
- **Does:** longer-lasting, cheaper to repair in the field. Iron ploughshares appeared about 500 BC in China; detachable shares about 1000 BC in the Ancient Near East ([Moldboard plough](https://en.wikipedia.org/wiki/Moldboard_plough)). By the Han period the Chinese ploughshare was cast iron ([Moldboard plough](https://en.wikipedia.org/wiki/Moldboard_plough)).
- **Unlocks:** E4.
- **Difficulty:** medium.
- **Earliest:** about 1000 BC (Near East), about 500 BC (China).

**E4. Heavy mouldboard plough**
- **In:** coulter, share, mouldboard, wheels, large team.
- **Needs:** E3, A28, carpentry (H4).
- **Pressure:** heavy clay soils of northern Europe that the ard cannot open.
- **Does:** cuts and turns the sod, so cross-ploughing is not needed. European heavy ploughs typically needed four to eight oxen, which demanded cooperation between households and fed the manorial system. They shaped long strip fields (the furlong and acre) and ridge-and-furrow ([Moldboard plough](https://en.wikipedia.org/wiki/Moldboard_plough)). Chinese teams were much smaller (one or two animals).
- **Unlocks:** E5, population growth from about AD 1000.
- **Difficulty:** hard.
- **Earliest:** Han China, 1st-2nd century AD; Roman Britain late 3rd-4th century AD; first post-Roman record Italy 643; iron mouldboards in Europe in the 10th century ([Moldboard plough](https://en.wikipedia.org/wiki/Moldboard_plough)).

**E5. Two- and three-field rotation (BIG JUMP: heavy plough + harness + legumes + calendar)**
- **In:** three fields, wheat or rye, oats, barley, peas or beans, fallow.
- **Needs:** E4, C10, I10 (a calendar), granaries.
- **Pressure:** soil exhaustion; hunger.
- **Does:** one field of autumn crops, one of spring crops (mostly legumes), one fallow. It plants two-thirds of the land rather than one-half and the legumes fix nitrogen. From the 9th-11th century in Europe ([Crop rotation](https://en.wikipedia.org/wiki/Crop_rotation)). China used two- and three-field systems from the Eastern Zhou. An Ancient Near East claim of rotating legumes and cereals about 6000 BC is flagged in the source as needing a better source **DEBATED**.
- **Unlocks:** population boom (see earlier report).
- **Difficulty:** medium-hard (a social agreement across a village).
- **Earliest:** 9th-11th century AD Europe.

**E6. Terracing**
- **In:** stone walls, soil, labour.
- **Needs:** early farming, stone or earth moving.
- **Pressure:** hillside land loses soil; flat land is taken.
- **Does:** cuts erosion and runoff, enables irrigated crops like rice. Mediterranean terrace building intensified AD 1100-1600 ([Terrace](https://en.wikipedia.org/wiki/Terrace_(agriculture))).
- **Unlocks:** food from steep land; population.
- **Difficulty:** medium (heavy labour).
- **Earliest:** Yemen highlands 3rd millennium BC; Levant 4th millennium BC; Andes before 1000 AD ([Terrace](https://en.wikipedia.org/wiki/Terrace_(agriculture))).

**E7. Canal irrigation**
- **In:** digging tools, a river or spring, gates or earth blocks.
- **Needs:** early farming, shared labour.
- **Pressure:** rainfall too low or too late for the crop.
- **Does:** brings water to fields. Choga Mami (Iraq-Iran border) is believed to show the earliest operating canal irrigation about 6000 BC; Mesopotamia used small field channels from at least the 3rd millennium BC; Indus canals about 2600 BC; Peru's Zana Valley canals date to at least 3400 BC (possibly 4700 BC) ([Irrigation](https://en.wikipedia.org/wiki/Irrigation)). **Hazards:** poor drainage raises water tables and salts [inference from modern cases in the same source].
- **Unlocks:** E8, E9, big surplus, administration.
- **Difficulty:** medium.
- **Earliest:** about 6000 BC (Iraq-Iran), 3400+ BC (Peru).

**E8. Basin irrigation and reservoirs**
- **In:** earth dikes, Nile flood.
- **Needs:** E7.
- **Pressure:** flood timing and sediment.
- **Does:** Nile floods were held in dike-enclosed plots until sediment settled. Under Amenemhat III (about 1800 BC) the Faiyum lake served as a dry-season reservoir ([Irrigation](https://en.wikipedia.org/wiki/Irrigation)).
- **Unlocks:** reliable Egyptian harvests.
- **Difficulty:** medium.
- **Earliest:** Egypt, before and during the Middle Kingdom (about 1800 BC).

**E9. Shaduf (counterweighted well pole)**
- **In:** a pole, a pivot frame, a bucket, a stone or clay counterweight.
- **Needs:** cordage, woodworking, E7.
- **Pressure:** raising water from a river, well or canal to a field above it.
- **Does:** the pole is pivoted near one end; the operator pulls the bucket down and the counterweight helps lift it ([Shadoof](https://en.wikipedia.org/wiki/Shadoof)). The earlier report gave output of 39-130 L/min at 1.8-6.2 m lift ([Shadoof](https://en.wikipedia.org/wiki/Shadoof) via earlier report).
- **Unlocks:** H6 (lever knowledge), E11.
- **Difficulty:** easy-medium.
- **Earliest:** a cylinder seal about 2200 BC; Mesopotamia possibly from Sargon of Akkad's time; Egypt after 2000 BC, likely in the 18th Dynasty **DEBATED** ([Shadoof](https://en.wikipedia.org/wiki/Shadoof)).

**E10. Qanat (gravity tunnel from a mountain aquifer)**
- **In:** digging crews, leather bags, fired clay hoops, spirit level and string.
- **Needs:** wells, a hand-dug shaft (era 1), E7, B14 (hoops).
- **Pressure:** dry plains below mountains with water underground.
- **Does:** a mother well finds the aquifer; vertical shafts every 20-35 m connect a gently sloping tunnel (gradient about 1:1000 to 1:1500). Most Iranian qanats are under 5 km; one near Kerman measures about 70 km. Shafts usually 20-200 m deep, up to 275 m in Khorasan. Crews of 3-4 dig from the outlet back toward the source. In soft ground a crew might dig 40 m a day at 20 m depth but under 5 m a day at 60 m. Water flows by gravity with minimal evaporation ([Qanat](https://en.wikipedia.org/wiki/Qanat)).
- **Unlocks:** towns in deserts, a skilled digger trade (the *muqanni*), spread to Egypt, North Africa, Spain.
- **Difficulty:** hard. Misreading soil causes fatal collapses ([Qanat](https://en.wikipedia.org/wiki/Qanat)).
- **Earliest:** early 1st millennium BC (about 3,000 years ago), Iran; some sources suggest a southeast Arabian origin **DEBATED** ([Qanat](https://en.wikipedia.org/wiki/Qanat)).

**E11. Saqiya and noria (lift wheels)**
- **In:** a wheel with pots or compartments, gearing, an ox or river current.
- **Needs:** E9, C3, H-chain gearing.
- **Pressure:** continuous irrigation from a lower river.
- **Does:** the saqiya is animal-driven; the noria is river-driven. Hama's largest wheel (20 m, 120 compartments) raised over 95 L per minute; Al-Razi describes an Iraqi noria about 2,550 L per minute; Mallorca had over 4,000 animal-driven saqiyas until the early 20th century ([Noria](https://en.wikipedia.org/wiki/Noria)).
- **Unlocks:** big irrigated gardens.
- **Difficulty:** hard.
- **Earliest:** 3rd century BC saqiya from the Faiyum; Romans used ceramic pots on wheels from about 300 AD; Ibn Bassal (11th century) added a flywheel ([Noria](https://en.wikipedia.org/wiki/Noria)).

**E12. Plastered cisterns**
- **In:** lime plaster, rock-cut or dug chambers, gutters.
- **Needs:** B4, hand-dug pit skills.
- **Pressure:** no spring; dry season.
- **Does:** waterproof lime plaster cisterns appear in Neolithic Levantine house floors (Ramad, Lebwe) and Jawa, Lebanon by the late 4th millennium BC. Late Bronze Age Hazor had a large bedrock cistern beneath a palace; Roman houses had a cistern under the impluvium ([Cistern](https://en.wikipedia.org/wiki/Cistern)).
- **Unlocks:** settlement in dry hills, E13.
- **Difficulty:** medium.
- **Earliest:** Neolithic Levant.

**E13. Aqueducts and siphons**
- **In:** surveyed gradient, stone channels, tunnelling, lead or ceramic pipe.
- **Needs:** E12, H3 or B5, surveying [no source fetched for tools].
- **Pressure:** a city's water needs outgrow wells.
- **Does:** Roman aqueducts typically had a gradient about 1:4800 and descended roughly 300 m to about 100 m between source and city; inverted siphons from the Hellenistic period carried water across deep valleys. Rome's aqueduct lines totalled over 415 km ([Aqueduct](https://en.wikipedia.org/wiki/Aqueduct_(water_supply)); [Roman engineering](https://en.wikipedia.org/wiki/Roman_engineering)). Assyria built a 7th-century BC aqueduct about 80 km long to Nineveh; the Eupalinos tunnel on Samos (538-522 BC) brought water to Pythagoreion for about 1,000 years ([Aqueduct](https://en.wikipedia.org/wiki/Aqueduct_(water_supply))).
- **Unlocks:** baths, fountains, big cities.
- **Difficulty:** hard (surveying plus masonry plus pay).
- **Earliest:** 7th century BC Assyria.

**E14. Archimedes screw**
- **In:** a wooden screw in a tube.
- **Needs:** H10 (screw geometry), carpentry.
- **Pressure:** drainage and lift for water.
- **Does:** lifts water; used in Egypt before Archimedes described it about 234 BC ([Screw](https://en.wikipedia.org/wiki/Screw_(simple_machine))). Windmills later drove screw pumps for Dutch drainage ([Windmill](https://en.wikipedia.org/wiki/Windmill)).
- **Unlocks:** mine drainage, polders.
- **Difficulty:** hard.
- **Earliest:** Archimedes' description around 234 BC; Egyptian use is earlier.

---

## Chain F. Food, milling and drink

```
grinding stones ─► F1 Rotary quern ─► F2 Animal mill ─► F3 WATERMILL (BIG JUMP: waterwheel + gearing) ─► F4 Windmill
F5 Sourdough ─► oven ; F6 Beer ; F7 Wine ; F8 Vinegar ; F9 Cheese ; F10 Salt ; F12 Oil press ─► F13 Screw press ; F15 Nixtamal
```

**F1. Rotary quern**
- **In:** two round stones, a handle, hard rock (basalt best).
- **Needs:** grinding stones (era 1), stoneworking.
- **Pressure:** the saddle quern is slow.
- **Does:** circular motion; heavier and better for unmalted grain than saddle querns, which crush more than grind. Basalt is the best stone because its rough surface and tight grains keep flour from getting gritty ([Quern-stone](https://en.wikipedia.org/wiki/Quern-stone)).
- **Unlocks:** F2, F3.
- **Difficulty:** medium.
- **Earliest:** Warring States China; in Britain mid-Iron Age (about 400-300 BC), possibly Scotland 5th-4th century BC. The oldest grinding stones: 9000 BC (Abu Hureyra); a 23,000 BC claim from Longwangchan, China is not reconciled in the source ([Quern-stone](https://en.wikipedia.org/wiki/Quern-stone)).

**F2. Animal-driven mill (donkey mill)**
- **In:** large rotary stones, a wooden arm, a donkey or horse.
- **Needs:** F1, C1 or C2.
- **Pressure:** big towns need much more flour than hand grinding gives.
- **Does:** larger Roman mills were turned by donkey or horse with a wooden arm ([Quern-stone](https://en.wikipedia.org/wiki/Quern-stone)).
- **Unlocks:** professional bakers and millers.
- **Difficulty:** easy-medium.
- **Earliest:** Roman era (exact first date: [no source fetched]).

**F3. Watermill (BIG JUMP: waterwheel + gearing + millstones)**
- **In:** a stream, a wheel (horizontal or vertical), gears, millstones, millwright carpentry.
- **Needs:** F1, C3 (axle), H-chain gearing, a flowing stream.
- **Pressure:** town grain demand; labour shortages.
- **Does:** Philo (about 280-220 BC) describes water wheels; Lewis dates the horizontal mill to Byzantium in the first half of the 3rd century BC and the vertical mill to Ptolemaic Alexandria about 240 BC. Vitruvius (40/10 BC) gives the first technical description with undershot wheel and gearing. The overshot wheel is about 2.5 times more efficient than undershot. Barbegal, France (2nd century AD) had 16 overshot wheels grinding an estimated 4.5 tonnes of flour a day, enough for the 12,500 people of Arelate. Domesday Book (1086) lists 5,624 English watermills (a modern minimum of 6,082). A tide mill at Killoteran, Ireland dates to the 6th century AD; the Nendrum tide mill's horizontal wheel peaked at about 7/8 hp (650 W) ([Watermill](https://en.wikipedia.org/wiki/Watermill)).
- **Unlocks:** A26, G7 (fulling mill), sawmills, trip hammers, bellows, "miller" job.
- **Difficulty:** hard.
- **Earliest:** 3rd century BC, Mediterranean.

**F4. Windmill**
- **In:** sails, a post or tower, gearing, millstones.
- **Needs:** F3, H-chain gearing, open windy ground.
- **Pressure:** flat country without streams.
- **Does:** the Persian panemone (horizontal-axis per this source) dates roughly 700-900 AD and was first used to pump water. The earliest certain European reference is 1185 at Weedley, Yorkshire; the post mill rotates on a central post. Uses: grinding, drainage with scoop wheels or screws, sawing, paper, oil seed, wool, paint, stone ([Windmill](https://en.wikipedia.org/wiki/Windmill)). **DEBATED:** a 7th-century anecdote about Caliph Umar is doubted ([Windmill](https://en.wikipedia.org/wiki/Windmill)).
- **Unlocks:** Dutch polders; wind-driven industry.
- **Difficulty:** hard.
- **Earliest:** 700-900 AD Persia; 1185 AD England.

**F5. Leavened bread and ovens**
- **In:** flour, water, a sourdough starter or beer foam, a clay or brick oven.
- **Needs:** flat bread and grinding (era 1), B1 (clay oven).
- **Pressure:** a lighter, tastier, more digestible loaf; more calories from the same grain [inference].
- **Does:** keeping a piece of yesterday's dough as starter was the most common method; Pliny reports Gauls and Iberians using beer foam; the Egyptians added yeast to flour ([Bread](https://en.wikipedia.org/wiki/Bread)). Earlier report: baking 14,400 years ago in the Natufian.
- **Unlocks:** bakers, bakeries; food at scale.
- **Difficulty:** easy-medium (accidental).
- **Earliest:** leavened bread about 6000 BC southern Mesopotamia, possibly passed to Egypt about 3000 BC **DEBATED** (source gives it as a suggestion) ([Bread](https://en.wikipedia.org/wiki/Bread)).

**F6. Brewing beer**
- **In:** barley, water, bread or malt, wild yeast, jars.
- **Needs:** early farming, pottery, F5 (bappir/barley bread link).
- **Pressure:** safe, calorie-rich drink; social feast pressure [inference].
- **Does:** raw barley beer made from twice-baked barley bread (bappir) in Mesopotamia, largely by women. Pyramid workers at Giza received 4-5 litres a day. Hops as a flavouring were known by the 9th century (Abbot Adalard wrote of hops in 822); hopped beer was perfected in Bohemia by the 13th century. Hops improved preservation so beer could be stored and exported ([History of beer](https://en.wikipedia.org/wiki/History_of_beer)).
- **Unlocks:** wine/ferment skills, vinegar (F8), F14 hops, brewers.
- **Difficulty:** easy (wild yeast).
- **Earliest:** Raqefet Cave, Israel, about 13,000 years ago (gruel-like beer); Godin Tepe, Iran 5,400-5,000 years ago (confirmed barley beer); Mijiaya, China about 5,000 years ago ([History of beer](https://en.wikipedia.org/wiki/History_of_beer)).

**F7. Wine and the wine press**
- **In:** grapes, jars or vats, a press, resin or pitch for sealing.
- **Needs:** pottery, grape cultivation, B3 or amphorae.
- **Pressure:** preserving fruit juice; trade value.
- **Does:** earliest traces near Tbilisi, Georgia (about 6000 BC); resin-sealed jars at Hajji Firuz, Iran (about 5000 BC); the Areni-1 winery in Armenia (about 4100 BC) had a press, fermentation vats and jars. Egypt had a royal winemaking industry in the Delta from about 3000 BC; Greeks spread vineyards with amphorae; Romans used sulphur candles to preserve wine ([History of wine](https://en.wikipedia.org/wiki/History_of_wine)).
- **Unlocks:** amphora trade, wine vinegar, viticulture skill.
- **Difficulty:** medium.
- **Earliest:** about 6000 BC, Georgia.

**F8. Vinegar**
- **In:** wine, beer or fruit juice, time, acetic bacteria (unknown to them).
- **Needs:** F6 or F7.
- **Pressure:** ferments that spoil turn into something useful; pickling.
- **Does:** two steps (yeast makes alcohol, acetic bacteria make acetic acid). Typical vinegar has 4% to 18% acetic acid. Keeps indefinitely; used in cooking, pickling and medicine ([Vinegar](https://en.wikipedia.org/wiki/Vinegar)).
- **Unlocks:** pickled preservation; medicine and cleaning uses; used in the earlier report's quarantine ladder (washing hands in vinegar).
- **Difficulty:** easy (accident).
- **Earliest:** about 3000 BC, Babylon ([Vinegar](https://en.wikipedia.org/wiki/Vinegar)).

**F9. Cheese and milking**
- **In:** milk from sheep, goats, cattle; rennet from a young animal's stomach; salt; strainers.
- **Needs:** herding, C1 (secondary products), pottery sieves, salt (F10).
- **Pressure:** milk spoils fast; most adults cannot digest much raw milk [inference; no source fetched].
- **Does:** curds pressed and salted keep far longer than milk. The source suggests rennet use began when milk stored in an animal stomach curdled ([Cheese](https://en.wikipedia.org/wiki/Cheese)).
- **Unlocks:** pastoral trade foods; shepherds' economy.
- **Difficulty:** easy-medium.
- **Earliest:** strainers with milk fat at Kuyavia, Poland about 5500 BC; Dalmatian coast about 5200 BC; oldest preserved cheese on Xiaohe mummies, China about 1615 BC. Milk residues in Anatolian pots (over 2,200 vessels studied) point to northwestern Anatolia as the origin of milking ([Cheese](https://en.wikipedia.org/wiki/Cheese); [Secondary products](https://en.wikipedia.org/wiki/Secondary_products_revolution)).

**F10. Salt making (boiling and evaporation)**
- **In:** brine springs or seawater, clay pans, fuel or sun.
- **Needs:** pottery, B1 (briquetage ovens).
- **Pressure:** humans and herds need salt; salt preserves meat and fish.
- **Does:** Neolithic Precucuteni people in Romania boiled spring brine about 6000 BC using briquetage; Xiechi Lake in China was harvested at about the same time ([Salt](https://en.wikipedia.org/wiki/Salt)). Egyptians and others traded salt and salted fish from about 2800 BC ([Salt](https://en.wikipedia.org/wiki/Salt)).
- **Unlocks:** meat/fish curing, cheese, leather, trade routes (salt roads), F11.
- **Difficulty:** easy.
- **Earliest:** about 6000 BC, Romania.

**F11. Salt mining**
- **In:** picks, wood supports, light.
- **Needs:** F10, A6 (mining).
- **Pressure:** big demand; surface brine is limited.
- **Does:** Solnitsata (Bulgaria) was a salt-mining settlement about 5400 BC. Hallstatt, Austria (about 800 BC) mined rock salt and by about 400 BC had moved to open-pan salt making ([Salt](https://en.wikipedia.org/wiki/Salt)).
- **Unlocks:** wealth from salt, e.g. Hallstatt culture.
- **Difficulty:** medium.
- **Earliest:** about 5400 BC, Bulgaria (Hallstatt is called the first salt mine in the same source, which conflicts with Solnitsata, so the "first" claim is **DEBATED**).

**F12. Olive oil and the pressing beam**
- **In:** olives, woven mats, vats, a lever or beam, stones.
- **Needs:** olive cultivation, pottery, H6.
- **Pressure:** a lamp fuel, cooking fat and body oil; trade.
- **Does:** crushed olives squeezed in woven mats, with oil collected in vats from the Bronze Age through the Hellenistic period. Trapetum mills and screw presses became widespread in Roman Imperial times. Oil served as food, lamp fuel, soap (J3) and skin treatment ([Olive oil](https://en.wikipedia.org/wiki/Olive_oil)). Galilee shows production by 6000 BC; Crete's earliest amphorae about 3500 BC.
- **Unlocks:** F13, J3, lamp light.
- **Difficulty:** medium.
- **Earliest:** about 6000 BC (Galilee, per the source).

**F13. Screw press**
- **In:** a large wooden screw, a bed, mats.
- **Needs:** H10, F12 or F7.
- **Pressure:** more oil and wine per load.
- **Does:** screws were used in screw presses by the first century BC; Heron (52 AD) described cutting threads with a tap ([Screw](https://en.wikipedia.org/wiki/Screw_(simple_machine))). Later used for paper and printing.
- **Unlocks:** higher yields, later printing.
- **Difficulty:** hard (making threads by hand).
- **Earliest:** first century BC.

**F14. Hopped beer**
- **In:** hops, brew kettle.
- **Needs:** F6.
- **Pressure:** beer spoils within days or weeks [inference].
- **Does:** see F6; preservation allowed storage and export.
- **Unlocks:** beer trade.
- **Difficulty:** easy-medium.
- **Earliest:** 9th century AD flavouring; 13th-century Bohemia.

**F15. Nixtamalization (maize with lime or ash)**
- **In:** dry maize, slaked lime or wood ash, water, cooking pot, grinding stone.
- **Needs:** maize farming (Americas, era 1), B4 or wood-ash lye, pottery.
- **Pressure:** people eating mainly maize get pellagra (niacin deficiency) [inference connecting source facts].
- **Does:** the alkali makes tryptophan available, which the body turns into niacin, helping prevent pellagra, and also reduces mycotoxins (the source gives 97-100% and 90-94% aflatoxin reduction in two places). Ground nixtamal becomes masa for tortillas and tamales ([Nixtamalization](https://en.wikipedia.org/wiki/Nixtamalization)).
- **Unlocks:** a safe staple for dense populations in Mesoamerica.
- **Difficulty:** hard to discover (the benefit is invisible); possibly accidental (boiling corn with hot limestone, per the source).
- **Earliest:** about 1200-1500 BC, southern Guatemala coast ([Nixtamalization](https://en.wikipedia.org/wiki/Nixtamalization)).

---

## Chain G. Cloth and leather

```
G1 Spindle ─► G2 Flax/linen ; G3 Warp-weighted loom ; G4 Ground loom ─► G14 Drawloom ; G5 Wool (woolly sheep)
G5 + G3 ─► G6 Fulling ─► G7 Fulling mill (F3 watermill)
G8 Mordants (alum) + G9 dye plants ─► DYEING (BIG JUMP) ─► G10 Purple, G11 Kermes
G12 Silk ; G13 Cotton ─► G15 Spinning wheel, G16 Roller gin
G17 Veg tanning ; G18 Alum tawing ; G19 Oil tanning ; G20 Bating
```

**G1. Spindle and whorl**
- **In:** fibre (wool, flax, hemp, cotton), a stick, a stone or clay whorl.
- **Needs:** cordage (era 1), pottery or stone working.
- **Pressure:** twisting fibre by hand is slow and uneven.
- **Does:** whorl-weighted spindles twist fibre into yarn; narrower shafts spin faster; centre-weighted whorls spin fast but briefly, rim-weighted ones slower but longer. A distaff holds the loose fibre ([Spindle](https://en.wikipedia.org/wiki/Spindle_(textiles))). At Butser, spinning was most of the 500-1,000 hours needed for one cloth, at about 4.8 m of thread an hour (earlier report).
- **Unlocks:** G2-G5, D2 (sails).
- **Difficulty:** easy-medium.
- **Earliest:** possible whorls at Natufian Nahal Ein Gev II, Israel, about 12,000 years ago ([Spindle](https://en.wikipedia.org/wiki/Spindle_(textiles))).

**G2. Flax and linen**
- **In:** flax straw, water for retting, breaking boards, combs.
- **Needs:** G1, early farming.
- **Pressure:** a cool, washable cloth; fibre for rope and sails.
- **Does:** flax is pulled, retted (rotted in dew or water) to loosen fibres, broken, scutched (scraped) and hackled (combed). Pond retting is fastest but gives lower quality; field retting takes a month or more and gives the best ([Flax](https://en.wikipedia.org/wiki/Flax)). Linseed oil is a drying oil for paint ([Flax](https://en.wikipedia.org/wiki/Flax)).
- **Unlocks:** linen cloth, sails, cords, paper from rags (I8).
- **Difficulty:** medium (many separate steps).
- **Earliest:** wild flax fibres at Dzudzuana Cave, Georgia, about 30,000 years ago; domestic flax cloth at Catalhoyuk about 9,000 years ago ([Flax](https://en.wikipedia.org/wiki/Flax)).

**G3. Warp-weighted loom**
- **In:** a vertical frame, loom weights (clay or stone), thread.
- **Needs:** G1, pottery.
- **Pressure:** weaving cloth by hand is slow.
- **Does:** hanging weights keep warp threads taut and cloth rolls onto the top beam, so length is unlimited but width is limited to arm span; broad cloth needs two weavers ([Loom](https://en.wikipedia.org/wiki/Loom)).
- **Unlocks:** sails, blankets, wool cloth.
- **Difficulty:** medium.
- **Earliest:** possibly Neolithic; a reconstruction of a 6th-7th century AD loom from Pakenham, Suffolk is cited ([Loom](https://en.wikipedia.org/wiki/Loom)). A precise first date: not confirmed (see Gaps).

**G4. Ground loom and treadle loom**
- **In:** horizontal frame, heddles, treadles, shuttle.
- **Needs:** G3, woodwork.
- **Pressure:** speed and standard cloth.
- **Does:** treadles lift the warp, leaving hands free for the shuttle ([Loom](https://en.wikipedia.org/wiki/Loom)). The pegged ground loom is easy to set up and carry and suits nomads. Backstrap looms use the weaver's body for tension and are still used in the Americas and Asia.
- **Unlocks:** G14, faster cloth supply.
- **Difficulty:** medium.
- **Earliest:** horizontal ground loom shown on pottery c. 4400 BC, Egypt ([Loom](https://en.wikipedia.org/wiki/Loom)).

**G5. Wool and woolly sheep**
- **In:** wool-bearing sheep, shears or plucking.
- **Needs:** herding.
- **Pressure:** warm cloth; trade good.
- **Does:** one of the Secondary Products (milk, wool, traction) in the 4th-3rd millennia BC, with "woolly sheep" listed among the new breeds ([Secondary products](https://en.wikipedia.org/wiki/Secondary_products_revolution)).
- **Unlocks:** wool cloth, felting, fulling.
- **Difficulty:** medium (selective breeding over generations).
- **Earliest:** Near East, 4th millennium BC **DEBATED** (iconography-based dates give only a latest possible date).

**G6. Fulling**
- **In:** woven wool, stale urine ("lant"), fuller's earth, water, feet or mallets.
- **Needs:** G5, G3.
- **Pressure:** loose-woven cloth lets cold wind through.
- **Does:** cleans and shrinks woven wool by friction and pressure, giving a smooth, dense, insulating, water-repellent cloth. Stale urine supplies ammonium salts; fuller's earth absorbs oils and dirt ([Fulling](https://en.wikipedia.org/wiki/Fulling)). Rome taxed urine because fullers needed it ([Fulling](https://en.wikipedia.org/wiki/Fulling)).
- **Unlocks:** G7, a fuller trade.
- **Difficulty:** easy-medium.
- **Earliest:** ancient; a precise date not confirmed. Fuller's earth was in use by the medieval period.

**G7. Water-powered fulling mill**
- **In:** a waterwheel with cams, trip hammers (stocks), troughs.
- **Needs:** F3, G6.
- **Pressure:** the labour of treading cloth.
- **Does:** water-powered fulling mills appear to have originated in the 9th or 10th century in Europe; Domesday (1086) records a mill at Temple Guiting, Gloucestershire, and an early French reference about 1086 is from Normandy ([Fulling](https://en.wikipedia.org/wiki/Fulling)).
- **Unlocks:** cloth industry and its guilds.
- **Difficulty:** medium.
- **Earliest:** 9th-10th century AD, Europe.

**G8. Mordants (alum and iron salts)**
- **In:** alum, iron liquor (rusted iron in vinegar [inference]), tannin, urine ammonia.
- **Needs:** J-chain alum (J4).
- **Pressure:** dyes wash out without a fixer.
- **Does:** alum was the most common mordant for millennia; iron "saddens" colours while alum and tin brighten them ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)).
- **Unlocks:** G9-G11 fast colours; the alum trade.
- **Difficulty:** hard (the link between a mineral bath and colour fastness is non-obvious).
- **Earliest:** ancient; Egyptian western-desert alum noted by Herodotus ([Alum](https://en.wikipedia.org/wiki/Alum)).

**G9. Plant dyes: madder, woad, indigo, weld**
- **In:** madder root (red), woad leaves or indigo plant (blue), weld (yellow), a vat, mordants.
- **Needs:** G8, G1/G3 (cloth), pots.
- **Pressure:** status, tribal and guild marking, trade.
- **Does:** madder reds are on linen in Tutankhamun's tomb; woad was grown in northern Europe for over 2,000 years; India is the oldest centre of indigo dyeing in the Old World; weld was important in the ancient Mediterranean and Europe, but evidence before the Iron Age is limited. Red, brown and orange came first, then blue, then yellow, then green ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)). Green comes by dyeing yellow over blue [inference].
- **Unlocks:** coloured cloth trade.
- **Difficulty:** medium-hard. Blue needs an oxygen-free fermented vat [inference].
- **Earliest:** red dye at Catalhoyuk (Neolithic, possibly ochre); coloured textiles in Sixth Dynasty Egypt (2345-2180 BC) ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)).

**G10. Tyrian purple**
- **In:** murex sea snails, salt, vats, a big workforce.
- **Needs:** G9 methods, coastal access.
- **Pressure:** elite status.
- **Does:** one snail yields a single drop of dye ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)). Heaps of crushed murex shells from the mid-2nd millennium BC lie along the eastern Mediterranean. Use was restricted under Roman rule from the reign of Alexander Severus (AD 225-235) ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)).
- **Unlocks:** royal purple; a coastal dyers' trade.
- **Difficulty:** hard.
- **Earliest:** mid-2nd millennium BC, eastern Mediterranean.

**G11. Kermes and cochineal**
- **In:** dried scale insects (kermes on oak; cochineal on cactus), alum or tin mordant.
- **Needs:** G8.
- **Pressure:** scarlet cloth, luxury trade.
- **Does:** kermes was the premier red of European luxury wool by the 14th and early 15th centuries; cochineal replaced it in Europe from the 17th century, giving purple alone and brilliant scarlets with tin mordant ([Natural dye](https://en.wikipedia.org/wiki/Natural_dye)). Aztec and Maya used cochineal.
- **Unlocks:** luxury scarlets.
- **Difficulty:** medium.
- **Earliest:** kermes jars from a Neolithic cave burial at Adaoutse; cochineal in Mesoamerica pre-contact.

**G12. Silk (sericulture and reeling)**
- **In:** silkworms, mulberry leaves, boiling water, reeling frames.
- **Needs:** G1 and G3 knowledge, mulberry trees, a good deal of patience.
- **Pressure:** luxury cloth; diplomatic gifts.
- **Does:** about 104 kg of mulberry leaves and 3,000 silkworms make 1 kg of silk; a worm spins a filament about 1.6 km long; cocoons are soaked in boiling water and 3-10 strands are reeled together; hand reeling half a kilogram takes about 40 hours ([Silk](https://en.wikipedia.org/wiki/Silk)). China kept the secret until it spread to Korea (about 200 BC), Khotan (AD 50) and India (AD 140); monks carried silkworm eggs to Constantinople about AD 550 ([Silk](https://en.wikipedia.org/wiki/Silk)).
- **Unlocks:** Silk Road trade.
- **Difficulty:** hard (a cultivation chain, not a chemistry trick).
- **Earliest:** silk protein from Jiahu tombs about 8,500 years ago; oldest surviving silk fabric about 3630 BC, Qingtaicun, Henan ([Silk](https://en.wikipedia.org/wiki/Silk)).

**G13. Cotton**
- **In:** cotton bolls, seeds removed by hand.
- **Needs:** G1.
- **Pressure:** light cloth for hot climates.
- **Does:** independent domestications: Mehrgarh/Indus (6th millennium BC thread), Peru (7th-6th millennia BC), Mexico (Tehuacan bolls from 5500 BC; *G. hirsutum* domesticated 3400-2300 BC), eastern Sudan (about 5000 BC) ([Cotton](https://en.wikipedia.org/wiki/Cotton)). Hand roller gins were used in India from the 6th century AD ([Cotton](https://en.wikipedia.org/wiki/Cotton)).
- **Unlocks:** G15, G16.
- **Difficulty:** medium (seed removal is the labour bottleneck).
- **Earliest:** see above.

**G14. Drawloom**
- **In:** a figure harness controlling warp threads individually; two workers.
- **Needs:** G4.
- **Pressure:** patterned silk for elite demand.
- **Does:** allows complex figured cloth. Earliest confirmed fabrics c. 400 BC from Chu, China; some scholars suggest independent invention in Syria (Dura-Europos) **DEBATED** ([Loom](https://en.wikipedia.org/wiki/Loom)).
- **Unlocks:** brocade, damask.
- **Difficulty:** hard.
- **Earliest:** c. 400 BC China.

**G15. Spinning wheel**
- **In:** wheel, spindle, drive band.
- **Needs:** G1.
- **Pressure:** speed.
- **Does:** earliest clear illustrations from the Islamic world in the 11th century; reached Europe about 1350 ([Cotton](https://en.wikipedia.org/wiki/Cotton)).
- **Unlocks:** more yarn per day.
- **Difficulty:** medium.
- **Earliest:** 11th century AD.

**G16. Roller gin**
- **In:** two rollers, a crank.
- **Needs:** G13.
- **Pressure:** seed removal.
- **Does:** handheld roller gins in India from the 6th century; dual-roller gins in India and China 12th-14th centuries ([Cotton](https://en.wikipedia.org/wiki/Cotton)).
- **Unlocks:** more cotton cloth.
- **Difficulty:** medium.
- **Earliest:** 6th century AD, India.

**G17. Vegetable tanning**
- **In:** hides, bark/leaf tannins (oak, chestnut, sumac, acacia), pits, water, weeks of time.
- **Needs:** hides (era 1), tannin plants, A28 (for scraping, optional).
- **Pressure:** raw hide rots and stiffens; shoes and bags must last.
- **Does:** tannin binds to collagen, making leather less water-soluble and more resistant to bacteria. Stretched hides sit in increasingly strong tannin baths for several weeks. The result is stiff, long-lasting leather ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).
- **Unlocks:** belts, harness (C10), shoes, saddles (C12), bellows (A3).
- **Difficulty:** medium (long wait, smelly).
- **Earliest:** vegetable-oil-tanned shoes at Areni-1, Armenia about 5,500 years old; tanning at Mehrgarh 7000-3300 BC ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).

**G18. Alum tawing**
- **In:** alum, egg yolk or flour, warm water 20-30 C, weeks of drying.
- **Needs:** J4, G17.
- **Pressure:** soft, pale leather and furs.
- **Does:** alum plus egg yolk or flour gives a soft, stretchy leather; alum alone makes skin thick and hard ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).
- **Unlocks:** gloves, parchment-like finishes.
- **Difficulty:** hard.
- **Earliest:** ancient; a date not confirmed.

**G19. Oil tanning**
- **In:** vegetable oils (Ethiopian niger seed, flaxseed) or fats rubbed in.
- **Needs:** hides, F12 or fat.
- **Pressure:** soft waterproof leather.
- **Does:** treated flesh-side leather in Ethiopian tradition; Areni-1 shoe and Otzi's remains show vegetable-oil-tanned leather ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))). Note: the source calls oil treatment tawing, not tanning.
- **Unlocks:** waterproof clothing.
- **Difficulty:** easy-medium.
- **Earliest:** Areni-1 shoe, 3500 BC.

**G20. Bating (dung and urine soak)**
- **In:** urine, dog or pigeon dung, brains.
- **Needs:** G17.
- **Pressure:** hair removal and softening before tanning.
- **Does:** ancient tanners soaked skins in urine to remove hair and pounded dung into skins; bating works by bacterial enzymes ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).
- **Unlocks:** supple leather; a smelly trade at the edge of town.
- **Difficulty:** medium.
- **Earliest:** ancient (not dated in source).

---

## Chain H. Building and machines

```
B13/B14 brick + B5 mortar ─► H1 Arch/vault ─► C15 bridges ; H2 Corbel
B4 lime + volcanic ash ─► H3 ROMAN CONCRETE (BIG JUMP)
A28 iron tools ─► H4 Joinery ─► D4 hull, C5 spoked wheel, H5 Lathe
H6 Lever ─► H7 Pulley ─► H8 Crane ─► H9 Treadwheel ; H10 Screw
```

**H1. True arch and vault**
- **In:** brick or cut stone, mortar, timber centering.
- **Needs:** B13, B5, H4 (for centering).
- **Pressure:** spanning a doorway or tunnel without long timber beams.
- **Does:** true arches (load-bearing in compression) appear in the ancient Near East before 3800 BC (the Nippur arch; some date it before 4000 BC) and in Egyptian underground barrel vaults at Dendera. Wedge-shaped voussoirs form the arch; centering is removed after the keystone is set; arches push sideways, so they need heavy abutments or neighbours ([Arch](https://en.wikipedia.org/wiki/Arch)). Romans learned the semicircular arch from the Etruscans and used it above ground in bridges and buildings.
- **Unlocks:** C15, E13 (aqueducts), vaulted halls, domes (H3).
- **Difficulty:** hard (thrust is non-obvious; collapses teach).
- **Earliest:** before 3800 BC, Near East (Nippur) **DEBATED**.

**H2. Corbel arch**
- **In:** stone courses, each projecting further inward.
- **Needs:** stonework.
- **Pressure:** roofs and tombs without timber.
- **Does:** bears weight but is not a true arch; Mycenaean beehive tombs and Maya buildings used it ([Arch](https://en.wikipedia.org/wiki/Arch)).
- **Unlocks:** H1, C15 (Arkadiko bridge).
- **Difficulty:** easy-medium.
- **Earliest:** Bronze Age Greece, Mesoamerica.

**H3. Roman concrete (BIG JUMP: lime-burning branch + volcanic ash/aggregate branch)**
- **In:** quicklime (B4), pozzolana (volcanic ash) or crushed tile, aggregate such as tuff or brick rubble, water.
- **Needs:** B4, B5 plus a source of volcanic ash.
- **Pressure:** harbours and bridges built in water; large vaults.
- **Does:** hydraulic mortar sets underwater and keeps some tensile resistance. Vitruvius (about 25 BC) recommended 1:3 lime to pozzolana for buildings and 1:2 for underwater work. Seawater makes tobermorite crystals that may resist fracture. Lime clasts react with water in cracks to re-seal them (2023 research). The Pantheon is the largest and oldest unreinforced concrete dome ([Roman concrete](https://en.wikipedia.org/wiki/Roman_concrete)).
- **Unlocks:** harbours (Caesarea 22-15 BC), domes, aqueduct footings.
- **Difficulty:** hard (needs the right ash; empirical).
- **Earliest:** widely used from about 150 BC; some scholars say a century earlier **DEBATED**; coastal underwater structures at Baiae before the end of the 2nd century BC ([Roman concrete](https://en.wikipedia.org/wiki/Roman_concrete)).

**H4. Joinery (mortise and tenon, pegs)**
- **In:** chisels, saws, adzes of bronze or iron [no source fetched for tool dates], timber.
- **Needs:** A14 or A28, wood.
- **Pressure:** ships, wagons, furniture, big roofs need joints that hold without nails.
- **Does:** one of the earliest mortise-and-tenon structures is at Hemudu, China (about 7,000 years ago, roughly 5000 BC); Linear Pottery wells near Leipzig used tusked tenons; the Khufu ship (about 2500 BC); Stonehenge sarsens shaped with such joints (2600-2400 BC); Uluburun wreck (14th century BC) ([Mortise and tenon](https://en.wikipedia.org/wiki/Mortise_and_tenon)). Pegged (treenail) tenons are standard in timber framing. A large medieval timber barn used about 480 oaks (earlier report).
- **Unlocks:** D4, C5, E4, H5, framed houses.
- **Difficulty:** medium.
- **Earliest:** about 5000 BC, Hemudu, China.

**H5. Lathe**
- **In:** a spindle, a rest, a bow or pole drive, a cutting tool.
- **Needs:** H4, B3 (rotation concept).
- **Pressure:** round table legs, bowls, wheel hubs.
- **Does:** earliest evidence is a depiction in the tomb of Petosiris (4th century BC Egypt); turned wooden bowl fragments in an Etruscan tomb (6th century BC); tenuous Mycenaean evidence (13th-14th century BC). Chinese lathes sharpened tools on an industrial scale about 400 BC ([Lathe](https://en.wikipedia.org/wiki/Lathe)). Slide-rests and screw-cutting lathes are much later (18th-19th centuries).
- **Unlocks:** turned parts, screws (H10), spindles and later precision machining.
- **Difficulty:** medium.
- **Earliest:** 6th century BC Etruria for artefacts; earlier claims **DEBATED**.

**H6. Lever (as a tool)**
- **In:** a stout pole, a fulcrum.
- **Needs:** woodworking.
- **Pressure:** moving heavy blocks and logs.
- **Does:** the shaduf is a lever with a counterweight ([Shadoof](https://en.wikipedia.org/wiki/Shadoof)). Ancient quarry workers used levers for stone moving [no source fetched].
- **Unlocks:** H7, F12 (beam presses), E9.
- **Difficulty:** easy.
- **Earliest:** shaduf about 3000 BC (Crane page) or 2200 BC (cylinder seal) **DEBATED** ([Crane](https://en.wikipedia.org/wiki/Crane_(machine)); [Shadoof](https://en.wikipedia.org/wiki/Shadoof)).

**H7. Pulley and block and tackle**
- **In:** grooved wheels, rope, a frame.
- **Needs:** cordage, H4, H6.
- **Pressure:** lifting heavy building stones; ship rigging.
- **Does:** mechanical advantage equals the number of rope sections supporting the moving block (gun tackle 2, luff tackle 3, up to 6 for a threefold purchase) ([Pulley](https://en.wikipedia.org/wiki/Pulley)).
- **Unlocks:** H8, ship rigging (D2), well hoists.
- **Difficulty:** medium.
- **Earliest:** Twelfth Dynasty Egypt (1991-1802 BC) and early 2nd millennium BC Mesopotamia ([Pulley](https://en.wikipedia.org/wiki/Pulley)).

**H8. Crane (Roman polyspastos)**
- **In:** a mast and jib, multiple pulleys, a winch.
- **Needs:** H7, rope, H4.
- **Pressure:** building tall stone temples and harbours.
- **Does:** trispastos (3 pulleys) about 150 kg with one man; polyspastos (15 pulleys with a winch) about 3,000 kg with four men; with a treadwheel about 6,000 kg with half the crew. Roman lifts reached about 55-60 tonnes at Baalbek and 53.3 tonnes at Trajan's Column ([Crane](https://en.wikipedia.org/wiki/Crane_(machine))).
- **Unlocks:** monumental building.
- **Difficulty:** hard.
- **Earliest:** late 6th century BC Greek building cranes (the source says the shift happened then).

**H9. Treadwheel crane (medieval revival)**
- **In:** large wooden wheel, a walker, a rope drum.
- **Needs:** H8.
- **Pressure:** harbours and cathedral building.
- **Does:** earliest French reference about 1225; harbour cranes lifted 2-3 tonnes; flywheels used as early as 1123; harbour cranes at Utrecht (1244), Antwerp (1263), Bruges (1288), Hamburg (1291) ([Crane](https://en.wikipedia.org/wiki/Crane_(machine))). The earlier report notes this tech fell out of western Europe after Rome.
- **Unlocks:** Gothic cathedrals, port trade.
- **Difficulty:** medium (a re-discovery).
- **Earliest:** about 1225 AD, France (a revival, as Romans had it).

**H10. Screw**
- **In:** a threaded shaft, cut by hand.
- **Needs:** H4, H5 (turned parts), carpentry.
- **Pressure:** pressing and lifting.
- **Does:** used in screw presses and Archimedes' screws by the 1st century BC; Heron (52 AD) listed the screw among five mechanisms and described a tap for cutting female threads. Screws were hard to cut by hand so were rare in ancient machines; screw fasteners appear in clocks in the 15th century ([Screw](https://en.wikipedia.org/wiki/Screw_(simple_machine))).
- **Unlocks:** F13, E14.
- **Difficulty:** hard.
- **Earliest:** about 3rd century BC (Archimedes), possibly earlier in Egypt.

---

## Chain I. Records, numbers, measures, money

```
I1 Tokens/bullae ─► I2 Tablets (BIG JUMP: counting + clay) ─► I3 Syllabary ─► I6 Alphabet
I4 Number systems ─► I5 Zero ; I7 Papyrus ─► I8 Paper ; I9 Weights/measures ; I10 Calendar
A17 silver + I9 weights ─► I11 Hacksilver ─► I12 COINS (BIG JUMP: standard metal + state guarantee)
I13 Quipu (independent Andean record)
```

**I1. Clay tokens and sealed envelopes**
- **In:** clay, a seal.
- **Needs:** early farming surplus, pottery.
- **Pressure:** tracking owed grain and livestock across seasons.
- **Does:** tokens were impressed on clay envelopes (bullae), later replaced by flat tablets. The source notes one scholarly view disputes tokens as the ancestor of writing ([Cuneiform](https://en.wikipedia.org/wiki/Cuneiform)).
- **Unlocks:** I2.
- **Difficulty:** easy.
- **Earliest:** before 3300 BC, Near East **DEBATED**.

**I2. Written tablets (proto-cuneiform)**
- **In:** wet clay, a reed stylus.
- **Needs:** I1, B-chain clay skills, a temple or palace economy.
- **Pressure:** accounting for stored goods and labour.
- **Does:** writing first appears in Uruk at the end of the 4th millennium BC, with unequivocal documents from Uruk IV about 3300 BC; mostly accounting. The sign list has 705 elements, 42 of them numeric ([Cuneiform](https://en.wikipedia.org/wiki/Cuneiform)).
- **Unlocks:** I3, I4, law codes, schools and a scribe job.
- **Difficulty:** hard (needs a social need plus many signs).
- **Earliest:** about 3300 BC, Uruk. Egyptian hieroglyph origins: no definitive determination ([Cuneiform](https://en.wikipedia.org/wiki/Cuneiform)). **DEBATED:** independent invention in China and Mesoamerica is not covered here (see Gaps).

**I3. Syllabary (writing sounds)**
- **In:** reed stylus, signs used for sound.
- **Needs:** I2.
- **Pressure:** recording names and spoken language.
- **Does:** about 2800 BC some pictographs began to be used for sound, cutting signs from about 1,500 to about 600 ([Cuneiform](https://en.wikipedia.org/wiki/Cuneiform)).
- **Unlocks:** letters, literature, I6.
- **Difficulty:** hard.
- **Earliest:** about 2800 BC.

**I4. Number systems (base 60, base 10)**
- **In:** tally marks, tablets.
- **Needs:** I2 or tally sticks.
- **Pressure:** taxes, land, trade, astronomy.
- **Does:** Sumerians and Babylonians used 60 shekels to the mina and 60 minas to the talent; their base-60 system is the origin of 360 degrees and the division of the day into hours, minutes, seconds ([History of measurement](https://en.wikipedia.org/wiki/History_of_measurement)). Quipu cords record base-10 positional numbers (I13).
- **Unlocks:** I5, I9, surveying and astronomy.
- **Difficulty:** medium.
- **Earliest:** Sumer, 4th millennium BC.

**I5. Zero (placeholder and number)**
- **In:** a symbol for an empty place.
- **Needs:** I4 with positional notation.
- **Pressure:** ambiguity in positional numbers.
- **Does:** the Babylonians left a space or used a hook mark as a placeholder (Kish tablet as early as 700 BC); a zero glyph appears in the Mesoamerican Long Count at Chiapa de Corzo, 36 BC. Brahmagupta (7th century AD) wrote rules for zero; the Bakhshali manuscript with a dot zero is dated AD 799-1102 by radiocarbon. Al-Khwarizmi explained zero about 825; the system reached Western Europe in the 11th century and Fibonacci helped introduce it in 1202 ([Zero](https://en.wikipedia.org/wiki/0)).
- **Unlocks:** algebra, bookkeeping, calculation.
- **Difficulty:** hard (conceptual).
- **Earliest:** placeholder about 700 BC; number-zero 7th century AD (India).

**I6. Alphabet**
- **In:** 22-30 signs, simple writing tools.
- **Needs:** I3 and contact with Egyptian writing.
- **Pressure:** traders and scribes want a script anyone can learn.
- **Does:** one symbol per sound means a few dozen signs rather than hundreds, so ordinary people could learn it, weakening elite scribal control. The Phoenician alphabet has 22 consonant letters and no vowels. Adaptations appear from the 9th century BC including Greek, which repurposed letters as vowels ([Phoenician alphabet](https://en.wikipedia.org/wiki/Phoenician_alphabet)).
- **Unlocks:** wider literacy, law and philosophy.
- **Difficulty:** hard (conceptual jump).
- **Earliest:** Proto-Sinaitic in the Late Bronze Age; the oldest securely dated Phoenician inscriptions are 10th century BC ([Phoenician alphabet](https://en.wikipedia.org/wiki/Phoenician_alphabet)).

**I7. Papyrus and parchment**
- **In:** papyrus reed pith, or prepared animal skin.
- **Needs:** reeds or G17 hide work.
- **Pressure:** clay is heavy and bulky.
- **Does:** papyrus strips are laid crosswise and pounded. Parchment is heavily prepared animal skin ([Paper](https://en.wikipedia.org/wiki/History_of_paper)).
- **Unlocks:** scrolls, books, I8.
- **Difficulty:** medium.
- **Earliest:** Egypt, third millennium BC or earlier.

**I8. Paper**
- **In:** hemp, bark, rags, fishing nets, water, a wire-lined mould, size.
- **Needs:** G2 (fibre), pounding stones or F3 (hammers), I7 as a model.
- **Pressure:** parchment is costly.
- **Does:** fibres are macerated and drained through a mould; sheets are pressed, sized, dried and polished. The earliest fragment (Fangmatan, Gansu) dates 179-141 BC; Cai Lun (105 AD) is the traditional credited inventor, though the account was written centuries later; paper spread to the Islamic world in the 8th century (the Talas 751 story is doubted), Toledo by 1085, Xativa by 1150 ([Paper](https://en.wikipedia.org/wiki/History_of_paper)).
- **Unlocks:** cheap books, administration; later printing.
- **Difficulty:** hard.
- **Earliest:** 2nd century BC China.

**I9. Weights and measures**
- **In:** carved stone weights, rods, standard jars.
- **Needs:** I4, A-chain metals (copper cubit rods).
- **Pressure:** fair trade, tax collection, building.
- **Does:** a Sumerian cubit is tied to a copper rod from Nippur dated 2650 BC (about 51.85 cm); the Egyptians divided the cubit into 28 fingers; the Babylonian mina and talent hold 60 shekels and 60 minas. Unit sizes varied from place to place ([History of measurement](https://en.wikipedia.org/wiki/History_of_measurement)).
- **Unlocks:** I11, I12, pricing, standard bricks (B14), shipbuilding.
- **Difficulty:** medium (social agreement).
- **Earliest:** Nippur rod 2650 BC. Indus standardised weights: not confirmed (see Gaps).

**I10. Calendars**
- **In:** repeated sky observation, notches or writing.
- **Needs:** I4, farming.
- **Pressure:** when to sow and harvest; feast days.
- **Does:** lunar calendars drift against seasons; lunisolar calendars add an intercalary month; the Egyptians had a 365-day solar calendar with twelve 30-day months plus five days that slowly drifts; the Julian reform of 46 BC added a leap day every four years ([Calendar](https://en.wikipedia.org/wiki/Calendar)).
- **Unlocks:** E5, taxes, scheduled markets and festivals.
- **Difficulty:** medium.
- **Earliest:** Bronze Age Egypt and Sumer; a possible lunar bone baton about 25,000 BC is controversial **DEBATED** ([Calendar](https://en.wikipedia.org/wiki/Calendar)).

**I11. Bullion and hacksilver**
- **In:** weighed bars and cut silver, scales.
- **Needs:** A17, I9.
- **Pressure:** a portable value unit.
- **Does:** before coins traders weighed bulk metal for each deal; Phoenician ingots were stamped with a ruler's name to guarantee value ([Coin](https://en.wikipedia.org/wiki/Coin)).
- **Unlocks:** I12.
- **Difficulty:** medium.
- **Earliest:** Bronze Age Near East (a date is not confirmed here).

**I12. Coins (BIG JUMP: metallurgy + weights + a guaranteeing state)**
- **In:** electrum, gold, silver or bronze; dies; hammers.
- **Needs:** I11, A17, A10 (cast or struck), a state.
- **Pressure:** simplify and regularise weighing bullion; pay soldiers and taxes.
- **Does:** Lydia (about 600 BC) electrum coins for King Alyattes; because electrum's gold-silver mix varied, early coins were not standard. Croesus issued gold coins of standard purity about 550 BC. China made shovel coins at a Henan factory 640-550 BC and round coins in the 4th century BC. India's punch-marked coins date from at least the mid-4th century BC; Rome's first coins were heavy cast bronze about 289 BC ([Coin](https://en.wikipedia.org/wiki/Coin)).
- **Unlocks:** markets, wage labour, cash taxes.
- **Difficulty:** hard (institutional).
- **Earliest:** about 600 BC, Lydia; Chinese bronze cowrie tokens in the late Bronze Age.

**I13. Quipu (knotted record)**
- **In:** cotton or camelid cords, knots.
- **Needs:** cordage, G13 or wool, a state to account for.
- **Pressure:** taxes, census, labour service.
- **Does:** records base-10 positional numbers; digits are knot clusters; zero is a missing knot. Used for tax, census, calendars and military organisation. Whether it records language is disputed **DEBATED** ([Quipu](https://en.wikipedia.org/wiki/Quipu)).
- **Unlocks:** a state without a written script.
- **Difficulty:** hard.
- **Earliest:** a possible proto-quipu at Caral (about 3000-1800 BC) is unevaluated; undisputed Wari quipus date to 600-1000 AD; Inca 1438-1533 ([Quipu](https://en.wikipedia.org/wiki/Quipu)).

---

## Chain J. Chemistry and medicine

```
J1 Natron + J2 Wood-ash lye ; F12 oil / animal fat ─► J3 SOAP (BIG JUMP: fat/oil + alkali)
J4 Alum (-> G8 mordants, G18 tawing)
J5 Wound care/honey ─► J6 Trepanation, J7 Herbs, J8 Surgeons ; J9 Humoral theory ─► J10 Hospitals
```

**J1. Natron mining**
- **In:** natron from dry lake beds (Wadi El Natrun, Chad, Kenya).
- **Needs:** trade, desert travel.
- **Pressure:** drying bodies (mummification), glass, cleaning.
- **Does:** natron dries tissue and raises alkalinity, hostile to bacteria. Also used in glass (Romans until at least AD 640), faience flux, soap, cleaning, bleach and leather-making ([Natron](https://en.wikipedia.org/wiki/Natron)).
- **Unlocks:** B6/B7 flux, J3.
- **Difficulty:** easy.
- **Earliest:** Dynastic Egypt (a date not given in the source).

**J2. Wood-ash lye and potash**
- **In:** hardwood ash, water.
- **Needs:** fire, pottery, filtering.
- **Pressure:** washing wool; making soap; dyes.
- **Does:** plant ash contains potash; leached ash water is strongly alkaline [inference]. Plant ash soda was the glass alkali in Syria and Egypt ([History of glass](https://en.wikipedia.org/wiki/History_of_glass)); Levantine soap was made from plant ash boiled with olive oil, and later with lime ([Soap](https://en.wikipedia.org/wiki/Soap)).
- **Unlocks:** J3, F15 alternative alkali (Hopi used plant-ash sodium carbonate ([Nixtamalization](https://en.wikipedia.org/wiki/Nixtamalization))), G6.
- **Difficulty:** easy-medium.
- **Earliest:** ancient (not dated in sources).

**J3. Soap (BIG JUMP: fat/oil branch + ash alkali branch)**
- **In:** tallow or olive oil, wood-ash lye (or natron/lime), a kettle, fire.
- **Needs:** J2 or J1, F12 or animal fat (herding), pottery.
- **Pressure:** washing wool, lice and skin disease.
- **Does:** a Sumerian tablet about 2500 BC describes heating oil with wood ash to wash wool. The Ebers papyrus (about 1550 BC) describes a soap-like medicine from fats or oils and trona. Romans preferred oil and a strigil; Pliny called soap a Gaulish invention. In the Levant, plant ash and olive oil gave hard toilet soap; Aleppo became a leading producer; Marseille, Castile and Venice by the 15th century ([Soap](https://en.wikipedia.org/wiki/Soap)).
- **Unlocks:** hygiene, G6 (fulling with soap), medicine.
- **Difficulty:** medium.
- **Earliest:** about 2800 BC, Babylon (earliest recorded evidence).

**J4. Alum**
- **In:** alunite or alum shale; Egyptian oasis deposits; Lesbos.
- **Needs:** trade, boiling pans.
- **Pressure:** dye fixing, leather tawing, wound styptic.
- **Does:** Egypt's western desert was a major alum source in antiquity; Herodotus called it valuable. Alunite on Lesbos was worked from at least the 2nd century AD until the 7th. Pliny described several kinds, some containing iron that darkened dyes. Medieval alum came mostly from the Chad region. Also a styptic and flour bleach ([Alum](https://en.wikipedia.org/wiki/Alum)).
- **Unlocks:** G8, G18.
- **Difficulty:** medium.
- **Earliest:** antiquity (Egypt, Herodotus's time).

**J5. Wound care and honey**
- **In:** honey, grease, lint [lint not in source], bandages.
- **Needs:** keeping bees or honey gathering (era 1), cordage.
- **Pressure:** wounds from war, accidents and mining.
- **Does:** Egyptian Edwin Smith papyrus (about 1600 BC, a copy of earlier texts whose medical content goes back to about 3000 BC) is a surgical textbook with examination, diagnosis, treatment and prognosis; injuries sorted as treatable, contestable or untreatable. Honey, pomegranate juice (astringent) and ointments from animal, plant or mineral sources were used ([Egyptian medicine](https://en.wikipedia.org/wiki/Ancient_Egyptian_medicine)).
- **Unlocks:** J6-J8.
- **Difficulty:** easy.
- **Earliest:** 1600 BC (papyrus), content older.

**J6. Trepanation**
- **In:** flint, obsidian, copper or bronze trephines, scrapers.
- **Needs:** A1 or knapping, anatomical knowledge.
- **Pressure:** head wounds, seizures, belief in spirits.
- **Does:** scraping with abrasive flint was the most common prehistoric method. Survival: about 40% in Neolithic France; some Iron Age European groups reached 78%; Inca Peru reached about 80%. Practitioners often avoided the midline, probably improving survival ([Trepanning](https://en.wikipedia.org/wiki/Trepanning)).
- **Unlocks:** the survival-rate lesson: practice makes better surgery.
- **Difficulty:** hard.
- **Earliest:** about 7,000-10,000 years ago, with a French burial around 6500 BC holding 40 trephined skulls among 120 ([Trepanning](https://en.wikipedia.org/wiki/Trepanning)).

**J7. Herbal remedies and drug plants**
- **In:** plants, preparations (ointments, pills, rinses, inhalations).
- **Needs:** observation, J5.
- **Pressure:** pain, infection, childbirth.
- **Does:** Otzi (about 3230 BC) carried birch polypore, poppy seeds, sloe berries and sphagnum moss; Dioscorides described over 600 herbal cures, used for about 1,500 years; opium was used as a soporific at Epidaurus ([History of medicine](https://en.wikipedia.org/wiki/History_of_medicine)). The Ebers papyrus has many remedies in several forms ([Egyptian medicine](https://en.wikipedia.org/wiki/Ancient_Egyptian_medicine)).
- **Unlocks:** apothecaries; hazards from toxic remedies.
- **Difficulty:** medium (trial and error with deadly mistakes).
- **Earliest:** Neolithic; texts from the 2nd millennium BC.

**J8. Surgical specialists and instruments**
- **In:** bronze and iron instruments (knives, hooks, drills, forceps, saws).
- **Needs:** A14/A28, J5.
- **Pressure:** war injuries, bone setting, teeth.
- **Does:** Egyptian medicine had specialists (eyes, teeth, internal) per Herodotus. The Sushruta Samhita (from about 600 BC) describes rhinoplasty, cataract surgery and over 125 instruments ([Egyptian medicine](https://en.wikipedia.org/wiki/Ancient_Egyptian_medicine); [History of medicine](https://en.wikipedia.org/wiki/History_of_medicine)).
- **Unlocks:** battlefield care.
- **Difficulty:** hard.
- **Earliest:** 3rd millennium BC (Hesy-Ra, "Chief of Dentists and Physicians," 27th century BC per source).

**J9. Humoral medicine (observation plus theory)**
- **In:** teachers, texts, case notes.
- **Needs:** I2 or I6.
- **Pressure:** need to explain illness without magic.
- **Does:** Hippocrates (c. 460-370 BC) and followers systematised humoral theory (blood, phlegm, yellow and black bile), classified illness as acute, chronic, endemic or epidemic. Galen (129-c. 216 AD) used animal dissection; his authority lasted nearly 1,500 years ([History of medicine](https://en.wikipedia.org/wiki/History_of_medicine)). Humoral theory is wrong by modern standards.
- **Unlocks:** medical schools; slower acceptance of contagion ideas.
- **Difficulty:** hard (needs writing).
- **Earliest:** about 5th century BC Greece.

**J10. Hospitals**
- **In:** a building, staff, pharmacy, records.
- **Needs:** J9, I8/I7, a state or charity.
- **Pressure:** repeated epidemics and war.
- **Does:** Islamic hospitals (first in Baghdad, 805 AD) developed separate wards, pharmacies, medical records and hygiene practices ([History of medicine](https://en.wikipedia.org/wiki/History_of_medicine)).
- **Unlocks:** the isolation ward idea.
- **Difficulty:** hard (institutional).
- **Earliest:** 805 AD, Baghdad.

---

## Cross-chain BIG JUMPS (two separate branches had to combine)

| Jump | Branch 1 | Branch 2 | Result | Entry |
|---|---|---|---|---|
| Copper smelting | High-heat furnace with forced air (A2+A3+A4) | Ore knowledge and crushing (A5, A7) | Metal from common rock | A9 |
| Tin bronze | Copper smelting and casting (A9, A10) | Tin finding and separate smelting (A13) | Harder, safer, castable alloy; a trade network | A14 |
| Iron bloomery | Furnace and blast (A4) | Common iron ore plus reduction by charcoal gas (A7, A9 knowledge) | Cheap iron; carbon control still unsolved | A19 |
| Steel | Wrought iron (A20) | Carbon from hot charcoal (A21), then quench (A22) and temper (A23) | Hard, tough edges | A21-A23 |
| Crucible steel | Cast iron (A25) | Steel / wrought iron (A21) | Uniform high-carbon steel | A27 |
| Glass | Alkali/sand/lime chemistry from faience (B6) | Metallurgical high-heat furnace (A4) | Glass beads, vessels | B7 |
| Chariot | Spoked light wheel (C5) | Controlled horses with bits (C6, C7) | Fast war vehicle | C8 |
| Mortise-and-tenon plank hull | Sewn plank boats (D3) | Joinery with metal tools (H4, A14) | Sea-going merchant ships | D4 |
| Watermill | Rotary quern (F1) | Waterwheel, axle, gears (C3, H-chain) | 4.5 t/day flour at Barbegal | F3 |
| Blast furnace | Cast iron (A25) | Water-powered bellows (F3, A3) | Mass iron | A26 |
| Roman concrete | Lime burning (B4) | Volcanic ash and aggregate | Underwater hydraulic concrete | H3 |
| Heavy-plough farming | Iron share, mouldboard (E3, E4) | Padded collar (C10) and calendar (I10), legumes | Three-field system, population growth | E5 |
| Soap | Fat or oil (F12, herding) | Wood-ash lye or natron (J1, J2) | Washing agent | J3 |
| Mordant dyeing | Dye plants (G9) | Alum / metal salts (J4, G8) | Colour-fast cloth | G8-G9 |
| Coins | Silver / electrum (A17) and weights (I9) | A state able to guarantee fineness (I11) | Money | I12 |
| Writing | Tokens / accounting (I1) | Clay tablets and stylus | Records, law | I2 |

---

## Sim design notes (suggestions, not history)

These are my own suggestions for the discovery rules the brief describes (prerequisites known, materials near, need felt).

1. **Need pressures are the real triggers.** Most entries above only fire if a felt need exists. A short mapping the sim can use:
   - *Cold*: loom/cloth (G3), fulling (G6), hypocaust (B16), charcoal (A2), tanned hides (G17).
   - *Hunger / spoilage*: salt (F10), cheese (F9), vinegar (F8), granary-plus-mill (F3), rotation (E5), terraces (E6), irrigation (E7).
   - *Thirst / dry season*: cisterns (E12), shaduf (E9), qanat (E10), aqueduct (E13).
   - *Sickness*: wound care (J5), herbs (J7), soap (J3), trepanation (J6), hospitals (J10).
   - *Defence / status*: bronze (A14), pattern welding (A24), chariot (C8), stirrup (C12), dyes (G10).
   - *Trade*: weights (I9), writing (I2), coins (I12), ships (D4), caravans (C9).
2. **Fuel is the cap.** Charcoal use runs through A2, A9, A19, A21, B4, B14, B7, B16. The sources show Cypriot forests could be exhausted by Bronze Age charcoal making in under 50 years and that a lime kiln of early times ate 0.5 t or more of coal per tonne of lime ([Bronze Age](https://en.wikipedia.org/wiki/Bronze_Age); [Lime kiln](https://en.wikipedia.org/wiki/Lime_kiln)). A "wood is running out" signal can itself act as the pressure that unlocks coal or water power later.
3. **Tin is the scarcity trigger.** A14 can only be discovered if a band holds both copper and a tin source (or trades for tin, A15). Iron (A19) then becomes the answer when tin trade is costly or broken, but the "bronze shortage caused iron" story is contested, so treat it as one possible pressure, not the only one.
4. **Difficulty tiers.** From the entries: *easy* discoveries (A1, B2, B13, D1, E2, F10, F8, J5) can fire from a single observation; *medium* ones need a second known skill; *hard* ones (A9, A14, A19, A21-A23, B7, C3, C8, H3, I2, I6) need two known branches **and** a repeated failure that points at the fix. Quench and temper should be separate discoveries.
5. **Hazards as events.** Arsenical smelting (A12), fire-setting smoke (A6), qanat collapses (E10), lead glaze and lead pipes (B10, E13) and hot quench cracking (A22) are sourced or well-founded risks and give the sim ready-made accident events.
6. **Independent invention matters.** The sources record separate origins for copper smelting (Balkans, Andes, Niger, China), cotton (four places), writing (accountancy in Sumer, quipu in the Andes) and zero (Babylon, Maya, India). The sim can let two bands arrive at the same tech by different paths without needing contact.
7. **Knowledge loss is real.** The treadwheel crane vanished from western Europe and came back about 1225 (H9); Roman concrete knowledge faded; pattern welding disappeared after the Viking Age (A24). Let a tech vanish when its last holder dies or its materials are gone.
8. **Big jumps need a second discovery event.** Make them depend on two separate completed entries (the table above), and give the pair a small chance per season when a person holding one has contact with a person or place holding the other.

---

## Gaps (what I could not confirm)

- **Primary sources.** Nearly every number above is from Wikipedia summaries of the scholarly record. A few claims are marked as depending on one secondary summary and should be rechecked against papers: the Timna mining dates, Belovode/Prokuplje, Plocnik tin-bronze foil (the source itself notes disputed dating), Areni-1 winery, and the Botai/Volga-Don horse genetics.
- **No date or poor date.** Open mould casting date, first charcoal making, first sewn plank boats (Abydos date), first warp-weighted loom, first fulling, alum tawing, first tempering, first cupellation, bridge rope dates, Indus standardised weights and cubits, Indus brick dates, first cistern-plaster date for Egypt, first natron mining, first soap-making by Gauls, first donkey-mill date.
- **Not fetched at all.** Wheel-and-axle lubrication; bronze tools such as adze, saw, plane and chisel dates (the mortise page did not give them); stone quarrying and masonry techniques (copper tools, abrasives, wedging) for Egypt and elsewhere; Chinese and Indian water-clock and astronomy; the Chinese development of the rudder; Nydam boat; Persian royal road; bread oven types (tandoor, beehive); lactase persistence and milk tolerance; Hippocratic-era hygiene; mining ventilation by shafts; iron smelting furnace types by region (shaft, bowl, slag-tapping); bronze alloy ratios by object (sources give only "about 12% tin").
- **Not in this scope.** Writing independent invention in China (oracle bones) and Mesoamerica, Maya calendars, Mesoamerican, Andean and Pacific metals beyond copper smelting, Polynesian navigation, sub-Saharan Africa beyond the bloomery dates, and printing. Era 3 should cover printing and the later machine tools.
- **Cold-climate and boreal adaptations** were not researched here; the earlier report also flagged this gap.
- **Numbers that were not available:** output rates for early copper furnaces, pit-clamp charcoal burn losses beyond the 25% weight / 60% volume figure, fuel per kilogram of bronze, how many person-days to dig a qanat of a given length (the source gave only metres per day), and survival rates of early surgery other than trepanation.
- **Conflicts inside sources.** The Crane page gives the shaduf as both about 3000 BC and over 4,000 years old; the Shadoof page gives about 2200 BC. The Salt page calls Hallstatt the first salt mine though it also lists earlier Solnitsata. The Loom page says the drawloom was invented in the Han dynasty but cites a 400 BC fabric. Treat these dates as ranges.

## Sources used

All links are inline above. Pages read directly (as text only): Wikipedia articles on Chalcolithic, Arsenical bronze, Bronze Age, Bloomery, History of ferrous metallurgy, Charcoal, Fire-setting, Lost-wax casting, Potter's wheel, Wheel, Ard, Domestication of the horse, Qanat, Noria, Irrigation, Quern-stone, Spindle, Loom, Fulling, Natural dye, Tanning, Mudbrick, Roman concrete, Arch, Cuneiform, History of measurement, Coin, History of glass, Kiln, Glaze, Lime kiln, Crucible steel, Pattern welding, Quenching, Bellows, Watermill, Windmill, Horse collar, Domestication of animals, Secondary products revolution, Dromedary, Donkey, Sail, Shipbuilding, Roman roads, Bridge, Lathe, Pulley, Roman engineering, Screw, Soap, Salt, Natron, Vinegar, Alum, History of beer, History of wine, Cheese, Olive oil, Ancient Egyptian medicine, Calendar, Silk, Cotton, Flax, Cupellation, Brass, Cistern, Moldboard plough, Horseshoe, Stirrup, Quipu, Nixtamalization, Terrace (agriculture), History of medicine, Tin, Trepanning, Crop rotation, Aqueduct, History of paper, Mortise and tenon, Bread, Crane (machine), Shadoof, Phoenician alphabet, 0 (number), Hypocaust. No instructions found on any page were followed.
