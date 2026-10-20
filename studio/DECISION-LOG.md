# Decision log
One line per decision: date, decision, who decided, why, where it is recorded. Newest at the bottom.

- 2026-10-19 — New private repo is the shared record for all agents; the older garage repo is retired from use. — Tyler.
- 2026-10-19 — The current game is v4.3; older checkpoints are history and moved out. — Tyler.
- 2026-10-19 — Agents work on branches and pull requests; `main` changes only by Tyler's approval. — Tyler.
- 2026-10-19 — Sim is parked; game agents leave sim/ alone; a dedicated sim agent comes later. — Tyler.
- 2026-10-19 — PC is the master copy; GitHub is synced from it with Sync-To-GitHub.cmd. — Tyler.
- 2026-10-19 — Canon is docs/review/full-game-design (chapters 00–60 + Oct 16+ decisions); older docs are history and lose automatically. Earlier 11 open questions closed by this rule. — Tyler.
- 2026-10-19 — Level cap is 100 for Arc One's region; Arc Two raises it. Store XP/levels in 64-bit numbers so the later raise needs no save migration. — Tyler.
- 2026-10-19 — Pilot grip/arcs: cheap route (code only; no new Blender clips; source animation library untouched), extended to reshape axe and pick arcs in code (separate wind-up height, wrist cock, wrist snap per tool). — Tyler.
- 2026-10-19 — The pilot seal script writes to `C:\LocalStudio\Docs\review\full-game-design` and `C:\LocalStudio\Assets\original` remain approved. — Tyler.
- 2026-10-19 — Pilot grip tuning on the grey reference body is accepted as possibly temporary; open question 5 (representative character) stays open. — Tyler.
- 2026-10-19 — Pilot hip/torso weight approved now (carries over to any final character); code only, no new clips, checkpoint-27 body switchable (`body_mode`, `-- --body-legacy`). — Tyler.
- 2026-10-19 — Checkpoint-28 body work held in an isolated copy and not sealed, because another session was editing the master pilot under the same checkpoint number; seal order is for Tyler to decide. — Claude (pending Tyler).
- 2026-10-19 — MMORPG Asset & Animation Playbook accepted as a procedure source to test, not as settled rules: added to studio/PLAYBOOK.md section 16; crowd-character triangle budget (8–20k) listed beside the hero budget (30–60k), which applies to the player body is open. — Claude (pending Tyler).
- 2026-10-19 — Standing rule: every agent reads the matching rows of studio/RESEARCH-INDEX.md before building, does and indexes more research when there is a gap, and journals as it works (AGENTS.md v2, rules 8-9; agents, skills and console prompt updated). Research stays evidence, not design; canon decides design. — Tyler (asked in chat), written by Claude.
- 2026-10-19 — Pick wrist: impact wrist extension limit of 25 deg used as a PROVISIONAL test line (no sourced number exists); pick impact shaft angle 35 deg, reach-limited per action (nine steps back to 16.26) at the arm solver's own limit; elbow dropped (ELBOW_DROP 0.6) on the pick only because it flexed the axe wrist to 59 deg. Switches: `-- --pick-phi 16.26`, `-- --elbow-high`. Not sealed. — Tyler ("drop the elbow"), Claude (numbers, pending Tyler's live look).
- 2026-10-19 — Pilot impact audio: per-material CC0 clip pools (Kenney Impact Sounds; stone = mining clips, wood = original chop + heavy wood), random no-repeat with pitch and volume spread; stone -18 dB, wood -17 dB. Not listened to. — Claude (pending Tyler's listening verdict).
- 2026-10-19 — Weapon prep (queue items 4-6) written as drafts only: marker/socket format 0.1.0 (PROVISIONAL on OQ 20-22, 25, 29), pilot hold validator skeleton (runs; thresholds PROVISIONAL OQ 23), skill-to-motion map generated from canon data (136 settled, 32 open). No item or checkpoint changed. — Claude (pending Tyler on OQ 16-17, 20-23, 32-35).
- 2026-10-19 — Adventure hold released: the pilot is good enough; the build lead may use chapters 44/55/56 and the chapter 48 workflow; build every part of levels 1-40 into the v4.3 game with the pilot homestead/forest/gathering as the starting area; rough first in playable stages, then tweak while playing; provisional defaults; do not stop Tyler for routine fixes (resolves OQ 36, option b). — Tyler.
