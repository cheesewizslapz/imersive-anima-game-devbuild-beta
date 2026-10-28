# Architecture and settlements: reference pass

Date: 2026-10-28. Status: research only. Nothing here is approved art. Tyler picks.

House look (from `docs/specs/rebuild/TARGET.md`): 75% bold, designed shapes with believable materials and real light; 25% manly, heroic anime appeal. Readable play wins. The world is an alien ancient woodland.

How to read this file:
- **Quote** = text copied from a page I opened today. I opened each page through a fetch tool that returns the page text. Quotes are short and exact as returned.
- **INFERRED** = my reasoning, not a source.
- **Opinion** = a taste call for Tyler to accept or reject.
- Image references are links only. Nothing was downloaded.
- References inform shape language only. We copy no layout, building, name or design one to one from any film or game. This applies to every row below.

---

## 1. Canon items covered

The canon names this pass must serve. Files are under `docs/review/full-game-design/`.

| Canon place | People | Canon files |
|---|---|---|
| Family homestead (SITE_OPEN_HOME, R01) | All seven origins (family fits the origin) | ch32, ch44, ch59, `data/opening_build_sites.csv`, `data/origins.csv` |
| Old Crown Ford (P01) | Human (mixed visitors) | ch28, ch46, ch11 |
| Lantern Depot (R02, Lantern Uplands) | Human / mixed | ch28, ch46, ch08 (MQ02, MQ06) |
| Confluence (R03) | All peoples | ch28, ch46, ch11 |
| Stillwater stilt town and hidden lake city (R04) | Fish-folk | ch28, ch46, ch47, `data/underwater_cities.csv` |
| Neravel stilt town and second lake city | Fish-folk | ch46, ch47 |
| Elven first-city, root streets, inhabited World Tree (R05) | Elf | ch11, ch16, ch28, ch46, `data/race_city_visual_review_queue.csv` (VISUAL_REVIEW_03) |
| Floating islands and tree feeders | Shared | ch11, ch27, `data/islands.csv` |
| Foreign Quarter and Sentinel cradle (R06) | Human / Ashkarath's foreign stone / Mother | ch11, ch16, ch28, ch46 |
| East Range gate and interior (R07) | Dwarf | ch28, ch46, ch52, ch53 (approved Erebor gate + Khazad-dum interior) |
| Dragonite ridge homes and valley refuges (R08) | Dragonite | ch50, ch51 (approved Valyrian/Dragonstone), ch52 |
| Fire-country hold (R09, tepui) | Orc | ch11, ch28, ch46, VISUAL_REVIEW_06 |
| Asgard, City of Gods (R10) | Asgardian | ch28, ch46, VISUAL_REVIEW_07 |
| Joint work camp (P09) | Coalition | ch28, ch46 |
| Ruins (gateway-era sites, wartime ruins) | Former mixed civilisations | ch05 (R06 "wartime ruins"), ch16 |

Canon rules that apply to every settlement (ch46, ch28):
- The old small circular layouts are rejected. Each settlement has its own street and district shape.
- "A named service building is only one part of its surrounding neighbourhood." (ch46)
- Ordinary life must show: homes, laundry, kitchens, deliveries, workshops (ch46 Asgard section; ch47 domestic details).
- Each region has "a recognizable material, silhouette and light family" (ch11).
- Public lifts, stairs and supplied descents serve every class and race. No personal flight is ever required (ch46, ch47, ch50).

---

## 2. Per-place references

### 2.1 Family homestead (start of the game)

**Should read as:** a lived-in woodland family farm. Warm, safe, a little worn. The player wants to leave it, but loves it. Canon: "The house has household repairs, used furniture, drying plants and familiar possessions. It should feel occupied, without implying a mandatory farming or maintenance simulation." (ch32) ch32 rules out a farming **simulation**, not a farm. Tyler's provisional pick: fields and animals are living set dressing (`OPEN-QUESTIONS.md` item 42; Velluun, Ruvashi and Tharuun in `studio/DECISION-LOG.md`).

**One house for every origin (recommended; PROPOSAL pending Tyler):** `data/origins.csv` starts all seven origins at the same woodland homestead, and ch32 says "Family presentation must fit the chosen origin." So build one shared woodland house from the same Teral building pieces (`data/items.csv` `BUILD_01_*`) that players snap together for their own homes anywhere on the map (`studio/DECISION-LOG.md`, 2026-10-28, topic B). The origin shows through family props: an heirloom shelf, the keepsake (letter, small tool, family token), clothes on the pegs, a few people-specific fittings. Doors and furniture must fit 1.26 m to 2.31 m bodies (canon rig heights ±10%).

**References:**
- Cruck frame (real vernacular timber). Wikipedia, [Cruck](https://en.wikipedia.org/wiki/Cruck). Quote: a cruck is "a curved timber, one of a pair, which supports the roof of a building." The members are "long, generally naturally curved, timber members that lean inwards and form the ridge of the roof." Look at: the photos of A-shaped cruck ends on old English cottages and barns.
- Hobbiton set (Weta / Jackson). Wikipedia, [Hobbiton Movie Set](https://en.wikipedia.org/wiki/Hobbiton_Movie_Set). Quote: Jackson credited "establishing hedges and little gardens a year before filming" with making the site feel lived in. Look at: hedges, worn paths and garden clutter, not the round doors.
- Hobbiton scale trick. Same page. Quote: the holes were built to one of three scales. Lesson: scale can be cheated to make a place feel cosy or grand.

**Shape, material, colour notes:**
- INFERRED: a heavy curved-timber frame suits "bold shapes". The big curved members read from the game camera and look grown, which fits a woodland world.
- INFERRED: oversize the structural members (posts, beams, roof ridge) about 1.3 to 1.5 times real size. This gives the "heroic" chunky read without looking like a toy. Must be checked against door and camera metrics before it is locked.
- Materials: canon first timber is **Thaelun** and basic stone is **Veyrite** (ch33). Use them as the in-world names.
- Colour: warm wood, moss on the roof, cloth at windows. Woodland light falls through canopy (forest v02 target).
- Gate and family bench are required props (`opening_build_sites.csv`).

**Avoid:** round hobbit doors, turf-buried homes (too close to a famous design). A cute storybook cottage with candy colours. A mandatory farming or maintenance system (ch32); fields and animals stay living scenery unless a quest uses them (see Q1).

### 2.2 Old Crown Ford (first town)

**Should read as:** a roadside ford town. Canon: "Warm practical timber, patched stone and shared covered space. The town is not a restored human capital." (ch28) Branch streets follow the ford and dry ground; giant trees stand between uneven plots (ch46).

**References:**
- Cruck and timber framing (above) for houses and the inn.
- Edoras set (Weta / Jackson). Wikipedia, [Edoras](https://en.wikipedia.org/wiki/Edoras). Quote: "A fully realised set for Edoras was built on Mount Sunday." Look at: production stills of the hill town. Lesson: one strong hall on rising ground anchors the whole town silhouette. For us, Dena Marrs' inn or Elda's civic room could be the tall anchor (INFERRED).
- Same page. Quote: the Golden Hall interiors "were located on soundstages in other parts of New Zealand." Lesson for a solo dev (INFERRED): it is normal to build exterior and interior as separate spaces and join them at the door.

**Shape, material, colour notes:**
- Covered stalls, patched stone footings under timber, cloth awnings. Big eaves give strong roof shadows.
- INFERRED: "manly heroic" here means heavy, honest timber and stone, iron straps, practical forge smoke. Not soft pastel lanes.
- Giant local trees frame the arrival (`opening_build_sites.csv`, SITE_OPEN_TOWN).

**Avoid:** a grand castle or royal walls (canon: not a human capital). Copying the Rohan horse-head gables or Golden Hall.

### 2.3 Lantern Depot (Lantern Uplands)

**Should read as:** a working road stop that grew in stages. Canon: "A practical route stop grown in stages. Lower refuge passages stay distinct from the occupied surface yard." (ch46) The old private extraction history must stay readable next to public work (ch28). Story: MQ02 "The Road Without Lanterns", MQ06 "The Last Lantern" (ch08).

**References:**
- Caravanserai (real roadside inn type). Wikipedia, [Caravanserai](https://en.wikipedia.org/wiki/Caravanserai). Quote: "Inside, a central courtyard was surrounded by an array of rooms on one or more levels." And: "In the countryside, they were typically built at intervals equivalent to a day's journey along important roads." Look at: photos of courtyard caravanserais in Iran and Turkey.

**Shape, material, colour notes:**
- INFERRED: a walled yard with one strong gate suits a supply yard and rescue dispatch. Lanterns on tall posts give the place its name and a night silhouette.
- INFERRED: show two building ages. Older, cruder extraction-era stone at the lower-hall entrance. Newer, cleaner public timber in the waystation.
- Upland materials: quarry stone (Lantern Quarry is named in ch08).

**Avoid:** a perfect square courtyard copied from one real building. Canon wants a "long depot road with separate refuge and work yards", not one single box.

### 2.4 Confluence (regional city)

**Should read as:** a busy regional city of all peoples. Canon: "Four uneven city quarters around working roads and water" (ch46). "Confluence mixes goods and construction from several peoples without becoming seven disconnected theme parks." (ch11)

**References:**
- Valdrakken (Blizzard, WoW). [Dragonflight city preview](https://news.blizzard.com/en-us/article/23837375/dragonflight-city-preview-valdrakken). Already cited by canon ch46. Quote: "Each of the dragonflights has their own areas to explore within Valdrakken." And the Crafter's Consortium is "A bustling hub of commerce within the city". Look at: the district screenshots in the article. Lesson: cultural areas inside one city, joined by shared trade spaces.
- Ponte Vecchio (real inhabited bridge). Wikipedia, [Ponte Vecchio](https://en.wikipedia.org/wiki/Ponte_Vecchio). Quote: "The back shops (retrobotteghe) that may be seen from upriver were added in the seventeenth century." Look at: photos of the shops hanging over the Arno. Lesson for the working waterfront: buildings added over time, hanging over water.
- Navigation lesson (Blizzard). ArchDaily, [Philip Klevestav interview](https://www.archdaily.com/938441/blizzard-entertainments-philip-klevestav-on-designing-built-environments-in-video-games). Quote: "you need to be able to navigate the spaces and recognize exactly where you are at any time." Note: he speaks about Overwatch maps, not WoW. The rule still fits a hub city.

**Shape, material, colour notes:**
- INFERRED: one shared base kit (human timber and stone) for the whole city. Each people adds a few signature parts, not a whole new kit: dwarven geometric stone door frames, elven carved curves, Fish-folk wet-deck stilts by the water, orc basalt and cloth. That keeps "mixed, not theme parks".
- Five landmarks so the player always knows where they are: Guild, civic hall, market, waterfront, arrival stable (ch28 list).

**Avoid:** seven separate "race districts" with hard borders. Copying Valdrakken's dragon-themed forms.

### 2.5 Stillwater and Neravel (Fish-folk stilt towns over hidden lake cities)

**Should read as:** an ordinary stilt town on the surface; a vast, warm, lived-in city below. Canon: "homes on tall supports, drying racks, covered work decks, boats and busy cargo hoists suggest an ordinary local town." (ch47) Below: "layered galleries, distant homes, gardens, moving cargo and light fading through the lake." (ch47) Materials: "layered older stone, wet organic surfaces and enclosure light; dry rooms contain real furniture and storage." (ch11)

**References:**
- Stilt houses (real). Wikipedia, [Stilt house](https://en.wikipedia.org/wiki/Stilt_house). Quote: "They are primarily built to protect against flooding and to keep out vermin on the ground." Traditional examples use "perishable materials like wood, bamboo, plant fiber, and leaves." Look at: photos of stilt villages over water in Southeast Asia.
- Gungan city (Star Wars). Already cited and approved in canon ch46. Not re-opened today. Canon lesson: water-excluding living enclosures.

**Shape, material, colour notes:**
- Surface: tall timber legs, cross bracing, rope hoists, drying racks. INFERRED: make the legs thick and few, not thin and many. Fewer, bolder supports read better and cost fewer draw calls.
- Below: stone and organic enclosure shells, glowing water light. Clusters at different depths with strong landmarks (ch47).
- Domestic details from canon: dry-goods containers, sleeping alcoves, wet and dry seating, household address marks.

**Avoid:** copying the Gungan bubble domes. A single big bubble (canon: "a vast inhabited network, not a single bubble", `underwater_cities.csv`). Showing the hidden city's name or extent before the reveal event (ch47).

### 2.6 Elven first-city, root streets and the inhabited World Tree

**Should read as:** an old stone city that the World Tree grew through. Canon: "Old stone predates roots." (ch28) "Over decades the tree grows through it; older streets remain below later inhabited branches." (ch16) Tyler accepted "flowing carved stone, living wood, hanging gardens and soft Anima light" (VISUAL_REVIEW_03).

**References:**
- Ta Prohm (real temple with trees growing through it). Wikipedia, [Ta Prohm](https://en.wikipedia.org/wiki/Ta_Prohm). Quote: the trees are "perhaps the most distinctive feature of Ta Prohm". Glaize described "their endless roots coiling more like reptiles than plants." Look at: photos of silk-cotton and strangler fig roots over the stone galleries. This is the clearest real image of "roots over older stone streets".
- Living root bridges (real, Meghalaya). Wikipedia, [Living root bridge](https://en.wikipedia.org/wiki/Living_root_bridge). Quote: "The young roots are sometimes tied or twisted together." The longest is "over 50 metres (160 ft) in length." And "the roots in the bridge can naturally grow thick and strengthen." Look at: the double-decker bridge photos. Use for root streets and branch walkways that look grown, not built.
- Rivendell / Alan Lee (Weta). [Book Reporter interview](https://www.bookreporter.com/authors/alan-lee/news/interview-121605). Quote: "I was quite excited by neo-gothic and Arts and Crafts architecture." And he says beyond the historical starting point "it is all made up." Note: a fan page cites *The Art of The Fellowship of the Ring* calling Rivendell Art Nouveau mixed with Celtic design. I did not open that book, so treat that as unverified.

**Shape, material, colour notes:**
- Two layers that must never blur: old ground stone (worn, square-ish, older) and later living wood (flowing, carved, root-grown). ch11: "keep hard geometric rims out of the organic canopy language."
- Anima travels "in branching veins rather than straight neon wires" (ch11).
- Public lift terminals join actual inhabited levels (ch46).

**Avoid:** copying Rivendell's open pavilions or Lothlorien's flets. Treehouses nailed onto a normal tree. Neon wire lines.

### 2.7 Floating islands and World Tree feeders

**Should read as:** heavy rock masses held up by Anima, fed by giant roots. Canon: "Anima-rich mineral structures acquire a stable buoyant relationship to the world's field." (ch27) Feeders are "curved, forked, ordinary-and-Anima root feeders"; "None is a straight cable" (ch27). Waterfalls "have visible origin, fall, impact spray, receiving pool and downstream intent" (ch11). Island names and uses are in `data/islands.csv` (for example Raincatch Orchard, Copper Thunder).

**References:**
- Zhangjiajie (real stone pillars that inspired Avatar's floating mountains). Wikipedia, [Zhangjiajie National Forest Park](https://en.wikipedia.org/wiki/Zhangjiajie_National_Forest_Park). Quote: "The most notable geographic features of the park are the pillar-like formations that are seen throughout the park." The film makers drew on mountains "mainly from Guilin, Huangshan, and Zhangjiajie in Hunan province." The tallest named column is "the 1,080-metre (3,540 ft) Southern Sky Column." Look at: misty pillar photos, with trees clinging to the tops and sides.
- Living root bridge (above) for feeder roots that wrap and grip the island rock.

**Shape, material, colour notes:**
- Island undersides: tall, broken, vertical rock like the pillars, not smooth cones. Trees and moss grow from real ledges (ch11 "flora grows from plausible attachment points").
- Island buildings follow each island's job (orchard terraces, survey camp). INFERRED: reuse the culture kit of whoever works there.

**Avoid:** copying Pandora's Hallelujah Mountains with hanging vines exactly as in the film. Smooth upside-down cone islands. Glow used instead of form (ch11).

### 2.8 Foreign Quarter and Sentinel cradle (R06)

**Should read as:** human homes with impossible alien stone grown through them. Canon: "The Foreign Quarter fuses impossible tall foreign forms through domestic human foundations." (ch11) History: "At the human trading city, Ashkarath rebuilds part of his dead capital through inhabited streets." "foreign stone remains after the rift closes." (ch16) The cradle is a "Multi-level void-glass interior" (ch28), "a working lair, not a miniature surface town" (ch46).

**References:**
- Ta Prohm (above) as a layering lesson only: one thing growing through another.
- No outside reference was gathered for Ashkarath's foreign stone. It belongs to his dead world, and canon gives only "shattered towers". Gap, see Q5.
- Mother Sentinel keeps the user's established identity and asset references (ch11). No new references proposed.

**Avoid:** a generic demon "spiky black castle". Redesigning Mother as a generic golem (ch11).

### 2.9 East Range dwarven gate and interior (approved direction)

**Should read as:** canon ch53, approved by Tyler on 2026-10-17: Erebor gate and statues; Khazad-dum inhabited interior. ch11: "Dwarven spaces show loads, joints, vents and work routes".

**References (adds to ch53, does not replace it):**
- Weta FX, [Our work on The Rings of Power](https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power). Quote: "Then team created the dwarf kingdom of Khazad-dûm as a thriving community deep under the Misty Mountains." The team used "an ingenius modular system for adding dwellings and architectural features" [sic]. And: "This enormous volume was designed full of cascading waterfall simulations". Lesson: even a film-scale cave city was built from modular dwellings. This supports our kit plan below.
- Petra (real rock-cut facades). Wikipedia, [Petra](https://en.wikipedia.org/wiki/Petra). Quote: Petra is known for "rock-cut architecture and water conduit systems". Al-Khazneh is "hewn into the sandstone cliff". Look at: the Treasury facade and the Siq approach. Use for a carved front with a narrow approach.

**Shape, material, colour notes:** precise angular carving, geometric inlay, controlled metal and crystal highlights (ch53). INFERRED: this kit is the "square, engineered" end of the house style.

**Avoid:** Tolkien gods, mithril, dynasties or a Balrog (ch53). Copying Erebor's statue poses.

### 2.10 Dragonite ridge homes and valley refuges (approved direction)

**Should read as:** canon ch51: "monumental dark native stone, sculptural towers and large openings joined to the rock". **Settled:** dark native stone for Dragonite homes. ch51 is the newest Tyler-approved reference; the ch11 line 39 "weathered pale stone" wording is cleanup (see Q4).

**References (adds to ch51):**
- Cliff Palace, Mesa Verde (real homes in a cliff alcove). Wikipedia, [Cliff Palace](https://en.wikipedia.org/wiki/Cliff_Palace). Quote: the granaries are "in the upper level of the alcove", and one tower "almost reaches the ceiling of the cave." Built mainly from "sandstone, mortar, and wooden beams." Look at: the alcove photos. Use for upper ridge households tucked under rock overhangs.
- Petra (above) for facades carved straight into the ridge.

**Shape, material, colour notes:** subtle wing, rib and crest rhythms in buttresses and vaults, not dragon statues on every house (ch51). Traces of elven workmanship adapted over generations (ch50).

**Avoid:** copying Dragonstone or Valyria forms. Homes inside the dragon's danger space (ch50, 400-metre reserve).

### 2.11 Fire-country hold (Orc)

**Should read as:** canon: "Tepui city with wind-sheltered courts and outer supply streets" (ch46). "Fire Country uses basalt, heat-cleared space, colorful cloth and inhabited refuges." (ch11) Tyler selected "huge gates, heavy fortifications, ominous martial presence and Lord of the Rings references" (VISUAL_REVIEW_06). Orcs are transformed humans; "descendants inherit pressure, not inevitable cruelty" (peoples.csv).

**References:**
- Tepui (real flat-topped mountains). Wikipedia, [Tepui](https://en.wikipedia.org/wiki/Tepui). Quote: tepuis are "sheer blocks of Precambrian quartz arenite sandstone that rise abruptly from the jungle." They "tower over the surrounding area by up to 1,000 metres (3,000 ft)." Look at: Mount Roraima photos. The cliff edge itself is the outer wall.
- Mehrangarh Fort (real fortress on a rock). Wikipedia, [Mehrangarh](https://en.wikipedia.org/wiki/Mehrangarh). Quote: the fort is "rising about 122 m (400 ft) above the surrounding plains." "Its walls, which are up to 36 metres (118 ft) high and 21 metres (69 ft) wide". "Entry to the fort is gained through a series of seven gates." Look at: the walls growing straight out of the rock, and the gate sequence. Use for huge gates and a gate-by-gate climb.
- Alan Lee mentions adding "little Howesque extensions" to John Howe's Minas Morgul (Book Reporter, above). I did not find an open page on Weta's orc architecture today. Gap, see Q6.

**Shape, material, colour notes:**
- Heavy, sloped basalt walls; deep gate tunnels; wind-sheltered inner courts.
- Colourful cloth breaks the dark stone and shows people live there. That is the line between "ominous martial" and "evil lair".
- INFERRED: thick, angular, low-and-wide shapes. The heaviest, most "manly" kit in the game.

**Avoid:** copying the Black Gate or Barad-dûr. A pure evil fortress with no homes (canon: refuge, household market, public stable, ch28).

### 2.12 Asgard, City of Gods

**Should read as:** canon: "pale stone, luminous inlay, controlled gold and crystal reflections, gardens and elegant bridges. Rich shine without eye-searing bloom." (ch46) "Asgard uses long cliff silhouettes, stepped civic terraces and strange star records, with laundry and ordinary gardens among ceremonial forms." (ch11) Tyler added Marvel movie Asgard grandeur (VISUAL_REVIEW_07).

**References:**
- Potala Palace (real terraced building on a hill). Wikipedia, [Potala Palace](https://en.wikipedia.org/wiki/Potala_Palace). Quote: "The Potala has inward-sloping walls with straight rows of many windows at the upper parts of the walls". It reaches "a height of 119 metres (390 ft) above the mountain". "A series of staircases with intervals leads to the summit of the rock." Look at: the full hill view. Use for long cliff silhouettes and stepped terraces with stairs.
- Thor (2011) Asgard sets, Bo Welch. JoBlo, [Set visit: Thor](https://www.joblo.com/set-visit-thor). Quote: the Observatory set was "gigantic and beautifully constructed, shaped in an imposing geometric pattern." The writer says Asgard looks like "THE LORD OF RINGS by way of science fiction." Look at: official stills of the Thor (2011) city skyline. This is a set-visit report, not the designer's own words.

**Shape, material, colour notes:** tall vertical towers on the northern crown; stepped terraces down to the river; gold and crystal as accents only. Laundry walks and household stairs (ch28) sit among the grand forms.

**Avoid:** copying the Marvel golden spires. Broad bloom or clipped highlights (ch46). Making every resident a god (ch46).

### 2.13 Joint work camp (P09)

**Should read as:** a practical coalition camp. Canon: "Practical temporary lanes and sheltered work, with medical and rest spaces away from machinery and carrier access." (ch46)

**References:** caravanserai (above) for a rest-and-dispatch layout. INFERRED: tents and lean-tos built from pieces of each people's kit show the coalition at a glance.

**Avoid:** a military base look. Canon says care spaces stay apart from machinery.

### 2.14 Ruins (gateway-era and wartime)

**Should read as:** places that were once good homes. Canon: "Some future ruined places were once good homes." "Some gates close, damaged sites are abandoned and mixed communities rebuild." (ch16)

**References:**
- Ta Prohm (above). Quote: the site was left largely as found "as a 'concession to the general taste for the picturesque.'" Lesson: nature over ruins is beautiful, and players read it at once.

**Shape, material, colour notes:** INFERRED: a ruin should be a damaged version of a living kit. Broken human timber and stone near Old Crown Ford; broken mixed gateway-era stone elsewhere. Leave household clues (hearths, steps, doorways). This is cheap: one kit makes both town and ruin.

**Avoid:** generic Greek columns. Ruins that look like they were always dungeons.

---

## 3. Modular kits for a solo developer

**Sources:**
- Bethesda, GDC 2013, Joel Burgess and Nathan Purkeypile. Write-up on Game Developer: [Skyrim's modular approach to level design](https://www.gamedeveloper.com/design/skyrim-s-modular-approach-to-level-design). Quotes: "Kits, first and foremost, are systems." A kit "adds up to far more than the sum of its parts." "It is also very important to have your grid snap sizes as large as possible." The team "generated seven kits, which the level design team used to create well over 400 cells". "To minimize needless repetition, we abolished the use of warehouse cells as they existed in Oblivion." "The process is best when the kit artist and level designer are interfacing on a daily basis." Slides: [SlideShare](https://www.slideshare.net/JoelBurgess/gdc2013-kit-buildingfinal) (not opened).
- The Level Design Book, [Modular metrics](https://book.leveldesignbook.com/process/blockout/metrics/modular). Quotes: "decide on your units... build to a human scale". "DO NOT MAKE VARIANTS YET, just build basic pieces first." Texture variations "go a long way, and are "cheap"".
- Weta FX Khazad-dûm modular dwellings (quoted in 2.9).
- Massive (Ubisoft), [Prop art of Avatar: Frontiers of Pandora](https://www.ubisoft.com/en-gb/company/careers/locations/uk/news/5FWRBCekaVjJec13ZO7B3f/dev-spotlight-the-prop-art-of-avatar-frontiers-of-pandora-by-matthew-grover). Quote: "Normally things start with a basic grey block-out model that is the right shape and scale." RDA design is "imposing, hard mechanical vehicles and buildings striking a brutal contrast with Pandora's lush environment." Lesson: materials and contrast tell you who built a thing.

**Proposed kit plan (INFERRED, untested, needs Tyler's yes):**
1. One grid for every culture. Big snap size (Bethesda). Exact metres to be set from the player capsule and the gate/door metrics in ch52, not guessed here.
2. Seven culture kits, matching the seven peoples: human timber-and-stone, elven stone-and-living-wood, dwarven geometric stone, Fish-folk stilt and enclosure, Dragonite carved ridge stone, orc basalt and cloth, Asgardian pale terrace stone. Plus a shared "ruin" damage pass and Mother's void-glass (her own assets).
3. Build the human kit first, on the Teral building pieces players also use. It covers the homestead (all origins), Old Crown Ford, Lantern Depot, much of Confluence, the work camp and human ruins. That matches the levels 1-40 build order (AGENTS rule 7).
4. Basic pieces first, no variants (Level Design Book). Then texture and trim variants, which are cheap.
5. Each kit has 3 to 5 "hero" landmark pieces built by hand (inn, gate, lift terminal). Kits fill the streets; heroes make places memorable.
6. Interiors may be separate scenes joined at the door, as the Edoras film set did (2.2).

---

## 4. How this fits the house style

- **75% bold shapes, real light:** every kit gets a clear silhouette at game-camera distance. Thick structural members, deep eaves, strong roof lines. Real materials (wood grain, wet stone, basalt). Light through the canopy and from windows.
- **25% manly heroic appeal:** heavier proportions, honest weight, iron and stone, big gates and statues. Grandeur comes from scale and mass, not from cute curves or pastel colour.
- **Alien ancient woodland:** the World Tree, roots and Anima veins tie every culture to one world. Roots over old stone is the shared motif.
- **Readable play wins:** landmarks for navigation (Klevestav), clear public routes, no bloom that hides the HUD or enemies.
- **No copying:** each reference above gives a shape lesson only. Final shapes are ours.

---

## 5. Open questions for Tyler

Q1. **Homestead farm. DECIDED (provisional, Tyler).** The homestead is a farm: fields and animals are living set dressing, not interactable unless a quest uses them (`OPEN-QUESTIONS.md` item 42). ch32 only rules out a mandatory farming simulation. Player farming waits for player plots and building (canon BU02). Nothing to answer here.

Q1b. **One homestead for all seven origins.** Recommend one shared woodland house built from the same Teral building pieces players use for their own homes, with per-origin family props (heirloom shelf, keepsake). See 2.1. PROPOSAL pending Tyler.

Q2. **Chunky scale.** Do you want structural members drawn about 1.3 to 1.5 times real size for a heroic, bold look? It must be checked against door and camera space first.

Q3. **Kit order.** Build the human kit first (it covers levels 1-40)? Recommend yes.

Q4. **Dragonite stone colour. SETTLED by ch51.** Dark native stone for Dragonite homes. ch51 is the newest Tyler-approved reference, so it wins; the ch11 line 39 "weathered pale stone" wording is cleanup, not an open contradiction.

Q5. **Ashkarath's foreign stone.** Canon gives only "impossible tall foreign forms" and "shattered towers". What should his dead world's architecture feel like? I have no references yet. Needs a separate research pass.

Q6. **Orc LOTR references.** Which LOTR places did you mean: the Black Gate, Minas Morgul, Isengard, or another? I could not open an official Weta page on them today.

Q7. **Confluence mix.** Is a shared human base kit with signature parts from each people the right way to show "mixed, not theme parks"?

Q8. **Gateway-era ruins.** Canon says mixed civilisations built the gateway alliance, but gives no look for it. Should ruins use a shared "old alliance" style, or the style of each people who lived there?

Q9. **Thinking where you are not thinking:**
- **Doors and metrics.** Seven peoples, very different body sizes (dwarves, orcs, Asgardians), but one player capsule and two companions. Every kit needs one shared door, stair and corridor size. This should be fixed before any kit is built.
- **Night.** Most references are daytime. Settlements need a night look (lanterns, windows), especially Lantern Depot.
- **Distance versions.** Cities like Asgard and the World Tree are seen from far away. Each needs a cheap far-distance silhouette for the RTX 4060 budget.
- **Sound.** Each kit's materials need matching footstep and ambient sounds (ch11 homeland sound sets).

---

## 6. Sources (pages opened today)

1. Wikipedia, Living root bridge: https://en.wikipedia.org/wiki/Living_root_bridge
2. Wikipedia, Stilt house: https://en.wikipedia.org/wiki/Stilt_house
3. Wikipedia, Cruck: https://en.wikipedia.org/wiki/Cruck
4. Wikipedia, Tepui: https://en.wikipedia.org/wiki/Tepui
5. Game Developer, Skyrim's modular approach to level design: https://www.gamedeveloper.com/design/skyrim-s-modular-approach-to-level-design
6. The Level Design Book, Modular metrics: https://book.leveldesignbook.com/process/blockout/metrics/modular
7. Book Reporter, Alan Lee interview: https://www.bookreporter.com/authors/alan-lee/news/interview-121605
8. Wikipedia, Hobbiton Movie Set: https://en.wikipedia.org/wiki/Hobbiton_Movie_Set
9. Wikipedia, Zhangjiajie National Forest Park: https://en.wikipedia.org/wiki/Zhangjiajie_National_Forest_Park
10. Ubisoft, Prop art of Avatar: Frontiers of Pandora: https://www.ubisoft.com/en-gb/company/careers/locations/uk/news/5FWRBCekaVjJec13ZO7B3f/dev-spotlight-the-prop-art-of-avatar-frontiers-of-pandora-by-matthew-grover
11. ArchDaily, Philip Klevestav interview: https://www.archdaily.com/938441/blizzard-entertainments-philip-klevestav-on-designing-built-environments-in-video-games
12. Blizzard, Valdrakken city preview: https://news.blizzard.com/en-us/article/23837375/dragonflight-city-preview-valdrakken
13. Wikipedia, Ta Prohm: https://en.wikipedia.org/wiki/Ta_Prohm
14. Wikipedia, Potala Palace: https://en.wikipedia.org/wiki/Potala_Palace
15. Wikipedia, Mehrangarh: https://en.wikipedia.org/wiki/Mehrangarh
16. Wikipedia, Petra: https://en.wikipedia.org/wiki/Petra
17. Wikipedia, Caravanserai: https://en.wikipedia.org/wiki/Caravanserai
18. Wikipedia, Ponte Vecchio: https://en.wikipedia.org/wiki/Ponte_Vecchio
19. Wikipedia, Edoras: https://en.wikipedia.org/wiki/Edoras
20. JoBlo, Set visit: Thor: https://www.joblo.com/set-visit-thor
21. Weta FX, Our work on The Rings of Power: https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power
22. Wikipedia, Cliff Palace: https://en.wikipedia.org/wiki/Cliff_Palace

Opened but gave nothing usable: Shacknews Shadowlands environments interview (no architecture detail), Engadget BlizzCon 2009 art panel (only one line on building silhouettes), Wowhead Gary Platner interview (body did not load), ArtStation Shadowlands art blast (403).

Canon references already in canon and not re-opened: Gungan overview (ch46), Valyrian and Dragonstone sources (ch51), Erebor gate replica (ch53).
