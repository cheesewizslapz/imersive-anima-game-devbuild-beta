# Immersive Anima — final design draft and Claude continuation

Saved 18 October 2026, America/Regina. This is the current review draft and production handoff, not a claim that the game or art is finished. Read this before older scope/hold statements.

## Latest direct instruction from Tyler

Tyler approved the proposed next milestone: build one convincing playable woodland homestead and forest stretch to prove the visual quality before expanding. He wants a very high quality bar for characters, creatures and the world, understands it takes time, and permits reuse of his Studio Library/catalogue. Rework assets into our own alien, larger-than-life world: change materials, proportions, silhouettes, combinations and detail where useful, or make original assets when that gives the better result. An existing piece can remain recognizable or unchanged if it truly fits and looks good; do not impose a pointless remake rule.

He reports roughly 500 credits remaining and expects Claude access tomorrow, 19 October. That is user-reported availability, not independently checked account data. Save progress now and keep the handoff current instead of waiting for a usage failure. No credits were purchased, reset or settings changed. Do not promise a fixed cost or continue invisibly after a session ends.

**Current authorized next scope: a representative homestead/forest visual pilot.** This supersedes the older blanket hold for this bounded milestone. It does not authorize automatically producing the entire campaign or commissioning a swarm of makers. This handoff itself does not send a message to another chat or launch production. Coordinate actual assignments with the existing owners before writing shared files.

## What exists and what was verified

- Saved full-game design baseline: `2026-10-18-consolidated-v1`.
- Installed terrain survey: `terrain-fit-installed-2026-10-18-v1`.
- 7 classes, 7 peoples, 17 general skills; progression through level 100.
- 1,145 item records, 968 recipes, 130 raw-material source contracts, 170 skill-band contracts and 1,700 general-skill level rows.
- 168 class techniques, 196 class-tree nodes and 700 class-level rows. Abilities include attacks, support, buffs, debuffs, aura choices, movement and utility; their execution and stacking contracts are saved.
- 20 main quests with 120 stages, 93 side quests, 16 dungeons with 64 rooms, optional hunts, regional activities and events. Those are authored data, not finished content in the engine.
- Existing game and HUD are present. Preserve the HUD design and 12+12 slots, populate and connect it rather than redesigning it.
- Existing assets and catalogue entries are present. It is inaccurate to assume there are no assets at all. Their suitability and finishing status vary. Tyler likes the current dragon and demon, but this handoff has not freshly inspected their current files or approved their technical completion.
- Design checks last passed: 4,999 consolidation checks and 9,723 structural checks. Terrain survey checks passed: 5,561. Terrain viewer checks passed: 23 with no browser script errors. These are different evidence categories; none is a gameplay release test.

The design is sufficient to begin the first playable. Do not reopen every settled choice or promise that the complete 1–100 game has finished dialogue performance, map construction and acceptance. Treat later detail as production work against the baseline and review genuine conflicts explicitly.

## Read order — avoid rereading the entire archive before acting

1. This chapter and `00-START-HERE.md` for current authority.
2. `57-Consolidated-World-and-Production-Design.md` for the consolidated scope and changes.
3. `58-Installed-Terrain-Fitting.md` and `data/terrain_fit.json` for current placements.
4. `48-Build-Orchestration-and-Asset-Management.md` for ownership, asset delivery and review workflow; the new visual pilot comes before broad asset batches.
5. `55-First-Playable-Design-Completion.md` and `56-First-Playable-Ready-to-Build.md` when integrating the wider opening. Earlier chapter 44 retains detailed story/build contracts.
6. `40-Existing-HUD-Data-Bindings.md`, the original release contract and the applicable original 24 plus 18 closure cases when working on gameplay.
7. `World-Visual-Atlas.html`, `Terrain-Fit-Review.html`, `Design-Review.html`, `Crafting-World-Plan.html` and `Skill-Book.html` for browsable details. The atlas exposes author secrets intentionally; player discovery must remain gated.

Use individual data catalogs for the system you are implementing. All numbered chapters and canonical data are included in the accompanying frozen draft package; it is unnecessary to load every large HTML file into model context.

## Source locations

| Purpose | Local source |
| --- | --- |
| Current design | `C:\LocalStudio\Docs\review\full-game-design` |
| Existing Godot game | `C:\LocalStudio\GameEngine\immersive-anima-v4.3` |
| Studio Library | `C:\LocalStudio\Catalogue` |
| Catalogue database | `C:\LocalStudio\Catalogue\data\catalogue.db` |
| Catalogue UI | `http://127.0.0.1:8765` when its existing helper is running |
| Source assets | `C:\LocalStudio\Assets` |
| Existing creature source parent | `C:\LocalStudio\Assets\original\reference_builds\2026-10-17` |
| Player saves to preserve | `C:\LocalStudio\GameSaves` and the game's current save configuration |
| Local design viewer | `http://127.0.0.1:8787/World-Visual-Atlas.html` when the existing preview helper is running |

The Studio Library README was inspected; its SQLite database contains 16,732 catalogued item rows at snapshot time. This is an inventory count, not a count of approved game-ready models. Entries contain source paths, packs, tags, material maps, licence and shipping metadata. Preserve catalogue edits, stars and notes. A read-only JSON inventory snapshot accompanies this handoff; actual asset binaries and the live database remain in their original locations.

The creature production owner was the local chat **Review Immersive Anima progress**, thread `01a14239-75f4-7710-bc13-6beb42ed6259`. Check its current work before touching those assets. This handoff does not assume that yesterday's defects or statuses still apply. The demon must use Warrior Orange's actual `arm_warrior_skullmask` mesh; invented replacement horns were rejected. Check the body with clothing and hair hidden, through full rotation and deformation, rather than accepting a front-only render.

## Immediate visual pilot — concrete deliverable

Build a small complete scene covering the family homestead, its threshold/gate and a stretch of the approved covered forest trail. Use the fitted home/trail anchors and nearby ground as the spatial reference; preserve the established 8km layout. A separate staging scene or integration copy should keep existing game work and saves safe.

The player should be able to stand at the family home, walk outside, look around and travel through a short convincing forest stretch. Include the representative character at gameplay camera distance. This is an art and integration proof, not the full camp/clash/Bartle/town adventure and not a miniature substitute for the whole campaign.

Required representative content:

- One finished homestead exterior and a small useful domestic interior/threshold sample; stable metre scale, doors, foundation and clear walking space.
- Several compatible original-looking native canopy/understory plant families, hanging foliage/vines, bark/ground/rock surfaces and natural terrain transitions. Arrange around terrain and roots, never as a visible scatter grid.
- Household/work props that make the family home feel occupied: pack, keepsake area, food/storage, work surface and personal belongings drawn from existing story staging.
- One representative character with coherent skin/clothing materials, readable silhouette and walking/idle motion. Do not substitute a showcase render for this check.
- Cohesive daylight/shadows and a restrained night/lighting sample where practical; wind/plant response, one appropriate environmental effect and a short ambient sound bed.
- Collision, camera clearance, basic movement and measured performance in actual Godot gameplay. Keep a clearly identified build/scene and matching screenshots or short captures.

Resolve the reusable environment method here before producing hundreds of pieces. One creature can be inspected in an isolated test if its current maker delivers it, but do not force the late dragon boss into the peaceful opening or expose the World Tree early to show off assets.

## Visual target and catalogue adaptation

The approved forest is cinematic 3D with convincing material depth, lush green/violet alien life, fuller high canopy and hanging vegetation, light openings and a clear path. The painted swamp/book-illustration look was explicitly rejected. Avatar-like discovery and enormous scale are experiential references. Tyler's Aion 2 mount screenshots establish the desired level of surface, form and presentation quality; WoW is an example of a cohesive living world. These references do not require changing engine or reproducing their assets.

Use this decision order for each needed asset:

1. Search the existing catalogue and current original work first. Review the actual source, scale, silhouette, material dependencies, rig if applicable and recorded usage terms. Do not assume a thumbnail proves quality or that every entry can ship.
2. Reuse an asset intact when its appearance and purpose fit the scene. A supporting pot, concealed structural element, sound or reusable texture may need little change.
3. Adapt when the foundation is good: alter geometry/proportions, bark/leaf forms, branching, scale variation, materials, roughness, colour relationships and assembly to fit our own ecology and architecture. A hue change alone is insufficient when the shape still reads as an ordinary Earth species or a mismatched asset pack.
4. Create original hero pieces and native species where the silhouette defines the world, the source cannot deform/look right, or adaptation would cost more than making it properly.
5. Use one shared material/lighting language and consistent texel density at the target camera distance. Keep high-frequency detail subordinate to readable forms. Set measured texture, geometry, LOD and shadow budgets after testing the representative scene on the actual hardware.

Preserve originals; adaptations get their own sources and stable IDs. Record origin, original source path, actual changes, material/rig dependencies and licensing/credit metadata in the existing asset register. Use `Assets\ASSET_LICENSES.csv` and the catalogue's records. Do not overwrite third-party originals to make a variant.

## Quality gate — before mass production

- The homestead and forest look like one authored world, with the approved canopy/scale and clear traversal. There is no obvious mismatch between realistic ground, flat plastic props and unrelated stylized foliage.
- The scene works in gameplay and in motion. Inspect near, medium and normal gameplay distance; compare the same camera/light setup when judging revisions.
- No conspicuous texture seams, broken normals, repeated terrain tiling, floating roots, submerged doors, severe alpha sorting, cloth/body gaps, deformation spikes or accidental clipping.
- Furniture and doorways fit characters; paths and camera are not blocked by decorative detail. The World Tree reveal remains concealed.
- Materials keep detail under actual scene lighting without glare hiding the forms. VFX do not bury characters or warnings.
- Report actual frame time/FPS, hardware, renderer/settings, resolution and scene workload. Investigate the bottleneck before imposing arbitrary budgets. No unmeasured performance guarantee.
- Delivery includes editable source, engine export/wrapper, textures/materials, animation/effects/audio used, dependencies, version/hash, matching gameplay evidence and the known issue list.
- Tyler reviews the visible result. The maker's own render is not the only acceptance evidence. Expand only once this representative quality is accepted.

## Workflow and efficient continuation

One build lead owns integration. The asset manager maintains the existing `production_asset_register` and `production_build_jobs`; do not replace them with a competing tracking system. Reviewers inspect deliveries and give one prioritized correction list. Makers own separate source folders; another agent must not modify their active work. The same person/chat can fill several roles for a small pilot.

Start with one integration lane and a small bounded asset batch. Check GPU/RAM contention before concurrent rendering/generation. Do not launch agents merely to look busy. Existing creature commissions keep their owner and sources. Mass asset production starts after the pilot proves the pipeline and the manager has precise briefs and dependencies.

The practical order is catalogue shortlist → reference/asset suitability check → one pilot scene → independent gameplay review → Tyler's visual review → reusable asset-family batches → complete home-to-inn integration → exported playable acceptance → player feedback. Preserve the full campaign roadmap throughout.

Use saved data and deterministic scripts rather than repeatedly regenerating catalogs or rereading the whole transcript. Ask Tyler only for a real design conflict, meaningful art choice or required approval. Give short concrete updates; do not reopen approved beats, assume silence is approval, or claim work happened during idle time.

## Terrain authority and honest remaining work

The survey read 64 installed Terrain3D regions and 168 installed water meshes. It covers 1,098 records, 70 regional/city/district envelopes and 109 connections. All seven opening sites have dry fitted footprints; six opening corridors and three opening grave returns have grade-limited terrain paths. The inn, town wagon arrival and lake-city elevations were corrected. Twenty redundant unsuitable resource patches use same-material/same-skill fitted replacements without duplicated yield.

Read `data/terrain_fit.json` after base catalogs. `surface_fit` is a ground anchor; use `proposed_finished_floor_y` for the level floor and indoor staging. `engineered_floor_fit` needs the specified terrace, deck or sealed chamber. `layered_structure`/`preserved_landmark` is not a verified walkable floor. The installed heights already use game Y: **do not subtract 60m again**. The old height preview is sea-level based and differs.

Thirty-seven world connections have terrain corridors. Fifty-five require constructed crossings or vertical connections; seventeen are layered interior/stilt/tree circulation. Their contracts are saved, but those structures and the resulting navigation are not built or tested by the survey. Roof cover reservations do not prove a mountain interior exists. No terrain, installed island/tree geometry, creature source or original acceptance result was overwritten by fitting.

## Settled design to preserve

- Family woodland homestead: parents, brother and sister; curiosity about the world and its peoples drives departure. Personal garage is separate.
- Opening proceeds home → covered woods → camp/clash → Bartle and road trouble → welcoming town → uneasy inn night. Animal road and market incidents are distinct. Quarry/hunts are optional; waystation rescue flows through after the crew is found.
- Target selection is WoW-style click/Tab through the existing HUD. Combat should reward class knowledge, timing, preparation, buffs/auras, crafting and equipment while allowing recovery and progress.
- Physical gravesite respawn, retained gear, 25% health, active buffs/auras clear, already-running cooldowns keep counting. Safe return without bought mounts, flight or professions; long cooldowns are helpful rather than mandatory boss keys.
- Ground riding at 20, fast at 45, flight at 65. First ground and flying mounts require both quest completion and a substantial payment. Flight training belongs to the elven inhabited islands, using a loaned mount before purchase. Asgard stays later.
- Asgard: broad city of gods with controlled shine and grandeur; approved north/river/second-ridge extent. Dragonites: Anima-transformed elves, safe mountain ridges and interiors, hostile chaos dragon valley, not its biological offspring. Valyrian/Dragonstone direction retained.
- Dwarven kingdom: occupied mountain halls, monumental gates/statues, Rings of Power/Hobbit references. Orc homeland: formidable volcanic plateau fortifications and huge gates, LOTR reference; avoid treating every individual as an enemy.
- Elven city: grounded older city, World Tree root/branch habitation and lifts; protected installed tree and delayed reveal. Fish-folk: stilt towns above hidden extensive underwater cities in the approved southern and northern lakes.
- Original world-native names for plants, materials and creatures, with readable functional labels. Do not reintroduce Earth willow/ore names by importing a catalogue title into the game's lore.
- No mandatory profession/party/housing/flight to follow the main story, repair-bill treadmill, destructive crafting RNG, paid power or forced daily/weekly chore loop.

## Short prompt to give Claude

> Continue Immersive Anima from the attached frozen design handoff. Read `59-Claude-Continuation-and-Visual-Pilot.md` first. Preserve the approved design and use the installed terrain overrides. Our next authorized milestone is one very high quality playable woodland homestead and forest stretch. Audit and adapt the existing Studio Library assets where they fit, create original pieces where needed, and achieve our own alien, larger-than-life look. Coordinate existing creature ownership. Prove the scene in actual Godot gameplay before mass production or the wider adventure. Keep source files and saves safe; report actual delivered files, visual/runtime evidence and unresolved issues. Do not restart the design discussion or claim the full game is finished.


Profession tool slots and conflict-free gathering input are specified in [chapter 60](60-Gathering-Tool-Belt-and-Input-Ownership.md). This supersedes the isolated pilot's temporary 1/2 tool shortcuts; preserve the main combat HUD and player bindings.
