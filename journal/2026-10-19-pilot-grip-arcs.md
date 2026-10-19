# Pilot wrist/finger grip and swing arcs (checkpoint 27) — Claude (game-designer), 2026-10-19

## Goal
Woodland pilot gathering swings should read as a real one-handed tool grip and a deliberate chop (axe) or strike (pick), not the sword-attack clip they were derived from, without losing the measured strike contact. Done = checkpoint 27 sealed with all existing checks passing, plus before/after close-ups with identical framing and an honest lookdev verdict.

Tyler's answers (via coordinator): cheap route (code only); also reshape axe and pick arcs in code; no new Blender clips; source animation library untouched; seal writes to `Docs\review\full-game-design` and `Assets\original` approved; grip may need redoing on the final character (open question 5 stays open).

## What was made
All in the PC master pilot `C:\LocalStudio\GameEngine\anima-visual-pilot` (not copied into this repo; `pilot/` here is PC-owned and refreshed by sync):
- New `scripts/gathering_grip_modifier.gd`: measures each tool's handle from its mesh, moves the handle from the knuckles to the palm base, solves a four-finger power-grip curl onto it, solves the thumb on its own opposing path; measures finger gaps inside the modifier.
- `scripts/gathering_contact_modifier.gd`: new `tool_arcs` mode drives the right arm and wrist through a per-tool arc for the whole cycle; the checkpoint-26 code is kept verbatim as `sword_clip`.
- `scripts/gathering_visual.gd`: `grip_mode` / `arc_mode` switches and a `-- --grip-legacy` command-line switch.
- Review tooling: `scripts/capture_grip_review.gd`, `scripts/inspect_grip_rig.gd`; motion test `scripts/review_gathering_motion.gd` now records grip gaps and whole-arc reach clamps; `source/save_checkpoint.py` gains a revision 27 gate.
- Checkpoint 27 archive: `C:\LocalStudio\Backups\woodland-pilot-2026-10-18-checkpoint-27\` (894,292,100 bytes, 1,023 files).
- Pull request: see branch `agent/pilot-grip-arcs`.

## Wins
- Pre-work backup check: checkpoint-26 ZIP hash matched `Archive-Receipt.json`, CRC clean, 790/790 manifest hashes matched; the live folder also matched the checkpoint-26 manifest (0 changed files).
- `verify_gathering_revision.py` suite: 41/41 resource/equipment cases, fit, input/payout, rendered motion all pass with empty error logs.
- Rendered motion (two encounters): contact error under 0.001 mm at impact, 0 reach clamps at contact and 0 over the whole arc, 0 m rendered attachment error, 14 debris bursts, 7 wood sounds, mute verified, loop seam component delta 0.
- 130-approach impact sweep at fixed 60 fps: pass, worst 0.065 m (was 0.0683 m), tolerance 0.08 m.
- Finger samples sit -1.2 mm to +5.3 mm from the handle surface (bone-axis measure, assumed 6.5 mm finger radius). At checkpoint 26 the rendered fist sat about 78° per joint and the handle visibly passed through the knuckles.
- The legacy switch reproduces checkpoint-26 captures: 36 pairs, max mean pixel difference 5.0/255, which is foliage wind and noise.
- Arcs now have one wind-up peak per cycle (the sword clip had a second, unused swing) and read as an overhead chop and strike.

## Fails
- The grip still looks loose: from outside it reads as a cupped hook, and at wind-up the hand can look open.
- Two finger or thumb stubs poke above the axe handle in the THAELUN_04 impact/follow back-of-hand views.
- Thumb opposition is weak; on the pick wind-up the thumb sits apart.
- The wind-up top crushes the reference body's shoulder/deltoid mesh and pins the elbow high.
- Torso and hips are still the sword clip at 28%; there is no weight shift.
- The impact pose is unchanged on purpose, so the impact frame looks much like checkpoint 26.
- Three grip iterations: a sequential "close until contact" solver produced a fingertip-only claw. Moving the handle and using coupled closing helped little. A fitted handle centre with natural proportions was the version kept.
- The first capture framing failed: a foreground leaf blocked the mid shot, the HUD covered the frame and the wind-up was cropped. BEFORE was re-rendered before any code change.
- `handfront` close-ups show the camera's near plane cutting the handle (a capture artefact).
- THAELUN_05 mid shots are hidden by foliage in both sets.

## What went right (process)
- BEFORE captures were frozen (cameras and approach positions in JSON) before touching code; AFTER reuses them exactly.
- The old version stayed switchable, and the switch was proven by pixel comparison.
- A grip check now gates the seal script, so revision 27+ cannot seal with bad gaps or reach clamps.
- PNG originals were moved to pilot-local `userdata/` rather than deleted, keeping the archive at 894 MB instead of about 1.2 GB.

## What went wrong (process)
- About a third of the time went on the grip solver; measuring the real hand mesh thickness first would have saved two iterations.
- Gap measurement first read pre-modifier poses: Godot restores modifier output after the frame. Checkpoint 25 had already recorded this; I re-learned it.
- Godot exited with code 0 after a GDScript parse error. Only the stderr check caught it.

## Tools and tricks
- Paused-animation captures: `animator.play(clip, 0.0)`, `advance(.2)`, `speed_scale = 0`, then `seek(t, true)` per phase. Without the zero blend the clip stays mid-blend from idle.
- Camera near plane (0.45–1.0 m) removes foreground leaves without hiding scenery.
- Hand-relative "hand" views keep framing identical for close-ups even though the hand moves between versions.
- PIL side-by-side JPEGs (quality 88) for comparisons; quality-90 JPEGs for evidence.

## Lessons
- Measure skeleton modifier results inside the modifier; Godot restores modifier output after the frame. (promote)
- Close a grip by fitting the handle to natural joint proportions; "close each joint until contact" stops on the fingertip and makes a claw. (promote)
- Freeze review cameras and test positions in a file before changing code; tests may regenerate the files you drew positions from. (promote)

## Numbers
Measured: checkpoint-26 ZIP check 790/790; checkpoint-27 ZIP check 1,023/1,023, 894,292,100 bytes; 41 cases; contact error under 0.001 mm (both encounters); reach clamps 0/0; attachment error 0 m; finger gaps -1.23 mm to +5.26 mm; thumb gap 7.8–8.8 mm (it rests on the fingers by design); sweep worst 0.065 m over 130 approaches; handle radius axe 17.1 mm, pick 25.7 mm; finger curl about 50/55/32° (axe); legacy-equivalence max mean difference 5.04/255; verification suite 93 s; seal 34 s. Grip review images: 72 before + 72 after + 72 legacy, 72 comparisons, 46 MB in evidence. No GPU frame-time run this pass: untested.

## Untested / open
- Tyler has not watched the new arcs live (timing, snap feel, readability at gameplay camera).
- No GPU frame-time measurement; the extra modifiers' per-frame cost is an untested estimate (small: about 15 bone writes and 60 distance samples per frame).
- The legacy switch was checked by pixels for close/mid views only; the motion test was not rerun in legacy mode.
- Finger contact is bone-axis vs cylinder, not skin-mesh contact.
- The 17-target walk, day/night and audio evidence are carried forward, not rerun (gameplay scenery unchanged).
- Open question 5 (representative character) still governs whether this grip survives.

## Honest rating
5/10 against "real grip and deliberate chop". The arcs are real progress (sword fling gone, chop and strike read clearly); the grip is only a small step (out of the knuckles, but loose with visible defects). Not visual acceptance.
