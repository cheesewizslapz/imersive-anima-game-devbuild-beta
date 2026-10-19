# Records to merge: v3.1 (Oct 12, 2026, written about 9:25 am Saskatchewan)

**Temporary companion to `claude/2026-10-08-records-to-merge.md`.** That file is about 22 KB and saving it rewrites the whole file, so today's lines live here instead of risking a full rewrite. Fold both into the status ledger and decision log in one line-level edit, then move both files to archive/. Written by the world-build lead (Claude), from work checked this session.

## For claude/status-ledger.md, History, 2026-10-12 (morning addendum, add above the Mother Sentinel addendum)

- **About 12:36 to 9:20 am: handoff recovered, v3.1 merged, tested and installed on the PC** (world-build session, new lead chat, Claude).
  - **Recovery:** the handoff pointed at a cloud folder that only the old chat could reach (every chat has its own workspace). At Tyler's paste, the old chat packed 18 folders into two batches on the PC: `LocalStudio\_staging\handoff-2026-10-12` (117 parts, 1.09 GB). All 117 parts SHA-1 OK; 9,649 files checked after unpacking. Both helpers left running at handoff (menus_v1, paint_existing) had finished.
  - **Where the work ran:** the PC's own Linux workspace (the desktop app's), reading the parts in place. This was Tyler's pick, because his upload ran about 28 MB per try (about 40 minutes for 1 GB). Godot 4.7.2 Linux was downloaded there at Tyler's yes (official GitHub release, 77.9 MB, SHA-512 matched Godot's published list); it is temporary, and nothing was installed on Windows.
  - **Merge:** before merging, the cloud v3 build was checked identical to the PC's v3 (2,980 files). Four copies were merged onto it: planet view, picker grid, menus, painted characters. 69 files taken, 1 auto-merged (settings.gd), 2 clashes fixed by keeping both sides (world_map_ui.gd variables, run_all.sh entries).
  - **Fixes:**
    - The sparring test counts only the ring (8 own targets, 0 others inside; the 5 roaming monsters are allowed).
    - The picker's "K cycles every character" setting is registered in the new settings registry. A real bug: after the merge it existed only in the old list and could not be changed.
    - The menus test reads the expected version from VERSION.txt.
    - VERSION.txt keeps lines 1 and 2 for the in-game label, plus the version history.
    - The PC's two extra files (VERSION history, `tools/characters/avatar_shots_pc.gd`) were carried forward.
  - **Tests:** 15 of 15 suites, 478 checks, all pass on the final files; 0 script errors or warnings from our files.
  - **Ship:** an update of 1,003 files (65.3 MB, seven 9 MB parts) in `_staging\v3.1`, with apply4.py. apply4 differs from apply3 in one way: it keeps VERSION.txt's first two lines instead of overwriting them.
    - Rehearsed on a copy of the PC's v3: 4,220 files, 0 problems; six suites re-run on it pass.
    - Real install into `GameEngine\immersive-anima-v3.1`: 4,220 files, 0 problems.
    - Launchers **Play Immersive Anima v3.1** and **Open Immersive Anima v3.1** in LocalStudio. v3 untouched.
  - **Characters:** compare sheets were shown to Tyler beside the cards (`_staging\v3.1\previews`). Honest read: the front views are clearly closer to the cards; side and three-quarter views are muddy (29 to 35% of texels come straight from a card). Tyler chose painted in v3.1, to judge in-game against v3's flat ones; swapping back is a 4-file patch.
  - **Records:** the PC journal entry; Observatory rows (old lead marked done, new lead row, 4 events); this file; the next list.
  - **Lessons:**
    - Hand off files, not folder names.
    - Test the merged copy, not only each helper's copy: parallel helpers clash on shared plumbing.
    - Chain resumable steps with `&&`. One unpack ran before its copy step finished; it was caught from the progress file and redone in order.
    - The PC link dropped once mid-step; the resumable steps made that harmless.
  - **Not done / not checked:**
    - v3.1 on the RTX 4060: look, frame rate, and the menus over the live hub.
    - A desktop shortcut for v3.1 (the launcher is in LocalStudio only).
    - The GPU batch, the two stagger bugs, and unpacking the sources backup.
    - The old part sets in `LocalStudio\_staging` are not cleaned up (Tyler deletes). Keep `handoff-2026-10-12` until the GPU batch has used its tools and cut-outs: it is their only PC copy.

## For decisions/decision-log.md, 2026-10-12 (add in time order; Saskatchewan time)

- 2026-10-12 ~12:45 am · - · The old chat packs its cloud workspace onto the PC so the new lead chat can take over. · Tyler (Claude's recommendation) · world-build session
- 2026-10-12 ~8:20 am · - · Build v3.1 on the PC's own Linux workspace (no 1 GB upload); download Godot 4.7.2 Linux there for the tests. · Tyler (Claude's recommendations) · world-build session
- 2026-10-12 ~8:31 am · - · Work at a steady, more organized pace today; decisions after v3.1; Mother Sentinel will do organizing passes (Tyler writes her tools and skills today). · Tyler · world-build session
- 2026-10-12 ~9:00 am · - · v3.1 ships with the painted Korvax and Gorran so Tyler can judge them in-game against v3's flat ones. · Tyler (Claude's recommendation) · world-build session
- 2026-10-12 ~9:00 am · - · Claude installs v3.1 through the Linux workspace (rehearsed steps) instead of a paste block. · Tyler · world-build session

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
