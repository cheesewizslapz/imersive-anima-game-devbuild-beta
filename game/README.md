# Immersive Anima: the assembled hub (assembly agent, Oct 11, 2026)

**Current World Tree direction (Tyler, Oct 15):** [World Tree gameplay and water plan](WORLD_TREE_PLAN.md) and [journal](journal/2026-10-15-world-tree-gameplay.md). These newer requirements cover playable floating islands, map water sources, whole-tree climbing/building, and the elven city's player no-build area. The assembly notes below describe the older Oct 11 state.

**Current repair status:** [verified changes, evidence and unfinished work](CURRENT_STATUS.md).

The whole Godot 4.7 project, put together from tonight's finished parts: the garage building, its stations
and props, the alien jungle, the creatures, the life systems, the sky/water/terrain look and the 4 km hub
region. Open `proj/` in Godot 4.7.1 and press **F5**: you start inside the garage door.

Built by Claude (assembly agent). Every design decision that was mine is marked **(Claude)**; everything that
comes from the brief or the parts' READMEs is Tyler's plan as written down in VISION.md.

**Words used below (plain English)**
- **Scene**: a saved arrangement of things in Godot (`.tscn` file). The main scene is what plays when you press F5.
- **Builder**: a script that makes the main scene from data files, so it can be rebuilt any time instead of edited by hand.
- **Draw call**: one "draw this" order from the computer to the graphics card. Fewer is faster.
- **MultiMesh**: one model drawn many times in a single draw call (all the plants work like this).
- **Chunk**: a square piece of ground; plants are grouped per kind per chunk so far-away chunks can be skipped.
- **Visibility range**: the distance beyond which something stops being drawn.
- **LOD (level of detail)**: simpler versions of a model that Godot swaps in when it is far away.
- **VoxelGI**: Godot's bounce light: light from the lamps bounces off the walls and colours the room.
- **Collision**: the invisible shapes you stand on and bump into.
- **ReactZone**: an invisible bubble around a station; walking into it makes the station say a line.
- **Headless**: running Godot without a window (how the tests run).
- **Software renderer**: drawing pictures with the processor instead of a graphics card (slow, a bit blocky: only used here for checking pictures).

---

## 1. What is in the main scene (`scenes/hub/hub_main.tscn`)

Everything is in Godot coordinates (Y up). The garage's floor centre is the world origin; the door faces +Z
toward the clearing, whose centre is (0, 0, 26). Blender hub (x, y, z) = Godot (x, z, -y).

| Node | What it holds |
|---|---|
| `Sky` | `WorldEnvironment` (the alien sky `anime_world_environment.tres`: painted clouds, ringed planet, moons, stars and aurora at night, distance haze); `Sun` (DirectionalLight3D, shadows on, 4 splits, 150 m); `DayNight` (the life systems' DayNightController: follows your real clock, **N** flips day/night, **\\** back to the clock; drives the sun, lamps and `night_amount`); `ShaderGlobals` (ShaderGlobalsDriver, finds the player by the group "player"); `WorldMood` (keeps ambient light and haze in step with night). |
| `Terrain` | `Terrain3D` (world_data's 4 km x 4 km region, 16 region files, with the toon terrain shader `terrain3d_toon.gdshader` and world_data's painted region colours as its biome map: sandy clearing, dirt trails, jungle greens, violet patches); a hole cut under the garage (so the pit shows and nothing fights with the floor); `Water` (the big river at y -38, the two oxbow lakes at -37, the stream down from the plateau, the waterfall pool at 23.5 and the waterfall itself: rapids down the cliff chute, then a 30 m fall into the pool; all with the toon water materials); `Markers` (lip, pool, trail ends...). |
| `Garage` | `Building` (the 7 hub_building models at the origin); `PitBench` (a curved, cushioned bench on the pit's second step, 300 degrees with the gap toward the door: VISION asked for it and no part had it, so the builder makes it **(Claude)**); `Stations` (9 stations at their manifest spots, each with a collision copy of its body); `Props` (53 props from the lounge layout and clutter spots, plus 4 cushions tossed on the bench; furniture has simple collision); `Lights` (34 lamps: 20 warm lamps at the hub's lamp spots, 3 of them with shadows, plus teal/violet/warm accents at the skill tree, cracks, gear rack, card, lounge lamp, TV, workbench, trophies, quest board, rail and dock); `Batched` (when the game starts it merges the still surfaces that look alike: ~800 surfaces become ~240); `Navigation` (a walk map for pets and bots over the floor, pit, stair and loft); `Occluder` (the shell and mound hide what is behind them); `WarmFill` (a reflection probe that gives the inside a warm fill light); `VoxelGI` (bounce light, baked when the game starts with the toon-aware `AnimaToonBake`). |
| `Outdoor` | the tiki gazebo with the holotable (at its spot by the clearing, with collision); `NightLights` (door glow, facade lamps, gazebo lanterns: they switch on after dark); `ClearingGrass` (sky_water's anime grass blades on the ground around the clearing and path, built when the game starts). |
| `Flora/Near` | the clearing, its jungle ring and the mound, from outdoor_flora's rules: the 148-tree layout plus 4 trees on the mound's root stumps, every tree snapped to the ground (Terrain3D's height, or the mound by a ray), giant ferns, broadleaf plants, shrubs, flowers, glowing mushrooms, crystals, boulders, rocks, surface roots, root arches over both trail mouths, grass and moss tufts (also on the mound over the garage), and the cracked stone path from the door to the clearing centre and the gazebo. About 2,750 plants. |
| `Flora/Jungle` | the jungle across the region from world_data's scatter map (tree, undergrowth and rock densities): dense out to 400 m, sparser trees out to 1.2 km, undergrowth along both trails, glade flowers, rocks on cliffs and scree; nothing in water, the clearing, trails or the building. About 51,000 plants (9,000 trees). |
| `Life` | `LifeDirector` (wires every ReactZone with sayings, the station animators: terminal hologram spin, card drift, holotable globe spin (E at the holotable now opens travel <!-- travel (Oct 11) -->), progress orbs, fan; and the terminal heartbeat); `DoorTrigger` (welcome home); `Pets` (scalepup and finnub follow you around the ground floor and nap in the pit-side bed; the mossmuff naps in the lounge); `Bots` (sweeper and mop bot with their dock, chores and charging); `Flyers` (3 jellies in the hangar, 3 over the clearing, 5 quillwings, 2 sky rays); `Herds` (beetle-crabs, spike-puffs, two glowcap groups); `Beasts` (4 crystal-antler deer, 2 stiltnecks, 2 crystalhorns, 2 twin-tail foxes, 2 frill runners at the clearing edge); `GiantMossback` (wanders in its own glade at the east trail mouth, in view of the clearing); `Visitors` (3 alien NPCs by the gazebo: the trader, the frog gardener, the mushroom elder); `NightLife` (crawlers that appear at the violet cracks, by the door and around the clearing after dark). |
| `Player` | the test bed's Player, adapted: third person (C for first person), E to use, on physics layer 2 ("player"), in group "player", spawns just inside the door, a simple stand-in body (capsule, backpack, glowing visor), steps up the 0.3 m pit steps by itself. |
| `Hud` | FPS corner, the "E: ..." use hint, F1 controls, F2 settings, F3 performance numbers, Esc menu (pauses). |

What changed against the parts (all small, all noted in the code):
- The **progress rail** crossed the stair exit (hub_building's note 1). It is squeezed 8.5 % along X, anchored at its right end, so it now starts at x -10.06 and the stair landing is open **(Claude)**.
- The **terrain** had to lose the ground under the garage (a "hole" in Terrain3D's data): otherwise the flat pad at height 0 covered the pit **(Claude)**. The builder cuts it into the region files in `world_data/region_data/` every run (it is a no-op once cut).
- **Lamps no longer light the outdoors**: lights inside the garage skip the outdoor layer, so their light does not leak through the walls onto the clearing (it made a big yellow patch at night) **(Claude)**.
- The garage's contents (stations, props, details, loft, stairs, pets, bots) do not cast **sun shadows** (the shell already shades the room). This alone saved about 2,500 draw calls per frame **(Claude)**.
- `look/anima_world/grass_blade_mesh.gd`: the parameter `seed` was renamed `clump_seed` (it shadowed a built-in name and raised a warning). Pass this on to the sky_water owner **(Claude)**.

---

## 2. Folder layout of `proj/`

| Folder | What |
|---|---|
| `addons/anima_import_rules`, `addons/terrain_3d` | the fixed import rules (from the template) and Terrain3D 1.0.2 (Windows, Linux and macOS libraries; the phone and web ones were left out) |
| `look/anima_toon`, `look/anima_world` | the fixed toon look kit and the sky/water/terrain/grass shaders (from the template) |
| `life/` | the life systems, unchanged (with their tests) |
| `world_data/` | `region.tscn` and `region_data/` (the Terrain3D region, with the garage hole), `biome_colour.png` (the painted region colours the terrain shader uses), `hub_terrain_material.tres`, `source/` (the small maps the placement generator reads: biome, water, scatter, meta) |
| `assets/hub`, `assets/stations`, `assets/props`, `assets/flora` (+ `textures/`), `assets/creatures` | the parts' models, unchanged |
| `assets/flora/meshes`, `assets/flora/materials`, `assets/creatures/merged`, `assets/creatures/wrapped`, `assets/generated` | made by the builder: each plant merged into a few surfaces with LODs (+ a "far" version without ink lines), creatures with their colours merged (same look, ~5x fewer draw calls), critters with a clip player for herds and night life, the pit bench, collision shapes, water meshes and materials, the navigation map, the occluder |
| `scripts/` | game glue: `player.gd`, `settings.gd` (autoload "Settings"), `hud.gd`, `hub_main.gd` (the main scene's script), `flora_chunk.gd` (one species in one chunk; a small extension of AnimaPlantPatch), `grass_patch.gd`, `static_batcher.gd`, `creature_anim.gd`, `view_range.gd` |
| `scenes/hub/hub_main.tscn` | the main scene (made by the builder) |
| `scenes/tools/capture_tour.tscn` (+ `.gd`) | the capture tour |
| `data/` | placements: `hub_layout.json`, `life_layout.json`, `flora_near.json`, `flora_jungle.json`, `water.json`; `flora/*.json` (plants snapped to the ground, by chunk: what the game reads); `manifests/` (copies of the parts' manifests) |
| `tools/` | `make_placements.py` (placement generator), `build_hub.gd` (the builder), `rebuild.sh` |
| `tests/` | `test_scene_load.gd`, `test_walk.gd`, `run_all.sh` |
| `preview/` | the template's preview harness (used by `common/tools/preview.sh`) |
| `captures/` | where the capture tour writes its pictures and report (a `.gdignore` keeps Godot from importing them; `.gitignore` leaves them and the `.godot` cache out of git) |

Size: about 148 MB without the `.godot` cache (world_data 66 MB, assets 40 MB, Terrain3D 32 MB, data 8 MB).
Godot rebuilds the cache (about 30 MB) the first time the project is opened; that takes a few minutes.

---

## 3. Controls

| Key / mouse | Does |
|---|---|
| W / S | walk forward / back |
| A / D | turn (strafe while the right mouse button is held) |
| Left drag | swing the camera around you |
| Right drag | turn and look |
| Both mouse buttons | walk forward |
| Wheel | zoom; all the way in = first person |
| C | first / third person |
| Shift | run |
| Space | jump |
| E | use (at the holotable: opens planet travel; at a region's travel beacon: travel home) <!-- travel (Oct 11) --> |
| N | flip day and night by hand |
| \\ | back to the real clock |
| F1 / F2 / F3 | controls / settings / performance numbers (draw calls, triangles, GPU and CPU ms) |
| Esc | menu (pauses the world) |

---

## 4. Rebuild the scene with the builder

The scene is made from data, so any change to a placement file (or to the parts' models) is one rebuild away.
Three steps; the first is only needed when you change the generator or the source maps.

**PC window** (PowerShell, in the `proj` folder; put your own Godot path in the first line):
```
$godot = "C:\Godot\Godot_v4.7.1-stable_win64_console.exe"
python tools\make_placements.py
& $godot --headless --path . --import
& $godot --headless --path . --script res://tools/build_hub.gd
& $godot --headless --path . --import
```
- Line 1 remembers where Godot is (use the `_console` exe so you see its messages).
- Line 2 writes the placements in `data/` (needs Python with numpy and Pillow; it takes about 10 s).
- Line 3 imports new or changed models (minutes the first time, seconds after).
- Line 4 runs the builder (about 5 s): it snaps the plants to the ground, writes `data/flora/`, the merged meshes and `scenes/hub/hub_main.tscn`, and prints `BUILD done`.
- Line 5 imports the files the builder just made.

On Linux/macOS: `tools/rebuild.sh <godot binary>` does the same (`SKIP_PLACEMENTS=1` skips line 2).

What to change where:
- Positions of stations, props, lights, bench, spawn: `tools/make_placements.py` (`hub_layout`) or straight in `data/hub_layout.json` (then skip line 2).
- Creatures: `life_layout()` in the generator / `data/life_layout.json`.
- Plant densities and zones: `near_zone()` (clearing ring, using `data/manifests/flora_scatter_rules.json`) and `jungle()` (the region) in the generator.
- Chunk sizes and draw distances: the `CLASS` table at the top of `tools/build_hub.gd`.

---

## 5. Performance: budget, settings and knobs

Target: a laptop RTX 4060 at 1080p, 60 fps. **Not measured on a real graphics card yet** (this machine only
has a software renderer): the capture tour (section 6) measures it on your machine.

What was done to stay inside the budget **(Claude)**:
- All plants are MultiMeshes per species per chunk (128 m chunks for trees inside 420 m, 256 m beyond; 64-96 m for undergrowth and rocks; 32-64 m for grass), each plant merged into 1-4 surfaces (colour moved into the vertices), with LODs generated by the builder.
- Draw distances: trees 560 m (with their ink line to 190 m only), undergrowth ~90 m, rocks ~105 m, small plants ~45 m, grass ~30 m (measured from the nearest plants in a chunk). Trees further than 190 m cast no shadows (their shadows could not reach the 150 m shadow range anyway).
- The garage's still surfaces are merged at start (~800 -> ~240), its contents skip the sun's shadow maps, 3 lamps have shadows (dual-paraboloid, off beyond 24 m), moving parts inside cast no shadows (so the lamp shadow maps are not redrawn every frame), lamps fade out beyond 70 m.
- Creatures: colours merged into 2 surfaces each (from 6-17); draw distances 40 m (critters) to 500 m (the giant); small ones cast no shadows.
- The shell and the mound hide what is behind them (occlusion culling is on in the project settings).

Draw calls counted by the software renderer (the count is the same on a real card; 25 % plant density, which
changes the triangle count but hardly the draw calls), including all shadow passes:

| View | Draw calls | Objects | Triangles (millions) |
|---|---:|---:|---:|
| clearing (looking at the garage) | 3,327 | 3,381 | 3.6 |
| inside the door | 4,599 | 4,801 | 7.0 |
| pit and terminal | 4,015 | 4,148 | 6.5 |
| loft lounge | 3,124 | 3,205 | 5.1 |
| gear rack wall | 2,977 | 3,072 | 5.1 |
| gazebo | 2,724 | 2,758 | 3.3 |
| jungle edge with creatures | 2,110 | 2,161 | 2.6 |
| aerial | 1,393 | 1,429 | 1.3 |
| river | 155 | 190 | 0.4 |
| loft railing and progress rail | 3,369 | 3,456 | 5.3 |
| waterfall | 91 | 139 | 0.4 |
| clearing at night | 3,420 | 3,479 | 3.9 |
| inside the door at night | 4,925 | 5,162 | 7.4 |
| gazebo at night | 3,116 | 3,172 | 3.9 |

The river and waterfall views are about 1 km out, at the edge of the preview's 900 m plant reach, so they show
fewer plants (and draw calls) than the game will (its reach is 1.2 km).

Before the optimisation passes the clearing view needed 12,400 draw calls and the inside 7,100.
My estimate: this should run near 60 fps on the RTX 4060 at full density, the inside views being the
heaviest. If it does not, use the knobs below, from cheapest to most visible.

Knobs:
- **In the game, F2**: 3D render scale (below 1.0 uses FSR 2 upscaling: 0.77 is a good first step), sun shadows on/off, bloom, max FPS, V-Sync.
- **Project Settings > Anima** (Project > Project Settings, scroll to "Anima"): `flora/density` (0..1, share of plants drawn, default 1.0), `flora/jungle_radius` (metres of jungle around the clearing, default 1200), `hub/bake_voxelgi` (bounce light on/off).
- **Command line** after `--`: `--preview` (25 % plants, 600 m), `--density=0.5`, `--reach=600`, `--no-bake`, `--night`, `--day`.
- **Sun shadows**: `Sky/Sun` > Directional Shadow > Max Distance (150 m) and mode (4 splits; 2 splits is cheaper).
- **Lamp shadows**: the 3 lamps with Shadow on are in `Garage/Lights` (`hanging_lamp7`, `hanging_lamp13`, `hanging_lamp14`; the over-pit lamp and the two lamps by the loft ends).
- **Draw distances and chunk sizes**: `CLASS` in `tools/build_hub.gd`, then rebuild.

---

## 6. The capture tour (please run it on your PC)

It loads the hub, waits for the bounce light and plants, then flies a camera through 14 viewpoints (clearing
looking at the garage like `outside_11B.png`; inside from the door; pit and terminal; loft lounge; gear rack
wall; gazebo and holotable; jungle edge with creatures; aerial; river; loft railing with the progress rail; waterfall; and
night versions of the clearing, the door view and the gazebo). For each it saves a picture, the GPU and CPU
frame times, FPS, draw calls, objects and triangles, then quits by itself (about 1-2 minutes).

**Easiest**: open the project in Godot, open `scenes/tools/capture_tour.tscn`, press **F6** (Run Current Scene).
A window opens and flies around by itself; when it closes, the results are in `proj/captures/`
(`report.txt` is the table; `report.json` has the same numbers; one PNG per view).

**PC window** (PowerShell, in the `proj` folder) does the same without the editor:
```
& $godot --path . res://scenes/tools/capture_tour.tscn
```
Options after `--`: `--views=clearing,door_inside` (only some views), `--frames=90` (frames timed per view),
`--preview` (quick check at 25 % plants). Send me `captures/report.txt` and a few PNGs and I can tune the knobs.

---

## 7. Tests and results (all headless, Godot 4.7.1)

**PC window** (PowerShell, in `proj`):
```
& $godot --headless --path . --import
& $godot --headless --debug --path . --script res://tests/test_scene_load.gd
& $godot --headless --debug --fixed-fps 120 --path . --script res://tests/test_walk.gd
& $godot --headless --debug --path . --script res://life/tests/run_tests.gd
```
Each prints its lines (TEST, WALK, LIFE) and ends with `RESULT PASS` or `RESULT FAIL`. On Linux: `tests/run_all.sh <godot>`.
Tip: with `--debug`, a script that fails to compile stops at a `debug>` prompt; type `q` and Enter to leave.

Results of the final run (Oct 11, 2026), on a fresh copy of `proj/` exactly as handed back (no `.godot` cache, so
it imported everything first: about 20 s here), also in `previews/test_results.txt`:
- **Main scene load: 20/20 checks pass, 0 script errors or warnings** from our files with `--debug`. The scene is ready in about 1.3 s (4,750 nodes). Checks: all 32 scripts compile; player in group "player" on layer 2 and standing on the floor; the LifeDirector made 9 triggers, 5 station animators and the terminal heartbeat; 9 ReactZones; 3 pets and their beds; one day/night controller and one shader globals driver; 3,353 plant chunks all with meshes (56,158 plants at full density); 41 lights, 3 with shadows; the terrain loaded (clearing at 0 m); the walk map connects the ground floor to the loft and into the pit; sun with shadows, 4 splits, 150 m; every node sits at a real (finite) position; at night 16 crawlers come out, all at real positions. One engine message remains, from inside Terrain3D (`instance_reset_physics_interpolation() is deprecated`): harmless and not ours.
- **Walk test: 15/15 pass.** The real Player walks (by itself) from inside the door down into the pit to the terminal (stands at -0.9 m), back up the 0.3 m steps, along the left side to the spiral stair, up the stair to the loft (4.0 m), across the loft to the skill tree, back down the stair, out of the door, along the stone path to the clearing centre and onto the gazebo deck. It never dropped below the floor under it, and the terminal, skill tree, door and holotable ReactZones all fired (the pet, both bots and an NPC also greeted it).
- **Travel (added by the travel helper, Oct 11)**: `tests/test_travel.gd`, hub -> region 2 -> hub; see the travel README. <!-- travel (Oct 11) -->
- **Life systems: 22/22 pass**, scripts clean, in this project (including the test against the real station models and the demo scene).
- **Pictures**: 640x360 software renders of all 14 views, in `previews/` (see section 9), looked at one by one; problems found that way were fixed (terrain covering the pit, plants on the path, lamps leaking light onto the clearing at night, the stair view, the waterfall). They show the software renderer's blocky shadow and light-tile artefacts; those are not in the scene.

---

## 8. Known issues and limits (honest list)

- **Not measured on a real GPU.** Only draw-call counts are known (section 5). Run the capture tour.
- The software previews have blocky squares on the ground (shadow maps and light clustering in the software renderer). A real graphics card does not show them.
- **The narrow spiral stair** breaks the baked walk map in two places, so 15 short links along the stair keep the ground floor and loft connected for pets. Pets walk those links in straight chords: it looks fine at their size but is not perfect.
- **Static batching happens when the game starts**, so in the editor you still see (and can move) the original pieces; moving one only shows after the next start.
- The small lounge pet can hop onto the low table (its ground probe reaches 0.6 m). Cute, not intended.
- The **curtain vines and hanging moss** models were not placed: they do not sway yet (flora README), the titan trees already carry hanging vines, and the facade already has its own. The three biome teaser plants are unused on purpose (for the alien-Earth planet).
- Trees beyond 420 m from the clearing have no ink line even close up (they only come in the cheaper plain version); walking far down the trails you will notice it. Trees beyond ~560 m from the camera are not drawn (the haze hides most of them).
- The **water meshes** are grids of 3-8 m cells over the water maps; their edges hide under the banks. The big river's streaks flow roughly west to east, not along each bend.
- The waterfall is one simple ribbon of water (7 m wide): rapids down the chute, then a fall into the pool. No spray, mist or foam ring where it lands yet.
- Grass blades (sky_water's grass) exist only with a real renderer, so headless tests do not see them.
- The player has a stand-in body (no final avatar). The camera can clip into the vault ribs when you zoom out far inside.
- The **bot dock has no collision** (so the bots can drive onto their pads); you can walk through it.
- The interior reads a little cooler than the reference (which is sunlit). The warm fill probe and VoxelGI help; for more warmth raise the lamps (F2 "Lamp brightness") or `Garage/WarmFill` > Ambient Color Energy.
- NPC visitors only wander and talk with the sayings; no dialogue yet.
- The day/night follows your real clock: running the game at night shows night. Press N.
- Terrain3D logs `instance_reset_physics_interpolation() is deprecated` once (inside the add-on). A headless `--import` also ends with two exit-time lines (`1 resources still in use at exit`, a leaked dummy texture): the Terrain3D add-on's icon being unloaded. Harmless.

---

## 9. Previews

`previews/` has the final 640x360 software renders (25 % plant density, made with the capture tour's
`--preview` option), one PNG per tour view (names match the views), `contact_sheet.png` (all 14 on one page),
`tour_report.txt` / `tour_report.json` (the tour's own table from this machine: the frame times there are the
software renderer's, only the draw-call, object and triangle counts mean something) and `test_results.txt`
(the full output of the final test run).

---

## 10. Choices I made while the owner was asleep (Claude)

- Plants as data: `FloraChunk` (a small extension of the look kit's AnimaPlantPatch) reads its rows from one JSON file per species (`data/flora/`) instead of one file per chunk, and adds the trunk/rock collision straight to the physics server (no nodes): 9,000 trees cost almost nothing to collide with.
- Near the hub, outdoor_flora's 148-tree layout and zone rules are used exactly; the rest of the region follows world_data's scatter map. Ferns, broadleaf plants and shrubs were taken off the path's sides so the stone path stays open like the reference.
- The sun is a little higher (60 degrees) than the life systems' default (50) so the tall trees' shadows do not cover the whole clearing.
- Interior lamps are warmer and a bit stronger than the hub_building's preview lights; the violet crack and teal accent pools are small and soft.
- The giant mossback gets its own small glade at the east trail mouth (trees there were removed) so it can be seen from the clearing without walking through trunks.
- The pit bench, its cushions, the occluder, the warm fill probe and the walk map are new pieces made by the builder.
- 14 tour views instead of ~10 (added the loft railing with the progress rail and the waterfall).
- Night crawler spots: the ring of spots around the clearing (21 m out) crossed the garage, so 3 of them were inside it (2 with no ground under them, as the terrain has a hole there; one in the keep-empty zone). Those 3 are left out; 17 spots remain for the 16 crawlers. A test now checks that every node has a real position, by day and at night.
- The waterfall: world_data only gives its top and bottom point, and its stream's water map ran on down the cliff (the stream's mesh hung over the cliff as a white block). The builder cuts the stream at the lip and makes the waterfall from the real ground: a ribbon that hugs the chute floor, leaves it where the cliff drops and falls in an arc into the pool.

## 11. What I would do next

1. Run the capture tour on the RTX 4060 and tune the knobs from real numbers.
2. Split the skill-tree nodes so they can unlock one by one (hub_stations' note).
3. A real avatar for the player.
4. Spray and mist at the waterfall; a mesh along the river that follows its bends for the flow.
5. Swaying curtains (vertex-colour sway mask) and hanging moss under the titan canopies around the clearing.
