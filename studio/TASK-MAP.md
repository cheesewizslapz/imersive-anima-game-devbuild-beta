# Task map: which files to read for which job
Version 1 (2026-10-19). Every agent: after AGENTS.md read-order steps 1-4, find your job here and open exactly these files. Name them in your journal. Add a row when you create something new.

Paths are repo-relative. "Project doc" items live in the claude.ai Project (read with `project_read`), not the repo.

## Always (every job)
`AGENTS.md`, `studio/QUICK-CONTEXT.md`, `STATUS.md`, `OPEN-QUESTIONS.md`, `studio/LESSONS.md`, `studio/RESEARCH-INDEX.md`.

## Jobs
| Job | Read | Also use |
|---|---|---|
| Weapon, item, grip, socket, sheath/stow or hold-pose work | `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (card for your weapon; axis rule; socket and validator sections; tools table) | OPEN-QUESTIONS 7-31 (provisional defaults); `docs/research/2026-10-15-weapons-and-grips-queued.md`; `docs/review/full-game-design/` ch.25 (weapon forms) and `weapon_profiles.csv`; skills `blender-asset`, `godot-build`, `godot-test` |
| Class skill animation, skill-to-motion mapping, clip planning | same weapon-handling report (archetype map, timing table, clip budget) | canon ch.04 and ch.35 plus `class_abilities.csv`, `ability_targeting.csv`, `ability_execution_contracts.csv`; `docs/research/2026-10-15-natural-motion-research-pack.md`; skill `animation-and-feel` |
| Gathering and profession tool animation (axe, pick, rod, shears, kits) | `docs/research/2026-10-19-mmorpg-gathering-animation-methods.md`; weapon-handling report (general skills and profession tools tables) | `pilot/CLAUDE-RESUME.md`; canon ch.60 and `gathering_equipment_contract.json`; `docs/specs/2026-10-19-gathering-animation-research.md` |
| Pilot checkpoint work | `pilot/CLAUDE-RESUME.md`, `pilot/README.md`, `studio/NONSTOP-RUN.md` if unattended | gathering methods research; weapon-handling report; skills `godot-test`, `performance-check`, `lookdev-review` |
| Sound, ambience, impacts | `docs/research/2026-10-19-alien-jungle-soundscape.md`; `docs/specs/2026-10-19-pilot-jungle-ambience.md` | skills `audio-pass`, `asset-licence`; `studio/ASSET-LICENCES.md` |
| 3D asset or model (Blender to Godot) | `studio/PLAYBOOK.md` (esp. section 16), `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` | weapon-handling report if the asset is held or worn; skill `blender-asset` |
| Art for levels 1-40 (materials, tools, buildings, set dressing): extend or rerun | `journal/2026-10-20-art-track.md`; generators `C:\LocalStudio\Assets\original\art-1-40\generators\` (copy: `docs/specs/art-1-40/generators/`; one command per family: `python -I pipeline.py <materials|tools|buildings|env|reskin>`, then `build_manifest.py`) | v4.3 `data/campaign/art_manifest.json`; OPEN-QUESTIONS ART-1..6; skills `blender-asset`, `lookdev-review` |
| Performance / frame time | `studio/PLAYBOOK.md` budgets; `pilot/CLAUDE-RESUME.md` | skill `performance-check` |
| Design question, contradiction, big choice | canon `docs/review/full-game-design/00-START-HERE.md`; `OPEN-QUESTIONS.md` | skill `decision-memo`; add to OPEN-QUESTIONS, never resolve silently |
| New feature | skill order in AGENTS.md (feature-spec first) | research rows for the topic |
| Living World sim | parked: only if Tyler asks; `sim/MAIN-GOAL.md` | Project docs listed in the index |
| Anything with a research gap | skill `research`, save in `docs/research/`, add an index row | ask Tyler before adopting what you find |

## Ending every job
Journal entry in `journal/` (list the files and index rows you used), one line in `STATUS.md`, decisions in `studio/DECISION-LOG.md`, pull request.
