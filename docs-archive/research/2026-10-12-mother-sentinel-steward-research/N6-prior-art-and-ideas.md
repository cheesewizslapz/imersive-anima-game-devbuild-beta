# Prior art for Mother Sentinel: project stewards, codebase watchdogs and AI memory layers (as of Oct 12, 2026)

Scope note: research was done Oct 12, 2026 using about 28 searches and fetches. Dates are given for every source. Anything from before 2026 is marked **[older]**. Vendor blogs are first-party claims and were not independently verified. Affiliate or sponsored sources are flagged. Some named tools could not be covered in this pass: Sourcegraph Cody/Amp, Windsurf, Continue.dev, Sweep, Mintlify, Dependabot, Obsidian plugins and Rewind/Limitless. They are listed under Gaps.

## Q1. Developer "second brain" and watchdog tools in 2026: what each maps, how it stays fresh, how it shows findings, what it costs

### Takeaway
Most tools fall into five groups:
- **Codebase indexers** (Cursor, Greptile) build hashed or embedded indexes and sync only what changed.
- **Auto-wiki generators** (Google Code Wiki, Devin DeepWiki, deepwiki-open) rebuild prose docs and diagrams from code.
- **Docs-to-code couplers** (Swimm) check docs against code on every pull request.
- **Scorecard platforms** (Backstage Tech Insights) split the work into facts, then checks, then scorecards.
- **Local memory layers** (Screenpipe, Basic Memory, codebase-memory-mcp) store data locally and serve it to any AI through MCP.

Almost all of the polished products are cloud services priced per user. The local options are open source or cheap, but rougher.

### Cited Findings

**Cursor codebase indexing (paid IDE; post dated Jan 27, 2026)**
- Cursor builds a Merkle tree of hashes for every file and folder. A small edit changes only the hashes on the path from that file up to the root. The client compares its tree with the server's and syncs only the entries whose hashes differ. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)
- Sync uploads hashes, not raw content. For a 50,000-file workspace, the filenames plus SHA-256 hashes come to about 3.2 MB. "The sync process never modifies files on the client side." — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)
- Files are split into syntactic chunks and embedded in the background. Embeddings are cached by chunk content, so unchanged chunks are never embedded again. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)
- A "simhash" of the Merkle tree lets teammates reuse an existing index for their copy of the same code. Clones within one organization average 92% similarity. Time to first query dropped from 7.87 s to 525 ms at the median, and from 4.03 h to 21 s at the 99th percentile. Semantic search stays off until at least 80% of the basic indexing is done. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)

**Google Code Wiki (public preview announced Nov 13, 2025 [older]; no pricing announced)**
- Code Wiki keeps a structured wiki for each repo and regenerates it after every code change. Wiki sections and chat answers link to the relevant files and definitions. It generates architecture, class and sequence diagrams from the current code, and a Gemini chat uses the wiki as context. — [Google Developers Blog](https://developers.googleblog.com/introducing-code-wiki-accelerating-your-code-understanding/)
- The preview covers public repos only. A Gemini CLI extension that would run "locally and securely" on private repos was "coming soon", with a waitlist. — [Google Developers Blog](https://developers.googleblog.com/introducing-code-wiki-accelerating-your-code-understanding/)
- Code Wiki is reportedly a rebuild of Mutable.ai's Auto Wiki, which Google acquired. — [The Register, Nov 17, 2025](https://www.theregister.com/2025/11/17/google_previews_code_wiki/)

**Devin DeepWiki (Cognition; cloud)**
- DeepWiki auto-generates wikis with architecture diagrams, documentation and links to source code. "Ask Devin" answers questions using the wiki plus code search. — [Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)
- The owner can steer it with a `.devin/wiki.json` file in the repo:
  - `repo_notes` holds context and priorities, up to 10,000 characters per note.
  - `pages` lists the exact pages to create ("no more, no less"). Each page has a title, a purpose, and optional parent and page notes.
  - Limits are 30 pages (80 for enterprise) and 100 notes.
  — [Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)
- Cost: free for public repos. For private repos, "low" effort is free, "medium" costs about 5–10 ACUs per wiki, and "high" about 20–40 ACUs. A DeepWiki MCP server offers "basic documentation and Q&A". — [Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)

**deepwiki-open (open source, MIT licence, self-hosted)**
- Generates a wiki, diagrams and a "codemap" for guided code tours from GitHub, GitLab or Bitbucket repos. It ships a `Dockerfile-ollama-local` and Ollama instructions, so a local model looks supported. Whether embeddings also run locally was not confirmed. — [GitHub README](https://github.com/AsyncFuncAI/deepwiki-open)

**Swimm (docs coupled to code; cloud SaaS; date of blog not captured)**
- A patented "Auto-sync" algorithm tracks code changes. The "Swimm Verify" check runs on every pull request and can be limited to files changed in that pull request, so old problems on the main branch don't fail it. — [Swimm blog](https://swimm.io/blog/how-swimms-github-app-works)
- Doc updates come in two kinds:
  - Auto-sync changes can be approved with one button or applied automatically, in a dedicated commit.
  - Everything else needs a person: suggested docs to review for changed code, and suggested new docs for big pull requests.
  — [Swimm blog](https://swimm.io/blog/how-swimms-github-app-works)
- Comments can be switched off "during busy periods". Newly merged docs are announced through Slack or email. — [Swimm blog](https://swimm.io/blog/how-swimms-github-app-works)

**CodeRabbit and Greptile (AI pull-request reviewers; cloud; source is affiliate content dated Feb 20, 2026)**
- CodeRabbit builds no upfront index. For each pull request it reads the changed files plus callers, callees, types, config and tests, and learns from developers' replies and dismissals. Greptile embeds the whole repo and updates the index on every push. — [aicodereview.cc](https://aicodereview.cc/blog/coderabbit-vs-greptile)
- Pricing: CodeRabbit is free on public repos and $24 per user per month for Pro. Greptile is $30 per user per month with no free tier. The same article claims false-positive rates of ~15% for CodeRabbit and ~22% for Greptile, but it doesn't name the benchmark and it earns affiliate commissions, so treat those numbers as unverified. — [aicodereview.cc](https://aicodereview.cc/blog/coderabbit-vs-greptile)

**Backstage Tech Insights / scorecards (Roadie, the hosted Backstage; paid add-on)**
- The model has three layers:
  - Data Sources bring in **Facts**.
  - **Checks** test those facts against quality criteria.
  - **Scorecards** group checks and track results for each item in the catalog.
  — [Roadie docs](https://roadie.io/docs/tech-insights/introduction/)
- Roadie Tech Insights is a paid add-on with pricing through sales. Only admins can edit it. — [Roadie docs](https://roadie.io/docs/tech-insights/introduction/)

**Renovate Dependency Dashboard (open-source dependency steward)**
- When enabled, Renovate creates a single issue that acts as a dashboard of all update states. It lists deprecated packages and flags possibly abandoned ones. Pending updates are shown, and closed or ignored ones go in their own section. Ticking a checkbox on the dashboard triggers an action, such as recreating a closed update. — [Renovate docs](https://docs.renovatebot.com/key-concepts/dashboard/)
- Approval mode (`dependencyDashboardApproval`) can hold all updates, only major updates, or specific packages until the owner ticks them. Security fixes still go out at once. The docs warn that requiring approval for everything means checking the dashboard regularly. — [Renovate docs](https://docs.renovatebot.com/key-concepts/dashboard/)

**Aider repo map (open-source coding assistant, run locally)**
- Aider builds a compact map of the repo: files, their key classes and functions, signatures, and the lines that define them. It ranks files with a graph algorithm, where each file is a node and dependencies are edges. Only the most relevant parts that fit a token budget are sent; `--map-tokens` defaults to 1k. — [Aider docs](https://aider.chat/docs/repomap.html)

**codebase-memory-mcp (local MCP code-graph server)**
- Builds a knowledge graph with tree-sitter plus language-server analysis, locally, "requiring no external services". Its `detect_changes` tool turns a git diff into line ranges and finds the functions, classes and routes those lines touch. Each affected symbol gets a low, medium or high risk tier, based on file type, how central it is in the call graph, and the kind of change (deletions and renames rank above additions). — [instagit write-up](https://instagit.com/DeusData/codebase-memory-mcp/git-diff-impact-mapping-detect-changes-blast-radius-mcp/) (third-party write-up; licence and storage engine not stated)

**Screenpipe (local screen and audio memory; post dated Mar 25, 2026)**
- Takes screenshots every 1–2 seconds and reads on-screen text through accessibility APIs, with OCR as a fallback. Audio is transcribed locally. Everything is stored in a local SQLite database and served to Claude and ChatGPT through an MCP server, plus a REST API. — [Screenpipe blog](https://screenpipe.com/blog/ai-that-watches-your-screen-2026)
- Cost: free tier; paid plans from $25 per month; "source-available" under a commercial licence. — [Screenpipe blog](https://screenpipe.com/blog/ai-that-watches-your-screen-2026)

**Basic Memory (local Markdown memory shared across AI tools)**
- Notes are plain Markdown files with a search index. Any MCP client can read and write them: Claude Desktop, Claude Code, ChatGPT, Gemini, Cursor, VS Code, Codex. Tools include `write_note`, `search_notes` and `build_context`. — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory)
- Notes are structured as:
  - **Entities**: one per note.
  - **Observations**: categorised facts such as `[decision]`, `[requirement]` and `[risk]`.
  - **Relations**: typed `[[Wiki Links]]` such as `implements` and `depends_on`.
  - **Addresses**: `memory://` URLs.
  — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory)
- The local version is open source, needs no account and works offline. A paid cloud tier adds team workspaces; pricing wasn't stated. — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory)

**Claude Code: agentic search instead of a vector index**
- Boris Cherny of Claude Code said early versions used RAG with a local vector database, and "we found pretty quickly that agentic search generally works better". — quoted in [SmartScope](https://smartscope.blog/en/ai-development/practices/rag-debate-agentic-search-code-exploration/), citing [X post](https://x.com/bcherny/status/2017824286489383315). The post's date was not shown.
- The trade-off is token burn. Users opened Claude Code issues #4556 and #20836 asking for indexing because of heavy token use on large codebases; one called it "exponential token consumption". — [SmartScope](https://smartscope.blog/en/ai-development/practices/rag-debate-agentic-search-code-exploration/)

**Game-dev stewards (Godot)**
- "Godot Project Doctor" is a Godot 4 editor plugin, $3.99 on itch.io, and AI-assisted per its author. It checks for broken resource paths, missing resources and scripts, invalid or unresolved `uid://` references, empty scripts and a missing main scene. v0.3.0 (Sept 12, 2026) added duplicate UIDs and "possibly unused resources". It reports files scanned, references checked, errors and warnings, and the report can be copied in one click. — [Godot Forum](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)
- The author said Godot's editor already catches some of these problems. The plugin's value is one project-wide report plus the `uid://` and empty-script checks. — [Godot Forum](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)

### Inferences
- Nothing found combines all of Mother Sentinel's parts: local, read-only, multi-project, plug-in checks, a findings log, a live view, and a feed to Claude. Each tool does one or two. Her niche is the **local, all-projects steward that hands Claude a pre-checked brief**. A cloud reviewer or a cloud wiki doesn't fill that niche.
- The Tech Insights split (collectors make facts, checks judge facts, scorecards roll up) fits her kernel and plug-in slots almost one to one. Using it would let new checks reuse facts that are already collected.

### Gaps
- Not researched in this pass: Sourcegraph Cody/Amp context engine, Windsurf indexing, Continue.dev local index, Sweep, Mintlify, Dependabot, Obsidian plugins (e.g. Smart Connections), Rewind/Limitless. No current figures on how they map, refresh or price.
- Swimm pricing and the date of its GitHub-app blog post were not captured.
- Cursor and Code Wiki pricing was not checked. Whether Code Wiki's private-repo Gemini CLI extension shipped by Oct 2026 is unknown.
- Two more Godot tools turned up in search but were not checked: a "project health scanner" on the Godot asset store and a `godot-project-doctor` package on PyPI (v0.8.x) that may be a different tool.

## Q2. Features worth borrowing

### Takeaway
The best ideas to borrow:
- Hash-tree change detection, for cheap "what changed" checks.
- A ranked, size-capped repo map handed to the AI.
- Diff-to-symbol risk tiers, for "what breaks if I change X".
- An owner-written steering file that decides which wiki pages exist.
- Every generated claim linked to its source.
- Docs-drift checks that sort fixes into "safe to auto-apply" and "needs a human".
- A single dashboard updated in place, with checkboxes for approvals.
- Facts, then checks, then scorecards.

### Cited Findings
- **"What changed since last time"**: Merkle-tree hashing finds changed files by comparing hashes along one path, not every file. Embeddings are cached by chunk content. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)
- **Ranked project map within a size budget**: a tree-sitter symbol map with graph ranking and a token budget (default 1k). It grows when the AI needs a wide view. — [Aider docs](https://aider.chat/docs/repomap.html)
- **Impact analysis**: diff → changed symbols → risk tier from how central the code is and what kind of change it was. — [instagit on codebase-memory-mcp](https://instagit.com/DeusData/codebase-memory-mcp/git-diff-impact-mapping-detect-changes-blast-radius-mcp/)
- **Auto wiki and diagrams with source links**: regenerated after each change, with architecture, class and sequence diagrams, and every section linked to code. — [Google Developers Blog](https://developers.googleblog.com/introducing-code-wiki-accelerating-your-code-understanding/)
- **Owner steering file**: `.devin/wiki.json` sets repo notes and the exact page list, and turns off automatic page planning. — [Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)
- **Guided tours**: deepwiki-open generates a "codemap" for code-centred guided tours. — [deepwiki-open README](https://github.com/AsyncFuncAI/deepwiki-open)
- **Docs-vs-code drift check**: runs per change, can be limited to changed files, offers one-click approval for auto-sync fixes, and sends everything else to a human. — [Swimm blog](https://swimm.io/blog/how-swimms-github-app-works)
- **Single living dashboard and approval checkboxes**: one issue holds every pending, deprecated, abandoned and ignored item. Checkboxes trigger actions, and approval can apply to all items, major ones only, or specific packages. — [Renovate docs](https://docs.renovatebot.com/key-concepts/dashboard/)
- **Health scorecards**: Facts → Checks → Scorecards for each item in the catalog. — [Roadie docs](https://roadie.io/docs/tech-insights/introduction/)
- **One-click shareable report**: Godot Project Doctor's report shows counts (files scanned, references checked, errors, warnings) and copies to the clipboard. — [Godot Forum](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)
- **Structured memory notes**: observation categories (`[decision]`, `[risk]`) and typed links (`depends_on`) in plain Markdown that any MCP client can read. — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory)

### Inferences
- **Cheapest high-value add**: folder-level hashes in her existing SQLite index (a Merkle-style roll-up). A "since your last visit" digest then costs almost nothing and needs no AI.
- **Project map for Claude**: an Aider-style ranked map capped at about 1–2k tokens, built from her index and handed to Claude with each report. It can cut the token burn reported for grep-only exploration (see Q3/Q4) without running an embedding database.
- **"Organise my game project" chat**: the DeepWiki steering-file idea maps well to a short owner-written file per project. It would say which areas matter, which pages or reports to produce, and what to ignore. This gives the owner control and limits cost.
- **Dashboard**: the Renovate pattern suits a solo owner better than notifications. Keep one "Sentinel Dashboard" page updated in place, with checkboxes such as "approve this plan" or "ignore this finding". Approval-gated by default fits her read-only stance, because she proposes and the owner ticks.
- **Drift fixes**: Swimm's two-way split maps to Sentinel as "she can draft the fix as a patch for Claude or the owner to apply" vs "needs the owner's judgement". She never writes to project files herself.

### Gaps
- No primary data was found on how often people actually read auto-generated diagrams, wikis or guided tours, or whether those help a solo owner.
- No 2026 source covered "ownership or staleness heat maps" (age of files and docs per folder) for local, single-user setups. The idea is easy to build from her index, but no prior art was found to cite.

## Q3. Pitfalls users report: noise and alert fatigue, stale indexes, privacy, cost blow-ups, hallucinated docs

### Takeaway
The biggest documented failure is **noise**. AI reviewers often bury real signal under nitpicks; one 2026 study found most bot-only pull requests had less than 30% useful comments. Asking the model to be quieter or self-rate severity didn't help. What worked was learning from the owner's dismissals, giving reasons and confidence before each finding, splitting work into specialist agents, and running deterministic checks first. Auto-docs were found confidently wrong and blind to a repo being obsolete. Agentic search without an index burns tokens. Local screen capture records secrets.

### Cited Findings
- **Noise, measured**: Greptile found 79% of its bot's comments were nits (true but not useful), 19% good and 2% wrong. Authors began ignoring all comments. **[older: Dec 18, 2024]** — [Greptile blog](https://greptile.com/blog/make-llms-shut-up)
- **What failed**:
  - Prompting couldn't cut nits without also cutting critical comments.
  - Few-shot examples made things worse.
  - LLM self-rated severity (drop anything under 7/10) was "nearly random" and slowed the bot.
  **[older: Dec 2024]** — [Greptile blog](https://greptile.com/blog/make-llms-shut-up)
- **What worked**: past comments were embedded. A new comment was blocked if it was very similar to at least 3 downvoted ones. The address rate rose from ~19% to 55%+ within two weeks. **[older: Dec 2024]** — [Greptile blog](https://greptile.com/blog/make-llms-shut-up)
- **cubic's techniques**:
  - Explicit reasoning plus a confidence score before each finding.
  - Cutting tools down to a simple language server plus a terminal; their rule is to drop tools used in under 10% of tasks.
  - Specialist micro-agents (Planner, Security, Duplication, Editorial) instead of one long rule list, which the agent "often ignored".
  - Result: 51% fewer false positives and half the median comments per pull request, at the cost of more tokens, offset by caching.
  - Longer prompts and temperature changes did little.
  **[older: Jun 19, 2025]** — [cubic blog](https://www.cubic.dev/blog/learnings-from-building-ai-agents)
- **Academic evidence (MSR 2026, arXiv:2604.03196, 3,109 pull requests)**:
  - Of 98 closed pull requests reviewed only by bots, 60.2% had a signal ratio below 30%.
  - 12 of 13 code-review agents averaged under 60% signal; Copilot averaged 19.79%.
  - Human-only pull requests merged 68.37% of the time vs 45.20% for bot-only.
  — as reported by [Daniel Vaughan, Apr 19, 2026](https://codex.danielvaughan.com/2026/04/19/code-review-agents-noise-problem-codex-cli-review-configuration/) (the paper itself was not fetched)
- **Recommended fixes from that write-up**:
  - Narrow focus areas in a review file.
  - An explicit ignore list (formatting, import order, TODOs).
  - Deterministic lint, type and audit checks before the LLM, so it doesn't repeat them.
  - Report only high-confidence findings.
  - Feedback memory.
  - Track signal ratio (target >60%) and false-positive rate (target <20%).
  — [Vaughan](https://codex.danielvaughan.com/2026/04/19/code-review-agents-noise-problem-codex-cli-review-configuration/)
- **Swimm's escape valve**: comments can be turned off during busy periods. — [Swimm blog](https://swimm.io/blog/how-swimms-github-app-works)
- **Renovate's warning**: approval-for-everything means checking the dashboard regularly. Gating every item creates its own chore. — [Renovate docs](https://docs.renovatebot.com/key-concepts/dashboard/)
- **Hallucinated or wrong auto-docs**: Code Wiki's chat wrongly said ASP.NET Core had no PostgreSQL distributed cache. One reviewer found the Vue docs full of "LLM-isms", swinging between too vague and too specific. Code Wiki didn't flag that the vuejs/vue repo is obsolete and end-of-life. It carries the disclaimer "Gemini can make mistakes, so double-check it". Regenerating docs on every commit could also confuse readers mid-read. **[older: Nov 17, 2025]** — [The Register](https://www.theregister.com/2025/11/17/google_previews_code_wiki/)
- **Stale or slow indexes**: semantic search in Cursor is unavailable until 80% of indexing completes. Before index reuse, 99th-percentile time to first query was 4.03 hours. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing). Index-based reviewers add delay; Greptile reviews were described as taking 3–5 minutes because of indexing (affiliate source) — [aicodereview.cc](https://aicodereview.cc/blog/coderabbit-vs-greptile)
- **Cost blow-ups without an index**: Claude Code users reported heavy token use on large codebases ("exponential token consumption") and asked for indexing (issues #4556, #20836). The article also names exploration loops as a "worst-case cost blow-up" risk. — [SmartScope](https://smartscope.blog/en/ai-development/practices/rag-debate-agentic-search-code-exploration/)
- **Privacy, sensitive capture**: Screenpipe's FAQ confirms capture includes passwords and sensitive information when they are visible on screen. The page doesn't mention PII redaction. Storage is about 2 GB per day of active use. — [Screenpipe blog](https://screenpipe.com/blog/ai-that-watches-your-screen-2026)
- **Calibration**: Greptile's per-comment confidence scores were imperfect. Some comments scored 85%+ were false positives, and some scored 50–60% were real bugs (affiliate source, Feb 2026). — [aicodereview.cc](https://aicodereview.cc/blog/coderabbit-vs-greptile)

### Inferences
- For Sentinel, the strongest anti-noise design is the cheap, proven combination:
  1. Deterministic checks first; the AI never re-reports what a rule already found.
  2. A dismissals memory: if the owner dismisses a finding type for a path, similar ones are suppressed. A plain fingerprint of check + rule + path pattern in SQLite should give most of the benefit of embeddings for free.
  3. A reason plus confidence on every finding.
  4. Track signal ratio as Sentinel's own health number: findings acted on ÷ findings shown.
- Don't let the AI self-rate severity as a filter; Greptile found it nearly random. Severity should come from the check's rule, not from the model's opinion.
- Every auto-written page should carry a file:line citation and a "facts as of <scan time>" stamp. It should also explicitly flag dead or abandoned projects, the gap Code Wiki missed.
- Approval gates should be selective, like Renovate's "major only", so the dashboard doesn't become a chore.

### Gaps
- No first-hand Reddit or HN user threads were fetched, so pitfall evidence leans on vendor blogs, one affiliate article and one study summary. The MSR 2026 paper was not read directly.
- No published data was found on alert fatigue for **local single-user** watchers, as opposed to team review bots.

## Q4. Local-first and privacy-preserving designs: what runs locally vs in the cloud

### Takeaway
There's a spectrum:
- **Fully local, served over MCP**: Screenpipe, Basic Memory local, codebase-memory-mcp, Aider, deepwiki-open with Ollama.
- **Hybrid with hashes or obfuscated paths uploaded**: Cursor.
- **Fully cloud**: Code Wiki preview, DeepWiki private, CodeRabbit, Greptile, Swimm, Roadie.

A design trend in 2026 is that **exact local search beats a vector index** for code, on freshness, simplicity and privacy, at the cost of tokens.

### Cited Findings
- Cursor uploads filenames and SHA-256 hashes for sync (about 3.2 MB per 50k files) and never modifies client files. Index sharing between teammates is protected by "content proofs": the server drops results for files the client can't prove it has. — [Cursor blog](https://cursor.com/blog/secure-codebase-indexing)
- Screenpipe stores everything in local SQLite. "Nothing leaves your device." Privacy controls are app and window exclusions, a pause button, and delete, export or wipe. Usage is 1–3% CPU and about 200 MB RAM. — [Screenpipe blog](https://screenpipe.com/blog/ai-that-watches-your-screen-2026)
- Basic Memory local is open source, needs no account, works offline and "runs entirely on your machine". Local and cloud use the same Markdown format. — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory)
- codebase-memory-mcp resolves its graph locally, "requiring no external services". — [instagit](https://instagit.com/DeusData/codebase-memory-mcp/git-diff-impact-mapping-detect-changes-blast-radius-mcp/)
- Google promised a Gemini CLI extension to run Code Wiki "locally and securely" on private repos. It was waitlisted as of Nov 2025, and current status is unknown. — [Google Developers Blog](https://developers.googleblog.com/introducing-code-wiki-accelerating-your-code-understanding/)
- Reasons given for agentic local search over a vector database: simpler (no index, sync or permissions system to maintain), never stale, exact symbol matches, and data stays on the machine. The article's suggestion is agentic search as the backbone, adding a semantic index only for concept search and very large repos. — [SmartScope](https://smartscope.blog/en/ai-development/practices/rag-debate-agentic-search-code-exploration/)

### Inferences
- Sentinel's local SQLite index plus read-only stance already matches the strongest privacy design. The **remaining leak path is what she sends to Claude**. Borrow Cursor's idea of sending summaries, hashes and paths rather than file contents where possible. Run her secret scanner on every outgoing brief before it reaches Claude, not just on files at rest.
- Screenpipe shows that "local" isn't automatically "safe": a local store holding secrets is still a target. Sentinel's findings log should store a **redacted** snippet and a location for a secret finding, never the secret value itself.
- Exposing her index through a small local MCP server, like Screenpipe and Basic Memory do, would let any Claude session (desktop, Code, phone via cloud) query her without uploading the corpus.

### Gaps
- Whether Basic Memory's local index is SQLite, and its exact licence, were not confirmed.
- No sourced data was found on Windows-specific issues (file locks, antivirus, OneDrive placeholders) for local indexers. This needs separate research.

## Q5. Novel ideas: self-tests, swarms of small watchers, game-dev stewards, a shared memory layer across AI sessions

### Takeaway
Two of these have some precedent:
- **Specialist micro-agents** (cubic) measurably cut false positives.
- **Shared local memory over MCP** (Basic Memory, Screenpipe) already serves many AI clients.

The other two are thin or missing:
- **Self-tests that keep a watchdog honest**: no prior art found.
- **Game-dev stewards**: one $3.99 Godot plugin, last updated Sept 2026.

Nothing was found that combines a verified file watcher with cross-session AI memory.

### Cited Findings
- **Swarm or specialists**: a Planner, Security, Duplication and Editorial agent each did a narrow job. This beat one agent with a long rule list, which "often ignored" rules. — [cubic blog, Jun 2025 [older]](https://www.cubic.dev/blog/learnings-from-building-ai-agents)
- **Self-measurement**: proposed review-quality metrics are signal ratio >60%, false-positive rate <20%, time-to-merge and escape rate. — [Vaughan, Apr 2026](https://codex.danielvaughan.com/2026/04/19/code-review-agents-noise-problem-codex-cli-review-configuration/)
- **Learning from the owner**: CodeRabbit learns from developer replies and dismissals over time (affiliate source). — [aicodereview.cc](https://aicodereview.cc/blog/coderabbit-vs-greptile). Greptile's dismissals clustering is described in Q3. — [Greptile blog](https://greptile.com/blog/make-llms-shut-up)
- **Game-dev**: the only dedicated Godot health tool found is a new paid editor plugin. Its checks: broken paths, missing resources and scripts, invalid or duplicate UIDs, empty scripts, unused resources, missing main scene. The author was asking for ideas for the next checks. — [Godot Forum, Sept 2026](https://forum.godotengine.org/t/godot-project-doctor-scan-your-project-for-broken-paths-missing-resources-invalid-uids/143847)
- **Shared memory across AI sessions**: Basic Memory lets Claude Desktop, Claude Code, ChatGPT, Gemini, Cursor, VS Code and Codex read and write one Markdown knowledge base over MCP, with `[decision]` and `[risk]` observations. — [Basic Memory docs](https://docs.basicmemory.com/start-here/what-is-basic-memory). Screenpipe serves local history to Claude and ChatGPT over MCP. — [Screenpipe blog](https://screenpipe.com/blog/ai-that-watches-your-screen-2026)
- **Owner steering plus caps** (DeepWiki page limits of 30 and note limits of 100) as a cost and scope control on AI-generated output. — [Devin docs](https://docs.devin.ai/work-with-devin/deepwiki)

### Inferences
These are ideas, not sourced facts. Each says where it came from.

1. **Honesty self-tests ("planted faults")**: keep a small hidden test project with one known fake secret, one broken link, one duplicate, one stale fact and one broken Godot `uid://`. On every start (or daily), Sentinel scans it and must find all of them, and only them. If a check goes silent, the dashboard shows "check X is blind". This extends the measurement idea above: none of the tools reviewed self-test their own detectors.
2. **Signal ratio as her vital sign**: show "acted on / shown" for each check on the dashboard. Automatically mute or demote a check whose ratio stays low, e.g. under 30% for a few weeks, mirroring the MSR finding. Promote it again when the owner acts on its findings.
3. **Dismissals memory without embeddings**: fingerprint each dismissed finding (check + rule + path glob + normalised message). Suppress future matches and show "N similar hidden". This is a free local version of Greptile's clustering.
4. **Specialist sentinels**: small single-purpose watchers (secrets, links, duplicates, facts, Godot health, Blender export) each write facts into the shared SQLite. A "Mother" pass rolls them into one scorecard, following the cubic and Tech Insights patterns. Each watcher declares which file types it owns, so they never double-report.
5. **Game-dev steward checks** (a market gap): beyond the Godot Project Doctor list, she could check:
   - Every Blender `.blend` has an up-to-date exported `.glb` (source newer than export means "re-export needed").
   - Orphaned `.import` files.
   - Very large textures or meshes vs a size budget.
   - Scenes no other scene or script references.
   - Godot version drift between `project.godot` and installed tools.
   Bring back the exact reference files with each finding.
6. **Sentinel as the shared memory between Claude sessions**: expose a read-only local MCP endpoint with `get_project_map`, `what_changed_since(t)`, `open_findings` and `facts(project)`. Every Claude chat, phone session or Claude Code run then starts from the same verified state instead of stale handoff notes. Each fact carries a "verified at <scan time> from <file:line>" stamp, which fixes the Code Wiki problem of confident but stale claims. Basic Memory already does shared memory, but with notes AIs wrote, not facts a watcher verified.
7. **"Since your last visit" digest**: from the folder hashes, a three-line summary at the top of the dashboard. What changed, what got worse, what got fixed. No AI cost unless the owner asks Claude to explain it.
8. **Impact preview before edits**: when the owner (or Claude) plans to change a file, Sentinel lists what references it, with codebase-memory-mcp-style risk tiers (central or hub file, deletion or rename). This is "what breaks if I change X" built from her own index.
9. **Doc-claim checker**: pull checkable claims from project docs (file paths, function names, version numbers, counts, "X is done") and test them against the index. That turns her "stale or conflicting facts" check into Swimm-style drift checking for a non-team, mostly-Markdown setup.
10. **Cost guard for the AI brain**: only findings that pass deterministic checks and the dismissals filter go to Claude, together with a capped project map (about 1–2k tokens, Aider-style). This targets the token burn reported for grep-only exploration while keeping exact local search.

### Gaps
- No published prior art was found for watchdogs that test their own detectors with planted faults. The idea may exist in internal tools but nothing citable turned up.
- No dedicated Blender-to-Godot asset-pipeline steward was found. This search didn't cover Unity tools (e.g. Unity Project Auditor), so "market gap" is unconfirmed for Unity.
- No sourced evidence was found on how long-lived local watchers hold up over months: index bloat, SQLite growth, Windows file-watching reliability. Screenpipe's ~2 GB per day for screen capture is the only storage figure found, and it isn't comparable to a file index.
