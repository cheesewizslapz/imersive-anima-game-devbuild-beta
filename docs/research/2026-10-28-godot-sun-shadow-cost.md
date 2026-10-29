# Godot sun shadow cost: what to test next

Date: 2026-10-28
Status: research only, nothing measured in our engine. Every case is untested until it runs through the A/B harness.

## Question
Which documented, runtime-switchable settings can cut the sun's shadow cost (6-12 ms of the 18-24 ms GPU frame) in the dense forest, beyond what we already tried (atlas 2048, soft filter low, distance 60, per-group cast_shadow off)?

## Sources
Quotes are fetch-tool excerpts; check the page before citing verbatim.

| URL | What it says | Quote |
|---|---|---|
| docs.godotengine.org/en/stable/classes/class_directionallight3d.html | Split mode cost | PSSM 4: "This is the slowest directional shadow mode." Orthogonal: "This is the fastest directional shadow mode" |
| docs.godotengine.org/en/stable/tutorials/3d/lights_and_shadows.html | Big casters are re-drawn per split | "will be rendered five times in total" |
| github.com/godotengine/godot-proposals/discussions/6046 | Maintainer view on 2 splits | "2 splits is usually too few for desktop games" |
| github.com/godotengine/godot-proposals/issues/4443 | Alpha-scissor shadow pass runs the full fragment shader; fixed as IN_SHADOW_PASS (closed via PR #93142, milestone 4.5) | "the exact same fragment code as the color pipeline" |
| docs.godotengine.org/en/stable/classes/class_geometryinstance3d.html | DOUBLE_SIDED ignores culling; OFF for small geometry | "all faces will be taken into account" |
| github.com/godotengine/godot/pull/114656 (open) | Directional shadow culling already checks visibility range | "the visibility range check that directional light shadows have in _scene_cull()" |
| docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html | Fade forces transparency | fade "forces transparent rendering on the object during its fade transition" |
| github.com/godotengine/godot/pull/85338 | shadow_caster_mask on Light3D, merged for 4.4 | "The light will only cast shadows using objects in the selected layers." |
| docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html | Shadow pass uses LODs; shadow meshes weld vertices | "shadow rendering will make use of LODs when relevant" |
| github.com/godotengine/godot/pull/84745 | Tighter culling does not cover the sun | "Directional lights are handled separately, they are always updated" |
| github.com/godotengine/godot/pull/124897 (open, 4.9) | Directional light culling is a big CPU cost | "~2mspf improvement" |
| github.com/godotengine/godot/pull/76291 (open) | Stepped cascade updates, not merged | "update direction shadow maps over the course of either 2 or 4 frames" |

## Ranked test cases (all keep distance 60)

**1. Fewer splits.** Set: `sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS`, then a second run with `SHADOW_ORTHOGONAL`. Restore: `SHADOW_PARALLEL_4_SPLITS`. Expected: fewer re-draws of trees, tubes and fronds that span several splits. Visual risk: blurrier near shadows (orthogonal "May result in blurrier shadows on close objects"). If 2 splits looks soft, lower `directional_shadow_split_1` ("tweaking the first split a bit is common"). Sources: DirectionalLight3D page, lights tutorial, discussion #6046. Available in 4.7: yes.

**2. Shadow-pass early-out in leaf and frond shaders.** Set: swap in a material copy whose `fragment()` branches on `if (IN_SHADOW_PASS)` and does only the alpha texture sample there. Restore: swap the original material back. Expected: cheaper depth pass for alpha-scissor cards (proposal measured 60 µs to 20 µs, not our scene). Visual risk: none if alpha and scissor threshold match. Source: proposal #4443. Available in 4.7: yes (4.5 milestone). Shader body is INFERRED; only the built-in is sourced.

**3. DOUBLE_SIDED shadows to ON.** First query every GeometryInstance3D with `cast_shadow == SHADOW_CASTING_SETTING_DOUBLE_SIDED`. Set: `SHADOW_CASTING_SETTING_ON`. Restore: `SHADOW_CASTING_SETTING_DOUBLE_SIDED`. Expected: fewer faces in the shadow pass. Visual risk: single-sided cards or open tubes may lose shadow from one side or show light leaks. Source: GeometryInstance3D page. Available: yes. Skip if no instance uses it.

**4. Visibility range on dense plant groups.** Set: `visibility_range_end = <value>`, `visibility_range_end_margin = <hysteresis>`, `visibility_range_fade_mode = VISIBILITY_RANGE_FADE_DISABLED`. Restore: `visibility_range_end = 0.0`. Expected: distant plants leave both colour and sun shadow passes. Visual risk: popping at the edge. Sources: GeometryInstance3D page, visibility ranges tutorial; the shadow effect rests only on PR #114656's description, not docs. Available: yes.

**5. Sun caster mask.** Set: put small rosettes and fronds on render layer 20 (`instance.layers`), then `sun.shadow_caster_mask = 0xFFFFFFFF & ~(1 << 19)`. Restore: `sun.shadow_caster_mask = 0xFFFFFFFF`. Expected: like cast_shadow off for all small plants at once; our single-group test was within noise, so expect little. Visual risk: no shadow under small plants. Source: PR #85338, Light3D page. Available: yes (4.4+).

**6. Mesh LOD threshold.** Set: `get_viewport().mesh_lod_threshold = 4.0` (try a few values). Restore: `1.0`. Expected: only imported trees gain; code-built meshes probably have no LODs (INFERRED). Visual risk: earlier LOD pop. Sources: mesh LOD tutorial, import options page. Available: yes. Offline check: Generate LODs and Create Shadow Meshes on the tree GLBs.

**7. 16-bit atlas check.** Confirm `rendering/lights_and_shadows/directional_shadow/16_bits` is true. Runtime A/B via `RenderingServer.directional_shadow_atlas_set_size(4096, true/false)` is INFERRED.

**8. Log CPU frame time in every run.** PR #124897: directional light culling can dominate CPU cost with many instances.

## Not supported / do not try
- Stepped or cached far-cascade updates: PR #76291 is open, only forks have it.
- PR #119867 narrowed split draw area: open, not in 4.7.2.
- A 3-split mode: only a suggestion, does not exist.
- `directional_shadow_blend_splits = true`: "moderate performance cost".
- `light_angular_distance > 0` (PCSS): "noticeable performance cost when shadows are enabled". Keep 0.
- `distance_fade_*` on the sun: OmniLight3D and SpotLight3D only.
- `light_cull_mask` to stop shadows: "objects disabled via this cull mask will still cast shadows".
- `tighter_shadow_caster_culling` as a sun fix: directional lights are always updated.
- Visibility range fade modes: force transparent rendering during the fade.
- Raising `shadow_blur`: "High values can hurt performance".
- A lower shadow-only LOD: proposal #4479 closed as not planned.
