# Reference creatures, characters and bosses — October 17

## What was made

### Updated user scope

Newest instruction overrides the opening-adventure dispatch: finish the dragon and demon before story implementation. Stopped opening work and parked the unintegrated campaign-store prototype outside the game. No campaign profile was created or activated. Boss work remains the active priority.

Tyler positively reviewed the actual dragon mesh and requested that work focus on the dragon and demon only. The other eight designs remain queued. He expects actual constructed model previews and may be approaching a first test build; this does not mark either asset finished. Prepared and inspected the demon's front, side and back views and submitted the first local reconstruction. Sword construction must use the action poses because it is absent from the neutral turnaround.

Tyler supplied thirteen sheets for ten distinct designs and six Horned Hollow ability/VFX sequences, then authorized construction with “Go.” He also requested progress updates. Exact reference fidelity is the target; unseen surfaces and conflicting poses must not be presented as verified matches.

Sources and manifest: `C:/LocalStudio/Assets/original/reference_builds/2026-10-17/references/` and `reference_manifest.json` in the parent directory. Construction status is in that parent's `BUILD_STATUS.md`.

Built a procedural cyan-dragon study with Blender sources, exported geometry and neutral renders. Rejected its visual fidelity: simplified anatomy, head, wings and surface detail do not match the supplied sheet closely enough.

Tested the existing local Hunyuan multi-view 3D workflow. First raw mesh had a large rectangular slab through the subject. Reviewed front/profile/three-quarter renders and retained this failed result under `multiview/cyan_bone_dragon/rejected_v01/`.

Corrected the unequal panel crop boundaries, which had clipped the side-view head and wing silhouette. Created non-destructive conditioning copies with a uniform white background using connected-region segmentation. Visually inspected all four corrected views. Originals remain unchanged. Second reconstruction completed and was reviewed from front and profile: the large slab is gone, and the overall dragon form is closer. Remaining defects include porous/noisy wing membranes, simplified anatomy and details, and a small reconstructed ground-shadow sheet. A separate reversible cleanup study is testing pore closure, ground-sheet trimming, smoothing and reduced mesh density.

## Wins

All references preserved with hashes. Local GPU reconstruction works with the installed checkpoint. A visible defect was caught before batch production or gameplay installation.

### Subsequent cleanup review

Voxel-remesh cleanup lost the dragon body and was rejected. Normal correction plus aggressive reduction of the initial surface-net output also produced unacceptable artifacts. Compared the native basic converter using the cached volume instead, merged coincident vertices, corrected normals, smoothed and reduced the mesh. Inspected front and profile renders: the body is preserved and the wing surfaces are improved, though small pores, approximate anatomy and the contact-shadow sheet remain. This current untextured, unrigged comparison lives at `C:/LocalStudio/Assets/original/reference_builds/2026-10-17/multiview/cyan_bone_dragon/basic_conversion_study/`. It is not an accepted finished asset.

### Dragon repair and demon construction

The basic converter's merged mesh supports a separate voxel/smoothing repair without losing the body. Reviewed the actual dragon wing-repair render: small membrane pores are closed. Preserve the earlier mesh and repair as separate sources. Created reference-color placement studies on the actual dragon and demon meshes. These are vertex-color projections with visible seams and sampled lighting, not finished UV textures or final materials.

Demon geometry is now constructed and rendered. Enlarged its skull region and added modeled dark eye/nasal inserts. Tyler clarified that the horns must match Warrior Orange's forward-pointing style and provide the horn beam outlet. This new instruction overrides the concept's sideways horn silhouette. Replaced the sideways horns with a pair rising from the skull and sweeping forward. Added named center/left/right beam attachment markers. Checked the profile and closeup render, then refined the old horn-root removal and new horn attachment. No beam VFX is implemented yet.

Latest demon source: `C:/LocalStudio/Assets/original/reference_builds/2026-10-17/multiview/horned_hollow/forward_horns_study/`. Latest repaired dragon source: `C:/LocalStudio/Assets/original/reference_builds/2026-10-17/multiview/cyan_bone_dragon/wing_repair_study/`. Neither is rigged or ready for gameplay replacement. Remaining work includes anatomy/detail, hair/cloth/hand cleanup, final materials, deformation, animation and engine validation. Only these two models are active; eight remain queued.

## Flaws

### Latest review findings

Tyler identified the skirt/clothing as the problem in the raised-sword rig preview. The stacked procedural panels read as a stiff apron instead of the supplied torn, flowing cloth. That clothing revision is rejected. Rebuild with connected fabric, gravity-settled folds, irregular tears and a broken hem, while preserving the mask and forward horns. Lesson: closing reconstruction holes is not sufficient if the replacement loses the reference's material behavior and silhouette. General praise of an earlier model is not approval of a later replacement.

Demon rig study now contains 95 bones and 12 preliminary clips, with the sword bound to the hand and horn beam markers following the head. Dragon rig study contains 27 bones and 13 preliminary clips. Weight normalization reports zero unweighted vertices for both, but natural deformation, contact, timing and visual reference fidelity are not established by that metric. No live game replacement or story implementation is authorized.

The demon's flat color-classification attempt misplaced the sash and leaked ivory into hair/cloth; rejected that material candidate. The weighted-color surface version retains the reference placement. A tailored-cloth candidate replaces porous reconstruction with real layered panels and complete legs; review caught excessive flare, an overly long hem and a hand-preservation boundary fault, all corrected in the next construction pass. Preserve prior versions for comparison.

The dragon gained modeled eyes/pupils and teeth. Closeup review caught oversized eyes and tooth roots floating in the mouth or landing on the upper muzzle; reduced the eyes and restricted tooth placements to actual inward-facing jaw surfaces. Remaining tooth coverage and face/scale/claw detailing are not finished.

Isolated Godot import integrity passed for the pre-tailored-cloth demon surface export and the dragon detail export. Both remain unrigged; this is not an executed boss encounter or a finished character claim. Current editable source folders are `multiview/cyan_bone_dragon/detail_refinement_v03`, `multiview/horned_hollow/surface_refinement_v02`, and the new demon `tailored_cloth_study` candidate. No live boss replacement or story/map change occurred.

No production-ready reference replica exists yet. Generated geometry is untextured and unrigged. Automated reconstruction cannot establish exact fidelity, clean topology or animation quality. Neutral page backgrounds and unequal reference panel widths are material failure points.

## Lessons

Inspect every conditioning view before reconstruction; use the actual panel boundaries rather than equal thirds. Avoid rectangular padding of a different background value. Check geometry from multiple angles before materials hide silhouette defects. High triangle counts do not prove quality.

## Numbers

13 sheets; 10 distinct models; 6 requested Horned Hollow VFX sequences. First generated cyan mesh: 286,817 vertices and 846,242 triangles, rejected. Second generated cyan mesh: 172,884 vertices and 442,704 triangles; untextured, unrigged, not accepted. Installed checkpoint SHA256: d36f5881bcdc56726b73e517cd444c13c60732431622da7268145355c8d38e9c.

## Honest completion

0 of 10 finished replicas; 0 of 6 finished VFX sequences. Intake is complete. Construction and pipeline validation are in progress. Live player, creature, boss and map assets have not been replaced by these studies.

## Next three

1. Review corrected cyan reconstruction for silhouette, anatomy and remaining artifacts.
2. Establish faithful geometry and material/rig treatment before scaling to the other designs.
3. Test poses and motion in Godot; construct and verify each Hollow ability's charge, release and fade.
