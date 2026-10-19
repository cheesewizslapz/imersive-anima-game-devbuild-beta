# Pilot hip and torso weight (checkpoint 28) — Claude (game-designer), 2026-10-19

## Goal
The woodland pilot's axe chop and pick strike should move the whole body: hips load back and down on the wind-up, drive forward with the hips leading the shoulders into impact, then settle, with the feet planted. The torso should take part of the wind-up so the arm stops crushing the shoulder. Strike contact must stay exact. Done = checkpoint 28 sealed with all gathering checks passing (contact, reach clamps 0, 130-approach sweep worst ≤ 0.08 m, 41 cases), checkpoint 27 still switchable and proven to reproduce, before/after full-body and shoulder comparisons from frozen cameras, a GPU frame-time run, and an honest lookdev verdict.

Tyler's direction (via coordinator): do this now because hip/torso weight carries over to any final character (unlike grip tuning, which waits on open question 5). Code only, no new Blender clips, source animation library untouched.

## What was made
Built in an **isolated copy** restored from the verified checkpoint-27 archive, `C:\LocalStudio\GameEngine\anima-visual-pilot-ckpt28-weight`, not in the master `anima-visual-pilot` (see Fails: another session was editing the master). Nothing was copied into this repo's `pilot/` (PC-owned).
- New `scripts/gathering_body_modifier.gd`: a skeleton modifier that runs after the animation and before the arm arc. It drives looping smooth curves keyed to the arc phases: hips forward/down and yaw, spine twist on top of the hips (lags them), pitch, side bend, a working-clavicle lift and head gaze hold. Two-bone leg IK pins both feet to the pose locked when the action starts. Its CPU cost is timed inside the modifier.
- `scripts/gathering_contact_modifier.gd`: in weight mode the wind-up hand offsets ride the torso rotation and sit lower. Pick wind-up shaft is 125° (was 145°). The impact pose is unchanged and still solved exactly. The checkpoint-27 path is unchanged (identity torso).
- `scripts/gathering_visual.gd`: `body_mode` = `weight` | `arm_only` and a `-- --body-legacy` switch. Weight mode builds the work clip with the torso and right clavicle on the idle pose (no sword-clip torso; Spine had been 100% sword clip).
- Tests and review: `scripts/body_probe_modifier.gd` (last-in-chain measurement probe), `scripts/inspect_body_rig.gd`, `scripts/capture_body_review.gd`, `scripts/measure_gathering_frametime.gd`, `source/run_ckpt28.py` (completion marker + stderr scan), `source/compare_body_review.py`. The motion test now records foot slide and leg clamps. `source/verify_gathering_revision.py` now uses its own folder as root (it had a fixed path, so from a copy it silently tested the master). `source/save_checkpoint.py` has a revision-28 gate (dry-run passed).
- Port bundle (not a checkpoint): `C:\LocalStudio\Backups\woodland-pilot-2026-10-19-ckpt28-weight-port\` (327 files, 88,125,309 bytes, hashes verified, receipt lists every file against its checkpoint-27 hash).
- Previews: `C:\LocalStudio\Studio-Previews\2026-10-19-ckpt28-hip-torso-weight\` (6 sheets: axe/pick × wind-up/impact/follow; rows side, back three-quarter, shoulder).
- Pull request: branch `agent/pilot-ckpt-28`.

## Wins
- Pre-work backup check: checkpoint-27 ZIP sha256 matched `Archive-Receipt.json`, CRC clean, 1,023/1,023 manifest hashes matched. The isolated copy matched the manifest with 0 changed files.
- Gathering suite in weight mode: 41/41 cases, fit, input/payout and rendered motion pass with empty error logs. Contact error under 0.001 mm in both encounters, 0 reach clamps at contact and over the whole arc, 0 m attachment error, 0 leg-IK clamps, 14 debris bursts, 7 wood sounds, loop seam 0.
- Foot slide (rendered, read inside the modifier chain, while the swing is fully driven): 0.65 mm axe / 0.52 mm pick. The checkpoint-27 body slides 12.3 / 12.5 mm in the same test.
- 130-approach sweep at fixed 60 fps: pass, worst 0.019 m. The checkpoint-27 body reproduces 0.065 m. The hip drive and chest flexion bring the two worst approaches back into reach.
- Shoulder crush: upper-arm elevation from the torso axis at wind-up went from 74° to 66° (axe) and 112° to 82° (pick), and the pick elbow went from 5.6 cm above the shoulder to below it. The wind-up tool head stayed within 2.5 cm of checkpoint 27 (1.954 vs 1.970 m axe, 2.038 vs 2.061 m pick). In the shoulder close-ups the forearm no longer folds behind the head.
- The legacy switch reproduces checkpoint 27: 64 pairs against BEFORE rendered from pristine checkpoint-27 scripts, max mean pixel difference 0.72/255, probe numbers identical. The legacy motion test and legacy sweep also pass (checkpoint 27 never reran the motion test in legacy mode).
- The hips lead: at phase .28 the hips have unwound to within about 1° of rest while the chest is still about 9° open (measured).
- GPU cost of the change: none measurable. Paired runs give a weight vs legacy GPU median of 26.27 vs 26.27 ms (axe) and 29.73 vs 29.73 ms (pick). The body modifier costs about 84–86 µs CPU per frame.

## Fails
- **Collision with another session.** A parallel session had been editing the master pilot since the checkpoint-27 seal: `scripts/starter_resources.gd` moves the tree work face onto the measured bark, adds an assisted step-in and a `--work-face-legacy` switch, all also called "checkpoint 28". A jungle-ambience spec also calls itself checkpoint 28. Working in the master would have mixed both sessions' evidence, and sealing would have captured their unfinished code and clashed over `Backups\...checkpoint-28`. So **checkpoint 28 is not sealed or archived, and nothing was ported to the master.** The coordinator has been told; the order is Tyler's call.
- GPU frame time is over budget in both modes: about 26 ms (axe spot) and 30 ms (pick spot) GPU through the follow camera at 1600x900 with vsync off, against the playbook's 12 ms busy-scene budget. This is existing scene cost, not this change. The machine has the laptop RTX 4060, not the desktop target. The STATUS figure "17–19 ms GPU" was really a median wall-clock frame delta on the walk route, not GPU time.
- The impact weight reads clearly in profile but is subtle from the back three-quarter. The follow-through settle is subtle everywhere.
- The hips-before-shoulders lead is only measured; still frames cannot show it and nobody has watched it live.
- The upper arm and shoulder still bunch somewhat at the axe wind-up top (better, not solved).
- The pick wind-up now uses the same 125° shaft as the axe, so the two tools differ less at the top.
- The first tuning pass dropped the wind-up tool head 9–15 cm (a lower, less heroic chop). It was re-tuned.
- The first review framing failed (small figures, a trunk and a big leaf in front of the body, the pick crop). It was moved to `userdata` and BEFORE re-rendered from pristine code.

## What went right (process)
- Checked for concurrent edits before touching anything, found the collision, and isolated rather than overwriting someone else's unsealed work.
- BEFORE was rendered from the pristine checkpoint-27 scripts (hashes matched the manifest), with cameras and approach positions frozen in JSON before any AFTER capture.
- Measured first: a baseline probe inside the modifier chain gave the crush in numbers (112°, elbow above shoulder) before any code.
- The body runs before the arm solve, so the existing exact-contact solver absorbs the moved shoulder with no new contact code.
- Every Godot run went through a runner that requires a completion marker and an empty ERROR scan of stderr.
- Weight / legacy / weight / legacy frame-time runs, not one sample.

## What went wrong (process)
- The verify runner had a fixed path to the master. Run from a copy, it would have tested the master and reported a pass. Caught by reading it before running it.
- I wrote one small file into the master's `userdata` before deciding to isolate. It has been moved out.
- The first edit of `gathering_visual.gd` failed on indentation (the viewer showed three tabs, the file has two). Check exact bytes before scripted replacements.

## Tools and tricks
- Measurement probe as the last `SkeletonModifier3D` child: it reads the rendered pose each frame, writes nothing, and can be dropped into any test.
- Full-body review cameras: near plane = camera-to-actor distance minus 1.1 m. It clips foreground leaves and trunks without hiding the actor or the work target.
- GPU timing: `RenderingServer.viewport_set_measure_render_time(vp, true)` plus `viewport_get_measured_render_time_gpu/cpu`, with `DisplayServer.window_set_vsync_mode(VSYNC_DISABLED)` and `Engine.max_fps = 0`.
- Additive bone rotations about fixed skeleton-space axes (work direction, side, up) keep the body code independent of the rig's bone-axis conventions.

## Lessons
- Before working in a shared master folder, list files changed since the last seal; another session may be mid-change under the same checkpoint number. (promote)
- Make test runners resolve their root from their own location; a fixed path silently tests a different copy. (promote)
- Label frame-time numbers by what they measure (GPU timer vs frame delta, vsync, resolution, GPU model); a frame delta is not GPU time. (promote)
- Let the torso take part of an overhead wind-up (open, extend, lift the clavicle) instead of raising the arm further; the shoulder mesh stops crushing.

## Numbers
All measured unless marked. Backup check 1,023/1,023. Contact error under 0.001 mm (both encounters). Reach clamps 0/0. Leg clamps 0. Foot slide 0.65 / 0.52 mm (legacy 12.3 / 12.5 mm). Sweep worst 0.019 m over 130 (legacy 0.065 m). Wind-up upper-arm elevation from the torso axis 66° / 82° (was 74° / 112°; earlier inspect pass 65° / 81°). Wind-up tool head 1.954 / 2.038 m above the feet (was 1.970 / 2.061 m). Hips drop at impact about 4.6 / 5.1 cm. Legacy equivalence 0.72/255 over 64 pairs. GPU median during gathering 24.8–26.4 ms axe, 29.7–29.8 ms pick (both modes). CPU render about 2.7–3.7 ms. Body modifier 84–86 µs per frame. Verification suite 93 s. Port bundle 88,125,309 bytes / 327 files. Review images: 64 before + 64 after + 64 legacy JPEGs (67 MB with 64 comparisons) and 6 preview sheets.

## Untested / open
- **Not sealed, not archived, not on the master.** Needs Tyler/coordinator: the order between this and the other session's work-face checkpoint. After their work lands, port this bundle, rerun all gates on the master (the work-face change moves the strike points, so the numbers will change), then seal. It will be revision 28 or 29 depending on order.
- Tyler has not watched the swings live (timing of the hip lead, whether the drop reads, any pops). Live run: `Start-Pilot.cmd` from the isolated copy, or with `-- --body-legacy` to compare.
- Elbow tuck around phase .24 on the axe downswing (upper arm briefly drops to about 12° from the torso axis): measured, not judged live. It may read as a pop.
- The checkpoint-27 grip review evidence is carried forward, not re-rendered in weight mode.
- 17-target walk, day/night and audio evidence are carried forward (scenery unchanged).
- GPU over budget at the gathering spots (pre-existing). Needs its own performance pass.
- Open question 5 (representative character) still governs the grip, not this body work.

## Honest rating
6/10 against "whole-body weight with planted feet and no shoulder crush". The crush and the foot slide are fixed in numbers and visibly better, and the impact commits weight in profile. But the follow-through and hip lead are subtle or unseen, nobody has watched it live, and it is not sealed because of the collision. Real progress, not visual acceptance.
