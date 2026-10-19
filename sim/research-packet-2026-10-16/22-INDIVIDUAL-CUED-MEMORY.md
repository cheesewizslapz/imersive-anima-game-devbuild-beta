# Each person's private cued memory

October 16, 2026. This is a limited candidate memory mechanism and its physical-clock connection, not a complete soul tree or production human mind. Each person has a separate process, history and random stream. The user's clarification is explicit: connections are **within each person**; they do not form a collective mind.

## Evidence and transfer limits

[Anderson et al. (2004), original paper](https://www.cs.utexas.edu/~dana/ACT-R.pdf) describes a cognitive architecture with a base-level term `B = ln(sum(age^-d))`, noisy retrieval activation, a threshold, and activation-dependent retrieval time `F exp(-A)`. This implementation follows that model family for one narrowly scoped retrieval component. It does not adopt task productions or utility rules. All coefficients require an explicit profile; values used in software examples are synthetic, not universal human measurements. This base-only subset omits contextual activation and much of the architecture. No parameter fitting or full architecture replication was performed.

[Stewart et al., Deconstructing ACT-R](https://act-r.psy.cmu.edu/wordpress/wp-content/uploads/2012/12/641stewartPaper.pdf) describes threshold-based failure latency and interacting event timing. It supports identifying a computational convention, not claiming universal biological constants. This component uses the threshold to time unsuccessful retrieval; it supplies no task selection rule.

[Anderson and Schooler (1991), original paper](https://users.cs.northwestern.edu/~paritosh/papers/KIP/AndersonSchooler1991ReflectionsOfEnvironmentOnMemory.pdf) relates memory accessibility to recency, frequency and environmental statistics, while discussing additional spacing/decay assumptions. The constant-exponent subset here is not a complete account of spacing, reconstruction or human memory. No historical rediscovery rate or required forgetting outcome was extracted from that paper.

## What is connected

`cued_memory.py` receives copies of this person's already delivered inputs. Receipt bookkeeping alone creates no consciously retrievable trace. Explicit encoding of an interpreted impression takes elapsed cognitive time. Retrieval searches only this person's encoded impressions using supplied cues. It can return an old, mistaken impression, fail to retrieve one, or rehearse a successfully retrieved trace. No live-world correction, scientific citation, actual speaker identity or hidden resource quantity is added to the recollection.

`individual_control.py` can route that person's supplied encoding, retrieval or cancellation intent while an independently selected physical action continues. `embodied_actions.py` advances nature, physical action, body and memory clocks to actual event boundaries. Another person's events and repeated observer calls create no encoding, retrieval or reconsideration. There is no daily cognitive allowance, fixed thinking interval or assigned activity order.

An interrupted attempt grants no completed encoding or retrieval rehearsal. In this explicitly awake-operation model, actual sleep interrupts an unfinished attempt; existing traces remain and waking does not restart the attempt. This is not a sleep-consolidation or unconscious-cognition model. Whole-operation completion and presentation timestamps at operation start are declared implementation conventions, not established universal biology.

Successful remembering is a mental event, not a new observation of the original world. The transition learner rejects recollections as new direct before/after encounter evidence. Source provenance stays in the outside audit. Trace count is not limited by the old 400-event cap; an inaccessible trace need not be deleted. Unbounded storage is not a demonstrated practical solution for thousands of years.

## Checks and preserved evidence

The stage directory is `../out/autonomy-audit-2026-10-16/cued-memory/`. `verification.json`, the test XML and source inventory identify the exact checked version. Checks cover private histories, wrong impressions, unsuccessful recall, interrupted operations, real elapsed timing, independent physical work, midnight, no observer resampling, checkpoint continuation and no shared ownership. `record-stage.py` also records a real generated-land example with explicitly synthetic perception, chooser and numerical profiles. It is not an autonomous human demonstration.

The historical master plan and separate stable `sim.py` are compared against the earlier protected baseline. That is a check of those named files, not a census of every stable-copy file.

## What is still missing

- A production person's attention, interpretation, working memory, motives, emotion and chooser. The tests deliberately supply instructions; these are fixtures, not the intended human decision mechanism.
- Enforcement throughout that production chooser of fallible access. A trusted Python callback can retain earlier delivered input outside this memory component. A component failing to recall therefore does **not** prove that the whole controller forgot. The callback boundary is not a security sandbox.
- Reconstruction, competing interpretations, contextual associations, generalization, source confusion, practice and bodily effects on memory, childhood and sleep-related changes. Exact cue matching is only this candidate's limited operation.
- Evidence-based individual profiles with valid population/task scope. No synthetic test values are assigned automatically to people.
- A robust long-history time representation. If a positive cognitive duration is too small for the absolute floating-point clock, execution stops as a missing numerical model instead of inventing a minimum delay. This stage does not solve arbitrary 15,000-year cognitive precision or performance.
- Physically grounded sensing/communication and the remaining body, social, material and experimentation processes.

Normal people runs remain blocked. The whole autonomy rebuild is not ready for review. Continue the experience-to-choice milestone in section 07 without reviving the rejected dispatcher or replacing it with another task-priority table.
