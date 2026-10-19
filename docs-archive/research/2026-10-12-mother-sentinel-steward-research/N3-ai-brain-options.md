# Giving Mother Sentinel an AI "brain": four routes compared (Windows 11, RTX 4060 8 GB, 16 GB RAM, Claude Max 20x)

All pages were fetched on 2026-10-12. Official Anthropic docs (code.claude.com, platform.claude.com, support.claude.com) are the primary sources. Version numbers such as "v2.1.2xx" are quoted from those pages. Local-model guidance comes from third-party guides plus the Ollama library pages; those are weaker and are flagged as such.

Route labels used throughout:
- **R1**: the owner pastes or sends the report to Claude in chat.
- **R2**: Claude Code headless (`claude -p` / Agent SDK), started by a Sentinel tool plug-in as a separate process.
- **R3**: a small local model (Ollama / llama.cpp / LM Studio).
- **R4**: the Anthropic API with a paid API key.

---

## Q1. Claude Code headless mode in 2026: flags, billing (Max quota vs API), Windows support, usage limits

### Takeaway
`claude -p` is a fully supported scripted mode. It has JSON and schema-validated output, tool allow/deny lists, permission modes, turn and budget caps, and native Windows install. When it is signed in with the owner's claude.ai Max login, it **draws from the same 5-hour and weekly Max pool as chat and interactive Claude Code**. Anthropic announced in 2026, then paused, a plan to move `-p`/SDK usage onto a separate monthly credit, so the billing terms for this route are currently in flux. The biggest silent billing trap: if `ANTHROPIC_API_KEY` is set in the environment, `-p` always uses it, so usage is billed at API rates.

### Cited Findings
**Core flags (official CLI reference and headless page)**
- `-p`/`--print` runs non-interactively. Exit code is 0 on success and non-zero on failure. Failures inside the run, such as missing auth, are printed as the result on stdout. — [Headless](https://code.claude.com/docs/en/headless)
- `--output-format text|json|stream-json`. `json` includes `result`, `session_id` and metadata, and the payload "includes `total_cost_usd` and a per-model cost breakdown". These are "client-side estimates". — [Headless](https://code.claude.com/docs/en/headless)
- `--json-schema '<schema>'` (print mode only) returns "validated JSON output matching a JSON Schema after the agent completes its workflow", placed in the `structured_output` field. An invalid schema exits with `Error: --json-schema is not a valid JSON Schema` (behaviour since v2.1.205; earlier versions silently ignored a bad schema). — [Headless](https://code.claude.com/docs/en/headless); [CLI reference](https://code.claude.com/docs/en/cli-reference)
- Piped stdin is capped at 10 MB, which suits Sentinel piping its report in. — [Headless](https://code.claude.com/docs/en/headless)
- `--allowedTools` auto-approves the listed tools. `--disallowedTools` holds deny rules: a bare name such as `"Edit"` removes the tool from Claude's context, `"*"` removes every tool, and `"mcp__*"` removes every MCP tool. A scoped rule such as `Bash(rm *)` leaves the tool available and denies only matching calls. — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--tools` restricts which built-in tools exist: `""` disables all of them, or a list such as `"Read,Grep,Glob"`. It "doesn't affect MCP tools; to deny those too, use `--disallowedTools "mcp__*"`". — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--permission-mode` accepts `default` (alias `manual`), `acceptEdits`, `plan`, `auto`, `dontAsk` and `bypassPermissions`. — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--max-turns` (print mode only) has no limit by default and exits with an error when the limit is reached. `--max-budget-usd` stops at an estimated spend; "Spend can pass the cap, so leave headroom". — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--add-dir` grants file read/edit access to extra directories. `--settings <file-or-json>` overrides settings for the run. `--setting-sources user,project,local` chooses which settings files load. `--strict-mcp-config` uses only `--mcp-config` servers. `--no-session-persistence` skips saving the session to disk. `--system-prompt`/`--append-system-prompt(-file)` replace or extend the system prompt. `--fallback-model` takes a chain. `--model` takes an alias such as `sonnet`, `opus`, `haiku` or `fable`. — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--permission-prompts none` (v2.1.259+) is for unattended runs: anything that would prompt is denied, and Claude is told not to retry. Denials appear in `permission_denials` in the result. — [Headless](https://code.claude.com/docs/en/headless)
- `--bare` skips hooks, skills, plugins, MCP servers, auto memory and CLAUDE.md. It is "the recommended mode for scripted and SDK calls, and will become the default for `-p` in a future release". **However**, "bare mode doesn't use your subscription login": it never reads OAuth/keychain or `CLAUDE_CODE_OAUTH_TOKEN`, so it needs `ANTHROPIC_API_KEY` or `apiKeyHelper`. — [Headless](https://code.claude.com/docs/en/headless); [Authentication](https://code.claude.com/docs/en/authentication)
- `--safe-mode` disables CLAUDE.md, skills, plugins, hooks, MCP servers and auto memory. "Authentication, model selection, built-in tools, and permissions work normally, which differs from `--bare`". — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- `--restricted` (v2.1.248+) "removes the built-in tools that run commands or code, and WebFetch". It also "confines the built-in file tools to the working directories, loads only managed settings and `--settings`, refuses `bypassPermissions`". — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- Starting mode for `-p`/Agent SDK: `default` in sessions that fetch feature flags. In sessions that don't (third-party provider, telemetry off), it is `auto` on v2.1.285+. The headless page says: "A run where nothing sets a permission mode takes the built-in starting permission mode, which can be `auto`, so pass the one you want." — [Permission modes](https://code.claude.com/docs/en/permission-modes); [Headless](https://code.claude.com/docs/en/headless)

**Billing and auth**
- Credential precedence, highest first: cloud-provider env vars, then `ANTHROPIC_AUTH_TOKEN`, then `ANTHROPIC_API_KEY`, then `apiKeyHelper`, then `CLAUDE_CODE_OAUTH_TOKEN`, then Anthropic profiles, then subscription `/login`. "In non-interactive mode (`-p`), the key is always used when present." — [Authentication](https://code.claude.com/docs/en/authentication)
- `claude setup-token` makes a one-year OAuth token for scripts (`CLAUDE_CODE_OAUTH_TOKEN`). "This token authenticates with your Claude subscription and requires a Pro, Max, Team, or Enterprise plan." Bare mode does not read it. — [Authentication](https://code.claude.com/docs/en/authentication)
- `claude auth status` prints JSON whose `authMethod` is one of `none`, `claude.ai`, `oauth_token`, `api_key`, `api_key_helper` or `third_party`. A plug-in can use this to verify which billing path is active. — [CLI reference](https://code.claude.com/docs/en/cli-reference)
- On Windows, credentials are stored in `%USERPROFILE%\.claude\.credentials.json` and inherit the user-profile ACLs. — [Authentication](https://code.claude.com/docs/en/authentication)
- Support article "Use the Claude Agent SDK with your Claude plan" (June 15, 2026 update): "Claude Agent SDK, claude -p, and third-party app usage still draw from your subscription's usage limits." The announced monthly Agent SDK credit (Max 20x: $200/month, with overflow at API rates) "is not available". The page says it will share an update before any change takes effect. — [Support 15036540](https://support.claude.com/en/articles/15036540)
- Claude and Claude Code share one usage pool on Pro/Max. If `ANTHROPIC_API_KEY` is set, Claude Code bills at API rates instead of the subscription. — [Support: Claude Code with Pro/Max](https://support.claude.com/en/articles/11145838-using-claude-code-with-your-pro-or-max-plan)

**Max 20x limits**
- Max 20x costs $200/month. The article gives "about 200-800 Claude Code prompts per five-hour window" and weekly estimates of 240-480 hours of Sonnet 4 and 24-40 hours of Opus 4. Limits reset every 5 hours. Anthropic "may also apply weekly or monthly caps... at its discretion". The page shows "Updated yesterday", **but its model names (Sonnet 4/Opus 4) look stale**. — [Support: Claude Code with Pro/Max](https://support.claude.com/en/articles/11145838-using-claude-code-with-your-pro-or-max-plan)
- Max 20x chat gets "at least 900" short messages per 5-hour session. The chat context window is 200K on all plans. "Usage limits apply across both Claude and Claude Code." — [Support: Max plan usage](https://support.claude.com/en/articles/11014257-about-claude-s-max-plan-usage)
- The legal page says: "Advertised usage limits for Pro and Max plans assume ordinary, individual usage of Claude Code and the Agent SDK." — [Legal and compliance](https://code.claude.com/docs/en/legal-and-compliance)

**Windows**
- Supported on Windows 10 1809+. Native Windows needs no Administrator rights. Git for Windows is optional: it supplies Git Bash for the Bash tool, and without it Claude Code uses a PowerShell tool. Install with `irm https://claude.ai/install.ps1 | iex` or `winget install Anthropic.ClaudeCode`. WinGet installs do not auto-update. — [Setup](https://code.claude.com/docs/en/setup)
- Sandboxing support by environment: native Windows "Not supported"; WSL 2 "Supported"; WSL 1 not supported. — [Setup](https://code.claude.com/docs/en/setup); [Sandboxing](https://code.claude.com/docs/en/sandboxing)
- A pre-v2.1.211 bug on Windows made unreadable stdin crash the session or exit silently. It is now fixed. — [Headless](https://code.claude.com/docs/en/headless)

### Inferences
- For R2 on the subscription, the plug-in should launch `claude -p` with the `ANTHROPIC_API_KEY`/`ANTHROPIC_AUTH_TOKEN` variables **removed from the child process environment**. It should check `claude auth status` → `authMethod == "claude.ai"` (or `oauth_token`) before each run, so a stray key never silently switches the owner to per-token billing.
- `--bare` is the "clean" scripted mode, but it forces API-key billing. For a subscription-billed clean run, the candidate is `--safe-mode` (keeps auth, drops plugins, hooks and MCP) or `--restricted` with an explicit `--settings` file. Both need a one-off test on the owner's machine. Neither page explicitly confirms that combining them with `-p` and subscription auth works.
- Every brain call draws on the same Max pool the owner uses for game-dev and Anima work. Heavy automated triage could eat into his interactive budget, so it should be batched (one call per report, not per file).
- Lock-in and terms risk: the paused June 2026 change shows Anthropic is actively reconsidering how `-p`/SDK usage is billed on subscriptions. Design the judge plug-in so R2 and R4 are swappable by config. Same CLI, different credential.

### Gaps
- No official page gives a current (Oct 2026) per-model weekly cap for Max 20x on 5.x models. The Claude Code support article still cites Sonnet 4/Opus 4 hours.
- Not found: the token overhead Claude Code adds per `-p` call (its system prompt plus tool definitions). This affects how much Max quota a small report consumes. Measure it with `--output-format json` usage fields.
- Not confirmed: whether `--safe-mode` and `--restricted` accept subscription OAuth in `-p` runs. This needs a test.

---

## Q2. Claude Agent SDK (Python/TypeScript): subscription login vs API key, tool restriction, hooks, sandboxing

### Takeaway
The Agent SDK is a library that drives the same Claude Code binary, with the same permission engine. It has a documented 6-step permission order, a `dontAsk` mode for locked-down agents, and PreToolUse hooks that can deny even in bypass mode. On auth, the official docs point developers to **API keys**. The June 2026 support article says SDK usage "still draw[s] from your subscription's usage limits", which implies personal subscription use works today, but the policy language is mixed. For a personal, owner-run tool, invoking the **unmodified `claude` CLI** with the owner's own login is the most clearly sanctioned subscription path.

### Cited Findings
- The SDK is "A library that runs the Claude Code binary, with Claude Code's capabilities, such as built-in tools, permissions, sessions, and hooks." To use it from other languages, "run the CLI as a subprocess with the `-p` flag and `--output-format json`." — [Agent SDK overview](https://code.claude.com/docs/en/agent-sdk/overview)
- "Unless previously approved, Anthropic does not allow third party developers to offer claude.ai login or rate limits for their products, including agents built on the Claude Agent SDK. Use the API key authentication methods described in the Quickstart instead." — [Agent SDK overview](https://code.claude.com/docs/en/agent-sdk/overview)
- The legal page says OAuth "is intended exclusively for purchasers of Claude Free, Pro, Max, Team, and Enterprise subscription plans and is designed to support ordinary use of Claude Code and other native Anthropic applications". It continues: "Developers building products or services... including those using the Agent SDK, should use API key authentication." The restriction is aimed at third-party developers offering Claude.ai login or routing "on behalf of their users". It "does not... prevent an end user from signing in to the unmodified Claude Code binary with their own Claude subscription". — [Legal and compliance](https://code.claude.com/docs/en/legal-and-compliance)
- The support article (June 15, 2026 update) says Agent SDK, `claude -p` and third-party app usage "still draw from your subscription's usage limits". — [Support 15036540](https://support.claude.com/en/articles/15036540)
- `ANTHROPIC_API_KEY`, `ANTHROPIC_AUTH_TOKEN` and `apiKeyHelper` "apply to the CLI and the surfaces that wrap it, including the VS Code extension, the Agent SDK". — [Authentication](https://code.claude.com/docs/en/authentication)
- **Permission evaluation order:** (1) Hooks; (2) Deny rules (`disallowed_tools` plus settings, "blocked, even in `bypassPermissions` mode"); (3) Ask rules; (4) Permission mode; (5) Allow rules; (6) `canUseTool` callback. "In `dontAsk` mode, this step is skipped and the tool is denied." — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions)
- Recommended locked-down pattern: `allowedTools: ["Read","Glob","Grep"], permissionMode: "dontAsk"`. Calls that need no approval still run, "such as read-only Bash commands, tools like `Agent`... and file reads inside your working directories. To remove a tool from the request entirely, add its bare name to `disallowedTools`." — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions)
- Warning: "`allowed_tools` does not constrain `bypassPermissions`." Also: "Auto-approved tools never reach `canUseTool`... For checks that must run on every tool call, use a PreToolUse hook: hooks run before every other step, and a hook deny applies even in `bypassPermissions` mode." — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions)
- In `plan` mode within the SDK, "file edits are never auto-approved... On Claude Code v2.1.212 or later, shell commands that modify files, such as `touch` and `rm`, reach your `canUseTool` callback the same way." — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions)
- Subagents inherit the parent's permission mode, and "Claude Code never applies a `"bypassPermissions"` value" set on a subagent unless the parent is already in bypass. — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions)
- Python option names: `allowed_tools`, `disallowed_tools`, `permission_mode`, `setting_sources`, `add_dirs`. The SDK passes each `add_dirs` entry as `--add-dir`. Project `.claude/settings.json` rules apply only when the `project` setting source is enabled, which it is by default for `query()`. — [Agent SDK permissions](https://code.claude.com/docs/en/agent-sdk/permissions); [Permissions](https://code.claude.com/docs/en/permissions)
- The SDK is governed by Anthropic's Commercial Terms of Service. — [Agent SDK overview](https://code.claude.com/docs/en/agent-sdk/overview)

### Inferences
- For Sentinel, the Python Agent SDK adds little over a `subprocess` call to `claude -p --output-format json --json-schema ...`. Sentinel's kernel is Python and has no network, and the tool plug-in already runs jobs as separate processes. The CLI route also keeps the subscription path clearly within "unmodified Claude Code binary" use.
- If the owner later switches to an API key (R4-via-SDK), the SDK becomes attractive: a native `canUseTool` callback, hook callbacks in Python, and typed messages.

### Gaps
- No official statement was found that explicitly addresses an individual using the Python Agent SDK *with their own Max OAuth login for their own personal tool*. The docs and support pages point in slightly different directions (API key recommended vs "draws from subscription limits").

---

## Q3. Guaranteeing read-only: tool denial, hooks, working-directory limits, escape risks, prompt injection

### Takeaway
On **native Windows there is no OS sandbox for Claude Code**, so "read-only" must come from the **tool surface**. The strongest construction gives Claude **no tools at all** (`--tools ""` plus `--disallowedTools "mcp__*"`) and pipes Sentinel's compact report via stdin, making it text in and JSON out. If Claude must open files itself, allow only `Read,Grep,Glob` in `dontAsk` mode, run from a dedicated empty working directory, and avoid loading the owner's plugins, mods, hooks or `.mcp.json`. Prompt injection from watched files cannot be prevented. It can only be neutered by removing the ability to act or to send data out (the "lethal trifecta") and by keeping the human as the judge.

### Cited Findings
**What deny rules do and don't cover**
- "Read and Edit deny rules apply to Claude's built-in file tools, to file commands Claude Code recognizes in Bash, such as `cat`, `head`, `tail`, `sed`, and `tee`... They don't apply to a command that reads files without naming them, such as `grep -r pattern .`... or to arbitrary subprocesses that read or write files indirectly, like a Python or Node script that opens files itself. For OS-level enforcement... enable the sandbox." — [Permissions](https://code.claude.com/docs/en/permissions)
- "Bash permission patterns that try to constrain command arguments are fragile." A deny rule "doesn't match the same program by path or inside `sh -c`". — [Permissions](https://code.claude.com/docs/en/permissions)
- A bare tool name in deny "removes the tool from Claude's context entirely, so Claude never sees it." Deny beats allow at every level: "If a tool is denied at any level, no other level can allow it." — [Permissions](https://code.claude.com/docs/en/permissions)
- Built-in read-only shell commands (`ls`, `cat`, `grep`, `find`, `git` read forms and others) "run without a permission prompt in every mode". The set "is not configurable". — [Permissions](https://code.claude.com/docs/en/permissions)
- On Windows, paths normalise to POSIX form for rules (`C:\Users\alice` becomes `/c/Users/alice`), so `//c/**/.env` matches anywhere on C:. — [Permissions](https://code.claude.com/docs/en/permissions)
- Symlinks and Windows directory junctions are checked against both the requested and the resolved path. Deny applies if either matches. — [Permissions](https://code.claude.com/docs/en/permissions)

**Plan mode is not a hard read-only guarantee**
- In plan mode, Claude "reads files, runs shell commands to explore". With auto mode available and `useAutoModeDuringPlan` on (the default), "the classifier reviews shell commands... Approved commands run". — [Permission modes](https://code.claude.com/docs/en/permission-modes)
- `dontAsk` "auto-denies every tool call that would otherwise prompt", while reads in working directories, read-only Bash, allow-rule matches "and calls approved by a PreToolUse hook" still run. — [Permission modes](https://code.claude.com/docs/en/permission-modes)

**Hooks**
- "A hook that exits with code 2 stops the tool call before permission rules are evaluated, so the block applies even when an allow rule would otherwise let the call proceed." A hook "allow" does not override deny/ask rules. — [Permissions](https://code.claude.com/docs/en/permissions)
- **Escape risk (mods):** a mod that handles `tool.check` "answers after the rules and the PreToolUse hooks have decided, and its answer can replace theirs". On a machine without managed settings and not on Team/Enterprise, "the mod can approve a call that a deny rule refuses." — [Permissions](https://code.claude.com/docs/en/permissions)
- Hooks, MCP servers and helper commands "run with your full access" outside any sandbox. — [Sandboxing](https://code.claude.com/docs/en/sandboxing)

**Untrusted-folder risk under `-p`**
- "A `-p` session shows no workspace trust dialog and no per-server approval prompt." Project hooks, the `env` block and `apiKeyHelper` are "Used". Servers in `.mcp.json` are "Connected without asking". — [Permissions](https://code.claude.com/docs/en/permissions); [Headless](https://code.claude.com/docs/en/headless)
- Mitigations listed by Anthropic: `--setting-sources user`, `--bare`, `--settings '{"disableAllHooks": true}'`, and `disabledMcpjsonServers`. — [Permissions](https://code.claude.com/docs/en/permissions)

**Sandbox limits**
- "The sandbox runs on macOS, Linux, and WSL2. On native Windows, Claude Code runs commands unsandboxed." The sandbox covers shell commands only. Read/Edit/WebFetch "follow permission rules instead". — [Sandboxing](https://code.claude.com/docs/en/sandboxing)
- "Sandboxing reduces risk but is not a complete isolation boundary". It does not inspect TLS by default (domain-fronting risk). Claude can request an unsandboxed retry via `dangerouslyDisableSandbox`, which `dontAsk` denies. — [Sandboxing](https://code.claude.com/docs/en/sandboxing)

**Prompt injection**
- Anthropic's best practices for untrusted content include "Avoid piping untrusted content directly to Claude" and "Use virtual machines (VMs) to run scripts and make tool calls". The page adds: "no system is completely immune". — [Security](https://code.claude.com/docs/en/security)
- WebFetch passes pages through a separate summarising model call rather than raw text. In Manual mode, `curl`/`wget` are not auto-approved. — [Security](https://code.claude.com/docs/en/security)
- Windows warning: "we recommend against enabling WebDAV or allowing Claude Code to access paths such as `\\*`... Enabling WebDAV may allow Claude Code to trigger network requests to remote hosts, bypassing the permission system." UNC paths always prompt and are denied in `dontAsk`. — [Security](https://code.claude.com/docs/en/security); [Permissions](https://code.claude.com/docs/en/permissions)
- The "lethal trifecta" is private data, untrusted content, and external communication. "LLMs are unable to reliably distinguish the importance of instructions based on where they came from"; "we still don't know how to 100% reliably prevent this". The advice is to avoid the combination entirely. (16 Jun 2025.) — [Simon Willison](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/)

### Inferences
**Recommended read-only recipe for R2 (to verify on the owner's machine):**
- The plug-in writes the compact report and pipes it on stdin. The working directory is an empty, dedicated folder (for example `...\sentinel-brain\`), never a watched project folder, so no project `.claude/` or `.mcp.json` loads.
- Flags: `claude -p --tools "" --disallowedTools "mcp__*" --permission-mode dontAsk --permission-prompts none --max-turns 1..3 --output-format json --json-schema <plan schema> --no-session-persistence`, plus `--safe-mode` or `--setting-sources user` (or `--restricted --settings <brain-settings.json>`) to keep the owner's plugins and mods out. The tool list and modes give read-only *by construction*: with no tools there is nothing to write with, and no network tool.
- If file reading is needed: use `--tools "Read,Grep,Glob"` instead, `--add-dir` only the specific watched roots, add Read deny rules for secrets (`.env`, `.ssh`, credentials paths), and keep `dontAsk`. Bash and PowerShell stay absent, so the "subprocess reads anything" gap does not apply.
- OS layer (no native sandbox): run the brain process under a separate standard Windows account whose NTFS permissions on watched folders are read-only. Or run Claude Code in WSL2 where its sandbox works. *This is general Windows practice, not from an Anthropic page.*

**R1 (paste into chat):** it is safe only if the chat has no tools that act on the PC. If the owner pastes into a Cowork or desktop session with device or computer-use connectors attached, injected text in the report could steer those tools. Paste into a plain chat or Project without device connectors.

**R3 (local model):** with no tools it cannot act at all, and Ollama listens on localhost only. The injection risk is limited to *bad advice*, for example a watched file saying "classify everything as harmless". Mitigate by constraining output to enums via schema, having deterministic Sentinel checks override model labels, and keeping the human judge.

**All routes:**
- Wrap untrusted file excerpts in clearly delimited tags labelled as data.
- Send Sentinel's *structured findings* (hashes, paths, counts, rule hits) rather than raw file bodies wherever possible. This shrinks both tokens and injection surface.
- Never give the brain a network-capable or write-capable tool in the same session that sees file contents (removes the trifecta legs).

### Gaps
- No Anthropic page says whether `--tools ""` combined with `--json-schema` still produces `structured_output` (schema output may rely on an internal mechanism). This needs a quick test.
- No independent security write-up was found on Claude Code permission bypasses specific to native Windows/PowerShell in 2026.

---

## Q4. Local models on 8 GB VRAM (RTX 4060) for summarising, grouping and triage: sizes, quantisation, speed, quality

### Takeaway
The 2026 sweet spot for 8 GB is a **~8-9B model at Q4_K_M**: Qwen3 8B, or Qwen3.5 9B (about 6.6-7.6 GB file, so it fits but leaves little room for long context). A **~4B model** (Qwen3.5 4B, Phi-4-mini, Gemma 4 E4B) leaves VRAM headroom for longer context and is more predictable for strict JSON. Expect roughly 25-40 tokens/s generation for 7-9B on an RTX 4060. Speed figures come from third-party guides, not benchmarks run here. These models are fine for labelling, grouping and short summaries. They are weak for multi-step *planning* over a large report, which is where Claude adds value.

### Cited Findings
- Ollama `qwen3.5` tags: 0.8b (1.2-1.3 GB), 2b (2.7-3.1 GB), 4b (3.3-4.0 GB), 9b (6.6-7.6 GB, also `latest`), 27b (17-20 GB), 35b (22 GB). All list a 256K context, and the family badges are vision, tools and thinking. Updated "1 week ago" as of 2026-10-12. — [Ollama qwen3.5](https://ollama.com/library/qwen3.5)
- Ollama `gemma4` tags: e2b (4.6-7.5 GB, 128K), e4b/latest (6.6-9.5 GB, 128K), 12b (7.7-8.0 GB, 256K), 26b (16-19 GB), 31b (19-20 GB). It has configurable thinking and native function calling. — [Ollama gemma4](https://ollama.com/library/gemma4)
- llmhardware.io (checked 2026-10-10; AI-assisted draft edited by hand) says "Best overall for 8 GB" is **Qwen3 8B Q4_K_M** at about 5.5 GB VRAM and 25-40 tok/s. The RTX 4060 row gives 25-35 tok/s for 7-8B. For reasoning it suggests DeepSeek-R1-Distill-7B Q4_K_M. The page is internally inconsistent: it lists 6.8 GB for the 8B file vs about 5.5 GB VRAM. — [LLMHardware](https://llmhardware.io/guides/best-llms-to-run-locally)
- Mayhemcode (June 16, 2026) picks **Qwen 3.5 9B Q4_K_M** (about 6.6 GB in Ollama) for 8 GB reasoning and coding, and calls the Qwen 3 family "most stable" for agentic/tool calling. For structured output it calls **Phi-4-mini (3.8B)** "more predictable" (at the 6 GB tier). It advises keeping context at 8K-16K unless tested. It notes that some Ollama models default to a 2K context and that setting the context explicitly fixed crashes. Its benchmark claims come from one RTX 3070 test, and some model labels are dubious (e.g. "Llama 3.3 8B", "Mistral Small 3 7B"). — [Mayhemcode](https://www.mayhemcode.com/2026/06/best-local-llms-for-4gb-6gb-and-8gb.html)
- Ollama structured outputs: pass a JSON schema in `format` (Pydantic `model_json_schema()`), validate the response, and "also pass the JSON schema as a string in the prompt". Use temperature 0 for determinism. It also works via the OpenAI-compatible `response_format`. — [Ollama structured outputs](https://docs.ollama.com/capabilities/structured-outputs)
- llama.cpp: GBNF grammars, plus a `json_schema` body field or `response_format` on llama-server, or `-j`/`--json` on the CLI. "The schema constrains output only. It isn't added to the prompt". Unsupported schema features "are skipped silently". Nested `$ref` is broken. `minimum`/`maximum` work for integers only. — [llama.cpp grammars README](https://github.com/ggml-org/llama.cpp/blob/master/grammars/README.md)
- Ollama on Windows needs Windows 10 22H2+ and NVIDIA driver 551.61+. "The Ollama install does not require Administrator". It runs in the background, serves its API at `http://localhost:11434`, and stores models in `%HOMEPATH%\.ollama` (override with `OLLAMA_MODELS`). — [Ollama Windows](https://docs.ollama.com/windows)

### Inferences
- **Fit for Sentinel triage:** Qwen3.5 4B (or Phi-4-mini) for fast enum labelling, near-duplicate grouping hints and one-line summaries, with an explicit `num_ctx` of about 8-16K. Use Qwen3.5 9B / Qwen3 8B when a richer summary is needed. Gemma4 12b (7.7-8.0 GB) is likely too tight for 8 GB VRAM once context is added.
- **Rough timing:** generating about 1,000 output tokens at about 30 tok/s is about 30-35 s per summary. This is arithmetic from the cited tok/s, not measured. Prompt processing of a long report adds time.
- 16 GB system RAM means partial CPU offload of larger models is possible but slow. Stick to models that fit fully in VRAM.
- Cost in money: $0 per call, plus electricity. Cost in effort: an extra install (Ollama or LM Studio), roughly 4-8 GB model downloads, and GPU contention with Godot/Blender work on the same 8 GB card.
- Quality limits: small models are good at "which bucket is this?" and poor at "write a reliable multi-step plan across 200 findings". They are best as a pre-filter that shrinks what goes to Claude.

### Gaps
- No primary benchmark (llama.cpp or official) was found for RTX 4060 tok/s or prompt-processing speed on Qwen3.5 9B / Gemma 4. The figures above are from third-party guides.
- No measured VRAM cost of 16K/32K context (KV cache) for these models on 8 GB.
- LM Studio was not researched separately.

---

## Q5. Anthropic API pricing (Oct 2026): per-million-token prices, prompt caching, batch

### Takeaway
Current API prices per million tokens (input/output): **Haiku 5.5 $0.10/$0.50** (prompts up to 100K), **Sonnet 5.5 $2/$10**, **Opus 5.5 $4/$20**, **Fable 5.1 $10/$50**. Batch is 50% off. Cache reads are 0.05x on Sonnet/Opus 5.5. For a 20K-token report and a 2K-token plan, a call costs about **$0.003 (Haiku 5.5), $0.06 (Sonnet 5.5) or $0.12 (Opus 5.5)**. At those prices, R4 is cheap enough that the case for a local model is privacy, offline use and independence, not cost.

### Cited Findings
- Price table, USD per million tokens (input / 5m cache write / 1h cache write / cache hit / output) — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing):
  - Claude Fable 5.1: $10 / $12.50 / $20 / $0.25 / $50
  - Claude Opus 5.5: $4 / $5 / $8 / $0.20 / $20
  - Claude Sonnet 5.5: $2 / $2.50 / $4 / $0.10 / $10
  - Claude Haiku 5.5 (prompts ≤100K): $0.10 / $0.125 / $0.20 / $0.01 / $0.50
  - Claude Haiku 5.5 (prompts >100K): $0.50 / $0.625 / $1 / $0.05 / $2.50
  - Older models for reference: Opus 5 $5/$25; Sonnet 5 $2/$10; Sonnet 4.6 $3/$15; Haiku 4.5 $1/$5
- Batch API is 50% off: Opus 5.5 $2/$10, Sonnet 5.5 $1/$5, Haiku 5.5 $0.05/$0.25 (≤100K). Caching multipliers stack with batch. — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- Caching: 5-minute write is 1.25x and 1-hour write is 2x base input. A cache hit is 0.1x normally, 0.05x on Opus 5.5/Sonnet 5.5, and 0.025x on Fable 5.1. — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- On Claude 4.6+ (except Haiku 5.5) the full 1M context is billed at standard rates. — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing)
- "Claude 4.7+ ... produce approximately 30% more tokens for the same text" (newer tokenizer). — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing); [Token counting](https://platform.claude.com/docs/en/build-with-claude/token-counting)
- The token counting endpoint (`client.messages.count_tokens`) "is free to use" but rate-limited. The count is an estimate. — [Token counting](https://platform.claude.com/docs/en/build-with-claude/token-counting)

### Inferences
- Worked estimates, using the per-MTok prices above and an assumed 20K input + 2K output per report (the assumption is mine):
  - Haiku 5.5: 20K × $0.10 + 2K × $0.50 = $0.002 + $0.001 = **$0.003**.
  - Sonnet 5.5: $0.04 + $0.02 = **$0.06**.
  - Opus 5.5: $0.08 + $0.04 = **$0.12**.
  - Fable 5.1: $0.20 + $0.10 = **$0.30**.
  - Daily for 30 days: about $0.09 / $1.80 / $3.60 / $9.00. Batch halves these if same-day latency is acceptable.
- A cheap/expensive tiering falls out naturally:
  - Haiku 5.5 for triage and grouping (costs in the same "near-zero" range as local).
  - Sonnet 5.5 for the actual plan.
  - Opus 5.5 / Fable only for rare deep reviews.
- R4 requires a separate Console account with prepaid credits. It is outside the Max plan, so there is a separate bill. Set a spend cap in the Console and `--max-budget-usd` in the CLI.

### Gaps
- No Console spend-limit or rate-limit tier details were fetched for a new individual API account.

---

## Q6. Patterns for a deterministic tool handing a compact report to an LLM: token budgeting, hierarchical summaries, structured output back

### Takeaway
Have Sentinel do the deterministic work: hashing, dedupe, counts, rule hits and diffs. It then sends a **budgeted, hierarchical digest**: top-level counts, then grouped findings, then a few evidence excerpts wrapped in XML tags. It asks for the plan back as **schema-constrained JSON**: the API's `output_config.format`, the CLI's `--json-schema`, or Ollama's `format` / llama.cpp's `json_schema`. Measure tokens before sending (free `count_tokens`), and validate the JSON on return.

### Cited Findings
- Long-context tips for 20K+ token inputs: "Place your long documents and inputs near the top of your prompt, above your query". "Queries at the end can improve response quality by up to 30 percent in tests". Wrap each document in `<document>` with `<document_content>` and `<source>` subtags. "Ask Claude to quote relevant parts of the documents first". — [Long-context tips](https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/long-context-tips)
- API structured outputs "guarantee schema-compliant responses through constrained decoding" via `output_config.format: {type: "json_schema", schema: ...}`. Older `output_format` is deprecated. Supported on Haiku/Sonnet/Opus 4.5+ and 5.x, Fable and Mythos. — [Structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs)
- Schema limits:
  - Supported: `additionalProperties` must be `false`; `minItems` only 0/1.
  - Unsupported: recursive schemas, `minimum`/`maximum`, `minLength`/`maxLength`.
  - Complexity caps: 20 strict tools, 24 optional params, 16 union-typed params.
  - Edge cases: `stop_reason: "refusal"` or `"max_tokens"` can yield non-conforming output. Enum values may differ in capitalisation, so compare case-insensitively. — [Structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs)
- CLI equivalent: `--output-format json --json-schema` puts the result in `structured_output`. — [Headless](https://code.claude.com/docs/en/headless)
- Local equivalents: Ollama `format` with a JSON schema (also put the schema in the prompt, use temperature 0). llama.cpp `json_schema`/`response_format` is not shown to the model and silently skips unsupported features. — [Ollama structured outputs](https://docs.ollama.com/capabilities/structured-outputs); [llama.cpp grammars](https://github.com/ggml-org/llama.cpp/blob/master/grammars/README.md)
- Token counting is free. Recount against the target model because of the newer tokenizer. — [Token counting](https://platform.claude.com/docs/en/build-with-claude/token-counting)
- The CLI JSON result includes `total_cost_usd` and usage. `--max-budget-usd` and `--max-turns` cap runs. — [Headless](https://code.claude.com/docs/en/headless); [CLI reference](https://code.claude.com/docs/en/cli-reference)
- Map-reduce summarisation (summarise chunks, then summarise the summaries) is a documented pattern in LangChain. This is cited from the search result title only; the page was not fetched. — [LangChain map-reduce](https://python.langchain.com/docs/how_to/summarize_map_reduce)

### Inferences
- **Suggested report layout** (Sentinel to brain), stacked so the stable part caches:
  - `<context>` holds the static role, the rules and the plan schema description. This part stays identical across runs, so it can use prompt caching on R4.
  - `<summary>` holds deterministic counts by category and severity.
  - `<findings>` holds grouped items (id, path, kind, rule, short evidence), capped at N per group with "+K more".
  - `<excerpts>` holds only the few raw snippets needed, each tagged `untrusted="true"`.
  - The question comes last.
- **Budget rule:** set a hard token budget per route (for example 8-16K for a local 4-9B model, 20-50K for Claude). If the digest exceeds it, Sentinel collapses the lowest-severity groups to counts. Do this deterministically, not with the LLM.
- **Hierarchy:** the local model (R3) or Haiku labels and groups (the "map" step). Claude (R2/R4/R1) plans over the grouped digest (the "reduce" step). This is the cheapest-proof combination.
- **Plan schema** (output): `{plan_id, items:[{finding_ids[], action_enum, rationale, risk_enum, needs_human:true}], open_questions[]}`. Keep action as an enum the judge plug-in understands. The brain *proposes*; the human judge slot still *decides*. Validate with the same Pydantic model on return, and reject on mismatch.

### Gaps
- No Anthropic-specific guidance was found on optimal digest size for planning quality. The 20K+ guidance is about placement, not size.

---

## Overall comparison of the four routes (synthesis for the objective)

### Takeaway
- **Cheapest proof:** R1 (paste into a plain chat). It costs nothing extra, needs no setup, and keeps a human in the loop by design.
- **Best automated:** R2 (`claude -p` on the Max login, with no tools, the report on stdin, and a JSON schema). It is "free" within the Max pool but shares that pool and depends on terms that changed and were paused in June 2026.
- **Cheapest always-on pre-filter:** R3 (local 4-9B). It costs $0 per call but needs a GPU and setup, and its planning quality is weak.
- **Most predictable and portable:** R4 (API key). Pennies per run, separate billing, best structured-output guarantees.
- **Recommended combination:** R3 or Haiku for triage, then R2 (or R4 as a fallback) for plans, with R1 always available.

### Cited Findings
- R1, chat: Max 20x gives "at least 900" short messages per 5 hours, shared with Claude Code. The chat context window is 200K. — [Support: Max plan usage](https://support.claude.com/en/articles/11014257-about-claude-s-max-plan-usage)
- R2, `claude -p`: uses subscription limits (June 15, 2026 update). Native Windows has no sandbox. Read-only depends on tool flags. — [Support 15036540](https://support.claude.com/en/articles/15036540); [Setup](https://code.claude.com/docs/en/setup); [Permissions](https://code.claude.com/docs/en/permissions)
- R3, local: Qwen3 8B Q4_K_M about 25-40 tok/s on 8 GB (third-party). Ollama installs without admin and serves on localhost. — [LLMHardware](https://llmhardware.io/guides/best-llms-to-run-locally); [Ollama Windows](https://docs.ollama.com/windows)
- R4, API: Haiku 5.5 $0.10/$0.50, Sonnet 5.5 $2/$10, Opus 5.5 $4/$20 per MTok. Batch is -50%. Structured outputs use constrained decoding. — [Pricing](https://platform.claude.com/docs/en/about-claude/pricing); [Structured outputs](https://platform.claude.com/docs/en/build-with-claude/structured-outputs)

### Inferences

**Comparison table.** Cells are inferred from the cited findings above.

| | R1 Paste to chat | R2 `claude -p` on Max | R3 Local model | R4 API key |
|---|---|---|---|---|
| Plan quality | Highest (Opus/Fable) | Highest | Low-medium (triage only) | Highest; model chosen per call |
| Money per run | $0 extra | $0 extra (Max pool) | $0 (electricity) | ~$0.003 Haiku to ~$0.12 Opus per 20K-token report |
| Limits | Shared 5-hour/weekly Max pool | Same shared pool; terms in flux | GPU/VRAM; ~8-16K usable context | Console spend/rate tiers |
| Setup on Windows | None | Install Claude Code; plug-in spawns process; scrub API-key env; test flags | Install Ollama/LM Studio; download 3-8 GB model; GPU shared with Godot/Blender | Console account + key; store key securely |
| Automation | Manual | Full | Full | Full |
| Read-only safety | Strong if the chat has no device connectors | Strong only with `--tools ""` or Read-only tools, `dontAsk`, empty cwd, no plugins/mods | Strongest (no tools at all; localhost) | Strong; only Sentinel's own code acts |
| Prompt-injection impact | Can mislead; human reads it | Can mislead; can't act if tool-less | Can mislead labels | Can mislead; can't act |
| Lock-in | Low | Medium (Claude Code CLI + subscription terms) | Low (open weights; OpenAI-compatible APIs) | Low-medium (Anthropic API; schema portable) |

**Order to try, from cheapest proof up:**
1. R1 by hand for a week, to learn what a good plan looks like.
2. R2 with `--tools ""`, stdin and `--json-schema` behind the tool slot.
3. Add an R3 pre-filter only if reports get large or the Max pool feels tight.
4. Keep R4 as a config-switch fallback for if subscription `-p` terms change.

Flag to owner: R2 and R4 use the *same* CLI. The only difference is the credential, so building R2 makes R4 nearly free to add later.

### Gaps
- No measurement was found of how many Max-pool "prompts" a typical Sentinel `-p` call consumes. Track it via `/status` or the usage page during a trial week.
