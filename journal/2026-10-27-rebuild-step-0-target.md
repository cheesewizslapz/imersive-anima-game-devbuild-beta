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
