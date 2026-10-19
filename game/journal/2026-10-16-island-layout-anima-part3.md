# Saved island layout, gravity-shaped vines and anima contact — pass 18

October 16, 2026. First built checkpoint against Tyler's saved arrangement and corrected 19:18 screenshot. Visual acceptance remains open.

## What was made

Installed `C:/LocalStudio/Assets/original/props/world_tree_v4/pass18/` into the live v4.3 asset folder. All 31 saved X/Z centres are preserved; heights, flora, collision and connections were rebuilt together. `placement_plan.json` records heights, receiving terrain and the saved 30-edge network; the game copy is `assets/world_tree_v4/island_layout_plan.json`.

## Wins

The exact stored terrain maximum is **1265.5503 m**, measured across 64 regions and 67,108,864 samples. Island centres range from **1596.7 to 2900.1 m**. The lowest actual exported rock vertex is **1517.4838 m**: about **251.93 m above the tallest mountain**. All 31 centre landing rays pass in the live map, and all centres agree with the saved layout within export precision.

The 30 proposed links form one connected island network. They use catenary rest shapes with variable slack, lateral variation, asymmetric intertwined growth and attached leaves. No new island-to-tree links are generated. Structural collision stays fixed; leaf tips move. Existing hanging spirals have less regular angular/radius progression. This applies physics to the resting shape; it does not implement ropes that respond dynamically to player loads.

Fifteen anima falls now terminate on actual measured terrain: ten existing mapped source locations and five locally high, sloping receivers. The plan records the measured downhill drop/direction. A basin can receive anima without being a new downstream spring; this is not a complete hydrology simulation. The flow shader mixes teal/violet filaments. The first engine review exposed flat glowing contact plates on slopes; the revised export removes those pool meshes, tapers the stream and adds small fading motes. The corrected daylight view no longer shows the floating contact plates.

Plant instances increased from 2,408 to 2,886; leaf instances from 90,917 to 111,981. Some leaf tips have restrained night emission, and island anima strands are brighter. Moss and small face foliage remain attached to rock. Fixed daylight/night captures and a 60-frame motion sequence provide review evidence.

## Flaws

- Plant coverage still reads sparse in broad island views. Counts alone have not created a lush, otherworldly landscape; top canopy shape, planting hierarchy and integrated face growth need further work.
- Some visible vine attachments still resemble supports, especially steep sections. Catenary sag and irregular strands improve the span but do not finish the joins or growth composition.
- The World Tree's broad canopy masses, abrupt moss patches and repeated branch forms remain. This pass preserves the tree silhouette rather than solving those older issues.
- Connectivity is established as geometry and a graph; complete player travel along every span is untested. Dynamic rope loads, breakage and deformation-following collision are not implemented.
- Anima changes/amplifies land, animals and people is recorded story direction. No mutation/progression system, final landscape reaction or character outcome was invented or implemented here.
- No full-map frame budget, reviewed LOD transitions, exported-game acceptance or visual sign-off. Individual views are not performance certification.
- Godot imports exit 0 but still report a safe-save problem at editor shutdown. Runtime checks pass; physics/texture allocation warnings also remain at final engine exit. The test's pre-quit error check does not erase those later diagnostics.
- Previously saved platforms on moved islands require compatibility review. Real player saves were not edited. No new city layout was built.

## Lessons

Measure the exact terrain before setting altitude guarantees; a coarse planning grid can miss the peak. Freeze the user's horizontal layout and record all derived choices separately. A correct landing coordinate can still produce an ugly contact surface on a slope. Compare the same material under fixed day and night lighting. A catenary addresses gravitational sag; organic attachments, asymmetry and foliage require separate art decisions. Clamp tiny negative endpoint sine values before fractional powers: floating-point round-off otherwise creates complex values in vine offsets. Check for the script's final completion marker, because Blender can return exit 0 after a Python error.

## Numbers

- Main tree: **526,708 triangles**. Final island base: **847,576 triangles** (pass 17: 763,401). Flora is instanced separately.
- GLBs: main **26,881,372 bytes**, islands **37,441,248 bytes**. Editable Blender source **128,677,714 bytes**.
- **84 GPU checks passed**, including 31 positions, 31 centre landings, actual rock clearance, 15 receiving terrain checks, connected graph and pre-quit runtime/shader/scene-cleanup checks (`pass18-world-gpu.log`).
- Broader headless world regression also passes (`pass18-world-regression.log`), including representative falling capsules, entrance walking, mapped receiver alignment and pre-quit cleanup. Its old fixed three-source assertions now read the current placement plan. Engine exit allocation diagnostics remain separate.
- Fixed captures: `pass18-map-overview.png`, `pass18-island-face.png`, `pass18-island-growth.png`, `pass18-island-night.png`, `pass18-anima-contact.png` in `_terrain_work/codex-tree-check/`.
- Motion: **60 frames**, about five seconds at 12 captures/second; `pass18-anima-motion.gif` (**7,142,765 bytes**). This shows flow and small motes with a moving camera; it is not proof of dynamic rope physics or complete climbing animation quality.
- One last-view timing sample was about **7 ms/frame** over 120 frames. Other views were slower; no whole-map FPS claim follows.
- Recovery checkpoint: `_checkpoints_v43/before-layout-pass18-20261016/`.

## Honest rating

Estimated technical placement/clearance checkpoint: **90%** of this narrow brief; full traversal remains. Visual finish against the lush organic reference: **55–60%**. This is the first scored checkpoint for the new arrangement, not a measured increase from an accepted baseline. Placement and contact are concrete progress; living-world art is not yet accepted or finished.

## Next

1. Refine one representative island face, top planting and vine attachment into a cohesive, lush benchmark for Tyler's review.
2. Test actual travel on the vine routes and compatibility of saved island platforms; establish a measured performance/LOD budget.
3. Develop convincing terrain-following anima influence downstream, using the story rule and approved source positions without inventing cities or character outcomes.
