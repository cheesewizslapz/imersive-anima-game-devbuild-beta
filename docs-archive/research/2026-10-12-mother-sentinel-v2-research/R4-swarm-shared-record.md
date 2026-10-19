# R4: Mother + scoped children on one shared record (Evidence Map v1)

Checked 2026-10-11. Nothing installed or run. Strength: (1) our code, (2) official, (3) several agree, (4) reasoning, (5) weak proxy.

## Question
What proven designs let one coordinator run many narrow workers that write to one shared record safely (no clobbering, no permission creep, auditable), and which fit a single-PC, standard-library Python program?

## Bottom line + what I'd do
**One writer.** Only Mother appends to the shared log. Each child writes only its own outbox file; Mother checks, de-duplicates and copies accepted findings in. Every line is an **event** (something that happened) and is never edited; a status change is a new line. Each child gets a **manifest** (a written permission slip) that can only be narrower than Mother's own config, and Mother rejects anything outside it. Stay on JSONL now; SQLite is an optional later swap, not a rewrite. Fairly sure on the shape; unsure on Windows file-locking details, which the design avoids needing.

## Evidence for (strongest first)
1. **Single writer is how proven logs avoid clobbering.** SQLite WAL: "there can only be one writer at a time", while "readers do not block writers" [2] (2). An Erlang supervisor "is responsible for starting, stopping, and monitoring its child processes" [8] (2). Supports.
2. **Many writers appending on Windows is not documented as safe.** The C runtime's `_O_APPEND` "Moves the file pointer to the end of the file before every write operation" [10] (2): move, then write, two steps, so two processes can collide (4). `msvcrt.locking` blocking mode gives up after 10 tries, 1 second apart [1] (2). Supports one writer.
3. **Append-only events = audit trail + rebuildable state.** "Capture all changes to an application state as a sequence of events"; state can be thrown away and rebuilt by replaying them [5] (2, 2005 draft). Supports.
4. **Frameworks agree: boss keeps control, children get a tool list and caps** (3). OpenAI Agents SDK: a manager "keeps control", and "orchestrating via code makes tasks more deterministic and predictable" [4]. Claude Code subagents get `tools`, `disallowedTools`, `maxTurns`, a fresh context, and return a summary [3]. CrewAI agents default to no tools, `allow_delegation` False, `max_iter` 20, `max_retry_limit` 2 [9]. Supports a code-driven Mother.
5. **Capabilities narrow, never widen.** A capability is "a communicable, unforgeable token of authority"; a holder may pass on "a less-privileged version" [11] (5, encyclopedia; agrees with item 4). Supports manifests.
6. **Stable fingerprints stop duplicates.** GitHub "uses fingerprints to match results across various runs", needs the same `ruleId` and a consistent file path, and without fingerprints "users may see duplicate alerts" [7] (2). Supports.
7. **Blackboard**: specialists post "partial solutions" to "a shared repository" under a "control shell" [6] (5). Qualifies: right shape, silent on safe writes.

## Evidence against
- **Fail-open defaults exist in real frameworks.** Claude Code: omit `tools` and the subagent "Inherits every tool available to subagents"; if the parent runs in bypass/auto mode the child's `permissionMode` is ignored; nesting allowed three layers deep by default [3] (2). Lesson: missing manifest field = deny.
- CrewAI `max_execution_time` has no default [9]: caps are opt-in there.
- **Killing a child is messy.** On Windows `terminate()` skips finally clauses, descendants "simply become orphaned", a child using a queue or lock can corrupt it or deadlock others, and unflushed queue items can deadlock `join()` [12] (2). So children must hold nothing shared.
- **Event sourcing costs** [5]: slow full rebuilds, code changes break replay, replay re-fires outside effects (for us: popups).
- **SQLite WAL**: with an always-active reader (say, a live widget) "the WAL file will grow without bound"; `synchronous=NORMAL` can lose recent writes on power cut [2] (2).
- **A JSON manifest is not unforgeable.** Children run as the same Windows user, so the OS won't stop one reading outside its roots (4): a promise plus Mother's check, not a wall.

## Fine print: our code (sentinel.py v0.1) (1)
- Already one writer: one process appends (lines 275-291).
- IDs come from a counter in state.json (281-283): only safe with one writer.
- Fingerprint = check + evidence + summary (234-236): no lane, includes line numbers, and the facts summary includes "newest file" (209-210), so the same conflict is re-raised when any file changes.
- state.json/index.json are rewritten in place (307-310). A crash mid-write makes `load_json` return the default (49-50), wiping known fingerprints, so every finding is re-logged.
- `status: "open"` is frozen into each line (288); real decisions live in decisions.json.
- STOP file is already checked per file (118, 255); children can reuse it.

## Unknowns + how to find out
- Do two Windows processes appending small lines actually tear? I don't know. Local test: 2 processes × 10,000 lines, count broken lines (experiment-judge).
- Does CPython's `open(..., "a")` on Windows use `_O_APPEND`? Likely; not checked. Read CPython `Modules/_io/fileio.c`.
- Is `os.replace` atomic on Windows? Does a widget holding the log open block Mother's append? Not checked; Python `os` docs + same local test.
- Are `msvcrt.locking` locks mandatory or advisory? The page doesn't say [1].
- GitHub doesn't say how `primaryLocationLineHash` is computed [7].
- LangGraph's supervisor and tool scoping: not fetched (cap). OS-enforced child limits (separate user, restricted token): not researched.

## How sure
Fairly sure on the shape: three vendors and two long-lived systems agree. Unsure on Windows file details, which one writer avoids.

## Recommendation for Mother Sentinel
**Record design v2** (one JSON line per event, `schema_version: 2`): `schema_version, event_id` (run_id + sequence), `ts, kind` (`finding | status | run`), `lane, child_id, run_id, manifest_hash, check, check_version, code_version, model, tier, finding_id` (Mother assigns), `fingerprint, fp_version, status, evidence, summary, decided_by`.
- Status changes are new `status` events pointing at `finding_id`; current state = last event per finding.
- Readers ignore unknown fields and fill missing ones by version; v1 lines (no `kind`) read as `finding`. Never rename or reuse a field.
- Fingerprint = hash of lane, check, root, path and trimmed line text; no line number, no summary (4). Bump `fp_version` if the recipe changes.
- One file per month, e.g. `sentinel-log-2026-10.jsonl`.

**Child manifest fields:** `child_id, lane, manifest_version, issued_by: "mother", issued_at, expires_at, read_roots` (subset of Mother's), `deny_extra` (may only add), `checks` (name + version allowlist), `tier_cap` (`log` unless Mother grants `ping`), `limits` (max_seconds, max_files, max_file_bytes, max_findings, each ≤ Mother's), `network: false, may_spawn: false, model` (`none` or a named local model), `outbox`. Missing field = deny. Its hash rides on every event.

**Write rule:** only Mother writes the shared log. A child writes only `outbox/<child_id>/<run_id>.jsonl` (one writer per file). After the child exits, Mother drops any finding whose check isn't in the manifest or whose path is outside `read_roots` (logging a `run` event saying so), dedupes by fingerprint, assigns `finding_id`, appends. State files: write temp then replace; rebuild fingerprints from the log on start. A non-blocking `msvcrt.locking` lock file stops two Mothers running.

**Supervision rule:** one process per child, no grandchildren. `join(max_seconds)`; on timeout drop `STOP-<lane>`, wait a grace period, then `terminate()`. Retry abnormal exits once per sweep; 3 failures in 24 hours quarantines the lane until Tyler clears it (Erlang-style restart cap [8]). Mother checks global `STOP` before each spawn; children check it per file. Every start, stop, kill and reject is a `run` event. Replay never fires popups.

**Live view:** the page remembers its byte offset, polls file size every few seconds, reads only new bytes, keeps a half line for next time, resets if the file shrinks or rolls (4). No extra writer.

**Cheap vs Expensive**
- Cheap (do this): JSONL, outbox files, child processes, manifest + Mother's check. Standard library, free, readable in Notepad.
- Middle (later, if the widget needs queries): built-in `sqlite3` in WAL mode. Still one writer; watch WAL growth with an always-open reader.
- Expensive (skip): OS-sandboxed children, message brokers, agent frameworks. More parts; frameworks still run children as the same user.

**Lock-in line:** the event shape, the `event_id`/`finding_id` scheme and the fingerprint recipe are the hard-to-change parts; Fowler notes event sourcing is hard to retrofit [5]. Get them right in v2. JSONL to SQLite later is a simple import loop if every line carries `event_id` and `schema_version`.

## Sources (all checked 2026-10-11)
1. Python 3.15 docs, msvcrt, `locking` (page updated 2026-10-12 UTC): https://docs.python.org/3/library/msvcrt.html
2. SQLite, Write-Ahead Logging §1, §2.2, §2.3, §6 (updated 2026-08-25): https://www.sqlite.org/wal.html
3. Claude Code docs, Subagents: frontmatter table, nesting, permission modes (undated; first 100k chars read): https://code.claude.com/docs/en/sub-agents
4. OpenAI Agents SDK, Multi-agent orchestration (undated): https://openai.github.io/openai-agents-python/multi_agent/
5. Martin Fowler, Event Sourcing (2005-12-12, unfinished draft): https://martinfowler.com/eaaDev/EventSourcing.html
6. Wikipedia, Blackboard system (edit date not seen): https://en.wikipedia.org/wiki/Blackboard_system
7. GitHub Docs, SARIF support for code scanning: fingerprints, ruleId (undated): https://docs.github.com/en/code-security/code-scanning/integrating-with-code-scanning/sarif-support-for-code-scanning
8. Erlang/OTP 29.1.1, Supervisor Behaviour: strategies, restart intensity, shutdown: https://www.erlang.org/doc/system/sup_princ.html
9. CrewAI docs, Agents: attributes (undated): https://docs.crewai.com/en/concepts/agents
10. Microsoft Learn, `_open, _wopen`, oflag table (updated 2025-08-11): https://learn.microsoft.com/en-us/cpp/c-runtime-library/reference/open-wopen
11. Wikipedia, Capability-based security (edit date not seen): https://en.wikipedia.org/wiki/Capability-based_security
12. Python 3.15 docs, multiprocessing: start methods, `join`, `terminate`, Queue caveats: https://docs.python.org/3/library/multiprocessing.html
13. Our code: /home/claude/ms/mother-sentinel/sentinel.py v0.1 (lines cited)
