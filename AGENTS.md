# AGENTS.md — rules for every agent on Immersive Anima
Applies to Claude Code, Codex, Console/API agents and any helper. Version 1 (2026-10-19).

## The project
Solo 3D anime-style game. Godot 4.7.2 (Forward+, Jolt physics), Blender 5.2.2, Terrain3D addon. Owner: Tyler (final say on design, art, spend and anything public).
Hardware target: RTX 4060 8 GB VRAM, 16 GB RAM, Windows.

## Read before any task (in this order)
1. `STATUS.md` — what is done, what is not, what is next.
2. `OPEN-QUESTIONS.md` — design contradictions. Never resolve one silently.
3. `studio/LESSONS.md` — mistakes already paid for. Do not repeat them.
4. The files for your task (design entry point: `docs/review/full-game-design/00-START-HERE.md`).

## Hard rules
1. Work on a branch `agent/<topic>` (or `<tool>/<topic>`) and open a pull request. Never push to `main`.
2. Never write secrets, API keys, tokens, usernames, server addresses or personal paths into any file. Use `%USERPROFILE%`, `%LOCALAPPDATA%` or repo-relative paths.
3. Settled design stays settled. When sources disagree, list options with costs, recommend one, and add it to `OPEN-QUESTIONS.md`. Tyler decides.
4. Never claim something works unless you ran it. Say "untested" plainly. A failed close-up or failed test outranks an optimistic status line.
5. Back up before overwriting; move instead of delete; ask Tyler before anything paid, public, irreversible or outside this repo.
6. No file over 50 MB. No raw licensed audio, saves, caches or `.godot/`. Log every outside asset in `studio/ASSET-LICENCES.md`.
7. The adventure build (chapters 00–60) is paper design on hold; the woodland pilot is the bounded exception. Do not widen scope without Tyler.
8. Every task ends with: a journal entry in `journal/`, one dated line in `STATUS.md`, and any new decision in `studio/DECISION-LOG.md`.
9. Keep cost low: read only what the task needs, prefer the cheap route, state when an expensive route is worth it and why.

## Where things go
| What | Where |
|---|---|
| Game code, scenes, assets | `game/` (v4.3, canonical) |
| Visual pilot | `pilot/` |
| Living World sim | `sim/` |
| Design chapters, research, handoffs | `docs/` |
| Studio playbook, lessons, decisions, licences | `studio/` |
| Work journal (all agents) | `journal/` |
| Agent definitions | `.claude/agents/` |
