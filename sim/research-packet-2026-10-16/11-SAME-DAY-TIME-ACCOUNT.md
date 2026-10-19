# Same-day water and work accounting

## October 16 correction: rejected behaviour rules

The user explicitly rejected fixed work allowances, water-first schedules and imposed choices. Labelling a choice policy as an assumption does not make it acceptable. Nature and bodies supply consequences; the person's developing mind must make the choices.

**The current people implementation is not compliant.** Normal people runs now stop before world construction. The old model is available only with explicit `--legacy-diagnostic`; `--nature-only` runs existing land and animals without people. Neither mode certifies the underlying evidence. This is containment, not completion of the replacement.

The gathering and same-day-account stages below are historical implementation records, not approved autonomy repairs. Their software tests passed, but they also tested rules the user rejected. See [the corrective review](12-CORRECTIVE-REVIEW.md) for current status. Do not continue the former bounded-work-day plan.


October 16, 2026. This section builds on the personal gathering loop. It is a work-day accounting foundation, not the complete hourly action/material system.

## Corrections implemented

Previously, `_consume` called `_drink` after work. The water journey was stored in `wcost` and reduced the next day's work. A move or change of water source therefore charged the wrong day. Hauling coverage was also inferred from assigned water workers and maximum trips, rather than completed journeys, while kin delivery divided a trip into fractional journeys.

The band-day now has an explicit order: select today's tasks, perform the water phase, then execute work with the time remaining. Each person has a `DayTime` account, reset when their simulation day changes. Spending beyond the remaining day raises an error. Repeated work calls cannot spend a second day. `wcost` is retained only as a diagnostic of today's water travel.

People who can reach the water within their available time pay the round trip. A carrier can bring water back on that same trip; more deliveries require another whole paid trip once its carrying capacity runs out. Capacity is reused across recipients and each recorded delivery identifies carrier, recipient and litres. A trip longer than the available time cannot provide drinking or delivery. Unserved people remain thirsty; no minimum survival result is enforced.

Gathering shares this account with water travel and uses its remaining time for its own round trip and collection. Other dispatched tasks consume the remaining work block. With no time remaining, they cannot execute or gain practice. Skill is evaluated before an attempt and practice credited afterwards, in proportion to the work fraction. Hauling practice requires a real delivery, rather than merely a water-task label.

Scouting's distance now advances by its actual work fraction. In the illness code, an assigned healer provides no care unless the time record contains performed healing work; the existing care-capacity calculation uses that time instead of a head count. This does not validate the disease or treatment model.

## Assumptions and remaining gaps

- The account is one normalized work-day, not a complete 24-hour clock. It prevents duplicate spending within the included phases but has not integrated sleep, camp moves, personal travel outside camp, care, social interaction, processing or interruptions.
- Water-first scheduling and existing automatic help from haulers and kin remain shortcuts in decision-making. They were not made voluntary by correcting their resource/time accounts.
- Everyone's water travel still uses the old 32-km/day budget. Its ledger tag is now ASSUMPTION: a military march cited in the old research does not establish a child or loaded forager's water-trip rate. The numerical value was retained, not tuned to outcomes.
- Carrying capacity still uses the existing generic container assumption; actual containers, filling time, terrain, carrying energy, water-source depletion and leftover carried-water storage need representation. Available but undelivered capacity is not saved as water stock.
- Scouts still have the old camp-based water and aggregate route model. Scaling their march by time does not fix remote water access or instant news transmission.
- Some legacy operations still award a whole output for a positive partial work block. Clothing, field creation and teaching need persistent work progress and material reservations. Building and preserving costs also need a consistent relationship to completed work. No-time work is blocked; all partial-time work is not yet correct.
- An attempted task with missing materials may still consume the block and earn generic practice. The subsequent action/material system must distinguish useful practice, searching for an input, waiting and no attempt.
- Healing still uses an abstract disease model and knowledge-based effects without represented remedies. Discovery lotteries, automatic infrastructure and automatic social learning remain open defects outside this dispatcher.
- Today's choices are selected before the water phase. Gathering replans when its remaining time changes. Other choice scores do not yet fully anticipate the day's costs. This is not optimal or empirically validated thinking.

These limits are implementation tasks, not reasons to tune the world toward a preferred history.

## Evidence and next section

`tests/test_action_time.py` covers accounting rejection of invalid/overdrawn time, same-day water costs, fresh budgets tomorrow, carrying capacity and whole extra trips, kin delivery on an already-paid trip, unreachable water, exhausted-day behaviour across eleven task types, repeated-call accounting, phase order and care requiring work. The gathering and earlier integrity regressions are also rerun.

Evidence is saved separately in `../out/autonomy-audit-2026-10-16/day-time/`, with its own source snapshot and test records. The first learning-loop snapshot and ZIP remain historical records and are not overwritten. Consult `WORK-STATUS.md` for the final suite result.

Next is persistent action progress and material accounting, beginning with a small construction/crafting path. Knowing a method must remain separate from selecting a job, obtaining its inputs, spending time and completing it. The automatic invention/building paths still require replacement; this section does not close those audit rows.
