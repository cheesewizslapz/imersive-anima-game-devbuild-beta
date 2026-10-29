# Continue the current woodland art pilot

Latest saved revision: **31** (assisted step-in + chopping stance). Revision 32 (wrist) built and gated, not sealed., 19 October 2026, America/Regina. Tyler authorized continuing the bounded pilot without routine confirmation and saving for Claude before credits end. Continue `C:\LocalStudio\GameEngine\anima-visual-pilot`; do not make a competing project. Main game, campaign work, existing saves and other creature sources remain protected.

## Checkpoint 31 — sealed: assisted approach + chopping stance

**Correction:** checkpoints 28–30 records say "holding Use walks the player into reach and faces the trunk". That was never implemented (only the `assist_enabled` / `ASSIST_MAX_DISTANCE` flags existed; nothing moved the player). It is implemented now:
- `scripts/player.gd`: `assist_to()` / `assist_cancel()`; short step at up to 2.5 m/s, faces the work face on arrival, any WASD cancels, gives up after 1.2 s if blocked.
- `scripts/starter_resources.gd` `_assist()`: while Use is held beside a selected node, steps the player to the chopping stance (`ASSIST_STANCE` 0.82 m feet-to-face for trees, 0.72 m default), once per press. The work timer still waits for the step ("settling"); the step never grants work.
- The step-back stance lets the arm extend at impact (`evidence/swing-strip/compare_ckpt29_30_31_side.jpg`): clear improvement over checkpoint 30's bent "punch" elbow.

Gates (`Tools\Run-Ckpt31.cmd`, log `evidence/ckpt31-gates.txt`): new `scripts/check_assist.gd` passes (64/64 starts from 1.6 m at 8 angles per tree, slowest start 0.62 s, stance within 3.7 cm, movement key cancels); sweep 137 worst 0.0024 m; facing 0/103 backwards; bark review gap 0.000005 m, walking away never pays; strip captured with `--strip-stance`.
**Input-test failure — real cause found (not a focus flake):** the clean rerun failed again on PILOT_VEYRITE_02 with E held but progress 0. `review_gathering_input.gd` pins the player with physics off; the assist step and its 1.2 s give-up lived only in `player._physics_process`, so once the step started from outside the 0.72 m band, work waited in "settling" forever. Fixes: `starter_resources.gd` bounds settling with its own clock (`ASSIST_SETTLE_MAX_MS` 1200, so a paused/physics-off player can never stall work); the input test disables the assist for its pinned-player routing check (the step is covered by `check_assist.gd` with physics running) and now records `window_focused` and `last_block_at_3s`. All gates rerun clean (`evidence/ckpt31-gates.txt`). Seal block asserts `evidence/assist-check.json`.
Compare: `evidence/swing-strip/compare_ckpt30_vs_ckpt31_{side,frontq}.jpg`, `keyframes_ckpt30_vs_ckpt31.jpg`. Verdict: arm extends at impact (progress); wrist still punch-like; front-quarter camera is blocked by the trunk at impact.

**Checkpoint 32 (wrist) — BUILT and gated 19 Oct, NOT sealed (Tyler has not watched it live):**
- `gathering_contact_modifier.gd` `wrist_style="natural"` (legacy: `-- --wrist-legacy`, checked identical to before, max diff 0): elbow follows the hand's rotation; hand twist handed to the forearm roll (contact unchanged); away from contact the hand is posed against the forearm (neutral + 20 deg radial cock) and the forearm roll aims the shaft along the old vertical arc; contact rotation blends in on the downswing. Axe swings in a tilted plane (`AXE_PLANE` 45/30, reach-stepped to 56/45).
- Real cause of the punch: at 0.82 m the arm (0.49 m) plus axe (0.45 m) only reached the face in one straight line. Axe stance now 0.56 m (`starter_resources.gd` `ASSIST_STANCE`, tests read `assist_stance_for()`).
- Wrist probe (`evidence/wrist-check-ckpt32.json`): axe impact flex 4 / ulnar 17 / twist 1 (was -65 / 72 / -5), handle-to-forearm 58 deg (was 33), blade 44 deg into the face (was 74). Pick impact still 50 deg wrist extension.
- Gates (`Tools\Run-Ckpt32.cmd`, `evidence/ckpt32-gates.txt`): all pass. Bark review needed one rerun (stopped without its marker, no errors); input test failed once with the window unfocused, then passed. Motion test now disables the assist (fixed spot is outside the 0.56 m band) and records progress, blocks and focus.
- Pictures: `evidence/swing-strip/compare_ckpt31_vs_ckpt32_{side,rearq,frontq}.jpg`, `keyframes_ckpt31_vs_ckpt32.jpg`, `closeup_impact_ckpt31_vs_ckpt32.jpg` (new unblocked `rearq` camera).
- Open: forearm twist at the wind-up top up to ~170 deg vs rest (near the end of a real arm's range); forearm-to-bark clearance not measured; fingers unchanged. To seal: add a revision-32 block to `source/save_checkpoint.py`.

**Checkpoint 32 original notes (diagnosis before the build):**
- Diagnosis (code + `keyframes_ckpt30_vs_ckpt31.jpg`): `_tool_basis()` keeps shaft and blade in a *vertical* plane through `forward`; at `IMPACT_PHI` 16° the shaft points almost straight at the trunk and the blade faces *down* (overhead log-split orientation). On a standing trunk the hand can only hold that with the handle in line with the forearm = the punch look. The 35° yaw turns the plane but never tilts it, so the blade still faces down. The hand rotation is copied from the tool with no wrist limit; forearm roll is left to `_aim()`'s shortest arc, so any twist lands in the wrist joint.
- Plan: generalise the plane — e1 = -side·cosψ + forward·sinψ, e2 = -(forward·cosψ + side·sinψ)·cosτ + UP·sinτ (ψ=90°, τ=90° reproduces today exactly → `-- --wrist-legacy`). Target a diagonal chop: shaft across the face, blade into the bark angled ~30–45° down, wrist cocked (radial) at the top, snapped (ulnar) at contact; reach-limited search from the ideal toward legacy, chosen once per action like the yaw. Then hand the hand's twist to the forearm (roll the lower arm about elbow→wrist so the hand world pose — and contact — is unchanged). Pick: measure first, may keep its overhead plane.
- New, untested: `scripts/wrist_probe_modifier.gd` (test-only, last in chain: flexion, ulnar, twist, handle-to-forearm angle, blade vs face) and `scripts/check_wrist.gd` (`-- --wrist-prefix <name>`, axe THAELUN_03 + pick VEYRITE_02 at stance → `evidence/wrist-check-<name>.json`). Run it first as `before` (via `source/run_ckpt28.py wrist-before WRIST_CHECK_DONE -- --script res://scripts/check_wrist.gd -- --wrist-prefix before`).
- Add an unblocked front camera to the strip (the front-quarter one is hidden by the trunk at impact); keep the old one.
- Then step 3 (impacts + mining sound) and step 4 (GPU breakdown first, no changes before reporting). Pre-edit backups: `C:\LocalStudio\Backups\woodland-pilot-2026-10-19-pre-edit-ckpt31-35\`.

**Original brief — the wrist (Tyler: "the wrist is messed up"):** at impact the hand is flexed down/turned like a punch instead of a gripping wrist that snaps through. Check `_tool_basis()` / `IMPACT_PHI` and the cock/snap timing in `gathering_contact_modifier.gd`, the side-angled `tool_fwd`, and the grip modifier's hand frame. Compare in the 12-frame strip (`scripts/capture_swing_strip.gd -- --strip-prefix <name> --strip-stance`).

**Then — material-specific impacts (Tyler: "still no mining sound; bigger effects when the axe and pick touch the material; they can't be the same, be realistic"):**
- Sound: no pick/stone sound exists yet. Already on disk, CC0 (no download needed): `C:\LocalStudio\Assets\THIRDPARTY\kenney\impact-sounds\Audio\` — `impactMining_000-004.ogg` for the pick, `impactWood_heavy_000-004.ogg` (+ current `assets/audio/wood_chop_cc0.ogg`) for the axe. Copy into the pilot, play through an AudioStreamRandomizer per material (random pitch/volume, no repeats), log in `studio/ASSET-LICENCES.md`. Research for layering/loudness: Project doc `research/2026-10-19-alien-jungle-soundscape.md`.
- Wood (axe): bigger chip spray thrown along the blade's exit direction, bark dust, a cut notch on the trunk that deepens each hit, a brief axe "bite" (head sticks for a few frames, then pulls out), small leaf/trunk shudder, short hit-stop and tiny camera shake.
- Stone (pick): bright short sparks, grey grit puff, fewer heavier rock chips, a scratch/crack mark on the rock, sharper and shorter hit-stop, the pick rebounds harder (stone doesn't give), higher clink + crunch.
- Every effect switchable and scaled by a settings value (reduce motion); prove each with before/after captures and an audio-signal check per material.

**Rule learned today:** contact is not correctness, and a note saying something works is not proof — check the code or the picture.

## Checkpoint 30 — swing-style arm (Tyler: "make it a nice chop")

`gathering_contact_modifier.gd` `arm_style="swing"` (legacy `-- --arm-legacy`): curved hand path around the shoulder, phase-dependent elbow hint (up/out at wind-up, down/out at impact, slightly off the ribs), axe wind-up `AXE_WINDUP_SWING` out and back, axe impact angled in from the working side up to 35° (reach-limited, chosen once per action). Strip capture `scripts/capture_swing_strip.gd`; compare `evidence/swing-strip/compare_ckpt29_vs_ckpt30_*.jpg`; gates `Tools\Run-Ckpt30-Arm.cmd`. Verdict: wind-up and path clearly better; impact elbow still bent (stands ~0.85m away). **Next: stand a step further back for the axe so the arm extends.**

## Checkpoint 29 — axe facing fix (Tyler: "the axe is backwards")

The catalogue axe's cutting edge is on model -X but the strike point (`tip`) and arc solve in `gathering_contact_modifier.gd` treat tool +X as the blade, so every checkpoint up to 28 hit the tree with the back of the head. `gathering_visual.gd` now turns the axe mesh 180° about its shaft at load (legacy: `-- --axe-facing-legacy`). New gate `scripts/check_tool_facing.gd` finds the edge from the mesh itself and requires it nearer the work face than the back at impact: checkpoint-28 facing 103/103 backwards, fixed 0/103. All other gates rerun (`Tools\Run-Ckpt29-Gates.cmd`, log `evidence/ckpt29-gates.txt`): base pass, sweep 137 worst 0.0024m, bark review gap 0.000005m. **Rule: contact is not correctness — always check which part of the tool meets the target.**

 (weight + bark work face, combined)

Sealed 19 Oct 18:00 in `C:\LocalStudio\Backups\woodland-pilot-2026-10-18-checkpoint-28\` (1,502 files, hashes and CRC verified). Two pieces, tested together on this master folder:
1. **Hip/torso weight** (section below), ported from the isolated copy (backup of replaced master files: `Backups\woodland-pilot-2026-10-19-master-before-weight-port\`).
2. **Bark work face + assisted approach** (Tyler's playtest): `scripts/starter_resources.gd` puts the work face, collision, band and stump on the measured bark of the leaning trunks; on slopes the strike section follows the player's waist height (`_strike_section`, 0.6–1.6m; flat ground unchanged); holding Use walks the player the last short distance into reach and faces the trunk (never grants work). Legacy: `-- --work-face-legacy`.

Combined gates (`C:\LocalStudio\Tools\Run-Ckpt28-Gates.cmd`, log `evidence/ckpt28-combined-gates.txt`): 41 cases, fit, input/payout, motion pass; sweep 137 approaches worst 0.054m (first combined run failed 0.113m on downhill THAELUN_04 approaches → slope fix); tool-to-bark gap 0.205m → 0.000005m; walking away never progresses or pays; facing up to 2.7° off the strike point; body review 64 shots passed. Seal script now accepts ≥130 sweep approaches from revision 28 and adds bark/interrupt asserts.

Known gaps: body-review side-by-side JPGs were not regenerated on the combined state (`compare_body_review.py` needs the before PNGs, which stayed in the isolated copy); GPU 26–30ms at gathering spots (scene cost); not watched live by Tyler; grip problems from checkpoint 27 still open (finger stubs, weak thumb).

## Checkpoint 28 — hip and torso weight (Tyler: carries over to any final character)

Body: `scripts/gathering_body_modifier.gd` runs after the animation and before the arm arc: hips load back/down on the wind-up, drive forward/down into impact with the hips unwinding before the chest, then settle; the torso opens/extends and the working clavicle lifts on the wind-up; the head holds the gaze; leg IK pins both feet to the pose locked when the action starts. In weight mode the work clip torso/clavicle are idle (no sword-clip torso). The arm arc wind-up rides the torso and sits lower. Switch: `body_mode` in `scripts/gathering_visual.gd`, or run with `-- --body-legacy` for checkpoint 27 exactly (pixel-checked, `evidence/body-review-legacy-equivalence.json`).

Tests: 41 cases, fit, input/payout, both rendered encounters (contact under 0.001mm, 0 reach clamps, foot slide under 1mm vs 12mm before, 0 leg clamps), 130-approach sweep at fixed 60fps worst 0.019m (was 0.065m). Review: `scripts/capture_body_review.gd` (cameras and approaches frozen in `evidence/body-review-before.json`), 64 comparisons in `evidence/body-review/compare/`; measurement probe `scripts/body_probe_modifier.gd`; `scripts/inspect_body_rig.gd`; GPU timing `scripts/measure_gathering_frametime.gd`; runner `source/run_ckpt28.py` (completion marker + stderr scan). PNG originals in pilot-local `userdata/ckpt28-weight/`.

Honest verdict (`source/gathering-motion-review.json` > checkpoint_28): shoulder crush clearly reduced; impact weight readable in profile; follow-through subtle; hip lead measured, not watched live. GPU frame time at gathering spots is ~26-30ms on this laptop RTX 4060 in both modes (over the 12ms budget; scene cost, not this change).

## Checkpoint 27 — grip and swing arcs (Tyler: cheap route, code only)

Right hand: `scripts/gathering_grip_modifier.gd` (runs after animation and after the contact modifier) measures each tool's handle from its mesh (axe radius 1.71cm, pick 2.57cm), moves the handle from the knuckles to the palm base, solves a four-finger power-grip curl onto it and solves the thumb on its own opposing path. Arm: `scripts/gathering_contact_modifier.gd` `tool_arcs` drives a per-tool arc for the whole 1.45s cycle (wind-up top phase .21, wrist cock to .25, accelerating downswing with late wrist snap, unchanged checkpoint-26 impact orientation held .31–.40, rebound .47, recovery). Switches: `grip_mode`/`arc_mode` in `scripts/gathering_visual.gd`, or run with `-- --grip-legacy` to restore checkpoint 26 exactly (pixel-checked, `evidence/grip-review-legacy-equivalence.json`).

Tests rerun: 41 cases, fit, input/payout, both rendered encounters (contact under 0.001mm, 0 reach clamps across the whole arc, 0m attachment error, finger samples -1.2mm to +5.3mm from the handle surface, bone-axis measure with an assumed 6.5mm finger radius), and the 130-approach sweep at fixed 60fps (worst 0.065m). Review: `scripts/capture_grip_review.gd`; 72 before/after pairs in `evidence/grip-review/compare/` (six worst approaches, wind-up/impact/follow, close/mid/hand/handfront). PNG originals are in pilot-local `userdata/grip-review-png-originals` (not archived).

Honest verdict (`source/gathering-motion-review.json` > checkpoint_27): the arcs clearly read as chop/strike instead of the sword fling, and the handle no longer passes through the knuckles. Still wrong: loose cupped finger wrap, two finger/thumb stubs above the axe handle at impact, weak thumb opposition, shoulder crush and cramped elbow at the wind-up top, torso still sword-derived, impact pose unchanged. Grip tuning is on the grey reference body and may need redoing on the final character (open question 5). Not watched live by Tyler.

## Latest verified continuation — checkpoints 25–26

Six low foliage clumps now bend down around resource working areas without moving their XZ anchors or changing canopy placement. Quiet CC0 positional wood-hit audio is timed to confirmed single-hand strikes and obeys M mute. Render-time tool attachment checks replace the old timing diagnostic.

Refreshed 41 resource/equipment/save cases, 84 fit samples per resource, actual input/payout review and both gathering encounters with six phase captures. Confirmed strike contact under 3cm in tested encounters; rendered hand attachment origin error 0m at captured phases, 14 debris bursts, 7 wood sound plays and nonzero captured work audio with M-mute verification. Full 17-target GPU walk/save, day/ambience signal and night were refreshed for the lowered foliage; subsequent wood-audio lifecycle passed the focused input/motion runs. Tree/native, deliberate camera and headless route reports retain earlier coverage. No player visual or listening acceptance.

Budget snapshot: ordinary weekly usage exhausted; credits were 13.49121 at the last account check during this pass. This is a dated snapshot, not a claim about the balance when Claude reads this. Preserve the current sources and archive before further work.

## Final independent check

Independent impact-pose sweep checks 130 clear, fitted approaches across all 11 starter resources. No gameplay or scenery change since checkpoint 25; per-node worst positions are recorded for further polish.

The headless sweep passed an 8cm target tolerance, with worst measured error 0.0683m. This is one impact phase, not rendered motion or every-angle player approval. Checkpoint-25 evidence remains: 41 resource/equipment cases, two rendered gathering encounters under 3cm, rendered attachment checks, real input/payouts, work sound signal/mute checks, 17-target GPU walk/save and refreshed day/night.

Read `evidence/gathering-approach-sweep.json` for per-node worst positions and the exact evidence boundary. Use the worst approaches for the next rendered checks. The high quality bar is not yet met; do not call this final player animation, a finished character or the campaign beta.

## Start here

Use `Start-Pilot.cmd` / `Import-Pilot.cmd` and the current Godot installation recorded in those launchers. The isolated homestead/forest scene is a working art pilot, not a final visual acceptance or campaign beta. The full approved design remains in `C:\LocalStudio\Docs\review\full-game-design`; it must not be redesigned while finishing this pilot.

Current tools: smaller CC0 catalogue axe (65cm) and pick (75cm), with retained UV/PBR maps under a temporary Veyrite reskin. Fishing rod (1.7m) is staged only. User explicitly required single-handed animation. Runtime uses the right hand only, free left hand and planted legs. The rejected long two-hand study and untouched imported animation sources are preserved.

Checkpoint 24 adds close-range work gating, a right-arm contact modifier after animation, a closed loop return and six tiny wood/mineral shards per confirmed impact. Selection remains 2.8m; work requires the chest-to-face distance within .95m. The prompt asks you to step closer. Wood targets the collision-cylinder working face, ore raycasts the host rock. No tool swing, debris or render callback grants resources or XP; the original finite 10s transaction owns rewards.

Controls: WASD/mouse; Shift run; E remappable Use; Tools / profession gear button owns axe/pick slots and automatically picks the matching equipped tool. Digits 1–0, minus/equal stay reserved for 12 combat slots, with the second 12-slot design preserved. Combat requests cancel work without changing equipment. F6 pilot save / F9 load; F5 remains reserved for party targeting. N day/night study; M ambience mute. Original saves are not used by this pilot.

## Verification and next work

41 deterministic resource/equipment/save/cancel cases; 84 capsule/visibility/reach samples per node with at least one valid approach for all 11 nodes; actual Forward+ key-routing/payout and six motion captures. Tested contact error 0.0247m, no arm reach clamps, 14 cosmetic bursts. These are two captured resource encounters, not manual animation approval or every-angle runtime acceptance. Prior terrain/route/day/night evidence is carried forward from checkpoint 22, not rerun.

Read `source/gathering-motion-review.json` for rejected attempts and honest reference-viewing limits. Test scripts: `source/verify_gathering_revision.py`, `scripts/inspect_starter_fit.gd`, `scripts/review_gathering_motion.gd`. The motion script checks target distances and actual payouts, not artistic quality. Reference screenshots are in evidence/woodcutting_motion_* and mining_motion_*. Use them with a live playthrough, not alone.

Next: Tyler watches the checkpoint-28 swings live (weight vs `-- --body-legacy`); then the GPU frame-time budget at the gathering spots; then (after open question 5) grip. Earlier note: Tyler watches the checkpoint-27 arcs live (Start-Pilot.cmd) and judges timing/snap; then tighten the finger wrap, fix the axe finger stubs and thumb opposition, and the wind-up shoulder; torso/hip weight shift for chop and strike. Review the wood-hit audio by listening and select a suitable ore hit. Keep work-face clearance restrained; six low clumps were adjusted, not the canopy. The gray reference body is not final player art. Keep original forest-v02 look, varied alien flora, protected geography and catalogue licences. Do not add campaign/station systems just to expand scope. No paid services or uploads.

All 41 resource/equipment/legacy-migration cases passed. Test files use separate temporary saves. Existing player state remains untouched. Preserve schema-1 backup migration and schema-2 owned/equipped slots. No skill advancement or full crafting implementation is claimed.

Checkpoint archives 01–26 are immutable under `C:\LocalStudio\Backups`; originals mirrors are under `C:\LocalStudio\Assets\original\woodland-pilot\2026-10-18`. Next unused revision is 28. The matching current receipt is copied to the full-design Claude handoff directory. Historical milestone details below are superseded by this opening note wherever tools/motion differ.

Historical milestones: `source/milestone-history-through-24.md` and immutable checkpoint archives.
