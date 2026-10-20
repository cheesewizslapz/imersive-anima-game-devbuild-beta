# Research index and agent rules v2 — Claude (cloud), 2026-10-19

## Goal
Tyler has a lot of research and will add more. He wants it accessible to every agent, and wants any AI starting to build to read the research, do more when needed, and journal. Done meant: one index in the repo, the rule in the files agents read first, and the key research copied into the repo.

## What was made
- `studio/RESEARCH-INDEX.md` (rules plus topic tables with locations, dates and status).
- `AGENTS.md` version 2: read step 4 (research index), hard rule 8 (journal as you work) and new rule 9 (research first, extend the index when there is a gap).
- Same rule added to `.claude/agents/game-designer.md`, `.claude/agents/studio-worker.md`, `.claude/skills/research/SKILL.md`, `.claude/skills/journal-entry/SKILL.md`, `studio/QUICK-CONTEXT.md`, `studio/console-agent-prompt.md`.
- Copied into `docs/research/`: gathering methods report, alien-jungle soundscape, natural-motion pack, weapons-and-grips plan, weapon/skill research prompt.
- Branch `studio/research-index`, pull request for Tyler.

## Wins
- Every agent entry point (AGENTS.md read order, both agent files, console prompt, quick context) now points at the same index; CLAUDE.md imports AGENTS.md so Claude Code gets it too.

## Fails
- Not every research doc is in the repo: the Oct 13-18 Project docs (attach-system digest, xslash handoffs, review pack, sim research) are listed in the index as Project docs and are not copied. Codex and API agents cannot read them until copied.
- Rules in files only help if the agent obeys them; nothing enforces them. Untested whether agents follow rule 9 in practice.

## What went right (process)
- Put the index in an agent-owned folder (`studio/`) so the PC sync cannot overwrite it.

## What went wrong (process)
- The research was scattered across five places (repo docs, anima-hub history, docs-archive, Project docs, PC folders), which is why "we did this before" was hard to answer.

## Tools and tricks
- None new.

## Lessons
- One index file that every agent reads first beats several folders nobody lists. (Promote if it holds up.)

## Numbers
- Index lists about 25 entries; 5 files copied (about 70 KB).

## Untested / open
- Whether the sync script carries `docs/research/` new files correctly (it copies PC to repo with no deletes, so repo-only files should be kept).
- Copying the remaining Oct 13-18 Project docs into the repo, and adding any new research Tyler supplies.

## Honest rating
6/10 as progress: the structure is right, but it only pays off once agents follow it and more research is indexed.
