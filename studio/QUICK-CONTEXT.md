# Quick context — read this first (one page)
Updated 2026-10-30. Keep under one page. Update when a big decision lands.

## The game
Immersive Anima: solo 3D anime-style adventure. Godot 4.7.2 (Forward+, Jolt), Blender 5.2.2, Terrain3D. Target PC: RTX 4060 8 GB, 16 GB RAM.
Owner and creative director: Tyler. He decides design, art, spend and anything public.

## What exists (see STATUS.md for numbers)
- PC master is the v5 rebuild (`GameEngine/immersive-anima-v5` under the LocalStudio root), according to the 2026-10-28 decision log and progress board. `game/` is the earlier v4.3 game and a parts source; its old completion percentage is historical, not a current game-wide assessment. Confirm the PC-to-repo sync before relying on a mirror.
- `pilot/` — woodland visual pilot; checkpoint 31 is recorded as sealed, with later work unsealed. See `pilot/CLAUDE-RESUME.md` and `STATUS.md` for what was tested and what remains unaccepted.
- `sim/` — Living World sim. PARKED: not being built now; it will get its own sim agent later. Game agents do not work on `sim/` unless Tyler asks.
- `docs/review/full-game-design/` — canon design chapters 00–60 and qualifying later decisions; authored records are not proof of finished gameplay. The 2026-10-19 adventure hold was released; later decisions set a first-playable focus.

## Canon
The plan is `docs/review/full-game-design/` (chapters 00–60 + Oct 16+ decision files). Older docs are history only. See AGENTS.md > Canon.

## Settled vs open
- Settled: v5 is the recorded PC rebuild master; agents work through branches and pull requests. Tyler's 2026-10-30 instruction preserves the existing map, World Tree, floating islands and game layout.
- Open: check OPEN-QUESTIONS.md against later dated decisions; its historical entries can be stale. Do not silently settle genuine canon gaps.

## Where to look (open only what the task needs)
| Need | File |
|---|---|
| Design entry point / read order | docs/review/full-game-design/00-START-HERE.md, 59-Claude-Continuation-and-Visual-Pilot.md |
| Pilot handover | pilot/CLAUDE-RESUME.md |
| Current slice and audit | studio/PROGRESS-BOARD.md; docs/plans/2026-10-30-whole-game-studio-audit.md |
| Earlier v4.3 status | game/CURRENT_STATUS.md |
| Sim goals | sim/MAIN-GOAL.md |
| Methods | studio/PLAYBOOK.md |
| Research (read the rows for your task before building) | studio/RESEARCH-INDEX.md |
| Which files for which job | studio/TASK-MAP.md |
| Running unattended / non-stop | studio/NONSTOP-RUN.md |
| Weapons, grips, skills, tools (most important research) | docs/research/2026-10-19-weapon-skill-tool-handling-data.md |
| Past mistakes | studio/LESSONS.md |

## Reading rules (save tokens)
1. Read this page, STATUS.md and OPEN-QUESTIONS.md; then only the files your task needs.
2. Search (grep/find) for the section you need before opening a whole file. Read large files in parts.
3. Never open `.html` atlases, `.json`/`.res`/`.tres` data dumps, images or assets in full; search inside them.
4. Do not re-read a file already read in this session.
