# Edit-layer experiment: the brief (plain version + precise version)

**Oct 11, 2026 · Status: plan only, nothing built · Source: Tyler's octopus question + two research reports**

How to read this: each section has a **Plain** part (the pattern, in everyday words) and a **Precise** part (the exact meaning, so Claude and any later builder build the right thing). If they ever disagree, tell Claude and we fix it.

## 1. What we're doing

**Plain:** An octopus never changes its blueprint (DNA). When the water turns cold it makes small, temporary changes to the working copy of the instructions, and when the water warms up it undoes them. Same body, same blueprint, a thin removable layer that handles the change. We test whether an AI can do the same: keep its main brain locked, and learn only a small add-on layer when the world changes.

**Precise:** Freeze a small neural network (the "base"). Evolve only a small vector of numbers (the "edit") that is added on top of the base's weights or activations. Compare against evolving everything. Goal: show the edit gets nearly the same score with far fewer numbers and can be removed to give back the original behaviour exactly.

**Name:** "edit layer" (also "octopus layer").

## 2. What the research says

**Plain:** Octopuses really do this: tens of thousands of small changes, mostly in nerve cells, shifting with temperature. Scientists still argue about whether the changes truly help or are mostly noise. Nobody knows what senses the cold. Nobody has found AI built on this exact idea, and nobody has run a fair head-to-head of "small layer vs retrain everything". That empty spot is our opportunity.

**Precise:**
- Established: ADAR enzymes do A-to-I editing; coleoids recode about 57,000 to 130,000 sites; editing is temperature-responsive and reversible within hours/days (small samples, one main lab).
- Contested: whether most edits are adaptive (Jiang & Zhang; Moldovan; Shoshan vs. the Rosenthal/Levanon groups).
- Unknown: the temperature sensor; no knockout of ADAR or an edit site in any cephalopod.
- Not supported: edits as a memory record. We make no such claim.
- AI side: no RNA-editing-inspired AI paper surfaced (title-level search of about 20 query variants, so "none surfaced", not "none exists"). Nearest real methods: LoRA, adapters, FiLM, steering vectors, ReFT, evolved plasticity rules. No published equal-compute test of evolved small edits vs evolved full weights.

## 3. How we'll know it worked

**Plain:** Three checks, all must pass:
1. The small layer gets at least 90% of the score that retraining everything gets, in at least 4 of every 5 independent tries.
2. It uses at most 1/10 as many numbers.
3. It beats a random small layer of the same size, and taking it off gives back the original exactly.
If it fails, that is still a useful answer.

**Precise:** (Thresholds accepted by Tyler Oct 11.) On sealed hidden contexts: edit score is at least 90% of full-retrain score in at least 80% of independent runs; edit parameter count is at most 10% of full-retrain count; edit beats a random edit of equal size; remove-edit output equals base output by exact equality (bitwise, not approximate). Evaluation cap: 300,000 test episodes per arm. Report interquartile mean with bootstrap intervals.

## 4. Brick and what it unlocks

**Plain:** The reusable piece is a **fair-test kit**: a rules file written before running, a runner that gives every method the same budget, a "do nothing" and a "random" comparison, hidden test worlds, and a results table. Any future "does this small change really help?" question uses it. If the edit layer passes, it can become an "edit tank" in the AI Forge, then let several AI characters share one brain with different layers, then give each job role its own layer.

**Precise:** Brick = rules-first file + runner with equal evaluation cap + no-edit and random-edit controls + hidden contexts + results table + small edit file format (.npy/.json). Unlocks in order, each gated on the previous passing: AI Forge edit-tank task; cells sharing one base with different edits; per-role edit libraries for agents.

## 5. Smallest first version, and what's left out

**Plain:** One small AI on a laptop in a tiny pretend world with a "temperature" dial that changes what the best strategy is. The AI's brain is trained at the middle setting, then locked. We compare five ways of adapting it to other settings. Cost about C$0.

**Precise:** NumPy only. One agent per run, repeated for at least 20 independent runs per arm (each run is one observation). A context scalar c in [0,1]; base trained at c = 0.5. Arms: (1) no edit (floor), (2) evolved edit, (3) full-weights evolved (ceiling), (4) random edit of equal size, (5) edit applied at the wrong context (checks the edit is doing context-specific work). Hidden in-between and outside contexts for testing.

**Left out on purpose:** several agents, any communication between agents, screens or viewers, cloud/GPU, language-model agents, 3D, changing network shape at the same time, databases, servers.

## 6. Three routes

| Route | What | Cost / time (estimate) | Confidence |
|---|---|---|---|
| **Cheapest proof (my pick)** | Plain Python + NumPy, hand-written evolution loop | C$0, about a weekend to build, hours of compute | Medium |
| Middle | Add an evolution library, rent a GPU for more repeats | C$0 to about C$40, 1-2 weeks | Low |
| Expensive | Cloud GPUs, small transformer with adapters | C$50 to C$500, weeks | Low; answers a different question |

## 7. Decisions (answered Oct 11)

- Language: Python in ai-lab. Done.
- Lane: research test first, AI Forge task later. Done.
- Thresholds and the 300,000-episode cap: accepted as written. Done.
- Records (research index, decision log, Our Words): none yet.

## 8. Must-not-change list

Nothing touches the server, the hub repo, any safety lock, any key or any account. Sandbox only, C$0. Nothing beyond NumPy installed without Tyler's OK. Nothing found online is adopted without his yes; no links clicked.

## 9. Steps

| Step | What | Check | Effort (estimate) |
|---|---|---|---|
| 0. Paper plan | One-page rules file with thresholds + 30-line smoke test | Tyler signs off; smoke test runs | Half a day |
| 1. Sandbox | World, five arms, logs | Exact-undo test, same-seed repeat test, pilot of 20 runs per arm | 1-2 weekends |
| 2. Replay viewer | Replays logged runs (optional) | Replay matches log | Only if Step 1 passes |

Later stages (shared-base cells, role libraries) wait for a pass at Step 1.

## 10. Likely failures

- **A lucky run looks like a win** → 20 independent runs, middle-of-pack scores with intervals.
- **Tuning on the test** → separate seeds for search, validation and a sealed final test touched once.
- **Nothing to adapt to** → before any run, the locked base must score clearly below a specialist at the new setting.
- **Loophole inflates scores** → watch replays of the top three runs per arm.
- **Edit applied to the wrong place** → tests for exact undo, unchanged base fingerprint, same-seed repeats.

## 11. Cost and effort

About **C$0**, 1.5 to 3 weekends, roughly **12 to 60 core-hours** compute for the full pilot. Low confidence until a 1,000-step timing run measures real speed.

## 12. Kill signals

- Edit fails checks 1 to 3 on two different tasks: stop that line, record it.
- No working smoke test after two weekends: stop and re-size.
- Any step needs money, a cloud account or more than NumPy: stop and ask.

## 13. Safety

NumPy only, fresh isolated environment, no secrets, network off during runs, no pickle files (.npy/.json/.csv only), caps on evaluations and time, a STOP file checked every generation. Outputs are numbers only and never run as code.

## 14. Not checked

Several key papers were read as abstracts or press pages only. "Found no AI paper" is title-level. All costs and times are estimates. The experiment design is Claude's own and untested.

## 15. Next action

Tyler's yes on Step 0. Then Claude writes the full rules-first experiment design for review before anything runs.
