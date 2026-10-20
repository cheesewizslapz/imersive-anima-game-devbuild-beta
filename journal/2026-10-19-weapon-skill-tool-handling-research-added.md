# 2026-10-19 — Weapon/skill/tool handling research added to the repo

Agent: Claude Code (cloud). Branch: `studio/research-index` (PR #14).

## What
- Tyler flagged `research/2026-10-19-weapon-skill-tool-handling-data.md` (Project doc) as one of the most important research items.
- Copied it unchanged into `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` so Codex/API agents can read it.
- Added it to `studio/RESEARCH-INDEX.md` as the first row of the animation/combat/weapons table; marked the earlier research prompt as already run.

## Research rows read
`studio/RESEARCH-INDEX.md` (animation, combat and weapons).

## Headlines of the report (so a reader knows why it matters)
- One axis rule, named marker points per item, one baked socket per hand per hold class, and a headless validator are the "right the first time" mechanism.
- 30 archetypes cover 168 class skills; sharing brings clips from 360 to about 80-90 (estimates).
- 5 conflicts (C1-C5) and 25 questions (Q1-Q25) are open for Tyler. None is resolved here.

## Not done / untested
- Nothing in the report has been tried in our engine; build specs are proposals.
- No design was changed. Questions Q1-Q25 are not yet in `OPEN-QUESTIONS.md`; adding them is the next job.
- Scan: one match for a banned word list was "trade-off" in ordinary prose; no project-specific leftovers.

## Follow-up (same day): directing every agent to the right files
- OPEN-QUESTIONS.md items 7-31: conflicts C1-C5 and questions Q6-Q25 with recommended PROVISIONAL defaults so unattended runs are not blocked. Tyler still decides.
- New `studio/TASK-MAP.md` (job -> exact files) and `studio/NONSTOP-RUN.md` (rules, stop lines, ordered queue for unattended runs).
- AGENTS.md read order now includes the task map; QUICK-CONTEXT, RESEARCH-INDEX, both agents, the console prompt and six skills (animation-and-feel, blender-asset, godot-build, godot-test, audio-pass, performance-check) point to the right files.
- Untested: whether agents follow the pointers; whether the sandbox allows Godot/Blender (the run guide tells the agent to test and report).
