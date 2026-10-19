# First implemented experience-to-choice loop

## October 16 correction: rejected behaviour rules

The user explicitly rejected fixed work allowances, water-first schedules and imposed choices. Labelling a choice policy as an assumption does not make it acceptable. Nature and bodies supply consequences; the person's developing mind must make the choices.

**The current people implementation is not compliant.** Normal people runs now stop before world construction. The old model is available only with explicit `--legacy-diagnostic`; `--nature-only` runs existing land and animals without people. Neither mode certifies the underlying evidence. This is containment, not completion of the replacement.

The gathering and same-day-account stages below are historical implementation records, not approved autonomy repairs. Their software tests passed, but they also tested rules the user rejected. See [the corrective review](12-CORRECTIVE-REVIEW.md) for current status. Do not continue the former bounded-work-day plan.


October 16, 2026. Working copy only. This is a narrow gathering repair, not a claim that the full mind milestone is complete.

Later update: section 11 replaces this stage's previous-day water deduction with a same-day shared time account. The limits below describe the initial learning-loop stage; its archived source and test records are preserved.

## What changed

Previously, `_work_cell` sampled destinations in proportion to the actual plant stocks over the entire camp radius. `_decide` also used that hidden total to score gathering. A person could therefore react to a distant patch changing without visiting it.

Gathering now has a separate planner whose inputs contain no world-resource array. It receives the person's retained visit records, available day fraction, collecting capacity, curiosity and the geometry of the camp radius. It chooses an exploration or a return based on the person's own experience. The same plan supplies the gathering activity score and, if selected, the destination used for work that day.

On arrival, the existing finite-stock collection operation determines the result. The experience records intended and actual food, destination, information date, travel and collecting fractions. The result updates that person's future estimate. An empty search still spends the collecting time and counts as practice. No available work time means no trip, food or practice. Practice is credited after the attempt, so the attempt does not benefit from experience it has not yet earned.

## Precise scope and assumptions

- Planning uses the last retained visit's food per collecting-day, bounded by current collecting capacity. This is an inference from a personal outcome, not knowledge of remaining biomass. Failed returns can therefore remain stale until another visit.
- Exploration is a uniform choice among reachable, unremembered candidate cells. The curiosity trait is used directly as the chance of exploration when remembered positive alternatives exist. When none exist, the planner tries an unremembered location if available. These are replaceable policy assumptions.
- Unknown food has an optimistic expectation based on the existing 3.4 food-days per worker-day capacity, with existing tool, skill and fitness factors. This is explicitly not an observation or a guarantee. Neither the capacity nor those factors has become empirically validated in this patch.
- Twenty-four recent visits are retained per person. The latest retained visit to a site is used. There is no new calibrated forgetting, seasonal prediction, confidence model or communication process.
- The travel fraction is round-trip straight-line distance divided by the provisional 20-km work-day travel budget. Collecting gets the remainder after existing water-work deductions. This is not the planned shared hourly clock.
- Water deductions still refer to the previous day. Camp moves, terrain barriers, walking energy, carrying limits, processing and return-path details remain incomplete. A terrain-blind reachable cell can still be physically inaccessible.
- `_take` still draws from a 5-by-5-cell patch, capped at half its stock. That harvest approximation and plant ecology are unchanged. Food currently goes directly to home stores after the aggregate round trip; load and processing stages are missing.
- Competing task scores, family food access, food targets, emotional feedback, social behaviour and invention are not repaired by this loop. Hunting, fishing and wood collection still use separate information shortcuts.
- New `R.forage` draws are isolated from other random streams. Results can still affect other systems through food and subsequent actions. Seeded histories differ from older builds.

All new policy and budget constants are labelled ASSUMPTION in `sim_ledger.py`. The research in `06-LEARNING-AND-SOCIETY.md` is motivation for further investigation, not a parameter source for this implementation.

## Checks and reproducibility

`tests/test_foraging_learning.py` checks hidden-stock independence of both task and destination, changed beliefs after visits, a failed trip changing the next destination, private memory, exact food removal/deposit, paid travel, limited practice, no-time behaviour, bounded history and repeatable seeded experiences. No assertion demands survival, a particular diet or a historical invention.

The isolated scene uses deliberately supplied previous visits to establish a test precondition. It does not inject those visits into production founders. Before/after evidence, test XML, a deterministic example trace and source hashes are in `../out/autonomy-audit-2026-10-16/learning-loop/`. Test status is recorded in `WORK-STATUS.md`; a file's presence alone does not imply a passing test.

The next correction is the shared action/time/material account needed for real chosen work, with observation boundaries extended to the other resources. That prepares the replacement of automatic discoveries and buildings. The broader repair sequence remains in `07-REPAIR-AND-VALIDATION-PLAN.md`.
