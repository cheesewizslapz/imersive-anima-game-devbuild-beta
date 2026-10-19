# R8 Evidence Map: safety rules for a self-running local agent with wide read access (v1)

Researcher R8, checked 2026-10-11, 12 of 12 web fetches. Strength: (1) we checked it, (2) official source, (3) independent sources agree, (4) reasoning, (5) weak proxy, (6) claim.

## Question
What do the best current sources call must-have safeguards for an autonomous local agent with broad file access and plug-ins, and which apply at each Mother Sentinel stage?

## Bottom line + what I'd do
- Most-agreed rule: one session must never combine (a) reading untrusted content, (b) private data, and (c) power to change things or send things out. Sentinel has (a) and (b) by design, so (c) stays behind a human gate written in code [7][8][9]. "Unrestricted reading" fits the sources; "unrestricted acting" does not ("least agency") [3].
- Prompt injection (text in a file that tries to give the model orders) can't be fully blocked; every source says so [2][7][9]. Marking file text as data is a speed bump. The wall: the model has no tools and plain code checks its output.
- What I'd do: keep v1, fix three small gaps now, add hash-pinned plug-ins and a circuit breaker before the schedule, and make "she can't edit her own rules" a Windows permission lock before actions.

## Evidence for (strongest first)
1. (2) OWASP LLM06: causes are "excessive functionality", "permissions", "autonomy". Fixes: minimal extensions, no "open-ended extensions", human approval for "high-impact actions", "Complete mediation" (code decides, not the model); logs and rate limits limit damage [1].
2. (2) OWASP LLM01: injection arrives via "websites or files"; "Separate and clearly denote untrusted content", check outputs with "deterministic code", least privilege [2].
3. (2) OWASP Agentic Top 10: "Pin ... by content hash", "auto-reject unsigned or unverified" (p.20); "Ban eval" (p.22); block "re-ingestion of an agent's own generated outputs" (p.25); reject "unrecognized schemas" (p.28); "circuit breakers", "tamper-evident, time-stamped logs" (p.32); "kill-switches" (p.37); fail closed on ambiguous tool choice (pp.13-14) [3].
4. (2) Anthropic: Claude Code "has read-only permissions by default", asks approval before actions that "modify code or systems"; humans "can stop Claude whenever they want" [6].
5. (2) Microsoft: spotlighting ("delimiting, datamarking, and encoding"), then "deterministically block the security impact"; "deterministic defenses are preferable" [7].
6. (3) Meta's "Rule of Two" and Willison's "lethal trifecta" reach the same three-part rule independently [8][9].
7. (2) OWASP Logging: secrets "removed, masked, sanitized, hashed, or encrypted"; "Build in tamper detection"; strip line breaks to stop fake log lines [5].
8. (1) v1 code today: STOP checked every file; missing config = exit; time, count and size caps; secrets logged as file and line only. Already covers much of this.

## Evidence against
- (3) No complete injection fix: "unclear if there are fool-proof methods" [2]; "inherent risk" [7]; "95% is very much a failing grade" [9]; prompt labels are not "an enforcement boundary" [4].
- (2) Human approval wears out: background jobs are where it is "disruptive or ineffective" [8]; over-trust is ASI09 [3]. So scheduled runs must rely on missing powers, not popups.
- (2) OWASP Logging says log failures should "not prevent the application from otherwise running" [5]. My read: a read-only sweep may carry on; an unlogged action must not happen.
- (4) Many agentic fixes (mutual authentication, signed agent messages) target networked multi-user systems; on one PC, scale them down.
- (2) "The right balance ... varies dramatically" [6]: no universal checklist.

## Fine print
- Reading can still leave a mark: unless disabled, NTFS updates "Last Access Time", written to disk within an hour [10]. Harmless.
- (4) She runs as Tyler's Windows user, so "read-only" is a code promise, not a lock. Her STOP file, ping list and decisions.json sit in her own writable folder.
- (4) A hash chain (each log line carries a fingerprint of the previous one) catches edits only if the latest fingerprint is also kept where she can't write; otherwise the whole chain can be rebuilt. Classic paper [11]; abstract not checked.
- (4) Plain SHA-256 of a short secret can be guessed by trial; use HMAC (hash plus a private local key) if a secret fingerprint is ever needed. v1 never hashes values: fine.
- (1) v1 skips her data folder by exact path, not ignoring case; Windows ignores case. A differently spelled config could make her read her own log.
- (4) Python can't sandbox code inside one program: a code plug-in has all her powers.

## Unknowns + how to find out
- Does Python 3.12's folder walk follow Windows junctions (folder shortcuts like "Application Data")? I don't know. Test read-only on the PC before the user folder becomes a root.
- Does Python's file open block other apps renaming or deleting during a read? Not checked; v1 keeps files open briefly.
- Microsoft agent-permission docs beyond MSRC, Claude Code permission docs, Fowler's circuit breaker: not fetched (cap).
- Steps for a separate low-rights Windows account: not checked.

## How sure
Fairly sure on the core rules: several official sources agree. Less sure on Windows details, which are reasoning.

## Recommendation for Mother Sentinel

**Now (read-only sweeps)**
- Ignore case and resolve shortcuts before the data-folder skip: stops self-reading [3 p.25].
- Always exclude her code and data folders from roots: same.
- Add AppData, .ssh, browser and system folders to the skip list before the user folder is a root: fail closed.
- One write gate refusing paths outside her data folder, plus a test that searches for delete and rename calls: makes read-only checkable [1].
- Hash-chain log lines in pure Python; print the latest hash in each report: tamper detection [3][5].
- Log write fails = sweep stops: the log is her output.
- Keep: per-file STOP, missing config = exit, caps, file-and-line secrets.

**With plug-ins and schedule**
- Plug-ins as rule files first (patterns, fact keys); code plug-ins by exception: rule files can't run code.
- Owner-only allow-list (name, SHA-256, lanes); wrong hash = not loaded; no auto-update; Tyler reviews first [3 p.20].
- Circuit breaker: 3 errors = plug-in disabled; too many per sweep = TRIPPED flag, stop until Tyler resets [3 p.32].
- Tyler makes the schedule in Task Scheduler; she has no code path to edit tasks: self-scheduling is a rogue-agent pattern [3 p.37].
- Startup check of her code and config hashes against Tyler's list; mismatch = refuse to run: no silent self-change.

**With children and local model**
- Each child gets a permission slip (roots, caps, may-ping) and nothing else; no grandchildren: least privilege [3 p.17].
- Children check the same STOP every file; stopping the parent stops all: one kill switch [3 p.37].
- Children write only their lane file; parent rejects off-format output [3 p.28].
- Model input: rules first, file text in a marked, encoded block labelled data: spotlighting [7].
- Model has no tools or network; answers in a fixed format code checks; else "needs human": Rule of Two [8][2].
- Never feed her own log back as trusted memory [3 p.25].
- Popups show path and line, never model wording: injected text could steer Tyler [3].

**With actions ("make a note / run this tool")**
- Commands only from Tyler's channel; text in a scanned file is never a command [9].
- Notes only in her data folder; tools from a fixed allow-list with fixed arguments, no shell, no eval [1][3].
- Anything outside her data folder needs Tyler's yes, enforced in code, backup first [1][6].
- Rate cap per action; no log = no action [1].
- Rule files and STOP move to a folder she can read but not write: the gate becomes a lock.

**Cheap vs expensive.** Cheap ($0, hours): all of the above in pure Python under Tyler's user. Expensive (setup, friction): a separate low-rights Windows user for her, read-only on roots, writing only to Sentinel-Data, code plug-ins in separate processes. Cheap now; expensive before actions.

**Lock-in.** Settle the log-line format (with prev-hash) and the plug-in manifest now; changing either later breaks the chain and every plug-in.

## Sources (all checked 2026-10-11)
1. OWASP, LLM06:2025 Excessive Agency, 2025-05-05. https://genai.owasp.org/llmrisk/llm062025-excessive-agency/
2. OWASP, LLM01:2025 Prompt Injection, 2025-04-17. https://genai.owasp.org/llmrisk/llm01-prompt-injection/
3. OWASP, Top 10 for Agentic Applications 2026, 2025-12-09 (PDF pages cited). https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications-for-2026/
4. OWASP, LLM Prompt Injection Prevention Cheat Sheet, Structured Prompts (undated). https://cheatsheetseries.owasp.org/cheatsheets/LLM_Prompt_Injection_Prevention_Cheat_Sheet.html
5. OWASP, Logging Cheat Sheet, Data to exclude; Protection; Verification (undated). https://cheatsheetseries.owasp.org/cheatsheets/Logging_Cheat_Sheet.html
6. Anthropic, Our framework for developing safe and trustworthy agents, 2025-08-04. https://www.anthropic.com/news/our-framework-for-developing-safe-and-trustworthy-agents
7. Microsoft MSRC, How Microsoft defends against indirect prompt injection attacks, 2025-07-29. https://www.microsoft.com/msrc/blog/2025/07/how-microsoft-defends-against-indirect-prompt-injection-attacks
8. Meta AI, Agents Rule of Two, 2025-10-31. https://ai.meta.com/blog/practical-ai-agent-security/
9. Simon Willison, The lethal trifecta for AI agents, 2025-06-16. https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/
10. Microsoft Learn, fsutil behavior (disablelastaccess), updated 2023-02-03. https://learn.microsoft.com/windows-server/administration/windows-commands/fsutil-behavior
11. Crosby & Wallach, Efficient Data Structures for Tamper-Evident Logging, USENIX Security 2009 (title page only). https://www.usenix.org/conference/usenixsecurity09/technical-sessions/presentation/efficient-data-structures-tamper-evident
