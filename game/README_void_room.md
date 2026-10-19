# The void hall (voidroom, Oct 12, 2026)

A boss-room-sized hall of void glass (round 2: the fight floor is void glass too, marked with a ring of light; see the end of this file), a glass door to it in the hub, and a few switches. Built in `proj/` (a copy of v3.3). Everything below was checked with `tests/test_void_room.gd` (in `run_all.sh`) unless it says "seen only in pictures".

## What is in it
- `scenes/dungeon/void_room_test.tscn` (a region-shell scene, so the same player, HUD, saves and portal as the regions), built by `scripts/dungeon/void_room.gd` from shapes in `void_room_geometry.gd`. Runs alone (`--path <proj> res://scenes/dungeon/void_room_test.tscn`): the player starts on the fight floor.
- Hall: rounded rectangle 40 m x 28 m (corner radius 9), walls 15 m, ceiling a shallow dome rising to 17.5 m. Stone fight floor: a 24 m disc, flush with the floor, with a thin glowing edge line. Everything else is void glass. Low two-tier glass step ("boss spot") at the east end, 0.2 m per tier. Six full-height pillars: indigo x2 (mid-wall, covering the seams between the two wall halves), violet x2, teal x2 (corners). The glass door is in the west wall.
- **12 glass meshes, 12 draw calls** (one surface each): floor ring, wall east, wall west, ceiling, step, 6 pillars, the door. 3,316 triangles in the hall, 12 distinct pattern seeds (23, 71, 137, 311, 457, 601-787, 811).
- Light: ambient 0.2 (dark blue-violet), one soft cool spot 13.5 m over the floor, a cool fill, a violet glow at the step, a blue glow by the door. No sun, no day/night (the shell's DayNight, WorldMood and sun are removed in the hall). No M map in the hall (`has_map` is off in the scene: the map belongs to the planet's regions).

## Pattern scale (metres per pattern unit, per surface) and why
| surface | scale | why |
|---|---|---|
| walls | 2.4 | the nebula and the three star layers are ~2.4 m per unit, so on a 15 m wall they read as far away and the stars slide at three different rates when you walk (seen in the close-up pair: same wall, 3 m apart) |
| ceiling | 3.0 | looked at from far below and at a slant: bigger, so it does not read as busy |
| floor ring | 1.8 | you look *down* through it, closer to your feet: finer |
| step | 1.2 | small slab |
| pillars, door | 1.0 | slim: the test material's default |
Other changes from the test materials: dark painted sky in the reflection (the room has no sky), no ink outline in Next Pass (it would double the draw calls and a wall needs none), and the black lattice ("core") nearly off on the walls (0.12), off on the ceiling, 0.3 on the floor, 1.0 on pillars. In the first pictures the lattice's amber conduit lines covered the walls like glitter and hid the galaxies; with it down the walls read as deep space. Regenerate with `python3 tools/make_void_room_materials.py`.

## Pull
- Off (0) on every surface by default. A `VoidPull` on each pillar and on each door (radius 9 m) makes them swirl as you walk up.
- `VoidRoom.set_pull(0..1)` drives every surface at once: the walls, floor, ceiling and step directly (eased 1.6 per second), the pillars and doors through a new `VoidPull.base_pull` (a floor under their distance pull). The swirl converges toward the middle of the hall.
- **God-mode switch: fly with G, then V** (v4.0: now **J**; V is the magic bolt) steps "Room pull" 0 -> 0.5 -> 1 -> 0 (a message tells you; the god-mode start message adds "V: room pull" inside the hall). Does nothing outside a void hall.

## The door
- Hub: **(14.0, ground -0.3, 64.0)**, opening faces -Z (toward the clearing); 24.2 m from the Sparring Grounds' centre (ring 14.5 m, cleared area 15.6 m), 39.7 m from the gazebo, 65 m from the garage, no plant within 6 m (a 5 m cleared circle is made anyway, like the sparring grounds do). Placed by `scripts/dungeon/hub_void_door.gd` (one line in `hub_main.gd`).
- Size: 5.2 m wide, 8.4 m to the top of the arch, so the 7.6 m giant (Gorran) walks through. Glass arch with the opening filled by a thin pane of void glass (a window onto another galaxy), a thin glowing edge line, a soft light.
- Walking into the opening (an `Area3D` on the player's body layer) starts **the same portal as the regions** (card: "TRAVELLING TO THE VOID HALL"): the hall is a "side place" in `AnimaTravelPoints.SIDE_PLACES`: it answers `has_region` / `get_region` / `scene_path` / `arrival_transform` but is **not** in `region_ids()`, so the maps, planet view, holotable and waypoint lists never show it. You land at (-6, 0, 0) on the fight floor facing the far end. The hall's own door (same script) goes to the hub spawn "void_door": 4.5 m in front of the outside door, facing away from it. The character, saves and roster carry over (checked: same roster id before, in, and after).
- A save made in the hall says region "voidroom" and loads back into the hall.

## No autosave in test or dungeon scenes (item 4)
Cause: `Waypoints` touches a saved location whenever any node in group "player" is within 8 m of a place on the *hub's* map, whatever scene is running. The void glass test scene's stand-in player passes the Garage (0, 10.6), so `SaveManager` autosaved on "touched a saved location". Fix, in `SaveManager.autosave_allowed()`: no autosave (timer, touch, arrival, closing) unless the running scene is a real region scene (`AnimaTravel.current_region != ""`) and has no meta `no_autosave` (the hall sets it). F5, F9 and menu saves are untouched; the hub still autosaves (tested). The test checks both: the test scene and the hall write no file with autosave switched on, a control autosave does write, and a manual save in the hall works.

## Listed edits to existing files
`planet_view/travel_points.gd` (SIDE_PLACES, door constants, hub spawn "void_door", no-planet guards), `scripts/travel/travel_portal.gd` (card for side places: no "Earth match" line, a one-line blurb), `scripts/travel/anima_travel.gd` (lat/lon guard), `scripts/travel/region_shell.gd` (`has_map`), `scripts/hub_main.gd` (one line), `scripts/god_mode.gd` (V switch), `scripts/save/save_manager.gd` (autosave_allowed), `scripts/materials/void_pull.gd` (`base_pull`), `tests/run_all.sh` (one line). New: `scripts/dungeon/*` (4), `scenes/dungeon/*` (scene, environment, shots script), `materials/void_room_*.tres` (7), `tools/make_void_room_materials.py`, `tests/test_void_room.gd`.

## What is weak (verdict in FINAL.md)
- All pictures are from the software OpenGL renderer (no GPU here): no real sky reflection or bloom, the fight floor reads darker than it should in Forward+ (I lifted it with a faint glow of its own and a fill light, not yet seen on the real renderer), and the pull's "eye" is a blown-out white blob on the big walls.
- The door's return-trip test teleports the player into the opening rather than walking in.
- No map of the hall; the door is the only way out besides the menu.
- The hub door picture and motion (swirl, twinkle) were not seen moving.

## Test result (final)
`tests/test_void_room.gd`: 50 checks, all pass (also inside `run_all.sh`). Full `run_all.sh` with a private user-data folder (`XDG_DATA_HOME=wk_vroom/userdata`): every suite passes, including this one; the scene-load suite needed my test file's parser warnings fixed (it counts them). Run on the machine's shared user data, travel, nile, map and avatar fail in the same way in wk_mirror's copy too: the shared roster file has the giant as the active character. Use a private `XDG_DATA_HOME` for a clean run.
Not run through heavy.sh (seconds each, no hub render): `--check-only` syntax checks, a load check, a door debug script, and one scene-load run. Everything else went through it.


---
# ROUND 2 (Oct 12, evening): one continuous space

**Goal (Tyler):** all surfaces follow the same path so the hall looks like **one piece, not individual galaxies**, and it flows as you look around.

## What changed (every change)
- `shaders/materials/void_glass.gdshader`: new **room mode**. `uniform int space_mode` (0 = object space, the default, so the test scene and every other use keep their look; 1 = room space). In room mode:
  - the nebula, the far star layers, the galaxy, the swirl and the eye are looked up from the **world-space view ray** (camera to fragment), like a sky seen through a window, with a small parallax from the fragment's world position (`room_parallax`, 0..0.3, material value 0.08); no bending of the ray and no per-surface cosine, so the same ray sees the same thing on every surface; the slow drift at rest turns the whole sky about the room's up axis;
  - the near core (black blocks, conduit lines, nodes) uses **world coordinates**: the lattice is sampled at the fragment plus the ray times `core_depth`, so lattice lines run across edges;
  - `seed` and the per-instance `vortex_centre` are ignored; one `pattern_scale` for the whole room;
  - **the pull** is a material value `room_pull` around one `room_vortex` (world space); the turning of the swirl is the angle `room_spin`, added up in `void_room.gd` so it never jumps when the pull changes (a time-times-pull term in a view-dependent axis would spin wildly);
  - **the eye** is a soft wide glow, brightness capped by `room_eye_cap` (0.6) and saturating, colour mixed from the nebula (never white). `eye_soft = 1` gives the same soft eye to an object-space surface (the hall's pillars and doors use it);
  - `room_flat` (0.85): the glass's angle (Fresnel dimming, mirror) no longer dims the space behind it, so a floor seen at a slant is as bright as the wall (without it the floor drew a horizon at the wall foot); gloss, reflection, rim and scuffs are otherwise as before;
  - `room_star_depth` (4): the star layers' distances are 4x, so the near layers' stars stay small.
- `materials/void_room.tres` (new, from `tools/make_void_room_materials.py`): the ONE material of the floor ring, the two wall halves, the ceiling and the boss step (room mode, pattern_scale 2.4, one palette, lattice 0.09, rim 0.12, vortex at the boss step). The old per-surface `void_room_wall/floor/ceiling/step.tres` are deleted. Pillars and the door keep `void_room_indigo/violet/teal.tres` (object mode, own colours, `eye_soft`).
- `scripts/dungeon/void_room.gd`: surfaces use the shared material; no per-mesh seeds or vortex; `set_pull()` writes `room_pull` on the shared material (+ accents through VoidPull as before); `spin` integrated here; `room_material()`, `vortex_centre()`; the shared material is reset to a calm state when a hall loads (it is a cached resource); the stone fight floor and its edge no longer cast shadows (the disc shadowed itself under the spot: a dark ellipse in the middle of the floor).
- Door edge: `scripts/dungeon/void_door.gd` + `void_room_geometry.gd door_trim()` + new `shaders/materials/void_door_glow.gdshader`: the hard white line is now an additive gradient (UV 0..1 across a band 0.3 m onto the frame and 0.9 m into the opening), peak capped at 0.5 (never white), unshaded, no depth write. Both doors (hub and hall) use it.
- `tests/test_void_room.gd`: now checks the shared room material and room mode on all 5 surfaces, pillars/door in object mode, one pattern scale, no per-mesh seeds, one vortex centre over the boss step, `space_mode` default 0, `void_glass_test.tscn` still in object mode, pull reaches the room material and the accents and lets go, spin grows, the door glow is a capped gradient with a 0..1 UV. (65 checks, all pass.)
- New tools/pictures scripts: `scenes/dungeon/void_room_r2_shots.gd` (entrance, corners, 8-frame turn, pull, timing, hub door, seam sets, sphere reference), `tools/seam_analysis.py`, `tools/seam_pair_compare.py`. `shaders/materials/README_void_glass.md` has a Room mode section.
- Draw calls: still 12 glass meshes = 12 draws (the five hall surfaces are still five meshes; they share one material but Forward+ does not merge them). Merging them into one mesh would give 8 draws; left for the merge helper (collision comes from the two wall meshes).

## The seam test (numbers)
All pictures from the software OpenGL renderer (no GPU here).
1. **Exact test, hall vs one seamless sphere** (`tools/seam_pair_compare.py`): the hall's surfaces and an inside-out sphere wearing the same material (parallax, lattice, dust, scuffs, rim and mirror switched off so only the sky is left), same cameras. Where they agree there is no seam anywhere in the view. Share of pixels within 0.02 (of full scale), median difference 0 in every view:
   - `floor_6`: 97.7% within 0.02, p95 0.0078
   - `floor_m8`: 97.7% within 0.02, p95 0.0078
   - `ceiling_6`: 95.4% within 0.02, p95 0.0157
   - `ceiling_m8`: 89.5% within 0.02, p95 0.149
   - `floor45_9`: 97.7% within 0.02, p95 0.0039
   - `entrance`: 78.7% within 0.02, p95 0.3882 (whole picture, pillars and stone floor included: those are object-space accents and cannot agree)
   - `east`: 60.3% within 0.02, p95 0.5098 (whole picture, pillars and stone floor included: those are object-space accents and cannot agree)
   - `up`: 96.0% within 0.02, p95 0.0078 (whole picture, pillars and stone floor included: those are object-space accents and cannot agree)
   The leftover ~2% is spread evenly over all rows (star edges); no spike at the seam row.
2. **The strips test as asked** (a 40 px strip each side of the seam, mean colour and star density):
   - `corner_floor`: mean luminance below/above 0.898, star density below/above 0.611 (366 vs 599 star pixels)
   - `corner_floor45`: mean luminance below/above 1.03, star density below/above 0.932 (345 vs 370 star pixels)
   - `corner_ceiling`: mean luminance below/above 1.064, star density below/above 1.21 (334 vs 276 star pixels)
   - five spots along the wall, summed (all_floor_corners): luminance 0.807, star density 0.779
   - five spots along the wall, summed (all_ceiling_corners): luminance 1.048, star density 0.815
   **These do not meet "within 10%"** (the 45-degree view does: 1.03 and 0.93; the eye-height views are off by 20-40%). Why that is the sky and not a seam: the same strips on the seamless sphere give 0.93 / 0.69 (star density, floor / ceiling sets), and the hall gives 0.78 / 0.82, so a seamless sky already varies by that much between two strips a few degrees apart (the star shells are cubic cell grids cut by a sphere, the milky band modulates star brightness), and a 40 px strip holds only a few hundred star pixels. The exact test above is the one to judge by. Negative control: with round 1's look put back (own scale and seed per surface) the same strips give density ratios 0.11 / 0.22 / 0.41 and mean luminance 0.43-0.71.
3. **360 turn from the fight floor centre**: `previews/void_room_r2_turn_strip.png` (8 frames, 45 degrees apart): one nebula and one star field flowing round the walls, corners and ceiling join with no change of galaxy; the glass door (a door is an accent) appears in frames 5-7.

## Cost (pixel cost before and after)
- Texture reads: 0 before, 0 after (all procedural noise).
- Per pixel, same work in both modes: 2 surface noises, 2 nebula noises, 3 star layers, the deep stars, the core lattice (about 6 hashes); room mode swaps the refraction for nothing, adds 3 varyings (world position, normal, camera), one extra rotation per pixel (two more only while pulled) and one `fwidth(rd)`.
- Measured frame time of the hall at 1280x720 in software GL, three set-ups switched back and forth inside one process, 4 rounds each (a shared 2-core machine, so only the medians mean anything): round 1's shader and materials 772 ms, new shader in object mode 829 ms, room mode 824 ms (`previews/r6/seams_ab.json`). So the new shader costs about 7% more than round 1's on this CPU renderer, and room mode costs the same as object mode. Not measured on a GPU: the extra work is a few ALU operations behind a uniform branch, which a GPU executes for free per draw; check on Tyler's RTX in Forward+.

## Look notes and what is weak
- Lattice (core) lowered to 0.09: at 0.16 the amber lines read as scribble at 15-20 m. Kept faint so its lines can be seen crossing corners.
- Pull: one swirl around the boss step; the soft eye shows where the room's centre point is behind the far wall; the six pillars and the door still swirl around their own centres (object-space accents, now with a soft eye too).
- Weak: only seen in a software render (no bloom, no real sky reflection); the stars are white discs that read busy at the nearest layer; motion (flow while walking, spin) never seen live; the vortex centre sits over the boss step: when the camera is within about a metre of it the swirl axis jumps (nobody stands in the boss's chest, but a flying camera could); draw calls not merged; the hub door's opening is a flat pane (a slab, not a silhouette arch from some angles, unchanged from round 1).


## ROUND 2, part 2 (Tyler, 9:35 pm): the floor is part of the void too
Every change:
- `scripts/dungeon/void_room.gd`: the stone fight-floor disc and its blue edge line are **gone**. The old floor ring mesh is now `GlassFloor`, one continuous floor (inner radius 0) wearing the shared `void_room.tres` in room mode, so the stars carry under the player's feet and round into the walls. Collision is unchanged (the same flat box, top at y 0); the player's ground contact is as before.
- The fight area is marked with light, not a material: `FightRing` (a 1 m wide additive band centred on radius 12 where the disc's edge was; `void_door_glow.gdshader`, brightness capped at 0.5, no hard white) and `StepEdge1/2` (the same light along the front edge of both boss-step tiers, violet).
- `shaders/materials/void_glass.gdshader`: room-mode **floor lattice**. `floor_lattice` (0..1, default 0.35), `floor_radius` (12), `floor_lattice_color`. A 2 m grid and rings every 3 m, in world space, 0.25 m under the glass, on up-facing surfaces inside the fight radius, fading out toward the ring's edge; lines thinner than a pixel fade (no shimmer). No texture reads. `void_room.tres` (from `tools/make_void_room_materials.py`) carries 0.35 and 12.
- Tuning on Tyler's GPU: in god mode (G to fly) **L** (v4.0: now **H**; L is the skill book) steps the lattice 0 / 0.35 / 0.7 / 1 (a flash says which); `room.set_floor_lattice(x)` does the same from code. The god-mode help line in the hall now reads "V: room pull, L: floor lattice".
- **Contact glow** (`ContactGlow`): the dark glass shows no cast shadow, so a soft pool of light (radius 2 m, cap 0.85, brightest underfoot) follows the player's x/z at the feet and hides while flying high in god mode.
- `tests/test_void_room.gd`: 72 checks, all pass: no stone disc; the floor is the shared room material in room mode and its mesh covers six spots across the fight area including the middle; `floor_lattice` exists in the shader and the material with 0.35; `set_floor_lattice` reaches the material; the ring is a capped soft band 25 m across; both step tiers are edged; god mode's L steps 0.7, 1, 0, 0.35; the contact glow follows the player.
- `scenes/dungeon/void_room_r2_shots.gd`: new `--only=floor` pictures; `PURE_SKY` switches the lattice off for the sphere comparison.
- Pictures (1280x720, software GL): `previews/final_r2/` (entrance, corners, pull, hub door, `r2_floor_standing*.png`, `r2_floor_feet_down.png`, `r2_floor_ring_edge.png`, `r2_floor_boss_step.png`, `r2_floor_lattice_0.png`/`_10.png` for the tuning range), `previews/void_room_r2_turn_strip.png`, and `previews/void_room_r2_sheet.png` (round 1's entrance beside round 2's). Older pictures of the stone-disc version moved to `previews/final_r2_stale_r2a/`.
- Seam numbers redone on the new floor (`previews/r9`): hall against one seamless sphere, share of pixels within 0.02: floor_6 97.8%, floor_m8 97.7%, floor45_9 97.7% (clear box), ceiling_6 95.3%, ceiling_m8 89.5%; whole-picture `entrance` 87.1% (was 78.7% with the stone disc), `east` 90.5% (was 60.3%), `up` 96.0%; median difference 0 everywhere. The strip test is unchanged by the floor (its seams lie outside the fight area): 45-degree floor corner star density 1.00 and luminance 1.07 (within 10%); the eye-height strips still miss 10% (0.61 / 1.33), for the reason given above (a few hundred star pixels per strip); the sphere comparison is the number to judge by.
- Cost: the lattice adds one branch (up-facing room surfaces only, inside the fight radius) with about two `fract`/`fwidth` pairs; frame time at 1280x720 in software GL 764 ms for the entrance view (round 1 measured 772 ms, same machine, noisy), 0 texture reads.

What is weak / only seen in a stand-in: all pictures are software GL (no bloom, no real reflection); the contact glow is subtle on the already-bright floor and the giant stands on it as a dark shape; the lattice at 0.35 is clearly visible at eye height (it may want 0.2 on a real GPU: use L); the near star layer's white discs still read busy over the floor; the step edge reads as a thin line at grazing angles; walking and the swirl in motion were never seen live.
