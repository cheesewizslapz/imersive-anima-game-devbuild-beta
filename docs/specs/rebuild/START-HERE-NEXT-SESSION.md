# Start here: next session (rewritten 2026-10-29 late night)

**2026-11-02 update:** For current Varesh, Tyler's approved concept, latest picture instructions and team setup, read `docs/specs/rebuild/varesh/CODEX-TO-CLAUDE-2026-11-02.md`. Its newer instructions supersede conflicting older picture and schedule guidance below.

Previous version: git history of this file. Read this page and `studio/DECISIONS-DIGEST.md`, then only what each step names.

## 0. Rules (Tyler)
1. Re-read `studio/DECISIONS-DIGEST.md` before every step.
2. **Use what exists before building from scratch** (lesson of 2026-10-29: two hand-built chop attempts failed; the ready-made animator clip worked in one try). Research first, no trial and error, one failed attempt = stop and ask.
3. **Split work with Codex** (CLI `codex exec --dangerously-bypass-approvals-and-sandbox`, model gpt-6.1-terra) to save Claude usage; Claude checks every result and picture before Tyler sees it.
4. **Tyler does no chores:** Claude commits, opens AND merges its PRs, and runs `Tools\Sync-To-GitHub.cmd` (answering Y). Tyler only plays and judges.
5. Only show Tyler pictures that pass Claude's own look; say plainly what's still off. E is only for dialogue. Manly heroic references only.

## 1. The plan (one line each)
- **Big goal (AGENTS rule 7):** levels 1-40 playable in the v5 game, starting at the homestead, forest and gathering; rough stand-ins first, then polish while Tyler plays. Canon: `docs/review/full-game-design/`; route: `docs/specs/2026-10-19-play-plan-to-level-40.md`.
- **Done:** first playable opening, home to the inn, MQ01-MQ02 to level 8 (`first-playable-plan-2026-10-29.md` S1-S4), click controls, gather card, mannequin v5 body, approved chop (plain clip), stump from the real tree.
- **Now (in order, Tyler's list):**
  1. Stump: darker cut face, easier to spot (in progress 2026-10-29).
  2. **Fast, clean fighting animations** (Warrior A01/A02... with the 1.5 s GCD): use ready-made animator clips first (UAL packs already owned), same as the chop.
  3. Style frame (one approved in-engine look), face test, first effect, Teral snap kit.
  4. Then content past level 8: MQ03 onward toward level 10-20, using the play plan.
- **Open for Tyler:** double jump vs canon (OPEN-QUESTIONS 71); level 8 -> 10 XP gap (provisional kill XP + 3 side quests).

## 2. Where things live
- Game master: `C:\LocalStudio\GameEngine\immersive-anima-v5` (launch: desktop icon). Tests: `python -I tests/run_suite.py` there.
- Records: `journal/`, `STATUS.md`, `studio/DECISION-LOG.md`, `studio/RESEARCH-INDEX.md`.
- Chop evidence and parked two-handed work: `docs/specs/rebuild/gathering-visuals/`, journals of 2026-10-29.
