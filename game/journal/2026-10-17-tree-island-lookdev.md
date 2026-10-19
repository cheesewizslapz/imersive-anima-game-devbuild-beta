# World Tree and islands — passes 20–22, installed review checkpoint

## What was made

Refined the tree crown, bark/moss continuity, branch epiphytes and island ecology in the active v4.3 game. Complete editable source, generator and installed-file hashes are in `C:/LocalStudio/Assets/original/props/world_tree_v4/pass22/`; the desktop launcher still opens `C:/LocalStudio/GameEngine/immersive-anima-v4.3/`.

This follows [the October 16 research and aerial-root repair](2026-10-16-tree-island-lookdev.md). Scope stayed on the World Tree and islands. Implementation is now waiting for Tyler's next instruction; no city or unrelated game work was added.

## Wins

- The earlier fixed post defect remains repaired: 25 curved, tapered/forked aerial roots and curved pod stems replace the old rigid forms.
- Removed exposed solid canopy caps from the close tree. The crown and branch epiphytes now use 36,697 curved, textured leaves in 16 spatial MultiMesh chunks. Editable versions of those same records are included in the saved Blender source.
- Removed the raised angular moss wedges from branches. One continuous bark/moss shader spans the old material boundaries, with upward-facing, noise-shaped moss coverage. The matched branch image confirms the hard green wraps are gone.
- Broader, quieter island rock forms carry clustered catalogue ferns, rosettes, mushrooms, flowers and grass. Larger leaf masses make small trees read as plants instead of bare sticks. Bases are sampled against final rock or ledge geometry.
- Added more small leaf growth attached to actual rock faces. Leaves retain their texture-defined silhouettes, shallow curvature, shared wind and independent tip flutter. Selected tips glow gently at night. Small face foliage stays attached; long hanging forms remain vines.
- All 31 Atlas positions and delegated altitudes are preserved. The placement plan is byte-identical to pass 18. Fifteen anima endpoints and the 30-edge connected island network remain valid; no new tree-to-island connection was added.
- New GPU checks pass all 486 sampled plant roots, with zero misses and a maximum sampled contact offset of 0.434 m. Full layout, peak clearance, gameplay fixture, live climbing/platform save/reload and chamber traversal checks also pass.

## Flaws

- This is substantial progress toward the requested living, otherworldly forest; it is not film-quality Pandora or Tyler's final art approval. The crown still has a recognizable tier rhythm and some leaves read too large at close range. Some branch intersections and texture scale changes remain visible.
- Rock silhouettes still inherit rounded boulder-clump construction. Face foliage is fuller, but there are broad exposed areas and some repeated plant silhouettes. Future art direction should vary geological forms and habitats rather than keep increasing counts.
- Connecting vines use gravity-shaped rest curves and intertwined meshes. They are stable climb/build surfaces with ambient leaf movement, not live rope dynamics, load bending or breakage simulation. Some joints still need a close traversal review.
- The 486 contact probes are representative samples, not every plant or route. Complete human traversal of every branch and every island has not been established. The city protection framework still needs the eventual story-approved city boundary; no city was built.
- More instanced vegetation increases transparency and vertex work despite smaller structural meshes. Current live code does not switch to the exported far tree. There is no entire-map performance or complete LOD sign-off.
- Godot's final process shutdown still reports Jolt/texture allocations, plus the deprecated interpolation call. The test logger passed runtime/shader/scene teardown checks before final shutdown; that distinction matters. Editor import also retains its existing safe-save/resource warnings. No security/safe-save settings were disabled.
- The Blender source's crown preview follows the same placement records but uses Blender materials; the live wind, selective night glow and blended bark shader belong to Godot. Source textures remain external within LocalStudio, not a self-contained packed delivery.

## Lessons

- Check the whole asset at multiple scales. A leafier silhouette exposed old moss wedges that a distant shot had hidden.
- Let the texture alpha define the species silhouette. A shared pointed mesh made round and fan leaves look like stiff spears; a curved sheet preserves their separate shapes.
- Plant on the final surface, including secondary ledges. A formula based on the starting sphere is insufficient after deformation.
- Validate attachment along the plant's growth direction. Also exclude other islands' bodies when checking a specific planting surface: a connecting vine is owned by its originating island and can mask the receiving island's surface.
- Reduce structural and material discontinuities before adding more detail. More leaves alone did not remove angular canopy cores or hard green material bands.
- Keep a complete editable source alongside the runtime instancing data, and require actual generator completion rather than only a process exit code.

## Numbers

| Item | Pass 22 |
|---|---:|
| Main structural/decorative tree | 492,148 triangles |
| Exported far tree, currently not selected live | 57,664 triangles |
| Island base geometry | 800,690 triangles |
| Catalogue plant instances | 8,432 |
| Island leaf instances | 155,156 |
| Crown/branch leaf instances | 36,697 |
| Crown spatial chunks | 16 |
| Islands / anima receivers / network links | 31 / 15 / 30 |
| Hanging spiral bundles | 237 |
| Tree GLB / island GLB | 19,599,248 / 35,280,216 bytes |
| Editable .blend | 279,501,170 bytes |
| Foliage motion preview | 36 frames, 640×360, 5,305,313 bytes |

Leaf and plant triangles are additional to the base meshes above. The new seven-row leaf mesh has 24 triangles per instance. Total project or frame triangles are not represented by the structural counts.

Validation: **86** look-development/world checks, **15** gameplay fixture checks, **14** live-player checks and **51** world integration checks passed (**166** reported checks). The planting check additionally samples 486 instances. Logs are `pass22-world-gpu.log`, `pass22-test_tree_gameplay.log`, `pass22-test_tree_gameplay_live.log` and `pass22-test_tree_v4_integration.log` in the evidence folder. Tests use isolated APPDATA, disabled autosave and redirected save mirrors; player saves were not used.

The fixed final view averaged 9.49 ms over 120 warmed frames in that test. Captured HUD timings varied roughly 16–23 ms. These are limited local observations, not a stable FPS promise for the full world. No credit/usage estimate was measured.

## Honest rating

About **70% toward the visual target**, up **10 percentage points** from the pass 19 journal. The change counts as clear engine-verified progress: leafier crown, grounded fuller habitats and less artificial moss treatment. Technical checks pass, but the remaining art and route gaps above prevent an honest claim of perfection or complete world gameplay.

## Review files

- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-tree-crown.png`
- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-tree-branch.png`
- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-island-face.png`
- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-island-growth.png`
- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-island-night.png`
- `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass22-foliage-motion.gif`
- `C:/LocalStudio/Assets/original/props/world_tree_v4/pass22/installed_manifest.json`

## Next

These are priorities for a later instructed pass, not work being started now:

1. Use Tyler's player-height screenshots to settle leaf scale, crown tiering and the desired night glow.
2. Refine representative branch/vine unions and distinct island geology/habitats, then propagate the accepted treatment.
3. Survey full climbing/access routes and establish measured vegetation LOD/performance budgets before broader world implementation.
