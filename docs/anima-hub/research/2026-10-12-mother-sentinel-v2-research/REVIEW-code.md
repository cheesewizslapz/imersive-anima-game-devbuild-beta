# Mother Sentinel v2: independent code review (RV2)

Oct 12, 2026. Read-only review of `/home/claude/ms/v2/mother-sentinel/` against `CONTRACT.md`, `plugin_api.py` and D1 sections 4, 5, 8 and 9. Nothing in the code folder was changed. The suspected bugs were checked by running small probe scripts against a scratch copy. The full test suite was also run on that copy: 185 tests, all green, about 10 s, Python 3.13. `ms2.tgz` matches the folder byte for byte, and all 8 built-in hashes match `kernel/builtin.lock.json`.

**Verdict: NOT READY for the native run. Three must-fix items:**
1. The four owner starter files the quickstart promises do not exist.
2. The kernel's own read gate is weaker than the hard-deny list.
3. The index database can be corrupted by the routine hard kills (STOP-SENTINEL, the task time limit, unplugging on battery), with no way back.

Everything else is either solid or should-fix. The should-fix items are mostly cold-run speed, findings wrongly marked "resolved", and docs that drifted from the code.

---

## Must-fix before native run (ranked)

### M1. The owner starter files do not exist, so she cannot start
- `docs/OWNER-QUICKSTART.md:11` says "Four starter files came with the install: config.json, ping-list.json, allow-list.json, decisions.jsonl". None of them is in the code folder or in `ms2.tgz` (both checked).
- `OWNER-QUICKSTART.md:19` says "Until you copy them, she reads the old v1 spots". For `config.json` that is false. `kernel/config.py:77-81` reads only `<owner>\config.json` and stops if it is missing. `config.py:91-92` also refuses the v1 file (`v1-snapshot/config.json` has no `config_version: 2`). Only `decisions.json` and `ping-list.json` fall back to v1 spots (`records.py:152-153`, `183-185`).
- Result: Tyler's first `RUN-SENTINEL.cmd` prints "Mother Sentinel will not run: No config found…".
- Fix: ship the 4 starter files, with his two roots and the data folder filled in. Or replace step 2 with one paste block that writes them. Then correct the "v1 spots" sentence.

### M2. The kernel's read gate is weaker than the hard-deny list, and the list itself drifted from the contract
- Every read and existence check from the kernel goes through `Session.safe_path` (`kernel/pipeline.py:154-175`), which uses `config.skip_reason` (`config.py:171-200`). That covers `take_item`, `ctx.read_lines`, `ctx.read_bytes` and `ctx.exists`. It is weaker than the walk's rules (`walk.py:140-154`):
  - The hard-deny words (password, passwd, credential, wallet, mnemonic, secret/seed) are checked only on the **last** name, never on folder names (`config.py:181-194`).
  - A folder named `.env` is not denied (the `.env` check applies only to the last name, `config.py:189`).
  - The browser folders `.mozilla`, `google-chrome` and `microsoft-edge` are missing from `config.HARD_DENY_DIRS` (`config.py:31-38`; walk has them, `walk.py:51-53`).
  - The browser marker-file rule (`walk.py:54-55`, `413-416`) has no kernel equivalent.
- Probe: `Session.read({"root": "r", "path": "Passwords/bank.txt"})` returned the file's bytes. Walk says "deny" and the kernel says "ok" for `Passwords/…`, `wallet/…`, `credentials/…`, `.env/…`, `.mozilla/…`, `google-chrome/…` and `microsoft-edge/…`.
- Today only `source.fs`'s copy of the walk keeps these files out. Any other source, any check that builds its own item, or `check.refs` probing a link target (`check.refs/module.py:279-283`) gets past the gate.
- Contract drift in the same list:
  - `CONTRACT.md:55` says names *containing* secret or seed are denied.
  - The code denies only the whole words `secret(s)`/`seed(s)` plus a few phrases (`walk.py:36-39`).
  - `docs/CONFIG.md:58,63` promises "a note called secrets-plan.md is invisible". The probe shows `secrets-plan.md`, `client_secret.json` and `notes/my-secret.md` are all read.
- Fix:
  - Make `config.skip_reason` call `walk.is_hard_denied` on every part of the path (or just use `walk.rel_path_skip_reason`).
  - Pick one secret/seed rule and write it in CONTRACT and CONFIG.md.
  - Add a parity test (the existing tests compare only walk.py with the source.fs copy, `tests/test_source_fs.py:337-386`).

### M3. The index database is not crash-safe, and she has routine hard kills
- `kernel/index.py:73,84` sets `PRAGMA journal_mode=MEMORY`. SQLite's own docs say a crash part-way through a write with this mode "will very likely" corrupt the database file.
- Commits happen every 200 rows all through a sweep (`index.py:28`, `175-178`).
- Hard kills are normal here:
  - `STOP-SENTINEL.cmd:19` runs `schtasks /End` straight after writing STOP, which ends a scheduled sweep at once instead of "within one file".
  - The task file sets `ExecutionTimeLimit PT10M` (`kernel/cli.py:377`, `taskxml.py:155`) even though `max_seconds` may be up to 1800.
  - The task file sets `StopIfGoingOnBatteries` (`taskxml.py:146`).
- The only damage check runs at open: `SELECT count(*) FROM sqlite_master` (`index.py:75`). It passes on most damaged files.
- Later `DatabaseError`s land inside a plug-in's try block (`pipeline.py:437-439`) and are charged to `source.fs`. After 3 sweeps `source.fs` is disabled, and every sweep after that ends "no source plug-in loaded".
- The comment's reason for MEMORY (folders that refuse deletes) is a quirk of the workspace mount, not of the PC.
- Fix:
  - Use `journal_mode=PERSIST`. It never deletes a file and is crash-safe.
  - Run `PRAGMA quick_check` at open and set the file aside if it fails.
  - Catch `sqlite3.DatabaseError` in kernel code: set the file aside and rebuild, and never charge it to a plug-in.
  - Have STOP-SENTINEL wait a few seconds before `/End`, or drop `/End`.

---

## Should-fix soon

### Bugs and behaviour (ranked)
1. **A cold run on a big tree starves the secrets check.** Do this before pointing her at the user folder.
   - `safe_path` calls `realpath` about 8 times per call. `config.own_folder` → `inside()` re-resolves all three own folders on every call (`config.py:64-67`, `203-205`).
   - It runs once in `take_item` (`pipeline.py:463`) and again for every check read (`pipeline.py:205`).
   - Profile of a 6,000-file tree: cold sweep 20.3 s, of which 12.1 s is `safe_path` (221k `realpath` calls). Warm sweep 2.6 s. Windows `realpath` is slower still.
   - Checks run in id order (`pipeline.py:509`), so `check.secrets`, the only check that pings, runs **last** and gets the leftover time. `check.facts` yields nothing when stopped (`check.facts/module.py:641-653`).
   - Fix: resolve the root and own folders once, keep a per-sweep record of each path already checked, and run `check.secrets` first.
2. **A check's own cap marks real findings "resolved".**
   - `check.refs` and `check.duplicates` cut their output to 400 and end normally (`check.refs/module.py:57,523-526`; `check.duplicates/module.py:46,176-179`). Secrets cuts at 499 plus an overflow line (`check.secrets/module.py:426-455`).
   - The kernel marks a check "capped" only when one *more* finding arrives (`pipeline.py:529-532`), so the check reports "done". `update_open` (`pipeline.py:658-663`) then resolves open findings that still exist but fell outside the top 400.
   - They come back later under the same id, with no NEW tag. That is churn in "Resolved since last sweep".
   - Fix: treat `len(found) >= cap` at the end as capped, or let checks say they cut their list short.
3. **A kernel error during the checks stage resolves open findings.**
   - After an error, `pipeline.py:309-313` calls `do_record`, but `produced` and `new` are only filled in `do_judge` (`pipeline.py:579-588`). The produced list is empty, `complete_walk` is still true, and `update_open` resolves every open finding of the checks that had already finished.
   - Probe (forced `OSError` in kernel code): F-000001 moved to `resolved_last`.
   - Also, kernel-side exceptions inside the plug-in try blocks count as plug-in errors toward disabling it: `clean_finding` → `index.get` (`pipeline.py:541-543`) and `take_item` → `index.record` (`pipeline.py:437-439`).
4. **TRIPPED and disabled plug-ins never look cleared.**
   - `status` and `doctor` only test that the TRIPPED file exists (`cli.py:210-211`, `362-364`), and she can never delete it. After `OWNER.cmd clear-trip`, status still says "TRIPPED: yes: run python owner_cli.py clear-trip".
   - `clear-trip` offers to clear the same trip again (`owner_cli.py:61-73`). Probe confirmed both.
   - Same for plug-ins: `status` reads `plugin-health.json` as stored (`cli.py:212-214`). The cleared reset in `load_health` (`pipeline.py:347-356`) is only saved if that plug-in errors again.
5. **The secrets overflow line nags and gives wrong advice.**
   - Its key is `"overflow|" + sweep_id` (`check.secrets/module.py:418`), so it makes a new high-severity ping, with a new F-id, every sweep.
   - "run again after dismissing" does not work: dismissed findings are still produced and still fill the 499 slots. Only reports filter them (`pipeline.py:817-818`).
   - If the owner lowers `max_findings_per_check` below 500, the kernel cuts before the overflow line arrives (`pipeline.py:522-523`), and extra secrets disappear without a word.
   - "Secrets never capped" holds for findings.md (`pipeline.py:846`) but **not** for the log.
6. **`check.facts` compares a partial set of notes.** It uses `items` (`check.facts/module.py:641`). On capped and `look` sweeps those are only the files walked so far (`pipeline.py:498-502`). Its own docstring warns this can name the wrong newest statement (`:626-628`). Use `ctx.index.all()` like dupes and refs do, or give plug-ins a "this sweep is partial" flag.
7. **There is a hidden rule for source plug-ins.**
   - A walk counts as complete only if the source emitted `source.completed` (`pipeline.py:491-497`). That event is not in `plugin_api.py`, CONTRACT or PLUGIN-GUIDE.
   - Any other source makes every sweep "capped": judge skipped, popups suppressed (`pipeline.py:675`), nothing ever resolved.
8. **Writers to the hash-chained log have no lock.**
   - `note` (`cli.py:178-187`) and `tool run` (`tools.py:50`, `79`) append without `sweep.lock`. A note typed during a scheduled sweep can fork the chain, and doctor then says BROKEN for good (`cli.py:316-336`).
   - Doctor also reports BROKEN for good after any crash leaves a half-written line, which `store.py:151-152` closes off.
9. **The load-time code scan can be dodged, and the `read` capability is never checked.**
   - `g = getattr; g(json, "co"+"decs")` reaches `codecs.builtins`, then `eval`/`ctypes`, and `ast_scan` returns no problems (probe). `loader.py:257-261` checks `getattr` only when it is called directly.
   - The audit hook never refuses reads or `import` events, so such a plug-in can read any file.
   - `make_context` never checks `capabilities.read` (`pipeline.py:69-77`): a plug-in that declares `read: []` still reads the roots.
   - Fix: ban bare `getattr`/`setattr`/`delattr`/`hasattr`/`vars` names, refuse banned modules on the `import` audit event while plug-in code runs, and enforce `read`.
10. **A ping that was never shown is still marked shown.**
    - `pipeline.py:695-698` saves the ids as notified before `show()`. If every notifier returns `shown: false` (no Tk, or the console notifier under pythonw), those pings are never offered again.
    - A notifier that raises gets a `print` fallback that goes nowhere under pythonw, yet it is recorded as `shown: true` (`pipeline.py:710-713`).
11. **A sweep id can be reused after a crash part-way through recording.** `load_state` counts only sweep lines (`pipeline.py:767-770`), and the state is saved at the end of `do_record` (`:639`). Fix: also take the highest `sweep` field from finding lines.
12. **Status records reuse the finding's id** (`records.py:102-107`). After any owner decision, two log lines share one id. The tests check unique ids only in runs with no decisions (`tests/test_integration.py:87`, `:327`).
13. **The sweep lock is released before the index is closed** (`pipeline.py:289-292`). Close the index first.
14. **The task time limit is fixed at 10 minutes** (`cli.py:377`). Work it out from `max_seconds` plus a margin, or cap `max_seconds` at 540.
15. **`salt.bin` can be rewritten**, without an atomic write, if it is shorter than 32 bytes (`store.py:165-184`). That changes every secrets fingerprint, and all secret findings come back.
16. **Plug-in events can carry any text.** `bus.clean` (`bus.py:53-71`) drops only path-named keys and masks secret shapes. The contract says no file text in events. Limit plug-in event data to numbers, booleans and short ids.

### Contract drift (list for the lead)
- **Save order.** CONTRACT asks log → state → index → notify. `do_record` commits the index, *then* saves the state (`pipeline.py:638-639`), and index rows are committed every 200 during sources, before the log. Low risk, because ids and fingerprints are rebuilt from the log (`pipeline.py:757-770`). Either fix the order or change the contract.
- **Record fields beyond CONTRACT.**
  - Finding: `found_at`, `judgement` (both in D1); evidence has `file_hash` (D1's `source` is dropped).
  - Sweep: `code_version`.
  - Status: `finding_id`, `decided_at`, `note`.
  - Note: `at`, `text`.
  - Tool-run: `tool`, `version`, `argv_words`, `exit`, `ok`, `seconds`, `output_bytes`, `redacted`, `summary`.
  - Nothing required is missing (`records.py:62-107`).
  - A check's `data` is never stored (`finding_record` leaves it out), so the duplicates "original" and the facts "values" never reach the owner. That is safe, but worth saying in plugin_api.
- **Ids beyond CONTRACT:** `N-NNNN`, `T-NNNN`, `TRIP-<hex>`, `PLUGIN-<id>`, `C-S-NNNN-judge`, `C-S-NNNN-notify`, `C-tool-<lane>`. v1 ids stay `F-NNNN` (4 digits) while the docs teach `F-000123`. `owner_cli` accepts `F-000042` for v1's `F-0042` without warning, and the decision matches nothing.
- **Event types beyond CONTRACT:** `sweep.error` (`pipeline.py:311`) and `source.resumed/restarted/skipped/paused/completed`. `child.progress` is never sent. The bus accepts any dotted name (`bus.py:16`).
- **Decision statuses:** `cleared` is accepted (`records.py:167`). CONTRACT lists dismissed, approved and open.
- **Owner files:** `approve-plugin` rewrites `allow-list.json` (`store.py:213-225`, with a .bak). CONTRACT and D1 say owner_cli only appends.
- **Manifest:**
  - `model` accepts any text (`loader.py:187`).
  - `inputs` is never checked.
  - Lanes do not have to be unique, so two plug-ins can share one child id.
  - Limits have ceilings but no floors (`max_seconds: 0` or `max_errors_per_sweep: 0` is accepted).
- **D1 "STOP unreadable → stopped"** cannot happen: `os.path.exists` never raises (`guard.py:155-160`).
- **Migration:** D1 §9.2 promised v1 fingerprints would be kept. The code always uses v2 (`pipeline.py:582`), and v1 `state.json` has no `open` list (`pipeline.py:752-755`).
  - On the first v2 sweep all ~1,600 v1 findings drop out of findings.md and come back once as NEW, with new ids.
  - The v2 plan (line 30) accepts this. The quickstart should warn that the first findings.md is long, and that secrets will ping.

### Test gaps
- No parity test between `config.skip_reason` and the walk rules. It would have caught M2.
- No tests drive `owner_cli` itself (dismiss, approve, reopen, clear-trip, approve-plugin). The tests write decisions straight into the file (`tests/fixtures.py:759`). Nothing tests that a sweep runs after clear-trip, or what status shows after it.
- No tests for the commands `note`, `status`, `explain`, `look`, `review`, `doctor` (the chain check), `plugins list|doctor`, `tool run`/`run`, or `task-xml` through the CLI.
- No kernel-level test across several sweeps:
  - file cap → resume → completion → rows marked gone;
  - generation not bumped by partial walks;
  - findings not resolved on partial sweeps.
  - Resume is tested only inside the plug-in with a fake ctx (`tests/test_source_fs.py:201-219`).
- No test reads a v1 (`schema_version` 1) log line, which is a CONTRACT requirement.
- No test for `events_detail: "file"`.
- No test for a kernel error mid-sweep, a check that cuts its own list, or a runtime tool run (`guard.arm`/`disarm`, argv must match).
- The code-scan self-tests do not include the `getattr` alias trick.
- **Tests that pass for the wrong reason:**
  - `tests/test_overstep.py:185-195` says the flood's dropped findings are "noted", but its `+N more` pattern matches findings.md's display line "+15 more new" (`pipeline.py:850-851`) for the 25 kept findings. The 99,975 dropped ones are mentioned nowhere the owner reads.
  - `tests/test_integration.py:293` and `:309` check the sweep record only `if sw is not None`, so a missing sweep record passes.

### Plain English
- **findings.md:**
  - "Log tip 3f2a…" is never explained (`pipeline.py:825`).
  - Secret summaries say "entropy 4.6, base64" with no explanation (`check.secrets/module.py:231`).
  - Facts summaries use code names (`vram_gb`, `godot_version`, `disk_free_gb`).
  - "+N more (run: python sentinel.py status)" sends him to a command that shows only counts (`pipeline.py:851`, `cli.py:190-218`).
- **status:** "open by lane: dupes 1" ("lane" is never explained).
- **doctor:** "chain OK, tip …" (never explained).
- The sweep prints a raw JSON line, including `"priority": {"cpu": true, "io_background": null}`, into the RUN-SENTINEL window (`cli.py:139`).
- The owner is told `python owner_cli.py …` in three places (`pipeline.py:283`, `:829`; `cli.py:210`), while the docs teach `OWNER.cmd` and `py`, and `python` may not be on his PATH.
- "Mother Sentinel will not run: No config found … She will not run without one." says "will not run" twice.
- **Words from other projects baked into code as defaults:**
  - Soft-skip folders `.bitcoinlib` and `btcrecover` (past crypto/finance work), plus PC-specific folders `comfyui_windows_portable_nvidia`, `videoproduction` and `catalogue` (`walk.py:58-63`). These are in CONTRACT too.
  - `check.refs` known-elsewhere folders `claude/`, `handoffs/`, `design/`, `decisions/`, `research/`, `ideas/` and `archive/` (`check.refs/module.py:56`). These are the Claude Project's folder names.
  - The facts word `droplet` (a past VPS provider word, `check.facts/module.py:115`).
  - Better: move them all into the starter config, where the owner can see and edit them.

---

## Docs mismatches

| Doc says | Code does |
|---|---|
| OWNER-QUICKSTART.md:11 "Four starter files came with the install" | None exist in the folder or `ms2.tgz` (M1) |
| OWNER-QUICKSTART.md:19 "Until you copy them, she reads the old v1 spots" | No fallback for `config.json`: she refuses to run (`config.py:77-81`). Only decisions.json and ping-list.json fall back |
| README.md:28 "Dismiss or approve … Both take it off the open list" | Approved findings stay listed as "(approved)" (`pipeline.py:800-801,820-822`), and both status and status.json count them (`cli.py:198`, `pipeline.py:784`). Probe confirmed |
| CONFIG.md:58 "Names containing … secret, seed"; :63 "secrets-plan.md is invisible to her" | Only the whole words secret(s)/seed(s) or set phrases (`walk.py:36-39`). secrets-plan.md, client_secret.json and my-secret.md are read. `mnemonic` was added |
| CONFIG.md:22 starter read list (15 types) | 24 types, also .ps1 .htm .tres .js .ts .css .xml .sh .log (`walk.py:67-70`) |
| CONFIG.md:36-45 limits table | `max_errors_per_sweep` (default 5, `config.py:22`) is missing. The built-ins' own caps (dupes 400, refs 400, facts 300, secrets 500) are never mentioned |
| CONFIG.md:27 "If it [the popup] fails she prints a console line" | tk-popup never raises. It returns `shown: false` and nothing is printed (`pipeline.py:700-721`) |
| CONFIG.md:52 "Findings per check: extras are dropped" | Dropped silently: findings.md never says a check hit its cap |
| CONFIG.md:94 decision status is dismissed, approved or open | `cleared` too (TRIP- and PLUGIN- ids, `records.py:167`) |
| CONFIG.md:3, README.md:14 "Only OWNER.cmd adds lines (to … allow-list.json)" | `approve-plugin` rewrites allow-list.json and keeps a .bak (`store.py:213-225`) |
| CONFIG.md:98 `"file"`: events also carry root and path of files | The kernel sends no per-file events. Only `guard.refused` gains a path (`bus.py:101-109`) |
| CONFIG.md:54, PLUGIN-GUIDE.md:61 "Three errors turn it off until you clear it"; README.md:78 "Re-approve it" | No doc names the command. Clearing is `OWNER.cmd approve-plugin <id>` (`owner_cli.py:77-103`). `plugin-health.json` is never mentioned |
| PLUGIN-GUIDE.md:42 "You may use the standard library (re, json, datetime, hashlib, fnmatch)" | A short allow-list only (`loader.py:38-41`). `fnmatch` and `pathlib` are refused (probe), and `os` is refused outside sources |
| PLUGIN-GUIDE.md:80 cli tool: "leave out `entry`" | Refused: "missing field entry" (`loader.py:128`). It must be `"entry": ""` |
| PLUGIN-GUIDE.md:75 "a model name is reserved" | Any non-empty text is accepted (`loader.py:187`) |
| PLUGIN-GUIDE.md:74 "ui … windows, unless granted" | Owner notifiers can never import tkinter or ctypes (`loader.py:288-293`), so the grant does nothing |
| PLUGIN-GUIDE.md:70 read: kernel refuses "reading anything else" | `read` is never checked at runtime (`pipeline.py:69-77`) |
| PLUGIN-GUIDE.md:38 `subscribes` | The handler must be named `on_event(ctx, event)` (`pipeline.py:382`). Not documented |
| PLUGIN-GUIDE.md source slot row | A source must emit `source.completed`, or every sweep is "capped" (`pipeline.py:491-497`). Not documented |
| PLUGIN-GUIDE.md:43 "Sneaky workarounds are caught by the audit hook" | Reads are never refused, and the getattr alias passes the scan (should-fix 9) |
| findings.md text: "+N more … (run: python sentinel.py status)" | `status` prints counts only, no list (`cli.py:190-218`) |
| findings.md, status and sweep say `python owner_cli.py …` | The docs teach `OWNER.cmd` and `py` |
| OWNER-QUICKSTART.md:30 "if it says capped, it hit the 300-second time cap" | Also the 20,000-file cap (`pipeline.py:433`). Popups are skipped on capped sweeps, which is not mentioned |
| README.md:24 STOP: "She halts within one file" | `STOP-SENTINEL.cmd:19` also runs `schtasks /End`, a hard kill of a scheduled sweep (M3) |
| README.md:64 "just prints"; OWNER-QUICKSTART.md:60 "It runs nothing itself" | INSTALL-TASK runs `sentinel.py task-xml`, which writes `sweep-task.xml` into the data folder (`cli.py:381-382`) |
| OWNER.cmd help text lists dismiss, approve, reopen | `clear-trip` and `approve-plugin` exist too (`owner_cli.py:3-7`) |

Checked and correct: `OWNER.cmd`, `plugins list|doctor`, `look`, `review`, `explain`, `note`, `status`, `doctor`, `tool run`/`run`, `task-xml` (used by INSTALL-TASK), `decisions.jsonl`, `TRIPPED`, the status.json fields, the event file name and shape, and the folder names.

---

## Nice-to-have
- `look` on a folder walks the whole root and filters afterwards (`pipeline.py:403-419`, `392-399`). Start the walk at that folder.
- The findings.md header "N files seen" counts only this sweep's part of a walk that spans several sweeps, so the sweep that completes the walk shows a tiny number.
- The opt-in older-drafts check re-reads both files of every likely pair on every sweep (`check.duplicates/module.py:321-326`). Cache each pair's result by the two content hashes.
- In `write_report`, the line `rest = [r for r in recs if r not in pings]` compares whole records (`pipeline.py:822`). Use a set of ids.
- `take_item` counts files that vanished, or were refused for other reasons, as `deny` (`pipeline.py:464-466`).
- Leftover `*.tmp-<pid>` and `.damaged-<time>` files pile up in the data folder, because she never deletes. Mention it in the README.
- `status` loads and runs every plug-in's code just to list the refused ones (`cli.py:215`). Inspecting them without running would do.
- The walk and the kernel read globs differently: `fnmatch` in `config.py:198`, while `walk.py:132-137` treats `[` literally.
- `config.normalise` crashes with a traceback when `ping_list`, `allow_list` or `decisions` is null (`config.py:117-118`). Every unexpected error is printed as a raw traceback.
- A hand-written decision without a time offset crashes `load_health` before the safety net (`pipeline.py:301`, `353-354`).
- Keeping the last 5,000 notified ids takes them from a set, so the ones dropped are random rather than the oldest (`pipeline.py:696`).
- Finding `data` (the duplicates "original", the facts "values") is dropped before logging. Consider a short, safe, plain-text "detail" field.

---

## What is solid
- **The walk (`walk.py` and the `source.fs` copy):**
  - It never follows links or junctions, and fails closed on unknown reparse tags.
  - It leaves online-only OneDrive files alone.
  - Nested and duplicate roots are walked once.
  - A stop or cap saves the exact place, so the next sweep re-hands the last file instead of skipping it.
  - A test keeps the two copies identical.
- **Writes:**
  - Atomic: temp file, fsync, then a swap with retries on Windows.
  - Log lines are fsync'd and hash-chained, and a half-written line is closed off.
  - The next id and the known fingerprints are rebuilt from the log, so a state file behind the log cannot reuse finding ids (tested).
  - Pings are saved as notified *before* the popup shows, so a crash in the popup never repeats one.
- **The loader:**
  - It hashes the folder, then scans and compiles the same bytes, so a swapped file never runs.
  - The manifest check is strict (unknown fields, slots and capabilities are refused; mcp and action are refused).
  - All 8 built-ins match the lock file.
- **The secrets check:**
  - It never keeps the value or the line text.
  - It refuses to emit any finding that contains the value.
  - Its key is built with a keyed one-way hash (hmac).
  - It caches results per file content and never caches a half-read file.
  - The probe log showed no leaks, and the tests cover it too.
- **The refs check:** it never probes outside the roots. Climbing links are mapped by folder names only, and the tests prove it.
- **STOP:** it is checked per item in sources, per read, per finding, and once more just before notify.
- **Errors:** three persisted errors disable a plug-in, and more than 5 errors in one sweep write TRIPPED.
- **Events:** path-named keys are stripped and strings are masked. status.json has exactly the CONTRACT shape.
- **Fingerprint keys:** none contain line numbers, summaries or counts, except the secrets overflow (should-fix 5).
- **Warm sweeps are fast** thanks to the content-hash caches: 2.6 s for 6,000 files.
- **The task file** is created turned off, skips a new start if a sweep is still running (IgnoreNew), runs only as the logged-in user without admin rights, and its commands are printed, never run.

## Not checked
- Anything on Windows:
  - popup focus behaviour;
  - below-normal priority;
  - the `msvcrt` single-instance lock;
  - `realpath` returning `\\?\` long paths, which would make `inside()` refuse deep files;
  - whether a `realpath` or exists probe on an online-only OneDrive link target makes Windows download it;
  - real `schtasks` behaviour.
- Python 3.12 exactly (the tests ran on 3.13).
- The research maps R1–R8.
- `RULES.md` and `FACTS.md` in depth.
- The regular expressions under hostile input (could a crafted line make one run for a very long time?).
- Every assertion in `tests/fixtures.py` (863 lines) and the 185 tests. Only the ones named above were read closely.
- The v1 tests "in spirit" (only the carry-over test names were read).
