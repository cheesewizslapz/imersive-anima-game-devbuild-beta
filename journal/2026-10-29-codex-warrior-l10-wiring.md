# Warrior L10 wiring — incomplete
**What was made:** Copied KayKit Adventurers sword, round shield, texture and CC0 license into v5 `assets/combat/kaykit_adventurers/`; added `tests/measure_warrior_tip.gd` and its suite entry as a preliminary probe.
**Wins:** Baseline smoke passed 4/4 (run 20261029-235924); the asset pack's own license and `Assets/ASSET_LICENSES.csv` identify it as CC0.
**Flaws:** No weapon attachment, presenter, conditional counter, six-ability integration test or requested picture was completed. The probe used an assumed hand-local offset, not the actual attached sword tip; its PASS only means sampling ran.
**Lessons:** Establish and inspect the real grip and tip before measuring peak speed or fitting hit timing. Peak speed alone does not prove visual contact.
**Numbers:** Assumed-point probe reported A 0.2312 s / 65.519 m/s, B 0.2562 s / 80.575 m/s, Dash 0.3187 s / 94.991 m/s; these implausible results are not validated contact frames. Probe run 20261030-000020 passed 2/2 including import.
**Honest rating:** Partial preparation only; no meaningful percentage toward the finished in-game behavior can be substantiated. No prior completed wiring rating to compare.
**Next:** 1. Fit and inspect both real grips. 2. Measure the real tip and wire/test all six actions, counter and gathering. 3. Run smoke and core and capture/review the requested world picture; manual in-motion play remains untested.
