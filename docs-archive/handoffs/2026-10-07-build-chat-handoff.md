# Handoff: step 1 build moves to the other chat (Oct 7, 2026, about 1:00 pm)

**From:** the build chat (P1, P14, P2, P3, Codex review rounds, Tyler's checklist). **To:** Tyler's other chat, which also has work on GitHub (#11). This handoff replaces nothing; `handoffs/current-kickoff.md` stays the step 1 recipe card.

## 1. Goal
Take over the step 1 build in the `anima-hub` repo: get #7, #8 and #9 reviewed and merged in order, land #11, keep the records in one piece, then carry on with P0, P15 and P4 onward with Tyler, one draft pull request per part.

## 2. Done (checked Oct 7, about 1:05 pm, through GitHub's API unless noted)
- **P1 merged:** #6 → `main` at cda09d7.
- **Branch rules on `main`:** five required checks (Secret scan (gitleaks), Security scan (Semgrep), Hidden-character check, Address check, Tests), branch must be up to date, admins included (no bypass), pull request required, no force-push, no deletion.
- **Proof a failing test blocks merging:** throwaway draft #10 with a deliberate failing test; Tests failed as a required check; #10 closed, nothing merged.
- **#7 (P14 guard-rail hooks):** targets `main`, up to date, all five checks green at 1c2adbb, GitHub says clean. Not yet reviewed by Codex.
- **#8 (P2 release signing):** base `p14-guard-rail-hooks`, green at cdd0b91. **#9 (P3 bootstrap):** base `p02-release-signing`, green at 3942a3b. Neither reviewed by Codex.
- **Codex reviewed #6 five times;** every finding fixed and tested (address check over all history, archives and commit messages; pinned Python 3.13.16 and Node 22.23.3; gitleaks from its official build with a pinned fingerprint; stronger download-into-shell rule; explain-back questions on #6 to #9).
- **Tyler's Before Step 1 list (his word, plus Claude's checks where noted):** training off on ChatGPT and Claude; Gmail two-step on; Bitwarden recovery code on paper; unredacted files moved into six Bitwarden notes and deleted from Downloads (Claude checked by file name); the 7-old-keys check dropped by Tyler (decision logged).
- **P0 walkthrough written:** `handoffs/2026-10-07-p0-walkthrough.md` (Project; a repo copy is in `handoffs/` on the #9 branch). Item 1's integrity check done by Claude, read-only on Tyler's PC: the old-server copy matches the server's Oct 2 fingerprint and all 1,493 files match its file list; 8 secret-type files absent by design.

**Claimed, not checked:** Codex's "Include environments" switch (Tyler couldn't find it; still open). Bitwarden authenticator app not added yet (Tyler's word).

**In flight:** nothing. Everything is committed and pushed; no command was cut off.

## 3. Next, in order
1. **Records first.** The Project's `claude/status-ledger.md` is now the union of both chats (this chat had overwritten the other chat's Oct 7 lines; restored at about 1:00 pm). Treat the Project copy as the truth. #11's repo ledger is a slightly older superset; whichever pull request merges second refreshes `status-ledger.md` and `decision-log.md` from the Project copy instead of hand-merging.
2. **#11 (the other chat's docs).** Merge order is Tyler's call; docs-only, so it can go first. Afterwards bring `p14-guard-rail-hooks` up to date with `main` (merge, never rebase) and take the Project ledger for any conflict.
3. **#7:** Tyler comments `@codex review`. Fix real findings on the `p14-guard-rail-hooks` branch; Tyler marks it Ready for review and merges. Hook files live in `.claude/`: each edit shows Tyler an approval card.
4. **After #7 merges:** change #8's base to `main` (`gh api -X PATCH repos/<owner>/anima-hub/pulls/8 -f base=main`), merge `origin/main` into `p02-release-signing`, push, wait for green; then Codex, then Tyler merges. Same for #9 after #8.
5. **Branch tidy-up (Tyler's clicks only; the builder never deletes branches):** `p01-repo-groundwork`, `proof-failing-test-blocks-merge` and `docs-review-edits-oct6` are finished; Tyler can press "Delete branch" on GitHub.
6. **Tyler's open items:** the Bitwarden authenticator app; the Codex environments switch; the GitHub CLI (`gh`) on his PC before using P2; P0 (about 2 hours, from the walkthrough).
7. **Then:** P15's reviewer check, P4 to P13, one draft pull request each, stopping after each for Tyler. Nothing touches the server until P0 passes.
8. **Smaller leftovers:** copy pull request #4's fixes into the live design Claude Doc (rev 676); an older published history page still holds old server details (flagged on Oct 6, not addressed; Tyler's call).
9. **Parked (Tyler):** graphics style choices and the "System" overlay idea come after the imaging research; Tyler's **studio research** (games, videos, animation) is research only and he'll add it to GitHub later today; it gets a research-index line, nothing built.

## 4. Stop line
Stop and get Tyler's yes before anything that:
1. spends money, or adds a paid plan, top-up, key or account;
2. can't be undone (deletes, overwrites without a backup, force-push, database resets or migrations);
3. loosens, removes or moves a safety lock, backup, monitoring or emergency stop;
4. changes what an agent may do (tools, write access, budget, reviewer, permissions);
5. touches secrets, keys, login files, or private or other people's data;
6. changes system or account settings (services, scheduled jobs, packages, firewall or VPN, users, repo or bucket visibility);
7. posts, sends, publishes or shares anything outside Tyler's private workspace, or acts as Tyler (sign-ups, purchases, messages);
8. creates something that runs on its own (scheduled task, always-on agent, loop that spends);
9. isn't on the approved plan or this handoff's list.
Also never: push to `main`, merge your own pull request, force-push, reset --hard, delete branches or tags, touch the server. Finish or roll back the current step first.

## 5. Read first (in order)
1. `AGENTS.md` and `REVIEW.md` on `main` in the anima-hub repo.
2. `claude/status-ledger.md` (Project): the top block and the Oct 7 history.
3. This handoff.
4. `handoffs/current-kickoff.md` (Project and repo): the P-part recipe cards.
5. `decisions/decision-log.md` (Project): the Oct 7 lines.
6. `handoffs/2026-10-07-p0-walkthrough.md` (Project) when P0 starts.

## 6. Rules in force, and tips learned today
- AGENTS.md's house rules; Builder Kit skills (rick-mode, safe-actions, change-checklist, finish-check). Secrets and server details live only in Bitwarden and Tyler's paper sheet; never in docs, chat or the repo.
- **Guard hooks are live only when `.claude/` is on the checked-out branch.** Until #7 merges, that means only the `p14`, `p02` and `p03` branches.
- **Hook false alarm:** the command guard reads the first word after `&&`, `|`, `;`, `(` or a backtick even inside quoted text or here-documents, so text like "sudo" or "systemctl" in a heredoc gets blocked. Write long text with the Write tool to a file, then pass the file (pull request bodies: `-F body=@file`).
- Stacked pull requests: after each merge, retarget the next one to `main` and merge `main` into it (no rebase). Carry fixes forward by merging down the stack.
- Local fetch: run `git config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'` once, or `origin/main` goes stale.
- **Codex review loops:** Tyler's ChatGPT usage is limited. When a review only finds new rare edge cases (not a broken fix or a secrets or safety gap), recommend merging and logging the rest, rather than another round. Claude posts `@codex review` only when Tyler asks.
- New parts: the test file's first line `# covers: <paths>` tells the hooks what it covers; no `.claude/` edit is needed.
- **Project records:** read the Project doc fresh right before writing it, and write the merged result. A whole-file write over a stale copy wipes the other chat's lines; that happened today.

## 7. Open questions for Tyler (don't decide them)
- The merge order of #11 against #7.
- P15's reviewer check next, or P4 first.
- Whether to run more Codex rounds on #7 to #9, or merge after one clean-enough round.

## 8. Budget
An ordinary build session, no helpers needed (max 0 unless Tyler says). Paid AI for Anima stays at C$0. The US$250 build credit ends Nov 4, 11:59 PM Pacific. Model: Opus 5.5 for builds, Sonnet 5.5 for quick work (Tyler's rule).

## 9. Results go back to
One dated line per piece of work in `claude/status-ledger.md` history (Project, read fresh first), decisions in `decisions/decision-log.md`, and the same files in the repo through a pull request. Each line says what was done (with how it was checked), what wasn't, what went differently, and follow-ups for Tyler.
