# Reference pack: Humans and Elves (peoples)

Date: 2026-10-28. Author: Claude (research agent). Status: references and direction only. Nothing here is approved art. Tyler decides.

Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes and real light, 25% manly heroic anime appeal; readable play wins).

How to read this file:
- **Canon** = what `docs/review/full-game-design/` says. Quoted with file refs.
- **Quote** = text from a page I opened this session. Quotes were pulled with a page-reading tool; spot-check the wording on the page before using any quote in public.
- **INFERRED** = my reading or recommendation. Not canon, not a source fact.
- Every outside reference informs **shape language only**. We copy no costume, crest, face, symbol, name or layout one-to-one.

---

## 1. Canon items covered

### Peoples (source: `data/peoples.csv`, ch06 table, ch16 lore)
- **Human (PEOPLE01).** "Old communities persisted through gate and tree ages; many remained biologically human." Aptitude Adaptable Hand; trait Civic Record.
- **Elf (PEOPLE02).** "The existing forest civilization received the seed; later city layers remain explorable." Aptitude Patient Eye; trait Canopy Familiarity.
- Lineage facts that touch the look (ch16 line 15, 27; ch50 line 7; peoples.csv):
  - Humans are the root of **orcs** ("a cruel human warband changed through the demon release") and **Fish-folk** ("human wetland lineages changed").
  - Elves are the root of **Dragonites** ("Western elves transformed by the release around Salarn's dragon manifestation").
  - So the human base and elf base are **root bodies** for five of seven peoples. (INFERRED: pick them with that in mind.)
- Ch16 line 41: elven King Oren and Queen Saelin are "eternal" and "remember the old war firsthand". Maelin (NPC209) is a "long-lived traveler" who lost a human friend's name "across generations". Elves live very long.
- Ch16 line 35: humans "receive no organized restoration of their lost kingdom. Some desire a restored crown; others value free towns."

### Human places and people
- **Woodland family homestead** (ch32, `data/origins.csv`, `data/opening_family_cast.csv`): human family Anel Varn, Vessa Varn, Tovin Varn, Iri Varn. Ch32 line 9: "Family presentation must fit the chosen origin."
- **Old Crown Ford (SET01, R01 First Hearth Country)**: ch11 line 39 "warm timber, cloth and practical patched stone"; ch32 line 19 "giant trees overhead, maintained timber homes, stone workshops, colorful awnings, gardens and working water."
- Visual review queue (`data/race_city_visual_review_queue.csv`, VISUAL_REVIEW_02): "Forest v02 and warm maintained settlement approved; inspect architecture/material sample within that setting." Status: review queue, not final.
- Human cast (from `data/npcs.csv`): Bartle (merchant), Jory Fen (carpenter), Elda Marsh (civic leader), Orla (smith), Dena Marr (innkeeper), Nalo Fen (animal keeper), Nell (stonemason), Gale (hermit surveyor), Iven Rook (salvage contractor), Maren (investigator), Corin Ashby (crown movement), Reeve Calloway, Hal (fisher), Wenna (herbalist), Old Tobin (barkeep), trainers Hale Bracer (Warrior), Suri Vale (Ninja), Tess Ward (Warden), merchants Sella Reed, Rovan Pike and others.
- These are **frontier and working folk**: carpenters, smiths, carters, fishers, caravan guards. Nobody is royal.

### Elf places and people
- **Elven first-city and root streets (SET05, R05)**: ch46 "Ancient masonry in irregular courtyards, later roots and branch houses above, and public lifts joining actual inhabited levels. Preserve the finished World Tree and its supports." Neighbourhoods: Old ground courtyards, Records and testimony, Root markets, Branch households.
- VISUAL_REVIEW_03: "Tyler accepted flowing carved stone, living wood, hanging gardens and soft Anima light." Reference direction accepted; concept and runtime art still to review.
- **Aerie and flight school** (ch42, ch26, `data/flight_training_landings.csv`): Talae Lorun runs the public aerie; Ishavel Rin is a household courier and landing steward. Ch42: "roof repairs, household baskets, rain collectors, covered porches, landing pennants and willing-mount shelter." Landings: Silver Thread Pool aerie, A Measure of Storm aerie, Surveyors Error.
- Elf cast: King Oren, Queen Saelin, Nimra (Anima caretaker), Leth (archive custodian), Talae Lorun, Ishavel Rin, Sera (lookout), Rella Thorn (Ranger trainer), Amel Root (Wildcaller trainer), Maelin, Eren Moss (managed-grove timber), Sava Leafline (inscriber), Sael Rootwater (field cook). Elf family: Thaelor, Aevira, Lethorin, Saelith.

### Shared rule (ch11 line 41)
"The player silhouette remains clear at maximum normal camera distance. Race anatomy, clothes, hair and gear must share a scale and shading language."

---

## 2. One-line read for each people (INFERRED, for Tyler to approve)

- **Humans: broad, grounded, worked.** Square shoulders, thick forearms and hands, weight low in the legs. Clothes are layered, patched, warm-coloured and practical. They look like people who build, carry and fight for their homes.
- **Elves: tall, vertical, old.** Long lines from crown to heel, narrower waist, longer neck and limbs. Clothes and armour flow in long panels with plant curves. Calm faces, very old eyes. Still strong and martial, never fragile.
- The difference must read **at max camera distance** by outline alone: humans are a block, elves are a blade.

---

## 3. Humans: homeland families and frontier folk

### 3.1 Body type and faces

**Reference: Blizzard on over-proportion for play distance**
- Source: Eurogamer interview with Samwise Didier, via Blizzplanet. https://www.blizzplanet.com/blog/comments/eurogamer_interviews_samwise_didier
- Quote: "That's partly why a lot of our characters are a little bit bigger and over-proportioned, because when you look at it back from how we play, it needs that little bit extra."
- Quote: "we try to keep the detail level a little bit lower – bigger shapes, not as much little dots, nuts and bolts and all that on the metal."
- Use: bigger hands, forearms, shoulders and feet than real life so the body reads from a third-person MMO camera. Fewer, bigger detail shapes on gear.
- Avoid: WoW's cartoon extreme (huge pauldrons, tiny legs). We are 75% believable materials. (INFERRED: push hands/shoulders about 10 to 15% past real, not 50%. Measure against the mannequin work in `docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md`.)

**Reference: Shacknews on Didier's signature shapes**
- Source: https://www.shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art
- The article says he discussed his style of characters with large shoulders, feet and hands. Direct quote from Didier on that page: "It's been a lot of shoulder pads and a lot of work".
- Use: confirms the shoulders-hands-feet trio as the place to spend exaggeration.

**Reference: WoW human male remake (proportion warning)**
- Source: Gameranx on the Warlords of Draenor model update. https://gameranx.com/updates/id/22807/article/world-of-warcraft-warlords-of-draenor-gives-human-males-a-facelift/
- Quote (Chris Robinson, art director): "our goal here was to honor the silhouette and style of the original"
- Quote: "The male Human has long been a source of criticism from some of you for his odd proportions and face geometry."
- Use: a player race's base face and proportions get judged for years. Lock the human base early and carefully (this matches the project's "baseline first" rule).
- Look at: the before/after images on that page; note how the silhouette stayed the same while face planes got cleaner.

**Reference: Kul Tiran humans (a heavier human body)**
- Source: Warcraft Wiki. https://warcraft.wiki.gg/wiki/Kul_Tiran
- Quote: "The humans of Kul Tiras often have a more robust and rugged look than their continental brethren."
- Quote: "They are not biologically different from other humans."
- Quote: "Their clothing is made for harsh weather, with high collars."
- Use: shows one people can carry a **broad, heavy body option** without becoming another species. Good model for our frontier folk: a heavy-build slider, high weather collars, rugged faces.
- Avoid: copying Kul Tiran sea-captain costume, anchors or tricorn shapes.

**Reference: Toriyama on making a plain face read as a hero**
- Source: Shonen Jump March 2003 interview, Kanzenshuu archive. https://www.kanzenshuu.com/press-archive/shonen-jump-march-2003-interview-toriyama-vs-tasutoko/
- Quote: "Well, the face is really plain, so I had to jazz it up."
- Quote: "he didn't look very much like a protagonist, so I changed it to this style."
- Use: the 25% anime touch goes into **hair shape and a strong brow**, not into big cute eyes. A plain human face plus one bold hair silhouette reads as a protagonist.
- Avoid: hair "that can't possibly exist in real life" (his words) for ordinary townsfolk. Save bold hair for the player and heroes; NPCs stay grounded. (INFERRED)

**Reference: Solo Leveling, strength shown through action**
- Source: VFX Voice, "Maximizing the Strength of Anime for Solo Leveling". https://vfxvoice.com/?p=13145822
- Quote (Atsushi Kaneko): "we wanted to make sure that we captured that inexperience and clumsiness in his actions" and "As he becomes stronger, so would his action."
- Use: the human hero's power growth can show in **pose and motion**, not only in bigger armour. Starting family members and the level-1 player stand and move like ordinary workers; later gear and stances add the heroic edge. (INFERRED: ties to `animation-and-feel`.)

Shape notes (INFERRED):
- Head: strong jaw and brow, straight or slightly hooked nose, eyes normal size (anime eye scale no more than about 1.1x real). Stubble and short beards common on men.
- Body: 8 heads tall for the hero (matches the mannequin target). NPCs 7 to 7.5 heads for ordinary folk, so the player stands out.
- Variety: age, weight and build sliders matter more than faces for crowds. Heavy, average and lean builds for both sexes.

### 3.2 Clothing and gear (frontier folk)

**Reference: gambeson (padded cloth armour of common fighters)**
- Source: Wikipedia, Gambeson. https://en.wikipedia.org/wiki/Gambeson
- Quote: "a padded defensive jacket, worn as armour separately, or combined with mail or plate armour"
- Quote: "They were usually constructed of linen or wool; the stuffing varied, and could be, for example, scrap cloth or horse hair."
- Quote: "For common soldiers who could not afford mail or plate armour, the gambeson" (was their armour).
- Use: the core frontier garment. Quilted vertical lines read well at distance and add bulk to the torso (manly mass without plate). Caravan guards (Rovan Pike, Hale Bracer) and early Warrior gear start here.
- Look at: the surviving quilted jackets on that page; note the stitch rhythm and high collars.

**Reference: Rohan in the LOTR films (warm, horse-and-hall people)**
- Source: Wikipedia, Production design of The Lord of the Rings film series. https://en.wikipedia.org/wiki/Production_design_of_The_Lord_of_the_Rings_film_series
- Text on page: Rohirrim design drew on "the Anglo-Saxon artifacts found in the Sutton Hoo burial ship" and Beowulf, with horse and sun motifs; Rohirrim colours brown and green, kept apart from Gondor's silver and black. Quote: "The Gondorians reflect 16th-century German and Italian armour."
- Use: proof that a film can give each human culture **one colour family and one motif family**. For Old Crown Ford: warm browns, moss greens, ochre and rust awnings (canon says "colorful awnings"). Motif family to choose (see open questions).
- Avoid: Rohan's horse heads, gold sun discs and Edoras hall shape. Do not make Old Crown Ford a Rohan copy.

**Reference: Sutton Hoo helmet (real early-medieval craft)**
- Source: Wikipedia, Sutton Hoo helmet. https://en.wikipedia.org/wiki/Sutton_Hoo_helmet
- Quote: "The core of the helmet was made of iron and consisted of a cap from which hung a face mask and cheek and neck guards."
- Quote: "Fluted strips of moulding divided the exterior into panels, each of which was stamped with one of five designs."
- Quote: "Terminal boar heads were gilded, as were the undersides of the eyebrows"
- Use: how real people put **one animal motif** at the ends of a crest and brows, and split a surface into a few framed panels. Good model for human heirloom gear: iron base, a few gilt accents at ends and edges, panels with one local creature motif (INFERRED: a creature from our own canon list, never a boar copy).
- Look at: the reconstruction photo on that page; note how small the gold areas are against the iron.

Material and colour notes (INFERRED):
- Base: wool, linen, leather, iron, oiled timber. Patches, darned elbows, mismatched repair panels (canon "practical patched stone" extends to cloth; Orla "adapt[s] parts" for families who cannot afford new material).
- Palette: warm brown, moss green, ochre, rust red, undyed cream. Iron stays dark and slightly blued; brass and copper only on buckles and family tokens.
- Family keepsakes (canon: letter, small tool, family token) are a natural place for the family crest or mark.

What to avoid for humans:
- Shiny plate knights in early towns, and royal heraldry as official town decoration (canon: no restored kingdom; nobody has "automatic royal authority"). Old-kingdom heraldry belongs in ruins and with the crown movement only (next line).
- Heraldry proposal (INFERRED, PROPOSAL pending Tyler): canon has a lost kingdom (Queen Aveline dies in the capital's fall, `sources/2026-10-16-History-Draft-Timeline-and-Review-Notes.md` line 43) and Corin Ashby's crown movement (`data/npcs.csv` NPC020). So old-kingdom heraldry belongs in ruins and old stonework, worn and broken. Corin's crown movement revives it on banners, armbands and new paint, so its spread is visible. Free towns use their own town marks instead. Recommend this.
- Clean, ironed clothes. Every human garment should show work.
- Cute anime faces, huge eyes, soft round chins on adult men.

---

## 4. Elves: first-city, root streets, aerie and flight school

### 4.1 Body type and faces

**Reference: Tolkien elves and the Jackson film look**
- Source: Wikipedia, Elf (Middle-earth). https://en.wikipedia.org/wiki/Elf_(Middle-earth)
- Quote: elves are "tall, fair of skin and grey-eyed, though their locks were dark, save in the golden house of Finarfin."
- Quote: Tolkien "gave his elves strong links with wild nature." and "Elves live in the wildwood."
- Quote: "Elves are shown as physically superior to Men in eyesight, balance, and aim."
- Quote: "Jackson's Elves resemble those of the 19th-20th century Celtic Revival."
- Use: tall, straight-backed, calm, with perfect balance. Our elves have "Patient Eye" and "Canopy Familiarity" in canon, which fits keen eyes and sure footing. Pose and stance carry this (straight spine, weight on the balls of the feet). (INFERRED)

**Reference: Na'vi, an alien people that still feels human**
- Source: Gizmodo, "Avatar concept designer reveals the secrets of the Na'vi". https://gizmodo.com/avatar-concept-designer-reveals-the-secrets-of-the-navi-5354147
- Quote: "He wanted them to be elegant, slender."
- Quote: "he wanted them to retain a humanoid, human-faced element to them."
- Quote: "designed something with big hands and feet, a big presence that felt really big and strong."
- Source: Slashfilm on early Na'vi designs. https://www.slashfilm.com/2086810/avatar-navi-early-designs-same-problem-james-cameron
- Quote (Cameron): "Everybody was coming back with insectile, amphibious, or fish-like Na'vi designs," and "It was difficult to relate to those."
- Quote (Cameron): "I decided to play more with proportion, scale, color, and pigmentation."
- Quote (Dylan Cole): "Our basic Na'vi formula is to use the performer's mouth and chin almost as-is. And then, we widen the Na'vi eyes and do the leonine nose."
- Use: this is the **best method for our elves**. Keep a human mouth and chin. Change proportion (longer neck and limbs, narrower waist), scale (taller), ears, and maybe skin pattern. Slender but with strong hands and feet so they still look capable and heroic. This also fits the alien woodland (canon ch31 Avatar lead).
- Avoid: blue skin, tails, braid-queue, the Na'vi nose copied as-is, and anything that makes elves look like Na'vi.

**Reference: WoW night elves (tall forest people with a World Tree)**
- Source: Warcraft Wiki, Night elf. https://warcraft.wiki.gg/wiki/Night_elf
- Infobox height "7–8 feet (213 - 244 cm)". Quote: "Their skin turned various shades of violet, and they grew stronger and taller in stature."
- Quote: their culture is "centered around druidism, striving to live in harmony and co-existence with nature and its inhabitants". Darnassus was built "in the boughs of the World Tree Teldrassil."
- Use: shows a game where tall forest elves are **martial and broad-shouldered**, not delicate. That is the right mood for "manly heroic".
- Avoid (important): night elves are the closest existing match to "elves living in a World Tree". Our elves must not get violet skin, antlers, moon goddess imagery, crescent glaives or extreme ear length by default. Canon gives our elves their own story (an older city the tree grew through, archives, Anima channels). (INFERRED)

Shape notes (INFERRED):
- Height: canon rig height is **1.9 m** against the human 1.8 m (`data/asset_requirements.csv` `scale_m`), so about 1.06x. ch13 line 7 allows ±10% inside the elf standard. ch13 line 9 gives each people its own compatible skeleton.
- Head: longer face, high cheekbones, narrow strong jaw, straight nose, slightly wider-set eyes (Na'vi "widen the eyes" idea, mild). Ears pointed and swept back, length a Tyler choice.
- Men: broad shoulders but narrower ribcage and waist than humans; long ropey muscle, not bulk. Beards rare or none (INFERRED; Tolkien elves are mostly beardless in the films; canon silent).
- Age: eternal elves (Oren, Saelin, Maelin) look ageless but **heavy with time**: deeper eye sockets, still posture, grey or silver hair streaks, worn ornaments. Avoid wrinkles as the only age cue.

### 4.2 Clothing, armour and culture motifs

**Reference: Art Nouveau (the elven line language)**
- Source: Wikipedia, Art Nouveau. https://en.wikipedia.org/wiki/Art_Nouveau
- Quote: "natural forms such as the sinuous curves of plants and flowers"
- Quote: "often given by asymmetry or whiplash lines"
- Quote: "slender iron columns like the trunks of trees"
- Quote: "nature makes nothing that is parallel and nothing that is symmetric"
- Quote: designers sought to "unify the architecture, furnishings, and art in the interior in a common style"
- Source: LOTR production design page (above): "The Elves have an Art Nouveau influence that involves leaves and flowers." Rivendell is described as "a cross between a Japanese Temple and Frank Lloyd Wright."
- Use: one curve language across elven clothes, armour, furniture and the carved stone of the first city. This fits Tyler's accepted "flowing carved stone, living wood, hanging gardens and soft Anima light". Look at the Horta and Guimard examples on the Art Nouveau page: the stair railings and Metro entrances show plant curves in metal.
- Avoid: Rivendell's exact gazebo roofs and the Lothlórien flet platforms.

**Reference: LOTR elven armour as made (scale and leaf)**
- Source: Alleycatscratch costume research page (fan costume study, not official; treat as fan observation). https://alleycatscratch.com/lotr/Elf/ElfArmor/Third.htm
- Quote (on scales): "The little scales are little diamond shapes with slightly rounded edges."
- Quote: "They're an auroa-bronze in color."
- Quote: "Note even here the leaf motif is used as the gauntlet is in shaped pieces"
- Quote: "Per the Weta team, these change based on which house the elf is from."
- Use: elven armour can be **overlapping leaf-shaped plates and small scales** rather than flat plate. Variation by house gives different families in the first city their own trim. Warm bronze reads against the cool canopy green.
- Avoid: the exact Helm's Deep elf helmet crest and bronze curved scale pattern.

**Reference: Rivendell vs Lothlórien costume split (Ngila Dickson)**
- Source page (search only, not opened in full): NZ On Screen Ngila Dickson interviews, https://www.nzonscreen.com/interviews/ngila-dickson-2013. Searched excerpt (via a Ranker page, unverified): "With the elves, I wanted the Rivendell elves to feel different to the Lothlorien elves." **Unverified; do not cite until the page is opened.**
- Use: supports giving our **old ground city** and **branch households / aerie** different costume families.

Culture split inside the elves (INFERRED, all from canon layers):
- **Old ground city and court (Oren, Saelin, Leth, archive):** long robes and coats in heavy fabric, stone-grey and deep green with pale gold or bronze trim. Carved stone motifs (older, more geometric curves). Formal, layered, slow.
- **Root markets and caretakers (Nimra, Eren Moss, Sava Leafline):** practical robes with tucked sleeves, aprons, tool rolls, Anima-glow lanterns or vials. Living-wood buttons and clasps.
- **Branch households and aerie (Talae Lorun, Ishavel Rin):** short fitted jackets, wrapped legs, flying harness, wind goggles or eye shades, gloves with reinforced palms, basket straps. Bright landing pennant colours as accents (canon "landing pennants"). Weathered by wind and rain (canon "rain collectors", "roof repairs"). These are the most heroic-practical elves and the best place for the manly direction.
- **Field elves (Rella Thorn Ranger, Amel Root Wildcaller, Sera lookout):** hooded cloaks, leather and leaf-scale, earthy colours, close to frontier humans so mixed towns still feel like one world.

Material and colour notes (INFERRED):
- Fabrics: fine wool, silk-like weaves, felted leaf fibre. Metals: bronze, pale gold, some silver. Living wood and carved stone fittings.
- Palette: deep canopy green, stone grey, cream, bronze, with soft **teal** Anima glow only on caretaker gear and city lights (TARGET.md "soft Anima light"; teal = Anima is Tyler's decision in `studio/DECISION-LOG.md`; keep glow small so it does not bury combat cues, ch11). One meaning per glow: no violet or cyan glow on elves, because it would read as something other than Anima.
- Anima light on clothes: thin lines or small inlays, never full glowing suits.

What to avoid for elves:
- Fragile, girlish or androgynous men. Elves are graceful **and** dangerous.
- Huge sparkly anime eyes, pastel hair everywhere, frills.
- Copying night elves, Na'vi or Jackson elves directly (see each item above).
- A full elven "superior" look in every role. Canon: "no exclusive access to the World Tree", and King Oren's pride is a flaw, not a style everyone shares.

---

## 5. How humans and elves differ at a glance (INFERRED summary)

- Outline: human = block (wide shoulders, wide stance). Elf = blade (tall, tapered, long coat or cloak tails).
- Line: human = straight seams, quilting, rectangles, patches. Elf = curves, leaf overlaps, asymmetric trim.
- Colour: human = warm earth with a bright awning accent. Elf = cool green and grey with bronze and a small Anima glow.
- Metal: human = dark iron with brass touches. Elf = bronze and pale gold leaf plates.
- Face: human = strong jaw, stubble, normal eyes. Elf = long face, high cheeks, beardless, slightly wider eyes, pointed ears.
- Motion (for the animation pass): human = grounded, heavy steps. Elf = light, balanced steps.

---

## 6. How this fits the house style

- **75% bold shapes and real light:** real cloth (gambeson quilting, wool, leather) and real metal (iron, bronze) take light believably. Didier's "bigger shapes, not as much little dots" keeps gear readable and cheap on the RTX 4060.
- **25% manly heroic anime:** the anime part lives in hair shape, strong brows and jaw, clean face planes and heroic poses (Toriyama "jazz it up" through hair; Solo Leveling growth through action). Not in eye size or cuteness.
- **Alien ancient woodland:** elves use the Na'vi method (human face core, alien proportion and pattern) so they belong to an alien world while staying relatable.
- **Readable play wins:** both peoples must be told apart by outline at max camera distance (ch11). Anima glow stays small.
- **One scale and shading language (ch11):** humans and elves share one bone-naming standard (each people has its own compatible skeleton, ch13 line 9), one PBR shading setup and one detail density; difference comes from bone scale, head mesh and costume shape.

---

## 7. Where Tyler may not be thinking yet (INFERRED)

1. **Root bodies.** The human base feeds orcs and Fish-folk; the elf base feeds Dragonites (canon lineage). Lock the human and elf bases first and design them to stretch into those peoples later. This saves rework.
2. **Women of each people.** The manly direction is set for men. Women need a matching "heroic, strong, not cute" rule (Orla the smith, Elda the leader, Talae the flightkeeper, Queen Saelin). Needs a Tyler call.
3. **Ears vs helmets and hoods.** Long elf ears clip through helmets and hoods. Decide ear length before any helmet is modelled, and whether helmets have an ear-slot variant or hide ears.
4. **Height.** Canon sets elves at 1.9 m and humans at 1.8 m. Taller elves still change animation reach, door heights, mount saddles and camera framing; test it in the greybox lineup.
5. **NPC crowds.** Old Crown Ford and the root markets need many NPCs. A small kit (2 bodies x 3 builds x face/hair swaps x costume layers) is cheaper than unique NPCs. Plan it now.
6. **Age reads.** Eternal elves vs young elves, and old humans like Old Tobin and Gale. Pick age cues per people.
7. **Skin tones.** Canon is silent. Decide the human range and the elf range (natural only, or a faint alien tint for elves).
8. **Human heraldry.** The name "Old Crown Ford", Queen Aveline's fallen capital and Corin's crown movement suggest a lost-kingdom symbol. Recommended (PROPOSAL pending Tyler): old-kingdom heraldry in ruins, revived by the crown movement; free towns get town marks. See section 3.2.
9. **Character creator vs family.** Canon says the family must "fit the chosen origin", and `data/origins.csv` starts all seven origins at the same woodland homestead. If the player is an elf, Thaelor's elven family lives there. Recommended (PROPOSAL pending Tyler): one shared house, with per-origin family props. See the architecture file, section 2.1.
10. **Class gear per people.** Warrior gear on an elf should still look elven. Decide whether armour sets have a per-people trim pass or one look for all.

---

## 8. Open questions for Tyler

1. Elf ear length: short (Jackson film style), medium, or long (WoW style)? Affects helmets.
2. ~~Elf height vs human~~ Answered by canon: elf rig 1.9 m, human 1.8 m (`data/asset_requirements.csv`). Still open: the female offset.
3. Do elf men have beards ever (old elves only, never, sometimes)?
4. Do elves get any non-human skin tint or skin pattern (Na'vi-style faint pattern), or natural tones only?
5. Women of both peoples: confirm "heroic, strong, practical, not cute" as the rule?
6. Human motif family for Old Crown Ford and the homestead: a local creature, or a tree or leaf mark? (The old-crown mark is recommended for ruins and the crown movement only, section 3.2.)
7. Homestead per origin: recommended one shared woodland house built from the same Teral snap kit players use for their own homes, with per-origin family props (PROPOSAL pending Tyler; architecture file Q1b).
8. Heavy-build sliders for humans (Kul Tiran-style option) in the character creator: yes or no?
9. Elf court colours (stone grey and bronze) vs aerie colours (pennant brights): agree the split?
10. Canon gap: no canon text on clothing, hair or ears for any people. These answers should go into a new dated decision record when Tyler picks.

---

## 9. Sources (pages opened this session)

1. Wikipedia, Production design of The Lord of the Rings film series. https://en.wikipedia.org/wiki/Production_design_of_The_Lord_of_the_Rings_film_series
2. Wikipedia, Elf (Middle-earth). https://en.wikipedia.org/wiki/Elf_(Middle-earth)
3. Blizzplanet, Eurogamer interviews Samwise Didier. https://www.blizzplanet.com/blog/comments/eurogamer_interviews_samwise_didier
4. Shacknews, Samwise Didier discusses the history of Warcraft's art. https://www.shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art
5. Engadget, The Art Design of WoW (2007; only general: "what sets WoW apart is the more stylized look of the characters"). https://www.engadget.com/2007-10-31-the-art-design-of-wow.html
6. Gameranx, Warlords of Draenor human male facelift. https://gameranx.com/updates/id/22807/article/world-of-warcraft-warlords-of-draenor-gives-human-males-a-facelift/
7. Warcraft Wiki, Kul Tiran. https://warcraft.wiki.gg/wiki/Kul_Tiran
8. Warcraft Wiki, Night elf. https://warcraft.wiki.gg/wiki/Night_elf
9. Gizmodo, Avatar concept designer reveals the secrets of the Na'vi. https://gizmodo.com/avatar-concept-designer-reveals-the-secrets-of-the-navi-5354147
10. Slashfilm, Early designs for Avatar's Na'vi. https://www.slashfilm.com/2086810/avatar-navi-early-designs-same-problem-james-cameron
11. Kanzenshuu, Shonen Jump March 2003 Toriyama interview. https://www.kanzenshuu.com/press-archive/shonen-jump-march-2003-interview-toriyama-vs-tasutoko/
12. VFX Voice, Maximizing the Strength of Anime for Solo Leveling. https://vfxvoice.com/?p=13145822
13. Wikipedia, Art Nouveau. https://en.wikipedia.org/wiki/Art_Nouveau
14. Wikipedia, Gambeson. https://en.wikipedia.org/wiki/Gambeson
15. Wikipedia, Sutton Hoo helmet. https://en.wikipedia.org/wiki/Sutton_Hoo_helmet
16. Alleycatscratch, LOTR Third Age elven armour (fan costume research, not official). https://alleycatscratch.com/lotr/Elf/ElfArmor/Third.htm

Not opened (403 or search-only; do not cite as read): Weta Workshop Design Studio ArtStation, Two Towers concept design (https://wetaworkshopdesignstudio.artstation.com/projects/GaNGx4, returned 403); NZ On Screen Ngila Dickson interviews (search excerpt only).

Gaps still to research: a primary interview on Naruto/Boruto or Jujutsu Kaisen male character design (none found this pass); Avatar: Frontiers of Pandora character art breakdown; Weta's official LOTR/Hobbit Chronicles text on elven and Lake-town costume (book, not online).
