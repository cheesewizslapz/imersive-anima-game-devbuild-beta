# AI Brain Atlas: Round 2 recipes (Oct 7, 2026)

**Written by Claude.** This builds on `research/2026-10-07-ai-brain-atlas-round1.md`. The interactive page is the same **AI Brain Atlas** artifact (https://claude.ai/artifact/LvsXFer72Y9swJ2tG2L93Q), which now has a "Round 2: recipes" tab. **Nothing here is adopted or installed.**

**How it ran:**
- The 4 am scheduled wake-up reached this session at 8:46 am. The likely cause is that the laptop was asleep. Tyler didn't know the scheduled run needed anything from him, and Claude should have said so beforehand.
- Overwatch (Tyler's 2:17 am ask) wrote 8 briefs. 8 helpers researched them, with at most about 10 searches each, reading real code, docs and model cards.
- Overwatch then audited the results and checked 4 claims itself: any2jev, the Unsloth version pins, the circuit-tracer file sizes, and ARC-AGI-3 local play.
- Result: 6 threads complete, 2 partial (Living Lab and Look-inside).

**Tyler's toolbox:** installed and verified at 8:53 am in the `ai-lab` folder in his user folder: torch 2.14.1+cu130, GPU ready, RTX 4060 Laptop, GPU math test passed, plus transformers 5.19.0, peft 0.21.2, datasets 5.1.0 and accelerate 1.15.0. Tyler wants to do his own reading before using it.

## Bottom line
1. Round 2 turned Round 1's ideas into recipes.
2. The memory brain is buildable now. It's one SQLite file with keyword search (FTS5) and meaning search (sqlite-vec), combined by RRF (k=60). A 50-question personal test checks it, with no AI judge.
3. The laptop training recipe is set: peft + TRL on Qwen3-0.6B.
   - WSL2 isn't needed.
   - **Unsloth would break the toolbox.** It pins transformers ≤5.17 and datasets <5, so it can only go in a separate venv.
4. Build the honesty tools first: a hidden test of 200 or more items, gates that fail closed, and nothing grading itself.
5. Look inside models through Neuronpedia or free Colab. The Qwen3-0.6B transcoders are 52.44 GB and won't fit locally.
6. Qwen3.5-4B scores only 0.8–4.2 points below 9B on vision benchmarks, at about half the memory (3.4 vs 6.6 GB of weights). That makes a tagging bake-off worthwhile.
7. The moonshots (evolved organs, an ARC-AGI-3 player) can run on the laptop but have low odds. Park them until the Honest Judge exists.

## Thread recipes (short)
- **T1 Memory (OK)**
  - Tables: chunks, FTS5 index, vec0 vector table and a dated-facts table, with a unique index so only one fact per subject is "current".
  - Embedder: EmbeddingGemma-300m (Gemma terms, needs its prefixes). Backup: bge-small.
  - Hindsight is really one table with a fact_type label. Mastra's observer/reflector is two prompts.
  - Facts are written as one plain line each, checked by a pattern match. No JSON.
  - `private.db` stays on the laptop and `shared.db` lives on the server. Both are rebuildable indexes; files and the event log stay the truth.
  - The sleep job runs on Haiku batch for INTERNAL notes only (about C$0.07 a night). PRIVATE notes go to Qwen.
- **T2 LoRA + Decider (OK)**
  - LoRA settings: r=16, alpha=32, all-linear, lr 2e-4, effective batch 8, max length 512.
  - Compare four arms by number of layers trained (`layers_to_transform`): 0, 4, 12 and 28. The 0-layer arm is the baseline.
  - Turn thinking off for decision data.
  - any2jev needs about 1 h of training (0.796). SemIf-OpenJev needs no training (0.813). ModernBERT is the cheap baseline.
  - Turn sysmem fallback off for both the venv python.exe and the base python.exe (needs driver 546.01+).
  - Next install would be trl, with Tyler's OK.
- **T3 Living Lab (PARTIAL)**
  - The Oct 4 verdict, refined: evolution builds helpers, gradient training builds narrow thinkers, and neither builds general thinkers.
  - The maze grid (NCA) is 10K parameters, trained on 9×9 mazes and solving up to 201×201. No public code exists, so we'd write ours or use smearle/pathfinding-nca.
  - Browser options: a WebGL shader (distill.pub), or Sakana's TF.js approach (WebGL2).
  - Curiosity: LP = max(0, slow error average − fast error average).
  - Drives use the Creatures rule (a drive going down counts as reward), fed only by the energy ledger.
  - Collapse-alarm strip from cheap stats.
- **T4 Judge + gates (OK)**
  - Twin tests with renamed items catch shortcuts.
  - METR: 30.4% of RE-Bench runs hacked when they could see the scorer.
  - ECE needs 200+ items. A perfectly honest model still scores 0.10 at 100 items.
  - Claude Code PreToolUse hooks fail open unless they exit with code 2, so Anima's gate must deny on any error.
  - OpenClaw's default on gateway hosts is "full".
  - DGM removed the logging that its hidden checker relied on. Rule: the Checker reads only logs the worker can't write.
  - An 11-row gate table is on the page.
  - A Haiku judge check costs about 0.35¢ CAD.
- **T5 Visuals (OK)**
  - SSE with a `?since=` catch-up. Close the stream when the tab hides and replay on return.
  - WebGPU should be on for Android 14 with an Adreno 720 (Chrome's blocklist), but this needs a test on the phone.
  - WebGPU can be slower than WebGL with many separate objects, so draw them as instances.
  - Space-colonization growth reached 30,554 nodes in 1.19 s (measured), so run it in a worker on the phone.
  - System screen fields come from real counters.
- **T6 Look-inside (PARTIAL)**
  - Grokking jar and Othello probe are the easiest starts.
  - repeng works on Qwen3, but needs its own venv (it pins numpy below 2 and is unmaintained).
  - circuit-tracer is too big to run locally.
  - Own SAE: about 1–2 h, estimated only.
  - 4B vs 9B: tok/s and tagging quality on this card are still untested.
  - llama-swap can't see Python jobs, so lab jobs must call its unload first.
- **T7 Organs 🌙 (OK)**
  - Merging works small: mergekit (LGPL) and peft TIES/DARE.
  - LoraHub's average (34.7) is below in-context examples (37.3).
  - Organs that might be merged must share one frozen base.
  - **Purge reach must follow the merge family tree.**
  - Fitness = the minimum of the select, hidden and twin scores.
  - Path to the rack: shadow probation, Tyler's yes, then the organ rack with rollback.
- **T8 ARC-AGI-3 🌙 (OK)**
  - Offline play is free: about 2,000 fps, no key needed.
  - The winners used 27–31B models (about 1%).
  - AERA solved 4 of 25 games with a 0.5B model.
  - There's a one-week laptop plan with Qwen3.5-4B. Expect 0–5%.

## Round 1 corrections (applied to the page)
- AnyJev "0.803, no training" was wrong. any2jev needs training; SemIf is the no-training option.
- "General thinkers" was too strong; trained cells are narrow thinkers.
- three.js's official example is 200k particles, not 500k.
- "SAE on 8 GB in 15 min" couldn't be found.
- circuit-tracer is 52 GB.
- The ARC winners used big models.
- OpenClaw uses a weighted blend, not RRF.

## Decisions for Tyler (nothing decided)
1. **Install trl?** Lean: yes, when the LoRA Lab starts. Unsloth only in its own venv.
2. **Bulk tagger:** 4B by day, 9B at night? Lean: a 50-note bake-off first; pick 4B only if it's within about 3 points.
3. **Sleep job:** Qwen only, or Haiku for INTERNAL notes? Lean: Qwen first.
4. **Mini-Decider:** Lean: ModernBERT as the baseline and any2jev as the second arm, judged on hidden tests plus a 200+-item calibration check.
5. **Living Lab:** Lean: browser drives and curiosity first. Maze grid as a weekend Lab job. Moonshots parked until the Judge exists.

## Checks
- Word scan: clean.
- Leak scan: clean.
- Page tested at desktop and phone width with no script errors.
- A labelled backup of the Round 1 page is kept: `ai-brain-atlas-r1-backup-20261007.html` (scratchpad).
