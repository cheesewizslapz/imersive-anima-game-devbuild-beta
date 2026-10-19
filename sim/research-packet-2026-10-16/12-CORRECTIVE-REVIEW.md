# Corrective review after the user's autonomy clarification

October 16, 2026. **Whole-project status: NOT COMPLETE.** This report supersedes the earlier suggestion that labelling work allowances and choice weights as assumptions was sufficient.

## User requirement

Nature supplies environmental and bodily processes. The person chooses through their own mind, memory, experience, feelings and relationships. There is no prescribed working day, water-first schedule, invention timetable, profession path or collective agreement. The agreed founders and starting knowledge remain the starting conditions. The catalogue must not leak solutions into people's minds.

## What changed in this section

- The constructor and runner require an explicit diagnostic or nature-only mode. The default people run fails before building a map or creating output. Older loaded instances without a mode also fail before advancing.
- Nature-only mode contains no people and does not dispatch any human routines. A zero-band placement bug was corrected: the former loop could place one band even when zero was requested. Nature runs continue through their requested duration despite a zero human population.
- The rejected people model remains accessible through `--legacy-diagnostic` for reproduction, including its imposed schedule and other known defects. It is not repaired autonomy. Narrow conservation and observation repairs remain preserved.
- Logs and exported JSON identify the mode. Newly generated viewers show the limitation, and no longer claim everything came from people's own choices. Previously exported historical HTML files are unchanged.
- The new `action_execution.py` is a separate, unintegrated foundation. It records performed duration, carries unfinished action progress across midnight, supports explicit interruption/resumption/abandonment, prevents overlapping actions for one person, and stops at completion to permit another choice before further time passes. It has no daily allowance, preferred task, output grant or learning award.
- Action durations in the new tests are synthetic. The module does not implement or validate effort, fatigue, sleep, thirst, materials, learning, senses or decision-making. A choice reference is traceability scaffolding, not proof that a genuine mind chose it. External physical interruptions and continuous effects still need integration.

## Current replacement map

| Area | Existing source anchors | Status and required replacement |
|---|---|---|
| Private memory and choices | `Memory`, `_decide`, `_plan_forage`, `foraging.plan_trip` | Private records are useful. Fixed score bonuses, exploration probability and reset schedules are rejected. Build connected personal perceptions, beliefs and deliberation before re-enabling people. |
| Actions and bodies | `_band_day`, `_day_time`, `_work`, `_drink`, `_consume`, `_sickness`, `_night_risk` | Rejected daily allowance and water-first phases remain diagnostic only. Elapsed-action foundation exists separately; physical process coupling, chosen fetching/eating/resting, fatigue and health remain unfinished. |
| Making and learning | `_materials`, `_teach`, `_pressure`, `_discover_and_learn`, `knowledge.RATE` | Historical invention lottery, automatic facilities and copying knowledge remain diagnostic only. Replace with chosen attempts, observations, practice, communication and physical materials. |
| Sharing and society | `_need_and_surplus`, `_leadership`, `_outbreak_response`, `_consider_move`, `_consider_split`, `_barter`, `_consider_raid`, `_marriage_migration` | Conservation corrections preserved. Authority, participation, communication, travel and each person's response are still missing or imposed. |
| Childhood and life | `_founder_families`, `_pair_up`, `_lifecycle`, `_birth`, `_yearly` | Founding configuration and continuing life must be distinguished. Pregnancy, childcare, individual learning and bodily development remain incomplete; fixed personality changes are not established facts. |
| Information and movement | `_work_cell`, `_materials`, `_remember_herds`, `_site_score`, `_encounter`, `_walk_band`, `_walk_travellers` | Local and remote knowledge, automatic camp-wide information and travel costs require case-by-case replacement. A memory container alone does not prevent hidden information access. |
| Nature | `land/`, `land_adapter.py`, `herds.py`, `hunting.py`, ledgers | Preserved, not certified. Animal abundance transfers, circular food capacity, overlapping stocks, small animals, daily weather, snow and physical rates remain open in audit A27-A37. |
| Observation | `export.py`, `viewer_template.html`, `_record`, `snapshot_people` | Misleading autonomy claim removed in new viewers. Read-only observer equivalence and complete save/resume guarantees are still not established. |

## Safe continuation

1. Keep the default people run blocked until an actual replacement is connected; never bypass the gate just to restore an impressive demo.
2. Reconcile the original soul-tree/perception designs with the latest instruction. Implement bounded perception and private experience before a replacement choice path. No live-world map, future recipe or automatic neighbour knowledge may enter deliberation.
3. Connect selected actions to physical processes: finite inputs, ongoing progress, interruption, consequences and observations. Use elapsed time without giving an allotted workday. A mind may choose a physically harmful action; the body model should supply the consequences.
4. Build one complete individual loop with explicit limits, then extend it to every activity and social interaction. Do not substitute a new arbitrary priority table or exploration lottery and call that autonomy.
5. Replace learning and construction alongside their underlying processes; do not simply disable invention and call the problem solved.
6. Validate the environment independently. Keep historical comparison as evidence to investigate, never as an outcome target. Longer runs follow mechanism checks, not a desired survival curve.

## Verification and limits

The new focused checks passed 17 cases. The full suite passed **195 tests, 1 skipped, 2 existing warnings in 165.28 seconds**. A separate 2-year seed-9 nature run on a 32.768-km region completed with zero people, births, human hunting, discoveries, group moves or splits. Its JSON mode and viewer status were checked. This is an integration check, not the planned 100-year full-size ecological validation. Results are recorded separately under `../out/autonomy-audit-2026-10-16/corrective-review/`. Earlier test files remain useful diagnostic regressions but do not endorse their behavioural policies. The full corrected mind does not exist yet; there is no basis for an all-clear across the simulation.

Backups and prior source snapshots are preserved. Stable copy, recovered original documents and historical master build plan were not edited.

## Additional conflicts found in the older designs

These are document proposals, not newly authorized behaviour. Keep the originals intact and apply the latest user instruction when replacing them.

- `designs/25-spatial-memory.md`, sections 3.7 and 6: automatically passing places each evening or caching a union of everybody's map would bypass chosen communication and private knowledge. Preserve a reported observation's origin and age, but require actual communication; presence in camp is insufficient.
- The same design's six-year decay and several-hundred-record cap are expressly assumptions. They cannot be imported as established memory limits. A hardware limit must not silently decide what someone forgets.
- `designs/10-sleep-injury-care.md`, sections 3.1 and its open problems: an average observed sleep window is proposed as a schedule, while the document itself warns against transferring its latitude range. Actual sleep, sleep need, choice and bodily consequences must be distinct; do not allot a compulsory workday by subtracting a prescribed sleep block.
- `designs/13-mental-health-grief-boredom.md`, section 3b: drawing a predefined grief trajectory at a loss would prescribe a person's response. The document acknowledges modern-population transfer limits and invented effect sizes. Preserve loss experiences and personal relationships; do not assign the individual's emotional future from cohort percentages.
- `designs/26-teaching-and-play.md`, sections 3 and 6: proximity to somebody working is not sufficient evidence of attention, understanding or practice. Do not add skill automatically to every nearby child, nor use experimental group averages as universal mastery thresholds.

These findings came from inspection of the local design proposals, not a fresh verification of their cited scientific studies. The plan review does not license copying those mechanisms into the new mind.
