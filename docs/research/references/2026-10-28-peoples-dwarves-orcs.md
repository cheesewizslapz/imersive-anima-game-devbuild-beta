# Reference pack: dwarves and orcs (peoples, bodies, faces, armour, culture)

Date: 2026-10-28. Status: research only. Nothing here is built or tested. Every number marked INFERRED is a provisional starting point for a mannequin test, not a decision.

Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes + real light, 25% manly heroic anime appeal; readable play wins).
House rule for every reference below: it teaches shape language, scale or material logic. We copy no design, symbol, name, costume or face one to one.

---

## 1. Canon this pack must serve

Canon is `docs/review/full-game-design/`. These are the canon facts the references must fit. Nothing new is added to lore here.

### Dwarves
- **Origin:** "Sustained gateway-era exposure altered gnome lineages; deeper work led to the mountain kingdom." (`data/peoples.csv` PEOPLE03; ch06). History source: "Some gnomes became broader, stronger, and more resilient." (`sources/2026-10-16-World-History-to-Game-Opening.md`). Dwarves and gnomes still share language and family.
- **Aptitude / trait:** Deepworker (Mining and Smithing 3% faster); Steady Frame (5% knockback resistance). (`data/peoples.csv`)
- **Body scale:** dwarf rig 1.4 m; gnome 1.1 m; human 1.8 m; goblin 1.2 m. (`data/asset_requirements.csv`, `scale_m`). Each people gets its own compatible skeleton; no universal skeleton (ch13).
- **Region:** R07 East Range Underways, levels 65-70, anchor `dwarf_great_gate`, colour `#ae896c`, "mountain capital, engineering archive and deep descent" (`data/regions.csv`). Kingdom name is still open (ch53).
- **Architecture (approved 2026-10-17):** Rings of Power Khazad-dum for the inhabited interior, The Hobbit Erebor for the gate and giant guardian statues (ch53; `data/race_city_visual_review_queue.csv` VISUAL_REVIEW_04). Dwarven work = "precise geometric carving and large engineered interior networks" (ch53). Ch11: "Dwarven spaces show loads, joints, vents and work routes, with small ancestral fittings beside later heavy tools."
- **Settlement SET07** East Range civic interior: gate reception, Brannoch commitments hall, mixed ancestral workshop, public forge market, engineering record room, crew dispatch floor, safe lower lift, small refuge windows (`data/settlements.csv`).
- **Named dwarves:** Ketta (artisan, R01, "Touches a joint before she trusts a description of it"), Brannoch (clan leader, R07, "Counts a commitment in workers, carts and dates"), Dessa Flint (materials merchant), Torren Basalt (equipment merchant, "Uses a worn sample coat to demonstrate coverage before ornament"), elder Dorran (history). (House Storn is **Asgardian**, not dwarven: `data/npcs.csv` NPC023 High Lord Varrek, Head of House Storn, R10. It lives in the dragonites-others file.) Origin household: Bera, Dovran, Kerrik and Vela Stonewake (`data/npcs.csv`).
- **History role:** dwarves forged Mother Sentinel's body and armour, and "designed locks within a dormant volcano in the Fire Region" (World History source). Dwarves "preserve engineering experiments" (ch16).
- **Guardrail (ch53):** reference images "do not add Tolkien gods, mithril, dynasties or a Balrog to our story."

### Orcs
- **Origin:** "A cruel human warband changed through the demon release; descendants inherit pressure, not inevitable cruelty." (`data/peoples.csv` PEOPLE06). History source: "Anima amplified the aggression and domination already practiced by their leaders." and later "Others protected families, traded, challenged a chief's cruelty, or left to build a different life."
- **Aptitude / trait:** Iron Nerve (5% shorter fear-like control); Hard Country (Hunting field prep 3% faster; "no forced aggression mechanic").
- **Body scale:** orc rig 2.05 m (`data/asset_requirements.csv`).
- **Region:** R09 Fire Country, levels 71-96, anchor `orc_hold`, colour `#c3785f`, "orc choices, refuge defense and demon rescue" (`data/regions.csv`). Resources: Mining, Smithing, Firemaking, Alchemy, Anima Tending, Hunting (`data/regional_resource_tiers.csv`).
- **Architecture (Tyler, 2026-10-18):** "huge gates, heavy fortifications, ominous martial presence and Lord of the Rings references. Preserve transformed human ancestry, Gorrum faction and individual agency." (VISUAL_REVIEW_06). Ch59: "formidable volcanic plateau fortifications and huge gates, LOTR reference; avoid treating every individual as an enemy."
- **Settlement SET09** Fire-country hold: "tepui and ash-country approaches", "covered lanes and safe public routes"; blocks: hold courtyard, Gorrum command room, Mazka refuge office, Rusk signed reserve, Nara workshop, household market, public stable, outer-route dispatch (`data/settlements.csv`, `data/settlement_blocks.csv`).
- **Named orcs:** Mazka (refuge leader, "Checks water and names before counting weapons"), Gorrum (war leader, force-first rival, "Tests a strap rather than admit uncertainty"), Rusk (quartermaster, "Counts sacks before and after every speech"), Nara Ashstep ("A former warband smith who chose refuge work"), Osk Reedhand (R01, left a conquest band, timber worker). Origin household: Nemi, Rovek, Tazren, Ulvai (roadside diaspora household).
- **Guardrail (ch11):** the demon redesign uses Tyler's orange-warrior mask; "do not infer a new player ancestry from a shared mask motif."

---

## 2. Dwarves

### 2.1 What a dwarf should read as
A short, very wide, load-bearing engineer-warrior. At game distance the read is: big head and beard block, shoulders almost as wide as a human's, short thick legs, huge hands and boots, and armour that looks *assembled*: rivets, joints, straps, hinges. Proud, practical, a bit of a "work crew" swagger. Heroic, not comic.

### 2.2 Proportions and silhouette

Reference: Richard Taylor (Weta Workshop), Collider interview — https://collider.com/richard-taylor-the-hobbit-interview
- "a dwarf ... is averaging about a five-to-one head-to-body ratio."
- "give the impression that they have a larger head to a more truncated and stout body"
- "the signature silhouette, and then the details that make them individuals amongst the group"
- "Every weapon has to carry its own signature style look and treatment."

Reference: Gizmodo, Hobbit production notes — https://gizmodo.com/massive-secrets-of-the-hobbit-revealed-5954767
- Bob Buck (costume) called the dwarves' look "blokey" and "almost like a biker gang in a way."
- Taylor on one bold design: "Some will argue, I have no doubt, that we fell off the knife edge."

Reference: Kate Hawley (Rings of Power costume designer), via CBR — https://www.cbr.com/rings-of-power-studied-lotr-dwarves-clothes/
- "What is their physicality in this world and their body shape?"
- "It was a proportional exercise. And then inside formed the external of the costume."
- The article (its words, not hers) says the team gave dwarves "oversized armor" and lowered "outfits' waistlines" to make them read shorter.

What we take (INFERRED, test on the mannequin):
- **Height 1.4 m (canon).** About 4.5-5 heads tall, following Taylor's 5:1. That gives a head of roughly 0.26-0.28 m, larger than a human head (~0.23 m). Test both ends; pick in-engine at the play camera.
- **Shoulders (INFERRED):** the human mannequin shoulder is 2.72 H x 0.225 m = about 0.61 m. A dwarf at about 0.55-0.60 m is 90-98% of human width on a body 78% as tall, so very broad for its height (about 0.39-0.43 of height vs 0.34 for the human). Width is the dwarf's power read.
- **Low waistline, short legs:** belt sits low; legs are about 2 heads. Big boots, big hands (hand length close to a human's).
- **Each named dwarf gets one signature silhouette piece** (Taylor's method): Brannoch a ledger-and-seal mantle, Ketta a tool harness, Torren a sample coat, etc. These are suggestions to review, not canon.
- **Width over ornament:** Hawley's "inside formed the external" means build the body block first, then the armour on top of it. This matches our mannequin-first plan.

Avoid: the 13 Hobbit dwarves' exact hair and beard designs, Erebor's crest and runes, WoW Ironforge's bronze/gold beard-braid look, toy-like chibi dwarves. No "short drunk comic relief" default.

### 2.3 Faces and hair (manly heroic anime touch)
- Big brow, broad nose, deep-set eyes, heavy cheekbones. Clean, large face planes so the anime 25% reads (bold eye shape, clear brow line), not wrinkly realism.
- Beards are a shape mass, not strands: treat beard as 2-4 big sculpted locks with clasps. Clasp shapes use our own geometric dwarven pattern (see 2.5).
- INFERRED anime cue: Solo Leveling / Jujutsu Kaisen style hard shadows and sharp eye lines on a stocky face. Use for appeal, never copy a character.
- **Female dwarves (Ketta, Dessa, Bera, Vela):** canon does not say whether they have beards. See open question Q3.

### 2.4 Armour, gear and weapons
The canon motifs are "loads, joints, vents" and "small ancestral fittings beside later heavy tools" (ch11), "coverage before ornament" (Torren), and dwarves built Mother Sentinel's body.

Real-history references (shape and construction logic only):
- Plate armour, Wikipedia — https://en.wikipedia.org/wiki/Plate_armour : "A complete suit of plate armour ... would weigh around 15–25 kg"; "The wearer remained highly agile and could jump, run and otherwise move freely." Use: heavy-looking dwarf plate must still animate fast. Steady Frame is about stance, not slowness.
- Brigandine, Wikipedia — https://en.wikipedia.org/wiki/Brigandine : "a garment typically made of heavy cloth, canvas, or leather" with "small oblong steel plates riveted to the fabric." Use: work-crew armour for crafters and merchants: cloth or leather coat with rows of rivet heads showing.
- Richard Taylor on Warcraft armour, Slashfilm — https://www.slashfilm.com/538710/richard-taylor-warcraft-interview/ : "you can't allow the design of the armor to overwhelm the performance of the actor." Use: arm and shoulder plates must leave the elbows and neck free for our attack animations.

Shape notes:
- **Armour grammar:** thick rectangular plates, bevelled edges, big visible hinges and rivet rows, vents or slots on chest and helmet (heat from forge work), geometric bands of inlay. Plates overlap like engineered panels, not like scales.
- **Ancestral gnome fittings:** small, fine, older parts (buckles, a gauge, a tiny hinge) set into big later plate. Two scales of craft on one piece is the dwarven signature in our world.
- **Helmets:** heavy, flat-topped or squared, with a deep face guard and a beard opening. No horns by default (horns belong to other cultures' read; see Q5).
- **Weapons:** hammers, mattocks, heavy axes, crossbow-like engineered launchers if a class uses them. Heads are big and blocky; hafts are short and thick. Each has a mechanical detail (counterweight, locking ring).
- **Materials:** native stone colours (canon R07 `#ae896c` warm stone/bronze), dark iron, worn brass, leather, small crystal or Anima highlights (ch53: "controlled metal/crystal highlights"). Leather reads as leather, metal as metal (Diablo IV's art team: "Leather can look like leather, metals like metals", https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021).
- **Colour:** warm stone, iron grey, brass, one clan accent colour per clan (Brannoch's clan first) — accent colours to be set by Tyler.

Avoid: mithril-silver glow, Durin-style crown and sun-and-stars symbols, Erebor ravens, WoW dwarf gryphon riders, Norse rune lettering copied from real scripts. Avoid fine filigree that turns to noise at play distance.

### 2.5 Culture motifs (from canon behaviour, INFERRED as visuals)
- **Ledgers and commitments:** Brannoch counts "workers, carts and dates"; his clan inherited wartime ledgers. Motif: tally marks, seal plates, ledger-chains worn as status.
- **The maker's plate:** Ketta: "I have space on the maker's plate. Put every name on it." Motif: armour and tools carry a small stamped maker plate with several names. A strong, original, readable dwarven sign.
- **Joints:** Ketta touches joints; dwarven spaces show joints. Motif: exposed, beautiful joints on armour and buildings.
- **Geometric carving** (ch53), distinct from Dragonite sculptural forms.

### 2.6 Architecture links (already canon, listed so armour and buildings match)
- Khazad-dum interior (Weta FX): https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power — look at levels, bridges, warm home lights, waterfalls.
- Erebor gate replica (Weta Workshop): https://www.wetanz.com/us/front-gate-to-erebor — look at the huge recessed door and guardian figures; our guardians must be our own dwarves.
- Ramsey Avery ADG presentation (canon source): https://assets.adg.org/media/submissions/2022-12-09_15-59-28/2022_RamseyAvery_The_Lord_of_the_Rings_FINAL_221209.pdf
- Armour should reuse the city's geometric bands so a dwarf standing in a hall looks "from here".

---

## 3. Orcs

### 3.1 What an orc should read as
A huge, broad, martial people descended from transformed humans. At game distance: very wide shoulders, big hands and forearms, heavy jaw, strong brow, upright heroic posture (not hunched beasts). Two clear social reads in the same people: **Gorrum's force-first warband** (ominous, armoured, banners) and **Mazka's refuge people** (work clothes, water and roofs, tools). Heroic and dangerous, but readable as persons.

### 3.2 Proportions and silhouette

Reference: Samwise Didier (Blizzard art director), Shacknews — https://shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art
- "It's been a lot of shoulder pads and a lot of work"
- The article (author's words) credits his style with big shoulders, feet and hands. Use: exaggerate the extremities so the read survives distance and a busy fight.

Reference: ILM, Warcraft (2016) — https://www.ilm.com/vfx/warcraft/
- "The number one challenge for this film was breathing life into the orcs."
- "facial motion capture to make sure the emotion and performances from the actors came through"
- "There was wide variety – and lengths – to create, with intricate braids, beards, and furs."

Reference: Duncan Jones (director), PCGamesN — https://www.pcgamesn.com/world-of-warcraft/see-the-warcraft-movies-take-on-orgrim-doomhammer-weve-gone-beyond-the-point-where-these-are-just-creatures
- "We've gone beyond the point where these are just creatures in movies,"
- Use: our orcs must act and emote like people. This fits canon ("not inevitable cruelty").

What we take (INFERRED, test on the mannequin):
- **Height 2.05 m (canon).** About 7.5-8 heads, head ~0.26-0.27 m (heavier skull than a human, not a giant head).
- **Shoulders (INFERRED):** ~0.70-0.75 m, clearly wider than the human mannequin's ~0.61 m (2.72 H x 0.225 m), about 115-123%; plain height scaling alone would give ~0.69 m. A strong chest-to-waist taper for the manly heroic read (Dragon Ball Z / Solo Leveling body taper, INFERRED).
- **Hands and forearms:** oversized, ~1.2x human. Feet broad.
- **Posture:** upright and proud for refuge and diaspora orcs; Gorrum's fighters lean forward with a combat stance. Never the hunched Moria-orc read for ordinary NPCs.

Avoid: WoW green skin plus big lower tusks plus spiked pauldrons as a package (that is the Warcraft orc; see Q1-Q2). Avoid Peter Jackson's grey rotting-skin Mordor orcs for ordinary people.

### 3.3 Faces, skin, hair
- Transformed humans: keep human eye shape and expressive brows (ILM's lesson: emotion must come through). Heavier jaw, broad nose, thick neck.
- **Tusks:** ILM had to adapt a dedicated tusk deformer to make faces talk (reported by CinemaBlend/Slashfilm search results; not opened). For us: big tusks block mouth shapes and dialogue animation. INFERRED recommendation: small lower canines, larger only on some individuals. See Q2.
- **Skin:** canon is silent. See Q1.
- **Hair:** ILM highlights "braids, beards, and furs". Strong hair shapes (topknots, shaved sides, heavy braids) give the anime 25% appeal and individual silhouettes. Keep shapes chunky.
- **Anima mark (INFERRED, needs Tyler):** "volatile capacities" from the demon release could show as faint ember lines in the skin when they fight. Must not look like the demon mask motif (ch11 guardrail).

### 3.4 Armour, gear and weapons

Reference: Matt Appleton (LOTR orc costumes), via alleycatscratch — https://alleycatscratch.com/lotr/Nasty/Orcs.htm
- "The Orcs had been fighting, living and sleeping in their clothes for years"
- "pillaged op-shops in the Wellington region for jackets, coats and furs"
- Use: layered, lived-in clothing under the armour for Gorrum's warband. Their gear has a history.

Reference: Lamellar armour, Wikipedia — https://en.wikipedia.org/wiki/Lamellar_armour
- "Lamellar armour is a type of body armour made from small rectangular plates"
- "which are punched and laced together, typically in horizontal rows"
- "lamellar restricted the user's movements much less than scale armour"
- Use: orc armour is built from rows of laced plates and straps. This matches Gorrum's habit ("Tests a strap rather than admit uncertainty") and the Hunting trait (hide lacing). Laced rows also read very differently from dwarven riveted panels — a clean culture split.

Reference: Diablo IV art team — https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021
- Nick Chilano: "silhouettes need to stand out"
- Arnaud Kotelnikoff: "Diablo IV is intended to have a look that is grounded in reality"
- Use: grounded materials (blackened iron, hide, bone, heat-scarred leather) with strong, simple silhouettes. Diablo darkness for Gorrum's warband only.

Shape notes:
- **Warband (Gorrum):** dark forged iron lamellar, big but practical shoulder plates (Didier), heavy layered hide, tall banners, war paint. Recommended (INFERRED, PROPOSAL pending Tyler): **earned marks** (a scar-line, a clasp or a painted sign given for a deed) instead of brands by unit. Canon says orcs inherit "pressure, not inevitable cruelty" and run a refuge, so marks should tell a person's own story and can be kept, changed or put aside when an orc leaves the warband. Helmets with tall crests for officers. Ominous, but clean shapes, not spike clutter.
- **Refuge (Mazka, Rusk, Nara):** brigandine-style work coats, aprons, water skins, ropes, roof tools, ledgers (Rusk). Weapons carried but stowed. Warmer cloth colours.
- **Diaspora / woodland (Osk, Nemi family):** human-style woodland work clothes cut for orc bodies; one family heirloom piece from the old warband, chosen or rejected.
- **Weapons:** heavy cleaver-swords, big axes, spears and glaives, recurve bows for hunting. Big, simple heads, thick grips sized for big hands.
- **Materials:** blackened iron, hide, bone, ash-stained cloth, ember-lit glass or Anima-fired metal (Firemaking, Alchemy). Colour: canon R09 `#c3785f` (ember clay), soot black, bone, deep red accents. INFERRED.

Avoid: Uruk-hai white-hand symbol, Mordor's eye, Horde red-and-black banner and Horde symbol, WoW orc clan names and totems, Warhammer orks' crude humour. Avoid making every orc armoured; canon says most are not enemies.

### 3.5 Places (already canon; listed so the armour fits the land)
- **Tepui plateau:** Wikipedia — https://en.wikipedia.org/wiki/Tepui : "table-top mountains or mesas"; "sheer blocks of Precambrian quartz arenite sandstone that rise abruptly from the jungle"; summits "present cool temperatures with frequent rainfall". Use: the hold sits on flat-topped cliff mountains; wind and rain shape covered lanes (canon SET09 "wind-sheltered courts"). Note our version is volcanic and ash-country, not sandstone.
- **Huge gates and fortifications (LOTR):** Tyler picked LOTR. INFERRED: the Black Gate and Minas Morgul are the obvious film touchstones for "ominous martial presence". Use their scale and repetition only; our gate must use laced/strapped construction and our own banners.
- **Weta Workshop Uruk-hai helm products** (from search results, not opened): https://www.wetanz.com/eu/uruk-hai-captains-helm — look only at how officer crests show rank. Do not copy the helm.

---

## 4. How this fits the house style
- **Bold shapes first (75%).** Both peoples are defined by body blocks (dwarf: wide and low; orc: tall and very wide) and one construction grammar each: **dwarves rivet and hinge, orcs lace and strap.** That split is readable at any distance and is ours, not a franchise's.
- **Real light and materials.** Stone, iron, brass, hide and cloth must behave like the real thing under the same light rig as the forest. No painted finish (ch59).
- **Manly heroic anime (25%).** Clean face planes, strong brows and jaws, big hair and beard shapes, hard-edged eyes, heroic body taper. Not cute, not chibi.
- **Readable play wins.** Armour never hides the elbow, neck or the attack tell. Orc enemy vs ally must be readable by costume grammar plus nameplate, never by skin colour alone (ch11 accessibility: no meaning by colour only).
- **Canon guardrails.** No Tolkien gods, mithril or Balrog; no demon mask on ordinary orcs; transformed-human ancestry and individual choice stay visible.

---

## 5. Things Tyler may not have thought about yet
1. **One homestead, three heights.** All origins start at the woodland family homestead (`data/origins.csv`). An orc family (2.05 m) and a dwarf family (1.4 m) live there. An Asgardian family (2.1 m) too. With ch13's ±10% inside each people, doors, beds, tables, chairs and camera framing in the homestead must work from about 1.26 m (shortest dwarf) to 2.31 m (tallest Asgardian), or the house needs per-origin variants. Cheapest: one house with tall doors and per-origin furniture props (see the architecture file, section 2.1).
2. **Equipment fit across five body sizes.** Canon allows wearing another people's cut with a "soft fit warning". Every armour piece then needs dwarf, human-ish and orc fits at least. This multiplies the armour budget by about 3. Decide early which pieces get bespoke fits.
3. **Camera and capsule.** A 1.4 m dwarf and a 2.05 m orc in third person need different camera heights, or the dwarf sees only boots and the orc blocks the screen. Same for melee reach: weapon length must scale with arm length so hit boxes stay fair.
4. **Tusks cost animation time.** ILM needed a special deformer. Big tusks mean extra mouth work for every talking orc NPC.
5. **The dwarves built the volcano prison.** It sits in the Fire Region, the orcs' land. The prison locks can share the dwarven riveted, geometric grammar, so the player sees dwarven work inside orc country. That is a free story-through-art beat.
6. **Gnome kinship.** Dwarves are changed gnomes. Small gnome fittings on dwarven gear (ch11) are the visual proof. Gnome and goblin looks (Tilli, Snig) are not in this pack and need their own pass.
7. **Mannequin first.** The current mannequin work is human. Dwarf and orc proportion sheets (front/side, head count) should be approved before any armour is modelled, per the baseline-first rule.

---

## 6. Open questions for Tyler (canon is silent)
- **Q1 Orc skin colour.** Options: (a) human skin range with an ash or ember undertone (best fits "transformed humans"; low cost); (b) green (reads as Warcraft; risk of copying); (c) grey (reads as LOTR Mordor; reads as evil). Recommend (a).
- **Q2 Orc tusks.** Options: (a) small lower canines for most, large for a few; (b) big tusks for all (strong read, high animation cost); (c) none. Recommend (a).
- **Q3 Female dwarf beards.** Options: (a) beards optional in character creation; (b) all dwarves bearded; (c) no beards on women, braids and side-locks instead. Needs Tyler; it changes Ketta, Dessa, Bera and Vela.
- **Q4 Orc Anima marks.** Should the demon-release transformation show on the body (ember lines in combat), or stay invisible? Must stay clearly different from the demon mask motif.
- **Q5 Horns and helmet crests.** Should dwarves have any horned helmets? Recommend no; keep horns for nobody or for one specific culture.
- **Q6 Clan colours.** Brannoch's clan and Gorrum's warband need accent colours and a sign each. (House Storn is Asgardian; its colour question moved to the dragonites-others file.) Tyler to pick, or approve proposals.
- **Q7 Kingdom name.** Ch53 says the dwarven kingdom name is still open. Inscriptions and banners need it.
- **Q8 Orc gate reference.** "LOTR reference" — which gate or fortress exactly (Black Gate, Minas Morgul, Isengard)? Tyler picks one image so we can quote it.

---

## 7. Sources
Pages opened and quoted for this pack (2026-10-28):
1. Collider, Richard Taylor interview — https://collider.com/richard-taylor-the-hobbit-interview
2. Gizmodo, Hobbit production notes — https://gizmodo.com/massive-secrets-of-the-hobbit-revealed-5954767
3. CBR, Rings of Power dwarves costumes (Kate Hawley) — https://www.cbr.com/rings-of-power-studied-lotr-dwarves-clothes/
4. Shacknews, Samwise Didier — https://shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art
5. ILM, Warcraft — https://www.ilm.com/vfx/warcraft/
6. PCGamesN, Duncan Jones on Warcraft orcs — https://www.pcgamesn.com/world-of-warcraft/see-the-warcraft-movies-take-on-orgrim-doomhammer-weve-gone-beyond-the-point-where-these-are-just-creatures
7. Slashfilm, Richard Taylor on Warcraft — https://www.slashfilm.com/538710/richard-taylor-warcraft-interview/
8. Alleycatscratch, LOTR orcs (Matt Appleton quotes) — https://alleycatscratch.com/lotr/Nasty/Orcs.htm (fan archive; quotes attributed to a Massey News interview)
9. Blizzard, Diablo IV quarterly update June 2021 — https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021
10. Wikipedia, Lamellar armour — https://en.wikipedia.org/wiki/Lamellar_armour
11. Wikipedia, Plate armour — https://en.wikipedia.org/wiki/Plate_armour
12. Wikipedia, Brigandine — https://en.wikipedia.org/wiki/Brigandine
13. Wikipedia, Tepui — https://en.wikipedia.org/wiki/Tepui

Tried but not read: Awards Radar Kate Hawley interview (no dwarf quotes on the page); Met Museum arms-and-armor FAQ (HTTP 429); Tensura wiki High Orc (HTTP 402). Anime examples (Dragon Ball Z, Solo Leveling, Naruto/Boruto, Jujutsu Kaisen, Slime) were not opened for this pack; uses of them above are marked INFERRED.

Canon links already in ch53 (not re-opened): Weta FX Rings of Power article, Weta Workshop Erebor gate replica, Ramsey Avery ADG presentation.

Canon files used: `data/peoples.csv`, `data/regions.csv`, `data/origins.csv`, `data/settlements.csv`, `data/settlement_blocks.csv`, `data/npcs.csv`, `data/asset_requirements.csv`, `data/regional_resource_tiers.csv`, `data/race_city_visual_review_queue.csv`, ch06, ch11, ch13, ch16, ch53, ch59, `sources/2026-10-16-World-History-to-Game-Opening.md`.
