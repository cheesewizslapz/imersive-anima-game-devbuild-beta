# R5 · A small local model as Mother Sentinel's judge (v1)

Evidence Map · read-only, nothing run · 12/12 fetches (one failed).

## Question
Which small local model setup could fill `judge()` on a Windows 11 laptop (RTX 4060 laptop GPU with 8 GB VRAM, 16 GB RAM, GPU shared with ComfyUI/FLUX, Godot and Blender) at $0, with no cloud and without fighting the GPU apps? What does it cost in RAM, VRAM and speed? How should the call be shaped so code can check the answer?

## Bottom line + what I'd do
Start with **llama.cpp's CPU-only portable zip**: no installer, no admin, and it cannot touch the GPU. Run a **1–2B Apache-2.0 model**, either Qwen2.5-1.5B-Instruct or Qwen3-1.7B (about 1–1.4 GB). **A three-word grammar** forces the answer into the allowed set. Run it in **shadow mode** first: record the verdict, change nothing, and compare it with Tyler's own decisions. The grammar fixes the *format*, not the *judgement*. Laptop speed is unknown until measured; the nearest measurements suggest seconds per finding on CPU, under a second on GPU.

## Evidence for (strongest first)
- **Portable and no-admin options exist (2).** llama.cpp's Windows builds are only .zip files. There is a CPU zip (`llama-b11435-bin-win-cpu-x64.zip`), CUDA 12.4/13.4 zips (these need a separate `cudart-…zip`) and a Vulkan zip [5]. Ollama: "does not require Administrator, and installs in your home directory by default". There is also a standalone `ollama-windows-amd64.zip` [1].
- **Both listen only on this machine by default (2).** llama-server uses 127.0.0.1:8080 and has an optional `--api-key` [4]. Ollama "binds 127.0.0.1 port 11434 by default" [3].
- **The answer can be forced into a fixed set (2).** llama-server has `--grammar` ("BNF-like grammar to constrain generations") and `-j/--json-schema` [4]. Ollama: "Provide a JSON schema to the `format` field". Its tips also say to put the schema in the prompt and use temperature 0 [2].
- **Keeping it off the GPU takes one setting (2).** `-ngl` sets the "max. number of layers to store in VRAM, either an exact number, 'auto', or 'all'", so `-ngl 0` keeps everything off the GPU [4]. The CPU zip has no CUDA at all [5]. In Ollama, `ollama ps` shows "100% CPU" / "100% GPU" or the split [3].
- **Download sizes (2).** qwen2.5: 0.5b 398 MB, 1.5b 986 MB, 3b 1.9 GB [8]. qwen3: 0.6b 523 MB, 1.7b 1.4 GB, 4b 2.5 GB [7].
- **Licences checked (2).** Qwen2.5 0.5B and 1.5B are Apache 2.0 [8]. Qwen3-4B is "apache-2.0" [9]. For Gemma: "Google claims no rights in Outputs" [10].
- **Measured speed from the nearest match (5, different GPU).** LocalScore ran Llama 3.2 1B Q4_K_M on an RTX 4060 Ti (desktop or laptop not stated): prompt processing 9,337 tok/s, generation 218 tok/s, time to first token 161 ms. On an AMD EPYC 7352 server CPU: 266 tok/s, 14.3 tok/s and 5.6 s [11].
- **Prompt reuse is on by default (2).** `--cache-prompt` is on by default [4]. Put the fixed instructions first, and each finding pays only for its own tokens (reasoning, 4).

## Evidence against
- **A full GPU means a slowdown, not a clean failure (2, dated 2023).** Since driver 536.40, when VRAM runs low the driver spills into system memory. Apps that "previously crashed" keep running "albeit at lower speeds". Turning that off brings back "the risk of a crash" [6]. A judge on the GPU while FLUX loads could quietly slow *either* app.
- **Ollama keeps models loaded.** It holds a model for 5 minutes by default (`keep_alive` 0 unloads straight away) and uses the GPU automatically [3]. It also has cloud features (switch them off with `OLLAMA_NO_CLOUD=1`) [3] and needs NVIDIA driver 551.61+ [1].
- **Licence traps.** Qwen2.5-**3B** is under "the Qwen license", not Apache [8]. Gemma restrictions pass on to anyone you share it with, and Google "reserves the right to restrict (remotely or otherwise) usage" [10].
- **llama.cpp changes fast.** `--mmap`/`--mlock` are already "DEPRECATED in favor of `--load-mode`" [4], and b11435 is a pre-release [5].
- **No laptop-CPU or 4060-laptop measurement** was found. The only CPU number is a 24-core server chip [11].
- **No evidence found on 1–4B judgement quality** for this task.

## Fine print
- **Qwen3 thinking mode.** `enable_thinking=False` is "a hard switch"; `/no_think` only works when thinking is on. The warning against greedy decoding is about thinking mode [9].
- **llama-server defaults to change.** Temperature defaults to 0.80, `-n` is unlimited, and `--timeout` is 3,600 s [4]. Set temperature 0, a small `-n`, and a timeout on the client side.
- **Other defaults.** llama-server `--sleep-idle-seconds` is off [4]; Ollama context 4,096, `OLLAMA_NUM_PARALLEL` 1 [3].
- **Sizes I did not check.** Llama 3.2 1B/3B, Gemma 3 1B/4B and Phi-4-mini 3.8B are estimated at about 0.6 GB per billion parameters, scaled from the Qwen sizes (reasoning, 4). That gives roughly 0.8 / 2 / 0.7 / 2.5 / 2.4 GB, plus a few hundred MB of working memory.

## Unknowns + how to find out
- **Licences not checked:** Llama 3.2 (the fetch failed), Phi-3.5/Phi-4-mini (MIT from memory), and Qwen3 0.6B/1.7B. Read each model card before picking.
- **Real speed on this laptop:** CPU and GPU, with and without FLUX loaded. I don't know; measure it with the test below.
- **Ollama `format`:** I don't know if it strictly enforces `enum`. Code validates either way.
- **Per-request `json_schema`/`grammar` fields in llama-server:** that part of the README was cut off, so not checked. The startup flags are confirmed [4].
- **Which app the driver spills when VRAM is full:** I don't know.

## How sure
- **Setup facts:** fairly sure. This covers the installers, flags, structured output and the licences I checked.
- **Speed on this laptop:** unsure.
- **Judgement quality:** quite unsure.

Both need our own test.

## Recommendation for Mother Sentinel

**Plug-in interface (off by default; the owner turns it on in config)**
- **Input.** Code builds it; raw file text is never sent. Fields: `id`, `lane`, `check`, `summary` (already redacted), and `evidence` (up to N items of `{root, path, line}`).
- **Hard rule.** Anything with `lane == "secrets"` never reaches the model; it returns "needs human" before any call.
- **Allowed output.** Only `duplicate_noise` | `real_conflict` | `needs_human`.
  - llama.cpp grammar: `root ::= "duplicate_noise" | "real_conflict" | "needs_human"`.
  - Ollama: `format` = a JSON schema with `verdict` as an enum of those three.
- **Code check.** Strip the reply, check it against the set, and map it to today's strings. Anything else becomes "needs human".
- **Timeout and fallback.** About 20 s per finding, at most 20 findings and about 120 s per sweep. Timeout, connection refused, bad output, or a host other than 127.0.0.1/localhost (refused in code) all give "needs human".
- **Logging.** Write the model file name, its hash and the plug-in version into the existing `"model"` field. `decided_by` stays None. In v1 the model only advises and never dismisses anything.
- **Batching.** One finding per call, one after another. Fingerprints already mean only new findings get judged. `-np` slots and continuous batching exist [4] but are unlikely to help on CPU (reasoning, 4).

**Cheap vs Expensive (both $0)**
- **Cheap: llama.cpp CPU zip.** Run it with `-ngl 0`, a 1–2B Apache model and the three-word grammar. The plug-in starts it and stops it after the sweep. About 1–2 GB of RAM while running, 0 VRAM, and a few seconds per finding (estimate).
- **Expensive: Ollama on the GPU with Qwen3-4B (2.5 GB).** Likely faster and better at judging. But it holds VRAM for 5 minutes, contends with FLUX (the spill slowdown [6]), runs a background service and has cloud features to switch off. Only worth it if the cheap route isn't accurate enough.

**Lock-in line:** low. Both are localhost HTTP and the models are swappable GGUF files. Hide the server behind one function so switching is a config change. Pin a llama.cpp build number [4][5].

**Try first and test fairly (hand to experiment-judge)**
1. Pre-register the test.
2. Build a fixed set of 40–60 past findings that have Tyler's real decisions from `decisions.json`, plus a hidden slice.
3. Compare against two baselines: "always needs human" and a simple rule.
4. Run Qwen2.5-1.5B against Qwen3-1.7B (Qwen3-4B optional), CPU-only, at temperature 0, 3 repeats each.
5. Key score: how often a real conflict gets called `duplicate_noise`. Then measure seconds per finding with FLUX loaded and with it not loaded.
6. Adopt in shadow mode only.

## Sources (all checked 2026-10-11)
1. Ollama, Windows docs, https://docs.ollama.com/windows.
2. Ollama, Structured Outputs, Tips section, https://docs.ollama.com/capabilities/structured-outputs.
3. Ollama, FAQ, https://docs.ollama.com/faq.
4. llama.cpp, server README options table (first 100k characters read), https://github.com/ggml-org/llama.cpp/blob/master/tools/server/README.md (master).
5. llama.cpp Releases, b11435 (pre-release, 06 Oct), https://github.com/ggml-org/llama.cpp/releases.
6. NVIDIA, "System Memory Fallback for Stable Diffusion", https://nvidia.custhelp.com/app/answers/detail/a_id/5490 (updated 2023-10-31).
7. Ollama library, qwen3, https://ollama.com/library/qwen3.
8. Ollama library, qwen2.5, https://ollama.com/library/qwen2.5.
9. Hugging Face, Qwen/Qwen3-4B model card, https://huggingface.co/Qwen/Qwen3-4B.
10. Google, Gemma Terms of Use §3.1–3.3, https://ai.google.dev/gemma/terms (last modified 2026-04-01).
11. BenchmarkList, a copy of LocalScore results, https://benchmarklist.com/benchmarks/localscore/ (updated 2026-05-06).
12. Meta, Llama 3.2 licence, https://www.llama.com/llama3_2/license/ (fetch failed, not checked).
