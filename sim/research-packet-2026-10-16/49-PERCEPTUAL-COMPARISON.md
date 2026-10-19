# A fallible present-versus-remembered comparison

October 17, 2026, America/Regina. A conditional single-stage cognitive operation is connected to each individual's existing private controller/session path. **No calibrated production mind, feelings or life-choice policy is supplied. The whole rebuild remains unfinished and normal people runs remain blocked.**

## What it does

`perceptual_comparison.py` accepts one currently delivered load signal and one currently delivered scalar working/episodic recollection belonging to the same person. It compares those impressions through an explicitly profiled noisy process. Missing, failed, ambiguous or unsupported recall does not become zero, physical truth, or a whole remembered sequence flattened into a number. A mistaken reconstruction stays mistaken. There is no archive lookup, source-stock access or original-item restoration.

The selected comparison runs on the shared elapsed clock. Its private completion supplies only a fallible judgment that the current signal is greater or less, plus the request reference. It supplies no task, emotion, reward, confidence, physical mass, recipe or hidden probability. Equal impressions can yield either judgment. A comparison is not a decision to collect, drink, stop, follow someone or invent anything.

`CompareLoad` and `CancelComparison` route explicit selected operations; none is scheduled automatically. The session advances the process alongside actual selected collection and existing sensing/working reconstruction, stops at its completion event, and interrupts it on actual sleep. Cancellation grants no finished judgment or automatic restart. New state remains privately owned, including its random stream, pending state and history. Older checkpoints without this component do not silently acquire it. If no action or operation is selected, the person remains undecided, with no assigned rest or fallback job.

## Evidence and limits

[Ratcliff and McKoon (2008)](https://pmc.ncbi.nlm.nih.gov/articles/PMC2474742/), DOI 10.1162/neco.2008.12-06-420, describes a diffusion model for relatively fast, simple two-choice judgments. This is not evidence for reducing complex human reasoning or daily activity selection to two outcomes. The primary original indexed model discussion and experiment overview were inspected; no human load-comparison coefficients were calibrated here.

[Drugowitsch (2016)](https://www.drugowitschlab.org/assets/pdf/papers/scirep2016.pdf), DOI 10.1038/srep20490, gives continuous-time first-passage densities and rejection-sampling methods for a centered, symmetric, constant-coefficient Wiener model. Its author PDF mathematical text was inspected. The implementation uses those density identities with an independently derived simpler envelope, not copied upstream code or the paper's optimized proposal. No software/package or source PDF was downloaded or installed locally. Failed earlier screenshot access does not constitute visual equation verification.

The profile has **no defaults**. Boundary, noise, signal-to-drift gain, provenance and applicability must be supplied. Linear contrast-to-drift mapping, constant coefficients through one selected comparison, centered start, symmetric criterion and the known-source load identity representation are explicit engineering restrictions. Criteria formation through personal life, semantic understanding, changing attention, response execution/nondecision latency and human calibration remain missing. Parameters in all examples are synthetic; no visual-laboratory fitted value is transferred to body perception or the founders. This optional candidate must not be enabled as the production human chooser.

## Mathematical implementation and checks

`diffusion_passage.py` handles dX=v dt+sigma dW from zero to symmetric boundaries +/-b. It normalizes mu=v*b/sigma^2 and scales time by (b/sigma)^2. A one-sided drifted hitting-time proposal envelopes the joint first upper exit. The two-boundary time density has envelope factor 1+exp(-2*abs(mu)); its acceptance ratio is the zero-drift absorbing first-exit density divided by the unrestricted one-sided density. Time and exit side are independent for this centered model. A stable logistic draw supplies the side.

Short-time image and long-time Fourier alternating series evaluate the ratio. The switch at normalized time one chooses a numerical representation, not a human schedule. Sampling the continuous first-passage distribution avoids inserting an observation timestep or minimum thinking interval. Exact rational normalization avoids avoidable intermediate unit overflow; unsupported precision, time, contrast or unresolved series cases fail before the original random stream changes. Finite floats and finite-resolution random draws are still approximations: no exact-real or universal biological claim is made. The pending result is sampled at initiation conditional on constant inputs, held privately and delivered only at completion; it is not a simulated neural trajectory.

Tests compare sampled mean times and Laplace transforms with an independently solved backward differential equation, along with side frequency, time/side independence, sign reversal, unit scaling, series overlap and numerical rejection. These checks validate conditional mathematics, not human feelings or survival outcomes.

## Connected example and remaining work

The explicit-command fixture stays attached throughout collection, sensation, working binding, further collection, concurrent new sensation and retrieval, and comparison. The imperfect recalled scalar is compared as recalled, without restoring the original. Work continues independently; the comparison never assigns the next activity. Another person's messages and cargo remain separate. A mid-operation checkpoint and differently partitioned continuation match, observer queries do not draw again, and source-plus-cargo accounting remains zero. This lightweight synthetic world/controller fixture is not an autonomous lived history, generated-region realism test, or completed small-group milestone.

Conceptual path: actual matter -> private sensed signal; prior experience -> imperfect private recollection; selected comparison -> fallible judgment -> still-missing personal interpretation/deliberation. Feelings need their own applicable body/reception and affect mechanisms; this judgment is not pleasantness, pain, hunger or motivation.

Trusted Python callbacks can still capture external state, retain raw delivered snapshots or fabricate semantics. Existing private ownership checks are not a sandbox or a complete attention model. Full sensory/body/world mechanisms, general interpretation and attention, current affect, motivation, criteria formation and a production individual chooser, social participation, chosen making/experimentation and populated long-history validation remain open. No work allowance, activity order, group mind, historical invention clock or target outcome was introduced.

## Validation

200 focused checks passed; the full isolated staged-copy suite passed 796 tests, 1 optional performance skip, 2 existing warnings in 203.88 seconds.

The final snapshot was frozen before both suites: 122 source files (120 Python/two HTML) and four unchanged data files. Three source files are added, three existing integration files change, and 116 earlier source files remain byte-identical. Evidence is in `../out/autonomy-audit-2026-10-17/perceptual-comparison/`, including original draft/failure records, exact final source/data snapshot, XML/console results, checkpoint example and application hashes. Existing warnings remain the NumPy/skimage deprecation and terrain all-NaN slice. The separate stable copy, named master baseline, recovered originals and agreed goal are not edited. Tests ran in an isolated temporary copy; guarded application verifies identical tested bytes, not a new full working-copy run. **This section does not complete the whole rebuild.**
