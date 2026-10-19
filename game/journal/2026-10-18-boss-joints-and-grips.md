# Demon and dragon correction journal — October 18

## What was made

Actual Blender mesh, binding, cloth, animation and grip correction candidates under `C:/LocalStudio/Assets/original/reference_builds/2026-10-17/multiview/`. Only Horned Hollow and the cyan bone dragon remain active. The other creatures, map and campaign remain on hold.

Demon source checkpoints: `horned_hollow/production_refinement/anatomy_repair/horned_hollow_anatomy.blend` (joined hips and wrists); `concept_face_orange_horns/horned_hollow_concept_face.blend` (retained concept face, failed cropped horns); `grip_repair/horned_hollow_grip.blend` (fitted right-hand grip); `joint_repair/horned_hollow_joints.blend` (elbow repair candidate). The exported animation candidate is `production_refinement/horned_hollow.blend/.glb`. These are development checkpoints, not accepted finished assets.

## Wins

- Corrected the large side-view pelvis/torso offset. Joined the actual waist and wrist boundaries rather than covering open seams with clothing. Reviewed actual front, side, back, top and bottom model renders.
- Replaced the rejected straight hanging skirt panels with connected wrapping fabric and diagonal torn layers. The result still needs closer reference matching.
- Repaired major dragon wing-to-leg skinning contamination. Sampled deformation is substantially less stretched; this does not prove natural movement.
- Rebuilt the demon grip using anatomical finger bend axes, thumb opposition and the actual skinned surface. Found that the visible hilt radius differed from the fitted cylinder radius; corrected that mismatch. Added finger surface refinement and a grip-specific contact shape key. Kept the fitted finger rotations in every authored demon clip.
- Found numerical precision problems in the first contact solve; switched to double precision and a larger, central finite-difference step. This allowed actual knuckle articulation to change instead of leaving several values at their starting pose.
- Added a repeatable surface-contact check that samples triangle corners, midpoints and centers, and exercises animation phases and wrist rotations. Failed results remain recorded; a successful script run is not a successful contact check.
- Latest grip pass: 0 sampled penetrations across 71 animation/wrist poses. The fitting now also checks phalange segments with a pad radius; this prevented a finger segment from crossing the cylinder while its endpoints remained outside. This is a sampled Blender result, not yet an engine acceptance claim.

## Flaws

- Tyler's latest screenshots correctly identify a pinched/elbow-like kink and remaining finger/handle intersection. Initial weighting and contact passes did not resolve these fully. The newest candidates require the same close-up and multi-angle checks again.
- The full Warrior Orange mask swap was the wrong interpretation and is superseded. CURRENT requirement: retain the original demon concept skull face and add Orange-style forward horns. The cropped Orange horn mesh became flat white strips. A subsequent solid-horn study opened holes in the skull/hair and is rejected for integration. Neither horn candidate is finished.
- Demon wrist creases, hand proportions, muscle forms, clothing tears, hair and material separation remain rough. Its overhead concept uses two hands; current animation does not yet reproduce that contact.
- Dragon membranes are too pale from behind. Distinct ivory ribs, dorsal plates, head details, claws and sharper forms still need work. The source remains approximate.
- The isolated Godot review has older mesh versions, preliminary effects and animation controls. It is not current verification of these new joint/grip corrections. No new boss has replaced a live game asset. No desktop build should be described as containing these completed bosses.
- The first surface-contact run reported up to 286 samples more than 2 mm inside the hilt. A later source check reduced this to 26 but still failed. Further revisions must produce fresh evidence before any claim that clipping is fixed.
- Radial sculpting/weight changes alone made the elbow/forearm look worse and are rejected as the final arm solution. A separate arm graft uses the existing local humanoid's actual deformable arm topology, preserves the fitted native hands, joins real shoulder/wrist contours, and closes secondary reconstruction openings. Its multi-angle pose renders and export still require review. Source: `horned_hollow/production_refinement/native_arm_repair/horned_hollow_native_arms.blend`.

## Lessons

Use the physical prop dimensions in both fitting and testing. Test surface interiors as well as vertices. Keep opposing-thumb movement distinct from finger flexion. Inspect body alignment in profile, not only a front three-quarter render. Do not use arbitrary local axes for imported finger bones. Preserve current geometry/weights when rebuilding animation; reapplying old vertex-index arrays can revert or corrupt topology repairs. Linear runtime skinning must be checked directly; Blender-only volume preservation does not establish glTF/Godot behavior.

Reference matching requires actual editable geometry and multiple views. A failed close-up or failed contact test overrides an optimistic status message. Shape keys, clips and successful imports are production components, not proof of finished quality.

## Numbers

- Demon: 95-bone rig and 13 preliminary authored clips, baked at 30 fps.
- Dragon: 27-bone rig and 15 preliminary authored clips.
- Contact check: 71 sampled poses; 30,744 hand surface samples per pose in the current test mesh. Tolerance is 2 mm in source units; this is a sampled test, not a complete swept collision proof.
- Final frame rate, current engine triangle counts, final file sizes and paid usage have not been measured for this correction pass.

## Honest rating

Both bosses remain unfinished and need substantial work. Subjective full-production/reference estimate: demon 35%, dragon 45%. These are judgments, not measured accuracy percentages. No comparable previous whole-pipeline percentage exists, so a numeric change would be misleading. The right-hand grip has made visible progress; the full boss cannot be called complete or 100% accurate.

## Next

1. Resolve the two reported defects: elbow deformation and finger/handle contact. Review actual posed geometry from all sides, then validate the exported result in Godot.
2. Keep the demon's concept face, build attached volumetric forward horns without skull holes, and correct its clothing, anatomy and two-handed strike.
3. Correct the dragon's two-sided membranes, ivory skeletal details and animation; then update the isolated engine review and measure performance.

## Research used

Read the local `C:/LocalStudio/Docs/review/2026-10-16-Production-Ready-3D-Asset-Build-Guide.md`. Applied Blender Studio guidance on [finger proportions and bone rolls](https://studio.blender.org/training/blender-fundamentals-45-lts/blender_4-5_lts_rigging_skeleton/), [rigging and corrective shapes](https://studio.blender.org/tools/pipeline-overview/rigging), and [production modeling](https://studio.blender.org/tools/artist-guide/asset-creation/modeling). Hand mechanics reference: [American Society for Surgery of the Hand muscle overview](https://assh.my.site.com/handcare/safety/muscles). These support art construction; they do not make the present models anatomically verified or production approved.
