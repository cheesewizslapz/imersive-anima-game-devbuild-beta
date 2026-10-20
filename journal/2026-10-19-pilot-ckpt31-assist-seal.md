# 2026-10-19 — Pilot checkpoint 31 sealed (assisted step-in + chopping stance); wrist diagnosed

Agent: Claude Code (Opus 5.5), working directly in the master pilot folder `C:\LocalStudio\GameEngine\anima-visual-pilot`.
Paused after the seal because Tyler had to restart Claude for an update.

## Done
- Checked files changed since the checkpoint-30 seal: only the four checkpoint-31 files had changed, so no other session was mid-change.
- Clean rerun of `verify_gathering_revision.py` failed again on PILOT_VEYRITE_02, but differently: E **was** held, progress stayed 0.
- **Real cause:** `review_gathering_input.gd` pins the player with physics off. The checkpoint-31 assist moves the player and gives up after 1.2 s only inside `player._physics_process`. The rock test position sits outside the 0.72 m stance band, so the step started and never ended, and work waited in "settling" forever. That is a game bug too: the "never stalls work" claim depended on physics running.
- Fixes (pre-edit copies in `C:\LocalStudio\Backups\woodland-pilot-2026-10-19-pre-edit-ckpt31-35\`):
  - `starter_resources.gd`: settling wait bounded by its own clock (`ASSIST_SETTLE_MAX_MS` 1200), then the assist is cancelled.
  - `review_gathering_input.gd`: assist disabled for the pinned-player routing test (the step is covered by `check_assist.gd` with physics on); records `window_focused` and `last_block_at_3s`.
- Full checkpoint-31 gates (`Tools\Run-Ckpt31.cmd`) all pass: assist 64/64 (slowest 0.62 s, stance within 3.7 cm, WASD cancels); 41 cases, fit, input/payout (both cases E held, window focused, ~3.0 s progress, paid 3 + 15 XP), motion; sweep 137 worst 0.0024 m; facing 0/103 backwards; bark gap 0.000005 m; walking away never pays.
- Revision-31 block added to `source/save_checkpoint.py` (asserts `evidence/assist-check.json`, strip, compare image, clean stderr). Sealed: `C:\LocalStudio\Backups\woodland-pilot-2026-10-18-checkpoint-31\` (1,722 files, hashes and CRC verified).

## Pictures
`evidence/swing-strip/compare_ckpt30_vs_ckpt31_side.jpg`, `..._frontq.jpg` (12 frames each) and `keyframes_ckpt30_vs_ckpt31.jpg` (wind-up, top, impact, hold).

## Verdict (honest)
- Progress: in profile the arm reaches out to the trunk at impact instead of the bent elbow at the chest.
- Still wrong: the wrist. The handle runs in line with the forearm and the head hangs blade-down: a punch.
- The front-quarter strip camera is blocked by the trunk at impact, so it proves little.
- Not watched live by Tyler.

## Wrist diagnosis (checkpoint 32, started, no game change yet)
`_tool_basis()` keeps the shaft and blade in a vertical plane through `forward`. At `IMPACT_PHI` 16° the shaft points at the trunk with the blade facing down: an overhead log-split orientation on a standing trunk. The 35° side yaw rotates that plane but never tilts it. Plan and new (untested) probe files are written up in the pilot's `CLAUDE-RESUME.md` under "Checkpoint 32".

## Next
Wrist (32) → material impacts + mining sound (33) → GPU breakdown report before any change (step 4).
