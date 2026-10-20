# 63. Mind loop v1: the first real chooser on the private port

Built and installed by Claude, October 19-20, 2026. Tag: Claude's work.

**This is the first person in the sim who decides for themselves.** It is not a
finished human mind, and normal people runs remain blocked. Everything here
is small on purpose: one new body account, one new feeling, one learning
chooser, one test scene.

## Why the order changed (owner's decision, Oct 19)

The Oct 16-18 work built body plumbing bottom-up (water, contact, 19-site
skin temperature, memory boundaries) while no person could choose anything;
every test drove the port with a hand-written script. The owner chose to
build the first real mind loop now and deepen senses afterwards, when a
choice actually needs them. Codex's stated next step (whole-body thermal
reception into typed memory) is deferred, not rejected.

## What was added

| File | What it is | Evidence tag |
|---|---|---|
| `energy_body.py` | Per-person conserved energy ledger. Expenditure = resting rate x activity multiplier, over actual elapsed time and the body's actual activity. Intake only from material this person really swallowed, through a first-order absorption lag. Empty store: the body cannot spend; starved time is recorded; death/wasting are NOT modelled. | Form: standard ESTIMATE (MET x resting). Numbers: caller-supplied, tagged per profile. |
| `hunger_sense.py` | Felt hunger as a selected attended window (same pattern as `load_sensation.py`): a noisy private reading from gut content and store deficit. Never a calorie number. | Direction SOURCED (hunger falls after a meal, tracks gastric content and emptying). Linear form and coefficients ASSUMPTION. |
| `mind_ibl.py` | Instance-Based Learning chooser: stores (felt situation, option, felt outcome), ACT-R activation with decay d and logistic noise s, Boltzmann retrieval (tau = s sqrt 2), blended value, default value for untried options (curiosity seed). No rule says "eat when hungry": it must be learned. | Formulas SOURCED (Gonzalez et al. 2003 via Nguyen et al. 2021 and Frontiers 2012; PyIBL). Defaults d=0.5, s=0.25 SOURCED (ACT-R). "Lower hunger is better" = the seeded survive drive, ASSUMPTION. Decay per decision opportunity, ASSUMPTION. Attend-before-choose habit, ASSUMPTION. |
| `individual_control.py` | New intents `AttendHunger`, `CancelHunger` on the existing port. | - |
| `embodied_actions.py` | `attach_energy_body`, `attach_hunger_sense`, `awake_hunger_sense`, `_activity_key`; energy plans previewed and committed inside the shared `advance_to`, hunger completion preflighted via `check_append` before any commit, interrupted by actual sleep. | - |
| `personal_experience.py` | Reserves the `hunger:` recorder namespace. | - |
| `tests/test_mind_loop.py` | 13 checks, all with SYNTHETIC numbers. | - |

## What the checks prove (and do not)

Proved: energy is conserved to the exact rational (residual 0); nothing is
created by eating; an unknown activity or food is refused, never defaulted;
felt hunger reaches only its owner; hidden stock cannot change feeling or
energy; a mind runs three simulated days with no script, stores at least ten
instances and has learned about eating; with zero curiosity an untried
option is valued at exactly its default, so nothing is pre-wired; after one
relief episode eating is valued above waiting; same seed gives the same
history, different seed differs; a checkpoint restored mid-run continues
identically (decisions, instances, energy audit); observer queries change
nothing; two minds share no state and cross-person input is refused.

Not proved: human calibration of any number; realism of the chosen
durations; anything about groups, speech, invention or long runs.

Full working-copy suite after install: **1,750 passed, 1 optional skip, 0
failed** (1,737 prior + 13 new), run on a Linux copy of the exact installed
bytes (hashes in `backups/pre-claude-mind-loop-2026-10-19/`).

## Honest limits of v1

- The repertoire is three bodily options (collect 1 h, eat 10 min, wait 1 h)
  and the person stays at the patch. Walking exists on the port but is not in
  the repertoire yet, because an impossible intent currently raises instead
  of feeding back "couldn't" to the mind.
- The mind keeps its own instance memory; Codex's cued/episodic memory
  pipeline is not used by it. Merge later; cheap now, expensive after social
  systems sit on top.
- An empty-handed "eat" runs for its duration and does nothing. That is a
  real failed attempt and the mind learns from it; it is not an error.
- Absorption lag is one half-time; the existing gastric-liquid model covers
  water only and was not reused.

## PERFORMANCE FINDING and fix (Oct 20)

Profiling 1 person for 1.5 simulated days: 45 s, of which **91% is
`check_private_state`** (`private_state.py` `visit`, 49.7 million object
visits). It re-walks every person's entire private object graph on every
view, choice and advance. Cost grows with history, so it is quadratic in run
length and linear in people. At this cost, 10 bands over years is not
runnable on a laptop. Options: (a) run the walker only in tests/audits and at
checkpoints, with a cheap identity check per step; (b) keep it but cap the
walk to new objects. Neither changes any result.

**Fix installed (owner: "do what's best", Oct 19 evening):** `EmbodiedSession.private_state_mode` = `'every-step'` (default, Codex's behaviour unchanged) or `'checkpoints'` (cheap clock/link checks every step; the full ownership walk on every attachment, every controller connection, and on `audit_private_state()`, which the scene runner calls at checkpoints). Measured on the same 400-decision run: 26.2 s -> 1.3 s, identical decisions, instances and energy audit. A new check proves the cheap mode still catches an aliased private object at the next audit. Full suite after: 1,752 passed, 1 skip, 0 failed.

## Scene run (Oct 19 evening): `run_mind_scene.py`

`python run_mind_scene.py --people 2 --days 5 --seed 7` -> `out/mind-scene-s7-2p-5d/` (chronicle.txt, trace.json). 752 decisions, 7.4 s wall, 6 privacy audits, energy residual exactly 0 for both people, 22 kg taken from the patch and all of it eaten, nobody starved.

What the two people did, honestly: both learned within a day that eating relieves hunger (person 2: 109 eat attempts, mean felt relief +1.75) and that waiting or collecting feels worse (hunger rises while working: collect-3h mean -14.7). They still collected now and then (curiosity and noise), ate everything they carried, and spent most of the time stuffed (felt hunger far below zero).

**Honest limits this exposes, which are the next real work:**
1. **One-step feeling only.** The mind scores an action by the feeling right after it. Collecting *feels* bad even though it is what makes eating possible. Real people chain expectations ("after I collect I can eat"). Codex's `remembered_outcomes.py` (section 45) already holds recalled subjective *sequences*; wiring the chooser to value an action by the sequence it remembers after it, not the next feeling alone, is the right next step and stays inside the no-steering rule.
2. **Only one feeling.** With hunger as the only signal, being stuffed is never unpleasant, so people over-eat. Fullness discomfort, tiredness (the sleep process exists on the port), cold/warm (thermal exists on the port) are the next feelings to connect, each as its own owned signal, never as a score.
3. **Repertoire is the body's, not a plan.** Options are durations the body can try. Walking is on the port but left out until an impossible intent returns "couldn't" to the mind instead of raising.

## Sourced numbers: approved by the owner Oct 19 evening, now in `sourced_profiles.py`

`sourced_profiles.py` holds every number with its tag; 13 rows were appended to `constants_ledger.csv`; `run_mind_scene.py` now builds Hadza-sized bodies (men odd ids, women even) on Henry 2005 resting rates, Compendium activity costs, USDA wild-blueberry energy, and ACT-R defaults. Re-run with sourced bodies: 2 people, 5 days, 414 decisions, 2.4 s, residual 0. The owner's words: "if it's factual data put it in there." The list as researched Oct 19 (secondary where stated):

- Resting rate: Henry 2005 Oxford equations, Table 12. Male 18-30:
  16.0 W + 545 kcal/day; female 18-30: 13.1 W + 558 (W = kg). Cambridge Core PDF.
- Activity: 2024 Adult Compendium (pacompendium.com). Sleeping 07030 = 1.0;
  sitting 07021 = 1.0; walking 2.0-2.4 mph level 17152 = 2.8; foraging with
  0-9.9 kg pack 04150 = 2.8; picking fruit/vegetables 08250 = 3.0; eating
  sitting 13030 = 1.5. 1 MET = 1 kcal/kg/h by convention (RMR, not BMR).
- Body stores: Hall 2008 (PMC2376744): fat 39.5 MJ/kg (about 9,440 kcal/kg);
  whole adipose rule about 7,700 kcal/kg. Hadza adults (Pontzer 2012, Table 1):
  men 50.9 kg, 13.5% fat; women 43.4 kg, 20.9% fat; TEE men 2,649, women
  1,877 kcal/day.
- Hunger: Sepple & Read 1989 (hunger rise correlates with 90% gastric
  emptying time, r = 0.75); Sturm 2004 (antral area vs hunger r = -0.59);
  Flint 2000 (VAS repeatability 20-61 mm, i.e. noisy). No source found for a
  deficit-driven term; keep it small and tagged ASSUMPTION or set it to 0.
- Starvation: Cahill & Owen 1968, about 2-3 months with water for a
  normal-weight adult; hunger-strike deaths at 46-73 days (secondary).
- IBL: d = 0.5, s = 0.25 (ACT-R defaults); default utility usually set above
  the best obtainable outcome to create exploration.

## Foresight (Oct 19 evening): valuing an action by what followed it

`MindProfile.foresight_steps` / `foresight_discount` (defaults 1 / 0 = v1, so every earlier check is unchanged). With foresight, an instance is valued over the person's own next N felt changes, geometrically discounted (ASSUMPTION: fixed horizon 3, discount 0.7, no causal attribution). Same seed-7 scene, 2 people, 5 days: collecting went from -14.4 to -7.7 (1 h) and -13.8 to -2.7 (3 h) in felt value, people took 70 kg instead of 41 kg, and the test proves a worse-then-better sequence flips the ranking only when foresight is on. 18 checks in `tests/test_mind_loop.py` pass. The merge with Codex's `remembered_outcomes.py` (recalled sequences through the elapsed memory process) remains the proper long-run home for this; it is not done.
