# Quick context — read this first (one page)
Version 1 (2026-10-19). Keep under one page. Update when a big decision lands.

## The game
Immersive Anima: solo 3D anime-style adventure. Godot 4.7.2 (Forward+, Jolt), Blender 5.2.2, Terrain3D. Target PC: RTX 4060 8 GB, 16 GB RAM.
Owner and creative director: Tyler. He decides design, art, spend and anything public.

## What exists (see STATUS.md for numbers)
- `game/` — main game v4.3 (canonical). World Tree, floating islands, HUD, creatures, world data. About 70% visual completion; checks passing.
- `pilot/` — woodland visual pilot, checkpoint 26: gathering (axe, pick, rod), 11 starter resources. Art, animation and sound not yet accepted. Next: wrist/finger grip and arcs, ore audio, the rod.
- `sim/` — Living World sim. PARKED: not being built now; it will get its own sim agent later. Game agents do not work on `sim/` unless Tyler asks.
- `docs/review/full-game-design/` — paper design chapters 00–60 (items, recipes, quests, dungeons). On hold for building; the pilot is the allowed exception.

## Canon
The plan is `docs/review/full-game-design/` (chapters 00–60 + Oct 16+ decision files). Older docs are history only. See AGENTS.md > Canon.

## Settled vs open
- Settled: v4.3 is the current game; old checkpoints are history; agents work through branches and pull requests.
- Open: only the items in OPEN-QUESTIONS.md (gaps or conflicts inside canon).

## Where to look (open only what the task needs)
| Need | File |
|---|---|
| Design entry point / read order | docs/review/full-game-design/00-START-HERE.md, 59-Claude-Continuation-and-Visual-Pilot.md |
| Pilot handover | pilot/CLAUDE-RESUME.md |
| Game status | game/CURRENT_STATUS.md |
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
