# HUD round 3 shown, round 4 item tooltip, canon audit topics B and C: Claude, 2026-10-28

## Goal
Follow `docs/specs/rebuild/START-HERE-NEXT-SESSION.md`. First show Tyler HUD round 3 with the council's honest list and ask its questions. Then continue the canon-audit questions from topic B, with each answer recorded. "Done" meant Tyler had seen round 3, every answer was written to ANSWERS.md and DECISION-LOG, and any new build was council-reviewed before he saw it.

## What was made
- Branch `claude/canon-audit-hud-round-3-4be7c2`.
- `docs/specs/rebuild/hud/round-4/`:
  - `r4-tooltips.html/.jpg`: the WoW-style and Diablo-style tooltips side by side.
  - `r4-combined.html/.jpg`: the first combined version.
  - `r4c.html`: the final combined tooltip, one page with URL states. Renders: `r4c-day`, `-night`, `-125`, `-150`, `-175`, `-200` (Lv 7, requirement not met).
  - `render.ps1`: headless Edge with a `-Query` option.
  - The pilot background JPGs.
  - Both council verdicts: `council-round4-fix0.json` and `council-round4-fix1.json`.
- Records:
  - `canon-audit/ANSWERS.md`: HUD round 3 answers, topic B complete, topic C Q26-37.
  - `studio/DECISION-LOG.md`: 9 dated lines.
  - `OPEN-QUESTIONS.md`: items 47-54.
  - `studio/ASSET-LICENCES.md`: the fonts, flagged for 3 rounds.

## Wins
- Tyler saw round 3 with the honest council list.
- He answered the 4 HUD questions:
  - Woodcutting XP is 15 per timber.
  - Stopping a chop loses progress, as ch60 says.
  - F1 toggles hints.
  - The keepsake is a family token.
- The tooltip went from "boring, doesn't pop" to a combined Diablo-banner and WoW-lines design Tyler chose himself. The small council passed it 2 of 3 on the second round (Canon 8.5, Tyler's eye and art 7.5, readability 7.5), with no blockers. Every number was re-derived from canon data:
  - power 15 × 1.08 = 16, so +7 over the starter's 9
  - affixes × band 2
  - one enhancement slot at tier 2
  - the starter is grade D, tier 1
- After the council, text sizes 125/150/175/200% were rendered and checked. Nothing clips.
- Canon audit:
  - topic B answered in full (Q17-25)
  - topic C answered through Q37
  - Q19 turned out to be canon already: ch13 housing claims let players build anywhere.

## Fails
- The first render of the Diablo footer wrapped lines. Caught on my own crop and fixed.
- The first combined version failed the small council 0 of 3 because of:
  - the blue name on the blue wash
  - a fixed-height banner that clipped at 200% text
  - a Power-only comparison
  - no world feel
  - a candlestick-like leaf
  - clip-art swords
- After fix round 1, sizes between 100% and 200% still broke. The council's readability seat found it at 150% and 174%, because I had only rendered the two ends.
- Both swords are still stand-in sketches.
- Nothing is built in Godot.

## What went right (process)
- Showing two contrasting versions (WoW and Diablo) let Tyler point at what he liked ("the Diablo item and name at the top with the banner"). That was faster than more question rounds.
- Asking the council's design questions as taps between fix rounds kept Tyler deciding and the fixes targeted.
- Checking canon before writing tooltip text found the starter's real grade, the trade rule and the affix names, so nothing was invented except tagged flavour lines.

## What went wrong (process)
- I rendered only 100% and 200% text and called the scaling done. The middle sizes broke.
- I nearly asked a question (Q32) with a reason I hadn't checked. I checked before recording, and canon agreed.

## Tools and tricks
- One HTML page with URL states (`?bg=night&ts=1.5&lvl=7`) gives every render from one source, so no page goes stale.
- CSS `--ts` scales every font size, and the card width grows with it.

## Lessons
- Test the whole range, not just the ends: 100/125/150/175/200% for text scale. (promote)
- Two contrasting mockups beat one "safe" mockup when the owner says "boring". (promote)
- A council seat per concern can be smaller for small widgets. 3 seats caught everything 5 would have.

## Numbers
- 2 small-council runs, 4 agents each:
  - about 397k subagent tokens and 5.1 min (measured)
  - about 432k subagent tokens and 4.9 min (measured)
- Contrast as measured by the council: name about 3.6-3.9:1 before lightening (large text), pill 4.8:1, dim affix names 6.4:1. These were not re-measured after the name was lightened to #4a9cff, which should be higher.

## Untested / open
- Not built in Godot. The arrow, ✕ and ✦ symbols may be missing from the font in Godot.
- The lighter name blue, the per-line arrows and the in-between sizes went in after the second council and were checked by me only.
- No controller, pinned or no-hover state drawn (ch11/ch38).
- No dusk background, because the pilot has no dusk capture.
- Next: one painted Neralith Longsword icon as the item-art baseline. It needs a question round first.
- Canon audit: topic C Q38-41, then D onward.
- OPEN-QUESTIONS 52-54 need Tyler.
- The rest of round 3's HUD list (bag count, patch slot, wood stain and others) is superseded by the near-black panel decision and still needs a new HUD pass.

## Honest rating
7.5/10 for the tooltip as a mockup. Tyler picked its direction himself, and it now fits the world and canon. It is still stand-in art and untested in the engine. This is progress: round 3's tooltip was rated "boring".
