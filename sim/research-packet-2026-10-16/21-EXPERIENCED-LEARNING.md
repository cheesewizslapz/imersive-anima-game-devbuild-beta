# Private perceived experience connected to learned expectations

October 16, 2026. **Limited, opt-in learning component. The whole rebuild is not ready.** This is not a production human mind, complete fallible memory or physical perception system.

`experienced_learning.py` now connects personally delivered observations and feedback about a completed attempt to a person's learned expectations. An explicitly supplied interpreter constructs a perceived before/action/after sequence. An explicitly supplied chooser can query the resulting expectations through the existing individual-action connection. Neither interpreter nor chooser has a default human implementation.

Only this person's delivered observations can support the before/after states. A received report remains a claim and does not automatically count as personally witnessing an attempt. Learned expectations can reflect mistaken interpretations and confounded observations: the real world's hidden outcome does not correct them. Merely completing an action does not reveal its yield. Unfamiliar contexts/actions remain unlearned; there is no recipe, proficiency, new concept or invention award.

The tests include different hidden material stocks receiving identical deliberately mistaken observation fixtures. The physical inventories differ, but private learned expectations and fixture decisions remain the same. Another fixture checks that different received outcomes can affect a supplied chooser's later intent. Those fixture policies demonstrate the connection; they are not evidence that humans should collect or wait under those circumstances.

## Model assumptions, not measured universal thinking

The component uses the categorical delta-update family described in Gläscher and colleagues' original model methods. Those methods concern a constrained laboratory task with instructed rewards and known task structure, not a full daily-life mind. The paper's fitted learning rate, choice temperature, hybrid weighting and supplied reward mapping were **not imported**. [Original model methods](https://www.princeton.edu/~ndaw/gddo10.pdf).

For this implementation, each new interpreted context/action initially puts all model probability on an unspecified outcome. This sparse unknown-outcome prior is **our explicit variant**, not a measured human prior or a result from that paper. A supplied positive learning rate `alpha` updates the perceived outcome with `p <- (1-alpha)*p + alpha`; other model outcomes and the unspecified mass are multiplied by `1-alpha`. Integration examples use **synthetic alpha = 0.5**, not a claimed human rate. No default profile is supplied.

Model probabilities are internal estimates, not calibrated real-world probabilities or a proven account of subjective confidence. This limited learner retains its estimates between episodes; weighted updating is not a complete account of forgetting, interference, episodic recall, representation learning, emotion, childhood or skill acquisition. Exact feature matching is a declared limitation. Inferring an actual cause, revising an explanation, generalizing to a new situation and learning from testimony still need their own models.

Receipt/episode records are observer provenance, not perfect conscious recall. The chooser receives a prediction query, not the receipt archive, a scientific citation, exact encounter counts, true material quantities, a world object or a future catalogue. Duplicate/relabelled evidence cannot silently become another encounter when a global loop or observer repeats a call. A future model of remembering or reinterpreting old experiences must represent that process explicitly; this component does not supply it.

A review regression caught two ways the first version could wrongly count another encounter: repeating the same evidence identifiers inside a list, and changing an interpretation's label/features while reusing the same received evidence. Evidence identifiers are now canonical sets, and the encounter identity is separate from its interpretation. Repeating/reordering/relabeling the same encounter does not train again. A changed interpretation requires a future represented reinterpretation process; this limited direct-encounter learner stops rather than silently pretending a new event happened. The failed checks and the earlier passing source/result are preserved separately.

The ordering check establishes received observations around completed-action feedback. It does not establish that the earlier observation preceded the physical action's start, exclude confounding, or prove causation. The interpreter can be wrong; a production perceptual/cognitive model must explain how the interpretation was formed.

## Information boundary corrections

Mind inputs now validate copied finite plain data and plain personal identities. A live world object cannot be smuggled through a believed-speaker field. Actual and believed identities remain distinct; unknown or wrong believed identities are still permitted. Report metadata is checked when recorded as well as at the controller boundary.

Two distinct learning wrappers cannot share their interpreter, chooser or learner inside one controller session. The existing controller ownership check now includes explicitly declared stateful components. A frozen profile can be shared; a person's changing mental state cannot. This catches a real wrapper-level pooling route, but is not a Python security sandbox or proof that arbitrary callback closures never capture outside state. Future production components still need source/data-flow review.

## Validation and unfinished work

Checks cover private ownership, no hidden-yield feedback, mistaken perceptions, unknown outcomes, subsequent contradictory observations, report separation, received ordering, duplicate evidence, immutable query results, invalid batches, wrapper sharing, live-object metadata, observer-query stability and save/resume with partial physical work and interpretation state.

**108 focused checks passed. The final full suite passed 316 tests, 1 skipped, 2 existing warnings in 187.60 seconds.** Current version-specific XML, the 84-file source census/snapshot, profiles and connected example are recorded under `../out/autonomy-audit-2026-10-16/experienced-learning/`. The real-land example conserves material exactly, matches checkpoint continuation, preserves a deliberately mistaken perceived outcome despite different physical truth, and does not inform/reconsider a remote individual. Protected master/stable source hashes match.

Earlier focused XML and the initial 314-pass full result describe intermediate source; the latter's exact source is preserved separately. Two new review regressions initially failed and were corrected before the final full run. No earlier result should be relabelled as proof of a later source.

The full experience–memory–choice milestone is **still not complete**. Observation contents and interpretation/decision policies in the integration cases are explicit fixtures. Physical detection/attention, fallible recall, justified motivation/deliberation, emotions, relationships and complete bodily consequences remain open. The normal population entry point remains blocked. This component adds learning machinery without prescribing task preferences, a daily schedule, survival, a job mix or invention dates.
