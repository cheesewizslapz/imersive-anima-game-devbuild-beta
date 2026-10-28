# Consistency direction: keeping look, sound and UI consistent (anime-style 3D, small team, Godot 4)

Research date: 2026-10-27. About 20 tool calls. Several primary sources could not be fetched: the ggxrd.com handout PDF refused the connection, and famitsu.com, gamebusiness.jp and blendernation.com were blocked. Where that happened, these notes say so and lean on secondary coverage. All "Inferences" are my own reasoning, not sourced fact.

## 1. What goes into an art bible / style guide (shape language, palette, values, materials, proportions, texel density, silhouettes), with examples

### Takeaway
Public art bibles that work share five things: a written tie-breaker rule, one disambiguated light direction, shadow colour given as an actual value, a detail/LOD floor, and a named "common mistakes" list. Shape language, palette, proportion sheets, turnarounds and scale references are the core content. Shipped anime-style 3D games (Blue Protocol, Breath of the Wild) also anchored the whole team on one short keyword or reference image, then traded realism for playability whenever the two clashed.

### Cited Findings
- An art bible is a reference document where the team records art decisions so they can be checked later and kept consistent. Typical contents are colour palettes, a humanoid proportion reference for the chosen style, character "blueprints" (turnarounds), and reference images for architecture and clothing. — [gamedev.net forum thread](https://gamedev.net/forums/topic/644435-what-is-an-art-bible-and-any-tips-to-make-one-better/)
- Every art bible needs a good scale reference so artists know how big each model should be. — [itch.io devlog "All adhere the art bible"](https://itch.io/devlog/502027/devlog-2-all-adhere-the-art-bible.amp)
- A comparison of four public art bibles (0 A.D., Liberated Pixel Cup, Battle for Wesnoth, Riot's LoL VFX guide) found five shared elements: a stated tie-breaker, a disambiguated light direction, shadow specified as a colour value, a detail or LOD floor, and a named list of recurring mistakes. — [Makko blog, "What Four Public Game Art Bibles Actually Say"](https://blog.makko.ai/what-public-game-art-bibles-say/) (secondary analysis; I did not check the originals)
  - 0 A.D. (per Makko): 21 sections, including theme, concept art, models, textures, animation, folder structure and file naming. Tie-breaker: "Gameplay trumps Realism when the two topics disagree." Texture budget scales with how closely the player sees an object (hero 512, typical unit 256, props 128; Makko notes its source graphic was garbled). Detail floor: anything smaller than a human hand is texture, not geometry.
  - Liberated Pixel Cup (per Makko): fixed camera angle and grid, character size envelopes, shadow colour #322125 at 60% opacity, hue-shifted shading (shadows toward purple, highlights toward yellow), outlines in a darker shade of the local colour rather than black, light from above with a left bias, and a mistakes list at the end.
  - Wesnoth (per Makko): fixed canvas size and foot baseline, minimum and optimal animation frame counts, never pure #000000 outlines, and light fixed to the artist's upper right so it stays consistent when units flip.
  - Riot LoL VFX (per Makko): avoid 0 or 100 brightness and saturation, keep one primary focal element per effect, and when complementary colours appear together one must be secondary.
- Makko argues that a generated (AI) art pipeline needs a separate "constants" document: reserved colours, silhouette envelope, canvas and baseline, light direction, outline treatment and frame counts. It also notes that interface art is mostly missing from public bibles. — [Makko blog](https://blog.makko.ai/what-public-game-art-bibles-say/)
- Shape-language section of an AI-agent art-bible template: define the "geometric vocabulary" that makes the world coherent, say which shapes draw the eye and which recede, and decide whether the UI echoes the world or uses its own HUD language. It also calls for per-area colour temperature, a UI palette distinct from the world palette, and shape, icon or sound backups for colour-blind players. — [Claude-Code-Game-Studios art-bible skill (tessl registry)](https://tessl.io/registry/skills/github/Donchitos/Claude-Code-Game-Studios/art-bible) (community template, not industry authority)
- **Blue Protocol (Bandai Namco, UE4):** staff each had a different idea of "cel shading", so the team aligned on one keyword, roughly "a game you can step into like a theatrical anime". The look came from stacking many small anime-like touches across characters, expressions, effects and post-processing, with "no single smart solution". The team also said a cel style and a free camera fit together poorly. Textures were made in Substance Painter with shared materials, filters and generators so that quality stayed consistent and depended less on individual artists. — [CGWorld, CEDEC 2020 Blue Protocol report (Japanese)](https://cgworld.jp/feature/202011-cedec2020-bluep.html)
- **Breath of the Wild:** the GDC 2017 talk "Change and Constant" was given by Fujibayashi (director), Takizawa (art director) and Dohta (technical director). The style grew out of the Wind Waker HD toon look as a "natural evolution", aimed at a painterly style that reconciles playability with realism. Art had to make the design's "lies" easy to tell. — [Zelda Universe](https://zeldauniverse.net/2017/03/14/takizawa-explains-how-the-wind-waker-hd-inspired-the-visual-style-for-breath-of-the-wild/); [GamesBeat](https://gamesbeat.com/the-legend-of-zelda-breath-of-the-wild-looks-like-wind-waker-for-a-reason/); [Thumbsticks GDC17](https://www.thumbsticks.com/gdc17-designing-zelda-breath-of-the-wild/)
- **Genshin Impact:** in a Unite Seoul 2020 talk, technical director Zhenzhong Yi described the overall tone as "PBR-based stylized", with separate console and mobile pipelines. — [Unity Japan / docswell slides](https://docswell.com/s/UnityJapan/KWRPQ5-210617-unity-dojo20211mihoyozhenzhongyi). Characters use forward rendering while the scene uses deferred, which lets the team control character lighting separately. They get a cel look that still responds to real-time lights. — [Wikipedia, List of Genshin Impact characters](https://en.wikipedia.org/wiki/List_of_Genshin_Impact_characters) (secondary)
- Texel density: there is no universal standard. The lead sets a per-project texels-per-unit target "mostly for consistency sake". Typical ranges are about 256–512 px/m for mobile/VR, 512–1024 px/m for third-person and 1024–2048 px/m for first-person. Thresholds relax at higher LODs. One practitioner says inconsistency above about 25% between neighbouring assets looks poor (anecdotal), and another calls rigid global enforcement a waste of time. Watch units (px/m vs px/cm). — [Vertex School texel density guide](https://www.vertexschool.com/texel-density-guide); [Polycount thread](https://polycount.com/discussion/comment/530358); [Stefan Groenewoud, Texel Density Targets and Validation](https://stefangroenewoud.artstation.com/blog?page=2); [BlenderNation/GarageFarm walkthrough](https://garagefarm.net/blog/a-texel-density-walkthrough-for-blender-artists)

### Inferences
- For a solo dev with AI agents, the most useful bible format is short, testable rules (hex values, ratios, px/m, frame counts, a "never do" list) rather than mood prose. Agents can check numbers. They cannot check "feels warm".
- Adopt one tie-breaker line, like 0 A.D.'s "gameplay over realism", and BotW's playability-first stance with it. That settles most style arguments without Tyler.
- Blue Protocol's one-keyword alignment is cheap to copy. Give every agent the same one-line target phrase plus 3–5 locked reference images.
- A third-person anime MMO would sit around the 512–1024 px/m band. Pick one number (for example 512 px/m for environment, higher for characters and faces) and log it as a rule.

### Gaps
- No primary art-bible pages found for Genshin, Tower of Fantasy, Ni no Kuni or Wind Waker. miHoYo's GDC 2021 Genshin art talk coverage (Famitsu) was blocked from fetch. Tower of Fantasy and Ni no Kuni were not researched in the call budget.
- The original 0 A.D., LPC, Wesnoth and Riot documents were not opened. The details come from Makko's summary.
- No source gave a concrete value-structure rule (for example "characters always 1–2 value steps brighter than backgrounds") for anime games.

## 2. Anime/toon 3D rendering approaches (cel shading, outlines, normal editing for faces) and keeping assets consistent under one shader

### Takeaway
Shipped anime 3D games put shading control into hand-authored data (edited vertex normals, vertex colours, threshold maps) rather than normal maps or photoreal lighting. They light characters separately from the world and use hard 2–3 tone cel boundaries. Outlines are either inverted-hull (per-vertex control, can be previewed in the DCC) or post-process (cheap, uniform, fewer clipping problems); many games use both. Consistency comes from one master character shader, one lighting rig for characters, and banning per-asset shading hacks.

### Cited Findings
- **Guilty Gear Xrd (Arc System Works, GDC 2015, Junya C. Motomura, "The X Factor Between 2D and 3D"):** the team stored shading data in vertex normals, vertex colours and UVs rather than textures, mainly because texture data depends on resolution and breaks in extreme close-ups. — [GDC Vault session](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The); [Arc System Works post with handout](https://www.arcsystemworks.com/guilty-gear-xrd-art-talk-at-game-developers-conference-2015/); handout PDF at [ggxrd.com](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf) (fetch failed; facts from search summaries of it)
- GGXrd: artists hand-set each character's lighting instead of using physical lighting, with per-character light sources to keep faces bright. No normal maps; designers controlled cel shading directly. Characters were about 40,000 polygons. Animation used limited frames and keyframes without smooth in-betweens. Engine was Unreal Engine 3. — secondary summaries of the talk via [Game Watch Impress (Japanese)](https://game.watch.impress.co.jp/docs/news/20150307_691725.html) and [videohighlight summary](https://videohighlight.com/v/yhGjCzxJV3E) (not verified against the slides)
- GGXrd community analysis: vertex colour drives the shading threshold so artists can push areas into shadow, and vertex normals are edited separately to control where shadows fall. — [Polycount discussion](https://polycount.com/discussion/comment/2666816) (forum, secondary)
- **Blue Protocol (CEDEC 2020):** hard, crisp shading boundaries with no gradients. No normal maps, because compression noise breaks the shading edges. Most outlines are post-process, to cut model data and normal-editing cost: depth edges give the silhouette, vertex-colour brightness differences give inner lines (bigger difference means thicker line), and world-normal contrast covers overlaps such as joints and fingers. Inflated back-face shells (inverted hull) are used for jaw, mouth, ear overhangs and hair, with Z-shift on hair to simplify lines. Shadow colour changes with camera distance (near and far thresholds as parameters). Backgrounds are realistic models with reduced texture detail, plus an SNN post filter to flatten detail into a hand-painted look. Effects are mostly opaque materials that fade with camera distance so stacked effects stay readable. A master post material blends morning, noon, evening and night looks. — [CGWorld CEDEC 2020 report](https://cgworld.jp/feature/202011-cedec2020-bluep.html)
- Blue Protocol's anime rendering was also covered at CEDEC 2021 by executive technical director Takayoshi Oi (anime expression plus city-rendering lightweighting), and in Epic Games Japan's "Stylized Rendering Insights from Japan" (Unreal Fest Gold Coast 2023) case study. — [GameBusiness.jp](https://www.gamebusiness.jp/article/2021/09/13/19051.html) (fetch blocked); [Epic Games Japan slides](https://www.docswell.com/s/EpicGamesJapan/5DEVPV-2023-12-01-082936)
- A different UE game (Orbitals) uses a limited number of shading values, "most commonly three", plus noise distortion to mimic hand-drawn line wobble. — [Unreal Engine tech blog](https://www.unrealengine.com/tech-blog/stepping-inside-a-retro-anime-inspired-game-a-look-into-the-rendering-of-orbitals)
- Genshin community breakdowns: character shadows are driven by light position rather than self-shadowing, and faces use a dedicated face-shadow texture. — reported in search summaries of community recreations such as [NoiRC256 URP Genshin shaders](https://github.com/NoiRC256/URPSimpleGenshinShaders) and [Godot Shaders Genshin-inspired toon shader](https://godotshaders.com/?p=2477) (unofficial)
- Outline methods in Godot 4. Inverted hull: a scaled copy of the mesh with front-face culling; needs correct normals and leaves holes on hard edges or concave areas. An anime-studio write-up says it gives per-vertex control "post-process just can't provide", and post-process lines can't be previewed in the modelling tool. Post-process depth/normal outlines need Godot 4's normal buffer, cost a fixed amount per pixel, keep constant width, and don't clip into geometry. — [Godot Shaders simplest outline](https://godotshaders.com/shader/the-simplest-outline-shader-via-material/); [Godot Shaders post-process outline (depth/normal)](https://godotshaders.com/shader/post-process-outline-depth-normal/); [noggi3d Line Art notes](https://noggi3d.notion.site/Line-Art-36a2ccea40b18002a370ca9655169cd0); [Kodeco UE4 toon outlines](https://www.kodeco.com/92-unreal-engine-4-toon-outlines-tutorial)
- A Godot 4 developer used a cel shader with a Sobel filter only on the character and a separate look for the background. — [Godot Forums, anime shader in Godot 4.0 WIP](https://godotforums.org/d/29160-anime-shader-in-godot-4-0-wip)

### Inferences
- Godot recipe for consistency: one `character_toon.gdshader` (2–3 ramp steps, shadow-threshold map or vertex-colour threshold, rim light, face-shadow SDF or edited normals) and one `world_toon` or stylized-PBR shader. Every asset uses one of the two, and none gets a custom shader without a logged decision. This mirrors Genshin's split (characters lit separately from the world) and Blue Protocol's split (cel characters, de-detailed realistic backgrounds).
- Do face normal editing in Blender (Data Transfer from a sphere or proxy, or a face-shadow SDF texture), since Blender is in the pipeline. Agent-generated meshes will not have authored normals, so this is a manual gate per hero character.
- Outlines: inverted hull for characters and hair (control, can be checked in Blender), post-process depth/normal for the world, if the RTX 4060 budget allows. The hull's holes on hard edges are a known risk to test on our own meshes.
- Avoid normal maps on cel-shaded characters. Both GGXrd and Blue Protocol dropped them because they break crisp terminators.

### Gaps
- Exact GGXrd vertex-colour channel meanings and threshold values were not confirmed from the primary PDF (fetch failed).
- No miHoYo primary source on face shading. The details are community reverse-engineering.
- Not tested in Godot 4.7.2. All techniques are untested until they pass in our engine.

## 3. Asset pipeline rules for consistency: modular kits, texel density, naming, reference sheets, review gates

### Takeaway
Consistency at production scale comes from kits snapped to a shared grid, a single texel-density target checked by tool, written folder and naming rules, turnaround and scale sheets, and a "style room" that new assets are compared against before they are accepted. Process sources describe concept, proof (prototype pieces) and production phases, which work as review gates.

### Cited Findings
- Skyrim (GDC 2013, Joel Burgess and Nathan Purkeypile): kits are "systems" typically snapped to a grid and "more than the sum of their parts". Skyrim used 8 level designers, 7 kits, 400+ unique cells and 30 months. Kit creation runs a concept phase (visual theme, gameplay goals, scope, sub-kits) and a proof phase (prototype pieces to test major concepts) before full production. A "floating" sub-kit of floors and walls hides the grid in organic caves. — [Game Developer, "Skyrim's modular approach to level design"](https://www.gamedeveloper.com/design/skyrim-s-modular-approach-to-level-design); [GDC 2013 slides (SlideShare)](https://www.slideshare.net/slideshow/gdc2013-kit-buildingfinal/17728576)
- Kits also help with "art fatigue" in large open worlds. — [80.lv, Building huge open worlds: modularity, kits, art fatigue](https://80.lv/articles/building-huge-open-worlds-modularity-kits-art-fatigue) (title only seen; not fetched)
- 0 A.D.'s art document includes folder structure and file-naming rules alongside style rules, and sizes texture budgets by viewing distance. — [Makko summary](https://blog.makko.ai/what-public-game-art-bibles-say/)
- Texel density is validated with a density checker against a per-project target and tolerance, separately per LOD. — [Stefan Groenewoud](https://stefangroenewoud.artstation.com/blog?page=2); [Vertex School](https://www.vertexschool.com/texel-density-guide)
- Blue Protocol used shared Substance materials, filters and generators so texture quality did not depend on individual artists. — [CGWorld](https://cgworld.jp/feature/202011-cedec2020-bluep.html)
- Turnarounds (character blueprints) and proportion references belong in the bible. — [gamedev.net](https://gamedev.net/forums/topic/644435-what-is-an-art-bible-and-any-tips-to-make-one-better/)
- The audio "art room" idea (a fully treated reference level that new content is matched against) is described in the audio direction source below and applies equally to visuals. — [Designing Sound, "Wrangling Aesthetic"](https://designingsound.org/2012/02/07/wrangling-aesthetic/)

### Inferences
- Solo plus agents version:
  1. A grid (for example 1 m or 2 m snap) shared by every environment kit.
  2. One px/m number plus a Blender script or Godot tool check that fails assets more than about 25% off target.
  3. A naming scheme (`kit_area_piece_variant`, `chr_name`, `mat_`, `tex_..._albedo`).
  4. Shared material library: every GLB uses library materials, with no ad-hoc ones.
  5. A golden "style room" scene in Godot that every new asset is dropped into and screenshot beside approved assets before merge. That screenshot is the review gate, which fits the existing `lookdev-review` skill.
- A proof phase before a kit enters production (a handful of pieces built and checked in-engine) keeps a whole broken kit out of the game.

### Gaps
- No source specific to Godot 4 asset validation tooling (import scripts that check texel density or naming) was found within budget.
- No primary source on review gates at miHoYo or Bandai Namco.

## 4. UI/UX consistency for MMOs: design systems, HUD conventions, quest markers and readability

### Takeaway
The firmest, citable numbers come from the Xbox Accessibility Guidelines: minimum text heights, line spacing, 4.5:1 and 3:1 contrast, and 200% scaling. MMO-specific design-system sources were thin. Readability practice converges on consistent backing panels or outlines behind HUD text, a UI palette kept distinct from world colours, and distinct marker icons per quest state.

### Cited Findings
- XAG 101 minimum default body-text height: console 26 px at 1080p (52 px at 4K); PC/VR 18 px at 1080p (36 px at 4K). Line spacing is at least 1.5×, paragraph spacing at least 2× line spacing, letter spacing at least 0.12× font size, word spacing at least 0.16×, and line width at most 80 characters (40 for CJK). Players should be able to scale text and icons to 200% without losing function. Offer a sans-serif option and a non-stylized alternative to stylized fonts. Screen magnifiers do not substitute for minimum size. — [Xbox XAG 101 Text display](https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-101-text-display.md)
- XAG 102: minimum contrast 4.5:1 for standard text and visual elements, 3:1 for large ones, covering menu text, in-game text, HUD elements and reticles. Recommends solid backgrounds behind text, colour options, a high-contrast mode and outlines. — [Xbox XAG 102 Contrast](https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-102-contrast.md)
- The widely repeated "28 px minimum at 1080p" figure appears only on third-party sites. Xbox handheld guidance says the smallest font should not go below 14 px at 1080p, with 18 px recommended. — [Xbox handheld guidelines](https://devdocs.xbox.com/build/gdk-and-engines/handheld/handheld-guidelines-and-testcases); 28 px claim at [abratabia](https://abratabia.com/game-accessibility/visual-accessibility.php) (unverified)
- A consistent dark or frosted backing, outlines or drop shadows behind all HUD elements keep text legible over varied backgrounds. — [abratabia game UI design](https://www.abratabia.com/game-ui-design/) (secondary)
- HUD shapes, colours, contrast and scale should match the game's art style. — [Pixune, video game HUD design](https://pixune.com/blog/video-game-hud-design/) (secondary)
- FFXIV players complained that quest markers look the same for different quest states and asked for distinct icons. Players also criticise markers pointing at exact NPC positions instead of areas. — [Square Enix FFXIV forum](https://forum.square-enix.com/ffxiv/showthread.php?p=522899) (player opinion)
- One essay argues a bright GPS-style minimap route reduces player engagement with the world. — [There Is No Sleep, "The best HUDs in gaming"](https://thereisnosleep.bearblog.dev/the-best-huds-in-gaming/) (opinion)
- Art-bible guidance: decide whether the UI echoes the world's shape language or uses a separate HUD language. Keep the UI palette distinct from the world palette, and back up semantic colours with shape or icon for colour-blind players. — [Claude-Code-Game-Studios art-bible template](https://tessl.io/registry/skills/github/Donchitos/Claude-Code-Game-Studios/art-bible) (community template)

### Inferences
- Build the Godot UI as a design system: one `Theme` resource (fonts, sizes, StyleBoxes, colours as named tokens), reusable scenes for panel, button, tooltip, item card and nameplate, and no per-scene overrides. That is Godot's native equivalent of a web design system and the cheapest way to stop agents producing mismatched widgets.
- Take XAG numbers as the house floor: 18 px minimum body text at 1080p for PC (the target is a Windows PC), 4.5:1 contrast, and a text-scale slider to 200%.
- Quest markers: one icon per state (available, in progress, ready to turn in), each different in both shape and colour, never colour alone. Reserve those marker colours so world art never uses them.

### Gaps
- No primary MMO UI design-system document (WoW, FFXIV, Genshin, Blue Protocol) found. No sourced history of the "yellow ! / ?" quest-giver convention.
- Game Accessibility Guidelines (gameaccessibilityguidelines.com) not fetched within budget.

## 5. Audio direction: sonic palette, keeping ambience, music and SFX consistent; dangers of placeholder or synthesized audio

### Takeaway
Audio consistency uses the same mechanism as visual consistency: one or two style pillars tied to the visual style, a style bible with references and per-category processing and mastering rules, a fully treated reference level, and regular course-correction reviews. A palette written as poetry fails, so it has to be turned into checkable rules. Placeholder audio has a documented habit of shipping by accident and carries legal risk when commercial tracks are used as temp.

### Cited Findings
- Jeff Seamster ("Wrangling Aesthetic"):
  - A project typically has one or two style pillars, often tied to the visual style. Too many pillars muddle the style.
  - Keep pillars to a couple of sentences each, as the bible's "commandments", in a shared, source-controlled document.
  - Collect cross-discipline references (film, games, music) and store them locally because online links vanish.
  - Write per-category guidelines with processing and mastering techniques, including what to avoid (for example "no spring reverb").
  - Link mastered example assets and their project files.
  - Build an "art room": a fully playable level with complete audio treatment, mix and mastering, as the reference for all new content.
  - Start in pre-production and hold periodic aesthetic reviews. If the direction cannot be explained verbally, refine it.
  - Keep the bible flexible enough to absorb design changes.
  — [Designing Sound](https://designingsound.org/2012/02/07/wrangling-aesthetic/)
- A sonic palette is the curated set of timbres, textures, dynamics, spatial signatures and mix behaviours, comparable to a visual style guide. Palettes "fail most often when they are described poetically but not operationalized." — [Gravitee corpus, "Sonic Palette"](https://gravitee.io/corpus/gen-421/shoplifting-album/sonic-palette.html) (low-authority source; the point matches Seamster)
- Use a material interaction matrix (every surface × action pair has a defined sound) to keep foley consistent and the world believable. — [AlterLab GameForge audio-director skill](https://openskillindex.com/skills/alterlab-ieu-alterlab-gameforge-game-audio-director) (community template)
- An agent-team audio template: the audio director sets sonic identity, emotional tone, palette, music direction, mix targets and adaptive rules (combat, exploration, tension), and everything merges into one audio design document. — [Claude-Code-Game-Studios team-audio skill](https://tessl.io/registry/skills/github/Donchitos/Claude-Code-Game-Studios/team-audio) (community template)
- Placeholder risk: indie developers report placeholder music being left in at ship because time ran out, and one mobile developer used commercial tracks as temp music (a legal risk). — [itch.io forum posts](https://itch.io/post/2274723) (anecdotal)
- Research frames placeholders as temporary resources used in place of final resources not yet created. They are widely recommended for unblocking production but come with listed challenges. — [Zagal & Altizer, Placeholder content in games (Univ. of Utah)](https://www.eng.utah.edu/~zagal/Papers/zagal-altizer-placeholdercontentingames.pdf)
- A sound-identity article covers designing a game's audio identity. — [Bugnet, How to design a game's audio identity](https://bugnet.io/blog/how-to-design-a-games-audio-identity) (title only seen; not fetched)

### Inferences
- For Immersive Anima: tie audio pillars to the art pillars (for example "warm, hand-made anime pastoral" maps to acoustic and organic timbres). Write per-category rules with numbers: loudness targets per bus (music, ambience, SFX, UI, voice), reverb sends per area, a "never" list. Build one fully treated audio "style room", the homestead area, as the reference.
- Synthesized or procedural stand-in audio should carry a visible tag (filename prefix such as `tmp_` plus a log row) so it cannot ship by accident. Never use commercial tracks as temp, which matches the repo's existing licence-log rule.
- UI sounds are part of the UI design system: one family of clicks and confirms with a shared timbre and loudness, defined once.

### Gaps
- No primary source (GDC audio talk, for example Genshin or HoYoverse audio) on anime-game audio direction was fetched. Mix loudness targets (LUFS per bus) for games were not sourced within budget.
- No sourced evidence on "temp love" (teams growing attached to placeholder music) in games specifically. The phrase search returned nothing.
- No source specifically on the dangers of synthesized or AI-generated audio for consistency.
