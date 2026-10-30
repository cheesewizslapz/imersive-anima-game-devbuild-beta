# Gathering visuals: chop arm, harvest marker, stump, review captures (2026-10-29)

Asked by Tyler after playing the new gathering: three visual problems (arm/shoulder bend in the chop, the bronze band on harvestable trees, the plain stump) plus captures blocked by foliage. Research only; nothing built or run. Builds on `2026-10-27-animation-rigging-gathering.md`, `2026-10-29-mannequin-weights-reshape-anatomy.md`, `2026-10-28-mannequin-bends-mass-style.md`, `2026-10-27-gathering-interaction-and-object-info.md` and `2026-10-28-two-handed-chop-routes.md`, and does not repeat them. Labels: SOURCED = quoted from a page I opened; INFERRED = my reasoning; CODE = read in `immersive-anima-v5/scripts`.

## Ranked recommendations
1. **Remove the bronze band.** Show harvestable trees with the hover ring plus a Godot stencil outline on hover, a minimap icon and the card. (Cheap, low risk.)
2. **Make the stump from the tree itself.** In Blender, bisect each `thaelun_young_0N` trunk at stump height, fill the cut, give the cap an end-grain material, and export `thaelun_young_0N_stump.glb`. Godot then applies the same `native_bark` shader by the "Bark" name rule it already uses. (Cheap; one Blender script for all variants.)
3. **Measure the arm before changing weights.** Log upper-arm elevation from the torso, clavicle lift and forearm roll for every frame of a chop. Then build a ROM frame at the worst pose and fix the weights there. (Medium.)
4. **Fix the pose before the mesh.** Raise the clavicle share on the wind-up (the shoulder blade does a lot of real overhead motion), keep the hands at or just over the right shoulder (USDA technique), and cap forearm roll. (Cheap code tuning, but only after step 3 has the numbers.)
5. **Make review captures check what is in front.** Put the foliage on its own render layer, run a ray test from the camera to the subject, and switch the layer off in the camera's cull mask only for close-ups, saying so on the image. (Cheap.)
6. **Correctives or a helper bone only if a logged failure is left after 3 and 4.** Godot has no dual-quaternion skinning, so volume fixes have to come from weights, helper bones or shape keys. (Medium to high.)

## 1. Arm and shoulder in the overhead chop
**Why it happens.**
- Blender's own manual describes linear-blend loss: "Without it, rotations at joints tend to scale down the neighboring geometry, up to nearly zero at 180 degrees from rest position." With Preserve Volume (dual quaternion) there is instead "a 'gap', a discontinuity when reaching 180 degrees" ([Blender manual, Armature modifier](https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/armature.html)). SOURCED.
- Kavan's dual-quaternion page says linear blending "sometimes produces non-natural results". It says DQS "eliminates skin collapsing artifacts" but has "flipping artifacts (skin always goes the shorter way round)" ([Kavan, Skinning with Dual Quaternions](https://users.cs.utah.edu/~ladislav/dq/index.html)). SOURCED.
- So the collapse grows with the angle from the rest pose. A mesh weighted in an A-pose loses more volume at full overhead than one weighted in a T-pose. INFERRED. We have not recorded which rest pose Superhero_Male uses; check it first.

**What Godot 4.7 supports.**
- Godot core is linear blend only. Proposal #9235, "Implement Dual Quaternion Skinning AKA 'Preserve Volume' option compatibility with Blender", is still **open**. A maintainer wrote there: "I am not opposed to including this feature in core", and a Nov 2025 comment asking whether anyone is working on it had no reply ([godot-proposals #9235](https://github.com/godotengine/godot-proposals/issues/9235)). SOURCED. The only working option is a community spatial-shader demo ([Asset Library 2062](https://godotengine.org/asset-library/asset/2062), already cited in our 10-29 doc).
- Keep Preserve Volume OFF in Blender, so Blender shows what Godot will show. SOURCED in our earlier docs, confirmed here.
- **Shape keys driven by bone angle:** Godot has no built-in driver. `MeshInstance3D.set_blend_shape_value` "Sets the value of the blend shape" and `find_blend_shape_by_name` returns its index ([MeshInstance3D](https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html)), both SOURCED. So a small script (or a SkeletonModifier3D) has to read the bone angle each frame and set the weight (INFERRED, untested). An itch tool that bakes angle-to-shape drivers says its Godot export is "work in progress". That is from a search summary only, so treat it as unverified.
- Helper and twist bones driven by built-in modifiers (BoneConstraint3D, BoneTwistDisperser3D) are already covered in the 10-29 doc.

**Pose vs weights. Our code is a likely contributor (CODE + INFERRED).**
- `gathering_contact_modifier.gd` solves only the right arm, on top of the Idle base. Its notes say the weight mode cut the wind-up upper arm from "72/110" to "65/81 deg from the torso axis", and the clavicle lift is only 10-14 degrees (`gathering_body_modifier.gd`). So the arm is **not** pushed past about 120 degrees by design. The crush is more likely to come from three things:
  - (a) Too little shoulder-blade and clavicle share, so all the bend lands on the one UpperArm joint.
  - (b) Forearm roll up to `FOREARM_ROLL_MAX_DEG=90` with no twist bone, which gives candy-wrapping.
  - (c) `_aim` uses a shortest-arc swing from the Idle pose (`Quaternion(current,wanted)`), so the upper-arm roll is whatever Idle had and is never chosen on purpose.
- The left arm is not solved here at all, and that is where the 10-28 range-of-motion sheet already logged a "left-shoulder collapse". INFERRED: the problem lump may be on the off-hand side.
- Anatomy: Wikipedia says abduction is led by the deltoid and supraspinatus for the first 90 degrees, and "From 90-180 degrees it is the trapezius and the serratus anterior". It gives 120 degrees as the unassisted flexion range ([Shoulder joint](https://en.wikipedia.org/wiki/Shoulder_joint)). SOURCED. So past about 90-120 degrees the clavicle and shoulder blade must carry the motion. Our 10-14 degree clavicle lift is likely too small for an overhead wind-up (INFERRED).
- Real technique: the USDA Forest Service ax manual says "Raise the ax over your right shoulder". It says to cut "on an angle about 45° to 50°", with "your right hand sliding down the handle toward your left hand", and "Your left hand never leaves the end of the handle" ([USDA, An Ax to Grind p.4](https://www.fs.usda.gov/t-d/pubs/htmlpubs/htm99232823/page04.htm)). SOURCED. So a felling chop is a diagonal stroke from over the shoulder, not a full overhead split. Our diagonal plane (45,30) matches. The wind-up does not need the hands high above the head. The sliding top hand is a detail we do not model yet.

**Procedure for us.**
1. Add a probe that logs, per frame, both upper arms' elevation from the torso axis, the clavicle angles and the forearm roll, plus a screenshot at the worst frame. Untested; it has to run in Godot.
2. Read the Superhero_Male rest pose (T or A) in Blender.
3. Put the logged worst pose into the Blender ROM action. Paint the deltoid and armpit across UpperArm, Shoulder (clavicle) and Chest (2-3 bones, as in our 10-29 doc). Run Limit Total 4, then Normalize. Check in Godot.
4. In code: raise the clavicle share on the wind-up (target about 20-30 degrees at the top). This number is INFERRED from the 90-180 degree shoulder-blade phase, so measure it, do not adopt it blind. Cap forearm roll near 60 degrees until there is a twist bone. Set the upper-arm roll on purpose rather than inheriting it from Idle.
5. Only if a logged frame still fails: add one leaf deltoid helper bone (Tyler approves), then a corrective shape set by script. Both untested in our engine.

## 2. Marking harvestable trees
**What other games do.**
- WoW's Find Herbs "shows nearby herbs as gold herbs on the minimap" ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Find_Herbs)). SOURCED.
- FFXIV: "Gathering locations are only visible with Triangulate or Prospect active" ([FFXIV wiki](https://ffxiv.consolegameswiki.com/wiki/Gathering)). SOURCED.
- New World: "Logging also allows the player to track certain types of trees" ([Fextralife](https://newworld.wiki.fextralife.com/Logging)). SOURCED.
- The OSRS stump page names no in-world marker ([OSRS wiki](https://oldschool.runescape.wiki/w/Tree_stump)). SOURCED.
- Our 10-27 doc already covers GW2's hold-to-highlight, Valheim's highlight on hit and the WoW tooltip colours.
- None of these games puts a prop on the tree. They use the tree itself, the cursor or tooltip, and the minimap (INFERRED from the above).

**Godot tool.** BaseMaterial3D has `stencil_mode`, with `stencil_outline_thickness` (default 0.01) and `stencil_color`, all marked experimental ([BaseMaterial3D](https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html)). SOURCED. A search summary of the 4.5 docs says Outline mode fills Next Pass and needs connected, shared-vertex faces (unverified). The fallback is a next-pass material with `grow`, which "can be used to create mesh-based outlines", with front faces culled. Its note: "visible gaps may occur in sharp corners" (same page, SOURCED). Leaf cards may outline badly, so outline only the trunk mesh (INFERRED).

**Recommend.**
- Delete the band (`node.marker` in `starter_resources.gd` lines 90 and 96). Keep the hover ring and add a trunk-only outline on hover.
- Add a tree icon on the minimap.
- Put the soft hint outline on the nearest tree under the hints switch, as the 10-27 doc already plans.
- Optional later: a visible feature on the young trees only (for example a pale cut-mark scar), if Tyler wants to read them at a distance.

## 3. Depleted stump that matches the tree
**What other games do.**
- OSRS: a stump forms when a tree is "chopped down", and "A stump will respawn into a tree after a short amount of time (35.4 - 58.8 seconds)" ([OSRS wiki](https://oldschool.runescape.wiki/w/Tree_stump)). SOURCED.
- New World counts "tree stumps" as their own wood node ([Fextralife](https://newworld.wiki.fextralife.com/Logging)). SOURCED.
- Valheim's felled log is in the 10-27 doc. The Valheim wiki pages were blocked (HTTP 402) this time.

**Blender tool.** "The Bisect tool cuts the selected geometry in two using an infinitely large plane". Fill will "Create new faces along the cutting plane to cover up any holes left by Clear Inner/Outer", and the new faces copy nearby materials and UVs ([Blender manual, Bisect](https://docs.blender.org/manual/en/latest/modeling/meshes/editing/mesh/bisect.html)). SOURCED.

**Procedure (INFERRED; untested).**
1. Back up the GLBs. For each `thaelun_young_0N` in Blender, duplicate the trunk mesh only.
2. In Edit mode, select all and Bisect at Z = 0.28 m (the current stump height) with Clear Outer and Fill.
3. Give the filled cap a second material slot named so it does not contain "Bark" (for example `StumpCap`), with an end-grain ring texture or a lighter wood tone. Keep the side material named with "Bark".
4. Export `assets/adapted/thaelun_young_0N_stump.glb`.
5. In `starter_resources.gd`, load that GLB in place of the CylinderMesh. The existing "Bark" name loop then applies `native_bark` with the same textures.
6. Check with one close-up in the game, next to a live tree.

Later options:
- A felled-log prop that fades out after a few seconds.
- A regrowth sapling stage before the full tree returns. Our renewal is about 5 minutes, so one sapling stage is enough. Scaling the tree up from the stump would look wrong on a leaning trunk (INFERRED).

## 4. Review captures not blocked by foliage
- Godot: `Camera3D.cull_mask` is "The culling mask that describes which VisualInstance3D.layers are rendered by this camera", and `set_cull_mask_value()` is the recommended way to change it ([Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html)). SOURCED.
- `intersect_ray` returns an empty dictionary if nothing is hit. `cast_motion` "Checks how far a Shape3D can move without colliding" ([PhysicsDirectSpaceState3D](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html)). SOURCED.
- Leaves have no collision, so the physics ray will not see them (INFERRED from our tree setup: only a trunk cylinder has a body).

**Procedure (INFERRED; untested).**
1. Put leaf and canopy meshes on render layer 2 at import or load time.
2. The capture camera aims at a named target (the hand or the trunk work face). Before the shot, run an `intersect_ray` and a small-sphere `cast_motion` from the camera to the target, and log any trunk or rock in the way. Then check that the target's screen position is inside the frame.
3. For leaves, which the physics ray cannot see, sample a few points on the subject. Check each against a mesh triangle test on the canopy AABBs, or simply move the camera onto the open side of the tree, away from the canopy centre.
4. Close-ups may turn layer 2 off with `set_cull_mask_value(2,false)`. Stamp "foliage hidden" on the image. Always pair it with one normal shot, so we never judge a scene the player cannot see (LESSONS: keep the failure evidence).

## Gaps
- Superhero_Male rest pose is unknown.
- No per-frame arm angles exist for the left arm.
- Stencil outline on our trees is untested, and its experimental status could change.
- Valheim and Albion pages were blocked (402/403).
- The physio-pedia scapulohumeral page was blocked (403), so no sourced 2:1 ratio.
- Polycount and studio shoulder talks were not opened.

## Pages opened
- https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/armature.html
- https://users.cs.utah.edu/~ladislav/dq/index.html
- https://github.com/godotengine/godot-proposals/issues/9235
- https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html
- https://docs.godotengine.org/en/stable/classes/class_skin.html (no description; nothing on skinning method)
- https://en.wikipedia.org/wiki/Shoulder_joint
- https://www.fs.usda.gov/t-d/pubs/htmlpubs/htm99232823/page04.htm
- https://warcraft.wiki.gg/wiki/Find_Herbs
- https://ffxiv.consolegameswiki.com/wiki/Gathering
- https://newworld.wiki.fextralife.com/Logging
- https://oldschool.runescape.wiki/w/Tree_stump
- https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html
- https://docs.blender.org/manual/en/latest/modeling/meshes/editing/mesh/bisect.html
- https://docs.godotengine.org/en/stable/classes/class_camera3d.html
- https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html
- Blocked: physio-pedia (403), Wikipedia Scapulohumeral_rhythm (404), valheim.fandom.com Stump and Trees (402), wiki.albiononline.com (403).
