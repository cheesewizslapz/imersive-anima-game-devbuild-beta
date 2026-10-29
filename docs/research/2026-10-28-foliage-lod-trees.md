# Foliage LOD for our leaf-card trees

**Date:** 2026-10-28. **Status:** research only. Nothing downloaded, built or tested in our engine.

## Question
Canopy tree: 236k triangles, 200k of them cards (alpha scissor 0.35, cull off), about 22 near the player. Background tree: 38k triangles (32k cards), about 190 copies out to 120-190 m. Every instance has its own material. Auto LOD threshold 4 stripped the cards (rejected); threshold 2 is accepted. Shadows: PSSM 4 splits, 60 m. GPU is 15.4 ms at gathering spots and 19 ms by the house. How do we reach 12 ms without bare trees?

## Sources (pages opened this session)
HZD (caption transcript) and Cinevva are secondary. "paraphrase" means not quoted.

| URL | Claim | Short quote |
|---|---|---|
| https://docs.unity3d.com/speedtree-runtime-sdk/manual/level-of-detail.html | Far LODs keep fewer leaf cards and scale the rest up; the tree then fades to a billboard | "leaf instances are gradually shrunk away and the remaining instances are scaled up" |
| https://docs.unity3d.com/speedtree-modeler/manual/level-of-detail.html | Grow Scale and Jumble keep the outline and stop the crown going hollow | paraphrase |
| https://www.simplygon.com/features/vegetationoptimization | General reduction makes vegetation sparse | paraphrase |
| https://developer.nvidia.com/gpugems/gpugems3/part-i-geometry/chapter-4-next-generation-speedtree-rendering | Fronds left out of far shadow cascades | paraphrase |
| https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html | Auto instancing needs the same mesh and material; alpha scissor qualifies | "the material must be opaque or alpha-tested (alpha scissor or alpha hash)" |
| same page | Instancing is Forward+ only | "This is only implemented in the Forward+ renderer" |
| https://docs.godotengine.org/en/stable/tutorials/3d/visibility_ranges.html | Visibility ranges are the supported route for artist LODs; they work alongside auto LOD | "automatic mesh LOD and visibility ranges can be used at the same time" |
| same page | Fading costs performance | "forces transparent rendering on the object during its fade transition" |
| https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html | Hand-made LOD meshes go through visibility ranges | "manually configure level of detail with artist-created meshes, use" (HLOD) |
| https://docs.godotengine.org/en/stable/classes/class_geometryinstance3d.html | A shadows-only proxy is supported | "the actual mesh will not be visible, only the shadows casted" |
| https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html | Shadow meshes cannot be lower detail | "doesn't support using a lower detail level than the source mesh" |
| https://docs.godotengine.org/en/stable/tutorials/performance/using_multimesh.html | One draw, but no culling of single instances | "no screen or frustum culling possible for individual instances" |
| https://dev.epicgames.com/documentation/unreal-engine/proxy-geometry-shadows-in-unreal-engine | Detailed mesh casts no shadow; a hidden low-poly copy casts it | paraphrase |
| https://www.cnblogs.com/cainiao001/p/10635721.html (HZD GDC 2018, secondary) | Shadow casters are separate, simple and not animated | paraphrase |
| https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html | FIXED_Y billboard; alpha scissor can cast shadows | "The object's X axis will always face the camera." |
| https://app.cinevva.com/zh-CN/blog/2026-05-11-foliage-overdraw (secondary) | `discard` turns off early-Z; impostors replace far trees | paraphrase, unverified |

## Ranked plan for our trees
The savings below are reasoned, not measured. Every one is INFERRED until measured.

**1. One shared material per tree type (Godot).**
- **Build:** stop duplicating StandardMaterial3D per instance and give all copies of a tree type one shared material. If the duplicate exists for tint, move the tint to `instance` uniforms on a ShaderMaterial.
- **Saving:** auto instancing comes back for about 190 background and 22 canopy trees, so CPU and draw-call cost drops a lot. GPU saving is smaller (INFERRED).
- **Risk:** none visible, unless per-tree tint is lost.
- **Effort:** low. **Godot 4.7:** yes. **Tyler:** no.

**2. Shadow proxy for canopy trees (Blender proxy, Godot setup).**
- **Build:** set `cast_shadow = OFF` on the visible tree. Add a child trunk plus about 10-30 large crown cards with `SHADOWS_ONLY` and `visibility_range_end` about 60 m.
- **Saving:** each of the 4 shadow splits no longer draws about 200k alpha-tested cards per tree. This is likely the biggest GPU win by the house (INFERRED).
- **Risk:** the shadow shape is coarser and the leaf dapple is lost close up.
- **Effort:** medium. **Godot 4.7:** yes. **Tyler:** look approval only.

**3. Hand-made LOD1 and LOD2 using leaf thinning (Blender script, Godot visibility ranges).**
- **Build:** LOD1 keeps about 50% of the cards (random, Jumble-style, so the crown isn't hollow), survivors scaled about 1.4x. LOD2 keeps about 20%, or uses cluster cards. Sibling MeshInstance3Ds with begin/end ranges, fade Disabled, small margin; threshold 2 stays on. The 50/20/1.4 figures are INFERRED (1.4 is about √2, keeping leaf area).
- **Saving:** card count and overdraw at mid range drop 2-5x (INFERRED).
- **Risk:** possible pop at the switch and a thinner silhouette. Needs close-up review.
- **Effort:** medium. **Godot 4.7:** yes (no LOD import suffix exists, so the switching is set up by hand). **Tyler:** look approval.

**4. Far billboard or impostor for background trees (Blender bake, Godot).**
- **Build:** Blender headless bakes an 8-view colour and normal atlas; FIXED_Y billboard past about 60-80 m, in MultiMesh chunks by area.
- **Saving:** about 190 trees drop from 38k triangles to a few each (INFERRED).
- **Risk:** flat look, view-angle snapping, lighting mismatch.
- **Effort:** medium to high. **Godot 4.7:** yes (built-in billboard). **Tyler:** look approval.

**5. Impostor add-on instead of our own bake (optional).**
- **Options:** zhangjt93/godot-imposter (MIT, Godot 4.5 beta, not 4.7); hdrsniped Octahedral Impostor LOD (custom credit licence, new 2026-10-15); wojtekpil (Godot 3 only); SpeedTree or Simplygon (commercial).
- **Tyler:** yes, download and licence approval, plus `studio/ASSET-LICENCES.md`.

**6. `lod_bias` per instance.** Only moves when threshold 2 switches; can't stop card stripping (INFERRED). Low value.

## First experiment (no new assets)
Fixed-camera harness at the gathering spot and house; one debug-script toggle at a time, reading GPU ms:
1. **Shared material:** reassign one material per tree type at runtime and measure CPU, draw calls and GPU.
2. **Shadow cost ceiling:** set `cast_shadow = OFF` on every canopy tree, then on every background tree. The difference is the most step 2 can save.
3. **Far-tree cost ceiling:** set `visibility_range_end = 70` on background trees. The difference is the most step 4 can save.

Compare against 15.4 ms and 19 ms; re-rank steps 2-4 by measured ceiling before building.
