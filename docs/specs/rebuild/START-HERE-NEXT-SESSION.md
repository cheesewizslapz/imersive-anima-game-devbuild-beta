# Start here: rebuilding Immersive Anima with Tyler (written 2026-10-27)

You are starting a fresh session. Read this page, then the files it names. Do not re-research or re-plan what is already decided below.

## Rule 1: follow canon
Tyler: "the biggest thing is to follow canon."
- Canon is `docs/review/full-game-design/`: chapters 00-60 plus the `sources/` decision files dated 2026-10-16 or later. The newest dated Tyler decision wins.
- Every place, NPC, quest, item, creature, class, skill, name and number comes from canon. Check canon before you build anything.
- If canon doesn't cover something, ask Tyler with a few tap options plus a recommendation. Log the choice as PROVISIONAL in `OPEN-QUESTIONS.md`.
- If two canon sources disagree, never pick silently; ask Tyler.
- Research (`docs/research/`) tells you HOW to build. Canon decides WHAT the game is.

## Rule 2: build WITH Tyler
- One small step at a time. Show it (a picture, a short clip or a quick play), and Tyler approves before the next step.
- Ask lots of questions, always as tap-to-answer choices (AskUserQuestion: up to 4 questions, short options, previews where visual). No walls of text.
- No long unattended runs and no fan-out agents unless Tyler asks.
- Ask before running Godot. Tyler often runs other heavy projects. Godot runs only through `python -I tests/run_suite.py` in the game folder, which isolates his saves and allows one Godot at a time.

## Why we are rebuilding
- An unattended Console session built a lot on 2026-10-23/24, and Tyler disliked all of it: look, UI and markers, sounds and play. It never asked him and chose quantity over quality.
- It was rolled back on 2026-10-27 to the state of 2026-10-22. The rollback was merged (PR #22) and synced. The Console work is backed up in `C:\LocalStudio\Backups\console-session-2026-10-23-rolled-back\`.
- Tyler's other feedback is in `docs/specs/rebuild/tyler-feedback.md`. The player had no guide and couldn't figure anything out. The stand-in NPCs were 15 ft tall construction workers. Keep adding his feedback to that file.

## What exists now (rough, not accepted)
- Game master: `C:\LocalStudio\GameEngine\immersive-anima-v4.3` (Godot 4.7.2, not git; the PC sync copies it to the repo's `game/`).
- Start a new character to begin at the woodland homestead (the pilot's house, forest and gathering). The garage hub is gone.
- Built: a campaign profile separate from the real saves; the quest runner reading all canon quest data; dialogue; NPC spawning; encounters; combat for 7 classes; professions; graves; dungeons D13/D01/D02/D03. The opening plays OPEN01-17 to Dena's inn in a headless test.
- Rough parts: everything is stand-ins and greybox; areas after MQ03 are untested; the look is unaccepted; no performance check since the build.
- Details: `docs/specs/build-1-40/HANDOFF-2026-10-22.md` (written for the old plan; the facts still hold).
- Not wired in: the art-track assets in `assets/art/` with `data/campaign/art_manifest.json` (unreviewed), and Tyler's woodland weapon set (`docs/specs/build-1-40/tyler-woodland-weapons.md`: D13 boss drop, tools crafted at 10, no new abilities).

## The plan (from `docs/research/2026-10-27-solo-mmorpg-build-method.md`)
0. **One-page target.** Look keyword, 3-5 reference images Tyler picks, a tie-breaker rule, 2 sound pillars. All checked against canon chapters 11, 31 and 59.
1. **Review.** Tyler plays a short route; you ask keep / fix / cut questions on movement, camera, combat, look, UI and sound. Build nothing in this step.
2. **Feel.** Tune movement, camera, combat and gathering in a greybox test area, one thing at a time. The output is a measurement sheet.
3. **Golden references.** Character and world shaders, a style room, the UI theme, a reference sound set, and the NPC look approved by Tyler, with a scale check.
4. **Player guide and onboarding.** Research how other games do it, ask Tyler, show a mockup, get approval, then build on the existing WoW-style HUD.
5. **Paths and towns.** The homestead and forest first, then the whole 1-40 route roughed out at canon positions (`terrain_fit.json`). Tyler walks it.
6. **Story, characters and NPCs**, zone by zone from canon.
7. **Vertical slice**, then zone-by-zone production and polish.
Tyler confirmed the order on 2026-10-27, except step 3 and step 4's position, which he has not approved yet: ask him.

## First thing to do
Start step 0. Ask Tyler the first round of tap questions:
- the look keyword (offer options grounded in canon chapters 11, 31 and 59);
- which reference games feel closest;
- the tie-breaker rule;
- the sound direction.
Write the answers into `docs/specs/rebuild/TARGET.md`.

## Housekeeping
- Branches are `agent/<topic>` and go through PRs. Never push to main. Tyler merges, then runs `C:\LocalStudio\Tools\Sync-To-GitHub.cmd`.
- Records: `journal/` as you work, one line in `STATUS.md`, and decisions in `studio/DECISION-LOG.md`.
- Memory notes load automatically: building together, asking interactively, keeping it short.
