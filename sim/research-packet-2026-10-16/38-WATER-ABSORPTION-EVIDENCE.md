# Water passage, tracer measurements and real body water

October 16, 2026, America/Regina. Evidence review and implementation requirements; no new absorption law, personal choice rule or clinical coefficient is implemented here.

## What the measurements actually mean

The current liquid components partition swallowed material into gastric and passed-pylorus portions. Neither portion is automatically systemic water. A molecule crossing in one direction, net water transfer, tracer concentration, body-water distribution and subjective thirst are different quantities.

In a seven-man intestinal perfusion experiment, net flow differed between solutions: distilled water and carbohydrate/electrolyte solution produced absorption, while 10% glucose produced secretion. Plasma tracer accumulation did not distinguish those conditions. The abstract reports means ± SE, with positive values meaning secretion: +4.40 ± 1.25, versus −9.40 ± 1.28 and −13.30 ± 1.22 mL/hour/cm respectively. These are segment-normalized measurements, not whole-person drinking rates. Segment length, participants' ages and the percentage-concentration basis are not established by the accessed, truncated abstract. No whole-gut conversion or coefficient is imported. [Gisolfi et al., 1990, original abstract](https://pubmed.ncbi.nlm.nih.gov/2305887/).

Lambert and colleagues manipulated drink volume and tracer dose/concentration in three experiments, each with six healthy young men. Trials followed an overnight fast, used randomized ordering and glucose/electrolyte drinks, and sampled blood for two hours. Blood-tracer accumulation tracked tracer amount/concentration rather than drink volume. This cautions against interpreting an unnormalized appearance slope as net water availability; it does not invalidate every appropriately specified tracer model. The original abstract, introduction and methods were inspected at the [academic-hosted primary paper](https://www.utoledo.edu/med/depts/medicine/endocrinology/pdfs/Use_of_a_Deuterium_tracer_tech.pdf). No fit, raw-data reanalysis or coefficient transfer was performed.

Péronnet and colleagues fitted labelled-water kinetics in 36 healthy young men after 300 mL low-mineral water, using plasma/urine measurements over ten days. Their reported absorption estimates depend on the compartmental model and experimental context. The authors explicitly identify unresolved validation, missing intermediate sampling and reproducibility questions. Model-fitting subgroup percentages are not fixed types of human body. Original abstract, selected methods, discussion and conclusion were inspected, without reproducing the fits. [Primary publisher article](https://link.springer.com/article/10.1007/s00421-011-2194-7). Our engineering inference is that its whole-ingestion fitted delay cannot simply be appended as an independent intestinal rate after an already fitted gastric delay.

## Consequences for the build

- Account separately for gut contents, systemic water, secretions returned to the gut, onward transit and actual losses. Bidirectional movement must conserve matter; a labelled ingested molecule entering blood does not prove positive net hydration.
- Solutes, phase, anatomical segment, initial state and conditions need compatible mechanisms and measurements. Do not multiply a per-centimetre laboratory rate by an invented whole-gut length, or assume all food water is immediately available.
- Keep reported means, SE/SD, individual variation and unknowns distinct. No laboratory cohort becomes the universal population or a default random distribution.
- Separate physical transport from sensing, feeling, interpretation and choice. Neither exact water totals nor research labels enter a person's private mind. No drinking schedule, action priority or target population follows from this review.
- Keep the present conditional liquid model's scope explicit. No absorption percentage, body-water initialization, thirst threshold or dehydration death line is supplied by this section.

The preserved older `research2/R6-body-heat-water-injury.md` proposes universal body-water/death thresholds using secondary references and back-calculates loss from a supposed survival duration. Those proposals are not adequate evidence for a native water-balance model. A proposal's presence does not establish that it executes: the targeted search did not establish those particular thresholds in the active source, and normal people runs remain blocked. The original document is unchanged.

## Verification and remaining work

This review changes documentation only. The current 107 source files and four food-data/manifest files must still match the stage-37 snapshot; its 621-pass result belongs to that exact source, not a newly implemented digestive model. Source-access and verification records are under `out/autonomy-audit-2026-10-16/water-absorption-evidence/`.

Native/systemic body water, electrolyte-dependent transport, losses, actual bodily reception and the individual motivation/deliberation connection remain missing. This review prevents an unsupported shortcut; it does not complete those mechanisms or the whole autonomy rebuild.
