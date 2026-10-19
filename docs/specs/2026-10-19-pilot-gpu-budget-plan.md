# Pilot GPU budget plan (woodland pilot)
Status: plan only. Written from reading code; nothing here was run. Every cost below is a **suspect** until the measurement step confirms it.

## Problem
Measured (checkpoint 28 journal): GPU median 24.8–26.4 ms at the axe spot, 29.7–29.8 ms at the pick spot, through the follow camera, 1600x900, vsync off, laptop RTX 4060. Budget (studio/PLAYBOOK.md §9): GPU under 12 ms in busy scenes. We need to remove roughly 14–18 ms, about 55–60%.

Player-facing goal: the woodland holds a steady 60 fps on the target card while looking the same at play distance.
Done = GPU median under 12 ms at both gathering spots and along the 17-target walk, measured with the GPU timer, with before/after screenshots from the same cameras that a reviewer cannot tell apart at follow-camera distance.

## Files read
`pilot/project.godot`, `pilot/scripts/pilot.gd` (whole file), `studio/PLAYBOOK.md`, checkpoint 28 journal. **Not read:** `forest_accents.gd`, `starter_resources.gd`, shaders, the GLB assets themselves. Triangle counts of the tree and fern assets are unknown.

## Suspects found in the code (ranked by expected cost, estimate)
Why rank: in Godot's Forward+ renderer every visible mesh is drawn several times: a depth pre-pass, the colour pass, and once per shadow cascade it falls in (the sun uses up to 4 cascades out to 145 m). Shadows also have to draw things the camera can't see. So the count of separate meshes × passes matters as much as triangles.

1. **Sun shadows draw almost the whole forest.** `directional_shadow_max_distance=145`, 4096 shadow map, soft-shadow filter on its top setting (4 = Ultra). Every fern (up to 230 glTF instances), 22 canopy trees with buttresses and vines, and background trees nearer than 120 m (of 190) cast shadows, and the leaves are double-sided alpha-scissor cards (cut-out leaves), which are the most expensive kind of shadow caster.
2. **Hundreds of separate draws with unique materials (nothing batches).**
   - `_native_rosette` makes a **new ShaderMaterial for every rosette** plus 5 blade meshes and a stalk. Rosettes are called about 90 + 80 + 14 + 4 + 2 + 18 ≈ 200 times (upper bound) → up to ~1,200 separate meshes, ~200 materials.
   - `_adapt_plant` **duplicates every material per instance**, so 230 ferns and ~210 trees each get their own copies.
   - `_tube` builds a new mesh for every root, vine, rib and post: 22 trees × (5 buttresses + 3 vines) = 176 alone, plus house parts.
   - 65 pollen motes each get their own SphereMesh; 32 face boards and 28 roof strips each duplicate a material.
3. **Three shadow-casting omni lights** (KitchenWarmth range 10, two porch lights range 4.5). A shadowed omni light renders its surroundings again from the light's point of view. Probably small at the gathering spots, larger near the house.
4. **Two anti-aliasing methods stacked:** MSAA 2x and TAA. MSAA multiplies the cost of cut-out leaves; TAA alone usually suffices for foliage.
5. **Volumetric fog** (length 235 m) and **SSAO** (screen-space ambient occlusion, radius 1.8) and glow. Fixed per-pixel costs, typically 1–4 ms each on this class of card (estimate, varies with settings).
6. **Almost no distance culling.** Models fade at 285 m (beyond the far plane of most views), rosettes at 100 m, trail flora at 80 m. Ferns and rosettes 60 m away are drawn at full detail.

## Step 1: measure before fixing (one PC session, Godot required)
Use the frame-time script already written for checkpoint 28 (`scripts/measure_gathering_frametime.gd` in the isolated copy; GPU timer, vsync off, `max_fps=0`). Run each case paired against the baseline (A/B/A/B), same camera, warmed frames.

The pilot already has switches for some of this (`--native-probe=N` in `pilot.gd`): 4 = no sun shadow, 5 = no SSAO, 6 = no volumetric fog, 2 = all three off. Add the missing ones as **test-only command-line switches** (they change nothing by default):

| Case | What it turns off | Tells us |
|---|---|---|
| base | nothing | reference |
| P4 | sun shadow | shadow share (suspect 1) |
| P5 / P6 | SSAO / fog | fixed post costs (5) |
| `--no-msaa` | MSAA (keep TAA) | suspect 4 |
| `--no-omni-shadows` | 3 omni shadows | suspect 3 |
| `--hide-ferns`, `--hide-rosettes`, `--hide-background` | that group | per-group cost of 1 and 2 |
| `--shadow-90` | max shadow distance 145→90 m | cheap shadow trim |

Also record per case: `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME`, `TOTAL_OBJECTS_IN_FRAME`, `TOTAL_PRIMITIVES_IN_FRAME`. Output one JSON; the runner needs its completion marker and an empty stderr scan (lesson already paid for).

## Step 2: fixes, in order (each switchable, one at a time, re-measure after each)
Cheap route first. The "better route" is listed only where the cheap one is likely not enough.

1. **Share materials and meshes.** Cache one rosette material per colour variant (2 variants + phase passed per instance), one material per tint in `_adapt_plant`, one pollen mesh. Pure code, no visual change. Unlocks batching for step 2.
2. **MultiMesh the rosettes, ferns-as-cards and pollen** (MultiMesh = one draw for many copies of a mesh). Rosettes are already code-built, so this is a direct swap; per-instance phase goes in custom data, the way `_trail_ecology` already does it. Group by 12 m cells, as the trail flora already does, so off-screen cells still get culled.
3. **Shadow diet.** Ferns, rosettes, pollen, vines, lantern ribs: `cast_shadow` off (ground cover already is). Background trees cast shadows only within ~60 m. Soft filter 4→2, then try shadow distance 145→~90 m with the existing 4096 map. Visual risk: canopy shade patterns on the trail are part of the look, so judge screenshots side by side.
4. **Visibility ranges.** Ferns and rosettes end at ~40–50 m with a fade margin; vines and buttress tubes at ~70 m.
5. **Drop MSAA, keep TAA** if step 1 shows it costs more than ~1 ms. Check leaf edges for shimmer.
6. **Omni shadows** off on the two porch lights; keep the kitchen one only while the camera is inside (or off, if step 1 shows it's cheap to lose).
7. **Better route, only if still over:** proper LOD meshes for the canopy and high-crown trees from Blender (needs triangle counts first), and impostors (flat pictures of a tree) for the 190 background trees. Costs a Blender session per tree type and locks in the tree shapes, so wait until the tree art is accepted.

Expected outcome (estimate, not measured): steps 1–4 are the likely big wins; whether they reach 12 ms depends on the shadow share step 1 reveals. If the sun shadow alone is over ~8 ms, step 3 matters most.

## Risks and lock-ins
- MultiMesh loses per-object names in the scene tree; some review and test scripts may look nodes up by name (`NativeCurvedBlade`, etc.). Check `verify_*` and capture scripts before converting.
- The RNG stream: `pilot.gd` relies on draw order of one shared `rng` (comment: "Preserve all original RNG draws"). Any refactor must keep every `rng` call in the same order, or the whole forest layout moves. Verify by comparing placement before/after (positions identical to 1 mm).
- The other session's unsealed work-face change and checkpoint 28 are in the master pilot (open question 6). This work must start after that is settled, as its own checkpoint.
- The laptop 4060 is not the desktop 4060 target; a pass on the laptop should be a pass on the desktop, not the reverse.

## Not in scope
Art changes, new assets, Terrain3D migration, the main game in `game/`.
