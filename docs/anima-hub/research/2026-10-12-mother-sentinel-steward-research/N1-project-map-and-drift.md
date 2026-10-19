# Project maps (inventory + relationship graph) and docs-vs-code drift detection, for Mother Sentinel

Scope: how proven tools model a repo, how drift between docs and code is detected, incremental/versioned storage, LLM-friendly output, orphan/"who references X" queries, and stdlib vs heavier options. Researched 2026-10-12. Target: a read-only, stdlib-first Python watcher on Windows 11 with an SQLite file index (path, size, mtime, sha256) and a hash-chained JSONL findings log, mapping a Godot 4.7 project plus ~115 Markdown docs.

## 1. How code-intelligence tools model a repo, their schemas, and the smallest useful version

### Takeaway
Every proven tool reduces to the same core: **documents (files) -> symbol occurrences (definition or reference, with a location) -> symbols with relationships**. Aider's repo map shows the cheapest useful version is just a flat table of `(file, line, name, kind=def|ref)` tags plus a file-to-file graph derived from "file A references a name defined in file B", ranked with PageRank. SCIP is the richer, standardised version of the same idea; stack graphs (precise name resolution) is now archived and should not be adopted.

### Cited Findings
**Aider repo map (cheapest proven design)**
- Aider builds its map with tree-sitter (via pip-installable binary wheels); it "replaces the ctags based map that aider originally used", removing the need to install universal-ctags. It extracts definitions ("functions, classes, variables, types and other definitions") and references, and the map shows files plus "the critical lines of code for each definition" — [Aider blog, Oct 2023 (older)](https://aider.chat/2023/10/22/repomap.html)
- Ranking: "a graph ranking algorithm, computed on a graph where each source file is a node and edges connect files which have dependencies"; selected identifiers are those "most often referenced by other portions of the code". Budget set by `--map-tokens`, default 1k tokens — [Aider blog](https://aider.chat/2023/10/22/repomap.html)
- Output format: file path followed by colon; indented `│` lines showing selected class/method signatures; `⋮...` marks omitted code — [Aider blog](https://aider.chat/2023/10/22/repomap.html)
- Source-level schema: `Tag = namedtuple("Tag", "rel_fname fname line name kind")` with kind `"def"` or `"ref"`. Tags come from per-language tree-sitter `<lang>-tags.scm` queries: captures named `name.definition.*` become defs, `name.reference.*` become refs. If a language's query yields defs but no refs, aider falls back to the Pygments lexer and treats every `Token.Name` as a ref — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- Graph: `networkx.MultiDiGraph`, files as nodes; for every identifier, every referencing file gets an edge to every defining file with `weight = use_mul * sqrt(num_refs)`. Multipliers: identifier mentioned in chat x10; long (>=8 chars) snake/kebab/camel names x10; names starting `_` x0.1; names defined in >5 files x0.1; referencer is a file in the chat x50. Unreferenced defs get a 0.1 self-edge. Personalised PageRank (`personalize = 100/len(fnames)`) boosts files in focus — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)

**SCIP (Sourcegraph) — the standard, richer schema**
- SCIP is "a language-agnostic protocol for indexing source code" powering go-to-definition and find-references; Protobuf schema (`scip.proto`), Apache-2.0; indexers exist for Java/Scala/Kotlin, TypeScript/JS, Rust (rust-analyzer), C/C++, Ruby, Python (scip-python), C#/VB, Dart, PHP — no GDScript indexer listed — [sourcegraph/scip](https://github.com/sourcegraph/scip)
- Schema: `Index{metadata, documents[], external_symbols[]}`; `Metadata{version, tool_info, project_root, text_document_encoding}`; `Document{relative_path, language, occurrences[], symbols[], text?, position_encoding}`; `Occurrence{range (0-based half-open), symbol, symbol_roles bitset, override_documentation, syntax_kind, diagnostics, enclosing_range}`; `SymbolInformation{symbol, documentation (Markdown), relationships[], kind, display_name, signature_documentation, enclosing_symbol}`; `Relationship{symbol, is_reference, is_implementation, is_type_definition, is_definition}` — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)
- SymbolRole bits: Definition 0x1, Import 0x2, WriteAccess 0x4, ReadAccess 0x8, Generated 0x10, Test 0x20, ForwardDefinition 0x40 — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)
- Symbol string grammar: `<scheme> <manager> <package-name> <version> <descriptors>` with descriptor suffixes namespace `/`, type `#`, term `.`, method `name(disambiguator).`, type-param `[name]`, parameter `(name)`, meta `:`, macro `!`; local symbols are `local <id>` and must not escape their document — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)
- Design notes: per-document structure keyed by relative path; schema comments describe a spectrum from compiler-precise to "heuristic, syntax-based" indexers and say complementary indexes can be merged; `metadata` must come first in a stream; no incremental-update mechanics are defined in the schema itself — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)

**universal-ctags (cheap external binary, no Python deps)**
- JSON output is JSON Lines, one tag per line, `_type` = `tag` or `ptag` (pseudo-tag); fields include `name, path, pattern, language, kind, scope, scopeKind` (list all with `--output-format=json --list-fields`); JSON format version "1.0" is announced in a `JSON_OUTPUT_VERSION` pseudo-tag so consumers can detect changes; requires a build with libjansson — [ctags-json-output(5)](https://docs.ctags.io/en/latest/man/ctags-json-output.5.html)

**Stack graphs (GitHub) — do not adopt**
- "This repository was archived by the owner on Sep 9, 2025. It is now read-only." README: "no longer supported or updated by GitHub"; recommends forking. It was a Rust implementation of incremental, build-tool-free name resolution based on TU Delft scope graphs — [github/stack-graphs](https://github.com/github/stack-graphs); last push Sep 9, 2025 also reported by [GitTrend](https://gittrend.io/repo/github/stack-graphs)

**RepoGraph (ICLR 2025) — line-level code graph for LLM agents**
- Nodes are code lines typed `def` or `ref` with attributes line_number, file_name, directory; edges are `E_invoke` (def -> ref that depends on it) and `E_contain` (def -> internal components, e.g. method in class); keeps function/class relations, drops individual variables; built with tree-sitter; filters out built-in/stdlib and third-party calls — [RepoGraph paper](https://arxiv.org/html/2410.14684v2); venue [ICLR 2025 proceedings](https://proceedings.iclr.cc/paper_files/paper/2025/hash/4a4a3c197deac042461c677219efd36c-Abstract-Conference.html)
- Query = k-hop ego-graph around one search term (k=1 or 2) — [RepoGraph](https://arxiv.org/html/2410.14684v2)
- Plugged into four SWE-bench Lite systems it gave +2.0 to +2.66 points absolute (e.g. Agentless/GPT-4o 27.33 -> 29.67), "average relative improvement of 32.8%" — [RepoGraph](https://arxiv.org/html/2410.14684v2)

**Godot-specific structure (free, parseable with regex/stdlib)**
- TSCN/TRES are text: square-bracket headings (`gd_scene`/`gd_resource`, `ext_resource`, `sub_resource`, `node`, `connection`) followed by `key = value` lines, in that order; `;` comments; `format=3` = Godot 4.x; legacy `load_steps` should be ignored — [Godot docs TSCN format (master rst)](https://raw.githubusercontent.com/godotengine/godot-docs/master/engine_details/file_formats/tscn.rst)
- Examples: `[gd_scene format=3 uid="uid://cecaux1sm7mo0"]`; `[ext_resource type="Texture2D" uid="uid://ccbm14ebjmpy1" path="res://gradient.tres" id="2_eorut"]` referenced as `ExtResource("2_eorut")`; `[sub_resource type="SphereShape3D" id="SphereShape3D_tj6p1"]` referenced as `SubResource(...)`; `[node name="Camera3D" type="Camera3D" parent="." unique_id=795715540]` (unique_id Godot 4.6+) — [Godot TSCN docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/engine_details/file_formats/tscn.rst)
- UIDs live inside the files themselves (no central ID file); `uid://` references survive file moves; sub-resources have no uid — [Godot TSCN docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/engine_details/file_formats/tscn.rst)

### Inferences
- **Smallest useful Sentinel schema** (maps 1:1 onto SCIP concepts so a later upgrade is not a rewrite): `files(path, kind, size, mtime, sha256, lang, parsed_with, parser_version)`; `symbols(id, file, line, name, kind, def_or_ref)` (= aider Tag / SCIP Occurrence); `edges(src, dst, type, evidence_file, evidence_line)` where `type` in {`references`, `defines`, `instances_scene`, `attaches_script`, `uses_resource`, `connects_signal`, `links_to` (md link), `mentions` (md backticked name), `contains`}; `claims(doc, line, text, claim_type, target, status)` for drift.
- For a Godot project most of the high-value graph is *not* code symbols: it is scene -> ext_resource (scripts, textures, sub-scenes, .tres data) edges, all extractable with a ~50-line regex parser over TSCN/TRES headings plus `preload("res://...")`/`load(...)`/`class_name`/`extends` lines in `.gd`. That gives "who uses this asset" and orphan assets with zero dependencies.
- Use `uid` as the stable node ID for Godot resources (path as secondary), since uids survive renames; this directly helps drift and "moved file" detection.
- RepoGraph's own ablation (below in Q4) argues for 1-hop neighbourhoods, not 2-hop dumps, when handing slices to Claude.

### Gaps
- Could not confirm whether universal-ctags JSON exposes reference tags (`--extras=+r`, `roles` field) — the fetched page did not cover it; and did not verify current official Windows binaries for ctags.
- Did not fetch Kythe or Meta's Glean schemas (heavier server-based systems; likely irrelevant at this scale).
- The TSCN doc page fetched did not document `connection` fields or `script = ExtResource(...)` syntax explicitly; those exist in real files but are not cited here.

## 2. Detecting doc/code drift ("documentation rot")

### Takeaway
The proven cheap method is deterministic: **extract code-element references from docs (names in backticks/regex, file paths, config keys, links), then check whether each still exists in the current code index** — and, if history is available, whether it existed when the doc was last edited (DOCER). LLM review is layered on top only for "conceptual" staleness that string matching cannot see. Learned comment/code inconsistency models exist in research but are not practical for a stdlib watcher.

### Cited Findings
- Tan, Wagner, Treude: outdated code element references in README/wiki; studied 3,000+ GitHub projects; "most projects contain at least one outdated code element reference" at some point in history; filed issues, several fixed — [arXiv 2212.01479 (Dec 2022, older)](https://arxiv.org/abs/2212.01479v1)
- DOCER method: regexes extract code element references (variables, functions, classes) from README and wiki pages; each reference is checked against two repo states — the snapshot when the doc was last updated and the current revision; flagged **outdated if present in the snapshot but absent now**. Shipped as a GitHub Action that comments on PRs. Earlier study: "28.9% of the top 1000 most popular projects" have at least one outdated reference. False positives seen: a CMake flag still relevant to some users; a removed element whose functionality still exists in logic. Limitations: text only (not images), regexes not validated across all languages — [Tan et al., "Wait, wasn't that code here before?" (2023)](https://arxiv.org/html/2307.04291v1)
- Panthaplackel, Li, Gligoric, Mooney: deep-learning "just-in-time" detection of comments made inconsistent by a code change, "before they are committed"; outperforms baselines; paired with a comment-update model — [arXiv 2010.01625 (2020, older)](https://arxiv.org/abs/2010.01625v2); published at AAAI 2021 per [AAAI OJS](https://ojs.aaai.org/index.php/AAAI/article/view/16119)
- Swimm (commercial): docs are coupled to code snippets; "Auto-sync" runs in CI, auto-updates routine changes, and when a change is "impactful enough that Swimm oversight is needed" the verification check fails (blocks PR or opens an issue) and docs are marked potentially out of date — [Swimm docs](https://docs.swimm.io/features/keep-docs-updated-with-auto-sync/). Lock-in: proprietary format/service.
- Practitioner pipeline (blog, Apr 2026, single author — moderate reliability): three drift categories — reference drift (renamed config keys, removed flags, changed params; "fully automatable"), conceptual staleness ("the hardest category", given to LLM agents), structural decay (dead links/missing pages, "trivially detectable"). Stage 1 is deterministic (link checker, grep for references to deleted files, diff config keys in docs vs schema); Stage 2 LLM reviews per-PR diffs with JSON-schema output (doc file, inaccuracy, severity critical/warning/info, suggested fix); Stage 3 weekly full sweep. Cost estimate "200–400k input tokens" for a full sweep of a 100k-line repo; claimed savings: diff-scoped audits ~90%, cheap model ~75%, static pre-filter ~40%, caching unchanged files ~60% (with stale-cache risk) — [Vaughan, Codex CLI doc-rot](https://codex.danielvaughan.com/2026/04/26/codex-cli-doc-rot-detection-automated-documentation-repair/)

### Inferences
- **Recommended Sentinel "docs say vs code says" check, cheapest first:**
  1. *Structural* (exists already in her broken-link check): every Markdown link / `res://` path / file path in a doc must resolve in the file index.
  2. *Reference drift (DOCER-style)*: extract backticked identifiers, `res://` paths, `ClassName`, `func_name()`, signal names, input-action names, setting keys from docs; look them up in the symbols table. Status: `ok` / `missing-now` / `renamed?` (fuzzy match on same uid or similar name) / `never-existed` (planned feature, not drift — important for design docs that describe future work).
  3. *History-aware*: Sentinel's hash-chained log plus file index give her a poor-man's "snapshot when doc last changed": if a referenced name existed in the index when the doc's sha256 last changed and is gone now, that is high-confidence drift (DOCER's rule). This needs her to keep symbol-table snapshots or a symbol history table (`first_seen`, `last_seen`).
  4. *Claim-level / conceptual* ("the dash costs 20 stamina", "inventory has 40 slots"): extract numeric/config claims from docs with regex, compare to constants in `.gd`/`.tres`/`project.godot`; anything fuzzier goes into a report for Claude to judge — not the kernel.
- Many of the owner's ~115 docs are design/plan docs describing things not yet built; a naive DOCER check would flag them all. Classify doc type (from folder: `ideas/`, `research/`, `handoffs/`, `design/`) and treat "never existed" as *planned*, not *drift*; only "existed then disappeared" or "contradicts a constant" is drift.
- DOCER's false-positive examples suggest reporting as "potentially outdated" with evidence lines, never auto-editing — consistent with Sentinel being read-only.

### Gaps
- No precision/recall numbers for DOCER were found in the fetched pages; no numeric F1 for Panthaplackel et al. in the abstract page.
- Did not find an established open-source, stdlib-only drift checker; several new LLM-based tools surfaced in search (e.g. "dokken" on PyPI, "docverity", "codocia" crate) but were not evaluated and are likely early-stage.
- No academic source found specifically on game-design-doc vs game-code drift.

## 3. Incremental updates and keeping the map versioned/stable for consumers

### Takeaway
The standard trick is a per-file cache keyed on a change signal (aider: mtime; better: Sentinel's existing sha256), re-parsing only changed files and recomputing the cheap global step (graph ranking) every time. Stability for consumers comes from an explicit format version field (SCIP `Metadata.version`, ctags `JSON_OUTPUT_VERSION`) and per-document records keyed by canonical relative path.

### Cited Findings
- Aider caches tags in `.aider.tags.cache.v{3|4}` using `diskcache.Cache` (SQLite-backed), keyed by absolute filename storing `{"mtime", "data"}`; cached tags are reused only if stored mtime equals current mtime, else the file is re-parsed. The cache version number is bumped when the parser backend changes (v4 when using the tree-sitter language pack). On SQLite errors it recreates the cache, then falls back to an in-memory dict — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- Aider only reuses the whole rendered map in `refresh="auto"` mode when the last generation took >1.0 s — i.e. per-file parse is cached, global ranking is recomputed — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- SCIP: `Document.relative_path` must be canonical, relative, `/`-separated; `metadata` (with protocol `version` and `tool_info{name, version, arguments}`) must come first; complementary indexes can be merged; documents are independent units — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)
- ctags JSON: a `JSON_OUTPUT_VERSION` pseudo-tag ("1.0") lets "client tools detect changes"; 0.0 -> 1.0 changed how `TAG_ROLE_DESCRIPTION` stored language/kind — an example of why consumers need the version field — [ctags-json-output(5)](https://docs.ctags.io/en/latest/man/ctags-json-output.5.html)
- Stack graphs were explicitly designed for incremental, per-file name resolution but are archived (Sep 2025) — [github/stack-graphs](https://github.com/github/stack-graphs)
- GraphRAG notes a migration path to "avoid re-indexing prior datasets" across major version bumps — schema-version changes are a real cost even in large projects — [GraphRAG docs](https://microsoft.github.io/graphrag/)

### Inferences
- Sentinel already has the ideal key: `(path, sha256)`. Store `parsed_sha256` + `parser_name` + `parser_version` per file in the map tables; re-parse when sha256 differs *or* parser_version changes (aider's cache-version lesson). mtime-only keying (aider) is cheaper but misses same-mtime edits and copies; sha256 is already computed.
- Per-file outputs (symbols, edges *originating* in that file) can be deleted-and-replaced in one SQLite transaction per changed file; global derived data (inbound counts, orphan list, PageRank, rollup summaries) recomputed after each batch — cheap at a few thousand files.
- Export for other programs: a versioned JSON snapshot `map.json` with `{"schema": "sentinel-map", "version": "1.0", "generated_at", "tool": {...}, "files": [...], "symbols": [...], "edges": [...]}` plus JSON-Lines for big tables (ctags style), written atomically (write temp then rename). SQLite remains the source of truth; JSON is a view. Edges should reference stable IDs (relative path or Godot uid), never row IDs.
- Diff between two map versions ("what changed in the structure since last report") falls out for free if snapshots are kept or rows carry `first_seen`/`last_seen`.

### Gaps
- Did not find a published standard JSON Schema for repo maps other than SCIP (Protobuf) and ctags JSON; Sentinel would define her own.
- Did not research SQLite-specific incremental-graph patterns beyond standard practice (no source fetched).

## 4. Formats consumable by humans (Markdown) and by an LLM with limited context

### Takeaway
Three proven patterns: (1) **signature-only skeletons under a token budget** (aider map, repomix `--compress`), (2) **a small curated index file that links out to detail** (llms.txt), and (3) **hierarchical bottom-up summaries** (GraphRAG community reports). RepoGraph's ablation shows bigger raw neighbourhoods can *hurt*: 2-hop flattened context performed worse than baseline, while summaries cut tokens 4–8x at similar quality.

### Cited Findings
- Aider fits the map to a token budget by binary-searching the number of ranked tags: start at `min(max_map_tokens // 25, num_tags)`, render, count tokens, stop when within 15% (`ok_err = 0.15`) without exceeding the budget; token counting samples ~100 lines and extrapolates for long text; budget expands 8x when no files are in focus (`map_mul_no_files=8`) — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- Repomix `--compress` (experimental) uses tree-sitter to keep function/method signatures, interfaces/types, class structures/properties and imports, and drop bodies, loop/conditional details and internal variables, replacing bodies with `⋮----` — [Repomix docs](https://repomix.com/guide/code-compress)
- llms.txt (Jeremy Howard, proposed Sep 3 2024; v2 page last modified Aug 10 2026): a Markdown file at a root or subpath; required H1 title; optional blockquote summary; optional detail paragraphs; H2 sections containing lists of `[name](url): notes`; an H2 named "Optional" lists links an agent can skip when short on context; designed to stay small enough to fit in context — [llmstxt.org](https://llmstxt.org/)
- GraphRAG: chunk into TextUnits; extract entities, relationships, and key claims; hierarchical Leiden clustering; generate community summaries bottom-up; Global Search answers holistic questions from community summaries, Local Search fans out from specific entities — [GraphRAG docs](https://microsoft.github.io/graphrag/)
- RepoGraph (Agentless, SWE-bench Lite): 1-hop flatten 2,310.7 tokens -> 29.67% resolved; 1-hop summary 717.5 -> 28.33; 2-hop flatten 10,505.3 -> 26.00 (below baseline 27.33); 2-hop summary 1,229.2 -> 28.67 — [RepoGraph](https://arxiv.org/html/2410.14684v2)

### Inferences
- **Recommended report layering for Claude** (each layer is Markdown with a machine-readable JSON twin):
  - **L0 `MAP.md` (llms.txt-shaped, ~1–2k tokens):** H1 project, blockquote one-paragraph summary, H2 per top-level area (scenes, scripts, data, assets, tests, docs) with `[path](path): one-line note, counts`, plus an "Optional" section for low-priority areas. This is what Claude reads first.
  - **L1 per-area rollups (~1–3k tokens each):** aider-style skeleton (file: class/func signatures, signals, exported vars) for code; title + first heading + status line + outbound links for docs; scene trees for `.tscn`.
  - **L2 deep passes on request:** 1-hop neighbourhood of a file/symbol (RepoGraph evidence: stop at 1 hop, summarise anything larger), full text excerpts with line numbers.
- Ranking what goes into a budget: reuse aider's PageRank-on-reference-graph idea; most-referenced scenes/scripts/docs float to the top. Pure-Python PageRank is ~20 lines (power iteration) so networkx is optional.
- Token counting without a tokenizer dependency: chars/4 heuristic plus aider-style sampling is good enough for budgeting; flag as approximate.
- GraphRAG's LLM-extracted entity graph is the expensive route (LLM calls per chunk at index time); for ~115 docs, deterministic extraction (headings, links, backticked names, frontmatter) plus Claude-written summaries cached by sha256 gives most of the benefit.

### Gaps
- Repomix page gave no token-reduction percentage or language list.
- GraphRAG page fetched did not state indexing cost; no cost figures cited (known anecdotally to be expensive, but unsourced here).
- No controlled study found comparing Markdown vs XML vs JSON map formats for LLM comprehension.

## 5. Orphan/unused detection, "who references X", dependency graphs for mixed doc+code folders

### Takeaway
Once the edge table exists, orphans = nodes with zero inbound edges (minus declared entry points), and "who references X" = a reverse-edge lookup. Static name-based analysis always has false positives in dynamic languages (vulture's own docs say so), so results must carry confidence levels and an allowlist, not be treated as truth.

### Cited Findings
- Vulture 2.16 (Mar 25 2026): finds unused functions, classes, methods, attributes, variables, imports, and unreachable code using Python's `ast`; analysis "ignores scopes and only takes object names into account"; confidence 60–100% (unused args/unreachable 100%, imports 90%, others 60%), sub-100% values are "very rough"; false positives handled by whitelist modules that "simulate the usage"; misses code called via `getattr`; requires Python >=3.9, py3-none-any wheel — [vulture on PyPI](https://pypi.org/project/vulture/)
- Aider's graph already encodes "who references X": `references[name]` lists referencing files and edges run referencer -> definer; definitions with no references get only a low-weight self-edge (an orphan signal) — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- SCIP's Relationship flags (`is_reference`, `is_implementation`, `is_type_definition`, `is_definition`) are the standard way to answer find-references / find-implementations — [scip.proto](https://raw.githubusercontent.com/sourcegraph/scip/main/scip.proto)
- Godot resources reference each other only through `ext_resource` headings (path + uid) and `ExtResource(id)` / `SubResource(id)` properties, so asset dependencies are fully declared in text — [Godot TSCN docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/engine_details/file_formats/tscn.rst)

### Inferences
- **Entry points / roots** must be declared or inferred so they are not flagged as orphans: `project.godot` main scene and autoloads, test runners, export presets, `README`/index docs. Orphan = unreachable from any root (graph reachability), which is stronger than "zero inbound edges".
- Godot dynamic loads (`load("res://" + name)`, string-built paths, `get_node` by string) and Markdown mentions without links are the main false-positive sources; mirror vulture's model: confidence levels + an allowlist file the owner/Claude can edit (outside the kernel, as a config the kernel reads).
- "Who references X" across doc+code: one `edges` table with typed edges (`links_to`, `mentions`, `uses_resource`, `references`...) lets a single query return both the scripts that use a scene and the docs that talk about it — exactly what the "docs say vs code says" pass needs. SQLite `WITH RECURSIVE` gives transitive dependents/dependencies without a graph library.
- Python stdlib `graphlib.TopologicalSorter` can detect dependency cycles (raises `CycleError`) for the structure report.

### Gaps
- Did not find a maintained, standalone Godot orphan-asset CLI to cite (Godot editor has an "Orphan Resource Explorer" in the UI; not verified/cited here).
- No source fetched for SQLite recursive CTE performance at this scale (expected trivial for thousands of rows, but unverified here).

## 6. Pure-Python / stdlib-friendly options vs heavier dependencies (costs and lock-in)

### Takeaway
A stdlib-only map is realistic for this project: Python's `ast` covers Python, regex covers TSCN/TRES/project.godot/Markdown, and regex/line-based scanning covers GDScript declarations (`class_name`, `extends`, `func`, `signal`, `const`, `@export`, `preload`). Tree-sitter is the next step up and is now easy on Windows via one MIT-licensed wheel bundle, but GDScript tag queries are not confirmed to ship. SCIP/stack-graphs/GraphRAG are the expensive end and add little for a single-laptop project.

### Cited Findings
- `tree-sitter-language-pack` 1.21.0 (Oct 4 2026): "Pre-compiled tree-sitter grammars for 372 programming languages"; ships `win_amd64` (2.2 MB) and Windows ARM64 wheels; `cp310-abi3` (one build for Python 3.10–3.14); MIT; single maintainer (Na'aman Hirschfeld); 1.0.0 was Mar 21 2026. The PyPI page does not list languages or say whether grammars are bundled or downloaded at runtime — [PyPI tree-sitter-language-pack](https://pypi.org/project/tree-sitter-language-pack/)
- Aider moved from universal-ctags to tree-sitter wheels specifically to avoid a manual native install, and later added a v4 cache when switching to the language pack — [Aider blog](https://aider.chat/2023/10/22/repomap.html); [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- tree-sitter-gdscript (PrestonKnopp): grammar "Syntactically Synced" to a specific Godot commit, warns "Some commits may have been missed"; 351 commits, 117 stars; publishes to npm and crates.io; repo has Python binding files but PyPI publication not confirmed; no `tags.scm` visible in the listing — [tree-sitter-gdscript](https://github.com/PrestonKnopp/tree-sitter-gdscript)
- Aider's tags depend on per-language `tags.scm` queries; when refs are missing it falls back to Pygments (another dependency) — [aider/repomap.py](https://raw.githubusercontent.com/Aider-AI/aider/main/aider/repomap.py)
- SCIP needs per-language indexers (no GDScript indexer exists) and Protobuf tooling; bindings are Go/Rust, with auto-generated TypeScript/Haskell — [sourcegraph/scip](https://github.com/sourcegraph/scip)
- universal-ctags JSON output needs a libjansson-enabled build (an external native binary) — [ctags-json-output(5)](https://docs.ctags.io/en/latest/man/ctags-json-output.5.html)
- vulture is pure-Python-shaped (`py3-none-any`) and `ast`-based — [PyPI vulture](https://pypi.org/project/vulture/)

### Inferences — cost/lock-in ladder (cheap -> expensive)
| Route | What it gives | Adoption cost | Lock-in / risk |
|---|---|---|---|
| **A. Stdlib only** (`os.scandir`, `hashlib`, `sqlite3`, `re`, `ast`, `json`, `graphlib`) | Full file inventory; Godot scene/resource graph; GDScript decls by regex; Python symbols via `ast`; Markdown headings/links/backticked names; orphans; who-references; DOCER-style drift | Days of code, zero installs, zero runtime cost | None; own schema. Risk: regex GDScript parsing misses edge cases (multiline, inner classes) |
| **B. + tree-sitter-language-pack** (one MIT wheel, win_amd64) | Accurate defs/refs for Python/JS/C#/etc., possibly GDScript; aider-quality maps | One pip dependency (~2–3 MB wheel), must write/obtain `tags.scm` queries for GDScript | Single-maintainer package; kernel stays stdlib if parsing runs as a plug-in (`source`/`check` slot) that degrades to Route A when the wheel is absent |
| **C. + universal-ctags binary** | Broad language tags, JSON Lines | External exe to install/update on Windows | Low; but aider abandoned it for install friction |
| **D. SCIP indexers** | Compiler-precise cross-references | Per-language toolchains, Protobuf; no GDScript indexer | Medium; overkill for one laptop |
| **E. LLM extraction (GraphRAG-style) / LLM drift audits** | Conceptual drift, entity graphs from prose | Paid tokens on every index/sweep (blog estimate 200–400k tokens per full sweep of a 100k-line repo) | Model/vendor dependence; keep it outside the kernel: Sentinel emits deterministic reports, Claude does the judging on demand |
| *Avoid:* stack-graphs | — | — | Archived Sep 2025 |

- Recommended path: build Route A as `source`/`check` plug-ins writing to new SQLite tables (`symbols`, `edges`, `claims`, `map_meta(schema_version)`); design the `symbols`/`edges` columns to mirror SCIP occurrence/relationship fields so Route B can be swapped in per language later without changing consumers. Keep the kernel's no-network and stdlib rules intact by putting any optional wheel behind a plug-in that is skipped if import fails.

### Gaps
- Could not confirm from the PyPI page whether `tree-sitter-language-pack` includes `gdscript` / `godot_resource` grammars, or whether it downloads grammars at runtime (matters for a no-network kernel) — needs checking in its repo before adoption.
- No benchmark found for regex-based GDScript extraction accuracy vs tree-sitter.
- Did not verify current status of the `py-tree-sitter` core package's Windows wheels separately (search results indicate it is on PyPI, page not fetched).
