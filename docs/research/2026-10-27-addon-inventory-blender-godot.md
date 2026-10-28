# Add-on and plugin inventory: Blender 5.2.2 and Godot 4.7.2

Date: 2026-10-27. Research only. Nothing was downloaded, installed or bought.

How this was checked:
- Every entry below was opened on its official page: extensions.blender.org, Superhive, the Godot Asset Library, the Godot Asset Store, or the project's GitHub page.
- For GitHub projects, the star counts, last push dates and latest release tags come from GitHub's public repository data for that same repo, read on 2026-10-27.
- "Last push" is the newest commit to the repo. It is not always a release.
- Blender Extensions pages show relative dates (for example "3 mo"), so dates are approximate.
- Everything on extensions.blender.org is a free download unless the page says otherwise. The pages state GPL licences.
- Nothing here has been tested in our engine. Every "works with 5.2 / 4.7" line is what the page claims, not a test result.

Already installed (from TOOLS.md): Terrain3D 1.0.2 and ProtonScatter in Godot. Terrain3D's newest release is still v1.0.2-stable (2026-05-19, last push 2026-10-24, 4.4k stars), so we are current. ProtonScatter's newest GitHub release tag is 4.0 (2023-10-23), but the repo was pushed 2026-09-27. The GitHub repo is a mirror of the Codeberg main repo.

---

## Top 15 to get first (free), ranked for our game

1. **Phantom Camera (Godot)**: MIT, v0.11.0.4 released 2026-10-27, 3.6k stars, Godot 4.4+. Its Third Person follow mode uses a SpringArm3D with collision. That gives us a WoW-style orbit camera with priority blends between cameras for cutscenes, the homestead and combat, without writing them ourselves. https://github.com/ramokz/phantom-camera
2. **Dialogue Manager 4 (Godot)**: MIT, v4.1.0 (2026-09-04), 3.9k stars, "for Godot 4.6+". It is also the top featured asset on the Godot Asset Store. You write branching dialogue as script-like text, which suits AI-assisted quest writing and the quest-and-narrative skill. Pick this over Dialogic, which is still "2.0-alpha-20". https://github.com/nathanhoad/godot_dialogue_manager
3. **Texel Density Checker (Blender)**: v2026.1.1, Blender 4.2+, 109k downloads, 5.0 from 50 reviews. It fixes the "no pixels-per-metre rule" gap named in our Blender research. https://extensions.blender.org/add-ons/texel-density-checker/
4. **UniV (Blender)**: v4.0.0, 4.2+, 110k downloads, 5.0 from 77 reviews. Stitch, relax, stack and texel-aware unwrap make the free route to clean UVs for props, tools and buildings. https://extensions.blender.org/add-ons/univ/
5. **EasyMesh Batch Exporter (Blender)**: v1.6.2 (2026-06-28), 4.2+, 23.5k downloads, 5.0 from 12 reviews. Exports glTF/GLB in batches with a built-in Godot snake_case naming preset, and makes up to 4 LODs per object. One button exports a whole prop set. https://extensions.blender.org/add-ons/easymesh-batch-exporter/
6. **Rigodotify (Blender)**: MIT, 213 stars, last push 2026-09-25, no releases. Blender version is not stated. In one click it turns Rigify into a clean game skeleton for Godot. It is our planned rig route and still needs a test on 5.2. https://github.com/catprisbrey/Rigodotify
7. **Retarget (Blender)**: v5.2.0, "compatible only with Blender 5 and higher", 30.8k downloads, 5.0 from 14 reviews, updated about 2 months ago. A fork of Expy Kit with presets for Mixamo, Unreal, VRoid and others. It replaces the Expy Kit link that 404'd in our animation research, so free animation packs can be retargeted onto our skeleton. https://extensions.blender.org/add-ons/retarget/
8. **LimboAI (Godot)**: MIT, v1.8.1 (2026-08-20), 3.1k stars, last push 2026-10-26. The 1.8.x GDExtension states "Godot 4.6 or higher". It combines behaviour trees and state machines with a visual debugger, for creature AI, the farm Velluun and NPC routines. https://github.com/limbonaut/limboai
9. **GUT (Godot)**: MIT (per README), 2.8k stars. The README lists v9.7.1 for Godot 4.7.x. GitHub's newest release object is still 9.6.1 (2026-07-09), so get 9.7.1 from the branch or tag the README names. It covers headless unit tests for the godot-test skill. Alternative: gdUnit4 v6.2.2 (2026-10-07), which states 4.5 to 4.7.1 support. https://github.com/bitwes/Gut
10. **Debug Menu (Godot)**: MIT, 673 stars, "Godot 4.x". Press F3 for an in-game FPS, frametime and CPU/GPU graph, which gives us a quick RTX 4060 budget check on every playtest. Last push 2025-11-19. https://github.com/godot-extended-libraries/godot-debug-menu
11. **Sky3D (Godot)**: v2.1.0 (2026-05-19), 926 stars, Godot 4.3+, made by the Terrain3D team. It runs the day/night cycle with sun, moon, stars, fog, clouds and game time. The page lists no separate weather system. GitHub cannot read its licence file; the README says MIT. https://github.com/TokisanGames/Sky3D
12. **GLoot (Godot)**: MIT, v3.0.2 (2026-07-05), 989 stars, Godot 4.4+. Inventory with grid, weight and stack limits, item prototypes in JSON, UI controls and save-to-dictionary, for gathering bags and the homestead chest. https://github.com/peter-kish/gloot
13. **Ucupaint (Blender)**: v3.0.0 (updated 4 days ago), 4.2+, 310k downloads, 5.0 from 148 reviews. Layer-based texture painting inside Blender, the free route for hand-painted anime textures without Substance. https://extensions.blender.org/add-ons/ucupaint/
14. **Hair Bone Generator + Wiggle 2 (Blender)**:
    - Hair Bone Generator: v1.2.0 (2026-09-22), 4.5+, 5.0 from 5 reviews. Builds bone chains along hair strands or cards.
    - Wiggle 2: v2.4.0, 4.2+, "fixed for Blender 5.0 and 5.1", 28.8k downloads. Bone jiggle physics with Smart Bake.
    - Use them for the Velluun fleece clumps, character hair and tails, then drive them in Godot with the built-in SpringBoneSimulator3D (confirmed in the Godot 4.7 latest docs).
    - https://extensions.blender.org/add-ons/hair-bone-generator/ and https://extensions.blender.org/add-ons/wiggle-2/
15. **Place Helper (Blender)**: v2.0.0, 4.2+, 49.9k downloads, 5.0 from 107 reviews. Drop-to-surface, brush scatter and gravity drop help dress blockout kits and props in Blender before export. https://extensions.blender.org/add-ons/placehelper/

Close runners-up: Godot Road Generator (forest paths that flatten Terrain3D), Script-IDE, Godot State Charts, Maaack's Game Template, Mio3 UV, PolyQuilt, LoopTools and Bool Tool.

---

## Blender 5.2.2: by category

### Modeling and hard-surface helpers
- LoopTools: v4.7.7, 4.2+, GPL-2.0+. The most downloaded extension (2.29M, 5.0 from 150 reviews). No changelog since publication on 2024-05-14. Circle, relax and bridge for organic props such as logs and rocks. https://extensions.blender.org/add-ons/looptools/
- Bool Tool: v2.1.0, 4.5+, release notes say "adapted to Blender 5.2 LTS". 1.23M downloads, 5.0 from 65 reviews. Fast boolean cutting for buildings, tools and weapons. https://extensions.blender.org/add-ons/bool-tool/
- Extra Mesh Objects: v0.4.1 (2026-04-01), 4.2+, 1.24M downloads. More primitives (gears, gems, grids) for blockout. https://extensions.blender.org/add-ons/extra-mesh-objects/
- F2: v1.8.5, 4.2+, 426k downloads, 5.0 from 37 reviews. A smarter F key for fast face fills during retopology. Limited support, last update about a year ago. https://extensions.blender.org/add-ons/f2/
- Edit Mesh Tools: v0.3.6, 4.2+, 255k downloads. Extra edit-mode tools. No changelog since 2024. https://extensions.blender.org/add-ons/edit-mesh-tools/
- BagaPie: v11.0.12 (2026-09-06), 5.0+, 109k downloads, 5.0 from 31 reviews. 50+ tools: ivy, scatter, walls, fences, stairs, arrays. Also listed under scattering and kits. https://extensions.blender.org/add-ons/bagapie/

### UV unwrapping and packing
- UniV: see Top 15.
- Mio3 UV: v2.2.0 (2026-07-09), "supports Blender 5 and later", notes added 5.2 support. 311k downloads, 5.0 from 131 reviews. UV tools aimed at character models (straighten, align, select). https://extensions.blender.org/add-ons/mio3-uv/
- Texel Density Checker: see Top 15.
- Paid alternatives (Zen UV, UVPackmaster) are in the paid section.

### Baking
- The Better Baker – PBR Baker: v5.1.1, 5.1+, 2.2k downloads, 4.0 from 3 reviews. Bakes all of an object's materials into one PBR set, procedurals included. Few users, so test it first. https://extensions.blender.org/add-ons/thebetterbaker/
- OpenVAT: v1.1.2, 4.2+, notes mention "Blender 5.x compatibility fixes". 17.2k downloads, 5.0 from 12 reviews. Bakes vertex animation textures and has Godot starter content in its GitHub. Useful for cheap crowd or ambient animation such as swaying flags, fish or butterflies. https://extensions.blender.org/add-ons/openvat/

### Game export (glTF, batch, Godot)
- EasyMesh Batch Exporter: see Top 15.
- ACT: Game Asset Creation Toolset: v2025.2.1 (2025-12-17), 4.2+, 41.9k downloads, 5.0 from 30 reviews. Batch FBX/glTF export, origin tools, renaming and UV helpers. No update in about 10 months. https://extensions.blender.org/add-ons/act-game-asset-creation-toolset/
- Goblend: Export to Godot: v2.1.1, 4.5.7+, 3.6k downloads, no reviews. One-click scene export to Godot with material baking, collision shapes and basic shader conversion. No Godot version is stated and the dates on the page conflict. Try it later, not as our main route. https://extensions.blender.org/add-ons/goblend/
- Super Duper Batch Exporter (25k downloads, 16 reviews) and PROTO Game Asset Tools (23k downloads, 11 reviews) appeared in search; their pages were not opened.

### Rigging and skinning
- Rigify: built into Blender 5.2 (sourced in our animation research).
- Rigodotify: see Top 15.
- Hair Bone Generator: see Top 15.
- Robust Weight Transfer: in our animation research. Blender version not stated, still unverified.

### Animation helpers and retargeting
- Retarget (KBS-DEV): see Top 15.
- Wiggle 2: RTX Edition: see Top 15. The page dates conflict (published 2026-04-24, notes dated 2026-09-28).
- Rokoko Studio Live: LGPL-3.0 per the repo (its README badge says MIT), 511 stars, "Blender 2.80 or higher". Live mocap streaming plus retargeting. The page does not say whether retargeting needs an account or payment, so prefer Retarget. https://github.com/Rokoko/rokoko-studio-live-blender

### Trees, foliage and nature
- Modular Tree (MTree): v5.6.0, the Compatibility field says 4.5+ (the README says 4.3+). 31.7k downloads, 5.0 from 12 reviews. Node-based trees with leaves. Its export preset targets Unreal (Pivot Painter), so we need our own Godot wind shader. https://extensions.blender.org/add-ons/modular-tree/
- Tree Wind Paint: v0.3.4 (2026-10-18), 4.5+, only 175 downloads. Paints wind vertex colours. Very new; we would need to match its formula in a Godot shader. https://extensions.blender.org/add-ons/tree-wind-paint/
- Sapling Tree Gen: see Skip.

### Terrain and rocks
- Terrain is done in Godot with Terrain3D, so no Blender terrain add-on is needed.
- No good rock-generator extension was found: the search for "rock" returned none. Use sculpting and scans instead (Poly Haven assets are CC0).
- A.N.T. Landscape: see Skip.

### Scattering
- Place Helper: see Top 15.
- BagaPie: see Modeling.
- In-game scattering stays in Godot with ProtonScatter (installed).

### Materials and texture libraries
- Ucupaint: see Top 15.
- Blendkit (formerly BlenderKit): v3.21.3.261002, "minimum Blender 3.0, works best with the latest LTS". Free download, with a Free Plan and a Full Plan, but the page states no plan prices and no asset licence. Check each asset's licence with the asset-licence skill before use. https://www.blendkit.com/get-blenderkit/
- Poly Haven Lite asset library: v1.0.0, CC0, but it requires **Blender 5.3 and newer**, so it will not install on our 5.2.2. Download Poly Haven assets from the website instead. https://extensions.blender.org/asset-libraries/poly-haven/

### Asset management
- Built-in Asset Browser plus Quick Catalogs (15k downloads) and Quick Asset Manager (10k downloads) showed up in search. Their pages were not opened, so they are unverified.
- MCP for Blender (already connected in this studio): MIT, 32.5k stars, Blender 3.0+.
  - Its page warns that execute_blender_code "is potentially dangerous" and that the socket has no authentication.
  - Keep it on localhost. BLENDER_MCP_SAFE_MODE=1 adds checks on risky scripts.
  - https://github.com/ahujasid/blender-mcp

### LOD and decimation
- LODGen: v0.0.5 (2025-08-12), 4.5+, 6.2k downloads, no reviews. Progressive Decimate LODs. https://extensions.blender.org/add-ons/lod-gen/
- EasyMesh Batch Exporter also makes up to 4 LODs on export.
- Godot also auto-generates LODs on import (sourced in our Blender research).

### Retopology
- PolyQuilt Retopology Tool (fork): v1.46.8 (2026-08-22), 4.5+, 175k downloads, 5.0 from 95 reviews. Fast manual retopology. The page says it works best on the OpenGL backend; Vulkan is not officially supported. https://extensions.blender.org/add-ons/polyquilt-fork/
- QRemeshify: GPL-3.0, 1.3k stars, "Blender 4.2 and above", Windows the only tested OS.
  - Automatic quad remesh (QuadWild).
  - **Last push 2024-10-08 and no releases**, so it is likely to need a fix on 5.2. Test it before relying on it.
  - https://github.com/ksami/QRemeshify

### Sculpting helpers
- Nothing strong was verified. The built-in 5.2 sculpt tools and brushes are the plan.
- Sculpt Mask FaceSets Tools (7k downloads) appeared in search; its page was not opened.

### Stylized / NPR shading
- Our toon look is made in Godot shaders, so Blender NPR add-ons matter little.
- Shading + (v1.1.4, 4.2+, 25k downloads) is only a viewport pie menu with toon matcaps. It is handy for previewing silhouettes. https://extensions.blender.org/add-ons/shadingplus/
- VRM format: see Skip. Its MToon setup is anime-specific, but its 5.x support is unclear.

### Hair and fur (Velluun fleece)
- Hair Bone Generator and Wiggle 2: see Top 15.
- Built-in hair curves with Geometry Nodes can model the fleece. The game version will be clumped mesh cards or a shell shader in Godot (INFERRED).
- The other hair results (Hair Net 2k, Zeeks Hair 1k) are small and were not opened.

### Procedural buildings and modular kits
- Building Tools (ranjian0): MIT, v1.0.13 (2025-05-16), 1.5k stars, last push 2026-09-24.
  - Floorplans, walls, doors, windows, roofs, stairs and balconies.
  - The README says "Blender 4.0 Compatible". **No 5.x support is stated.**
  - https://github.com/ranjian0/building_tools
- BagaPie: see Modeling (walls, fences, stairs).
- Archimesh (329k downloads, on the top-downloads list): its page was not opened.

---

## Godot 4.7.2: by category

### Terrain (beyond Terrain3D)
- Terrain3D: installed and current (v1.0.2-stable).
- TerraBrush: MIT, 1.3k stars, "GDExtension ... for Godot engine 4.5+", C# no longer required. Sculpting, painting, foliage, water and snow. It is an alternative only; do not run two terrain systems. https://github.com/spimort/TerraBrush
- Godot Road Generator: MIT, 1.2k stars, Godot 4.4+, last push 2026-10-25.
  - Roads and paths from RoadPoints, with intersections.
  - Can "flatten terrain to meet the level of your roads" and states Terrain3D integration.
  - Its README says it is "not feature complete yet".
  - Good for the forest track and the village road.
  - https://github.com/TheDuckCow/godot-road-generator

### Foliage, grass and scatter
- ProtonScatter: installed.
- Spatial Gardener: MIT, 1.3k stars, Godot 4.2+.
  - Paints plants on any 3D surface.
  - The README calls it a single-player tool for finite, medium-sized scenes.
  - **Last push 2025-03-05**, so it is slowing down.
  - https://github.com/dreadpon/godot_spatial_gardener
- SimpleGrassTextured: MIT, 583 stars, "Godot 4" (no minor version stated), last push 2026-09-17.
  - Grass painting with interactive bending around the player.
  - Note: it needs a StaticBody3D to draw on. Check how that fits with Terrain3D's collision before using it.
  - https://github.com/IcterusGames/SimpleGrassTextured

### Water, sky, weather and day/night
- Sky3D: see Top 15.
- Boujie Water Shader: MIT. The Asset Library lists Godot 4.1 (2023-09-22); the repo was pushed 2026-04-16, 188 stars. Ocean and lake surface shader. Test it on 4.7. https://godotengine.org/asset-library/asset/2070
- Transparent water with SSR and refraction (marcelb): MIT, Godot 4.4 listing (2025-04-01). Small-pond option. https://godotengine.org/asset-library/asset/2152
- Weather System (matias.lavik): MIT, Godot 4.2 listing (2024-02-15). Old; its page was not opened, so it is unverified.
- godotshaders.com: a community library where each shader is CC0, MIT or GPL-3.0, chosen by its author. Use only CC0 or MIT shaders, so no GPL code gets into the game. Log each one in ASSET-LICENCES.md. https://godotshaders.com/license/

### Camera (third-person / WoW style)
- Phantom Camera: see Top 15.
- Godot's official Third Person Shooter Demo: MIT, Godot 4.5 listing (2025-10-14). A reference for third-person movement, aiming and camera code. https://godotengine.org/asset-library/asset/2710

### Character controllers
- No single proven third-person RPG controller stood out. The Asset Library's third-person results are small or old one-off projects.
- Godot 4 Souls-Like Template (catprisbrey, the Rigodotify author): Unlicense, v1.0.1, Godot 4.2 listing (2024-02-21).
  - A modular melee third-person template.
  - Use it as a code reference, not as a drop-in.
  - https://godotengine.org/asset-library/asset/2609

### Animation tools and IK
- Godot 4.7 has IK built in: TwoBoneIK3D, LookAtModifier3D and SkeletonModifier3D (sourced in our animation research).
- SpringBoneSimulator3D is in the 4.7 latest docs, for hair, tail and cloth bones.
- Prefer these over plugins. Godot IK (monxa, Godot 4.3 listing, last push 2025-06-09) is no longer needed.

### Dialogue
- Dialogue Manager 4: see Top 15.
- Dialogic 2: MIT, 6.1k stars, requires Godot 4.5+.
  - The latest release is **2.0-alpha-20** (2026-07-21).
  - Visual-novel and RPG dialogue editor with character portraits.
  - Heavier, and still alpha.
  - https://github.com/dialogic-godot/dialogic

### Quests
- Questify: MIT, v1.6.0, Godot 4.1 listing (2025-07-03). A graph-based quest editor and manager. https://godotengine.org/asset-library/asset/2674
- Quest Manager (Rubonnek): MIT, v1.3.2, Godot 4.2 listing (2026-02-27). A minimal quest manager. https://godotengine.org/asset-library/asset/3470
- Neither is widely proven. Our quest data could just as well be our own Resources plus Dialogue Manager. Decide when the quest system is specced (feature-spec skill).

### Inventory and RPG data
- GLoot: see Top 15.
- Pandora: MIT, 1.1k stars, godot-4.x branch.
  - An RPG data editor for items, spells, monsters and loot tables.
  - The README says "still in alpha and not production-ready".
  - https://github.com/bitbrain/pandora

### UI, themes and tooltips
- Crisp Quest Free – Fantasy RPG UI Theme: "tested on 4.7.2".
  - Images, theme and scenes are CC BY 4.0, with the required credit "Crisp Quest Free Theme by Anipixels". Code is MIT.
  - Carved-wood fantasy theme. A fast placeholder HUD look.
  - https://godotengine.org/asset-library/asset/5551
- Maaack's Game Template: MIT, v1.7.0 (2026-09-09), 1.7k stars.
  - The README says it is for Godot 4.7 (4.4+ compatible).
  - Main, options and pause menus, input rebinding, audio sliders, scene loader and music blending.
  - https://github.com/Maaack/Godot-Game-Template
- Nested Tooltips: MIT, v1.0.0, Godot 4.4. **Written in C#.** We use GDScript, so skip it unless we add .NET. https://godotengine.org/asset-library/asset/4260
- Tooltips Pro: proprietary licence (see Paid).

### Audio
- FMOD for Godot (utopia-rise fmod-gdextension):
  - MIT integration, 948 stars, last push 2026-06-22.
  - The latest release tag "6.1.0-4.5.0" (2025-09-20) names Godot 4.5; the README's "tested versions" say Godot 4.4 and FMOD 2.03.
  - **No 4.7 support is stated.**
  - FMOD's own licence page did not render, so the indie terms are unverified.
  - https://github.com/utopia-rise/fmod-gdextension
- Wwise for Godot:
  - Release wwise_v2026.1.3 (2026-09-25), 452 stars, last push 2026-10-27.
  - Its README says "Audiokinetic offers a free Wwise license for indie developers". Audiokinetic's pricing page returned 403, so the limits are unverified.
  - The licence of the integration itself is not named on the page.
  - https://github.com/alessandrofama/wwise-godot-integration
- Recommendation (INFERRED): stay on Godot's built-in audio buses and AudioStreamInteractive for adaptive music until a real need appears. Middleware adds licence registration and a build dependency.

### Performance and profiling
- Debug Menu: see Top 15.
- Godot's built-in profiler and monitors remain the main tool (the performance-check skill).

### Debugging
- Debug Draw 3D: 1.1k stars, latest release 1.7.3 (2026-04-04).
  - C++ GDExtension that draws boxes, spheres, lines and text in 3D. Use it to see hitboxes, gathering ranges and AI senses.
  - The licence type is not named on the page.
  - It collects anonymous editor telemetry, which can be turned off in editor settings. Turn it off.
  - https://github.com/DmitriySalnikov/godot_debug_draw_3d
- Panku Console: see Skip.

### Save systems
- No dominant save plugin was found. The Asset Library search for "save" returned 54 small, mostly single-author assets.
- Godot's built-in Resource or JSON saving plus GLoot's dictionary serialisation is the safer route (INFERRED). Maaack's template has a "Game Saving" doc page (contents not read).

### AI, behaviour trees, state machines and navigation
- LimboAI: see Top 15.
- Beehave: MIT, 3.3k stars, last push 2026-09-20.
  - Behaviour trees built from nodes, with a debugger.
  - Note: its compatibility table says Godot 4.5+ needs v2.10+, but the newest GitHub release is v2.9.3 (2026-08-18). **4.7 support is unclear.**
  - https://github.com/bitbrain/beehave
- Godot State Charts: MIT, v0.22.5 (2026-06-26), 1.6k stars, "Godot Engine 4 or later". Hierarchical state charts with guards and delayed transitions. Lighter than LimboAI for player states (idle, run, gather, attack). https://github.com/derkork/godot-statecharts
- Navigation: use Godot's built-in NavigationServer3D. No plugin is needed.

### Shader libraries
- godotshaders.com: see Water. Filter shaders by licence.

### Editor productivity
- Script-IDE: MIT, 1.1k stars, last push 2026-10-20.
  - Multiline script tabs, an outline panel and quick search.
  - No version range is stated; its contributing example uses 4.7.
  - https://github.com/Maran23/script-ide

### Testing frameworks
- GUT: see Top 15.
- gdUnit4: MIT, v6.2.2 (2026-10-07), 1.3k stars.
  - v6.2.x states Godot 4.5 to 4.7.1. We run 4.7.2, which is newer than any version listed.
  - Its scene runner can simulate input.
  - https://github.com/godot-gdunit-labs/gdUnit4

### MCP and AI editor helpers
- godot-mcp (Coding-Solo): MIT, 6.4k stars, last push 2026-04-16.
  - Launch the editor, run the project, read debug output, create scenes and add nodes.
  - UID tools need Godot 4.4+.
  - This is the "godot" MCP already wired into our sessions.
  - https://github.com/Coding-Solo/godot-mcp

---

## Paid, worth it after Friday 2026-10-30

- **Auto-Rig Pro (Blender)**: Lite $25, Full $50 (Smart, Remap, FBX export). Blender "2.93 to 5.2". 70,600+ sales, 448 ratings at 5. Has "dedicated settings for ... Godot". Buy only if Rigify + Rigodotify fails on 5.2. https://superhivemarket.com/products/auto-rig-pro
- **UVPackmaster 4 (Blender)**: single user $55, Blender 2.93 to 5.2, 19,900+ sales, 5 from 89 ratings. The best packing efficiency, for atlases and trim sheets. https://superhivemarket.com/products/uvpackmaster
- **Zen UV 5.4.0 (Blender)**: Standard $39 (the page's own data also shows $24, so check at checkout). Blender 4.2 to 5.2, 13,300+ sales. Covers unwrap, texel density, trim sheets and packing in one tool. If UniV plus Texel Density Checker feel slow, buy this instead of UVPackmaster. https://superhivemarket.com/products/zen-uv
- **RetopoFlow 4 (Blender)**: $59.99 including 12 months of updates. Blender 4.2 to 5.2, 11,400+ sales, but rated 4 from 61 ratings. Only worth it if PolyQuilt and QRemeshify fall short on the hero characters. https://superhivemarket.com/products/retopoflow
- **Quad Remesher (Blender)**: the page states no price and no version; a one-month trial is offered. Automatic quad retopology. Check the price on the buy page first. https://exoside.com/quadremesher/
- **Poly Haven Blender add-on**: $49 on Superhive (sourced in our Blender research). Low priority, because the CC0 assets are free on the website.
- **Tooltips Pro (Godot)**: proprietary licence, Godot 4.4 listing. Price not opened. Only if our own tooltip work drags. https://godotengine.org/asset-library/asset/4026
- Not recommended for us: toon-shader packs such as Komikaze ($45 to $420 on Superhive). They shade Blender renders, and our look is shaded in Godot.

---

## Skip (outdated, unsupported or not needed)

- **Sapling Tree Gen**: v0.3.7, 4.4+. The page says it is no longer officially supported, and two reviews report animation failing on **Blender 5.2.1** (AttributeError in create_armature). Use Modular Tree.
- **VRM format**: compatibility is unclear. The page shows "Unsupported" beside its version range, and a review says it only works below 5.0. Revisit only if we import VRoid models.
- **Poly Haven Lite asset library**: needs Blender 5.3+. Not usable on 5.2.2.
- **A.N.T. Landscape**: not updated in 2 years, and Terrain3D does terrain.
- **Scatter Objects**: rated 4.0 from 8 reviews, with reports that tweaking does not work and that it shrinks the target. Use Place Helper or BagaPie.
- **Waterways (Arnklit)**: last release v0.2.1 in 2021, with no Godot 4 version stated. The Godot 4 fork "Waterways .NET" is C#.
- **Zylann HTerrain**: the README says it is "not in 'active' development", bug fixes only. Terrain3D replaces it.
- **Panku Console**: last push 2025-01-25. Probably unmaintained.
- **Godot IK (monxa)**: replaced by Godot 4.7's built-in IK modifiers.
- **Resonate (audio)**: GitHub reports the repo as **archived**. From repository data only; the page was not opened.
- **Dialogic 2**: not broken, but still alpha. Dialogue Manager is preferred.
- **Pandora**: alpha by its own README.
- **Nested Tooltips**: C# only.
- **Building Tools**: listed above, but only "Blender 4.0 Compatible" is stated. Treat it as untested on 5.2.
- **QRemeshify**: listed above, but untouched since 2024-10. Treat it as untested on 5.2.

## Gaps and things not verified
- FMOD and Wwise licence terms: their pages did not load (empty page and 403).
- These search results were never opened: Super Duper Batch Exporter, PROTO Game Asset Tools, Archimesh, Quick Catalogs, Hard Ops/Boxcutter, Hair Tool, and the Weather System asset.
- No popular free Blender rock generator, Godot third-person controller or Godot save system was found.

## Sources (all opened 2026-10-27)
Blender Extensions:
- https://extensions.blender.org/add-ons/texel-density-checker/
- https://extensions.blender.org/add-ons/univ/
- https://extensions.blender.org/add-ons/mio3-uv/
- https://extensions.blender.org/add-ons/bagapie/
- https://extensions.blender.org/add-ons/act-game-asset-creation-toolset/
- https://extensions.blender.org/add-ons/easymesh-batch-exporter/
- https://extensions.blender.org/add-ons/goblend/
- https://extensions.blender.org/add-ons/lod-gen/
- https://extensions.blender.org/add-ons/thebetterbaker/
- https://extensions.blender.org/add-ons/openvat/
- https://extensions.blender.org/add-ons/modular-tree/
- https://extensions.blender.org/add-ons/tree-wind-paint/
- https://extensions.blender.org/add-ons/sapling-tree-gen/
- https://extensions.blender.org/add-ons/bool-tool/
- https://extensions.blender.org/add-ons/looptools/
- https://extensions.blender.org/add-ons/extra-mesh-objects/
- https://extensions.blender.org/add-ons/f2/
- https://extensions.blender.org/add-ons/edit-mesh-tools/
- https://extensions.blender.org/add-ons/ucupaint/
- https://extensions.blender.org/add-ons/polyquilt-fork/
- https://extensions.blender.org/add-ons/retarget/
- https://extensions.blender.org/add-ons/wiggle-2/
- https://extensions.blender.org/add-ons/hair-bone-generator/
- https://extensions.blender.org/add-ons/placehelper/
- https://extensions.blender.org/add-ons/scatter-objects/
- https://extensions.blender.org/add-ons/antlandscape/
- https://extensions.blender.org/add-ons/shadingplus/
- https://extensions.blender.org/add-ons/vrm/
- https://extensions.blender.org/asset-libraries/poly-haven/
- Search and listing pages: https://extensions.blender.org/add-ons/?sort_by=-download_count and the searches for "batch export", "godot", "retopology", "hair", "rig", "rock", "scatter", "toon" and "asset"

Blender, other:
- https://github.com/catprisbrey/Rigodotify
- https://github.com/ksami/QRemeshify
- https://github.com/ranjian0/building_tools
- https://github.com/Rokoko/rokoko-studio-live-blender
- https://github.com/ahujasid/blender-mcp
- https://www.blendkit.com/get-blenderkit/
- https://superhivemarket.com/products/auto-rig-pro
- https://superhivemarket.com/products/uvpackmaster
- https://superhivemarket.com/products/zen-uv
- https://superhivemarket.com/products/retopoflow
- https://exoside.com/quadremesher/

Godot:
- https://github.com/ramokz/phantom-camera
- https://github.com/nathanhoad/godot_dialogue_manager
- https://github.com/dialogic-godot/dialogic
- https://github.com/peter-kish/gloot
- https://github.com/bitbrain/beehave
- https://github.com/limbonaut/limboai
- https://github.com/bitwes/Gut
- https://github.com/MikeSchulze/gdUnit4
- https://github.com/TokisanGames/Sky3D
- https://github.com/dreadpon/godot_spatial_gardener
- https://github.com/DmitriySalnikov/godot_debug_draw_3d
- https://github.com/godot-extended-libraries/godot-debug-menu
- https://github.com/Maran23/script-ide
- https://github.com/derkork/godot-statecharts
- https://github.com/utopia-rise/fmod-gdextension
- https://github.com/alessandrofama/wwise-godot-integration
- https://github.com/Coding-Solo/godot-mcp
- https://github.com/TheDuckCow/godot-road-generator
- https://github.com/bitbrain/pandora
- https://github.com/Maaack/Godot-Game-Template
- https://github.com/Zylann/godot_heightmap_plugin
- https://github.com/IcterusGames/SimpleGrassTextured
- https://github.com/HungryProton/scatter
- https://github.com/spimort/TerraBrush
- https://github.com/Arnklit/Waterways
- Asset Library entries: https://godotengine.org/asset-library/asset/2674, /3470, /4260, /5551, /2609, /2710
- Asset Library searches for "quest", "save", "water", "tooltip", "third person" and "ik"
- https://store.godotengine.org/ (the Godot Asset Store, beta; store-beta.godotengine.org redirects there)
- https://godotshaders.com/ and https://godotshaders.com/license/
- https://docs.godotengine.org/en/latest/classes/class_springbonesimulator3d.html
- GitHub public repository data (api.github.com/repos/...) for stars, last push dates, latest release tags and the archived flag
