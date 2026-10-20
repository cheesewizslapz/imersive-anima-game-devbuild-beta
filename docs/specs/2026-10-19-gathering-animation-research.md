# Research: gathering animations (one swing, data tables, small IK)
Date 2026-10-19. Source: research brief Tyler pasted into the Claude Code session (outside researchers; sources listed in that brief). Status: reference, not canon. Every frame, hit-stop, particle and sound number below is the researchers' **estimate**, not a fact; replace it with a measured number from the pilot.

## Main point
The hard part is agreement, not realism: where the player stands vs where the tool lands, the animation vs the result timer, gather speed vs clip length. Mismatches there are what players notice.

## Ladder (cheap to expensive)
1. One swing per tool + a "stand here, face there" stance point per node + script parks the body there + hit event + timing in data. **Start here.**
2. 2–3 height variants (high/mid/low) + slide/turn during the wind-up.
3. Small hand IK for a few frames around impact. Large corrections look like a punch.
4. Full warp windows. 5. Mocap. Both overbuilding for now.

## How it applies to the pilot (checkpoint 32)
- Our "punch" was exactly the brief's diagnosis "stance too far from the target": at 0.82 m the arm and handle had to sit in one straight line to reach the bark. Checkpoint 32 moved the axe stance to 0.56 m (rung 1 stance point) and keeps the code IK small.
- Our result timer already owns payouts (10 s transaction); the swing never grants rewards. Matches the brief's "server/timer owns the result".
- Checkpoint 33 (impacts + mining sound) should use the brief's estimates as starting values to test:
  - hit-stop: 0.03–0.06 s ordinary hit, 0.08–0.14 s final hit; pause only the player and node animation speed, not world time scale.
  - wood: 8–20 chips, 0.6–1.2 s; axe holds in the wood, eases out over 80–120 ms.
  - stone: 6–15 fragments + 2–5 sparks, 0.15–0.3 s; pick rebounds fast.
  - sound: impact + material body + tail; pitch variation about 1.06–1.12; 4–8 variants per event, AudioStreamRandomizer with no-repeat.
  - tint-flash the tree or rock, never the whole screen; at most 3 flashes per second; sliders for shake, hit-stop, flash, particles.
- Gather-feel checklist: cancel on the last hit, on movement and on leaving the node; scale the animation rate with gather speed; never queue gather animations; holding must be at least as fast as tapping; one cleanup function for every way a gather ends.

## Lock-in choices worth making early (for the main game, not the pilot)
Godot humanoid BoneMap on every character and clip; stable ID numbers for tools, resources and actions; the server owns progress and yield; tools as socket attachments; gather records in data with a fallback chain; reserved empty `posture`/`socket`/`ik_hand_targets` fields.

## Godot-specific traps reported
- TwoBoneIK3D with target and pole on the same node does nothing; one thread reports the arm swinging backward when another solver bends the spine.
- Upper-body filtered clips can still twist the legs (children inherit the rotated parent).
- Method-track effects can stay on after an interrupt (reset tracks only run on a normal finish).
- Mixamo bakes bone roll per clip (hand orientation off by up to ~130°); fix with BoneMap + Rest Fixer, with care.
- GPUParticles3D allocates its full `amount` regardless of `amount_ratio`.

## Licences noted (recheck before use)
Mixamo: commercial OK, no raw redistribution. Quaternius UAL: CC0 for the free part, no gathering clips. Freesound: per file (CC0 / CC-BY / CC-BY-NC). Kenney: CC0, check each pack. Sonniss GDC: commercial OK, no redistribution.
