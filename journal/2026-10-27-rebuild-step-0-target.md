# Rebuild step 0: one-page target — Claude Code, 2026-10-27

## Goal
Lock the look, references, tie-breaker and sound direction with Tyler on one page (`docs/specs/rebuild/TARGET.md`), checked against canon ch11, 31 and 59, before any rebuild work.

## What was made
- `docs/specs/rebuild/TARGET.md` (new).
- One line in `studio/DECISION-LOG.md`, one in `STATUS.md`.
- Branch `claude/rebuild-docs-setup-03e30f`, pull request to main.

## Wins
- All choices came from Tyler through tap questions. Options were drawn only from canon wording.
- Tyler asked for real examples. Steam store screenshots (Blue Protocol: Star Resonance, Avowed, Avatar: Frontiers of Pandora) went on a quick side-by-side page, and he picked by eye: 75% B + 25% A, using C for the world.
- Step 3 and step 4 positions are now approved, so the full plan order is confirmed.
- Smoke suite on the rolled-back master: 15/15 pass (run 20261027-204958).

## Fails
- The first look question was too abstract. Tyler couldn't pick from words alone and asked for pictures. The tie-breaker question also needed a concrete example.

## What went right (process)
- Showing picture examples settled the look in one round.
- An example in the option preview made the tie-breaker clear at once.

## What went wrong (process)
- The browser pane blocks image search and Steam pages. Three tries were lost before using the Steam appdetails API through WebFetch.

## Tools and tricks
- `https://store.steampowered.com/api/appdetails?appids=<id>&filters=screenshots` gives direct screenshot URLs for a quick hotlinked comparison page (nothing downloaded).

## Lessons
- For style choices, show pictures first, then ask. Words alone don't work. (promote to LESSONS)
- Put a one-line example in any rule or option Tyler has to choose.

## Numbers
- Suite: 15/15 smoke tests, about 5 minutes (measured).

## Untested / open
- The example screenshots weren't checked by eye; they are the first store shots for each game.
- Next: step 1 review. Tyler plays a short route, and we sort keep / fix / cut.

## Honest rating
8/10: the target is set by Tyler and fits canon. The first question round was too abstract.

---

# Continued: step 1 review, restart from the pilot, research batch — Claude Code, 2026-10-27 (later)

## Goal
Run step 1 (Tyler plays and sorts keep / fix / cut), then research everything Tyler said we don't know how to do, reading real pages.

## What was made
- Tools installed: GitHub CLI (signed in), ripgrep, jq.
- `docs/specs/rebuild/STEP1-REVIEW.md`, feedback added to `tyler-feedback.md`, OPEN-QUESTIONS 42-45.
- Research (6 reports, all researched and untested): pro workflow, animation and rigging, every Blender area, world depth (20-rule checklist), alien-world sound (golden set plus danger zones), gathering interaction. Add-on inventory is still running.
- `studio/PLAYBOOK.md` section 17: the asset standard.
- Velluun farm-animal blockout (`docs/specs/rebuild/concepts/`), rendered with headless Blender.
- Memories: baseline-first, research-reads-pages, and a deep question line before every build.

## Wins
- Tyler saw v4.3's campaign (construction-worker NPCs again) and chose to restart from the pilot, the one build he had approved. The decision came early, before more work went into v4.3.
- Many decisions made by tap questions: gathering option A, Field Notes, a family guide, farm animals (tame Ruvashi, Tharuun, the new Velluun), world facts, a two-handed axe, hollow-wood chimes, the CMU mocap route, a mannequin first and the chop first.
- Spot checks passed: CMU allows use in sold products (opened page), Godot name suffixes match the docs, Thaelun and Veyrite are canon names.

## Fails
- My first searches used only search summaries. Tyler had noticed this happening before, and he was right. Fixed by rule.
- One Python write turned `\a` in a path into a bell character. Fixed by writing scripts to a file.
- The first blockout render hid B's strands and cut off C. Caught on my own check before Tyler saw it.

## Lessons
- Read the real page, always. (promote to LESSONS)
- The pilot's gathering was 32 checkpoints of code-solved arms. Code can't fix bad weights or a missing clip. (promote)
- Check canon before answering a design wish. The farm and the instrument were gaps, not contradictions; the Ruvashi and Tharuun already existed.

## Untested / open
- Everything researched is untested in our engine. The first proof is the grey mannequin rig plus a two-handed chop, then the 30 x 30 m world corner.
- 48 "secret" findings from Mother Sentinel still need Tyler (later; he is recovering from surgery).

## Honest rating
7/10. Good decisions and real research, but nothing new runs in the game yet. That is expected for a review and research step.

---

# Continued (2026-10-28): add-ons, HUD rounds 1-3, build council, canon audit — Claude Code

## What was made
- 16 add-ons verified by 16 independent checkers and hash-checked; 9 Blender add-ons installed and load-tested (Wiggle 2's motion test inconclusive).
- HUD: a 5-pitch design panel with 3 judges, then rounds 1-3 on the Teral theme with the build council each round (5.8, 6.6, 6.6 out of 10; never a blocker; fix-first each time).
- Build council created (saved workflow plus PLAYBOOK section 18).
- Canon audit council: 586 agents, 518 findings, 484 kept after skeptics; summary and 131 questions. Spot-checked 2 major claims against canon lines myself; both real.
- Many decisions logged (see DECISION-LOG 2026-10-27/28).

## Fails
- Several AskUserQuestion rounds came back empty when Tyler typed instead; I logged provisional defaults rather than guess big ones.
- Store screenshots never show game HUDs; the UI database site was blocked. Mocking up our own HUD worked better.
- The session got very long; Tyler noticed slowdowns and some mistakes, so we are switching sessions.

## Lessons
- Council rounds catch real canon slips (Rage vs Resolve, invented quests) before Tyler sees them. Keep the council.
- Long sessions degrade; hand off at natural breaks with a tight start page. (promote)

## Honest rating
7/10. Big, verified design progress and a working review system, but still no new in-engine build.
