# Personal experience and observation boundaries

October 16, 2026. **Infrastructure section; the autonomous mind is still missing.** The rejected people model remains behind the explicit diagnostic gate. No normal people run has been re-enabled.

## What is now implemented

`personal_experience.py` connects an individual's selected-action execution to a private, inspectable record. It uses the separate elapsed-action tracker from the corrective section. This is a foundation for later perception, learning and deliberation, not a claim that those systems already work.

- Direct observations identify their intended recipient, source event and time. The recipient's archive rejects a delivery addressed to somebody else.
- Reports identify the speaker and communication event. A reported claim remains a report; it is not converted into a fact, copied skill or observation. False statements and predictions can be recorded without making them true.
- Data is copied into an immutable event record. Subsequent world changes and changes to returned content cannot rewrite the earlier experience. Live arrays, world objects and callables cannot enter the record.
- Exact repeated delivery is idempotent. Reusing a reference for different content is rejected instead of silently rewriting history.
- No camp-wide broadcast, shared memory union, choice weights, exploration lottery, automatic trust change or skill award is supplied.
- A selected action can cite only evidence held in that person's archive and received by the action's start time. Empty evidence references are allowed: the infrastructure must not prescribe a rationale for every spontaneous or exploratory action.
- Performed-action records come from actual elapsed execution progress. Pausing adds no work, abandoning does not refund elapsed time, and completion does not grant materials, knowledge or another activity. Completion stops the clock so another choice can happen before more time passes.

## Boundaries that must not be blurred

The archive is an audit trail, not an implementation of human memory or attention. Recording an event is not proof it is understood, believed or available for perfect recall. No arbitrary forgetting cap or memory half-life has been added. A later, separately justified cognition model must control attention, interpretation, recall, learning and choice.

The delivery API checks recipient and provenance structure, not physical visibility, hearing, language understanding or truth. A caller could still submit fabricated or overly rich plain data. Building the physical perception adapters and reviewing every input is therefore essential. Do not present these tests as proof that all hidden information leaks are fixed.

Action selections in the tests are explicit fixtures. There is no default or fallback mind, and no claim that references in a selection prove autonomous thought. Durations are synthetic test quantities, not measured human performance. Physical actions, bodily consequences, materials and sensing are not yet integrated into this new path.

## Observer verification

Two additional tests exercise the existing diagnostic simulation on the small seed-9 map:

1. After ten simulated days, inspect one and then many people, record an extra frame, and draw herds with different grouping sizes. Compare the complete visited state graph, including random-generator states and buffered draws; exclude only saved display frames.
2. Compare thirty further days with normal frame recording against daily recording, different herd-dot grouping and repeated person inspection. Compare final state, events, resources, individuals and random state, excluding only viewer output and the two viewer settings deliberately varied.

Both passed. This is a finite software check, not proof for every future implementation, save/resume path or long run. The existing HTML viewer has no live engine connection; camera movement itself was not exercised by these Python tests.

The first observer test initially failed because its graph-comparison helper retained temporary object IDs without retaining the objects. Python could reuse those IDs for fresh random-state dictionaries, making identical states appear different. The helper now holds those objects during traversal and checks its own repeatability. The original failed XML is preserved. No production observer defect was established by that first failure.

## Source and test records

New source: `../personal_experience.py`. Focused cases: `../tests/test_personal_experience.py`. Observer cases: `../tests/test_observer_independence.py`.

Records are in `../out/autonomy-audit-2026-10-16/personal-experience/`. The focused experience/action/gate checks passed 32 cases, and the two observer checks passed separately. The full suite passed **212 tests, 1 skipped, 2 existing warnings in 169.27 seconds**. The skipped test remains the opt-in full-size performance check. Source hashes, a source snapshot and a synthetic action/report trace are saved with the results. The trace records seven seconds of performed work around a pause; it does not demonstrate autonomous thinking.

The source design context is `designs/25-spatial-memory.md`, `designs/26-teaching-and-play.md`, the original master plan's L5 description and the user's latest clarification. These documents describe a desired direction, not measurements that validate this implementation. This section adds no empirical rates or fresh scientific claims and does not change the original designs or master plan.

## Next unfinished dependencies

1. Physical observation delivery: identify what a person can actually detect during a represented action, without reading hidden stock totals, unseen deposits, other people's memories or catalogue solutions into their mind.
2. Finite material and energy consequences attached to selected, interruptible processes. Partial work and failed attempts must persist honestly; completed elapsed time alone must never award a finished object.
3. Connected, fallible mental state: observed events, bodily sensations, relationships and prior experience must interact. Do not substitute another activity-score table and call it the soul tree.
4. Communication and social participation through represented actions, then learning from attempts and construction. The blocked legacy paths are still unresolved.

Whole-build status remains incomplete. Preserve the default gate until a genuine replacement is integrated and checked.
