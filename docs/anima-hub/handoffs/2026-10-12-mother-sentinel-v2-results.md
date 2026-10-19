# Mother Sentinel v2: results

Written Oct 12, 2026, about 7:30 am Saskatchewan time, by Claude (lead of the "mother-sentinel" session). Follows `ideas/2026-10-12-mother-sentinel-v2-plan.md` and the v1 results (`handoffs/2026-10-11-mother-sentinel-v1-results.md`).
Status ladder: **Built, reviewed, fixed, tested on the PC's Linux side, run once for real through the link.** Not yet run natively on Windows (that is Tyler's first double-click). Not scheduled. No popup seen yet.

## Where she lives on the PC
- Code: `C:\LocalStudio\Tools\mother-sentinel-v2\` (kernel, 8 built-in plug-ins, tests, docs, `owner-template\`, `RUN-SENTINEL.cmd`, `STOP-SENTINEL.cmd`, `OWNER.cmd`, `INSTALL-TASK.cmd`). It is named `-v2` until the first native run passes; then it becomes `Tools\mother-sentinel`.
- Owner files (hers to read, never to write): `C:\LocalStudio\Sentinel-Owner\` (config.json with both roots, ping-list.json, allow-list.json, decisions.jsonl, plugins\). Already in place, copied from the template.
- Her data (her only write zone): `C:\LocalStudio\Sentinel-Data\` (log\sentinel-log.jsonl, findings.md, findings-all.md, status.json, events\, index.sqlite, plugin-data\, salt.bin).
- v1 moved aside, untouched: code `Tools\mother-sentinel-v1\`, data `Sentinel-Data-v1\` (its 1,597 findings are history there).

## Meet her (first native run)
Double-click `C:\LocalStudio\Tools\mother-sentinel-v2\RUN-SENTINEL.cmd`. It runs one read-only sweep of both roots, prints one plain line, and opens `findings.md`. Expect the first list to be long (every v1 finding comes back once with a new id) and two secret pings. `STOP-SENTINEL.cmd` stops her. `OWNER.cmd dismiss F-000123` records a decision.

## Done, and how it was checked
- **Research:** 8 evidence maps + 1 architecture design (9 Opus agents), saved under `research/2026-10-12-mother-sentinel-v2-research/`. Tyler said yes to route A and to taking the web findings.
- **Build:** 8 builder agents, then the lead integrated (3 kernel gaps), then 2 reviewers that did not write the code, then 2 fixer agents, then the lead's last 4 fixes. 242 tests, all green on Python 3.13 (workspace); 241 of 242 on the PC's Linux side (Python 3.10; the one failure is `doctor` saying "needs Python 3.12", which is right there and will not happen natively).
- **What the tests prove:** the four checks on planted cases; secrets never stored (fake keys searched for in every data file: none); no write outside her data folder (a recording audit hook over a full sweep); no network; owner and watched folders byte-identical before and after; 19 fake plug-ins that overstep are refused or blocked; STOP halts within one item and never pops; crashes after a log write do not duplicate ids; the kernel read gate agrees with the walk's deny list on 44 paths; the getattr trick is refused; a plug-in with `read []` reads nothing.
- **Real run through the link (Linux side, slow mount):** S-0008 finished uncapped in 93 s: 3,962 files seen, 517 open findings (v1 had 1,597 for a similar scope). Secrets: 2 pings in one OneDrive note. One is the prose line that mentions a key header (false alarm, dismiss it). The other, **F-000519**, is a UUID-shaped key that appears at lines 756, 804, 889 and 2198 of `OneDrive\Documents\claude and other info\...GMGN OpenAPI read-only setup.txt`: Tyler should open it and, if the key is live, rotate it. Her data holds no copy of it (checked: zero UUID-shaped strings in any data file).
- **Reviews:** security review: safe to run natively, two hardening items (both applied: SQLite temp files in memory; `.docker` on the deny list; the in-process cap gap is documented as `hung_check`). Code review: 3 must-fix (starter files, read gate, crash-safe index) all fixed; 16 should-fix applied (speed, caps, error attribution, clearing TRIPPED, one log lock, notified-only-if-shown, sweep ids, decision ids, salt, scan hardening, event data limits, task time limit); 26 doc mismatches fixed.

## Not done / differences
- Not run natively on Windows yet: popup, below-normal priority, msvcrt lock, PERSIST journal, `timeout` in STOP, Task Scheduler XML acceptance. Tyler's first double-click is that test.
- The schedule is not created. `INSTALL-TASK.cmd` writes the XML and prints the two commands; creating the task is Tyler's call.
- Local Git history for her code: not made (Tyler has not said yes).
- The secret/seed name rule is narrower than the contract's first wording: whole-word `secret(s)`/`seed(s)`, seed phrase/words, recovery phrase/words/codes, secret/private/api key, plus any name holding password, passwd, credential, wallet or mnemonic. `secrets-plan.md` would be read; `secrets.json` would not. Contract and CONFIG.md now say this.
- The audit hook does not refuse reads or imports while plug-in code runs (a determined in-process plug-in could dodge the scan). Plug-ins only load from the hash-locked allow-list, so this is a known limit, not a hole in v2's shipped state.
- The facts check's "partial sweep" flag now comes from the kernel; its "low confidence" marking on partial sweeps is untested on real data.
- Plan usage: heavy. 9 research + 8 build + 2 review + 2 fix agents, mostly Opus; the lead session ran about 10 hours wall-clock including a 5.8-hour fixer run.

## Questions for Tyler
1. Rotate the key found at F-000519? (Open the file; her log has only the file and line numbers.)
2. Rename `mother-sentinel-v2` to `mother-sentinel` after the first native run passes?
3. Create the 6-hour task (disabled) now, or wait a few manual runs?
4. Start a local Git history for her code?
5. Next phases, in the order you set: widget app, activity page, orbs, then voice and look. First plumbing-side candidates: the local judge model (shadow mode, llama.cpp CPU zip, Qwen 1.5B class) and the rule-file plug-ins.
