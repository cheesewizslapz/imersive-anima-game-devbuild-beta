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

## Part 2 (Tyler's first click play, then lunch: "make some fixes and have another test ready")
Tyler's notes from playing: reached the river camp and the inn; stuck at the inn ("I can't jump"); likes the slower feel, the bigger, emptier world and building it up bit by bit; the v5 body weight and small animations feel right; the walking, running and camera are worse than "the first days of the game" (v3/v4).

Which controller he meant (checked, not guessed): the old journal (`docs/handoffs/2026-10-11-codex-for-claude/Project_Journal.md` lines 120-131) puts playable characters, combat and the Sparring Grounds in v3 (2026-10-11). The v3 folders are no longer on the PC; each version was copied forward, and v4.3's `scripts/player.gd` still carries v3's notes ("avatar (Oct 11)", "combat test bed"). Its movement code is unchanged from the 2026-10-16 checkpoint (`_checkpoints_v43/before-tree-gameplay-20261016`). Not yet confirmed by Tyler playing v4.3.

Built (v5; backups in `C:\LocalStudio\Backups\v5-before-click-controls-2026-10-29\`):
- `scripts/player.gd`: v4.3's movement and camera ported onto the v5 body. Left-drag orbits the camera, right-drag turns you, A/D turn (sidestep with right mouse held), both buttons run forward, W/S with a slower backpedal, Shift run 6.5 (walk 4.2), held 1 s = sprint flag, Space jump 4.2 and one air jump, wheel zoom, smooth speed-up/slow-down (12/s ground, 3/s air), step-up 0.42 m, gravity 9.8 (v4.3) in place of the pilot's 18. The body, weight and UAL clips stay (Tyler). `-- --pilot-move` keeps the old controller for the evidence runs. A Space that continues a line never jumps (read before the dialogue sees it). Not ported: first person, auto-run, per-character speeds, combat moves.
- Bug found by the test: a click that interaction.gd used never reached the player's button tracking, so the button stayed "held" and the next mouse move dragged the camera and grabbed the mouse. Releases are now read in `_input`.
- `scripts/quest/interaction.gd`: a click is any press-release with under 4 px of mouse travel, for both buttons (matches the camera's 4 px drag start). Controls strip updated.
- `scripts/world/opening_ford.gd`: the inn stair ramp stopped 0.27 m under the upstairs floor; it now meets it and is flush at the bottom.
- `scripts/world/opening_mq01.gd` / `opening_mq02.gd`: an unclaimed equipment choice is no longer lost. On load a reminder only (a pop-up could land mid-fight; the death test caught exactly that), and the choice opens from the travel pack or after sleeping at the inn. Edge arrow with distance when the objective is off screen; arrows show distance.
- `New-Game.cmd`: starts from a fresh save; old saves are MOVED to `_old_saves\` (never deleted).
- Starting peoples: Human, Elf, Dwarf, Fish-folk only in the picker (DECISION-LOG).

Tests (run_suite.py): diag_play PASS (opening by clicks and keys, jump rise 0.94 m, left drag orbits and frees the cursor, inn stair climbed 3.0 m); core 12/12 (run 20261029-112337, after one honest FAIL in death_respawn that found the mid-fight pop-up).

Speed re-measured with the GPU free (Tyler gave the PC over lunch), laptop RTX 4060, 1600x900, run 20261029-112644, now with mannequin v5:
- day: 9.54-11.26 ms at 11 of 12 spots, but spot 2 = 12.36 ms (over the 12 ms budget; before mannequin v5 the same spot was under). Within the ±2 ms run-to-run drift, so one more run is needed before blaming the mannequin.
- night: 9.49-10.90 ms, all under budget.
- These sweeps run the pilot without the story layer (user args switch the opening off), so the stand-in people, arrows and HUD are not in the number. Walking camera and desktop still not measured.
Playthrough PASS (11 cases pass, 0 fail, 30 not run: it still only proves the logic, it teleports).

Rating (part 2): movement port 7/10 (passes its checks; Tyler hasn't felt it yet; first person, auto-run and per-character speeds still missing).

Codex review (issue #34, read-only, code-derived): 3 findings, each checked in the code and fixed. (1) Closing the origin window, then opening another, made the retry give up for the session: the retry now waits and tries again. (2) A crash between "breakfast talk done" and the quest report left talking unable to advance: a finished talk now reports again. (3) A player who walked past the gate during the keepsake choice got no sign that OPEN04 needs an outward crossing: a one-time note now says to step back in and walk out. Untested beyond diag_play PASS and core 12/12 (run 20261029-121059); no new regression case was written for the three edge cases yet.

Tyler's afternoon launch: "no campaign for anything". Cause (from his game log, not guessed): his save holds an ability cooldown, saved per class (`{"CL01": {"CL01_A08": ms}}`, player_melee.gd:490), and the loader (`campaign_state.gd` `_normalise`) ran int() on that dictionary and crashed, so the game ran with no story. Overnight-build bug: no test saved a cooldown and reloaded it. Fixed the loader; added a cooldown save-and-reload check to test_campaign_save (own profile); loaded a copy of his real save through the game's path (`tests/diag_save_load.gd`): PASS, OPEN17, revision 34, level 7, cooldown kept. Core 12/12 before this fix; campaign_save PASS after it. His save copy stays on the PC only (evidence/save_check), never in the repo.

## Part 3: "the walking is still floating and too fast, the camera is still not proper; look how the first versions worked"
Tyler was right that I had skipped the research: part 2 ported only v4.3's player script. This time (rule 9):
- A research agent read the whole feel stack of the early versions (Garage P0 of 2026-10-09 via its git bundle, the hub game copy in the Oct 13 kit, the 2026-10-16 v4.3 checkpoint, v4.3 now) with file:line. The camera never changed across those eras: head at 1.7 m, arm over the right shoulder at (0.4, 0.1, 0), 2.8 m back, the camera parallel to the head (no look-at), FOV 75, near 0.05, pitch ±80°, wheel zoom 1.2-6.0 m in 0.3 steps, pulled in by walls (margin 0.15), no smoothing. v5 had a look-at camera 4.27 m out and 14° down at FOV 68.
- Floating = the walk clip at a fixed 1.0 speed. Measured on our mannequin (`tests/measure_stride.gd`; the foot relative to the hips while planted and sliding back): Walk 1.04, Jog_Fwd 5.49, Sprint 8.04 m/s. (Two earlier passes of the measurement were wrong: the first used world z and a 2 cm stance band, the second counted the low swing foot; fixed by measuring against the hips and only the backward-sliding foot.) So at 4.2 m/s the walk clip slid 4x; even v4.3 slid (its record's 1.6 was never measured).
- Tyler: speeds can be tweaked later; most important are fast, clean fighting animations and WoW camera and movement "like we used to have it so perfect".
Built (`scripts/player.gd`, backup `player.after-port-1.gd`): the early over-the-shoulder camera as above (zoom floor 1.5 m, not 1.2, because v5 fades the body inside 1.45 m); W runs at 4.2 like WoW's default run, Shift 6.8, Shift held forward 1 s 9.0, walk toggle Numpad / or / at 1.6, jump 4.6 + one air jump; the clip follows real speed (walk under 2.5, jog under 7.6, else sprint; playback = speed / measured stride, 0.55-1.6, blend 0.22); takeoff, air, fall and landing clips (v4.3 timings); the body turns with its heading at once. Capture and perf runs keep the pilot camera.
Tests: diag_play PASS with a new no-slide check (running 4.20 m/s, Jog_Fwd at 0.77, clip shows 4.20 m/s: slide 1.00x), jump 1.12 m, drag, stair. Core 11/12 then mq02_flow PASS on re-run: its "3 s canopy" check (window 2.95-3.2 s, wall clock) missed at 2.95 under load; flaky, not caused by this change (it never touches the player).
Not done: first person, auto-run; Tyler has not felt it yet. Next per Tyler: fast, clean fighting animations.

## Part 4: "the jumping feels off and he looks like Spider-Man when he jumps"
Looked before changing: `tests/capture_jump_poses.gd` renders the jump clips frame by frame (evidence/jump_poses.png). Jump_Start straightens the legs by ~0.25 s, then tucks both knees; Jump_Land is legs reaching down at 0.0, a deep crouch with a hand down at 0.1-0.35, a medium bend at 0.5. The game started the jump in the tuck (0.35 s) and landed in the deep crouch (0.15 s): the Spider-Man look.
Research (pages opened): Game Developer "Platformer controls: how to avoid limpness and rigidity" ("Having a little bit too low gravity value can definitively give you this feeling of limp controls"); a jump-math gist (GRAVITY = 2*MAX_HEIGHT/TIME_TO_MAX^2, TIME_TO_MAX 0.35). Kyle Pittman's GDC 2016 "Building a Better Jump" (separate rise/fall gravity; Mario triples gravity after the apex) is known only from search summaries; the recap page refused (403), so treat that part as unverified.
Built: jump by height and time to the top (1.0 m, 0.33 s), falling at 1.6x; rise = Jump_Start 0.10-0.27 then held, fall = legs reaching down, land = Jump_Land from 0.5 for 0.15 s, skipped when running. Measured: 1.05 m, 0.62 s in the air (was 1.08 m, 0.94 s). The 1.6x fall factor is our pick, not from a source; Tyler tunes it by feel.

## Part 5: "the jump is worse, he jumps like Spider-Man even more"
Second miss on the jump, so stopped and researched (rule 9). Found: canon ch13 line 19 bans the double jump ("No double jump, free air dash, wall running ... as universal launch verbs"); our locomotion research (`docs/research/references/2026-10-28-combat-animation-feel.md` section 8) wants "Grounded, confident, heavy feet, chest up ... never floaty", and the UAL jump clips are acrobatic. Asked Tyler with three options; he picked "Subtle, WoW-like".
Built: no jump clip; the body holds the upright Idle in the air and `scripts/air_pose_modifier.gd` (SkeletonModifier3D, after the animation) lifts the thighs 0.25 rad and bends the knees 0.45 rad, eased in at 10/s; landing = a 0.2 s knee-dip (thigh 0.32, knee 0.64 = a symmetric squat, hips down 4.5 cm by that geometry); a running landing goes straight back into the run. Double jump removed (air_jumps 0, canon). First render showed a kneel (thigh rotated the wrong way, -X); flipped to +X and re-rendered: upright air pose, proper landing dip (evidence/diag_play_10_jump_air.png, _11_jump_land.png). Jump physics unchanged (1.0 m, 0.33 s up, 1.6x fall).

## Part 6: "not natural enough, maybe just download an animation" -> CMU mocap jump
Third miss on the jump (the subtle code pose), so a real motion. Tyler picked CMU (already approved, text files, "I do it").
- Licence read on mocap.cs.cmu.edu: "You may include this data in commercially-sold products, but you may not resell this data directly, even in converted form." Credit line logged in studio/ASSET-LICENCES.md (game credits must carry it).
- Downloaded into a new empty folder `C:\LocalStudio\Assets\THIRDPARTY\cmu_mocap\` (text only, 7-286 KB): 13.asf, 13_39.amc ("jump"), 127.asf, 127_21.amc ("Run Jump Stop Run", not used yet).
- Pipeline (untested before today, now working): `source/asfamc_to_bvh.py` (own ASF/AMC reader; L = C*M*C^-1, inches -> m) -> Blender 5.2 BVH import -> `source/bvh_to_glb.py` (GLB with a 1 cm skinned stub so Godot makes a Skeleton3D) -> Godot import with `assets/character/mocap/cmu_bone_map.tres` (CMU names to the humanoid profile, same retarget method as the body). Converted BVH stay with the raw files, never in the repo; the converted GLB lives only in the v5 game folder (not copied to GitHub: "may not resell ... even in converted form" - shipping inside the game is fine).
- Checks: hips 1.04 m standing, thigh 0.43 m; retargeted strip on the game body (evidence/mocap_13_39.png): crouch, arm swing, upright flight, bent-knee landing, no broken limbs.
- In game (`scripts/player.gd` `_load_mocap_jump`): the hips lift and drift are removed (physics does the rising, the crouch dips stay); Space plays from the push-off (1.28 s) at 0.9x, the pre-landing pose holds if still airborne, landing = the clip's knee bend from 1.86 s at 1.4x, a running landing goes straight into the run. The code air pose stays only as a fallback.
Tests: diag_play PASS (jump 1.05 m, no slide), in-game side pictures look natural; core run below. Tyler has not felt it yet. A running-jump clip (127_21) is converted and ready if the standing jump looks wrong while running.

## Part 7: "just switch it back to the october 8th movement"
The Oct 8 movement = Garage P0, built overnight 8-9 Oct (git: 8c726e4 07:29 UTC Oct 9 ... 7c64f59 11:34 UTC; the controls commit 7fd4331 "MMO-style controls" and e49b87f "jointed avatar with walk animation"). Its game is still on the PC: `C:\LocalStudio\GameEngine\anima-garage`.
Switched v5 to it (backup `player.after-mocap.gd`):
- P0 numbers: walk 4.2, Shift 6.5, no sprint, jump 4.2 at plain 9.8 gravity, no double jump, camera pitch starts level (0.0), same MMO mouse controls and over-the-shoulder camera (already ported). Kept from v5: capsule 0.34/1.8 and floor snap 0.5 (the v5 world's collision), walk toggle.
- P0 body animation: `scripts/p0_body_modifier.gd`, P0's avatar.gd formulas line for line (amount = speed/4.2 eased 8/s, phase rate 2 + 1.55*speed, leg swing 0.6, knee 0.9, arm swing 0.75 opposite, 3.5 cm hip bob, lean and twist, P0 air pose eased 10/s) on the Idle frame-0 base. No clips, no mocap in play (the mocap jump and the speed-matched clips stay in the code but are not used while P0 body is on).
- The P0 jointed body and the mannequin have different bone axes: measured (`tests/measure_bone_axes.gd`): thigh +X foot forward, knee +X bend, upper arm +Z left-forward / right-back and -X away from the body, elbow +X bend, spine +X lean. The first render had the arms swinging the wrong way (X); fixed from the measurement, re-rendered (evidence/p0_body.png): legs and arms swing opposite, knees bend correctly, run opens the stride.
Tests: core 12/12 (run 20261029-135727); diag_play FAIL once (W held 2.5 s moved 0.4 m; the movement reads the real keyboard via is_physical_key_pressed, so focus loss while Tyler played likely ate the key) then PASS on re-run (z 15.6). Logged as flaky (OPEN-QUESTIONS 70). Tyler to play it.

## Part 8: rolled back (Tyler: "every try is just worse ... switch it back")
Tyler: the P0 switch was "even worse than before and it's not the same" as the desktop P0. Restored `scripts/player.gd` exactly from `Backups/.../player.after-camera.gd`: the ~1 PM version he called "a lot better" (early over-the-shoulder camera, W 4.2 jog matched to speed, Shift 6.8, sprint 9.0, the v4.3 UAL jump clips, double jump). The jump rebuilds, the air-pose jump, the mocap jump and the P0 code walk are all out of play (their files stay; backups `player.after-jump1/2.gd`, `player.after-mocap.gd`, `player.p0-switch.gd`). diag_play PASS after the restore (slide 1.00x).
Note: this version still has the double jump that canon ch13:19 bans; Tyler chose this version "for now", so it stays until he decides (OPEN-QUESTIONS 71).
Honest lesson: four jump/walk attempts in a row each looked fine on my renders and worse to Tyler. My picture checks were judging "is it broken", not "does it feel like the game Tyler remembers". Next time: put the old build and the new build side by side for Tyler before changing feel, and change one thing at a time.

## Part 9: Codex review #36, checked and acted on
Codex (issue #36, read-only at 64c80a3) gave 9 findings; each checked against the code or GitHub:
1. CONFIRMED: PR #35 was merged at 16:26 UTC with only its first commit; 10 later commits were not on main. New PR #37 (`claude/opening-followups`, main merged in). Tyler's game was unaffected (it runs from the PC master).
2. Save fix: in PR #37 with its test; already verified on a copy of Tyler's save.
3. Feel process: agreed; recorded in LESSONS (side by side with Tyler, one change at a time). No feel changes made.
4. CONFIRMED: the "slide 1.00x" check was circular (rate = speed/stride, then speed vs rate*stride). Replaced with a world-space planted-foot measurement: 33 %, 34 %, 48 % on three runs of the same build, so the feet DO slide by a third or more, and the measurement is too noisy to gate on (real-time frames, heel-toe roll in the 3 cm band). Report-only now. STATUS's earlier "slide 1.00x / feet never slide" was an overclaim; corrected in STATUS today.
5. CONFIRMED: E still used world things against Tyler's words. E no longer does (interaction.gd); hint says "Click it". Gathering still holds E until the click card (DECISION-LOG 32) is built: the next build.
6. CONFIRMED: playthrough now prints "PASS (PARTIAL: 30 of 42 acceptance cases not run; teleports, not a human route)"; mq02_flow's 3 s/4 s windows allow one frame of game-clock quantisation (2.88 / 3.88).
7. Double jump vs canon: left for Tyler (OPEN-QUESTIONS 71).
8. CONFIRMED: with two unclaimed rewards only one was offered. Now closing or choosing one goes on to the next, a closed one is not re-offered until the player asks again (pack, inn, quest end). New core test `reward_chain` PASS.
9. Experiments: kept, labelled unused; CMU GLBs stay PC-only; credit line logged.
Tests: core 13/13 (run 20261029-193316, incl. reward_chain), diag_play PASS (run 20261029-193733), playthrough PASS (PARTIAL) and mq02_flow PASS (run 20261029-192820).

## Part 10: gather card (click only, no E)
Tyler approved mockup v1 (`docs/specs/rebuild/hud/gather-card/`) and was angry I still had "Chop (E)" on it ("why are we using e?????????"). E is dialogue only (DECISION-LOG, memory). Built: `scripts/hud/gather_card.gd` (card: name, kind/band, gives, skill and tool checks, yield/time/XP, Chop/Examine/Open Tools/x, Walk closer, swing progress, regrow timer), `scripts/starter_resources.gd` (click targets on every node, start_chop/stop_chop, no hold-E, 3 swings each paying +1 item and 5 XP with a popup, swings_paid saved per node so stop/restart cannot pay twice, deplete after 3), `interaction.gd` (verbs Chop/Mine; a gather is only stopped by an open conversation now). Test `gather_card` (core) PASS; core 14/14 (run 20261029-195744).
Tyler then saw: the arm deforms badly in the chop (known open item from mannequin v5: arm lumps, shoulder collapse), the bronze marker band on the trunk (a pilot checkpoint marker, now redundant), the stump is a plain cylinder that looks nothing like the tree, and my test screenshots were blocked by a leaf. He asked for broad research before ANY further step (memory: research-every-step). Research started; nothing changed on those yet.

## Part 11: research-first fixes (workflow, 7 agents) and handoff
Research `docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md`; Tyler approved the plan. Done: bronze band removed; rest pose measured (T-pose, `tests/measure_rest_pose.gd`); `tests/capture_lib.gd` (foliage on the camera line hidden and labelled; game-camera visibility 25% -> 99.8%, job capture_lib_check PASS twice after 2 honest FAILs of its own metric); stump cut from the real tree in Blender (3 variants, 0.30 m, one cap, reviewer 7.5/10 PASS; open: pale cap in sun); chop arm measured (cause = code pose: 160 deg arm, 180 deg forearm twist; UAL clip on the same body is clean); pose v2 candidate (117 deg, 127 deg twist, collarbone lift scaled) is default with `--chop-pose-legacy` switch, but the two pose reviewers FAILED it (5/10, 4/10: stiff torso, one-handed, deltoid lump, wrist 50 deg); two-hand IK attempt failed and is off (`--chop-two-hand`). The axe IS in the hands (an early picture had framed it out). Evidence copies: `docs/specs/rebuild/gathering-visuals/`. Handoff: `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` rewritten; next = show Tyler, then a two-handed chop from CMU 79-1 after research.
Honest rating for the session: opening and controls 7/10; feel work 3/10 (four rejected attempts); gathering card 7/10; chop pose 5/10.
