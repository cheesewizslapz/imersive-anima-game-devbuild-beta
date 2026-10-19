# Numerical limits must not become rules for people

October 16, 2026. This fixes silent numerical failures, not a person's work schedule, bodily capacity or choice policy. The whole autonomy rebuild remains unfinished.

## Reproduced failures

At large absolute timestamps, floating-point numbers cannot distinguish every tiny positive time interval. Four regressions reproduced these failures in the preceding source:

- A positive selected action could start even when its completion rounded to its starting time. Direct execution could then credit work with no elapsed clock advance; the shared session could stall at the same event.
- A paused action could resume after a long numerical interval even though its remaining duration no longer had a distinct representable deadline.
- The collection adapter silently set a positive physical rate to zero if stock depletion or filling the remaining load was too fine for the clock. Numerical inability therefore appeared as an unavailable resource.
- Whole-controller preflight did not detect those deadlines before applying the batch of intents. An invalid tiny duration was not rejected before other people's work could start.

The failed XML and original source are preserved under `../out/autonomy-audit-2026-10-16/clock-resolution/`. Placing fixtures at year 15,000 is a numerical check, not a real 15,000-year history.

## Repair

`action_execution.py` supplies a pure deadline check and `ElapsedClockUnavailable`. Starting, resuming and advancing represented actions check the numerical domain before granting progress. `IndividualActions` and controller preflight use those checks before applying physical selections; waiting during a pause is checked as well.

`embodied_actions.py` no longer substitutes a zero collection rate for an unresolved positive resource/load event. It stops the engine explicitly. The combined depletion of multiple collectors is checked too, so a finer shared event cannot create a stalled decision loop after individual rates passed their checks.

This exception is an engine limitation, not a person's refusal, knowledge of a hidden stock, lack of ability or assigned rest. It is not fed back as a perceived fact or used to select an alternative action. No minimum action duration, daily allowance, maximum workday or fabricated material grant was introduced. A tiny interval that is representable at an earlier clock still executes at that interval. An actually empty patch remains a genuine zero yield.

## Checks and limits

The stage's focused/full XML, source inventory/snapshot, verification and example record identify the checked version. Checks cover non-mutating rejection, no partial batch application, pause/resume, shared depletion, positive tiny stocks, actual empty stocks, representable later work, very short early work and finite-clock overflow. Existing physical, private-input, movement and cued-memory checks are included.

This does **not** solve the underlying long-history clock representation or prove all finite-precision errors absent. The current clock still approximates resolved intervals, and source stock arrays also have finite precision. A better long-run representation and explicit numerical error checks are still needed before claiming faithful arbitrary cognitive/physical detail over millennia. Stopping honestly is a correction to silent failure, not completion of that work or of the human mind.

No real-world physiological rate, memory coefficient, weather distribution or preference was changed. Normal people runs remain blocked while the production experience–memory–choice loop, bodies, sensing and remaining actions are built.
