# Conditional sleep physiology without a work allowance

October 16, 2026. **Limited physiological component; whole rebuild remains incomplete.** This does not implement a complete sleep, fatigue or human-body model.

## Evidence used

The Process-S model uses exponential rise during wake and decay during sleep. Its equations are reproduced in the original model authors' appendix. [Borbely and Achermann, 1999](https://journals.sagepub.com/doi/pdf/10.1177/074873099129000894).

Tinguely and colleagues explicitly used 18.2-h rise and 4.2-h decay constants in a laboratory study of sixteen healthy men aged 20–25. Agreement was better for night than morning sleep. These coefficients are not universal body measurements, fatigue scores or work limits. [Primary study and methods](https://link.springer.com/article/10.1186/1471-2202-7-2).

## Implemented connection

`sleep_physiology.py` provides explicitly supplied kinetic profiles and initial states. The new physical session can attach a separate process to each individual. It advances on the shared elapsed timeline during work, waiting, pauses and actual sleep; nothing resets at midnight.

The model state is a normalized conditional physiological marker. It is not treated as the person's subjective feeling of fatigue, a measured biochemical concentration, health, energy reserve, competence or a maximum number of work hours. It is not sent to the controller as perfect knowledge of their body.

Actual sleep/wake events are supplied separately and require their own provenance. If the represented body actually falls asleep during a motor task, the task is interrupted and stops producing materials. Waking does not resume it automatically. An asleep body is not asked for an awake decision, and the checked delivery path does not grant it consciously received reports or observations. Work can resume only through a new represented intent. The intended action alone cannot assert that an asleep body is already awake.

There is no automatic bedtime, wake-up time, duty period, random nap chance or schedule in this component. Chosen waiting is not treated as sleep or credited with recovery. The existing guard remains closed: this component does not establish a complete autonomous life cycle.

## What remains missing

The actual mechanism that determines sleep onset and waking is not yet connected. Circadian/light coupling, sleep stages, subjective sleepiness, impairment, deprivation harm, illness, developmental changes and individual applicability remain open. The published model's sleep/wake thresholds were not copied into a work/behaviour scheduler.

In particular, a test that keeps the model awake for many hours only checks the absence of a programmed bedtime. It does not assert that a person can remain healthy or productive that long. There is no empirical validation here for all ages, pregnancy or post-Ice-Age populations. Initial states in tests are synthetic.

Checks cover the conditional equations, interval partitioning, midnight, physiological evolution while not working, actual sleep interruption, no output while asleep, no automatic work resumption, independent body states, clocks, invalid inputs and save/resume.

Results, current source hashes and a source snapshot are under `../out/autonomy-audit-2026-10-16/sleep-process/`. The latest focused controller/body/action checks passed 77 cases, including controller/body/partial-action checkpoint continuation and isolation of local attention. The final combined full suite passed **264 tests, 1 skipped, 2 existing warnings in 189.38 seconds**. A connected real-land example preserves material accounting, blocks unanswered-decision time skipping, keeps remote controller calls unchanged and rejects an unheard report during actual sleep. Its action choices and sensory/material profiles are explicitly test fixtures, not a human-mind demonstration.

## Next dependencies

Finish physical observation delivery and the remaining motor/body processes, then the justified private learning/deliberation model. Keep the full mind model explicit; the new controller port must not be filled with the rejected job-score table or a new arbitrary task preference. No full-readiness notification is justified yet.
