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

## Second feeling: fullness, plus three honest corrections (Oct 19, late evening)

Owner's choice: fullness discomfort first. What went in, in order, each with a test:

1. **Fullness discomfort** (`HungerSenseProfile.comfortable_gut_kcal`, `units_per_kcal_over_full`): stomach-stretch discomfort above a comfortable load, reported in the same attention window as hunger. Direction SOURCED (Sturm 2004, fullness VAS vs antral area r=+0.66); threshold 900 kcal of berries (~1.5 L) and gain 0.1 mm/kcal ASSUMPTION. The mind's outcome is now total felt discomfort = hunger + fullness, both VAS mm, added with equal weight (ASSUMPTION).
2. **Correction 1, mine:** the hunger reading had no floor, so "stuffed" read as -90 mm and, since lower felt discomfort is better, the mind was being *rewarded for stuffing itself*. A VAS runs 0-100 mm and 0 means "not hungry at all"; the profile now carries that instrument range (`scale_min/scale_max`, SOURCED as the scale's definition, Flint 2000). Test: a sourced profile reads 70 on an empty gut, 0 when full, never below.
3. **Correction 2, a number:** gut-to-body half-time 60 min was my guess and too fast; standard solid-meal scintigraphy (Tougas 2000, 123 healthy adults) gives normal limits of 90/60/10% retained at 1/2/4 h and a reference half-emptying time of about 100 min (Dickman et al., via the BJRS review). Now 100 min, tagged ESTIMATE (one first-order lag stands in for emptying + absorption).
4. **Recently absorbed energy dampens hunger** (`units_per_kcal_recent`, 3 h fade): direction SOURCED (Sturm 2004: the preload effect was energy-dependent at equal volume), gain 0.03 mm/kcal and fade ASSUMPTION.
5. **"Couldn't" feedback on the port:** a new private message kind `own-action-refused`. When the body cannot even begin a chosen act (hands so full the engine would have to invent a sub-resolution fill event, which Codex's `test_carried_mass_precision` rightly forbids), the person gets a refusal message instead of the world crashing, stays undecided at the same instant, and chooses again without that option; the mind stores the attempt as giving nothing. This is the same channel walking will need. An earlier shortcut of mine (treating <1 microgram of space as full) was reverted because it broke Codex's contract.
6. **Scene uses Codex's exact plant-mass stock** (section 33) for wild blueberries, which removed the float-rounding guard trips at the 20 kg carry limit.

Results, 5 days, foresight 3: 2 people seed 7, 3 people seed 3, 4 people seed 5, 2 people seed 9 all run end to end (4-16 s each, residual 0, 0-8 refusals). Over-eating fell from about 3x need to about 1.7-2x (men ~4,300 kcal/day eaten vs ~2,600 spent; women ~5,600 vs ~2,700). The woman in seed 7 learned on her own that an hour of gathering is worth it (+8 felt value, chosen 74 times) and carried a full 20 kg.

**Honest remaining gap (calibration, not mechanism):** the hunger-return curve is still a linear stand-in with two assumed gains, and it brings hunger back too soon after a meal. The sourced fix is a measured post-meal hunger profile (Flint 2000 gives 4.5 h VAS curves after a fixed meal) replacing the two gains; also a volume-based stomach instead of energy-as-volume. Not tuned to a target on purpose.

Checks: `tests/test_mind_loop.py` now has 22; full working-copy suite after install: **1,759 passed, 1 optional skip, 0 failed**.

## Third feeling: tiredness, and chosen sleep (Oct 19, night)

- **Tiredness** is a third reading in the same attention window: Process S (Codex's sourced `sleep_physiology.py`, rise 18.2 h / decay 4.2 h) mapped linearly to 0-100 (ASSUMPTION). Total felt discomfort = hunger + fullness + tiredness.
- **`GoToSleep`** is a new intent: lying down is the person's choice. **Onset and waking are physiology**: the two-process model's thresholds, now with Process C. `SleepThresholds` (added to `sleep_physiology.py`): H(t) and L(t) move with the time of day, lowest about 04:00, highest about 16:00 (Manca 2016 citing Daan et al. 1984). The body can fall asleep only when S >= H(t) (otherwise a `not-sleepy` refusal through the "can't" channel) and wakes when S <= L(t), found by scan + bisection as an event on the shared clock. Means H 0.67 / L 0.17 and amplitude 0.12 are tagged ESTIMATE (standard values as commonly reported; cross-checked: they give onset 0.64 at 23:00 and waking 0.085 at 07:00, matching the derived 0.62 / 0.093); the 1984 table itself was not opened.
- Two debugging finds on the way, both fixed with tests: (a) without circadian thresholds people nap-cycled every ten minutes (a one-threshold model lets you fall asleep the moment you wake); (b) a refusal ping-pong (sleep refused -> collect refused -> sleep again at the same instant) froze one person in a 4-person run; the mind now remembers "can't" answers until it feels something new, and if everything is refused it attends to its body again.
- Result, seed 7, 2 people, 5 days (scene clock starts 07:00): person 1 slept 22:36-07:43 and 00:46-07:43 on consecutive nights plus one mid-morning nap; person 2 similar. Nobody was told when to sleep. Scenes with 2, 3 and 4 people run end to end; energy residual 0.
- Checks: `tests/test_mind_loop.py` 25; full working-copy suite **1,762 passed, 1 optional skip, 0 failed**.

## Stress pass, speed fixes and starvation death (Oct 19-20, night)

A 4-person, 30-day run flushed out two performance bugs and one missing consequence; all fixed with tests, no result changed by the speed work:
- **Exact fractions were growing without bound** in the energy ledger (every absorption step multiplied by a float-derived fraction): 51 of 65 s in `gcd`. Transfer amounts are now quantised to a nanocalorie as exact fractions; conservation stays exact (same fraction debited and credited) and denominators stay bounded. 1,045 steps: 39 s -> 8.4 s.
- **`view()` rescanned a person's whole life on every decision.** It now keeps a cursor over the append-only, immutable record log (a pure cache, excluded from checkpoints; Codex's `test_comparison_completion_boundary` caught the first version, which had leaked the cache into the pickled state).
- **Nothing happened when the fat ran out.** Now the body draws on a lean (protein) reserve, 24,000 kcal per 70 kg from Cahill & Owen 1968 Table 1 (ARITHMETIC, scaled by body mass), and dies when that too is spent. Death is an event on the shared clock (exact time), ends any action or attention, and a dead person is never asked to decide again. 4 people, 40 days, seed 5: the patch is gone by day ~10; person 1 (51 kg man, 13.5 % fat) died on day 40.6; the others were alive with 14-39 k kcal left. 8,010 decisions in 109 s.
- Checks: `tests/test_mind_loop.py` 27; full working-copy suite **1,764 passed, 1 optional skip, 0 failed**.

## The learning core split out (Oct 19, late night)

`mind_core.py` now holds the game-neutral chooser (`LearningCore`, `CoreProfile`, `Instance`): instance memory with ACT-R activation and decay, blended values, curiosity default, foresight over the agent's own felt sequence, and refusal handling. It knows nothing about bodies, clocks or the sim. `mind_ibl.py` is the sim adapter (messages -> feelings/refusals, option keys -> intents, the attend habit). Verified byte-identical behaviour: the same 3-day, 2-person scene produced the same 288 decisions before and after the split. `tests/test_mind_core.py` (4 checks) runs the core alone on a toy world: it learns the relieving option, remembers refusals as nothing, is deterministic per seed, and shares nothing between agents. This is the piece to reuse for other agents (game bots): three calls per decision, `begin_opportunity()`, `note_feeling()` / `note_refusal()`, `choose()`.

## Seeing and walking; the learning core split out (Oct 20, after midnight)

**Learning core.** `mind_core.py` is the game-neutral chooser (instance memory with ACT-R decay and noise, blended values, curiosity, foresight, refusal handling, dynamic options). `mind_ibl.py` is the sim adapter. Verified byte-identical on the same 3-day scene (288 decisions) before and after the split; `tests/test_mind_core.py` runs the core alone on a toy world.

**Seeing.** `sight_sense.py` + the `LookAround` intent: an attended window that reports what is in view as the person would say it: kind, bearing relative to heading, distance, and a rough amount word (few/many), never the stock. Range 120 m and the amount buckets are ASSUMPTION (open flat ground, daylight); terrain line of sight exists (`terrain_sight.py`) but is not wired on the flat scene. Recognition is a stand-in: the scene supplies the name.

**Walking.** The mind now has a perceptual habit (look, then attend to the body: ASSUMPTION), adds a `goto:<place>` option for each place it can currently see, and executes it as turn-then-walk on Codex's motion port. No spatial memory yet: a remembered-but-unseen place is not an option (the first version looped every ten seconds wanting a place it could no longer see; "already here" was a second loop). Collection is resolved to whatever stock is underfoot (`CollectionBinding('*')`), with `nothing-here` and `nothing-to-eat` refusals for empty hands or crumbs the clock cannot resolve. Walking cost is load-aware (Compendium 17016/17018 for 2.3-6.4 kg and heavier loads).

**Scene.** `run_mind_scene.py` now builds a flat 9x9 map of 20 m cells with two berry patches (60 % west at (2,1), 40 % east at (6,7)); people start between them. `--no-walk` gives the earlier single-patch scene.

**Found and fixed on the way (each with a test):**
- A refusal was being stored as "that option gives nothing"; one "nothing to eat" with empty hands poisoned eating for good (a man with 20 kg of berries on his back stopped eating and sleeping). A "can't" is now logged, not scored.
- A man stayed awake 19 of 20 days after one sleep that happened to feel bad. The two-process model *starts* sleep at H; lying down is now the person's choice between H and H + 0.15 (ASSUMPTION margin), after which the body drops off on its own (`involuntary-sleep-onset`), pausing whatever it was doing; on waking the mind lets the paused act go and reassesses (`Abandon(reconsider=True)`, its own internal event, never implied by a plain abandon: Codex's test for that still holds).
- A bodily refusal or a self-requested reconsideration is re-offered within the same `choose_all` (same instant, bounded), so callers do not have to loop.
- A leftover attribute leaked into checkpoints and tripped Codex's invariance test; removed.

**Runs** (flat two-patch map, foresight 3): 2 people 10 days 4 s; 4 people 20 days 16 s; 3 people 30 days 23 s. Everyone sleeps once a day; in the 30-day run both patches were found and emptied. Energy residual 0 everywhere.

Checks: `tests/test_mind_loop.py` 31, `tests/test_mind_core.py` 4; full working-copy suite **1,772 passed, 1 optional skip, 0 failed**.

## Cognitive map, situation components, and three fixes they exposed (Oct 20, morning)

**Cognitive map.** `mind_ibl.py` now keeps a PRIVATE map in the person's own frame: a dead-reckoned pose that starts at (0, 0, heading 0) wherever the person stands and is advanced only by its own finished turns and walks (path integration: Etienne & Jeffery 2004; Loomis et al. 1993). Sightings are placed on that map from bearing and distance; a later sighting of the same kind within 5 m (`MIND_MAP_MERGE_M`, ASSUMPTION) is the same remembered place (`wild-blueberries#1`, `#2`...). Nothing reads world coordinates: `sight_sense.py` no longer emits the stock's cell (that was world truth leaking into the mind). The map can be wrong: an abandoned walk is credited with half its planned distance (ASSUMPTION); error hooks `MIND_WALK_ERROR_FRACTION`/`MIND_TURN_ERROR_FRACTION` exist and are 0 (perfect integration) until a sourced figure replaces them. A remembered place that should be in view (within 0.9 x believed sight range) but is not seen is believed gone. With the map, a person at one patch can walk 144 m to the other it can no longer see; in the 30-day run person 2 commuted between them. A new check proves the map matches the body exactly when nothing was abandoned (own frame rotated by the starting heading = world pose, and every remembered place lands on a real patch).

**Situation components.** `mind_core.py` situations may now be a tuple (hunger, discomfort, tiredness) with ACT-R partial matching on L1 distance; the felt total stays the thing the person would rather lower. Before this, "hungry 70" and "stuffed 70" were the same situation to the memory and eating-when-stuffed was valued like eating-when-hungry: **swallowed energy fell from ~5,500 to ~1,800-2,400 kcal/person/day** (Hadza-size need ~2,300) with no tuning of any number. This is the over-eating gap of the earlier runs, closed by a representation fix, not a calibration.

**Own bodily knowledge of "can't".** A refusal is now remembered as what it is (`known_cant`): nothing-to-eat until a collect of one's own finishes; nothing-here until a walk finishes; hands-full until an eat finishes; not-sleepy until felt tiredness has risen 10 mm (`NOT_SLEEPY_RISE_MM`, ASSUMPTION). Before: "sleep? no. sleep? no." 200-475 times in 30 days per person (the chooser re-asked after every feeling). After: ~10.

**Fixes found on the way:**
- Sensory noise was added AFTER the 0-100 mm clip, so people felt "-36 mm discomfort" and learned from it; the clip now applies to what is finally felt (`hunger_sense.py`).
- The chronicle printed every decision with the person's FINAL felt value (a lie of record); `run_mind_scene.py` now records the felt reading at the moment of each choice.

Numbers added to `constants_ledger.csv` (6 rows). Checks: `tests/test_mind_loop.py` 35, `tests/test_mind_core.py` 4; full working-copy suite **1,776 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-cognitive-map-2026-10-20/` (sha256 before/after).

Still open: 8 of 20 nights in the 20-day run began involuntarily (the body dropped off before the person chose to lie down) — sleep's learned value loses to hunger rising overnight; watch, not tune. Dead-reckoning error needs a sourced figure. The map does not forget. Next: two people in one place (sharing, speech on Codex's report channel).

## Other people, speech, and wandering (Oct 20, early morning)

**Seeing people.** `LookAround` now reports other living people in range as kind `person`, amount `one`, bearing and distance; no identity (recognition is not modelled) and the mind does not store them as places (they move). Both the preview and the committed look use the other people's poses at the end of the interval, including a paused walker standing where it stopped (that path had a latent crash when a motion existed with no progress).

**Speech, first step.** New intent `TellSeen(duration, choice_ref, told)`: the body talks for the duration (energy key `talk`, Compendium standing-talk band, ESTIMATE 1.5 MET); `told` is the speaker's own words in its own body frame (per item: kind, amount word, bearing from own heading, distance), built from its own map. When the saying ends, every other living person within `EARSHOT_M` (30 m, ASSUMPTION) who is awake receives it as a Codex `report` (`heard:<listener>:<n>`, believed speaker unknown) carrying the speaker's bearing, distance and facing relative to the listener, which is what the listener perceives of a person talking in front of it; sleepers hear nothing; nobody is near means a bodily `nobody-near` refusal. The listener places the told things on ITS OWN map from where it sees the speaker stand and face; hearsay never overrules its own eyes (a seen place keeps its own coordinates; hearsay fills only places never seen). `MindView.progress` (own sense of how far along the current act is, 0..1) lets a person hearing something mid-walk or mid-turn place it from where it actually is; the same sense now credits an abandoned walk or turn with its real fraction instead of a guessed half (Codex's `test_spatial_thermal_memory` field pin was widened by that one bodily field, with the reason in the test). The diagnostic `diag_map.py` maps every person's private map back to the world after a 6-day, 3-person run with speech: every pose and every place, seen or heard, lands on the real thing with error 0.00 m. No social feeling exists in this version (none is sourced): telling is tried out of curiosity and valued by what the speaker felt afterwards like anything else; since a saying takes one minute it is also the cheapest "do nothing", so people with nothing better to do chat a lot (157 tellings in 20 days for one man). Flagged, not tuned.

**Wandering.** Option kind `wander`: turn to a direction from the person's own random stream, then walk `WANDER_M` (100 m, ASSUMPTION). It exists because a person who knows no place could do nothing but wait; now they can go and look. Walking into the end of the represented world is a bodily `no-ground-that-way` refusal (it used to crash the run), remembered for a place until the person has moved, and never remembered for a wander (another direction is another try).

**What it does.** `--sight 50` (patches 72 m from home, so nothing is in view at the start): 3 people, 10 days, 24 s: everyone wandered until they found a patch; person 1 learned the second patch only by hearsay (it never saw it) and walked there 9 times; nobody starved. With the default 120 m sight nobody needs hearsay on this small map, so it shows up only in the checks.

**Bugs found and fixed on the way:** the option key inside a choice reference was being cut at the last colon, so a refused `goto:<place>` was remembered under the wrong key and the person asked for the same impossible walk every opportunity; the first version of mid-walk hearing ignored turns (places landed 100-250 m off; the diagnostic caught it).

Checks: `tests/test_mind_loop.py` 38, `tests/test_mind_core.py` 4; full working-copy suite **1,779 passed, 1 optional skip, 0 failed** (`tests/test_sim.py`, untouched code, run in four parts because the machine was slow tonight). Backup: `backups/pre-claude-speech-2026-10-20/` (sha256 before/after).

Open: a social feeling (none sourced; the honest route is a measured one, e.g. loneliness/affiliation scales, not an invented bonus); what else people could say (what they are doing, asking); food sharing (an act of giving, with no feeling behind it yet); the map never forgets; dead-reckoning error still 0 until sourced.

## Handing food over (Oct 20, morning)

New intent `GiveCarried(duration, choice_ref)`: the body spends 30 s (ASSUMPTION) handing up to one kilogram (ASSUMPTION) of whatever it carries to the nearest living person within arm's reach (1.5 m, ASSUMPTION). No target is named: you give to whoever is there. Bodily refusals: `nothing-to-give`, `nobody-here`, `they-are-asleep`, `they-are-busy` (the other's hands or feet are occupied: collecting, eating, walking, so no running act is ever disturbed), `their-hands-full`. The material moves as an exact fraction when the act ends (if the moment has passed, nothing moves); the giver's record gets a physical outcome; the receiver gets a private observation `received` with the kind and a rough word, never a figure, and its mind treats that as "eating may be possible again". Nobody is made to accept, thank or give back, and no feeling rewards giving: it is tried out of curiosity and valued by what the giver felt afterwards (usually slightly worse: less food in hand). In the 50 m-sight run, 4 handfuls changed hands in 10 days and two people learned both patches purely by hearsay. The plant-mass and energy accounts stay exact (the existing checks cover the transfer).

Checks: `tests/test_mind_loop.py` 39, `tests/test_mind_core.py` 4; full working-copy suite **1,780 passed, 1 optional skip, 0 failed** (`tests/test_sim.py`'s 12 counted from the earlier pass tonight: its code is untouched). Backup: `backups/pre-claude-giving-2026-10-20/`.

What a social feeling would need (not built): a measured scale, not an invented bonus. Candidates to research before anything goes in: the UCLA Loneliness Scale (Russell 1996) for a felt signal that time alone raises and company lowers; the Inclusion of Other in the Self scale (Aron 1992) for how close a particular person feels; and the hunter-gatherer sharing literature (Hadza: Marlowe 2004; Ache: Kaplan & Hill 1985) for how much food actually changes hands and with whom. Until one of those is sourced, the acts exist and the drive does not.

## The want for company (Oct 20, morning): a sourced social feeling, and walking up to someone

The first social feeling went in only after a source was found for it. **Tomova et al. 2020, Nature Neuroscience 23:1597** (40 adults, 10 h with no social contact): self-reported craving for social contact on a 0-100 VAS averaged **66.4 mm (SD 24.5)** at the end, and loneliness, discomfort and dislike rose while happiness fell (all P < 0.001); 10 h of fasting did the same for food craving (80.3 mm). That gives the direction (SOURCED) and one magnitude point (ESTIMATE). `social_craving.py` turns it into a felt state: starts at 10 mm in company (ASSUMPTION), rises linearly so that 10 h alone reaches 66.4 mm, is capped at the scale's 100, and in company the excess halves every hour (ASSUMPTION). "Company" is another living person within 5 m (ASSUMPTION, after the experience-sampling convention of "with others" = sharing the place; those studies find momentary loneliness lower with others present, r about -0.13 to -0.18). The engine keeps one private state per person (`social_states`, in the privacy walker's roots), previews it over each interval with company as at the interval's start, and the attention window reports it as a fourth felt component `craving` with the same sensory noise as the others. The mind's situation is now (hunger, fullness, tiredness, craving) and its felt total includes it; nothing says "go to people": if company relieves the feeling the mind learns that like it learns that food relieves hunger.

**Approach.** Option kind `approach`: turn and walk up to the nearest person seen in the last look, stopping at arm's length (1.5 m, ASSUMPTION); if they have moved since, the walk honestly ends where they were. `nobody-seen` is a remembered refusal until a person is seen again.

**What it does** (50 m sight, 3 people, 10 days, 37 s): one woman learned that walking up to someone helps (+6.9 mm felt relief, chosen 8 times); people were in company 22-47 % of the time with mean craving 51-70 mm (a three-person world with two patches 144 m apart is a lonely place). Everyone alive, residual 0.

Checks: `tests/test_mind_loop.py` 41, `tests/test_mind_core.py` 4; full working-copy suite **1,782 passed, 1 optional skip, 0 failed** (`tests/test_sim.py` counted from tonight's earlier pass; untouched). Backup: `backups/pre-claude-social-craving-2026-10-20/`.

Open: the recovery rate and base are guesses (a time course from the 2-hourly Tomova ratings would fix both; the paper's text gives only the end point); craving while asleep still rises (people sleep alone or together as they happen to lie down; no source either way); children, kin and particular people are not distinguished (Aron 1992's closeness scale is the candidate for "this person", not "a person").

## A bigger world and a 6-person month (Oct 20, morning)

`run_mind_scene.py` now takes `--map N` (N x N cells of 20 m), `--patches K` (the fixed west/east pair plus K-2 patches at cells drawn from the scene seed, never from a person's stream), and `--budget S` / `--resume` (run for S wall seconds, checkpoint the whole scene, continue later: the same exact-state checkpointing the checks already prove). Three speed fixes on the way, none changing any result: the preview copy of a random stream was copying its pre-drawn blocks element by element (12 ms a time, taken before every attended window: `Stream.__deepcopy__` now slices, 100x faster); the remaining path of a walk was re-validated against the ground on every interval (now once per nature day per motion, since the ground changes only at `nature.step()`; the memo is excluded from checkpoints, which Codex's pickle-identity check confirmed); and three places rebuilt a person's whole record list per decision (the view cursor, the same-instant re-ask, and the refusal counter). Day 3 of a six-person run went from 31 s to about 23 s, and the per-decision cost stopped growing with history.

One behaviour loop found and closed: `approach` when already beside someone returned "can't" every ten seconds forever (the untried option kept its curiosity value and seeing people cleared the refusal at once); it is now remembered as `already-together` until the person has walked somewhere.

**Run:** 6 people, 30 days, 500 m x 500 m, 6 patches, 1,500 kg of berries (seed 5): 45,805 decisions, 951 s wall in 150-s budget slices. Everyone alive; 479 sayings, 501 walks up to someone, 87 handfuls given (one man gave 50 times and learned it as about neutral; the woman who received 30 ended with the lowest store, so the giving did not make her fat); three patches emptied and 155 kg left; every person knew at least one patch only by hearsay. Output in `out/mind-scene-s5-6p-30d-f3-walk-map25-6patches/`.

Full working-copy suite **1,782 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-big-scene-2026-10-20/`.

## Sensory noise corrected, and curiosity that returns (Oct 20, late morning)

**Noise.** The felt readings had sd 15 mm per 5-s window, taken from Flint 2000's repeatability (CR 20-61 mm). That figure is BETWEEN TEST DAYS, so it already contains the body's day-to-day drift, which the sim's own state supplies; using it as moment-to-moment noise made every feeling three times too jumpy and washed out learning (a person's felt total swung 93 -> 169 -> 82 within minutes of waiting). The within-minute figure for reporting a feeling on a 100-mm line: **Bijur, Silver & Gallagher 2001, Acad Emerg Med 8:1153** (adult ED patients, pain VAS paired 1 min apart): 50 % of pairs within 2 mm, 90 % within 9 mm, 95 % within 16 mm, i.e. about 5 mm sd per rating (ESTIMATE: a pain scale standing in for appetite; no within-minute appetite figure found). Now 11.2 mm*sqrt(s) (sd 5 mm per window), tagged ESTIMATE with both sources. Effects seen, not tuned for: more company and less craving (people learn "walking up to someone helps" more cleanly), and intake back up to ~1.5x need with free berries at hand, which points at the fullness/satiety gains (still ASSUMPTION) as the real calibration gap.

**Curiosity that returns.** With instance-based learning, one bad try of an option is remembered forever at full value (its activation decays, but a single memory's blended value does not change). A man who wandered once, felt worse, and then waited in place for nine days while hungry showed the consequence. `CoreProfile.prior_activation` (off by default; -1.5 in the scene, ASSUMPTION) adds curiosity to every blend as a pseudo-memory with a fixed activation: as a lone memory ages past about 20 decision opportunities (d = 0.5) it falls below the prior and the option drifts back toward its untried value, so a bad try is tried again later. A check shows the single bad memory dominating while fresh and curiosity returning after 40 opportunities, and that without the prior one memory is forever.

**Sleep retry margin** after "not sleepy" lowered from 10 to 5 mm of felt tiredness (one rating-noise sd), because with the old margin a refusal near the sleep threshold blocked trying again for about 2.5 h, by which time the body had often dropped off on its own.

Checks: `tests/test_mind_loop.py` 42, `tests/test_mind_core.py` 4; full working-copy suite **1,783 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-noise-prior-2026-10-20/`.

## Drowsiness (Oct 20, midday): why people were falling asleep on their feet

Two to five nights in ten began involuntarily. The trace showed why: a person who started a 4-h wait or a 3-h gathering at 15:30 was never asked anything again until it ended, and by then S had passed H(t) + 0.15 and the body had dropped off. The two-process model puts sleep onset at H(t); the engine now treats the moment S first reaches H(t) as **drowsiness**: a running act is paused by the body (a `drowsy` observation records what was interrupted), the mind is asked, and an earlier "not sleepy" no longer holds. Once per waking period (the flag clears when the person actually sleeps); if the person carries on, the body still drops off at H + margin as before. Nobody is told to sleep: the mind lets the paused act go and chooses from its memory. Result on the same 10-day run: involuntary onsets 0-1 in 10 per person; onsets cluster at 23:30 and 03:30-04:00 by the scene clock (it starts at 07:00).

Checks: `tests/test_mind_loop.py` 43; full working-copy suite **1,784 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-drowsiness-2026-10-20/`.

## Terrain line of sight wired into looks (Oct 20, midday)

Codex's `terrain_sight.py` (section 18) now screens every look when the person has an eye attached (`attach_eye(person, EyeGeometry, target_heights_m)`): a thing in range is seen only if the line from the eye (1.5 m above ground, ESTIMATE from Hadza stature) to the target (a person at 1.0 m mid-body, a berry bush at 0.3 m; ESTIMATE/ASSUMPTION) is geometrically clear over the height field. Without an eye, looks are unscreened (the flat scene as before). The terrain model is cached per nature day (excluded from checkpoints). The scene takes `--hills H` (smooth bumps of height H drawn from the scene seed: a fixture, not a landscape). A check puts a 30 m ridge between home and the west patch: one patch in view from home, both from the ridge, both again with the eye removed. 3 people, 8 days, 300 m map, 12 m hills: ran in 15 s, everyone alive.

Full working-copy suite **1,785 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-terrain-sight-2026-10-20/`.

## A viewer for a run, and a heading that was exactly 2*pi (Oct 20, afternoon)

`mind_scene_viewer.py trace.json` writes one self-contained HTML page for a run: the map with its heights, each patch with the stock it had at that moment, every person where the record put them (dot, number, "z" when asleep), the last 400 recorded positions as trails, speech bubbles on sayings, a line on a handing-over, and for each person the four felt components, store and load, plus a scrolling list of the choices just made. Scrub or play through the days. It shows only recorded moments; nothing is interpolated. Plain diagnostic styling until the owner's style brief. `run_mind_scene.py` now records the exact position, current act, felt components and patch stocks at every sample, the decisions and the gifts.

Found on the first hilly 4-person run: a turn that ended a hair below zero was stored as a heading of exactly 2*pi ((-tiny) % tau rounds to tau in floating point), and the next walk's starting pose then disagreed with the body's by a full turn, which Codex's pose check rightly refused. `ground_motion.pose` now keeps headings in [0, tau).

Full working-copy suite **1,785 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-viewer-2026-10-20/`. Sample: `out/mind-scene-s11-4p-6d-f3-walk-sight80-map15-4patches-hills12/viewer.html`.

## More than one food (Oct 20, afternoon)

`IntakeBinding('*')` (mirroring Codex's `CollectionBinding('*')`): eating means eating whatever is in hand, the first kind carried; `nothing-to-eat` when the hands are empty. The scene's `--foods K` spreads the USDA-sourced kinds already in `sourced_profiles.py` across the patches (wild blueberries 610, bush cranberries 550, prairie turnip 1,560 kcal/kg); collection and eating rates stay the single ASSUMPTION for every kind (digging a root is not modelled as slower). Remembered places, sayings and hearsay carry the kind, so a person can be told about turnips it never saw. A check has a person gather prairie turnip and eat it, with the swallowed energy at exactly 1,560 kcal/kg. 4 people, 8 days, 6 patches of 3 foods, hills: 80 s, everyone alive, hearsay about all three kinds.

Full working-copy suite **1,786 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-foods-2026-10-20/`.

## Water and thirst (Oct 20, afternoon): the second bodily need

`water_body.py` is a conserved per-person water account in the same discipline as the energy body (exact microlitre fractions, residual 0 by construction, no number ever shown to the mind). Water leaves at the obligatory resting rate (skin ~0.5 + breath ~0.5 + urine minimum ~0.5 L/day: Tipton & Montgomery 2025 Exp Physiol review, taken as review figures) less metabolic water (0.4 L/day, ESTIMATE from the review's 350-500 mL), plus sweat rising with activity (0.4 L/h per MET above 1, an ASSUMPTION reaching the review's 2 L/h ceiling at 6 MET). It enters from what the person actually drank and from the water in food it actually swallowed (USDA SR Legacy water fractions: wild blueberries 85.5 %, bush cranberries 86.0 %, prairie turnip 60.7 %). Only the DEFICIT below normal body water is kept (60 % of mass for men, 50 % for women, textbook ESTIMATE); intake beyond it passes. Death at 15 % of body water lost (Wolf 1958 via the review; the review quotes 15-20 %): for a Hadza-sized man at rest with no water and no food that is day 5-6. Cross-check: 24 h without fluid with food, 18 men lost 2.12 % of body mass (Adams et al. 2020, Nutrients 12:2554); the account gives 1.1 kg/day at rest, 2.2 % of a 50.9 kg man.

**Thirst** is a fifth felt component in the same attention window (VAS mm): 30 mm base (ESTIMATE: Adams 2020, 34 mm over the 12 h after free rehydration) + 9.4 mm per 1 % of body water missing (ESTIMATE: Adams 2020, 55 -> 88 mm over 24 h without fluid at 2.12 % mass lost, i.e. ~3.5 % of a man's body water) - 30 mm per kg drunk recently, fading with a 1 h half-time (ESTIMATE: Rolls et al. 1980, Am J Physiol 239:R476, thirst falls within 2.5 min of drinking and returns toward baseline over the hour). Same reporting noise as the other feelings; direction SOURCED, form and gains ESTIMATE.

**Drinking.** `DrinkHere(duration)`: at surface water within reach (own cell or a neighbouring one: the shore lies within a 20 m cell, ASSUMPTION), water enters at 0.15 L/min (ESTIMATE: Rolls 1980 first drink ~0.37 L in 2.5 min; Adams 2020 1.46 L in 30 min when deprived) up to the deficit plus 0.3 kg (ASSUMPTION), then nothing more. `no-water-here` is a bodily refusal. Wet cells are seen as kind `water`, amount `many`, remembered, told and walked to like any place, except that the walk stops a cell short (one does not walk into the water). Codex's motion model refuses to represent wading; walking a line that crosses water a person can SEE is now a bodily `no-way-through` (perception, not remote knowledge: Codex's halt-not-hint rule stands for a walker that cannot see it, and its check for that still passes); a wander is bounded by the person's own sight range for the same reason.

**Run** (4 people, 8 days, 300 m map, 4 patches of 3 foods, 8 m hills, 2 ponds, seed 11): 51 s, everyone alive; each person drank 96-131 times (frequent small drinks: the act is 5 min and the cap is the deficit plus 0.3 kg), learned relief of +14 to +17 mm per drink, mean thirst 14-25 mm; the worst deficit was 3.1 kg on the first day, before anyone had found water (10 % of a man's body water, 14 % of a woman's: close). Viewer shows wet cells and a thirst bar. Speed: the line-of-sight traces were being computed on every interval for every pending look; now only when a look actually completes (3x faster on this scene).

Checks: `tests/test_mind_loop.py` 47; full working-copy suite **1,788 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-water-2026-10-20/`. Nine ledger rows added.

Not here: heat (sweat is activity-only), urine concentration and kidney regulation, water carried in a container, water quality, the inner osmotic physics (Codex's `native_water.py` is untouched and could later supply the body-water truth this account approximates).

## The first month with water: four things the stress run found (Oct 20, evening)

The 6-person, 30-day run with 3 ponds, hills and 3 foods (seed 5, 500 m map) first went badly, and each failure was a real finding:

1. **A woman died of thirst in six hours of walking.** The sweat slope (0.4 L/h per MET above 1, reaching the 2 L/h ceiling for hard work in heat) was far too steep for temperate walking. Replaced by an ESTIMATE from the same review's ambulatory figure: ~4 L/day in heat, i.e. ~2.5 L/day above rest for a day on foot -> 0.15 L/h per MET above 1 (walking 0.27 L/h). Ledger row corrected, tagged with what it was.
2. **Five of six died in the first three days because nobody knew where water was.** Camps sit by water (Marlowe 2010, The Hadza): the scene now places the first pond beside home rather than hoping people stumble on one. The chronicle also mislabelled a person dead of thirst as "alive" (it looked only at the energy body): fixed.
3. **A walk toward water the person could not see halted the run** (Codex's motion model does not represent wading, and its halt-not-hint rule is right). The honest physics: the body walks until it reaches the water's edge and stops there. The port now shortens such a walk to the shore (same choice reference) and the finished-walk feedback carries how far the person's own legs went (`distance_m`; a turn carries `turned_seconds`), so the map credits the real distance. `MindView.walked_m` gives the same sense mid-walk, which also makes a walk cut short by drowsiness or a saying heard mid-walk exact. Codex's pins on the feedback fields and the view fields were widened by those bodily fields, with the reason written in the tests; everything else in them still holds.
4. **A person froze for the rest of the run after falling asleep during a 5-second attention window**: the engine cancelled the window on sleep onset and told nobody, so the mind waited forever for a feeling. An interrupted window is now an experience of its own (`interrupted_by: sleep`, delivered on waking) and the mind attends afresh.

**Run after the fixes:** all six alive for 30 days; worst water deficit 1.4-1.9 kg (5-7 % of body water), mean thirst 15-20 mm, 116 handfuls of food given, hearsay about cranberries, turnips and ponds; 683 s wall in 150-s slices. The map diagnostic shows every person's pose and every remembered place (seen or heard) exact to 0.00 m after six days.

Checks: `tests/test_mind_loop.py` 50; full working-copy suite **1,791 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-water-2-2026-10-20/`.

## A bad prior, caught by a death (Oct 20, night)

In the fresh-seed month (seed 21) a man died of thirst on day 4 sitting 72 m from a pond he knew. His decision log showed why: every option was valued at exactly 10.0, the untried value. Two things had combined. The curiosity prior added this morning (-1.5 activation) outranked almost every real memory, because with d = 0.5 per decision opportunity and ~300 opportunities a day, yesterday's memories sit near -3; and the situation distance was the SUM of absolute differences over the felt components, so adding a fifth component (thirst) pushed every remembered situation farther from the present one. The mind had become a coin. The first water month (seed 5) had survived by luck.

Fixes: the situation distance is now the MEAN absolute difference per component (a scalar situation keeps its plain distance; ACT-R partial matching does not prescribe the aggregation); the prior activation is -4 (a lone memory falls below it after ~3,000 opportunities, about ten days), tagged with what it was and why. The core's own checks (situation components keep hungry and stuffed apart; curiosity returns) still pass; values in the rerun are differentiated again (eat 19, sleep 25, collect-3h -45, drink after drinking -4).

Also: a sighted person whose line crosses water it can see, or water right at its feet, gets the bodily `no-way-through`; a fixture without eyes still halts, which is what Codex's check demands. The shore-stop now uses the ground model's own check by bisection, so a path grazing a pond's corner is judged exactly as the model judges it. Checkpoints are written atomically (a slice cut off mid-write cost one 20-minute run).

**Reference month, seed 21** (6 people, 30 days, 500 m map, 10 m hills, 6 patches of 3 foods, 3 ponds, sight 100 m): all alive; 567 sayings, 54 handfuls, 2,911 drinks, 8,098 walks; worst water deficit 1.6-2.6 kg; mean felt (hunger, fullness, tiredness, company, thirst) about (23, 9, 45, 33, 22) mm; 55,698 decisions, 1,258 s in 140-s slices. Everyone gained fat (unlimited berries at hand: the satiety gap, still flagged). Viewer: `out/mind-scene-s21-6p-30d-f3-walk-sight100-map25-6patches-hills10-3foods-3ponds/viewer.html`.

Full working-copy suite **1,791 passed, 1 optional skip, 0 failed**. Backup: `backups/pre-claude-prior-fix-2026-10-20/`.

## Researched and not adopted: dead-reckoning error, map forgetting (Oct 20, night)

Looked for a figure to replace the map's perfect integration. The human path-integration literature measures BLINDFOLDED short walks: Chrastil & Warren 2021 (13 adults, 2-10 m): distance reproduction y = 0.75x + 1.28 m (compression, not a proportional error), angle reproduction y = 0.63x + 50.7 deg; Loomis et al. 1993 / 2001 (triangle completion, 2-6 m legs): systematic over-turning of small angles and under-turning of large ones, no stated error rate per metre. None of it describes a sighted person walking 100 m across open ground, who steers by what it sees rather than by counting steps. So the honest reading is that the sim's exact map stands in for landmark-based navigation, which is not modelled, and a blindfold-derived error would be the wrong error. `MIND_WALK_ERROR_FRACTION` / `MIND_TURN_ERROR_FRACTION` stay 0 and the hooks stay. Likewise no source was found for how long a seen place is remembered; the map keeps everything until the owner decides otherwise.

## A cross-check of the hunger response (Oct 20, early morning)

Leone et al. 2022 (Biology of Sex Differences 13:25; 24 normal-weight adults; a sandwich meal sized to 40 % of daily energy, about 950 kcal for these bodies, eaten in 15 min): hunger fell by 64 mm (95 % CI 55-74) and fullness rose by 76 mm (to a peak of 85-97 mm) immediately after the meal; hunger reached its nadir at 1 min in women and about 30 min in men. The sim's assumed hunger gain (0.0667 mm per kcal in the gut) gives a 63 mm fall for a 950 kcal meal: the one coefficient that was pure ASSUMPTION lands on a measured value. The fullness peak of ~90 mm after a normal large meal also says the sim's fullness DISCOMFORT (which starts above 900 kcal) is the right shape: a satisfying meal is not uncomfortable. So the over-eating with free berries is not the hunger model being wrong about a meal; it is people with unlimited food at arm's reach eating when hunger comes back to ~30 mm a few hours later, which real people with free food also do. Left as it is; recorded in the ledger as a cross-check row.

## Scaling datapoint (Oct 20, dawn)

10 people, 10 days, 620 m map, 10 patches of 3 foods, 4 ponds, 10 m hills (seed 33): 29,029 decisions, 883 s wall (about 90 s per simulated day, against ~45 s for six people: roughly linear in people, a little above from the pairwise company and earshot checks). Everyone alive; 293 sayings, 37 handfuls, 1,679 drinks. The cost is spread across Codex's exact-fraction clock and the Fraction arithmetic everywhere, not in any one place a cache would fix; a year for a band of ten at this rate is about nine hours of wall time per band-year on this machine. Output under `out/mind-scene-s33-10p-10d-...`.
