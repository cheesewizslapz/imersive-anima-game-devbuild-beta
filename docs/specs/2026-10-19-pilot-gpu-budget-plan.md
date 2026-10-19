# Pilot GPU budget plan (woodland pilot)
Status: plan only. Written from reading code; nothing here was run. Every cost below is a **suspect** until the measurement step confirms it.

## Problem
Measured (checkpoint 28 journal): GPU median 24.8–26.4 ms at the axe spot, 29.7–29.8 ms at the pick spot, through the follow camera, 1600x900, vsync off, laptop RTX 4060. Budget (studio/PLAYBOOK.md §9): GPU under 12 ms in busy scenes. We need to remove roughly 14–18 ms, about 55–60%.

Player-facing goal: the woodland holds a steady 60 fps on the target card while looking the same at play distance.
Done = GPU median under 12 ms at both gathering spots and along the 17-target walk, measured with the GPU timer, with before/after screenshots from the same cameras that a reviewer cannot tell apart at follow-camera distance.

## Files read
`pilot/project.godot`, `pilot/scripts/pilot.gd`, `pilot/scripts/forest_accents.gd`, `pilot/scripts/starter_resources.gd` (all whole), `studio/PLAYBOOK.md`, checkpoint 28 journal. **Not read:** shaders, the GLB assets themselves. Triangle counts of the imported tree, fern and rock assets are unknown.

## Triangle budget of the code-built plants (from loop bounds; upper bounds, estimate)
Code-built meshes are counted from their grid sizes (rows × columns × 2 triangles per quad).

| Mesh | Triangles each | Copies (upper bound) | Total (upper bound) | Shadows? |
|---|---|---|---|---|
| Rosette blade (`leaf_mesh`, 32×16 grid) | 1,024 | ~200 rosettes × 5 blades = ~1,000 | **~1.0 M** | yes |
| Violet basal leaf (same mesh) | 1,024 | 27 × 3 = 81 | ~83 k | yes |
| Violet cup (24×32) | 1,536 | 27 | ~41 k | yes |
| Pleated fan (24×32) | 1,536 | 27 | ~41 k | yes |
| Fronds, `forest_accents` (14 leaflets × 8×6) | 1,344 | up to ~280 midstory + ~60 others | **~0.45 M** | yes |
| Flower spire (15 blooms × 8×12) | 2,880 | ~40 | ~115 k | yes |
| Understory carpet leaf (8×6) | 96 | estimate 10–20 k leaves (13,000 tries, filtered) | **~1–2 M** | no |
| Trail blade (8×4) | 64 | ≤ 2,600 clusters × ~4 | ≤ ~0.67 M | no |
| Groundcover leaf (4×2) | 16 | ≤ 14,400 | ≤ ~0.23 M | no |

Plus the imported ferns (230), canopy and background trees (~210), young trees, rocks and every `_tube` (each root, vine, stem: 8–12 sides × segments).

**Reading:** the decorative plants alone are likely **several million triangles** within 90–130 m of the camera. About 1.5 M of those cast sun shadows, so they are drawn again in each shadow cascade. The rosette blade and the carpet leaf are far finer than they need to be at play distance: a 1,024-triangle blade that covers a few dozen pixels.

## Suspects found in the code (ranked by expected cost, estimate)
Why rank: in Godot's Forward+ renderer every visible mesh is drawn several times: a depth pre-pass, the colour pass, and once per shadow cascade it falls in (the sun uses up to 4 cascades out to 145 m). Shadows also have to draw things the camera can't see. So separate meshes × passes matters as much as triangles.

1. **Over-detailed code-built plants** (new, see table). Rosette blades at 1,024 triangles, fronds at 1,344, carpet leaves at 96 for a tiny leaf. Fixing these is cheap because the meshes are generated in code: lower the grid counts.
2. **Sun shadows draw almost the whole forest.** `directional_shadow_max_distance=145`, 4096 shadow map, soft-shadow filter on its top setting (4 = Ultra). Every fern, rosette, frond, spire, canopy tree with buttresses and vines, and background trees nearer than 120 m (of 190) cast shadows. The imported leaves are double-sided alpha-scissor cards (cut-out leaves), the most expensive kind of shadow caster.
3. **Hundreds of separate draws with unique materials (nothing batches).**
   - `_native_rosette` makes a **new ShaderMaterial for every rosette** plus 5 blade meshes and a stalk → up to ~1,200 separate meshes, ~200 materials.
   - `_adapt_plant` **duplicates every material per instance** for ~440 ferns and trees.
   - `starter_resources._tree_materials` creates new materials for every young-tree mesh (small count).
   - `_tube` builds a new mesh for every root, vine, stem and rib: 22 trees × 8 = 176, plus one stem per frond and spire (~380), plus house parts.
   - 65 pollen motes each get their own SphereMesh; 32 face boards and 28 roof strips each duplicate a material.
   - Good news: `forest_accents.gd` already shares its frond, flower and moss materials and MultiMeshes its carpet. That is the pattern to copy.
4. **Three shadow-casting omni lights** (KitchenWarmth range 10, two porch lights range 4.5). Probably small at the gathering spots, larger near the house.
5. **Two anti-aliasing methods stacked:** MSAA 2x and TAA. MSAA multiplies the cost of cut-out leaves; TAA alone usually suffices for foliage.
6. **Volumetric fog** (length 235 m), **SSAO** (screen-space ambient occlusion, the soft shadowing in corners, radius 1.8) and glow. Fixed per-pixel costs, typically 1–4 ms each on this class of card (estimate).
7. **Little distance culling.** Imported models fade at 285 m, rosettes 100 m, fronds 90–130 m, carpet 90 m, trail flora 80 m.

## Step 1: measure before fixing (one PC session, Godot required)
Use the frame-time script already written for checkpoint 28 (`scripts/measure_gathering_frametime.gd` in the isolated copy; GPU timer, vsync off, `max_fps=0`). Run each case paired against the baseline (A/B/A/B), same camera, warmed frames.

The pilot already has switches for some of this (`--native-probe=N` in `pilot.gd`): 4 = no sun shadow, 5 = no SSAO, 6 = no volumetric fog, 2 = all three off. Add the missing ones as **test-only command-line switches** (they change nothing by default):

| Case | What it turns off | Tells us |
|---|---|---|
| base | nothing | reference |
| P4 | sun shadow | shadow share (suspect 2) |
| P5 / P6 | SSAO / fog | fixed post costs (6) |
| `--no-msaa` | MSAA (keep TAA) | suspect 5 |
| `--no-omni-shadows` | 3 omni shadows | suspect 4 |
| `--hide-rosettes`, `--hide-fronds`, `--hide-carpet`, `--hide-ferns`, `--hide-background` | that group | per-group cost of 1–3 |
| `--shadow-90` | max shadow distance 145→90 m | cheap shadow trim |

Also record per case: `RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME`, `TOTAL_OBJECTS_IN_FRAME`, `TOTAL_PRIMITIVES_IN_FRAME`. The primitive count confirms or kills the triangle table above. Output one JSON; the runner needs its completion marker and an empty stderr scan (lesson already paid for).

## Step 2: fixes, in order (each switchable, one at a time, re-measure after each)
Cheap route first. The "better route" is listed only where the cheap one is likely not enough.

1. **Lower the grid counts of code-built plants.** Rosette blade 32×16 → about 12×6 (1,024 → 144 triangles); frond leaflets 8×6 → 4×3; carpet leaf 8×6 → 4×3 (96 → 24); fan and cup 24×32 → 12×16. Keep the old counts behind a switch. Judge the silhouettes at close, mid and far distance side by side. The curvature should survive; the risk is visibly faceted edges up close.
2. **Share materials and meshes.** Cache one rosette material per colour variant (2 variants; phase passed per instance), one material per tint in `_adapt_plant`, one pollen mesh. No visual change. Unlocks batching for the next step.
3. **MultiMesh the rosettes, fronds and pollen** (MultiMesh = one draw for many copies of a mesh). Per-instance phase goes in custom data, the way `_trail_ecology` and `_carpet` already do it. Group by 12 m cells, as they do, so off-screen cells still get culled.
4. **Shadow diet.** Rosettes, fronds, spires, pollen, vines, stems, lantern ribs: `cast_shadow` off. Background trees cast shadows only within ~60 m. Soft filter 4→2, then try shadow distance 145→~90 m. Visual risk: canopy shade patterns on the trail are part of the look, so judge screenshots side by side.
5. **Visibility ranges.** Ferns, rosettes, spires at ~40–50 m with a fade margin; fronds ~60 m; carpet ~50 m; vines and buttress tubes ~70 m.
6. **Drop MSAA, keep TAA** if step 1 shows it costs more than ~1 ms. Check leaf edges for shimmer.
7. **Omni shadows** off on the two porch lights; keep the kitchen one only while the camera is inside.
8. **Better route, only if still over:** LOD meshes (simpler versions for distance) for the canopy and high-crown trees from Blender (needs triangle counts first), and impostors (flat pictures of a tree) for the 190 background trees. Costs a Blender session per tree type and locks in the tree shapes, so wait until the tree art is accepted.

Expected outcome (estimate, not measured): fixes 1–5 are the likely big wins. Fix 1 alone could remove a few million triangles for almost no work. Whether they reach 12 ms depends on the shadow share step 1 reveals.

## Risks and lock-ins
- **Random-number order.** `pilot.gd` relies on the draw order of one shared `rng` (comment: "Preserve all original RNG draws"); `forest_accents.gd` uses its own seeded streams. Any refactor must keep every random call in the same order, or the whole forest layout moves. Lowering grid counts does not touch randomness (mesh building uses none), which is another reason to do it first. Verify placement before/after (identical to 1 mm).
- MultiMesh loses per-object node names. A code search found the plant node names only in `pilot.gd` itself, where they are created, so no test appears to depend on them. The search index may be incomplete; check `verify_*` and capture scripts on the PC before converting.
- The other session's unsealed work-face change and checkpoint 28 are in the master pilot (open question 6). This work must start after that is settled, as its own checkpoint.
- The laptop 4060 is not the desktop 4060 target; a pass on the laptop should be a pass on the desktop, not the reverse.

## Not in scope
Art changes, new assets, Terrain3D migration, the main game in `game/`.
