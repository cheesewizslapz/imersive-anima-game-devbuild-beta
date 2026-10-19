# Connecting private controller input to individual physical action

October 16, 2026. **Whole autonomy rebuild is not ready for review.** This is the actual controller connection to the new physical session, without a supplied production human mind. Normal people runs remain blocked.

## What is connected

`individual_control.py` gives each represented individual their own controller instance. A controller is called with an immutable plain-data view and returns that individual's selected intent. Supported intents include local collection, pause, resume, abandonment, explicitly chosen waiting, and the subsequent section 19 local walk/turn connection. Other motor, social and making processes remain to be connected; unsupported requests cause an explicit error rather than silently assigning a different activity.

Section 22 connects explicit encoding, cued retrieval and cancellation of an ongoing awake cognitive operation. Each memory process and random stream belongs to one person. A genuine pending cognitive operation permits elapsed thinking without inventing a physical rest job, while selected physical work can continue. Its completion supplies only that person's recollection/completion input, not another real-world encounter or another person's knowledge. These are interfaces for an explicitly scoped memory candidate, not a production person's attention or choice model.

Section 25 adds numerical-domain preflight for physical starts, resumed progress and waiting during a pause. A duration the computer cannot represent stops as an engine limitation before another individual's valid work starts; it does not become assigned rest, refusal, zero yield or a minimum duration. This is not a full long-history precision solution or a thinking model.

Section 26 routes `FeelLoad` and explicit cancellation to a separately owned, profiled receiver. An ongoing attended window permits elapsed observation alongside work/memory without assigning rest. Its completed unclassified signal is delivered only to that individual as an observation; it does not identify food, grant stock knowledge, encode a memory or update a belief automatically. The limited static-load response is not a complete human sensory model or automatic attention policy.

The private view contains newly delivered observations/reports and completion feedback about the person's own action. It excludes the world object, true stocks, material properties/rates, absolute calendar, catalogue/recipes and other people's memories. Internal performed-material records are retained for inspection but do not become automatic sensory truth. Completion feedback reports the action's completion, not that its intended result succeeded.

Each delivered message is offered once. The controller owns its own mental state; the logger is not repeatedly fed back as perfect recall. Messages stamped after the current time are withheld without being lost when older messages are delivered. Merely inspecting a view neither calls the controller nor consumes messages.

A report's actual speaker remains in the audit. The controller receives only the separately represented believed identity, which defaults to unknown and may be wrong. The new test explicitly checks mistaken and unknown identity rather than equating provenance with recognition. Speech, hearing and identification mechanisms are not yet implemented.

Before choices are applied, controllers due for a private decision receive their own snapshots from the same pre-decision state, and every returned intent is validated. One invalid intent cannot cause another individual's already-validated work to begin. The same controller instance cannot be reused to pool two people's messages. Intent evidence is copied so a caller's later list mutation cannot change a choice.

The section 21 learning connection extends the ownership check to explicitly declared stateful subcomponents: two distinct wrappers cannot share a learner, interpreter or chooser. Mind messages also validate copied finite plain content and plain identity metadata; a believed-speaker field cannot carry a live world object. Neither check constitutes a Python security sandbox against outside state captured by arbitrary callbacks.

## Local attention, not a global rethink clock

An event involving someone else must not trigger a private reconsideration. Controllers are now called only initially, for their own new messages/completion feedback, the end of their chosen waiting interval, their own bodily wake event, or an explicitly recorded internal thinking event. Repeated global calls and observer reads do not create more thoughts or consume random choices. A regression test uses a fixture whose next response would abandon work if called; another person's completion cannot trigger that response.

The section 22 memory candidate supplies timing for its own explicitly requested operations. Other internal thinking still needs its actual cognitive process and timing model. The interface accepts a private `request_decision` event with provenance; it does not create a weekly/daily quota or treat a reference label as proof of a real mind.

A new private message cannot silently be skipped while committed work continues. Considering it does not cancel an existing plan: returning no new intent can preserve the ongoing activity or a previously chosen wait. This avoids the opposite error of forcing a change merely because information arrived.

## Unanswered decisions are not assigned a schedule

There is no fallback chooser. `None` is an unanswered decision, not an instruction to rest, sleep or collect. The controller-facing advance method stops if an individual has neither a committed action nor a chosen wait nor an actual ongoing cognitive operation. It never invents a rethink interval or fills a whole day with rest.

A person may explicitly choose how long to wait; this grants no bodily recovery, sleep, practice or material. Waiting stops at that person's selected boundary. Durations in the integration fixtures are software commands, not evidence that people have a perfect internal stopwatch. A chosen wait during a pause preserves unfinished action progress. Resuming still requires that person's later intent. The lower-level physical session remains available for controlled integration tests and physiological intervals; calling it directly is not a complete autonomous runtime.

While the represented body is actually asleep, no awake controller response is demanded and no wait/rest intent is invented. Current-time observation/report delivery rejects an awake observation or consciously heard report for that asleep receiver. This is a receiver-state check, not a complete physical sensing/attention model. The lower-level archive remains an audit API, not a substitute for the approved physical delivery path.

## Evidence and remaining limitations

The controller checks cover private inputs, withheld future messages, actual-vs-believed speaker, no shared controller, no hidden material feedback, no automatic repeated recall, explicit pause/resume, no response/fallback, chosen waiting and observer reads.

The controller/body stage's validation is preserved in `../out/autonomy-audit-2026-10-16/sleep-process/`, with earlier focused controller records under `individual-control/`. Subsequent movement, learning and memory stages have their own source-specific results; see `WORK-STATUS.md` and section 22 for the latest. The earlier 240- and 244-test full runs predate those changes and remain historical. No separate old result should be presented as evidence for a later source.

Controllers in tests are explicit fixtures. A Python callback could also capture a global/world reference outside this API; the port is an application boundary, not a security sandbox. The eventual production controller must be audited to use only approved inputs and private state. No full thinking, emotion, belief, practice, childhood or creativity model has been added by this interface.

There is no complete physical perception model guaranteeing that all observation/report payloads were detectable or understood. The section 26 receiver supplies a limited source-to-input connection with explicit, uncalibrated human-transfer assumptions. The remaining mechanisms are required before a live autonomous population can be enabled. Reaction timing, physiology-triggered attention, communication, the other motor processes and the remaining body systems are still missing.

The source maps the user's agreed boundary into enforceable application interfaces. It adds no historical invention timetable, task priority, curiosity probability, food-seeking floor or prescribed work allowance.
