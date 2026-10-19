# Autonomy audit: working pieces, shortcuts, missing pieces

## October 16 correction: rejected behaviour rules

The user explicitly rejected fixed work allowances, water-first schedules and imposed choices. Labelling a choice policy as an assumption does not make it acceptable. Nature and bodies supply consequences; the person's developing mind must make the choices.

**The current people implementation is not compliant.** Normal people runs now stop before world construction. The old model is available only with explicit `--legacy-diagnostic`; `--nature-only` runs existing land and animals without people. Neither mode certifies the underlying evidence. This is containment, not completion of the replacement.

The gathering and same-day-account stages below are historical implementation records, not approved autonomy repairs. Their software tests passed, but they also tested rules the user rejected. See [the corrective review](12-CORRECTIVE-REVIEW.md) for current status. Do not continue the former bounded-work-day plan.


This audit concerns the active Land v2 simulation, especially the path from `run_sim.py` through `sim.py`, `land_adapter.py`, `herds.py`, `hunting.py` and the `land/` package. It does not certify every line, every cited paper, or every legacy prototype. Function names below are stable search anchors; line numbers change as repairs land.

**Fixed** means the specific defect has a regression test and was corrected. **Open** means verified code behaviour still needs a repair or an explicit model decision. **Research** means the measurement, its interpretation, or its transfer to this setting remains unresolved. A comment claiming something is autonomous is not evidence that it is.

## Three verified corrections

| ID | Code anchor | Defect and correction | State |
|---|---|---|---|
| A01 | `sim.py`, `_need_and_surplus` | The donor's available surplus was cached before multiple gifts. Later recipients could receive more than was removed. Recompute available surplus for each gift, and credit exactly the fresh and preserved food removed. | Fixed; three stock-mixture tests. |
| A02 | `sim.py`, `_consider_split`, `Band.__init__` | A newly split band inherited the constructor's ten units of wood in addition to its share of old supplies. Zero its common stock before the transfer. Initial founders retain their explicitly configured starting supplies. | Fixed; total goods, household food and people conserved in a forced split. |
| A03 | `sim.py`, `_consider_move` | Remembered remote camps were re-scored using their actual current resources without a visit. Use stored reports until observation updates them. Outdated beliefs can cause mistakes. | Fixed; hidden remote changes cannot alter the tested choice. |

These corrections do not validate the existing sharing preference, split trigger, or camp score. Those remain open separately.

## Decisions, information and memory

| ID | Code anchor | What exists and what remains | State |
|---|---|---|---|
| A04 | `sim.py`, `Memory`; `experienced_learning.py`, `cued_memory.py`, `working_memory.py` | The old capped/fading memory is diagnostic only. Private provenance, opt-in associative estimates, cued episodic access and a limited distributed working-store candidate are connected. Overlapping working bindings can affect selected readout, which can be episodically encoded without hidden truth repair. Explicit synthetic profiles and integration commands are not a production mind. The new fixture retains no earlier raw percept, but other arbitrary callbacks still can. Complete perception, attention, context creation, working memory, reconstruction, generalization and affect remain open. | Private memory candidates checked; whole memory/mind open |
| A05 | `_decide` | People compare activity scores. Food targets, personality weights, fixed skill preference bonuses, random score variation and a positive food-seeking floor are assumptions. These can dominate choices even when stores are full. Replace or explicitly justify the model; merely lowering hunting preference would impose a different desired result. | Open |
| A06 | `_work_cell`, `_plan_forage`, `foraging.py` | Gathering task score and destination now use private visit records or an explicitly uncertain exploration; failed visits update that person's belief. Hunting, fishing and wood collection still use live range information. The new gathering policy is an assumption, not validated psychology. | Rejected choice policy; diagnostic only. Private records and limited information checks remain useful. |
| A07 | `_site_score`, `_consider_move` | Remote score refresh is repaired, but scoring still combines hand-weighted current conditions and the leader decides for everyone. Local observation limits, old reports, disagreements and followers' choices remain. | Open |
| A08 | `_consider_raid` | Raid planning can inspect another band's current supplies. Participation and target choice are centrally assigned. A target must come from observations or reports, and participants must choose and travel. | Open |
| A09 | `_leadership` | Reputation is calculated and the highest-ranked adult becomes leader. Population thresholds supply elder/chief/council labels and council membership. There is no implemented person-by-person willingness to follow. | Open |
| A10 | `_consider_split` | A population/grudge formula triggers a split; kin and households move by membership rules. Fixing free wood does not make this voluntary. Represent a proposal and each person's response, with explicit dependency rules for children. | Open |
| A11 | `_outbreak_response` | Healer assignments, protection of selected healers, evacuation flags and extreme responses are scripted from group-level conditions. An evacuation flag is not a journey to a real camp. | Open |
| A12 | `_pair_up`, `_marriage_migration` | Partnerships and migration exist, but pairing gates and matches are prescribed. Compatibility, consent, information, travel and risks need separate treatment. Do not infer individual consent from a pair being generated. | Open |
| A13 | `_need_and_surplus`, `_barter` | Sharing and exchange move goods, but preferences and fixed reserve thresholds are invented. Band-wide trade authority and goods becoming currency do not yet follow from each person's choices. | Open |
| A14 | `_yearly`, `_birth` | Personality changes and inheritance use fixed coefficients. Relationships and experiences influence behaviour, but their effect sizes are not established by the existence of those concepts in real life. | Research |
| A15 | `CFG`, `_decide`; `individual_control.py`, `cued_memory.py` | The rejected dispatcher uses a seven-day reconsideration interval. The replacement has no global rethink clock: private input, own completion, own chosen wait/wake or a referenced internal event can call that person again. Another person's completion and observer calls do not trigger reconsideration. The optional cued-memory component times its own requested operations; general attention, spontaneous thought and production choice remain missing. | Legacy contained; private event timing checked for represented operations only |

## Learning, physical work and bodies

| ID | Code anchor | What exists and what remains | State |
|---|---|---|---|
| A16 | `knowledge.py`, `RATE`; `_discover_and_learn` | The source explicitly says discovery chances were tuned so technologies arrive over chosen numbers of years. This directly violates the user's rule. The catalogue and its prerequisites are also a developer-authored list, not open-ended discovery. | Open; highest priority |
| A17 | `_discover_and_learn` | Knowing about pits, latrines and wells can directly set the corresponding building flags. No selected construction job, material inventory or completed work is required on that path. | Open; highest priority |
| A18 | `_discover_and_learn`, `_work` | Crops can yield on a fixed calendar day; cultivation lacks a full sequence of seed acquisition, planting, tending, maturation and chosen harvest work. This is particularly questionable across latitude and hemisphere. | Open |
| A19 | `action_time.py`; `action_execution.py`, `embodied_actions.py` | The bounded day and water-first order are rejected and diagnostic only. The replacement connects selected partial actions, simultaneous real plant/fuel removal, carried materials and nature time without a day allowance. Section 25 makes unresolved numerical events stop explicitly instead of supplying zero yield, zero-time work or stalled choices. The long-history time representation is still incomplete. Physical sensing, complete bodily costs and remaining activities are unfinished; fixture controllers are not human minds. | Replacement conservation/progress checked; full body/time integration open |
| A20 | `_work` crafting/building branches | Outputs and bonuses use simplified costs; inspect clay, fuel, tools, wear, repair and intermediate goods. Knowledge cannot substitute for physical inputs or work. | Open |
| A21 | `_consume` | Knowledge of fire grants a food multiplier without a complete cooking operation and fuel account. Heat, digestibility and food energy need consistent accounting; cooking is not unrestricted creation of calories. | Open |
| A22 | `_consume`, `_night_risk` | Cold protection and survival contain fixed warmth bonuses; choice estimates and actual bodily consequences use different approximations. Review wind, wetness, clothing, shelter and fuel in one consistent model. | Research |
| A23 | `_walk_band`, `_leave_camp`; `ground_motion.py` | Legacy group travel remains rejected. The replacement routes a chosen local walk/turn through elapsed time and actual partial position; carried stock stays with its carrier. It assigns no route or destination. Profiles are explicit and synthetic in tests; water/ice and unsupported conditions halt as missing models. Full travel, body costs, perception, routes and social movement remain missing. | Partial physical connection checked; full travel open |
| A24 | `Person.eat_need`, body/reserve logic | Age bands, energy need, body mass and reserves are simplified. Adult energy units are useful accounting but do not establish equivalent needs for all bodies. | Research |
| A25 | birth and pairing paths | Births lack an explicit pregnancy process. Child-age gates and later birth probabilities need review together to avoid unintentionally adding two waiting periods. Kinship-related frailty is a strong simplification. | Open |
| A26 | `_sickness` | One generic illness combines exposure, severity, care effects and immunity assumptions. Named symptoms or dramatic chronicle text do not make this a researched disease process. | Research |

## Food, animals and the world

| ID | Code anchor | What exists and what remains | State |
|---|---|---|---|
| A27 | `hunting.py`, hunting ledger entries | Shared search/handling effort and real stock removal are useful. The empirical reference combines mixed foraging with a hunting model; weapon, ecosystem and skill transfers remain assumptions. | Research |
| A28 | `land/ledger_ecology.py`, tropical stock entries | Pooled animal biomasses are applied broadly even though their source warns against geographic pooling. Habitat labels alone do not specify a faunal community. | Research; high impact |
| A29 | `herds.py`, initialization around `need_obs` / `prod` | Plant production available to herbivores is inferred from the animal density it is supposed to support. This makes food capacity partly circular, rather than an independent check on that density. | Open |
| A30 | herbivore forage and human plant stocks | Separate stocks derived from overlapping productivity need an explicit budget. Verify whether edible plants and herbivore food are distinct resources or can be consumed twice. This is a risk to resolve, not a demonstrated numerical double-count in every cell. | Research |
| A31 | `herds.py`, species setup, `_births_for_r_max` | Growth rates, survival and inferred births need compatible definitions. Deriving fecundity from a measured growth rate is not automatically forbidden; using it to guarantee an abundance target would be. Avoid counting mortality twice. | Research |
| A32 | herd movement, splitting and joining | Herds respond to food and competition, but sensing range, group-size rules, calf survival and species differences are simplified. A moving herd is not individual animal cognition. | Open |
| A33 | `land_adapter.py`, local game stocks | Small game is an energy stock, not explicit births, individuals, flocks, seasons and migration. Whole-animal harvesting improves accounting but does not supply those missing processes. | Open |
| A34 | fish entries and renewal | Standing biomass, annual growth and human catch are different quantities. Commercial catch evidence must not silently become natural production. | Research |
| A35 | climate and adapter | Seasonal/monthly conditions exist. Section 23 repairs earlier rainfall/crop draws changing with requested horizon, table-end replay and silent calm-weather fallback. Canonical first-2,000-year draws are preserved; old saved adapters stop explicitly. Local daily weather, persistence, climate change and snow depth remain incomplete; modern analogues are not direct observations of this fictional 12-ka region. | Annual history integrity repaired; full weather/evidence open |
| A36 | `land/terrain.py`, `land/ledger_terrain.py` | Curved faults affect real terrain, but bend angles, spacing and relief choices remain procedural assumptions. More natural-looking terrain is not geological validation. | Research |
| A37 | `land/hydro.py`, `land/geology.py` | Drainage and geology are working generated layers. Finite accessible deposits, extraction costs, changing channels and dynamic water access require further coupling. | Open |

## Setup, observation and interpretation

| ID | Code anchor | What exists and what remains | State |
|---|---|---|---|
| A38 | founders, `CFG.dawn`, world configuration | The misleading know-nothing/Neanderthal source comments were corrected to acknowledge configured founder skills and the agreed modern-human starting plan. Missing starting abilities and dogs remain implementation gaps. Population, placement and supplies are explicit scenario choices. | Source description corrected; founder implementation partial |
| A39 | `sim_rng.py`, land RNG | Separate random streams make debugging easier. They isolate draws, not all consequences: changing rainfall can still change food and people's behaviour. Preserve that distinction. | Working, with documentation caution |
| A40 | export/viewer | Display aggregation and colour choices can be harmless. Test that camera position, frame interval and exported herd-dot grouping cannot alter simulation state. Observer omniscience is allowed only on the observer side. | Two finite observer-independence checks pass; full save/resume and future implementations remain open. See section 13. |
| A41 | logs and tests | Animal conservation tests and successful runs establish useful invariants. They do not establish voluntary social decisions, believable demography or empirical validity. | Working, limited evidence |
| A42 | legacy ledgers and backups | Old scans and old sources contain defects that may no longer be active. Keep a current import inventory and source hashes; do not count a retired dial as an active violation without tracing it. | Open inventory |
| A43 | `load_sensation.py`, `embodied_actions.py` | Actual carried material drives a private attended-window signal with one world gravity and explicit individual response/noise profiles. No raw food stock, interpreted heaviness, automatic memory or default choice is supplied. The linear static-load receiver and examples are uncalibrated, explicitly scoped candidates; grip, acceleration, other senses, attention, working memory and full human interpretation remain missing. | Limited source-to-input/learning/recall connection checked; full perception/mind open |

## What a completed correction must demonstrate

Section 29 adds `oral_intake.py`, selected carried-material ingestion and a private body-side swallowed-matter compartment. Actual cargo debit, partial interruption, retained mass and attended cargo-load change are connected. This does not repair legacy cooking multipliers or complete hunger, digestion, energy, illness or individual choice. Synthetic scoped rates and command fixtures remain diagnostic only; the swallowed ledger is observer-side, never perfect bodily knowledge passed to a chooser.

For a choice, identify the individual making it, the information available at that moment, the alternatives considered, and the resulting action. For a physical change, identify inputs, work, elapsed time and outputs. For evidence, identify the measured quantity, units, context and limits of transfer. For a test, explain what failure it would detect.

Do not make a test require everybody to survive, exactly enough hunting, a particular leader, farming by year 100, or a preferred level of equality. A wrong prediction should first trigger an investigation of mechanisms, observations and units—not a hunt for a multiplier that makes the result attractive.
