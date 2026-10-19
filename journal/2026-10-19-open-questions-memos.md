# Decision memos for open questions 1–11 — lead designer agent, 2026-10-19

## Goal
Give Tyler a clear decision on each of the 11 contradictions in OPEN-QUESTIONS.md. Done meant one memo with sources quoted, options, costs and a recommendation per item, linked from OPEN-QUESTIONS.md.

## What was made
- `docs/decisions/2026-10-19-open-questions-1-to-11.md` (memo)
- `OPEN-QUESTIONS.md` (link plus a one-line status per item)
- This journal entry, one STATUS.md line, two LESSONS.md lines
- Branch `agent/open-questions-memos` and its pull request

## Wins
- Found that 8 of 11 already have a dated later Tyler decision. The real remaining choices shrink to 3 (avatar, loot, dragon/demon).
- Traced "avatar: alien" to the 2026-10-11 Avatar V1 handoff, which no index pointed to.

## Fails
- First attempt to create the branch failed (403, token lacked write access); it worked after Tyler granted access.
- `git clone` timed out (private repo, no credentials in the shell), so all reading went through the API and code search. That was slower and more expensive.
- Several sources were seen only as search snippets, not read in full (named in the memo).
- Chapter 54 itself was not read; its claim is cited from `publish_review.py`.

## What went right (process)
- Starting from the latest decision record (Mechanics-Review-Decisions) instead of the oldest proposal showed most items were stale, not open.

## What went wrong (process)
- Broad code searches returned large outputs. Searching with the `path:` filter first would have been cheaper.
- In my first reply I recommended sim work, missing that DECISION-LOG parks sim/ for game agents. I caught it only after reading DECISION-LOG.

## Tools and tricks
- GitHub code search with `repo:` plus a distinctive phrase ("500 years", "orange warrior") finds every source of a contradiction quickly.

## Lessons
- A contradiction list goes stale fast; check the newest decision record before treating an item as open. **(promoted)**
- Read DECISION-LOG before proposing work, not just STATUS. **(promoted)**

## Numbers
- 11 items: 8 confirm-only, 3 real choices (counted from the memo).
- No measurements; no code run.

## Untested / open
- Nothing here touches the game; there was nothing to test.
- Tyler to reply per item. Candidate new questions: first-mount affordability, presenting the ending in a shared world, migrating the game's 9-skill data to 17.

## Honest rating
7/10. Useful and well sourced, and it should cut the open list to three real decisions, but some quotes rest on search snippets rather than full reads.
