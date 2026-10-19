# Overnight build: the hub, its jungle and the alien Earth (Oct 11, 2026)

Claude, while Tyler slept (06:43 to midday). Tyler's ask: finish the round 2 setup, then build the garage and its surroundings very professionally with as many helper agents as needed, then start a whole alien Earth: alien landscapes, random crazy assets, creatures small to large, alien NPCs.

**Status: a first full draft to look at and judge.** Nothing here is approved yet; the look and layout are Tyler's call.

## Play it (updated Oct 11, about 8:30 pm)

- **Newest: v2.** Double-click **Play Immersive Anima v2** on the desktop (also in `C:\LocalStudio`). Folder: `C:\LocalStudio\GameEngine\immersive-anima-v2`.
- **Backup: v1.** **Play Immersive Anima** (`GameEngine\immersive-anima`), the overnight build plus the M map and god mode.
- To edit in Godot: **Open Immersive Anima v2**. Fly with the right mouse button and W A S D; only a left-drag moves things; close with Don't Save if you didn't mean to change anything.
- **Controls:**
  - moving: W/S walk, A/D turn, left-drag swings the camera, the wheel zooms (all the way in = first person), C first/third person, Shift run, Space jump;
  - using things: **E use** (at the holotable: map and globe, and in v2 travel to the regions), **M map and fast travel**;
  - **G god mode** (fly: Space up, Ctrl down, Shift fast; G lands);
  - **N** flips day and night (it follows your real clock otherwise; `\` goes back to the clock);
  - F1 controls, F2 settings, F3 performance numbers, Esc menu.

## What was built

Ten helper agents each built one part in the cloud workspace, then an assembly agent put it all into one Godot project. Every part has its Blender sources, generator scripts and a README.

| Part | What | Size |
|---|---|---|
| Garage building | Vaulted hangar buried in a moss mound, metal front with the big glowing arched door, ribs, pit with steps, loft, spiral stair, violet cracks, vines | 7 models, 132k triangles |
| Stations and props | Terminal, skill tree wall, gear rack, quest board, character card, progress rail, workbench, bot dock, trophies, holotable gazebo; lounge couch, rug, beanbag, lamps, crates and clutter | 10 stations, 33 props, 188k triangles |
| Jungle and clearing | Tall alien trees (15 to 40 m), giant ferns, broadleaf plants, glowing mushrooms, crystals, mossy boulders, roots, root arches over the two trails, the cracked stone path | 48 models; about 56,000 plants placed |
| Creatures and NPCs | 3 pets, 2 cleaner bots, 3 night crawlers, 3 small critters, 5 beasts, a giant mossback, 3 flyers, 5 alien NPCs | 25 animated models |
| Life | Pets follow you and nap, bots clean and recharge, herds graze, flyers drift, NPCs wander and talk, stations say lines when you walk up, crawlers come out at night, a welcome-home line at the door | 251 sayings, 22 tests pass |
| Sky, water, ground | Painted anime sky with a ringed planet and moons, stars and aurora at night, toon water, toon terrain, anime grass | look kit `look/anima_world` |
| Hub region | 4 km x 4 km of alien Amazon around the garage: river, oxbow lakes, a plateau with a waterfall, trails | Terrain3D, 16 region files |
| Alien Earth | Planet maps (Earth's continents and biomes made alien, with alien place names), a spinning globe, a hologram globe for the holotable, a flat map table, travel points | `planet_view/` |
| Region 2 | Sefarrun, the alien Giza/Cairo on the Lumen River (alien Nile): terraced city site, harbour, causeway, crystal-pyramid plateau, coral salt dunes | terrain and water only so far |
| More biomes | Desert, savanna, taiga and tundra, coast and shallows, high mountains: signature plants, rocks, one landmark and two creatures each | 56 models |

## Performance on the RTX 4060 laptop (1920 x 1061, everything on)

| View | FPS |
|---|---|
| Clearing (day / night) | 91 / 78 |
| Inside the door (day / night) | 66 / 58 (heaviest) |
| Pit and terminal | 75 |
| Loft lounge, gear rack, loft rail | 82 to 88 |
| Gazebo (day / night) | 92 / 73 |
| Jungle edge, aerial | 99, 141 |
| River, waterfall | 359, 284 |

Bounce light (VoxelGI) bakes in about 2 s when the game starts. The heaviest view is limited by the graphics card, not the processor, so the next speed-up is fewer triangles inside (about 8.9 million there), not fewer draw calls.

## Fixed after the first GPU run

- **Blocky stair-stepped dark patches on the ground at night.** Cause: in the ground, grass and water shaders, every lamp added a dim light to everything in the screen tiles it touched, so the tile edges showed as stair-steps. Fix: a lamp's light now fades to nothing at the edge of its range (the same fix the toon kit already had). Clearing at night went from 78.5 to 78-82 FPS and the steps are gone.
- **Night lights pool on the ground now:** the gazebo lanterns lay a crisp warm circle around the gazebo, and the door glow sits lower to light the path.

## Known issues (honest list)

- The clearing floor is darker brown dirt than the pale cracked stone of reference 11 B. Next: lighter cream ground with crack lines.
- From above, the jungle canopy looks uniform; the river banks are plain.
- The bot dock has no collision (you can walk through it).
- The player is a stand-in body; the avatar is its own job.
- Trees far down the trails have no ink line; the waterfall has no mist yet.
- The holotable shows the map and globe but can't send you anywhere yet (fixed in v2: E at the holotable travels).
- Region 2 is bare terrain and water: no city, plants or people yet (fixed in v2: Sefarrun has its city, the Nine Prism Tombs, plants, creatures and townsfolk).
- Terrain3D prints one harmless "deprecated" warning.

## Choices Claude made (Tyler can overrule any)

- A new clean project instead of growing the P0 garage.
- The hub's planet is the alien Earth; the garage stands in its alien Amazon (the Glowcanopy Jungle).
- No downloads: only the kits already on the PC plus generated models.
- Inside layout: a mix of the Loft and Pit pictures; outside: reference 11 B, with taller trees and many more creatures.

## Next (in this order, already started)

1. Region 2 made real: the Sefarrun city kit and the Nine Prism Tombs, river plants and alien Nile creatures, alien townsfolk, then assembled and tested on the GPU.
2. The holotable sends you there: E at the holotable, pick Sefarrun on the globe, and a travel beacon on the arrival pad brings you home.
3. Hub polish from the list above.

## Where things are

- Game project: `C:\LocalStudio\GameEngine\immersive-anima` (its `README.md` explains every folder; `captures\` has the tour pictures and `report.txt`).
- Re-run the picture tour: in Godot, open `scenes/tools/capture_tour.tscn` and press F6 (writes to `captures\`).
- Rebuild the main scene from its data: `tools/build_hub.gd` (see the project README).

## Evening update (Oct 11, 5 pm to about 8:30 pm)

**On the PC now**
- **v1 + map + god mode** (`immersive-anima`):
  - **M** opens a painted map of the 4 km hub with 10 fast-travel places (the garage, loft, clearing, gazebo, giant's glade, river bank, waterfall, top of the falls, oxbow lake and west trail end). Click a dot or press its number.
  - **G** flies anywhere and lands you safely.
- **v2** (`immersive-anima-v2`, checked file by file on the PC: 3,880 files, 0 problems):
  - everything in v1, plus the hub polish;
  - **Sefarrun** (the alien Giza and Cairo on the Lumen River: terraced salt-stone city, harbour, the Nine Prism Tombs, river plants, creatures and townsfolk);
  - **Skyspine** (alien Everest) and **Hollowmaw** (alien Grand Canyon);
  - **holotable travel** (E at the holotable, pick a place, step through the portal; a travel beacon at each arrival pad brings you home);
  - far horizon backdrops.
  Tests: 158 checks across seven suites, plus the map and god mode tests.

**Cooking now (v3, in 8 background helper sessions)**
- **Korvax Sunfang** (lizard warrior, dual axes) and **Gorran Skycrusher** (8 m giant, two-handed maul), on one shared skeleton with about 85 free animations. Being matched to Tyler's cards round by round.
- **The character system:** K switches characters, F attack combo (hold for heavy), R special with the aura, Ctrl roll, hold Q guard, health and a knock-out.
- **The Sparring Grounds** near the garage (training dummies, crystal constructs that fight back, wild brawlers).
- **Map v2** (more detail, region maps, travel from the map).
- **New life across the 4 km:** fish in the river and lakes, new creatures small to large, two monsters, new NPCs at trails and camps, a little flora where it's bare. Balanced by a budget file and spawned only around the player.

**Waiting on Tyler**
- The Sefarrun tomb layout (big tombs either side of the avenue): yes or change.
- Full-size card images, if he has them.
- Yes or no on Hunyuan3D-2mv (image to 3D on his own GPU, one 4.93 GB file) for exact-match characters.
- Research saved locations (his reminder).

