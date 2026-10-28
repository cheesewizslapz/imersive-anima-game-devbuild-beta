# Rigging, weight painting and good chop and mine swings: Blender 5.2 to Godot 4.7 (2026-10-27)

Asked by Tyler. The pilot's gathering "animation" is code-solved IK arms on a reference body (`anima-visual-pilot` checkpoints 28-32: shoulder, elbow and wrist fixed one by one in code). Tyler calls it horrible. This report covers how studios and good indies actually do it.

Status: researched, **untested in our engine**. Every procedure here is untested until it passes in Godot 4.7.

Builds on (does not repeat):
- `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` sections 5-6 (one shared humanoid skeleton, BoneMap, 4 weights, twist bones, stepped blocking, 30 fps, in-place clips, upper/lower body split).
- `docs/research/2026-10-19-mmorpg-gathering-animation-methods.md` (the IK ladder rungs 1-5, Marker3D stand points, hit-stop and chip numbers, cancel rules, Quaternius has no tool clips).
- `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (timing per archetype, TwoBoneIK3D off-hand pattern, grip markers).
- `docs/research/2026-10-27-blender-godot-pro-workflow.md` (golden asset first, template .blend, lookdev room).

Labels: **SOURCED** = I opened the page and it says so. **INFERRED** = my reasoning from sourced facts, or common practice I could not source.

---

## The core finding in one paragraph

The pilot solves the whole swing in code. Studios do the opposite. The swing is a **hand-made (or captured) clip** on a **properly weighted skeleton**. Code only places the player at the right spot and, at most, nudges the hand the last few centimetres. Godot's own IK nodes run *after* the animation plays (SOURCED: SkeletonModifier3D "always performs after playback process of the AnimationMixer"). So IK is a correction layer on top of a clip, not a replacement for one. Broken shoulders and elbows are mostly a **weight painting and topology** problem. No code can fix them later (INFERRED from the Blender manual's warning that auto weights often need manual edits).

---

## Recommended route (free, now)

Everything here costs $0. Paid tools come later and are listed separately.

1. **Learn first, about 6-10 hours.** Watch CGDive's free "Rigging Isn't Scary" playlist, Level 1: armatures and "Weight Painting Made Easy". Then watch the free first video of Blender Studio's Weight Painting course. (Links in section 5.)
2. **Rig: Rigify (built in) + Rigodotify (free).** Rigify gives a good control rig to animate with. Rigodotify turns it into a clean game skeleton in one click. Then map it to Godot's `SkeletonProfileHumanoid` with a BoneMap on import. Fallback if Rigodotify fails on Blender 5.2: build a plain 20-25 bone deform skeleton by hand with Godot humanoid names, and animate it directly (section 1).
3. **Weights: auto weights, then fix by hand.** Parent with Automatic Weights. Run a 60-frame range-of-motion test clip. Fix shoulders, elbows, hips and knees with the Smooth and Gradient tools. Then **Normalize All** and **Limit Total = 4**. Check in Godot with the "4 Influences" skin import (section 2).
4. **Reference before animation.** Film yourself (phone, side view and front 3/4 view) doing 5 slow chop swings with a broom handle. Then do 5 overhead pick swings at the ground. Free reference: CMU mocap has "chopping wood" (subject 79 trial 1, subject 80 trial 71) and "digging" (79-4, 80-5). Use them as reference, or retarget them (licence allows use in commercial products) (section 3).
5. **Animate the chop by hand, pose to pose.** Make 5 key poses: ready, anticipation (wind-up), contact, follow-through and settle. Use stepped keys. Get Tyler's OK on the blocking. Only then switch to Bezier and polish arcs and overlap. The pickaxe reuses the same method with a vertical swing and a rebound instead of a bite (section 3).
6. **Into Godot.** Export a GLB with Deformation Bones Only and Actions mode, then import with BoneMap. Use an in-place clip. Add an `Animation` method track or marker on the contact frame for sound, chips and hit-stop. Turn on a TwoBoneIK3D correction only around contact, at low influence. The script snaps the player to a Marker3D stand point on the tree before the swing starts (section 4).
7. **Golden-asset rule:** one character, one chop and one mine get approved by Tyler in the lookdev room before anything else is rigged or animated.

Free AI-mocap tiers exist (Rokoko Vision 30 s/month, DeepMotion 60 s/month). DeepMotion's free tier is **personal, non-commercial only**, and Cascadeur's free tier **cannot export FBX**. So for a game we ship, treat AI mocap as *reference* or a paid-later option, not the free route (section 3).

---

## 1. Picking a game rig in Blender 5.2

### What a game rig must be
- **Deform skeleton = what ships.** It is one clean hierarchy of bones that move the mesh. No helper bones, no bendy bones, no bone scaling (SOURCED: GameRig's stated goals are deform bones "in one hierarchy", "disable bone scaling" and no bendy bones).
- **Control rig = what you animate with.** It has IK handles, foot roll and pretty shapes. It never goes to Godot. You bake its motion onto the deform skeleton on export (Playbook §6 already says this).
- Rigify's own manual says it "does not attach the rig to a mesh, so you still have to do skinning etc. yourself" (SOURCED, Blender 5.2 manual). In 5.2 Rigify is enabled from Preferences > Add-ons by searching "Rigify" (SOURCED).

### Options compared

| Option | Cost | Blender 5.2? | Godot fit | Verdict |
|---|---|---|---|---|
| **Rigify + Rigodotify** | Free | Rigify: yes, ships with 5.2. Rigodotify: version support **not stated** on its GitHub page | It converts "in a button press to make them game engine compatible", removes extra bones and fixes bone order (SOURCED). Names are UE-style (`pelvis`, `spine_01`, `upperarm_l`), not Godot humanoid names (SOURCED), so the BoneMap does the matching | **Recommended first try.** Test on 5.2 before trusting it |
| GameRig (Arminando) | Free | README says built for **Blender 2.92** (SOURCED via search; repo not opened) | Same idea as Rigodotify | Skip, too old |
| Game Rig Tools (CGDive) | Name your own price, $0 allowed: "pay less or even get the addon for free" (SOURCED) | Downloads listed only up to **Blender 4.1** (SOURCED) | Extracts a deform rig from any control rig and bakes all actions in one step (SOURCED) | Good idea, but likely broken on 5.2. Check after a free download is allowed |
| **Hand-built deform rig** | Free | Yes | Name bones exactly like Godot's profile, so mapping is automatic | **Fallback.** Simplest, and best for learning. Animate it directly or add a few IK constraints |
| Auto-Rig Pro (paid) | Lite $25 / Full $50 (SOURCED, Superhive) | "2.93 - 5.2" (SOURCED) | Exports "to FBX/GLTF", "Complies with Unity, Unreal Engine, Godot" (SOURCED). Remap (retarget) is in Full only (SOURCED) | **Best paid buy after 2026-10-30** if Rigify + Rigodotify fights us |

### Bone names and count
- Godot's `SkeletonProfileHumanoid` has **56 bones**: Root, Hips, Spine, Chest, UpperChest, Neck, Head, Jaw, eyes, Left/Right Shoulder, UpperArm, LowerArm, Hand, UpperLeg, LowerLeg, Foot, Toes, plus 15 finger bones per hand (SOURCED, class reference). **It has no twist bones** (SOURCED: none listed). Twist bones can still exist in our skeleton. They just stay unmapped and must not carry animation that matters for retargeting (INFERRED).
- Auto-mapping works by name pattern, so "common English bone names work best" (SOURCED, paraphrase of Godot retarget docs). If we hand-build, name bones exactly as the profile does (INFERRED, cheapest).
- Untick **Deform** on every helper bone. A bone with Deform off "prevents the bone from deforming the geometry at all" and is skipped by automatic weights (SOURCED, Blender manual).

### Godot import rules for retargeting (SOURCED, Godot retarget docs)
- Reference pose: **T-pose**, facing **+Z**, Y-up, no transform on the root node. +Y runs from each joint to its child.
- If the model is in an **A-pose**, enable "Fix Silhouette" with the A-pose option. "Overwrite Axis" "can produce horrible results if the original Bone Rest set externally is important."
- A magenta or red mark in the BoneMap means missing or wrong mappings. "It does not block the import", but animations may not share correctly.
- Keep "Unimportant Positions" removal on. Otherwise "the animation may change the body shape unpredictably."
- Only Root and Hips keep position tracks by default (SOURCED). So animate the body from the hips, not by moving the spine or limbs in space (INFERRED).

---

## 2. Weight painting done right (beginner steps)

### Words
- **Weight** = how much a bone moves a vertex (0 to 1).
- **Normalize** = make each vertex's weights add up to 1.
- **Influences** = how many bones may move one vertex. Games use 4.

### Auto weights vs the add-ons

| Method | Cost | 5.2 | What it is good for |
|---|---|---|---|
| **Automatic Weights (bone heat)** | Free, built in | Yes | A start point. Blender's manual warns it "can often lead to armatures which do not deform child objects in ways you would want", with overlaps when bones compete (SOURCED). Plan to fix by hand |
| Voxel Heat Diffuse Skinning | **$30** Indie (SOURCED, Superhive) | "3.6 - 5.2", v5.1.0 dated 2026-10-24 (SOURCED) | Meshes built from separate parts or not watertight, where bone heat fails (SOURCED: voxel heat diffusion works "for non-watertight meshes made of separate parts", paraphrase). Paid, so after Friday, and only if auto weights fail on our character |
| Robust Weight Transfer | Free, GPL-3.0 (SOURCED, GitHub) | Version support **not stated** (SOURCED) | Copying weights from a finished body onto **clothing and armour**. It promises clean results "between legs, between chest, armpits" (SOURCED). Not a first-rig tool. Useful later for the gear pipeline |

### Step by step (INFERRED order; each tool SOURCED from the Blender 5.2 manual)
1. **Prepare the mesh.** Apply scale. Model it in the reference pose (T or A). Give it **2-3 edge loops at every bending joint**: shoulder, elbow, wrist, hip, knee (INFERRED; Polycount threads advise a "double diamond" around the elbow, but I could not open them: Polycount returned 403 and its wiki was down).
2. **Parent with Automatic Weights.** Select mesh, then armature, Ctrl-P > With Automatic Weights. Only bones with Deform on get groups (SOURCED).
3. **Make a range-of-motion (ROM) test clip before painting.** About 60 frames: arms up, forward, across the chest, twist the forearm, bend the elbow fully, squat, kick, twist the spine, and the "strong man" flex. Studios use full ROM captures to check skinning (SOURCED: a portfolio "full ROM test" from a mocap session; search result only). Roblox ships a free Blender "Calisthenics Tool" for this, but it is built for the Roblox R15 rig, so it is only an idea for us (SOURCED).
4. **Paint while scrubbing the ROM clip.** Pause on the worst frame, switch to Weight Paint and fix it there. That is the Roblox tool's own advice: "pause on the frame and switch to Weight Paint mode" (SOURCED).
5. **Turn on Auto Normalize.** It "Ensures that all deforming vertex groups add up to one while painting" (SOURCED).
6. **Use the right tools.**
   - **Smooth** blends weights toward their neighbours (SOURCED). Use it at elbows and knees.
   - **Gradient** paints an even falloff when painting by hand is hard (SOURCED). Use it on forearm twist and the spine.
   - **Sample** picks the weight under the cursor (SOURCED).
   - **Lock-Relative** and **Multi-Paint** balance two bones without touching the others (SOURCED).
7. **Mirror.** Fix one side, then Weights > Mirror. It only works on "a perfectly symmetrical mesh" with a rest pose symmetric across X (SOURCED).
8. **Clean up for games, in this order:**
   1. **Clean**: removes weights below a limit. Tick "Keep Single" so no vertex is left with no bone (SOURCED).
   2. **Limit Total = 4**: "Reduce the number of weight groups per vertex to the specified Limit" (SOURCED).
   3. **Normalize All**: the weights then sum to 1 (SOURCED).
9. **Check in Godot.** Import with Skins = **"4 Influences (Compatible)"**. "All Influences" goes up to 8 but "may not be compatible with all renderers" (SOURCED, Godot import docs). Play the ROM clip in the lookdev room.

### Joint by joint (INFERRED unless marked)
- **Shoulder:** the hardest joint. Let the upper chest and clavicle (`LeftShoulder`) share the top of the shoulder, so raising the arm lifts the clavicle area instead of crushing it. Test with arms straight up and the strong-man pose (strong-man test SOURCED as a forum tip, via search result only).
- **Elbow and knee:** a narrow, smooth 50/50 band right at the joint, with full weight above and below. Too wide makes a rubber hose. Too narrow makes a sharp crease. If it still collapses, add an edge loop, not more paint.
- **Forearm and upper-arm twist ("candy wrapper"):** add 1 twist bone per forearm (and optionally per upper arm). It takes half the hand's roll, and you weight the middle of the forearm to it. Polycount posters recommend at least one shoulder or arm twist bone (SOURCED via search summary only; page 403). Twist bones are not in Godot's profile (SOURCED), so drive them in Blender and bake them, or with a small Godot script later (INFERRED).
- **Hip:** the buttock and front crease split between Hips and UpperLeg. Check a high kick and a deep squat.
- **Corrective shape keys:** a sculpted fix for one joint pose, such as an elbow bulge. Blender's built-in Corrective Shape Keys add-on page exists in the 4.1 manual; I did not confirm it in 5.2. glTF exports shape keys, and **Apply Modifiers** exports the evaluated mesh (SOURCED, Blender 5.2 glTF manual). Blender **drivers do not travel to Godot** (SOURCED only as a 2.82-era forum report via search). So a corrective would need a small Godot script that reads the elbow angle. **Skip correctives for the first character.** Fix with topology, weights and twist bones first (INFERRED).

### Common beginner mistakes (INFERRED)
- Painting in the rest pose only. Always paint against the ROM test.
- Unapplied scale, or a non-symmetric rest pose, then Mirror fails.
- Helper or control bones left with Deform on, which leaves stray groups in the export.
- No edge loops at joints, then fighting it with paint.
- Forgetting Limit Total / Normalize, then the mesh looks different in Godot than in Blender.

---

## 3. Making an axe chop and a pickaxe swing look good

### Principles that matter for a work swing (SOURCED from Jonathan Cooper, *Game Anim*, excerpt on Game Developer)
- **Pose to pose** "is the preferable method for most game animation," because clips get revised. Block key poses first, refine later.
- **Anticipation** sells weight, but "Too long and the move will feel unresponsive."
- **Follow-through** "is a great way to sell the weight of an object." Keep it full in the clip, and **let the player regain control before the end**. Godot can cut out at that frame.
- **Timing = weight:** "The faster a move, the less weight, and vice versa."
- **Arcs:** "Body parts that deviate from a natural curve will be picked up by the eye." The axe head must travel a clean arc. This is exactly what the IK-solved pilot gets wrong (INFERRED).
- **Overlapping action:** body parts arrive at different times, not all together (SOURCED).

### Real body mechanics

**Two-handed chop (SOURCED: Art of Manliness axe primer):**
- Offset stance: strike only at targets "past your front in the direction of chopping", so the trunk sits ahead of the lead foot.
- Grip: lower hand at the knob, upper hand near the head. Grip "firm but not tense". During the swing "your top hand will slide down to the bottom, so that your two hands meet."
- Felling cut: a 45-degree face cut, then a back cut on the other side. Chops are diagonal, top to bottom. Accuracy before power: hit the same spot each time.
- From the earlier report: gravity rather than arm strength, wrists not locked (SOURCED there, Crate Club).

**Pickaxe (INFERRED; only weak sources found):** feet about shoulder width, overhead lift, the body drops into the hit by bending the knees and hips, the arms stay long, and the pick **rebounds** off stone instead of biting. Search summaries of mattock guides say "let the head's weight do the work" and use the hips and legs, not the back, but the sources were low quality. I did not open them, so this is not SOURCED.

**Open design question for Tyler:** the earlier report assumed a **one-handed** game axe ("hatchet"; `studio/console-continue-prompt.md` mentions a hatchet and pickaxe crafted at Crafting 10). I found no canon line fixing one-hand vs two-hand for gathering tools. Two-handed gives the strongest and most readable chop (the hand slide). One-handed needs torso twist and the free arm for weight. This changes the clip, so Tyler should pick before animating.

### Key poses to block (INFERRED; 30 fps; timing is a start point to tune with Tyler)
Chop, side-diagonal into the trunk, two-handed version:
1. **Ready** (frame 0): offset stance, axe low across the body, weight even.
2. **Anticipation / wind-up** (about f8-12): hips and shoulders turn away from the tree. Weight goes to the back foot. The axe goes high behind the shoulder, the hands apart, and the wrists cocked.
3. **Down-swing** (2-4 frames, fast): the hips turn first, then the chest, then the arms. That is overlap: the head of the axe arrives last. Weight moves to the front foot, and the top hand slides down.
4. **Contact** (one held pose, 2-4 frames): arms nearly straight, axe edge in the bark, knees softer, head looking at the cut. **This is the event frame.**
5. **Follow-through / recoil** (about 6-10 frames): the axe bites, so a small push forward, then a short tug back out. The body settles. Control returns partway through, and the next wind-up blends from here (repeat swings use a shorter anticipation; earlier report).

Pickaxe: the same 5 poses, but the wind-up is straight up overhead. The down-swing drops the whole body (knees bend at contact). After contact comes a **rebound** of a few frames up and back, not a bite (bite vs rebound SOURCED as an estimate in the earlier report).

### The reference-video method (INFERRED, standard practice)
1. Film 5+ swings of each, from the side and front 3/4 views, with phone at hip height. Use a broom handle. Never swing a real axe for reference indoors.
2. Pick the best swing. Step through it frame by frame and note the 5 key poses with their frame numbers.
3. Load the clip in Blender as a background image (or Movie Clip) and pose over it. Exaggerate the poses about 10-20% for an anime style.
4. **Block in Stepped interpolation.** Show Tyler a playblast. Fix the poses, not the curves.
5. **Spline** (Bezier). Fix the axe-head arc with motion paths. Add overlap: hips lead, then chest, arms, hand and axe head. The head and free hand settle late.
6. Loop it: copy frame 0 to the last frame. Test in Godot at real speed.

### Free mocap and libraries for chops and mines

| Source | Has chop/mine? | Free terms | Use for us |
|---|---|---|---|
| **CMU Graphics Lab mocap** | **Yes:** "chopping wood" 79-1 and 80-71, "digging" 79-4 and 80-5, "digging a hole" 80-5, hammering a nail 62-7/8/10, plus generic "chopping" in 86-4/86-5 (SOURCED, search listing) | "You may include this data in commercially-sold products", "but you may not resell this data directly" (SOURCED). Formats: ASF/AMC, with BVH conversions hosted elsewhere (SOURCED) | **Best free real-motion reference.** Retarget through Godot's BoneMap or in Blender, then clean. Downloading needs Tyler's OK |
| Quaternius Universal Animation Library 2 | **No.** The free set lists HARVEST and PLANT_SEED, but no chop or mine (SOURCED) | CC0, name your price; source .blend from $14.99 (SOURCED) | Farming poses only |
| Mixamo | **Could not verify.** The site needs a login and JavaScript, so WebFetch only saw "Loading Mixamo". No source named a chop or pickaxe clip | Not checked | Check by hand while logged in |
| Paid packs on Fab (MoCap Central tool actions, VanillaLoop Pickaxe Mining Set) | Yes, per search results | Prices not checked | Later, if hand-keying fails |

### AI video mocap (verified on vendor pages, 2026-10-27)

| Tool | Free tier (SOURCED) | Catch | Paid entry (SOURCED) |
|---|---|---|---|
| Rokoko Vision | "30s/month" of video, "Export to .FBX" | Commercial-use terms for the free plan not stated on the pricing page | Basic $10/m yearly or $12/m monthly (600 s). The page also shows a conflicting $20/m in its comparison table |
| DeepMotion Animate 3D | "up to 60 seconds of animations every month", FBX/BVH/MP4 | **"personal, non-commercial use"** only | Prices not shown on the page I opened |
| QuickMagic | Vendor pricing page returned 404 | **Unverified** (third-party sites say about 50 free credits, FBX) | Unverified |
| Cascadeur | Free plan exists | **Exports only the "proprietary CASC format"; ".fbx and .dae are not available"**; "Only non-commercial use"; 300 frames and 120 joints | Indie $11/m yearly or $27/m monthly. The FAQ on the same page says $19/m and $96/yr, so it conflicts |

So in practice: AI mocap on free tiers is fine for **trying ideas and as reference**. Shipping it needs a paid tier, or must be checked against each licence. DeepMotion and Cascadeur free are out for shipping.

### Cleaning mocap in Blender (SOURCED tools, Blender 5.2 Graph Editor)
1. Retarget onto our skeleton first. The free route is Godot's BoneMap at import. In Blender, Auto-Rig Pro Remap is paid. Expy Kit's GitHub link 404'd, so it is unverified.
2. **Butterworth Smooth** first: "ideal for smoothing large amounts of data because it preserves the peaks." That keeps the contact snap. Watch for ripples on fast changes (SOURCED).
3. **Decimate** (Error Margin mode) to thin the keys so they are editable (SOURCED).
4. **Clean Channels** to remove flat or redundant keys (SOURCED).
5. Re-key the contact pose by hand, fix foot sliding by pinning feet on the planted frames, and exaggerate the anticipation. Mocap is usually too "polite" for anime style (INFERRED).
6. Bake to the deform skeleton (Bake Keyframes / Bake Action) before export (SOURCED: bake "Creates a keyframe at every frame").

---

## 4. Getting it into Godot 4.7

Godot pages were read from the "latest" docs (labelled 4.7, unstable branch at fetch time).

### Export from Blender (SOURCED, Blender 5.2 glTF manual)
- **Export Deformation Bones only**: "not other bones". Deform-bone animation is baked.
- **Use Rest Position Armature** on, so the rest pose is the real rest, not the current frame.
- Animation mode **Actions**: an action exports "if it is the active action", or if it is stashed to the NLA. One Action per clip, with names like `Gather_Chop_2H`, `Gather_Mine_2H`.
- Turn on **Sampling**. Without it, export "can produce incorrect animation" (paraphrase of the manual).
- **Bake All Objects Animations** if anything is driven by constraints.
- Skinning **Bone influences = 4** (values other than 4 or 8 "may display incorrectly").

### Import in Godot (SOURCED)
- Animation-only files can import as an **AnimationLibrary** ("change the import mode to Animation Library in the Import dock"). One shared library then serves every humanoid.
- BoneMap + SkeletonProfileHumanoid on the Skeleton3D (section 1).

### In-place vs root motion
- **In-place** for chop and mine (SOURCED in the Playbook: MMO server owns position). The player stands still while working, so root motion buys nothing (INFERRED).
- Godot supports root motion if needed: pick the root bone as the **root motion track**. `get_root_motion_position()` then gives a per-frame delta to feed `move_and_slide` (SOURCED, AnimationTree docs). Use it only for a step-in (INFERRED).

### Upper/lower body
- `Blend2` / `OneShot` with **filters**: "Blending can use filters to control individually which tracks get blended and which do not" (SOURCED). The earlier report already documents the leg-twist trap. For gathering, **play the full-body clip, not a filtered one**. The legs and hips *are* the swing (INFERRED). Use the upper-body filter only for chop-while-walking, which we do not want.

### Hit frame events
- `Animation` supports **method tracks** ("Method tracks call functions with given arguments per key") and **markers** (`add_marker`, `get_marker_names`) (SOURCED, class reference).
- Put one method key or marker at the contact frame that calls `_on_tool_contact()`. That plays the sound, spawns chips and starts hit-stop. Hit-stop and chip numbers are already in the earlier gathering report. Never hard-code seconds in the script (Playbook §6).
- Every interrupt path must call the same cleanup (earlier report).

### IK: light touch only
- `TwoBoneIK3D` "requires a pole target". The end bone must be a child of the middle bone. The pole must not be colinear with the forward vector (SOURCED, class reference).
- Every `SkeletonModifier3D` has **`influence`** (default 1.0) and **`active`** (SOURCED). Animate `influence` from 0 to about 0.3-0.6 over the few frames around contact, then back to 0. The clip carries the swing, and IK only pulls the hand onto the grip or the edge onto the cut point (INFERRED; rung 3 of the earlier ladder).
- `LookAtModifier3D` can turn the head to the cut point, with angle limits (SOURCED). That is a cheap win.
- **Do not** solve shoulder, elbow and wrist in code again. That is the pilot's dead end (INFERRED from pilot history: checkpoints 28-32 each fixed one joint and created the next problem).

### Aligning the player to the tree (INFERRED; earlier report's rung 1)
- Each tree and rock gets a `Marker3D` "stand here, face there" point at the distance the **clip** was animated for: measure the axe-to-trunk distance at the contact frame in Blender.
- On Use, slide and turn the player to that marker during the first frames of the wind-up, then play the clip. The pilot's assisted step-in (`ASSIST_STANCE` 0.82 m) is the right idea. The number must come from the clip, not the other way round.

---

## 5. Learning path for Tyler (free, in order)

All links below were verified to exist on pages I opened.

1. **CGDive, "Rigging Isn't Scary"**, YouTube playlist, free. Level 1 covers armatures and "Weight Painting Made Easy". Level 2 covers "Advanced Weight Painting". Level 3 covers "game-ready exportable character rigs" (SOURCED, Superhive page and 80.lv). It was made for Blender 4.0-4.5, and the basics carry over to 5.2.
   https://www.youtube.com/playlist?list=PLdcL5aF8ZcJsSWrFwmLsQvCIKisuyyMnU
   (Optional $12.99 paid copy on Superhive. Not needed.)
2. **Blender Studio, Weight Painting**: the first video, "Vertex Groups", is free. The rest needs a membership at €17/month (SOURCED). https://studio.blender.org/training/weight-painting/
3. **Blender 5.2 manual, Weight Paint Editing** (Normalize All, Limit Total, Clean, Mirror). It is a reference for steps 6-8 in section 2. https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/editing.html
4. **CGDive Rigify Fundamentals** (Blender 4.0+), chapters free on YouTube. Early access was $3.99 (SOURCED, BlenderNation 2023). Channel: https://www.youtube.com/@CGDive
5. **CGDive "Blender & Game Engines – Character Workflow"**, free. It covers export/import with "concrete workflows for... Godot" (SOURCED, BlenderNation 2021; older, so check against 5.2). Same channel.
6. **Godot docs, Retargeting 3D Skeletons**: https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/retargeting_3d_skeletons.html
7. **Animation principles:** "The 12 principles of animation in video games" (Jonathan Cooper excerpt), free: https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games
8. **Practice project:** chop and mine on our golden character, using the reference-video method in section 3.

Paid, after 2026-10-30, only if needed: Auto-Rig Pro Full $50, Voxel Heat Diffuse $30, Blender Studio membership €17/month (body-mechanics course). Cascadeur Indie and Rokoko Basic have conflicting prices on their own pages, so re-check them on the day.

---

## What I could not verify
- **Mixamo** chop or pickaxe clips (the site needs a login and JavaScript).
- **QuickMagic** free tier (vendor pricing page 404).
- Whether **Rigodotify** and **Robust Weight Transfer** run on Blender 5.2 (no version stated). **Game Rig Tools** lists builds only up to 4.1.
- Rokoko Vision free-plan **commercial use**. Rokoko and Cascadeur both show two conflicting prices on their own pages.
- Polycount threads (403) and the Polycount wiki (connection refused). The shoulder, elbow and twist advice is from search summaries, so treat it as unverified.
- Pickaxe body mechanics from any good source.
- Blender 5.2's Corrective Shape Keys add-on (only the 4.1 page was seen in search).
- Expy Kit (GitHub link 404).
- No frame timings for real chop or mine swings exist in any source. All frame counts are starting points.

## Sources (pages actually opened)
- Godot docs, Retargeting 3D Skeletons: https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/retargeting_3d_skeletons.html
- Godot class SkeletonProfileHumanoid: https://docs.godotengine.org/en/latest/classes/class_skeletonprofilehumanoid.html
- Godot class TwoBoneIK3D: https://docs.godotengine.org/en/latest/classes/class_twoboneik3d.html
- Godot class SkeletonModifier3D: https://docs.godotengine.org/en/latest/classes/class_skeletonmodifier3d.html
- Godot class LookAtModifier3D: https://docs.godotengine.org/en/latest/classes/class_lookatmodifier3d.html
- Godot class Animation (method tracks, markers): https://docs.godotengine.org/en/latest/classes/class_animation.html
- Godot AnimationTree tutorial: https://docs.godotengine.org/en/latest/tutorials/animation/animation_tree.html
- Godot import configuration: https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html
- Godot model export considerations: https://docs.godotengine.org/en/latest/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html
- Blender 5.2 manual, Armature Deform parenting: https://docs.blender.org/manual/en/latest/animation/armatures/skinning/parenting.html
- Blender 5.2 manual, Weight Paint tools: https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/tools.html
- Blender 5.2 manual, Weight Paint editing: https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/editing.html
- Blender 5.2 manual, Weight Paint options: https://docs.blender.org/manual/en/latest/sculpt_paint/weight_paint/tool_settings/options.html
- Blender 5.2 manual, Bone Deform: https://docs.blender.org/manual/en/latest/animation/armatures/bones/properties/deform.html
- Blender 5.2 manual, Rigify introduction: https://docs.blender.org/manual/en/latest/addons/rigify/introduction.html
- Blender 5.2 manual, glTF 2.0: https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html
- Blender 5.2 manual, F-Curve editing: https://docs.blender.org/manual/en/latest/editors/graph_editor/fcurves/editing.html
- Blender 5.2 manual, Actions: https://docs.blender.org/manual/en/latest/animation/actions.html
- Rigodotify (GitHub): https://github.com/catprisbrey/Rigodotify
- Game Rig Tools (itch.io): https://cgdive.itch.io/game-rig-tools
- Auto-Rig Pro (Superhive): https://superhivemarket.com/products/auto-rig-pro
- Voxel Heat Diffuse Skinning (Superhive): https://superhivemarket.com/products/voxel-heat-diffuse-skinning
- Robust Weight Transfer (GitHub): https://github.com/sentfromspacevr/robust-weight-transfer
- Roblox Calisthenics Tool: https://create.roblox.com/docs/art/modeling/calisthenics-tool
- Rokoko pricing: https://www.rokoko.com/pricing
- Rokoko Blender integration: https://www.rokoko.com/integrations/blender
- DeepMotion pricing: https://www.deepmotion.com/pricing and https://www.deepmotion.com/pricing-animate3d
- Cascadeur plans: https://cascadeur.com/plans
- CMU mocap home: http://mocap.cs.cmu.edu/ ; search listing: http://mocap.cs.cmu.edu/search.php?subjectnumber=%&motion=% ; FAQ: http://mocap.cs.cmu.edu/faqs.php
- Quaternius UAL2 (itch.io): https://quaternius.itch.io/universal-animation-library-2 ; UAL1: https://quaternius.com/packs/universalanimationlibrary.html
- Game Developer, "The 12 principles of animation in video games" (Jonathan Cooper): https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games
- Art of Manliness, axe primer: https://www.artofmanliness.com/skills/outdoors/a-primer-on-the-ax-how-to-use-an-ax-safely-and-effectively/
- 80.lv, free rigging course (CGDive): https://80.lv/articles/learn-blender-rigging-fundamentals-with-this-free-course
- Superhive, Rigging Isn't Scary: https://superhivemarket.com/products/rigging-isnt-scary-from-beginner-to-intermediate-manual-rigging-in-blender
- BlenderNation, Rigify Fundamentals free course: https://www.blendernation.com/2023/12/14/rigify-fundamentals-free-course-for-blender-4-0/
- BlenderNation, Blender & Game Engines course: https://www.blendernation.com/2021/01/29/blender-game-engines-character-workflow-course-free/
- BlenderNation, shoulder rigging overview: https://www.blendernation.com/2025/09/26/overview-of-modelling-and-rigging-the-shoulder/
- Blender Studio, Weight Painting: https://studio.blender.org/training/weight-painting/ ; Animation Fundamentals: https://studio.blender.org/training/animation-fundamentals/

Tried but failed (not used as sources): Polycount forum (403), Polycount wiki (refused), USDA axe manual (502), QuickMagic pricing (404), Expy Kit GitHub (404), Mixamo (JavaScript only).
