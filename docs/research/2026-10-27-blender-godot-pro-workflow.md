# What pros do that we skipped: Blender to Godot workflow (2026-10-27)

Asked by Tyler: "make sure we're using the proper Blender and Godot workflow... we're missing the alpha." Status: researched, **untested in our engine**. Builds on `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` (summary `studio/PLAYBOOK.md` §16), whose rules were written down but never proven or followed.

## The main finding
We already had the right rules on paper. We never did the first and most important one: **one golden asset per type, taken all the way into Godot and approved, before making more.** We built out in bulk instead. That is how 15-ft NPCs shipped: no reference-height check ever ran. Tyler's new rule (one-on-one baseline per type, no build-out) is exactly the industry habit.

## The tricks that make stylized 3D look polished
1. **Template .blend.** It holds a 1.8 m reference human, metre units, and origin rules (feet for characters and props, grip for weapons, hinge for doors). Every new model starts from it, so scale mistakes show up in Blender, not in the game.
2. **No hand fixes on import.** Use one-click batch export to GLB (Y-up, transforms and modifiers applied), or Godot's direct .blend import (Godot 4 runs Blender's glTF exporter for you; Blender must be installed). A Godot post-import script then sets collision, shared materials and layers automatically.
3. **Foliage normals.** This is the big one for a lush forest. Leaf cards with default normals shade as noisy flat planes. Transferring normals from a sphere or hemisphere (Blender Normal Edit or Data Transfer modifier) makes the whole canopy shade as one soft mass. Add an alpha-cutout leaf texture, a two-sided shader with flipped back-face normals, and vertex-colour AO, then instance with MultiMesh.
4. **Trim sheets + modular kit + one master material.** Houses, fences and ruins are built from a few tileable trim textures and snap-together pieces. Vertex-colour channels add dirt, moss and wear. That gives a consistent look, few materials and fast building (one stylized dungeon was dressed with three materials).
5. **Start from good bases.** Use our Studio catalogue, Poly Haven (CC0) and Fab first, then adapt shape, material and colour to our world (canon ch59's decision order). Only hero pieces get made from scratch.
6. **Lookdev room in Godot.** Set up one fixed camera and light rig with a neutral-grey and a gameplay-light preset. Every baseline is judged there, next to the 1.8 m reference and the approved forest target, with before/after from the same view.

## How this maps to our plan
- Step 3 (golden references) becomes: template .blend → lookdev room → one baseline per type with Tyler (character, NPC, canopy tree, understory plant, rock, house kit, UI panel, sound set).
- Nothing is repeated across the map until its baseline is approved.

## Sources
- Godot docs, 3D scene formats and direct .blend import: https://docs.godotengine.org/de/4.3/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html
- Blender-to-Godot export checklist (third party): https://app.cinevva.com/guides/blender-to-godot-export-checklist
- Blender to Godot 4 pipeline add-on docs: https://michaeljared.itch.io/blender-to-godot-4-pipeline-addon/devlog/992262/documentation
- Sphere-normal stylized trees (Inasa Fujio): https://www.patreon.com/posts/25192376
- Bent normals for foliage: https://3dreference.notion.site/Bent-Normals-for-Foliage-5b39cf6ef6ca4df4bb089bdbe521b0aa
- Large-scale vegetation in Godot (GodotFest 2025 talk): https://media.ccc.de/v/godotfest2025-plants-polygons-and-pixels-large-scale-vegetation-rendering-in-godot
- Stylized fluffy leaves shader: https://godotshaders.com/?p=11606
- Polycount foliage normal threads: https://polycount.com/discussion/comment/2696460
- Step-by-step Blender environment art (Rookies): https://www.therookies.co/blog/breakdowns/step-by-step-guide-blender-environment-art
- Trim-sheet stylized dungeon (Krayd): https://krayd.artstation.com/projects/kl2aRK
Several sources are sellers' or course pages; their claims are treated as opinion until we prove them on our own baseline.
