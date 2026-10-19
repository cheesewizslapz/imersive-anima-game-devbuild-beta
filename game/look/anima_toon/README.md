# Anima toon look

The anime look as Godot shaders (Claude, Oct 11, 2026; Tyler's decision: the look lives in Godot, Blender sends flat colours, names and tags). **Opt-in per piece or per world**: the game has no single style, so nothing here changes a piece unless it's asked to.

## What's here

| File | What it is |
|---|---|
| `toon_light.gdshaderinc` | The shared band logic every toon shader uses. Change the look here once and everything follows. The sun keeps the cool shadow band everywhere it reaches; lamps (omni and spot lights) only light what faces them, and their glow fades smoothly to nothing at the light's range edge and outside a spot's cone. `toon_edge_width` sets how soft every band edge is (fixed width, default 0.02). |
| `toon.gdshader` | Toon material: flat colour lit in bands (default 2: lit and shadow), cool shadow tint, rim light, optional hard highlight, glow. |
| `toon_outline.gdshader` | Ink outline (inverted hull) for a toon material's Next Pass. Same width on screen; fades out with distance. |
| `toon_foliage.gdshader` | Cut-out leaves in toon bands that sway in the shared wind and bend away from the player. `plant_base` is the height that stays still (the plant's foot) and `plant_height` how tall it is; tick `sway_hang` for hanging plants (top still, bottom sways). The import rules set all three. |
| `toon_default.tres`, `toon_outline_default.tres`, `toon_foliage_default.tres` | Ready materials to copy. The import rules start from `toon_default.tres`. |
| `anime_environment.tres` | Shared lighting setup: Linear tonemap (flat colours stay as painted), only things brighter than 1.0 glow, no screen-space effects that dirty flat colour. |
| `shader_globals_driver.gd` | Add one to a scene. Feeds the shared values: our own clock (`anima_time`), `player_pos`, `night_amount` (from the garage's DayNight), wind. |
| `plant_patch.gd` | Plants as data: one plant drawn many times in one go, placed from a JSON list or a seeded scatter. Nothing baked into the scene (the generated MultiMesh is never saved into the .tscn). JSON rows need 5 numbers; shorter rows are skipped with one warning. |
| `toon_bake.gd` | Toon-aware VoxelGI bake. VoxelGI only understands Godot's standard material, so it would treat toon pieces as plain white with no glow; this bakes with look-alike twins, then swaps back. |
| `meshes/fern_cards.tres`, `textures/leaf_card.png` | Test fern (Claude-made, no licence attached). |

## Quick use

- **Toon a piece by hand:** set its material to a copy of `toon_default.tres` and change `albedo`. No outline: clear Next Pass.
- **Toon a piece from Blender:** tag it `look = toon` (see `addons/anima_import_rules/README.md`).
- **Bounce light (VoxelGI) with toon pieces:** in a script, `AnimaToonBake.bake_voxelgi($VoxelGI, self)` instead of the Bake button.
- **Moving to a new Godot project:** copy this folder and `addons/anima_import_rules`, then add the shader globals `anima_time`, `player_pos`, `night_amount`, `wind_strength`, `wind_dir` (Project Settings > Globals > Shader Globals). The foliage shader needs them **declared in Project Settings**: a shader that loads without them fails to compile, and the driver adding them at runtime cannot fix that.

## Settings this look expects (set in the garage Oct 11)

MSAA 3D 4x (crisp ink lines), no TAA, Jolt physics. Test it: open `scenes/look_test/look_test.tscn` and press F6; it saves pictures and frame times to `scenes/look_test/captures/` and closes itself.
