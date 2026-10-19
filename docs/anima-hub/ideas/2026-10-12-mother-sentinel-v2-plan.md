# Mother Sentinel v2: one-page plan

Written Oct 12, 2026, about 12:25 am Saskatchewan time, by Claude for Tyler's yes. Size: **Big** (a new core and a plug-in system; touches private data).
Status: plan ready for Tyler's yes. Nothing of v2 is built. v1 keeps running untouched until v2 passes its tests on the PC.
Sources: nine agent reports in the Project under `research/2026-10-12-mother-sentinel-v2-research/` (R1 plug-ins, R2 secrets, R3 change detection, R4 children and the shared record, R5 local judge model, R6 Windows integration, R7 facts/duplicates/references, R8 agent safety, D1 architecture).

## Goal
Rebuild her as a small, stable core (the **kernel**: the part that rarely changes) plus six plug-in slots, so any tool can be plugged in later and her underlying software can grow without a rewrite. Brick: the plumbing every later phase stands on. Unlocks: child sentinels, the local model, the widget app, the activity page, the orbs, voice, phone. Visuals: none in v2; the widget and activity page get their read-only hooks only.

## What she becomes
- **Three folders, three owners.** Code (`Tools\mother-sentinel\`), owner files (`Sentinel-Owner\`: config, ping list, allow-list, decisions, your plug-ins; she never writes there), data (`Sentinel-Data\`: her only write zone). Fixes a v1 gap: the ping list and decisions sat where she can write.
- **Six slots:** source (where she reads), check, judge (needs-human now; local model later), notifier (popup now; phone, widget later), tool (any outside program or Python module described by a manifest, a small JSON label), action (refused for now). Plug-ins load only if your allow-list names them with a hash (a fingerprint of their exact bytes), so an edited plug-in stops loading until you re-approve it.
- **Safeguards in code, not just policy:** Python's built-in audit hook (a tripwire that sees every file write, rename, network socket and program start) refuses writes outside her data folder, any network, any program start except an allow-listed tool. Fail-closed everywhere: no config = won't run; unknown plug-in word = refused; plug-in error = skipped; 3 errors = that plug-in off; too many = TRIPPED flag, she stops until you reset.
- **One shared record, one writer.** Append-only JSON Lines; every status change is a new line; each line carries the hash of the one before (tamper-evident). Children (later) write only their own outbox; she checks and copies in. A monthly `events` file and `status.json` are what the widget and activity page will read.
- **Checks that are right more often:** facts compare only lines that assert a current value, keyed by scope (PC / server / workspace), newest dated wins, older ones become "stale"; duplicates roll up to one finding per folder pair, generated folders (out, orig, build, backup) collapse to one info line; references skip code blocks, add wiki-links, images and anchors, one finding per missing target, Project-only paths roll into one line; secrets use provider rules plus one filtered generic rule with entropy, and the dismiss key is a salted hash of the value, never the line number.
- **Faster, resumable sweeps:** scandir walk (no extra call per file), SQLite index (built in), resume after the time cap instead of restarting, only changed files re-read, background disk priority.
- **Windows bits:** popup that never steals focus; single-instance lock; Task Scheduler job from an XML file, created DISABLED, priority 7 (below normal), 10-minute limit, only with your yes; STOP also ends and disables the task.

## Options
| Route | Cost | Gives | Gives up |
|---|---|---|---|
| **A (my pick): stdlib-only v2 as above** | $0, plan usage, 1.5 to 3 hours with agents | everything above, no installs, inspectable | near-duplicate detection stays opt-in and slow (pure Python) |
| B: A plus outside packages (pluggy, watchdog, jsonschema, gitleaks) | $0 money, each needs a security review and your yes | more proven parts, live watching | installs, upkeep, a thread model that breaks the one-thread rule |
| C: A plus a separate low-rights Windows user for her | setup friction | real OS-level read-only | needed before she can take actions, not before |
Cheapest proof: route A, tests on a fixture folder plus one real sweep on the PC, before anything is scheduled.

## Think ahead
Prepare now: events file and status.json (~80 lines, else retrofit every stage); audit hook (~50 lines, else plug-ins get built assuming freedom); manifest + hashed allow-list (~150 lines, else re-paper every plug-in); fingerprint recipes and numeric ids (small now, a log rewrite later); hash-chained log lines (small now, breaks the chain later). Later: SQLite for parallel children, model judge, MCP, actions, live watching. Do not build yet: widget, activity page, orbs, voice, 3D view, phone, screen awareness (each has its one hook named in D1).
Lock-ins: the log line format, the manifest field names and the fingerprint recipes are the hard-to-undo choices, so v2 settles them. Loopback (the PC talking to itself at 127.0.0.1) is refused in v2; the local model later needs it, so that is a question below.
Migration: the old log stays as history. New fingerprint recipes mean the current 1,597 findings get re-numbered once; nothing was dismissed yet, so nothing is lost.

## Must not change
Read-only on your files; secrets never stored or printed; schedule off until your yes; STOP file works; $0; nothing installs itself; she never writes her own rules.

## Likely failures and kill signals
Audit hook plus Tkinter untested on Windows (fallback: console notifier, popup bug filed). Task creation as a normal user unconfirmed (one test with your yes). Kill signals: tests fail on the PC; a sweep passes 10 minutes; any write found outside her data folder; any network call in the code scan. On a kill signal v1 stays in place and v2 is not switched in.

## How we'll know it worked
All v2 tests pass on the PC (fixture cases, overstep fakes refused, no-network and write-gate code scans); one real sweep of both roots finishes inside the cap; findings.md is shorter and every top-10 finding hand-checks as real; an independent agent that did not write the code finds no write path outside her data folder.

## Cost
$0 money. Plan usage: heavy (research used nine Opus agents; the build uses about eight more plus three reviewers). Time: 1.5 to 3 hours, medium confidence.

## Questions for Tyler (the build does not decide these)
1. Build route A as designed? 2. Take the internet findings listed above into the build (your rule: nothing from the web without your yes)? 3. Does "zero network" include loopback? (Recommended: refused now, allowed later only inside a plug-in you enable, for the local model.) 4. Dismiss/approve through a small owner-only command that appends to decisions.jsonl, or hand-edit the file?
Not checked: anything on Windows itself (the workspace is Linux); Python 3.12.10 on the PC is from the ledger.
