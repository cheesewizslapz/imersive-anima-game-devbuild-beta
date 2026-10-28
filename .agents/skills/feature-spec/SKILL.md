---
name: feature-spec
description: Write a one-page design spec for any new feature, system, creature, item set, area or quest before building it.
---

# Feature spec
1. Read AGENTS.md rules, STATUS.md, OPEN-QUESTIONS.md and the design chapters that touch this feature. List what you read.
2. Write `docs/specs/<feature>.md` with these headings:
   - Player goal: what the player does and feels, in two sentences.
   - Pillar and loop: which pillar it serves, which loop (30 s / 5 min / session) it feeds.
   - Rules: states, inputs, outputs, edge cases, failure cases.
   - Numbers: every tunable value with a starting number and where it will live (data file, not code).
   - Feedback: what the player sees and hears for each state.
   - Save data: what persists and in what format.
   - Dependencies: systems, assets, scenes it touches.
   - Tests: how "done" will be proven in the engine.
   - Cheap route vs better route: cost, risk, lock-ins.
   - Cut list: what is out of scope.
   - Open questions for Tyler.
3. Check every line against settled design; conflicts go to OPEN-QUESTIONS.md, never resolved silently.
4. Hand over for Tyler's yes before building.
