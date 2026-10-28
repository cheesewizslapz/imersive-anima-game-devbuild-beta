# Grey mannequin: 8 heads, proper weights, and what extra bones are worth (2026-10-29)

Asked by Tyler: get the weights right with research behind them, get the body anatomy right, and push the proportions from about 7.8 to 8 heads (heroic male warrior). This doc combines four research reports (weights and ROM, twist and helper bones in Godot, changing proportions on a rigged mesh, heroic anatomy). It builds on `2026-10-27-animation-rigging-gathering.md` (section 2), `2026-10-28-base-body-mannequin-sources.md` and `studio/PLAYBOOK.md` section 17, and does not repeat them.

Status: researched, **untested in our engine**. Labels: **SOURCED** = the page was opened and is quoted. **LOCAL** = checked on the PC. **INFERRED** = our own reasoning.

## Short answer
- **Order matters.** Proportions come first, then the anatomy sculpt, then the weight fixes, and extra bones only as a last step. Weight fixes made before the rescale would move with the bones (INFERRED).
- **Measure before changing anything.** The 7.79 heads in `mannequin_report.json` (head 0.231 m, LOCAL) comes from a chin guess. 1 cm of head error is about 0.3 heads at 1.80 m.
- **8 heads: pose, bake, rebind.**
  - Scale thighs and calves (and the chest, if chosen) on local Y in Pose Mode.
  - Apply the Armature modifier, then run Pose as Rest Pose, then re-add the modifier.
  - Rescale to 1.80 m. The weights carry over (INFERRED, checked by a checksum).
  - The pelvis and root location keys in the UAL clips must be scaled by the hip-height ratio in Blender (INFERRED).
- **Weights.** Run a range-of-motion (ROM) test plus the real clips, and fix the worst frame first. Blend the shoulder cap, neckline and glute fold across 2-3 bones. In the build script, run Clean, then Limit Total 4, then Normalize All. Keep Preserve Volume off. Only a pass in Godot counts.
- **No new bones yet.** Godot 4.7 can drive leaf helper or twist bones with built-in nodes, and leaf bones keep the BoneMap safe. Corrective shapes need a custom script. The shoulder stump is a volume problem, not a twist problem.
- **Anatomy targets at 8 heads, 1.80 m:**
  - chin 1.575 m, nipples 1.35 m, navel 1.125 m, crotch 0.90 m, knee about 0.45 m (INFERRED);
  - shoulders 2.25-2.33 heads, hips 1.5 heads.

## Findings (sourced)

### 1. Proportions: 8 heads is "ideal", 8.5 is "heroic"
- Wikipedia: "A heroic figure, used in the depiction of gods and superheroes, is eight-and-a-half heads tall." ([Body proportions](https://en.wikipedia.org/wiki/Body_proportions)). The same page calls 8 heads the ideal figure.
- The extra length: "Most of the additional length comes from a bigger chest and longer legs." ([Figure drawing](https://en.wikipedia.org/wiki/Figure_drawing)).
- Richer's 7.5-head figure: "The top and bottom overlap by half a unit, creating a total of 7.5." ([Proko, Richer](https://www.proko.com/human-figure-proportions-average-richer)).
  - Loomis's 8-head figure keeps that torso, so the extra half head goes into the legs (from the report's reading of Proko and Wikipedia).
- Proko also says it is "more common for figures to be 8 or more heads tall" ([Proko lesson notes](https://proko.com/course-lesson/human-proportions-idealistic-figures/notes)).
- Torso landmarks agree across the 8-head systems: chin 1 head down, nipples 2, navel 3, crotch 4 (the midpoint).
- Knee: "1/2 of the crotch's height becomes the knee." ([Clip Studio Tips](https://tips.clip-studio.com/en-us/articles/1722)). At 8 heads that is about 6 heads down (INFERRED).
- Shoulder width, where the sources disagree:
  - "Loomis makes the shoulders a bit wider at 2 1/3 heads." ([Proko, Loomis](https://proko.com/human-figure-proportions-idealistic-loomis))
  - "The sholder width is 2 head lengths or just over." ([ZBrushCentral](https://www.zbrushcentral.com/t/human-anatomy-proportions-basic-guide/255099))
- Hips: "One and a half heads equals the width of male hips." ([Life Drawing Academy](https://lifedrawing.academy/drawing-lessons/human-body-proportions)).
- No studio or game breakdown with head-unit numbers was found. The game use is INFERRED from these art sources.

**Arithmetic.** With the current head (0.231 m, LOCAL):
- 8 heads = 1.848 m before the rescale, so +4.8 cm. Rescaled to 1.80 m, the head becomes 0.225 m.
- 8.5 heads = 1.964 m, so +16.4 cm. Rescaled, the head becomes 0.212 m.

### 2. Changing proportions without breaking the weights
- Pose as Rest Pose resets the mesh: "Meshes and other geometry deformed by the armature are also reset" to their undeformed state ([Blender manual, Apply](https://docs.blender.org/manual/en/latest/animation/armatures/posing/editing/apply.html)). So the Armature modifier must be applied first.
- The working sequence: "apply the armature modifier, apply as rest pose, and then recreate the armature modifier" ([Blender Artists](https://blenderartists.org/t/move-armature-rig-into-pose-position/1248815)).
- Stack order: "Applying a modifier that is not first in the stack will ignore the stack order." ([Modifiers intro](https://docs.blender.org/manual/en/latest/modeling/modifiers/introduction.html)).
- Children inherit scale by default. The fix while shaping: "None: Ignores all scaling and shear of the parent." ([Bone Relations](https://docs.blender.org/manual/en/latest/animation/armatures/bones/properties/relations.html)).
- Shape keys block applying the modifier. A forum answer says to delete them and rebuild them afterwards ([Blender Artists](https://blenderartists.org/t/help-applying-scaled-bones-to-rest-pose-without-applying-armature-modifier/1502092)). We have not checked whether our meshes have any.
- Rotation keys stay valid if we scale on Y only and change no rest rotations (INFERRED). Pelvis and root location keys are absolute and do not grow with the legs (INFERRED).
- Godot's position normalisation is `motion_scale = abs(global rest of Hips .y)` ([Godot source, master](https://raw.githubusercontent.com/godotengine/godot/master/editor/import/3d/post_import_plugin_skeleton_rest_fixer.cpp)). The track is then multiplied back on playback: "Multiplies the 3D position track animation." ([Skeleton3D](https://docs.godotengine.org/en/stable/classes/class_skeleton3d.html)).
  - Our clips sit in the same GLB as the mesh, so the two factors cancel and Godot does not correct for longer legs (INFERRED). The fix goes in Blender.

### 3. Weights: how studios verify and fix them
- **The ROM test is the standard check.**
  - Unity's avatar sliders exist so the character deforms "free from visual artifacts or self-overlaps" ([Unity manual](https://docs.unity.com/en-us/engine/current/manual/animation-section/animation-mecanim/avatar-creationand-setup/muscle-definitions)).
  - Roblox warns that at full arm range "a candy-wrapping effect may occur between the shoulder and torso." ([Roblox](https://create.roblox.com/docs/art/modeling/skin-a-humanoid-model)).
  - Roblox also wants the neckline to share influence between the Head and Upper Torso bones, and gives the subtle shoulder area only partial influence.
- **Linear skinning loses volume.** "Standard linear blend skinning (LBS) tends to lose volume at bent joints." ([Mocap Online](https://mocaponline.com/blogs/mocap-news/weight-painting-skinning-guide), a vendor blog and a weaker source).
  - Blender: without Preserve Volume, "rotations at joints tend to scale down the neighboring geometry" ([Armature modifier](https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/armature.html)).
  - The only dual-quaternion option for Godot we found is a community demo doing it "with the help of a spatial shader" ([Asset Library](https://godotengine.org/asset-library/asset/2062)). So Godot core is linear (INFERRED), and Preserve Volume stays OFF.
- **The armpit fix:** "Drag the gradient tool near the armpit to remove all the excessive weight" ([Cyberpunk modding wiki](https://wiki.redmodding.org/cyberpunk-2077-modding/for-mod-creators-theory/3d-modelling/meshes-and-armatures-rigging/weight-painting-for-gonks), community).
  - The same wiki: after manual fixes, always limit and normalise.
- **Topology:** "a pole should have no more that 5 edges." ([Blender Artists](https://blenderartists.org/t/bad-neck-shoulder-chest-arm-deformation-when-rotating-arm-shoulder/688975)).
- **Blender 5.2 tools** ([Weight Paint Editing](https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/editing.html), [Tools](https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/tools.html)):
  - Limit Total: "Reduce the number of weight groups per vertex to the specified Limit."
  - Clean, with Keep Single.
  - Normalize All, with Lock Active.
  - Levels, Smooth and Mirror.
  - Gradient: it "starts at the current selected weight value, blending out to nothing."
- **Data Transfer:** you must click Generate Data Layers ("make sure to click this button", [Data Transfer](https://docs.blender.org/manual/en/latest/modeling/modifiers/modify/data_transfer.html)).
- **4 influences is the norm.**
  - Unreal: "bone influences are clamped at 4 and 8 influences" ([Epic](https://dev.epicgames.com/documentation/en-us/unreal-engine/skeletal-mesh-rendering-paths-in-unreal-engine)).
  - Godot's All Influences "may not be compatible with all renderers" ([Godot import](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html)).
- LOCAL: `build_mannequin_base.py` does not run Clean, Limit Total or Normalize, and does not set Preserve Volume.

### 4. Twist bones, helper bones and correctives in Godot 4.7
- **Godot 4.7 lists these SkeletonModifier3D children:** BoneConstraint3D (with Aim, CopyTransform and ConvertTransform), BoneTwistDisperser3D, IKModifier3D and others ([4.7 class ref](https://docs.godotengine.org/en/stable/classes/class_skeletonmodifier3d.html)).
  - The constraint nodes arrived in 4.5 ([4.5 notes](https://godotengine.org/releases/4.5/)).
  - BoneTwistDisperser3D arrived in 4.6. It "propagates and disperses the child bone's twist to the parent bones." ([class ref](https://docs.godotengine.org/en/latest/classes/class_bonetwistdisperser3d.html)).
- **Modifiers run after the clip:** "a modification always performs after playback process of the AnimationMixer." ([SkeletonModifier3D](https://docs.godotengine.org/en/latest/classes/class_skeletonmodifier3d.html)).
- **UE does the same.** A forum post says Manny's procedural rig "distribute the all limbs rotation to their twist bones" after the clip ([UE forum](https://forums.unrealengine.com/t/manny-twist-bones-how/1906562)). UE also has a node to "apply corrective morphtarget for twist" ([UE API](https://dev.epicgames.com/documentation/unreal-engine/API/Runtime/AnimGraphRuntime/FAnimNode_TwistCorrectiveNode)). Godot has no such node; we found none in the 4.7 class list.
- **Unity's default twist share** is 0.5: "The default value of 0.5 evenly distributes the twist" ([Unity](https://docs.unity.com/en-us/engine/current/script-reference/unityengine/humandescription/upperarmtwist)).
- **The BoneMap has no twist slots:** "A humanoid skeleton profile contains 56 bones divided into 4 groups" ([SkeletonProfileHumanoid](https://docs.godotengine.org/en/stable/classes/class_skeletonprofilehumanoid.html)).
  - A wrong parent-child mapping "does not block the import process, but it warns that animations may not be shared correctly" ([Retargeting](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html)).
  - So add only LEAF bones, which leave every mapped parent as it is (INFERRED).
- **Corrective shapes and retargeted clips.** Baked corrective tracks need the mesh to be "a direct child of the bones' armature" ([glTF manual](https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html)), and they exist only in actions exported from Blender. Retargeted UAL clips will not carry them, so they would need a runtime script.
- **Volume versus twist.** Twist bones fix the candy wrapper, not volume. The shoulder stump, neck sink and glute pinch need weights first, then helper bones or correctives (INFERRED from general rigging practice).
- **Helper bones are workable in real time:** dynamic deformation is "entirely possible on real-time game rigs" ([Game Anim](https://www.gameanim.com/2016/05/17/efficient-dynamic-skinning-low-rank-helper-bone-controllers/)).
- **Helper bone vs corrective for us (INFERRED).** A helper bone also deforms armour skinned to it. A corrective shape would have to be remade on every armour mesh.

### 5. Anatomy (strength surface)
All of these come from Proko pages:
- **Traps.** "On a muscular person, the traps will bulge out at the acromion." ([Proko](https://www.proko.com/course-lesson/how-to-draw-upper-back-muscles-form/notes)). The slope from the skull is soft, never a right angle. This is the volume that the hunched neck must keep.
- **Deltoid.** It inserts about halfway down the upper arm, slightly to the front, and the front head is teardrop-shaped ([Proko](https://proko.com/course-lesson/how-to-draw-deltoids-anatomy-for-artists/notes); paraphrase of a fetched summary, not a verbatim quote).
- **Lats.** "Its form is thickest on the sides, especially at the top near the armpit." ([Proko](https://www.proko.com/how-to-draw-lower-back-muscles-form/)).
- **Obliques.** "you will almost always see a bulge at the flanks." ([Proko](https://www.proko.com/course-lesson/how-to-draw-obliques-form/)). Smooth and convex, with no stripes.
- **Glutes.** The gluteal fold "disappears when the leg flexes forward." ([Proko](https://www.proko.com/course-lesson/how-to-draw-butts)). So the deep thigh lift should stretch the fold, not crease it. The gluteus maximus is a 45-degree rhomboid wrapping the trochanter.
- **Not covered:** no opened page covers the anatomy of the arm behind the head.

## Options

| Choice | Option | Cost | Trade-offs |
|---|---|---|---|
| Head count | A: 8 heads (recommended) | Low: +4.8 cm before the rescale, small clip fix | The sourced "ideal"; easiest on clips and weights |
| | B: 8.5 heads | Medium: +16 cm, bigger clip fix | The sourced "heroic"; more foot-slide risk; further from the orange warrior |
| Where the length goes | A: legs only (default if the torso fits) | Low | Matches Loomis keeping Richer's torso |
| | B: 2/3 legs, 1/3 chest | Low | Matches Wikipedia's "bigger chest"; the split is our guess |
| | C: shrink only the head | Low | Lysippos route; the head may read as too small |
| Shoulder width | 2 / 2.25 / 2.33 heads | Low to medium | Moving the clavicles changes shoulder deformation; a sculpt-only widening is safer |
| Extra bones | A: weights only, then limit the pose | Lowest | No skeleton change; the axe wind-up may need softening |
| | B: leaf helper/twist bones driven by Godot modifiers (recommended if weights fail) | Medium | Built-in nodes; BoneMap-safe; the warrior needs the same bones; untested |
| | C: corrective shapes driven by a custom script | Medium-high | No skeleton change; per-frame CPU; every armour mesh needs shapes; not in UAL clips |

## Plan
1. **Back up and branch.** Back up the script, the GLB and the .blend; work on `agent/mannequin-8heads`.
   - Check: the backups exist.
2. **Measure the landmarks properly.** Use the midline jaw vertex for the chin. Log nipples, navel, crotch, knee, shoulder width and hip width in head units.
   - Check: the table in `mannequin_report.json` against the targets.
3. **Tyler picks** the head count, the length split and the shoulder width.
   - Check: the answers are in `DECISION-LOG.md`, and the 8 vs 8.5 wording is in `OPEN-QUESTIONS.md`.
4. **Pre-checks in the script.** Stop if there are shape keys. Record the group count, the weight checksum, the max weights and the source pelvis rest Z. Keep a hidden WEIGHT_REF copy. Set Preserve Volume OFF.
5. **Pose-bake the proportions.** Clear the action. Set Inherit Scale to None on the children. Scale on local Y, mirrored. Raise the pelvis. Copy and apply the Armature modifier, run Pose as Rest Pose, restore the settings, and rescale to 1.80 m.
   - Check: 1.800 m (within 5 mm), 8.0 heads (within 0.05), checksum and group count unchanged, at most 4 weights, feet at z = 0, L/R symmetric.
6. **Fix the clips.** Multiply the pelvis and root location curves by (final pelvis rest Z / source pelvis rest Z).
   - Check: in crouch, roll and heavy combo, feet within 1 cm of the floor; no slide in the walk and jog side render.
7. **Sculpt the anatomy on the existing topology** (traps, deltoids, lats, obliques, glutes; X symmetry).
   - Check: vertex count and checksum unchanged; a rest sheet with head-unit lines, each landmark marked pass or fail.
8. **Build the ROM action** and append the real clips (crouch, roll, sword heavy combo, chop wind-up).
   - Check: the ROM sheet with frame numbers and labels that are not cut off.
9. **Baseline review.** Log the worst frame and the defect type for each move.
   - Check: the defect list, with all four known weak spots tied to frame numbers.
10. **Paint the fixes:** shoulder, then neck, then hip, with Auto Normalize on.
    - Check: the same frames re-rendered after each pass. Stop after 2 passes that do not fix a frame.
11. **Scripted cleanup:** Clean 0.01 with Keep Single, then Limit Total 4, then Normalize All.
    - Check: an assert that every vertex has 1-4 groups and its weights add up to 1.0.
12. **Export and import.** Export with Deformation Bones Only and 4 influences. Import with 4 Influences (Compatible) and the same BoneMap.
    - Check: no magenta or red in the BoneMap; the runner fails on WARNING/ERROR lines and shows 0.
13. **Verify in Godot.** Use the same frames and views as Blender.
    - Check: the side-by-side matches; motion_scale equals the new Hips rest height.
14. **Escalate only on a logged failure:** first an edge loop, then a leaf helper bone (Tyler approves), then a corrective, and last a pose limit.
    - Check: the Godot frame with each modifier on and off, plus the frame time.
15. **Council review, then journal, STATUS, DECISION-LOG and RESEARCH-INDEX.**

## Untested
- None of this has run in Blender 5.2.2 or Godot 4.7.2.
- That the weights survive applying the Armature modifier (INFERRED; the checksum tests it).
- That Inherit Scale = None plus a Y scale plus Pose as Rest gives clean bones.
- Whether our meshes have shape keys.
- The clip ratio fix, and whether root motion uses motion_scale (source read on master only).
- That Godot core skinning is linear (INFERRED).
- Clean, Limit Total and Normalize All on this mesh; the 4-influence export and import.
- Whether weights alone can fix the shoulder behind the head, the neck sink and the glute pinch.
- The leaf bone import behaviour, the modifier axis and range values, and the modifier order.
- The cost of a corrective script and its effect on armour.
- The knee at 6 heads, the leg/chest split, and the 1 cm foot bar (our own numbers).
- The Polycount shoulder, trap and glute advice (blocked pages; search summaries only; not used as sourced).
- The anatomy of the arm-behind-head pose (no source).
- Whether the rest pose is a T-pose or an A-pose (this affects Fix Silhouette).
