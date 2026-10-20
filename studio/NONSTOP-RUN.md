# Unattended (non-stop) run guide
Version 1 (2026-10-19). For any agent running while Tyler is away, for example Claude Code in a sandbox. Read after AGENTS.md.

## Rules for working alone
1. Take the next item in the queue below. Do one change at a time, run its check, then continue. Never batch unproven changes.
2. Branch `agent/<topic>`, commit after each finished item, push the branch. Open one pull request per topic. Never push to `main`.
3. Journal as you go: open `journal/<date>-<topic>.md` at the start; append after each item (what changed, what you ran, result, "untested" where true).
4. Stop lines, do not cross them even if idle: anything paid, public, irreversible or outside this repo; sealing a checkpoint (Tyler must watch it live); resolving an item in OPEN-QUESTIONS (use its PROVISIONAL default and label it); deleting files (move to a `_to_delete/` folder); files over 50 MB; secrets or personal paths in any file.
5. Hit a decision only Tyler can make: write it into OPEN-QUESTIONS (options, costs, recommendation), take the provisional default or move to the next queue item. Do not wait and do not guess silently.
6. Failing check or crash twice in a row: stop that item, write what you saw in the journal, take the next item.
7. Cost: prefer cheap routes (see AGENTS.md rule 10). Do not start long fan-outs or research runs over 1M tokens without Tyler.
8. Before any item: read the TASK-MAP rows for it. If research is missing, follow AGENTS.md rule 9.
9. End of run: update the journal, one dated STATUS.md line, DECISION-LOG for new decisions, PR open, then a short "Needs Tyler" list at the top of the journal.

## Sandbox note
If the sandbox blocks Godot, Blender, the pilot folder on the PC, or network, say so in the journal and switch to items that need only the repo (docs, data, scripts, tests written but not run, marked untested). Test once at the start: can you run `godot --version` and write inside the repo? Report the result.

## Queue (ordered; check `STATUS.md` and `pilot/CLAUDE-RESUME.md` for current state first)
| # | Item | Done when | Needs Tyler later |
|---|---|---|---|
| 1 | Pick wrist: still about 50 deg extension; fix with the pilot's existing check scripts, one change at a time | check script reports the wrist inside the limit; before/after numbers in journal | Watching it live before any seal |
| 2 | Material-impact sounds and mining sound (CC0 impact files already on disk; log each in `studio/ASSET-LICENCES.md`; respect reduce-motion) | sound plays on strike in the pilot; licence rows written; test or "untested" stated | Listening verdict |
| 3 | GPU breakdown with `Run-GPU-Breakdown.cmd`: measure only, no changes | numbers in journal against the 4060 budget | Decide on any fixes |
| 4 | Weapon handling Route A groundwork per the weapon-handling report: write the marker-empty and socket-table format as data using the PROVISIONAL axis rule (OQ 20); no mass re-export of items | format file + one sample item described in `docs/specs/`; marked untested | Confirm axis rule (OQ 20) |
| 5 | Weapon handling Route B: headless validator script skeleton (frame sampling, grip-seat and tip-above-floor checks) run on the one existing item set | script runs headless or is marked untested with reason; first results in journal | Threshold tuning (OQ 23) |
| 6 | Build the skill-to-motion map from canon data files, not by hand; list the open rows | generated table in `docs/specs/`, differences vs the report listed | OQ 16-17 |

Items 4-6 are preparation only; they must not change existing items or checkpoints.
