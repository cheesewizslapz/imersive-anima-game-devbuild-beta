# Mother Sentinel v1: results and addendum

Written Oct 11, 2026, about 10:35 pm Saskatchewan time. Follows `handoffs/2026-10-11-mother-sentinel-build-handoff.md`.
Status ladder: **Built and tested** (fake folder), **run three times for real, read-only, by hand** (Docs only, then all of C:\LocalStudio, then that plus his whole user folder). Not scheduled. No popup has been seen on his screen yet.

## Where she lives
- Code: `C:\LocalStudio\Tools\mother-sentinel\` (sentinel.py, notify.py, config.json, tests, RUN-SENTINEL.cmd, STOP-SENTINEL.cmd, ms-bundle.tgz = the install bundle).
- Her data: `C:\LocalStudio\Sentinel-Data\` (log\sentinel-log.jsonl, findings.md, index.json, state.json, ping-list.json).
- Nothing outside those two folders was written. No schedule, no downloads, no network, no Git repo yet (not created; local Git is a Tyler yes/no).

## Done, and how it was checked
- Six tests on a fake folder pass: all four checks fire, the secret text is never stored in any of her files, a second sweep logs nothing twice and edits none of the watched files, the stop flag halts a sweep, the popup cap holds, the deny list skips `.git` and `.env`.
- First real run: 22 files read in the Docs folder, 22 new findings (all log-tier, 0 ping-tier): 19 broken references and 3 version conflicts, 0 secrets, 0 duplicates. Finished in seconds (not timed exactly).
- Hand-checked: F-0013 is real (the Docs folder has no `design\` folder; those docs live in the Project, not on the PC). The version findings are real mentions but noisy.
- Her checks run: duplicates, broken references, conflicting facts (five fact keys: VRAM, RAM, Godot, Blender and Python versions), exposed secrets.

## Not done / differences
- **Popup not seen.** Tkinter can't run in the Linux workspace Claude used. Tyler's first double-click of RUN-SENTINEL.cmd on Windows is the first real test of that part. It only pops for a secret-tier finding, so a normal run shows none.
- **Second folder (Q1) not chosen.** v1 watches `C:\LocalStudio\Docs` only. 19 of the 22 findings are references to Project docs (`design\`, `decisions\`, `claude\`) that don't exist on the PC. That is a real gap in what the PC holds, and also tells us the second folder matters.
- **Version-conflict check is noisy**: it flags every old version number that a doc mentions in passing (Godot 4.1 to 4.7). Next fix: only compare lines that say "current", "using" or "installed".
- PDFs skipped (Q3). Local Git repo not made. Independent code read by a second helper not done. Status-ledger line not written (re-read first).
- Python on the PC was checked only as 3.12.10 from the ledger; the sweep ran on Python 3.10 in the workspace. She uses nothing newer, so 3.12 should be fine.

## Ideas added after the handoff (decision log MS-11 to MS-14)
- Her look is not a concern now (MS-11).
- She learns (MS-12): v1 shape is that a finding Tyler dismisses in `decisions.json` is never re-raised; real learning comes with the local model.
- In-the-moment helper commands (MS-13): "look at this", "make a note", "go through this document", "run this tool". v1 has notes: `python sentinel.py note "text"` appends to `notes.md` in her data folder.
- TikTok screenshots kept as inspiration; copy to ArtReferences waits for his yes. Time box loosened: no hard 3-hour limit (MS-14).

## Runs 2 and 3: the whole studio, then the whole user folder (added ~11:35 pm)
Tyler: "she should watch everything... unrestricted and safeguarded." Scope is now `C:\LocalStudio` plus `%USERPROFILE%` (config.json). Not included yet: other drives, other users' folders, Windows and Program Files.
- Run 2 (all of LocalStudio): 2,912 files in 70 s; 845 new findings: 819 duplicates (mostly generated copies under `fixer\out`, `fixer\orig` and the avatar notes in two places), 23 broken references, 3 version conflicts, 0 secrets.
- Run 3 (plus the user folder): 5,363 files in 166 s (through the slow Linux-side mount; native Windows will be faster); 752 new findings: 625 duplicates (1,275 of the evidence entries sit under `Documents\Codex`), 114 broken references, 5 fact conflicts, **8 possible secrets**.
- The 8 secret pings, hand-checked by shape only (letters and digits masked, nothing printed): F-1612 to F-1617 are library code in a package cache under `Documents\Codex\...\uv-cache` (false alarms; package caches are now on her skip list). F-1618 is a prose line in a OneDrive note that mentions a key header (false alarm). **F-1619** (`OneDrive\Documents\claude and other info\...GMGN OpenAPI read-only setup.txt`, line 2198) looks like a real key inside a web address in a saved transcript. Tyler: open it, and if it is live, rotate it on that service. Claude did not open or print it.
- Safeguards added to the skip list for the wide scope: `.ssh`, `.aws`, `.gnupg`, AppData, browser data folders, Windows and Program Files, `.bitcoinlib`, `btcrecover`, `.config`, `.cache`, `.codex`, `.agents`, `.vscode`, `site-packages`, `uv-cache`, `.venv`, `pip-cache`, `.npm`, `.cargo`. The existing key, env and password-file rules stay.
- Tests still pass (6 of 6). A grep of the code shows no network modules.
- `RUN-SENTINEL.cmd` now tries the `py` launcher first, then `python`.
- Noise to fix next: group duplicates by folder and skip generated copies; make the version check only compare "current" or "installed" lines. The 1,597-line log is valid JSON Lines; `findings.md` lists every open item.
- Suggested dismissals (Tyler's call, in `decisions.json`): F-1612 to F-1618.

## Questions for Tyler
1. Second folder to watch (Q1)? 2. Okay to make a local Git history for her code? 3. Fix the noisy version check next? 4. Schedule: still OFF until you say on.

## Usage
One session, no helpers, no spend beyond plan usage.
