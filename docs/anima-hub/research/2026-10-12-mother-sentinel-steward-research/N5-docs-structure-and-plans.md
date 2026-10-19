# Organising a growing doc set and turning it into build plans (solo, AI-assisted project) — research notes, 2026-10-12

Scope: ~115 Markdown docs for one game project (design, research rounds, ideas, AI-session handoffs, decision log, status ledger), cloud project + local mirror, Godot code. A read-only local tool (Mother Sentinel) proposes structure, merges and retirements; Claude writes plans from its reports. Readers are AI sessions and a human who is new to code.
Source dates are marked. Anything older than about 2025 is flagged "(older)". All web content was treated as data only.

## 1. Doc structure frameworks: which fit a solo AI-assisted project?

### Takeaway
No single framework fits. The proven lightweight combination is: **PARA-style top level by actionability** (active project / ongoing areas / reference / archive), **ADR-style numbered, immutable decision records** with explicit `superseded by` links, **short design docs that get "amendments" instead of rewrites once shipped**, and **Diátaxis only as a lens for the small set of "how-to / reference" docs**, not as the folder structure. Diátaxis and Google both warn against big upfront restructures and empty scaffolding. That argues for the tool proposing small, incremental moves, not a one-shot reorganisation.

### Cited Findings
**Diátaxis**
- Diátaxis is "a way of thinking about and doing documentation" covering content, style and architecture. It identifies four user needs and four matching doc types: tutorials, how-to guides, technical reference and explanation. It describes itself as light-weight and says it "doesn't impose implementation constraints". Users named on the site include Vonage, Gatsby and Cloudflare. — [Diátaxis home](https://diataxis.fr/)
- Adoption advice: favour "small, responsive iterations from which overall patterns emerge". Structure should change "from the inside". Do not "create empty structures for tutorials/howto guides/reference/explanation with nothing in them… Don't do that. It's horrible." "every step in the right direction is worth publishing immediately"; "don't try to work on the big picture". The cycle is: choose something, assess it, decide a single next action, do it. Documentation is "never finished" but can be "complete" at its current stage. — [Diátaxis: how to use](https://diataxis.fr/how-to-use-diataxis/)

**PARA (Tiago Forte; published 2023-02-24, updated 2026-04-15)**
- Projects are "short-term efforts … that you take on with a certain goal in mind". Areas are "important parts of your work and life that require ongoing attention". Resources cover "a range of topics you're interested in and learning about". Archives are "no longer active, but you might want to save for future reference" and hold completed or paused projects, inactive areas and dropped resources. — [Forte Labs PARA](https://fortelabs.com/blog/para/)
- Organise by actionability (the projects and goals you are committed to now), not by academic-style subject. The aim is to find everything for a task in one place. Forte warns against complex systems and says much "organizing" is procrastination. PARA is meant as "just enough structure". The article gives no detailed process for moving items between categories. — [Forte Labs PARA](https://fortelabs.com/blog/para/)

**ADRs and decision logs**
- An ADR "captures a single AD [architectural decision] and its rationale". A project's collection of ADRs is its "decision log". ADR use can extend to design and other decisions. Nygard's 2011 post "popularized the concept". The site is active, with a JavaLand talk listed for 2026-03-10 and an Azure Well-Architected feature dated 2024-11-10. — [adr.github.io](https://adr.github.io/)
- MADR template, latest 4.0.0 released 2024-09-17 (older but current):
  - Sections: Context and Problem Statement; Decision Drivers (optional); Considered Options; Decision Outcome (with optional Consequences and Confirmation); Pros and Cons of the Options (optional); More Information (optional).
  - Optional front matter: `status`, `date`, `decision-makers`, `consulted`, `informed`.
  - Status values: proposed, rejected, accepted, deprecated, "superseded by ADR-0123". `date` is the "YYYY-MM-DD when the decision was last updated".
  - Files are named `NNNN-title-with-dashes.md` and stored in `docs/decisions/`. "Bare" and "minimal" templates also exist. — [MADR](https://adr.github.io/madr/)

**Design docs and living vs snapshot (Google; Malte Ubl, 2020-07-06, older but still widely cited)**
- Sections: Context and scope ("This isn't a requirements doc. Keep it succinct!"); Goals and non-goals; The actual design (the place to record trade-offs); Alternatives considered ("one of the most important" sections); Cross-cutting concerns. — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)
- Length: 10–20 pages is the sweet spot for larger projects. A 1–3 page "mini design doc" suits incremental work. Skip the doc when the problem isn't ambiguous, and skip docs that read as "implementation manuals" with no trade-offs. — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)
- Lifecycle: creation → review → implementation (shortcomings fed back into the doc) → maintenance.
  - "If the designed system hasn't shipped yet, then definitely update the doc."
  - "we humans are bad at updating documents", so changes often become new docs, "more akin to the US constitution with a bunch of amendments". Link the amendments from the original.
  - Docs "tend to get out of sync with reality over time". — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)

### Inferences
- **Recommended hybrid for this project (a synthesis, not a single cited framework):**
  - **Top level by actionability (PARA):** `active/` (current build target and its plan), `areas/` (ongoing systems: combat, world, characters, pipeline), `reference/` (research rounds, tool notes), `archive/`. The existing `archive/research/` folder already follows this pattern.
  - **Decisions:** one numbered file per decision (MADR-minimal) plus a generated index. This becomes the "decision log". Decisions are never edited after acceptance. A new one says `supersedes: ADR-00xx`.
  - **Design docs:** keep "living" (edited in place) until the feature is built. After that, freeze them and add dated amendments, per Google's guidance.
  - **Handoffs:** treat as snapshots (immutable, dated) and archive them automatically once a newer handoff on the same topic exists.
  - **Status ledger:** one living single-source-of-truth doc that links to everything else. Other docs should not restate status.
- Diátaxis fits the few "how do I do X in Godot/Blender" and reference docs aimed at the new-to-code human. It is a poor fit for research or decision content and should not drive the folder layout. Its strongest lesson for Mother Sentinel is its anti-big-bang rule: reports should propose a few small moves per run.
- The heavyweight parts of these frameworks are overkill for one person: Google-style review stages, decision-makers/consulted/informed fields, and 10–20 page docs.

### Gaps
- I did not fetch the Diátaxis "compass" page. Its two axes (commonly described as action/cognition and acquisition/application) are not verified here.
- No authoritative source was found for a "status ledger + single source of truth" pattern as a named method. The recommendation above is an inference from ADR, Google and PARA practice.
- PARA gives no explicit archiving rules (time-based or trigger-based). Archive triggers here must be designed, not cited.

## 2. Automatable doc-health signals and tools that report them

### Takeaway
Most doc-health signals can be computed cheaply and offline: front-matter validity, broken links, incoming-link counts (orphans), near-duplicates (MinHash), age vs. last update, and superseded chains. Mature free tools cover pieces of this: remark-lint-frontmatter-schema, lychee, Vale, markdownlint and Obsidian Dataview. Backstage/Roadie-style "scorecards" (facts → checks → scorecard) are a good **pattern** to copy, but the products themselves are overkill for one person. Topic clustering and "superseded by a newer doc on the same topic" detection need similarity measures. MinHash suits near-copies; embeddings or TF-IDF would be needed for same-topic-but-reworded docs.

### Cited Findings
**Scorecard pattern**
- Roadie Tech Insights: Data Sources supply **Facts**. **Checks** evaluate a fact "against a logical operation" (pass/fail). **Scorecards** show checks across the catalog for "higher-level objectives". "Roadie Tech Insights is a paid add-on" (page published 2024-04-29). The page gives no documentation-specific check examples. — [Roadie: creating a scorecard](https://roadie.io/docs/getting-started/creating-a-scorecard/)
- Backstage Tech Insights is still an active topic in 2026: a PlatformCon 2026 session is titled "Backstage Tech Insights explained: making engineering standards visible". — [PlatformCon 2026 session](https://2026.platformcon.com/sessions/backstage-tech-insights-explained-making-engineering-standards-visible)

**Near-duplicate detection (MinHash)**
- datasketch MinHash LSH finds candidates whose Jaccard similarity to a query is likely above a threshold, without comparing against every item. Example: `MinHashLSH(threshold=0.5, num_perm=128)`. Threshold and num_perm "cannot be changed afterwards". Results are unranked candidates that should be verified, e.g. with `MinHash.jaccard`. — [datasketch LSH docs](https://ekzhu.com/datasketch/lsh.html)
- Accuracy: on a near-duplicate corpus, precision and recall were 0.92–1.0 at ~0.03 ms per query (>100x faster than a linear scan). On a corpus with many pairs near the threshold, precision was 0.69–0.77 and recall 0.69–0.84. "sets slightly below it are still returned sometimes, and sets slightly above it are occasionally missed." — [datasketch LSH docs](https://ekzhu.com/datasketch/lsh.html)

**Link graph, orphans, metadata queries**
- Obsidian Dataview is a "live index and query engine". It indexes YAML front matter and inline `[key:: value]` fields and supports LIST/TABLE/TASK queries with FROM/WHERE. It exposes `file.inlinks` (incoming links). "Only indexed data is available in a Dataview query!" It does not modify notes, except when checking a task. — [Dataview docs](https://blacksmithgu.github.io/obsidian-dataview/)

**Links**
- lychee is a "Fast, async, stream-based" Rust link checker for Markdown and HTML (other formats in best-effort plain-text mode). It runs as a CLI, a library or a GitHub Action. It has JSON output, a config file and a `--cache` option (`.lycheecache`). Exit code 2 means "Link check failures". Anchor/fragment checks need configuration. — [lychee GitHub](https://github.com/lycheeverse/lychee)

**Prose and style rules**
- Vale is a prose linter that brings "code-like linting to prose". Rules are written in YAML and grouped into styles; the example is a substitution rule. It has published Microsoft/Google/Red Hat styles. It is markup-aware (12 formats including Markdown), skipping code blocks and link URLs. It is a single Go binary that "Runs offline" and is MIT licensed. Snap v3.24.0 and WinGet v3.23.0 are listed, with sources updated 2026-10-09. — [vale.sh](https://vale.sh/)

**Front-matter schema linting**
- remark-lint-frontmatter-schema validates Markdown YAML front matter against a JSON Schema. It reports positions an IDE can underline and can suggest auto-fixes. Schemas are linked per file with a `'$schema'` key or by glob in `.remarkrc.mjs` ("Locally defined '$schema' takes precedence"). It runs with remark-cli or the VS Code remark extension. Enum violations produce messages like "Allowed values: …". (Version 3.15.4 on jsDelivr.) — [remark-lint-frontmatter-schema README](https://cdn.jsdelivr.net/npm/remark-lint-frontmatter-schema@3.15.4/README.md)

**Staleness**
- Docs "tend to get out of sync with reality over time". — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)

### Inferences
- **Signals Mother Sentinel can compute read-only, with cost tiers:**
  - **Free / instant:**
    - Front-matter present and valid, checked against a JSON schema (same idea as remark-lint-frontmatter-schema).
    - Broken internal links and links to retired docs.
    - Orphans: zero incoming links from the index, ledger or any doc, the same idea as `file.inlinks` = 0.
    - Staleness: `updated:` older than N days while `status: active`, or a doc older than the code files it describes.
    - Superseded chains: `status: superseded` with no `superseded_by`, or a doc that something else supersedes but is still `active`.
    - Dated-filename clusters: same slug, different dates (e.g. `game-design-notes-1..6`).
  - **Cheap, local:** near-duplicate detection with MinHash on word shingles to catch copy-paste or merged-then-not-retired docs, and TF-IDF/keyword overlap of headings to group docs by topic.
  - **Costlier:** embeddings for "same topic, different wording", and LLM judgment on whether doc B actually replaces doc A. Use these only on the candidate pairs the cheap signals flag.
- **Scorecard pattern to copy, without Backstage:**
  - Facts: per-doc metrics.
  - Checks: pass/fail rules (e.g. "has status", "updated within 30 days if active", "≥1 inlink").
  - Scorecard: per folder or topic, with a % passing.
  - This gives Claude a compact, machine-readable report to plan from.
- Vale is most useful for house-wording rules such as "no jargon without a plain-English gloss". markdownlint and lychee cover structure and links. All are free and offline, but each is an install. Given the read-only, no-install constraints, Mother Sentinel can re-implement the handful of checks it needs in Python rather than adopt all of these tools.
- MinHash results near the threshold are unreliable (precision ~0.7). The tool should report "merge candidates" with a similarity score and never auto-merge.

### Gaps
- I did not fetch the markdownlint docs or the open-source Backstage Tech Insights / TechDocs plugin docs. The rule lists and whether open-source Backstage ships doc-specific checks are unverified here.
- I found no published benchmark of TF-IDF vs embeddings vs MinHash for clustering design and research notes at ~100–500 docs. The choice above is reasoned, not measured.
- I found no standard published "doc health score" formula. Any thresholds (30 days, etc.) are proposals.

## 3. Front-matter conventions that make machine checks reliable

### Takeaway
Use a small, fixed YAML front-matter schema validated by a JSON Schema: `status` as an enum, `supersedes`/`superseded_by`, `topic`, `updated` as an ISO date, plus `type`. Machine checks are only as good as the metadata. Dataview's rule "Only indexed data is available" applies directly. MADR's status vocabulary and date semantics are a proven, citable base.

### Cited Findings
- MADR front matter: `status`, `date`, `decision-makers`, `consulted`, `informed`. Status enum: proposed, rejected, accepted, deprecated, "superseded by ADR-0123". `date` = "YYYY-MM-DD when the decision was last updated". Files are named `NNNN-title-with-dashes.md`. — [MADR](https://adr.github.io/madr/)
- JSON-Schema validation of front matter (enums, required keys) with editor underlines and CLI runs. Schemas are attached per file or by glob. — [remark-lint-frontmatter-schema README](https://cdn.jsdelivr.net/npm/remark-lint-frontmatter-schema@3.15.4/README.md)
- Dataview indexes YAML front matter and inline fields. Only indexed data is queryable. — [Dataview docs](https://blacksmithgu.github.io/obsidian-dataview/)
- Google design-doc practice: amendments should be linked from the original doc. That calls for a forward-link field. — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)

### Inferences
- **Proposed minimal schema** (a synthesis of MADR, Google amendments and PARA):
  ```yaml
  type: design | research | idea | handoff | decision | plan | ledger | howto | reference
  status: draft | active | done | superseded | archived   # decisions: proposed | accepted | rejected | deprecated | superseded
  topic: [combat, world-build]          # controlled list kept in one topics file
  updated: 2026-10-12                   # ISO date, set by whoever last changed substance
  created: 2026-10-11
  supersedes: [path/to/older.md]        # optional
  superseded_by: path/to/newer.md       # required when status = superseded
  sources: [path/or/url]                # evidence this doc relies on (traceability)
  ```
- A **controlled topic list** stored in one file matters more than free tags. Clustering and "newer doc on the same topic" checks become exact matches instead of fuzzy guesses.
- Keep `superseded_by` on the old doc and `supersedes` on the new one. The tool can then check that both sides agree, which is a cheap integrity check.
- Rely on the `updated:` field, not file system modified times. Cloud sync and local mirroring can reset file times.
- Owner fields (`decision-makers`, etc.) are overkill for a one-person project. An `author: human | claude-session-<id>` field would be more useful here, so you can see which docs came from AI handoffs.

### Gaps
- I found no study measuring how much front-matter discipline improves automated doc-maintenance accuracy. The value is argued, not measured.
- Whether the claude.ai Project store keeps YAML front matter intact on round-trips was not tested in this research.

## 4. Build-plan artefacts an AI can fill reliably, tied to evidence

### Takeaway
Use a **three-layer chain**: spec (what/why) → plan (how) → tasks (ordered, phased, small). This is GitHub Spec Kit's proven structure for AI coding agents. Bound it with **vertical slices** as milestones (one playable end-to-end piece, with a polished "beautiful corner"), a written **Definition of Done**, and per-task back-links to source docs and code. That makes every plan item traceable and checkable. Spec Kit itself is an install (Python 3.11+, uv); its templates and ordering ideas can be borrowed without installing it.

### Cited Findings
**GitHub Spec Kit**
- Blog post (2025-09-15, older):
  - A constitution at `.specify/memory/constitution.md` "establishes a set of non-negotiable principles for your project".
  - /specify covers "the 'what' and the 'why'" and excludes technical decisions. /plan covers "the 'how'" and generates "research, data contracts, and a quickstart". /tasks breaks work into "manageable, phased chunks".
  - "Each slash command has to be used sequentially."
  - Templates: `spec-template.md`, `plan-template.md`, `tasks-template.md`.
  - Helper scripts ensure "all subsequent prompts have proper references to previously-created artifacts". — [Microsoft Dev Blog: Spec Kit](https://developer.microsoft.com/blog/spec-driven-development-spec-kit/)
- Current repo (2026):
  - Described as an "open source toolkit that gives AI coding agents structured processes".
  - Commands are now `/speckit-constitution`, `/speckit-specify`, `/speckit-plan`, `/speckit-tasks`, `/speckit-implement` and `/speckit-converge`. Repeat "implement → converge" until convergence reports "Converged".
  - Clarification, checklists and "consistency analysis" are optional quality gates. Bug-fix and idea-assessment flows were added.
  - Requires Python 3.11+, uv and a supported agent. The page's examples use Copilot and other integrations swap in by key. — [github/spec-kit](https://github.com/github/spec-kit)
  - The command set has changed since the 2025 blog. Treat older tutorials as outdated.

**Definition of Done**
- Scrum Guide 2020 (older, still current edition): DoD is "a formal description of the state of the Increment when it meets the quality measures required for the product". "The moment a Product Backlog item meets the Definition of Done, an Increment is born". Work not meeting it "cannot be released or even presented" and "returns to the Product Backlog". — [Scrum Guide 2020](https://scrumguides.org/scrum-guide.html)

**Vertical slice (games)**
- Course page (2021, older):
  - The first milestone is "a demo or vertical slice", "in-engine and playtestable", ideally start to finish with placeholder assets.
  - It includes a "beautiful corner" (quoting Lemarchand, *A Playful Production Process*: "a part of a level, enough to fill a single screen"; "Everything that we see of the beautiful corner inside the camera frustum should look great").
  - It sets up the idea-to-engine pipeline and records how long assets take.
  - A design "macro" caps scope: "Nothing should be added to it during the production, to avoid 'scope creep'".
  - Later milestones: Alpha, Beta, Gold. — [Experimental Game Studio: vertical slice milestone](https://mycours.es/gamedesign2021/milestone-demo-vertical-slice/)

**Design-doc sections that make plans honest**
- Goals and non-goals, and alternatives considered, are central to Google design docs. — [Design Docs at Google](https://www.industrialempathy.com/posts/design-docs-at-google/)

### Inferences
- **Plan template Claude can fill from Mother Sentinel reports.** Each field is either a fact with a source link or explicitly marked "unknown".
  1. **Goal / non-goals.** Non-goals stop AI sessions from scope-creeping.
  2. **Milestone = vertical slice.** Name the one playable thing and its "beautiful corner".
  3. **Work breakdown.** Tasks small enough for one session, each with: `id`, `depends_on`, `parallel_ok` (Spec Kit-style phases), `files/scenes touched`, `source_docs` (paths), `definition_of_done` (observable in-game check).
  4. **Risk register.** Risk, likelihood, impact, cheapest test that retires it, linked doc.
  5. **Open decisions.** Each links to a proposed ADR. A plan cannot depend on a `proposed` decision without saying so.
  6. **Traceability check.** Every task cites ≥1 doc or code path. Every `accepted` decision referenced by the plan exists and is not superseded.
- The `sources:` front-matter field (Section 3) plus task `source_docs` give Mother Sentinel a mechanical cross-check. It can flag plan items that point to retired or superseded docs, which is a common silent failure when plans outlive their research.
- The Spec Kit "constitution" maps well to a short, stable "project rules" doc: engine version, art pipeline, things never to change. Every plan session reads it first.
- Installing Spec Kit itself conflicts with the read-only, no-install posture and targets per-feature code branches. Borrowing its three-file structure and sequencing rules is the lightweight route.

### Gaps
- I did not verify the current Spec Kit template contents (exact sections of spec, plan and tasks), the `[P]` parallel marker convention, or whether Claude Code is an officially listed integration. The repo page fetched did not show them.
- I found no source specific to solo game devs on risk-register formats. The proposed fields are general project practice, not cited.
- I found no evidence on how reliably LLMs fill such templates without inventing facts. Recommend testing on 2–3 real plans before trusting the template.

## 5. GraphRAG / hierarchical summaries: worth it at ~100–500 docs?

### Takeaway
Probably not as a first step. At this size, a hand-checkable **hierarchical summary** (per-doc summary → per-topic summary → project overview), driven by the controlled `topic:` field, gives most of the "global view" benefit at a tiny fraction of the cost. Full Microsoft GraphRAG has heavy LLM indexing and very large global-query prompts. Microsoft's own cheaper variant (LazyGraphRAG) was, per its blog, shipped into Azure services rather than confirmed for the open-source library. Research shows graph methods help on multi-hop and summarisation questions, but plain retrieval matches or beats them on simple fact lookup.

### Cited Findings
- **GraphRAG pipeline:** split the corpus into TextUnits; extract entities, relationships and claims; cluster with the Leiden technique; generate community summaries bottom-up.
- **GraphRAG queries:** Global Search (holistic questions using community summaries), Local Search (entity-focused), DRIFT (local plus community information) and Basic (top-k vector).
- **GraphRAG practicalities:** the docs recommend tuning prompts before relying on defaults, and warn that re-init "will overwrite your configuration and prompts". The docs page gives no explicit cost warning. — [GraphRAG docs](https://microsoft.github.io/graphrag/)
- **LazyGraphRAG** (Microsoft Research blog, 2024-11-25, editor's note 2025-06-06):
  - "LazyGraphRAG data indexing costs are identical to vector RAG and 0.1% of the costs of full GraphRAG."
  - Global-query quality is comparable at "more than 700 times lower query cost".
  - It uses "NLP noun phrase extraction to extract concepts and their co-occurrences" with no LLM summarisation at index time.
  - Integrated into Microsoft Discovery and Azure Local "as part of a public preview". The blog does not confirm release in the open-source graphrag library. — [Microsoft Research: LazyGraphRAG](https://www.microsoft.com/en-us/research/blog/lazygraphrag-setting-a-new-standard-for-quality-and-cost/)
- **"When to use Graphs in RAG"** (Xiang et al., ICLR 2026; arXiv v3 2026-02-22):
  - GraphRAG helps on complex reasoning, contextual summarisation and creative generation.
  - On simple fact retrieval, basic RAG matches or beats it (basic RAG + rerank: 83.2% evidence recall); graph processing can add noise.
  - Basic RAG's complex-reasoning accuracy fell from 58.64% (~56k-token corpus) to 43.20% (~1.13M tokens), while HippoRAG2 stayed stable.
  - Costs: MS-GraphRAG global ≈331k prompt tokens per query vs ≈880–950 for vanilla RAG; indexing ≈90k–655k tokens across methods.
  - Advice: build quality graphs, not large ones, and control context growth. — [arXiv 2506.05690](https://arxiv.org/abs/2506.05690)
- **RAPTOR** (Sarthi et al., 2024-01-31, older): recursively embeds, clusters and summarises chunks into a tree with "differing levels of summarization from the bottom up". It outperforms traditional retrieval on several tasks and reports +20% absolute accuracy on QuALITY with GPT-4. — [arXiv 2401.18059](https://arxiv.org/abs/2401.18059)

### Inferences
- **Corpus size (rough, unchecked):** assuming ~2–6k words per doc, ~115 docs is roughly 0.3–1M tokens, and 500 docs is roughly 1.5–4M. That is the range where the paper saw basic RAG degrade on complex questions. So some hierarchy is justified as the corpus grows.
- **But** the main need here is "what's the structure, what's duplicated, what's superseded, what should the plan be". That is better served by deterministic signals (front matter, links, MinHash) plus a **RAPTOR-like summary tree keyed on the controlled topic list**: per-doc summary → per-topic summary → project overview. Each level is cached and rebuilt only when a child doc's `updated:` changes. This is cheap, cached, batchable and human-checkable.
- **Full MS GraphRAG is overkill** for one person at 100–500 docs. Its LLM entity-extraction indexing and ~331k-token global queries are the expensive route; its auto-built entity graph is hard for a non-coder to audit; and re-indexing as docs change adds ongoing cost.
- **Cheapest graph-flavoured option:** a doc-to-doc link graph (explicit links and `supersedes` edges) plus a topic co-occurrence graph from headings and noun phrases (LazyGraphRAG's idea, done locally with no LLM at index time). This gives a "map" view for free. Use LLM summarisation only at report time, on the clusters that changed.

### Gaps
- I could not confirm whether the open-source graphrag library currently ships a LazyGraphRAG or "fast"/NLP-only indexing mode, or its current version number. The docs page fetched states neither.
- I found no study specifically on corpora of 100–500 internal design or project docs. The cited evaluations use novels, medical text and benchmarks, so applying their numbers here is extrapolation.
- I found no measured comparison of RAPTOR vs GraphRAG cost at this corpus size.
