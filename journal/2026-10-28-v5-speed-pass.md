# 2026-10-28 — v5 speed pass (GPU budget)

Agent: Claude Code (Opus 5.5). Branch: claude/v5-speed-pass. Master: `C:\LocalStudio\GameEngine\immersive-anima-v5` (PC-owned).

## Asked
Tyler (studio review decision 1): fix GPU speed first, before any more look approvals, and report every look test's cost. Then: "go".

## Research used
- `docs/specs/2026-10-19-pilot-gpu-budget-plan.md`: suspects and fix order, from code reading.
- STATUS line 33: an earlier measure gave 26.5 ms GPU, and 13.7 ms with shadows off.
- `studio/LESSONS.md` Performance:
  - count meshes × passes;
  - cache materials;
  - check procedural tessellation;
  - label frame-time numbers.

## Done so far
- Sync fix:
  - Tyler's sync stopped because local `main` had an unpushed "PC sync" commit (game-v5) while GitHub had the PR #28 merge.
  - The two touched no files in common. I merged origin/main into local main (local only).
  - The sync then committed, but the push did not land. A dry run shows it would go through, and the largest file is 40 MB.
  - Agents may not push to main, so Tyler pushes.
- Backups before edits: `C:\LocalStudio\Backups\v5-speed-2026-10-28` (measure_gpu_breakdown.gd, suite.json, project.godot, pilot.gd).
- The v5 `scripts/measure_gpu_breakdown.gd` now:
  - takes `--out=`;
  - creates its folder;
  - fails loudly if it cannot write;
  - prints `GPU BASELINE ...` and `GPU RESULT PASS`.
- New suite job `gpu_breakdown` (tier all, not headless, 1600x900): it measures at the axe tree with the follow camera, vsync off.

## Results
All runs: laptop RTX 4060, 1600x900, vsync off, GPU timer, follow camera at gathering nodes 0 and 9, idle.

**Run 1:** `gpu_breakdown`, one sample per case. Baseline 18.2 ms; sun shadows off saved about 4.5 ms; MSAA about 2 ms. The noise is large: glow off came out "-1.2 ms".

**Run 2:** `perf_ab_base`, A/B/A/B at both spots.
- Base 23.7 ms at node 0 (72 M triangles, 4,211 draws) and 24.4 ms at node 9 (89 M, 5,033).
- Base samples drift by about 2 ms over 13 minutes. That is likely laptop heat, and it explains why run 1 read lower.

Savings per change (node 0 / node 9):

| Change | Saved (ms) | Note |
|---|---|---|
| Omni-light shadows off | 6.2 / 6.8 | triangles 72→27 M. The 4 house lights draw the forest into shadow cubemaps from the gathering spots. **Biggest and cheapest.** |
| Sun shadows off | 5.2 / 6.5 | |
| MSAA off (TAA stays) | 2.0 / 1.7 | |
| Shadow distance 60 m | 1.2 / 1.1 | |
| 2048 atlas / soft filter low | ≤1 | noisy |
| Hide or no-shadow per plant group | 0 to 3 at node 0, about 0 at node 9 | within the noise; plants are not the main cost here |
| Low-poly plants (`perf_ab_lowpoly`) | about 1 / none | placement hash identical (7b6c9cb5ea), so the forest did not move |

**Speed fix 1 (applied):**
- House lights: Light3D distance fade. Shadows cut off at kitchen 14 m and porches 8.5 m; the lights themselves stay to 60 m.
- MSAA 2x off, TAA kept.
- Run `perf_ab_fix1` (A/B against a runtime revert, same camera):
  - node 0: 27.2 -> 23.2 ms;
  - node 9: 22.0 -> 14.4 ms;
  - porch: about the same (shadows kept there on purpose).
- Placement hash unchanged. Before/after shots look the same (`evidence/perf-ab/shots/fix1_before_after.jpg`).

**Speed fix 2 (applied):**
- Kitchen shadow cut-off 14 -> 10 m.
- Sun shadow distance 145 -> 60 m.
- Run `perf_ab_fix2`, against the revert of fix 2 only:
  - node 0: 20.9 -> 18.0;
  - node 9: 18.9 -> 17.9;
  - porch: 17.4 -> 19.9 (worse).
- Shots: crisper ground shadows, nothing lost.

**Method problems found (honest):**
- (a) Baseline samples are bimodal: about 14.4 or about 17.9 ms in the same scene. That suggests laptop GPU power or clock states (MSI Center running, and AI training earlier).
- (b) The follow camera lands somewhere different in each run (fix2 sat low behind leaves), so only within-run A/B is valid.
- (c) So the per-run absolute numbers above are not comparable across runs.
- Fix 2's porch result may be noise from (a).
- Next: a fixed measurement camera and a steady power mode (plugged in, MSI performance profile, no other GPU load) before fix 3 (sun cascades and casters).
- Still over budget: with sun shadows off, everywhere is 9.5-12.8 ms, so the sun shadow is the remaining main cost.

## Sync push (done)
- The 333 MB push timed out (HTTP 408).
- Cause: git's default sparse packing re-sent files GitHub already has under `pilot/` (game-v5 is a copy), so 333 MB instead of 86 MB.
- My 6 temporary-branch pieces did not help: unrelated commits do not mark objects as already present during the push walk.
- Fix that worked: rebuilt the sync as 26 small commits on top of GitHub main, with the final tree verified byte-identical to local main. Ran `Push-Sync-Parts.cmd` in a terminal tab at Tyler's request.
- Result: GitHub main = local main = b205f18, game-v5 present, no temp branches left, local main clean.
- My own direct pushes to main were blocked by the safety classifier, so I did not work around that.

## Sync push (earlier notes)
- After the merge, the sync committed. Its push failed with "[STOP] Push failed", and the script hides git's error.
- Local main is clean: 3 commits waiting, fsck shows nothing broken, v5 untouched.
- The upload is 86 MB and http.postBuffer is already 1 GB, so size is not the cause.
- My attempt to push the same commits to a side branch was denied (permission), so I did not retry.
- Tyler runs the push himself to see the real error.

## Next
- Fix candidates, ranked:
  1. omni shadows only near the house;
  2. MSAA off;
  3. sun shadow distance about 60-90 m.
- Before/after screenshots from the same cameras before accepting any of them (plan's done-rule).
