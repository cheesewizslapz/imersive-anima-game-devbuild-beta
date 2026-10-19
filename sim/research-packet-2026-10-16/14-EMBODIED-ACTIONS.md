# Connecting individual action to the physical world

October 16, 2026. Whole autonomy rebuild: **not ready for review**. Normal people runs remain blocked. This section connects the new execution path to real generated land; it does not supply a chooser, perception or bodily model.

## Connected now

`embodied_actions.py` creates an `EmbodiedSession` around a people-free nature simulation. Its individuals use the private experience/action component; the old band-day routines are never dispatched.

Selected plant/fuel collection now uses actual source cells from the generated land. Every quantity credited to an individual is deducted from that source. Collection only happens at the actor's represented contact cell, and the adapter cannot harvest animals or fish as generic material. Those require their actual encounter/removal processes.

The session advances individuals and the existing daily ecology on one elapsed timeline. It stops at action completion, resource depletion or a full carrying load so the next choice can occur. It does not award a fresh work allowance at midnight. A person can pause, resume, abandon or continue an unproductive attempt. None of those choices is made automatically.

Concurrent attempts use their separately supplied physical rates against one finite source. Reversing actor registration order does not give the first actor the stock. This is simultaneous fluid-stock bookkeeping, not a claim that real foraging interference, physical competition or social sharing has been modeled.

Carried mass is calculated from explicit material properties and compared with an explicit body profile. There are no production defaults for collection rate, mass per resource unit or carrying capacity. A source-reference string gives traceability; it does not establish that a supplied value is scientifically valid.

Each selected action, including an attempt abandoned before work begins, is retained as an audit record. Performed work and material outcomes remain separate from sensory observations, beliefs, competence and emotions. Another individual receives neither the goods nor the information automatically.

## Corrections exposed by integration

- Fractional actions could stall at completion on a large absolute calendar because subtracting elapsed timestamps lost precision. Completion now compares the represented absolute deadline; tests include a 15,000-year timestamp. This is an arithmetic check, not a demonstrated 15,000-year world run.
- Source-array rounding cannot be used to credit an amount that was not actually removed. If a requested removal is smaller than the array can represent, no carried material is granted. A conservative sub-clock-precision remainder stays in place rather than generating a minimum slice of work.
- Advancing nature separately from the shared action clock is detected before work or stock changes.
- Execution-owned event references are reserved so an externally delivered observation cannot collide with the action/material record namespace.

## Checks and records

The final focused checks passed **43 cases**. The full suite passed **230 tests, 1 skipped, 2 existing warnings in 193.68 seconds**. The skipped case remains the opt-in full-size performance check.

Checks cover concurrent depletion in reversed actor order, carrying loads, absence of work at zero elapsed time, remote collection rejection, no double binding of a source, pause/resume/abandonment, midnight, fractional durations, actual generated-land removal and save/resume of partial work. The saved session preserves its shared source-array reference, private evidence, selections, inventories and outcomes.

Records are under `../out/autonomy-audit-2026-10-16/embodied-actions/`: XML results, pre-connection backup, source hashes/snapshot, a reproducible record generator and a real-land example with explicitly synthetic profiles and fixture-selected actions. Its final stock plus total carried exactly matches the initial stock in that example. This is not an autonomous survival demonstration.

The first focused integration failure was a fixture expectation: its synthetic load became full before the requested action duration ended. The test's synthetic capacity was corrected for its intended completion scenario; the separate full-load test still checks the actual physical event. The failed XML and the earlier full suite before the final clock guard are preserved.

## Missing before this path can be called autonomous

- A connected, independently acting mind and a justified learning/recall mechanism.
- Physical sensing, attention, interpretation, communication and motor feedback; the audit archive must not become perfect knowledge in the mind.
- Real compatible parameter sets; the example's material masses, capacities and rates are test fixtures.
- Metabolism, fatigue, sleep, thirst, digestion, illness, injury, pregnancy and childcare integrated with this path.
- Travel, handling individual animals, making and failed experiments, food processing/spoilage and construction.
- Individual social participation and transfers through represented actions.

The present source is a cell-scale proxy. It does not represent individual plants, objects within a cell, visibility, reach, path geometry or collection interference. No field of hidden current stock is given to a chooser by this component, but no full chooser/sensory interface exists yet. The old ecology's evidence issues also remain open.

## Current continuation requirement

The user asked to keep building and notify them when the **whole** autonomy rebuild is ready for review. Do not turn this passing section into a full-readiness notification. Continue with the personal controller boundary, physical perception and represented processes, retaining the latest no-schedules/no-outcome-steering rule. Stable copy, original designs and historical master plan remain preserved.
