# Void glass v1 (voidglass, Oct 12, 2026)

A test material only: glossy smoked-black glass you look *into* and see a galaxy, with a pull as the player comes close.
Nothing is placed in the world. Built in `proj/` (a copy of v3.1). Contact sheet: `previews/void_sheet.png`.

## The three layers (each has its own strength in the one material)

| Layer | What you see | Main controls |
|---|---|---|
| 1. Surface | near-black obsidian with toon light bands, a hard sun highlight, sharp sky reflection (the real sky in Forward+ plus a painted sky/ground mirror line), fresnel rim glow, faint dust on top faces, small scuffs and micro-scratches | `glass_tint`, `reflection`, `gloss`, `rim_color`, `rim_glow`, `rim_power`, `scuff_amount`, `dust_amount` |
| 2. Core | matte black angular blocks floating a little behind the glass (parallax), their edges traced by thin conduit lines with crystal-node studs that pulse slowly | `core_amount` (0 = off), `core_depth`, `core_cell`, `core_fill`, `core_line_color`, `line_glow`, `node_color`, `node_glow` |
| 3. Galaxy | a drifting nebula with filaments and a faint milky band at "infinite" depth, a deep star field, and 3 star layers at different depths that slowly flow toward the surface; stars twinkle | `galaxy_amount`, `nebula_a`/`nebula_b`, `nebula_amount`, `star_tint`, `star_amount`, `star_density`, `galaxy_depth`, `drift`, `twinkle` |
| Pull | as the player nears: the galaxy zooms toward the object's centre and swirls faster, a small round bright "eye" opens there, deep stars leave streaks into it, the star layers stream in, the surface ripples faintly, the rim brightens | per-instance `pull` (0..1, set by `VoidPull`), `pull_swirl`, `pull_zoom`, `pull_flow`, `ripple_amount` |

Three ready materials: `materials/void_glass.tres` (indigo galaxy, amber nodes), `void_glass_violet.tres` (deep violet),
`void_glass_teal.tres` (teal-blue). All keep the toon ink outline in Next Pass.

## Put it on any mesh

1. Set the mesh's surface material (or Material Override) to one of the three `.tres` files. No UVs needed: the pattern
   lives in the mesh's own space, so it stays put when the object moves or turns.
2. Set `pattern_scale` (metres per pattern unit) on a copy of the material if the size feels wrong: about 0.5 for
   pebbles, 1 for rocks and pillars (default), 1.5 to 2 for 10 m trunks.
3. Optional pull: add a `VoidPull` node (`scripts/materials/void_pull.gd`) as a child of the mesh (or of a parent; it then
   drives every mesh under it). It finds the player by group `player`, and sets `pull`, the vortex centre and a
   pattern `seed` per instance (from the node path, or `pattern_seed`), so the shared material is never copied and
   copies of one mesh show different cores. Settings: `radius` 12 m, `full_at` 1.5 m, `ease_speed`, `pattern_seed`.
   With no VoidPull the material simply stays at pull 0, which is the resting look.
4. It needs the shader globals `anima_time` and `night_amount` (both declared in this project; the hub's
   ShaderGlobals and DayNight feed them). In another project, declare them first.

## Cost (per pixel, read from the shader)

- **Texture reads: 0** of our own (all procedural). Godot adds its usual ones: the sky reflection lookup and the sun's
  shadow map. **No screen-space reads.**
- **Close up (under `detail_far`, 45 m):** about 44 small hashes (two-thirds of them in 4 value-noise calls: dust,
  scuffs, 2 nebula), 4 star lookups, the core lattice (6 hashes), refract, 3 `fwidth`; roughly 650-750 simple ALU ops.
  While pulling: +2 star lookups (streaks), only on the one object being approached.
- **Far (past 45 m):** core and flowing star layers are skipped; about 400 ops.
- Vertex: one 4x4 inverse per vertex (cheap; done in the vertex stage, not per pixel).
- Cost goes with screen area covered, not with how many objects wear it. On an RTX 4060 laptop a full 1080p screen of it
  is an estimated 0.3-0.5 ms; scattered rocks and trunks cost a small part of that. **Not measured on that card**:
  this machine has no GPU.
- VoidPull: when the player is far it checks a distance 4 times a second and nothing else; it eases each frame only
  inside its 12 m radius.

## Test

- `tests/test_void_glass.gd` (also in `tests/run_all.sh`, one line): the 3 materials load and the shader compiles with
  all its layer controls (a failed compile leaves no uniforms); they go on a box, a sphere and a hub tree trunk with
  per-instance pull; each object gets its own pattern seed; VoidPull stays at 0 far away, rises to 1 at 0.5 m, about 0.5 at 6.75 m, falls when backing off,
  drops to 0 when leaving, and only pulls the object being approached; the test scene has all three pieces wired.
  The run_all line also fails on any SHADER ERROR/WARNING or SCRIPT ERROR in its log.
- `scenes/tests/void_glass_test.tscn`: a hub lantern-twist tree with its trunk in teal void glass, a 4 m hex pillar
  (default) and a medium rock (violet), in the hub's sky, sun and day/night rig. F6: the camera glides in and out of
  each piece so the pull rises and falls; N flips day and night.
- Pictures: `scenes/tests/void_glass_shots.gd` (`xvfb-run -a godot --rendering-driver vulkan --resolution 640x360
  --path proj --script res://scenes/tests/void_glass_shots.gd -- --out=<dir>`), sheet by `make_sheet.py`.

## What's weak

- The pictures come from Godot's software **Compatibility (OpenGL)** renderer: this machine has no Vulkan, so the
  real sky reflection and the glow (bloom) of Forward+ are not in them. On Tyler's PC the glass should look a bit
  shinier and the nodes and eye should bloom. Look at it once in Forward+ before deciding.
- Motion (swirl, flow, twinkle, ripple) was only seen in stills. The F6 tour in the test scene shows it moving.
- The core layout is random per position: on a slim object one black block can cover half a face (see the pillar).
  `core_fill` and `core_cell` tune it; it is not art-directed.
- Copies of the same mesh show the same core layout **unless** they carry a VoidPull (which gives each its own seed).
  Plain copies with no script all use seed 0.
- Rounded shapes (the rock) pick up a lot of rim and reflection, so the violet rock reads glossier and less black than
  the pillar.
- `pattern_scale` is per material, not per object.
- Hex pillar: the ink outline has small gaps at hard corners (a known limit of the outline shader with split normals).

## What's next (toward a material library)

1. Per-instance `pattern_scale` (an instance uniform like `seed`), so size follows the object; let the placer set
   `seed` too, so copies differ without needing a VoidPull.
2. A `MaterialLibrary` resource: entries of {material, tags such as flora/creature/monster/stone, weight, scale range,
   colour variants}; `roll(seed, tags)` returns a material plus its per-instance settings. Void glass is the first entry.
3. Generalise `VoidPull` into a proximity driver for any library material with a `pull` instance uniform.
4. Move the 2 nebula noise calls to one small 3D noise texture (saves about 30% of the ALU), and check the cost in
   Forward+ on the RTX 4060 with 50 rocks in view.
5. A hand-placed "core shape" option (a box or slab mask in mesh space) for hero pieces, so the inner block is designed,
   not random.

## Files (all new except one line in run_all.sh)

In `proj/`:
- `shaders/materials/void_glass.gdshader`: the material shader (3 layers, pull, LOD)
- `shaders/materials/README_void_glass.md`: this README, next to the shader
- `materials/void_glass.tres`, `materials/void_glass_violet.tres`, `materials/void_glass_teal.tres`
- `scripts/materials/void_pull.gd`: `VoidPull`, per-instance pull from the player's distance
- `scenes/tests/void_glass_test.tscn` + `void_glass_test.gd`: the test scene with its F6 tour
- `scenes/tests/void_glass_shots.gd`: renders the preview pictures
- `tests/test_void_glass.gd`; `tests/run_all.sh`: +1 line (the v3.1 copy is `run_all.sh.v3_1.bak` in this folder)

In this folder: `README.md`, `PROGRESS.md`, `FINAL.md`, `make_sheet.py`, `previews/void_sheet.png`,
`previews/final/*.png` (18 pictures, = round 9), earlier rounds `previews/r1`..`r9`, logs (`shots_r*.log`,
`test*.log`, `run_all.log` + `test_results.txt` = final full run; `*_run1` = the first full run).


## Room mode (voidroom round 2, Oct 12)

`space_mode = 1` makes the material look up its deep layers from the world-space view ray (a sky seen through a window) and its core from world coordinates, ignoring `seed` and `vortex_centre`, so every surface of one hall that wears the same material shows one continuous space. The pull is the material's own `room_pull` around `room_vortex`, turned by `room_spin` (added up by the script). Uniforms: `room_parallax`, `room_vortex`, `room_pull`, `room_spin`, `room_eye_cap`, `room_flat`, `room_star_depth`; `eye_soft` gives an object-space surface the soft capped eye. Default `space_mode = 0` is unchanged. Details and the seam test: `README_void_room.md`.

### Room mode: floor lattice (voidroom round 2, part 2)
`floor_lattice` (0..1, default 0.35), `floor_radius` (12 m) and `floor_lattice_color`: in room mode a faint world-space grid (2 m) and rings (3 m) 0.25 m under up-facing glass inside the radius, fading toward its edge, so footing and distance read on a glass floor. 0 switches it off. The void hall's god mode steps it with L.
