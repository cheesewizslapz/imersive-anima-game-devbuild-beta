# Longer world checks, including the weather-cache boundary

October 16, 2026, America/Regina. Existing nature-only model; no people, new ecology calibration or preferred population outcome.

## Completed runs

All maps here are **32.768 km per side, 256 × 256 cells at 128 m**. They are smaller than the approximately 220 km production region. These are explicit diagnostics of the stage-37 source: 107 source files and four retained food-data/manifest files, unchanged during the runs.

| Seed | Latitude | Uninterrupted history | Checkpoint | Continuation comparisons | Total diagnostic runtime |
|---|---:|---:|---:|---:|---:|
| 1 | −8.25° | 100 years | Year 50 | 100 annual state comparisons | 52.8 s |
| 3 | 59.42° | 100 years | Year 50 | 100 annual state comparisons | 43.0 s |
| 9 | 48.36° | 100 years | Year 50 | 100 annual state comparisons | 37.0 s |
| 9 | 48.36° | 2,020 years | Year 1,990 | 60 annual state comparisons | 399.3 s |

Runtimes include building/checking, an uninterrupted history and two continuations. The first three cases also ran concurrently in part, so the timings are not a controlled performance comparison or a prediction of full-map or human-mind speed.

Each step checks species-level initial animals + births − natural deaths − predation − starvation − hunting = current animals. Every checked residual is zero, and human kills remain zero. Counts stay nonnegative integers, positions/condition remain in the existing model's domain, and the existing resource proxies remain finite/nonnegative. These identities do not establish realistic densities, mortality, births or biological production.

At each checkpoint, one continuation resumes with the same observer settings. Another records frames more often, changes herd-marker resolution and requests additional herd pictures. All **360 annual comparisons** match their uninterrupted states, including the represented random streams. The comparison excludes the frame buffers and two viewer settings; it does not silently discard physical resource or animal fields.

The 2,020-year case crosses from addressed annual-environment cache block 0 into block 2,000. Saved continuation crosses that same boundary without restarting the earlier sequence. This is a cache/history check, not evidence that the stationary monthly climate is valid across millennia.

## Outcomes are recorded, not repaired toward a target

Seed 9 starts with 35 pronghorn and one caribou. Both populations disappear during the first century and remain absent at year 2,020. Other species persist or change. Seed 1 retains very large tropical mixed-ungulate counts. None of these results was used to change a coefficient, replace extinct animals, enforce scarcity or guarantee persistence. The unresolved abundance/evidence transfers still require independent ecological work.

## A fingerprint issue investigated honestly

An initial extra comparison between independently rebuilt worlds found different hashes despite matching first-century animal/resource rows. The comparison included real wall-clock construction durations. A separate 50-year reconstruction traces the differences to exactly two fields: `world.land.timings_s` and `world.land.hydro.timings_s`. Excluding those construction measurements, the complete compared physical state matches for requested horizons 100 and 2,020 years. Original hashes and the two earlier helper assertions are preserved. No simulation coefficient or physical array was changed to make the comparison pass.

## Scope and next checks

The source still uses monthly weather, simplified small-game/fish/plant/fuel proxies, density-derived herbivore production, fitted/borrowed animal parameters and background predator mortality. This does not validate actual plant matter/cycles, explicit predators, daily weather, a human generation or the full private experience-to-choice loop. Checkpoint pickle files are trusted local diagnostics, not a public safe-load format.

A read-only Windows memory probe reported approximately 15.71 GiB physical RAM and 2.66 GiB available. A full-region allocation was not attempted. The full-size performance check and planned full-region nature/people validation remain open. These small-map timings must not be advertised as laptop performance for a 10,000-year populated world.

Annual records, console output, checkpoints, fingerprints, continuation comparisons, source-stage reference and a read-only checker are under `out/autonomy-audit-2026-10-16/long-nature/`. A total of 2,730 successful recorded branch-years includes the continuation branches and successful independent 50-year reconstruction; it is not one continuous 2,730-year world. Failed diagnostic helper attempts are additional work, not included in that total. **The whole autonomy rebuild remains unfinished.**
