# House Style Guide: "Heartwood Heroic"

Status: **proposal for Tyler, not canon.** Written 2026-10-28 from four research reports and a canon-constraint read. Corrected the same day after a 17-seat studio review (`docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md`): heights now come from canon data, wrong citations are fixed, and sections 10-14 were added. It obeys canon chapters 10, 11, 13, 31, 54 and 59, TARGET.md and the DECISION-LOG. Canon wins wherever this guide is unclear. It stays a proposal until golden piece 2 (the in-engine style frame) is approved [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 5].

Labels:
- **[SOURCED]** means a page someone opened says it.
- **[CANON]** means it comes from canon: `docs/review/full-game-design/` (chapters, `data/`, `sources/`).
- **[TYLER DECISION]** means Tyler decided it, recorded in `studio/DECISION-LOG.md` or `docs/specs/rebuild/TARGET.md`. It is not canon, and canon wins if they clash.
- **[STUDIO]** means a studio record such as `studio/ASSET-LICENCES.md`.
- **[PROVISIONAL, pending Tyler]** means a studio-review default applied under AGENTS rule 7 until Tyler confirms it.
- **[INFERRED]** means it is my recommendation. It is untested, and Tyler must approve it or it must be measured first.

Quote check: every outside quote came through a page reader that runs on a small helper model. Before any quote goes into canon or the research index, open the URL and check the wording against the page.

Suggested home: `docs/specs/rebuild/HOUSE-STYLE.md` (agent-owned), linked from TARGET.md.

---

## 1. The style in one paragraph

Heartwood Heroic means grown-up, powerful heroes who stand in a huge, ancient, alien woodland and belong to it. Bodies are built big and clear, so you can name a class from its outline at play distance. Gear looks hand-made and used, and every surface is lit by real light. Faces, hair and eyes carry the anime part. Faces are sharp and adult, eyes are narrow and direct, and hair is a few bold masses. Power is staged so you can see it: the body tenses, the eyes light up, the ground reacts, and Anima runs in branching teal veins. Glow is never splashed everywhere. The split stays **75% bold shapes and real light, 25% manly anime appeal** [TYLER DECISION: TARGET.md lines 7-8].

### Five pillars
1. **Strong adults, readable at a glance.** Adult heroic proportions. Big shapes over small detail. Each class can be named from a black silhouette.
2. **Made, worn and owned.** Armour and weapons look forged, tooled, repaired and lived in. Each people has its own craft language.
3. **One world, one light.** Characters and woodland share one material and lighting language. It is cinematic 3D, never a painted storybook.
4. **Manly anime face.** Defined cheek and jaw, narrow directional eyes, bold hair masses, and a calm state and a battle state.
5. **Power you can see, play you can read.** Visible energy, body motion and ground reaction show force. VFX never hide a silhouette or an enemy tell.

---

## 2. What we take from each franchise, and what we avoid

Canon's anime research warns that mixing many references "without assigning those roles makes feedback ambiguous" [CANON: GD/sources/2026-10-16-Anime-3D-Art-Production-Research.md line 99]. So each reference gets **one job**. Feedback on an asset is judged only against the job that owns that part.

| Job | Owner references |
|---|---|
| Body mass, muscle, power staging | Dragon Ball Z |
| Armour mass, class readability, colour discipline | World of Warcraft (shapes only) |
| Material truth under real light, body type per class | Diablo IV |
| Craft, wear, culture language per people, signature weapons | Lord of the Rings / The Hobbit (Weta) |
| World light, colour budget, how alien a face may get | Avatar |
| Face, eyes, hair, glow accent, calm and battle states | Solo Leveling primary; Jujutsu Kaisen and Naruto/Boruto secondary (section 14) |
| Evolution as a reward, horns as ID marks, commander fantasies | Reincarnated as a Slime |

We copy feel only. We take no designs, emblems, hairstyles, creatures or names [TYLER DECISION: TARGET.md line 10; CANON: ch10 line 32].

### Dragon Ball Z: body and power
- Take: **strength is the premise.** Toriyama said "I always draw strong protagonists" (https://kanzenshuu.com/translations/dragon-ball-super-history-book-akira-toriyama-interview).
- Take: **adult proportions for fighting.** He aged Goku up because "His head/body ratio made fighting hard" (same page).
- Take: **muscle is the signature, and it moves with the body.** Yamamuro: "the most distinctive thing is the way he draws muscles" (https://kanzenshuu.com/translations/okstars-interview-vol-249-tadayoshi-yamamuro). For us, that means big muscle groups that deform properly in the rig.
- Take: **one feature that reads when tiny.** Toriyama on game designs: "a feature that you can tell 'it's this character' even when they're small" (https://www.kanzenshuu.com/translations/daizenshuu-5-akira-toriyama-super-interview/).
- Take: **one main colour per character.** "I basically think of them as a single color" (same page). He also chose "colors that would contrast with the background" (https://kanzenshuu.com/translations/son-goku-densetsu-toriyama-x-nakatsuru).
- Take: **visible energy.** "when I thought of depicting ki visually ... it really made things easier" (History Book page). Canon agrees: DBZ suggests "clearly staged releases of power" [CANON: ch10 line 32].
- Take: **gear tiers grow tougher, then sleek.** "progressively more complex and tough-looking forms, then finally making them really sleek" (History Book page).
- Avoid: spot or scatter patterns and heavy surface shadow detail on heroes. This comes from the research summary, not a quote checked here.

### Naruto / Boruto: clothing and emblem
- Take: **genre colour over realism.** "The orange in his costume makes Naruto pop, and the blue parts are complementary" (https://en.wikipedia.org/wiki/Naruto_Uzumaki).
- Take: **maturity through clothing cut.** Kishimoto felt the pants "made the character look too childish" (same page).
- Take: **one emblem that survives every redesign.** "both looks keep the character's spiralling logo" (same page). For us, that means one class or homeland mark that persists across gear tiers.
- Take: **cut what does not read in motion.** Kishimoto: "I have to omit some points" (https://www.viz.com/blog/posts/interview-with-masashi-kishimoto-pt-2-204).
- Avoid: busy, high-line-count costumes. He apologised his design was "too difficult to animate" (Wikipedia page).

### Jujutsu Kaisen: faces and silhouettes
- Take: **easy-to-parse silhouettes, suggestion over detail.** This is a critic's analysis: "easy-to-parse silhouettes and evocation over constant explicit depiction" (https://blog.sakugabooru.com/2023/10/24/creators-rebelling-against-the-odds-jujutsu-kaisen-season-2-production-notes-1-13/).
- Take: **sharp faces carry emotion.** This is a journalist's observation: "sharp faces and look the most detailed" (https://gizmodo.com/jujutsu-kaisen-keeps-looking-so-damn-good-2000713456).
- Take: **clothing carries temperament.** Yuji's hoodie stands for "his hesitancy and indecisiveness" (https://en.wikipedia.org/wiki/Yuji_Itadori).
- Avoid: **bishonen as the default male.** "Gojo's design is intended to be one of a bishonen" (https://en.wikipedia.org/wiki/Satoru_Gojo). That is the pretty-boy end Tyler ruled out.

### Solo Leveling: dark base, one glow, growth
- Take: **dark base plus one signature glow** in the eyes, weapon trails and summons. The licensed figure has "a striking blue translucent glowing eye effect" (https://www.sideshow.com/whats-new/solo-leveling-sixth-scale-figure).
- Take: **calm and battle states.** The figure swaps "between his calm, regular style and an intense battle look" (same page).
- Take: **simple summons that animation brings to life.** The Shadow Army "doesn't have a lot of visual cues and information" (https://vfxvoice.com/maximizing-the-strength-of-anime-for-solo-leveling/). This suits our VRAM budget.
- Take: **power shows in motion as you level.** "As he becomes stronger, so would his action" (same page). This fits levels 1-40.
- Take: a long coat with armoured shoulders and a torn hem, which reads well from the third-person camera. The source is a drawing-tutorial site, so it is secondary (https://sketchok.com/anime/solo-leveling/sung-jinwoo-drawing-tutorial-from-the-solo-leveling-arise-game/).
- Avoid: **purple shadow glow.** Our woodland already has violet foliage [TYLER DECISION: TARGET.md line 16], so purple glow would vanish into it [INFERRED].
- Avoid: smoke-heavy black VFX that hides wind-ups [CANON: ch59 line 94].

### Reincarnated as a Slime: commanders and evolution
- Take: **one strong head shape as the ID mark.** Souei is known by "純白の一本角" (a single pure-white horn) (https://dengekionline.com/article/202407/10781). For us, horns and crests work as people or class marks.
- Take: **evolution as a visible reward.** A fan comment: when Benimaru changed it was "めちゃかっこいかった" (super cool) (same page).
- Take: commander fantasies such as the demon-samurai general and the composed demon retainer. Use the spirit only.
- Avoid: Rimuru's "androgynous human form" (https://en.wikipedia.org/wiki/List_of_That_Time_I_Got_Reincarnated_as_a_Slime_characters).
- Avoid: butler or suit outfits as combat wear. They are fine for town NPCs.

### World of Warcraft: armour mass and class read
- Take: **an over-proportion dial.** Didier: "everything's a little bit more over-proportioned ... WOW being way more, StarCraft a little bit less" (https://shapeddreams.blogspot.com/2008/12/blizzards-samwise-didier-interview-by.html). **We set it at a middle level** [INFERRED].
- Take: **big shapes for the far camera.** "Not too much detail, rely on nice big shapes or big swatches of colour" (http://www.gamebanshee.com/qkkd).
- Take: **silhouette says the class.** "Oh, that's a warrior or a druid" (same page).
- Take: **primary colours, no pastels.** "We don't use a lot of light colours and pastels" (shapeddreams page). This also keeps us away from cute.
- Take: **shoulder pads as the main plate-class signal.** "It's been a lot of shoulder pads" (https://shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art).
- Avoid: WoW's unlit hand-painted textures with baked light, which conflict with real light. Take the shapes, not the texture pipeline.
- Avoid: giant pauldrons on cloth classes, cartoon hands and a permanent hunch.

### Diablo IV: real materials, body per class
- Take: **realism in materials.** "We also embraced realism in terms of materials and character appearance" (https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021).
- Take: **big armour shapes even when realistic.** "we like to work with bigger shapes on the armor" (same page).
- Take: **characters that hold up in any light.** They should "look as good in daylight as they do in a dark dungeon" (same page).
- Take: **group colours and make silhouettes stand out.** "colors need to group well, silhouettes need to stand out" (same page).
- Take: **one base body type per class.** "Each class has a unique body type" (https://www.pcgamesn.com/diablo-4/artwork-interview-john-mueller). This is limited by canon: see section 4.
- Take: **readability first.** "readability and how it looks are always our top priorities" (same page).
- Take: **dark but not bleak.** "Darkness does not mean bleakness" (https://www.pcgamesn.com/diablo-4/diablo-2-art-style).
- Avoid: photoreal horror bleakness. Avoid dyeing metal any colour; dyes go on cloth and leather.

### Avatar: world light, colour budget, alien faces
Avatar means Cameron's Pandora films. The Last Airbender is used for elemental motifs only [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 18].
- Take: **an alien but relatable face.** Dylan Cole: "use the performer's mouth and chin almost as-is" (https://www.slashfilm.com/2086810/avatar-navi-early-designs-same-problem-james-cameron).
- Take: **alien feel from proportion and colour, not insect or fish faces.** Cameron: "play more with proportion, scale, color, and pigmentation" (same page).
- Take: **character reality, not photoreality.** "I do think we've achieved character reality" (https://www.slashfilm.com/1140217/photo-realism-wasnt-james-camerons-goal-for-the-characters-of-avatar).
- Take: **athletic presence.** Schell: "he loved the athleticism; he loved the anatomy" (https://gizmodo.com/avatar-concept-designer-reveals-the-secrets-of-the-navi-5354315).
- Take: **save the colour punches for peoples.** "reserve the punches of color for the Navi culture" (https://gizmodo.com/the-landscape-takes-shape-5464693).
- Take: **one glow colour per meaning.** Purple is kept for "Eywa and anything sacred" (https://www.joblo.com/avatar-navi-james-cameron-blue/amp/). Our version: **teal/cyan is Anima** [TYLER DECISION: DECISION-LOG line 44, not a canon chapter].
- Take: **vertical light layers** from the "upper sun-belt" down to "bioluminescence" (Gizmodo landscape page; the speaker is not confirmed).
- Take: **threat displays.** "A threat display is meant to be seen" (https://gizmodo.com/27-avatar-questions-answered-by-the-movies-designers-5464478).
- Take: **markings that read identity.** "you can 'read' a Na'vi by how they mark themselves" (same page).
- Avoid: Na'vi slenderness on male warriors, blue skin, stripes, queues and any Pandora creature.

### Lord of the Rings / The Hobbit: craft and cultures
- Take: **a world that existed before you arrived.** Taylor: "Everything is worn, or in some way worn out" (https://editorial.rottentomatoes.com/article/rt-interview-richard-taylor-on-the-weta-workshop-and-prince-caspian/).
- Take: **signature silhouette first, then the details.** "the signature silhouette, and then the details" (https://collider.com/richard-taylor-the-hobbit-interview).
- Take: **every weapon has its own look.** "Every weapon has to carry its own signature style look" (same page).
- Take: **dwarves about 5 heads tall.** "averaging about a five-to-one head-to-body ratio" (same page).
- Take: **war history worn on the body.** Dwalin "carries his war-wins clearly on his face" (same page).
- Take: **one craft language per people, drawn from real art movements.** Elves were tried as Art Deco and Moorish (https://www.theonering.net/torwp/2026/03/24/121600-delving-too-deep-panel-provided-rare-look-at-lord-of-the-rings-set-details/).
- Take: **heroic oversized armour made wieldable.** Taylor on Warcraft: game armour proportions are "significantly off" (https://www.slashfilm.com/538710/richard-taylor-warcraft-interview/). Keep the mass, but make it buildable.
- Avoid: direct LOTR motifs such as the leaf brooch, the White Tree, Rohan horse heads or Weta's exact patterns. Copy the method.

---

## 3. Proportions (head units, "H")

Sourced facts:
- Toriyama dropped child-like ratios for fighting (section 2).
- Weta dwarves are about 5 H.
- Tyler fixed the male player mannequin at **8 H, 1.80 m, shoulders 2.72 H**, with strong shoulders kept and legs and hands bulked to match [TYLER DECISION: DECISION-LOG lines 64, 75, 78].
- Body height ranges "within ten percent" of each race's standard [CANON: ch13 line 7].
- Each people gets its own compatible skeleton [CANON: ch13 line 9].
- "cute, ordinary, threatening, and colossal forms remain distinguishable" [CANON: anime research source line 89].

Everything else in this section is **[INFERRED]**. No opened page gives heroic limb widths or hand sizes for these franchises. Every number below is a starting target, measured as a side-by-side on the mannequin and approved by Tyler.

### Male heroic player (human base)

| Measure | Target | Source |
|---|---|---|
| Height | 8 H (1.80 m) | TYLER DECISION |
| Shoulder width (deltoid to deltoid) | 2.72 H, keep | TYLER DECISION |
| Chest depth | about 1.25 H | INFERRED |
| Waist width | about 1.45-1.55 H with thick obliques; the V comes from the lats and traps, not a pinched waist (1.35 H read as a wasp waist on 2.72 H shoulders) | INFERRED |
| Hip width | 1.49 H (measured; the research doc's 1.53 is superseded) | measured |
| Thigh width, one leg, front view, measured at mid-thigh | about 0.72-0.78 H (now 0.67 at the widest). Two thighs cannot be wider than the 1.49 H hips, so the heroic read comes from the outer quad sweep and the side profile, not from a wider joint | INFERRED |
| Calf width | about 0.55-0.60 H | INFERRED |
| Neck | thick; the trapezius slope starts at the jaw corner | INFERRED |
| Hand length | about 0.88-0.90 H (a realistic hand is about 0.83 H, research 2026-10-28 line 116), plus a wider palm and thicker fingers: width is what reads as strong at play distance | INFERRED |
| Forearm | clearly thicker than the wrist; it reads as a grip tool | INFERRED |
| Feet | slightly enlarged, planted wide | INFERRED |

The dial sits at a middle level: more heroic than Diablo IV and less than WoW extremes, roughly the StarCraft level Didier describes.

### Female heroic player (second body base, canon ch13)

All values are **[INFERRED]**:
- Height: 7.75-8 H, about 1.68 m.
- Shoulders: about 2.2-2.35 H, wide for a woman and athletic.
- Hips: about 1.6-1.7 H.
- Waist: about 1.25 H.
- Thighs: strong, about 0.75-0.80 H.
- Arms show deltoid and forearm muscle.

She is an adult warrior with visible athleticism and anatomy, like the Neytiri maquette quote. She is not slender, cute or doll-like. Her face keeps defined cheekbones and a firm jaw, softer than the male but never childlike. Same gear scale, same shading language [CANON: ch11 line 41].

### Civilians and NPCs (ordinary people)

All values are **[INFERRED]**:
- Same skeleton and head as the heroic base. A separate 7-7.5 H body would break canon's rule that height stays within ten percent of each race's standard [CANON: ch13 line 7] and would need a second rig.
- "Ordinary" reads through a low-muscle body shape key, working clothes, a relaxed idle and height inside the ten-percent band.
- Little V-taper and normal hands.
- Pending Tyler.

This keeps "ordinary people beside impossible power" readable [CANON: ch10 line 32]. Players and named fighters stay the heroic set.

### Peoples

Each people has a **compatible** skeleton: the same 65 core bone names and hierarchy, with its own rest proportions and extra leaf bones where needed (wings, crest, coat tails) [CANON: ch13 line 9; the naming standard is INFERRED]. **Heights are canon rig heights** [CANON: data/asset_requirements.csv scale_m]. Canon's ten-percent band applies within each people, not against humans. Everything else below is a proposal [INFERRED]; canon has not yet approved any people's appearance; that review is queued [CANON: ch50 line 19].

Four body families: a human base (Human, Elf, Asgardian, Fish-folk), Dwarf, Orc and Dragonite, all with the same 65 bone names. One shared animation library, retargeted through Godot's BoneMap [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 8]. Untested.

| People | Frame | ID feature | Note |
|---|---|---|---|
| Human | 1.80 m, 8 H baseline | none (the baseline) | warm, practical gear |
| Elf | 1.90 m, 8.25-8.5 H, longer limbs, narrower waist, shoulders about 2.45 H | long ears, flowing carved shapes | athletic and fast, not pretty-boy |
| Dwarf | 1.40 m, about 4.5-5 H (Weta sourced), very broad, short legs, large hands | heavy brow, beard or plating, geometric joints | canon: altered gnome lineage; loads, joints, vents |
| Orc | 2.05 m (1.14x human), shoulders about 3.0 H, deep chest | tusks or jaw mass, scars | no permanent hunch; a readable human mouth and chin; not always an enemy (ch59 line 125) |
| Dragonite | 2.00 m, elf frame plus a crest and scale plates; palette of cold light and gems, since canon's dragon formed "amid cold and chaotic light" (World-History source line 431; heat belongs to the demon). Pending Tyler | short wings as balance assists, not flight (ch06 line 15); rib and crest rhythm | alien parts on the head crest, neck and back; the face stays readable |
| Fish-folk | 1.80 m, human frame, slightly longer arms | fins and gills on the neck, ears and forearms; wet, sheen-skinned scale patches | Avatar rule: no fish face on a people the player cares about (open item: fish-folk faces) |
| Asgardian | 2.10 m, the tallest base, upright, regal | full skin range ("pale skin" was unsourced; pending Tyler); controlled gold inlay on gear; journey heirlooms and custody seals | pale stone, luminous inlay, controlled gold (ch46 line 71) |

---

## 4. Shape language and silhouette rules

1. **Silhouette first, detail second** (Weta, Didier). Fill every class baseline solid black. Test it at the maximum normal camera distance under neutral daylight, the same preview conditions for every people [CANON: ch13 line 7; ch11 line 41]. If you cannot name the class, it fails.
2. **Three sizes of shape only:** one large mass (torso and armour block), one medium (pauldron, hood, coat tail) and small accents (trim, buckles). Small accents never break the outline [INFERRED, from Didier's "bigger shapes, not as much little dots"].
3. **Angular over round** for heroes' trims, hems and edges: pointed hems, chamfered plate edges. A class's main mass comes from the shape matrix (section 14); the Warden and Wildcaller keep rounded or organic masses. Round, soft shapes are kept for civilians, food and comfort props [INFERRED].
4. **One must-read feature per class and per hero** (Toriyama). It must survive at small size.
5. **One persistent emblem per class or homeland** across all gear tiers (Naruto's spiral, as a method only).
6. **Band progression:** the material band chosen at craft time sets the look. Material and trim change on a shared base mesh: "material/appearance variants may share base mesh" [CANON: data/asset_requirements.csv line 865]. A new mesh comes only where canon names a new authored form. Proposal: about one new mesh every 3 bands [PROVISIONAL, pending Tyler]. Level 1 gear is plain and worn, mid bands are more complex and tougher-looking, and top bands are sleek (Toriyama). An upgrade tier never changes the mesh: "An upgrade preserves identity, dye, sockets" [CANON: 01-Game-Rules line 47]. The visible upgrade is the enhancement slots. Levels 1-40 see bands 1-5 only. "Movement grows more dynamic with level" (Solo Leveling) would be a design change, so it is pending Tyler.
7. **Weapons are oversized but wieldable** (Weta on Warcraft). Weapons stay visible on the body where sensible [CANON: ch11 line 41].
8. **Canon limit on class bodies.** Diablo IV gives each class its own body. Our canon makes classes open to every people, lets every class wear any armour **as appearance** (combat armour uses the class fit), and does not class-lock hair or clothing [CANON: ch04 line 3; ch13 lines 7 and 29]. Because appearance is free, **class readability comes from weapon, stance and idle**; default gear silhouette helps only at the start [INFERRED]. Several classes share the longsword, so each class needs its own idle and stance clips. Appearance overrides are the player's choice. Component names and silhouettes must match what is attached [CANON: ch01 line 51].

### One line per canon class (default gear silhouette) [INFERRED]
- **Warrior:** wide and low; a wide, planted stance. Level 1 carries Longsword + Shield + Coat + Boots and no mantle, so no pauldrons yet [CANON: data/opening_build_loadouts.csv]. Later it earns the largest layered pauldrons.
- **Ninja:** a lean vertical line; small sleek shoulders; long scarf or coat tails trailing in motion; twin blades low; a crouched, forward-leaning stance.
- **Anima Weaver:** a tall column; a robe or long coat to mid-calf; a staff rising above the head; hands framed, so teal vein spell shapes read ("readable spell shapes", ch04).
- **Ranger:** a hood or cowl peak; the bow's arc breaks the outline; a quiver line across the back; mid-weight leathers and a short cloak.
- **Warden:** tall and upright, where the Warrior is wide and low (classes reference); heavy rounded plate; a big shield held forward; a hammer. The Warrior and Warden both carry shields early, so the stance and the weapon do the separating.
- **Wildcaller:** an organic, asymmetric outline; a living growth crown or antler-branch mantle; a moss or bark shoulder; a living focus held out.
- **Artificer:** heavy forearm device bracers (the read is big forearms); a back rig with vents or canisters; a crossbow; asymmetric tool silhouettes.

---

## 5. Faces, hair and eyes (the 25% anime part)

Tyler puts the anime appeal here, on an 8 H body that stays bold under real light [TYLER DECISION: DECISION-LOG line 77].

**Faces**
- Adult, with **defined cheek and jaw lines.** Nakatsuru: "make his cheek lines well-defined so that he wouldn't look like a child" (https://www.kanzenshuu.com/translations/golden_warrior-katsuyoshi_nakatsuru/).
- Plain, strong base features. Hair and eyes carry the hook (Toriyama: "the face is really plain, so I had to jazz it up", https://www.kanzenshuu.com/press-archive/shonen-jump-march-2003-interview-toriyama-vs-tasutoko/).
- A slightly simplified nose and mouth. Brows heavy and low on men [INFERRED].
- Alien peoples keep a human-readable mouth and chin (Avatar rule).
- A small set of shadow regions on the face, and outlines never hide eyes or joints [CANON: anime research source lines 88-93].
- Scars and marks show history (Dwalin). Paint and markings show clan (Avatar).
- Build order per hero: personality, then face, then clothes (Toriyama).

**Eyes**
- Narrow, directional, readable gaze. Toriyama redrew the eyes because "it made it hard to tell exactly where he was looking" (History Book page).
- Eye size is slightly larger than realistic, but **never the big round cute eye** [INFERRED: about 1.1x realistic width at most].
- The battle state is a hard glare (the Bruce Lee reference). The eyes may take an emissive accent in the battle state (Solo Leveling).

**Hair**
- **A few big, bold masses**, not strands. Nakatsuru: "divided into two big parts" (Son Goku Densetsu page).
- Built as solid opaque mesh clumps, with alpha-scissor only at the tips [INFERRED]. Canon allows "sculpted clumps, cards or a measured hybrid" [CANON: visual_quality_benchmark finish_checks].
- Silhouette-led shapes with clear secondary motion.
- **No copied iconic hairstyles.** Nothing Super Saiyan, Jinwoo, Gojo or Naruto.

**Two states, calm and battle** (Solo Leveling). The battle state shows:
- an eye glow;
- a slight hair lift;
- brows down;
- an optional Anima vein flare on the skin.

Build it as a shader, emissive and pose toggle, not new meshes [INFERRED]. Brows down and the glare need face shape keys; none exist yet.

---

## 6. Materials, colour and light

**Finish**
- Cinematic 3D. "The painted swamp/book-illustration look was explicitly rejected" [CANON: ch59 line 76].
- Cel shading is guidance only, not a mandate [CANON: ch11 lines 3 and 11].
- The quality bar for everything is the Aion 2 stills [CANON: ch11 lines 9-13].

**Light**
- One shared material and lighting language for characters and world [CANON: ch11 line 41; ch59 line 84].
- Physically based materials that hold up "in daylight as ... in a dark dungeon" (Diablo IV).
- Heroes pop through value contrast, colour contrast and a gentle rim light. They do **not** get a separate flat character shader. Netmarble used "different shading methods for characters and backgrounds" (https://finalweapon.net/2024/04/23/solo-leveling-arise-interview-netmarble-seong-keon-jin-inho-kim), but canon's "same shading language" rule limits us to a subtle difference [INFERRED].
- A softened shadow edge on faces and hair is allowed as a controlled ramp, if Tyler approves it in a lookdev test [INFERRED].

**Materials**
- Skin, scale, hair, cloth, leather, bone, rock and metal stay clearly separate [CANON: finish_checks].
- Leather reads as leather, and metals contrast with each other (fine scale against hammered iron against gold trim) (Diablo IV).
- Everything is worn: edge wear, repairs, patina (Weta).
- Detail maps add close-up grain without far-view noise (Diablo IV).
- High-frequency detail stays below readable forms [CANON: ch59 line 84].

**Colour**
- One dominant colour per character plus one complementary accent (Toriyama, Kishimoto).
- Primary-leaning colours, **no pastels** (Didier).
- The woodland is **zoned**: leaf masses and flowers carry the saturated green and violet of the approved forest v02, while ground, trunks and rock stay mid-value and lower saturation ("darkness does not mean bleakness", Diablo IV). See section 10.
- Saturated colour is saved for peoples' gear, class VFX and sacred or Mother sites (Avatar).
- Canon gives all equipment dye channels [CANON: ch01 line 51]. Proposal: dye masks on cloth, leather and cord; metal colour comes from the band material, never a dye channel. Pending Tyler.
- Band metals, levels 1-40 [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 10]: Veyrite orange-tan; Neralith darker blue-grey with bold dark stone veins [TYLER DECISION: DECISION-LOG line 59]; Kharzite charcoal-red; Osvyrite gunmetal with gold edges; Ilyrith pale silver. No band uses Anima teal.
- Each culture keeps its own palette: human warm timber and cloth [CANON: ch11 line 39], Asgardian pale stone and controlled gold [CANON: ch46 line 71], elf living wood [INFERRED].
- Item icons keep the approved recipe: Cycles render, warm key light top-left, cool rim [TYLER DECISION: DECISION-LOG lines 58-62].

---

## 7. Effects and aura language

1. **Anima is teal/cyan, used with meaning** [TYLER DECISION: DECISION-LOG line 44]. It runs in **angular branching veins** that taper and split like frozen-lightning roots, never straight even-width neon wires [CANON: ch11 line 37]. **Surfaces and items** do not glow unless they are Anima or special [TYLER DECISION: DECISION-LOG line 59, item art]. **Combat effects** may give off light in their own shape and colour (fire, arcs, hit sparks). Pending Tyler.
2. **One glow colour, one meaning** (Avatar). Class and skill accents must not reuse Anima teal for non-Anima effects, and must avoid violet, which the foliage owns [INFERRED].
3. **Power is staged, not sprayed.** The sequence is wind-up, then release, then recovery [CANON: ch11 line 47 clip list]. Basic attacks are instant, and their glow lands on the hit frame. Visible energy builds at the hands, weapon or eyes (DBZ ki) only for abilities with a hold, cast or prime, and for capstones.
4. **Force shows through body motion, ground reaction and sound.** "Do not substitute glare or constant camera shake for force" [CANON: ch54 line 110]. Use dust, cracked soil and bending foliage.
5. **VFX never bury characters or warnings** [CANON: ch59 line 94]. The silhouette stays readable through any aura. Use thin rim auras and short bursts, not full-body smoke [INFERRED].
6. **"Rich shine without eye-searing bloom"** [CANON: ch46 line 71]. Glow never replaces readable form [CANON: ch11 line 37].
7. **Enemy tells:** a muted body with a threat display at wind-up (Avatar). Every threat is sound plus sight [TYLER DECISION: TARGET.md line 28]. Red-orange is reserved for danger: enemy warnings, low health, errors (section 13, layer 4). A ground marker uses the exact authored shape, a sharp edge and a faint fill that grows to show the time left, and is never brighter than the player outline, if outlines are adopted. Other players' effects may be dimmed; enemy tells are never dimmed [INFERRED]. Minimum tells by enemy rank: ordinary 0.7 s, mini-boss 0.9 s, lethal boss 1.2 s [CANON: 01-Game-Rules line 37]; per-attack tiers are in section 12.
8. **The power state** changes the palette slightly and lights the eyes. It does not cover the body [INFERRED]. The eye-glow colour (Anima teal or the class accent), the trigger and the duration are not yet specified. Pending Tyler.
9. **Reduced flash is canon** [CANON: ch11 line 61]. Every effect ships a reduced-flash version that swaps white flashes for shape pulses, and impact graphics are never larger than the real hit (data/asset_requirements.csv combat rows).

---

## 8. Build council checklist (every asset)

**DO**
- [ ] Is it nameable from a black silhouette at the maximum normal camera distance? Is there one must-read feature?
- [ ] Are the proportions inside the people's standard (±10% height)? Does it use the people's own skeleton?
- [ ] Does it have big, medium and small shape tiers, with small detail kept off the outline?
- [ ] Does it have one dominant colour and one accent, no pastels, with dyes on cloth and leather only?
- [ ] Do materials read true and separate (skin, cloth, leather, metal, bone, scale)? Does it hold up in day and dungeon light?
- [ ] Is it worn and lived in: edge wear, repairs, a craft language for its people?
- [ ] Is the face adult, with defined cheek and jaw, a readable gaze and a readable mouth and chin?
- [ ] Is the hair a few bold masses with readable thickness?
- [ ] Does any glow have a meaning (Anima teal or a special item) and run in branching veins?
- [ ] Do the muscles and cloth deform cleanly through the range-of-motion test in Godot?
- [ ] Was it judged against the same camera and light as the last version [TYLER DECISION: TARGET.md line 33]?
- [ ] Are the references named, and the INFERRED numbers measured and approved?

**DON'T**
- [ ] No cute, chibi, bishonen, androgynous or big-round-eye faces on heroes.
- [ ] No child-like head-to-body ratios on fighters.
- [ ] No painted storybook finish, no flat cel-only surfaces, no baked hand-painted light.
- [ ] No glow everywhere, no purple power glow in the woodland, no eye-searing bloom.
- [ ] No VFX or armour that hides the silhouette, the face or an enemy wind-up.
- [ ] No pristine, toy-like gear. No small "dots" detail that turns to mush at a distance.
- [ ] No giant pauldrons on light classes, no cartoon hands, no permanent hunch.
- [ ] No copied hairstyles, emblems, costumes, creatures or names from any reference.
- [ ] No insect or fish faces on peoples the player must care about.
- [ ] No mismatch between realistic ground, flat plastic props and unrelated stylised foliage [CANON: ch59 line 90].

---

## 9. How the grey mannequin must change

Today: 8 H, 1.80 m, shoulders 2.72 H, thighs 0.67 H (slim). It is not approved: the legs and hands are too weak for the shoulders, the knee, shoulder, neck and glute bends need fixing, and the overall style is not there yet [TYLER DECISION: DECISION-LOG line 76].

Keep:
1. 8 H and 1.80 m.
2. 2.72 H shoulders. They are not narrowed [TYLER DECISION: DECISION-LOG line 78].
3. The skeleton and the 86 clips.
4. The sculpted face, as Tyler picked it [TYLER DECISION: DECISION-LOG line 68]. The full face pass comes later, per section 5.

Change, after Tyler approves the targets [all INFERRED until measured]:
1. **Thighs** from 0.67 H to about 0.72-0.78 H each at mid-thigh, capped by the 1.49 H hips. Add a visible outer quad sweep, depth in the side view and a mass at the inner knee.
2. **Calves** to about 0.55-0.60 H.
3. **Glutes**: fuller. Watch the glute bend.
4. **Hands** to about 0.88-0.90 H long, with a wider palm and thicker fingers.
5. **Forearms**: thicker than the wrist, with a clear taper.
6. **Neck and trapezius**: thicker. The trapezius slope starts at the jaw corner, so the 2.72 H shoulders do not look bolted on.
7. **Chest**: about 1.25 H deep.
8. **Waist**: 1.45-1.55 H with thick obliques; the V-taper comes from the lats and traps.
9. **Feet**: slightly larger, planted.
10. **Muscle as big readable groups** (DBZ's "moves the muscles in the same way as the body"): deltoid, pectoral, lat, quad and calf masses that read under real light. No microdetail such as veins or striations.

Stance: an idle with weight planted wide, chest up and slightly forward. A strong pose sells "not a toy" [CANON: Visual Production Method line 117].

Bulk source: the bulk targets were meant to come from "Avowed / Star Resonance screenshots" [TYLER DECISION: DECISION-LOG line 77], and Star Resonance is now dropped. Only the Star Resonance half needs replacing. Two options: Claude's measured numbers shown as a side-by-side first, or 4-6 of Tyler's own screenshots [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 3].

Order (the agreed round-2 order, plus the review's edge-loop step):
1. Measure.
2. Hand bone changes.
3. Add edge loops at the knee, elbow, shoulder and glute. Bulking 27% on the same topology with the same split weights would make those bends worse.
4. Bulk and style sculpt on a shape key, applied to Basis; copy weights back from a reference copy.
5. Re-baseline the range-of-motion test.
6. Knee and glute leaf helpers, neck weights, shoulder clavicle lift.
7. Shoulder correctives only if the shoulder still fails. The rigging review prefers runtime rotate-only helpers, because a helper also moves armour while a corrective must be rebuilt on every armour mesh. Pending Tyler.
8. Export, verify in Godot, then show Tyler one side-by-side, before and after, in the same camera and light.

Timebox (production review): two measured passes per joint, then judge it as "good under armour". Pending Tyler.

Then: the first playable slice also needs a heroic female base (Vessa, Iri) and a dwarf base (Ketta, 1.4 m) [CANON: data/opening_family_cast.csv; data/asset_requirements.csv ASSET_NPC003], plus the civilian shape key.

## 10. World: forest, terrain, rock, water, sky, time of day

Every number here is **[INFERRED]** and untested until a Godot greybox proves it.

**Colour zoning**
Section 6's colour line points here. Canon does not want the forest "uniformly dark" [CANON: ch11 line 31].
- **Leaf masses and flowers carry the colour:** saturated green and violet together, as in forest v02 [CANON: ch31 line 15; ch59 line 76].
- **Ground, trunks and rock sit at mid value, lower saturation,** so the leaves read against them [INFERRED].
- Teal/cyan is Anima's accent, used with meaning, not everywhere [TYLER DECISION: DECISION-LOG line 44]; keeping teal off foliage is [INFERRED]. The pilot's 46 cyan fronds (pilot README, checkpoint 17) move to yellow-green or blue-violet [INFERRED].

**Plant scale ladder** [INFERRED], against the 1.8 m human
1. **Canopy giant:** 40 m and up, one or two per hectare, as landmarks (world-depth research, rule 12).
2. **Mid tree:** 10-25 m; mature Thaelun and neighbours, with hanging growth.
3. **Understory:** 1.5-6 m; fans, fronds and huge leaves above head height.
4. **Groundcover:** under 0.5 m; instanced, no collision (Terrain3D docs, via the research).

Plants sit in habitat groups around terrain and roots, never a scatter grid [CANON: ch59 line 66].

**Young Thaelun and protected trees**
- Only young Thaelun is cut: "keep enormous civic and canopy trees intact" [CANON: data/native_resource_names.csv line 2]. Never cut the World Tree [CANON: same file, line 7].
- Young Thaelun is a slim, pale, segmented trunk up to about 4 m. Mature and civic trees never take a work-target highlight [INFERRED].

**Rock tiers** [INFERRED]
1. **Hero outcrop:** house-sized or bigger, on ridges and stream cuts (research, rule 8). Landmarks and view blockers.
2. **Boulder:** 1-4 m; route cover and switchback anchors, with collision.
3. **Small rock:** half-buried at slope feet.
4. **Scree and pebbles:** instanced or painted, no collision.
Surfaces are layered (Aion 2 stills) [CANON: ch11 line 9]; moss never hovers as a flat card [CANON: ch11 line 37].

**Terrain3D layers** [INFERRED]
**Soil** (base, humus in hollows), **worn path** (bare, centre rut, width by traffic), **leaf litter** (under canopy), **moss** (shaded damp sides), **scree** (steep slopes), **wet bank** (stream edges and path dips, with wetness paint).

**Water**
Waterfalls show origin, fall, impact spray, receiving pool and downstream intent [CANON: ch11 line 37], with receiving-water agreement [CANON: ch11 line 45]. 168 water meshes are already installed [CANON: ch58 line 44]. Check them against the five parts before modelling new water [INFERRED].

**Gathering nodes: read without glow**
- Shape and material carry the read: a pale segmented trunk, a fitted ore face. Neralith is darker polished blue-grey with bold dark stone veins, no glow [TYLER DECISION: DECISION-LOG line 59; use on ore INFERRED].
- Clicking a node makes it the work target and opens its card [TYLER DECISION: DECISION-LOG line 32]; hover plus work-target highlight as the only markers is [INFERRED].
- Three authored states: **full**, **depleted** (stump, broken face), **regrowing** (shoot, new crust) [INFERRED]. Regrowth never pops into view within 20 m [CANON: data/resource_node_contracts.csv line 381].

**Far silhouettes**
- The World Tree is faintly visible far away from the start; level 40 is the first close view [TYLER DECISION: DECISION-LOG line 53]. This replaces the research's "hide the World Tree fully". Show it through chosen canopy gaps, pale with haze [INFERRED].
- Floating islands are visible from level 1 [TYLER DECISION: DECISION-LOG line 53]. Keep their positions, irregular rock and sagging links [CANON: ch11 line 37].

**Time of day: light and colour budget** [INFERRED]
Four times of day [TYLER DECISION: DECISION-LOG line 47]; dusk and night are long [TYLER DECISION: DECISION-LOG line 33].
- **Morning:** low warm-gold sun, mist in hollows, long shafts. Greens lead.
- **Noon:** high near-white sun; bright pools only in gaps, a shaded floor (research, rule 11). Most saturated.
- **Dusk:** amber to rose key, cool shadows. Violet flowers lead.
- **Night:** deep blue-grey moonlight, low saturation and value; paths and threats stay readable. Teal stays Anima's alone [PROVISIONAL, pending Tyler: STUDIO-REVIEW decision 11; DECISION-LOG line 44 says teal is used with meaning, not everywhere].
One lighting language for characters and world [CANON: ch59 line 84]. Readable play wins [TYLER DECISION: TARGET.md line 24].

**Wind by plant size** [INFERRED]
Giants sway slowly at the crown. Mid trees sway at the branches. Understory leaves flutter faster, phased by position. Groundcover ripples in gusts. Wind never hides an enemy wind-up.

**Metrics sheet** [INFERRED, untested]
- 0.5 m snap. 2 m wall panel. A storey is about 4 m. Members are 1.3x real thickness, so they read chunky.
- Doors, stairs and rooms come from rig heights: 1.1 m (Gnome) to 2.1 m (Asgardian) [CANON: data/asset_requirements.csv, scale_m], each ±10% within its own people's standard [CANON: ch13 line 7].
- Tallest case 2.31 m, so doors clear 2.5 m. Three stair risers per 0.5 m. Rooms leave camera clearance [CANON: ch59 line 70].
- Proof: a Godot greybox lineup of all nine peoples (standard and ±10%) at a door, a stair and a room.
- One Teral snap kit builds the family homestead and every player home; players can build anywhere [TYLER DECISION: DECISION-LOG line 51]. One shared house; props change per origin [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 14].

**Kit order for the first area** [INFERRED]
The 150 x 150 m start is built in zones [TYLER DECISION: DECISION-LOG line 47]. One kit, then one Tyler check:
1. Metrics lineup.
2. Terrain shape and layers, one zone.
3. Rock tiers.
4. Young Thaelun, protected trees, one canopy giant.
5. Understory and groundcover sets.
6. One stream bend to the water rule.
7. Node states.
8. Homestead: farm edge, fields, pens.
9. Four light rigs.
10. Far silhouettes, then wind.

**Open item:** canon names an R01 biome `glowcanopy_jungle` [CANON: data/resource_node_contracts.csv line 382], and the research suggests glowing moss and insects. What may glow, and in what colour, is a canon gap. Teal stays Anima's. Needs Tyler.

---

## 11. Render baseline and budgets (PROVISIONAL, to be measured)

Status: **every number here is [INFERRED] and untested.** Canon says to set budgets only after we test the representative scene on the real hardware [CANON: ch59 line 84], and it allows no unmeasured performance guarantee [CANON: ch59 line 95]. These are starting targets for that test. They are not promises.

### Where we start: about 2x over budget
- The base we inherited measured **26.5 ms GPU**. With shadows off it measured 13.7 ms [STATUS.md, 2026-10-19 nonstop-1]. The budget is **12 ms GPU** (studio/PLAYBOOK.md §9). That puts us about 2.2x over, and shadow casters are the biggest single cost.
- **Performance comes before looks.** Do fixes 1-5 from `docs/specs/2026-10-19-pilot-gpu-budget-plan.md` first: lower plant grid counts, share materials, MultiMesh, cut the shadow casters, then visibility ranges. Re-measure after each fix. Do not lock a look baseline on a scene that runs at twice the budget.

### One locked environment
- Use one WorldEnvironment resource and one sun resource for the world. Every scene loads them, and no scene builds its own. Today the pilot builds its environment in code (`scripts/pilot.gd` `_lighting()`), and `game/look/anima_world/anime_world_environment.tres` is a second, different setup. Pick one and retire the other.
- The 90-minute day and night [CANON: ch13 line 63] drives that one resource along a curve. Do not swap resources between day and night.
- The toon and cel stack (`game/look/anima_toon/`, the `toon_*` world shaders) is **history for the world**. Cel shading is not a requirement [CANON: ch11 line 11]. If characters get outlines, keep only `toon_outline` for them.

### Light and colour
- **GI:** there is no real-time GI in the baseline. Light comes from sky ambient, SSAO, baked vertex AO and canopy darkening. SDFGI goes in only if it measures 1.5 ms or less. The homestead interior uses VoxelGI.
- **Tonemap: AgX.** The current `.tres` uses linear, and the pilot uses Filmic at exposure 1.15.
- **Brightness ladder:** lit diffuse at about 1.0, glow threshold at about 1.3-1.5, Anima emission at about 2.5-4. The current threshold of 1.0 lets ordinary lit surfaces bloom. Glow never stands in for form [CANON: ch11 line 37].
- **Fog:** volumetric fog length 60-90 m (it is 235 m today), with depth fog beyond that. Light shafts [CANON: ch11 line 31] are hand-placed shaft meshes, not denser fog.
- **Shadows:** 3 cascades out to about 70 m (today it is 4 cascades out to 145 m, with soft filter 4).
- **Anti-aliasing:** TAA only. No MSAA, because our foliage uses alpha-scissor leaves. Today MSAA 2x and TAA are both on in `project.godot`.
- **Visibility ranges:** use the distances from fix 5 of the plan.

### Faces and outlines
- Face shading, tried in this order:
  1. real light plus a rim light on an avatar light layer;
  1b. then the soft shadow ramp, if Tyler approves it (section 6);
  2. if that fails, normal transfer from a proxy head;
  3. if both fail, a face shadow map.
- Outlines on the player and the current target only. They turn off past about 25 m, are never drawn into shadows and are never drawn on LOD2. **Pending Tyler.**
- Texel density: 1024 px/m for the player and close NPCs, 512 px/m for everything else.

### Per-asset budget (player)
- LOD0 with gear: 25-35k triangles, 65 core bones plus up to 4 leaf helpers (69 maximum), 4 weights per vertex, 3 materials or fewer, one 2K atlas plus a 1K face, 5-8 draw calls.
- LOD1 at about 40% of LOD0, LOD2 at about 15%. LOD1 (10-14k) is what fits the crowd figure in PLAYBOOK §9 (8-20k).
- Weapon, armour piece, creature and environment-kit budgets are owed. Measure them at gate 4 for each type's golden piece; until then `asset_budget` checks only the player.

### Scene budget (1080p, RTX 4060)
- 16.6 ms frame and 12 ms GPU. VRAM under 6 GB. Under 2000 draw calls.
- About 30 characters at full detail. Fewer than 4 omni lights with shadows.
- Particle caps: about 20k GPU particles on screen and 8 emitters per skill hit.

| GPU slice | ms | VRAM slice | GB |
|---|---|---|---|
| Shadows | 3.0 | Textures | 3.0 |
| Opaque and foliage geometry (depth + colour) | 4.0 | Meshes | 1.0 |
| Post (SSAO, fog, glow, TAA) | 2.2 | Shadow maps and render targets | 0.8 |
| VFX and particles | 1.0 | VFX | 0.3 |
| UI | 0.3 | UI | 0.2 |
| Headroom (SDFGI comes out of this, if adopted) | 1.5 | Headroom | 0.7 |
| **Total** | **12.0** | **Total** | **6.0** |

### Automated look-QA jobs for `game/tests/suite.json`
Each job uses the existing job format: name, prefix, pass, args, tier, status. None of these jobs exist yet.
- `asset_budget`: checks triangles, bones, materials, draw calls and atlas size against the tables above. **Blocks.**
- `weight_sanity`: checks for 4 or fewer weights per vertex, that weights sum to 1, and that no vertex has zero weight. **Blocks.**
- `texel_density`: checks px/m against the 1024 and 512 rules. **Blocks.**
- `perf_scene`: GPU median of 12 ms or less on warmed frames along a fixed camera path in the representative scene, with draw calls and VRAM recorded. **Blocks.**
- `rom_image_diff`: renders the range-of-motion poses and compares them with the approved baseline. It cannot block the first baseline, because there is nothing to compare against yet. It blocks every revision after that.
- `silhouette_read`: renders a black silhouette at play distance and compares it with the class sheet. Review aid only, until it is calibrated with Tyler.
- `glow_contrast`: a luminance check that lit surfaces stay under the glow threshold and Anima sits above it. Review aid only, until it is calibrated.

Blocking jobs run at gate 4; a gate-3 baseline stays provisional until gate 4 passes. Until the test runner fails on ERROR lines, a pass also needs a clean log read. Tyler still reviews the visible result himself [CANON: ch59 line 97].

---

## 12. Creatures

Everything in this section is **[INFERRED]** and untested unless it has a label. Tyler approves the look of each family.

**Native fauna shape language**
- Alien but readable. Canon puts it this way: "Otherworldly does not mean arbitrary". Diet, territory and danger stay understandable [CANON: ch10 line 34].
- The art pass "must not reintroduce Earth species by default" [CANON: ch33 line 27]. Use a real body plan for how the animal moves. Invent the surface, plates, limbs and head. Never use an Earth face with new colours.
- Build the canon tell into the anatomy: a tail that lifts, plates that open, seams that brighten.
- Bodies are heavy and proud. Hostile families get no cute eyes or round baby faces.
- Avoid "generic glowing spikes everywhere" [CANON: data/asset_requirements.csv lines 110-134].

**Three size bands**
Canon asks that "cute, ordinary, threatening, and colossal forms remain distinguishable" [CANON: sources/2026-10-16-Anime-3D-Art-Production-Research.md line 89]. The band edges come from canon sizes. `scale_m` is the "longest body dimension or wingspan, not automatically standing height" [CANON: data/asset_requirements.csv lines 110-134]. The banding method is mine.

| Band | Canon sizes | Rule |
|---|---|---|
| Ordinary, 0.6-1.5 m | Ilurin, Ruvashi, Varesh, Zhessik | One tell. No glow at rest. Zhessik's canon vent glow shows only during its tell. |
| Threatening, 4-8 m | Khorvask, Oruveth, Vharok, Tervuun, Vareshan and others | One tell organ. A warning sign in the world before the fight, for example Tervuun's "broken saplings and fresh gouges" [CANON: data/asset_requirements.csv line 130]. One breakable part. |
| Colossal, 10 m and up | Druvoth, Omalvorn, Aelkora, Orvath and others | Arena scale. Several weak points. The camera pulls back. Boss scale "adjusts to room clearance, never silently clips" [CANON: data/asset_requirements.csv lines 110-134]. |

Ilkareth (2 m) and Aelkir (3 m) fall between bands. I recommend treating them as threatening because of their role. Tyler confirms.

**Anatomy that shows the tell**
- Weak points need "readable weak-point locations and attack bounds" [CANON: ch11 line 45]. A breakable part is a different material from the armour, such as soft hide against plate. It is never hidden under effects. Canon: hitting a part "can expose a weakness, break armor" [CANON: ch41 line 21].
- All 24 families share three timings. Tells last 0.7, 1.2 and 1.8 s, for light, signature and committed attacks [CANON: data/creature_attacks.csv lines 2-73]. "A shown tell must precede its hit volume" [CANON: ch18 line 223].
- Order: the body warns first, then sound, then a ground marker.

**Enemy tell rule**
- The ground marker shows the exact authored attack shape (circle, cone or line).
- The edge is sharp. A faint fill grows to show the time left, so the ground stays visible.
- A marker is never brighter than the player's own outline, if outlines are adopted.
- Enemy tells are never dimmed. Other players' effects may be dimmed.
- Threat is never shown by colour alone [CANON: ch11 line 61].

**The "altered" sign (pending Tyler)**
Omalvorn, Aelkora and the young garden scavenger are altered, and "The creatures altered body stays altered" [CANON: ch32 line 307]. Anima causes "permanent biological changes" [CANON: ch10 line 34].
- My recommendation: uneven, translucent Anima-vein growth, dim and steady, in a cool colour that never means danger. It stays apart from the threat display, which is warm and brightens as the tell runs.
- Anima teal is a Tyler decision [TYLER DECISION: DECISION-LOG line 44], not a canon chapter.

**Six legs (pending Tyler)**
The Velluun is six-legged [TYLER DECISION: DECISION-LOG line 34]; giving its wild cousin (line 37) six legs and keeping six legs to that line is [INFERRED], pending Tyler. Other native fauna stay four-legged, or follow their own body plan, until Tyler rules.

**Minimum set for levels 1-40**
- **Canon families at level 40 or below:** Ruvashi, Varesh, Khorvask, Oruveth, Tervuun, Vharok, Vareshan and Zhessik [CANON: data/creatures.csv lines 2-7, 22-23].
- **Living scenery:** Velluun, tame Ruvashi and Tharuun on the homestead, with crop fields and gardens, not interactable unless a quest uses them (OPEN-QUESTIONS 42) [TYLER DECISION: DECISION-LOG lines 33, 34, 37]. Wild Velluun cousin: forest fauna.
- **Opening assets:** the roadside Ruvashi variant [CANON: data/opening_build_assets.csv line 9] and Tyler's dragon. The dragon follows "the supplied exact mockup" [CANON: data/opening_build_assets.csv line 6].
- **The young garden scavenger** [CANON: ch32 lines 297-310]. Canon does not name its species. I recommend a young Ruvashi.

**Rig families**
1. Light runner: Ruvashi and its variants, Varesh, Vareshan, Zhessik.
2. Heavy four-legged: Khorvask, Tervuun, Vharok, Tharuun.
3. Six-legged grazer: the Velluun line.
4. Long, low burrower: Oruveth.
5. Dragon: Tyler's model on its own rig, never shared.

**CC0 donors**
Quaternius packs supply skeletons and clips only, never meshes or faces. Their "Earth anatomy goes against the canon native-anatomy rule" [STUDIO: ASSET-LICENCES.md line 11].

**12-clip creature set**
idle, locomotion, turn, feed, warning, light, signature, committed attack, recovery, hit, retreat, down/death [CANON: data/asset_requirements.csv lines 110-133].
- Canon's one domestic animal, Ilurin, uses idle, locomotion, turn, feed, hide, gentle handling and rest [CANON: data/asset_requirements.csv line 134]. I propose the same set for the Velluun.
- Flying and swimming families need their own movement clips [CANON: ch11 line 47].

---

## 13. Interface

The HUD keeps its layout and gets a new skin. That means Layout A, the 12+12 bars, the stance and command bars, F8 customisation and every ch40 binding. The void-glass look is gone [TYLER DECISION: DECISION-LOG line 39]. Panels are near-black with a warm edge, and grades use the classic full-strength rarity colours [TYLER DECISION: DECISION-LOG line 50].

### Approved anchors
- **Item tooltip:** `docs/specs/rebuild/hud/round-4/r4c.html`. It has a Diablo banner on top (grade-colour wash, big picture, name) and WoW lines below. Crafted touches are rivets, a stitched rail and a leather EQUIPPED tag. Fan-leaf dividers sit between parts, and the equipped item shows underneath [TYLER DECISION: DECISION-LOG line 56]. A ▲ marks each gained bonus. The grade-A name uses #4a9cff [TYLER DECISION: DECISION-LOG line 57].
- **Item icon:** `docs/specs/rebuild/item-art/neralith-longsword/`. A Cycles render with a warm key light top-left and a cool rim. Widening is allowed up to 1.4x. Each size gets a finish pass, and no grade colour is baked in [TYLER DECISION: DECISION-LOG line 62].

**Job row:** UI frames, tooltips, loot read: WoW + Diablo (structure, not art).

### Colour tokens: five layers
1. **World.** Zoned woodland (saturated leaves, mid-value ground) and near-black panels (`--txt #f2ece2`, `--edge #8a6738`).
2. **Anima teal.** Teal/cyan is Anima's accent, used with meaning, not everywhere [TYLER DECISION: DECISION-LOG line 44]; keeping it off non-Anima UI is [INFERRED].
3. **Class accents.** One per class. They must avoid teal and violet [INFERRED]. Tyler's orange is his own Warrior's look, not the Warrior class accent [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 11].
4. **Threat red-orange.** Reserved for danger and errors only (`--bad #ff5a45`) [INFERRED].
5. **UI rarity.** D #e6d8bc, C #ffffff, B #1eff00, A #0070dd, S #a335ee, Legendary #ff8000 (mapping provisional, OPEN-QUESTIONS 51).

Known collisions still to fix [INFERRED, untested]:
- Veyrite orange-tan (band 1, PROVISIONAL) sits near Legendary orange #ff8000, the threat red-orange and Tyler's orange Warrior. Keep Veyrite desaturated and earthy, and check it on the colour board.
- D and C look almost the same.
- Under deuteranopia, B green looks like Legendary orange, and A blue looks like S purple.
- `--up` reuses #1eff00, the grade B colour (OPEN-QUESTIONS 51).
- S purple sits close to the violet foliage.
- Teal sits close to A blue.
- Legendary orange sits close to the threat red-orange.

A colour-blind simulator pass on every screen comes before any token is locked.

### Grade is never read by colour alone
Canon says "Do not encode rarity or threat only by color" [CANON: ch11 line 61]. Rarity shows in the UI only: the model and icon are identical for every grade; only the UI frame, corner letter and colour change [PROVISIONAL, pending Tyler; see `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md` "Decisions for Tyler" item 9]. Each grade gets a corner letter and its own frame shape. Proposal, pending Tyler: plain D and C, notched B, double A, ornate S, crowned Legendary. Target rings and nameplates use cues that are not colour as well [CANON: ch39 line 134].

### Icon families
Each family needs one approved baseline before it is built out, on the sword's recipe:
- **Ability.** The slot shows binding, cost, cooldown and charges [CANON: ch38 line 13].
- **Buff and debuff.** A debuff is shown by its border shape, not only by its colour. The tooltip shows the dispel category [CANON: ch38 line 37].
- **Gathering resource.**
- **Map pin.** Pins never spoil the World Tree reveal [CANON: ch38 line 219].

Picture per shape or per item is still open (OPEN-QUESTIONS 54).

### Text in the world
Names, damage and prompts get a dark outline plus a soft drop shadow [INFERRED]. Starting minimum sizes at 1080p and 100% scale: 14 px for nameplates and 18 px for prompts [INFERRED, untested]. Test them on `round-4/pilot-day.jpg` and `pilot-night.jpg`, over bright leaves and over deep shade.

### Type sheet
- **Marcellus:** item names and headings.
- **Marcellus SC:** labels, grade pill, section caps.
- **Atkinson Hyperlegible:** body text, numbers and stats.

All three are OFL. They are linked, not bundled, and must be bundled with their licence before the first build [STUDIO: ASSET-LICENCES.md line 29]. The size ladder comes from r4c (12, 13, 14, 15, 16, 25 and 32 px, times the text scale), and text scales from 100 to 200% [CANON: ch38 line 67; ch38 line 335]. Marcellus is light. Test it side by side against one heavier OFL display face, then Tyler picks [INFERRED].

### House motif
**Branch or vein plus leaf or seed-pod**, taken from the approved sword. The fan-leaf guard and seed-pod pommel become the shared hilt look for Teral items [TYLER DECISION: DECISION-LOG line 59]. In the UI they appear as dividers, frame corners and the crowned Legendary frame. Glow stays off the motif [TYLER DECISION: DECISION-LOG line 59].

### Screens for levels 1-40 [INFERRED from ch38 records]
Adventure HUD, target and focus frames, action bars and presets, character and equipment, abilities and class tree, skills panel and level book, buffs, inventory and storage, item tooltip, gather card and Field Notes, crafting and processing, quest journal, world and local map, conversation, vendors, mounts, waypoints and inn, housing, defeat recovery, settings and accessibility, character creation and roster. Social, guild, trade and market screens stay hidden until co-op exists [TYLER DECISION: DECISION-LOG line 52].

### Build order [INFERRED]
1. Fix the colour tokens and run the simulator pass.
2. Grade frames (Tyler picks).
3. One baseline for each icon family.
4. World-text test on the pilot shots.
5. Font test.
6. Adventure HUD, then the first complete adventure flows, as ch38 asks: character, action bar, skill book, inventory, recipe and quest [CANON: ch38 line 367].
7. The rest of the screen list.

### Godot Theme
Last of all, the tokens, fonts, size ladder and frame StyleBoxes go into **one Godot Theme resource**. Every screen uses it, and no colour is set by hand on a single control [INFERRED]. Untested: nothing here has run in Godot yet.

---

## 14. Shape, value and approval gates

Everything here is **[INFERRED]** and untested unless labelled otherwise.

### One primary owner per job
Secondaries add to the primary, never overrule it. Other jobs keep their section 2 owners.

| Job | Primary | Secondary |
|---|---|---|
| Face, eyes, hair, calm and battle states | Solo Leveling (adult Jinwoo) | JJK's manly adult cast; adult Boruto-era Naruto and Sasuke |
| 3D proof the anime face survives real light | Solo Leveling: Arise | none |
| Bold shapes under real light (the 75%) | Avowed [TYLER DECISION: TARGET.md line 7] | Diablo IV materials |
| Finish bar for every asset | Aion 2 stills [CANON: ch11 line 9; TYLER DECISION: TARGET.md line 17] | none |
| Battle-state vein flare | Boruto: Kawaki-style marks spreading from one point | Solo Leveling eye glow |
| Monster-to-people evolution read; several peoples sharing one nation's crafts | Reincarnated as a Slime | none |

Slime is narrower than section 2's "evolution as a reward": creatures and NPCs only, never a player people's body. Players do not "randomly lose their chosen ancestry" [CANON: ch16 line 11]. Recommendation, pending Tyler. Boruto is not researched yet; Kawaki needs a research pass first.

### Shape matrix
Classes (classes reference file, section 3):

| Class | Primary | Secondary | No-go |
|---|---|---|---|
| Warrior | wide, low triangle | layered oversized pauldrons (the Mantle slot item, from band 2); big plain weapon | tall thin column; spikes everywhere |
| Ninja | narrow vertical, low crouch | trailing scarf tails; blades in an X or V | big pauldrons |
| Anima Weaver | tall column, staff above the head | hem flare; framed hands | full-body glow |
| Ranger | hood peak | bow arc; long diagonals | camouflage that vanishes |
| Warden | tall, upright, rounded plate | tall shield; hammer; crest or straight tabard | wide, low stance |
| Wildcaller | asymmetric, organic outline | grown shoulder; antler-branch mantle | clean symmetric plate |
| Artificer | oversized forearm bracers | back frame; tool belt | guns, screens, top hats |

The Warrior and Warden split is still open for Tyler (docs/research/references/2026-10-28-classes.md line 279).

Peoples [CANON: data/asset_requirements.csv scale_m, lines 2, 4, 14, 16, 19, 22, 25, 27, 29]:

| People | Rig | Primary | No-go |
|---|---|---|---|
| Human | 1.8 m | balanced V-taper | orc mass |
| Fish-folk | 1.8 m | human frame, longer arms, fins | a fish face |
| Elf | 1.9 m | long vertical line | pretty-boy slenderness |
| Dragonite | 2.0 m | crest and folded wings | alien parts hiding the face |
| Orc | 2.05 m | deep chest, massive shoulders | a permanent hunch |
| Asgardian | 2.1 m | tallest, upright, regal | orc bulk |
| Dwarf | 1.4 m | very broad, low block | child proportions |
| Goblin, Gnome (NPC) | 1.2 m, 1.1 m | small, read by head and gear | chibi |

Height varies "within ten percent of the race's animation standard" [CANON: ch13 line 7]: each race's own rig, not the human's.

Section 4 rule 3 ("angular over round") now applies to **trims and hems only**. Main masses follow the matrix.

### Value ladder
1. **World:** mid value; leaves saturated, ground and trunks lower; the deep shaded floor is darkest [TYLER DECISION: DECISION-LOG line 33].
2. **Hero:** one step lighter than the world behind. Darker legs and boots, lighter chest and hands, so the weapon hand leads (classes file, TF2 note).
3. **Enemy tell:** the body's threat display is the most noticeable moving thing at wind-up, in threat red-orange (section 13, layer 4); its ground marker stays below the player outline (section 7 rule 7).
4. **UI:** its own band, near-black panels with a warm edge [TYLER DECISION: DECISION-LOG line 50].

**Squint test:** greyscale and blur a gameplay screenshot. Hero, tell and UI must still separate.

### Colour script: starting area
Four stills, one homestead frame:
1. **Morning:** cool mist, low warm-gold shafts, greens lead.
2. **Noon:** whitest key, hard dappled shade, green and violet at full read.
3. **Dusk:** amber to rose key, violet goes deep.
4. **Night:** blue-grey moonlight key; paths and threats readable; hero read by rim. Anima teal only where Anima is; what else may glow at night is open (section 10 open item).

No panel uses the danger colour.

### Testable pillars
- **Readable at a glance:** black fill at three review distances: dialogue close-up, normal gameplay, crowd (blind-spots section 11). Numbers are to be measured. The gameplay camera distance is owed by design; canon names a "camera distance" with no number [CANON: ch13 line 7].
- **Made, worn and owned:** at least three wear cues per asset: edge wear, a repair, a maker's mark.
- **One world, one light:** one fixed review scene at the four colour-script times, same camera and light [TYLER DECISION: TARGET.md line 33].

### Approval gates
The council reviews every gate before Tyler [TYLER DECISION: DECISION-LOG line 42].
1. **Reference board:** links plus take / never-take notes.
2. **Greybox lineup:** at scale beside the canon rigs.
3. **Golden piece:** one baseline per type in the fixed review scene.
4. **Tech review:** the ch48 list [CANON: ch48 line 58], budgets measured on the hardware [CANON: ch59 line 84], QA jobs pass.
5. **In-game day and night** at gameplay distance.

A Blender render alone never passes gate 3 or 5 (blind-spots section 10). Item icons are judged in the UI at slot size; the sword icon still owes its Godot check [TYLER DECISION: DECISION-LOG line 62].

### Golden pieces, in order
Before piece 2: pilot GPU fixes 1-5 done and re-measured (section 11).
1. Neralith Longsword icon: **approved** [TYLER DECISION: DECISION-LOG line 62].
2. Style frame: mannequin hero in a forest vignette, day and dusk, at play distance.
3. Bulked mannequin [TYLER DECISION: DECISION-LOG line 76].
4. Veyrite Longsword in the world.
5. T1 Veyrite Coat [CANON: data/items.csv line 195], fitted to the Human male base [INFERRED].
6. First effect: Measured Blow or Driving Charge [CANON: ch04 lines 9 and 14], from the existing `ground_slam` kit.
7. Hero face, calm and battle.
8. One creature: Ruvashi beside Khorvask [CANON: ch07 lines 7 and 9].
9. One Teral kit piece, such as the Teral Assembly Kit [CANON: ch33 line 13].

Order INFERRED. The references README item 12 (docs/research/references/README.md line 51) named Earthbreaker; these two come earlier in play (levels 1 and 10).

---

## Open items this guide does not settle
- OPEN-QUESTIONS 56: 8 vs 8.5 H "heroic". This guide keeps 8 H, per the DECISION-LOG.
- OPEN-QUESTIONS 5: the representative character. The orange warrior is canon's benchmark (ch13 line 9), but it "needs a lot of work" [TYLER DECISION: DECISION-LOG line 66]. Its role in this style needs Tyler.
- OPEN-QUESTIONS 29: profession props at 1.1-1.25x. This fits the "oversized but wieldable" rule. Tyler has not confirmed it.
- Canon has not yet approved any people's appearance; that review is queued (ch50 line 19). Section 3 is a proposal only.
- Fish-folk faces (section 3, Peoples table): how far from human they may go. Needs Tyler.
- Mannequin bulk reference (section 9; STUDIO-REVIEW line 79). Needs Tyler.
- Owed by the animation and gathering specs, not here: strafe, backpedal and turn-in-place, plus the upper-body attack layer; a clip list per class; source clips for 7 weapon forms; non-combat clips (talk, sit, work, inn meal, bed); gathering swing cadence, node hit feedback and gathering effects; the GCD contradiction (OPEN-QUESTIONS 11).
- No art rules yet for Waygraves, Bartle's wagon, human enemies, dungeon interiors D01-D03 and D13, and the family cast's faces (STUDIO-REVIEW lines 165-168).
- Not researched yet: Boruto, Toji, Sukuna, Todo and Nanami (JJK's most "manly" designs), the Super Saiyan aura specifically, the WoW Artcraft talks, and the Frontiers of Pandora art direction.
