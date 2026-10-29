# 2026-10-29 — Opening fix: "you can't do anything", click controls, reflection

Agent: Claude Code (Opus 5.5), session in worktree `claude/game-onboarding-controls-ac46aa`. Game: v5 master (`C:\LocalStudio\GameEngine\immersive-anima-v5`), changed files copied to `game-v5/` in this PR.

## The ask
- Handoff first job: Tyler launched the first playable and could not do anything.
- Tyler during the session: keep click to interact; E only for going through dialogue ("I don't like E as the interact for things"); use a small council; review everything that was done; reflect on journals, status and benches; use Codex through GitHub.

## Root cause (proved, not guessed)
On a fresh save the opening opens a stand-in "which people is your family?" choice window before anything else. The window was open but **drawn off screen**: `dialogue_panel.gd` used `set_anchors_preset(PRESET_FULL_RECT)`, which sets anchors but leaves the size 0x0 under a CanvasLayer, so the bottom-anchored box landed at about (-330, -587). While that invisible window was open every E press went to it, no hint showed, and the family did not exist yet (they are built after the choice). The diag log proved it: `busy=true` at start, panel rect `S: (0, 0)`.
The same call sat in `notify.gd`, `combat_text.gd`, the HUD root (`opening_hud.gd`) and the dawn fade (`opening_mq01.gd`), so toasts and the fade were probably mis-sized too. All five now use `set_anchors_and_offsets_preset`.

## Small council (3 seats, 3/3 agree; canon already says it)
Seats: canon keeper + Tyler's eye, player readability, tech. All three: WoW-style cursor, hover highlight plus hint line, E kept only as a quiet shortcut and for dialogue. Canon quotes the council found: ch39:9 "Left mouse: Select unit/nameplate/frame", ch39:20 "Right mouse click: ... permitted interaction with service/object", ch39:21 "Right mouse drag: Steer camera/character; never count drag release as attack click", ch39:36 "UI consumes its own clicks before world picking", ch11:57 one hints switch. DECISION-LOG:32 (click target + card) overrides ch60's "hold Use".
Not verified by the council: outside pages were not opened this pass (shipped-game details from memory; canon ch39 cites the Blizzard manual).

## What was built (v5)
- `scripts/player.gd`: the cursor is free from the start; hold right mouse to look; on release the cursor returns where it was. A click no longer captures the mouse.
- `scripts/quest/interaction.gd`: every Interactable gets a pick sphere (Area3D on physics layer 20, so it never moves the camera). Hovering a usable thing shows a gold ring under it and its name by the cursor ("Talk to Tovin Varn", grey "(walk closer)" when out of the 3 m range). Left or right click uses it; a right-mouse camera drag never counts (mouse travel > 6 px). Walls block picking. "Too far away" message. E still uses the nearest thing. Hint line moved above the action bars. One-line controls strip, F1 hides it.
- `scripts/hud/dialogue_panel.gd`: a click on a plain line continues; key text "Click, E or Space: continue".
- `scripts/world/opening_mq01.gd`: gold objective arrows over every not-done target of the active beat (Interactable id, else site marker), seen through walls, growing with distance (the MQ02 wagon is ~180 m off). Pilot HUD hide moved after the story-mode check (review finding 6).
- `scripts/pilot.gd`: N day/night toggle is off in story mode (it clashed with N = learn; review finding 2).
- `tests/diag_play.gd`: rewritten to play like a person: fresh save, key 1 for the origin, real left clicks at the target's screen position, Space through lines, key 3 for the keepsake, W held to walk out of the gate. FAILS if a beat does not advance (the old one printed PASS with no progress).
Backups: `C:\LocalStudio\Backups\v5-before-click-controls-2026-10-29\`.

## Tests (run, through run_suite.py)
- `diag_play` PASS (run 20261029-102016): OPEN01 -> OPEN05 by clicks and keys; screenshots `v5/evidence/diag_play_01..09_*.png` show the origin window, the arrows, the ring, the cursor name, the controls strip and the conversation box.
- Core tier 12/12 PASS (run 20261029-102120).
- Shortcut still in the test: the player is placed next to each target inside the house (walking is tested only at the gate). No person has played it yet.
- Not run: the `all` tier (perf, GPU-heavy, Tyler's GPU may be training).

## Code review of the overnight first playable (read-only agent)
Fixed now: N key clash (2), pilot HUD hidden in capture runs (6). Marker now points at far targets (part of 3).
Still open, ranked:
1. Closing the equipment reward prompt says "claim it later" but nothing re-offers it: the reward is lost.
3. No direction from MQ01's end to the wagon besides the arrow now; the ground north-west of the road may lack collision (untested).
4. The player reaches the scavengers hurt (no dawn heal, level-up does not heal): likely death loop.
5. Reload gaps: OPEN08 restarts the clash at once; the OPEN15 fade timer is not saved.
7. Plan departures with no note (council skipped, several v4.3 systems ported in one night, camp 156 m not 1-1.5 km, stand-in people placed before NPC look approval, side-quest stubs not built so L10 is unreachable).
8. Tests weaker than they look (playthrough PASS with 30/42 cases not run; reward_sum checks the copy, not canon CSV).
9. No new-game/reset: replaying needs the userdata folder deleted by hand.
10. Inn bed usable through the ceiling; gate commits anywhere |x| < 6.

## Reflection (3 readers: journals, status/bench, plan vs reality)
- Overclaiming caught by others keeps recurring; this time a test printed PASS while the log showed no progress. Fixed for diag_play; the playthrough still needs a PARTIAL result.
- The 12 ms GPU result is from 2026-10-28 22:55, before mannequin v5 and the first playable; it is stale. Re-run perf_sweep_day/night (GPU-heavy: ask Tyler first) and add a moving-camera route.
- STATUS said "Core tier and playthrough PASS"; playthrough is not in core and was last run before the 09:48 edit.
- The overnight build skipped the build council and jumped from critical-path step 2 to step 9. The council reads files and does not need the GPU.
- Lessons marked "promote" but missing from LESSONS: test the whole range, test direction not only size, UI tests must check drawn nodes. Added the two from today.
- Onboarding had no research row; this pass leaned on canon ch39/ch11 (which settle it), but a real WoW/FFXIV onboarding read is still owed (rule 9).

## Codex
Issue #34 asks `@codex` for a read-only playability review of `game-v5/`. Codex (ChatGPT app) could not see the private repo: Tyler needs to give the "ChatGPT Codex Connector" GitHub app access to this repository. No reply yet.

## Needs Tyler
- Play the opening: launch v5, click your family, Space through breakfast, click the pack, click the shelf, walk out of the gate. Hold right mouse to look.
- Origins: DECIDED (DECISION-LOG 2026-10-29): four at start, the other three unlock account-wide on reaching their area.
- Give Codex repo access (GitHub > Settings > Applications > Installed GitHub Apps).
- OK to run the GPU perf sweep when the GPU is free.

## Honest rating
Opening: from unplayable to playable by clicks through OPEN05 in tests: 7/10. Not yet played by a person; the gathering card (DECISION-LOG 32) is not built (trees still use hold E); the hover ring is a plain torus stand-in.
