# Two-handed tree chop — step 2 research (2026-10-29)

**Decision fed:** Make one good-looking, heroic survival-game chop for the current player. Research only; all proposed poses, times, implementation and costs are **untested**. No downloads, game changes or visual tests were made. The look target is Tyler's manly/heroic references; the technical references below are not adopted art assets.

**Recommendation:** Use the already-approved CMU 79-1 as a timing reference/base **if its actual motion proves suitable**, then hand-key a few readable poses and bake a loop. Use a handle-relative off-hand correction only if the baked grip visibly misses. Preserve v2 for comparison. This is a small plan, not a new animation system.

## Sources opened

| Source | What it says | Short quote from opened page |
|---|---|---|
| [Gränsfors: felling and limbing](https://www.gransforsbruk.com/en/the-axe-guide/using-an-axe/felling-and-limbing) | Both hands stay on the handle; upper hand slides down; firm footing. The quoted section mainly describes limbing. | “let it slide down the handle” |
| [Axe primer](https://www.artofmanliness.com/skills/outdoors/a-primer-on-the-ax-how-to-use-an-ax-safely-and-effectively/) | Right-handed lead foot offset; high right hand slides toward low left; standing-tree cuts are generally descending diagonal; vertical swings suit downed wood. | “more like diagonal swings going from the top down” |
| [US Forest Service sawyer training](https://www.pcta.org/wp-content/uploads/2024/04/MOD04-Axe-Basics-Maint-and-Use-IG-Final.pdf) | Overhead swing is appropriate for horizontal logs; aligned feet, hips and shoulders aid accuracy. This is not a prescription for a standing trunk. | “power for swinging an ax is in the center of the body” |
| [ACE wood-chop exercise](https://www.acefitness.org/resources/everyone/exercise-library/108/standing-wood-chop/) | Exercise analogy: staggered base, hip and torso rotation, weight transfer; torso may rotate farther than hips. Not axe-specific biomechanical measurements. | “allow your torso to rotate further than your hips” |
| [Gränsfors forest axe](https://www.gransforsbruk.com/en/p/scandinavian-forest-axe) | A real felling/limbing axe is listed as 64 cm long; a useful scale reference, not a mandated game size. | “Length: 64 cm” |
| [MoCap Online: survival animation guide](https://mocaponline.com/blogs/mocap-news/survival-game-animation-guide) | Vendor describes a downward diagonal chopping strike and partial recovery. This is general guidance, not a verified breakdown of a shipped game's clip. | “downward diagonal strike with follow-through” |
| [Game Developer: 12 principles for game animation](https://www.gamedeveloper.com/game-platforms/12-principles-for-game-animation) | Check pose silhouettes from multiple angles and the gameplay camera; block key poses before in-betweens. | “a strong silhouette at multiple angles” |
| [Jonathan Cooper: game animation principles](https://www.gamedeveloper.com/production/the-12-principles-of-animation-in-video-games) | Follow-through conveys weight but long recovery can impair responsiveness. | “Follow-through is a great way to sell the weight” |
| [Spine: holding a two-handed weapon](https://vi.esotericsoftware.com/blog/Holding-a-two-handed-weapon) | 2D example: weapon-relative targets drive arm IK; hand rotation needs its own constraint. A conceptual reference, not a Godot 3D implementation. | “ensure that the hands will match the weapon rotation” |
| [Godot 4.7 SkeletonModifier3D](https://docs.godotengine.org/en/4.7/classes/class_skeletonmodifier3d.html) | Modifier operates after AnimationMixer playback; has influence and active controls. | “a modification always performs after playback” |
| [Godot 4.7 TwoBoneIK3D](https://docs.godotengine.org/en/4.7/classes/class_twoboneik3d.html) | Two-segment IK supports end target and pole, which sets elbow plane. | “requires a pole target” |
| [Godot 4.7 BoneAttachment3D](https://docs.godotengine.org/en/4.7/classes/class_boneattachment3d.html) | Copies or overrides a selected bone transform; can anchor an axe to the driving hand. | “dynamically copy or override” |
| [Godot 4.7 ModifierBoneTarget3D](https://docs.godotengine.org/en/4.7/classes/class_modifierbonetarget3d.html) | Bone-following target participates in modifier processing; ordering needs verification. | “intended to be used as another SkeletonModifier3D's target” |
| [Godot 4.7 LookAtModifier3D](https://docs.godotengine.org/en/4.7/classes/class_lookatmodifier3d.html) | Rotates a bone toward a target; not a complete arm or hand-position solver. | “rotates a bone to look at a target” |
| [Godot 4.7 animation track types](https://docs.godotengine.org/en/4.7/tutorials/animation/animation_track_types.html) | Method tracks can invoke a function at a precise animation time. | “call a function at a precise time” |

## 1. Real technique and readable body motion

For a right-handed example, place left hand near the butt, right hand higher, stance firm and slightly offset, tree ahead of the lead side. Raise the axe to the right/working side; on the strike the right hand slides down toward the left, without either hand floating away. Let hips and shoulders turn and weight shift through the feet; arms guide the axe and the head carries momentum. **Inference:** use a moderate turn, not a forced extreme or a rigid torso. The ACE source is an exercise analogy, not proof of exact felling mechanics or angles.

For an upright trunk use a descending diagonal side stroke; a straight overhead strike is a better reference for a horizontal log or splitting. The direction of blade contact and the plane of the whole swing are different angles: do not copy a 45° notch angle blindly as a shoulder or swing-plane angle. Keep the head visible beside the silhouette and avoid the hands crossing the face.

## 2. Survival-game loop and timing

The supported shape is **ready → wind-up → fast diagonal strike → contact → brief follow-through → recover into next ready**. A readable silhouette and a short recovery sell weight without making input feel stuck. MoCap Online gives the strike/recovery pattern; Cooper and Game Developer discuss general animation, not a measured survival chop. No credible per-frame WoW, Diablo, LOTR or named shipped survival-game breakdown was found; do not present the illustrative frame counts below as theirs. Bake the broad full-body action; author a sliding grip with constraints and bake it, then use runtime IK only to correct observable drift across rigs or tools. A fixed off-hand socket alone does **not** reproduce the sliding grip.

Provisional blocking only: **1.45 s per hit ≈ 44 frames at 30 fps**, with contact at frame 25 (~0.83 s), then recover to matching start. Frame 44 is 1.47 s, so reconcile the rounded example with the actual action cadence. This is an estimate for review, not a measured CMU timing or a gameplay change. The current modifier uses a 1.45 s phase and contact at phase 0.31 (~0.45 s); inspect actual gather event cadence and preserve three hits, 15 XP and one wood per hit. First replace the estimate with 79-1 timing if the take is suitable. Existing owned one-hand `TreeChopping_Loop` is not proof of a two-hand motion.

## 3. Godot 4.7: clip, two hands and contact

1. Bake full-body in-place motion and a continuous two-hand grip on the actual chosen body. During the chop disable the old axe arm solver so it cannot overwrite the clip; leave other tools alone. Test animation import, axes, scale and loop seam.
2. In a right-hand-driven arrangement, attach the axe to the **sliding right hand**, and animate the butt-hand target **along the shaft relative to that right hand** as the right hand slides. Alternatively animate an independent weapon rig and bake both hands. Do not attach the axe rigidly to the right hand *and* assume a fixed left-hand marker represents a slide. Keep the left hand near the butt; verify the shaft/hand transforms at every phase.
3. If the baked grip needs correction, `TwoBoneIK3D` can solve the off arm to an animated handle-local target with a stable elbow pole. Set hand orientation/fingers separately; IK position alone does not close the grip. Ramp influence smoothly, use the smallest correction, and check reach and modifier ordering: a late `BoneAttachment3D` target can lag a frame. Consider `ModifierBoneTarget3D` where appropriate and test actual processing order; avoid circular dependencies. `LookAtModifier3D` is not a two-bone replacement.
4. Place the player at a suitable distance and angle before starting. At the clip's **actual contact timestamp**, compare the blade's cutting-edge marker in world space with the chosen trunk surface point; trigger the existing hit/yield/feedback once at that instant, including after loop and speed changes. Test first/last hits, cancellation, variable trunk sizes and reach; no new reward source or duplicate events. Small placement/target correction can help; do not force an unreachable arm into the tree. Measure contact and grip errors and inspect motion, not just coordinates.

## 4. Cheap route and risks

| Route | Rough effort, not measured | Benefit and risk |
|---|---|---|
| CMU 79-1 retarget only | 2–6 hours after authorized access, if converters and rig mapping cooperate | Natural full-body timing; unknown if take is two-handed, standing-tree compatible, loopable or has a prop; retarget can cause foot slide and bad grip. Existing ASF/AMC→BVH→GLB scripts were used for jump, not proven on 79-1. |
| Hand-key 4–6 poses only | 3–8 hours for a rough loop; polish extra | No mocap download or conversion; easy to tailor silhouette and trunk contact, but body weight/timing depend on animator skill. |
| **Both, time-boxed** | 4–10 hours if take is usable; stop after a short suitability test | Matches Tyler's CMU timing decision while keys fix pose, hands and contact. Unknown take and cleanup can erase the time saving. If unusable, use it only as timing reference where possible and key the motion from opened references. |

The local mocap folder contains subjects 13 and 127, not 79-1. Previous research lists 79-1 as “chopping wood” at 60 fps, but whether it uses two hands and cuts an upright trunk remains unverified; the CMU page timed out this session. **Rate hazard:** `asfamc_to_bvh.py` hard-codes 120 fps; verify the actual AMC sampling rate against subject metadata before conversion, or timing could be doubled/halved. No data/video were downloaded. Tyler has approved CMU as a reference, but this task forbids downloads; obtain permission before any later download. Check source licence and existing licence log before actual use.

## Axe and starting poses

**Length:** start with a **0.65–0.75 m overall axe**, provisional, anchored by the real 0.64 m example. Allocate ~0.10 m at the butt for the low hand and ~0.25–0.35 m of useful extra shaft above it for the sliding hand, plus clearance below the head. Measure actual hand widths and grip positions on the selected body; the exact final length is not established. The present hatchet has only ~0.12 m below the right hand per handoff, so it is not an adequate two-hand sliding-grip reference. Ensure the blade marker and grip remain valid when resized.

**Pose table:** values are illustrative **body-relative design estimates**, not measured anatomy, source motion or a locked spec. At 30 fps, frame 44 returns to the frame-0 loop pose; interpolation and loop endpoint must be checked.

| Frame / seconds | Pose and rough direction |
|---|---|
| 0 / 0.00 | Ready: soft knees, planted staggered feet, axe low at working side; left hand near butt, right higher. |
| 10 / 0.33 | Anticipation: hips turn ~10–20° away from trunk, shoulders ~20–35°; move weight into rear leg. |
| 17 / 0.57 | Wind-up: axe head high outside right shoulder, elbows readable, no hand in face; right hand remains high on shaft. |
| 22 / 0.73 | Downswing: hips begin returning, shoulders follow, right hand slides toward left; accelerating diagonal arc. |
| 25 / 0.83 | Contact: blade meets chosen trunk point, hands adjacent near butt, knees soft; hips/shoulders near facing target, no shoulder or wrist forcing. |
| 29 / 0.97 | Short follow-through / release from bark; weight settles, no pass-through. |
| 44 / 1.47 | Recover to frame-0 position and velocity; right hand slides up as axe returns. |

## Proposed build steps and old-vs-new gates

1. **Body and baseline:** ask Tyler which body should be used; do not silently swap `standin_body.glb` for approved mannequin v5. Capture current v2, with axe visible, at gameplay camera and side/three-quarter views. Record hit timing, stance and trunk contact. Gate: baseline visible and repeatable.
2. **Reference and fit:** after separate download permission, inspect 79-1 and video if available; identify actual hands, target, timing and range. Check the two converters and retarget on the chosen body. Fit a temporary longer axe and both grip markers. Gate: no claim that the mocap is suitable until watched; compare grip/reach with baseline.
3. **Block motion:** use the clip if appropriate; key ready, wind-up, strike, contact and recovery; bake both hands and torso. Compare v2 vs candidate at matched frames and camera, plus normal-speed motion. Gate: both hands on shaft throughout, visible body turn, clear axe silhouette, no face crossing; if a first attempt fails, stop and research rather than tuning blindly.
4. **Contact:** align stance and actual hit timestamp, then add minimal off-hand correction only if necessary. Compare old vs new at contact and through the loop; measure blade-to-trunk error, grip error, unreachable frames and timing of exactly one feedback/reward per hit. Gate: visible edge meets bark, no hand pop, miss, double hit or bad wrist.
5. **Play:** compare old and new continuously in Godot at gameplay distance, from normal and side views. Check three swings, cancel, loop seam and deformation, especially the wind-up deltoid. Small council reviews before Tyler; Tyler judges by playing. If the lump remains after the pose is correct, measure it and follow the existing weights-first decision; helper bones require its existing approval rules.

## Still to ask Tyler / unknowns

- Which body should the player wear for this work: existing stand-in or approved mannequin v5? A swap needs Tyler's choice.
- After a candidate exists, does the old-vs-new chop look and feel good in play? No additional style choice is needed before research.
- A later session needs explicit permission to download CMU 79-1 files; this session's instruction forbids downloads. Unknown: whether the take is suitable, actual retarget time, grip accuracy, final axe size and in-engine appearance.
