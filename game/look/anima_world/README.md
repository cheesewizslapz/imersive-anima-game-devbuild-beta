# Anima world look: sky, water, ground, grass

The planet's outdoor shaders in the anime look (Claude, Oct 11, 2026). They sit next to `look/anima_toon/` and follow the same rules: flat painted colours, light in 2 flat bands, our own clock (`anima_time`) instead of Godot's `TIME`. **Opt-in**: nothing here changes a scene unless you put it there.

Words used below:
- **shader**: a small program the graphics card runs to colour every pixel.
- **uniform / parameter**: a setting on a shader you can change in the Inspector.
- **shader globals**: values every shader can read at once (`anima_time`, `night_amount`, `player_pos`, `wind_strength`, `wind_dir`), fed each frame by `look/anima_toon/shader_globals_driver.gd`.
- **MultiMesh**: one mesh drawn thousands of times in one go (cheap grass).
- **triplanar**: painting a texture from 3 sides at once, so cliffs never get stretched.

## Files

| File | What it is |
|---|---|
| `alien_sky.gdshader` | The painted sky: gradient, puffy cel clouds, ringed planet, 2 moons, sun; stars, aurora and glowing planet at night. |
| `alien_sky.tres` | Sky resource with the sky material inside (radiance size 32, the smallest). |
| `anime_world_environment.tres` | World environment that uses the sky. Same settings as the anime environment (Linear tonemap, glow threshold 1.0, bloom 0, flat ambient colour, no SSAO/SSR/SDFGI) plus a light distance haze (depth fog). |
| `world_mood.gd` | Keeps ambient light, haze colour and (optionally) the sun in step with day/night. Add one per world scene. |
| `toon_water.gdshader` | Water for oceans, lakes and rivers. |
| `water_ocean.tres`, `water_lake.tres`, `water_river.tres` | Ready water materials. |
| `toon_terrain.gdshader` | Painted ground for any terrain mesh. |
| `terrain3d_toon.gdshader` | The same painted ground for the Terrain3D add-on (shader override). |
| `anima_terrain_paint.gdshaderinc` | The ground colouring shared by both terrain shaders (change the look here once). |
| `terrain_jungle.tres`, `terrain_generic.tres` | Ready ground materials. |
| `toon_grass.gdshader` | Anime grass blades for a MultiMesh. |
| `grass_jungle.tres`, `grass_generic.tres` | Ready grass materials matched to the two ground presets. |
| `grass_blade_mesh.gd` | Makes grass blade / tuft meshes in code (`AnimaGrassBlade`). |
| `grass_field.gd` | Scatters grass over a terrain mesh (`AnimaGrassField`, has a Rebuild button). |
| `anima_world_noise.gdshaderinc`, `anima_world_light.gdshaderinc` | Shared noise and toon-band helpers (the light one has no `fwidth()` inside `light()`). |

## Quick start (a new outdoor scene)

1. WorldEnvironment > Environment = `anime_world_environment.tres`.
2. Add a DirectionalLight3D (the sun; the sky reads its direction) with shadows on.
3. Add a Node with `look/anima_toon/shader_globals_driver.gd` and a Node with `world_mood.gd` (set its `sun`, tick `drive_sun` if nothing else controls the sun).
4. Ground: a MeshInstance3D with `terrain_jungle.tres` (or `terrain_generic.tres`) as Material Override. Set `water_level` to your sea height.
5. Water: a big PlaneMesh at the sea height with `water_ocean.tres`. Lakes: a flat mesh with `water_lake.tres`. Rivers: a strip mesh with `water_river.tres` (see below).
6. Grass: a MultiMeshInstance3D with `grass_field.gd`, point `terrain` at the ground, Material Override = the matching grass preset, press **Rebuild** in the Inspector, save.

Night: set `night_amount` (0 day .. 1 night) through the driver (`night_override`, or a day/night node with a `mood` value). The sky, clouds, stars, aurora and planet change by themselves; `world_mood.gd` does the ambient light, haze and sun.

## alien_sky.gdshader

**What you see:** vivid blue gradient with a soft bright horizon; a ring of big cumulus clouds near the horizon and small puffs higher up, each a union of round puffs on a flat base, shaded in 3 flat tones (lit top, pale-blue undersides, a flat shaded strip along the base); they drift slowly on `anima_time`. A large ringed planet (violet / teal / pale bands, a lit crescent, the ring's shadow across the ball and the ball's shadow on the ring). Two small moons with craters. The sun disc (bright enough to glow) with a soft halo. At night: deep violet-blue, twinkling stars (a few with 4-point sparkles), a soft green-to-violet aurora, moonlit cloud edges, and the planet and moons glow (above 1.0, so the environment's glow catches them).

**Main parameters** (Inspector, grouped):
- *day_sky / night_sky*: zenith, mid, horizon and "below" colours. `horizon_reach` = how high the bright horizon climbs. Keep the "below" colours equal to the haze (fog) colours of `world_mood.gd` so the far sea melts into the sky.
- *sun*: `sun_size_deg`, `sun_energy` (above 1 blooms), halo. Direction comes from the first DirectionalLight3D.
- *clouds*: `cloud_coverage` (share of cells with a cloud), `cloud_size` (keep at or below 1.3: bigger clouds get clipped at cell edges), `cloud_tower` (height), `cloud_drift` (radians per second), `cloud_seed` (reshuffle), `cloud_high_coverage`, the 3 day tones and 3 night tones plus `cloud_night_rim`, `cloud_band_lit` / `cloud_band_shadow` (where the tone steps fall), `cloud_puff_shade` (shaded undersides), `cloud_base_shade`, `cloud_haze` (low clouds fade into the horizon).
- *planet*: `planet_direction` (where it hangs), `planet_size_deg`, band colours and `planet_band_freq`, `planet_light_angle_deg` and `planet_phase` (which side is lit and how thick the crescent is: art-directed, not tied to the sun, so it always looks good), `planet_day_fade` / `planet_day_dark_fade` (daylight washes the ball; the unlit side almost disappears by day like a daytime moon), `planet_night_glow`, halo, ring colours, `ring_inner` / `ring_outer` (in planet radii), `ring_open_deg` (0 edge-on .. 90 face-on), `ring_roll_deg`.
- *moons*: direction, size, colour for each.
- *stars*: `star_density`, `star_brightness`, `star_twinkle_speed`, 2 tints.
- *aurora*: 2 colours, strength, compass direction, span, elevation, height.

**Cost:** the lighting cubemap (used for reflections) only draws the gradient (`AT_CUBEMAP_PASS`), at the smallest size (32). The soft aurora is drawn in the half-resolution pass (`AT_HALF_RES_PASS`) and read back with `HALF_RES_COLOR`. Clouds, planet, moons and stars stay full resolution because their edges must be crisp, but each skips work early: clouds only test the 3 nearest cloud cells (9 puffs each) and only in their height band, the planet and moons only do work inside their own patch of sky, stars test one cell per layer. No textures. The shader deliberately does not read `TIME` (reading it makes Godot redraw the lighting cubemap every frame), so **in the editor, where nothing feeds `anima_time`, the clouds stand still.** Not measured on a real GPU yet (this machine only has a software renderer).

## toon_water.gdshader

**What you see:** flat painted depth bands (cyan shallows, mid teal-blue, deep blue-violet) with wavy edges; see-through in the shallows; a solid foam line at the shore plus 2 broken foam lines rolling in; 2-tone highlight streaks (a lighter water tone and white) that drift with the flow; gentle up-and-down waves; flat toon light, hard sun sparkles; a painted sky colour at grazing angles (glows a little at night).

**How it measures:** water depth comes from the depth texture (what is already drawn behind the water). Foam distances are in **metres from the shore**: depth divided by how steeply the bed drops (measured on screen), so foam lines stay thin on flat beaches and on steep banks alike.

**Main parameters:**
- *colour*: `shallow_color`, `mid_color`, `deep_color`, `shallow_depth` / `deep_depth` (metres), `band_wobble`, `shallow_alpha`, `clear_depth` (metres until opaque), `reflect_color` / `reflect_night_color` / `reflect_amount`.
- *foam*: `foam_width` (m), `foam_wave_reach` (m from shore where rolling lines start), `foam_wave_speed`, `foam_line_width` (m; 0 = none, for rivers), `foam_break` (gaps), `foam_min_slope` (keeps very flat shelves from foaming far out), `foam_max_depth` (no foam in deep water; stops lines at sudden drops such as a mesh edge).
- *waves*: `wave_height`, `wave_length`, `wave_speed` (vertex waves; mesh needs vertices closer than about a quarter of the wave length), highlight colours, `highlight_scale`, `highlight_amount`, `highlight_dashes`, `streak_stretch` (>1 along the flow), `highlight_fade_distance`, `flow_direction`, `flow_speed`, `flow_along_uv`, `ripple_strength`, `glint_amount`, `glint_size`.

**Rivers:** give the strip mesh UVs in metres, UV.x across the river and UV.y downstream, and tick `flow_along_uv` (the preset does). `demo/make_island.gd` has a river-strip builder (`_river_mesh`).

**Cost:** one depth read and about 5 small noise lookups per pixel; it is transparent, so keep water layers from stacking (overlapping water draws twice). No screen copy (no refraction), no reflection probes. Needs a depth prepass (on by default in Forward+).

## toon_terrain.gdshader (and anima_terrain_paint.gdshaderinc)

**What you see:** colour from height and steepness, in flat steps with painted wobbly borders: underwater tint, wet sand strip, dry sand, grass in 3 tones (painted blotches), optional teal and magenta moss blotches, a "high" colour further up, rock on steep slopes (triplanar painted plates plus ledge lines), snow on high gentle ground. A dark grass rim where the ground tips over into rock. Flat toon light, cool tinted shadows. No ink outline (ground should not carry one).

**Main parameters:** *heights* (`water_level`, `sand_height`, `wet_sand_height`, `rock_slope` 0 flat .. 1 vertical, `high_height`, `snow_height`, `snow_max_slope`, `edge_wobble`), *colours* (all the zone colours, `cliff_rim`), *patches* (`patch_scale`, `patch_dark`, `patch_light`, the 2 moss colours and amounts, `moss_scale`), *rock* (`rock_plate_scale`, `strata_spacing`, optional `rock_texture` + `rock_texture_scale`, mapped triplanar), *biome_map* (`biome_map_mode`: Off / World XZ / Equirect for a round planet; the map's colour replaces the grass colour and the dark/light blotches keep their relation to it; World XZ uses `biome_map_origin` and `biome_map_size` in metres), *round_world* (`spherical_world`, `planet_center`, `planet_radius`: "up" and height then come from the planet's centre, and blotches use 3D noise so nothing pinches at the poles).

**Presets:** `terrain_jungle.tres` (deep green / lime ground, teal and magenta moss, mossy slate rock, no snow); `terrain_generic.tres` (greener-yellow grass, dry high ground from 22 m, snow from 40 m).

**Cost:** about 9 small noise lookups per pixel, no textures unless you add the optional ones. The mesh needs normals; smoother normals (worked out over 2 cells, like the demo) give cleaner rock borders.

## terrain3d_toon.gdshader (Terrain3D add-on 1.0.x)

The same painted ground on Terrain3D, keeping Terrain3D's own height, region, LOD-blending (geomorph) and hole logic (copied from its MIT-licensed example shaders). Terrain3D's painted colour map (its Color tool) tints the ground, so biomes can be painted by hand.

How to use:
1. Keep this folder at `res://look/anima_world/` (Terrain3D compiles the override from its text, so the `#include` lines are full `res://` paths).
2. Terrain3D node > Material > **Shader Override Enabled** on, **Shader Override** = `terrain3d_toon.gdshader`. The anima settings appear under the material's shader parameters (or set them in code with `material.set_shader_param("grass_color", ...)`).
3. Material > Debug Views > **Show Checkered off**, and give Terrain3D's Assets at least one texture (any; the toon shader never samples it). With no textures Terrain3D turns its checkerboard on, and that overwrites the toon colour.
4. If your sea plane sits at height 0, set Material > World Background to None, or Terrain3D's flat background plane fights with the water.

Tested here at runtime (headless, software renderer, Terrain3D 1.0.2): it compiles with Terrain3D's injected editor code (brush decal, grids) and renders an island with sand, grass blotches, moss, rock, snow and a painted colour-map patch (`previews/terrain3d_toon_*.png`). Its out-of-range reads are guarded (outside any region it reads flat ground), which also stopped a crash: Terrain3D's stock shaders crash this software renderer, ours does not. Not yet tried in the editor with its brushes.

## toon_grass.gdshader, grass_blade_mesh.gd, grass_field.gd

**What you see:** each blade is 2 flat tones (root and tip, crisp step at `tip_start`), lit like the ground under it (normals face up). A steady sway plus gust waves that roll across the field (their tips catch the light), using `wind_strength` / `wind_dir`. Blades bend away from `player_pos`. With `match_ground` on, each clump's root takes the exact painted blotch colour of the ground it stands on, and blades hide on the moss blotches.

**Blades:** `AnimaGrassBlade.clump(blades, radius, height, width, segments, curve, height_jitter, seed)` returns a tuft mesh; `AnimaGrassBlade.blade(...)` a single blade. UV.y is 0 at the root and 1 at the tip; any mesh that follows that rule works with the shader.

**Field:** `AnimaGrassField` (on a MultiMeshInstance3D): `terrain`, `density` (clumps per m²), `max_count`, `min_height` / `max_height`, `max_slope`, `area`, `seed`, blade settings, `copy_ground_colours`, Rebuild button, `build_on_ready`. Static `scatter(...)` and `match_terrain(...)` work from any script. Note: MultiMesh data only survives with a real renderer, so build grass in the editor or a windowed run, not in a `--headless` script.

**Main parameters:** `root_color`, `tip_color`, `tip_start`, `colour_jitter`, `gust_color`, `gust_highlight`, `normal_up_blend`; *match_ground* (ground colours, patch settings, `tip_lift`, `tip_tint`, moss amounts: copy them from the terrain material, the field's `copy_ground_colours` does it); *motion* (`sway_amount`, `sway_speed`, `gust_amount`, `gust_scale`, `gust_speed`, `push_radius`, `push_amount`); *distance* (`fade_start`, `fade_end`: blades shrink to nothing so far grass costs no pixels and never flickers).

**Cost:** vertex work only (a few noise lookups per vertex for the ground match), almost nothing per pixel. Tufts of 6 blades x 2 segments = 18 triangles. The island demo has 7,293 tufts (about 131k triangles), the meadow 12,000 (about 216k). Grass does not cast shadows (receives them). Possible saving later: work the clump colour out once at scatter time and pass it as per-instance data, instead of per vertex.

## world_mood.gd

Lerps the environment's ambient colour/energy, haze colour and optionally a sun between day and night settings, from the same night value the shader globals get (it asks the scene's ShaderGlobalsDriver, or a `night_source` node with a `mood` value). It also holds the background brightness at 1, because the sky already does its own night (otherwise night would be dimmed twice).
