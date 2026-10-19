# Handoff: Anima Hub Playground work (Oct 6, 2026, about 9:50 pm)

Written by Claude for a new session. Replaces nothing; the rolling kickoff (handoffs/current-kickoff.md) is for step 1 of the build and is separate.

## 1. Goal
Walk Tyler through the Playground in short bullets, take his picks on what to talk about or change (starting with dropping the 3-6-9 material and brainstorming what goes in its place), then make the approved sandbox fixes, honesty fixes first.

## 2. Where things stand
**Done (checked Oct 6 in this session):**
- The Playground is the private artifact "Anima Hub Playground" (https://claude.ai/artifact/T7HU7pp16NGAPVaKdfL9Dw), last updated Oct 5. Read today: four tabs (Organism, Living Body, Anima Map, Guide & research), about 650 KB in one file.
- The full review (research/2026-10-06-full-review-report.md, section C6) confirmed in the live code: "Energy books" can pass while Steer mode creates energy (audit F01), the guide wrongly says total energy stays the same, speeds of 10x and up take bigger steps so results change with speed (F04), and on phones the page hides its only sandbox label.
- Tyler's decisions: FR-D27 (honesty fixes first: weight steering by income and compare energy totals before and after, stamp the speed on every result, keep a SANDBOX tag visible on phones); Oct 6 evening (OPEN 31): the colony skin becomes a real rule cells bump into, and an Experiment panel gets built (same setup on several random starts, with a chart), both after the honesty fixes. Sandbox only, C$0.
- 3-6-9: the branch-schedule test was rejected twice (Oct 2 at 18 tries, Oct 3 at 162 tries; no special effect). In the Playground file it survives only as leftover engine code: a schedule table (`SCHEDULES`, with '369', '963' and others) and a `plan()` runner from the Bodies Playground engine. The Organism tab doesn't call them (it uses only the recipe scorer). It also lives on the Lab backlog (ledger OPEN 10) and in the separate Bodies Playground and Nine Bodies research pages.
- The Anima Map tab is an embedded old copy of the Map (version 23). It still says "the president", "the Presidency" and "Neon Citadel". The real Map was updated Oct 6 (Genius Ladder, "the boss", the Citadel, an out-of-date banner). Tyler's rule: any rename sweeps every page in the same pass.

**Claimed, not checked:** the other 25 audit findings (F02, F03, F05 to F27) come from ChatGPT's audit of an offline copy; each must be checked against the live code before fixing (ledger OPEN 35).

**In flight:** nothing started on the Playground in this session.

## 3. Next, in order
1. Read the Playground's live code and the audit list (section 5) before talking. Then give Tyler the bullet summary in section 8, one topic at a time, and record his picks.
2. 3-6-9: with Tyler, decide what "remove" covers (the leftover engine code, OPEN 10 on the Lab backlog, the Bodies Playground and Nine Bodies pages). Pages are archived records, so changing or retiring them needs his yes. Then brainstorm what could take its place; ideas go to the Brain Inbox or the ledger, not straight into the build.
3. Honesty fixes (FR-D27), one at a time, each checked: F01 steering weighted by income with a before/after energy check, plus the guide sentence corrected; F04 a fixed step size at every speed (speed changes steps per frame, not step size) and the speed stamped on results; the SANDBOX tag kept visible on phones.
4. Sweep the embedded Map: replace the embedded copy with the current Map (read the live Map first), so the Playground shows no old names.
5. Then, only with Tyler's go: F02 and F03 (the other high audit findings) after checking them; the colony-skin rule; the Experiment panel (use the audit's fair-experiment table: same seeds, one change at a time, failures shown).
6. After each change: a syntax check of every script, one browser look, then publish to the same artifact URL.

## 4. Stop line
Stop for anything not on this list, and for everything on safe-actions' Ask-Tyler-first list. Stop and get Tyler's yes before anything that:
1. spends money, or adds a paid plan, top-up, key or account;
2. can't be undone (deletes, overwrites without a backup, force-push, database resets or migrations);
3. loosens, removes or moves a safety lock, backup, monitoring or emergency stop;
4. changes what an agent may do (tools, write access, budget, reviewer, permissions);
5. touches secrets, keys, login files, or private or other people's data;
6. changes system or account settings (services, scheduled jobs, packages, firewall or VPN, users, repo or bucket visibility);
7. posts, sends, publishes or shares anything outside Tyler's private workspace, or acts as Tyler (sign-ups, purchases, messages);
8. creates something that runs on its own (scheduled task, always-on agent, loop that spends);
9. isn't on the approved plan or handoff list.
Also: never edit Master Design v2 or the kickoff; never touch the server, the PC or the GitHub repo; never change the Playground's sharing; never change or retire another page without Tyler's yes. Stop at a clean point: finish or roll back the current fix.

## 5. Read first (in this order)
1. claude/status-ledger.md: "Start here", OPEN 10, 31 and 35 (Claude Project "Anima-hub").
2. research/2026-10-06-full-review-report.md, section C6 (Project).
3. archive/research/2026-10-05-chatgpt-anima-hub-review.md, section 8 and Appendix B (the F01 to F27 list and the fair-experiment table) (Project).
4. ideas/2026-10-03-anima-hub-playground-foundation.md (Project).
5. The live Playground artifact (link above): read the code, don't rely on this summary.

## 6. Rules in force
- Builder Kit skills: rick-mode always; change-checklist before and after each fix; debug-and-verify before saying anything is fixed; experiment-judge before claiming any experiment result; finish-check before publishing.
- Before overwriting the artifact, keep the current version's HTML in a dated rollback file (the artifact also keeps its own version history).
- Every animation and number shows something real; demo data is labelled. Nothing in the Playground writes to the real brain.
- Plain English for Tyler; explain a term the first time it's used. Canadian dollars for any price.
- No secrets, addresses or key names in anything written.

## 7. Open questions for Tyler (the session must not decide these)
- What "remove the 3-6-9 stuff" covers, and what to try in its place.
- Which audit findings beyond the honesty fixes get fixed, and in what order.
- Whether the free experiments from the research (regeneration timing, keep some non-best children, judge ancestors by their descendants, skip near-duplicate children) go into the Experiment panel.

## 8. The short summary to show Tyler
**What it is:** a sandbox lab, separate from the real brain. Four tabs: Organism (living bodies of cells that earn energy, split, die, bud new bodies, fight attackers), Living Body (the brain mock-up), Anima Map (an old embedded copy) and Guide & research.
**What's in the Organism tab:** a Goal box you type or speak into (Steer or Watch), presets, layer switches for your ideas (spark loop, no inbreeding, reach back, membrane, reaper, several nuclei, attackers, budding), vital signs, a family tree, charts, cell types that emerge on their own, dissect and labels, up to 100 years at any speed.
**Known problems (checked):** Steer mode can create energy while the "Energy books" check still passes; results change with playback speed; the sandbox label disappears on phones; the embedded Map has the old names.
**Known problems (from the audit, not checked yet):** 25 more, such as an attacker comparison that isn't fair (F02), a dead colony that can score well on a goal (F03), goal reading that drops numbers (F10), work that isn't saved on refresh (F16).
**Already decided:** honesty fixes first; then the colony skin as a real rule and an Experiment panel.
**3-6-9:** tested twice, no effect. It's leftover code in this page plus a Lab backlog item and two old research pages. Tyler wants it out and a talk about what goes in its place.

## 9. Budget
- Spend: C$0 (sandbox only; no paid AI calls, no paid services).
- Model: Opus 5.5 (Tyler's rule for builds).
- Helpers: at most 1, for an independent check of a fix before it ships.
- Time: no time box; Tyler sets the pace, one topic at a time.

## 10. Results go back to
A dated line in claude/status-ledger.md history (what was fixed and how it was checked, what wasn't done, what went differently, follow-ups for Tyler); decisions in decisions/decision-log.md; the Playground's new version number. Update OPEN 10, 31 and 35.
