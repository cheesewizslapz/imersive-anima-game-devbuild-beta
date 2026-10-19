# Immersive Anima — shared game workspace

Solo 3D anime-style game. Godot 4.7.2, Blender 5.2.2, Terrain3D addon, Forward+ renderer.
This repo is the shared, up-to-date record for every agent and tool working on the game (Claude, Codex, API agents).
Update it after big changes, new research or new decisions.

## Layout
- `game/`  — main game, v4.3 (canonical). Heavy assets and world data are not here yet (Phase 2).
- `pilot/` — woodland visual pilot (separate project, checkpoint 26). Models, evidence and .blend files not included.
- `sim/`   — Living World sim (current build: herds-wip) plus its research packet.
- `docs/`  — game design chapters (`docs/review/full-game-design/00-START-HERE.md` first), hub, handoffs, research, workflows.
- `docs-archive/` — older mirror of the hub and research.
- `STATUS.md` — honest done / not-done list. `OPEN-QUESTIONS.md` — design contradictions waiting for a decision.

## Rules for any agent
1. Read `STATUS.md` and `OPEN-QUESTIONS.md` before starting.
2. Design chapters 00–60 are paper design; the adventure build is on hold. The pilot is a bounded exception.
3. Never commit secrets, API keys, tokens, usernames, server addresses or personal paths.
4. Back up before overwriting; prefer moving to deleting; ask the owner before anything irreversible, paid or public.
5. Verify numbers by running them. Say plainly what is not accepted yet.
6. Record changes in `STATUS.md` (one dated line) and put long notes under `docs/handoffs/`.
7. Files over ~50 MB, raw audio (licence forbids sharing) and saves stay out of the repo.
