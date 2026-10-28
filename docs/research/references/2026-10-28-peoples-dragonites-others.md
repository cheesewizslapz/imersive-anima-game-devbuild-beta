# Reference pass: Dragonites, Asgardians, Fish-folk, Gnomes and the Foreign Quarter

Date: 2026-10-28. Status: research and reference links only. Nothing here is approved art. Nothing has been built or tested in the engine.

Look target: `docs/specs/rebuild/TARGET.md`. That means 75% bold shapes with real light, 25% manly, heroic anime appeal (Dragon Ball Z, Solo Leveling, Naruto/Boruto, Jujutsu Kaisen, Slime, WoW, Diablo, Avatar, LOTR/Hobbit). It must not look cute or feminine. When a choice is close, readable play wins.

Rule for every reference below: it guides **shape language, proportion and material only**. We never copy a design, costume, logo, name or silhouette one-to-one. Each section has its own "do not copy" line.

---

## 1. Canon peoples this file covers

Canon has seven playable peoples (ch01 line 9; `data/peoples.csv`): Human, Elf, Dwarf, Fish-folk, Dragonite, Orc, Asgardian. Humans, elves, dwarves and orcs are covered in other files. This file covers the rest, plus the canon groups that are not playable.

| Canon group | Playable? | What canon says (exact source) |
|---|---|---|
| **Dragonite** | Yes (PEOPLE05) | "Western elves transformed by the release around Salarn's dragon manifestation." Aptitude: Heatwise (5% fire resistance). Trait: Gem Tradition. "wings are visual/short balance assists, not free flight." (`data/peoples.csv`, ch06). Not the dragon's offspring. Anima reshaped existing elves (ch50). Homeland: western ridge, Valyrian/Dragonstone architecture approved (ch50, ch51). |
| **Asgardian** | Yes (PEOPLE07) | "Distinct people who chose to travel with Salarn and settled here before the splitting." Old Discipline (Runecraft). Storm Acclimation (5% storm resistance), and "no intact third divine soul or automatic godhood." (`data/peoples.csv`). Asgard is a "City of Gods": pale stone, luminous inlay, controlled gold and crystal (ch46). Tyler added Marvel-movie Asgard grandeur and "glamorous divine lifestyles" (`data/race_city_visual_review_queue.csv` VISUAL_REVIEW_07). Organized in noble houses, e.g. House Storn, headed by High Lord Varrek (NPC023, R10; NPC121 Elin Storn is a distant relative). Holt Tyrr (NPC021) is a house captain. Their ancestral home is left open on purpose (ch16 line 57). |
| **Fish-folk** | Yes (PEOPLE04) | "Human wetland lineages changed through sustained tree-era Anima carried by water." Waterborn: breathe underwater, swim 10% faster (`data/peoples.csv`). Stilt towns above hidden lake cities, Stillwater and Neravel (ch46, ch47). |
| **Gnome** | No | "Gnomes are living inhabitants and ancestral relatives of dwarves, not an eighth creation-screen option." (ch01 line 9). "gnomes retain fabrication knowledge" (ch16 line 45). NPCs: Tilli, Pem, Nessa Coil, Pellit Brass, historical Vessa (`data/npcs.csv`, ch06). |
| **Foreign Quarter residents** | Not a people | The Foreign Quarter is a **human** city district that Ashkarath remade after his dead capital: "familiar house foundations run beneath foreign towers" (source 2026-10-16 Story-Levels-Forty-to-Eighty line 160). It is "Not a new ancient alien empire predating the city." (Story-Continuity-Audit line 87). Art rule: "The Foreign Quarter fuses impossible tall foreign forms through domestic human foundations." (ch11 line 39). Dungeon D07 (ch09). |

Shared rules every design must meet:
- ch13 line 7: each people gets "twelve editable presets", "two initial body bases", "skin/scales, markings". Body height stays "within ten percent of the race's animation standard".
- ch11 line 41: "Race anatomy, clothes, hair and gear must share a scale and shading language." The player silhouette must stay clear at max camera distance.
- ch01 line 9: any people can be any of the seven classes. Bodies and history "influence lives without prescribing morality."
- `data/race_city_visual_review_queue.csv`: "No stock franchise city, finished model, mass-production authorization or new racial ability."
- Faction mounts are named in canon. Ilyvar is "ground with a short cosmetic wing display" and Eshavorn is "flying" (ch13 line 51). Canon does **not** say which people owns which mount. See the open questions.

---

## 2. Dragonite

### What it should read as
At a glance: **an elf changed in the dragon's cold, chaotic light.** Elf bones and grace under it, with draconic features grown on top: horns, scale plates, small wings. They look proud and dangerous, but they are a people with homes, not monsters. Heroic and manly (Solo Leveling knight energy, Slime's dragon-folk evolution), never a cute "dragon girl" look.
- Canon anchors: elven origin, gem cutting (Gem Tradition), memorial spaces and carving workshops (ch50 line 14), mountain homeland of dark native stone (ch51), wings that only help balance. Heatwise (5% fire resistance) is a trait, not their look.
- Canon light: "In the western mountains, one half took the form of the dragon amid cold and chaotic light. In the Fire Region, the other became the demon amid heat and broken ground." (`sources/2026-10-16-World-History-to-Game-Opening.md` line 431). Heat and broken ground belong to the demon, not to the Dragonites.
- The dragon is chaos-bound and is **not** their friend (ch50). The design must not make them look like the dragon's servants or offspring.

### References (opened and quoted)
1. **WoW Dracthyr, Blizzard's official preview.** https://worldofwarcraft.blizzard.com/en-gb/news/23826544
   Quote: "Choose from a variety of options for your Dracthyr including horns, scales, snouts, eyes, and more." Also: "Several body options will be available for you to choose from during creation."
   Look at: how the horn sets change the head silhouette more than anything else, and how scale colour is limited to palettes. This matches our ch13 "skin/scales" and approved-palette rule.
   **INFERRED lesson:** horns are the cheapest way to make 12 presets read as 12 different people.
2. **Dracthyr art direction (Shacknews interview with Associate Art Director Tina Wang).** https://www.shacknews.com/article/129923/world-of-warcraft-dragonflight-devs-discuss-dracthyr-design
   Quote (Wang): "It's definitely a challenge and that was one of the things with the Dracthyr that we were excited about." On the two forms: "Out of combat, you can be a Dracthyr. You don't have to remain in Visage form".
   **Our use:** we do **not** have a second form. The lesson is the "Visage" idea: an elf-like face with horns and scale accents. That is close to our elf-to-Dragonite story. The full dragon body is not.
   Search notes (summary only, not quoted): players asked for bulkier Dracthyr models. **Opinion/INFERRED:** that lines up with Tyler's "manly, not cute" note. Give our Dragonite male base heavier shoulders and neck than the elf base.
3. **Sutton Hoo helmet (Wikipedia, real artefact, British Museum).** https://en.wikipedia.org/wiki/Sutton_Hoo_helmet
   Quote: "The visage contains eyebrows, a nose, and moustache, creating the image of a man joined by a dragon's head [...] to become a soaring dragon with outstretched wings." And: "Convex garnets sunk into the heads give the dragons red eyes."
   Look at: the face mask, where a man's brows and nose double as a dragon with spread wings. That is a perfect **armour motif** for a people who are "a person joined by a dragon". Garnet eyes tie straight into the canon Gem Tradition.
   Image: https://en.wikipedia.org/wiki/Sutton_Hoo_helmet (the lead photo of the replica shows the brow-and-nose dragon clearly).
4. **Dragonborn (D&D) design history (Wikipedia).** https://en.wikipedia.org/wiki/Dragonborn_(Dungeons_%26_Dragons)
   Quote: dragonborn came from Draconians, which "in that game were uniformly evil", and designers wanted to "reflect contemporary trends in fantasy fiction and appeal to newer players."
   **Lesson:** a draconic people was turned from always-evil monsters into a heroic playable people. Canon wants the same thing: inherited pressures without "compulsory evil" (ch16 line 27). **Avoid** dragonborn's full lizard head. Ours keep elf faces.
5. **Solo Leveling (Wikipedia), for the heroic tone.** https://en.wikipedia.org/wiki/Solo_Leveling
   Quote: "It was illustrated by Jang Sung-rak (Dubu)". The anime has "Tomoko Sudo designing the characters".
   Look at (not quoted; open the official anime key art yourself): Igris, the knight in dark armour with a long red mane-plume. This is the target for **masculine heroic armour silhouettes**: tall helm crest, sharp pauldrons, narrow waist, cape. Use it for Dragonite warrior gear energy, not as their body.
   Search summaries only (not a quote): Igris is "the Blood-Red Commander". These were collectible listings, so they are weak sources.
6. **Canon architecture refs already approved (ch51):** Beth Elen Roberts' Old Valyria (https://www.bethelenroberts.com/houseofthedragon) and Kieran Belshaw's Dragonstone (https://kbelshaw.com/projects/DLJ3AG?album_id=7475183). Their "wing/rib/crest-like structural rhythms" should repeat in Dragonite clothing and armour, so the people and the city match.

Not opened (blocked or paywalled; listed so nobody assumes we saw them): Tensura (Slime) wiki "Dragonewt" page (HTTP 402). Slime's lizardmen-to-dragonewt evolution (Gabiru) is still a good **story parallel**: a people who evolve into a stronger draconic form. Tyler or a later pass should open the official art.

### Shape, material and colour notes (INFERRED from the refs above plus canon)
- **Body:** elf base proportions, tall and lean-strong (heroic 8-head scale, see `docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md`). The male base gets thicker neck and traps and wider shoulders than the elf. The female base is athletic, not slender-cute.
- **Head:** elf ear length cut down and swept back, so it reads as horn-like. Two horn rows sweep back from the brow; the horns are the main preset variable. A scale ridge runs over the brow, cheekbones and jaw edge. Faces stay human-readable for anime appeal.
- **Wings:** small and folded high on the back. When folded they read like a cloak collar or pauldron. Canon says balance assists only, so no wing reaches flight scale. Wing size must not break the shared mantle/back slot. See the questions.
- **Scales:** on the forearms, shins, spine, shoulders and temples. The chest and face stay mostly skin. That keeps clothes readable and stops them looking like a lizard.
- **Look direction (PROPOSAL pending Tyler; recommended): cold light.** Dark native stone tones (ch51) under cold, hard light. Cut gems set in horn caps, collar clasps and weapon pommels catch that light (Gem Tradition, Sutton Hoo garnets). Memorial carving runs along armour and clothing edges (ch50 memorial spaces). Clothing is elven-cut, adapted around the wings over generations (INFERRED from ch50 line 14, "traces of elven workmanship adapted across generations").
- **Ember and heat:** kept only as the Heatwise trait (for example heat-darkened scale edges or a fire-proofed lining), never as the people's main light or underglow.
- **Palette:** charcoal, cold slate, pale bone and frost-white, with deep red and bronze as accents and gem colour catching the light. Bodies do not glow; gems catch light, they do not shine by themselves. No teal (teal means Anima, Tyler).

### Avoid
- A full dragon head or snout (that is Dracthyr/dragonborn, and it kills anime face appeal).
- Wings big enough to suggest flight, or wings that cover the player silhouette.
- "Kawaii dragon girl" tropes: tiny horns, huge eyes, no armour plates.
- Copying Dracthyr horn sets, the Visage silhouette or Igris's helm one-to-one.
- Making them look like the dragon's cult or children.

---

## 3. Asgardian

### What it should read as
**Mortal people from somewhere else who carry divine grandeur.** They are tall, regal and storm-touched, from great houses: gold, pale stone and runes. Think Marvel-movie Asgard glamour. But they are not gods: "no intact third divine soul or automatic godhood." Heroic and manly, like Thor-style armoured nobility, with Norse-epic and LOTR weight, not pretty-boy idols. Their houses can be proud and coercive (Holt Tyrr, Varrek). Others refused that path (Breon, Tovren, Tessa Highroad). So their gear needs **house rank** and **plain civilian** variants.

### References (opened and quoted)
1. **Thor: Ragnarok production designer Dan Hennah on Asgard (ComicBook.com).** https://comicbook.com/marvel/news/thor-ragnarok-asgard-set-design-marvel-visual-effects
   Quotes (Hennah): "It's home to gods, the previous incarnation was stone and gold." "So we stayed with those elements" "but also we had this sort of human level of single story, two stories, three stories."
   **Lesson:** this matches canon ch46 almost exactly: grand ceremonial forms **with** ordinary homes, laundry and workshops. Apply the same idea to the people. Every Asgardian outfit has a grand layer (house armour, gold trim) and a human-scale layer (work cloth, plain boots).
2. **Hennah on the Kirby influence (The Playlist).** https://theplaylist.net/thor-ragnarok-production-design-20171106/
   Quote (Hennah): "Jacky Kirby has been one of my gods for graphics since I was 15-years-old." On the first concept: "it was all primary colors and abstract and had that quality of Jack's that was instantly recognizable."
   **Lesson (INFERRED):** big, bold, graphic shapes on armour (discs, crests, layered plates) make the bold-shape 75% half of our target. But canon asks for "controlled shine", so no primary-colour blast.
3. **Sutton Hoo helmet (also used for Dragonites).** https://en.wikipedia.org/wiki/Sutton_Hoo_helmet
   Quote: "Fluted strips of moulding divided the exterior into panels, each of which was stamped with one of five designs." And: "the Sutton Hoo helmet was made of iron and covered with decorated sheets of tinned bronze."
   Look at: framed panels as the place for house seals and active Runecraft marks (Old Discipline). The real metal build (iron base, bright metal sheet) gives "controlled gold" a believable base instead of plain gold plastic.
   **Split with Dragonites:** Dragonites take the dragon-face idea. Asgardians take the framed panels, used for house seals and custody marks. Runecraft marks are shared by every people (see open question 7). The two must not share a crest.
4. **Thor (2011) on Wikipedia, production notes.** https://en.wikipedia.org/wiki/Thor_(film)
   Quote (Branagh): "The combination of the primitive and the sophisticated, the ancient and the modern."
   **Lesson:** that is the Asgardian design line. Ancient warrior shapes made with impossibly refined craft, fitting a people from another world with "strange star records" (ch11).

Not opened (blocked): Marvel.com's Kirby design article (403), the QAGOMA museum Thor Ragnarok story (403) and the ComicBookMovie Alexandra Byrne interview (blocked). Search summaries (not quotes) say Byrne's Thor armour used shared interlocking plates and chest discs across Thor and Odin, so one family read as one culture. **Treat that as a lead to confirm, not a fact.**

### Shape, material and colour notes (INFERRED)
- **Body:** the tallest of the seven peoples. Canon rig height is **2.1 m** (`data/asset_requirements.csv` `scale_m`), about +17% over the human 1.8 m. Canon's ±10% band applies **inside** the Asgardian standard. The male base is broad, Thor-like and heroic; the female base is tall, strong and regal.
- **Signature details (canon-grounded, recommended):** heirlooms from the journey with Salarn ("Families preserved objects and practices from the journey with Salarn", World-History source line 511), custody seals and keys (ch16 line 45: "Asgardian custodians keep migration and custody records"; Varrek's goal is to "Retain exclusive custody", NPC023). Worn as clasps, seal rings, key chains and small travel relics. Hair long or braided, with metal rings (INFERRED).
- **Invented details (PROPOSAL pending Tyler, not canon):** storm marks on the skin and star-fleck eyes. If kept, storm marks must **not** copy Anima veins: a different shape (short, angular, forked), matte, never glowing and never teal.
- **Armour language:** layered plate, round chest and shoulder discs, high collars, long capes. Framed panels carry house seals and custody marks. Runecraft marks (shared by all peoples) glow only while a mark is active.
- **Materials:** pale worked stone tones in cloth, white-gold and brushed brass (not mirror gold), crystal inlay. Use rough linen and leather for the civilian layer.
- **Palette:** ivory, storm-grey, deep navy and white-gold, with one house colour per noble house (House Storn is the first). Bloom is kept low, per ch46: "Rich shine without eye-searing bloom."

### Avoid
- Copying Marvel's Thor or Loki helmets, winged helms, horned helms or cape and disc layout one-to-one.
- Making them glow like gods, or using halos (canon denies automatic godhood).
- Pure mirror-gold surfaces. They clip to white under real light and break readability.
- Real Norse religious symbols used as house marks. Use our own house seals and the shared Runecraft marks (see the questions).
- A "pretty idol" face. Use heroic, weathered or noble faces, with the same anime face language as the other peoples.

---

## 4. Fish-folk

### What it should read as
**Humans the water changed over generations.** They are strong swimmers and lake-city hosts: friendly, proud and practical. Look to Avatar's reef clan for alien-but-relatable, and to WoW for one-glance readability. Heroic: broad swimmer's shoulders and a powerful chest, never a cute mermaid look.

### References (opened and quoted)
1. **Avatar: The Way of Water, Weta animators on the ocean Na'vi (SYFY WIRE).** https://www.syfy.com/syfy-wire/avatar-way-of-water-ocean-navi-animators-vfx-interview
   Quotes (Dan Barrett, Weta): "Their shape is quite different," and the tail is "designed somewhat for underwater propulsion as well as to help them stay underwater for a long time". Wayne Stables (Weta VFX supervisor): "It was probably a bit of a battle for Jim, between his idea of how he wanted them to look like and how they had to move,"
   **Lesson:** a water people's body comes from **how they move in water**. Note: the article's mentions of bigger chests and fin-like forearms are the reporter's paraphrase, not a quote.
   **Our use:** a deeper chest, broader back and forearm or calf fin ridges sell "swims 10% faster" (Waterborn). Stables' quote is a warning for us. Fins and tails must still fit our shared skeleton, clothes and animations.
2. **Na'vi on Wikipedia, for alien-but-relatable.** https://en.wikipedia.org/wiki/Na%27vi
   Quotes: "Na'vi are blue in colour, due to the ecology of the moon and have slight patterns visible on their skin". Stan Winston Studio's process favoured "organic looking flesh over artificial". "The Metkayina, who live in and around water, wear shells, seagrass, along with other materials..."
   **Lesson:** colour and skin pattern explained by ecology, organic skin over rubbery skin, and clothes made from home materials.
3. **Avatar (2009) on Wikipedia, how the design was made.** https://en.wikipedia.org/wiki/Avatar_(2009_film)
   Quotes: Cameron "created a race of tall, beautiful blue people with golden eyes". "The designers used paintings and physical sculptures because Cameron felt that 3D renderings were not capturing his vision."
   **Lesson for our pipeline (INFERRED):** approve each people's look as a painted or sculpted concept before any 3D build-out. That is the same idea as our baseline-first rule.
4. **Canon underwater-city refs (ch46):** the official Gungan overview (https://www.starwars.com/news/much-to-learn-you-still-have-8-things-you-might-not-know-about-gungans), already in canon, for city enclosures only.

Search-only leads (not opened, domain blocked): the SlashFilm piece says costume designer Deborah L. Scott's main challenge was telling the reef clan apart from the forest clan. Weta Workshop's Metkayina costume page (https://wetaworkshopdesignstudio.artstation.com/projects/bg03Gg) returned 403. Open these in a browser to see costume images.

### Shape, material and colour notes (INFERRED)
- **Body:** human base with a deeper ribcage and wider lats. The neck stays human-length for clothes. Fin ridges on the forearms, calves and along the spine are presets. Webbed fingers are a subtle preset, small enough to keep the glove slot working.
- **Head:** human-readable anime face. Gill slits at the neck or jaw hinge. A low fin crest or ridged ear fins replace big ears. Large dark-adapted eyes are allowed but stay heroic-sized, not chibi.
- **Skin:** smooth with a soft sheen. Skin or scale markings fade from back to belly (countershading), like real fish. Markings do not glow; glow on a body would read as Anima.
- **Clothing:** layers that keep goods dry, wet-proof oiled cloth, shell and lacquer plates, cargo straps (canon: "Labels which gifts must stay dry"). Armour looks like lacquered shell and fish-leather scale.
- **Palette:** deep lake blue, slate-blue, river-green and pearl, with warm copper for jewellery. Anima is teal (Tyler), so Fish-folk colours stay matte and avoid teal glow. One meaning per glow: teal glow always means Anima.

### Avoid
- Mermaid tails, or anything that replaces legs. They walk the homestead and use all seven classes.
- Copying Na'vi blue skin, the Na'vi tail or Metkayina tattoo patterns.
- Using real Pacific Islander sacred tattoo designs (e.g. tā moko) as "water people" decoration. Invent our own marks.
- Murloc or naga "monster fish" faces. This is a playable people with anime faces.

---

## 5. Gnome (not playable)

### What it should read as
**Small master engineers, the dwarves' older cousins.** Clever, sturdy and serious about safety (Tilli, Pellit Brass, Pem). Not garden ornaments.

### Reference (opened and quoted)
- **Gnome on Wikipedia.** https://en.wikipedia.org/wiki/Gnome
  Quotes: Paracelsus "classifies them as earth elementals", "describes them as two spans tall". In German miners' lore they "lead miners to rich veins of ore." The cute version came later, as lawn ornaments "introduced during the 19th century".
  **Lesson:** the older image is earth and mining craft. That fits canon (dwarves came from changed gnome lineages, and gnomes keep fabrication knowledge). Use the older image and skip the garden-gnome image.

### Notes (INFERRED)
- Shorter than dwarves, with lighter bones and big skilled hands. Their faces should look dwarf-related.
- Gear: a loupe or lens rig, tool belts, a repair-notebook satchel, measuring instruments. Small ancestral tools are mentioned in canon (Dessa Flint NPC115).
- Avoid the pointed red hat, cartoon noses and WoW-gnome cuteness. Tyler's no-cute rule is strongest here, because the type pulls cute by default.

---

## 6. Foreign Quarter residents (human people in a foreign scar)

### What it should read as
**Ordinary humans living inside an alien wound.** Canon is clear: the residents are humans, the "foreign" part is Ashkarath's architecture, and residents are "partners, not occupants to evict" (ch18 line 117). Their look is human clothing changed by living in the scar: reused foreign material, layered repairs, and salvage gangs as a lesser threat (D07).

### References (opened and quoted)
1. **Kowloon Walled City on Wikipedia, for inhabited layering.** https://en.wikipedia.org/wiki/Kowloon_Walled_City
   Quotes: "one could travel north to south through the entire city without ever touching solid ground." Alleys were "often only 1–2 m (3–7 ft) wide, and had poor lighting and drainage." Rooftops were "important gathering places". Residents "formed a tightly knit community, helping one another endure various hardships."
   **Lesson:** a district that is hostile to live in, but has real community life. Use it for how people dress and carry things there: lamps, rope, padded shoulders for climbing, rooftop life.
2. **Spolia on Wikipedia, for reuse of foreign stone.** https://en.wikipedia.org/wiki/Spolia
   Quotes: spolia are "stones taken from an old structure and repurposed for new construction or decorative purposes", and "architectural fragments of antiquity are frequently found embedded in structures built centuries or millennia later."
   **Lesson:** residents' jewellery, buckles, tool heads and armour plates can use cut pieces of inert foreign stone. This is the one visual tie between these people and the scar. Canon says the foreign stone stays "inert scar" (ch09), so the pieces must **not** glow or work as magic.

### Notes (INFERRED)
- Base: Old Crown Ford human clothes (warm timber and cloth palette, ch11), patched with dark foreign-stone shards and odd geometric trim.
- Salvage extortion crew (D07): human, mismatched foreign-stone armour plates, scratched mineral seam marks as their sign. They must not look like Ashkarath's soldiers.
- Avoid inventing an alien race living there. Canon forbids "a new ancient alien empire predating the city".
- **Ashkarath's symbols are foreign, not runes.** Canon: "Familiar carvings lengthened into symbols nobody recognized." (World-History source line 205). Recommended (INFERRED): a separate foreign symbol set for his stone, long and stretched, that never shares shapes with the ten Runecraft marks.

---

## 7. How this fits the house style

- **One family of bodies.** All of these peoples share one bone-naming standard (the same 65 core bones) and one shading language (ch11 line 41), but each has its own compatible skeleton and rest proportions (ch13 line 9; rig heights in data/asset_requirements.csv). Racial difference comes from **add-ons on the shared base**: horns, scale plates, fins, gills, wing nubs, height band. That keeps animation, clothes and the twelve presets workable.
- **75% bold shapes:** each people owns one big silhouette signature you can read at max camera distance:
  - Dragonite: swept-back horns and high folded wings.
  - Asgardian: tall height, high collar and cape, disc pauldrons.
  - Fish-folk: deep chest and fin crest, plus forearm fins.
  - Gnome: short build with oversized tool rig.
  - Foreign Quarter humans: human outline broken by angular foreign-stone shards.
- **25% manly heroic anime:** the faces are clean anime faces on strong, adult bodies. Heroic armour energy comes from Solo Leveling knights and Thor-style nobility. Nothing is chibi or cute.
- **Real light:** gold is brushed, not mirrored. Scales and shell have roughness variation. Glow is only for active Runecraft marks and Anima effects (teal); gems catch light but do not glow. Warnings stay readable.
- **Alien woodland world:** each palette is set against the green-and-violet forest. Fish-folk lake blue and Asgardian ivory must not vanish into the canopy. Test them against the v02 forest frame.

---

## 8. Open questions for Tyler (canon does not answer these)

1. **Dragonite tails?** Canon gives wings (balance only) and fire and gem aptitudes. It says nothing about tails. Option A: no tail, cheapest for clothes and animation, and the elf origin stays clear. Option B: a short tail, more draconic, but it costs leg and coat clothing work and a balance animation. **Recommend A.**
2. **Dragonite wing size and back-slot rule.** The wings must not clip the mantle slot (ch13 line 29). Option A: folded wings that **are** the mantle silhouette, with mantles fitted around them. Option B: wings hidden when a mantle is worn. **Recommend A.** It costs one extra mantle fit per item.
3. **What does an Asgardian body look like?** Canon gives the 2.1 m rig, behaviour, the custodian and migrant story, and the city look, and keeps their ancestral home open (ch16 line 57). Pick one: (a) tall humans at 2.1 m whose people-sign is worn: journey heirlooms, custody seals and keys (canon-grounded); (b) (a) plus invented body marks (star-fleck eyes, storm marks that never copy Anima veins), PROPOSAL pending Tyler; (c) clearly non-human features such as crested ears or unusual skin tones. **Recommend (a).**
4. ~~Asgardian height~~ **Answered by canon:** the Asgardian rig is 2.1 m (`data/asset_requirements.csv`), about +17% over the human 1.8 m. The ±10% band applies inside the Asgardian standard (about 1.89-2.31 m). Still open: the female offset, and door and mount sizes for the tallest case.
5. **Fish-folk "skin/scales".** Is it smooth skin with countershading, partial scales, or full scales? **Recommend smooth skin with patches of fine scale** on the shoulders and forearms, for readability and anime faces.
6. **Who owns which faction mount?** Ilyvar ("short cosmetic wing display") looks Dragonite. Eshavorn (flying) looks Asgardian ("Flight terraces"). Orushai (aquatic) looks Fish-folk. Canon does not say so; this guess is INFERRED. Please confirm before mount art.
7. **Runes.** Canon makes Runecraft a general skill (ch02 line 12: "Trace a bounded circuit and seat prepared ink; marks direct existing Anima") and names ten marks (ch03 line 14: Anchor, Shelter, Momentum, Echo, Tide, Root, Conduit, Cinder, Storm, Concord). **Recommend:** draw those ten as shared circuit marks in the branching-vein language (ch11: Anima travels "in branching veins rather than straight neon wires"), used by every people; Asgardians are skilled at them (Old Discipline), they do not own them. Ashkarath gets a separate foreign symbol set (World-History line 205). Never use real Norse runes. PROPOSAL pending Tyler.
8. **House Storn colours and sign** (moved here from the dwarves-orcs file; House Storn is Asgardian). Tyler to pick, or approve proposals.
9. **Ashkarath's foreign architecture language.** It is not a people, but Foreign Quarter residents borrow its shapes. It needs its own reference pass (towers of his dead capital). Not covered here.
10. **Gnome look sign-off.** They are NPC-only, but they appear early (Pem in R01). Should they get a baseline look now or later?

---

## 9. Sources

Canon read (all under `docs/review/full-game-design/`): `01-Game-Rules.md` (line 9), `06-Peoples-NPCs-and-Dialogue.md`, `09-Encounters-and-Loot.md` (D07), `11-Interface-Art-Audio-and-Cinematics.md` (lines 39, 41), `13-Remaining-Systems-and-Content-Rules.md` (lines 7, 29, 51), `16-Lore-Continuity-and-Knowledge.md` (lines 17, 27, 45, 57), `18-Dungeon-Rooms-and-Attack-Timelines.md` (line 117), `33-Native-Names-and-Materials.md`, `46-Settlement-Scale-and-Asgard-Revision.md`, `47-Fishfolk-Hidden-Lake-Cities.md`, `50-Dragonite-Ridge-Homeland.md`, `51-Dragonite-Valyrian-Architecture-References.md`, `data/peoples.csv`, `data/origins.csv`, `data/npcs.csv`, `data/race_city_visual_review_queue.csv`, `data/native_mount_names.csv`, `data/dragonite_homeland.csv`, `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` (line 160), `sources/2026-10-16-Story-Continuity-Audit.md` (line 87), `sources/2026-10-16-World-History-to-Game-Opening.md`. Plus `docs/specs/rebuild/TARGET.md`.

Web pages opened and quoted (2026-10-28):
1. Blizzard, "Dragonflight Preview: A Closer Look at the Dracthyr": https://worldofwarcraft.blizzard.com/en-gb/news/23826544
2. Shacknews, "World of Warcraft: Dragonflight devs discuss Dracthyr design": https://www.shacknews.com/article/129923/world-of-warcraft-dragonflight-devs-discuss-dracthyr-design
3. Wikipedia, "Sutton Hoo helmet": https://en.wikipedia.org/wiki/Sutton_Hoo_helmet
4. Wikipedia, "Dragonborn (Dungeons & Dragons)": https://en.wikipedia.org/wiki/Dragonborn_(Dungeons_%26_Dragons)
5. Wikipedia, "Solo Leveling": https://en.wikipedia.org/wiki/Solo_Leveling
6. ComicBook.com, Thor: Ragnarok Asgard set design (Dan Hennah): https://comicbook.com/marvel/news/thor-ragnarok-asgard-set-design-marvel-visual-effects
7. The Playlist, Thor: Ragnarok production design (Dan Hennah): https://theplaylist.net/thor-ragnarok-production-design-20171106/
8. Wikipedia, "Thor (film)": https://en.wikipedia.org/wiki/Thor_(film)
9. SYFY WIRE, ocean Na'vi animators interview: https://www.syfy.com/syfy-wire/avatar-way-of-water-ocean-navi-animators-vfx-interview
10. Wikipedia, "Na'vi": https://en.wikipedia.org/wiki/Na%27vi
11. Wikipedia, "Avatar (2009 film)": https://en.wikipedia.org/wiki/Avatar_(2009_film)
12. Wikipedia, "Kowloon Walled City": https://en.wikipedia.org/wiki/Kowloon_Walled_City
13. Wikipedia, "Spolia": https://en.wikipedia.org/wiki/Spolia
14. Wikipedia, "Gnome": https://en.wikipedia.org/wiki/Gnome

Tried and failed (not used as evidence): Tensura wiki "Dragonewt" (402), Weta Workshop Metkayina costume on ArtStation (403), Marvel.com Kirby/Ragnarok article (403), QAGOMA Thor Ragnarok story (403), SlashFilm Metkayina costume article and ComicBookMovie Byrne interview (domain blocked).

Note: other games and films appear here as shape and tone references only. No asset, design, name or silhouette is to be copied. Nothing was downloaded.
