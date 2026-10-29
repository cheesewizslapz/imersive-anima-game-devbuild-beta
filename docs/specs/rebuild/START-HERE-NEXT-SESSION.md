# Start here: rebuilding Immersive Anima with Tyler (updated 2026-10-29 morning, session handoff)

The previous start page is kept as `START-HERE-2026-10-28.md`. Read this page first, then only the files it names.

## Rules (Tyler's, all still in force)
1. **Follow canon** (`docs/review/full-game-design/`; the newest dated Tyler decision wins). Canon gaps: ask Tyler with tap options, log the answer as PROVISIONAL in `OPEN-QUESTIONS.md`.
2. **Build with Tyler.** One small step, show it, he approves. Before every build, ask a deep line of tap questions (AskUserQuestion, up to 4 per round, several rounds).
3. **One baseline per asset type** before making more of it. No bulk build-outs.
4. **The build council** (`.claude/workflows/council-review.js`, PLAYBOOK section 18) reviews every build step before Tyler sees it: at most 2 fix rounds, then show him honestly with the open problems.
5. **Research reads the real pages** and quotes them. Free tools first. **No guessing (Tyler, 2026-10-28).** Anything you do not already know how to make or decide, you research first: find how other people and studios do it, collect real references (pages you opened and quote, images, existing assets on the PC), and show the references with the plan before building. Never improvise anatomy, art, systems or numbers by trial and error. If a first attempt fails, stop and research; do not keep tuning blind.
6. Ask before running Godot. Godot runs only through `python -I tests/run_suite.py`, or with Tyler's OK through his launcher.
7. Records every task: `journal/`, one line in `STATUS.md`, decisions in `studio/DECISION-LOG.md`.
Keep Tyler's side to quick taps.

8. **Look references are manly heroic ONLY**: DBZ, Solo Leveling, Naruto/Boruto adults, JJK, Reincarnated as a Slime, WoW, Diablo, Avatar, LOTR/Hobbit. Never cute/feminine anime. Never open `C:\LocalStudio\Assetseferenceody-targets\_not_used\` (dropped Star Resonance). Tyler was angry about this twice.
9. Keep Tyler's side short. He plays and judges; do not ask him to approve things he said you may do. When he is asleep or busy, work and leave a clear morning summary.
10. His GPU is sometimes training an AI: ask before GPU-heavy runs (perf_* jobs, long captures).

## FIRST JOB (Tyler is blocked): "you can't do anything" in the opening
Tyler launched the first playable (desktop icon "Immersive Anima" now opens v5) and could not do anything.
Found so far (diagnostic play `tests/diag_play.gd`, job `diag_play`, screenshots `v5/evidence/diag_play_*.png`):
- The game loads into the house (beat OPEN01 "Family morning: have breakfast with your family, or say you are ready to pack").
- Standing at the travel pack or the keepsake shelf and pressing E does nothing, and the interaction hint is EMPTY. They are probably not available at OPEN01.
- The family NPCs (`Npc_NPC001`, `Npc_NPC003`, `Npc_NPC004`...) were not tested. They are probably what starts the quest, but nothing on screen tells the player to go to them, or where they are.
- The interaction hint label (`scripts/quest/interaction.gd`, bottom of screen, offset -150..-120) may sit behind the action bar's top row.
- Prompts need the mouse: the player must press Esc to free it (mouse_mode was 0 = visible in the test, so check this in a real launch).
To do:
1. Extend `diag_play.gd` to walk to the family NPCs and press E; confirm what opens.
2. Make the start obvious:
   - an on-screen "Talk to your family (E)" line with a marker on the family;
   - the E hint drawn above the action bar;
   - a one-line controls strip (WASD, E, Esc, mouse).
3. Make every prompt free the mouse automatically.
4. Run diag_play end to end until the opening can be played with the keyboard alone, then tell Tyler exactly what to press.
The automated `playthrough` test passes, but it teleports and calls the quest directly, so it did NOT prove a human can play.

## Where things stand (2026-10-29)
- **v5 master** `C:\LocalStudio\GameEngine\immersive-anima-v5`:
  - Launch with `Start-Game.cmd` or the desktop icon.
  - Tests: `python -I tests/run_suite.py --tier core` (12/12 pass). The `all` tier has GPU-heavy perf jobs.
- **Speed pass done:** the route runs at about 10-11 ms on the laptop 4060 (budget 12). Fixes 1-5 are in the journal `journal/2026-10-28-v5-speed-pass.md`.
- **Mannequin v5 approved** (Tyler, 2026-10-29). It is `assets/characters/mannequin/mannequin_grey.glb`: 67 bones (2 knee helpers).
  - Open for later: waist/obliques (a ledge artifact when tried), arm "sausage" lumps, knee bend 0.754 (< 0.80).
  - Journal: `journal/2026-10-28-mannequin-round-2.md`.
- **First playable built overnight** (`journal/2026-10-29-first-playable-overnight.md`, plan `docs/specs/rebuild/first-playable-plan-2026-10-29.md`):
  - XP to level 10, save and inventory;
  - MQ01 and MQ02, the road, combat, graves and the inn;
  - a stand-in HUD.
  - All art is `STANDIN_`. Provisional defaults are in OPEN-QUESTIONS 63.
- **Fixed this morning:** the old pilot help and tool-belt text is hidden in story mode (`opening_mq01.gd` `_hide_pilot_hud`).
- **Design records:**
  - House style "Heartwood Heroic": `docs/specs/rebuild/HOUSE-STYLE.md`.
  - Studio review and Tyler's 18 decisions: `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md`.
  - Reference library: `docs/research/references/`.

## Plan after the first job (agreed order)
1. Make the opening playable by a human (above), then Tyler plays MQ01 and MQ02 and gives notes.
2. The chop clip and the two-handed axe. CMU mocap downloads are approved "as long as it's safe": own folder, text formats only, licence logged first.
3. The style frame: the mannequin hero in the forest at day and dusk. The house style locks when Tyler approves it.
4. The character look: the face test (research 2-3 CC0 heads and show Tyler before any download), the T1 Veyrite Coat, the Veyrite longsword in the world.
5. The first effect (Measured Blow from `game/assets/characters/fx/ground_slam.gd`, recoloured), and Ruvashi beside Khorvask.
6. The Teral snap kit and the homestead; the female, civilian and dwarf bases.

## Housekeeping
- **GitHub:** main = f510ad7. PRs #29-#32 are merged.
  - The sync script v2 (`C:\LocalStudio\Tools\Sync-To-GitHub.cmd`) now merges instead of stopping, uploads leftover commits, and keeps uploads small.
  - The v5 changes from this morning (HUD hide fix, diag tests) reach GitHub on the next sync.
- Agents may not push to main (the safety check blocks it). Tyler syncs, or pushes run in a terminal tab at his request.
- Backups: `C:\LocalStudio\Backups\` (v5-before-first-playable-2026-10-29, mannequin-pre-r2-2026-10-29, v5-speed-2026-10-28, the old v4.3 desktop launcher).
