# Spec: hold validator skeleton (weapon handling Route B)

Date 2026-10-19. Owner: Tyler. Author: Claude (nonstop-1, queue item 5).
Status: skeleton written, **untested**. Godot was not run in this pass because another job was using the pilot. The main session runs it next.

## What it is

A headless Godot script that poses the pilot's one item set through one work cycle and checks how the tool sits in the hand. It is the first piece of the "data plus a headless validator" pipeline in `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (section "Data plus a headless validator is the cheapest reliable pipeline").

It reads only. It never writes bone poses, saves, rewards or pilot files, apart from its own evidence JSON.

## Files (in the PC visual pilot folder, `anima-visual-pilot/`)

- `scripts/validate_holds.gd`: the validator (extends SceneTree).
- `scripts/hold_probe_modifier.gd`: test-only SkeletonModifier3D. The validator adds it as the last child of the rig, so it runs after every pilot modifier and copies the rendered RightHand (and LeftHand) world transform. Godot restores modifier output after the frame, so the pose must be read inside a modifier. This is the same pattern as `wrist_probe_modifier.gd`.

No existing pilot file was changed. The probe is added at run time, not registered anywhere.

## Set-up

Same as `check_wrist.gd`:
- Cases: the catalogue axe at `PILOT_THAELUN_03` and the pick at `PILOT_VEYRITE_02`.
- Each case starts at an approach point, then steps to the assisted stance (`assist_stance_for`) from the work face. If either working-surface lookup comes back empty, the case ends with `case_failed` instead of a script error.
- `update_work` starts the work action, the animator is paused, and each sample seeks the work clip and sets `work.clock` to the same phase in the second cycle, so the contact modifier's drive weight is fully on.
- It samples N even frames per cycle (default 24, `--hold-frames`) plus two approach frames just before impact (`T_IMPACT - 0.001` and `T_IMPACT`). All frames are posed in phase order. The first pose waits 6 process frames and the rest wait 3.

## Threshold labels

OQ 23 covers three values only: off hand 4 cm before IK, edge 35 deg on strikes, blade 60 deg of up in carry. Only those carry the label **PROVISIONAL (OQ 23)**. The other numbers are provisional starting values from the research report or the queue item. They are labelled "PROVISIONAL starting value ... not covered by OQ 23" in the script and in the evidence JSON. Two checks are sanity checks with no tuned threshold.

## What it checks (gating)

Every frame:
1. **Probe fresh** (sanity check). The probe ran during the pose, so the reading is not stale.
2. **Grip seat.** Distance from the tool's grip point to the RightHand palm seat point, measured in the palm plane. Pass if it is 0.015 m or less. Provisional starting value (report Card 1, field 9, check a), not in OQ 23.
   - **Grip point** (first match wins): the item's `Grip_Main` marker; else the handle centre the pilot's grip fit solved (`gathering_grip_modifier.gd` `handles[family].centre`, which sits on the handle axis at the knuckles' cross-section); else `measure_handle`'s `centre_tool` (grip legacy mode); else the tool origin. The evidence records which one was used (`grip_source`).
   - **Departure from the queue wording.** The queue item said "tool-local origin". The pilot's grip fit does not put the origin on the handle: it sets `root.position = centre - root.basis * centre_tool`. For the axe `centre_tool.x` is about -0.041 m after the checkpoint-29 turn (pick: about -0.006 m), read from the GLB vertices with the fit's own filter. Measuring the raw origin would fail the axe by about 4-5 cm because of where the mesh origin sits, not because of the hold. The raw origin offset is still recorded as `tool_origin_lateral_m` (info only). Once items are re-exported with origin = main-hand grip (OQ 20), the two should agree.
   - Palm seat point: 0.8 of the way from the hand bone origin to the centre of the four finger proximal rest origins. This is the centroid of those five points, close to where a power-grip handle crosses the palm. It is a definition, not a tuned value.
   - The full distance (`grip_seat_m`) and the part along the palm normal (`grip_standoff_m`, which is handle radius plus palm thickness) are recorded too. The standoff is not gated, because a handle always stands off the palm.
3. **Palm side** (sanity check). The standoff must be 0 or more, so the handle is on the palm side and not the back of the hand.
4. **Handle axis.** The angle between tool +Y and the fist axis (index knuckle minus little knuckle) must be 15 deg or less. Provisional starting value (Card 1, field 9, check b), not in OQ 23. The angle to the palm plane is also recorded, but not gated.
5. **Tip above floor.** The strike point's height above the terrain under it (`scene.height_at(x, z)`) must be 0 m or more. Provisional starting value from the queue item, not in OQ 23. The report's table starts at 0.02 m.
   - Strike points are copied from `gathering_contact_modifier.gd`: AXE `(0.115, 0.44, 0)`, PICK `(0.254, 0.50, 0)`. If an item has a strike marker named as in the item 4 format (`Edge` for the axe, `Tip` for the pick), that marker is used instead. The pilot's tool GLBs have one node each today, so the hard-coded points are used.

Impact frames (phase `T_IMPACT` to `T_HOLD - 0.01`, as in `check_wrist.gd`):

6. **Edge strike.** 35 deg or less. **PROVISIONAL (OQ 23).**
   - Default `--edge-ref velocity`: the 3D angle between the edge (tool +X) and the strike direction.
   - `--edge-ref face`: the edge's **yaw** against the face direction (both flattened). Pitch is left out and recorded on its own, because both pilot tools strike downward and a 3D angle against a flat direction counts that pitch as error.
   - Strike direction: the strike point's world motion over the last 0.001 of the cycle before impact. The hand holds still from `T_IMPACT` to `T_HOLD`, so velocity on the impact frames themselves is zero. This is a chord, not a tangent. The late wrist snap still turns the tool about 4-5 deg over that step (about 25 deg over the earlier 0.005), so the chord lags the impact tangent by about half the turn. The turn is recorded per case as `info.approach_tool_turn_deg`.
   - For the pilot's procedural arc this angle is mostly set by the strike point's offset from the shaft, roughly atan(tip.x / tip.y). It is not an independent measure of swing quality.

## Info only (never gating)

- `edge_to_face_3d_deg`: 3D edge vs the flattened face direction. This is the same measure as `blade_into_face_deg` in `wrist_probe_modifier.gd`, kept as a cross-check. The pick cannot read below its pitch (about 59.7 deg today).
- `edge_yaw_to_face_deg`, `edge_yaw_to_front_deg`, `edge_pitch_down_deg`. Yaw is not recorded when the edge is within about 10 deg of vertical.
- `edge_yaw_to_front` summary against 60 deg: the report's "edge within 60 deg of character front at impact" row. It is not in queue item 5 or OQ 23, so it stays info only until Tyler rules. It is not OQ 23's carry 60 deg.
- `tool_origin_lateral_m`, `attachment_error_m`, `approach_tool_turn_deg`, `handle_radius_m`, `rig_scale` and `rest_hash_md5`.

Info summaries report `within_limit` and `frames_over_limit`, never `passed`, and write no `_pass` flags on rows. So an info value over its limit never looks like a failed gate.

## Edge reference: needs Tyler (OQ 23)

The queue item said "edge angle to the face direction, 35 deg". The report defines the 35 deg rule as "edge within 35 deg of blade velocity". The default is velocity; `--edge-ref face` switches the gate to face yaw.

Current evidence: `evidence/wrist-check-nonstop1.json` as written 2026-10-19 21:25 local. The other job may rewrite this file.

- Axe: edge vs face in 3D 44.5 deg, pitch down 42.8 deg, so yaw vs face about 13.8 deg (derived).
- Pick: edge vs face in 3D 61.1 deg, pitch down 59.7 deg, so yaw vs face about 16.7 deg (derived).

Almost all of the 3D angle is pitch: both tools come down onto the face. In yaw, both edges are well inside 35 deg of the face. So a face rule only fails these tools if it is measured in 3D. The 56.7 deg pick figure in the first draft of this spec came from an earlier run (`evidence/wrist-check-nonstop-phi35.json`, 21:05).

The choice for Tyler is therefore not "pass or fail the reviewed tools". It is which reference the 35 deg rule means: blade velocity (report) or face yaw (queue wording). Both are likely to pass today; neither is measured yet.

## Thresholds

Gating:
- Grip seat, palm plane: 0.015 m or less. Provisional, not OQ 23 (report Card 1, field 9, check a).
- Handle axis vs fist axis: 15 deg or less. Provisional, not OQ 23 (Card 1, field 9, check b).
- Tip above floor: 0 m or more. Provisional, not OQ 23 (queue item 5; the report says 0.02 m).
- Edge strike: 35 deg or less. PROVISIONAL (OQ 23) (OQ 23; report validator table).

Info only:
- Edge yaw vs front: 60 deg or less. Provisional, not OQ 23 (report validator table).

Recorded, not used yet:
- Off hand before IK: 0.04 m. PROVISIONAL (OQ 23).
- Carry blade up: dot 0.5 (60 deg). PROVISIONAL (OQ 23).
- Socket to `Grip_Main`: under 0.01 m. Provisional, not OQ 23 (report validator table).

The evidence JSON repeats every threshold with its value, label, source and use.

## How to run (from the pilot folder)

```
python -I source/run_ckpt28.py hold-validator-first-run HOLD_VALIDATOR_DONE -- --script res://scripts/validate_holds.gd -- --hold-prefix first
```

Optional arguments go after `--hold-prefix`: `--hold-frames 48`, `--edge-ref face`, `--hold-strict`.

The runner finds Godot from `GODOT_CONSOLE` or the WinGet install under `%LOCALAPPDATA%`. It fails on a non-zero exit, any `ERROR` line on stderr, or a missing marker. The validator exits 0 even when a check fails, so tuning runs do not look like crashes. `--hold-strict` makes it exit 1 on any gating failure, for later CI use.

## Output

- `evidence/hold-validator-<prefix>.json` contains:
  - top level: `thresholds` (value, label, source, use), `definitions`, `skipped`, `palm_frame_hand_space`, `rest_hash_md5`, `rig_scale`, `approach_dphase` and `passed`;
  - for each case: `family`, `stance_m`, positions, `grip_local` and `grip_source`, `tip_local` and `tip_source`, `strike_direction`, `rows`, `checks`, `info` and `passed`;
  - `rows`: one per frame, each with `phase`, `kind`, `impact`, every measured value, and a `<key>_pass` flag for **gating** checks only;
  - `checks`: each gating check with rule, limit, label, frames checked, frames failed, worst value and `passed`;
  - `info`: the info summaries (`within_limit`, `frames_over_limit`), `approach_tool_turn_deg` (-1 if the approach frames were missing), and a note if no strike direction was measured.
- stdout gets one line per case in the form `HOLD <family> <node> <check>=pass|FAIL(<worst value>) ...` for the gating checks (or `case_failed: <reason>`), then `HOLD_VALIDATOR_DONE prefix=<name> passed=<bool> edge_ref=<ref>`.
- The runner logs go to `evidence/hold-validator-first-run.log` and `-errors.log`.

## What to expect on the first run (predictions, not results)

- The grip values should be the same on every frame, because the tool is rigid on a BoneAttachment3D.
- `grip_lateral_m` (fitted handle centre): unknown. A rough rest-data estimate puts the wrist-to-knuckle part near 0.6 cm; the part along the shaft is not estimated. `tool_origin_lateral_m` should read about 4-5 cm for the axe and much less for the pick.
- `handle_to_fist_deg` should be about 0, because `_align_grip` sets tool +Y to the index-minus-little axis.
- `edge_to_face_3d_deg` on impact frames should be close to 44.5 (axe) and 61.1 (pick), matching `check_wrist.gd` if that file has not changed. The pick should read at or above its pitch, about 59.7.
- `edge_yaw_to_face_deg` should be about 14 (axe) and 17 (pick).
- `edge_to_strike_deg`: roughly 15 (axe) and 27 (pick) from the strike-point offset, a few degrees lower from chord lag. Not measured.
- The axe strike point should be about 1.1 m above the ground. The pick height is unknown.

## Untested, and why

Nothing here has run. Godot was not started in this pass, by instruction, because another job was using the pilot. Unknowns:
- whether the script parses in Godot 4.7.2 (only a rough bracket, tab and name lint was run in Python);
- whether the probe runs headless;
- whether the grip seat passes with the fitted handle centre and this palm-seat definition;
- the edge-vs-strike numbers and the approach turn;
- the pick tip height.

## What it does not check

- The off hand. The pilot is one-handed (`gathering_visual.gd`, off hand free).
- Blade up in carry, idle or guard. The pilot shows tools only while working.
- Socket seat and rest-hash compare. Both need the socket table from queue item 4.
- Body intersection, sheath swap, the per-item card rules (length, marker presence, hit bounds), more than one work clip, other stances or approaches, and left-handed mirroring.
- Whether the swing looks good. A passing run is not a close-up review.

## Where queue item 4 plugs in (TODOs in the script)

Item 4's format is `docs/specs/2026-10-19-weapon-marker-socket-format.md`. Marker names here follow it.
- `_socket_for(family)`: load the socket table (`anima.socket_table`) and return the hand-local socket and its stored rest hash. Then gate "socket to `Grip_Main` under 0.01 m" per frame and compare the rest hash.
- `_grip_local`: already reads `Grip_Main` if the item has it. After re-export, add a check that `Grip_Main`, the origin and the fitted handle centre agree.
- `_marker_local`: already reads `Edge` (axe) or `Tip` (pick). Add `Grip_Off`, `Butt` and `Head_Top` the same way. `Butt` and `Head_Top` extend the floor check to both ends of the item.
- `EDGE_LOCAL`: the pilot's tools use +X for the edge. The provisional axis rule (OQ 20) puts it on +Z, so take the edge direction from the item JSON once tools are re-exported.
- `_rest_hash`: a placeholder md5 of six right-hand rests. Switch to the format's `sha256-rest-v1` once that recipe is written; the item 4 spec lists it as still open.

## API assumptions not confirmed by running

- A SkeletonModifier3D added at run time as the last rig child runs after the pilot's modifiers and sees the final pose. `check_wrist.gd` relies on the same thing.
- BoneAttachment3D follows the modified pose (this only affects the info-only `attachment_error_m`).
- `scene.height_at` takes world x and z. The pilot scene sits at the origin.
- The rig is at scale 1, so distances are in metres. `rig_scale` is recorded to confirm this.
- `grip_modifier.handles[family]["centre"]` is in RightHand space and `tool.transform` is hand-local, so `tool.transform.affine_inverse() * centre` is the tool-local handle centre.
- Calling the static `measure_handle` through the grip modifier instance works at run time. It is only reached in grip legacy mode.
- `Basis.get_rotation_quaternion()` and `Quaternion.get_angle()` behave as documented; angles over 180 deg are folded back.
