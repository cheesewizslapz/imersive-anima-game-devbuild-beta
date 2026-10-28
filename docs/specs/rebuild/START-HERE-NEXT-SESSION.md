# Start here: rebuilding Immersive Anima with Tyler (updated 2026-10-28, late)

The previous start page is kept as `START-HERE-2026-10-27.md`. Read this page first, then only the files it names. Don't redo work that is already done.

## Rules (Tyler's, all still in force)
1. **Follow canon** (`docs/review/full-game-design/`; the newest dated Tyler decision wins). Canon gaps: ask Tyler with tap options, log the answer as PROVISIONAL in `OPEN-QUESTIONS.md`.
2. **Build with Tyler.** One small step, show it, he approves. Before every build, ask a deep line of tap questions (AskUserQuestion, up to 4 per round, several rounds).
3. **One baseline per asset type** before making more of it. No bulk build-outs.
4. **The build council** (`.claude/workflows/council-review.js`, PLAYBOOK section 18) reviews every build step before Tyler sees it: at most 2 fix rounds, then show him honestly with the open problems.
5. **Research reads the real pages** and quotes them. Free tools first.
6. Ask before running Godot. Godot runs only through `python -I tests/run_suite.py`, or with Tyler's OK through his launcher.
7. Records every task: `journal/`, one line in `STATUS.md`, decisions in `studio/DECISION-LOG.md`.
Tyler had surgery on 2026-10-27 (wisdom teeth). Keep his side to quick taps.

## Where things stand (2026-10-28)
- **Base:** the real game will be a **fresh copy of the visual pilot** (`C:\LocalStudio\GameEngine\anima-visual-pilot`) in a new master folder; it has not been made yet. v4.3 is a parts bin: port its systems one at a time (HUD, saves, quests, tests). Its campaign layer (stand-in NPCs, markers) is rejected.
- **Step 0 is done:** `TARGET.md`. Look: 75% bold shapes and real light, 25% anime, alien woodland. Forest v02 is the in-game woodland detail bar. Readable play wins. 60 fps at 1080p.
- **Step 1 is done:** the pilot review is in `STEP1-REVIEW.md`. Everything is "fix"; sound is "redo"; the homestead becomes an alien farm.
- **Research (all untested in our engine):** in `docs/research/2026-10-27-*`: pro workflow, animation and rigging, every Blender area, world depth (a 20-rule checklist), alien sound, gathering interaction, and the add-on inventory. The asset standard is in PLAYBOOK section 17.
- **Add-ons:** 9 Blender add-ons are installed and load cleanly (Rigify enabled). 7 Godot plugins wait in `C:\LocalStudio\Tools\addons-inbox\godot\` for the new master.
- **Decisions are in DECISION-LOG (2026-10-27/28):**
  - gathering option A: click, card, Chop, press E once, 3 swings;
  - Field Notes, and a family-member guide;
  - farm animals: tame Ruvashi, Tharuun, and the new **Velluun** (moss-fleece, six legs; blockout only);
  - world facts: deep shade, long dusk, wet air, big pollinators;
  - a two-handed axe; hollow-wood chimes;
  - the first golden asset is the grey mannequin, and the first clip is the two-handed chop (CMU mocap reference);
  - the starting area is **150 x 150 m, built in zones**; the whole map gets reshaped over time (keep the Tree and the islands);
  - the old hub becomes normal world; the garage is gone from this game;
  - level and story are separate tracks (boosting allowed; story unlocks the world; story quests scale; catch-up after the first finish).
- **HUD:** new skin, same Layout A, theme "Teral". Tyler saw round 3 on 2026-10-28 (answers in DECISION-LOG: 45 Woodcutting XP per tree, stopping loses progress per ch60, F1 hints, family-token keepsake). He found the look "boring, doesn't pop": panels are now **near-black with a warm edge** and grades use **classic full-strength colours (D warm off-white)**. Round 4 (`hud/round-4/`) redid the **item tooltip** only: Diablo banner on top, WoW lines below, subtle crafted touches, Thaelun fan-leaf motif; small council 2/3 pass. Still a mockup; swords are stand-ins. The rest of the HUD needs a pass in the new near-black style.
- **Canon audit:** `canon-audit/` holds 484 verified findings, `00-SUMMARY.md` (131 questions in topics A-L) and `ANSWERS.md`. Topics A and B are answered; topic C is answered through Q37. **Continue with Q38-41, then D onward, 4 taps at a time.** OPEN-QUESTIONS 52-54 (item tier per instance, drop-name epithets, one picture per weapon shape) also need Tyler.

## First things to do next session
1. **Done 2026-10-28:** the item-art baseline (Neralith Longsword icon, `item-art/neralith-longsword/`) is approved. Its recipe is in DECISION-LOG. Not yet imported into Godot.
2. Continue the canon-audit questions at topic C Q38. Write each answer into `canon-audit/ANSWERS.md` and DECISION-LOG.
3. Then, with Tyler: make the fresh pilot copy (the new master), port the save-isolating test harness, and start the grey mannequin baseline (deep question round first, then the council).
4. A HUD pass in the near-black style for the other widgets (player frame, gather card, bars), using round 4's tooltip as the reference.

## Housekeeping
- Branch `claude/rebuild-docs-setup-03e30f`, PR #26 (open; Tyler merges, then runs `C:\LocalStudio\Tools\Sync-To-GitHub.cmd`). GitHub CLI is installed and signed in.
- Mother Sentinel lists 48 possible "secret" findings on the PC. Not urgent; ask Tyler when he is up to it.
