# Living World: autonomy rebuild in progress

Working copy: `C:\LocalStudio\LivingWorldSim-herds-wip`. The separate stable copy is `C:\LocalStudio\LivingWorldSim`.

**The whole autonomy rebuild is not ready for review.** Normal people runs are blocked because the older dispatcher still contains imposed schedules, invention rates and collective decisions. The new path connects individual action records, actual generated-land material removal and independent controller inputs. It does not yet contain a production human-mind model, full physical sensing or the remaining body/social/making processes.

The agreed direction is in [MAIN-GOAL.md](MAIN-GOAL.md). The current source, tests, evidence limits and next dependencies are recorded in [WORK-STATUS.md](research-packet-2026-10-16/WORK-STATUS.md).

## Current components

- `thermal_body.py`, `thermal_response.py`, `thermal_sensation.py`: explicit passive body heat -> conditional local warm–cold prediction -> selected private thermal representation and typed memory. Synthetic calibration in diagnostics; no comfort, reward, task policy or production mind. See section 54.

- Private input/action boundaries check the shared timeline; comparison outputs are reserved and collision-checked before progression; controlled encoding uses the actual current view. These are section-52 connection repairs, not a new feeling or mind. Section 53 records reception prerequisites.

- `native_water.py`: opt-in native-water partition inside existing measured non-gut body mass, with conditional passive osmotic redistribution. Explicit initial quantities/parameters; no extra mass, gut absorption, thirst, reward or chooser. See section 51.

- `working_memory.py`: declared representation coordinates survive binding and readout; load-specific adapters refuse generic/foreign working scalars. No new feeling, human concept, coefficient or chooser is supplied. See section 50.

- `perceptual_comparison.py` / `diffusion_passage.py`: optional elapsed present-signal versus actual recollection judgment, privately owned and interruptible. Explicit uncalibrated profiles; no feeling, activity choice or production mind. See section 49.

- `individual_recollection.py`: opt-in joined port for one individual's current compressed context and current recalled alternatives. No recalled outcome becomes a present feeling, and no emotion, ranking, schedule or chooser is supplied. Existing profiles are unchanged; full production attention/affect/deliberation remain missing. See section 48.

- `remembered_outcomes.py`: opt-in current-recall connection for tentative subjective expectations. A narrow load interpreter uses a reconstructed working recollection, own attempt feedback and received signal without restoring physical truth. No persistent outcome table, reward, action ranking or retrieval schedule; trusted callback retention and the production mind remain unfinished. See section 45.

- `action_execution.py`: elapsed selected action, pause/resume and completion; no daily work allowance or forced activity order.
- `personal_experience.py`: private observations, reports, selections and performed-action records. The audit archive is distinct from a person's eventual fallible memory.
- `embodied_actions.py`: selected plant/fuel collection removes actual generated-land stock, with concurrent depletion, supplied carrying profiles and a shared nature clock. Physical profiles in integration examples are explicitly synthetic.
- `individual_control.py`: supplies a controller only its own delivered messages and routes that individual's intent to the physical action. No default chooser, rest assignment, shared camp memory or recipe input is supplied. This controller connection is not itself a human mind.
- `private_state.py`: checked private ownership includes nested traces, dictionaries, hybrid/private/inherited slot state, writable scalar/container subclasses, array/structured-record overlap and random backing state. Immutable profiles can be shared. No thinking policy or arbitrary-Python sandbox is supplied; see sections 40 and 43.
- `body_mass.py`: explicit measured initial body total plus actual retained matter, without counting swallowed/internal partitions twice. Cargo-to-body transfer conserves combined mass. No default weight, native metabolic/elimination/growth flows, energy, hydration, sensation or choice is supplied; see section 41. The full human-sensation requirement and current gaps are recorded in section 42.
- `normal_contact.py`: conditional static circular-contact central-axis normal stress, with independent traction integration checks. A read-only session adapter uses actual cargo and explicit shared gravity/geometry/load sharing, without creating a grasp, tactile percept, identity or choice. Real contact dynamics, tissue/receiver calibration and interpreted touch remain missing; see section 44.
- `sleep_physiology.py`: a sourced conditional Process-S calculation with explicit applicability; no assigned sleep/wake schedule or complete fatigue/body model.
- `terrain_sight.py`: necessary terrain occlusion geometry; a clear ray grants no perception, recognition or knowledge.
- `ground_motion.py`: chosen local walking/turning changes actual partial position, carried-stock location and sight origin. Explicit conditional profiles; unsupported travel domains stop as missing models, without choosing a detour or supplying remote knowledge. The integration validates actual exact cargo rather than rounded mass; full body-weight/energy dynamics remain missing. Test profiles are synthetic; see section 35.
- `experienced_learning.py`: opt-in private transition expectations from received observations around completed attempts. Explicit model profile and separate interpreter/chooser required; no production human mind, automatic recipe or skill award. See section 21 for the assumed prior/update mechanism and remaining perception/memory work.
- `cued_memory.py`: opt-in, separately owned cued-memory candidate with elapsed encoding/retrieval, fallible access and interruption. Encoding requires current input or actual recollection rather than raw receipt history; validated pending encoding retains its selected input. Unsupported old pending encodings stop before shared physical progress. Explicit profiles required; no shared mind or task chooser. Sections 22 and 47 distinguish these component boundaries from the still-missing production attention/retention model.
- `load_sensation.py`: actual owned carried material supplies an explicitly profiled private static-load signal through an attended window, alongside work/memory. One world gravity, separate receivers/noise and no automatic encoding or task choice. The uncalibrated candidate is not complete human proprioception; see section 26.
- `working_memory.py`: opt-in private associative working-store candidate. Chosen elapsed binding and cue readout can produce interference, without an original-item lookup, fixed item count, forgetting timer or assigned task. Representation/profile examples are synthetic; this does not complete attention, working memory or the production mind. See section 27.
- `personal_context.py`: opt-in separately owned context candidate updated from currently delivered interpreted observations/recollections. Current context supplies working-store cues without per-stage external cue patterns. Explicit synthetic projection/initial state/coefficients; no production chooser or full attention model. See section 28 and the [pictogram](research-packet-2026-10-16/visuals/living-world-private-memory-v1.png).
- `oral_intake.py`: selected ingestion transfers actual cargo into separately owned retained swallowed matter over performed time, with no meal schedule, default rate, energy award or fabricated hunger/food knowledge. Profiles are scoped/synthetic; digestion, absorption and a complete body remain missing. See section 29.
- `gastric_liquid.py`: optional, explicitly scoped initial free-water bolus partition within the same owned body material, advancing on shared elapsed time without a drinking policy. No default human kinetics, ongoing inflow, food-matrix/secretory mechanics, absorption, hydration or sensations are supplied. Synthetic integration profiles; not an unrestricted lifetime body model. See section 36.
- `gastric_inflow.py`: separately scoped continuous-input engineering extension driven by actual oral debits. Ongoing/repeated/interrupted drinks preserve whole-body material and prior internal passage; observer calls do not reset the process or define input episodes. No clinical calibration, mixed-food/secretory mechanics, systemic absorption, feelings or drinking policy is supplied. See section 37.
- `material_composition.py`: optional separately sourced wet-mass constituent accounting follows the same actual collected and swallowed material. Unknown contents stay uncharacterized; backend contents do not become nutritional knowledge, energy or hydration. Test compositions are synthetic. See section 31.
- `food_evidence.py`: offline identity/integrity-checked USDA SR Legacy water characterization with explicit statistic/applicability selection and preserved source uncertainty/identity conflicts. Three original data records are retained; actual plant-mass ecology, digestion and hydration remain unfinished. See section 32.
- `plant_matter.py`: separately initialized world-owned plant-part kg stocks connect to exact collection, cargo and swallowing, retaining supplied identity/composition. Joint source/carrying events and load integration preserve the tested partitions. No production species/biomass generator, growth, replenishment, processing or chooser is supplied; see section 33.
- Annual climate/crop draws use absolute years with one bounded cache block. Planned run length no longer changes earlier conditions or causes the environment to loop. Unsupported daily weather and old saved adapters stop explicitly instead of silently changing conditions/history; see section 23.

Previous narrow fixes for sharing conservation, split supplies and remembered remote camps remain preserved. The rejected gathering-choice and bounded-work-day stages are historical records, not approved implementations.

## Run existing nature without people

In PowerShell:

```powershell
Set-Location C:\LocalStudio\LivingWorldSim-herds-wip
$env:NUMBA_NUM_THREADS = '4'
python run_sim.py --nature-only --seed 9 --years 5 --size 220000 --out out/my-nature-run
```

Use a new output folder to preserve earlier results. `--size 32768` is a smaller diagnostic region. Nature-only mode runs existing land and animals; it does not certify the unresolved ecological transfers, climate or physical assumptions.

For explicit reproduction of rejected people behaviour, replace `--nature-only` with `--legacy-diagnostic`. Its logs, exported JSON and new viewers identify that status. Calls without an explicit supported mode stop before map construction or output. Older `run.py` and `diag*.py` calls encounter the same constructor guard. Do not bypass it to present an autonomous population.

The new embodied/controller components are currently exercised through integration tests and saved example traces. No autonomous production entry point is enabled for them.

## Verify the code

```powershell
Set-Location C:\LocalStudio\LivingWorldSim-herds-wip
$env:NUMBA_NUM_THREADS = '4'
$env:PYTHONPATH = 'C:\LocalStudio\LivingWorldSim-herds-wip\out\build-2026-10-16\test-dependencies'
python -m pytest -q
```

The latest tested source is recorded in [section62](research-packet-2026-10-16/62-OWNED-BODY-THERMAL-INPUTS.md). **209 focused checks;1737 full-suite passes, one optional performance skip and two existing warnings.** Explicit owned multi-site thermal inputs now support the restricted overall calculation; selected local chest input connects to imperfect private memory. The profiles and body fixtures are not human calibration. Overall private reception, present comfort/general affect and endogenous attention/motivation/deliberation/choice remain unfinished. **The whole autonomy rebuild remains unfinished.**

The installed Python 3.12 environment has the runtime dependencies. A fresh environment requires NumPy, SciPy, Numba, Pillow and Matplotlib; tests additionally use pytest and scikit-image with its dependencies. Preserve recorded numerical-library versions for seeded comparisons.

## Historical viewers and evidence

The saved full-size five-year viewers predate the autonomy repairs:

- [Seed 9](out/build-2026-10-16/verified/run_9_220000.html)
- [Seed 5](out/build-2026-10-16/verified/run_5_220000.html)
- [Seed 1](out/build-2026-10-16/verified/run_1_220000.html)

They demonstrate historical builds, not the current source or autonomous behaviour. Source hashes and their original results remain in `out/build-2026-10-16/validation.json`. Their original HTML is preserved.

Start the current research record at [the packet index](research-packet-2026-10-16/00-START-HERE.md), [the corrective review](research-packet-2026-10-16/12-CORRECTIVE-REVIEW.md) and [the physical connection](research-packet-2026-10-16/14-EMBODIED-ACTIONS.md). The recovered Claude originals remain unchanged under `chat-and-docs/`; missing original conversation turns were not reconstructed. The historical master build plan has not been edited.
