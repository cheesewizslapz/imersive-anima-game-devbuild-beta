# Mother Sentinel: steward plan (7 steps)

Agreed with Tyler by voice on Oct 12, 2026, around 12:30 pm Saskatchewan time. It builds on research/2026-10-12-mother-sentinel-steward-research.md. Status: **steps 1 to 4 and all five tentacles built** (Oct 12; see Progress). Steps 5, 6 and 7 are next. The 3D body work is on hold.

## Ground rules (Tyler)
- **She is for everything, not one project.** Her features belong to her and can point at any folder on the PC. Project-specific readers (Godot, Blender) are plug-ins; her core stays general.
- **Read-only, always.** She looks, remembers and tells the truth about what's there. She never decides or acts. Judgment stays with Tyler and the Claude session driving.
- **Only tools we make**, and every one is read-only unless Tyler deliberately decides otherwise and says yes before it runs.
- **Our Builder Kit skills stay with Claude.** She supplies the facts those skills use (what's where, what changed, who references X), so any chat can ask her instead of rediscovering the project.
- **"Nothing she needs is missing"**, not "as many tools as possible". Every skill or tool earns its place.
- **Labelled and fast.** Files get labels and she keeps a map, so finding anything is a lookup, not a search.

## Build order
1. **Map.** Three new lists beside her file index (named things inside files, connections between files, claims docs make) plus a version stamp. Plain Python, no installs, with a Godot text-file reader as a plug-in. Proven on a small test first as a standalone command. About 8 to 12 hours.
2. **Structure reports.** She proposes 3 to 5 moves per run with evidence, never a big reorganisation. A small label block at the top of docs (type, status, topic, updated, supersedes); test first that the Project keeps it intact.
3. **Drift checks.** Docs vs reality in four passes, cheapest first. Rule: never built = a plan, not drift; only "existed, then changed or vanished" counts.
4. **Self-tests and noise control.** A hidden fixture with planted faults so a blind check shows up; dismissal memory; a usefulness score per check. Put in early because it protects everything else.
5. **Brain.** Her reports go to Claude in chat now; later Claude Code's scripted mode on the Max login with no tools (read-only by construction).
6. **Builder Kit bridge.** A small read-only connector so the desktop app and Claude Code can ask her questions. Last because it needs the map.
7. **Skills and tools research.** A dedicated pass on what to build for her so she has everything her tasks need.

## Progress (Oct 12, 2026)
- **Step 1, map:** built (`map`, `refs`, `orphans`, `tidy` commands; Godot, markdown and data readers).
- **Step 2, structure reports:** built (`report`). First use: Tyler approved all 4 proposed moves for the Project docs (56 docs indexed, an exact duplicate removed, the old paste message archived, a label block tested on the status ledger; it survived the save).
- **Step 4, self-tests and noise control:** built. A daily trap folder of fake faults that every check must catch (a blind check turns the widget red); a dismissed finding comes back only when a file it was about is edited after the dismiss; `CHECK-SCORES.md` scores each check from what became of its findings, with the reason each one went away kept from Oct 12 on. All 4 checks pass their traps on the PC; 309 tests pass.
- **Step 3, drift (the code tentacle):** built (`drift`). On the Project docs: 2,014 claims read, 335 match the code, 0 real drift; 27 common-name cases (`plugin.json`, `SKILL.md`) dropped with the reason.
- **Tentacles:** all built, each with its own self-test trap (8 of 8 traps pass on the PC; 338 tests pass):
  - `health`: Godot pre-Play checks. v3.2: 0 problems; 8 doubtful cases dropped with reasons (for example the garage's mood dial, which is off until its two input actions are added).
  - `logs`: the debug tentacle. Godot, Blender crash reports and any `.log` under LocalStudio (PowerShell's UTF-16 logs included). First real find: the Oct 11 asset downloader hit HTTP 500 nine times at line 34 of `get_assets.ps1`.
  - `pack WORDS`: the build context pack. `pack boss dome monsters` gave the plan doc and 2 related docs, `monsters.json`, `moves.json`, `ambient_monster.gd`, and what uses each.
  - `live` / `LIVE.cmd`: the live tentacle (Windows). Tyler's calls: an allow-list (build apps only: Godot, Blender, Python, ComfyUI, PowerShell, plus his own additions; every other program is only a nameless memory total), and it runs only while a build app runs (a reading every 5 s). Crashes need a Windows crash report to count. Its Windows readings live in one file (`kernel/live_win.py`), the only new place allowed to make Windows system calls. Not yet run on Windows (first run is Tyler's).

## Tentacles (Tyler, Oct 12, about 2:45 to 3:05 pm)
When she reads a project, extra "tentacles" read what sits under it, so building gets faster and bugs show up sooner. Tyler picked all four and asked that they cover **everything going on**, not one project. Order: self-tests first (done), then the tentacles, so each new check arrives with its own trap.
1. **Code tentacle:** when a doc names a project, she follows it into the code and checks the doc still matches (merges with step 3, drift).
2. **Debug tentacle:** reads app error logs and ties each error to its file, line and most recent change. Tyler said yes to reading **any** app's logs, read-only: Godot, Blender, his own Python tools and others.
3. **Health checks:** static checks before pressing Play (missing node paths, signals wired to missing methods, input actions not defined, scenes with missing scripts). Godot first; other project types plug in the same way.
4. **Build context pack:** before a build chat starts, one short page with the files that matter for that feature, what links to them, recent changes and open problems.
5. **Live tentacle (Tyler chose "also live PC activity"):** crashes, and memory, processor and graphics spikes during builds and play tests. Still read-only. Tyler then picked an **allow-list** (only build apps are named) over a never-record list, and **"only while build apps run"** over sweep-time snapshots.

## Safety (unchanged)
Read-only on Tyler's files, no network from her kernel, never store or print secrets, nothing runs unattended without Tyler's yes, owner files changed only with his yes (backup first).
