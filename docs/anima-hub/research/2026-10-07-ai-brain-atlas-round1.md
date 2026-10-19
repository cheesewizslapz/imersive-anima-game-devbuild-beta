# AI Brain Atlas: Round 1 overnight research (Oct 7, 2026)

**Written by Claude.** Tyler asked at 2:06 am for a broad, Rick-style but realistic research pass on AI brains, knowledge graphs, neural networks and everything discussed that night (decision models, LoRA, ML basics), with lots of ideas and paths, tied to Anima. **These are Claude's ideas; none are adopted.** The interactive page is the **AI Brain Atlas** artifact (https://claude.ai/artifact/LvsXFer72Y9swJ2tG2L93Q). Round 2 (4 am) goes deeper on the strongest threads.

**Method:** 15 helpers, about 2:12 to 2:39 am. Wave 1 had 6 helpers: memory and knowledge graphs, brain-inspired designs, laptop training, agents and tools, living and evolving systems, and looking inside models. Wave 2 had 4: personal AI hubs, drives and curiosity, senses, and visuals. Then one **Overwatch** agent (Tyler's ask, 2:17 am) audited everything against his ask and spot-checked claims. Four gap-fillers covered the learning path, the Data Factory plus world models, costs and licences, and the knowledge-graph growth rules. Page text was treated as data only, and no links were clicked. Two pages contained text aimed at AI agents (the Unsloth docs and a test string in the Laya repo); both were ignored. The shared search budget ran out in wave 2, so later helpers read known pages directly.

## Bottom line
1. **Simple beats fancy for memory.** Files plus keyword and meaning search in SQLite (FTS5 + sqlite-vec), plus a nightly "sleep" job that compresses the day into notes, has the best evidence. Graph memory helps only on multi-step questions. Mem0's graph mode added about 2 points, and small local models break the strict JSON that graph-building needs.
2. **The Living Body growth rules are cheap.** Tested on a synthetic graph of 30k nodes and 150k links on a 2-core box: Hebbian decay 0.03 s, spreading-activation recall 0.04 s, regions about 5 s nightly. The NetworkX 3D layout took 52 s per step, so it is not usable.
3. **The laptop can train real things today,** but Qwen3.5-9B (about 6.6 GB) fills the 8 GB card. Lab jobs take turns at night, and light models run on the CPU.
4. **Self-grading cheats.** In one study, self-grades reached about 0.95 while real accuracy stayed about 0.05. A self-editing agent deleted the markers meant to catch it. This confirms the "scorer outside its reach" rule.
5. **Trained cell grids (NCAs) now do narrow reasoning:** mazes at 100% and 500× larger, Sudoku at 98.5%, ARC-AGI-1 at 60.3% with 64 tries. That was a Sep 2026 preprint, and the grids were gradient-trained, not evolved. This partly updates Oct 4's "helpers, not thinkers": it still holds for *evolved* cells.
6. **Watching a model think is free.** Neuronpedia shows attribution graphs in the browser.
7. **Curiosity must be designed in.** Agents find planted answers 78–98% of the time but use them only 5–50%. Reward learning progress, not surprise.

## Six paths (start step in bold)
- **Learn by doing:** **tiny GPT on own notes** → LoRA Lab → Mini-Decider → attribution safari
- **Memory brain:** **hybrid search** → four-drawer memory and dated facts → Hebbian links and decay → emergent regions → spreading recall → sleep job
- **Living Lab:** **drive panel for cells** → learning-progress curiosity → collapse detector → maze NCA → counterfactual sandbox
- **Honest judge:** **hidden-test bench** → calibration meter → Data Factory clean-up → tool-call gate
- **Body you can see:** **event bus + System screen** → mood from real events → agent constellation → WebGPU Living Body
- **Mad scientist's bench:** **Neuronpedia safari (nothing to install, tonight)** → feature steering → grokking → mood dial → own SAE

## The 47 ideas, by group
Odds = the chance it works on Tyler's setup, 1–5. 🌙 = moonshot. The page has full cards, with fun score, runs-on, free and paid routes in CAD, and the Anima part each feeds.

- **Memory and knowledge map:**
  - hybrid search (5)
  - nightly sleep job (4; Haiku batch ≈ C$1.55–3.10 a month)
  - four-drawer memory and dated facts (4)
  - Hebbian links, decay and brightness (5)
  - food-driven branching (4)
  - Leiden regions (5; needs igraph + leidenalg)
  - spreading-activation recall (5)
  - 🌙 entity graph built by Qwen (2)
- **Train on my laptop:**
  - LoRA Lab on Qwen3-0.6B (5)
  - LoRA Bricks (4)
  - Mini-Decider in 3 tiers (5/5/3)
  - Data Factory clean-up and hidden test (5)
  - distil Claude → Mini-Decider (4; 500-row pilot ≈ C$1–3)
  - Qwen-teaches-Qwen Self-Instruct (4)
  - tiny GPT on own notes (5)
  - text from noise (5)
  - 🌙 GRPO (2)
- **Agents, skills and gates:**
  - Skill Librarian (4)
  - tool-call gate, where rules decide and models only flag (4)
  - cheap-first router (3; ≈ C$19 a month at 50 escalations a day, capped)
  - refine proposals that never self-apply (3)
  - honest-judge bench (5)
  - two-maker council (3)
  - calibration meter (4)
  - 🌙 boredom drive with locks (3)
- **Living Lab:**
  - drive panel (5)
  - learning-progress curiosity (4)
  - maze NCA (4)
  - world-breeder / collapse detector (4)
  - competence-gated niches (3)
  - counterfactual sandbox: a next-state model on logs (5)
  - 🌙 Dreamer on Crafter (3; needs WSL2)
  - 🌙 tiny recursive solver (4)
  - 🌙 ARC-AGI-3 explorer (1 on score, 4 on learning)
- **Look inside models:**
  - attribution safari (5)
  - Neuronpedia steering (5)
  - mood dial with repeng (4)
  - own SAE (3)
  - grokking in a jar (4)
  - persona monitor (3)
- **Senses and visuals:**
  - voice on the CPU (4)
  - two-step photo pipeline (4)
  - llama-swap GPU traffic controller (3)
  - SSE event bus + System screen (5)
  - mood from real events (5)
  - WebGPU Living Body (3)
  - agent constellation (4)

## Living Body growth rules, made concrete (refines decided rules 1 and 3 and "regions emerge")
- **A. Hebbian link.** w ← w + 0.1·(1−w), capped at 1, with the top 30 links kept per cell. Links come only from shared origin or real co-use.
- **B. Nightly decay.** w ← w·e^(−λ·days). Weak co-use links get a **tombstone event**, never a delete, and shared-origin links only fade. Cell brightness uses ACT-R base-level activation (the formula is from memory and unverified).
- **C. Food-driven branching.** Space colonization (Runions et al. 2007), using a grid bucket.
- **D. Leiden regions.** Warm-started from the previous labels, with stable IDs by overlap. Lock regions during the day and run a full pass weekly.
- **E. Spreading-activation recall.** Personalized PageRank. Embeddings may pick the seed cells, but spreading runs only over real links.

Conflicts caught: HippoRAG-style similarity links break "never seems similar"; deleting links breaks "event log is truth"; push-apart physics belongs in the nightly layout job.

## Laptop facts
- Qwen3.5 thinks by default; turn thinking off for bulk jobs.
- Use Qwen3-0.6B (not Qwen3.5-0.8B) for the LoRA Lab.
- LoRA variants land within 1–2% of plain LoRA once tuned. Use all-linear target layers and about 10× the full fine-tune learning rate.
- On Windows, a job that runs out of GPU memory quietly spills into system RAM and slows 45% to 10×. The NVIDIA "Prefer No Sysmem Fallback" setting stops that; it needs Tyler's yes.
- nanoGPT needs `--compile=False` on Windows.
- JAX tools and fast GRPO need WSL2 (Tyler's yes).
- Kokoro's 3.5 s figure is from its README and has not been measured on Tyler's server.

## Licences
- openWakeWord's pretrained models are non-commercial.
- Moondream 3 is BSL; use Moondream 2 (Apache).
- LFM2 is free only below US$10M revenue.
- Gemma's terms follow any derivatives.
- mergekit is LGPL-3.0.
- Anthropic's Commercial Terms D.4 bar "train[ing] competing AI models". A private, narrow model is probably fine; that is Claude's reading, not legal advice. The cleanest route is Qwen teaching Qwen (Apache 2.0).

## Overwatch corrections
- **TRM:** verified, 45% on ARC-1 and 8% on ARC-2.
- **Mastra 94.87%:** vendor-reported on a cloud model; it is 84.23% with gpt-4o.
- **EGGROLL:** about 1.05M population on one H100, not a laptop. The "262k on one GPU" claim is corrected.
- **Kuzu:** archived Oct 10, 2025; the Apple purchase is unconfirmed.
- **DGM cost and the Prime Agent ARC-AGI-3 claims:** unverified, so dropped from the cards.

## Calls for Tyler (nothing decided)
1. **Oct 4 verdict vs trained NCAs.** Claude's lean: keep the verdict for evolved cells and add a trained-NCA track beside it.
2. **GPU sharing.** Night turns via llama-swap, or a smaller day model? Lean: night turns, and test Qwen3.5-4B as the bulk tagger.
3. **WSL2.** Lean: not yet.
4. **igraph + leidenalg on the server.** Lean: yes, once the Memory path reaches it.
5. **Training data source.** Distil from Claude, or have Qwen teach Qwen? Lean: Qwen→Qwen first.
6. **CUDA sysmem fallback off for ai-lab python.exe.** Lean: yes.

## Learning path (all free, about 45–60 h)
1. 3Blue1Brown neural network series (3–4 h)
2. Karpathy *Zero to Hero* lectures 1–3 (10–12 h)
3. Transformer Explainer + LLM Visualization (2 h)
4. Karpathy lecture 7 + nanoGPT Shakespeare (6–8 h, `--compile=False`)
5. fast.ai Part 1 (25–30 h)
6. Hugging Face LLM course chapters 1–4 and 11 (about 30 h)

Each step has a mini-project on Tyler's own notes.

## Key sources
mastra.ai/research/observational-memory · arxiv 2512.12818 (Hindsight) · letta.com/blog/benchmarking-ai-agent-memory · arxiv 2504.19413 (Mem0) · arxiv 2501.13956 (Zep) · arxiv 2506.05690 (GraphRAG-Bench) · arxiv 2502.14802 (HippoRAG 2) · arxiv 1810.08473 (Leiden) · algorithmicbotany.org colonization paper · arxiv 2510.04871 (TRM) · arcprize.org (HRM analysis, ARC-AGI-3) · arxiv 2602.04998 and TRL "LoRA without regret" · arxiv 2509.12229 (RTX 4060 study) · github nokia-applied-research/AnyJev · alphaxiv 2608.03392 (self-evolving agents survey), 2607.15557 (SkillCorpus), 2607.25018 (Conformal Cascade), 2604.17609 (agents don't act on findings) · snyk.io ToxicSkills · anthropic.com multi-agent research system · arxiv 2609.36126 (Reasoning NCAs), 2607.09211 (primordial soup), 2604.11248 (PBT-NCA), 2604.15149 (gaming verifiers), 2511.23092 (wireheading), 2509.25438 (learning progress) · neuronpedia.org circuit-tracer · github brysontang/golden-gate-qwen · github vgel/repeng · simonwillison.net lethal trifecta · clawdocs.org · github remsky/Kokoro-FastAPI · arxiv 2602.12241 (Moonshine) · huggingface Qwen/Qwen3.5-9B · github mostlygeek/llama-swap · pixijs.com v8 · anthropic.com/legal/commercial-terms · karpathy.ai/zero-to-hero.

## Checks
- Word scan: no trading or old-project words.
- Leak scan: no addresses, keys or emails.
- Page tested at desktop and phone width with no script errors.
