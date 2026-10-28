# Two-handed axe chop on the grey mannequin: routes (2026-10-28, overnight)

Feeds Tyler's decision on how to make the first real clip: the two-handed gathering chop (DECISION-LOG 2026-10-27: two-handed axe; first clip = two-handed chop, CMU mocap reference). Extends `docs/research/2026-10-27-animation-rigging-gathering.md` (read its section 3 first: key poses, Jonathan Cooper's principles, the axe primer, mocap cleaning). Status: researched, **untested in our engine**.

Labels: **SOURCED** = page opened and quoted; **LOCAL** = measured on the PC; **INFERRED** = reasoning.

## Short answer
No clip we own is a two-handed swing, so the chop must be made. Best route: **retarget CMU subject 79 trial 1 "chopping wood" onto the mannequin as the timing base, then hand-key the five key poses on top** (ready, wind-up, contact, follow-through, settle) for game feel. It needs Tyler's OK to download the CMU files. Hand-keying from reference alone is the fallback.

## What we own (LOCAL, measured)
- Universal Animation Library `TreeChopping_Loop` (24 frames): the hands stay **0.88-1.16 m apart** the whole clip, so it is an unarmed, one-handed swing, not a two-handed axe chop. (Correction to the 2026-10-27 report, which said the free UAL2 has no chop: the copy on the PC does have this clip.)
- A scan of all 86 clips (`v5/source/scan_two_hand_clips.py`, results in `assets/characters/mannequin/review/two_hand_scan.json`): the only clips with the hands together are `Idle_FoldArms_Loop` and the pistol aims. **No two-handed swing** to patch.
- Corrected after council round 2: the hands can reach each other in front and overhead (range-of-motion sheet; wrists placed by geometry, open hands, no handle). A real closed grip on a haft and an axe wind-up are **untested** until the chop key poses are blocked. The overhead-crossed pose shows a **left-shoulder collapse** (flat stump when the arm crosses behind the head): a known weak spot to re-check on the real chop pose.

## Sources checked tonight (SOURCED)
- CMU subject 79: trial 1 is "chopping wood"; trial 4 digging; "all at 60 fps"; formats ASF/AMC, C3D, TVD, MPG/AVI video; **BVH not listed for this subject** ([CMU subject 79](http://mocap.cs.cmu.edu/search.php?subjectnumber=79)). Whether trial 1 is two-handed is **not verified** (needs the video).
- CMU terms: "The motion capture data may be copied, modified, or redistributed without permission." ([CMU FAQ](http://mocap.cs.cmu.edu/faqs.php)). The 2026-10-27 report also quotes the main page allowing use in commercial products but not reselling the data.
- Retargeting tool: the Blender extension "Retarget 5.2.0" is already installed (add-on inventory, 2026-10-27). Godot side: the mannequin now imports with the humanoid BoneMap (see below), which is what makes clips shareable later.

## Routes
| Route | Steps | Cost | Risks |
|---|---|---|---|
| **A (recommended)** CMU 79-1 retarget + hand-keyed key poses | Tyler OKs the download (ASF/AMC, a few MB, plus the video for reference) -> import ASF/AMC into Blender (built-in importer is gone; needs a check: the community `io_anim_acclaim` add-on or a BVH conversion) -> retarget with the installed Retarget extension -> clean (Butterworth smooth, per the earlier report) -> re-key contact and exaggerate anticipation -> in-place -> export -> Godot | Medium | ASF/AMC import path in Blender 5.2 unverified; the CMU actor may chop differently from our stance; mocap is "polite" |
| B Hand-key only, from reference | Reference: CMU video or Tyler filming 5 swings with a broom handle (earlier report) -> block 5 stepped key poses on the mannequin -> Tyler approves blocking -> polish | Medium-high (skill) | Feel depends on our keying; no download needed |
| C Patch the library one-handed clip with IK | Pin the left hand to an axe handle on `TreeChopping_Loop` | Low | Not recommended: a one-handed body swing with a second hand forced on reads wrong (stance, torso and shoulder mechanics differ) |
| D Mixamo | Look for a two-handed chop while logged in | Low if it exists | Needs Tyler's Adobe login; could not be verified (2026-10-27) |

## Godot facts learned tonight (LOCAL, from Godot's own output)
- glTF clips named `*_Loop` arrive without the suffix and loop.
- BoneMap: the pilot's `ual_bone_map.tres` fits this skeleton except `Jaw` (no jaw bone); v5's `mannequin_bone_map.tres` clears it. On import the skeleton becomes `GeneralSkeleton` with humanoid bone names (`Hips`, `LeftUpperArm`, `RightHand`...), and the library clips still play (core tests 4/4).
- The import resamples clips at 30 fps (the import default); the library clips are authored at 24 fps. Decide one rate before marking contact frames (council note).

## Open
- Is CMU 79-1 two-handed? (watch the video once downloaded)
- ASF/AMC import in Blender 5.2: which route works (untested).
