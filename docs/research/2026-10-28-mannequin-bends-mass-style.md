# Mannequin approval plan: bulk, bends and body style (2026-10-28)

Asked by Tyler: get the grey mannequin to approval. That means bulking the legs and hands to match the strong shoulders, fixing the knee, neck, glute and shoulder bends, and moving the body style toward our look target. This doc combines four research reports. It builds on `2026-10-29-mannequin-weights-reshape-anatomy.md`, `2026-10-28-base-body-mannequin-sources.md` and `docs/specs/rebuild/TARGET.md`, and does not repeat them.

Status: researched, **untested in our engine**.

Labels:
- **SOURCED**: the page was opened and is quoted. Quotes passed through a fetch tool, so they are near-verbatim.
- **LOCAL**: checked on the PC.
- **INFERRED**: our own reasoning.

## Short answer
- **Order.** Measure first. Make the bone changes next. Then sculpt the bulk and the style. Then fix the joints. Corrective shapes come last.
- **Why this order:**
  - Correctives come only after the rig and weights are final (Blender Studio).
  - Shape keys block the Pose-as-Rest step, so bone changes go first.
  - The bulk changes how the joints bend, so the joint fixes go after it (INFERRED).
- **One method per joint:**
  - Knee: a half-rotation helper bone plus one weight cut. Add 1 corrective only if needed.
  - Glute/hip: the same helper pattern, with 1 corrective as fallback. The hip source is unverified.
  - Neck: neckline weights, plus spreading the hunch over the spine, neck and clavicle in the Blender clips. 1 trap corrective as fallback.
  - Shoulder: lift the clavicle in the clips, then add up to about 4 corrective shape keys baked into the clips.
- **Style.** Simplify into big readable masses under real PBR light. Keep the anime appeal for the face and hair. Do not shrink the head again.
- **Checks.** Our area ratio, a weight checksum, limb widths in head units, a new neck-sink measure, Godot renders of the same frames, and a frame-time check.

## Where we stand (LOCAL)
- `rom_final.json`, worst frames:
  - knee 0.661 at deep_squat (flagged "collapse");
  - hip 0.828 at deep_squat;
  - shoulder 0.859 at arm_behind_head;
  - elbow 0.935.
- The neck metric runs from 0.964 (shrug) to 1.033 (hunch). **It does not detect the hunched-neck sink.** We need a new measure for that.
- `mannequin_report.json`:
  - 65 groups, weight checksum 7281.0, max 4 weights;
  - 14,318 tris, 86 clips, 1.80 m, 7.99 heads (head 0.225 m).
- `mannequin_grey.glb.import`:
  - `unimportant_positions = true`;
  - `except_bone_transform = false`;
  - `unmapped_bones = false`;
  - `remove_immutable_tracks = true`;
  - `import_rest_as_RESET = false`.
- `godot_helper_compare_valid.jpg`: the deltoid helpers give no visible gain in any of the six poses.
- The rest sheet shows a carved six-pack, serratus and busy chest detail. That is more fine anatomy than our look target wants (INFERRED from the image).

## Findings (sourced)

### 1. The order studios use
- Blender Studio: "Normally, the control rig and the weight painting has to be finalized before corrective shape keys can be authored". Correctives are "a final level of polish." ([Blender Studio](https://studio.blender.org/tools/artist-guide/asset-creation/rigging))
- bclark: "How you drive them won't matter if you don't skin them well" ([tech-artists.org](https://www.tech-artists.org/t/advice-on-gettting-good-joint-deformation-for-game-models/11146)).
- primal_r: "you can't fix a bad pose with correctives." He also budgets them: "For knees you should need 1 or maybe 2 ... For shoulders more - maybe 4 or so." ([tech-artists.org](https://www.tech-artists.org/t/deformation-issues/1977))
- The same thread blames the pivot first: "The knee joint looks like it is to far forward and high in the leg."
- So the order is: pivots, then topology, then weights, then helper bones, then correctives.

### 2. Knee: a helper bone first
- The recipe: "The knee bone is a child of the upper leg and has a Copy Rotation constraint on it targeting the lower leg ... local space, influence at 0.5." ([Blender Artists](https://blenderartists.org/t/how-do-i-fix-this-knee-topology/1653202))
- The weight fix: "remove influence from the upper leg on the top of the calf in the back of the lower leg".
- Topology: "correctly placed triangles often give much better results than desperately forced quad topology."
- Deep flex is a known weak zone: "issues such as intersections, loss of volume, pointy kneecaps" ([80.lv](https://80.lv/articles/this-3d-animated-squat-would-make-even-boris-the-slav-king-proud)).
- Why smoothing failed for us (INFERRED). A vertex split 50/50 between two bones collapses toward the bone axis. Smoothing makes more split vertices. A helper bone carries the crease ring rigidly at half the angle, so it keeps its distance from the pivot.
- Why this suits our pipeline:
  - Rotation tracks survive our import.
  - The exporter bakes constraint-driven deform bones: "Animation for deformation bones are baked." ([glTF manual](https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html))
  - Armour skinned to the same bones inherits the fix (INFERRED).

### 3. Glute/hip: the same pattern (weak source)
- The hip version of the 50% helper comes from a Polycount search summary only. That page was blocked, so it is NOT verified. We use it by analogy to the knee.
- Anatomy target (earlier doc, Proko): the gluteal fold "disappears when the leg flexes forward". The fix should stretch the fold, not crease it.
- Godot trap: "Removes Position tracks other than root_bone and scale_base_bone defined in SkeletonProfile" ([Godot retargeting](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html)). Our import has this on, so any helper that **translates** loses its motion. Helpers must rotate only.

### 4. Neck: weights and rotation spread
- sozap: "One key point is to propagate rotations". Rotate each bone "just a little bit, and you'll end up with a much cleaner deformation." ([Blender Artists](https://blenderartists.org/t/any-info-on-how-corrective-shape-keys-are-done-for-shoulders-or-thighs/1412695))
- The neckline should share influence between the head and upper-torso bones (Roblox, in the earlier doc).
- Every clip is baked in Blender, so the hunch clips can spread the bend over spine_02/03, the neck and the clavicles (INFERRED).
- No opened page covers the trapezius in a hunch. A trap corrective is a fallback, INFERRED from the general sources.

### 5. Shoulder: clavicle first, then correctives
- This is the hardest joint everywhere. primal_r budgets about 4 correctives here.
- MetaHuman drives extra joints from pose readers: "Drive the translation, rotation, and scale of a joint based on the rotation of another joint." ([Epic](https://dev.epicgames.com/documentation/metahuman/maya-pose-editor))
- The 80.lv Blender shoulder rig aims for good deformation first, "adding corrective shapes only as a final refinement if necessary." ([80.lv](https://80.lv/articles/check-out-this-automatic-shoulder-rig-set-up-with-blender))
- Our two rotation-only helpers failed. That fits a compression and volume problem, not a hinge (INFERRED).
- The cheap check first (INFERRED from "propagate rotations"): does the clavicle lift when the arm goes overhead? If not, all the bend lands on the upper arm.

### 6. Corrective shape keys, end to end
**Authoring.**
- The Corrective Shape Keys extension "Creates a corrective shape key for the current pose." ([extensions.blender.org](https://extensions.blender.org/add-ons/corrective-shape-keys/)) It is v1.0.0, GPL, "Blender 4.2 LTS and newer".
- Its workflow: "Create duplicate for editing", sculpt the copy, then "Add as corrective pose-shape", which "Adds first object as shape to second object for the current pose while maintaining modifiers." ([manual 4.1](https://docs.blender.org/manual/en/4.1/addons/animation/corrective_shape_keys.html))
- The built-in "Save as Shape Key" stores the already-posed shape. Using it as a corrective would double-deform (INFERRED).

**Drivers.** Rotational Difference "Provides the value of the rotational difference between two objects or bones, in radians." Swing and Twist modes split a rotation into a swing part and a twist part. ([Drivers panel](https://docs.blender.org/manual/en/latest/animation/drivers/drivers_panel.html))

**Export.**
- Driver-sampled shape key animation needs the mesh to be "a direct child of the bones' armature".
- Reset Shape Keys between actions "is needed when some shape keys are not keyed on some animations." ([glTF manual](https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html))
- Apply Modifiers must be off: "Shape Keys can't be retrieve when using Apply Modifiers" ([exporter commit](https://archive.blender.org/lists/bf-extensions-cvs/2022-September/011129.html)).

**Godot import.**
- Morph weights become blend shape tracks with the path `mesh path + ":" + shape name` ([gltf_document.cpp](https://raw.githubusercontent.com/godotengine/godot/master/modules/gltf/gltf_document.cpp)). TYPE_BLEND_SHAPE is "Blend shape track." ([Animation](https://docs.godotengine.org/en/stable/classes/class_animation.html))
- `except_bone_transform` would delete them, but it is off in our import.
- With deterministic on, a missing track "is treated as if it had the initial value" ([AnimationMixer](https://docs.godotengine.org/en/stable/classes/class_animationmixer.html)). So turn on `import_rest_as_RESET` and keep deterministic on.

**Cost.** The compute shader runs `for (uint i = 0; i < params.blend_shape_count; i++)` for every vertex ([skeleton.glsl](https://raw.githubusercontent.com/godotengine/godot/master/servers/rendering/renderer_rd/shaders/skeleton.glsl)). Cost grows with vertices times shapes. Not measured.

**Correction to the 2026-10-29 doc.** That doc said correctives need a custom script and will not be in the clips. Every clip is now made in Blender, so baked tracks carry them. Only armour meshes still need their own copies.

### 7. Limb mass targets (canon is SOURCED, heroic ranges are INFERRED)
H = head = 0.225 m. deWit's "part" = 1/4 H.
- **Thigh:**
  - Canon: "The Thigh, at its thickest, is 3 parts wide." = 0.75 H ([deWit](https://studydrawing.pages.dev/book/dewit-proportions/dewit-proportions-page-16)).
  - Heroic: 0.80-0.85 H. Put the mass on the outer and front thigh, because two thighs are capped near our 1.53 H hips (INFERRED).
- **Knee:** about 0.42 H. Life Drawing Academy: the calf width equals "the width of the foot and also equal to the width of the knee" ([LDA](https://lifedrawing.academy/drawing-lessons/how-to-draw-male-body.html)). Keep it slim.
- **Calf:** canon 2 parts = 0.5 H. Heroic 0.55-0.60 H (INFERRED).
- **Ankle:** 1 part = 0.25 H. Keep it thin, so the calf reads.
- **Upper arm and forearm:** no opened source. Starting guess: 0.50-0.55 H and 0.45-0.50 H (INFERRED, check against references).
- **Wrist:** 1 part = 0.25 H.
- **Hand length:**
  - Canon: "The height of the face is the length of a hand." ([LDA](https://lifedrawing.academy/drawing-lessons/human-body-proportions)), about 0.83 H.
  - Heroic: Gnomon's John Brown "intentionally enlarges the hands to convey strength and power" ([Gnomon](https://ca.thegnomonworkshop.com/workshops/sculpting-comic-book-style)). Target 0.85-0.90 H (INFERRED).
- **Foot:**
  - Canon: "the foot is a bit longer than the head." ([Proko](https://www.proko.com/course-lesson/human-proportions-average-figure)).
  - Target 1.10-1.20 H (INFERRED).
- **Balance rule (INFERRED).** Scale girth by about 1.15-1.2x, not the full 1.36x shoulder excess. Keep the joints near canon. Judge as a black silhouette at gameplay distance. As 80.lv puts it: "Small details should add visual interest to your major silhouette reads, not distort them." ([80.lv](https://80.lv/articles/character-design-shape-language-and-readability/))

### 8. How to bulk without breaking weights
- **Girth moves no joint**, so the weights and clips stay valid (INFERRED; the checksum proves it).
  - Sculpt on a shape key in Rest Position.
  - Mesh Filter Inflate respects masks: "Masking, auto-masking and visibility will be taken into account." ([manual](https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/tools/mesh_filter.html))
  - Grab Silhouette and Layer (Persistent) shape the profile and the muscle pads.
  - Then Apply to Basis: "Applies the deformation of the selected shape key to the Basis shape key." ([manual](https://docs.blender.org/manual/en/latest/animation/shape_keys/shape_keys_panel.html))
- **Hands and feet change length**, so the finger joints move. Scale the bones, apply the Armature modifier, run Pose as Rest and re-add the modifier. Do this before any shape key exists.

### 9. Body style toward the look target
- **Avowed.** The opened pages cover colour and contrast only. Lead character artist Dimitri Berman: "the characters were so small it wouldn't read anyway" ([Inverse](https://inverse.com/gaming/avowed-party-members-designer-interview)). There is **no opened Avowed body-proportion rule.**
- **Blue Protocol** (original game, CEDEC and 4Gamer):
  - Anime is built on simplification: アニメというのは世界を簡素，あるいは簡略化することで成り立っている ([4Gamer](https://www.4gamer.net/games/467/G046741/20190903096/)).
  - There is one ideal body.
  - The muscled male L type is a separate model: 筋肉を強調させるべく ([4Gamer](https://www.4gamer.net/games/467/G046741/20210825032/)).
  - One skeleton is shared by every avatar.
  - Star Resonance's own pipeline is unverified.
- **Readability.** Overwatch's top need was "making sure the characters were immediately identifiable in the middle of battle" ([Cook and Becker](https://www.cookandbecker.com/en/article/378/designing-overwatch.html)). This is a stand-in source, not our target.
- **Anime heads are not small.** "Generally the legs are the length of half of the entire body (including the head)" ([Anime Outline](https://www.animeoutline.com/how-to-draw-an-anime-boy-full-body-step-by-step/)). The same tutorial says anime heads are relatively bigger. Shrinking the head for "anime" is not supported. Note this in OPEN-QUESTIONS.
- **Godot.** Toon diffuse "Provides a hard cut for lighting, with smoothing affected by roughness." ([Godot](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)) Use it only as a reference render next to Burley.
- **Recommended body (INFERRED):**
  - Stylised-realist heroic male at 8 heads.
  - Big simple masses with clean planes: boxy ribcage, back wedge, shallow abdominal plane, strong clavicle shelf, clear knee and elbow landmarks.
  - No veins, striations or deep-carved abs.
  - Neutral grey PBR (albedo about 0.5, roughness about 0.6).

## Options with costs
1. **Bulk numbers.**
   - A: measure ours plus Tyler's own screenshots first. About one session. Recommended.
   - B: use the INFERRED ranges now. Cheap, but a guess.
   - C: full 1.36x. The thighs collide.
2. **Corrective tool.**
   - A: install the extension on a backup. Free, GPL, 5.2 unverified. Recommended, for the shoulder.
   - B: built-in sculpt-on-pose. Not researched.
   - C: no correctives; accept or limit the poses.
3. **Helper bones on knee and glute.**
   - A: 4 rotation-only leaf bones. Armour inherits the fix. Recommended.
   - B: correctives instead. Every armour piece needs its own copies.
   - C: weights only. Already failed.
4. **Anime share.**
   - A: body realist-stylised, anime in face and hair later. Recommended.
   - B: anime body and Toon. Fights real light.
   - C: smaller head. Unsupported.

## Plan
0. **Back up and branch.** Freeze the baseline: ROM json, checksum 7281.0, the Godot capture set.
1. **Measure the limbs and the neck sink. Tyler gate:** numbers, silhouette, his screenshots. He decides the bulk factors.
2. **Bone changes:** knee and hip pivot check; hand and foot bone scale via Pose as Rest.
   - Check: checksum and groups unchanged, feet at z = 0, grips line up.
3. **Bulk and style** on shape key `Bulk_v1`, then Apply to Basis.
   - Check: vertex count and checksum, a silhouette at 3 sizes, a Godot Burley render and a Toon reference.
4. **New baseline:** ROM, the 34 clips and the Godot captures on the bulked body.
5. **Knee helper and weight cut.**
   - Check: the deep_squat knee ratio vs step 4, plus a Godot render.
   - Fallback: 1-2 correctives.
6. **Glute helper** (rotation only).
   - Check: the deep_squat hip ratio plus a render; the fold should stretch.
   - Fallback: 1 corrective.
7. **Neck:** neckline weights and the rotation spread in the hunch clips.
   - Check: the neck-sink measure plus a render.
   - Fallback: 1 trap corrective.
8. **Shoulder:** clavicle lift in the clips, then correctives one at a time (about 4 max).
   - Check: the arm_behind_head ratio plus a render.
9. **Export and import settings:**
   - Blender: Shape Keys, Shape Key Normals, SK Animations, Reset between actions and Sampling on; Apply Modifiers off.
   - Godot: `import_rest_as_RESET` true; deterministic on.
   - Check: each clip has its `CSK_` blend shape track.
10. **Verify** in Godot on the same frames, then performance-check, council review and Tyler's approval sheet.
11. **Records:** journal, STATUS, DECISION-LOG, RESEARCH-INDEX row, OPEN-QUESTIONS note.

Stop rule: stop a joint after 2 passes with no gain, then research again. Only Godot renders count as a pass. The pass bars are ours (INFERRED). At minimum: better than the step-4 baseline at the worst frame, no other joint worse, and Tyler's eye at gameplay distance.

## Untested
- None of this has run in Blender 5.2.2 or Godot 4.7.2.
- The extension on 5.2.2.
- Driven shape keys in each exported action (source read only).
- Blend shape tracks through our BoneMap import (master source read).
- `remove_immutable_tracks` plus blending.
- Blend shape frame cost on the RTX 4060.
- The knee helper on our mesh; the mix mode is unknown.
- The glute helper (unverified source).
- The trap fix and the neck-sink measure (no source, INFERRED).
- The clavicle motion in the current clips.
- All heroic limb ranges, and the arm widths in particular.
- Our current limb widths (not measured).
- Apply to Basis keeping the checksum.
- Hand scale vs the grip clips.
- Whether the .blend has shape keys now.
- Armour copies of the correctives.
- An Avowed body rule (none found).
- The Star Resonance pipeline.
- Blocked or unread pages: Polycount wiki and threads, the Packt chapter, the CloudRig wiki, Devoted Studios ArtStation, GamesHub, Creative Bloq, Fandom.