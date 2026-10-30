# Varesh (Lantern Wolf) model: research and build brief

Date: 2026-10-30. Extends `docs/research/references/2026-10-28-creatures.md` (section B and the section 2 house method). It does not repeat that file. Nothing here is built or tested. Every procedure stays untested until it passes in our engine. Marks: SOURCED means a page was opened, with a short quote. INFERRED means our own reasoning.

## 1. Canon facts and constraints

- Role: pack hunter, region R02, diet small wild grazers. Art rule: "Design native anatomy from this ecological role". The old label is "not instructions to copy an Earth animal". SOURCED, `data/creatures.csv:3`.
- Size: 1.1 m is the "longest body dimension", not standing height. SOURCED, `data/asset_requirements.csv:111`.
- Tell: "Two flankers separate while the leader lowers its head." Counter: face the leader, keep clear of the flank, interrupt the pounce. SOURCED, `07-Creatures-and-Companions.md:8`.
- Its cousin Vareshan "lifts its muzzle". The two silhouettes must stay distinct. SOURCED, chapter 07 line 28.
- Attack timings (tell / active / recovery, in seconds), SOURCED, `docs/review/full-game-design/data/creature_attacks.csv` rows CR002_MOVE1-3:
  - MOVE1 "Testing Strike" 0.7 / 0.25 / 0.9, reach 4 m.
  - MOVE2 "Territorial Sweep" 1.2 / 0.6 / 1.6, reach 14 m.
  - MOVE3 "Committed Territorial Sweep" 1.8 / 0.9 / 2.4, reach 18 m.
  - Selection column: "Light in all phases; signature after first teach; committed version below 30% health."
  - So the canon clips **light = MOVE1, signature = MOVE2, committed attack = MOVE3**. "Light" means the light attack, not a light-organ clip. SOURCED (same column). (Critic fix.)
  - Move names, warning text and the selection column are identical to CR001 and CR003, so the table is a template. "Territorial Sweep" with 14-18 m reach does not fit a 1.1 m pack hunter. That is a canon gap. INFERRED.
- Material: "Organic armor/flesh separation", and "avoid generic glowing spikes everywhere". SOURCED, `asset_requirements.csv:111`.
- House style puts it in the Ordinary band: "One tell. No glow at rest." Four legs only. Avoid "any Pandora creature". SOURCED, `HOUSE-STYLE.md:533, 557, 117`.
- Light and form: "Neither glowing materials nor bloom substitute for readable form." SOURCED, chapter 11 line 37.
- One source family plus variants, not a fresh mesh for each catalogue item. SOURCED, `production_asset_register.csv:111`. Per PLAYBOOK line 106, this rig becomes the pack-hunter family skeleton.
- Open conflicts for OPEN-QUESTIONS (INFERRED):
  - Canon level is 20 (R02). The opening S76 pack runs at level 6 (`game-v5/scripts/world/side_s76.gd:19`).
  - S76 uses a 0.8 s tell and a fixed 2 m lunge. Canon says 0.7 s and a 4 m reach.
  - It is not settled whether the 1.1 m includes the tail.
  - "Light" is now settled as the light attack (see above). Still open: what MOVE2 and MOVE3 physically are for this creature at 14 m and 18 m reach. Proposal: MOVE2 = the leader's pounce, cued by the flank split, with the 14 m covering the flankers' fan-out runs; MOVE3 = a double pounce. INFERRED; Tyler decides.
  - Canon says "interrupt the pounce" but no canon row is called a pounce. Which move the interrupt applies to is a gap.

## 2. Function references

- Digitigrade (toe-walking) legs move fast. SOURCED, https://en.wikipedia.org/wiki/Digitigrade: "Digitigrades generally move more quickly".
- Cursorial (running) limbs grow long at the lower bones. SOURCED, https://en.wikipedia.org/wiki/Cursorial: "Increase in length of distal limb bones".
- The shoulder blade is free, so the scapula can "slide forward across the ribcage" (same page). The rig therefore needs sliding scapula bones.
- Muscle sits at the girdles, which gives heavy shoulders and thighs over thin lower legs. INFERRED from the same page.
- The spine drives the stride. SOURCED, https://en.wikipedia.org/wiki/Cheetah: stride comes "mainly from the flexion of the spine". The tail "serves as a rudder".
- A front-heavy frame helps the leader read. SOURCED, https://en.wikipedia.org/wiki/Spotted_hyena: "well-developed neck and forequarters".
- Non-wolf traits worth using. SOURCED, https://en.wikipedia.org/wiki/Thylacine: jaws open "up to 80 degrees", and a "stiff tail".
- Proportions, INFERRED from the dhole, thylacine, cheetah and wolf pages, assuming 1.1 m is head plus body:
  - shoulder 0.58-0.62 m
  - head 0.20-0.22 m, kept small
  - deep, narrow chest
  - tail 0.35-0.45 of body length, carried stiff
  - if canon means 1.1 m including the tail, scale all of these by about 0.7
- Pounce crouch. SOURCED, https://en.wikipedia.org/wiki/Cat_behavior: "head low to the ground", then "extremely tense before springing".
- Pack behaviour. SOURCED, https://en.wikipedia.org/wiki/Hunting_behavior_of_gray_wolves: wolves "isolate an individual". SOURCED, https://en.wikipedia.org/wiki/Dhole: the rest of the pack pulls prey down "by the flanks". No opened page documents true flanking runs, so the fan-out is our design. INFERRED.
- Head-low reads as a stalk, not as dominance. A low, flat body reads as submission (wolf page: they "carry their bodies low"). So the tell must coil the spine and raise the hackles. INFERRED.
- Light organ. SOURCED, https://en.wikipedia.org/wiki/Anomalopidae: the organs sit "underneath their eyes" and are shut off "using either a dark lid". This fits "no glow at rest": the lid stays shut until the tell. INFERRED.

## 3. Look method rules

1. Every shape has a reason, and danger reads through angles. SOURCED, https://beforesandafters.com/2023/02/19/shape-language-silhouettes-and-scanning-nurnies/: "weaponizing the shapes, the angles, and the lines". Make the brow, shoulders and spine wedges. Keep the belly and haunch soft. INFERRED.
2. Readability comes first, and few material breakups. SOURCED, http://www.pocketgamer.biz/translating-the-warcraft-aesthetic-to-mobile-arclight-rumble/: "It starts with readability." Use two or three material zones. INFERRED.
3. Colour follows the creature's role, from real-animal palettes. SOURCED, https://gizmodo.com/27-avatar-questions-answered-by-the-movies-designers-5464478: "colors were driven by what roll the creature played" (spelling as on the page).
4. Break the Earth read through structure, not colour. Change at least two structural features: jaw, eye placement, display organ or digits. INFERRED from the same page.
5. Ask how each mechanism works. SOURCED, https://artcenter.edu/connect/dot-magazine/articles/concept-designer-neville-page-on-critiques-directors-and-gaboon-vipers.html: "I always ask the 'how' and the 'why'".
6. Early monsters get "relatively simple attacks, easy tells". SOURCED, https://vice.com/en/article/the-developers-of-monster-hunter-explain-what-its-like-to-build-monsters.
7. The leader reads at a glance. SOURCED, https://shacknews.com/article/141132/monster-hunter-wilds-gamescom-preview: scattering the pack ends with "isolating the alpha". The leader gets a bigger frame and a lit organ. Flankers are about 85% scale with no crest. INFERRED.
8. Never cute: no big round eyes, round cheeks or big head. Use moss and leaf in the hide (`WORLD-LOOK.md:12`). INFERRED and SOURCED.

## 4. Three concept directions

Shared: plated, mostly hairless hide with a short sculpted fur ruff. Dusk woodland palette of bark umber, moss olive and slate. Cold accent light, shut at rest. INFERRED.

**A. Brand-Jaw (recommended)**
- Canon role and tell: a forward-wedge pack hunter. The head drops and a brow lens opens straight at the player.
- Function reference: hyena forequarters and cheetah spine flex.
- Signature feature: a shovel-like brow plate holding a lidded lens.
- Weak point: the lens and the wet glossy membrane around it, set against matte bone. A hit there during the crouch interrupts the pounce.
- Silhouette test: an arrowhead from the side, and a low wedge at 15 m.
- Must not look like: a wolf muzzle, or Avatar viperwolf / Pandora creatures. So no split triple jaw and no neck breath slits. Use a deep-hinged two-part jaw (thylacine gape) and the single lidded brow lens instead. The eyes stay small, deep-set and narrow under the brow plate, and never glow. Ears are short and swept back flat along the skull, never upright triangles (upright pointed ears plus a muzzle reads as an Earth wolf or dog). INFERRED.
- Leader versus flankers: all three carry the lens (one mesh family), but only the leader opens it on the tell. Flankers show the split through body movement, at 85% scale with a smaller brow plate. INFERRED.

**B. Spine-Lamp**
- Dorsal blade plates fan out on the warning clip, and light nodes run between them.
- Function reference: a cursorial (running) back with flex.
- Weak point: translucent membrane between the plates.
- Silhouette: a tall hunched ridge.
- Must not look like: "generic glowing spikes everywhere", which canon forbids. It also needs a fanning rig. Not recommended.

**C. Throat-Lure**
- A throat sac that glows and inflates.
- Function reference: a counterweight tail for the pounce.
- Weak point: the inflated sac.
- Silhouette: a compact brute.
- Must not look like: a frog or anglerfish. Hiding the light behind a lowered head weakens the canon tell, and the inflating part costs rig work. Not recommended.

Why A: the canon tell itself becomes the light event. It has the simplest rig (one lid bone and one jaw bone). It is the most manly and least cute, and it shows clearly from the front, which suits the counter "face the leader". INFERRED. Tyler picks.

## 5. Build pipeline (bpy, Blender 5.2)

Lesson first: the Skin-modifier mannequin went "blobby" three times (LESSONS:5). Skin is therefore only a proportion guide here, never the base.

No old assets: nothing from Quaternius, the old asset library or the purple wild kit, not even as a donor mesh, skeleton, proportion guide or animation source. That applies to the mannequin's Quaternius-based rig too (DECISIONS-DIGEST:40). Do not use Blender MCP `search_assets`, `import_asset` or `generate_3d` for this creature. Everything is built new in bpy. (Critic fix.)

1. **Proportion skeleton.** Build vertices and edges at the measured fractions. Use `skin_armature_create()` only to check lengths. SOURCED, https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/skin.html: "Each edge becomes a bone."
2. **Block-out.** Hard-edged scripted masses (wedge brow, shoulder blocks, plates), joined with `voxel_remesh` at about 0.008 m. SOURCED, https://docs.blender.org/api/current/bpy.ops.object.html: "All data layers will be lost".
3. **Sculpt.** Multires ×4. Push big forms through vertex-group masks. Fade masks softly to avoid weight-edge ledges (LESSONS:74).
   - Scripted strokes do exist: `bpy.ops.sculpt.brush_stroke(stroke=...)` will "Sculpt a stroke into the geometry". SOURCED, https://docs.blender.org/api/current/bpy.ops.sculpt.html.
   - But the operator needs a sculpt-mode viewport context, so a headless script cannot rely on it. INFERRED.
   - Main route: Displace modifiers driven by masked vertex groups, plus procedural textures for the plates and fur clumps, then apply. Strokes are optional, done only in the live Blender session. INFERRED, untested.
4. **Retopology.** `quadriflow_remesh(mode='FACES', target_faces≈5500, use_mesh_symmetry=True, use_preserve_sharp=True)`. Check the loops at shoulder, elbow, knee, hock and jaw (SOURCED, https://gonzaloandurell.github.io/minotaur-pipeline.html: "Carefully designed edge-loops around joints"). Test one leg first.
5. **UVs.** Seams along the belly, inner legs and mouth. Conformal unwrap, then pack with margin 0.005.
6. **Bake.** Cycles, selected-to-active: normal (tangent), AO, cavity, margin 16. SOURCED, https://docs.blender.org/manual/en/latest/render/cycles/baking.html: "Hard splits ... should be avoided."
7. **Material.** Principled BSDF baked to images. Pack ORM. Separate emissive mask for the lens.
8. **Export.** GLB. Origin at the feet, 1 unit = 1 m, transforms applied, facing +Z in glTF. Turn backface culling on before export (SOURCED, https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html). Keep the `.blend` outside `assets/`. The script must print `DONE`, and stderr must be read.

Budgets (INFERRED, using CryEngine's non-main range "3.5 to 16.5 thousand triangles" as the floor; SOURCED, https://www.cryengine.com/docs/static/engines/cryengine-3/categories/1114113/pages/1310905):
- Triangles: LOD0 body 9-12k, plus about 2k of cards, per wolf. A pack is about 40k.
- Textures: one shared set of 2048² albedo, 2048² normal (RGTC), 2048² ORM and a 512² emissive. About 17 MB of VRAM with mips.
- LOD1: Godot auto-LOD, checked in a close-up. SOURCED, https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html: auto-LOD has issues "especially in skinned meshes".

## 6. Fur route

Route B: fur clumps sculpted into the body and baked, plus 60-150 alpha-scissor cards on the ruff, hackle ridge and tail tip. The leader gets the larger card set. INFERRED.

- Scissor cards are opaque in the depth prepass and cast shadows. SOURCED, https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html.
- Use TAA, which works best "when using Alpha Scissor". SOURCED, https://docs.godotengine.org/en/stable/tutorials/3d/3d_antialiasing.html.
- Avoid alpha-to-coverage: "the partial coverage pixels don't get depth sorted at all". SOURCED, https://github.com/godotengine/godot/issues/84242, still open on 4.7.2.
- Rejected: shell fur (a plush, cute drift, and shells T-posed in https://queenofsquiggles.codeberg.page/tech/shell-fur-breakdown/) and strands. SOURCED, https://www.nvidia.com/en-us/geforce/news/the-witcher-3-wild-hunt-graphics-performance-and-tweaking-guide/: strands cost "fifteen to twenty frames per second".
- Settings: body roughness 0.7-0.85, rim 0.3-0.5. Cards double-sided, threshold about 0.45, normals bent outward from the root. Fallback is `depth_prepass_alpha`. Drop the cards past about 25 m. INFERRED.

## 7. Rig and the 12 clips

- Do not start from a stock Rigify animal sample (the manual shows a "Cat meta-rig built by samples"; SOURCED, https://docs.blender.org/manual/en/latest/addons/rigify/metarigs.html). Bone lengths come from our own section 2 fractions, so the frame is not an Earth animal's. INFERRED.
- Rig: deform-only, about 36 bones, built in bpy. Bones: root, pelvis, spine ×4, chest, two sliding scapulae, neck ×2, head, jaw, lens lid, ears ×2, tail ×4, and four leg chains (thigh, shin, paw, toe). Maximum 4 weights per vertex. INFERRED.
- Leg rest angles. SOURCED, https://docs.blender.org/manual/en/latest/addons/rigify/rig_types/limbs.html: the front shin "should not be parallel to either thigh or paw".
- Run a range-of-motion test on the pounce crouch and on the head-lower pose before any animation (weights-8heads lesson).
- IK helpers are for authoring only. Bake to FK, then delete them. Export Actions starting at 0. Name clips `varesh_<clip>`, and add `_loop` where the clip loops (SOURCED, https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html: loop flag set from the name).

Clips at 30 fps (frame counts INFERRED; timings must match canon):
1. idle_loop: 60 frames, procedural breath.
2. Locomotion: walk_loop 32, trot_loop 20, gallop_loop 14, blended by speed. Measure stride on the rig (LESSONS:79).
3. turn_l and turn_r: 20 frames each. The head leads.
4. feed_loop: 48 frames.
5. warning: 36 frames. Head lowers, spine coils, hackles up, lens lid opens (leader only). This is the shared canon tell.
6. light (MOVE1): tell 21 frames (0.7 s), active 8 frames (0.25 s), recovery 27 frames (0.9 s). A short lunge-bite, about 4 m.
7. signature (MOVE2, leader pounce): tell 36 frames (1.2 s), active 18 (0.6 s), recovery 48 (1.6 s). Root motion.
8. committed attack (MOVE3): tell 54 frames (1.8 s), active 27 (0.9 s), recovery 72 (2.4 s). Only below 30% health.
9. recovery: a separate stagger clip for interrupted attacks. Each attack also carries its own canon recovery segment from 6-8. (Critic fix: an earlier draft got signature as 33 frames, which is 1.1 s, not 0.7 s, and used 0.9 s recovery for the committed move.)
10. hit_front and hit_back: 10 frames each. The lid snaps shut.
11. retreat_loop: 20 frames.
12. death: 48 frames, front legs first. The light fades.

Blocked key poses go to Tyler before smoothing (PLAYBOOK line 125).

## 8. Engine hook-up

Contract from `game-v5/scripts/combat/creature.gd` (INFERRED from reading the code):
- Set `cfg.model` and `cfg.anims`. The scene must have a single AnimationPlayer.
- Model faces +Z, with its origin at the feet.
- Code changes needed:
  - Every clip except `"Attack"` loops. Death and recovery would loop.
  - `_resolve` hides the model at once, so the death clip never shows.
  - `take_hit` plays no clip.
  - Roughness is forced to 0.85, which overrides baked roughness.
  - The tell squash of 0.88 stacks on top of the clip.
  - There is no flank-split logic; all three wolves run the same code.
  - There is no collision; canon wants readable hit regions.
- Update `game-v5/tests/test_side_quests_flow.gd` and `capture_side_quests.gd`. Cite a clean reimport run.

## 9. Risks, two tries, approvals

- Risks: Quadriflow joint loops, blobby block-out, card shimmer under TAA, a Pandora look-alike, and a cute drift.
- Two tries per step:
  - Retopology: change the seed, then hand-place loops on a Shrinkwrap cage.
  - Procedural cycles: switch to hand-keyed pose tables.
  - Cards: switch to `depth_prepass_alpha`.
- Tyler approves (baseline first):
  1. the direction (A recommended)
  2. whether 1.1 m includes the tail
  3. the level 6 versus 20 conflict and the timing conflict
  4. what MOVE2 and MOVE3 physically are, and which one is "the pounce"
  5. the grey sculpt baseline at three views and at 15 m
  6. the blocked poses

## 10. Sources (pages opened by the research passes)

Wikipedia: Digitigrade, Cursorial, Cheetah, Spotted hyena, Thylacine, Wolf, African wild dog, Dhole, Cat behavior, Hunting behavior of gray wolves, Photophore, Anomalopidae, Anglerfish, Firefly, Gait, Twelve basic principles of animation.

Look:
- beforesandafters.com (shape language)
- pocketgamer.biz (Arclight Rumble)
- gizmodo.com (27 Avatar questions; 5 designers)
- artcenter.edu (Neville Page)
- vice.com (Monster Hunter)
- shacknews.com (Wilds preview)
- cookandbecker.com (Elden Ring)

Blender:
- docs.blender.org: Skin, Remesh, sculpt remesh, bpy.ops.object, Cycles baking, Rigify limbs, Rigify metarigs, glTF 2.0
- blenderartists.org/t/game-ready-model-process-results/1408212
- gonzaloandurell.github.io/minotaur-pipeline.html
- cryengine.com character budgets

Godot:
- docs.godotengine.org: optimizing 3D, mesh LOD, importing images, available formats, BaseMaterial3D, 3D antialiasing, node type customization, advanced import, retargeting, AnimationMixer, AnimationTree
- github.com/godotengine/godot/issues/84242
- github.com/godotengine/godot/pull/40364
- github.com/ismailivanov/TressFX-Godot/releases
- godotshaders.com (shell fur)
- queenofsquiggles.codeberg.page
- forum.godotengine.org/t/godots-skinning-algorithm/72317

Other:
- nvidia.com (Witcher 3 guide)
- gdcvault.com/play/1028080
- game-rig-tools-documentation.readthedocs.io (paid, skipped)
- community.adobe.com (Mixamo quadrupeds)
- Autodesk 3ds Max 2011 help (foreleg blocking)

Search summaries only (not counted as sources): the Didier Eurogamer quote, the Diablo IV quarterly update, the RE Engine shell fur note.

## 11. Critic notes (completeness pass, 2026-10-30)

Changed in this file:
- **"Light" settled from canon.** The selection column in `creature_attacks.csv` maps light, signature and committed to MOVE1, MOVE2 and MOVE3. Removed the "light = lid pulse" clip and added MOVE2, which the draft had missed.
- **Clip timings fixed.**
  - The signature clip was 33 frames, which is 1.1 s, not the 0.7 s claimed.
  - The pounce was a 32-frame "committed" clip that matched no canon row, and it used MOVE1's 0.9 s recovery.
  - Every attack now carries its canon tell / active / recovery frame counts at 30 fps.
- **Code paths corrected**: `v5/` is now `game-v5/`. Note: AGENTS.md calls `game/` (v4.3) canonical, but the creature code lives in `game-v5/`. Confirm which tree gets the model.
- **No-old-assets rule added.**
  - No Quaternius or old-library donors at all: not mesh, rig, proportions or clips.
  - No Blender MCP asset import or generation.
  - No stock Rigify animal sample as the skeleton.
- **Contradiction fixed**: direction A said "brow lens", but its "must not look like" line said "eye-lamps". It now uses one brow lens, with small, non-glowing eyes.
- **Earth-wolf and cute guards added**: ears short and swept back flat, never upright triangles; eyes deep-set; the leader and flanker lens rule is defined.
- **Sculpt step made realistic for scripted work.** The brush-stroke operator needs a viewport, so the main route is now masked Displace modifiers.

Still open (not fixed here):
1. MOVE2 and MOVE3 are template rows ("Territorial Sweep", 14 m and 18 m reach, the same text as CR001 and CR003). What they physically are for Varesh, and which one is "the pounce" to interrupt, is a canon gap for OPEN-QUESTIONS.
2. The conflicts are not yet written into `OPEN-QUESTIONS.md`: canon level 20 versus opening level 6; S76 uses a 0.8 s tell and a fixed 2 m lunge where canon has 0.7 s and 4 m; whether the 1.1 m includes the tail.
3. There is no image reference board. Rule 9 asks to show references with the plan, but every look reference is a text quote. Collect frames (WoW, Diablo, LOTR wargs as function only) before the grey sculpt.
4. Several section 2 proportions are INFERRED with no measured source. The shoulder height of 0.58-0.62 m on a 1.1 m body is tall for a low stalker; check it against opened pages with numbers.
5. The palette and lens colour are unspecified: no values, and nothing on avoiding default cyan or bloom. There is no material zone map.
6. Hit regions and collision shapes are not specified: lens weak-point size, body capsules, the hurtbox during the crouch.
7. The flank-split behaviour is called "our design" but has no spec: separation distance, angle and timing against the 1.2 s tell. It needs a feature-spec before the clips.
8. The sources list in section 10 names pages, such as Wolf, African wild dog, Firefly, Gait, cookandbecker and the Autodesk help, that no claim in the body uses or quotes. Either cite them or drop them.
9. Root-motion pounce versus the code's fixed lunge: no decision yet on in-place clip plus code motion versus extracted root motion.
10. The budgets are untested. The 2048² texture set may be oversized for a 1.1 m creature, with 1024² as a fallback. Measure with performance-check.
11. There is no council-review or hawk-eye checklist step on the grey sculpt or blocked poses.

## 12. Head rebuild spec (2026-10-30)

This is head attempt 2 of 2 (two-tries rule). If it fails review, switch route or ask Tyler. All numbers are untested until the grey head passes review.

Frame: blockout coordinates from `build_varesh_blockout.py`. y runs forward, the nose tip is at y 0.575, x is half-width, z is up. Head length L = 0.21 m. That comes from the brief's 0.20-0.22 m (section 2), so the occiput sits at y 0.365. The menace pass suggested 0.22-0.24 m. I kept the brief's smaller value, because "a large head shape increased perceived cuteness" (https://en.wikipedia.org/wiki/Baby_schema).

### (a) Landmarks
- **Width at the cheeks.** Bony width is 0.64 L = 0.134 m. That is the hyena/lion ratio of 0.67 (Dokkyo pages), less 2-4% for the max-length basis; the wolf is 0.50-0.57. SOURCED ratio. Flesh width is 0.155 m (half 0.078) at y 0.43-0.45, with masseter bulk added (INFERRED). The dhole's "masseter muscles are highly developed compared to other canid species" (https://en.wikipedia.org/wiki/Dhole, opened today). This must be the widest point of the head.
- **Head depth.** From the top of the brow plate (z 0.555) to the chin under the hinge (z 0.395) is 0.16 m. Width over depth is 0.97, which meets the "width ≥ 0.9 × height" rule. INFERRED.
- **Cranium.** The top is flat with superellipse e 3.0, not a dome. A sagittal ridge 0.6-1.0 cm high runs from the back of the plate to the occiput. The crest "serves primarily for attachment of the temporalis muscle" (https://en.wikipedia.org/wiki/Sagittal_crest). The dhole has a "wide and massive skull with a well-developed sagittal crest" (Dhole page). SOURCED.
- **Muzzle.**
  - Length is 0.40 L = 0.084 m, so the stop is at y 0.491. That is shorter than a wolf's and longer than a cat's. The dhole's "rostrum is shorter than that of domestic dogs" (Dhole). The ratio is INFERRED.
  - Depth is 0.09 m at the stop and 0.07 m at the tip (upper 0.05 plus lower 0.02).
  - Width at the tip is 0.078 m (half 0.039). That keeps the skull-to-nose width ratio at 2:1 or less.
  - The end is square. The hyena has a "blunt muzzle and broad rhinarium" (https://en.wikipedia.org/wiki/Spotted_hyena, opened today).
  - The profile is convex with no dip. The dhole skull is "convex rather than concave in profile".
- **Nose pad.** 0.060 m wide by 0.035 m tall. It is a flat, squared pad that stands 3 mm proud of the upper lip. INFERRED.
- **Brow plate (shovel).**
  - Widest at the front: half-width 0.068 at y 0.50, against skin at about 0.058. It overhangs the sockets.
  - It narrows to half-width 0.045 at y 0.42.
  - The front edge is 2.5 cm thick and the rear 1.2 cm.
  - It projects 1.5-2.0 cm past the skin over the eyes.
  - The top is a flat plane tilted 8-12° nose-down.
  - From the front, its centre dips 1.0-1.5 cm below the corners, making a downward V. Threat brows point "down and in", and "the acute angle is critical" (https://pmc.ncbi.nlm.nih.gov/articles/PMC6097630). SOURCED.
  - Bevels are 2 mm, with no rounding.
- **Lens.** A 2.2 cm disc sits in a notch on the plate's front underside, on the midline, at y 0.51, z 0.515. It faces 20° below forward, so a head drop of about 25° aims it at the player. The lid is shut at rest. INFERRED.
- **Eyes.**
  - Narrow slits, 1.6 × 0.5 cm, kept under 1/8 of head width.
  - Placed at y 0.495 (about 0.38 L from the nose), x 0.052, sunk 1-1.5 cm under the plate.
  - The front end tilts 10-15° down.
  - Each faces about 30° off the forward axis. Finarelli & Goswami give convergence of wolf 18.1° and hyena 29.0° (https://pmc.ncbi.nlm.nih.gov/articles/PMC2707091/). Use these as relative values only. Small eyes are SOURCED from Borgi 2014 (PMC4019884).
- **Jaw hinge.**
  - At 0.72 L from the nose: y 0.424, z 0.40, level with the tooth row. INFERRED.
  - Lower-jaw depth: 5.0 cm at the hinge, 4.2 cm (0.20 L) under the carnassial at y 0.47, and 2.2 cm at the chin.
  - The chin line is level or hooks slightly down, never rising.
  - The gape limit is 80°. The thylacine could open "up to 80 degrees" (https://en.wikipedia.org/wiki/Thylacine). SOURCED.
- **Mouth line.**
  - It runs from z 0.445 at y 0.57 to the corner at y 0.455, z 0.430, so it slopes about 7° down toward the back.
  - The corner sits 4 cm behind the eye.
  - The upper lip overhangs the lower jaw by 0.5 cm and droops at the corner.
  - The dolphin grin is anatomy, "a feature of a dolphin's anatomy" (worldanimalprotection.org.au). INFERRED application.
- **Ears.**
  - Blades 7-8 cm long, at most 1.5 cm wide, 0.4 cm thick, with a 2 mm tip radius.
  - The root is at y 0.40, x ±0.045, z 0.535, behind the plate.
  - They lie 15-25° off the head axis, with 10° of lift at most.
  - Spotted hyena ears are "rounded rather than pointed" (Spotted hyena page). Copying them would repeat the mouse-ear failure.

### (b) Menace do / don't
- **Do:**
  - a downward-V brow plate that overhangs and shadows the eyes
  - square masses for the head block, jaw and cheeks
  - triangles for the brow corners, ears and teeth
  - cheeks as the widest point
  - a flat or downturned mouth with a far-back corner
  - small, sunk slit eyes
  - visible hard planes ("tight skin", blogs.ulster.ac.uk/scottmoore/?p=2002)
  - a small head
- **Don't:**
  - a round dome
  - a tapered or pointed snout
  - an upturned mouth corner
  - round or disc ears
  - big or exposed eyes
  - a narrow face
  - curves as primary forms ("curvilinear forms are perceived as pleasant", PMC6097630)
  - a wolf stop plus upright ears

### (c) Modelling route
1. The head is its own loft with 14-16 stations from y 0.365 to 0.575, not 6. Use superellipse e 3.0 on top and bottom. Add a 1.5-2 cm step up at y 0.47-0.50 under the plate, then keep the muzzle top flat.
2. The lower jaw is a separate loft hinged at (0.424, 0.40). Its bone is the jaw pivot.
3. Masseter and cheek masses are flattened boxes with 3 mm bevels, joined at y 0.42-0.46.
4. The nose pad is a beveled box at the tip.
5. The brow plate is a separate solid with a flat top, the V front and 2 mm bevels. It must not conform to the skin. The lens notch is cut with a boolean.
6. Cut the eye sockets under the overhang and seat the slits at the surface.
7. Ears are tapered blade meshes.
8. Voxel-remesh only the body and the neck seam. Add the head parts after remesh and smoothing. Use at most 2-3 smooth iterations near the head, or a vertex-group mask.

### (d) Review checks
1. Silhouette thumbnails at 64 px, from the front, side, 3/4 and top. Reject on any of: a dome, a point, an upturned mouth, a round ear, an eye wider than 1/8 of head width, or a wolf or dolphin read.
2. A script prints the measured landmarks against this list. The tolerance is ±10%.
3. Head-drop pose: the lens is visible from 2 m in front, and the eyes stay in shadow.
4. Jaw at 80°: no tearing, and the hinge sits behind the eye.
5. Run `studio/REVIEW-CHECKLIST.md`, the hawk-eye zoom and the council before Tyler sees it.
