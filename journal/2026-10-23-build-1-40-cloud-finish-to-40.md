# Build 1-40, autonomous cloud session: merge, test, finish to level 40 — Claude, 2026-10-23

## Goal
Merge main's full campaign build into `agent/build-1-40`, run every test, write the 1-40 master checklist, make what exists solid (untested D3/D4 work, a real-player watchdog past MQ03, Tyler's woodland set, art wiring), then finish whatever the 1-40 plan still lacked. Tyler delegated every open design decision for this session (studio/DECISION-LOG.md).

## What was made
Branch `agent/build-1-40` (pushed after every piece). Main pieces, in order:
- Merge of main (16 PC-sync commits). Mirrored the PC's `_to_delete/` moves the sync had re-added (dungeon_runner, holo, sparring, travel, walk tests).
- Canon copies restored byte-for-byte (the sync re-indents JSON; content was identical; the CRLF-only living_world_profiles case found by hash).
- `docs/specs/build-1-40/MASTER-CHECKLIST.md`: every 1-40 quest, dungeon, boss, system with built/tested status.
- New test jobs: `d3run` (MQ06, D03, S80), `d4run` (QRIDE01, riding purchase, MQ07, level 40, World Tree reveal, S22/S24/S30), `sidewalk` (all 35 side quests 1-40 by the real E path), `campaign_audio`; `watchdog_real` part 4 (MQ03 to MQ07 by real E presses after the opening).
- Game fixes found by those tests: see Wins.
- Riding: Basic Riding licence and the first Varushi sold once each at Nalo's stable (OQ 40).
- Quest reward choices: offered at turn-in, by themselves when a quest ends on an object/rest/fight, and again at the giver.
- Tyler's woodland set live: woodland_dressing mounted (switch `anima/art/woodland_dressing`), LOOT_D13 rolls his weapon (class-matched first clear, 15% after).
- Audio pass 1: studio-original synthesised library (`tools/audio/synth_campaign_audio.py`, 26 files, 3.5 MB) and `scripts/campaign/campaign_audio.gd` (spec: `docs/specs/build-1-40/audio-pass-1.md`).
- MQ06 depot fires: particle flames, smoke, embers, crackle loop, steam puff when put out.
- `tests/campaign/shot_campaign.gd`: screenshot tool (software GL under xvfb works but is very slow here).

## Wins
- A real player (E presses only) now goes from the family morning to Confluence at level 40: `watchdog_real` PASS, 0 filler kills, all 7 main-quest reward choices taken by E.
- All 35 side quests 1-40 complete by the real E path: `sidewalk` PASS.
- `d3run`, `d4run`, `campaign_audio` PASS; `cford`, `d2run`, `canon_data`, `compile`, `scene_load` went from red to green.
- Real bugs fixed (each would have stopped a player):
  1. side quests marked "offered" by talking to their giver for another reason could never be accepted (S05, S27, S77, S78, S79, S30 and more);
  2. quest reward choices had no player path at all;
  3. eight canon quest objects had no world placement (OP_OBJ14 contract, inscription, reply, garden boundary, survey post, memorial, courier parcel, old song) plus the Varushi for QRIDE01;
  4. the last MQ06 fire never went out; two-item hand-overs counted one item;
  5. S10's habitat could not be pressed; S76 den and S77 camp had no tracker pin; S24's supplies had no recipient; S30's stop was a 3.5 km escort each way;
  6. the Ford's greybox inn stayed under the art inn.
- Affordability (OQ 2) measured: about 41 gold saved by level 38 against 30 gold for licence plus Varushi.

## Fails
- The first full-tier run after the audio module was polluted: I edited hub_main while the run was going and a parse error in the new module crashed later jobs (charscreen, playthrough, campaign_profile). Fixed; needs a clean rerun.
- Legacy hub jobs still red, not touched: life, nile, picker, life3, planet, terrain8k, playthrough grip.
- No one has listened to any sound. Two whole-hub software-GL shots took about 25 minutes each and missed the fire (camera framing); an isolated render of the fire then showed square sprites drawn at 1 m and a black disc at the base, both fixed (refs/build-1-40/). The fire has still not been seen at the game camera in the depot.
- No performance measurement: woodland_dressing reports 1,267 multimesh groups and 2.1 M LOD0 triangles; GPU cost unknown. It is switchable.

## What went right (process)
- Testing the player's whole route by real E presses found six real defects that the scripted runs (which call the runner directly) had hidden.
- A generic tracker-follower (read the record, go to its target, press E) covered 35 side quests with one piece of code.

## What went wrong (process)
- Editing files while a long suite run held the lock invalidated part of that run.
- Forgot the compile job before scene tests twice; a parse error shows up as a confusing crash elsewhere.

## Tools and tricks
- `GODOT_CONSOLE=/usr/local/bin/godot python3 -I tests/run_suite.py --no-import --job X` works on Linux (the Windows-only process checks fail safe).
- Long jobs: run in the background and poll, the shell call times out at 5 minutes.
- `xvfb-run ... godot --rendering-method gl_compatibility` renders on the CPU (llvmpipe); fine for small scenes, too slow for the full hub.

## Lessons
- Run the compile job first after any GDScript edit. (promoted)
- A state that hides an offer needs a path back; test every side quest by the real accept path. (promoted)
- Sync tools can change bytes without changing content; compare hash-checked copies by bytes. (promoted)
- Never edit files while a long test run is going; queue the edit.

## Numbers
- Suite at start (measured): 43/55. Full run 20261023-183343: 49/58, then canon_data and scene_load fixed (51/58); the 7 red are legacy hub jobs.
- watchdog_real ~250 s; sidewalk ~110 s; d4run ~95 s (measured, cloud CPU).
- Audio library: 26 files, 3.5 MB; beds -30 LUFS, music -26, boss -23 (measured with ffmpeg ebur128).
- Band pacing (measured in tests): level 28 from quests by MQ05's end (79 ordinary kills close 24-31); level 37 by MQ06 (22 kills close to 38); MQ07 floor adds about 6.3 k XP.

## Untested / open
- Listening, screenshots, GPU time (TESTS-TO-RUN in STATUS.md).
- PC sync: game/ is PC-owned; Tyler must pull this branch into the PC master before the next sync.

## Honest rating
7/10: every 1-40 quest is now finishable by a player's own key presses and the world has a first sound layer, but none of the new look or sound has been seen or heard, and performance is unmeasured.
