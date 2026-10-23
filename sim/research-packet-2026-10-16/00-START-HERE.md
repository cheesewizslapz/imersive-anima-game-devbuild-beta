# Living World: evidence, autonomy, and repair packet

## October 16 correction: rejected behaviour rules

The user explicitly rejected fixed work allowances, water-first schedules and imposed choices. Labelling a choice policy as an assumption does not make it acceptable. Nature and bodies supply consequences; the person's developing mind must make the choices.

**The current people implementation is not compliant.** Normal people runs now stop before world construction. The old model is available only with explicit `--legacy-diagnostic`; `--nature-only` runs existing land and animals without people. Neither mode certifies the underlying evidence. This is containment, not completion of the replacement.

The gathering and same-day-account stages below are historical implementation records, not approved autonomy repairs. Their software tests passed, but they also tested rules the user rejected. See [the corrective review](12-CORRECTIVE-REVIEW.md) for current status. Do not continue the former bounded-work-day plan.


Working copy: `C:\LocalStudio\LivingWorldSim-herds-wip`. First packet assembled October 16, 2026; research gaps and repairs remain open. See `WORK-STATUS.md` for completion state. The stable copy is separate.

The user's rule is clear: build the world's conditions from evidence and let people's own choices determine what happens. Do not force scarcity, survival, invention, farming, leaders, or a particular kind of society. A rich environment is allowed to stay rich. Failure and wrong beliefs are allowed too.

The current simulation does **not** meet that standard throughout. It has useful working pieces: generated land, water, climate and habitats; people with private event memories and activity choices; moving large-animal herds; resource collection, consumption, births and deaths; and repeatable runs. But several decisions are imposed on groups, some construction happens without work, and discovery chances were explicitly chosen to produce a timetable. Calling all of this finished autonomy would be misleading.

Three narrow corrections are implemented and checked in this audit:

1. Repeated sharing cannot create food, and preserved food stays preserved when given away.
2. A group splitting from another transfers existing supplies instead of receiving another free firewood allotment.
3. Choosing a new camp uses reports from places people visited. It no longer secretly refreshes distant places from the live world map.

The complete suite after those changes passed **148 tests, with one optional timing test skipped**, on October 16. Two existing warnings concern NumPy/scikit-image compatibility and an all-NaN terrain-test slice. This is software evidence, not proof of scientific realism. The backup and test results are in `../out/autonomy-audit-2026-10-16/`. Earlier five-year viewers describe the source before these three repairs.

The 158-test gathering stage and 178-test bounded-day stage are preserved as historical records in sections 10 and 11. Their choice rules, fixed allowance and forced water-first order were rejected. Passing their tests did not authorize those behaviours. Do not continue those stages as current approved work.

The replacement connects private action records, actual material removal, individual controller inputs, conditional sleep physiology, terrain geometry and chosen ground movement. These are diagnostic connections with explicit missing mechanisms. There is no production mind, complete physical sensing/body model or enabled autonomous-population entry point. Current results and source versions are in `WORK-STATUS.md`.

## Reading order

- `63-MIND-LOOP-V1.md` (Claude, Oct 19-20): the first real chooser and everything built on it: energy body, four felt signals (hunger, fullness, tiredness, want for company), chosen sleep with drowsiness, sight with terrain line of sight, a private dead-reckoned map, walking/wandering, speech (saying what you saw), handing food over, a game-neutral learning core (`mind_core.py`), the scene runner with checkpoints (`run_mind_scene.py`) and a run viewer (`mind_scene_viewer.py`). Every number tagged; 1,785 checks pass.
- `62-OWNED-BODY-THERMAL-INPUTS.md`: owned complete thermal inputs and selected non-hand private memory; whole mind still unfinished.
- `61-WHOLE-THERMAL-PERCEPTION-STAGE.md`: isolated body-perception prerequisite;43 checks pass, no production mind/feeling/attention change.

- `60-LEARNED-INDIVIDUAL-CONTEXT.md`: actual private encoding learns associations; later actual recall can reinstate owned context. Present feelings and independent production decisions still need building.

- `59-CHECKED-MEMORY-COMPLETION.md`: memory and recorder admission happen before shared progression; learned associations, feelings and independent production choice remain unfinished.

- `58-SPATIAL-THERMAL-EXPERIENCE.md`: actual performed path changes heat exposure; the selected private-memory connection works, but full feelings and independent decisions remain unfinished.

- `57-PHYSICAL-RECORDER-BOUNDARY.md`: movement archive conflicts reject before any actor moves; whole rebuild remains unfinished.

- `56-OBSERVER-INDEPENDENT-ACTION-TIME.md`: checking progress no longer changes canonical action time, pose, deadline or private completion identity; separate physical-recorder/exposure gaps remain.

- `55-MEMORY-OPERATION-BOUNDARY.md`: attached episodic memory follows checked operations; original failures, continuation and explicit remaining mind/exposure gaps.

- `54-THERMAL-EXPERIENCE.md`: actual passive heat -> conditional local thermal prediction -> typed imperfect working/episodic memory, with explicit calibration/comfort/mind limitations.

- `52-PRIVATE-TIME-AND-COMPLETION.md`: current shared-clock, comparison-completion and controller encoding boundary repairs, with source-specific failing/passing evidence.
- `53-BODY-RECEPTION-EVIDENCE.md`: primary human/rodent reception findings and concrete local-body/current-feeling prerequisites; evidence only.

- `51-NATIVE-WATER-EXCHANGE.md`: explicit native water subdivides existing body mass and redistributes through a conditional physical membrane law. It is not absorption, a thirst feeling or a chooser; human-domain and remaining-mechanism limits are explicit.

- `50-REPRESENTATION-BOUNDARY.md`: a remembered number from an unrelated representation cannot become a load sensation. Three original failures are repaired; current feelings and production thought remain missing. Primary thermal/pain evidence limits are recorded.

- `49-PERCEPTUAL-COMPARISON.md`: selected present signal versus actual recalled scalar comparison with fallible judgments and continuous-time checks. No feeling, activity choice or calibrated production mind is supplied.

- `48-JOINED-INDIVIDUAL-RECOLLECTION.md`: one individual decision port receives current context and recalled alternatives together. Memories stay distinct from present sensations; no affect model or chooser is supplied. Staged tests and checked application are distinguished.

- `47-CURRENT-INPUT-ENCODING.md`: old receipt-log references cannot substitute for current experience or actual recall when selecting encoding. Existing traces and in-progress validated encoding remain available; production attention, feelings and choice remain incomplete.
- `46-BODY-STATE-AND-EXPERIENCED-VALUE.md`: primary human drinking evidence separates current experience, remembered consequences, felt effort and voluntary choice. It supplies no fixed reward, stop rule or clinical coefficient; production affect and deliberation remain missing.

- `45-REMEMBERED-OUTCOMES.md`: currently recalled subjective sequences can inform tentative expectations without perfect history lookup, outcome averaging, rewards or assigned choices. The constrained interpreter preserves a mistaken working reconstruction; production attention, motives and deliberation remain missing.
- `44-CIRCULAR-CONTACT-MECHANICS.md`: explicitly scoped static contact mathematics connects to actual cargo without becoming a tactile percept or a task; source limits, independent numerical checks and private body/memory continuation are recorded.

- `43-PRIVATE-INSTANCE-STATE.md`: additional reproduced private-storage gaps in Python object layouts and NumPy records, tested repair and honest staged/application records. No mind, policy or whole-readiness claim.

- `42-HUMAN-SENSATION-SCOPE.md`: the user's whole-person sensory requirement, current coverage and missing body/sense/feeling mechanisms; no closed feeling menu or predetermined reaction.

- `41-BODY-MASS-ACCOUNTING.md`: an explicit initial measurement plus actual retained material conserves body/cargo mass through swallowing, with private checkpoint checks and no default weight, physiological benefit or feeling.

- `40-PRIVATE-STATE-ISOLATION.md`: a reproduced cross-person memory-storage leak is blocked at the checked boundaries, with preserved original failures, current tests and a generated-world checkpoint trace. No shared mind, choice policy or whole-readiness claim.

- `39-LONG-NATURE-CHECKS.md`: three small-map centuries and a 2,020-year nature-only run with daily animal accounting and saved/observed continuations; full-region/populated validation and ecology evidence limits remain explicit.

- `38-WATER-ABSORPTION-EVIDENCE.md`: primary evidence distinguishes net bodily water from gastric/tracer measurements; no unsupported hydration benefit, clinical coefficient or drinking rule is imported.

- `37-ACTUAL-LIQUID-INFLOW.md`: actual ongoing/repeated oral input connects to conserved internal liquid passage without resetting the body, assigning drinking or granting hydration/knowledge; conditional engineering model and remaining scientific limits are explicit.

- `36-INITIAL-LIQUID-BOLUS.md`: conditional internal passage of existing owned free water, with conserved material, private-memory continuation, primary-source transfer limits and no instant hydration or prescribed drinking.

- `35-MOVEMENT-LOAD-PRECISION.md`: actual cargo now validates the existing movement model without rounded-away matter; source-specific tests and a saved plant/body/private-memory/movement trace, with full body and mind gaps explicit.

- `34-PLANT-LIFECYCLE-EVIDENCE.md`: a later primary follow-up exposes the limits of the old harvest projection; evidence claims corrected, all physical numbers unchanged, living plant ecology still missing.

- `33-PHYSICAL-PLANT-MATTER.md`: finite world-owned plant parts in actual kg connect through collection and swallowing to the private-memory wiring. Initial abundance/identity and command examples remain synthetic; living plant ecology is still missing.

- `32-FOOD-RECORDS-AND-IDENTITY.md`: source-checked real food-water records connect to swallowed material; a false lingonberry source claim is corrected while old crop numbers stay provisional and unchanged.

- `31-SWALLOWED-CONTENTS.md`: actual collected/swallowed material retains explicit wet-mass contents and an uncharacterized remainder; no nutrition facts, energy or hydration are granted to people.

- `30-CARRIED-MASS-PRECISION.md`: exact represented cargo and preflight keep numerical limitations from becoming false availability or excess delivered mass; full body/mind work remains open.

- `29-CHOSEN-ORAL-INTAKE.md`: selected ingestion transfers actual carried matter into one individual's body-side compartment and changes the existing load signal; digestion, hunger and autonomous eating choices remain unfinished.
- [Illustrated overview](visuals/living-world-private-memory-v1.png): intended nature–body–private mind–choice loop, with the unfinished status marked explicitly.
- `28-PERSONAL-CONTEXT.md`: current private input and recall can change an individual's compressed context and provide working-store cues; scoped candidate, not a production chooser.
- `27-ASSOCIATIVE-WORKING-STORE.md`: private elapsed associative binding, interference and selected reconstruction connected to episodic recall; scoped candidate, not complete attention/working memory or a production chooser.
- `26-CARRIED-LOAD-SENSATION.md`: actual carried material drives a private profiled sensory signal, connected to learning/encoding/recall; no interpreted food quantity or production chooser is supplied.
- `25-NUMERICAL-CLOCK-FAILURES.md`: numerical limits no longer masquerade as zero yield, free work or a stalled choice; no behavioural allowance or duration floor introduced.
- `23-ANNUAL-ENVIRONMENT-HISTORY.md`: planned duration no longer changes earlier rainfall/crops or causes the annual environment to loop; unsupported-source errors stay explicit.
- `24-WORKING-MEMORY-BOUNDARY.md`: targeted primary checks, the remaining perfect-retention bypass and concrete production-state requirements; research, not a completed mind.
- `22-INDIVIDUAL-CUED-MEMORY.md`: each person's separate cued-memory candidate, elapsed cognitive work, explicit limits and remaining production mind work. No collective mind is supplied.
- `21-EXPERIENCED-LEARNING.md`: opt-in private associative expectations, actual action feedback, explicit missing perception/mind models, and stronger private-state ownership checks.
- `20-MIND-REBUILD-EVIDENCE-AND-CONFLICTS.md`: older proposed shortcuts, additional primary cognition checks and the next complete experience/memory/choice milestone.
- `19-GROUND-MOTION.md`: chosen local movement, actual partial position, carried stock and explicit missing travel domains.
- `18-TERRAIN-SIGHT.md`: necessary terrain geometry, no automatic perception, and corrected historical viewer claims.
- `16-INDIVIDUAL-CONTROL.md`: private controller/physical-action connection, no fallback jobs and explicit waiting.
- `17-SLEEP-PHYSIOLOGY.md`: sourced conditional Process-S calculation and the body/schedule boundary; incomplete sleep/body model.


- `14-EMBODIED-ACTIONS.md`: actual generated-land collection, material conservation, concurrency, shared nature time and explicit missing mind/body work.
- `15-MIND-AND-LOCOMOTION-EVIDENCE.md`: new primary-source checks and limits; no additional choice policy enabled.


- `13-PERSONAL-EXPERIENCE.md`: private observations, reports and performed-action provenance; observer checks and explicit missing mind/perception integration.
- `12-CORRECTIVE-REVIEW.md`: latest user clarification and containment of rejected people routines.


- `09-RECOVERED-DOCUMENTS.md`: October 16 document recovery checks, comparison with existing plans, and new autonomy concerns. The research files previously missing from Claude are now local; the original conversation is still unavailable.

- `01-AUTONOMY-AUDIT.md`: what works, what is a shortcut, what is missing, and the repair needed.
- `02-FOOD-AND-HUNTING.md`: the tropical surplus investigation, abundance, hunting evidence and units.
- `03-PEOPLE-TIME-AND-STORAGE.md`: work, carrying, food keeping, bodies and decision information.
- `04-LIVING-NATURE.md`: animal growth, predation, migration, small game, fish and plant budgets.
- `05-WORLD-WEATHER-AND-SCALE.md`: weather, snow, land, water and the limits of current scale.
- `06-LEARNING-AND-SOCIETY.md`: learning, inventions, leadership, families, farming and trade.
- `07-REPAIR-AND-VALIDATION-PLAN.md`: a concrete order of work and checks that do not demand preferred outcomes.
- `08-SOURCES-AND-COVERAGE.md`: source access limits, local documents, missing research and audit coverage.
- `10-FIRST-LEARNING-LOOP.md`: historical gathering stage; its choice policy was rejected.
- `11-SAME-DAY-TIME-ACCOUNT.md`: historical bounded-day stage; its allowance and forced order were rejected.

## What evidence means here

A source attached to a number does not automatically justify where the code uses it. A modern measurement can be useful while still being a poor match for a different species, weapon, climate, period, or kind of activity. Each such transfer needs its own explanation.

The packet separates observations, calculations from observations, modelling assumptions, initial conditions, and display settings. A chosen seed or map size is an initial condition. A label colour is a display setting. Neither is automatically a violation. A rule chosen to make farming appear after a certain number of years is outcome steering.

Human autonomy also needs a model of perception, memory, learning and choice. There is no complete table of real-world measurements that supplies a human mind. Those choices must be explicit, tested and replaceable; they must not be sold as established facts.

## Current size and run length

The full tested region is approximately 220 by 220 kilometres, about 48,400 square kilometres, using 128-metre cells. Rounding produces 1,719 cells per side, or 220.032 kilometres. The older 32.768-kilometre map is a small diagnostic case. The five-year runs were development checks, not a five-year limit. The saved master plan calls for a 50-year run with people and a 100-year nature-only run; these longer validations remain outstanding. The master plan is a historical draft and has not been edited by this audit.

Making the side ten times longer means roughly a hundred times as many cells at the same detail. Large expandable worlds need measured memory and runtime costs, consistent borders, and rules that behave the same when nobody is watching. Arbitrary scale is not a verified current capability.
