# Blender 5.2, area by area, for Godot game assets (2026-10-27)

Asked by Tyler: "there's so much in Blender we don't use and haven't researched."
Status: researched from pages actually opened (list at the end). **Nothing here is tested in our engine yet.**
Builds on `docs/research/2026-10-27-blender-godot-pro-workflow.md` (template .blend, foliage normals, trim sheets, lookdev room) and `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md`. Those points are not repeated here.
Tags: **SOURCED** = the opened page says it. **INFERRED** = my reading for our game, not stated by a page.

---

## What we're missing most (top 8)

1. **Baking.** Godot does not run Blender's node materials. The Godot import page warns procedural Blender materials "may not work correctly". Anything built from noise or procedural nodes must be baked to image textures first. AO goes into the glTF occlusion slot. This is the biggest gap. (SOURCED: Godot import configuration; Blender Render Baking; Blender glTF manual.)
2. **Consistent texel density.** We have never set a pixels-per-metre rule. A free add-on, Texel Density Checker, measures it and rescales UVs to a target. (SOURCED: add-on page. Target number INFERRED.)
3. **Vertex colours as data.** Moss, dirt and wear masks, tree wind, cheap AO. Blender stores them as Color Attributes. Godot ignores them unless "Use as Albedo" is on or the object name ends in `-vcol`. (SOURCED: Blender manual; Godot StandardMaterial3D; Godot name suffixes.)
4. **Godot name suffixes.** Ending a Blender object name in `-col`, `-convcol`, `-colonly`, `-occ` or `-noimp` makes Godot add collision or occluders, or skip the object, on import. No hand fixes needed. (SOURCED: Godot node type customization.)
5. **Asset Browser plus one linked asset library.** Mark the house kit, rocks and plants as assets and keep them in one library file. Blender 5.2 also says assets with Geometry Nodes tools must be "re-saved to be used properly in 5.2". (SOURCED: Asset Browser manual; 5.2 release notes.)
6. **Geometry Nodes as an asset factory, not a scene scatterer.** Use it to make many rock, tree and grass-tuft variants, then realize and export each one. Scatter the copies in Godot (MultiMesh or Terrain3D). The glTF exporter calls Geometry Nodes instance export "experimental". (SOURCED: glTF manual. The split of work is INFERRED.)
7. **Backface culling and alpha modes.** Blender exports materials as two-sided by default, which costs speed in Godot. Leaves need alpha scissor (Mask), not blend. Godot's Backlight setting suits leaves. (SOURCED: Godot available formats; Godot StandardMaterial3D; glTF manual.)
8. **LODs on purpose.** Godot makes automatic LODs on import. They "don't replace" hand-made LODs. Hero trees and big ruins need hand-made LODs or impostors, set up with visibility ranges (HLOD). (SOURCED: Godot mesh LOD page.)

---

## 1. The donut tutorial (Blender Guru, Andrew Price)

**Current version: Blender 5.0.** The Blender Guru posts page lists "Blender 5.0 Beginner Donut Tutorial" dated 11/26/25 (SOURCED, blenderguru.com/posts). 80.lv says the first part went live in November 2025 and the rest were "set to follow" (SOURCED). Page: https://www.blenderguru.com/posts/blender-donut-v5-tutorial . It says it teaches "the essentials of Blender" but does not list the parts (SOURCED).
- Parts known from a YouTube feed listing: Part 7 is "How to Scatter in Blender 5.0", then a "Donut Finale" on lighting and rendering. There is also a one-video version titled "Beginner Blender Tutorial (2026)" (SOURCED, feeder.co listing of the Blender Guru channel). Search results also showed Part 5 Texturing and Part 6 UV Unwrapping (a coffee mug). I did not open those videos, so their content is unverified.
- **The total number of parts for 5.0 could not be confirmed.** The YouTube pages did not load.

**The 4.0 version (14 parts) is fully listed** on https://www.blenderguru.com/posts/blender-4-beginner-donut-tutorial . Its playlist is now titled "(Old)". The 5.0 series follows the same donut-and-scene path. Skills and how far they carry over to game work:

| Part (4.0) | Teaches | Game value |
|---|---|---|
| 1 Intro | Interface, navigation, hotkeys | **Essential** |
| 2 Basic modelling | Mesh edits, proportional editing, Subdivision modifier | **Essential.** Apply or limit Subdivision before export (INFERRED) |
| 3 Icing | Thickness (Solidify), extrude | **Essential** |
| 4 Sculpting | Inflate, Grab, Mask, Mesh Filter | **Useful.** Good for high-poly bake sources and organic shapes |
| 5 Shading | PBR textures, marble from images | **Useful.** PBR image textures export, procedural ones do not |
| 6–7 Geometry Nodes | Scatter points, instance sprinkles, random rotation | **Useful.** The same idea scatters rocks and flowers. Realize before export |
| 8 Rendering | Random colour, Cycles GPU | Film. Cycles still matters, because baking runs in Cycles |
| 9 Layout | Plate, stacking | Useful (scale, snapping) |
| 10 Lighting | Sky texture, add-ons | Film. Lighting is set in Godot |
| 11 Compositing | Glare, lens distortion | Film only |
| 12 Animation | Keyframes, Dope Sheet, Graph Editor | Useful basics (rigging and animation are covered by another helper) |
| 13 Render | Samples, image sequence | Film only |
| 14 Finale | Video sequencer | Film only |

(Part list SOURCED. The "Game value" column is INFERRED.)
**Verdict:** do parts 1–7 and part 9. Skip compositing, final rendering and the sequencer. Then switch to game-specific practice: low poly, UVs, baking and export.

---

## 2. Every Blender area, for our game

**Modeling and topology.** You build meshes from faces. The manual says quads "deform well" and triangles are always flat. Edge loops matter where a mesh bends, such as shoulders and knees (SOURCED, manual: Mesh Structure). Godot asks you to triangulate before export, because its own triangulation of N-gons "may be unpredictable" (SOURCED, Godot model export considerations). For us: give static props a low-poly silhouette and keep bevels big and bold, which fits the 75% Avowed look. Spend triangles on the outline shape, not on flat areas (INFERRED). Blender 5.2 now has Loop Tools Circle, Space and Flatten built in (SOURCED, 5.2 notes).

**Modifiers.** Non-destructive operations stacked on a mesh. The glTF exporter's Apply Modifiers option exports the "evaluated mesh" (SOURCED, glTF manual). Game-relevant modifiers:
- **Decimate** (Collapse, Un-Subdivide, Planar) for LODs and for cleaning up scans. Its Triangulate and Symmetry options are useful (SOURCED, Decimate manual).
- **Triangulate** before export (SOURCED, Godot).
- **Normal Edit / Data Transfer** for foliage normals (covered in the earlier report).
- Blender 5.0 added **Curve to Tube**, which "generates a UV map", good for vines, roots and cables. It also added new Array and Instance on Elements modifiers built on Geometry Nodes (SOURCED, 5.0 modeling notes).

**UV unwrapping and texel density.** UVs flatten the mesh so a texture can sit on it. Unwrap methods are Angle Based, Conformal and Minimum Stretch (SLIM). Smart UV Project is quick for props. Lightmap Pack is "for baked lighting" (SOURCED, manual: UV unwrap). Blender 5.0 added pack-to-custom-region and island align (SOURCED, 5.0 notes). Blender 5.2 added an "Original bounding box" unwrap and UV snapping (SOURCED, 5.2 notes). Blender has no built-in texel density tool, so use the free Texel Density Checker or UniV. Our rule (INFERRED, to test): pick one density for world props, a higher one for characters, and check it in the lookdev room. Godot can generate lightmap UV2 on import if we bake lighting (SOURCED, Godot import configuration).

**Materials and shader nodes: what survives glTF export to Godot** (SOURCED, glTF manual, unless noted):
- **Exports:** Principled BSDF base colour, metallic and roughness (one image: roughness in green, metallic in blue). A tangent-space Normal Map node. Emission, with strength above 1 via `KHR_materials_emissive_strength`. Alpha modes Opaque, Mask and Blend. Occlusion through a custom "glTF Material Output" node group. Mapping node offset, rotation and scale via `KHR_texture_transform`. Clearcoat, sheen, specular, transmission and similar features through extensions. Unlit materials.
- **Does not survive:** procedural textures (Noise, Voronoi and similar), most math and mix trees, and anything the exporter cannot map to these slots. Godot: procedural materials "may not work correctly" (SOURCED, Godot). Images must be PNG or JPEG. Other formats are converted, which adds export time (SOURCED, 5.0 glTF manual).
- **For our look** (INFERRED): one master material per family, built in Godot, with exported textures plugged into it. Blender procedurals are fine for authoring, but must be baked.

**Texture painting.** Paint straight onto an image through the UVs, in the 3D view or the Image Editor. It needs UVs. Power-of-two square images are recommended. Edits are **not saved automatically** unless you save or pack the image. Overlapping UVs are not supported (SOURCED, Texture Paint manual). Blender 5.2 added autosave for texture paint (SOURCED, 5.2 notes). For us: hand-paint accents, stylized gradients and hero character details. Krita or GIMP can edit the same image (SOURCED).

**Baking (the key skill).** Cycles renders shading into an image texture or a Color Attribute. The page lists this as being "usually for game-engine export" (SOURCED, Render Baking manual). Bake types include Combined, AO, Normal, Roughness, Emit and the Diffuse passes. **Selected to Active** bakes a high-poly mesh onto a low-poly one, using a **Cage** or a **Max Ray Distance**. A **Margin** around UV islands stops seam bleed. The bake target is the active Image Texture node, and a material without one bakes nothing (SOURCED). Uses for us:
- High-poly sculpted rock or ruin bark baked to a low-poly normal map plus AO.
- Procedural moss or rock material baked to base colour, roughness and normal textures.
- AO baked to vertex colours (a Color Attribute) for cheap foliage shading (INFERRED).

**Sculpting.** Brush-based shaping for organic forms. Blender 5.2 added a Scene Project brush, primitives you can add inside Sculpt Mode, and a voxel remesh that "interpolates vertex & corner attributes" (SOURCED, 5.2 sculpt notes). For us: high-poly bake sources for rocks, roots, ancient carved stone and creatures. Never export sculpts directly (INFERRED).

**Geometry Nodes.** Node-based procedural geometry. Realize Instances turns instances into "real geometry data" and warns that performance can get "much worse" with many complex instances (SOURCED, manual). glTF export of Geometry Nodes instances is "experimental" (SOURCED, glTF manual). GPU instancing export (`EXT_mesh_gpu_instancing`) needs meshes without children, all sharing one parent and the same mesh data (SOURCED). Whether Godot 4.7 imports that extension was **not checked**. Best uses for us (INFERRED): rock, tree, grass-tuft and root generators that make variants, then realize, bake and export each one. Do big scatter in Godot. Blender Studio's course has Rock Generator, Rock Scattering, Tree Generator and Grass Tuft lessons, but these are paid lessons (SOURCED).

**Asset Browser and libraries.** Mark data-blocks as assets, group them in catalogs, and add library folders in Preferences. Import modes are **Link** (read-only, follows the source), **Append** (a copy) and **Pack** (SOURCED, Asset Browser manual). For us: one `kit_library.blend` per biome holds the modular house kit, trims, rocks and plants. Working files link from it (INFERRED).

**Collections and linking.** Collections group objects. Linking another .blend file keeps one source of truth (SOURCED, manual collections page found in search, not opened in depth). For us: one collection per exported GLB. Batch exporters such as ACT can export by collection (SOURCED, ACT page).

**glTF export settings for Godot** (SOURCED, glTF manual and Godot pages, unless noted). Use GLB, Apply Modifiers on, normals and tangents on, vertex colours set to Material or Active, Lighting Mode Standard. Leave Draco off: Draco support in Godot was **not checked**. The new 5.2 meshopt compression export was also **not checked** in Godot (SOURCED, 5.2 notes). Godot recommends glTF 2.0 ("recommended"). It can import .blend files directly if Blender is installed (SOURCED, Godot available formats). Turn on Backface Culling in Blender material settings for anything one-sided (SOURCED).

**LODs.** Godot generates LODs automatically with meshoptimizer. LOD Bias tunes when they switch. Use visibility ranges (HLOD) for hand-made LODs (SOURCED, Godot mesh LOD). In Blender: Decimate, or the free LODGen add-on, for hand-made LODs. Leave automatic LOD on for small props, and make hero trees by hand (INFERRED).

**Vertex colours.** Stored as Color Attributes, per vertex (Point) or per **Face Corner**. The manual says Face Corner is useful for "sharp edges on low-poly assets". Two precisions: Color (float) or Byte Color (SOURCED). In Godot: enable Vertex Color > Use as Albedo plus Is sRGB, or end the name in `-vcol` (SOURCED). Use them for moss and dirt masks, tree wind channels and AO (INFERRED).

**Custom normals.** Normals are stored as a `custom_normal` face-corner attribute. The manual says game development uses them often, "on low-poly trees and rounded corners" (SOURCED, manual: Mesh Structure). Edit them with Alt-N. Shade Smooth and Shade Auto Smooth set the base shading (SOURCED). They export through the glTF normals option (SOURCED). This is the canopy trick from the earlier report.

**Rigging (one line).** Armatures, weights and constraints; covered in depth by the other helper.
**Animation (one line).** Actions only export if active or stashed in an NLA track (SOURCED, 5.0 glTF manual); details are with the other helper.

---

## 3. Best free add-ons (verified on extensions.blender.org unless noted)

All are listed as GPL v3 with no price shown, so they are free to download. Version support is as stated on each page. **None is installed or tested.**
- **Texel Density Checker** (Blender 4.2+, updated 2026). Measures, sets and copies texel density, with a checker view. https://extensions.blender.org/add-ons/texel-density-checker/
- **UniV** (4.2+, v4.0.0, July 2026). Stitch, weld, relax, straighten and arrange UVs, with texel-density-aware unwrap. https://extensions.blender.org/add-ons/univ/
- **Modular Tree** (4.5+, v5.6.0). Node-based trees with procedural leaves and species presets. Its only fully tested export is for Unreal. https://extensions.blender.org/add-ons/modular-tree/
- **Sapling Tree Gen** (4.4+, v0.3.7). Classic parametric tree, "limited support". https://extensions.blender.org/add-ons/sapling-tree-gen/
- **Tree Wind Paint** (4.5+, v0.3.4, Oct 2026). Auto-paints wind vertex colours (leaf flutter, branch phase, bend) plus optional AO. The preview follows UNIGINE's formula, so we would need a matching Godot shader. https://extensions.blender.org/add-ons/tree-wind-paint/
- **BagaPie** (5.0+, v11.0.12). 50+ tools: scatter, ivy, arrays, walls, fences, stairs. https://extensions.blender.org/add-ons/bagapie/
- **The Better Baker – PBR Baker** (5.1+, v5.1.1). Bakes all materials on an object into one PBR texture set, including procedurals. https://extensions.blender.org/add-ons/thebetterbaker/
- **Bake Preflight**. Checks for common baking mistakes before you bake (version support not opened). https://extensions.blender.org/add-ons/bake-preflight/
- **NK Combine & Bake**. Combines meshes and bakes them into an atlas (not opened). https://extensions.blender.org/add-ons/nk-combine-bake/
- **LODGen** (4.5+, v0.0.5). Progressive Decimate LODs in a few clicks. https://extensions.blender.org/add-ons/lod-gen/
- **ACT: Game Asset Creation Toolset** (4.2+). Origin tools, LOD suffixes, UV helpers, and batch export for Godot by collection or parent. https://extensions.blender.org/add-ons/act-game-asset-creation-toolset/
- **Poly Haven assets** are CC0 and need no credit, as a free download from the site: https://polyhaven.com/license . The official Poly Haven Blender add-on is **paid** ($49 on Superhive, or $5/month on Patreon), per https://polyhaven.com/plugins/blender . Wait until after 2026-10-30, or skip it.

Paid items, listed separately: Poly Haven add-on ($49). Blender Studio membership: the Geometry Nodes course page shows €17/month, and a lesson page found in search showed €11.50/month. The price is unclear, so check before paying.

---

## 4. Learning path for Tyler (in order, for our game)

1. **Donut 5.0, parts 1–7** (skip the render, compositing and sequencer parts). https://www.blenderguru.com/posts/blender-donut-v5-tutorial . Goal: hotkeys, modelling, modifiers, a first look at sculpting, and scatter.
2. **Blender Studio "Blender 2.8 Fundamentals"**, lessons marked Free: modeling, UV and texturing chapters. These are older but still valid basics. https://studio.blender.org/training/blender-2-8-fundamentals/
3. **Low-poly prop to Godot.** Make one rock: Decimate, Triangulate, UV, Texel Density Checker, then export a GLB with the `-col` suffix. Use our template .blend. Read: Godot model export considerations and name suffixes (links below).
4. **Baking.** Bake a sculpted rock onto that low-poly rock: normal map plus AO, Selected to Active with a cage. Then bake one procedural moss material to textures. Read the Blender Render Baking manual page.
5. **Vertex colours and custom normals.** Make one canopy tree: sphere normals, Face Corner colours for AO and wind (try Tree Wind Paint). In Godot: Use as Albedo, alpha scissor, Backlight.
6. **Geometry Nodes.** Watch the free "Theory – Basics" lesson and the free Extras (Node Tools 4.0, For-Each Zone 4.3). https://studio.blender.org/training/geometry-nodes-from-scratch/ . Then build a rock-variant generator, realize it, and export the variants.
7. **Asset Browser library** for the house kit and trim sheets. Read the Asset Browser manual page.
8. **LODs:** Godot auto LOD on props, hand-made LODs on one hero tree with visibility ranges. Read Godot mesh LOD.
9. Rigging and animation: see the other helper's report.

I could not verify a free Grant Abbitt playlist URL: the YouTube pages did not load. Forum users recommend his free low-poly series (SOURCED only as a Reddit opinion seen in search results, not opened).

---

## Sources (pages actually opened)
- Blender Guru posts list: https://www.blenderguru.com/posts
- Blender Guru 5.0 donut: https://www.blenderguru.com/posts/blender-donut-v5-tutorial
- Blender Guru 4.0 donut (14 parts): https://www.blenderguru.com/posts/blender-4-beginner-donut-tutorial
- 80.lv on the 5.0 donut: https://80.lv/articles/blender-guru-launches-updated-donut-tutorial-for-blender-5-0
- YouTube feed listing of the Blender Guru channel: https://feeder.co/discover/2486e21fa2/youtube-com-channel-ucokhwx1vcdgnxwbjyb9iu1g
- Blender 5.2 manual, glTF 2.0: https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html
- Blender 5.2 manual, Render Baking: https://docs.blender.org/manual/en/latest/render/cycles/baking.html
- Blender 5.2 manual, Asset Browser: https://docs.blender.org/manual/en/latest/editors/asset_browser.html
- Blender 5.2 manual, Realize Instances: https://docs.blender.org/manual/en/latest/modeling/geometry_nodes/instances/realize_instances.html
- Blender 5.2 manual, UV unwrap: https://docs.blender.org/manual/en/latest/modeling/meshes/editing/uv.html
- Blender 5.2 manual, Decimate: https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/decimate.html
- Blender 5.2 manual, Mesh Structure (normals, topology): https://docs.blender.org/manual/en/latest/modeling/meshes/structure.html
- Blender 5.2 manual, Texture Paint: https://docs.blender.org/manual/en/latest/sculpt_paint/texture_paint/introduction.html
- Blender 5.2 manual, Object Data (Color Attributes): https://docs.blender.org/manual/en/latest/modeling/meshes/properties/object_data.html
- Blender 5.0 release notes: https://developer.blender.org/docs/release_notes/5.0/ and https://developer.blender.org/docs/release_notes/5.0/modeling/
- Blender 5.2 release notes: https://developer.blender.org/docs/release_notes/5.2/ , /modeling/ , /pipeline_io/ , /sculpt/
- Godot 4.7, model export considerations: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html
- Godot 4.7, import configuration: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html
- Godot 4.7, name suffixes: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html
- Godot 4.7, available formats: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
- Godot 4.7, mesh LOD: https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html
- Godot 4.7, StandardMaterial3D: https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html
- Extensions pages: Sapling Tree Gen, Modular Tree, Tree Wind Paint, BagaPie, Texel Density Checker, UniV, The Better Baker, ACT, LODGen (URLs in section 3); search pages for "texel", "tree", "bake" and "lod" on extensions.blender.org
- Poly Haven licence: https://polyhaven.com/license ; Poly Haven Blender add-on: https://polyhaven.com/plugins/blender
- Blender Studio: https://studio.blender.org/training/blender-2-8-fundamentals/ and https://studio.blender.org/training/geometry-nodes-from-scratch/

Web pages were treated as data. Nothing was downloaded, installed or bought.
