# Mother Sentinel v2 — read-only security review (RV1)

Reviewer: RV1 (independent; did not write this code). Date 2026-10-12. Read-only, no web, no installs.
Scope: everything under `/home/claude/ms/v2/mother-sentinel/`, against `CONTRACT.md` and research `R8-agent-safety.md`.
All 185 tests pass here (`python -I -m unittest discover -s tests`), 1 skipped (Tcl notifier — tkinter absent on this box).

## Verdict

**SAFE TO RUN NATIVELY: YES** — with his whole user folder as a read root. No CRITICAL or HIGH finding. No path was found by which, during a normal or scheduled sweep, she can write outside her data folder, reach the network, start a program on her own, store or print a secret value, widen her own permissions, or be steered by the contents of a file she reads. The five findings below are hardening and availability items, not open holes; I recommend the two MEDIUM ones before the schedule is turned on, but none blocks running her now.

Plain-English note on two words used below: an **audit hook** is a tripwire Python calls before every file-open, rename, delete, socket and program-start, and it can refuse by raising an error (it is a backstop, not a cage — C code and the Tcl interpreter go under it, which is why those are fenced off a different way). An **AST scan** reads a plug-in's code as a parse tree *without running it* and refuses banned words and imports.

---

## Findings, worst first

### 1. A plug-in can hang the whole sweep; only the Windows task time-limit stops it — MEDIUM (availability)
- **What:** Checks and sources run as Python generators; the kernel only regains control (to test STOP or the deadline) *between* `yield`s. A plug-in that computes forever without yielding (`while True: ...`) is never interrupted in-process. She is single-threaded with no subprocess by design, so there is no in-process way to cut it off.
- **Where:** `kernel/pipeline.py:429-436` (source loop) and `:529-535` (check loop) — `deadline.passed()`/`must_stop()` are only checked at the top of each `for raw in gen` iteration.
- **How to prove it:** an owner plug-in whose `run()` spins before its first yield makes `python sentinel.py sweep` hang indefinitely; a scheduled run is killed only by Task Scheduler `ExecutionTimeLimit` (`kernel/taskxml.py:155`, PT10M). A manual run has no time cap at all.
- **Fix (one line):** rely on the task time-limit for scheduled runs (already present); document that a *manual* `sweep` should be attended, and keep owner plug-ins reviewed since the cap can't save a hung one.
- Confidentiality/integrity are unaffected — this is a hang, not an escape.

### 2. SQLite can write temp files outside the data folder, invisibly to the guard — MEDIUM
- **What:** `index.py` pins `journal_mode=MEMORY` and `synchronous=NORMAL` but not `temp_store`. If any query spills to disk, SQLite's C layer writes a temp file in the system temp dir — a write *outside* her data folder that the Python audit hook cannot see (it is C-level, like `ctypes`). The temp file holds index metadata (roots, relative paths, hashes), not file contents or secret values.
- **Where:** `kernel/index.py:72-86` (`_connect`, PRAGMAs set here).
- **How to prove it:** force a large disk-spilling sort on the `files` table; a temp file appears under TMP while the sweep runs. Low likelihood in practice — the live queries order by the primary key / `files_hash` index, so they rarely spill.
- **Fix (one line):** add `db.execute("PRAGMA temp_store=MEMORY")` in both branches of `_connect`.

### 3. An approved cli tool runs as a child with full owner rights; the guard governs only its launch — MEDIUM
- **What:** The audit-hook guard checks the *exact argv* the parent starts (`guard.arm` → `subprocess.Popen` event must equal it), but it does not and cannot govern what the child program then does. An owner-approved tool that itself writes files or opens the network is unconstrained; the manifest's `network:false`/`subprocess` flags are not enforced on the child.
- **Where:** `kernel/tools.py:57-68` (arm/run/disarm); guard match at `kernel/guard.py:136-139`.
- **How to prove it:** approve a tool whose command writes a file; it writes, because the child has no audit hook. Strongly mitigated already: `tools_enabled` defaults **false** (`config.py:122`), **no tool ships** in `kernel/builtin/`, a sweep never runs tools (owner-only `tool run`), args are fixed in a hash-locked manifest, `shell=False`, minimal env, output capped and redacted.
- **Fix (one line):** document that approving a tool = trusting that binary fully; keep `tools_enabled` off unless needed and approve only read-only tools.

### 4. `redact()` is a shape-based heuristic, not a guarantee — LOW
- **What:** The redactor masks known key shapes (PEM header, `sk-`, `gh?_`, `AKIA`, `xox`) and long high-entropy runs (32+ chars). A short or low-entropy secret placed in a summary / plug-in log / tool output by a *non-secrets* plug-in could pass unmasked.
- **Where:** `kernel/guard.py:219-248`.
- **How to prove it:** feed a 20-char all-lowercase "password" through `redact()` — it is returned unchanged. Note the dedicated `check.secrets` never emits a value or line text (it keeps only rule id, location, length, class, entropy and a keyed HMAC, and self-checks with a leak guard at `check.secrets/module.py:213-220`), so there is no live leak today; the residual is other plug-ins.
- **Fix (one line):** keep the contract rule "plug-ins never put a value in a finding" as the real control and treat `redact()` as a backstop only.

### 5. A few credential files with allowed extensions aren't on the hard-deny list — LOW
- **What:** The deny list covers `.ssh .aws .azure .kube .gnupg`, AppData, browser profiles, `.env`, key/cert extensions, etc. It does not list `.docker`; `~/.docker/config.json` has an allowed extension (`.json`), so she will read it and may record a location-only finding pointing at it.
- **Where:** deny list `kernel/config.py:31-46` / `kernel/walk.py:43-46`; read extensions `kernel/walk.py:67-70`.
- **How to prove it:** place a `config.json` under a `.docker` folder in a root — it is read (not denied). No exfiltration follows (local, location-only, no network). The extension allowlist already excludes `.npmrc`, `.netrc`, `.git-credentials`, `.pypirc` (no listed extension), so those are not read.
- **Fix (one line):** add `.docker` to `HARD_DENY_DIRS`.

---

## What is solid

- **Write gate holds on every path I traced.** Writes exist only in `store.py` (open w/a + `os.replace`), `index.py` (sqlite), `tools.py` (subprocess), `owner_cli.py` (via store) — confirmed by grep and by `tests/test_code_scan.py`. The runtime audit hook covers the Windows cases: I verified empirically that `os.replace` fires `os.rename` (both paths checked, `guard.py:125-128`), low-level `os.open` with write flags fires `open` with the O_ flags (`guard.py:116-121`, `_O_WRITE` mask), and `os.remove/mkdir/chmod/...` are in `_PATH_EVENTS`. `shutil.*` fails closed (anything but a copy into data is refused, `guard.py:129-133`).
- **Owner and code files are unreachable by a sweep.** `owner_dir` is only armed inside `owner_cli.py`; during a sweep `_write_ok` refuses owner paths, and `store.owner_*`/`write_code_lock` refuse when the guard is active. `plugins lock` is a separate top-level command and `write_code_lock` refuses if `guard.is_active()`, so a sweep can never rewrite `builtin.lock.json`. `sys.dont_write_bytecode=True` + in-memory plug-in modules keep `__pycache__` out of the code folder.
- **Network is refused outright,** loopback included: every `socket.*` event and `webbrowser/urllib/http/ftp/smtp/...` connect is refused (`guard.py:134-141`); `network:false` is also enforced at manifest load.
- **Plug-in trust is layered and tight.** Import allowlist + banned names/attrs block `open`, `eval/exec/compile`, `__import__`, `sys.modules`, `getattr` with computed/underscore names, the `__class__/__bases__/__subclasses__` escape, and reaching the real `os` through `os.path.os`. The same in-memory bytes are hashed, scanned and compiled (no TOCTOU). The guard itself can't be removed (Python keeps hooks permanent; `sys.addaudithook` is refused) and a plug-in can't import or reach it.
- **Secret path is clean end to end.** From `check.secrets` → log / findings.md / events / status.json / popup / `explain`: the value and the line text never appear; the popup shows only a count and the data-folder path; the salt (`store.salt`, chmod 600 best-effort) is used only inside `ctx.hmac` and is never logged. The plug-in `data` dict is dropped by `finding_record` and never persisted.
- **Fail-closed across the board:** missing/invalid config = refuse to run; missing ping list = secrets still ping; missing allow-list/lock = plug-ins refused; unreadable STOP/TRIPPED = treated as set; malformed decisions = findings stay open (shown, not hidden). STOP is checked per item, in `read_lines`, and once more right before any popup. Three plug-in errors disable it; six errors/refusals in a sweep write TRIPPED and the next sweep refuses.
- **Symlink/junction and `..` escapes are contained:** `safe_path` realpaths and requires containment in the real root and rejects her own folders; `resolve`/`validate_item` reject `..`, absolute and drive paths; the walker skips reparse points. Own-folder skip is case-insensitive (realpath+lower / normcase+casefold), closing the v1 gap R8 flagged.
- **Windows task file matches R8:** created disabled (`Settings/Enabled=false`), `InteractiveToken`, `LeastPrivilege`, `ExecutionTimeLimit` dead-man switch, `IgnoreNew`, Priority 7; `pythonw.exe` so no console flashes; no self-scheduling code path. STOP-SENTINEL.cmd writes STOP then disables the task with hidden schtasks errors and plain-English fallbacks.
- **Prompt-injection surface is empty today** (question 6 confirmed): nothing reads file text into a model. The only `model` slot, `judge.needs-human`, returns a constant and sends nothing; a sweep partial/cap skips the judge.

## Where a future judge would have to be fenced
`kernel/pipeline.py:596-613` (`do_judge`) hands the finding to `jp.entry()`; a future local-model judge that reads file text with `ctx.read_lines` must treat that text as data only, keep `network:false` (still enforced) and no tools, have its output validated by `validate_judge` (already done), and its advice must stay unable to change a finding's tier or status (already true). The built-in popup's `Tk()` and any future notifier must never call `tk.call("exec"/"socket", ...)` — that runs under the Tcl interpreter, below the audit hook; today only the hash-locked built-in popup may import tkinter and it does neither.

## Not checked
- Real Windows runtime behaviour (junction/OneDrive placeholder handling, msvcrt lock contention, pythonw with no stdout, `SetPriorityClass`) — judged from code only; R8 also lists these as reasoning, not tested. Test read-only on the PC before the whole user folder becomes a root.
- Whether SQLite on his Python build ever spills to a temp file in practice (finding 2) — not reproduced, only reasoned.
- The Tcl notifier runtime test is skipped here (no tkinter); its AST/hash fences were reviewed statically.
- I did not re-run a byte-level diff of the two copies of the shared walk block; a test (`test_source_fs`) asserts they match and it passes.
