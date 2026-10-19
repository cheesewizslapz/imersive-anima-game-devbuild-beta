# Turning Immersive Anima's Ideas Into Buildable Systems

**Bottom line:** every one of Tyler's ideas for Immersive Anima can be built by one person in Godot 4.7. That holds only if the game is built as **data first, with features on top**, and only if about thirty cheap rules are fixed now, before more code exists. What sets the size of the job is not which features he picks. It is whether every placed thing, item, skill level and monster is stored as a small record with a permanent name, and whether every action goes through one function. Then single-player, Builder Mode, breakable worlds, procedural worlds and a friends server all share the same base, and nothing has to be torn out later. The evidence for doing it this way is strong. Godot's own docs say a world up to about 8 km across, centred on its origin, needs no special engine build ([Godot docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/physics/large_world_coordinates.rst)). The one real MMO test in Godot only broke at about 80 to 100 bot players on a 2-core server, far above a friends group ([CipSoft on the Godot forum](https://forum.godotengine.org/t/our-experience-building-an-mmo-tech-demo-with-godot-4-4-1-net-c/134348)). The largest MMO retention study found that, at max level, the number of friends a player had was the only significant predictor of staying ([arXiv 1702.08005](https://arxiv.org/abs/1702.08005)). The risks are just as clear. No shipped MMORPG made in Godot was found. Solo projects routinely run 2 to 9 times over their planned time. AI-made 3D models still need cleanup and drift from a fixed anime style. So the plan that holds up is: one finished "vertical slice" (one small piece built to final quality), animation reuse, procedural breadth with hand-placed landmarks, and multiplayer habits kept in the code from day one but no networking built yet. This report gathers the names, the inner mechanics, the games worth studying, what players want, and a decide-now list, ready to feed a larger build plan.

---

## 1. How to use this report

- **Read in this order:** this section, then section 2 (what he already has), section 7 (the decide-now list) and section 8 (the top 10 questions). Sections 3 to 6 are the reference library you come back to per system.
- **Plain English:** every technical word is explained the first time it appears. The ~180 most important words are in the glossary (section 10). The full glossaries (about 700 design terms and about 1,250 build terms) are kept unchanged as appendices: `Immersive Anima MMORPG build research - Glossary A design.md` and `Immersive Anima MMORPG build research - Glossary B tech.md`.
- **Honesty labels:** **[sourced]** means a page was read and is linked. **[inference]** means the researchers' own judgement or arithmetic. **[not verified]** means it came from memory or a page that would not load. **(weak)** marks forums, vendor blogs and hosting-company pages.
- **Money:** all prices are in CAD. US-dollar prices are converted at **1 USD = 1.4247 CAD** (rate for 2 Oct 2026, [exchange-rates.org](https://www.exchange-rates.org/exchange-rate-history/cad-usd-2026-10-02)). Some research notes used 1.38 or 1.43, so a few figures differ by up to about 3%. Euro prices use an **assumed** 1 EUR = 1.65 CAD **[not verified]**.
- **Nothing is adopted.** Every add-on, tool and service named here is a *candidate* for Tyler to approve. Game names are inspirations and references only, never style instructions or things to copy.
- **The record is a lead, not proof.** Statements about what is built on his PC come from Mother Sentinel's read-only maps on 2026-10-12, not from running the game.

---

## 2. What already exists, and what is decided versus open

### 2.1 Rules already in force (decided)

| Rule | Where it lives |
|---|---|
| Every asset is "cosmetic but working": no names or stats until a final revision | `handoffs/2026-10-12-world-build-afternoon-status.md` |
| "No junk in the game: plan, then test" | same |
| `design/immersive-anima-game-design.md` is the source of truth; for PC vs Project copies the newer date wins; Oct 12 handoffs and chunk plans beat older docs on the same topic | design doc, hub page |
| The System foundation (v3.29) holds, except putting the System physically in the garage | `ideas/2026-10-08-system-leveling-foundation.md` |
| Item records in a list with stable text IDs plus a separate `catalogue_id`; versioned saves; same-kind stand-in model for items with no model; no lore yet | `research/2026-10-12-gear-attach-and-item-records.md` |
| One shared 65-bone skeleton for characters | `research/2026-10-11-classes-races-animation.md` |
| Hub garage on its own planet, ten skill worlds through portals (the old "garage holds everything" plan is dropped) | design doc, `design/immersive-anima-hub.md` |
| 8 km hub world, 64 regions, stage 1 built (this beats an older "4 km" figure) | `handoffs/2026-10-12-world-build-handoff.md` |
| World "look B" (toon shaders, alien sky, toon water); UI moves to look B parchment/gold/red | `research/2026-10-12-world-look-and-dungeons.md`, `research/2026-10-12-ui-map.md` |
| Menu stack, settings registry, saves written as temp file, then `.bak`, then rename | `research/2026-10-11-menus-settings-saves-keybinds.md` |
| Build order = mechanics test chunks A to I, at most two in progress at once | `ideas/2026-10-12-mechanics-test-chunks.md` |
| Everything beyond characters, items and the current world is on hold until Mother Sentinel (his PC watcher agent) is finished | brief |

### 2.2 What is actually on the PC (Mother Sentinel, read-only, 2026-10-12)

- **Newest build:** `immersive-anima-v3.3`. It has 3,312 files: 241 scripts, 55 scenes, 44 shaders, 459 models, 340 data files and **0 sound files**. Main scene: `scenes/hub/hub_main.tscn`. Version path: v3.1 (menus, saves, planet view, painted Korvax/Gorran species) → v3.2 (gazebo, round holo map, 17/17 headless test suites passing) → v3.3 (character screen, Bag, photos; under test with bugs). Planned next: v3.4, then v4.0 (the 8 km world).
- **Autoloads** (scripts that are always loaded): SettingsRegistry, Settings, Keybinds, Waypoints, SaveManager, CharacterRoster, GamePhotos, Inventory. There are 33 input actions.
- **Built by system:**

| System | Built | Not built |
|---|---|---|
| World | Planet view, holo map, region shells, world data for four regions (Hollowmaw, Nile/Sefarrun, Skyspine, hub), backdrops, alien sky, toon water | Streaming between regions; skill worlds |
| Combat | `player_combat.gd`, `combat_fx.gd`, `weapon_ribbon.gd`, `moves.json` (early) | Monster AI, threat, casts, statuses |
| Inventory/items | `inventory.gd`, `pickup.gd`, `items.json`, `drops.json`, `rules.json`, save manager, safe file writing | Loot tables with pity, crafting |
| Living world | `life_demo.tscn` (critters, night crawler, cleaner bot); 104 roam zones with 8 monsters alive at a time (test form) | Dome, bosses |
| Skills / System | Documents only | Any code |
| Characters | Roster, character screen, body chooser, card maker, photo mode, aura FX, model data for Gorran, Korvax, s09_drak | Other bodies painted, class code |
| Building | 3D batch chunk 1 done; chunk 2 waits on a ComfyUI run | Builder Mode |
| Multiplayer | Nothing | Everything |

- **Loose ends:** 9 game files nothing points to, 14 `class_name` scripts nothing loads by path, 5 TODO notes. Mother Sentinel's brief logs 217 findings, none needing Tyler. There is no drift report for v3, so "docs match code" is her claim only.

### 2.3 Open decisions (about 100 across docs; most have a default he can accept)

The six earlier game-design reports (`research/2026-10-11-game-design-START-HERE.md` and reports 1 to 6) plus the plan docs hold the per-topic question lists:

- Monsters/bosses/dome: Q1 to Q16 (`ideas/2026-10-12-monsters-bosses-dome-plan.md`).
- Combat feel: 7 questions.
- Dungeons: 7. Armour fit: 4.
- Classes/species, base building and movement/rarity: 10 each.
- Menus: 10 defaults awaiting a yes.
- UI: minimap rotation, M map in look B, shared vs per-character stash, serif font.
- Hub: name (10 options) and layout (Loft, Pit or a mix).
- Echo's tone.
- The "big picks": camera, number of living items, voice, cast size, and whether the world runs while he is away.

These are merged with the new research questions in section 8.

### 2.4 Conflicts between his own docs (winner by his rule)

| Topic | Conflict | Winner |
|---|---|---|
| Dome size | 150 m (monster plan) vs 160 m safe zone in `drops.json` | **Unresolved:** plan is newer, code is real; he needs to pick one number (see section 8) |
| Camera | Combat report says an MMO mouse camera already exists; START-HERE leaves it open | Open |
| Shift key | Run vs Shift+1/2/3 hotbar swap | Open |
| World size | 4 km vs 8 km | 8 km (Oct 12 handoff) |
| Godot version | Cloud copy 4.7.1 vs PC 4.7.2 | PC (4.7.2) |
| GPU | Brief says 8 to 12 GB class; Project docs say RTX 4060 laptop, 8 GB VRAM, 16 GB RAM | Treat as **8 GB laptop** for budgets until confirmed |
| UI look | Teal glass vs look B | Look B |
| Echo tone | "A bit whiny" vs "never needy" | Ask Tyler |

### 2.5 Biggest research holes the earlier docs left (now filled by this report)

Multiplayer and servers had no research at all. Skill formulas, loot/pity numbers, monster AI, world streaming, sound (zero files) and how new players are taught were thin. Sections 3.1 to 3.10 fill these.

---

## 3. System by system: how each part of an MMORPG works inside

Each subsection follows the same order: **names of things**, **how it works inside**, **best games to learn from**, **cheap vs expensive routes (CAD)**, **lock-ins and decide-now items**, and **what it means for his ideas**.

### 3.1 World and map building: many small worlds, joined by portals, beat one giant map

**Names of things.**
- **Tile**: the smallest square of ground.
- **Chunk**: a block of tiles generated, drawn and saved as one piece.
- **Region / map square**: a bigger block of chunks, usually one file.
- **Zone**: an authored area with its own name, music and rules.
- **Instance**: a private copy of an area for one group.
- **Phase / layer**: the same place showing different content depending on story state.
- **Shard / overflow**: extra copies of a busy area.
- **Heightmap**: a picture whose brightness is ground height.
- **Splat map**: a picture whose colour channels say how much grass, rock or sand shows.
- **Biome map**: which climate is where.
- **Scatter**: rule-placed plants and rocks.
- **MultiMesh**: drawing one mesh thousands of times in one GPU call.
- **LOD (level of detail)**: cheaper models far away.
- **Impostor / billboard**: a flat picture standing in for a far object.
- **Clipmap**: nested rings of terrain mesh that follow the camera.
- **Voxel**: a 3D grid of solid/empty cells.
- **Streaming radius** and **hysteresis**: load chunks at distance R, unload them a margin further out so they do not flicker.
- **Origin shifting**: moving the world back near (0,0,0).
- **Large world coordinates**: a custom double-precision Godot build.
- **Greybox**: untextured blocks used to test a layout at real scale.
- **Navmesh**: a simplified walkable floor map for monsters.
- **Occlusion culling**: not drawing what is hidden behind walls.

**How it works inside.** Every big game answers four questions:
1. What is the smallest unit of space?
2. What is the unit of loading and saving?
3. What is the unit of separation?
4. What permanent address names a place?

The clearest public examples:
- **RuneScape** (community reverse-engineering, not the developer). It uses 4 stacked levels of 16,384 × 16,384 tiles. A 64 × 64-tile "map square" is the file unit, and an 8 × 8 "zone" is the unit for network packets and instances. Instances are built by **copying zones of the static world into "instance space"** and moving or rotating them. A tile address packs into one 32-bit number ([OpenRS2](https://git.openrs2.org/openrs2/openrs2/src/commit/b3b46bee1a0052a50a6216fe6b7c602cb3eb8116/share/doc/coordinate-system.md)).
- **WoW** (community format docs). A continent is a **64 × 64 grid of tiles, each 533.33 yards**. Each tile holds 16 × 16 terrain chunks with up to 4 texture layers blended by small alpha maps. Small props and big buildings are stored as **placement lists** (model id, position, rotation, scale) ([warcraft-rs](https://warcraft-rs.readthedocs.io/en/latest/formats/world-data/adt.html)).
- **Minecraft.** Chunks go into **region files of 32 × 32 chunks**, each file with a table of chunk positions and last-modified times ([Minecraft Wiki](https://minecraft.fandom.com/wiki/Region_file_format)).

A map is really a **stack of separate layers on one shared grid**. Each layer is authored, stored and loaded on its own schedule:

| Layer | Stored as | Godot candidate |
|---|---|---|
| Height | 32-bit float image per region (EXR) | Terrain3D region images or HeightMapShape3D |
| Ground materials | Splat/control images | Terrain3D control map or own shader |
| Biome / region | One small PNG (e.g. 1 px = 16 m) | Drives fog, music, spawns, minimap colour, "inside dome?" with one lookup |
| Plants and props | Seed + rules, or a placement list in JSON | MultiMesh per chunk; ProtonScatter in editor |
| Water | Water level per chunk, river splines | Flat toon-water shader |
| Collision | Shapes + a named table of 32 collision layers | Physics layers |
| Navigation | Navmesh per chunk | NavigationRegion3D |
| Spawns, triggers, audio zones | Point/shape lists with ids | Marker3D, Area3D |
| Map UI | Baked top-down image + "explored" bit grid per character | One bake script for all maps |

**Precision and size arithmetic** [sourced + inference]:
- Godot's docs say single precision is fine for third-person play up to about **8,192 units from the origin**. They say large world coordinates need **recompiling the editor and export templates**, and rebuilding every GDExtension add-on ([Godot docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/physics/large_world_coordinates.rst)).
- With the origin in the **middle** of his 8 km map, the farthest point is about 4 km out, which is comfortably smooth.
- Terrain3D's default 256 m regions with a maximum of 1,024 regions (a 32 × 32 grid) exactly fit an 8 km world ([Terrain3D](https://github.com/TokisanGames/Terrain3D)). Only filled regions cost memory: roughly 1 MB each, so about 1 GB if every region were filled (unmeasured arithmetic).
- A 1 to 2 km skill planet would use only 16 to 64 MB.
- **Godot has no built-in world streaming.** A grid streamer for one planet is about 200 to 400 lines of GDScript, roughly 6 to 12 helper hours [inference]. It uses `ResourceLoader.load_threaded_request` and adds nodes in small batches each frame ([Godot docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/io/background_loading.rst)).

**Add-on status for Godot 4.7 (checked 2026-10-12; candidates only):**

| Candidate | 4.7 status | Licence | Fit |
|---|---|---|---|
| **Terrain3D** | Latest release says "Godot 4.4 to 4.6+"; the maintainer wrote he does not know about 4.7; status page says 8k × 8k works but 16k × 16k cannot be saved because of an engine bug ([releases](https://github.com/TokisanGames/Terrain3D/releases), [status](https://terrain3d.readthedocs.io/en/stable/docs/project_status.html)) | MIT | Best heightfield option; **test on a copy for one hour**, fall back to staying on Godot 4.6 or HeightMapShape3D |
| **Voxel Tools** (Zylann) | Ships a custom "Godot 4.7.2 + Voxel Tools 1.7" build; GDExtension build "hasn't gone through much testing"; multiplayer sync only on the roadmap ([releases](https://github.com/Zylann/godot_voxel/releases)) | MIT | Only for dig zones or caves; means running a custom Godot executable |
| HTerrain | Bug fixes only | not stated | Fallback |
| ProtonScatter | "Godot 4", no version | MIT | Editor-time placement, not streaming |
| GridMap (built in) | 4.7 adds a MeshLibrary editor ([4.7 release](https://godotengine.org/releases/4.7/)) | MIT | Dungeons, blocky towns |

**Best games to learn from:** RuneScape (address and instance model), WoW (layer stack, placement lists), Minecraft (region files), No Man's Sky (voxel → triangles → texture → population pipeline, [GDC abstract](https://www.gdcvault.com/play/1024265/Continuous-World-Generation-in-No)).

**Cheap vs expensive:**

| Route | Cost (CAD) | Risk |
|---|---|---|
| Heightfield terrain per planet | C$0 | No caves or overhangs (holes only) |
| Heightfield + voxel pockets for dig zones | C$0 | Two terrain systems |
| Full voxel world | C$0 licence, far higher GPU/CPU and tool time | Heavy; the Voxel Tools author calls it "hobbyist experiments" |
| Double-precision build | C$0, but a custom compile and rebuilt add-ons forever | Upgrade burden |
| Gaea terrain tool | Community edition free for non-commercial use; Professional US$199 ≈ **C$284** ([Gaea FAQ](https://quadspinner.com/FAQ)) | Licence changes if he ever sells |

**Lock-ins (decide now):**
- A permanent **address format**: `world_id / chunk x,z / local x,y,z / level`.
- Fixed **nested sizes**. The notes suggest 4 m build grid, 64 m block and 256 m region, while the building notes suggest 16 m or 32 m edit chunks. Powers of four (4/16/64/256 m) satisfy both.
- 1 unit = 1 m.
- Each planet is its own scene with its own centred origin.
- Master layers live in engine-neutral files (EXR, PNG, JSON).
- All terrain calls go through one `World` wrapper script, so swapping Terrain3D touches one file.
- A named collision-layer table.
- **Do not prepare** for double precision, multi-km seamless planets or voxels everywhere.

**What it means for his ideas.** The hub-plus-portal-planets design is the cheapest possible MMO world shape. Each planet being a separate scene removes the hardest engineering problem (one giant coordinate space) for free. The existing 64 regions can serve as chunk keys. Build **one 1 km hero planet end to end** and measure frame time with his F3 overlay before laying out all ten.

### 3.2 Procedural worlds, procedural items and words-to-item

**Names of things.**
- **Seed**: a number or short text that starts a repeatable random sequence.
- **PRNG**: a pseudo-random number generator, a formula that gives the same "random" numbers for the same seed.
- **Noise**: smooth randomness. Its kinds are Simplex, Perlin, **Worley/cellular** (distance to scattered points) and Value.
- **fBm / octaves**: stacking noise layers, each with double the frequency and half the strength.
- **Domain warping**: bending the coordinates with another noise for swirly shapes.
- **Redistribution exponent**: raising height to a power so valleys flatten.
- **Poisson-disc scatter**: points no closer than a minimum distance.
- **Wave Function Collapse (WFC)**: fill a grid by repeatedly collapsing the cell with the fewest options and passing the consequences to neighbours.
- **Generator version**: the version number of the world-making code.
- **Diff / edit list**: the player's changes, stored apart from the generated base.
- **Affix**: one random stat line on an item. **Prefix / suffix** are its two classic families.
- **Rolled record**: the final rolled numbers, saved.
- **Provenance**: where an asset came from.
- **Retopology**: rebuilding a clean mesh.
- **Recipe factory**: scripts that build parts from parameters.

**How it works inside.**
- **Worlds.** Seeded generation is a pure function: *same seed + same coordinates + same generator version = same output*. Godot's `FastNoiseLite` offers Simplex, Cellular, Perlin and Value noise with FBM, Ridged and Ping-Pong fractal types and domain warping ([Godot class reference](https://raw.githubusercontent.com/godotengine/godot/master/modules/noise/doc_classes/FastNoiseLite.xml)).
  - Red Blob Games gives the working recipe: fBm `e = n(x) + 0.5·n(2x) + 0.25·n(4x)` divided by 1.75, then raise to a power. Pick biomes from two separate maps (elevation and moisture) and scatter trees with Poisson discs ([Red Blob Games](https://www.redblobgames.com/maps/terrain-from-noise/)).
  - **Minecraft** chooses biomes from six independent parameters: temperature, humidity, continentalness, erosion, weirdness and depth. Chunks move through ordered stages: structures, biomes, terrain, features, light, spawn ([Minecraft Wiki](https://minecraft.wiki/w/World_generation)).
  - **Dwarf Fortress** generates, tests and rejects worlds that fail rules, then simulates history ([DF Wiki](https://dwarffortresswiki.org/index.php/World_generation)).
- **The lock-in lesson** (weak source): Valheim fixes what you have explored, but **unexplored areas regenerate with the current formulas**, so new versions change far parts of old worlds ([Cybrancee](https://cybrancee.com/blog/how-does-valheim-world-generation-work/)). Godot does not promise identical noise output across versions, so for long-lived worlds you either copy in your own small noise function or **bake visited chunks to images** [inference].
- **Per-chunk randomness.** Seed every chunk's random generator from `hash(world seed, chunk x, chunk z, layer name)`, so the order chunks are made in never changes them.
- **Items.**
  - Shipped item systems are "base item + a capped number of typed slots drawn from pools gated by item level, with rarity deciding how many slots fill". Path of Exile 2 has magic items with up to 1 prefix + 1 suffix and rares with up to 3 + 3 (the source is internally inconsistent) ([Sportskeeda](https://www.sportskeeda.com/mmo/path-exile-2-item-rarity-affixes-poe2), weak).
  - **Borderlands 4** claims over 30 billion guns from typed parts ([Notebookcheck](https://www.notebookcheck.net/Borderlands-4-to-feature-30-billion-unique-weapons-thanks-to-procedual-generation-and-weapon-customization.1085980.0.html)), and critics call Diablo 4's too-many-combinations problem "affix bloat".
  - The safe rule: **rules compute numbers; dice or AI only pick IDs**. Use a hard power ceiling per rarity, plus a nightly test that rolls 100,000 items and checks none exceeds it [inference].
- **Words-to-asset, October 2026.** Hosted text/image-to-3D costs about **C$0.13 to C$0.86 per model** and takes about 1 to 5 minutes. Every source agrees the output needs post-processing: messy topology, baked lighting that fights a cel shader, random scale and pivot, style drift between prompts, and no match to his 65-bone skeleton.

| Service | Price facts | ≈ CAD per model | Commercial terms |
|---|---|---|---|
| Tripo | Free 200 credits/month (≈13 models, public, **non-commercial**); Pro US$20/mo ≈ C$28.50 for ≈200 models; Max US$90/mo ≈ C$128 for ≈1,660 ([Tripo](https://www.tripo3d.ai/pricing)) | ≈C$0.23 Pro, ≈C$0.13 Max | Paid = commercial |
| Meshy | 30 API credits for full text-to-3D; rigging 5 credits; `lowpoly` model type retired 2026-10-30 ([Meshy API](https://docs.meshy.ai/api/pricing.md)); Pro price conflicts between reviews (US$14.50 vs US$20) | ≈C$0.62 to C$0.86 | Free outputs CC BY 4.0 (credit required); paid users own outputs ([Meshy](https://meshy.ai/pricing)) |
| Stability SF3D | ≈US$0.07/call via a host (weak) | ≈C$0.10 | Free under US$1M revenue (per `research/2026-10-12-image-ai-on-an-8gb-laptop.md`) |
| Local Hunyuan3D 2.x | Shape only is realistic on 8 GB; the full texture pipeline needs ≈29 GB | C$0 (electricity) | Licence excludes the EU, UK and South Korea |

Quality claims about these tools come from vendor or affiliate-style reviews with no shown test outputs ([Indie Hackers](https://www.indiehackers.com/post/best-ai-3d-model-generator-in-2026-i-tested-9-of-the-best-and-here-is-what-i-found-70ecab1a0a), [Trify3D](https://trify3d.com/blog/what-ai-makes-game-models-the-best), [Meshy blog](https://www.meshy.ai/blog/best-ai-tools-for-3d-game-assets)), so treat them as unproven.

The **hybrid route** is the only one where output stays editable, in-style and nearly free. A language model fills in parameters (enum IDs only) for Blender recipe scripts and a parts library. A Jan 2026 preprint found an LLM writing a compact procedural graph compiled 89% of the time, against 30% for raw Blender code ([Proc3D](https://arxiv.org/html/2601.12234v1)). **Blender MCP** (a community add-on that lets an AI drive Blender) has **no authentication on its socket** and a code tool its own README calls dangerous, so keep it on localhost ([blender-mcp](https://github.com/ahujasid/blender-mcp)). His session already exposes Blender and Godot MCP tools.

**Best games to learn from:** Minecraft (multi-parameter biome lookup, staged chunks), Valheim (rings of danger by distance, a frozen-once-explored lesson), No Man's Sky (seed in, diffs out; one 64-bit seed, servers store little, [Wikipedia](https://en.wikipedia.org/wiki/No_Man%27s_Sky)), Dwarf Fortress (reject and retry), Spelunky (guaranteed path, then fill), Borderlands and Path of Exile (part and affix systems), Dreams (save the edit list, not the mesh).

**Cheap vs expensive (route ladder):**

| Route | Money per asset | Setup | Rebuild trigger |
|---|---|---|---|
| A. Parts + palette + rules (no AI) | C$0 | 1 to 2 weeks + art per part | Renaming IDs after saves exist |
| B. + words → parameters (LLM picks IDs) | ≈C$0.0003 per call | 3 to 7 days | Vendor shutdown (keep behind one interface) |
| C. + Blender headless recipe factory | C$0 | 1 to 2 weeks | Blender upgrade without a versioned cache key |
| D. + hosted 3D generation, capped and reviewed | C$0.13 to C$0.86 | 3 to 7 days + cleanup script | Retired models, licence changes |
| E. Local 3D generation on 8 GB | C$0 | High, fragile on Windows | Needs a bigger GPU for textures |

**Cheapest proof** (written before results, stop buying at C$15):
1. **World:** a 512 × 512 seeded island. It passes if the same seed twice gives byte-identical heights, and a player edit survives reload as a diff.
2. **Items:** 20 parts, 12 affixes, 3 rarities and a 100,000-roll balance test.
3. **Words:** 30 phrases go through keyword match and then a small model with enum-only output. It passes if at least 27 of 30 give a valid recipe. Cost ≈C$0.01.
4. **Hosted 3D:** the same 10 prompts through the Tripo free tier. Optionally buy one US$10 credit pack (≈C$14.25). Score each model on scale/pivot, triangle budget, toon-shader look and under 10 minutes of cleanup.

**Lock-ins:**
- Store `world_seed`, `generator_version` and per-layer versions in every world file.
- Use per-chunk hash randomness.
- Keep edits as a diff list keyed by chunk and object ID.
- Keep rolled item records plus provenance fields (vendor, model, version, date, plan, prompt hash).
- Pin the Blender version in the recipe cache key.
- **Do not build yet:** erosion, climate or history simulation; a WFC town generator; multi-vendor routers; or training his own 3D model.

**What it means for his ideas.** "Infinite world" and "words-to-item" are both realistic as **rules plus data**, not as raw AI output. Generated items must sit inside the gear-tier grind: cap them by skill tier, as section 5's player evidence also suggests.

### 3.3 Skilling and the System: two layers, and a curve that can actually be infinite

**Names of things.**
- **Gathering, processing and production skills**: turn nodes into raw material, raw into intermediate, intermediate into end items.
- **Support skill**: changes movement, survival or access rather than items.
- **Use-based levelling**: doing an action raises it.
- **Points-spend**: earned points are spent on a tree.
- **Class-bound skills**: your class decides which skills you have.
- **Specialisation**: a chosen branch that trades breadth for depth.
- **Mastery / prestige**: a layer after the cap.
- **Milestone unlock**: a feature that appears at a set level.
- **Virtual level**: a displayed level past the cap.
- **Total level**: the sum of all skill levels.
- **Invisible boost**: counts for checks but does not change the shown number.
- **Node**: a rock, tree or fishing spot.
- **Depletion / respawn**: a node runs out, then comes back.
- **Bonus table**: a side roll for a gem.
- **Guaranteed gain / pity floor**: progress forced after a dry spell.
- **Receipt**: a saved record of why XP was awarded.

**How it works inside.**
- **Four numbers make almost any gathering skill:** requirement level, action time (set by the tool), success chance (set by level), and XP payout.
  - In OSRS, **better pickaxes do not improve luck, they shorten the time between attempts**: bronze 8 ticks, rune 3, crystal about 2.75 (a tick is 0.6 s) ([OSRS Wiki: Mining](https://oldschool.runescape.wiki/w/Mining)).
  - Success chance is a straight blend between a "level 1" and a "level 99" value in 256ths: `(1 + floor(low·(99−L)/98 + high·(L−1)/98 + 0.5)) / 256`. The example: monkfish 48/90 gives 31.25% at level 74 ([OSRS Wiki](https://oldschool.runescape.wiki/w/Skilling_success_chance)).
  - Each other player chopping the same tree gives you +1 invisible level, up to +10, which softens crowding ([OSRS Wiki: Woodcutting](https://oldschool.runescape.wiki/w/Woodcutting)).
  - Ultima Online's **Guaranteed Gain System** forces +0.1 skill after a set time without a gain, on the server clock, so bad luck cannot stall progress ([UO](https://uo.com/wiki/ultima-online-wiki/technical/previous-publishes/2002-2/2002-publish-16-part-2-23rd-july/)).
  - FFXIV crafting is a two-bar minigame: Progress must fill before Durability runs out; Quality and condition swing (Good ×1.5, Excellent ×4) ([FFXIV wiki](https://ffxiv.consolegameswiki.com/wiki/Crafting)). Players solve it with outside tools, so it is a "solved puzzle".
- **XP curves.**
  - **OSRS XP** is exponential. Each level costs about 10% more than the last, and the requirement doubles every 7 levels, so **level 92 is half of level 99** (13,034,431 XP). XP caps at 200 million per skill ([OSRS Wiki: Experience](https://oldschool.runescape.wiki/w/Experience)).
  - **That shape cannot be infinite.** The project's draft curve (level cost = 50 × 1.08^(L−1)) passes the ceiling of a standard 32-bit whole number (about 2.15 billion) near level 200 (researcher calculation).
  - A **power curve** stays sane: cost per level = a × L^p with p between about 1.3 and 2. Doubling your level then costs about 5 to 8 times the total XP. Add "tier knees" (a ×1.5 to ×3 step at each tier boundary) to keep the felt walls of a long, slow grind.
  - Minecraft's three straight-line segments are the simplest knee design ([Minecraft Wiki](https://minecraft.wiki/w/Experience)).
  - Choose numbers by **time per level**, not by formula taste ([Game Developer](https://www.gamedeveloper.com/design/quantitative-design---how-to-define-xp-thresholds-)).

**Two layers for Tyler** [inference]:
- **Layer 1, knowledge skills.** The ten real-life skills, levelled only by checked real work, uncapped.
- **Layer 2, action skills.** Mining, woodcutting, building, cooking, crafting, fighting and movement, levelled by play, capped or soft-capped.
- Layer 1 decides what you may build or unlock; Layer 2 is the moment-to-moment game. Real learning never becomes grindable.

**Ways a level can come from proof** (cheapest first):

| Option | How | Running cost | Weakness |
|---|---|---|---|
| A. Self-report + note | Tell the System what you did; fixed XP table | C$0 | Easy to fool yourself |
| B. Rule check on a file | Project builds, tests pass, a commit exists, a Blender file saved | C$0 | Only measures what a rule can |
| C. AI judge with a rubric | A model scores work into bands, writes "why it counted" | C$0 local; cloud a few cents per check **[not verified]** | Can be flattered or wrong |
| D. Outside person | Friend or teacher reviews | C$0 | Slow |
| E. Sensors / watcher | Dated photos, Mother Sentinel file events, commit hooks | C$0 | Privacy, false positives |

**Recommended default:**
- B for code, Godot and systems.
- B + C for writing, art, 3D and prompt craft.
- E for Life and real-life tech.
- D for the top rung of each skill.
- Start with A + B only.

**Best games to learn from:**
- OSRS: tiers that each have a look, an unlock and a tool; total level.
- Stardew Valley: 10 levels, a two-way profession choice at 5 and 10, a mastery layer after, and a "first level-up of the day" ritual ([Stardew Wiki](https://stardewvalleywiki.com/Skills)).
- Valheim: use-skills with visible effects; a Rested buff gives +50% XP.
- FFXIV: chain and first-time bonuses; timed nodes.
- WoW Dragonflight: crafting orders as a service. Its knowledge points show the risk: "much harder to level", and players needed trackers.
- Dragonwilds: RuneScape skills in a base-building game; its cap was raised from 50 to 99 after launch ([Dragonwilds Wiki](https://dragonwilds.runescape.wiki/w/Skills)).
- EVE: a real-time skill queue that trains offline.

**Bot lesson.** Jagex banned over 6.9 million accounts in 2023 and says anti-bot changes also hurt normal players ([Jagex via OSRS Wiki](https://oldschool.runescape.wiki/w/Update:Bots,_Bans_and_Appeals:_An_Update)). One-click-repeated loops invite automation. A friends server with proof-based XP is naturally bot-proof.

**Cheap vs expensive.**
- Cheap: Valheim-style use-skills (one number per action), a power-curve formula in data, and rule checks (all C$0, days).
- Expensive: FFXIV-style craft minigames per skill, AI judging at scale, offline training with server clocks.

**Lock-ins:**
- **Save total XP plus the curve version, never the level.** Compute the level on load, and store `highest_level_reached` so a curve change never takes a level away.
- `max_level = 0` means no cap.
- Never print "out of N" for total level (OSRS's cap rose from 1,782 to 2,376 as skills were added, [OSRS Wiki](https://oldschool.runescape.wiki/w/Total_level)).
- Save receipts with `reason_text` and `proof_ref`.
- Keep recipes and nodes as data tables.
- Send every award through **one XP function** that emits signals: `xp_awarded`, `level_changed`, `unlock_granted`, `proof_checked`.

**What it means for his ideas.**
- Each skill planet gets a loop that echoes the real skill: code powers machines, writing unlocks library doors, art paints the sky. Keep each loop optional so the game is fun on days without real work.
- His rules "no streaks" and "never take levels away" rule out death penalties on knowledge skills.
- A guaranteed floor must be framed as "a floor per proof", never a daily streak.

### 3.4 Combat: a hybrid of WoW rhythm and one dodge is the best feel per hour of work

The WoW doc (`research/2026-10-12-mmo-combat-feel-and-plan.md`) already covers the 1.5 s GCD, 400 ms queue window, swing timers, resources, casts and interrupts, threat, diminishing returns and an 11-slice plan. This section adds the rest.

**Names of things.**
- **Tab-target**: lock one enemy; abilities act on it.
- **Action / skillshot**: attacks are shapes you aim.
- **Hybrid / soft target**: the camera picks the target, plus a dodge.
- **Tick-based**: everything decided on a fixed beat.
- **GCD (global cooldown)**: a shared timer between main abilities.
- **oGCD and weaving**: off-GCD buttons squeezed between main abilities.
- **Animation lock**: how long a move commits you.
- **Clipping**: delaying your next GCD by over-weaving.
- **Proc**: a chance effect on hit. **PPM** is procs per minute.
- **Crit**: a critical hit for bonus damage.
- **Mitigation**: damage reduction.
- **Stat squish**: a one-off cut to all big numbers.
- **i-frames**: invulnerable frames during a dodge.
- **Endurance**: a dodge resource.
- **Windup / active / recovery**: an attack's three phases.
- **Hitbox / hurtbox**: the shape that hits / the shape that can be hit.
- **Hit-stop**: a few frozen frames on impact.
- **Root motion**: the animation itself moves the character.
- **Motion value**: an attack's damage as a percentage of the weapon.
- **Priority list**: "use the first ready ability", as opposed to a fixed **rotation**.

**How it works inside.**

| Model | Inside | Animation cost | Netcode cost later | Examples |
|---|---|---|---|---|
| Tab-target + GCD | Lock a target; a range/facing check; a shared timer spaces abilities | Low | **Low** (server checks range and timers) | WoW, FFXIV |
| Action / skillshot | Shapes in the world, aim with the camera | High (hitboxes aligned to clips) | High (rewind, prediction) | Monster Hunter, Souls-likes |
| **Hybrid** | Soft target + GCD abilities + one dodge with i-frames | Medium | Medium | GW2, ESO, WoW soft target |
| Tick (0.6 s) | Everything on a beat; positions are squares | Low | Lowest | OSRS |
| Weave (GCD + oGCDs) | 2.5 s GCD, ≈0.7 s lock per oGCD, two fit after an instant cast | Low to medium | Medium | FFXIV ([Icy Veins](https://www.icy-veins.com/ffxiv/healer-combat-mechanics), [The Balance](https://www.thebalanceffxiv.com/jobs/ranged/dancer/advanced-guide/)) |
| Commitment (Souls) | Every move commits; stamina + i-frames; equip load sets roll type (light <30%, medium 30–70%, heavy >70%) | Highest | Highest | [Elden Ring Wiki](https://eldenring.wiki.gg/wiki/Equip_Load) |

**The numbers inside.**
- **OSRS** uses two rolls on a 0.6 s beat.
  - Attack roll = effective level × (equipment bonus + 64), against a defence roll built the same way.
  - Hit chance = attack/(2·defence + 1) when defence is bigger, otherwise 1 − (defence + 2)/(2·(attack + 1)). (These hit-chance steps come from a 2019 community explainer, [The Oatrix](https://theoatrix.net/post/how-defence-works-in-osrs), weak.)
  - Max hit = floor((effective strength × (strength bonus + 64) + 320)/640) ([OSRS Wiki](https://oldschool.runescape.wiki/w/Damage_per_second/Melee)).
  - Worked example: level 80 vs Defence 60 hits about 74% of the time with a max hit of 20.
  - The rule never quite reaches 0% or 100%, which keeps weak characters in the game.
- **WoW armour** is a saturating curve: reduction = Armor/(Armor + constant), capped at 75%, so each extra chunk of armour helps less ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Armor), flagged outdated).
- **WoW's squishes** happened because item levels inflated and **raid boss health risked overflowing 32-bit numbers**. Most numbers went to about 4% of before ([Warcraft Wiki: Stat squish](https://warcraft.wiki.gg/wiki/Stat_squish)).
- **GW2's dodge:** endurance of 100, each dodge costs 50, regen 5/s, the roll lasts 0.75 s ([GW2 Wiki](https://wiki.guildwars2.com/wiki/Dodge)).
- **Monster Hunter:** each attack is a motion-value percentage, and each monster part has its own defence by damage type ([GamerGuides](https://www.gamerguides.com/monster-hunter-generations/weapon-breakdowns/weapons/motion-values)).
- **WoW today:** 13 classes and 40 specs. Talents come in three layers: a shared class tree, a spec tree and a smaller "hero" tree at level 71 ([Warcraft Wiki: Talent](https://warcraft.wiki.gg/wiki/Talent)). Secondary stats are close in value and tuned by simulation ([Icy Veins](https://www.icy-veins.com/wow/demonology-warlock-pve-dps-stat-priority)).
- **WoW threat:** 1 damage = 1 threat, a heal = 0.5. Switching targets needs +10% threat in melee or +30% at range. Tank stances multiply threat by 5. After a 2011 hotfix raised tank multipliers, threat "matters much less" ([Warcraft Wiki: Threat](https://warcraft.wiki.gg/wiki/Threat)).

**Suggested damage pipeline** [inference; the order is the point]:
1. Base = ability coefficient × (weapon + power).
2. Add flat bonuses, then additive % bonuses summed, then a few named multipliers.
3. Roll crit once (×2 default).
4. Apply the armour curve, then resistance, then "damage taken" modifiers.
5. Shields absorb before health.
6. Emit **one event with every number** for the combat log, floating text and tests.

**Ability architecture.** An ability is a data record:
- an **effect** is an instant, timed or periodic change;
- an **attribute** = base + flat + %;
- a **tag** (like `state.stunned`) replaces dozens of true/false flags;
- a **cue** (sound or particle) never contains game logic.

Candidate add-ons:
- **GodotGAS**: GDScript, MIT, v1.1.1 updated 1 Oct 2026. It says both "minimum 4.6" and "4.7+", and has **no networking yet** ([Godot Asset Store](https://store.godotengine.org/asset/indiegamedad/godotgas/)).
- **Forge**: C# only ([Asset Library](https://www.godotengine.org/asset-library/asset/4239)).
- His own JSON plus one runner (WoW doc route A, about 6 to 8 helper runs) is enough for the first slices.

**Animation and feel.**
- **Anticipation** lasts longer for enemies than for the player.
- The cheapest feel gains are hit-stop, camera shake and cancel windows.
- The real cost is **clips per species × weapon archetype × class move**. Map every weapon to an **archetype move set** (blade, thrust, bash, bow, staff, unarmed), so a hand-made weapon needs only an archetype tag, reach, grip point and stats.

**Best games to learn from:**
- WoW: GCD rhythm, threat, phases.
- FFXIV: weaving, roles.
- GW2: the endurance dodge, no mandatory healer.
- OSRS: rolls, the soft combat triangle, tick determinism.
- Dragonwilds: stamina-paid attacks, dodges and blocks; parries refund stamina; no combat triangle ([Dragonwilds Wiki](https://dragonwilds.runescape.wiki/w/Damage_Type)).
- Monster Hunter: parts and motion values.
- Souls games: equip load drives the roll.

**Cheap vs expensive (staged plan, all ≈C$0 except optional packs):**
- Stage 0, about 1 to 2 days of helper runs: one character, one dummy, one monster, soft/tab target, GCD, 3 abilities, one resource, hit numbers.
- Stage 1: cast bars, nameplates, interruptible casts.
- Stage 2: statuses with diminishing returns, procs, gear-granted abilities, rarity table.
- Stage 3: roll with charges or endurance, dash, flight rules, mounted state.
- Stage 4: a companion and a threat table.
- Stage 5: a **balance bot**. It runs 1,000 seeded fights of "character vs dummy for 60 s" headless and prints damage per second and time-to-kill, using Ian Schreiber's cost-curve method ([Game Balance Concepts](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)) and the "double it or halve it" rule for first guesses.
- **Do not build prediction or rollback now.**

**Lock-ins, ranked by cost to fix later:**
1. **One `resolve_hit()` function** decides every hit.
2. All randomness goes through one seeded generator per fight.
3. All timers run on one shared scaled clock (no Timer nodes for rules).
4. Abilities are data records with a `schema` version.
5. Cues are separate from rules, so a server can skip graphics.
6. Stats are stored as base + modifiers, so a friend can be scaled to any level (ESO's One Tamriel lesson, section 4).
7. Keep one shared hurtbox size for every species (a small species would otherwise be harder to hit), with attach points per body. WoW had to shrink sheathed tauren weapons because they clipped the ground ([Engadget](https://www.engadget.com/2008-03-27-size-matters-tauren-shrinkage.html)).

**What it means for his ideas.**
- "WoW-style fights" plus "uses any weapon he makes" plus movement powers points to a **hybrid**: GCD rhythm with a soft target, plus one roll as the movement skill.
- Movement powers are off-GCD abilities with charges or a stamina bar.
- A mount is a `mounted` tag that swaps the movement set and blocks most abilities.
- Flying stays a travel power (the existing rule) unless air combat is chosen deliberately.
- Tab-target-style rules tolerate 100 to 200 ms of lag, which makes the friends server far cheaper.

### 3.5 Encounters, monsters, dungeons, AI and the safe dome

The dome plan (`ideas/2026-10-12-monsters-bosses-dome-plan.md`: rings, tiers, poise, leash, pylons, edge-night siege, slices S0 to S13) and the dungeon kit (`research/2026-10-12-world-look-and-dungeons.md`: 4 m pieces, sockets, pity, mimic) already exist.

**Names of things.**
- **Mob**: any hostile creature. **Trash**: weak, plentiful mobs. **Elite**: a tougher variant. **Rare spawn**: a named one with a long respawn. **World / dungeon / raid boss**.
- **Spawn table**: a weighted list of what a spawner can create.
- **Leash / evade**: chase limit, then reset home.
- **Aggro radius**: the distance at which a mob notices you.
- **Social aggro**: neighbours join in.
- **Tolerance timer**: mobs go passive after you stand near them for a while.
- **Telegraph**: the warning before an attack.
- **Phase**: a scripted health or time stage.
- **Adds**: extra mobs mid-fight.
- **Enrage**: hard (a timer, then a wipe) or soft (steadily harder).
- **Soak / spread / stack / tank swap**: multiplayer-only mechanics.
- **Affix**: a modifier on a mob (fast, shielded, explodes).
- **FSM (finite state machine)**: one active state with switching rules.
- **Behaviour tree**: a tree of "try this, else that" checks.
- **Utility AI**: score each action, pick the best.
- **GOAP**: a planner that chains actions toward a goal.
- **Director**: a pacing supervisor.
- **Blackboard**: shared AI memory.
- **RVO avoidance**: crowd spacing.
- **Claim / ward**: a permission zone.
- **Upkeep / decay**.

**How it works inside.**
- Every encounter is the same parts: a spawn record, a threat/aggro rule, an attack list with tells, and a reward table.
  - OSRS mobs attack players only up to twice their own level, measure range from their spawn point, and go passive after **10 minutes** of tolerance ([OSRS Wiki](https://oldschool.runescape.wiki/w/Aggressiveness)).
  - OSRS dropped player-count-based respawn speeds in 2014 ([OSRS Wiki: Respawn](https://oldschool.runescape.wiki/w/Respawn)). **Never tie respawns to crowd size**; scale monster count caps instead.
  - WoW enrages run 3 to 10 minutes hard, or soft (e.g. +15% damage every 30 s) ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Enrage_(mechanic))).
- **Boss building.** Two designer accounts agree: build bosses from a **library of reusable attack blocks** (telegraph, hit, recover) plus a phase table in data.
  - Psychonauts 2's "Maneuvers" let animators swap clips without rebuilding a fight ([Game Developer](https://www.gamedeveloper.com/marketing/using-a-modular-system-of-maneuvers-to-design-i-psychonauts-2-i-s-boss-fights-in-a-hurry)).
  - A GW2 raid designer layered sound, a dialogue line and a direction marker before one big hit, cut dead time, reworked a dull mechanic after a prototype, and read "players laughing" as the fun signal ([ArenaNet](https://guildwars2.com/en/news/encounter-design-killing-players-in-fun-and-interesting-ways)).
  - The cheapest difficulty dial is **telegraph length**.
  - Log the cause of every death; the attack that kills most is either unreadable or too punishing.
- **Dungeons.** Spelunky walks a guaranteed path through a 4 × 4 room grid (a die roll: 1–2 left, 3–4 right, 5 down) and fills the side rooms randomly ([Tiny Subversions](https://tinysubversions.com/spelunkyGen/)). Hades hand-builds rooms and recombines them, with room shape driving the enemy kit ([Kotaku](https://kotaku.com/hades-level-design-is-less-random-than-it-seems-1845254545)).
  - A Spelunky-style walk across his piece kit is about 100 lines.
  - Design rooms around **verbs, not weapon types** (something to break, cross or reach), so "bring any weapon" works.
  - Scale for 2 to 5 friends by adding elites and multiplying boss health, never by shortening telegraphs.
- **AI.** Behaviour trees:
  - A **sequence** runs children until one fails. A **selector** tries children until one succeeds.
  - Trees are often ticked at 5 Hz, with about 7 children per node as a practical limit ([Game AI Pro](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter06_The_Behavior_Tree_Starter_Kit.pdf)).
  - Utility AI normalises inputs to 0–1, remaps them through response curves and multiplies the results (any zero vetoes). Add a consideration to stop flip-flopping ([Game AI Pro 3](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf)).
- **The Left 4 Dead Director:**
  - A per-player intensity number rises with damage taken and nearby kills.
  - The cycle is Build Up, a 3 to 5 s peak, a fade, then **30 to 45 s of relax**.
  - About 75% of waves spawn behind the team, specials only out of sight.
  - The Director changes **how often** threats come, not how strong they are ([Valve paper](https://steamcdn-a.akamaihd.net/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf)).

| AI approach | Verdict for Tyler |
|---|---|
| FSM in GDScript reading attack records from data | **Use now** for ordinary monsters (his script already is one) |
| Behaviour tree: **LimboAI** v1.8.1 (20 Aug 2026) is built on Godot 4.7.2 ([releases](https://github.com/limbonaut/limboai/releases)); Beehave v2.9.3 lists 4.7 ([releases](https://github.com/bitbrain/beehave/releases)) | Try on the first boss or NPC routines |
| Utility AI hand-rolled (≈200 lines) | Later, for ecosystem creatures (graze/herd/flee) |
| GOAP | Skip |
| Boss timeline in data | **Primary for bosses** |
| Director-lite (one intensity number, 4 phases) | About one helper hour; try after the first combat slice |

**Godot navigation for big worlds** ([Godot docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationmeshes.rst), [optimisation](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_optimizing_performance.rst)):
- Bake one navmesh per chunk with a baking box plus `border_size`, from **simple collision shapes, not visual meshes**, on a background thread.
- Do not re-path every frame. Unreachable targets are the most expensive queries.
- `NavigationAgent3D` computes a path but never moves its parent; you call `get_next_path_position()` and move it yourself ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationagents.rst)).
- No agent-count benchmark exists. A test hypothesis is 16 to 32 active chasers within about 60 m, path updates staggered to 4 to 5 Hz, and avoidance only for packs.
- Write movement behind one "destination → next step" function so steering can be swapped later.

**Safe zones in other games** (five games, five models):

| Game | Model |
|---|---|
| Valheim ward | 32 m radius; **permissions only; does not repel monsters** ([Valheim Wiki](https://valheim.fandom.com/wiki/Ward)); a separate shield generator covers 30 m and burns fuel (weak guide) |
| Enshrouded Flame Altar | Stepped cubes 40/80/120/160 per side, up to 10 altars; edits outside a zone reset after 30 minutes ([Enshrouded Wiki](https://enshrouded.wiki.gg/wiki/Flame_Altar)) |
| Rust tool cupboard | Area projected from linked foundations; upkeep paid in materials; decay times twig 1 h to armoured 12 h ([Rust Wiki](https://wiki.facepunch.com/rust/the_tool_cupboard)) |
| Conan Exiles | Decay ticks only while the owners are offline; a login resets it (weak) |
| Valheim / Palworld raids | Valheim raids fire on a timed roll only near a base of 3+ structures (weak); Palworld players switch raids off when late raids get too hard (weak) |

His design (a **monster-free** dome grown by a skill) is simpler than any of these for single-player.

**Cheap vs expensive:**
- Dome = a list of circle records, a point-in-circle check every 0.25 s, and a soft "turn back" at the edge (C$0, no navmesh rebakes when it grows). The expensive version carves the navmesh on every growth.
- Raids = timer + condition ("home, 3+ structures") + an off switch, never deleting what he built.
- Content multipliers instead of new models: tier tables, palette swaps, **affixes** (6 to 8 affixes × 3 base mobs ≈ 20 variants), young/elder sizes, reused boss rigs with new attack lists.
- A first playable needs about 5 to 6 mob models, 2 bosses and 1 dungeon of 14 to 16 pieces [inference].

**Lock-ins:**
- Attack data and perception parameters live outside the AI "brain", so swapping a state machine for LimboAI changes only the brain script.
- Safe zones are records with empty `owner` and `permissions` fields now. The dome then needs **two separate rules**: one keeps monsters out, the other controls who may build or open things (the Valheim split).
- Monster logic must later run on the server, with clients only displaying it.
- Keep one radius source of truth. The code currently has a 160 m figure while the plan says 150 m.

**What it means for his ideas.** Stepped dome sizes tied to the construction skill are easy to show and test. The notes suggest 32, 48, 64, 96 and 128 m as starting numbers, against the 150 to 160 m in his own docs (section 8 asks him to pick). An anchoring rule (a pylon counts only if connected to the existing zone) stops far-away pylons stretching it. "The woods notice you" works as a director with a relax phase rather than constant spawns.

### 3.6 Progression, classes, species, items, loot, economy, quests, mounts and companions

What already exists:
- `research/2026-10-11-classes-races-animation.md`: shared skeleton, "thin" classes made of tag + swappable animation library, species cost.
- `research/2026-10-11-movement-abilities-gear-rarity.md`: one utility slot, rarity levers, the stacking formula (base + flat) × (1 + Σ increased) × Π more, rank budget points.
- `research/2026-10-12-gear-attach-and-item-records.md`: item record v2.

**Names of things.**
- Class and roles:
  - **Class**: kit plus role tag.
  - **Spec**: a variant of a class.
  - **Job**: a class you swap by weapon, FFXIV style.
  - **Classless**: power comes from skills.
  - **Archetype**: a shared template many classes reuse.
  - **Body plan**: a skeleton family.
- Stats:
  - **Primary / secondary stats**.
  - **Item level (ilvl)**: one number summarising an item's power budget.
  - **Stat budget**: how that power is split.
  - **Slot weight**: how much each equipment slot is worth.
  - **Soft / hard cap**.
- Item pieces:
  - **Socket**: a gem slot.
  - **Set bonus**.
  - **Transmog**: looks separate from stats.
  - **Horizontal vs vertical progression**: more options vs more power.
- Loot:
  - **Drop table / weight / roll**.
  - **Pity**: bad-luck protection, either soft (a rising chance) or hard (a guarantee).
  - **Smart loot**: biased toward what you can use.
  - **Definition vs instance**: the item type vs one dropped copy.
  - **Binding**: an item stuck to a character or account.
- Economy:
  - **Faucet / sink**: where currency enters and leaves.
  - **Soft / hard currency**.
  - **Inflation / velocity**.
- Quests:
  - **Quest state machine**.
  - **Objective / trigger / journal / tracker**.
  - **Radiant quest**: a template filled at runtime.
  - **Quest points**: gates.
- Mounts and companions:
  - **Mount type vs skin**.
  - **Skyriding**: momentum flight as a game in itself.
  - **Companion / pet / follower**.
  - **Level sync / scaling**.

**How it works inside.**
- **Gear tiers are the cheapest progression system there is.** OSRS uses eight metal tiers gated by level: Bronze 1, Iron 1, Steel 5, Black 10, Mithril 20, Adamant 30, Rune 40, Dragon 60 ([OSRS Wiki](https://oldschool.runescape.wiki/w/Equipment)). That is one table with requirement, base values and material cost.
- **Stat budget.** The fan-reverse-engineered WoW method (flagged outdated) works like this ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Stat_budget)):
  - Item value = item level × slot weight × rarity multiplier. Chest, legs and head weigh 1.00; shoulders, feet, hands and waist 0.75; wrists and back 0.5625. Blue = 1.1 × green, epic = 1.25 × blue.
  - Procs are costed at stat × expected uptime.
  - Set and socket bonuses sit outside the budget.
  - Schreiber's cost curve generalises it: price each effect, sum the benefits, check that the sum stays at or under the budget, and when unsure make it slightly weak ([Game Balance Concepts](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/)).
- **Rarity colours.** The de facto ladder is grey #9d9d9d, white, green #1eff00, blue #0070dd, purple #a335ee, orange #ff8000 ([Warcraft Wiki: Quality](https://warcraft.wiki.gg/wiki/Quality)). Always add a text label and an icon border shape so colour-blind players are never blocked.
- **WoW gear tracks.** Five upgrade tracks of six ranks each overlap by about 4 item levels, at 20 crests per step ([Icy Veins](https://astro.k.icy-veins.com/wow/world-of-warcraft-gear-upgrading-guide)).
- **Pity.**
  - The clearest public template is a counter, a soft ramp from about pull 74, a hard cap at 90, a guarantee after a loss and carry-over ([HostedGG](https://hostedgg.com/wiki/genshin/wish-pity-system), weak).
  - For drops (weak source): with no pity, about 0.6% of players would go 100 kills without a 5% item (0.95^100). A rising-chance counter fixes the long tail ([abratabia](https://abratabia.com/game-economy/loot-and-gacha.php)).
  - Cheapest version: one counter per character per table, about 10 lines.
- **Smart loot.** Diablo 3's "Loot 2.0" narrowed stat ranges, skewed drops toward your class, and shut down its real-money auction house ([Game Wisdom](https://game-wisdom.com/critical/loot-2-0-and-diablos-fourth-revival), weak). Fewer, stronger rolls beat junk.
- **Economy.**
  - Count every faucet and give it a matching sink.
  - Model currency over 30/60/90 days for casual, engaged and ceiling players.
  - "Start tight and loosen" ([Unity guide](https://unity.com/resources/game-economy-design-guide), vendor; only the faucet/sink logic transfers).
  - For a friends server (10 or fewer), the needs are vendor prices, direct trade and one or two sinks (repair, upgrade fees, cosmetics). **Skip an auction house.**
- **Quests.**
  - WoW markers: gold "!" means available, "?" means ready to turn in, silver means future. There is a 35-quest log limit and over 40,000 quests exist ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Quest)).
  - **OSRS quest points**: 1 to 6 per quest, 343 total, used as gates ([OSRS Wiki](https://oldschool.runescape.wiki/w/Quest_points)).
  - **Skyrim's Radiant** fills placeholder "aliases" from world data and starts quests from game events ([Creation Kit wiki](https://ck.uesp.net/wiki/Radiant_Story)).
  - Elden Ring has no quest journal, so players lean on wikis ([Game Developer](https://www.gamedeveloper.com/game-platforms/narrative-design-in-elden-ring)).
  - Quest types run kill / escort / defence / gather / delivery / interaction. Avoid chaining gather into delivery ([Game Developer](https://www.gamedeveloper.com/design/7-mmo-quest-types-and-how-to-use-them)).
- **Mounts.**
  - WoW: mounting is a 1.5 s cast broken by movement or damage; the collection is account-wide; skyriding reaches up to 830% speed ([Warcraft Wiki: Skyriding](https://warcraft.wiki.gg/wiki/Skyriding)).
  - FFXIV prices teleports (a free home slot with a 15-minute cooldown, a "favoured" destination at half price) ([FFXIV wiki](https://ffxiv.consolegameswiki.com/wiki/Travelling)).
  - Flying breaks level design, so allow flight only in marked zones at first.

**Godot quest, dialogue and inventory candidates** (checked 2026-10-12):

| Candidate | Status | Licence |
|---|---|---|
| Dialogue Manager | v4.1.0 "for Godot 4.7" (dated 04 Sep, no year shown) ([releases](https://github.com/nathanhoad/godot_dialogue_manager/releases)) | Not seen on page |
| Dialogic 2 | 2.0 Alpha 20, Godot 4.5+, fixes for 4.7; still alpha ([releases](https://github.com/dialogic-godot/dialogic/releases)) | MIT |
| Yarn Spinner | v0.3.22 (May 2026), **needs C#** ([GitHub](https://github.com/YarnSpinnerTool/YarnSpinner-Godot)) | MIT |
| Questify | v1.6.0, 4.7 not stated ([Asset Library](https://godotengine.org/asset-library/asset/2674)) | MIT |
| GLoot (inventory) | v3.0 on master, Godot 4.4+, not backward compatible ([GitHub](https://github.com/peter-kish/gloot)) | MIT |

**Best games to learn from:**
- OSRS: tiers, quest points, classless.
- WoW: stat budget, three talent layers, mount collection, quest markers.
- FFXIV: one character can play every job by swapping its weapon; story-gated unlocks; priced teleports.
- Diablo 3: Loot 2.0.
- Path of Exile and Borderlands: affixes and parts.
- LOTRO: items that level with you.
- Skyrim: radiant templates.
- Elden Ring: item-text lore, and the cost of having no log.

**Cheap vs expensive (CAD):** almost everything here is C$0 and hours to days.

| Item | Cheap | Expensive |
|---|---|---|
| Level curve + tier table | One formula in a data file (hours) | Per-class curves (weeks of tuning) |
| Item budget | Tier × slot × rarity | Full affix pools, gem crafting |
| Loot | Weighted table + pity counter | Server-signed drops (only if tradeable) |
| Quests | Resource + event bus, ≈200 lines | Graph editor add-on (learning cost) |
| Mounts | One recoloured quadruped body plan | New skeleton + 8 to 15 clips per mount |
| Animation sourcing | CC0 packs | Motion capture, quoted at US$20,000 to 50,000 ≈ **C$28,500 to 71,000** (earlier Project doc) |

**Lock-ins.**
- Permanent ids and the alias table.
- Item definition vs instance, and the save format.
- What **rarity vs rank vs tier** each mean.
- The shape of the stat formula and its caps.
- Whether stats are saved or recomputed (see the conflict in section 9).
- Binding and trade rules, currency types, quest event names.
- An `appearance_id` on every item now, so transmog is cheap later.
- A stat stored as a ratio of its tier band, so a future squish is a display change.

**What it means for his ideas.**
- **Abilities attached to gear** replace talent trees for now. The rarity table sets granted-ability slots (common 0, rare 1, epic 2, legendary 3 plus a unique effect), and movement powers are costed by uptime.
- Species differ by stats and a signature power, not by hitbox.
- Keep **three layers apart**:
  - skill rank (real work);
  - game power (capped by the budget formula);
  - cosmetics and titles (free of power).
- Learning drives the first and third directly, and the second only through rank gates. Effort in one skill can never be farmed into combat dominance.

### 3.7 Builder Mode, placement, saving builds and breakable worlds

The base-building report (`research/2026-10-11-base-building-words-to-assets.md`) already set the core:
- every placed thing is a **record in a list** (uid, namespaced part id, transform, params, parent, `format_version`);
- one `apply_command()` with UndoRedo;
- data-only saves;
- socket pieces with a hold-to-free key;
- MultiMesh per part per chunk;
- per-piece health and support fields "even if unused".

**Names of things.**
- **Grid snap**: positions round to a cell size.
- **Socket / snap point / anchor**: a named attachment spot on a piece.
- **Ghost preview**: a see-through piece, green when allowed, red when not.
- **Prefab / blueprint**: a saved group you can stamp again.
- **Command pattern**: every edit has a "do" and an "undo".
- **Structural integrity / stability / support**.
- **Upkeep / decay**.
- **Geometry collection / pre-fracture**: a mesh pre-broken into pieces.
- **Clusters**: groups of pieces that move as one until they break.
- **Voronoi fracture**: a cell-shaped breaking pattern.
- **Debris pool**.
- **Jolt**: Godot's default 3D physics engine for new projects since 4.6 ([4.6 release](https://godotengine.org/releases/4.6/)).

**How it works inside.**
- **Stability is a propagated number, not physics.** Valheim (community values): pieces touching the ground get their material's full support, and each connection loses a fraction. Wood is 100 max / 10 min, losing 1/8 vertically and 1/5 horizontally; stone is 1000 / 100. Removing one piece can start a cascade ([gamever.io](https://gamever.io/knowledge-base/why-your-valheim-build-collapsed-stability-support-and-the-numbers-behind-it), weak).
- **Dragonwilds** measures distance from an anchor. Preview colours run green / yellow / orange / red (red is refused), and later building sets raise the threshold ([allthings.how](https://allthings.how/?p=210929), weak).
- It is about 30 lines of code. Recompute only the connected group touched by an edit.
- **Six ways to break things, cheapest first:**

| Route | Build cost (solo estimate) | Runtime | Network | Fit |
|---|---|---|---|---|
| 1. Swap to a pre-broken model + particles + sound | Hours per piece type; a day for the system | ≈0 | One event | **First**: a tree becomes a stump plus one falling log |
| 2. Hit points + support graph (Valheim style) | 2 to 4 days | Low | A command per edit | **Second**: same data as the stability display |
| 3. Pre-fractured chunks as rigid bodies | 1 to 3 days + art per hero piece | Tens to hundreds of bodies; sleep and fade them | Cosmetic only if the host decides | Later, for walls and boulders |
| 4. Runtime fracture of any mesh | Weeks to months | Spikes | Needs a deterministic seed | Not recommended |
| 5. Voxel world | Months; replaces the art pipeline | Heavy | Chunk deltas | No |
| 6. Heightfield deformation | 1 to 2 weeks | Chunk rebuilds | Chunk deltas | Optional dig/crater effect |

- **How others did it.**
  - Teardown uses 10 cm voxels with **no structural simulation**, chosen for predictability; full destructibility made level design hard ([SE Daily transcript](https://softwareengineeringdaily.com/wp-content/uploads/2024/12/SED1772-Teardown.txt)).
  - Red Faction capped ammo and undid old destruction to protect performance.
  - The Finals runs destruction on its servers and marks some parts indestructible ([The Ringer](https://www.theringer.com/2024/02/02/video-games/destruction-video-games-battlefield-bad-company-red-faction-battlebit-teardown-the-finals)).
  - Unreal's Chaos supplies the concept words (geometry collection, clusters, damage threshold, fields) ([Epic docs](https://dev.epicgames.com/documentation/en-us/unreal-engine/chaos-fields-user-guide-in-unreal-engine)).
- **Networking destruction.** Replicate *commands*, not objects. A placed piece costs a few dozen bytes; a physics debris pile costs continuous bandwidth. The host decides "piece X broke with seed S at tick T", and clients replay the visual locally.
- **Vehicles.** Driving into a house works as a **trigger**: impact = speed × mass compared with the piece's threshold. Everything goes through one `damage(target, amount, kind, source)` function shared by weapons, tools, monsters, falling pieces and vehicles.

**Godot candidates:**
- GodotInGameBuildingSystem: an MIT fork with 3 commits that is likely C# ([GitHub](https://github.com/aurodev/GodotInGameBuildingSystem)). Read it for ideas; **do not adopt it as the foundation**, because it would own the save format.
- ShatterKit 1.0.1: Godot 4.7+, seeded Voronoi fracture, a debris pool of 48 bodies plus a 2,048-shard cosmetic MultiMesh, unlimited commercial use, US$19.99 ≈ **C$28.50**. These are seller claims only ([itch.io](https://indiedevwilliam.itch.io/shatterkit)).
- Godot 4.7 adds editor-only builder conveniences (vertex snapping, 3D ruler) that show the feel to aim for ([4.7 release](https://godotengine.org/releases/4.7/)).

**Best games to learn from:**
- Valheim: support numbers and colours.
- Dragonwilds: anchor distance, ghost mode, repair mode.
- Satisfactory: soft clearance colours.
- Rust: upkeep.
- Enshrouded: stepped build zones; edits outside them reset (a complaint).
- Minecraft Creative: same catalogue, no cost.
- Lego Fortnite: host toggles for hunger, mobs and death.
- Dreams: edit lists, remix permission.
- Factorio: blueprints as text strings.
- Tears of the Kingdom: "attach" as one verb. Making everything physics-driven turned every bug into a physics bug ([Zelda Dungeon GDC write-up](https://www.zeldadungeon.net/?p=211936)).

**Cheapest proof** (3 to 5 days, one test scene, no new art):
1. 20 placeholder boxes as records. Place, move, delete, swap, undo, save and reload, with a ghost that turns green or red.
2. Valheim-style support numbers shown as colours.
3. A `take_hit` function: a tree swaps to a stump plus a falling log; a wall becomes rubble.
4. Spawn 100, 300 and 1,000 pieces across chunks and log physics ms, chunk rebuild ms, draw calls and frame time. These numbers do not exist for Godot 4.7 anywhere else.

**Route ladder (effort at his pace with helpers):**
- Part-record fields now (hours).
- Placement core at chunk G (1 to 2 weeks).
- Stability display (2 to 4 days).
- Damage + broken models (3 to 6 days + one broken model per part).
- Collapse cascade (2 to 4 days).
- Pre-fracture (later, ≈C$28.50 if ShatterKit).
- Multi-select, mirror and terraform (1 to 3 weeks).
- Vehicles (1+ week).
- Voxel destruction: **no**.

**Lock-ins:**
1. **Mesh pieces, not a voxel world.** Changing later means rebuilding all art and the editor.
2. **Pieces as records, not scene nodes.**
3. **Never export a house as one merged mesh.**
4. The generator version and seed + diff.
5. Shared damage-function and event names (`hit`, `broken`, `repaired`).
6. Decide early which scenery is "an instance of a part" (trees, rocks, fences: movable) and which is terrain (not movable).

**What it means for his ideas.**
- "Everything visible can be moved, edited and swapped" works for anything stored as a record.
- "Breakable with real-life physics" is really (a) the right thing happening, (b) instant feedback, and (c) a short chaotic burst of a few dozen bodies that then sleep. Even Teardown fakes structural physics.
- The hard part of "anything can break" is that every piece needs a broken version, drops, a sound and a rule for who may break it. Budget that per **part set**, not per object.
- Split chunk G into G1 placement + save, G2 construction XP + dome radius, and G3 stability display. Breakage comes afterwards.

### 3.8 Multiplayer, servers and backend: friends-scale is cheap if the code is ready

**Names of things.**
- **Listen server**: one player's game is also the server.
- **Dedicated / headless server**: a server program with no screen, running 24/7.
- **Authoritative server**: the server decides what is true; clients only ask.
- **Peer-to-peer**: players talk directly, with no single owner of the truth.
- **Relay**: a middle machine forwards packets so nobody opens router ports.
- **NAT / port forwarding**: the router rule that lets outside traffic in.
- **UDP / ENet**: Godot's default fast transport.
- **RPC (remote procedure call)**: a function you call on another machine.
- **Replication / state sync**: the server copies chosen values to clients.
- **Interest management**: send each player only what is near them.
- **Tick rate**: server updates per second.
- **Interpolation**: draw others slightly in the past for smoothness.
- **Client-side prediction + reconciliation**: your character moves instantly, then the server corrects it.
- **Lag compensation**: the server rewinds targets for fair aimed hits.
- **Rollback**: re-run the simulation when late input arrives.
- **Deterministic lockstep**: send only inputs; every machine runs an identical simulation.
- **Sharding / instancing**.
- **Protocol version**: the network format number.
- **Schema version / migration**: the save format number, and the code that upgrades old saves.
- **Rate limiting**: a cap on actions per second.

**How it works inside.**

| Technique | What it does | For Tyler |
|---|---|---|
| Interpolation | Others drawn ≈100 ms in the past; at 10 snapshots/s the buffer is ≈350 ms, at 30/s ≈150 ms ([Gaffer](https://gafferongames.com/post/snapshot_interpolation/)) | **Always**, for remote players and mobs |
| State sync with a priority accumulator | Send the most important changed objects first within a bandwidth budget ([Gaffer](https://gafferongames.com/post/state_synchronization/)) | Yes, for many placed objects |
| Prediction + reconciliation | Number each input; the server reports the last one it handled; the client replays the rest ([Gambetta](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html)) | Own movement only, and only if lag is felt |
| Lag compensation | Source keeps 1 s of history and rewinds players ([Valve](https://developer.valvesoftware.com/wiki/Source_Multiplayer_Networking?uselang=zh)) | **Skip**: target-lock combat does not need it |
| Rollback | Fighting and physics-sport games (Rocket League: fixed 120 Hz physics) | No |
| Lockstep | RTS games; needs bit-exact maths, and floating point differs across machines ([Gaffer](https://gafferongames.com/post/deterministic_lockstep/)) | No |

**The right model** is one authoritative server holding all the truth: a listen server first, a headless dedicated server later. The **same game code** runs single-player as a host with no guests. Lockstep and rollback are the wrong tools for an open world with building. Sharded MMO technology is unnecessary for 2 to 20 friends ([Gaffer overview](https://gafferongames.com/post/what_every_programmer_needs_to_know_about_game_networking/)).

**Godot 4.7 specifics:**
- The current engine is Godot 4.7.2 (18 Aug 2026), with 57 fixes including a replication bug ([OpenSourceForU](https://www.opensourceforu.com/2026/08/godot-4-7-2-released/)).
- High-level multiplayer = ENet over UDP, `@rpc` modes, a built-in `auth_callback` handshake, and `MultiplayerSpawner`/`MultiplayerSynchronizer`. The server is peer 1. **Forward the UDP port, not TCP.**
- The docs' own security rule: treat all client input as untrusted, validate every RPC argument, rate-limit, and **send intent, not results** ([Godot docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/networking/high_level_multiplayer.rst)).
- ENet's `max_clients` defaults to 32 and can be set as high as 4,095, "though the achievable number may be far lower" ([class docs](https://raw.githubusercontent.com/godotengine/godot/master/modules/enet/doc_classes/ENetMultiplayerPeer.xml)).
- `MultiplayerSynchronizer` visibility is a per-peer on/off filter, **not** full interest management. Object-type properties cannot be synced ([class docs](https://raw.githubusercontent.com/godotengine/godot/master/modules/multiplayer/doc_classes/MultiplayerSynchronizer.xml)).
- "Export as dedicated server" adds a `dedicated_server` tag, runs headless and can strip textures ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_dedicated_servers.rst)).
- **Capacity evidence: only one data point.** CipSoft (makers of Tibia) ran a 3D combat demo on Godot 4.4.1 .NET with the default API over ENet. CPU spiked and clients mass-disconnected at **about 80 to 100 bot clients on a 2-core, 2 GB VM**. Swapping to a TCP library with a custom layer was "significantly" more stable ([Godot forum](https://forum.godotengine.org/t/our-experience-building-an-mmo-tech-demo-with-godot-4-4-1-net-c/134348)).
- **Monsters, physics and placed objects** load the server more than player count. Valheim re-sends whole objects on any change and degrades around 5 to 6 players in community testing ([Edgegap](https://edgegap.com/blog/valheim-multiplayer-game-backend-deep-dive), weak).

**Backend candidates** (CAD at 1.4247):

| Candidate | Licence / status | Price | GDScript path | Verdict |
|---|---|---|---|---|
| Godot ENet + own VPS + SQLite | MIT / public domain | VPS only | Native | **Default** |
| Nakama | Server Apache-2.0; official `nakama-godot` client Apache-2.0, pure GDScript, last release v3.4.0 on 19 Mar 2024 ([GitHub](https://github.com/heroiclabs/nakama-godot)) | Self-host free; support from US$2,000 ≈ C$2,850 ([Heroic](https://heroiclabs.com/pricing)) | Official | Best "real backend" later; check it runs on 4.7 |
| Colyseus | MIT ([LICENSE](https://raw.githubusercontent.com/colyseus/colyseus/master/LICENSE)), Node.js rooms, Godot SDK listed | Self-host free | SDK | Needs Node.js |
| SpacetimeDB | **Business Source License** (one production instance; becomes AGPL in 2031), **no Godot SDK** ([LICENSE](https://raw.githubusercontent.com/clockworklabs/SpacetimeDB/master/LICENSE.txt)) | Pro US$25/mo ≈ C$36 ([pricing](https://spacetimedb.com/pricing)) | None | Poor fit |
| GodotSteam | MIT, v4.23.1, last commit 2026-10-08 ([Codeberg](https://codeberg.org/godotsteam/godotsteam)) | Steam Direct US$100 ≈ **C$142** per product ([Steamworks](https://partner.steamgames.com/steamdirect)) | Add-on | Only if he ever releases on Steam |
| Epic Online Services | "All for free" (P2P, lobbies, voice, anti-cheat) ([Epic](https://onlineservices.epicgames.com/en-US)) | C$0 | Community add-on, not verified | Free relay if friends cannot open ports |
| Photon / PlayFab | Commercial; PlayFab dev mode capped at 1,000 lifetime accounts per title (weak) | — | Not Godot-first | Skip |
| Supabase | Free tier: **no backups, pauses after 1 week idle**; Pro US$25 ≈ C$36 ([pricing](https://supabase.com/pricing)) | — | HTTP | Cloud saves only, never the only copy |

**Hosting (monthly):**

| Route | Monthly | Notes |
|---|---|---|
| His PC | C$0 (electricity) | Must stay on; port forward exposes his home address. **Do not host on the machine holding his Anima brain data** |
| Contabo VPS 4 (4 vCPU, 8 GB) | EUR 4.40 ≈ **C$7.25** (24-month rate, EUR rate assumed) ([Contabo](https://contabo.com/en/vps/)) | US location only for North America; he already has a Contabo VPS |
| Contabo VPS 8 (8 vCPU, 24 GB) | ≈C$18.50 | Plenty for 5 to 20 friends of a non-twitch game [inference] |
| Hetzner after its June 2026 price rise | CX23 EUR 5.49; dedicated vCPU from EUR 42.99 (weak) ([WZ-IT](https://wz-it.com/en/blog/hetzner-price-increase-june-2026-cpx-ccx-alternatives/)) | Verify on Hetzner's own page |

**Persistence and safety design** [inference built on the docs]:
- **Worlds:** world = `world_id + seed + gen_version + an append-only edit log`. Snapshots every N events give undo, audit and "roll back everything friend X did".
- **Storage:** SQLite on the server; JSON for exports.
- **Backups:** nightly, keep 7 daily + 4 weekly, plus a snapshot before every update.
- **Accounts and roles:** owner, friend and guest roles in a permissions table. Every command is `execute(actor_id, command, args)` checked with `can(actor, command, target)`.
- **Spend caps:** per-account caps on placed objects, edits per minute and AI-generation calls, enforced server-side.
- **Data isolation:** friends write only to their own world files; the owner's world is mounted read-only to visitors.
- **Keys:** any paid AI key stays on the server only.
- **Asset safety:** validate and size-limit any asset a server sends. Hytale had to patch how its client handled PNG images sent by servers ([Hytale news](https://hytale.com/news)).

**Staged path:**

| Stage | What | Cost |
|---|---|---|
| 0 now | Single-player + the six habits (section 7) | C$0 |
| 1 cheapest proof | Two clients on one PC; sync position + one placed object; host saves edits | C$0; a few days to a week of AI-assisted work |
| 2 friend play | Over the internet via relay or VPS; invite tokens; per-friend world files | C$0 to 20/mo |
| 3 dedicated | Headless VPS export, SQLite, backups, admin tools, caps; a bot-client load test on his own PC first | C$10 to 25/mo; 2 to 4 more months |
| 4 wider second server | Same build, different data directory and ruleset | + a second small VPS |
| 5 MMO scale | Sharding, zone servers, moderation | Not realistic solo; do not plan |

**Best games to learn from:**
- Valheim: object bandwidth, 10-player cap.
- Palworld: dedicated servers up to 32 vs 4 in invite co-op; memory creep over long uptimes, so nightly restarts.
- Hytale: the client and server must run the **exact same protocol version**; a ±2 tolerance is announced ([Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual)).
- Core Keeper: dedicated servers from the start of co-op.
- Overwatch: prediction and a "death spiral" when the server falls behind (vendor summary).
- OSRS: a slow tick tolerates lag.

**Lock-ins.** Keep the gameplay command layer **transport-neutral**, so ENet can be swapped (CipSoft had to). Use one build for client and server with a visible version number and a "wrong version" message.

**What it means for his ideas.**
- Building is the hardest thing to network. Sync edits as events, and never replicate every placed node through spawners.
- The friends server is realistic; a "wider" server for strangers multiplies moderation and security cost.

### 3.9 Art, animation, VFX, audio and UI pipeline

Already covered in the Project:
- `research/2026-10-12-ui-map.md`: about 45 screens, plans U0 to U9.
- `research/2026-10-12-ui-inventory-cubemaps.md`: Bag chunks, HUD density, notification lanes.
- `research/2026-10-12-world-look-and-dungeons.md`: the cel recipe (tonemap Linear, SSAO/SSIL/SSR off, glow low, hull outlines on characters and props only).
- `research/2026-10-11-classes-races-animation.md`: retargeting, SpringBoneSimulator3D tails, CC0 packs.

**Names of things.**
- **Cel / toon shading**: flat light bands.
- **Ramp texture**: a colour strip that turns "how lit" into chosen colours.
- **Inverted hull**: an outline drawn as a fat, inside-out copy of the mesh.
- **Post-process outline**: screen-wide edge detection.
- **Rim light / Fresnel**: a bright edge where a surface turns away from you.
- **Vertex colour as data**: per-vertex values that control shading.
- **Face shadow map / SDF**: a texture that says when each face pixel is lit.
- **Stencil buffer**: a per-pixel mask.
- **LookProfile**: Tyler's proposed per-dimension settings file.
- **Global shader parameters**.
- **On twos / stepped keys**: new pose every second frame.
- **Holds, smears, impact frames, hit-stop**.
- **Root motion**.
- **Animation events**: markers in a clip that call code.
- **Retargeting**: reusing animation across skeletons.
- **BoneMap / SkeletonProfile**: Godot's retarget mapping.
- **AnimationLibrary / AnimationTree**.
- **Blend shapes / visemes**: mouth shapes.
- **Overdraw**: transparent layers stacked on the same pixels.
- **Audio bus**: a mixing channel.
- **AudioStreamRandomizer**: random pitch and volume per play.
- **Ducking**: lowering music under voice.
- **Barks**: short NPC lines.
- **Nine-slice**: a frame that stretches without distorting its corners.
- **Theme / Type Variation**: Godot's UI styling system.
- **Diegetic UI**: interface shown inside the world.
- **CC0 / CC-BY / CC-BY-NC**: licence types.

**How it works inside.**
- **Style.**
  - Godot has the building blocks natively: `diffuse_toon`/`specular_toon` render modes, a custom `light()` function for ramps, stencil modes since 4.5 ([spatial shader docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/shaders/shader_reference/spatial_shader.rst), [4.5 release](https://godotengine.org/releases/4.5/index.html)), and a 4.5 shader baker that pre-compiles shaders to cut stutter.
  - The **Guilty Gear Xrd** talk is the best primary technique source. Lit vs shaded is a hard threshold. A vertex-colour channel offsets the threshold, normals are hand-edited, a tint texture sets shadow colour, and outlines are inverted hulls with width set by vertex colour. Characters are about 40,000 triangles, with animation keyed on every frame with no interpolation ([Motomura slides](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf)).
  - Genshin-style face shadows use a lookup texture compared with the light angle (an MIT Unity concept repo, [GitHub](https://github.com/NoiRC256/URPSimpleGenshinShaders)).
  - Godot toon add-ons found (Flexible Toon Shader, Complete Cel Shader) are MIT but **last updated in 2023**. Study them; do not depend on them.
- **Recipe** [inference]:
  - one shared toon shader with a ramp per material;
  - hull outlines on characters, props and monsters, none on rock or terrain;
  - a Fresnel rim thresholded to a hard band;
  - a painted sky shader with 2 to 3 layers;
  - toon water with a foam line;
  - foliage as alpha-cut cards in MultiMesh;
  - **"no single style across dimensions" = the same pipeline with different parameters** through a LookProfile and global shader parameters. Separate pipelines per dimension would multiply art cost.
  - An outline pass draws the mesh twice, so keep characters in the tens of thousands of triangles.
- **Animation clip budget** (one humanoid body family; estimates):

| Category | Clips |
|---|---|
| Locomotion core (idle, walk, run, strafe, jump, fall, swim, crouch, climb) | 25 to 30 (CC0 pack + retarget) |
| Hit/death/status | 10 to 12 |
| Per weapon archetype (ready, 3-hit combo, heavy, block/dodge, 3 to 6 casts, draw) | **15 to 25 each**, the big multiplier |
| Emotes | 10 to 20 shared |
| Gather/skill actions (start, loop, finish per tool) | 8 to 12 |
| Crafting | 5 to 8 |
| Mount rider + each mount skeleton | 6 to 10 + 8 to 12 |
| Species personality (additive layer) | 6 to 10 per species |
| **Launch slice (1 species, 2 archetypes)** | **≈90 to 130 clips, 150 to 300 h** |
| Full target (3 species, 5 archetypes) | ≈250 to 400 clips |

- **Anime timing is cheap:**
  - stepped keys or Godot "Nearest" track interpolation;
  - 2 to 4 frame holds;
  - one-frame smears;
  - impact flashes, which need a **"reduce flashing"** option;
  - hit-stop by setting both AnimationPlayers' `speed_scale` to 0 for about 3 to 8 frames. Do not use `Engine.time_scale`, which also freezes UI and audio.
  - Use root motion for dodges and lunges only; keep locomotion script-driven for network sync.
- **Animation sources:**
  - **CC0 packs**: Quaternius UAL (120+ clips) and UAL 2 (130+, GLB) ([Quaternius](https://quaternius.com/packs/universalanimationlibrary.html)); Kenney, CC0 ([Kenney](https://kenney.nl/support)).
  - **Mixamo**: Adobe's FAQ says royalty-free including games ([Adobe](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html)). A 2022 community FAQ adds no redistribution and no AI training, so re-read the current terms.
- **Facial animation:** portraits plus text "blips" (≈C$0, 1 to 2 days) suit MMO-scale NPC counts. Volume-driven mouth flaps take 2 to 4 days. Full rigs are overbuilt for solo.
- **VFX:**
  - Three parts cover everything: GPUParticles3D, shader meshes (swooshes, auras, shields) and emission + glow.
  - Budget by **overdraw**, not triangles. Aim for under about 10 large transparent effects at once, and offer an "Effects quality" setting.
  - **One `holo.gdshader`** (Fresnel rim, world-Y scanlines, noise flicker, scan-in dissolve) in 2D and 3D variants serves holo previews, Builder Mode ghosts and the System window. Apply it as `material_overlay` so it switches on without swapping materials.
- **Audio:** Godot's built-in buses, 3D players, randomizer streams and Area3D reverb are enough ([audio docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/audio/audio_streams.rst)). Skip FMOD and Wwise:
  - FMOD's free indie tier was reported in 2020 as under US$200,000 revenue ([Game Developer](https://www.gamedeveloper.com/audio/small-developers-and-creators-can-now-use-fmod-studio-for-free)), and the Godot integrations conflict on maintenance.
  - Wwise's free tier is for budgets under US$250K and mentions no Godot integration ([Audiokinetic](https://blog.audiokinetic.com/free-wwise-for-indie-developers/)).
  - Layering plan: 3 layers per attack (transient, body, tail) × 3 to 5 variants; footsteps by surface; per-region ambience beds; music stems crossfaded on two buses; voice ducking music by 6 to 9 dB; at most 2 audible NPC barks.
  - A thin `Sfx.play(id)` wrapper keeps middleware swappable.
  - Tools: REAPER is US$60 ≈ **C$85** (personal or revenue ≤US$20,000) or US$225 ≈ C$321 ([REAPER](https://www.reaper.fm/purchase.php)); Audacity is free.
  - **Freesound**: only CC0 and CC-BY are commercial-safe ([FAQ](https://freesound.org/help/faq/)). The game currently has **0 sound files**.
- **UI:**
  - Godot 4.7 adds **Control offset transforms** (move, rotate or scale a control without its container overriding it), which is exactly what a pop-up animation needs. It also adds `FILL_CONIC` gradients for cooldown sweeps, screen-reader landmark navigation, and nine-patch tiling of atlas regions ([4.7 release](https://godotengine.org/releases/4.7/)).
  - **System window recipe** [inference]: scale up from about 0.92 with a 120 to 180 ms flash; a border that "draws" itself; a typewriter text reveal with a quiet tick; flicker only on open and close; one rising chime on appear and a soft fall on close; "reduce motion" falls back to a plain fade; never covers the ability bar.
  - Controller support comes through Godot's focus system and one Theme with Type Variations.

**Licence policy** [sourced where linked]:
- CC0 by default.
- CC-BY allowed with a credits file.
- **No NC, editorial-only or GPL art** in anything he might ever share or sell.
- Never use ripped assets.
- Poly Haven is CC0 ([licence](https://polyhaven.com/license)).
- Steam requires disclosure of AI-made shipped and live-generated content but exempts coding assistants (2026 law-firm summary, [Promise Legal](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/)). Fully AI-made works may not be copyrightable in the US, so keep human edits and the Blender sources.
- **Studio Library:** one asset catalogue table (id, source, author, licence, URL, date, price, style tags, rig, triangles, used-in, status, attribution). Mother Sentinel could watch it for unlicensed files.
- A **conform step** (rename, remap to the shared ramp material, add the outline pass, resize, drop baked lighting) is what makes mixed sources look like one world.

**Art budget reality (solo + helpers; estimates):**

| Item | Vertical slice | "Feels like a game" |
|---|---|---|
| Player body + 1 species | 60 to 120 h | — |
| Gear | 10 pieces, 40 to 80 h | 60 pieces, 300 to 600 h |
| Animation | ≈100 clips, 150 to 300 h | 250 clips, 500 to 900 h |
| Environment | 1 region, 150 to 250 h | 3 regions, 500 to 800 h |
| VFX | 15 effects, 40 to 80 h | 60 effects, 200 to 300 h |
| Audio | 100 SFX + 4 tracks, 40 to 80 h | 400 SFX + 10 tracks |
| UI | look B theme + HUD, 120 to 200 h | 400+ h |
| Direct cash | Tools C$0 to 400; packs C$0 to 800 | — |

**Consistency checklist:**
- frozen bone names (Godot SkeletonProfile humanoid names + `tail_*`/`ear_*`);
- `species_class_item_variant` file names;
- clips named like `loco_walk` and `atk_1h_1`;
- events `hit_on`, `hit_off`, `foot_l`, `fx_spawn:<id>`;
- power-of-two textures (characters 512 to 1024, ramps 256 × 4);
- one outline width per scale;
- 2 to 3 signature colours per dimension;
- 1.8 m standard height;
- no baked lighting;
- character 15k to 30k triangles;
- a **screenshot test scene** per dimension.

**Best games to learn from:**
- Guilty Gear Xrd: shader and limited-pose animation.
- Breath of the Wild: cel look from anime plus gouache painting ([Wikipedia](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Breath_of_the_Wild)).
- Genshin: face shadows; shown via a fan reconstruction.
- Persona 5: menus as style.
- Hades II: the hub as the skill tree.
- High on Life 2: talking weapons, where chatter must be adjustable.

**Lock-ins:**
- Skeleton and bone names (hours now, weeks later).
- Clip and event naming.
- Ramp format and master shader.
- Outline method (**test on 5 assets now**).
- Texture standard.
- LookProfile.
- Audio bus layout.
- UI theme file.
- The middleware wrapper.

### 3.10 Engine fit and solo production reality

**Names of things.**
- **Engine**: the program that draws and runs the game.
- **Renderer**: Forward+, Mobile or Compatibility.
- **GDScript / C# / GDExtension**: Godot's script language, its C# option, and compiled plug-in code.
- **Headless**: running with no window.
- **Export template**: the runtime a game ships with.
- **Migration guide**: the list of breaking changes between versions.
- **Git / Git LFS**: version control, and its large-file add-on.
- **Unit tests**: GUT or GdUnit4 for Godot.
- **Smoke test**: launch and load everything, check for errors.
- **Vertical slice**: one small piece finished to final quality.
- **Content treadmill**: players finish content faster than it can be made.
- **Scope creep**: the project keeps growing.
- **MCP**: Model Context Protocol, the way his AI helpers drive Blender and Godot.

**How it stands.**
- **Godot 4.7** went stable in mid-June 2026. Sources say 18 or 19 June, and the official page shows no date ([Cinevva](https://app.cinevva.com/news/2026-06-19-godot-4-7-released), [Linuxiac](https://linuxiac.com/godot-4-7-open-source-game-engine-released-with-linux-wayland-hdr-support/)). It brought 1,265+ fixes.
- Its headline features are HDR output, AreaLight3D, a new Asset Store, Control offset transforms and a MeshLibrary editor, **none about big worlds**. 4.7.2 shipped 18 Aug 2026 ([GameDev.net](https://gamedev.net/news/5172-godot-engine-472-stable-released/)).
- Godot 4.6 made **Jolt** the default physics and Direct3D 12 the default on Windows, for new projects, and added IK solvers ([4.6 release](https://godotengine.org/releases/4.6/)).
- 4.7 contains breaking changes: read the migration guide and **pin one 4.7.x** for the build phase.
- **Proof it ships.**
  - Slay the Spire 2 peaked at 574,638 concurrent Steam players, the Godot record ([Game*Spark](https://www.gamespark.jp/article/2026/03/10/163700.html)).
  - The Cassette Beasts developers patched engine code and called performance their constant challenge, in the 2023 era ([Godot showcase](https://godotengine.org/article/godot-showcase-cassette-beasts/)).
  - **No shipped Godot MMORPG was found.** The CipSoft demo is the only MMO-style evidence.
  - Godot has about 2 million downloads per release ([Godot blog](https://godotengine.org/article/godot-growth-stats-2026/)). W4 Games raised US$18M in Aug 2026 ([OpenSourceForU](https://www.opensourceforu.com/2026/08/w4-games-raises-us18-million-led-by-tencent-to-scale-godot-engine)).

**Engines compared:**

| | Godot 4.7 | Unity | Unreal 5 |
|---|---|---|---|
| Licence | MIT; ship the copyright notice ([licence](https://godotengine.org/license/)) | Personal free under US$200,000 (≈C$285,000); Pro US$2,310/seat/yr ≈ C$3,290 (aggregator) | Free to US$1M lifetime gross, then 5% (weak aggregator) |
| Install | ≈50 to 120 MB | Medium | ≈40 to 60 GB |
| 3D ceiling | Good stylised, not photoreal | Broad | Highest |
| Console | Third parties (W4) | Pro required | Yes |
| For Tyler | **Best fit**: free, light, plain-text scenes an AI can edit, cel shading without a heavy renderer | Credible fallback | Highest learning and hardware cost on an 8 GB laptop |

**Language.**
- GDScript is right for now and probably for good. The only real MMO bottleneck found was networking, not script speed.
- The built-in profiler supports only GDScript (CipSoft).
- A later engine switch would rebuild 60 to 100% of the gameplay code, but models, audio and data tables carry over [inference].

**Add-on status** (candidates):
- GUT 9.7.1 ([Store](https://store.godotengine.org/asset/bitwes/gut/)) and GdUnit4 v7.0.0 listing 4.7/4.7.1 ([GitHub](https://github.com/MikeSchulze/gdUnit4)) for tests.
- LimboAI 1.8.1 for 4.7.2.
- Phantom Camera, Beehave, Dialogic (weak list, [Ziva](https://ziva.sh/blogs/best-godot-plugins-2026)).

**Solo reality** (blog analysis, medium source, [Steam Page Analyzer](https://www.steampageanalyzer.com/blog/how-long-does-it-take-to-make-an-indie-game)):
- Stardew Valley took about 4.5 years against a 6-month plan (about 9× over).
- Animal Well took about 7 years part-time and cut at least 500 planned encounters, shipping 256.
- Tunic took about 7 years. Its first version was "twice as big, but mostly empty space", and a whole desert area was removed ([Game Informer](https://gameinformer.com/2022/05/30/tracing-threads-the-making-of-tunic)).
- Valheim needed five years and 5 to 8 people to reach 1.0 ([GamesBeat](https://gamesbeat.com/valheim-finally-hits-1-0-after-five-years-in-early-access-interview/)).
- Rule: double your estimate.

**Working with AI helpers when new to code.**
- AI writes Godot 3-era code: KinematicBody, string `connect()`, physics in `_process`, old `yield`/`export` keywords ([Surmado](https://www.surmado.com/blog/ai-mistakes-in-godot-4-code), weak). Glossary B has the full verified 3.x → 4.x rename table.
- The loop that works:
  1. A one-page spec with acceptance checks.
  2. One small change.
  3. The AI writes or updates a test.
  4. Run the tests and a smoke check.
  5. A second AI session reviews the diff against the spec and the 4.7 class reference.
  6. Commit.
- Tag anything touching saves, IDs or networking as "needs human read".
- Keep a `STYLE.md`, and a rule that an AI may not add a new add-on or global without approval.

**Non-coder test set** (one command each):
1. Smoke test.
2. Save round-trip.
3. ID validator (no duplicate or missing ids, every referenced model exists).
4. Headless server boot + one bot connect.
5. Frame-time check on a fixed camera path per world.

**Time and cost estimates** (low to medium confidence; part-time, solo + helpers):

| Stage | What | Time | CAD |
|---|---|---|---|
| 1 First playable | One room, move, interact, one enemy, save/load | 1 to 3 months | C$0 |
| 2 Vertical slice | Hub + one planet, one class, gear loop, UI | 4 to 8 months | C$0 to 150 |
| 3 Two players on a server | Headless server, login, shared position/combat | +2 to 4 months | VPS ≈C$8 to 25/mo |
| 4 Friends-playable multi-world | 3 to 5 planets, portals, persistence, build mode | +8 to 14 months | VPS C$15 to 50/mo; audio C$0 to 300 |
| 5 Words-to-item, procedural worlds | Generators with guardrails | Open-ended | Capped AI spend |
| **Total** | First playable → friends multi-world | **≈15 to 30 months; double it if past patterns repeat** | |

**Lock-ins.**
- GDScript code, `.tscn`/`.tres` scene files and Godot shaders are the engine-specific parts. Rules kept as data and small pure functions limit what a switch would rewrite.
- **You would outgrow Godot only if:** hundreds of players share one seamless world; photoreal or Nanite-class geometry is needed; or console release is wanted without a porting partner. None applies soon.

---

## 4. Great games studied: games that last keep one stable loop and never wipe progress

### 4.1 What the long-lived games share, and what kills the rest

The games still alive after 20 or more years are Tibia (1997), Ultima Online (1997), RuneScape (2001), Ragnarok (2002), EVE (2003), MapleStory (2003) and WoW (2004). They are rarely the best-funded. They share:
- an owner who can afford slow growth;
- a simple, readable art style that is cheap to extend;
- no forced progress wipes;
- an economy with visible rules;
- social reasons to log in besides "the next patch".

The 2021 to 2022 giants show the opposite:
- **New World** peaked at 913,027 Steam players. It was delisted on 2026-01-15, and its servers end 2027-01-31 ([Wikipedia](https://en.wikipedia.org/wiki/New_World_(video_game)), [SteamCharts](https://steamcharts.com/app/1063730)).
- **Lost Ark** peaked at 1,324,761 and is now about 10,000 ([SteamCharts](https://steamcharts.com/app/1599340)).

**OSRS grows while others shrink** because ([Game Wisdom](https://game-wisdom.com/general/old-school-runescape-growing-mmos-shrink); [Wikipedia](https://en.wikipedia.org/wiki/Old_School_RuneScape)):
- progress never resets;
- updates add sideways content instead of raising power;
- new content passes a player poll (threshold lowered from 75% to 70% in 2022);
- it runs on low-end hardware.

**What killed or hurt MMOs in 2025 to 2026** [sourced + inference]:
- **Money.** Ashes of Creation closed after early access, with a closure notice listing 123 staff ([Wikipedia](https://en.wikipedia.org/wiki/Ashes_of_Creation)). New World's owner pulled back.
- **Launch spikes with no loop to keep players.** Throne and Liberty lost over 90% of its players within a year ([MeinMMO](https://mein-mmo.de/en/throne-and-liberty-2026,1531242/)).
- **Weak endgame and slow content.**
- **Trust-breaking monetisation.** Nexon was fined in 2024 for undisclosed changes to item rates ([Wikipedia](https://en.wikipedia.org/wiki/MapleStory)).
- **Bots.**

For a friends-only game, money, bots and trolls largely disappear. What remains is **the builder running out of steam, a thin loop, and content burnout**. MassivelyOP's list of ten lessons from failed MMOs adds:
- nostalgia is for times, not mechanics;
- max-level content is not an afterthought;
- long content gaps hurt.

([MassivelyOP](https://massivelyop.com/2024/11/27/perfect-ten-lessons-from-unsuccessful-mmorpgs-that-i-wish-designers-would-learn/), opinion.)

### 4.2 Condensed comparison matrix

★ means the cell is backed by a source read for these notes. The rest is general knowledge to check before relying on it.

| Game | Combat | Progression | World structure | Building / housing | Co-op / servers | Borrow for Immersive Anima | Avoid |
|---|---|---|---|---|---|---|---|
| WoW | Tab + GCD | 13 classes / 40 specs★, 3 talent layers★ | Zones + phasing, instances | Instanced housing (Midnight)★ | Realms | Rested XP for time away★; War-Mode-style opt-in risk★; account-wide collections★ | Power resets every expansion; weekly caps |
| OSRS | Tick 0.6 s, click★ | 24 skills, cap 99★, quests as gates★ | One world per server | Instanced house | Many worlds | Skill ladders; never wipe; friends' vote on features★; Ironman-style challenge modes★ | Selling random rewards★ |
| Dragonwilds | Real-time, stamina★ | RuneScape skills★ | Open world, UE5★ | Bases + Creative mode★ | 1 to 4 co-op★ | A spell that also gathers★; player-placed fast travel; Creative mode | Thin early access endgame; difficulty spikes |
| FFXIV | Tab, 2.5 s GCD + weaving★ | One character, all jobs★ | Worlds + instances | Scarce plots★ | Data centres | Story-gated unlocks★; public roadmap★; Level Sync | Launching before fun (2010)★; an engine that blocks change★ |
| GW2 | Action-ish, dodge★ | Weapon skills | Megaserver★ | Home instance | Megaserver | Dynamic events★; no mandatory healer★; wardrobe | Meta events too hard; mounts forced old-map rework |
| ESO | Action-lite | Skill lines | Megaservers | 40+ house types★ | Megaserver | **Scale everything to the friend (One Tamriel)**★ | Paid fixes for gameplay states★ |
| Albion | Action-lite | Gear is your class★ | Risk-colour zones★ | Islands | One client, desktop + phone★ | Gear wear keeps crafting needed★; visible risk bands | Paid starter packs at launch★ |
| Black Desert | Action★ | 31 classes★, life skills | Seamless★ | Instanced | — | Combat feel and character creator as the hook | Huge class roster multiplies animation |
| New World | Action, manual aim★ | Weapon mastery | Grid server | Cosmetic houses★ | 2,000 per world★ | Gear degrades instead of being lost★ | Thin endgame; launch capacity★ |
| Path of Exile | ARPG | Passive tree + gems | Instanced maps | Hideout | — | Seasons as rule modifiers★ | Hidden number complexity |
| Ultima Online | Skill-based | Skills 0 to 100, no levels★ | One shard | Placed houses★ | — | Use raises skill★; guaranteed gain★ | Unlimited open PvP★; an unbounded ecosystem sim★ |
| EVE | Ship fits | Real-time skill queue★ | One universe★ | Stations | — | Publish your economy stats; a player council★ | A cliff-like learning curve |
| LOTRO | Tab | Items that level★ | Zones | Free neighbourhoods★ | 64-bit server move★ | Legendary items; player music★ | 32-bit engine debt★ |
| Tibia | Tick, click | Levels + vocations★ | 2D | Houses★ | 68 servers★ | Different rule-set servers★; death that matters | Real-money trading outside control★; the empty "level 999 door"★ |
| Minecraft | Simple | One XP pool★ | Seed + chunks★ | Blocks + Creative★ | Servers, Realms★ | Namespaced IDs, data packs★, palette chunk storage★ | Format changes (the "Flattening") ★ |
| Terraria | 2D | Bosses flip world state★ | Seeded sizes★ | Valid housing for NPCs★ | Multiplayer★ | World-state flips; residents move into homes★ | "Final update" promises★ |
| Valheim | Action + stamina | Skills by use★ | Seed biomes, ≈20 km world (weak) | Snap + stability★ | 10 players★ | Biome = boss = gear tier★; Rested buff | Never-finished snapping; one biome every 1 to 2 years★ |
| No Man's Sky | Simple | Tech upgrades | One 64-bit seed★ | Bases★ | Up to 16+ | Seed in, diffs out★; free updates for a decade★ | Selling "infinite" without the verbs to fill it★ |
| Enshrouded | Action | Flame level★ | Voxel, editable★ | Stepped altar zones★ | 16 players★ | Editable terrain as a draw★ | Edits outside zones reset★; progress tied to host★ |
| Rust / ARK / Conan | Action / FPS | Tiers★ | Procedural/authored | Upkeep and decay★ | 1,000-player servers (Rust)★ | Upkeep as an option; integrity collapse★ | Griefing as design; wipes erase work★ |
| Hytale | Action | — | Voxel, four zones★ | Creative★ | Server + mod browser★ | In-game server and mod browsers; trigger-volume tool★ | Two engine rewrites★; strict version lock★ |
| TotK / BotW | Action | — | Authored + layers | Ultrahand attach★ | Single-player | A few material properties + a reaction table★; sound from properties★ | Physics-everything bug load★ |
| Monster Hunter Wilds | Commitment | Gear from parts★ | Seamless biomes★ | — | 4 + AI hunters★ | Hunt → carve → craft; AI helper hunters★ | PC launch instability★ |
| Hades II | Action | Hub unlocks★ | Rooms | Hub as skill tree★ | Single-player | Progress made visible in the hub★ | — |
| Genshin / Wuthering Waves | Action, element reactions★ | Gacha | Authored regions★ | UGC sandbox (Miliastra)★ | 4 co-op★ | Climb-glide on a stamina meter; a creation mode built from existing verbs★ | Gacha; developer silence |
| Persona 5 | Turn-based | Relationships unlock abilities★ | Calendar | — | Single-player | Menus as style★ | Writing volume |
| High on Life 2 | FPS | — | Hubs★ | — | Single-player | Talking weapon companion★ | Constant chatter (needs a dial) |

### 4.3 Study-first list (merged from both game studies)

| Rank | Game | Study for | Maps to his idea |
|---|---|---|---|
| 1 | **Old School RuneScape** | Skill ladders, tiers, polls, never-wipe, quest points, bot lessons | The ten-skill spine and the slow gear grind |
| 2 | **RuneScape: Dragonwilds** | Shrinking an MMO into 1 to 4 player co-op; bases; utility magic; content-drop sawtooth in player counts ([SteamCharts](https://steamcharts.com/app/1374490)) | Closest in shape to what he is building |
| 3 | **WoW (retail and Forever)** | GCD rhythm, roles, quests, rested XP, mounts; Forever launches 2026-11-04 as a "Classic plus" ([TechSpot](https://www.techspot.com/news/113832-world-warcraft-forever-launches-november-4-new-race.html)) | His favourite fight feel |
| 4 | **Valheim** | Biome-boss-gear spine, 5-person scope, building stability, 10-player co-op | Biomes, tiers, friend-sized servers |
| 5 | **Minecraft** | Namespaced IDs, data packs, chunk format history | The records-and-IDs foundation |
| 6 | **FFXIV** | Story-gated onboarding, jobs by weapon, the 2010 rebuild, priced teleports | The System as tutorial |
| 7 | **Hades II** | Hub as skill tree | The garage showing progress |
| 8 | **ESO** | One Tamriel friend-scaling, housing | "Any friend joins anywhere" |
| 9 | **Guilty Gear Xrd (Motomura slides)** | Toon shader and limited-pose animation | The anime/cel look in Godot |
| 10 | **TotK / BotW** | Attach verb, material properties, physics cost | Builder Mode, breakable later |
| 11 | **No Man's Sky** | Seeds and diffs; repairing a launch | Procedural worlds and items |
| 12 | **Hytale** | Server/mod browsers, version matching, rewrite cautions | The later friends and wider servers |

Runners-up: GW2 (events, dodge), Path of Exile (seasons, loot), Monster Hunter (parts, AI helpers), Terraria (world flips, NPC housing), Albion and EVE (economy, after real players exist).

### 4.4 The minimum that still feels like an MMORPG [inference]

1. Persistent characters with skills and gear tiers.
2. A shared hub where friends see each other's gear.
3. Distinct jobs in a party of 3 to 4.
4. A trade or gift path.
5. One repeating group activity (a dungeon, boss or event).
6. A home each player customises.
7. Chat, emotes and a party tag.

Auction houses, PvP, sieges and raid tiers can wait. OSRS (24 skills, no classes) and Wynncraft (built on Minecraft, 10,716 concurrent players in Feb 2026, [Wikipedia](https://en.wikipedia.org/wiki/Wynncraft)) show how little is required.

---

## 5. What players want and hate: friends are the strongest retention force

### 5.1 The motivation evidence

- **Nick Yee's MMO surveys.** Over 35,000 players over about five years (self-selected, average about 22 hours a week). Motivation splits into achievement, social and immersion factors. **Socially connected players showed lower quit risk.** Achievement and escapism tracked over-play (r = .25 each) ([Game Developer reprint](https://www.gamedeveloper.com/game-platforms/unmasking-the-avatar-the-demographics-of-mmo-player-motivations-in-game-preferences-and-attrition)).
- **A study of 51,104 players and 59.5 million log records in one MMORPG.** Levelling speed predicted progress early. **At max level, number of friends was the only significant predictor of staying** ([arXiv 1702.08005](https://arxiv.org/abs/1702.08005)).
- **Self-Determination Theory** (people stay engaged when they feel free to choose, feel skilled and feel connected) says sandboxes give autonomy but weak competence feedback unless goals are built in ([Game Developer](https://www.gamedeveloper.com/design/why-do-we-really-play-)). That is the job of his System pop-ups and hub display.
- **A Duolingo study** (nine years of forum posts plus 15 interviews) found "gamification misuse": users chasing points and leaderboards instead of learning ([arXiv 2203.16175](https://arxiv.org/abs/2203.16175)). The System should **reward the verified real event**, not app opens or streaks.
- **US players:** 55% play with others weekly ([ESA 2025](https://www.theesa.com/annual-esa-study-reveals-video-games-universal-appeal-across-generations/)).
- **Solo is common.** About 1,800 WoW readers polled were 67% solo-leaning (weak) ([MeinMMO](https://mein-mmo.de/en/67-of-you-see-wow-as-a-solo-game-only-10-prefer-groups,680066)), so friends-first must not mean friends-required.

### 5.2 Top desires, ranked by evidence strength

| # | Desire | Strength | Evidence | Meaning for Immersive Anima |
|---|---|---|---|---|
| 1 | Playing with friends | **High** | Friends the only max-level retention predictor ([arXiv](https://arxiv.org/abs/1702.08005)); Yee; ESA | One-step join; a late friend catches up fast (scale to the friend) |
| 2 | Early progress that feels fast and real | Medium-High | Levelling speed predicts early progress (same study) | First hour gives a visible tier-up; the grind comes after attachment |
| 3 | Atmosphere and a world worth walking | Medium | Valheim 1.0 at 95% recent positive reviews, 168,000+ concurrent ([MeinMMO](https://mein-mmo.de/valheim-steam-relaese-1-0-kommt-gut-an/)) | Painted skies, music and sound are retention features, not polish |
| 4 | Building and housing as expression | Medium | WoW housing social buzz; Dragonwilds building praise; housing among top WoW wish-list picks (weak poll) ([MeinMMO](https://mein-mmo.de/en/wow-and-housing-brilliant-or-just-a-flop,1541051)) | Garage and dome building are well-grounded; ship a generous starter kit |
| 5 | Creature companions that grow and can be named | Low-Medium | Yee pet survey (old); Palworld 1.0 at 93% positive ([MeinMMO](https://mein-mmo.de/en/palworld-1-0-community-feedback-zum,1577332/)) | Test growth and naming; combat-capable beats decorative |
| 6 | Playing alone in a shared world | Medium-Low | 67% solo-leaning (weak) | Solo progress must count |
| 7 | A developer who visibly listens | Medium | OSRS publishes survey numbers (4,284 responses from 65,918 testers) ([Jagex](https://osrs.runescape.com/sailing/news/behind-the-scenes-volume-4)); "developer silence" is the lead gacha complaint | A short "you said, we did" note after each friend test |
| 8 | A clean, cheat-free world | Medium-High on the problem | Jagex: 6.9M bans in 2023 | A private server removes most of it |
| 9 | Cosmetics separate from power | Low-Medium, contested | Fan Classic survey: 51% against transmog, 28% for (weak) ([MassivelyOP](https://massivelyop.com/2026/09/03/casually-classic-does-cosmetic-transmog-belong-in-wow-classic/)) | Keep looks separate from stats so progress stays visible either way |
| 10 | Creator/mod tools | Low-Medium | Hytale mods within days of launch | Words-to-item is his creator tool; make results shareable |
| 11 | Cozy, low-pressure play | Low-Medium | "Cozy" in Steam descriptions of top earners rose from 0.4% to 3.1% (2022 to 2025) ([Outlook Respawn](https://respawn.outlookindia.com/amp/story/gaming/gaming-news/steam-vibe-shift-why-cozy-is-the-most-dominant-keyword-of-2026)); Palia still launched "Mixed" | The safe dome serves this; the label alone is not enough |
| 12 | Nostalgic simple loops with new depth | Low | Dragonwilds early-access praise for simplicity and nostalgia ([MassivelyOP](https://massivelyop.com/?p=541005)) | RuneScape-style tiers fit |

### 5.3 Top pain points, ranked

| # | Pain | Strength | Evidence | Meaning |
|---|---|---|---|---|
| 1 | Launch bugs, crashes, queues | Medium-High | Palia, Palworld, Hytale, Dragonwilds, MH Wilds PC | A friends build can be rough but must **never lose progress** |
| 2 | Thin, empty or directionless world | Medium | Starfield's planets per an ex-developer ([GamingBolt](https://gamingbolt.com/veteran-bethesda-developer-says-he-would-have-done-starfields-planets-differently)); "empty" Palworld world; Hytale "lack of direction"; Tunic's empty first version | Hand-place landmarks; the System points to the next goal |
| 3 | Grind that feels like a job | Medium | Jagex admits some training methods are avoided; Yee's quit testimonials; burnout 33% in a quit poll | Tie tiers to real making; offer two or three ways to train |
| 4 | Friends leaving | Medium | 29.3% of 2,845 respondents quit because friends stopped (weak, 2019) ([MeinMMO](https://mein-mmo.de/en/we-now-know-why-you-stopped-playing-your-favorite-mmos,448706)) | Design for easy return without lost standing |
| 5 | Bots and real-money trading | High on scale, low as a ranked player complaint | Jagex numbers | Only matters for a wider server |
| 6 | Progress tied to the host | Medium | Enshrouded multiplayer complaints ([MeinMMO](https://mein-mmo.de/en/everyone-is-talking-about-palworld-but-a-new-survival-game-from-germany-already-has-112000-players-on-steam,1083830/)) | Friends' progress must persist when Tyler is offline (decides listen server vs VPS) |
| 7 | Pay-to-win and spending gates | Medium-Low | 22.4% quit reason (weak) | Not applicable; never gate power behind anything outside the world |
| 8 | Housing friction and scarce decor | Medium-Low | WoW Dec 2025: about 50 of about 5,000 decor items at start; FFXIV says it will make housing less technical ([MassivelyOP](https://massivelyop.com/?p=603571)) | Generous starter kit, no hidden unlock chains |
| 9 | Constant companion chatter | Low-Medium | High on Life: chatter is the top complaint, frequency adjustable ([VaporLens](https://vaporlens.app/app/1583230/high_on_life)) | Echo and talking weapons need a chatter slider, skip and mute |
| 10 | Survival upkeep and harsh death | Low-Medium | Valheim critics on food and corpse runs ([InGameNews](https://ingamenews.com/xbox/valheim-1-0-review-roundup-critical-reception-and-player-experience/)); Dragonwilds early complaints | The dome relaxes these; penalties opt-in |
| 11 | Travel as dead time | Low | One two-sided forum thread ([Blizzard forums](https://us.forums.blizzard.com/en/wow/t/travel-in-wow-too-fast-too-slow/1289696)) | Test portals and mounts with friends |
| 12 | Points-chasing instead of learning | Medium-Low | Duolingo study | Reward verified work; missing a day costs nothing |

**AI-made content reception** (weak, secondhand): just over 25% of US players say knowing a game used generative AI makes them less likely to buy, and most are neutral ([Outlook Respawn on Circana](https://respawn.outlookindia.com/gaming/gaming-news/do-gamers-care-about-genai-new-data-reveals-a-silent-majority)). 30% of developers say generative AI harms the industry ([GDC 2025](https://www.gamedeveloper.com/business/gdc-2025-state-of-the-game-industry-devs-weigh-in-on-layoffs-ai-and-more)). For a friends-only game the risk is small. A "handcrafted base, AI as a player tool" framing is safer, though untested.

**No evidence found** on player reaction to breakable or physics worlds, species-specific animations, mounts beyond one thread, safe-dome building, or Solo Leveling-style apps. Treat these as playtest questions.

### 5.4 How to learn from friends cheaply

- **Sessions:** 15 to 30 minutes on a stripped core loop; watch silently over screen share; never help or lead; log any hint you give.
- **Questions:** Schell Games' six:
  1. Frustration.
  2. Favourite.
  3. Wanted but couldn't.
  4. Magic wand (change anything).
  5. What were you doing?
  6. Describe it to a friend.

  ([Schell Games](https://sglabs.schellgames.com/post/160052690343/the-definitive-guide-to-playtest-questions)). Add one co-op line: "Did you feel useful next to the others?" ([PlaytestCloud](https://help.playtestcloud.com/en/articles/6292088-survey-questions-for-playtesting-your-pve-multiplayer-gameplay)).
- **Log:** session length, minutes to first "wow", deaths, items made, times they asked "what do I do now", **who played with whom**, and whether they came back next week (the main health signal).
- **Friends are too kind** (weak blog, [Wayline](https://www.wayline.io/blog/first-10-playtesters-core-loop-rescue)). Ask what they would cut, and consider two or three outside testers.

---

## 6. Implementation map: what each of Tyler's ideas needs, what it depends on, and its cheapest proof

All effort figures are **[inference]**. They assume part-time work with AI helpers, and should be doubled for safety. "Foundation" means the decide-now habits in section 7 (F1 to F12).

### 6.1 Idea-by-idea table

| # | Idea (his words, shortened) | Systems and tech it needs | Depends on | Cheapest proof | Rough effort | Status today |
|---|---|---|---|---|---|---|
| 1 | Lived-in garage hub on its own planet | Hub scene, holo map, progress props per skill (Hades-style "progress is a place"), ambient life | F1 to F4 | Each skill level adds or changes one prop, read from the same skill records the System reads | Weeks (in progress) | Partly built (gazebo, holo map, life demo) |
| 2 | Ten skill planets through portals | Planet = own scene + recipe file (seed, biome table, rules, hero spots); portal records `{from, to, requires}` with named arrival points; fade transition | F1, F5, F6 | One 1 km hero planet end to end, frame time measured | 3 to 7 days per rule-made planet + hero spots; 2 to 4 weeks hand-polished | Not built (8 km hub world stage 1 exists) |
| 3 | Infinite levels from real work | Two-layer skills; power curve with tier knees; one XP function; receipts; proof checks (rule → AI judge → friend) | F7, F9, event bus | Two skills with rule checks (a Godot project builds; a Blender file saved) award receipted XP | Days for A+B proofs; AI judge later | Docs only |
| 4 | The System (Solo Leveling-style pop-ups) | Notify lanes, SystemWindow theme variation, `holo.gdshader`, typewriter reveal, Control offset transforms (4.7), reduce-motion option | Event bus, UI theme (U2) | One pop-up for "level up" and one for "unlock", queued on the big-moments lane | Hours to a few days | UI plans exist |
| 5 | Echo, the floating companion | Follower actor, barks with cooldowns, chatter slider/skip/mute, memory of events from the bus | Event bus, dialogue tool (Dialogue Manager candidate) | Echo comments on 5 event types, with a frequency slider | Days | Exists in design; tone undecided |
| 6 | Living world (roaming monsters, day/night, critters, cleaner bots) | Spawn tables by time and biome, active-area simulation, director-lite, day/night environment tween | F2, F8, biome map | Director-lite with one intensity number over the existing 104 roam zones | About 1 helper hour (director) + days | Test form built |
| 7 | Procedural seed worlds | Noise + biome lookup + Poisson scatter; per-chunk hash RNG; generator version; diff list; bake visited chunks | F5, F6, F10 | 512 × 512 island, byte-identical on the same seed, edit survives reload | 1 to 2 evenings for proof; months for an "infinite" generator | Not built |
| 8 | Procedural items from seeds | Affix pools by item level, rarity slot counts, power ceiling, rolled records + seed provenance, part-based looks | F1, F11 | 20 parts, 12 affixes, 3 rarities, 100,000-roll test | 1 to 2 days | Item record v2 decided |
| 9 | Words-to-item (type or speak, get a usable asset) | Keyword match → LLM enum output → validator → Blender headless recipe → GLB import check → definition → placed instance; optional capped hosted 3D; server-side key and caps for friends | Items (#8), parts library, Blender pin, Builder Mode (#11) | 30 phrases, at least 27 valid recipes; then 10 prompts through a hosted tool (≤C$15) | Route B 3 to 7 days; route C 1 to 2 weeks; route D 3 to 7 days | Idea; 3D batch chunk 1 done |
| 10 | Minecraft-style gather / build / place | Nodes (4 numbers), inventory, recipes as data, snap pieces, versioned saves | F1 to F4, F9 | "Break, collect, craft, place, save, reload" in under 10 minutes with no code edits for new content | 3 to 6 weeks for the tier-0 loop | Inventory built; nodes not |
| 11 | Builder Mode (everything movable, editable, swappable) | Records + `apply_command` + UndoRedo; ghost colours; snap with a hold-to-free key; swap by part id; prefabs; holo overlay for previews | F2, F3, part records | 20 boxes: place, move, delete, swap, undo, save, reload | 1 to 2 weeks (chunk G1) | Not built (chunk G queued) |
| 12 | Breakable later with real-life physics | Damage function; HP and `broken_part` per part; support graph; then pre-fracture for hero pieces; host-decided breaks, cosmetic debris | #11, F11 (damage function) | Tree → stump + falling log; delete a beam and the wall turns red | 3 to 6 days (swap) + 2 to 4 (graph) + 2 to 4 (collapse) | Not built |
| 13 | Classes | Class = tag + archetype animation library + passive + resource; gear-granted abilities instead of talent trees; armour-type bonus field | Ability records, animation naming | 2 archetypes on one species with 3 abilities each | Days per archetype of data; 15 to 25 clips each | Questions Q1 to Q10 open |
| 14 | Species with different animations | Shared 65-bone skeleton; additive personality layer; species = stats + signature power; one shared hurtbox; attach points per body | Bone names frozen, retarget (BoneMap) | Korvax and Gorran using the same locomotion pack + 6 to 10 personality clips each | Days per species (recolour/proportion) to weeks/months (new body plan) | Korvax, Gorran painted |
| 15 | Gear with rarities and movement powers | Tier table, stat budget, rarity → slots and granted abilities, uptime costing, utility slot | #8, ability records | One glide and one dash costed by uptime, inside the balance bot | Days | Researched (movement doc) |
| 16 | Mounts | `mounted` tag, speed tiers, collection entry, 1.5 s-style mount cast, dismount on hit; one quadruped body plan; flight only in marked zones | Movement system, animation | One ground mount, recoloured | Days + 8 to 15 clips | Not built |
| 17 | Wild monsters near the hub + safe dome grown by construction | Ring tiers; FSM brains reading attack records; dome = list of circle records with owner/permission fields; stepped radius by skill; turn-back edge; optional raids (timer + condition + off switch) | F8, construction skill (#3/#10), spawn tables | Dome record + point-in-circle check + 2 radius steps, with monsters turning back | Days (plan slices S0 to S13 exist) | Plan v1, awaiting answers |
| 18 | WoW-style fights | Hybrid model; GCD + queue; soft/tab target; one roll; damage pipeline; `resolve_hit`; seeded RNG; cues separate | F2, F8, F11 | Stage 0: 3 abilities vs one dummy and one monster | 1 to 2 days for stage 0, then staged | Early combat files exist |
| 19 | Bosses and dungeons | Attack-block library + phase table; death-cause log; Spelunky-style walk over the 4 m piece kit; verb-based rooms; party scaling by elites/health | #17, #18, piece kit | One boss with 2 to 3 mechanics; one 14 to 16 piece dungeon | Days per boss of data; ≈100-line generator | Kit and test dungeon planned |
| 20 | Sparring grounds | Training dummy, combat log, DPS readout; doubles as the visible face of the balance bot | #18 | DPS/time-to-kill printed for a 60 s dummy fight | Hours to days | Some scripts in `scripts/sparring/` |
| 21 | Friends join on his server | Authoritative listen server → headless VPS; `execute(actor, command, args)` over RPC; invite tokens; per-friend world files; permissions; caps; backups; version handshake | All of F1 to F12 | Two clients on one PC sync a position and one placed object | A few days to a week (proof); +2 to 4 months (dedicated) | Nothing built |
| 22 | Two servers (master/friends + wider) | Same build, different data directory and rules file; portable world recipe; non-colliding ids | #21 | Launch two server processes with different rules from one build | Small once #21 exists | — |
| 23 | Anime cel look; no single style across dimensions | Shared toon shader + ramp; hull outlines; LookProfile per dimension via global shader params; painted sky; stepped-animation toggle per dimension | Outline test, ramp format | Same character in two LookProfiles in one test scene | Hours to days per profile | Look B decided |
| 24 | The game teaches him | Learn/Use/Research modes per skill; tutorial quests; quest points as gates; the System points to the next goal; FFXIV-style story-gated unlocks | #3, #4, quest engine | First skill planet's tutorial chain of 3 quests | ≈200-line quest engine + writing | Not built |
| 25 | World keeps running while he is away (open big pick) | Server timestamps, `last_seen`, regrowth rules, offline timers (EVE/UO style) | #21 or a local clock | Nodes regrow based on time away | Low if only fields | Undecided |
| 26 | Pets and companion creatures (tamed later) | Follower entity on a body plan, small stat block, 2 to 3 commands, naming, growth | #14, #18 | One follower that carries items (start here, not with a taming minigame) | Days | Planned in chunk F |
| 27 | Talking weapons (from `research/2026-10-11-game-design-6-roadmap-talking-weapons.md`) | Bark system on the event bus, per-weapon voice line set, chatter dial | #5 machinery | One weapon reacting to 3 event types | Days | Researched earlier |

### 6.2 Dependency order (what must exist before what)

1. **Foundation habits (F1 to F12)**: hours each, and no visible feature. These come first because everything else stands on them.
2. **Records + one command function + event bus**: unlocks #3, #4, #5, #10, #11, #21.
3. **Combat stage 0 + the damage function**: unlocks #12, #17, #18, #19, #20.
4. **Skill layer + XP function + receipts**: unlocks the construction skill → dome (#17), gear tiers (#15), the System (#4), teaching (#24).
5. **One hero planet + portal**: unlocks #2, then procedural planets (#7).
6. **Builder Mode G1 to G3**: unlocks words-to-item placement (#9) and breakage (#12).
7. **Multiplayer proof**: only after 2 to 4 are stable; a dedicated server after friends have played locally.

This matches the existing chunk order in `ideas/2026-10-12-mechanics-test-chunks.md` (A to I, at most two at once) and the stage plan in section 3.10. The new point is that **F1 to F12 should be done before chunk G and before any more save-format work**.

---

## 7. Decide now so nothing is torn out later: the master list

Merged and de-duplicated across all twenty notes. "Now" is the cost of preparing today; "Later" is the cost of fixing it after saves, content or friends exist. Effort is **[inference]**.

### 7.1 The twelve foundation habits (F1 to F12): do these first

| ID | Decision | Prepare now | Fix later | Sources |
|---|---|---|---|---|
| F1 | **Stable namespaced text IDs** for every item, part, skill, monster, quest, world and placed object. Never reuse, keep an alias table forever (the reverse of Minecraft's 1.13 "Flattening" rename pain, [Minecraft Wiki](https://minecraft.wiki/w/Java_Edition_1.13/Flattening)) | Hours | A migration of every save and data file | world, items, building, network, multiplayer notes |
| F2 | **State lives in data, not in nodes.** Nodes only display it | Small; a habit | A rewrite of anything placed or networked | building, network notes |
| F3 | **One command function** `execute(actor_id, command, args)` (or `apply_command`) with UndoRedo for every gameplay change. Local call now, RPC later; transport-neutral | Small | Touch every feature | building, network |
| F4 | **Version numbers everywhere:** save `schema_version`, `item_schema_version`, `generator_version`, curve version, data-file `schema`, network protocol version; migration functions on load | Minutes | Impossible to recover lost history | all lanes |
| F5 | **Address format** `world_id / chunk x,z / local x,y,z / level`, used by saves, markers, fog of war and packets | Hours | Days to weeks of save migration | world |
| F6 | **Units and sizes:** 1 unit = 1 m; nested powers-of-four sizes (4 m build grid, 16 m edit cell, 64 m block, 256 m region); each planet its own scene with a centred origin | Hours | Regenerating every layer image | world, building |
| F7 | **One XP function writing receipts; save total XP + curve version, never the level**; store `highest_level_reached`; `max_level = 0` = uncapped; never print "out of N" | Hours | Scrambled levels after a curve change; lost history | skilling |
| F8 | **One shared scaled clock in ticks** (no Timer nodes for rules, no wall-clock time) + **one seeded RNG per fight and per chunk** (`hash(seed, chunk, layer)`), seeds logged for rolls that matter | Tiny | Moderate to high; required for replay and multiplayer | combat, procedural, network |
| F9 | **Simulation separate from presentation** (cues, animations, particles, UI never hold rules) so a headless server can skip them | A habit | High if tangled | combat, network, engine |
| F10 | **World = seed + generator version + edit diff list**; the base world is immutable after release; bake visited chunks | Hours | Old worlds change shape on a generator update | world, procedural, building, network |
| F11 | **One `resolve_hit()` and one `damage(target, amount, kind, source)` function**; one damage pipeline emitting one event with every number | Nothing extra if done from the start | Very high | combat, building |
| F12 | **Account and character separate from "the player node"**; per-player data keyed by `player_id`; world flags scoped per world; no `get_node("../../Player")` couplings | Small | Every system that assumes one player | network |

### 7.2 System-specific decisions

| Area | Decision | Recommended choice | Now | Later | Notes |
|---|---|---|---|---|---|
| World | Master layers in engine-neutral files (EXR height, biome PNG, placement JSON, recipe JSON); one `World` wrapper around Terrain3D | Yes | Hours | Losing work if an add-on stalls | |
| World | Named collision-layer table (player, world, monsters, projectiles, triggers, build ghosts) | Name all 32 once | An hour | Re-tag every scene | |
| World | Origin centred per planet; **no double-precision build** | Yes | 0 | A recompile + add-on rebuilds if ever needed (days) | Do not prepare |
| Procedural | Per-chunk hash RNG; vendored noise function or baked chunks | Yes | Hours | World rewrite | |
| Items | **Rolled records + seed kept as provenance** (see conflict note in section 9) | Rolled records | Hours | Silent changes to owned items | |
| Items | Rules compute numbers; the LLM or dice only pick IDs from enums; power ceiling per rarity; nightly 100,000-roll test | Yes | Hours | Broken balance in saved items | |
| Items | Meaning of **rarity vs rank vs tier**; stat formula shape and caps; `appearance_id` on every item | Decide once | Hours | Breaks old items | |
| Items | Provenance fields for any AI-made asset (vendor, model, version, date, plan, prompt hash, licence) | Yes | Minutes | Licence re-audit | Meshy retires models on fixed dates |
| Skills | Power curve with tier knees, stored as parameters (a, p, knees) | Yes | Minutes | Migration | Exponential curves overflow 32-bit numbers near level 200 |
| Skills | Three layers apart: skill rank, game power (budget-capped), cosmetics | Yes | 0 | Farmable power | |
| Combat | Abilities as data records; stats as base + modifiers (scale-to-friend); archetype move sets per weapon | Yes | Small | High | |
| Combat | Tab/hybrid target lock rather than aim-based hits if multiplayer is likely | Hybrid | 0 | Rewind netcode | |
| Encounters | Attack data and perception separate from the AI brain; bosses as data timelines | Yes | 0 | Per-boss rewrites | |
| Encounters | Movement behind one "destination → next step" function | Yes | Minutes | Rewiring monsters | |
| Encounters | Safe zones as a list of records with empty `owner` and `permissions`; **one source of truth for radius** | Yes | Minutes | Rebuilding saves; mixed 150/160 m | |
| Encounters | Respawn timers fixed per zone, never tied to player count | Yes | 0 | OSRS reversed this in 2014 | |
| Building | **Mesh pieces, not a voxel world** | Mesh pieces | 0 | Rebuild all art and the editor | The hardest lock-in |
| Building | Part records carry `hp`, `support_material`, `broken_part`, `drops`, sockets, tags even if unused; never merge a house into one mesh | Yes | Hours | Re-cut all art | |
| Building | Decide which scenery is a movable part instance vs terrain | Decide | An hour | Re-author scenery | |
| Network | One build for client and server with a visible version and a "wrong version" message | Yes | Small | Every patch breaks friends (the Hytale lesson) | |
| Network | Server-only API keys; per-account caps (objects, edits per minute, AI calls) enforced server-side | Yes when online | Small | Abuse, surprise bills | |
| Network | Edits synced as events with chunked loading; never replicate every placed node | Yes | 0 | Valheim-style bandwidth collapse | |
| Art | Freeze skeleton and bone names; clip and event naming; texture standard; 1.8 m height standard | Yes | Hours | Weeks of re-rigging | |
| Art | Ramp format + one master toon shader; LookProfile + global shader params | Yes | Hours | Re-material everything | |
| Art | Outline method: hull on characters/props, test on 5 assets now | Test | Hours | Re-tune all meshes | |
| Art | One shared hurtbox per species; attach points per body, not per item | Yes | 0 | Balance breaks | |
| Audio | `Sfx.play(id)` wrapper; bus layout Master > Music, SFX, Ambience, Voice, UI | Yes | Hours | Rewriting sound calls | |
| Assets | Studio Library catalogue with licence per file; **CC0-first** policy; no NC/editorial/GPL art | Yes | Hours | A full re-audit before any sharing or selling | |
| Engine | Pin Godot 4.7.x and Blender 5.x versions (and put Blender's in the recipe cache key); read the 4.7 migration guide; one-hour Terrain3D test on a copy | Yes | Hours | Silent breakage | |
| Process | Git + LFS; the five one-command tests; spec → change → test → second-AI review loop; `STYLE.md` | Yes | Days | Unreviewable AI code | |
| Quests / System | Shared event names (`xp_awarded`, `kill`, `item_gained`, `area_entered`, `talked`, `built`, `proof_checked`) consumed by quests, the System, achievements and Echo | Yes | Hours | Every listener rewritten | |

### 7.3 Do not prepare for these (expensive and unlikely)

| Skip for now | Why |
|---|---|
| Double-precision Godot builds; seamless multi-km planets | 8 km per scene is inside the documented comfort zone |
| Voxel terrain everywhere | Heavy on an 8 GB laptop; conflicts with modelled anime pieces |
| MMO-scale servers, sharding, zone servers | Not realistic solo; friends scale is far below the CipSoft failure point |
| Client prediction, rollback, lag compensation, lockstep | Not needed for tab/hybrid combat; add prediction for movement only if lag is felt |
| ECS (entity-component-system) | No evidence it is needed at this size |
| Runtime mesh fracture | Weeks to months of edge cases |
| Auction house, binding systems, gem crafting, full PoE-style affix pools | Overkill for 10 or fewer friends |
| Nakama, SpacetimeDB, Photon, PlayFab | A second system to learn; revisit at stage 3 |
| FMOD or Wwise | Godot audio is enough; keep the wrapper |
| Erosion, climate or history simulation; WFC towns; training a 3D model | Large, and addable later without touching F1 to F12 |

---

## 8. Open questions for Tyler (merged and de-duplicated)

### 8.1 Top 10: these unlock the most other decisions

1. **What kind of multiplayer is this?** Single-player with friends dropping in (listen server, the world exists only when he is on), or a shared world that stays up when he is away (a VPS at about C$7 to 25 a month)? This decides persistence, the Enshrouded "progress tied to host" problem, and the "world runs while away" pick.
2. **Camera:** third-person, first-person or switchable? His docs conflict, and it sets the combat and UI budget.
3. **Combat model:** WoW rhythm with one dodge (the recommended hybrid), aim-based action, or a RuneScape-style tick? Related: dodge as a refilling bar (GW2: 2 dodges from full) or charges; Shift = run or hotbar swap.
4. **The dome, in one number and one rule:** 150 m or 160 m today, then growth by construction-skill steps (for example 32/48/64/96/128 m) or by lit pylons? A hard wall or a soft turn-back? Does the dome also control who may build (permissions), or only keep monsters out?
5. **Digging and breaking:** everywhere (pushes toward voxels and a much heavier build) or only in special zones (mines, base plot, caves)? Is a stump/rubble swap with a short debris burst enough at first?
6. **Two skill layers?** Ten knowledge skills levelled only by proof, plus in-game action skills levelled by play, or fused (play is only a toy and XP only comes from real work)? Also: how long should a first meaningful level take in real work (an evening or a week)?
7. **Items permanent or re-derivable?** Rolled records that never change (recommended), or seed-only items that change when formulas change?
8. **Planets:** each its own scene behind a short loading fade (recommended), and is the first hero planet hand-painted and unique, or rule-generated with a few hand-placed landmarks?
9. **Confirm the GPU and RAM** (Project docs say RTX 4060 laptop, 8 GB, 16 GB RAM). Every frame-time, texture and local-AI budget depends on it.
10. **Licence stance and future intent:** CC0-only, or CC-BY with a credits screen? Any chance of ever selling or public hosting? If yes, NC assets, some marketplace licences and AI-disclosure rules start to matter now.

### 8.2 World and maps
- Is 8 km the largest single walkable area he wants? Beyond that, origin shifting becomes a topic.
- Is he willing to stay on Godot 4.6 for a while if Terrain3D has no confirmed 4.7 build?
- Should friends see his edits live, or get a copy of the world as he left it (far simpler)?
- What does he want to spend a week on first: the invisible streaming/address system, or one beautiful planet slice?
- Hub: Loft, Pit or a mix, and which of the 10 names?

### 8.3 Procedural and words-to-item
- Should a seed be a short shareable text (Valheim's 10 characters) or a hidden number?
- If the generator changes after friends build, may unexplored areas change, or must every visited chunk be frozen forever?
- How many hand-made weapon/armour parts for version one: about 20, about 60, or as few as possible?
- Is "looks like my anime style" more important than "any shape I describe"? If yes, stay on routes A to C.
- Will he spend up to C$15 on a one-time hosted 3D comparison?
- Can friends use words-to-item on his server (his key, his cap)?
- Should generated items carry a visible "AI-made" label?

### 8.4 Skills and the System
- No cap at all, or a visible "tier ring" every 25 levels?
- Which skills are rule-checked (code, Godot, systems) and which need a judge (writing, art, prompt craft)? Start with rule-checked only?
- Active timing/puzzle loops (FFXIV style) or relaxed click-and-wait (OSRS style), per planet?
- Should gear tiers need three gates (skill level + regional material + station tier) or two?
- Should System pop-ups reward finished work only, or also small "tried it" steps?
- Should the System sit physically in the garage? (The foundation doc excludes it for now.)

### 8.5 Combat, progression and items
- Should a hand-made weapon only change numbers (cheap), or also unlock a new move set (animation per archetype)?
- Power from gear-granted abilities only, or talent trees later? One class tree only, or class + spec?
- Should flying allow fighting, or stay a travel power?
- Build a balance bot early so new weapons are checked automatically?
- How many weapon archetypes at launch: 2, 5 or 6+?
- Gear tiers: OSRS-style named material tiers as the main grind, rarity-first like WoW, or both?
- Pity: on, off, or only for gear-tier materials?
- Trade between friends: free, account-bound for story gear only, or all bound?
- Quests: a few big authored unlock quests, many small tasks, or rank gates with quests as flavour? A full journal + tracker, or a tracker only? Should quest points gate content and be the learning-linked unlock currency?
- Mounts: one ground mount at launch, glide-flight later? Do mounts save time, open new areas, or are they the fun (skyriding)?
- Companion: cosmetic follower, follower with 2 to 3 commands, or a full companion with gear?
- One shared hurtbox for all species, or species-specific sizes?

### 8.6 Encounters, dome and dungeons
- Ordinary monsters as state machines, with a behaviour-tree add-on (LimboAI) tried only on the first boss?
- A tension director (build, peak, relax), or fixed spawn rates until the world is bigger?
- Raids: optional with an off switch, triggered by a timer + condition, never deleting builds?
- Any upkeep or decay at all? If so, only while he is away, and never deleting anything?
- Which one signature mechanic should the first dungeon teach? Is the first dungeon hand-placed, or generated by a Spelunky-style walk over the piece kit?
- Are affixes acceptable as the main way to get more monster types before new models?
- Should bosses scale for party size now, or only when multiplayer arrives?

### 8.7 Building and destruction
- Should stability **block** placement (Dragonwilds red = refused) or only **warn** (Valheim-like colours)?
- In friends' worlds, who may break a base: only the owner and monsters, or anyone?
- Construction XP from placing, repairing or both? Is a piece cap OK if shown as a colour bar?
- One extra "broken" model per part, or a shared generic rubble pile?
- Vehicles soon, or later (mounts first)?
- Spend about C$28.50 on a destruction add-on only after the cheapest proof shows a need?

### 8.8 Multiplayer and servers
- Do friends build in his world together, or does each friend get their own space plus visiting?
- Can friends open a UDP port, or must a relay (Epic Online Services, free) or his VPS be the default?
- Is the existing Contabo VPS (US location) big enough, and is the latency from Saskatchewan acceptable (to be measured)?
- How many placed objects per world? Hundreds, thousands or hundreds of thousands decides how edits are stored.
- Should patches break old clients immediately (simplest), or allow a one-version tolerance?
- Will the "wider" server ever be for strangers? If yes, moderation and security cost jump sharply.
- Run bot-client load tests on his own PC before any friend joins?
- Keep the Anima brain data on a different machine or account from the game server?

### 8.9 Art, audio and UI
- Outline on characters and props only, or ink lines on the whole world too?
- Smooth animation everywhere, or stepped "on twos" for combat, cinematics or one whole dimension?
- Portraits + text blips only, or mouth-shape lip-sync for key scenes?
- Godot built-in audio (recommended) or FMOD?
- One System window look for all dimensions, or recoloured per dimension?
- Mixamo clips for prototypes (check current terms) or CC0 packs only?
- Impact frames and flicker: opt-in, with a reduce-flashing switch on by default?
- Cosmetics: gear-bound looks (visible progression) or a separate wardrobe (free expression)?
- Echo: should companions and talking weapons speak, and is a chatter slider enough or does he want per-companion mute? Which one sentence describes Echo's tone?

### 8.10 Players, testing and production
- First friend test: one clear goal ("reach tier 2 together") or free play?
- Friends only, or add two or three outside testers for blunt feedback?
- If a friend gets far ahead, can others catch up with a quest or a shared-gear rule? What should a friend who left for a month come back to?
- Should friends vote on the next feature (OSRS style)?
- Seasonal "league" runs, or one permanent world that never resets?
- Item-loss risk zones (Albion/Tibia), or only soft penalties (New World)?
- Learn to read GDScript himself, or have AI write it and review it through tests?
- Which single stage first as the vertical slice: hub, combat, building or a planet?
- Is a C$15 to 50 per month server acceptable at stage 3 to 4, or must it run on his PC?

---

## 9. Conflicts between sources, and what could not be verified

### 9.1 Conflicts (and how this report resolved them)

| Topic | Source A | Source B | Resolution here |
|---|---|---|---|
| Dome radius | 150 m (monster plan) | 160 m (`drops.json`); notes suggest 32 to 128 m steps; another note uses a 20 to 120 m placeholder curve | **Unresolved: Tyler picks** (Q4). One source of truth either way |
| How to store generated items | Store **rolled records**, keep the seed as provenance (procedural lane) | Save `roll_seed` + def id and **recompute** on load (progression lane) | **Rolled records recommended.** They honour "never take away what was earned", and a migration can re-roll on purpose. Recompute only for items still in a designer's test pool |
| Chunk sizes | 4 m / 64 m / 256 m (world lane) | 16 m or 32 m edit chunks (building lane) | Powers of four: 4 / 16 / 64 / 256 m |
| Godot 4.7 release date | 18 June 2026 (Linuxiac) | 19 June 2026 (Cinevva); official page undated | "Mid-June 2026" |
| Godot version on his machines | Cloud 4.7.1 | PC 4.7.2 | PC wins (4.7.2) |
| GPU | Brief: 8 to 12 GB class, unconfirmed | Project docs: RTX 4060 laptop, 8 GB, 16 GB RAM | Budget for 8 GB until he confirms |
| Terrain3D on 4.7 | Releases say "4.4 to 4.6+"; maintainer unsure about 4.7 | Status page calls it stable, 8k × 8k works (no version list) | **Unconfirmed for 4.7**; one-hour test on a copy |
| Voxel Tools on 4.7 | Custom 4.7.2 build exists (releases page) | The repo page does not state 4.7 compatibility | The custom build exists; the GDExtension build is lightly tested |
| LimboAI / Beehave dates | Release dates unreadable (encounter lane) | LimboAI v1.8.1, 20 Aug 2026, built on 4.7.2; Beehave v2.9.3 lists 4.7 (second pass) | Second pass wins |
| GodotGAS | Store says minimum 4.6 | Description says 4.7+ | Treat 4.7 as unverified |
| Jolt default | Default for new projects since 4.6 (4.6 release page) | The building glossary could not pin the minor version | 4.6 (release page) |
| USD→CAD rate | 1.38 (several lanes, assumed) | 1.43 (Project doc); 1.4247 (2 Oct 2026, sourced) | 1.4247 used throughout this report |
| FMOD free tier | "US$200,000 (about C$276)" in the art lane | That CAD figure is a typo | ≈C$285,000 at 1.4247; current terms unverified |
| FMOD-Godot integration | One project's docs describe current Godot 4 support | Another repo says "no longer maintained", Godot 4.1.1 | Unknown which is current; skip FMOD |
| Mixamo terms | Adobe FAQ: royalty-free including games | 2022 community FAQ: no redistribution, no ML training | Re-read current Adobe terms before shipping |
| Meshy Pro price | US$14.50/mo (Indie Hackers) | US$20/mo (Trify3D); vendor page did not render | Per-model ≈C$0.62 to C$0.86 range |
| OSRS player record | 241,016 (2025-08-03, Wikipedia/GameSpot) | ≈240,756 (Game Wisdom); "passed 250k" (Windows Central, no number) | "About 240 to 250k" |
| OSRS bot bans | 6.9M in 2023 (Jagex's own post) | 6.2M "in 2026" (Notebookcheck, inconsistent dates) | Jagex's figure used |
| Hytale Update 6 | Network protocol bump that broke servers (Supercraft, weak) | Official Update 6 notes list no protocol item (second pass) | **Unconfirmed**; the lesson (strict version matching) still holds from the official server manual |
| Hytale launch | 2.8M concurrent (founder claim) | No third-party confirmation | Unverified claim |
| Hytale cross-play | Physgun: none in early access | Wikipedia: planned | Unresolved |
| Dragonwilds platforms | Jagex: PC, PS5, Xbox | Wikipedia adds Switch 2 | Unresolved; irrelevant to design |
| WoW: Forever beta start | 2026-09-17 (TechSpot) | 2026-09-16 (Shacknews) | ≈mid-September |
| New World end | Maintenance through 2026 (MassivelyOP) | Delisted 2026-01-15, servers end 2027-01-31 (Wikipedia) | Wikipedia dates used |
| Palworld engine | Unreal Engine 5 (Wikipedia infobox) | Unreal Engine 4 (same page's body) | Unresolved |
| Path of Exile 2 rare affixes | "Up to 3 + 3" | Same article also says "four" and "six" | Structure used, numbers not relied on |
| Gaea free export cap | 1024 × 1024 (earlier Project doc) | Gaea FAQ does not state a cap | Unconfirmed |
| Draft XP curve | 50 × 1.08^(L−1) with a cap near 50 (round 2) | "No cap ever" (foundation) | Exponential cannot be infinite; use a power curve |
| His own docs | Camera, Shift key, hub layout, Echo tone, 4 km vs 8 km | — | See section 2.4 |
| OSRS hit-chance formula | Wiki pages agree on the 64 constant and "+8" step | Hit-chance branches only from a 2019 community explainer | Use the shape, not exact stance values |

### 9.2 What could not be verified

- **Engine and add-ons:**
  - any Terrain3D build tested on 4.7;
  - the full 4.7 migration list;
  - 4.7-specific changes to Jolt, navigation, occlusion, threading or GDScript speed;
  - whether official double-precision binaries exist;
  - Nakama-godot on 4.7 (last tag March 2024);
  - Netfox's latest release;
  - the Epic Online Services Godot add-on;
  - Dialogue Manager's licence;
  - Questify and GLoot on 4.7;
  - the 2023 toon add-ons on 4.7;
  - stencil outlines in practice;
  - Godot adaptive-music class names.
- **Performance:**
  - no measured frame time, video memory, physics body count, MultiMesh rebuild, navmesh bake or agent count on an 8 to 12 GB card;
  - no Godot players-per-core table beyond CipSoft's single data point (Godot 4.4.1, older than his version);
  - no measured latency from Saskatchewan to a US data centre.
- **Game internals:**
  - primary developer sources for Valheim, FFXIV, GW2, Albion and Elden Ring map architecture;
  - WoW phasing internals;
  - Valheim's authority model;
  - Deep Rock Galactic netcode;
  - exact i-frame counts (GW2, Souls);
  - WoW leash and assist radii;
  - current WoW stat-budget formulas;
  - riding-speed tiers;
  - OSRS magic defence;
  - GDC loot-tuning talks (Diablo, Borderlands, Destiny, PoE);
  - FFXIV main-story structure;
  - Zelda dungeon structure.
- **Players:**
  - no source on reactions to breakable worlds, species animations, mounts, safe-dome building or System-style learning apps;
  - Quantic Foundry genre data is paywalled;
  - no Reddit or official-forum threads were read in depth;
  - quit data is old (2019 poll) and MMO-only.
- **Prices:**
  - Rodin and Tripo API costs and terms;
  - Hetzner's own pricing;
  - Canadian hosts;
  - Heroic Cloud;
  - Photon and PlayFab official pages;
  - Git LFS quotas;
  - paid SFX packs;
  - composer rates;
  - current FMOD and Wwise terms;
  - the EUR→CAD rate (1.65 assumed).
- **Legal:**
  - Steam's AI-disclosure rule text (only an announcement and a law-firm summary);
  - AI-asset copyright in Canada;
  - Fab, Sketchfab and itch licence texts;
  - rating bodies (ESRB, PEGI, IARC).
- **All effort, hours, clip counts and multipliers** in this report (rarity ×1.1/1.2/1.3, 5 to 10× tier costs, solo time ranges) are planning estimates, not measurements.
- **Page safety:** no fetched page tried to give the researchers instructions.

---

## Conclusion: the plan should start from data habits, not from features

The surprise in this research is how little of Tyler's vision is technically exotic. Infinite worlds, words-to-item, breakable buildings and a friends server all reduce to the same few disciplines:
- permanent IDs;
- versioned records;
- one command path;
- one damage path;
- seeds plus diffs;
- presentation kept apart from rules.

Each costs hours now and weeks to months later. The real constraints are elsewhere:
1. **Animation and art volume**, which multiplies by species × weapon archetype.
2. **The builder's own stamina**, which every solo case study shows is the scarce resource.
3. **Friends, not features**, which the strongest retention data says keep a game alive.

That points to a specific next plan. Do the twelve foundation habits. Finish one hero planet and one combat slice. Keep Builder Mode, the dome and the skill layer on the same record model. Invite two or three friends to a local listen server early to measure what they come back for. Only then grow breadth through rules, palettes and affixes rather than bespoke assets.

---

## 10. Condensed glossary: the ~180 words that matter most

The full glossaries stay as appendices:
- **Glossary A (design and gameplay, about 700 terms in 16 groups, plus a table mapping Tyler's own words to industry names)**: `Immersive Anima MMORPG build research - Glossary A design.md`.
- **Glossary B (engine, code, data, networking, art, audio, tools, production, about 1,250 entries, plus a verified Godot 3 → 4 rename table and a team-roles table)**: `Immersive Anima MMORPG build research - Glossary B tech.md`.

Keep both next to this report. A dagger (†) in Glossary A marks game-specific coinages not to use as in-game names.

### World, maps and procedural generation
| Term | Plain meaning |
|---|---|
| Chunk | A block of world generated, drawn and saved as one piece |
| Region / map square | A bigger block of chunks, usually one file on disk |
| Zone | An authored area with its own name, rules, music and level range |
| Instance | A private copy of an area for one group (also: one copy of a Godot scene; context decides) |
| Phasing / layer | The same place showing different content based on story state |
| Shard / overflow | Extra copies of a busy world or area |
| Hub-and-spoke | A safe central space with doors to separate worlds (his garage + portals) |
| Heightmap | A picture whose brightness is ground height |
| Splat map | A picture whose colour channels say how much of each ground texture shows |
| Biome map | A small picture saying which climate or region is where |
| Scatter | Rule-based placement of plants and rocks |
| MultiMesh | Drawing one mesh thousands of times in one GPU call |
| LOD | Level of detail: a cheaper model far away |
| Impostor / billboard | A flat picture standing in for a far 3D object |
| Clipmap | Nested terrain-mesh rings that follow the camera |
| Voxel | A 3D grid cell that is solid or empty; allows caves and digging |
| Streaming | Loading and unloading world pieces as you move |
| Hysteresis | Unloading a bit further out than you load, so chunks don't flicker |
| Origin shifting | Moving the world back near (0,0,0) to keep numbers precise |
| Large world coordinates | A custom double-precision Godot build for huge worlds |
| Greybox / blockout | Untextured shapes at real scale, used to test layout |
| Navmesh | A simplified walkable floor map for AI |
| Occlusion culling | Not drawing what is hidden behind other things |
| Fog of war | The unexplored parts of the map hidden until visited |
| Seed | A number or text that makes the same "random" world every time |
| PRNG | Pseudo-random number generator: a formula giving repeatable random numbers |
| Noise | Smooth randomness used for terrain (Simplex, Perlin, Worley) |
| fBm / octaves | Stacked noise layers, each finer and weaker |
| Domain warping | Bending coordinates with noise for swirly shapes |
| Poisson-disc scatter | Random points kept a minimum distance apart |
| Wave Function Collapse | Filling a grid so every tile fits its neighbours' rules |
| Generator version | Version number of the world-making code, saved with every world |
| Diff / edit list | Player changes stored separately from the generated base |
| Deterministic | Same inputs always give the same result |

### Skills, progression and items
| Term | Plain meaning |
|---|---|
| Use-based levelling | Doing an action raises that skill |
| XP curve | How much experience each level needs |
| Power curve | A curve where level cost grows with a power of the level; safe for infinite levels |
| Tier knee | A deliberate jump in cost at a tier boundary |
| Total level | Sum of all skill levels |
| Virtual level | A level shown past the cap |
| Invisible boost | A bonus that counts for checks but doesn't change the shown level |
| Node (gathering) | A rock, tree or fishing spot you harvest |
| Depletion / respawn | A node running out, then coming back |
| Guaranteed gain / pity floor | Progress forced after a dry spell so bad luck can't stall you |
| Receipt | A saved record of why XP was awarded (his "why it counted" line) |
| Class / spec / job | Kit and role / a variant of it / a class you swap by weapon |
| Talent tree | Choose-one-of-N upgrades bought with points |
| Archetype | A shared template many classes reuse (for example "two-hand weapon") |
| Body plan | A skeleton family (slim biped, heavy biped, quadruped) |
| Item level / stat budget | One number for an item's power, and how it is split among stats |
| Slot weight | How much budget each equipment slot gets |
| Rarity | Quality tier (grey to orange), deciding affix count and power |
| Affix / prefix / suffix | One random stat line on an item, and its two families |
| Socket | A slot on gear for a gem or rune |
| Set bonus | An extra effect for wearing several pieces of one set |
| Transmog | Changing how gear looks without changing its stats |
| Definition vs instance | The item type vs one actual copy with its own rolls |
| Rolled record | Saving an item's final rolled numbers so it never silently changes |
| Drop table / weight | A list of possible drops with relative chances |
| Pity (soft / hard) | A rising chance or a guarantee after repeated misses |
| Smart loot | Drops biased toward what your character can use |
| Binding | An item locked to a character or account |
| Faucet / sink | Where currency or items enter / leave the game |
| Stat squish | A one-off cut of all big numbers so they stay readable |
| Level sync / scaling | Adjusting stats so friends of different levels can play together |
| Quest state machine | Quest states: unknown, available, active, complete, failed |
| Radiant quest | A quest template filled from world data at runtime |
| Quest points | Points from finished quests used as gates (OSRS) |
| Horizontal vs vertical progression | More options vs more power |

### Combat and encounters
| Term | Plain meaning |
|---|---|
| Tab-target | Lock one enemy; abilities act on it |
| Action combat / skillshot | Attacks are shapes you aim and dodge |
| Soft target | The game picks a target from where the camera faces |
| Tick | One fixed update step (OSRS: 0.6 s) |
| GCD | Global cooldown: a shared timer between main abilities |
| oGCD / weaving | Abilities outside the GCD, fitted between main abilities |
| Animation lock | Time a move commits you before you can act again |
| Cooldown | Wait time before an ability can be used again |
| Cast / interrupt | An ability with a wind-up bar / stopping it |
| Resource | Mana, rage, energy or stamina spent on abilities |
| Threat / aggro | The hidden score deciding whom a monster attacks |
| Taunt | Forcing a monster to attack you |
| Leash / evade | A monster gives up the chase and resets home |
| DoT / HoT | Damage / healing over time |
| Buff / debuff | A temporary good / bad effect |
| CC / diminishing returns | Crowd control (stun, slow) / each repeat lasts shorter |
| Proc / PPM | A chance effect on hit / procs per minute |
| Crit | A critical hit for bonus damage |
| Mitigation / armour curve | Damage reduction that helps less with each extra point |
| Damage pipeline | The fixed order in which bonuses and reductions apply |
| i-frames | Invulnerable frames during a dodge |
| Endurance | A refilling bar that pays for dodges (GW2) |
| Windup / active / recovery | An attack's warning, hit window and vulnerable end |
| Hitbox / hurtbox | The shape that deals damage / the shape that can be hit |
| Hit-stop | Freezing attacker and target for a few frames on impact |
| Telegraph | The warning before an attack (pose, ground marker, sound) |
| Phase | A boss stage with new moves |
| Adds | Extra monsters summoned mid-fight |
| Enrage (hard / soft) | A timer that ends the fight / steadily rising difficulty |
| Poise / stagger | A hidden bar that, when broken, staggers the target |
| Motion value | An attack's damage as a percentage of the weapon |
| Combat triangle | Soft rock-paper-scissors between styles |
| Rotation vs priority list | A fixed sequence vs "use the best ready ability" |
| Mob / elite / rare / world boss | Monster tiers by toughness and rarity |
| Spawn table | A weighted list of what a spawner can create |
| Aggro radius / social aggro | Notice distance / neighbours joining in |
| Tolerance timer | Monsters going passive after you stand near them a while |
| FSM | Finite state machine: one active state with switching rules |
| Behaviour tree | AI as a tree of "try this, else that" checks |
| Utility AI | AI that scores each action and picks the best |
| GOAP | AI that plans a chain of actions toward a goal |
| AI Director | A pacing supervisor that adjusts spawns to tension |
| Blackboard | Shared memory an AI reads and writes |
| RVO avoidance | Crowd spacing so monsters don't bunch |

### Building and destruction
| Term | Plain meaning |
|---|---|
| Grid snap | Positions rounded to a cell size |
| Socket / snap point | A named attachment spot on a piece |
| Ghost preview | A see-through piece showing green (allowed) or red (refused) |
| Blueprint / prefab | A saved group you can place again |
| Command pattern / UndoRedo | Every edit stored with "do" and "undo" |
| Stability / support | A number saying how well a piece is held up |
| Claim / ward | A zone controlling who may build or open things |
| Safe zone / sanctuary | A zone with rules inside (no monsters, extras) |
| Upkeep / decay | Paying to keep a base / a base slowly breaking if you don't |
| Pre-fracture / geometry collection | A mesh pre-broken into pieces that fly apart |
| Voronoi fracture | Breaking into cell-shaped pieces |
| Debris pool | A capped set of reusable fragments |
| Jolt | Godot's default 3D physics engine for new projects since 4.6 |

### Networking and backend
| Term | Plain meaning |
|---|---|
| Authoritative server | The server decides what is true; clients only ask |
| Listen server | One player's game also acts as the server |
| Dedicated / headless server | A screenless server program running 24/7 |
| Peer-to-peer | Players connect directly with no single boss |
| Relay | A middle machine forwarding packets so nobody opens ports |
| NAT / port forwarding | The router rule that lets outside traffic reach a machine |
| UDP / ENet | A fast network message type / Godot's default transport using it |
| RPC | Remote procedure call: running a function on another machine |
| Replication / state sync | The server copying chosen values to clients |
| MultiplayerSpawner / Synchronizer | Godot nodes that create and sync networked objects |
| Interest management | Sending each player only what is near them |
| Tick rate | Server updates per second |
| Interpolation | Drawing others slightly in the past for smooth motion |
| Prediction + reconciliation | Your character moves instantly; the server corrects it |
| Lag compensation | The server rewinds targets so aimed shots are fair |
| Rollback | Re-running the simulation when late input arrives |
| Lockstep | Sending only inputs while every machine simulates identically |
| Protocol version | The network format number client and server must match |
| Schema version / migration | The save format number / code upgrading old saves |
| SQLite | A database stored in one file |
| Rate limiting | Capping actions per second per player |
| Edit log | An append-only list of every change, for undo, audit and rollback |

### Godot and engine
| Term | Plain meaning |
|---|---|
| Scene / node | A saved tree of building blocks / one building block |
| Resource | A data file (.tres) the engine can load, such as a material or item record |
| Signal | A message one part sends and others listen for |
| Autoload | A script that is always loaded (good for global managers) |
| Event bus | A shared set of signals many systems listen to |
| GDScript / C# / GDExtension | Godot's language / the C# option / compiled plug-ins |
| Forward+ / Compatibility | Godot's full desktop renderer / its lighter, web-capable renderer |
| AnimationTree / AnimationLibrary | Blends animations / a swappable set of named clips |
| BoneMap / SkeletonProfile | Godot's retargeting map from one skeleton to another |
| SubViewport | Rendering a scene inside UI or a texture (3D previews) |
| Theme / Type Variation | A UI style file / a named style variant (like "SystemWindow") |
| Control offset transforms | 4.7 feature to move, rotate or scale UI without breaking layout |
| `@tool` | A script that also runs inside the editor |
| Export template | The runtime the finished game ships with |
| Feature tag `dedicated_server` | A marker that a build is a headless server |
| Git / Git LFS | Version history / its add-on for big binary files |
| GUT / GdUnit4 | Godot unit-test add-ons |
| MCP | Model Context Protocol: how AI helpers drive Blender and Godot |

### Art, animation, audio and UI
| Term | Plain meaning |
|---|---|
| Cel / toon shading | Flat bands of light instead of smooth shading |
| Ramp texture | A colour strip mapping "how lit" to chosen colours |
| Inverted hull outline | An outline made from a fat, inside-out copy of the mesh |
| Post-process outline | Lines drawn by edge detection on the whole screen |
| Rim light / Fresnel | A bright edge where a surface turns away from you |
| Vertex colour (as data) | Per-vertex values that steer shading or outline width |
| Global shader parameters / LookProfile | Shared shader settings / his per-dimension look file |
| On twos / stepped keys | A new pose every second frame for anime timing |
| Smear / impact frame | One stretched frame for speed / a flash frame on a big hit |
| Root motion | The animation itself moves the character |
| Animation events | Markers in a clip that call code (hit on, footstep) |
| Retargeting | Reusing animation made for one skeleton on another |
| Overdraw | Transparent layers stacked on the same pixels; the VFX cost driver |
| Audio bus / ducking | A mixing channel / lowering music when voice plays |
| AudioStreamRandomizer | Plays a sound with random pitch and volume variation |
| Barks | Short spoken lines fired by triggers |
| Diegetic UI | Interface shown inside the world (a holo map, the System) |
| Nine-slice | A UI frame that stretches without distorting its corners |
| CC0 / CC-BY / CC-BY-NC | Free for anything / free with credit / non-commercial only |

### Production and live operations
| Term | Plain meaning |
|---|---|
| Vertical slice | One small piece finished to final quality to prove the whole idea |
| Smoke test | A quick check that the game launches and loads everything |
| Playtest | Watching someone play to learn what works |
| CCU | Concurrent users: people online at the same moment |
| Early access | Selling or sharing a game before it is finished |
| Live ops | Running a game after launch (patches, events) |
| Content treadmill | Players finishing content faster than it can be made |
| Feature flag | A switch to turn a feature on or off without new code |
| Scope creep | A project growing beyond its plan |

---

## 11. Sources

All web sources were read by the research lanes on 2026-10-12 unless a date is shown. (weak) marks forums, vendor blogs, hosting-company pages, fan aggregators and single-author blogs. Fan wikis are community-maintained.

### Tyler's Project docs cited by path
`design/immersive-anima-game-design.md` · `design/immersive-anima-hub.md` · `ideas/2026-10-07-immersive-anima.md` · `ideas/2026-10-08-system-leveling-foundation.md` · `ideas/2026-10-11-game-design-ideas-ledger.md` · `ideas/2026-10-11-characters-and-creation.md` · `ideas/2026-10-12-monsters-bosses-dome-plan.md` · `ideas/2026-10-12-mechanics-test-chunks.md` · `ideas/2026-10-12-void-glass-and-material-library.md` · `ideas/2026-10-12-bug-pass-and-style-review.md` · `research/2026-10-07-living-world-research.md` · `research/2026-10-07-hands-on-studio-research.md` · `research/2026-10-08-research-round3.md` · `research/2026-10-08-research-round2.md` · `research/2026-10-08-research-rounds-combined-summary.md` · `research/2026-10-08-garage-deep-research.md` · `research/2026-10-11-game-design-START-HERE.md` and reports `-1-mmorpg-systems`, `-2-crafting-bones`, `-3-always-something-to-do`, `-4-footage-to-animation`, `-5-town-trade-world`, `-6-roadmap-talking-weapons` · `research/2026-10-11-classes-races-animation.md` · `research/2026-10-11-base-building-words-to-assets.md` · `research/2026-10-11-movement-abilities-gear-rarity.md` · `research/2026-10-11-menus-settings-saves-keybinds.md` · `research/2026-10-11-blender-godot-procedural-tools.md` · `research/2026-10-11-blender-godot-deep-tricks-round2.md` · `research/2026-10-12-mmo-combat-feel-and-plan.md` · `research/2026-10-12-world-look-and-dungeons.md` · `research/2026-10-12-sparring-grounds-research.md` · `research/2026-10-12-ui-map.md` · `research/2026-10-12-ui-inventory-cubemaps.md` · `research/2026-10-12-armour-fit-by-body-species-class.md` · `research/2026-10-12-gear-attach-and-item-records.md` · `research/2026-10-12-image-ai-on-an-8gb-laptop.md` · `handoffs/2026-10-12-world-build-handoff.md` · `handoffs/2026-10-12-world-build-afternoon-status.md` · `handoffs/2026-10-12-where-everything-stands.md` · `handoffs/2026-10-10-next-list.md` · `archive/research/2026-10-11-game-design-notes-1.md` · `archive/research/2026-10-11-game-design-notes-2.md`. Mother Sentinel read-only tools: brief, status, report map v3.3, packs (world, combat, inventory, boss dome, skills, save, character).

### Godot engine and docs
- [Godot 4.7 release page](https://godotengine.org/releases/4.7/) · [4.6 release](https://godotengine.org/releases/4.6/) · [4.5 release](https://godotengine.org/releases/4.5/index.html)
- [Cinevva: Godot 4.7 released (2026-06-19)](https://app.cinevva.com/news/2026-06-19-godot-4-7-released) · [Linuxiac: Godot 4.7](https://linuxiac.com/godot-4-7-open-source-game-engine-released-with-linux-wayland-hdr-support/) · [GameDev.net: 4.7.2 (2026-08-18)](https://gamedev.net/news/5172-godot-engine-472-stable-released/) · [OpenSourceForU: 4.7.2](https://www.opensourceforu.com/2026/08/godot-4-7-2-released/)
- Docs: [Large world coordinates](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/physics/large_world_coordinates.rst) · [Optimizing 3D performance](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/performance/optimizing_3d_performance.rst) · [Background loading](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/io/background_loading.rst) · [High-level multiplayer](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/networking/high_level_multiplayer.rst) · [Exporting for dedicated servers](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/export/exporting_for_dedicated_servers.rst) · [Using Jolt Physics](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/physics/using_jolt_physics.rst) · [Navigation meshes](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationmeshes.rst) · [Navigation agents](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationagents.rst) · [Navigation servers](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationservers.rst) · [Navigation obstacles](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_using_navigationobstacles.rst) · [Navigation performance](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/navigation/navigation_optimizing_performance.rst) · [Spatial shader reference](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/shaders/shader_reference/spatial_shader.rst) · [Audio streams](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/audio/audio_streams.rst) · [Upgrading from Godot 3 to 4](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/migrating/upgrading_to_godot_4.rst) · [FastNoiseLite class](https://raw.githubusercontent.com/godotengine/godot/master/modules/noise/doc_classes/FastNoiseLite.xml) · [ENetMultiplayerPeer class](https://raw.githubusercontent.com/godotengine/godot/master/modules/enet/doc_classes/ENetMultiplayerPeer.xml) · [MultiplayerSynchronizer class](https://raw.githubusercontent.com/godotengine/godot/master/modules/multiplayer/doc_classes/MultiplayerSynchronizer.xml)
- [Godot licence](https://godotengine.org/license/) · [Godot growth stats (May 2026)](https://godotengine.org/article/godot-growth-stats-2026/) · [Cassette Beasts showcase (2023)](https://godotengine.org/article/godot-showcase-cassette-beasts/) · [Slay the Spire 2 Godot record (Game*Spark, 2026-03-10)](https://www.gamespark.jp/article/2026/03/10/163700.html) · [W4 Games Series B (2026-08-25)](https://www.opensourceforu.com/2026/08/w4-games-raises-us18-million-led-by-tencent-to-scale-godot-engine)
- [CipSoft MMO tech demo in Godot 4.4.1 (Godot forum, 2026-03-02)](https://forum.godotengine.org/t/our-experience-building-an-mmo-tech-demo-with-godot-4-4-1-net-c/134348) · [Godot forum: streaming large maps (June 2026, weak)](https://forum.godotengine.org/t/handling-data-streaming-chunk-loading-for-large-3d-maps-in-godot/138774?page=8) · [Godot forum: netcode scaling (weak)](https://forum.godotengine.org/t/can-godot-netcode-scale-for-large-multiplayer-scenarios/83561) · [Godot forum: synchronizer visibility (weak)](https://forum.godotengine.org/t/how-are-you-supposed-to-use-multiplayersynchronizer-visibility/141447) · [Godot forum: Jolt (weak)](https://forum.godotengine.org/t/so-whats-exactly-the-deal-with-jolt-physics/136341) · [Godot forum: FSM vs BT (weak)](https://forum.godotengine.org/t/when-to-use-statemachines-or-behaviourtrees/139710)
- [Surmado: AI mistakes in Godot 4 code (2026-05-28, weak)](https://www.surmado.com/blog/ai-mistakes-in-godot-4-code) · [Tech Insider: Unity vs Unreal vs Godot 2026 (weak)](https://tech-insider.org/unity-vs-unreal-vs-godot-2026/) · [Engines Database: Unity licensing 2026](https://enginesdatabase.com/blog/state-of-unity-licensing-in-2026/) · [Ziva: best Godot plugins 2026 (weak)](https://ziva.sh/blogs/best-godot-plugins-2026)

### Godot add-ons and tools (candidates)
- [Terrain3D](https://github.com/TokisanGames/Terrain3D) · [Terrain3D releases](https://github.com/TokisanGames/Terrain3D/releases) · [Terrain3D status](https://terrain3d.readthedocs.io/en/stable/docs/project_status.html) · [Terrain3D intro doc](https://raw.githubusercontent.com/TokisanGames/Terrain3D/main/doc/docs/introduction.md)
- [Voxel Tools](https://github.com/Zylann/godot_voxel) · [Voxel Tools releases](https://github.com/Zylann/godot_voxel/releases) · [Voxel Tools docs](https://voxel-tools.readthedocs.io/en/latest/) · [HTerrain](https://github.com/Zylann/godot_heightmap_plugin) · [ProtonScatter](https://github.com/HungryProton/scatter)
- [LimboAI](https://github.com/limbonaut/limboai) · [LimboAI releases](https://github.com/limbonaut/limboai/releases) · [Beehave](https://github.com/bitbrain/beehave) · [Beehave releases](https://github.com/bitbrain/beehave/releases)
- [GodotGAS](https://store.godotengine.org/asset/indiegamedad/godotgas/) · [Forge Gameplay System](https://www.godotengine.org/asset-library/asset/4239)
- [Dialogue Manager releases](https://github.com/nathanhoad/godot_dialogue_manager/releases) · [Dialogic](https://github.com/dialogic-godot/dialogic) · [Yarn Spinner for Godot](https://github.com/YarnSpinnerTool/YarnSpinner-Godot) · [Questify](https://godotengine.org/asset-library/asset/2674) · [Quest system design blog](https://itssho.my/blog/article/how-i-handle-quests-in-godot) · [GLoot](https://github.com/peter-kish/gloot)
- [GUT](https://store.godotengine.org/asset/bitwes/gut/) · [GdUnit4](https://github.com/MikeSchulze/gdUnit4) · [Netfox](https://github.com/foxssake/netfox) · [GodotSteam (Codeberg)](https://codeberg.org/godotsteam/godotsteam) · [GodotSteam (archived GitHub)](https://github.com/GodotSteam/GodotSteam)
- [GodotInGameBuildingSystem fork](https://github.com/aurodev/GodotInGameBuildingSystem) · [ShatterKit (itch.io)](https://indiedevwilliam.itch.io/shatterkit) · [VoronoiShatter entry](https://godotengine.org/asset-library/asset/edit/22966)
- [Flexible Toon Shader](https://www.godotengine.org/asset-library/asset/1900) · [Complete Cel Shader](https://godotshaders.com/shader/complete-cel-shader-for-godot-4/) · [Genshin-inspired toon shader (2021)](https://godotshaders.com/shader/toon-shader-inspired-of-genshin-impact/) · [Post-process outline](https://godotshaders.com/shader/high-quality-post-process-outline-fixed-for-4-3) · [Material outline](https://godotshaders.com/shader/the-simplest-outline-shader-via-material/)
- [FMOD for Godot repo](https://github.com/alessandrofama/fmod-for-godot) · [fmod-gdextension docs](https://fmod-gdextension.readthedocs.io/en/latest/) · [Rhubarb lip sync integration](https://godotengine.org/asset-library/asset/659) · [Baked Lipsync](https://godotengine.org/asset-library/asset/edit/15205)
- [Blender MCP](https://github.com/ahujasid/blender-mcp) · [Blender command-line arguments](https://projects.blender.org/blender/blender-manual/raw/branch/main/manual/advanced/command_line/arguments.rst) · [Gaea FAQ](https://quadspinner.com/FAQ) · [REAPER](https://www.reaper.fm/purchase.php)

### World data models and procedural generation
- [OpenRS2 coordinate system (community)](https://git.openrs2.org/openrs2/openrs2/src/commit/b3b46bee1a0052a50a6216fe6b7c602cb3eb8116/share/doc/coordinate-system.md) · [RuneScape Wiki: Map square](https://runescape.wiki/w/Map_square) · [warcraft-rs ADT format](https://warcraft-rs.readthedocs.io/en/latest/formats/world-data/adt.html) · [Minecraft Wiki: Region file](https://minecraft.fandom.com/wiki/Region_file_format) · [Minecraft Wiki: Chunk format](https://minecraft.wiki/w/Chunk_format) · [Minecraft Wiki: Flattening](https://minecraft.wiki/w/Java_Edition_1.13/Flattening) · [Minecraft Wiki: World generation](https://minecraft.wiki/w/World_generation)
- [GDC: Continuous World Generation in No Man's Sky](https://www.gdcvault.com/play/1024265/Continuous-World-Generation-in-No) · [Rambus: algorithms of No Man's Sky](https://www.rambus.com/blogs/the-algorithms-of-no-mans-sky-2/) · [Red Blob Games: terrain from noise](https://www.redblobgames.com/maps/terrain-from-noise/) · [Dwarf Fortress Wiki: World generation](https://dwarffortresswiki.org/index.php/World_generation) · [Cybrancee: Valheim world generation (weak)](https://cybrancee.com/blog/how-does-valheim-world-generation-work/) · [Spelunky generator (Tiny Subversions)](https://tinysubversions.com/spelunkyGen/) · [WaveFunctionCollapse](https://github.com/mxgmn/WaveFunctionCollapse) · [Proc3D preprint](https://arxiv.org/html/2601.12234v1) · [Alex Evans, Dreams (SIGGRAPH 2015)](https://advances.realtimerendering.com/s2015/AlexEvans_SIGGRAPH-2015-sml.pdf)
- Words-to-asset: [Meshy API pricing](https://docs.meshy.ai/api/pricing.md) · [Meshy pricing](https://meshy.ai/pricing) · [Tripo pricing](https://www.tripo3d.ai/pricing) · [Indie Hackers 3D generator test (weak)](https://www.indiehackers.com/post/best-ai-3d-model-generator-in-2026-i-tested-9-of-the-best-and-here-is-what-i-found-70ecab1a0a) · [Trify3D (weak)](https://trify3d.com/blog/what-ai-makes-game-models-the-best) · [Meshy blog (vendor)](https://www.meshy.ai/blog/best-ai-tools-for-3d-game-assets) · [Borderlands 4 30 billion guns](https://www.notebookcheck.net/Borderlands-4-to-feature-30-billion-unique-weapons-thanks-to-procedual-generation-and-weapon-customization.1085980.0.html) · [Sportskeeda: PoE2 affixes (weak)](https://www.sportskeeda.com/mmo/path-exile-2-item-rarity-affixes-poe2)

### Skills, combat, progression and loot
- OSRS Wiki: [Experience](https://oldschool.runescape.wiki/w/Experience) · [Mining](https://oldschool.runescape.wiki/w/Mining) · [Woodcutting](https://oldschool.runescape.wiki/w/Woodcutting) · [Total level](https://oldschool.runescape.wiki/w/Total_level) · [Skilling success chance](https://oldschool.runescape.wiki/w/Skilling_success_chance) · [Game tick](https://oldschool.runescape.wiki/w/Game_tick) · [Damage per second/Melee](https://oldschool.runescape.wiki/w/Damage_per_second/Melee) · [Combat triangle](https://oldschool.runescape.wiki/w/Combat_triangle) · [Combat](https://oldschool.runescape.wiki/w/Combat) · [Equipment](https://oldschool.runescape.wiki/w/Equipment) · [Quest points](https://oldschool.runescape.wiki/w/Quest_points) · [Aggressiveness](https://oldschool.runescape.wiki/w/Aggressiveness) · [Respawn](https://oldschool.runescape.wiki/w/Respawn) · [Bots, bans and appeals (Jagex, 2024-02-22)](https://oldschool.runescape.wiki/w/Update:Bots,_Bans_and_Appeals:_An_Update) · [The Oatrix: how defence works (2019, weak)](https://theoatrix.net/post/how-defence-works-in-osrs)
- [Dragonwilds Wiki: Skills](https://dragonwilds.runescape.wiki/w/Skills) · [Dragonwilds Wiki: Damage Type](https://dragonwilds.runescape.wiki/w/Damage_Type) · [Stardew Wiki: Skills](https://stardewvalleywiki.com/Skills) · [Valheim Wiki: Skills](https://valheim.fandom.com/wiki/Skills) · [Minecraft Wiki: Experience](https://minecraft.wiki/w/Experience) · [UO Guaranteed Gain (2002)](https://uo.com/wiki/ultima-online-wiki/technical/previous-publishes/2002-2/2002-publish-16-part-2-23rd-july/) · [Wikipedia: EVE Online](https://en.wikipedia.org/wiki/Eve_Online) · [FFXIV: Gathering](https://ffxiv.consolegameswiki.com/wiki/Gathering) · [FFXIV: Crafting](https://ffxiv.consolegameswiki.com/wiki/Crafting) · [FFXIV: Travelling](https://ffxiv.consolegameswiki.com/wiki/Travelling) · [WoW crafting orders](https://warcraft.wiki.gg/wiki/Crafting_orders)
- Warcraft Wiki: [Armor](https://warcraft.wiki.gg/wiki/Armor) · [Critical strike](https://warcraft.wiki.gg/wiki/Critical_strike) · [Stat squish](https://warcraft.wiki.gg/wiki/Stat_squish) · [Stat budget](https://warcraft.wiki.gg/wiki/Stat_budget) · [Item level](https://warcraft.wiki.gg/wiki/Item_level) · [Specialization](https://warcraft.wiki.gg/wiki/Specialization) · [Talent](https://warcraft.wiki.gg/wiki/Talent) · [Threat](https://warcraft.wiki.gg/wiki/Threat) · [Aggro](https://warcraft.wiki.gg/wiki/Aggro) · [Enrage (mechanic)](https://warcraft.wiki.gg/wiki/Enrage_(mechanic)) · [Enrage timer](https://warcraft.wiki.gg/wiki/Enrage_timer) · [Mount](https://warcraft.wiki.gg/wiki/Mount) · [Skyriding](https://warcraft.wiki.gg/wiki/Skyriding) · [Quality](https://warcraft.wiki.gg/wiki/Quality) · [Quest](https://warcraft.wiki.gg/wiki/Quest) · [Height](https://warcraft.wiki.gg/wiki/Height) · [Wowpedia: Leash](https://wowpedia.fandom.com/wiki/Leash) · [WoWUtils: slot strength (weak)](https://wowutils.com/loot/slot-strength)
- [Icy Veins: Demonology stat priority (2026-08-10)](https://www.icy-veins.com/wow/demonology-warlock-pve-dps-stat-priority) · [Icy Veins: gear upgrading (2026-05-19)](https://astro.k.icy-veins.com/wow/world-of-warcraft-gear-upgrading-guide) · [Icy Veins: FFXIV healer mechanics](https://www.icy-veins.com/ffxiv/healer-combat-mechanics) · [The Balance: Dancer guide](https://www.thebalanceffxiv.com/jobs/ranged/dancer/advanced-guide/) · [The Balance: Dragoon FAQ](https://www.thebalanceffxiv.com/jobs/melee/dragoon/faq) · [GGRecon: FFXIV roles (outdated)](https://www.ggrecon.com/guides/ffxiv-classes-roles-jobs/) · [GW2 Wiki: Dodge](https://wiki.guildwars2.com/wiki/Dodge) · [GW2 Wiki: Endurance](https://wiki.guildwars2.com/wiki/Endurance) · [Elden Ring Wiki: Equip Load](https://eldenring.wiki.gg/wiki/Equip_Load) · [ProGameGuides: i-frames (weak)](https://progameguides.com/elden-ring/how-to-dodge-faster-in-elden-ring-how-to-increase-your-i-frames-explained/) · [GamerGuides: MH motion values](https://www.gamerguides.com/monster-hunter-generations/weapon-breakdowns/weapons/motion-values) · [Engadget: tauren weapons (2008)](https://www.engadget.com/2008-03-27-size-matters-tauren-shrinkage.html)
- [Game Developer: XP thresholds](https://www.gamedeveloper.com/design/quantitative-design---how-to-define-xp-thresholds-) · [Davide Aversa: RPG maths](https://davideaversa.it/blog/gamedesign-math-rpg-level-based-progression/) · [Ian Schreiber: Game Balance Concepts, Level 3](https://gamebalanceconcepts.wordpress.com/2010/07/21/level-3-transitive-mechanics-and-cost-curves/) · [Game balance slides (2019, weak)](https://eleganthack.com/wp-content/uploads/2019/06/GameBalance.pdf) · [abratabia: loot and gacha (weak)](https://abratabia.com/game-economy/loot-and-gacha.php) · [HostedGG: Genshin pity (weak)](https://hostedgg.com/wiki/genshin/wish-pity-system) · [Game Wisdom: Loot 2.0 (2014)](https://game-wisdom.com/critical/loot-2-0-and-diablos-fourth-revival) · [Game Wisdom: Borderlands vs Diablo 3](https://game-wisdom.com/?p=10635) · [Game Developer: Loot Pinata Making 101](https://www.gamedeveloper.com/design/loot-pinata-making-101) · [80.lv: Designing Path of Exile](https://80.lv/articles/gdc-designing-path-of-exile) · [Unity: economy design guide (vendor)](https://unity.com/resources/game-economy-design-guide) · [Game Developer: MMO quest types](https://www.gamedeveloper.com/design/7-mmo-quest-types-and-how-to-use-them) · [Game Design Skills: quest types](https://gamedesignskills.com/game-design/game-quest-types/) · [Game Developer: Elden Ring narrative](https://www.gamedeveloper.com/game-platforms/narrative-design-in-elden-ring) · [Creation Kit: Radiant Story](https://ck.uesp.net/wiki/Radiant_Story) · [Frontiers in Education 2024 (gamification)](https://www.frontiersin.org/articles/10.3389/feduc.2024.1474733/full)
- [Gambetta: prediction and reconciliation](https://www.gabrielgambetta.com/client-side-prediction-server-reconciliation.html) · [GDC: Overwatch architecture and netcode](https://www.gdcvault.com/play/1024001/-Overwatch-Gameplay-Architecture-and)

### Encounters, AI, building and destruction
- [Game AI Pro: Behavior Tree Starter Kit](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter06_The_Behavior_Tree_Starter_Kit.pdf) · [Game AI Pro 3: utility considerations](https://www.gameaipro.com/GameAIPro3/GameAIPro3_Chapter13_Choosing_Effective_Utility-Based_Considerations.pdf) · [Valve: AI Systems of Left 4 Dead (2009)](https://steamcdn-a.akamaihd.net/apps/valve/2009/ai_systems_of_l4d_mike_booth.pdf) · [GamesRadar: making Left 4 Dead](https://gamesradar.com/making-left-4-dead) · [IAUS utility AI](https://gameai.com/iaus.php)
- [ArenaNet: encounter design (2016-03-03)](https://guildwars2.com/en/news/encounter-design-killing-players-in-fun-and-interesting-ways) · [Game Developer: Psychonauts 2 maneuvers (2023-03-21)](https://www.gamedeveloper.com/marketing/using-a-modular-system-of-maneuvers-to-design-i-psychonauts-2-i-s-boss-fights-in-a-hurry) · [GDC 2018: Boss Up](https://www.gdcvault.com/play/1024921/Boss-Up-Boss-Battle-Design) · [Kotaku: Hades level design](https://kotaku.com/hades-level-design-is-less-random-than-it-seems-1845254545) · [Valheim Wiki: Boss strategies](https://valheim.fandom.com/wiki/Boss_strategies) · [Valheim Wiki: Ward](https://valheim.fandom.com/wiki/Ward) · [Valheimians: raid triggers (weak)](https://www.valheimians.com/article/what-triggers-raid-events-in-valheim/) · [gamever.io: Valheim base defence (weak)](https://gamever.io/knowledge-base/defending-a-valheim-base-the-ward-the-ballista-traps-and-shield-generators) · [gamever.io: Valheim stability (weak)](https://gamever.io/knowledge-base/why-your-valheim-build-collapsed-stability-support-and-the-numbers-behind-it) · [Rust Wiki: Tool Cupboard](https://wiki.facepunch.com/rust/the_tool_cupboard) · [Enshrouded Wiki: Flame Altar](https://enshrouded.wiki.gg/wiki/Flame_Altar) · [ARK decay (weak)](https://supercraft.host/wiki/ark/ark_structure_decay) · [Conan decay (weak)](https://xgamingserver.com/blog/conan-exiles-building-decay-guide) · [Conan Purge (weak)](https://xgamingserver.com/blog/conan-exiles-the-purge-guide/) · [MeinMMO: Palworld raids (weak)](https://mein-mmo.de/en/palworld-a-player-reveals-their-trick-against-annoying-raids-the-community-reacts-with-mockery,1086012/) · [Dragonwilds building guide (allthings.how, weak)](https://allthings.how/?p=210929) · [Mobalytics: Dragonwilds building (weak)](https://mobalytics.gg/gamebase/guides/runescape-dragonwilds-building-guide) · [Steam forum: Dragonwilds claims (weak)](https://steamcommunity.com/app/1374490/discussions/0/604153951183499919)
- [SE Daily: Teardown interview](https://softwareengineeringdaily.com/wp-content/uploads/2024/12/SED1772-Teardown.txt) · [The Ringer: destruction in games (2024-02-02)](https://www.theringer.com/2024/02/02/video-games/destruction-video-games-battlefield-bad-company-red-faction-battlebit-teardown-the-finals) · [GDC 2024: The Finals destruction](https://schedule.gdconf.com/session/engineering-mayhem-technical-deep-dive-into-environmental-destruction-in-the-finals/900179) · [Epic: Chaos fields](https://dev.epicgames.com/documentation/en-us/unreal-engine/chaos-fields-user-guide-in-unreal-engine) · [PC Games Hardware: Teardown](https://www.pcgameshardware.de/Teardown-Spiel-73677/Specials/PC-Game-Test-Benchmark-Voxel-Dynamic-Destruction-1394545/2/) · [Zelda Dungeon: TotK GDC](https://www.zeldadungeon.net/?p=211936) · [Nintendo Wire: TotK GDC](https://nintendowire.com/news/2024/04/12/tears-of-the-kingdom-developers-share-insight-on-development-in-a-gdc-presentation/)

### Multiplayer, backend and hosting
- [Gaffer: what every programmer needs to know about networking](https://gafferongames.com/post/what_every_programmer_needs_to_know_about_game_networking/) · [Gaffer: snapshot interpolation](https://gafferongames.com/post/snapshot_interpolation/) · [Gaffer: state synchronization](https://gafferongames.com/post/state_synchronization/) · [Gaffer: deterministic lockstep](https://gafferongames.com/post/deterministic_lockstep/) · [Valve: Source multiplayer networking](https://developer.valvesoftware.com/wiki/Source_Multiplayer_Networking?uselang=zh) · [Valve: latency compensation](https://developer.valvesoftware.com/wiki/Latency_Compensating_Methods_in_Client/Server_In-game_Protocol_Design_and_Optimization) · [Edgegap: Overwatch summary (weak)](https://edgegap.com/blog/game-backend-deep-dive-overwatch-2016-netcode-architecture-rollback) · [Edgegap: Valheim backend (weak)](https://edgegap.com/blog/valheim-multiplayer-game-backend-deep-dive) · [Glasp: Rocket League talk (weak)](https://glasp.co/youtube/ueEmiDM94IE) · [Game Developer: Rocket League physics](https://gamedeveloper.com/design/video-the-rocket-science-behind-i-rocket-league-s-i-physics) · [XGamingServer: Palworld requirements (weak)](https://xgamingserver.com/blog/palworld-server-requirements-ram/)
- [Nakama licence](https://raw.githubusercontent.com/heroiclabs/nakama/master/LICENSE) · [Nakama docs](https://heroiclabs.com/docs/nakama/getting-started/) · [nakama-godot](https://github.com/heroiclabs/nakama-godot) · [Heroic Labs pricing](https://heroiclabs.com/pricing) · [SpacetimeDB licence](https://raw.githubusercontent.com/clockworklabs/SpacetimeDB/master/LICENSE.txt) · [SpacetimeDB repo](https://github.com/clockworklabs/SpacetimeDB) · [SpacetimeDB pricing](https://spacetimedb.com/pricing) · [Colyseus docs](https://docs.colyseus.io/) · [Colyseus licence](https://raw.githubusercontent.com/colyseus/colyseus/master/LICENSE) · [Steam Direct](https://partner.steamgames.com/steamdirect) · [Epic Online Services](https://onlineservices.epicgames.com/en-US) · [Photon pricing (weak)](https://crux.supercraft.host/blog/photon-fusion-pricing-2026/) · [PlayFab free tier (weak)](https://crux.supercraft.host/blog/playfab-cut-free-tier-99-percent-foundation-mode-fix-2026/) · [Supabase pricing](https://supabase.com/pricing) · [Firebase pricing](https://firebase.google.com/pricing) · [Supercraft: Godot backend (weak)](https://crux.supercraft.host/blog/godot-multiplayer-dedicated-server-backend/)
- [Contabo VPS](https://contabo.com/en/vps/) · [WZ-IT: Hetzner price rise (weak)](https://wz-it.com/en/blog/hetzner-price-increase-june-2026-cpx-ccx-alternatives/) · [exchange-rates.org USD/CAD 2026-10-02](https://www.exchange-rates.org/exchange-rate-history/cad-usd-2026-10-02) · [Hytale Server Manual](https://support.hytale.com/hc/en-us/articles/45326769420827-Hytale-Server-Manual) · [Hytale news](https://hytale.com/news)

### Art, animation, audio, UI and licences
- [Guilty Gear Xrd art talk slides (Motomura)](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf) · [GDC Vault listing](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The) · [Arc System Works GDC 2015 page](https://www.arcsystemworks.com/guilty-gear-xrd-art-talk-at-game-developers-conference-2015/) · [BlenderNation commenters (weak)](https://www.blendernation.com/2015/07/26/junya-c-motomura-behind-the-scenes-of-guilty-gear-xrd/) · [URPSimpleGenshinShaders](https://github.com/NoiRC256/URPSimpleGenshinShaders)
- [Retargeting 3D skeletons (Godot 4.7 docs)](https://raw.githubusercontent.com/godotengine/godot-docs/4.7/tutorials/assets_pipeline/retargeting_3d_skeletons.rst) · [Adobe Mixamo FAQ](https://helpx.adobe.com/creative-cloud/faq/mixamo-faq.html) · [Adobe community Mixamo FAQ (2022)](https://community.adobe.com/t5/mixamo-discussions/mixamo-faq-licensing-royalties-ownership-eula-and-tos/m-p/13234775) · [Quaternius UAL](https://quaternius.com/packs/universalanimationlibrary.html) · [Quaternius UAL 2](https://quaternius.itch.io/universal-animation-library-2) · [Kenney licence](https://kenney.nl/support) · [Poly Haven licence](https://polyhaven.com/license) · [Freesound FAQ](https://freesound.org/help/faq/) · [Blender Extensions: lip sync](https://extensions.blender.org/add-ons/iocgpoly-lip-sync/) · [Superhive: Lipsync Studio](https://superhivemarket.com/products/lipsync-studio--audio-driven-mouth-animation-for-blender)
- [Game Developer: FMOD free for small developers (2020-12-03)](https://www.gamedeveloper.com/audio/small-developers-and-creators-can-now-use-fmod-studio-for-free) · [Audiokinetic: free Wwise indie (2022-04-01)](https://blog.audiokinetic.com/free-wwise-for-indie-developers/) · [Game UI Database about](https://www.gameuidatabase.com/about.php) · [AlternativeTo: Game UI Database 2.0](https://alternativeto.net/news/2024/8/game-ui-database-2-0-launches-with-over-55-500-screens-and-enhanced-tools-for-ui-designers/) · [Steam AI announcement (2024-01-09)](https://store.steampowered.com/news/group/4145017/view/3862463747997849618) · [Promise Legal: AI assets and Steam disclosure (2026)](https://blog.promise.legal/ai-game-assets-copyright-steam-disclosure-2026/)

### Games studied (state, timelines, design)
- Wikipedia: [World of Warcraft](https://en.wikipedia.org/wiki/World_of_Warcraft) · [RuneScape](https://en.wikipedia.org/wiki/RuneScape) · [Old School RuneScape](https://en.wikipedia.org/wiki/Old_School_RuneScape) · [RuneScape: Dragonwilds](https://en.wikipedia.org/wiki/RuneScape:_Dragonwilds) · [Final Fantasy XIV](https://en.wikipedia.org/wiki/Final_Fantasy_XIV) · [Guild Wars 2](https://en.wikipedia.org/wiki/Guild_Wars_2) · [Elder Scrolls Online](https://en.wikipedia.org/wiki/The_Elder_Scrolls_Online) · [Albion Online](https://en.wikipedia.org/wiki/Albion_Online) · [Black Desert](https://en.wikipedia.org/wiki/Black_Desert_Online) · [Lost Ark](https://en.wikipedia.org/wiki/Lost_Ark_(video_game)) · [New World](https://en.wikipedia.org/wiki/New_World_(video_game)) · [Path of Exile](https://en.wikipedia.org/wiki/Path_of_Exile) · [Ultima Online](https://en.wikipedia.org/wiki/Ultima_Online) · [EVE Online](https://en.wikipedia.org/wiki/EVE_Online) · [SWTOR](https://en.wikipedia.org/wiki/Star_Wars:_The_Old_Republic) · [LOTRO](https://en.wikipedia.org/wiki/The_Lord_of_the_Rings_Online) · [MapleStory](https://en.wikipedia.org/wiki/MapleStory) · [Ragnarok Online](https://en.wikipedia.org/wiki/Ragnarok_Online) · [Wynncraft](https://en.wikipedia.org/wiki/Wynncraft) · [Tibia](https://en.wikipedia.org/wiki/Tibia_(video_game)) · [Ashes of Creation](https://en.wikipedia.org/wiki/Ashes_of_Creation) · [Hytale](https://en.wikipedia.org/wiki/Hytale) · [Valheim](https://en.wikipedia.org/wiki/Valheim) · [Enshrouded](https://en.wikipedia.org/wiki/Enshrouded) · [Hades II](https://en.wikipedia.org/wiki/Hades_II) · [Factorio](https://en.wikipedia.org/wiki/Factorio) · [Terraria](https://en.wikipedia.org/wiki/Terraria) · [Minecraft](https://en.wikipedia.org/wiki/Minecraft) · [Palia](https://en.wikipedia.org/wiki/Palia) · [Dreams](https://en.wikipedia.org/wiki/Dreams_(video_game)) · [Conan Exiles](https://en.wikipedia.org/wiki/Conan_Exiles) · [ARK](https://en.wikipedia.org/wiki/Ark:_Survival_Evolved) · [Vintage Story](https://en.wikipedia.org/wiki/Vintage_Story) · [Core Keeper](https://en.wikipedia.org/wiki/Core_Keeper) · [Monster Hunter Wilds](https://en.wikipedia.org/wiki/Monster_Hunter_Wilds) · [High on Life 2](https://en.wikipedia.org/wiki/High_on_Life_2) · [Wuthering Waves](https://en.wikipedia.org/wiki/Wuthering_Waves) · [Genshin Impact](https://en.wikipedia.org/wiki/Genshin_Impact) · [Solo Leveling: Arise](https://en.wikipedia.org/wiki/Solo_Leveling:_Arise) · [Roblox](https://en.wikipedia.org/wiki/Roblox) · [No Man's Sky](https://en.wikipedia.org/wiki/No_Man%27s_Sky) · [Rust](https://en.wikipedia.org/wiki/Rust_(video_game)) · [Satisfactory](https://en.wikipedia.org/wiki/Satisfactory) · [Breath of the Wild](https://en.wikipedia.org/wiki/The_Legend_of_Zelda:_Breath_of_the_Wild) · [Persona 5](https://en.wikipedia.org/wiki/Persona_5) · [Lego Fortnite](https://en.wikipedia.org/wiki/Lego_Fortnite) · [Dragon Quest Builders 2](https://en.wikipedia.org/wiki/Dragon_Quest_Builders_2) · [Deep Rock Galactic](https://en.wikipedia.org/wiki/Deep_Rock_Galactic) · [Palworld](https://en.wikipedia.org/wiki/Palworld)
- SteamCharts: [Dragonwilds](https://steamcharts.com/app/1374490) · [FFXIV](https://steamcharts.com/app/39210) · [Black Desert](https://steamcharts.com/app/582660) · [ESO](https://steamcharts.com/app/306130) · [Lost Ark](https://steamcharts.com/app/1599340) · [New World](https://steamcharts.com/app/1063730) · [PoE2](https://steamcharts.com/app/2694490)
- News and analysis: [TechSpot: WoW Forever (2026-09-14)](https://www.techspot.com/news/113832-world-warcraft-forever-launches-november-4-new-race.html) · [Shacknews: WoW Forever](https://shacknews.com/article/150712/world-of-warcraft-forever-classic-release-date-beta-sign-up) · [Windows Central: RuneScape at 25](https://www.windowscentral.com/gaming/pc-gaming/runescape-turns-25-years-old) · [Game Wisdom: OSRS growing (2025-12-16)](https://game-wisdom.com/general/old-school-runescape-growing-mmos-shrink) · [OSRS news: Dragonwilds PS5](https://oldschool.runescape.wiki/w/Update:RuneScape-_Dragonwilds_Coming_To_PlayStation_5!) · [Jagex: Dragonwilds 1.0](https://jagex.com/news/runescape-dragonwilds-leaves-early-access-with-full-launch-on-15-september-2026) · [Gematsu: FFXIV Evercold](https://www.gematsu.com/2026/04/final-fantasy-xiv-evercold-expansion-switch-2-version-and-evangelion-collaboration-announced) · [RPGSite: Evercold](https://www.rpgsite.net/news/20227-final-fantasy-xivs-next-expansion-is-evercold-launching-january-2027) · [Game Informer: Guild Wars 3](https://gameinformer.com/sgf-2026/2026/06/05/guild-wars-3-announced-for-pc-and-ps5-with-a-beta-coming-next-year) · [CoG Connected: Albion economics](https://cogconnected.com/feature/albion-online-economics/) · [MassivelyOP: Albion layoffs (2018)](https://massivelyop.com/2018/01/18/albion-online-characterizes-layoffs-as-downsizing-to-pre-release-beta-testing-levels/) · [CGMagazine: PoE2 1.0](https://www.cgmagonline.com/news/gamescom-onl-2026-path-of-exile-2-official/) · [Shacknews: CCP buyback](https://www.shacknews.com/article/148936/pearl-abyss-sells-ccp-games-eve-online) · [MeinMMO: Tibia (2021)](https://mein-mmo.de/en/german-mmorpg-is-booming-right-now-at-first-we-were-laughed-at,649395) · [MassivelyOP: MMOs lost in 2025](https://massivelyop.com/2026/01/19/working-as-intended-the-mmos-we-lost-in-2025/) · [MassivelyOP: ten lessons (opinion)](https://massivelyop.com/2024/11/27/perfect-ten-lessons-from-unsuccessful-mmorpgs-that-i-wish-designers-would-learn/) · [MeinMMO: why MMORPGs are dying (2026-07-15)](https://mein-mmo.de/en/why-are-mmorpgs-dying-the-developers-of-wow-eso-and-ultima-online-reveal-their-biggest-problem,1578050/) · [MMODude tracker (weak)](https://www.mmodude.com/upcoming/) · [Pure Xbox: Hytale launch](https://www.purexbox.com/news/2026/01/hytale-set-for-eventual-xbox-release-as-game-racks-up-millions-of-players-on-day-one) · [MeinMMO: Throne and Liberty](https://mein-mmo.de/en/throne-and-liberty-2026,1531242/) · [The Game Post: Dune Awakening (headline)](https://thegamepost.com/dune-awakening-loses-80-player-base-weeks-after-launch/) · [Supercraft: Hytale roadmap (weak)](https://supercraft.host/article/hytale-roadmap-2026/) · [Physgun: Hytale 2026 (weak)](https://physgun.com/blog/game-hosting/hytale/everything-you-need-to-know-about-hytale-in-2026/) · [Valheim 1.0 press release](https://www.mynewsdesk.com/uk/swipe-right/pressreleases/viking-survival-hit-valheim-releases-into-1-dot-0-on-september-9th-3452796) · [GamesBeat: Valheim 1.0](https://gamesbeat.com/valheim-finally-hits-1-0-after-five-years-in-early-access-interview/) · [PocketGamer.biz: Miliastra Wonderland](https://www.pocketgamer.biz/genshin-impact-to-introduce-ugc-system-miliastra-wonderland-on-october-22nd) · [IDC Games: Solo Leveling Arise Evolution](https://idcgames.com/en/solo-levelingarise/news/solo-leveling-arise-prepares-for-its-biggest-leap-yet-with-evolution,-an-anniversary-update-promising-to-redefine-the-game-2026-04-13-11-15-12829) · [foro3d: Enshrouded engine (weak)](https://foro3d.com/en/2026/march/technical-analysis-of-the-holistic-engine-from-enshrouded.html) · [Steam Page Analyzer: indie dev time](https://www.steampageanalyzer.com/blog/how-long-does-it-take-to-make-an-indie-game) · [Game Informer: making of Tunic](https://gameinformer.com/2022/05/30/tracing-threads-the-making-of-tunic) · [GamingOnLinux: Road to Vostok](https://www.gamingonlinux.com/2026/02/hardcore-single-player-survival-fps-road-to-vostok-arrives-april-7/page=1/)

### Players: motivation, love, hate, testing
- [Yee: Unmasking the Avatar (Game Developer reprint)](https://www.gamedeveloper.com/game-platforms/unmasking-the-avatar-the-demographics-of-mmo-player-motivations-in-game-preferences-and-attrition) · [Yee: Why We Quit](https://nickyee.com/daedalus/archives/print/000342.php) · [Yee: pet survey](https://nickyee.com/daedalus/archives/print/001628.php) · [Player Driven: Nick Yee interview](https://playerdriven.substack.com/p/quantic-foundrys-nick-yee-on-gamer) · [Quantic Foundry insight report page](https://quanticfoundry.com/?p=3973) · [Quantic Foundry Minecraft audience (2017)](https://quanticfoundry.com/wp-content/uploads/2017/05/Example-Audience-Report-Minecraft.pdf) · [Quantic Foundry model reference](https://quanticfoundry.com/wp-content/uploads/2019/04/Gamer-Motivation-Model-Reference.pdf) · [Game Developer: why do we really play](https://www.gamedeveloper.com/design/why-do-we-really-play-) · [arXiv 1702.08005: friends and retention](https://arxiv.org/abs/1702.08005) · [arXiv 2203.16175: Duolingo gamification misuse](https://arxiv.org/abs/2203.16175) · [ESA Essential Facts 2025](https://www.theesa.com/annual-esa-study-reveals-video-games-universal-appeal-across-generations/) · [Wikipedia: Bartle taxonomy](https://en.wikipedia.org/wiki/Bartle_taxonomy_of_player_types)
- [MeinMMO: why players quit (2019)](https://mein-mmo.de/en/we-now-know-why-you-stopped-playing-your-favorite-mmos,448706) · [MeinMMO: WoW wish-list poll](https://mein-mmo.de/en/page/1756/?term=kweis) · [MeinMMO: WoW solo poll (2021)](https://mein-mmo.de/en/67-of-you-see-wow-as-a-solo-game-only-10-prefer-groups,680066) · [MeinMMO: WoW housing (2025-12-06)](https://mein-mmo.de/en/wow-and-housing-brilliant-or-just-a-flop,1541051) · [MeinMMO: Valheim 1.0](https://mein-mmo.de/valheim-steam-relaese-1-0-kommt-gut-an/) · [MeinMMO: Palworld 1.0](https://mein-mmo.de/en/palworld-1-0-community-feedback-zum,1577332/) · [MeinMMO: Palia launch](https://mein-mmo.de/en/cute-mmo-starts-anew-on-steam-receives-mediocre-reviews-fires-every-3rd-employee,1112145/) · [MeinMMO: Enshrouded launch](https://mein-mmo.de/en/everyone-is-talking-about-palworld-but-a-new-survival-game-from-germany-already-has-112000-players-on-steam,1083830/) · [MeinMMO: FFXIV Steam trend](https://mein-mmo.de/final-fantasy-14-steam-positiver-trend-dank-patch-7-2/) · [MassivelyOP: FFXIV housing (2026-07-28)](https://massivelyop.com/?p=603571) · [MassivelyOP: Dragonwilds EA (2025-04-21)](https://massivelyop.com/?p=541005) · [MassivelyOP: Dragonwilds 1.0](https://massivelyop.com/2026/09/15/survival-rpg-runescape-dragonwilds-leaves-early-access-and-launches-on-pc-and-console/) · [MassivelyOP: Dragonwilds not the end](https://massivelyop.com/2026/08/03/runescape-dragonwilds-confirms-launch-date-september-15th-is-not-the-end-of-dragonwilds/) · [MassivelyOP: transmog in Classic](https://massivelyop.com/2026/09/03/casually-classic-does-cosmetic-transmog-belong-in-wow-classic/) · [Pure Xbox: Dragonwilds reviews](https://www.purexbox.com/news/2025/04/runescape-dragonwilds-launches-to-mostly-positive-reviews-xbox-release-still-expected) · [InGameNews: Valheim 1.0 roundup](https://ingamenews.com/xbox/valheim-1-0-review-roundup-critical-reception-and-player-experience/) · [Insider Gaming: Hytale skipping Steam](https://insider-gaming.com/hytale-skipping-steam-initially-to-avoid-negative-reviews-console-launch-planned/) · [Nerdschalk: Hytale player claim](https://nerdschalk.com/hytale-player-count-reported-at-2-8-million-and-counting/) · [Jagex: Sailing behind the scenes #4](https://osrs.runescape.com/sailing/news/behind-the-scenes-volume-4) · [Yahoo Tech: OSRS bots (2025)](https://tech.yahoo.com/gaming/articles/report-mmos-bot-problem-players-152759827.html) · [Notebookcheck: OSRS bans (weak, dates inconsistent)](https://www.notebookcheck.org/Old-School-RuneScape-por-fin-vuelve-a-ser-justo-ya-que-Jagex-prohibe-6-2-millones-de-bots.1313143.0.html) · [GenshinBuilds: Wuthering Waves sentiment (weak)](https://genshin-builds.com/en/wuthering-waves/blog/growing-discontent-is-wuthering-waves-facing-a-crisis-of-sentiment) · [Acta Ludologica: gacha player activism](https://actaludologica.com/cruel-optimism-and-precarious-intimacies-player-activism-fan-service-and-the-character-economy-in-chinese-gacha-games/) · [Tampere thesis: Genshin reviews](https://trepo.tuni.fi/handle/10024/237570) · [VaporLens: High on Life](https://vaporlens.app/app/1583230/high_on_life) · [Blizzard forums: travel speed](https://us.forums.blizzard.com/en/wow/t/travel-in-wow-too-fast-too-slow/1289696) · [Game Developer: solo content (2010)](https://gamedeveloper.com/design/alone-together-solo-content-in-a-multiplayer-environment) · [Outlook Respawn: cozy keyword trend](https://respawn.outlookindia.com/amp/story/gaming/gaming-news/steam-vibe-shift-why-cozy-is-the-most-dominant-keyword-of-2026) · [Outlook Respawn: players and GenAI](https://respawn.outlookindia.com/gaming/gaming-news/do-gamers-care-about-genai-new-data-reveals-a-silent-majority) · [Game Developer: GDC 2025 State of the Industry](https://www.gamedeveloper.com/business/gdc-2025-state-of-the-game-industry-devs-weigh-in-on-layoffs-ai-and-more) · [GamingBolt: Starfield planets (2026-08-10)](https://gamingbolt.com/veteran-bethesda-developer-says-he-would-have-done-starfields-planets-differently) · [Schell Games: playtest questions](https://sglabs.schellgames.com/post/160052690343/the-definitive-guide-to-playtest-questions) · [PlaytestCloud: co-op survey questions](https://help.playtestcloud.com/en/articles/6292088-survey-questions-for-playtesting-your-pve-multiplayer-gameplay) · [Wayline: first 10 playtesters (weak)](https://www.wayline.io/blog/first-10-playtesters-core-loop-rescue)
- Glossary cross-checks: [Wikipedia: Glossary of video game terms](https://en.wikipedia.org/wiki/Glossary_of_video_game_terms) · [Wikipedia: MMORPG](https://en.wikipedia.org/wiki/Massively_multiplayer_online_role-playing_game) · [Almar's Guides: MMORPG lingo](https://www.almarsguides.com/EQ/GettingStarted/MMORPGLingo.cfm) · [Ten Ton Hammer: game terms](https://www.tentonhammer.com/guides/game-terms) · [OSRS Wiki: Glossary](https://oldschool.runescape.wiki/w/Glossary)
