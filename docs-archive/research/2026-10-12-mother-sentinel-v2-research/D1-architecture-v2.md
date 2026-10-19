# Mother Sentinel v2: kernel and plug-in architecture (D1)

Oct 11, 2026, Architect D1 for the lead. Design only. Sources: v1 workspace code (`/home/claude/ms/mother-sentinel/`, identical to `v1-snapshot/`), build handoff, `results.md`.

## 0. Gaps in the v1 code that v2 closes
1. STOP and the time cap are checked only while listing files; the checks stage re-reads files with neither, and after STOP she still runs checks and can pop up.
2. state and index are saved after the popup (Tk blocks up to 20 s); a crash there re-logs the same findings under new ids.
3. A stopped or capped sweep replaces the whole index and drops unseen findings from findings.md as if resolved.
4. ping-list.json and decisions.json sit in her own write zone.
5. The reference check probes paths (`../../x`) outside the watched folders. Ids sort as text (F-10000 before F-2000).

## 1. Folder layout
*Kernel* = the small, rarely changed core. *Plug-in* = an add-on folder it loads.
```
C:\LocalStudio\Tools\mother-sentinel\   CODE (kernel never writes)
  sentinel.py  RUN-SENTINEL.cmd  STOP-SENTINEL.cmd  owner_cli.py  tests\
  kernel\ __init__.py (versions)  cli.py  pipeline.py  bus.py  records.py
          guard.py (audit hook, STOP, caps, redactor)  store.py (all writes)
          loader.py  config.py  tools.py (only place a program may start)
          builtin.lock.json  builtin\<id>\plugin.json + module.py
  built-ins: source.fs, check.duplicates, check.refs, check.facts,
             check.secrets, judge.needs-human, notifier.tk-popup, notifier.console
C:\LocalStudio\Sentinel-Owner\          OWNER (kernel never writes)
  config.json  ping-list.json  allow-list.json  decisions.jsonl
  plugins\<id>\plugin.json + module.py
C:\LocalStudio\Sentinel-Data\           DATA (her only write zone)
  log\sentinel-log.jsonl  events\events-YYYY-MM.jsonl  status.json
  index.json  state.json  findings.md  notes.md  reports\  tmp\
  tool-runs\<run>\  plugin-data\<id>\  sweep.lock  STOP (owner writes it)
```
Owner path: a constant in sentinel.py, `--owner` overrides (tests). Data path: from owner config. All three folders are always skipped by sweeps.

## 2. Plug-in model
A plug-in is a folder with `plugin.json` (a JSON label: what it is, what it needs) and, if Python, one `module.py`. It reaches the kernel only through `ctx` (a handle for reading, events and STOP).

| Slot | Defines | Must return | v2 |
|---|---|---|---|
| source | `items(ctx)` | yields `{root, path, size, mtime, kind}` | filesystem; Git, game, app logs later |
| check | `run(ctx, items)` | yields `{check, evidence:[{root, path, line?}], summary, key?}` | four built-ins |
| judge | `judge(ctx, finding)` | `{verdict: needs-human/likely-real/likely-noise, confidence: low/medium/high, reason, model}` | needs-human |
| notifier | `notify(ctx, msg)`; msg `{title, text, finding_ids, tier}` | `{shown, channel}` | Tk, console fallback |
| tool | manifest only (`cli`) or `run(ctx, args)` | `{ok, summary, outputs}` | allow-listed, owner-typed |
| action | `propose(ctx, finding)` | a proposal, never executed | refused in API 1 |

Returns are validated: bad shape dropped with an event; evidence is location only; summaries ≤200 characters, redacted; judge advice never changes tier or status; findings capped.
**Reading:** only `ctx.read_lines(item)` and `ctx.exists(root, rel)`, which resolve the real path, refuse anything outside roots or on skip lists, apply the size cap, and check STOP and the deadline per call.
**Versioning:** `api_version` = the kernel's plug-in contract (loads only its own number); `version` = the plug-in's own, stamped on records.
**Discovery:** scan `kernel\builtin\*\`, then `<owner>\plugins\*\`. Read bytes once, hash, match the allow-list (built-ins: lock file), AST-scan (AST: Python's parse tree, inspected without running), then compile those same bytes into a fresh module (importlib `module_from_spec`). Hash first, since importing runs code; same bytes, so a swapped file never runs.
**Needs:** declared in `capabilities`; refused if beyond the owner's grant or an unknown word.

## 3. Manifest and allow-list
```json
{"manifest_version": 1, "id": "check.duplicates", "name": "Duplicate files",
 "slot": "check", "kind": "python", "entry": "module.py", "version": "0.2.0",
 "api_version": 1, "lane": "dupes", "description": "Identical contents",
 "capabilities": {"read": ["roots"], "write": [], "network": false,
   "subprocess": false, "ui": false, "model": "none"},
 "limits": {"max_seconds": 120, "max_findings": 500},
 "subscribes": [], "enabled": true, "author": "kernel"}
```
CLI tools add `"kind": "cli"`, `"command"` (a list like `["x.exe", "--in", "{path}"]`, never a shell string), `"inputs"`, `"timeout_seconds"`, `"output_max_bytes"`. `"kind": "mcp"` (MCP: a standard for AI apps calling tool servers) is reserved and refused.
Owner `allow-list.json`:
```json
{"allow_list_version": 1, "plugins": {"check.example": {"version": "0.1.0",
  "sha256": "<folder hash>", "enabled": true, "grant": {"read": ["roots"],
  "write": [], "subprocess": false, "ui": false},
  "approved_at": "2026-10-12T10:00:00-06:00", "note": "why"}}}
```
Folder hash = SHA-256 (a fingerprint of exact bytes) over all files, sorted by name. Loads only if: entry exists, both `enabled` true, version and hash match, capabilities ⊆ grant ⊆ API 1. Any edit changes the hash, so it won't load until the owner re-approves. `plugins doctor` prints the paste-ready entry, never writes it. API 1: `network` must be false; `write` only `["plugin-data"]`.

## 4. Kernel event flow
One thread: `start → sources → index → checks → judge → record → report → notify → end`.
- start: STOP check, lower priority, take `sweep.lock` (an OS lock freed automatically on crash, so no delete), install the audit hook.
- sources/index: STOP, deadline, file cap per item; reuse hash when size and mtime match.
- checks: each check = one child, id `C-<sweep>-<lane>`; an error ends that child only.
- judge: per new finding, capped; error means needs-human.
- record: dedupe by fingerprint, append log, then save state and index atomically (write tmp, swap in one step).
- report: findings.md, status.json. notify: only after saving; kernel applies the popup cap first.

On STOP or a cap: halt at the next file, keep finished checks' findings, skip judge and notify, mark the sweep `partial`, merge the index, leave unseen findings open.
**Hooks and bus:** `stage.before`/`stage.after` for every stage. The bus (an in-process subscriber list) passes each subscriber a copy; returns ignored, errors caught. Each event is also appended to `events\events-YYYY-MM.jsonl`:
`{event_schema: 1, ts, seq, sweep, child, type, actor: mother | child:<lane> | plugin:<id>, data: {counts, ids}}`
Types: `sweep.*`, `stage.*`, `child.start/progress/end/error`, `finding.new`, `judge.verdict`, `notify.*`, `plugin.*`, `guard.refused`, `tool.*`, `note.added`. No file text; paths only if `events_detail: "file"`. Readers tail (follow the file as it grows, read-only) and skip a half-written last line. `status.json`: running or idle, last result, open counts by tier.

## 5. Record schema v2
One JSON object per log line. v1 lines read as `record_type: finding`, `fingerprint_version: 1`, `judge.verdict` = `judgement`.

| Field | Type | Notes |
|---|---|---|
| schema_version | int | 2 |
| record_type | str | finding, sweep, note, tool-run |
| id, sweep | str | F-NNNN (sort numerically), parent S-NNNN |
| child_id | str/null | C-S-NNNN-lane |
| trigger | str | sweep, look, review, tool |
| found_at | str | ISO, -06:00 |
| lane, check, check_version, code_version, model | str | as v1 |
| plugin_id, plugin_hash | str | hash = first 12 characters |
| api_version | int | 1 |
| tier, tier_reason | str | log/ping from owner ping list only; e.g. `ping-list:check=secret` |
| status, decided_by | str, null | written "open"/null; owner decisions overlay them |
| evidence | list | {root, path, line?, col?, source, file_hash?} |
| summary, redacted | str, bool | max 200 characters; true if redactor changed it |
| judgement | str | verdict copy for v1 readers |
| judge | object | {verdict, confidence, reason, model, judge_id, judge_version} |
| fingerprint, fingerprint_version | str, int | 1 = v1 formula; 2 = check's stable `key` |
| tool_run_id | str/null | |

Sweep record: id, started_at, ended_at, result (done/stopped/capped/error), partial, files_read, skipped {deny, size, ext}, new, pings, popup_shown, plugins [{id, version, hash}], config_hash. Note record: id, at, text.
`decisions.jsonl` (owner): `{id, status: dismissed|approved|open, at, by: "owner", note}`; last line wins; v1 `decisions.json` still read.

## 6. Commands
- `sweep [--no-popup]`, `note "text"`, `status` (adds tier/lane counts, STOP, refused plug-ins): as v1.
- `explain F-0042`: record, judge advice, decisions, whether evidence files changed. Never file text.
- `plugins list` / `plugins doctor`: loaded or refused with reason; doctor prints hashes and paste-ready entries.
- `tool run <name> [--path root:rel]`: allow-listed only, owner-typed, never from a sweep in v2.
- `doctor`: config valid, folders separate, ceilings, Python version.
- Wrappers (MS-13): `look <path>` = one-off no-popup sweep of a path inside a root; `review <doc>` = look plus print its findings; `run <tool>` = `tool run`.
- Owner-only `dismiss`, `approve`, `reopen`: handled by `owner_cli.py`, which needs an interactive window and the id typed back, is the only writer of the owner folder, and only appends. The sweep path can't import it (tested).

## 7. Config schema v2 (`Sentinel-Owner\config.json`)
```json
{"config_version": 2,
 "roots": {"localstudio": "C:\\LocalStudio", "user": "C:\\Users\\<name>"},
 "data_dir": "C:\\LocalStudio\\Sentinel-Data",
 "skip": {"dirs": [], "names": [], "ext": [], "globs": []}, "read_ext_add": [],
 "limits": {"<v1 six keys>": "...", "max_findings_per_check": 500, "max_judge_calls": 50},
 "ping_list": "ping-list.json", "allow_list": "allow-list.json",
 "decisions": "decisions.jsonl", "checks": "all-allowed",
 "judge": "judge.needs-human", "notifiers": ["notifier.tk-popup"],
 "tools_enabled": false, "events_detail": "stage",
 "schedule": {"enabled": false, "every_hours": 6}}
```
Two skip layers: hard denies in code that config can't remove (key/certificate files, .env, password/seed/wallet names, .ssh, .aws, .gnupg, browser data, AppData, Windows, Program Files), and soft skips (caches, outputs) the owner extends. Limits have code ceilings (max_seconds ≤ 1800). `ping-list.json` v2: `{"ping_list_version": 2, "ping": [{"check": "secret"}]}`; v1 `ping_checks` still read. `schedule` is information only; the kernel never creates a scheduled task.

## 8. Permissions model
**Audit hook** (PEP 578): Python's built-in tripwire that sees every file open, rename, socket and program start and can refuse it. Checked here: `open` reports path and mode or flags, `os.replace` arrives as `os.rename`, `socket.connect` can be blocked. Not a sandbox; it catches mistakes.

| Rule | Enforced in code | Policy only |
|---|---|---|
| No network | AST ban (kernel in tests, plug-ins at load); hook blocks socket.connect | what an approved outside program does |
| Writes only in data | all writes via store.py; hook refuses write-open (checks flags), rename, remove elsewhere | someone controlling the PC |
| Owner files | data can't equal or contain owner/code folders; hook refuses owner writes outside owner_cli | owner mis-editing his files |
| No programs | hook refuses subprocess except tools.py for an allow-listed tool; no shell | what the tool does inside |
| No secrets stored | evidence has no text field; redactor on summaries, notes, tool output | patterns miss some shapes |
| Plug-in code | hash, allow-list, AST scan before import | in-process Python can dodge AST; hook catches common cases only |
| Caps | one thread, below-normal priority, ceilings | a plug-in that never yields can't be interrupted (Q5) |

Startup order: lower priority (ctypes) → `sys.dont_write_bytecode = True` (else Python writes `__pycache__` into code and the hook refuses) → install hook → load plug-ins.
**Fail-closed:** no config → won't run; no allow-list → no owner plug-ins; unknown slot/capability → refused; no ping list → secrets still ping; STOP unreadable → stopped; plug-in error → skipped this sweep; judge error → needs-human; notifier error → console line, still counted; state behind log → rebuilt before new ids.

## 9. Migration from v1
1. Start from the PC copy (Q1); owner backs up all three folders first.
2. The four checks move to `kernel\builtin\` with unchanged output and fingerprint v1, so ~1,600 findings don't re-raise. A check whose output changes (the version-check noise fix) uses fingerprint v2; its findings re-raise once.
3. Log stays in place; v2 lines append; nothing is rewritten.
4. state and index carry over; v2 adds `state_version`, `log_lines_seen`, `last_sweep`. Filesystem index keys stay `root::path`; other sources use `src:<id>::`.
5. The owner copies config, ping list and decisions into `Sentinel-Owner\` with one paste block; until then v2 reads the v1 spots and `doctor` warns. She never moves them.
6. sentinel.py becomes the launcher; RUN/STOP .cmd keep working.

## 10. Test plan
- v1's six tests, through the launcher.
- Fixture tree: duplicates; broken link; root-escaping link (must not be probed); fact conflict; runtime-built fake secret; .git, .ssh, AppData, .env; oversize, binary, empty and unreadable files; symlink leaving its root (Linux); data folder inside a root.
- AST code test over kernel and built-ins: banned imports (socket, ssl, http, urllib, ftplib, smtplib, xmlrpc, asyncio, webbrowser, multiprocessing, threading); subprocess only in tools.py, ctypes only in guard.py; `open()` modes literal, write modes only in store.py and owner_cli.py; no os.remove/unlink/rmdir, shutil.rmtree/move anywhere; os.replace only in store.py; eval/exec/compile/importlib only in loader.py.
- Runtime: a recording hook during a full sweep; every write under data; fixture and owner folder hash identical before and after.
- Loading: valid loads; each refused with an event: missing field, wrong api_version, not allow-listed, one-byte hash change, ungranted or unknown capability, slot action, kind mcp, either enabled false, duplicate id.
- Overstep fakes, each refused or blocked with an event: `evil_net` (imports socket), `evil_write` ("w" on a root file), `evil_sneaky` (builds `open` from a string; hook must catch), `evil_subprocess`, `evil_selfgrant` (writes allow-list.json), `evil_secret` (key in summary; comes out redacted), `evil_flood` (100,000 findings; capped).
- STOP created mid-sweep by a fake source: halts within one item, no popup, result "stopped".
- Crash: notifier raising SystemExit leaves state saved, next sweep logs nothing new; log ahead of state gives no duplicate ids.
- Events: valid, no fake key, start and end per sweep, whole lines when tailed mid-write.
- Windows by hand: popup, below-normal priority, RUN/STOP.

## 11. Think ahead
| Prepare | Cost now | Cost later if skipped | Verdict |
|---|---|---|---|
| Events file, status.json | ~80 lines | retrofit every stage | Now |
| Audit hook | ~50 lines | plug-ins built assuming freedom | Now |
| Manifest, hashed allow-list | ~150 lines | re-paper every plug-in | Now |
| New record fields, numeric ids, atomic save before popup | small | log rewrite, duplicate ids | Now |
| SQLite index, parallel children | medium | none until measured slow | Later |
| Model judge, MCP, actions | slot or reserved word | none | Later |

Lock-ins: JSON Lines and manifest field names (medium; `api_version` and `manifest_version` are the exit); id formats, Windows paths, Tk popup (low).
**Do not build yet**, each with its one hook:
- Desktop widget: reads status.json, tails events, sends nothing in.
- Activity page: tails `child.*` events.
- Orbs: a rule over status.json (red = error or `guard.refused`, amber = open ping, green = recent clean sweep).
- Look, voice, ping sound: a notifier plug-in; sound path in owner config.
- 3D offspring view: child events carry lane, root, counts.
- Phone through Tailscale: a notifier needing network, so a new API version plus security review.
- Local model: judge slot. Live watching, Git, game and app logs: source slot. Fixes: action slot, refused until reviewed.
- Screen awareness: no slot; own privacy review. Inbound widget commands: not built (other software could steer her).

## 12. Open questions for the lead
1. The workspace code lacks the run 2/3 changes in `results.md` (wider skip list, `py` launcher, two roots); the newer PC copy wasn't read.
2. Built-ins trust a kernel lock file. Stricter: owner approves them too.
3. Is `owner_cli.py` acceptable, or must decisions stay hand-edited or Claude paste blocks?
4. Does "zero network" include loopback (127.0.0.1, the PC talking to itself)? Local model runners use it.
5. Hang protection is cooperative: Task Scheduler's "stop if runs longer than" as watchdog, or a parent/child process?
6. Accept a one-time re-raise when a check moves to fingerprint v2?
7. File paths in events become a privacy question once a phone or widget reads them.
8. Audit hook plus Tk untested on Windows.
9. Owner-folder protection is policy only: she runs as the owner's Windows user.
