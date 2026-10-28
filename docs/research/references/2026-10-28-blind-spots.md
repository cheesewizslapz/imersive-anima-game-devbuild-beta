# Blind spots before mass production: references and decisions

Date: 2026-10-28. Author: Claude (reference pass, topic "where Tyler is not thinking").
Status: research only. Nothing here is approved. Every number marked INFERRED is a starting proposal to test in Godot, not a decision.
Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes and real light, 25% manly heroic anime appeal; readable play wins).

## Why this file exists

Tyler asked for a huge reference pass on items, armour, weapons and peoples. Other files cover those. This file covers the things a solo developer usually forgets until the 200th asset: the systems, standards and checks that keep every asset on one style and inside the RTX 4060 budget. Each one is cheap to decide now and very expensive to fix after mass production.

## Canon items this file serves (with canon refs)

- **Seven playable peoples:** Human, Elf, Dwarf, Fish-folk, Dragonite, Orc, Asgardian. Gnomes live in the world but are not a creation option. (`01-Game-Rules.md` line 9; `data/peoples.csv`)
- **Seven classes, any people may take any class:** Warrior, Ninja, Anima Weaver, Ranger, Warden, Wildcaller, Artificer. (`data/classes.csv`; `01-Game-Rules.md` line 9)
- **Character creation:** "Choose one of seven peoples and any of seven classes"; controls "People, Class, Face, Body, Hair, Colors, Markings, Name". Missing options must show as unavailable, never a silent default. (`38-HUD-Menus-and-Interaction-Design.md` lines 17, 21, 85-91)
- **Skeleton and fit:** "A shared equipment skeleton within each race, with male/female fit adjustments." Wrong cuts give "a soft warning rather than a hard equip ban". (`sources/2026-10-16-Mechanics-and-Features-Inventory.md`, row CH05, labelled "Earlier draft" in that file)
- **Appearance rules:** "All equipment has dye channels, selectable visible components appropriate to its recipe and a cosmetic appearance collection. Appearance changes do not add stats." "Component names and silhouettes must match what is attached." (`01-Game-Rules.md` line 51)
- **Rarity ranks:** D, C, B, A, S, Legendary; tier T1-T10 is separate; "Tooltips display all three clearly." (`01-Game-Rules.md` line 45; `data/rarity_rules.csv`)
- **Seven civic factions:** Free Town Assembly, Stillwater Stewardship, Rootkeepers, East Range Compact, Western Watch, Ash Refuge Concord, Asgard Custodians. (`data/factions.csv`) Seven faction mounts: Tharuun, Orushai, Aelruun, Kharuun, Ilyvar, Zharukai, Eshavorn. (`13-Remaining-Systems-and-Content-Rules.md` line 51)
- **Shading direction:** the 2026-10-16 method chose "controlled cel shading"; the newer ch11 (October 17-18) says "Older cel-shading research is not a requirement for flat or uniformly graphic surfaces" and the Avatar jungle leads light and materials. Newest wins: real light first, anime touch on characters. (`sources/2026-10-16-Anima-Visual-Production-Method.md` line 5; `11-Interface-Art-Audio-and-Cinematics.md` lines 3, 11)
- **Budgets:** canon has no numbers yet. "Set measured texture, geometry, LOD and shadow budgets after testing the representative scene on the actual hardware." and "Use one shared material/lighting language and consistent texel density at the target camera distance." (`59-Claude-Continuation-and-Visual-Pilot.md` line 84)
- **Review gates:** technical review checks "naming, dependencies, metre scale, transforms, materials, texture size/color space, rig/clip names, collision/hit regions, LOD"; visual review "compares the actual approved reference and checks motion and gameplay camera distance". (`48-Build-Orchestration-and-Asset-Management.md` line 58)
- **Scale anchors already in canon:** Mother Sentinel blockout "eighteen metres tall"; Little Sentinels "about 0.8 to 1.8 metres". (`19-Mother-Sentinel-and-Living-Items.md` line 9) **People rig heights are in canon** (`data/asset_requirements.csv`, column `scale_m`): Human 1.8 m, Fish-folk 1.8, Elf 1.9, Dragonite 2.0, Orc 2.05, Asgardian 2.1, Dwarf 1.4; non-playable Gnome 1.1 and Goblin 1.2. ch13 line 7: body height stays "within ten percent of the race's animation standard", so ±10% applies inside each people's own standard, not relative to humans.
- **Naming rules:** "Use authored native names ... Do not pass Earth species or Earth mineral names off as native lore." (`data/native_naming_rules.csv`, NAME_RULE01)

## Priority list (do these in this order)

Cost is solo-developer time, rough and INFERRED.

1. **Inspired-not-copied rules** (section 1). The people names are **DECIDED 2026-10-28 (Tyler): keep Dragonite and Asgardian.** Not re-opened. What remains is the shape-language rule for every reference. Cost: 1 hour to write the "take / never take" lines.
2. **Character skeleton and modular-part standard** (one rig profile, part slots, hide flags, dye mask). Cost: 1-2 days to spec and greybox. Risk if skipped: every armour piece rebuilt later. Biggest cost driver in the game.
3. **Scale chart** (heights of seven peoples, doors, mounts, creatures). Cost: half a day plus one greybox lineup. Risk: armour, doors and mounts built at wrong sizes.
4. **Character shading standard** (face shadow, hair, outlines, character light in a dark forest). Cost: 2-4 days of Godot tests. Risk: anime faces look broken under real light.
5. **Texel density and texture budget.** Cost: half a day plus a test scene. Risk: blurry or mismatched assets, VRAM overflow on 8 GB.
6. **LOD and draw-call budget for armour-heavy crowds.** Cost: 1-2 days to measure. Risk: towns run badly.
7. **Rarity and faction cues that work without colour.** Cost: half a day of UI spec. Risk: 8% of male players misread loot.
8. **Palette system** (per people, per faction, per class element, reserved danger colours). Cost: 1 day. Risk: VFX, faction and rarity colours collide.
9. **Icon standard.** Cost: half a day plus 10 test icons. Risk: hundreds of mismatched icons.
10. **Style bible and approval gates.** Cost: 1 day to assemble from canon plus these files. Risk: drift across months and agents.

---

## 1. Legal and IP safety: inspired, not copied

**What it should read as:** our own world. A player should feel "heroic like DBZ and WoW" but never see a copied costume, logo, name or monster.

**References and quotes:**
- Wikipedia, Idea-expression distinction: https://en.wikipedia.org/wiki/Idea%E2%80%93expression_distinction
  - "The idea–expression distinction or idea–expression dichotomy is a legal doctrine in copyright law"
  - On genre archetypes: "The French name for the doctrine that protects the use of these archetypes is called Scènes à faire."
  - Look at: why stock fantasy ideas (orcs, dwarves, elves, a big sword) are free to use, while a specific design is not.
- Wikipedia, Scènes à faire: https://en.wikipedia.org/wiki/Sc%C3%A8nes_%C3%A0_faire
  - "a scene in a work of fiction which is almost obligatory for a work in that genre"
- Wikipedia, Space Marine (Warhammer 40,000): https://en.wikipedia.org/wiki/Space_Marine_(Warhammer_40,000)
  - Games Workshop "claimed that any use of the phrase "Space Marine" on content other than their own infringed on their trademark of the term"
  - Outcome: "Amazon restored the e-book for sale."
  - Lesson: even a common phrase can draw a takedown. Pick names nobody else owns.
- Wikipedia, Middle-earth Enterprises: https://en.wikipedia.org/wiki/Middle-earth_Enterprises
  - A Southampton pub "received documents from Middle-earth Enterprises alleging copyright infringement of its name."
  - Lesson: avoid Tolkien-specific words (for example "hobbit") in any player-facing text. Lord of the Rings can inform mood and scale, not names.
- Wikipedia, Dragonite: https://en.wikipedia.org/wiki/Dragonite
  - Dragonite "is a Pokémon species in Nintendo and Game Freak's Pokémon media franchise."
  - Canon people name. **DECIDED 2026-10-28 (Tyler): keep it.**
- Wikipedia, Asgardians (disambiguation): https://en.wikipedia.org/wiki/Asgardians
  - Lists Asgard as "the fictional realm in Marvel Comics."
  - Canon people name. **DECIDED 2026-10-28 (Tyler): keep it.** The look must still not copy Marvel designs (see the Asgardian section of the dragonites file).

**Rules to adopt (proposal):**
- References inform shape language only. For every reference link in every reference file, write one line: "what we take" (for example "broad shoulder mass", "glow placed at the weapon edge") and "what we never take" (the costume, emblem, colour scheme combination, name).
- Never trace, kit-bash or paint over a screenshot or official art. No other game's logo, crest, rune set or class emblem.
- **Three-change test (INFERRED, house rule):** a design inspired by a known character must differ in at least three of silhouette, colour scheme, signature prop and costume pattern. If someone could name the source character from our silhouette alone, it fails.
- Internal file names that use other works ("Dragonite-Valyrian Architecture References", ch51; "Asgard revision", ch46) are fine for internal research. They must never reach player-facing text.
- AI concept images: canon already treats them as targets only. Keep a note of where each one came from, and never ship one as a texture (INFERRED; needs Tyler).
- This is not legal advice. Before any public demo, store page or crowdfunding, ask a lawyer to check the faction, mount and class names (one paid check, Tyler decides). The people names are decided and are not part of that check.

**Avoid:** recognisable hair silhouettes of famous characters (spiky gold Super Saiyan shape, a specific ninja headband plate, a specific JJK uniform), WoW faction crests, Diablo class armour sets, Na'vi blue skin with stripes and a long braid.

## 2. Modular character system and customisation

**What it should read as:** every people looks like a distinct heroic body type. Armour looks made for that body, not shrink-wrapped.

**References and quotes:**
- Unreal docs, Working with Modular Characters: https://dev.epicgames.com/documentation/en-us/unreal-engine/working-with-modular-characters-in-unreal-engine
  - "you can construct a character at runtime using multiple Skeletal Mesh assets"
  - Draw-call cost: "each Component has its own draw call resulting in three calls per character"
  - Shared skeleton: "any child mesh object of the Leader Bone has to be a subset with the exact matching structure."
  - Look at: the three methods (leader pose, copy pose, merged mesh) and their trade-offs. Godot's equivalent is several MeshInstance3D nodes under one Skeleton3D (INFERRED; not checked on a Godot page this pass).
- Godot docs, Retargeting 3D Skeletons: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html
  - "Godot has a preset called SkeletonProfileHumanoid for humanoid models."
  - "This means you can't share animations between multiple Skeletons just by using the same bone names."
  - Rest pose rules: "The humanoid is T-pose"; "The humanoid is facing +Z in the Right-Handed Y-UP Coordinate System"
  - "The auto-mapping uses pattern matching for the bone names. So we recommend to use common English names for bones."
  - Look at: this is how one animation set can drive Dwarf, Orc and Elf bodies of different proportions.
- Riot, Clarity in League: https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/
  - "Silhouettes are the single most important thing for champion recognition in League."
  - "A champion's primary feature should never be removed or significantly altered in any skin"
  - Look at: same rule applies to our appearance collection. A people's signature feature (Dragonite wings, Orc tusks and mass, Fish-folk water traits, Dwarf breadth) must survive every armour set and dye.

**The cost problem (INFERRED from canon CH05):** 7 peoples x 2 sexes = 14 body fits. If every armour piece needs 14 hand-fitted versions, 100 armour pieces become 1,400 meshes. That is the single largest art cost in the game.

**Options for Tyler (costs INFERRED):**
- A. One humanoid skeleton profile for all peoples, 14 body meshes, armour fitted per body with shape keys or proxy wrap-and-correct. Cheapest per item; risk of rubber-looking armour on extreme bodies (Dwarf, Orc).
- B. Body families: group similar bodies (for example Human/Elf/Asgardian/Fish-folk share one fit; Dwarf, Orc, Dragonite each get their own). About 4-5 fits x 2 sexes. Medium cost. **Recommended to test first.**
- C. Fully bespoke fit per people and sex (what CH05 reads like). Best look, highest cost; probably unsafe for a solo developer.

**Standards to decide before the first armour set (proposal):**
- Part slots: head, hair, face, torso, arms/hands, legs, feet, shoulders, back (cape/quiver/wings), belt, weapon main, weapon off. Each slot has a fixed bone list and attachment sockets with fixed English names.
- **Hide flags:** helmet hides hair (full, partial, none); cloak hides or cuts wings; boots hide feet. This must be in the data model from day one.
- **People features vs slots:** Dragonite wings vs capes and backpacks; Orc tusks vs helmets and face guards; Fish-folk features vs full helms; Dwarf beards vs chest pieces. Decide which wins.
- **Dye channels:** canon says all equipment has them. Pick one mask standard now (INFERRED: one RGBA mask texture, 3-4 dye zones per item: main, trim, leather/cloth, accent glow). Every armour texture must be painted to it.
- **Customisation menus:** use curated palettes (fixed skin, hair and eye swatches per people) instead of free colour wheels. Free RGB lets players break the style; a curated list keeps it on-model (opinion).
- **Both sexes, manly heroic direction:** male bodies: broad shoulders, big hands, strong jaw, thick neck. Female bodies: same heroic language (strong shoulders, athletic build, practical armour), not the cute or fan-service anime look Tyler rejected. Armour coverage must be equal between sexes (opinion, matches TARGET "not cute/feminine anime").

**Avoid:** copying WoW race silhouettes, one-size armour on all bodies, free sliders that let faces leave the style, any part that can be equipped but has no hide rule.

## 3. Scale chart for peoples, creatures, mounts and buildings

**What it should read as:** dwarves broad and low, Asgardians tall and imposing, creatures and the World Tree enormous. Doors, stairs and saddles fit every people.

**References and quotes:**
- Wikipedia, Hobbit: https://en.wikipedia.org/wiki/Hobbit
  - Tolkien's hobbits are "between two and four feet (0.6–1.2 m) tall, with the average height being three feet six inches (1.1 m)."
  - Look at: how Tolkien uses clear height bands per people so a group shot reads at once. We take the method (bands), not the heights.
- Canon anchors: Mother Sentinel 18 m; Little Sentinels 0.8-1.8 m (`19-Mother-Sentinel-and-Living-Items.md` line 9).

**Canon rig heights** (`data/asset_requirements.csv` `scale_m`; ±10% inside each people's own standard, ch13 line 7):
- Human 1.8 m (baseline; the grey mannequin is 1.80 m, 8 heads, head 0.225 m).
- Fish-folk 1.8 m (same as human; human lineage per canon).
- Elf 1.9 m (about +6% over human), lean.
- Dragonite 2.0 m (about +11%) plus wings (elf lineage per canon).
- Orc 2.05 m (about +14%), heavy (human lineage changed by the demon release).
- Asgardian 2.1 m (about +17%), imposing.
- Dwarf 1.4 m, very broad, heavy hands. Gnome 1.1 m and Goblin 1.2 m (non-playable).

**Proposal (INFERRED, needs Tyler and one greybox lineup in Godot):**
- Female standard per people: canon gives one rig height per people. A female offset (for example about -6%, like human 1.80 m to 1.68 m) is a proposal, kept inside the ±10% band.
- Heroic proportion: about 8 heads tall for heroes (opinion from comic-art convention; not checked on a page this pass). Dwarf about 4.5-5 heads (Richard Taylor's 5:1, quoted in the dwarves-orcs file).
- Doors in shared towns must clear the tallest people with a helmet (INFERRED: 2.6 m clear opening); dwarven halls can keep a dwarf-scale private door plus a guest door.
- Mounts: saddle height and rider pose must work for Dwarf and Asgardian on the same mount, or mounts scale per rider.
- Camera: the gameplay camera must frame the tallest Asgardian (2.1 m +10% = 2.31 m) and the shortest Dwarf (1.4 m -10% = 1.26 m) without clipping.

**Deliverable:** one lineup scene in Godot: seven peoples (both sexes) as grey shapes, a door, stairs, a mount, a wolf-size creature, a boss-size creature, and the Mother Sentinel for scale. Screenshot it for Tyler.

**Avoid:** changing the canon rig heights without a Tyler decision; a scale where Dwarves cannot be read as adults.

## 4. Anime faces and hair in 3D with real light

**What it should read as:** strong, readable heroic faces with clean shadow shapes, inside a realistic lit forest. Not a flat cartoon pasted onto a photo-real world.

**References and quotes:**
- Godot Shaders, Anime-style face shader: https://godotshaders.com/shader/anime-style-face-shader/
  - "It uses a simple shadow map texture to create the shadows on the face, no normal editing required."
  - Needs "A script file to pass necessary parameters to the shader (directional light, face forward, face right)."
  - Licence: "The shader code and all code snippets in this post are under MIT license". Images and assets on that page are not covered. Log in `studio/ASSET-LICENCES.md` before any use.
  - Look at: the face shadow map method; it keeps the nose and cheek shadow clean under a moving sun.
- Godot docs, Standard Material 3D: https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
  - Toon diffuse: "Provides a hard cut for lighting, with smoothing affected by roughness."
  - Grow: "Grows the object vertices in the direction pointed by their normals"
  - Next pass: "Setting next_pass on a material will cause an object to be rendered again with that next material."
  - Look at: Grow plus next pass is the cheap "inverted hull" outline. It draws the mesh twice (INFERRED from the next-pass quote), so it costs real budget on armour-heavy crowds.
- Canon research already quotes Arc System Works on Guilty Gear Xrd (edited normals, controllable outlines) in `sources/2026-10-16-Anime-3D-Art-Production-Research.md` line 58. GDC Vault was down for maintenance during this pass, so it was not re-opened.

**Shape, material and colour notes (proposal):**
- Faces: real-light shading on the body and armour; face uses a softened or mask-guided shadow so the face never gets blotchy shadow patches. Test both: (a) real light only, (b) face shadow map. Tyler picks from a turntable.
- Eyes: manly heroic direction means narrower, sharper eyes and strong brows (Solo Leveling, JJK, Naruto adult cast), not large round cute eyes (opinion).
- Hair: big designed clumps, hard silhouette, few cards. Opaque or alpha-scissor clumps instead of many transparent planes, because Godot sorts transparency per object (see section 6 quote). One anisotropic or banded highlight that follows the clump.
- Outlines: thin, characters and creatures only, fade or thin with distance. No outlines on terrain, foliage and buildings (fits ch11: real light leads the world). Decide one width rule.
- **Character light:** in a dark canopy the face can go black. Plan a soft fill or rim on the player and important NPCs (INFERRED; common in third-person games, not checked on a page this pass). Test in the forest v02 lighting.
- Skin standard: one skin material per people with a curated tone list; subsurface or wrap lighting kept subtle; no noisy pores.

**Avoid:** thick uniform black outlines on everything, flat unlit faces under a real sun, see-through hair sorting errors, copying a famous hairstyle silhouette.

## 5. Texel density and texture budget

**What it should read as:** every asset at the same sharpness at gameplay distance. No blurry rock next to a razor-sharp barrel.

**References and quotes:**
- Beyond Extent, Texel density deep dive: https://www.beyondextent.com/deep-dives/deepdive-texeldensity
  - Texel density "is a measurement unit used to make asset textures cohesive compared to each other throughout your entire world."
  - "texel density is about a consistent measurement value that's game-wide."
  - Third-person games can go "for a slightly lower texel density."
  - For personal projects: "Something like 20.48px/cm will be more than enough to work with."
  - Exceptions are allowed: "There are situations in games where the team behind it decides to break texel density."
- NVIDIA, RTX 4060 family page: https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/rtx-4060-4060ti/
  - RTX 4060 memory: "8 GB GDDR6", interface "128-bit".
- Godot docs, 3D rendering limitations: https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html
  - "textures larger than 8192×8192 may not be supported on older devices."
- Project note: `docs/research/2026-10-27-blender-every-area-for-games.md` says "We have never set a pixels-per-metre rule" and lists the free Texel Density Checker add-on.

**Proposal (INFERRED, test in the forest corner scene):**
- World and props: 512 px/m (5.12 px/cm). Characters and armour: 1024 px/m (10.24 px/cm), because players inspect them close in the character screen. Hero faces may go higher. Beyond Extent's 20.48 px/cm is a personal-project upper bound and would likely overflow 8 GB in a dense MMO town.
- Keep a VRAM budget sheet: target scene under about 6 GB VRAM to leave room for Windows and other apps (INFERRED).
- Use texture arrays or shared trim sheets for armour families so many pieces share one material.

**Avoid:** 4K textures on small props, mixed densities in one scene, normal maps baked with noise that turn into shadow speckles (canon art research warns of this).

## 6. LOD and performance budget for an armour-heavy MMO

**What it should read as:** a busy town with 30-50 armoured players and NPCs that still runs smoothly on an RTX 4060.

**References and quotes:**
- Godot docs, Mesh level of detail: https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html
  - "Godot provides a way to automatically generate less detailed meshes for LOD usage on import"
  - Warning: can "introduce rendering issues (especially in skinned meshes)"
  - "The default mesh LOD threshold of 1 pixel is tuned to look perceptually lossless"
  - For artist-made LODs: "use Visibility ranges (HLOD) instead of automatic mesh LOD"
- Godot docs, Visibility ranges (HLOD): https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html
  - "visibility ranges are another tool to improve performance in large, complex 3D scenes."
  - Distant trees can use "a Sprite3D impostor in the distance to improve performance."
  - Distant meshes can "use simpler materials when they don't make much of a visual difference"
- Godot docs, Optimizing 3D performance: https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html
  - Instancing "automatically happens for MeshInstance3D nodes that use the same mesh and material: no manual setup is required."
  - "try to use as few transparent objects as possible"
- Godot docs, 3D rendering limitations: https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html
  - "Transparent objects are sorted back to front before being drawn based on the Node3D's position, not the vertex position"
- Unreal modular characters page (section 2): each part "has its own draw call".

**Proposal (INFERRED, must be measured on Tyler's PC):**
- Per player character at full detail: aim for 5-8 draw calls (body+armour atlas, hair, eyes/face, weapon, outline pass). Twelve separate armour slots each with its own material would be 12+ calls per character, 600+ in a 50-person town before the world.
- Character LODs: hand-made or checked LOD1/LOD2 for bodies and armour; auto LOD only after visual check on skinned meshes (Godot warns about them). Far crowd: drop outlines and hair highlights first.
- Shadows: only the nearest characters cast full shadows; distant ones get cheap or no shadows.
- Measure, do not guess: build one "town stress scene" with 50 armoured stand-ins and record frame time with the performance-check skill. Canon ch59 already requires measured budgets.

**Avoid:** trusting triangle counts alone (canon research line 236 says so), one material per armour piece, transparent hair and capes everywhere.

## 7. Colour-blind safe class, rarity and faction cues

**What it should read as:** every rarity, faction, enemy and ally can be told apart by shape or letter, with colour as a bonus.

**References and quotes:**
- Game Accessibility Guidelines: https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-colour-alone/
  - "Ensure no essential information is conveyed by a fixed colour alone"
  - Red/green problems are "affecting around 8-10% of males"
  - Use "such as text or a symbol, pattern or shape"
- Wikipedia, Color blindness: https://en.wikipedia.org/wiki/Color_blindness
  - Red-green colour blindness affects "1 in 12 males (8%) and 1 in 200 females (0.5%)."
  - "Deutan (6% of males)," and "Protan (2% of males)."

**Proposal:**
- Rarity: canon ranks are already letters (D, C, B, A, S, Legendary). Always show the letter on the icon corner and tooltip. Add a frame shape that grows with rank (plain square, notched corners, double frame, crown frame for Legendary; INFERRED). Colour is a third cue.
- Avoid using red vs green as the only difference anywhere (health vs heal, enemy vs ally, sell vs keep).
- Enemy telegraphs: shape and motion first (canon TARGET: sound plus sight). Danger colour reserved (see palette).
- Factions: each of the seven factions gets an emblem shape, not just a colour.
- Classes: each class gets an icon glyph. Class resources (Resolve, Focus, Flow, Bloom, Charge) get bar patterns or icons, not only colours.
- Add a colour-blind preset in options later (canon ch38 options list text scale and comfort; colour-blind mode is not yet listed: open question).

**Avoid:** rarity told only by name colour (classic MMO grey/green/blue/purple/orange), red and green status dots.

## 8. Palette and faction colour system

**What it should read as:** one world where each people and faction has a home palette, inside one shared lighting and material language.

**References:** canon ch11 says daylight may mix "natural greens and earth colors with unfamiliar plants and colors", and the forest v02 target leads with green and violet. No outside page opened for this section; this is a structure proposal (INFERRED).

**Proposal:**
- Layer 1, world: greens, earth, violet life (from forest v02).
- Layer 2, peoples: one primary, one secondary, one metal per people, drawn from their homelands (for example Dwarf: stone, forge orange, iron; Fish-folk: deep lake blue, wet wood (matte; teal glow is kept for Anima, a Tyler decision); Dragonite: cold light and the gems that catch it, dark native stone (PROPOSAL pending Tyler; canon says the dragon half formed "amid cold and chaotic light", heat belongs to the demon; see the dragonites file); Orc: dark iron, ash; Asgardian: storm blue, pale gold). INFERRED, Tyler picks.
- Layer 3, factions: emblem shape plus two colours, used on tabards, banners and mount tack.
- Layer 4, class and element VFX: element colours (fire, storm, water, Anima, life) used only by abilities.
- Layer 5, reserved UI colours: one danger colour (enemy telegraphs, low health) and one friendly colour that no armour dye or faction may copy at full saturation.
- Test each palette in the forest and under night light; check in a colour-blind simulator.

**Avoid:** WoW faction red/blue pairings, any faction whose colours match the danger colour, pure black or pure white armour that breaks exposure.

## 9. UI and icon consistency

**What it should read as:** icons that look like they come from the same hand and the same light as the 3D world.

**References:** Riot clarity page (section 2) for silhouette-first reading. No icon-specific page opened in this pass.

**Proposal (INFERRED):**
- Item icons rendered from the actual 3D model in a fixed Godot "icon booth": same camera angle, same three-point light, same background, same rim. Then light paintover only. This keeps icons matched to the models and is cheap to batch.
- Ability icons: one shape language per class (for example Warrior heavy angular, Anima Weaver flowing curves), one element colour, one rarity-neutral frame.
- Frame, letter and corner rules from section 7.
- One sample sheet of 10 icons for Tyler to approve before any batch.

**Avoid:** mixing bought icon packs with rendered icons, copying WoW or Diablo icon frames.

## 10. Consistency process: style bible and approval gates

**What it should read as:** any agent or month of work produces assets that fit, because the rules are written down and checked.

**References and quotes:**
- Riot clarity page: "the complete experience should make it quick and easy to identify the champion at all times." Look at: a written rule that every skin team follows.
- Canon gates: ch48 line 58 (technical and visual review list); TARGET.md review routine ("Judge revisions with the same camera and light"); project memory "baseline first" (one approved look baseline per asset type).

**Proposal:**
- One style bible file (`docs/specs/style-bible.md`, agent-owned) that links canon, TARGET, these reference files and the approved baselines. Sections: look keyword, shape language per people and class, palettes, material standards, shading, texel density, scale chart, slot rules, icon rules, do/don't strips with pictures.
- Gate 1: reference board approved (links plus "take / never take" notes).
- Gate 2: greybox at scale in the lineup scene.
- Gate 3: one baseline asset per type approved by Tyler in the fixed review scene.
- Gate 4: technical review (ch48 list plus texel density, draw calls, hide flags, dye mask).
- Gate 5: in-game check at gameplay distance, day and night.
- Only after gate 5 does a type go to batch production.

**Avoid:** approving from a Blender render (canon says Blender renders cannot establish quality), changing two things between reviews.

## 11. Other things worth deciding early

- **Camera distances:** define three review distances (dialogue close-up, normal gameplay, crowd). Every asset is judged at all three. Canon ch48 already asks for "gameplay camera distance" (INFERRED: numbers to measure in the pilot).
- **Attachment sockets:** weapon, back, hip, shield and quiver bones with fixed names across all peoples. Needed for the gathering tool belt (ch60) too.
- **Animation sets per body family:** retargeting can share clips, but a Dwarf swing and an Asgardian swing may need pose fixes. Decide which clips are shared.
- **Photosensitive safety:** big DBZ-style flashes and screen shakes need limits and an option (not researched in this pass; next research item).
- **NPC crowd variety:** the same modular parts build NPCs; plan 3-4 face and outfit variants per people per town.
- **Source file hygiene:** every asset keeps its .blend, its reference board link and its licence line.

## How this fits the house style

- 75% bold shapes and real light: real lighting stays on the world and armour; anime handling is limited to faces, hair and outlines on characters. This follows ch11 (newest), not the older all-cel direction.
- 25% manly heroic anime appeal: sharp eyes, strong jaws, big hair clumps, heroic proportions for both sexes.
- Readable play wins: silhouettes per people survive armour; rarity and factions read without colour; danger colour is reserved; crowds drop detail before they drop frame rate.
- Inspired, never copied: every reference has "take / never take" notes. New faction, mount and class names get a check before public release; the people names are decided.

## Open questions for Tyler

1. ~~People names~~ **DECIDED 2026-10-28 (Tyler): keep Dragonite and Asgardian.** Not to be raised again.
2. **Armour fit:** option A (one fit with shape keys), B (4-5 body families, recommended to test), or C (14 bespoke fits as CH05 reads)? CH05 is labelled "Earlier draft" in its own file, so this may need a fresh decision.
3. **Heights:** the canon rig heights are set (section 3). Approve the female offset proposal and the greybox lineup?
4. **Face shading:** real light only, or a face shadow map, after seeing both on a turntable?
5. **Outlines:** characters and creatures only, or none at all?
6. **Texel density:** test 512 px/m world and 1024 px/m characters?
7. **Rarity cue:** letter plus frame shape plus colour?
8. **Colour-blind option** is not in the ch38 options list. Add it?
9. **Customisation colours:** curated swatches only, or free colour wheels?
10. **AI concept images:** may they appear in reference boards, and must they be labelled?

## Sources (pages opened in this pass)

1. Game Accessibility Guidelines, colour alone: https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-colour-alone/
2. Wikipedia, Color blindness: https://en.wikipedia.org/wiki/Color_blindness
3. Godot docs, Mesh LOD: https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html
4. Godot docs, Visibility ranges: https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html
5. Godot docs, Optimizing 3D performance: https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html
6. Godot docs, 3D rendering limitations: https://docs.godotengine.org/en/stable/tutorials/3d/3d_rendering_limitations.html
7. Godot docs, Standard Material 3D: https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
8. Godot docs, Retargeting 3D skeletons: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html
9. Unreal docs, Modular characters: https://dev.epicgames.com/documentation/en-us/unreal-engine/working-with-modular-characters-in-unreal-engine
10. Beyond Extent, Texel density: https://www.beyondextent.com/deep-dives/deepdive-texeldensity
11. NVIDIA, RTX 4060 family: https://www.nvidia.com/en-us/geforce/graphics-cards/40-series/rtx-4060-4060ti/
12. Godot Shaders, Anime-style face shader: https://godotshaders.com/shader/anime-style-face-shader/
13. Riot Games, Clarity in League: https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/
14. Wikipedia, Idea-expression distinction: https://en.wikipedia.org/wiki/Idea%E2%80%93expression_distinction
15. Wikipedia, Scènes à faire: https://en.wikipedia.org/wiki/Sc%C3%A8nes_%C3%A0_faire
16. Wikipedia, Space Marine (Warhammer 40,000): https://en.wikipedia.org/wiki/Space_Marine_(Warhammer_40,000)
17. Wikipedia, Middle-earth Enterprises: https://en.wikipedia.org/wiki/Middle-earth_Enterprises
18. Wikipedia, Hobbit: https://en.wikipedia.org/wiki/Hobbit
19. Wikipedia, Dragonite: https://en.wikipedia.org/wiki/Dragonite
20. Wikipedia, Asgardians: https://en.wikipedia.org/wiki/Asgardians

Tried and blocked or down (not used for quotes): copyright.gov FAQ, 80.lv (Blizzard art philosophy in Diablo III), PC Gamer (WoW art direction), GDC Vault (Guilty Gear Xrd, maintenance), Anime Shading Plus docs, Xbox Accessibility Guidelines 103, Riot VFX style guide PDF (redirected). Search-result summaries for these are not counted as evidence. Next research: Blizzard art philosophy talk, Riot VFX style guide PDF, photosensitivity guidelines, a Godot page on several meshes sharing one Skeleton3D.
