# Existing body water can redistribute without becoming a feeling or a gift

October 17, 2026, America/Regina. A conditional physical substrate for later bodily reception. **This is not complete human water balance, intestinal absorption, thirst, affect or a production chooser. The whole autonomy rebuild remains unfinished and normal people runs stay blocked.**

## What is implemented

`native_water.py` represents two separately owned native-water reservoirs and a limited passive osmotic exchange law. Explicit intracellular/extracellular labels describe the intended compartment roles; they do not establish whole-body or individual-cell physiological accuracy. Starting water is a partition of `BodyMass.initialization.other_initial_body_mass_kg`, which already excludes every retained swallowed portion. A positive existing nonwater remainder remains. Osmotic quantities are explicit effective particle amounts, not extra solute mass, sodium identity or a dissociation assumption. All new state and coefficients are explicitly supplied; there is no default body-water percentage, concentration or human permeability.

Redistribution transfers the same represented water between the two pools. Their exact sum stays constant and nothing is added to total body mass or cargo. The current measured total still includes actual retained swallowed matter exactly once. New drinking stays in the swallowed/gastric/passed-pylorus account until a separate supported epithelial/systemic transport mechanism exists; passed-pylorus water does not become an automatic hydration credit.

`embodied_actions.py` attaches one owned process to the actual original body-mass account and advances it on the existing shared clock, including actual sleep, selected work and day boundaries. All domain checks precede physical/body/world commits. Unsupported state stops the simulation with a model error; it does not tell a person to stop working, sleep, drink or wait. Older checkpoints receive no invented process or water. Account/profile/initialization replacement cannot silently reset native state. Private-state checks include the new process and reject cross-person writable aliases.

There is no sensory message, emotion, reward, thought, job, recall request or choice generated from native-water totals. Existing private load sensing, imperfect working reconstruction and a selected comparison continue while internal water moves. A current body quantity, felt experience and recalled feeling are still different things. No new feeling is claimed here.

## Physical law and numerical implementation

For two ideal dilute, well-mixed, isothermal reservoirs, a solvent-permeable/solute-impermeable membrane, constant conductance and equal hydrostatic pressures, positive flow into the inner bath is

`dV_i/dt = g*R*T*(n_i/V_i - n_e/V_e)`, with opposite outer flow.

Here `g=area*hydraulic permeability` has units m3/(Pa s), volume is m3, `n` is mol of effective osmotically active particles, and temperature is K. Solute amounts remain fixed. Solute partial/inactive volumes, active channels, pressure regulation, circulation, temperature changes and nonideal chemistry are not represented. Volume is approximated from solvent mass and an explicit constant density. Thus these pools are not a supplied neuronal-cell-volume signal.

The limiting transport law follows [Kedem and Katchalsky (1958)](https://doi.org/10.1016/0006-3002(58)90330-5). The original paper text and equations were inspected through a [readable original-manuscript mirror](https://www.scribd.com/document/885387370/Kedem-Katchalski-1958), after publisher access failed. The ideal-solution and linear-response assumptions require applicability review, not silent use for every human tissue. No empirical membrane coefficient is imported. The physical gas constant is computed exactly from the [BIPM defining constants](https://www.bipm.org/en/measurement-units/si-defining-constants), `R=N_A*k_B`; this is not a biological preference parameter.

The implementation's normalized fixed-origin implicit solution is an engineering derivation. With `u=M_i/M`, `e=n_i/(n_i+n_e)`, and positive constant `a=g*R*T*rho^2*(n_i+n_e)/M^2`, the equation is `u'=a*(e-u)/(u*(1-u))`. Set `d0=u0-e` and `u=e+d0*exp(-z)`. Solve the monotone equation

`(2e-1)*d0*expm1(-z) + d0^2*expm1(-2z)/2 + e*(1-e)*z = a*elapsed`.

Its derivative is `u*(1-u)>0`. Evolution always refers to the physical initialization, rather than observer-dependent Euler steps. Independent high-precision separated-variable roots and numerical ODE integration check the implementation. Paired Fraction transfers conserve represented solvent exactly; this does not claim exact measurements or exact-real thermodynamic computation. A complete explicit Decimal context prevents unrelated rounding/exponent/trap settings from changing continuation. Numerical precision and declared validity scope are computational/model limits, not bodily prohibitions. Unresolvable changes or asymptotic remainders raise explicit errors rather than inventing a minimum transfer, clipping, reaching equilibrium instantly or resetting at midnight.

## Human-evidence boundary

[Fordtran et al. (1965)](https://www.jci.org/articles/view/105299), DOI 10.1172/JCI105299, studied controlled intestinal perfusion in twenty fasting adults, using segment-specific imposed osmotic conditions and experimental controls. Its regional/solute dependence, sodium solvent drag and barriers in series matter: an ideal closed impermeant-solute membrane does not supply normal human intestinal absorption or a whole-person coefficient. Original PDF methods/equations/results were inspected by the parallel researcher, and the publisher article page was checked independently. Screenshot access failed; no participant-data fit, digitized coefficient or physiology calibration was performed. No laboratory means, drug protocol or cue schedule is installed.

The examples use explicit synthetic native amounts, temperature, density and conductance solely to test the conditional equations and integration. They must not initialize founders or become human constants. Full epithelial transport, systemic input/output, solute identity/permeability, renal/respiratory/skin losses and pressure/temperature/autonomic regulation remain missing. Applicable reception must be implemented before this state can contribute to felt thirst or any other feeling. Physical totals alone cannot fill that gap.

## Connected examples and checks

One explicit selected-drink fixture begins with a measured total of 70 kg, partitioned native water of 30 kg, and one carried kg. After the carried kg is swallowed, body mass is 71 kg and native water still totals 30 kg. Gastric passage subdivides that swallowed kg; it grants no systemic credit. These are illustrative software values, not initial conditions for a simulated population.

A separate continuous command fixture performs collection, sensing, working binding, further collection, concurrent sensing/retrieval and a selected comparison while native exchange runs. Its recalled scalar stays imperfect. Mid-operation saving and differently partitioned continuation preserve native physics, memory, decisions and delivery. Another person receives no copied messages or cargo. Changing an unreceived native osmotic condition changes the physical partition but not the existing load-only mental path: the absent osmotic receiver is not replaced with hidden measurements or a normal feeling. These fixtures are not independently lived human histories or a production mind.

Validation covers exact paired-water conservation, opposite directions, equilibrium, dimensional scaling, high-precision/ODE references, clock partitioning, checkpoints, ambient Decimal settings, actual intake/body-mass/GI separation, sleep/day continuity, private ownership, altered-state rejection and preflight before any unrelated work commits. The initial development review found ambient Decimal dependence; it was corrected and regression-tested before the final source freeze. No pre-existing-code regression failure is claimed for this new mechanism.

## Working, partial and missing register

| State | Meaning |
| --- | --- |
| Working | Owned native-water subaccount within existing body mass; conditional passive exchange; shared-clock/private-state integration; independent mathematical and checkpoint checks. |
| Explicitly partial | Ideal dilute/isothermal/equal-pressure/impermeant-solute physics, negligible solute volume and fixed parameters; synthetic initialization/examples; current load-only interpretation and commanded diagnostic operations. |
| Missing next | Compatible human-domain composition/transport, actual gut/systemic transfer and losses, bodily reception, changing current affect, then links to experienced/remembered consequences and private deliberation. |
| Still missing across the rebuild | General attention/interpretation and concept learning, criteria/motivation and production chooser, callback-retention boundary, full body/world/social/making mechanisms and populated long histories. |

Next: establish the actual gastrointestinal-to-systemic water/solute mechanism and its human domain without stacking a whole-drink tracer delay onto the existing gastric delay. Preserve bidirectional secretion/absorption and physical losses where supported. Independently model reception and current experienced consequences; then connect actual felt experience to selected working/episodic memory and individual deliberation. No fixed water value, compulsory stop, task ranking or generic feeling container may replace these mechanisms. The complete small-group experience-memory-choice milestone remains unfinished.

## Source-specific validation

298 focused checks passed; the full working-copy suite passed 905 tests, 1 optional performance skip, 2 existing warnings in 226.54 seconds.

The final snapshot contains 126 source files (124 Python/two HTML), four unchanged data files and one unchanged test configuration, frozen before both final working-copy suites. Two integration files change, three source/test files are added, and 121 earlier source files remain byte-identical. Evidence is under `../out/autonomy-audit-2026-10-17/native-water/`, including before/final source snapshots, preliminary/final XML, console results, connected examples, primary-source register, development-review record and a read-only checker. Preliminary 82- and 84-pass runs predate the final freeze; they are not relabelled as full-source validation. Existing warnings remain the NumPy/skimage deprecation and terrain all-NaN slice. Named master/stable hashes and all four data files match; recovered originals and historical records were not edited. No software, model or research document was installed or downloaded onto the PC. **The whole rebuild is not ready for review.**
