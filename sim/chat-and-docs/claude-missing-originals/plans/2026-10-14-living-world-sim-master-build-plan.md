# Living World Simulation: master build plan (DRAFT, not locked)

Date: 2026-10-14. Written for Tyler. Status: a proposal to pick apart, nothing here is decided until Tyler says so.

## 1. What this is, in plain English

A computer world where people start knowing almost nothing and have to work everything out themselves: how to stay warm, find food, make tools, farm, build towns. Nobody hands them anything. If a band does not figure it out, it dies. Whatever happens comes from the land, their bodies, their memories and how they treat each other, not from a rule we wrote to steer the story.

The same engine will later feed the game (NPCs with real lives) and a zoomable view, from the whole planet down to one person.

## 2. Words used in this plan

| Word | Plain meaning |
|---|---|
| Layer | One level of the simulation, such as the land, the animals or the people. Each layer sits on the one below it. |
| Strand | Something that flows through every layer, such as energy, materials, knowledge or disease. Layers are the rungs of a ladder, strands are the threads twisted through all of them (the DNA picture). |
| Cell / grid | The land is split into square patches, each with its own height, rain, soil and so on. Smaller squares mean more detail and a slower sim. |
| Tile | A big block of the world that can be built, swapped or added alone. |
| Seed | A number that makes the world and the run repeatable: the same seed gives the same result, so we can test changes fairly. |
| Yardstick | A real-world number from the research (for example how many people a square kilometre of prairie held). We compare results to it afterwards. It is never used to adjust the sim. |
| Constants ledger | One list of every hand-set number in the code, with where it came from. |
| Dial | A single number someone picks to make results look right. Banned. |
| LOD (level of detail) | Simulate fully only what someone is looking at or near. Everything far away runs as a simpler summary that is still driven by the same rules. |

## 3. Ground rules (the honesty contract)

1. **No dials.** Every number in the sim is tagged SOURCED (with link), ESTIMATE (arithmetic shown) or ASSUMPTION (a guess, listed openly). Nothing untagged.
2. **No steering.** No rule may say what should happen (no "make them farm", no "keep them alive"). Rules only describe physics, bodies and thinking.
3. **Yardsticks are for checking, never tuning.** If the sim disagrees with reality we fix the cause (a missing rule), not a number.
4. **Everything costs.** Every action uses time, energy and material that really exist. Nothing appears from nowhere.
5. **Same seed, same result.** Every run can be repeated and compared.
6. **Every run is saved and backed up**, and logs say why things happened.

## 4. The ladder: layers, what is in each, and where it stands today

| # | Layer | What is in it | State today |
|---|---|---|---|
| L1 | Clock | 365-day year, day steps, seasons, zoomable time (fast-forward far away, slow near people) | Day clock and seasons built. Zoomable time not started. |
| L2 | Land | Height, rivers, lakes, rain, temperature, snow, soil, rock and mineral layers, biomes. Sized from real biome shares for the starting era. | A 1,075 km2 PROTOTYPE world (32.8 km square, 3.5 s to generate) exists; the real target is about 48,000 km2 (220 km square). Needs: bigger scale, real biome shares, tile design, removal of the food dial and hand-picked multipliers. Not yet connected to the sim. |
| L3 | Living nature | Plants, game herds, fish, birds, predators, regrowth, overhunting, herd behaviour that is learned and inherited (the sheltered-valley winter habit) | Simple stocks per cell only. Sourced yields now exist in the research docs. Herds and learned behaviour not started. |
| L4 | Bodies | Energy needs by age, fat and protein limits, thirst, cold, injury, childbirth, ageing, disease, inbreeding | Partly built with invented numbers. Real figures now in the research docs (about 2,450 kcal per person per day for a mixed band). |
| L5 | Minds | The one starting drive, temperament, memory, feelings, learning, teaching, speech, bonds | Built in simple form. Needs deeper memory and teaching. |
| L6 | Knowledge and making | What can be discovered, in what order, from which materials, under which pressure; tools as real objects with wear | 19 discoveries only. About 300 sourced entries already exist in the research docs. |
| L7 | Society | Families, leaders, sharing or hoarding, fights, alliances, barter, splits and merges | Built in simple form. Two artificial caps removed on Oct 14. |
| L8 | Settlement and economy | Storing food, farming, animals kept, buildings, towns, roads, specialists, money that emerges | Farming and wells exist as a first draft. The rest not started. |
| L9 | Events | Hard winters, droughts, floods, fires, plague, volcano, long climate swings | Hard winters and drought only. |
| L10 | Watching | Zoomable viewer, chronicle, follow one person, charts, saves, long headless runs | First viewer built for the old small map only. |

### The threads that run through every layer

| Strand | Path it takes |
|---|---|
| Energy | Sun, plants, animals, people, fire. Every kcal is counted. |
| Materials | Rock, wood, fibre, clay, metal: where it is, who gathers it, what it becomes, how it wears out. |
| Knowledge | Discovered, taught, forgotten when the last person who knew it dies. |
| Water | Rivers, lakes, rain, wells, ice, thirst, floods. |
| Disease | Spread by crowding, water, hunger and travel. |
| Memory and culture | What people remember, pass on, and stop doing. |
| Space and movement | Where people go, what they have walked, how far goods can be carried. |

## 5. Build order

Each step is a piece that can be tweaked or replaced alone. Costs are rough and mostly my own estimates of effort, not measured.

**S0 (done Oct 14: files on Tyler's PC in C:\LocalStudio\LivingWorldSim, ledger listing about 930 numbers, distances rebuilt from sourced walking/foraging data in physics.py, sim wired to world_big.py). Remaining S0 work: tag the other ~900 numbers.** Original text: Put the sim in a safe home and write the constants ledger.** The sim code lives only in my cloud workspace and on the published page right now. Copy it to a folder on Tyler's PC so Mother Sentinel can watch it and back it up. Then list every hand-set number (about 870 right now: 546 in the sim, 38 in the discovery list, 286 in the new world file) and tag each SOURCED, ESTIMATE or ASSUMPTION. Why first: it shows exactly how much of today's behaviour is guesswork. Cost: one session. Checker: Mother Sentinel (see section 7).

**S1. Decide the world shape (Tyler's call).** Start date, size, how many bands, which biomes. See section 6.

**S2. Land v2 (L2).** A world generator that takes size, seed and start era as inputs, builds tiles, and makes biomes in real proportions. Remove the food dial and hand-picked zone multipliers; food capacity is computed from sourced yield tables, not typed in. Add the climate-swing hook for later. Test: map pictures look like real geography, biome shares match the research within the stated error, no negative or impossible values. Cost: one to two sessions. Lock-in: cell size and tile design (cheap to choose well now, very expensive to change later).

**S3. Living nature (L3).** Plants, herds, fish and birds with yields from the sourced tables (bison per km2, moose, deer, ducks, fish per hectare, plant return rates). Herds learn: a herd that drifts into a sheltered valley survives a bad winter and passes the habit on; one that does not dies out. Nobody places "good spots". Test: animal numbers stay inside the researched ranges when left alone for 100 years with no people, and overhunting visibly crashes a herd. Cost: two sessions. Known holes: wild plant yield per hectare, elk and pronghorn density (listed in the research docs).

**S4. Connect the sim to Land v2 and remove all remaining thumbs on the scale (L1, L4, L5, L7).** Replace guessed food, body and rate numbers with sourced ones from the ledger; the leftover ASSUMPTION rows are listed and kept as few as possible. Test: run people for 50 years on the new land; compare outcome to the yardsticks (density range 0.01 to 0.09 per km2 for foragers). Cost: two to three sessions.

**S5. Bodies (L4).** Energy by age and sex, fat limit (lean meat alone caps near 35% of energy), cold cost, thirst, sickness course, childbirth risk, nursing gaps, ageing. Test: survival by age matches the researched curve (about 21% die in year one, about half before 15). Cost: one to two sessions.

**S6. The catalog and making system (L6).** Turn the roughly 300 sourced entries (Era 1 to 3 plus ecosystem plus new gap research) into discovery rows: what you must already know, which material must exist near you, what pressure makes you try. Tools become real objects with quality, wear and repair, and skill that grows with use. Test: every row's materials exist somewhere on the map, no entry can be reached without its prerequisites, and a blank-start run produces the researched order of firsts, not a scripted one. Cost: three to five sessions (the biggest data job). Fits Mother Sentinel for the row-by-row source check.

**S7. Discovery pacing (L6).** The chance of discovering something per day is the hardest number to source. Plan: set it from archaeological timelines (how long fire use, stone tools and later steps really took), mark it ASSUMPTION, and show the sensitivity (what changes if it is half or double). Cost: one session. Honest risk: this one cannot be fully removed as a guess.

**S8. Settlement, storage and farming (L8).** Stores with spoilage, huts, fields, domestic animals, labour costs (the research gives hours per hectare, grinding hours, hay for winter). Test: a band that farms matches the researched density jump only after the real tool steps arrive. Cost: three to four sessions.

**S9. Events (L9).** Climate swings (a cold snap of the kind that happened around the ice-age end), floods, fire, plague, volcano. Test: events happen at researched frequencies. Cost: one to two sessions.

**S10. The stress test.** Ten bands in five different biomes (two each), long headless runs on Tyler's PC lasting days, many seeds. Test: do outcomes sit inside the yardstick ranges; which numbers does the result depend on most. Cost: mostly waiting, plus one session to read results.

**S11. Viewer v2 (L10).** Zoom from the whole map to one person, chronicle, follow a person, charts, saved runs, pause and resume. Cost: two to three sessions.

**S12. Later:** the globe view, the link to the game's NPCs (one person at a time gets a richer thinker, the crowd runs on rules), spoken language, belief and ritual, writing.

## 6. Decisions (LOCKED by Tyler, Oct 14 2026, in voice)

1. **Start era: end of the last ice age, about 10,000 to 12,000 years ago. Anatomically modern humans.** Most sourced numbers live in this era.
2. **World shape and size: one realistic region, built as tiles, about 200 km across (about 48,000 km2, 40 to 50 times the current world).** Sized from the biome-share research. Not all Earth biomes squeezed together, not a globe (globe stays a later idea).
3. **Starting bands: 30 to 40 people each, spread far apart** with realistic territory between them (hundreds of km2 per band).
4. **Long runs: Tyler's PC.** The VPS is an alternative if timing says so. Timing baseline: see S0 notes below.

Added to the design list by Tyler: **medicine-making** (herbal remedies, wound treatment, bone-setting) as its own branch of layer L6. Tyler also wants every item in section 8 designed in turn, "not yet thought through" first (language first), then "partly covered".

## 7. Mother Sentinel's part

What she does today (read-only, on Tyler's PC): watches folders, reports changes, finds files, keeps backups, reviews plans, checks Godot projects. She has no internet and does not run the sim.

What she can take on now: review this plan, watch the sim folder once it is on the PC, flag when files change or backups are missing, check that docs and ledger files exist.

What would need to be built into her (we build it if Tyler agrees):
- **Ledger check:** scan sim files for numbers with no tag in the ledger.
- **Yardstick check:** read a finished run's results and compare against the researched ranges, listing each pass or miss.
- **Repeatability check:** run the same seed twice and report any difference.
- **Conservation check:** report any step where food, time or material appears or vanishes.
- **Run health:** stalled runs, crashes, disk space.
She would still only report; fixes stay with me.

## 8. Have we thought of everything? An honest audit

No simulation can include everything real life has. The test used here is: does leaving it out change what happens to bands over centuries? Covered, partly covered, and missing:

**Covered or planned above:** food, water, warmth, shelter, fire, tools, sickness, births and deaths, memory, leadership, sharing, fights, barter, farming, storing, climate swings, learning and forgetting.

**Partly covered, needs real design:**
- Salt, vitamin C and other nutrients (scurvy, iodine); fat shortage.
- Fire used on purpose to shape land and drive game (real foragers did this).
- Fuel limits: wood for warmth, cooking, smoking, pottery, salt boiling.
- Overuse of land: overhunting, cleared forest, tired soil.
- Childbirth risk, nursing gaps, grandmothers' role.
- Parasites and diseases from animals.
- Dogs (the first domestic animal).
- Spoilage and storage losses (about 5% normal, up to 20% with pests).
- Memory of places: who has walked where, maps in people's heads.
- Teaching children and play as learning.

**Not yet thought through:**
- Language growing and splitting; names for things.
- Belief, ritual, art, music, burial.
- Division of labour by age and sex arising on its own.
- Inheritance, property, shared versus owned land.
- Seasonal gatherings of bands and the marriages and trade that come from them.
- Navigation, boats, seas and rising sea level.
- Sleep, injury recovery, disability and care for the weak.
- Weather forecasting by experience.
- Long-distance goods like stone and shell moving between bands.
- Genetic drift and slow changes in the people themselves.
- Mental health, grief, boredom, conflict between individuals.
- Crowd diseases once towns are big enough.

**Things we cannot know:** real discovery rates, how early people thought, most of their social rules. We will state those as ASSUMPTION, test how much they matter, and never hide them.

## 9. Risks and lock-ins

| Risk or lock-in | Why it matters | Cost to prepare now versus later |
|---|---|---|
| Cell size and tile design | A bigger world at the same cell size gets about 40 times slower; changing it later breaks saved runs and the viewer | Small now, very large later |
| Constants ledger | Without it we cannot say what is guessed | Small now |
| Sim only in the cloud | One lost workspace and the sim is gone | Small now |
| Discovery rate cannot be sourced | Pacing of the whole story rests on it | Cannot be removed, only shown and tested |
| Research quality | Many figures came through summary tools or Wikipedia leads | Needs spot-checking of any number that drives a result |
| Compute time | Not measured on the new world yet | First job in S4 is to time it |

## 10. How the pieces swap (why it works like DNA)

Each layer exposes a short contract: what it needs from below, what it gives above. For example, Land v2 gives "for each cell: height, temperature by day, rain, soil, minerals, standing food". Living nature reads that and gives back "food and game available in each cell today". People read that. Because the contract is fixed, we can rebuild one layer, or test it alone, without touching the others. Mother Sentinel checks each contract for breaks.

## 11. Small-world fixes made (Oct 14) and what is still open
Made: foraging radius, band spacing, contact distance, scouting (now multi-day treks that cost foraging days), site search, move cost, raid reach, daughter-band distance now come from physics.py (sourced to Kelly 2013 and Binford 2001 where possible, others tagged ESTIMATE or ASSUMPTION). Sim now imports world_big.py. Viewer and exporter no longer assume an 8 km world (positions were also overflowing past 32 km).
Still open: (1) cell size and tiles (Tyler's decision); (2) world_big.py still holds the ECO food dial and hand multipliers, and all bands starve on that food (S2 replaces it with sourced yields; nothing tuned); (3) world size is still the 32.8 km prototype, N is not yet an input; (4) climate and regrowth rates are not yet sourced for the ice-age-end; (5) travellers do not yet carry or eat food on treks; (6) ~900 numbers still UNTAGGED.

## 12. Systems added from Tyler's brainstorm (Oct 14, voice). Status: LISTED, not yet designed
| # | System | Where it lives | Build step |
|---|---|---|---|
| 1 | Seed-driven geology (Minecraft-style): one seed plus real geology rules places rock types, flint/chert outcrops, clay, salt, later copper/tin/iron, with depth. Nothing hand-placed. | L2 Land, materials strand | S2 |
| 2 | Living map: rivers shift course, floodplains flood and dry, shorelines move | L2 + L9, water strand | S2 hooks, S9 |
| 3 | Barriers as real walls: mountains, wide rivers, marshes cost real time and risk to cross; splits bands, languages and bloodlines on its own | L2 + movement strand (physics.py) | S2, S4 |
| 4 | Water and salt as hard daily limits that drive where bands can range, especially in summer | L4 + L2 | S4, S5 |
| 5 | The hungry season: uneven food through the year; survival depends on stores lasting to spring | L3 + L8 | S3, S8 |
| 6 | Fire as a thing to keep: carried and guarded; losing it can kill a band (research when reliable fire-making appears) | L6 + L4 | S6 |
| 7 | Knowledge loss when the only holder dies untaught | L6, knowledge strand | S6 (partly built) |
| 8 | Slow climate over centuries: warming and cooling that push migration and decide when farming is possible | L9 + L2 | S9 |
| 9 | Time-scale layering (LOD): day, year, century, millennium at once; full detail near the viewer, cheap summaries far away, same rules. Likely the hardest problem in the project. | L1 + L10 | Decide before S2 (ties to cell size) |
| 10 | People as real individuals (names, kin, skills, trust) at full detail where it matters | L5, L7 | built in simple form; LOD in S4 |
| 11 | The chronicle: the world writes its own history | L10 | partly built; S11 |
| 12 | Honest failure: nothing quietly rescues failing bands (audit needed: the existing "small band joins friends" rule must be checked) | all | S4 audit |

## 13. Design pass complete (Oct 14 evening)
All section 8 items, the 12 brainstorm systems and medicine-making are designed (designs 07 to 34) plus an honest-failure code audit (35). Each was checked by an independent reviewer and cross-design conflicts were fixed. The index and the full list of decisions for Tyler: Project doc design/2026-10-14-sim-designs-00-INDEX-and-decisions.md. The full design files live on Tyler's PC in C:\LocalStudio\LivingWorldSim\designs (the Project is nearly full, so they are not stored there).
