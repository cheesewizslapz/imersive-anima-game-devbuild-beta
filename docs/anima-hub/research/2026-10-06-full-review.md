<!-- Saved Oct 6, 2026 from the chat "Anima-hub project setup". The council reports are model output to be checked, not decisions. Leak-scanned: key paths and names removed. -->

# Anima full review, Oct 6, 2026: handoff and council reports

## Handoff (for the next chat in the Anima Project)

Written Oct 6, 2026, about 3:10 pm Saskatchewan time, by Claude in the chat "Anima-hub project setup". Tyler moved the work to a fresh chat so nothing slows down. Tag: Claude.

**Goal:** finish Tyler's full review of Anima: turn the readers' and council's raw findings into one checked, ranked report, then walk Tyler through the decisions it needs, one at a time.

### Done (checked)
- **Friend access decided:** three decision-log lines dated Oct 6 ~11:01 am (two rooms, owner and guest roles, guest spend caps). The saved log was read back and matched byte for byte. These decisions are not yet in the Master Design (finding below).
- **Status ledger fixed:** its top no longer says pull request #2 is open. It has a new standing rule, "Always check GitHub too" (Tyler, Oct 6 ~11:21 am), and history lines for today. Read back, byte-identical.
- **Pull request #2:** merged Oct 6 8:49 am (GitHub's API, checked ~11:25 am; main at 106e323).
- **Pull request #3 opened** (~11:35 am, branch docs-oct4-6-sync): brings GitHub's decision log, ledger, research index and design copy (rev 625 → 626) up to the Project's versions. It was open, not merged, when made. Tyler clicks Merge.
- **Phase 1, readers:** 12 readers (R1–R11 plus R5a/R5b) read everything:
  - all 99 Project files, archive included;
  - all 18 memory files;
  - 31 of Tyler's published pages;
  - the diffs between every saved design version, locked → rev 626;
  - the 5 past chats in this Project.

  Each reader's notes end with a coverage list. Bundled as archive/research/2026-10-06-full-review-reader-notes.md (key paths and names removed).
- **Phase 2, council:** 5 of 6 seats wrote reports, saved below:
  - C1, the Auditor;
  - C2, efficiency and money;
  - C3, the Guardian (security);
  - C5, Tyler's everyday use;
  - C6, the chief architect.

### Claimed, not checked
- **Every council finding is still a lead.** None has been through the independent knock-down check yet.
- **One finding was already wrong:** it worried the $250 credit might not be claimed. Tyler confirmed it is claimed and being used on this build, as the records said. Drop anything like it.
- **Credit end date:** Nov 4, 11:59 PM Pacific, not Nov 5 (C2, citing Anthropic's help page). Re-check before changing any doc.
- **Branch protection:** main has none (C3, via GitHub's API). Re-check.
- **Old scheduled tasks:** three old disabled ones still hold the old server's address and key path (C3). Re-check.
- **Hosting:** paid only through Oct 26, with no auto-pay (from the records; C2).

### Next, in order
1. **Catch up** (catchup skill): read the ledger's Start here. Check pull request #3's status with GitHub's API (`gh api repos/cheesewizslapz/anima-hub/pulls/3`; read-only, Claude can't merge).
2. **Run the missing seat C4, the Inventor:** features and tools worth adding. Sources:
   - the readers' "Good ideas" sections;
   - its own web research on current tools: memory and retrieval, AI-call tracing, offline and phone use, SQLite backup, voice, safe web reading.

   Each pick is labelled "add now", "prepare a slot now, build later" or "later/maybe", with its cost and source. Adopt nothing found online without Tyler's yes.
3. **Merge everything into one report** (research/2026-10-06-full-review-report.md):
   - Deduplicate across seats and rank by impact.
   - For every item: plain-English why, evidence (file and line), the fix, cheap vs expensive route, cost now vs later, and whether Tyler must decide.
   - Check every item yourself against the live file or GitHub before it goes in, and cut anything already settled.
4. **Independent check:** a separate helper that didn't write the report tries to knock down each item. Fix or drop what fails. Run the finish-check.
5. **Give Tyler a one-page recap first** (bottom line, top items, decisions), then the full report.
6. **Walk the decisions one at a time** with clickable question cards. Nothing is changed in the design, kickoff, GitHub or any account until he says yes to that exact item.

### Stop line
Stop at a clean point (finish or roll back the current step) and ask Tyler before anything that:
1. spends money, or adds a paid plan, top-up, key or account;
2. can't be undone (deletes, overwrites without a backup, force-push, database resets or migrations);
3. loosens, removes or moves a safety lock, backup, monitoring or emergency stop;
4. changes what an agent may do (tools, write access, budget, reviewer, permissions);
5. touches secrets, keys, login files, or private or other people's data;
6. changes system or account settings (services, scheduled jobs, packages, firewall or VPN, users, repo or bucket visibility);
7. posts, sends, publishes or shares anything outside Tyler's private workspace, or acts as Tyler;
8. creates something that runs on its own (scheduled task, always-on agent, loop that spends);
9. isn't on this list.

Also stop before editing the Master Design, the kickoff or any old decision-log line.

### Read first (all in the Anima Project)
1. claude/status-ledger.md: Start here, standing rules, OPEN list.
2. This doc: research/2026-10-06-full-review.md (the handoff plus the five council reports below).
3. archive/research/2026-10-06-full-review-reader-notes.md: the readers' raw notes, when a council item needs its source.
4. design/anima-master-design-v2-frozen-2026-10-03.md: Master Design rev 626, the source of truth.
5. decisions/decision-log.md and handoffs/current-kickoff.md.

### Rules in force
- **Skills:** Builder Kit's rick-mode (always on), catchup, safe-actions, finish-check and plan-and-decide.
- **Standing rules:** the ledger's list. Most relevant here:
  - a summary or helper claim is a lead until checked;
  - always check GitHub too;
  - one dated line per decision; no edits to old lines;
  - plain English, explaining jargon as it comes up;
  - pictures where they help;
  - cheap vs expensive routes laid out;
  - honest pushback.
- **Saving Project docs:** take the exact text from the read result (never retype a long doc), change only what's needed, compare old and new line by line, then read it back.
- **No secrets** (addresses, key names, passwords) in any doc or message.

### Open questions for Tyler (the next chat must not decide these)
The council's main ones, to be confirmed in the report:
- whether to do the wording pass (about 60 stale lines in the design from the Oct 3 to 6 picks), and when;
- which build step owns friend access, and what guests may see;
- how the database is backed up and restored now that it's the source of truth (GP-03);
- turning on branch protection for main;
- hosting auto-pay before Oct 26;
- cleaning old secrets out of the Claude outputs folder, old pages and memory, and deleting the three old scheduled tasks;
- an SSH lockdown block right after the server reinstall;
- buying a USB drive and a hardware security key;
- who the trusted person is for the second recovery sheet;
- a second build session side by side to use the credit before Nov 4;
- splitting step 8 into three;
- a first "it's alive" test right after step 3;
- the learning pot size;
- CF-20;
- "What is Jev?".

### Budget
- This is chat work on Tyler's plan, not the $250 credit, and has no paid spend.
- Up to 8 helpers at a time for reading and checking (plan usage); state the rough size in one line before a big batch.
- Model per Tyler's rule: Opus 5.5 for this planning work.

### Results go back to
- the report at research/2026-10-06-full-review-report.md;
- one dated history line in claude/status-ledger.md (what was done, what was checked, what's still open);
- a line in research/research-index.md;
- decisions only as new dated lines in decisions/decision-log.md, after Tyler's yes.

Tell Tyler: done (with how it was checked), not done, anything that went differently, and his decisions waiting.


---

## Council reports (raw, not yet checked)

Five of six council seats finished (C4, features and tools, was stopped when Tyler paused and still needs running). Each seat worked from eleven readers' notes covering every Project file, memory file, published page, design-version diff and past chat (reader notes: archive/research/2026-10-06-full-review-reader-notes.md). NOT yet merged, deduplicated or independently checked: see the handoff at the top of this doc.



---

# Seat C1: The Auditor: unfinished, lost and contradicting

# Council seat C1: The Auditor (unfinished, lost, contradicting)

**Verdict.** Nothing important has been deleted on purpose. The R10 diff check found no safety rule silently removed, and I agree. The project's real weakness is **drift**. Decisions keep landing as dated lines (GP-01 to 12, CG-11, the Oct 6 friend-access lines), but the body text, tables, glossary, kickoff, ledger and public pages never get updated to match. As a result:
- The live design contradicts itself in about 60 places (Appendix A).
- The step 1 section the builder is told to read (§16, plus §14) still describes the pre-GP plan.
- The ledger contradicts itself on GitHub's state.
- About 20 promised items have no live tracker at all.

Most of this can be fixed **mechanically, in one wording pass of about 2 to 3 hours of chat time, run on the plan rather than the credit.** About 10 items need a real decision from Tyler (findings 3 to 6, 11, 12, 14, 16, 17). The single most urgent fix is the wording pass on §14 and §16 plus the kickoff, done **before the step 1 server work**, because that's the text the builder acts on.

Verification: every finding below was opened and confirmed in the source by line number (D = live design rev 626, `docs/design/anima-master-design-v2-frozen-2026-10-03.md`; DL = decision log; LED = status ledger; KO = current kickoff; RI = research index). GitHub was checked live on Oct 6: PR #3 is open and unmerged at aedd332, main is at 106e323, main is unprotected, and the repo description is "this i the anima-hub…". Scheduled tasks were checked live too.

---

## A. Tracked items, but stale or contradictory

### 1. The wording pass: about 60 stale passages in the live design (GP lines plus older leftovers)
- **Why it matters:**
  - D L1593 says "the GP line wins until the wording pass brings those passages in line". A builder reading §14 and §16 (KO L57 tells it to) still meets the old plan:
    - "nothing on it is deleted" (L1293);
    - the mailbox repo in step 1 (L1293, L1176);
    - "hidden versions for 30 days" (L1111);
    - the PIN (L739, L995 to 1001, L1259, L1286);
    - "Text files are the truth" (L201 to 204).
  - Older leftovers, not GP-related, also contradict the doc's own lock lines. For example, regions: "Tyler names them" (L843, L1370) against "regions name themselves" (L1558).
- **Evidence:** every line is in Appendix A (each one opened and confirmed). LED OPEN 24 tracks the GP part only, says "optional", and names no passages. Nothing tracks the non-GP leftovers.
- **Fix:** one pass that rewrites each body passage to match its dated line, using Appendix A as the checklist. Pull §17's dated lines into the body, close the old "Still open" lists in place (L1355, L1398, L1336), and bump the rev. Order:
  1. §14 and §16 first, plus L1135, L432 and L1176 (step 1 reads them).
  2. Then §5, §6, §8, §12 and §13.
  3. Then the glossary (L1633, L1663, L1740, L1790) and Appendix C (L1898).
- **Cost:**
  - Cheap route: do it in chat on Tyler's Max plan, about 2 to 3 hours, at $0 of the credit.
  - Expensive route: leave it, and every step's builder pays to read contradictory text (it's 303 KB) and may build the wrong thing.
  - Now: one session. Later: a mistake on a server step can't be undone (the wipe).
- **Effort:** M
- **Decision needed:** yes. "Go on the wording pass now, before step 1's server parts? It changes wording only, not decisions." The items that need real choices are split out as findings 3 to 6, 11 and 12.

### 2. The kickoff carries stale facts the step 1 builder will read
- **Why it matters:** this is the only doc pasted into the build session.
- **Evidence:**
  - Revision numbers:
    - KO L10 says "rev 572 then; rev 624 since the Oct 3 clean-up".
    - KO L27 says "Master Design v2 (live doc rev 531)".
    - The live design is rev 626.
  - Document versions and repo state:
    - KO L56 says "AGENTS.md v0.4", but its own Appendix B heading (L256) says v0.5.
    - KO L38 says the repo "holds only a README". It holds 13 plan files, and PR #3 is open.
  - Where the builder is pointed:
    - KO L57 and L93 point the builder at the "Added Oct 3" block (AN-01 to AN-20). They never name the GP block (D L1593), which is the one that changes step 1.
    - KO L31 says "None of them changes what step 1 builds, except AN-09 and AN-18". AN-18 is replaced by GP-01, and GP-01, 02 and 11 all change step 1.
  - Facts that become false:
    - KO L34 and L36 list "fail2ban … ufw are on" and "password logins are off" as done. P0 item 8's reinstall (L143) erases all of that (see finding 7).
    - KO L28 says the red team's three breaks "are fixed". E20 and F34 are only partly closed while the purchases stay parked (finding 11).
  - REVIEW.md, which is saved at P1 and reused forever, predates GP-03 and has no licence question:
    - KO L360 (REVIEW Q21) says "one commit order (record, completion event, index)".
    - KO L357 (Q18) says "same index numbers".
- **Fix:**
  - Edit those lines.
  - Name the GP block in the read-first list and the paste message.
  - Add a REVIEW.md note: "Q18 and Q21 are re-worded at step 3 for GP-03".
  - Add a licence question (GP-08).
- **Cost:** cheap, about 30 minutes in chat, $0. If left, the builder trusts false "Done" facts on a freshly wiped box.
- **Effort:** S
- **Decision needed:** no (these edits are already agreed).

### 3. The ledger and decision log contradict themselves on GitHub, and other records are stale
- **Why it matters:** the ledger's "Start here" is the session-start truth. Two catchups have already been misled by the PR #2 confusion.
- **Evidence:**
  - LED L163 (OPEN 25) says "pull request #2 merged Oct 6, 8:49 am, checked" and, in the same item, "Corrected Oct 6: the pull request is still open, not merged … GitHub still holds rev 624". It also says "frozen design copy is done (rev 625)".
  - Nothing in LED or DL knows PR #3 exists. GitHub shows it open at aedd332.
  - DL L821 ("PR #2 still open") has no follow-up line recording the 8:49 am merge.
  - LED L123 to 132 "Last verified" is still Oct 3, with be75c52 facts.
  - LED OPEN 13 says "ChatGPT's review (pending)", but it was done on Oct 3.
  - LED OPEN 15 says the Project "is still named 'Shared Brain'". The attached Project is "Anima-hub", and the description it quotes isn't the live one.
  - LED L60 lists "Planned, not bought: Claude Max 20x", but Max is owned (LED L58 says "bonus for having Max"). The tier isn't recorded.
  - RI L105 says "All 42 files are listed", but the live `ideas/2026-10-03-anima-hub-playground-foundation.md` isn't indexed at all.
  - RI L29 says "a 3D version is only built if 3-6-9…". 3-6-9 was rejected and the living brain is 3D, so this line reads as blocking all 3D.
- **Fix:**
  - Rewrite OPEN 25 as one line: "PR #2 merged 8:49 am; PR #3 (Oct 4 to 6 docs, rev 626) open; Tyler merges".
  - Add a DL fact line recording the merge.
  - Refresh "Last verified" from GitHub.
  - Close OPEN 13, update OPEN 15, fix the Max line, index the playground doc, reword RI L29.
- **Cost:** cheap, about 20 minutes, $0. Later cost: every catchup re-derives GitHub state by hand.
- **Effort:** S
- **Decision needed:** one question for Tyler: "Max 5x or 20x?"

### 4. Old open lists inside the design read as if they're live
- **Why it matters:** a reader can't tell what's still open.
- **Evidence:**
  - D L1398, "Still open after Oct 1", still lists the voice choice and inbox frequency. Both were settled: L1354, and voice in L433/L1419.
  - L412 says the operator's "voice is still open (section 17)".
  - L1355 still lists "Grown vs written look". That one really is still open, but it duplicates OPEN 8.
  - L1336 says "Seed set drafting and line-by-line review". AN-03 made the seed three short lists, so there's nothing to review line by line.
  - L15 says "Everything decided up to Oct 2, 2026 is folded in". The doc now holds Oct 3 and Oct 6 decisions.
- **Fix:** close each one in place with "(settled, see …)", and rewrite L15. This belongs to finding 1's pass.
- **Cost:** cheap, minutes.
- **Effort:** S
- **Decision needed:** no.

---

## B. Items that need a real decision

### 5. Friend access (Oct 6) never reached the design, and contradicts its security model (LOST as design work)
- **Why it matters:** three Tyler-approved lines add a public front door to a design whose whole security story is "Tailscale only, no other doors". The step 1 card builds P9's Tailscale policy and the access table now.
- **Evidence:**
  - DL L839 to 841: two rooms, a Cloudflare Access email allow-list, owner and guest roles, and guest spend caps.
  - Against these lines in D:
    - L732: "There are no other doors".
    - L995: "Being on his Tailscale network is the login".
    - L1003: "Nothing is open to the public internet".
  - Grep for "Cloudflare Access", "guest" and "showroom" finds 0 hits in D and KO. LED has only a history note (L178) and no OPEN item.
  - Unreconciled: which privacy labels guests may see (INTERNAL data); guests as a new untrusted-input route (the rule of two); and the guest cap, which isn't on the dial board.
- **Fix:**
  - Add a dated CG/GP-style line plus a door-table row marked "not built until a later step (proposed: step 8)".
  - Add the guest-cap dial to the dial board.
  - Add one sentence to L995/L1003: "until the showroom ships".
  - Open a LED item.
- **Cost:**
  - Cheap now: writing it down, at $0. Cloudflare Access is free to 50 users.
  - Expensive later: retrofitting owner and guest checks into every route after the hub exists. That's exactly why DL L840 says "from day one".
- **Effort:** S (writing it down); M (designing the guest view rules)
- **Decision needed:** yes.
  - "Which build step owns the showroom, and may guests ever see INTERNAL records, or only SHAREABLE ones?"
  - "Should step 1/P9 leave room for it, or stay Tailscale-only until then?"

### 6. GP-03 (the database is the truth) is a design change, not a wording fix, and it's half-specified
- **Why it matters:**
  - Six mechanisms assume text files in git are the truth:
    - time travel (L203);
    - the true purge by rewriting git history (L1105);
    - the monthly restore test, "restore the brain from GitHub … rebuild the index from files" (L1107);
    - the "index is rebuilt rather than migrated" rule (L1120);
    - contract 1's commit order (L1243 to 1249);
    - the watchdog check "index matches files" (L809).
  - GP-03 (L1597) defers "whether the text copies still go to the brain repo on GitHub" to step 3.
  - Until that's decided, nothing defines how the database itself is backed up consistently (live SQLite copies corrupt unless done with VACUUM INTO or the backup API; grep finds 0 hits). Nothing defines what the restore test restores either.
- **Evidence:** the lines above. KO REVIEW Q18 and Q21 (L357, L360) also bake in the old model.
- **Fix:** write a short GP-03 spec before the step 2 card (step 2 builds the event writer and contracts). It should say:
  - the database is backed up by the online backup API, nightly;
  - text copies go to GitHub as a readable mirror (recommended: yes, so Obsidian and off-server reading keep working);
  - the restore test restores the database plus the event files and checks they match;
  - the purge covers the database plus the mirror.
- **Cost:**
  - Cheap now: one chat session.
  - Expensive later: re-cutting backups, restore drills and REVIEW.md after data exists, with a silent-corruption risk in the meantime.
- **Effort:** M
- **Decision needed:** yes. "Keep sending text copies to GitHub as a mirror (recommended), or stop?"

### 7. The reinstall opens a gap: nothing restores the SSH lockdown before P9
- **Why it matters:**
  - P0 item 8 reinstalls stock Ubuntu with "a new root password" and public SSH open (KO L143).
  - P4 "Server basics" (KO L171 to 175) covers the clock, swap, updates and the log cap. It doesn't cover key-only SSH, disabling root password login, ufw or fail2ban.
  - Public SSH only closes at P9 (KO L196 to 200), several sessions later. Until then, password login to root may be live on the open internet.
  - The kickoff's "Done" facts (L34, L36) describe the old box.
- **Evidence:** grep for sshd, PasswordAuthentication and password login in KO finds only L34 and L36 (old facts).
- **Fix:** add a reviewed one-block step right after the reinstall (P0 item 9, or the first thing P3 does): key-only login, `PermitRootLogin prohibit-password`, ufw allowing only SSH, fail2ban. Re-tick KO L34/L36 as P0 results, not old facts.
- **Cost:** cheap now, about 10 minutes of Tyler's time and $0. Later: a brute-forced fresh box before the hub even exists.
- **Effort:** S
- **Decision needed:** no (it restores a protection the old box already had).

### 8. GP-07, GP-08, GP-09 and CG-11 have no build step, so no recipe card will pick them up (LOST for placement)
- **Why it matters:** recipe cards are written from §16. A rule that's only a §17 line gets skipped.
- **Evidence:**
  - Away mode (GP-07, L1601): absent from the §12 pause table (L797), the dial board (L1224; the 48 hours should be a dial) and §16. LED has 0 hits for it.
  - Licence check (GP-08, L1602): absent from step 1, even though step 1 installs restic, Tailscale, gitleaks, Semgrep, Veeam and the B2 CLI. Also absent from REVIEW.md, the model list (L444) and skill intake (L588).
  - Private switch (GP-09): no step.
  - CG-11, the mission field and mission strip: absent from step 4 (L1296), the handoff "Card basics" and the project page (L987). LED L108 does track this one.
  - GP-06's passkey check on the Sonim XP Pro "before step 4": not in LED OPEN.
- **Fix:** add one line each to §16:
  - GP-08 → step 1 (a licence column in the install list) and REVIEW.md;
  - GP-07 → step 2 (the gate) plus the pause table;
  - GP-09 → step 6;
  - CG-11 → steps 4 and 8;
  - the passkey check → a LED OPEN item and step 4's card.
- **Cost:** cheap, $0. Later cost: features quietly never built, or retrofitted.
- **Effort:** S
- **Decision needed:** yes, one small question: "Away mode after 48 hours: confirm it's a dial, and that it pauses nightly paid jobs like the librarian?"

### 9. The red-team carry-over: the safety net for 138 parked fixes lives only in "held" log lines, and three of their step tags are wrong
- **Why it matters:** none of the 138 parked bends is step 1, so no existing card carries any of them. The rule "each step's recipe card reads its own scenarios first" isn't in the design. A step 2 card writer working from D alone drops all of them.
- **Evidence:**
  - DL L586 states the rule, marked held. Grep for "scenario" in D finds only the lock line, and §16's recipe-card definition has no such step.
  - The timing errors came from the summary's prose, not its table:
    - DL L587 ("Proven by luck", C32 to C34) says "before step 5". The red-team table tags all three step 3 (rows L225 to 227).
    - DL L588 (C28 to 31) says "before step 10". The table tags them step 5.
    - DL L590 says D28 is "step 2". The table tags it step 5.
  - DL L591's two step 3 questions aren't in D.
  - CF-20 (DL L482, "marked for Tyler to confirm") isn't covered by the Oct 6 acceptance (DL L838 covers Part E 1 to 15 and G5 16 to 31).
  - SF-02 is still "Flagged" (D L1519) and "held" (DL L574).
  - Many parked fixes target pre-GP text (GP-03, GP-12), so they must be re-mapped, not copied.
- **Fix:**
  - Add one sentence to §16's recipe-card definition and the KO template: "read your step's red-team scenarios (data file), re-map them to the current design, triage them, and list any defence that depends on Tyler noticing".
  - Add a DL correction line with the table's step tags.
  - Ask Tyler about CF-20 and close SF-02.
- **Cost:** cheap, $0. Later: about 138 known weak spots get rediscovered the hard way.
- **Effort:** S
- **Decision needed:** yes. "CF-20: during a pause, restrictive changes like quarantining a memory still apply at once. OK?"

### 10. Promised parts with no build step or owner: the hidden-test bench location, the scoring page, the taskmaster backup, automatic spot-checks (LOST)
- **Why it matters:** steps 3 to 5 depend on these, and the independence promise depends on where the tests live.
- **Evidence:**
  - L272 says tests are "kept in a folder no agent can read", and L274 describes the double lock and tripwire. No step says where that folder is, or who builds the lock. Claude (the hub's builder, with repo access) also drafts the tests, which bends principle 9.
  - "One versioned page" for all scoring rules (L168, L1382) has no step.
  - The taskmaster "has a backup" (L722, L406), but it's plain code, so a backup model from another maker (L410) doesn't apply. No mechanism is defined.
  - L680: "Later: random spot-checks of verified tasks, plus planted gaps". Nothing tracks it.
- **Fix:**
  - Assign the bench to step 3: tests live outside the hub repo, on the PC or in a separate private repo with no builder access, fingerprinted in the hub.
  - Assign the scoring page to step 3, and the spot-checks to step 5.
  - Define the taskmaster backup as "a watched restart plus last-good config" and drop it from the critical-roles model rule.
- **Cost:** cheap now, $0. Later: tests the builder can read, which defeats the sealed exam.
- **Effort:** S
- **Decision needed:** yes. "Keep hidden tests on the PC or in a separate repo the builder can't open?"

### 11. Purchases parked with no owner quietly cancel three agreed protections
- **Why it matters:** "parked until the full build exists" (LED L61; DL L620 "Budget is $0") leaves:
  - **The USB drive**, which gates three things: GP-02's weekly offline copy (D L1596, KO L16), the Veeam image (L1116), and a second copy of the old data before the wipe. It's on no purchase list (LED L60 and L61).
  - **The hardware key.** Red-team break E20 (an infected PC signs a release) stays partly open.
  - **F34 (everything lost at once)**, whose fix needs a named trusted person (L1116 "Tyler picks the person") plus Bitwarden emergency access. No person is named and no item tracks it.
- **Evidence:** also, the $0 rule (DL L620) already conflicts with planned spending: B2 in step 1, about US$35 of API credit at step 2, and the US$40 month-1 ceiling.
- **Fix:**
  - Re-state the rule as "no *optional* purchases; safety-critical items under US$X are allowed with Tyler's yes".
  - Add LED items for the USB drive (before the wipe), the trusted person, and the hardware key as a recorded residual risk.
- **Cost:**
  - USB drive: about CA$15 to 30, once.
  - Hardware key: US$30 to 50.
  - Bitwarden Premium: about US$20 a year.
  - Total under about US$100. Later cost: an unrecoverable loss, or a signed malicious deploy.
- **Effort:** S
- **Decision needed:** yes. "Buy the USB drive before the wipe? And who's the trusted person for the sealed sheet?"

### 12. Money figures contradict each other
- **Why it matters:** the dial draft before step 2 will pull from whichever source it reads.
- **Evidence:**
  - **The learning pot is oversubscribed.** It's US$5 a month (L1209), but it has to cover tryouts "starting around US$5 a month" (L463) plus the A/B check (US$1 to 3) and the Gym.
  - **Two sources for starting dials.** L1174 points dial values at `archive/decisions/2026-10-02-final-lock.md` (Part D: comfort US$60, ceiling US$40 to 60). The live table says comfort US$35, ceiling about US$40 (L1206, L1207). AN-21 says nothing is built from the archive.
  - **The recipe evolver.** It's "hard-capped at $10 to $30" next to the credit line (LED L16), but L1317 and FL-69 say no evolution work runs on the credit. Which money pays is unstated.
  - **Leftover figures.** "Background brain about $10 to 40 a month" (L1187) sits next to the SF-16 table that claims to replace scattered figures.
  - **Tiny-mission dial:** US$0.25 in Part D against "under $0.50" in §8 (L574).
- **Fix:**
  - Move the proposed dial values into the live design (or the ledger) and drop the archive pointer.
  - Raise the learning pot or cut its scope.
  - State that the recipe evolver is paid from the plan or API, not the credit.
  - Delete L1187's figure.
- **Cost:** cheap, $0. Later: dials set from a stale doc on day one.
- **Effort:** S
- **Decision needed:** yes. "Learning pot: raise it to about US$10, or have tryouts share mission money?"

### 13. Design contradictions that need a ruling, not a rewording
- **Why it matters:** these are real logic clashes. Picking a side changes what gets built.
- **Evidence:**
  - **Money-group feed against key boxes.** L939 says "read-only forever … read-only keys kept in a key box". L1036 says key boxes are opened only by the web runner "only during a live time-limited approval".
  - **Graceful degradation against short-lived workers.** L787 says "Each agent keeps a small local copy of the memories it uses". Since FL-41, workers are short-lived, with scratch folders deleted after each task.
  - **Voice against privacy labels.** L1074 says labels cover "voice transcripts" and PRIVATE never goes to a cloud AI. L433 streams Tyler's speech to Groq Whisper. No rule says what label live speech gets.
  - **Judge independence.** L427 says "an open model when Sol is part of the argument", but independence is defined by maker (L457). It should say "any OpenAI model".
  - **The "Reader".** L939 and L945 scrub keys from mail and exports, but it isn't in §8's roles or the glossary. Watcher, Filer and Checker aren't in the roles table either, though the Checker can pause filing (GP-12) and has no backup.
  - **Rank visible to agents.** L571 says agent names carry a live rank ("Soldier-Analyst-C"). The research behind the scoring (r4_scoring) says agents must never see their own rank, because it invites reward-gaming. D doesn't say whether the name reaches prompts.
  - **The Lab.** L1426 says it gets "a room in the brain after step 8". L1558 says "Lab beside the body, never inside".
- **Fix:** one ruling line each in §17, then fold the rulings into the body.
- **Cost:** cheap now. Later: rework at steps 3, 5, 8 and 9.
- **Effort:** S to M
- **Decision needed:** yes. One question per bullet. Suggested defaults:
  - the money feed gets its own permanent read-only box, not the runner's;
  - drop "local copy" and use "the hub's last snapshot";
  - live speech is INTERNAL by default, and "private:" routes it to local transcription;
  - independence is by maker;
  - the Reader becomes plain-code scrubbing inside the Filer, and the filing team joins the roles table;
  - agent prompts never carry rank;
  - the Lab stays beside the body.

### 14. Page order is written three different ways
- **Why it matters:** it decides what step 8 builds first, and whether page code starts before step 3.
- **Evidence:**
  - L841: "The living brain opens first".
  - L839: "Three pages built together now".
  - L989: "dashboard first (plain HTML … ready for step 1's real data)".
  - L1300: "dashboard core and a basic living brain first". The same line orders "screens … the Citadel's own PixiJS session" inside step 8, yet calls the Citadel "its own big, separate build later".
  - L1317: page code starts "once step 3 sets the shape of the event data".
  - L989 also says "a game world he can click and walk around in" and "no walkable 3D world" in the same paragraph.
- **Fix:** one ruling, then rewrite L839, L841, L989 and L1300 to match.
- **Cost:** cheap.
- **Effort:** S
- **Decision needed:** yes. "First screen: the plain dashboard (recommended, cheapest, useful from step 1's data) or the living brain? And is the Citadel inside step 8 or after it?"

### 15. The seed-set rewrite silently dropped the project-neutral intake rule
- **Why it matters:** Tyler's raw memory files, including past projects' specifics, now arrive as food with no step that generalises them. That's the leak the project-neutral rule exists to stop.
- **Evidence:**
  - The locked design (archive `2026-10-02-master-design-v2-locked.md` L242) said project-specific facts go only on their own project's shelf, and general lessons are "rewritten in general terms".
  - AN-03's replacement (D L284) contains neither sentence (grep: 0). No log line drops them.
- **Fix:** restore the two sentences as a librarian intake rule in §5/§6.
- **Cost:** cheap now. Later: old-project defaults leak into the brain's general shelf.
- **Effort:** S
- **Decision needed:** yes, to confirm. "Restore 'past-project facts stay on that project's shelf; general lessons are rewritten generally'?"

---

## C. Lost: promised or raised, and nothing live tracks it

### 16. Pre-wipe loose ends: old secrets and pointers nothing tracks (LOST)
- **Why it matters:** GP-01's wipe can't be undone, and these items sit outside P0's list.
- **Evidence:**
  - **The stray key file.** "Check the stray key file … by its public address only, and don't delete it until it's confirmed empty" (`archive/handoffs/2026-10-02-open-items-before-lock.md` L41). Grep finds 0 relevant hits in D, DL, LED and KO. The wipe destroys it.
  - **The old daily backups.** GP-01 drops AN-18's "keep the newest old daily backup" (the 11 GB isn't in the 792 MB bundle). Nobody has confirmed the bundle covers what Tyler wants kept "to dissect".
  - **Scooby's Claude sign-in token.** It's in `scooby\.env`, with the instruction "sign out of sessions in Claude settings" (`archive/history/scooby-raw-notes.md` L288; scooby-full-history L92). It isn't one of the 7 keys. Grep for "sign out" in live docs: 0.
  - **Two-step sign-in.** Contabo-panel and Claude-account two-step (cheese-raw-notes L752 lists Gmail, GitHub, Contabo, Groq and Claude). P0 item 2 covers only Bitwarden and email, yet the Contabo panel is the reinstall and kill door.
  - **Three old Cheese scheduled tasks.** Checked live: all **disabled, not deleted**. Two still hold the old server's IP and the SSH key path in their prompts, with auto-approve on, bound to the MSI device.
  - **Secrets in a working folder.** The unredacted inventory and key-names list sit in Tyler's Claude outputs folder beside the step 1 files (LED L179). A private SSH key copy ([key name removed]) is also in that folder.
  - **Memory.** `memory/areas/cheese-deploy.md` and `cheese-collector-project.md` hold the server IP. The reinstall reuses the same box.
- **Fix:** add a "P0 item 0, loose ends" checklist:
  - check the stray key by its public address;
  - confirm the bundle covers the 11 GB backups (or keep the newest one off-box);
  - sign out the Scooby session;
  - turn on Contabo and Claude two-step;
  - delete the 3 scheduled tasks;
  - move the unredacted files and the old private key out of the Claude-connected folder.
  After the wipe, scrub the IP from memory (main session; I'm read-only).
- **Cost:** cheap, about 30 to 45 minutes of Tyler's time, $0. Later: a lost secret or a live old credential.
- **Effort:** S
- **Decision needed:** yes. "OK to delete the three old Cheese scheduled tasks and scrub the server address from memory after the wipe?"

### 17. Public and shared pages are stale, and no tracker exists to refresh them (LOST)
- **Why it matters:** the Anima Map is link-shared (DL L838) and shows the defensive layout. Outsiders now see an out-of-date security picture. "Explained" is the newcomer page, and it misstates the rules.
- **Evidence:**
  - **Anima Map v23** (`artifacts/anima-map.html`):
    - L436: "Text files are the truth".
    - L852: "hidden versions are kept 30 days".
    - L1110: door table with the PIN and the mailbox repo.
    - L1172: step 1 builds the mailbox repo.
    - L1196: "Voice choice: Open … Chirp 3 HD".
    - L1200: "ceiling about US$40–60".
    - L1275 footer: "AN-01 to AN-20 … not yet drawn here".
  - **The playground's embedded Map copy** (HUB L1584) diverges from the public Map.
  - **"Anima, Explained":**
    - L39: "Tyler's sign-off on every change". The design is "autonomy by default", with signed releases.
    - L53: "Nothing is ever deleted". The design has a Tyler-only purge.
    - L59: "locked on Oct 2".
    - L61: step 1 "lock down the server", with no wipe mentioned.
  - **Living Body Mock** (the approved spec, link-shared): L244 and L245 default to 16 hours, against AN-14's 10.
  - **Bodies playground brief** L139 still says "the Shared Brain project", which the rename sweep missed.
  - The Living Body brief's gap-review checklist is still unticked.
  - Grep finds no tracker in LED or DL; DL L688 says Explained was "left untouched".
- **Fix:** one LED item: "Public pages refresh (Map, Explained, Mock default, brief banner)". For the cheap route, add a one-line banner on each ("may be out of date; the design is the source") and fix the four Explained lines. Redraw the Map after the wording pass. Optionally publish a trimmed public Map without the defence layout.
- **Cost:**
  - Cheap route: banners plus the Explained fixes, about 30 minutes.
  - Expensive route: a full Map v24 redraw, 1 to 2 sessions.
  - Later: the drift compounds with every decision.
- **Effort:** S (banners) / M (redraw)
- **Decision needed:** yes. "Banners now and a redraw after the wording pass, and a trimmed public Map or keep the full one?"

### 18. Ideas captured, then dropped: the Brain Inbox has never filed anything, and parked dashboard ideas have no home (LOST)
- **Why it matters:** these are Tyler's own ideas, and the capture system's first job is not losing them.
- **Evidence:**
  - `artifacts/brain-inbox.md` "Filed" (L25 to 27) is empty. The sweep isn't built until step 6 (LED L116).
  - Lost entries (grep 0 in D, DL, LED, KO):
    - **"Teach a task by showing it"** (inbox L23; chats-notes item 1);
    - **the subscription board and balance tracker** (inbox L22, which came from the server-renewal near miss);
    - **the ripple effect** (inbox L16; DL L181 only says "parked in the Brain Inbox").
  - Design-parked items with no tracker:
    - "Jev" and Chase AI's dashboard ideas (D L1906; "what it is gets confirmed with Tyler" never happened);
    - Arize Phoenix (L1151);
    - the "Later, when the first project needs it" list (L1340 to 1346).
- **Fix:**
  - Hand-file the inbox now: mark folded items as Filed, and put the lost three on the RI Ideas shelf.
  - Put Jev and Chase on step 4's dashboard v0 card.
  - Add a standing end-of-session "file the inbox by hand" habit until step 6.
- **Cost:** cheap, 15 minutes. Later: ideas silently gone.
- **Effort:** S
- **Decision needed:** yes. "What is 'Jev'?"

### 19. About 40 research recommendations vanished. RI says "headline items are on the Ideas shelf", but only about 8 of 100 are (LOST)
- **Why it matters:** several are cheap now and painful later, and some are safety items. The research index overstates coverage, so no one knows they're missing.
- **Evidence:**
  - RI L57: "headline items are on the Ideas shelf". R4 tally: about 40 of the 100 ideas are LOST.
  - Each of these confirmed absent from D, LED, KO and DL by grep (0 hits):
    - SQLite live-backup and "no model call inside a write" rules (VACUUM: 0), which matter more under GP-03;
    - Android battery "unrestricted" for ntfy and the shortcut app (battery: 0) on an untested Sonim phone;
    - watcher overflow rescan and catch-up, plus "never mirror PC deletes automatically";
    - DNS exfiltration from the egress rules (DNS: 0);
    - provider opt-outs set before the first request (only Groq's ZDR is live, L452);
    - the recording-consent rule for wake word and clips (s.184);
    - the operator charter plus push-back (sycophancy) tests (sycophan: 0), which match Tyler's "partner, not yes-man" rule;
    - readability rules for neon pages (WCAG/contrast: 0);
    - systemd `Persistent=` timers (0).
- **Fix:** a one-page "research carry-over" list in RI, tagged by step (Appendix B gives the starter list), read by each recipe card alongside the red-team scenarios (finding 9). Correct RI L57.
- **Cost:** cheap, about 1 hour to compile, $0. Later: retrofitting safety rules after data and pages exist.
- **Effort:** S to M
- **Decision needed:** no (triage happens per step card).

### 20. Side-lane loose ends (playground, Nine Bodies, 3-6-9)
- **Why it matters:** low build impact, but several results Tyler has seen may be unreliable, and one verdict answers a different question than he asked.
- **Evidence:**
  - **3-6-9.** The "rejected" verdict (LED OPEN 10) tested search-budget schedules. Tyler's original framing was branching inside evolved networks against flat, 2-4-8 and Fibonacci (R6, from `archive/research/2026-10-02-biology-growth-defense.md` "Side note"). That test was never run, yet OPEN 10 keeps the item "until Tyler drops it".
  - **Playground reproducibility.** The audit says F04 (playback speed changes the outcome; R9 confirmed the timestep switch at HUB L2468), so the recorded playground numbers may depend on the speed used. Nothing says to re-run them. Tracked: OPEN 35.
  - **Not in LED:**
    - the HUB Guide's open questions (HUB L565 to 571: reach-back, repair dial, no-inbreeding);
    - the empty "AI reader slot" (HUB L495);
    - Bodies Stack layers M5 and M6;
    - the Nine Bodies cheap-test list.
  - The Living Body lock-lines page still invites answers and can overwrite the stored record (R9, LOCK L75 and L76).
- **Fix:**
  - One LED line: "Side-lane loose ends", pointing to these.
  - Close 3-6-9 or re-scope it to the neuron-branching test (simulator only, $0).
  - Retire the lock-lines page's answer buttons.
- **Cost:** cheap.
- **Effort:** S
- **Decision needed:** yes. "Drop 3-6-9, or run the branching-in-networks test you actually described?"

### 21. Tyler's own rules missing from the kickoff and records, and memory lines that are stale
- **Why it matters:** the build session follows the kickoff, not memory.
- **Evidence:**
  - **Missing from KO** (grep 0):
    - verify a file was delivered before handing over any paste command (memory, Sep 9);
    - "anything that fails during a build is flagged and seen through to a verified fix" (project preferences L14);
    - "always check GitHub too" (project preferences L18);
    - unreliable internet, so every Server block must be safe to re-run after a drop (project profile).
  - **Collaboration style clash.** KO L67 and the paste message L89 say "one step at a time". Project preferences L9 say "lay them all out together for discussion rather than one-per-message". These are probably different contexts (topics one at a time, items laid out together), but nothing says so.
  - **Stale memory:**
    - preferences L16 says "regularly use Opus 4.8 and Sonnet as the defaults", while D L1155 says Opus 4.8 is "older and pricier … not used" and the builder is Opus 5.5;
    - the project index memory is still named "Shared Brain";
    - `claude-code-cloud-sessions.md` still plans the credit for the old repo.
- **Fix:** add the four rules to KO §6 and AGENTS.md. Add one reconciling sentence on collaboration style. The main session updates memory (I can't).
- **Cost:** cheap.
- **Effort:** S
- **Decision needed:** yes.
  - "Is Opus 4.8 + Sonnet still your default anywhere, or is Opus 5.5 the default now?"
  - "Topics one at a time, items within a topic laid out together: right?"

### 22. "Steps 1 to 7 on the credit" is stale, and the money gate was lost
- **Why it matters:** this is the opposite risk to the one the plan guards against. With 30 days left and step 1 not started, the credit is more likely to expire unused than to run out.
- **Evidence:**
  - D L1317 says "Steps 1–7 are built in order" under the credit calendar. DL (Oct 3, 7:26 pm) and LED OPEN 26 reframe the credit as a bonus.
  - LED OPEN 11 (does the Code tab bill the credit?) has been unknown for 5 days.
  - The cost check's "pause and decide before the last $50" gate (`archive/research/2026-10-02-cost-time-reality-check-steps-1-7.md` lever 3) is not in KO. Only "$10 after P1" survives (KO L254).
  - Red-team A17 and B09 (a burn forecast against steps left) aren't carried.
- **Fix:**
  - Reword L1317 to the bonus framing.
  - Add a running credit tally plus the $50 gate to the results doc.
  - Draft the step 2 and 3 cards in chat while step 1 runs, so credit-funded coding continues without a gap.
- **Cost:** cheap. Not acting risks stranding up to about US$200 of credit.
- **Effort:** S
- **Decision needed:** no.

---

## Dropped (couldn't confirm, or superseded)
- **"88 PIN hits in the design" (R2).** Actually 14 lines mention PIN. The point stands; the number is wrong.
- **"Daily Cheese app audit may still be enabled" (R6).** Checked live: disabled. It's kept under finding 16 as not deleted.
- **Helius paid-plan billing, and whether Contabo Auto Backup snapshots survive a reinstall.** Can't verify from here (vendor dashboards). Left to P0's "check" items.
- **The Mario game-file link clean-up (R7).** Can't be confirmed either way from the files.
- **HUB performance figures (R9's benchmark).** Machine-dependent and outside this seat. Left to the efficiency seat.
- **Frozen-copy rev-label mismatch in the rev538 archive file.** Archive only, no live effect.
- **R2 "DL 615 inbox cadence label".** Already reconciled as two dials (DL 764). Not a live conflict.

---

## Appendix A: verified stale lines (the wording-pass checklist)
D = live design rev 626. Every line was opened and confirmed. "Replace with" is the dated line that wins.

| # | Where | Says now | Replace with / conflict |
|---|---|---|---|
| 1 | D L15 | "Everything decided up to Oct 2 … is folded in" | Up to Oct 6 (AN, GP, CG) |
| 2 | D L190 | Memory: "One text file each" | GP-03: database row; text file is a copy |
| 3 | D L201 | "Text files are the truth" | GP-03 |
| 4 | D L203 | "Everything in the index can be rebuilt. Memories come from their files" | GP-03 |
| 5 | D L204 | "SQLite swaps for Postgres and the files don't change" | GP-03 |
| 6 | D L213 vs L1239 | "every event in full for 90 days" vs "kept forever in the encrypted backup" | State "90 days live; forever in backup, never pruned" (also limits GP-02 manual clean-up) |
| 7 | D L220 | librarian "nightly to start" | Nightly + daytime at 20 notes / 12 h (L1354) |
| 8 | D L297 | Receipt "Saved #142" | GP-10 self-updating receipts |
| 9 | D L301 | "First test: confirm a scheduled task can read past chats" (with L1293 "tested here") | GP-11: test moves to step 6 |
| 10 | D L339, L347, L350 | do:/Go auto-launch under the limit | GP-04: sandbox-only; outside writes need an exact single-use tap |
| 11 | D L574 | At A, do:/Go auto-start | GP-04 + GP-05 |
| 12 | D L412 | Operator "voice is still open" | AN-05 decided (L433) |
| 13 | D L427 | Judge: open model "when Sol is part of the argument" | By maker: "when any OpenAI model is" (L457) |
| 14 | D L432 | Laptop model "picked once the graphics card is recorded in step 1" | RTX 4060 8 GB known (KO L39); pick open (OPEN 7) |
| 15 | D L436 | Checker "only when the Filer flags a conflict" | GP-12: every batch by code + 5% sample |
| 16 | D L463 vs L1209 | Tryouts ~US$5/mo vs learning pot US$5 total | Finding 12 |
| 17 | D L483–486 | D/C "fully checked", B "Spot-checked", A "Rare spot-checks" | GP-05: checking by risk |
| 18 | D L571 | Rank inside agent name, changes live | Ruling (finding 13) |
| 19 | D L680 | "Later: random spot-checks … planted gaps" | No step (finding 10) |
| 20 | D L732 | "There are no other doors" | Oct 6 friend access (DL L839) |
| 21 | D L737 | "resume needs the PIN" | GP-06 passkey (PIN fallback) |
| 22 | D L739 | "big ones need the PIN … locks after 5 wrong tries" | GP-06 |
| 23 | D L787 | "Each agent keeps a small local copy of the memories" | FL-41 short-lived workers (ruling) |
| 24 | D L797 | Pause table: what keeps running | Add GP-07 away mode |
| 25 | D L800 | Cloud-task pause flag "in the mailbox repo" | GP-11: no mailbox before step 6; say how pause reaches cloud tasks until then |
| 26 | D L809 | Watchdog "index matches what the files and events say" | GP-03 |
| 27 | D L839 | "Three pages built together now" | Four pages (L1874); page order ruling |
| 28 | D L841 | "The living brain opens first" | L989 / L1300 order (finding 14) |
| 29 | D L843 | Regions: "Tyler names them" | Lock line 4: "regions name themselves" (L1558) |
| 30 | D L856 | "measured … or drawn" (two tags) | Three tags: measured, drawn, inferred (L1897, L941) |
| 31 | D L916 | "each day's shape is saved" | Layered snapshots (L943, L1899) |
| 32 | D L939 | Money group: permanent read-only keys "in a key box"; "the Reader" | Key boxes are time-limited (L1036); Reader isn't a role |
| 33 | D L941 | "The Checker reviews each Filer batch" and "runs only when the Filer flags" (same paragraph) | GP-12 |
| 34 | D L989 | "a game world he can click and walk around in" vs "no walkable 3D world" (same paragraph) | AN-15: 2D PixiJS |
| 35 | D L995 | "reachable only over Tailscale … Being on his Tailscale network is the login … PIN" | GP-06 + friend access; contract 2 (L1259) already says identity is checked |
| 36 | D L997, L998, L1001 | PIN on widening taps, session renewal, PIN lockouts | GP-06 |
| 37 | D L1003 | "Nothing is open to the public internet" | Friend access |
| 38 | D L1107 | Restore test "restore the brain from GitHub … rebuild the index from files and events" | GP-03 |
| 39 | D L1111 | "the bucket keeps hidden versions for 30 days (a lifecycle setting)" | GP-02: no lifecycle; manual clean-up; weekly USB |
| 40 | D L1116 | "Veeam … once Tyler has a USB drive" (optional) | GP-02 makes a USB drive weekly-required |
| 41 | D L1120 | "the index is rebuilt rather than migrated" | GP-03 (database migrations now) |
| 42 | D L1135 | GPU, Windows edition, phone model "get recorded at the start of step 1" | Known: Windows 11 Home, RTX 4060 8 GB, Sonim XP Pro (KO L39) |
| 43 | D L1174 | Dial values "proposed in archive/decisions/2026-10-02-final-lock.md" | Live table (L1206/1207); AN-21 bars building from the archive |
| 44 | D L1176 | "Step 1's account test lists each task's tools…" | GP-11: step 6 (KO L231) |
| 45 | D L1187 | "background brain about $10–40 a month" | SF-16 money table supersedes |
| 46 | D L1243–1249 | Contract 1 "One commit order" (temp file, rename, index last, rebuildable) | GP-03: one database transaction |
| 47 | D L1259 | "Big taps also need the PIN" | GP-06 |
| 48 | D L1286 | "changed only through Tyler's PIN on the dial board" | GP-06 |
| 49 | D L1293 | Step 1: "nothing on it is deleted … except two things"; "the separate mailbox repo"; "BitLocker on Windows Pro, Device encryption on Windows Home" | GP-01 wipe; GP-11; Windows Home known |
| 50 | D L1300 | Step 8 screens order puts "the Citadel's own PixiJS session" inside step 8, while calling the Citadel "its own big, separate build later" | Ruling (finding 14) |
| 51 | D L1317 | "Steps 1–7 are built in order" on the credit | Credit is a bonus (DL Oct 3 7:26 pm; LED OPEN 26) |
| 52 | D L1336 | "Seed set drafting and line-by-line review" | AN-03 minimal seed (three lists) |
| 53 | D L1355 | Small decisions: "Grown vs written look" | Duplicate of OPEN 8; mark "still open" |
| 54 | D L1370 | "regions grow on their own and Tyler names them" | Lock line 4 (L1558) |
| 55 | D L1398 | "Still open after Oct 1: the voice choice; inbox filing frequency…" | Both settled; close in place |
| 56 | D L1415 | Map: "Tyler may want it private (his call, not changed)" | Decided Oct 6: stays link-shared (DL L838) |
| 57 | D L1426 | Lab "getting a room in the brain after step 8" | LB-7 "beside the body, never inside" (L1558); FL-30 |
| 58 | D L1633 | Glossary Index: "Everything in it can be rebuilt" | GP-03 |
| 59 | D L1663 | Glossary B2 (no mention of hidden-version policy change) | GP-02 |
| 60 | D L1740 | Glossary "Measured or drawn" | Three tags |
| 61 | D L1790 | Glossary Filing team: Checker "flags conflicts" | GP-12 |
| 62 | D L1898 | Appendix C: "Nothing deleted on the old server except…" as current | GP-01 |
| 63 | D L1519 | "SF-02 … Flagged" | Accepted (close; DL L574 "held") |
| 64 | KO L10, L27 | "rev 624" / "rev 531" | Rev 626 |
| 65 | KO L28 | "about half everyday and half attacks"; "The 3 that broke it … are fixed" | 41% / 59%; E20 and F34 only partly closed |
| 66 | KO L31 | "except AN-09 and AN-18" | GP-01, GP-02, GP-11 change step 1 |
| 67 | KO L34, L36 | ufw, fail2ban, key-only root, no password login listed as done | Erased by the P0 reinstall (finding 7) |
| 68 | KO L38 | Repo "holds only a README" | 13 plan files; PR #3 open |
| 69 | KO L56 | "AGENTS.md v0.4" | v0.5 (KO L256) |
| 70 | KO L57, L93 | Read the "Added Oct 3" block (AN-01 to AN-20) | Also the GP block (D L1593) |
| 71 | KO L357, L360 | REVIEW Q18 "same index numbers"; Q21 "one commit order (record, completion event, index)" | GP-03, at step 3 |
| 72 | LED L163 (OPEN 25) | "merged … checked" and "still open, not merged"; "rev 625" | PR #2 merged; PR #3 open; rev 626 |
| 73 | LED L123–132 | "Last verified" Oct 3, be75c52 | Main 106e323; PR #3 aedd332 |
| 74 | LED OPEN 13 | "ChatGPT's review (pending)" | Done Oct 3 |
| 75 | LED OPEN 15 | Project "still named 'Shared Brain'"; repo description quoted | Project is "Anima-hub"; live description differs (typo) |
| 76 | LED L60 | "Planned, not bought: Claude Max 20x" | Max owned (LED L58); tier unrecorded |
| 77 | LED L16 | Recipe evolver "$10 to $30" beside the credit budget | FL-69: not on the credit |
| 78 | DL L587, L588, L590 | Steps 5 / 10 / 2 for C32–34, C28–31, D28 | Red-team table: steps 3 / 5 / 5 |
| 79 | DL L821 | "PR #2 … still open" (no follow-up) | Merged Oct 6 8:49 am |
| 80 | RI L29 | "a 3D version is only built if 3-6-9…" | 3-6-9 rejected; the gate was for Nine Bodies 3D only |
| 81 | RI L57 | "headline items are on the Ideas shelf" | About 8 of 100 are |
| 82 | RI L105 | "All 42 files are listed" | Live ideas/ playground doc unindexed |

## Appendix B: LOST items with no live tracker (verified by grep, 0 hits in D, LED, KO, DL)
| Item | Source | Suggested home |
|---|---|---|
| Friend access design (two rooms, roles, guest cap dial) | DL L839–841 | Design §14 + dial board; LED item |
| Stray key file check before the wipe | archive/handoffs/2026-10-02-open-items-before-lock.md L41 | P0 |
| Scooby Claude session sign-out | archive/history/scooby-raw-notes.md L288 | P0 |
| Contabo and Claude two-step sign-in | archive/history/cheese-raw-notes.md L752 | P0 item 2 |
| Delete the 3 disabled Cheese scheduled tasks (they hold the IP and key path) | live scheduled-task list | P0 / housekeeping |
| SSH lockdown after reinstall | KO P0.8 → P9 gap | P0 item 9 or P3 |
| USB drive purchase | D L1116, L1596; KO L16 | LED purchases |
| Trusted person for the sealed sheet (F34) | D L1116 | LED item |
| GP-07 away mode placement | D L1601 | Step 2 + pause table + dial |
| GP-08 licence check placement | D L1602 | Step 1 install list + REVIEW.md |
| Hidden-test folder location and builder | D L272, L274 | Step 3 |
| The scoring page | D L168, L1382 | Step 3 |
| Automatic spot-checks and planted gaps | D L680 | Step 5 |
| Red-team "read your scenarios" rule in §16 | DL L586 (held) | D §16 recipe-card definition |
| CF-20 confirmation | DL L482 | Ask Tyler |
| Project-neutral intake sentences | locked design L242 | D §5/§6 |
| "Pause before the last $50" credit gate | archive cost check, lever 3 | Results doc |
| Teach a task by showing it | brain-inbox L23 | Ideas shelf → step 4 |
| Subscription board + balance tracker | brain-inbox L22 | Ideas shelf → step 4/8 |
| Ripple effect note | brain-inbox L16 | Ideas shelf |
| "Jev" + Chase AI dashboard ideas | D L1906 | Step 4 dashboard v0 card |
| Public pages refresh (Map v23, Explained, Mock 16 h, brief) | artifacts | LED item |
| SQLite live backup / one writer / no model call inside a write | overnight Infra 6; reports r3_future, r3_data_design | Step 2/3 card |
| Android battery "unrestricted" for ntfy/shortcut app; Sonim checks (passkey, ntfy, shortcut app, WebGPU) | reports r1_infra, r4_verify_infra | Step 1 P7 + step 4 |
| Watcher overflow rescan; never mirror PC deletes; OneDrive exclusion | reports r1_infra, r3_devils | Step 8 card |
| DNS exfiltration (allow 127.0.0.1/32, not localhost) | report r4_sandbox §1.3 | Step 5 card |
| Provider opt-outs before first request (Anthropic feedback off, etc.) | report r2_privacy §6 | Step 2 card |
| Recording consent: transcribe then delete, no raw audio | report r2_privacy §3d | Step 9 card |
| Operator charter + push-back tests | report r3_gaps §8 | Step 9 card |
| Readability rules (contrast, flashes, phone text size) | report r3_gaps §9 | Step 8 card |
| Agents never see their own rank or scores | report r4_scoring §5.7 | Step 4/5 card (with the L571 ruling) |
| Persistent systemd timers (old-project lesson) | cheese history lesson 11 | Step 1 P4 note |
| Side-lane: HUB Guide open questions, AI reader slot, Bodies Stack M5/M6, Nine Bodies cheap tests, real 3-6-9 branching test | HUB L565–571, L495; bodies-stack; NB report; biology-defense side note | One LED "side-lane loose ends" line |


---

# Seat C2: Efficiency and money

# C2: Efficiency and Money seat

## Top line
The danger to Anima's money has flipped. The design worries about overspending the $250 credit, but the real risk is the opposite: the credit goes mostly unused while step 1 waits. Anthropic's own help page settles two things the docs still treat as open. First, the credit ends **Nov 4 at 11:59 PM Pacific**, a day earlier than every doc says. Second, cloud sessions spend the credit *first*, and while credit is left that use does not count toward Tyler's plan limits. That makes every unused dollar free building time that's simply lost. The only things that slow it down are Tyler's own hours (about 13 for step 1) and the one-pull-request-at-a-time review loop. It isn't API cost. So the cheap move is to start step 1 now and run a second cloud session on code that never touches the server. Effort should go up, not down, while the credit lasts. Planning and the wording pass should stay in chat, which uses the plan, not the credit. A realistic target by Nov 4: step 1 done, the step 2 safety core built, step 3 started, and a demo dashboard. "Steps 1-7 on the credit" won't happen. After the credit, running costs look fine on fixed bills (about US$33-40 a month before any AI). The month-1 AI ceiling of US$40 is far below the design's own expected bill once missions start (about US$121), so the first mission month will hit the ceiling. Tyler should hear that now, not as a surprise. The biggest overbuild drags are step 8's size, a 1,906-line design that every session re-reads, and five separate pipes that all turn Tyler's activity into records.

---

## Findings (most important first)

### 1. The credit ends Nov 4, not Nov 5, and it pays before the plan does (this settles OPEN 11)
- **Why it matters:** every plan and calendar is a day off. It also changes the strategy: credit use doesn't touch Tyler's weekly limits, so holding it back saves nothing.
- **Evidence:** Anthropic's help page says: "Credits expire November 4 at 11:59 PM PT"; "While you have credit remaining, cloud session usage is paid for by the credit and doesn't count toward your plan's usage limits"; it covers "cloud sessions from web, desktop, CLI, or mobile", but not Projects, Routines, remote control, Chat or Cowork. Claim deadline: Oct 7, 11:59 PM PT. The docs say "Nov 5": ledger L16 and L54, kickoff L80 and L262, design L1309 and L1317. OPEN 11 is still listed as unknown (ledger L149; kickoff L77; DL L644). Tyler's account memory (Sep 24) says the credit is "active on the account", which suggests it's already claimed.
- **Fix:**
  - Tyler opens the usage menu today and confirms the balance shows. That's one tap, and it guards the Oct 7 claim deadline.
  - Change "Nov 5" to "Nov 4, 11:59 PM PT (about 1:59 am Nov 5 Saskatchewan time)" in the ledger, kickoff and design §16.
  - Close OPEN 11 with this source.
  - Also note that scheduled tasks ("Routines") and planning chats never touch the credit.
- **Cost:** free now. Later it's a lost day of building and a session cut off mid-part.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Can you check Settings → Usage that the $250 shows as claimed before Oct 7, 11:59 PM PT?"

### 2. The credit will be mostly stranded unless the build starts this week and runs two sessions side by side
- **Why it matters:** about $150-200 of free building may go unused. This is the biggest money item in the review.
- **Evidence:**
  - Step 1 is estimated at US$30-85 (kickoff L254) and hasn't started (ledger L16).
  - The design's own credit calendar still says "Steps 1-7 are built in order" (design L1317).
  - The cost check estimated steps 1-7 at about $150-440, assuming dollars were the limit (archive/research/2026-10-02-cost-time-reality-check L17, L26-32). With 29 days left, Tyler's time is the real limit: about 13 hours for step 1 alone (kickoff L253), plus the "walk everything" rule after each part (kickoff L69).
  - Since Oct 3 the credit is "a bonus", so stranding it isn't a disaster (kickoff L80; DL Oct 3, 7:26 pm). It's still waste.
- **Fix:**
  - (a) Start step 1 this week.
  - (b) Once P1 is merged, open a **second cloud session** on server-free plain code with tests, which is never deployed until its step comes up. The candidates are step 2's spending gate, event writer, model list with prices, and the privacy fail-closed check (design L1294). All of it is plain code that can be tested without the server or API keys.
  - (c) Replace the "re-estimate if P1 used more than US$10" gate (kickoff L254) with a weekly pace check. If the remaining credit is above about $60 × the weeks left, open more parallel work.
- **Cost:** the credit is free, so the cheap route is to use it. The real cost is Tyler's review time, so batch the reviews (finding 6). Doing it now is free; doing it later costs real plan hours.
- **Effort:** M.
- **Decision from Tyler?** Yes: "May a second cloud session write step 2's plain-code modules (with tests, not deployed) while step 1's server parts are still in progress? This bends 'steps in order' only for code that never runs."

### 3. While the credit lasts, raise effort, don't save it
- **Why it matters:** "Medium effort, high only for P5 and P8-P11" (kickoff L80; design L1309) was set to stretch the credit. Now the credit is likely to be left over and doesn't touch plan limits, so cheaper settings just give lower quality on security-critical code for no saving.
- **Evidence:** kickoff L80; design L1309 ("never max", which is still right: max burns tokens without better results). The Sonnet-for-routine-parts lever is not adopted (DL L643). That's correct during the credit, but it becomes the right lever after Nov 4.
- **Fix:**
  - Through Nov 4, use high effort for every part that touches security, backups, releases or the gateway, and medium for documents and scaffolding.
  - From Nov 5, switch to medium by default, and use Sonnet 5.5 for routine parts to stretch the plan limits.
  - Write both rules on the card.
- **Cost:** $0 to Tyler during the credit. After it, Sonnet costs about half of Opus 5.5 per token ($2/$10 against $4/$20, verified).
- **Effort:** S.
- **Decision from Tyler?** Yes: "High effort on security parts while the bonus lasts, then medium and Sonnet for routine work after Nov 4?"

### 4. Hosting runs out Oct 26, in the middle of the build, and auto-pay isn't set
- **Why it matters:** if the server is suspended mid-step 1, the freshly built server and its backups go dark. The wipe also leaves no old install to fall back on.
- **Evidence:** ledger L54 ("Monthly on the 26th; next Oct 26 … No invoice email reached Tyler … Auto-pay not set up yet"); kickoff P0 item 5 (L141). Contabo VPS 4 lists at €5.50 a month (vpsbenchmarks), which matches the ledger's $6.60 server line.
- **Fix:** turn on auto-pay or put a phone reminder on Oct 23 *before* P0, and confirm the invoice email reaches him. Do it outside the build session (no credit needed).
- **Cost:** $0 now. Later, a suspended server and a rebuild.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Auto-pay on Contabo, or an Oct 23 reminder?"

### 5. Do the planning work in chat (plan usage), not in cloud sessions, and run it alongside the build
- **Why it matters:** recipe cards for steps 2 and 3, starting dial values and the GP wording pass are all needed before those steps can use credit. If they're done in builder sessions, credit sits idle while Tyler reads. If they're not done, the second session has nothing approved to build.
- **Evidence:**
  - No cards exist past step 1 (ledger L110; R7 §0).
  - Dial values are still open and point to a stale archive source (design L1174; ledger L146).
  - The wording pass is "optional before step 1" (ledger L13, OPEN 24 at L162), but the builder reads §14 and §16, which are still pre-GP. Example: "nothing on it is deleted" (design L1293) against GP-01's wipe.
  - DL L642: "planning and design run on the Max plan, not the credit". This was verified: the credit doesn't cover Projects or chat.
- **Fix:**
  - This week, in chat: a narrow wording pass on §14 and §16 only.
  - Week 2: the step 2 card and dial values.
  - Week 3: the step 3 card, including the GP-03 database-backup question (finding 13).
- **Cost:** plan usage only, with no credit or dollars. The expensive route is a stalled second session.
- **Effort:** M.
- **Decision from Tyler?** Yes: "Narrow wording pass on §14 and §16 now, before step 1 opens?"

### 6. The one-at-a-time review loop is the real speed limit; batch it, and move the reviewer test up
- **Why it matters:** every pull request needs a reviewer verdict that Tyler pastes into the signing script. The reviewer is Astra through ChatGPT, maybe hand-carried by Tyler. But the reviewer test (P15) is the last part of step 1, so the first pull requests can stall.
- **Evidence:**
  - kickoff L158 (the verdict is pasted by Tyler) and L266 ("a reviewer answers REVIEW.md on every pull request").
  - P15 is last (kickoff L48, L230-233): "likely needs Codex; check".
  - design L1310: "or passed along by Tyler".
- **Fix:**
  - Run P15's reviewer check right after P1.
  - Group small parts into fewer pull requests where the card allows it (for example, P4 to P6 as one server-basics pull request).
  - Use Codex reading the repo directly, so Tyler isn't copying code.
- **Cost:** $0. Without it, idle sessions and Tyler's evenings go into copying.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Move the reviewer test to right after P1, and allow grouped pull requests where parts don't depend on each other?"

### 7. The month-1 ceiling of US$40 sits far below the design's own expected bill once missions start
- **Why it matters:** the hub will hit its hard ceiling and stop in the first real mission month. Tyler should choose that knowingly.
- **Evidence:**
  - Ceiling: about US$40, comfort line US$35 (design L1206-1207; DL L526).
  - The design's honest cost view is CA$45 / $185 / $670 (design L1228).
  - The source table expects about US$121 a month, with missions at $88. It notes that missions "can cost 3-10× that" (artifacts/overnight-research-summary.md L216-231).
  - The learning pot is US$5 (design L1209), but tryouts alone start at "around US$5 a month" (L463), plus the A/B check at US$1-3 (L250) and the canary at US$1-3 (L1548).
- **Fix:**
  - Keep US$40 for months 1-2, while there are no missions.
  - Write down now that the ceiling is re-set from measured numbers after the first verified missions in step 5 (design L1228 already promises this re-estimate).
  - Raise the learning pot to about US$8-10, or drop tryouts to every other month.
- **Cost:** cheap now, since it's a sentence. Later it's a surprise stop, or a rushed raise to the cap.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Learning pot of US$5 can't cover tryouts plus checks. Raise it to about US$8-10, or run tryouts less often?"

### 8. Fixed monthly bills are already about US$33-40 before any AI; check ChatGPT Plus against pay-per-review
- **Why it matters:** fixed costs creep in quietly, and the reviewer seat is the one with a cheaper route.
- **Evidence:**
  - Contabo $10.50, GitHub Pro $4 (verified $4 a month, capitalandcompute July 2026), ChatGPT Plus CA$25 (about US$18). B2 is pennies (finding 15). The ledger also lists the Claude plan (ledger L50-60).
  - DL L206 says the pay-per-use Sol API "is likely cheaper". At the design's Sol price of $2/$10 (design L1155, not re-verified), a review reading about 50k tokens and writing about 5k costs roughly $0.15. Thirty reviews a month comes to about $5.
- **Fix:** keep Plus through step 1, since it's already paid and Codex is in it. At the step 2 card, compare the real review count × the Sol price against CA$25, and drop Plus if the API is cheaper and Tyler doesn't use ChatGPT for anything else.
- **Cost:** saves about US$13 a month if the API wins. There's a small setup cost: a script, which step 2's gateway gives for free.
- **Effort:** S.
- **Decision from Tyler?** Later (at the step 2 card): "Do you use ChatGPT Plus for anything besides reviews?"

### 9. Too many paid providers for month 1: stage them
- **Why it matters:** each prepaid balance needs a cap, a low-balance alert and top-ups (design L1198, L1208). For a beginner, every account is work and one more way to go wrong.
- **Evidence:** the design names the Anthropic API, OpenAI API, DeepInfra, Groq, a hosted sandbox, a search service, B2, Healthchecks, ntfy, Tailscale, Cloudflare, GitHub Pro and ChatGPT Plus (design L414, L429-436, L1086, L1103; ledger L50-60).
- **Fix:**
  - Steps 1-4: only Anthropic API plus free Groq (which is already the named fallback, design L1160), plus the free infrastructure services.
  - Open OpenAI API at step 5 (judge and reviewer fallback), the sandbox at step 5, DeepInfra at step 9 (operator), and search at step 5 only if the runner needs it.
  - Write this staging into the money table.
- **Cost:** saves account overhead and idle prepaid balances (US$5-25 each) sitting unused for weeks.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Open each paid account only at the step that first needs it?"

### 10. Step 8 is too big and sits past the credit; cut a thin slice early
- **Why it matters:** one step holds the scanner, laptop worker, watchers, filing team, food log, snapshots, translators, dashboard, Presidency, Academy, progression, League, living brain and project page. That's where the schedule will stall, and the showpiece Tyler cares about comes last.
- **Evidence:**
  - design L1300.
  - The cost check puts step 8 "past the credit's range" (cost check L36).
  - CG-09's "one real task end to end" was dropped, but "can return later as a test inside the existing steps" (DL L830).
  - The credit calendar allows page code on DEMO data once step 3 sets the event shape (design L1317).
- **Fix:**
  - Split step 8 into 8a (dashboard core plus a basic living brain on real events), 8b (scanner, watchers and filing team) and 8c (Presidency, Academy, progression and League).
  - Add one "real task end to end" milestone at the end of step 3: a note goes into the inbox, is filed, searched and shown on the dashboard.
  - Use leftover credit in late October for the dashboard v0 page on DEMO data.
- **Cost:** cheap now, since it's a re-ordering. Later it means months before anything visible works.
- **Effort:** M.
- **Decision from Tyler?** Yes: "Split step 8 into three, and add a 'one real task end to end' check at the end of step 3?"

### 11. The 1,906-line design is re-read every session; give the builder a per-step extract
- **Why it matters:** re-reading was the largest cost share in a measured run. It also means the builder reads stale passages that GP lines override.
- **Evidence:**
  - The design is 1,906 lines (about 303 KB), up from 1,293 at the lock (R10).
  - Opus review: "Claude's instructions, re-read every step … 32%"; "a helper agent reads long documents … could cut a run like this by roughly a third" (artifacts/opus-max-review.md L290, L304-305).
  - Section 17 has become a second decision log (design L1440-1612).
- **Fix:**
  - Per step, generate a "step N extract" (the sections the card cites, with the GP overrides folded in) and attach that instead of the full design.
  - Fold the dated §17 lines into the body in the wording pass and leave history to the decision log (AN-21 already says this).
- **Cost:** during the credit it's a quality issue, not a dollar issue. After Nov 4, it means plan hours on every session.
- **Effort:** M.
- **Decision from Tyler?** Yes: "OK for each step to get a short extract of the design instead of the whole thing?"

### 12. Five pipes turn Tyler's activity into records; merge them on paper before they're built
- **Why it matters:** each pipe has its own schedule, model calls, tests and failure modes. That's duplicated machinery and duplicated spend.
- **Evidence:**
  - The filing team runs every 30 items or every hour, around the clock (design L941; DL L748). That's up to 24 calls a day, about 720 a month.
  - The librarian runs nightly plus a daytime trigger (design L220, L429; DL L764).
  - The Brain Inbox sweep and chat harvest run nightly (design L294-301).
  - Then there are the chat-export translators (design L1300) and the parked "stacked sieves" merge (design L1436).
  - A daytime librarian run "at batch price" may not come back the same day.
- **Fix:**
  - Specify one intake queue with one batching rule and plain-code first guesses.
  - Call a model only on unclear items, and measure the call count in the first watcher week (R8 already suggests this).
  - Decide at the step 3 card whether daytime librarian runs use the non-batch price, or accept next-day results.
- **Cost:** cheap now, on paper. Later it means rewriting live code that already has data in it.
- **Effort:** M.
- **Decision from Tyler?** At the step 3 card: "One intake queue for all capture routes, with a model only for unclear items?"

### 13. GP-03 (the database is the truth) has no backup method, and a live SQLite file copy can be corrupt
- **Why it matters:** this is cheap to get right at the step 3 card and painful after data exists. A corrupt backup only shows up when it's needed.
- **Evidence:**
  - GP-03 is at design L1597, but backups and the restore test are written for files plus events (design L1107, L1239).
  - The old project's lesson: copy the WAL and SHM files or stop first (R8, from cheese-full-history L70).
  - The research says never to copy a live WAL file; use VACUUM INTO or the online backup tool (R5a).
- **Fix:** the step 3 card makes nightly `sqlite3 .backup` or `VACUUM INTO` the snapshot that restic uploads, and the monthly restore test opens that snapshot.
- **Cost:** about 10 lines of script now. Later, possibly lost data.
- **Effort:** S.
- **Decision from Tyler?** No (it's a build detail; flag it on the step 3 card).

### 14. Performance is unmeasured where it matters: the server CPU for voice, and the phone for the 3D brain
- **Why it matters:** both choices were made for being free. If they're too slow, the fallback is paid voice or a rebuilt page.
- **Evidence:**
  - Voice: Kokoro runs on the CPU (design L433) of a server with 4 cores and 7.8 GB (kickoff L34). No speed check is tracked (R4, R5a).
  - Living brain: built for about 140,000 cells (design L949) and the phone (design L917). The phone is a Sonim XP Pro (kickoff L39), a rugged, modest device. The playground engine measured 192 ms per tick at about 20,000 cells (R9's run of the actual code).
- **Fix:**
  - Add two 15-minute timing tests to the step 1 results, both free: run Kokoro on the fresh server, and open the Living Body Mock on the Sonim and note the frame rate.
  - Record the numbers. If they fail, plan the paid fallback or a lighter phone view now.
- **Cost:** $0 now. Later, a paid voice (about US$5-10 a month, design L433) or a page rewrite.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Add the two speed tests to step 1's results?"

### 15. Don't spend effort on B2 growth (pushback on another reader's worry)
- **Why it matters:** the time is better spent on things that cost real money. GP-02's "never auto-delete" costs pennies at Anima's scale.
- **Evidence:**
  - B2 is $6.95 per TB per month, the first 10 GB free, billed by byte-hour, with free egress up to 3× what's stored (costbench, verified June 2026). The kickoff matches (R3 §7).
  - At 50 GB that's about $0.28 a month.
  - Caps and Alerts are already set (kickoff L194), and a weekly bucket-size check is on the card (kickoff L241).
- **Fix:** none needed. Keep the existing size check, and add a yearly look at retention.
- **Cost:** about $0.
- **Effort:** none.
- **Decision from Tyler?** No.

### 16. After Nov 4, the builder and every scheduled task share one plan allowance with no priority order
- **Why it matters:** from Nov 5 the build competes with night research, the harvest and reviews for the same weekly limit. There's no meter and no ranking, so the build can starve.
- **Evidence:**
  - Red team A43: "Nothing measures, caps or reserves plan use, so unhurried cloud jobs can starve the sessions that build the hub". Its fix (rank plan use; check the meter before long sessions) is parked at step 6 (red-team data L216-218, L305).
  - Design L1176 and L1309.
  - Which Max tier Tyler has (5x or 20x) isn't recorded: the ledger lists "Max 20x" as "Planned, not bought" (ledger L60) and also says "bonus for having Max" (L58).
- **Fix:**
  - Record the actual Max tier.
  - Pull A43's $0 fix into step 1's results template as one line: plan-use order is builder first, then sweep and harvest, then lessons. Tyler checks the meter before long sessions.
  - Hold off on scheduled tasks until the build has a weekly rhythm.
- **Cost:** $0. Without it, stalled build weeks after Nov 4.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Which Max tier are you on (5x or 20x)? It decides how fast building can continue after Nov 4."

### 17. Use the cost levers the design already names (cache TTL, batch, Flex)
- **Why it matters:** small rules written in now save money on every call later.
- **Evidence:**
  - The design caches "the steady start" but sets no cache lifetime (design L1160).
  - The research: the 5-minute cache expires between calls about 7-10 minutes apart, so the write premium is paid for nothing. The 1-hour cache pays back after 2 reads (R5a, from all-reports L233-234).
  - Opus 5.5 cached reads are 0.05× and batch is half price (verified, eesel Sep 2026; matches design L1155).
  - OpenAI Flex and replaying recorded runs when debugging are not in the design (R5a, R8).
- **Fix:** on the step 2 card, choose the cache lifetime per job by its call spacing, keep everything that can wait on batch, and add "replay recorded runs instead of live calls when debugging".
- **Cost:** $0 to write. It cuts recurring AI spend (amount not measured).
- **Effort:** S.
- **Decision from Tyler?** No (build detail for the step 2 card).

### 18. Process weight: 138 parked bends and many taps; triage them per step rather than applying them all
- **Why it matters:** applying every parked fix overbuilds. Not tracking them loses them. Both slow shipping.
- **Evidence:**
  - 138 parked bends (DL L586). The "read your step's scenarios" rule isn't in design §16 (R7, verified grep: design §16 has no such line; it's only in ledger L33).
  - Friction "kept for now; watch it in real use" has no measure (DL L592).
- **Fix:**
  - Add one line to design §16's recipe-card definition: "read this step's red-team scenarios, re-map them to the current design, and adopt only those under 1 hour or $1 a month; park the rest with reasons."
  - The step 4 dashboard counts approval taps per week.
- **Cost:** cheap now. Later, either lost fixes or a bloated build.
- **Effort:** S.
- **Decision from Tyler?** Yes: "Each step adopts only quick, cheap red-team fixes and parks the rest with a reason?"

### 19. Duplicated page machinery in the playground and maps
- **Why it matters:** every fix has to be made two or three times, and copies have already drifted (the public Map v23 against the playground's embedded Map).
- **Evidence:**
  - The playground embeds the full Map and Living Body pages as JS strings (about 383 KB of 665 KB).
  - The recipe engine is byte-identical in two pages, and so is the Nine Bodies engine (R9 §3).
  - The Map, Explained and Playbook pages are all stale (R2, R8).
- **Fix:** before more playground versions, publish the shared engine and embedded pages as files in one artifact (the `files` option) and load them, rather than inlining copies. Retire or banner the stale public pages instead of hand-syncing them.
- **Cost:** about an hour now. Later, ongoing drift and double work.
- **Effort:** S-M.
- **Decision from Tyler?** Yes: "Banner the stale Map, Explained and Playbook pages ('see the design') instead of updating them by hand?"

### 20. Friend access adds a money line that isn't on the dial board
- **Why it matters:** guests can spend AI money, and Cloudflare Access becomes paid past 50 users.
- **Evidence:**
  - DL L839-841: Cloudflare Access is free up to 50 users, then US$7 per user per month (verified: costbench, Aug 2026). There's a guest daily allowance "dial set before friends are let in".
  - None of this is in the design's money table (design L1202-1209) or the door table (R1, R10).
- **Fix:** when friend access is written into the design, add a "guest pot" row to the money table, inside the system cap, with a default of $0 until Tyler sets it.
- **Cost:** $0 now. Later, a surprise bill from a shared link.
- **Effort:** S.
- **Decision from Tyler?** Later: "Guest AI allowance per day, once you invite friends?"

---

## A realistic 30-day plan (Oct 6 to Nov 4, 11:59 PM PT)
The aim is the most built and tested value from the bonus, without loosening any safety rule. All dollar figures are estimates from the cost check's per-part ranges (cost check L24-32). The first session's real spend replaces them.

**Before the first session (Oct 6-7, no credit used)**
- Check that the credit shows in Settings → Usage (claim deadline Oct 7, 11:59 PM PT).
- Merge PR #3, so the repo matches rev 626.
- Turn on Contabo auto-pay, or set an Oct 23 reminder.
- In chat: the narrow §14/§16 wording pass, and the answers to the yes/no questions above.

**Week 1 (Oct 7-13): step 1, start**
- Session A: approve the card, AGENTS.md and REVIEW.md, then P1, then P14 (moved up), then **P15's reviewer check (moved up)**, then P2.
- Tyler: P0 (about 2 h), then the reinstall.
- Measure credit used after P1 to set the pace.
- Credit: about $15-35.

**Week 2 (Oct 14-20): step 1 server parts, plus parallel step 2 code**
- Session A: P3-P9 (Tyler about 3-4 h: P8 70 min, P9 45 min).
- Session B (needs Tyler's yes, finding 2): step 2's spending gate, model list with prices, privacy fail-closed check and event writer, as plain code with tests, not deployed.
- In chat: the step 2 card and starting dial values.
- Add the two speed tests (Kokoro on the fresh server, Mock on the Sonim).
- Credit: about $40-80.

**Week 3 (Oct 21-27): finish step 1, then release step 2**
- Session A: P10-P13 and the step 1 done-test (restore, kill script, both drills).
- Session B: step 2 pull requests reviewed in grouped batches, then signed and deployed after step 1's done-test.
- Oct 26: hosting renews (auto-pay confirmed).
- In chat: the step 3 card, including GP-03's database backup and the "one real task end to end" milestone.
- Credit: about $40-70.

**Week 4 (Oct 28-Nov 4): step 3 start, plus dashboard on DEMO data**
- Session A: step 3's memory store, event stream, keyword search and inbox, ending in one real note filed and found.
- Session B: dashboard v0 in plain HTML on DEMO data (allowed by design L1317 once the event shape is set), a GitHub Actions dry run of the setup script, and page smoke tests.
- Stop starting new parts by Nov 3, so nothing is cut off half-applied at expiry.
- Credit: about $30-70.

**Likely outcome:**
- Credit used: about $125-255. The low end strands some; the high end uses it all.
- Built: step 1 Live, step 2 Live, step 3 partly Built, and dashboard v0 on demo data.
- After Nov 4: medium effort, Sonnet for routine parts, plan-use order written down (finding 16).

**What not to spend the credit on:** evolution or loop work (FL-69, DL L428), the playground, Citadel art, or design rewrites (do those in chat).

---

## Dropped (couldn't confirm, or outside verification)
- "Claude 4.7+ tokenizer bills about 30% more tokens" (R5a): no current source checked. Dropped.
- "Groq bills a 10-second minimum per request" (R5a, R5b): not re-verified. Dropped.
- "Agent SDK on a subscription draws a separate monthly credit" (R5a): not verified. Dropped.
- Possible Helius US$49 a month plan still billing (R6): this comes from old-project history and can't be verified from here. Tyler can check his card statement if it's a worry.
- R1's "B2 storage only grows" as a cost risk: checked and downgraded (finding 15). The cost is trivial.
- The DeepInfra, Luna and Sol prices in the design (design L414, L1155): not re-verified today. They're used only as design figures, never as checked facts, in finding 8.

## Sources checked (verify only; nothing adopted)
- Anthropic help, "Cloud sessions bonus credit promotion": https://support.claude.com/en/articles/17152539-cloud-sessions-bonus-credit-promotion
- IT-Connect (Sep 29, 2026) on the credit rules: https://www.it-connect.tech/claude-code-anthropic-offers-up-to-250-in-credit-for-cloud-sessions-only/
- Claude model prices (Opus 5.5 $4/$20, batch half, cache reads 0.05×; Sonnet 5.5 $2/$10; Haiku 4.5 $1/$5): https://www.eesel.ai/blog/claude-opus-5-5-pricing
- Backblaze B2 ($6.95/TB per month, 10 GB free, egress 3×): https://costbench.com/software/cloud-infrastructure/backblaze-b2/
- Cloudflare Zero Trust (free to 50 users, then $7/user): https://costbench.com/software/business-vpn/cloudflare-zero-trust/free-plan/
- GitHub Pro ($4 a month): https://capitalandcompute.net/blog/github-pricing-plans-cost/
- Contabo Cloud VPS 4 (4 cores, 8 GB, €5.50 a month): https://www.vpsbenchmarks.com/hosters/contabo/plans/cloud-vps-4


---

# Seat C3: The Guardian: security, privacy, reliability

# C3 — The Guardian (security, privacy, reliability, data safety)

Short forms: MD = docs/design/anima-master-design-v2-frozen-2026-10-03.md (rev 626, line numbers), DL = docs/decisions/decision-log.md, LED = docs/claude/status-ledger.md, KO = docs/handoffs/current-kickoff.md, MEM = memory/. Live checks run Oct 6 by me: GitHub API (read-only), the scheduled-task list, and the desktop device info. I left server addresses and key file names out of this file on purpose.

## Top line
The design's security is unusually careful on paper: add-only backups, signed releases, a kill script off the box, privacy labels enforced by code, and a rule of two. The real danger today isn't the design. It's leftovers from the old project that are exposed right now, and three things that changed after the design froze and were never thought through: the wipe (GP-01), the database becoming the truth (GP-03) and friend access (Oct 6). Specifically:
- The old server's address, the SSH key's file name and path, and a copy of the private key sit in places the design forbids: memory, two published history pages, Tyler's Claude outputs folder, and three disabled scheduled tasks that still have auto-approve and a folder grant.
- The step 1 plan reinstalls the server and then never says "turn off password login" before Tailscale closes public SSH several parts later.
- `main` on GitHub is unprotected today.
- Friend access opens a public web door on a design whose security model says "nothing is open to the public internet".

None of this is expensive to fix. Almost all of it is free and under an hour, but it has to happen before or inside P0, not "later".

---

## FIX TODAY: exposure that exists right now

### 1. A private SSH key copy and the unredacted secrets list are in the folder step 1 files are attached from
**Why it matters:** The Downloads\Claude outputs folder is where Tyler grabs files to attach to the build session. One wrong pick hands a private key or the full key-names list to a cloud session, a reviewer or GitHub.
**Evidence:**
- LED history, Oct 6 8:49 am: the folder "also holds older Oct 2 copies … and the unredacted inventory and key-names list, which must not be attached to the build session".
- cheese-raw-notes.md L431-432: "SSH key: [path removed] A copy also sat in Downloads\Claude outputs\[file name removed] name removed]".
- scooby-full-history artifact L106 also names the copy in that folder.
- KO L86 tells Tyler to attach from "your Claude outputs folder, or Downloads" with no warning.

**Fix:** Before the build session, Tyler makes a folder outside Claude's reach, for example `Documents\private-old-server`, and moves three things into it: the unredacted inventory, the key-names list and the key copy. He deletes the old Oct 2 kickoff, AGENTS, REVIEW and "shared-brain" copies. Then he puts only the redacted inventory back. Add one warning line to KO §10 naming the only file to attach. The key copy dies at reinstall anyway; delete it then.
**Cost:** Free, 10 minutes now. Later it costs a key rotation, plus a gitleaks scrub if it ever lands in a repo.
**Effort:** S
**Decision needed from Tyler?** Yes: "OK to move these three files out of Claude outputs today and delete the old Oct 2 copies?"

### 2. `main` is unprotected and the build is about to start
**Why it matters:** Until P1 sets branch rules, any session with Tyler's GitHub App access, the builder included, can push straight to the official branch. That skips the reviewer and the scanners the whole safety story relies on.
**Evidence:** `gh api repos/cheesewizslapz/anima-hub/branches/main/protection` returns 404 "Branch not protected". `branches/main` returns `protected:false`. Rulesets: `[]`. The repo is private. KO P1 plans "no bypass for admins … PR and checks required".
**Fix:**
- Cheap: turn on a minimal rule today in GitHub settings (require a pull request, block force-push and deletion). P1 then adds the required checks once the Actions exist.
- Alternative: make P1 the very first build part, before P0's server work, which KO already allows.

Also: GitHub Pro doesn't add secret scanning on personal private repos (r4_verify_infra, per R5b), so gitleaks in P1 is the only secret gate. Don't skip it.
**Cost:** Free, 5 minutes. Later it means cleaning up a bad direct push to main.
**Effort:** S
**Decision needed from Tyler?** Yes: "Turn on 'require a pull request, no force-push' on main today, or wait for P1?"

### 3. Server address, key path and Windows username sit in memory, published pages and scheduled tasks
**Why it matters:** GP-01 reuses the same box, so the address will point at the new hub. KO L65 bans addresses and key names from docs and chat, yet they're spread across copies Tyler can't easily track, and some are on published pages.
**Evidence:**
- MEM areas/cheese-deploy.md L8, L9, L12 and areas/cheese-collector-project.md L23 hold the IPv4 address, the key path and the Windows username.
- Published artifact "Cheese — Full History (seed record)" L41 and L66 (address, `root@…`), L89 (key file plus the Downloads copy). "Scooby — Full History" L81, L91 and L106 (address, private repo name, key copy location).
- Project docs archive/history/cheese-raw-notes.md L137, 346, 431, 502-508 and scooby-raw-notes.md L210.
- Live scheduled tasks (checked): "Daily Cheese app audit" and "Cheese status-ledger review" have prompts holding the address and the key path, are bound to the MSI PC with a folder grant on `Downloads\Claude outputs`, and show `permission_mode: auto`. They're disabled, not deleted. "48h Prebond check" is disabled too.

**Fix:**
1. Today: Tyler deletes the three old scheduled tasks. They're disabled, but one toggle would give an auto-approved session SSH with the root key.
2. After the reinstall: replace the address in the two history artifacts and the raw-notes docs with "[old server]". Check that neither artifact is link-shared.
3. Ask Tyler before scrubbing or moving the memory lines to his private notes (they're outside this Project's memory subtree, so the main session must ask).

Note: the address alone isn't a credential. The risk is the combination with the key copy (finding 1) and auto-approve tasks.
**Cost:** Free, about 20 minutes. Later, every leaked copy is a pointer at the live hub forever.
**Effort:** S
**Decision needed from Tyler?** Yes: "Delete the 3 old Cheese scheduled tasks now? And after the wipe, scrub the old server address from memory and the two history pages?"

### 4. The "7 old keys revoked" claim is unchecked, and at least two live credentials are outside the list
**Why it matters:**
- One old key (PumpPortal) can trade from a wallet.
- The Scooby Claude sign-in token and an active Scooby session are on no revoke list.
- A possible US$49/month Helius plan was never checked.

Revoking a key on the service is the only thing that kills it. The wipe doesn't.
**Evidence:**
- LED L9: "Claimed, not checked: all 7 old keys revoked".
- cheese-full-history L117: "Its API key can trade from that wallet … Withdraw … then retire the key".
- cheese-raw-notes L490: Helius Developer plan "$49 … check the Helius dashboard for an active paid plan".
- scooby-full-history L7: the archive was made with the "sign-in token confirmed absent", but the session sign-out is listed as a to-do (R8: grep "sign out" in live docs = 0).

**Fix:** Turn P0 item 3 into a checklist done from each service's own screen:
- the 7 keys;
- plus: sign Scooby out of the Claude account (claude.ai → Settings → sessions);
- the Helius billing page;
- the PumpPortal wallet balance at 0.

Run a gitleaks pass on the private `cheesewizslapz/scooby` repo for any old token.
**Cost:** Free, about 30 minutes. Later: an unnoticed monthly charge, or a trade from the wallet.
**Effort:** S
**Decision needed from Tyler?** No (P0 already requires it). Add the two missing items.

### 5. Two-step sign-in isn't confirmed on the accounts that can destroy everything
**Why it matters:** The Contabo panel can reinstall or power off the server. GitHub can change what deploys. The Claude account holds every chat, Project doc and published page. P0 covers only Bitwarden and email.
**Evidence:**
- LED Paid services table: Bitwarden "Turn on two-step login" (still a to-do).
- KO P0 item 2: Bitwarden and email only.
- KO L124: a GitHub passkey in P1.
- R6, verified in the scooby and cheese raw notes: 2FA on Contabo, Groq and Claude was on the old to-do list. Nothing live lists the Contabo panel or the Claude account.

**Fix:** Add to P0 item 2: two-step on the Contabo panel, GitHub and the Claude account, with recovery codes on paper.
**Cost:** Free, 20 minutes. Later: a server wiped by whoever phishes one password.
**Effort:** S
**Decision needed from Tyler?** No.

---

## STEP 1 GAPS (the wipe and re-lockdown)

### 6. After the reinstall, nothing turns password login off or puts the firewall back before P9
**Why it matters:** The reinstall sets a new root password and leaves stock Ubuntu with public SSH. KO's "Done" list (L34-36: fail2ban, ufw, "password logins are off") describes the old install, which the wipe erases. Nothing from P1 to P8 restores it, and public SSH only closes at P9, possibly days later. A password-only root login on the open internet gets brute-forced by bots within hours.
**Evidence:**
- KO P0 item 8 (L143): "setting a new root password".
- KO L15: "The old P0 items for the root password over SSH … are gone, because the wipe makes them moot".
- grep `PasswordAuth|fail2ban|ufw` in KO finds only the old-install lines 34 and 36.
- P4 (server basics) lists clock, swap, updates and log cap, with no SSH hardening.

**Fix:** Add P0 item 9, done right after the reinstall: one reviewed Server window block that turns off password login for SSH, keeps key-only root login, turns on ufw allowing SSH only, and installs fail2ban. Then verify from the PC that a password login is refused. Better still, fold it into P3's bootstrap so the setup script owns it.
**Cost:** Free, about 15 minutes of Tyler time. Later: a compromised fresh box, and the wipe has to be redone.
**Effort:** S
**Decision needed from Tyler?** No (it's a safety gap, not a choice). Tell him it's being added.

### 7. Only one copy of the old data will exist after the wipe, and the rollback snapshot may not survive a reinstall
**Why it matters:** Tyler wants the old data kept "to dissect for the rebuild". After the wipe, the only copy is the 792 MB bundle on an unencrypted laptop with no backup. That stays true until P13, near the end of step 1.
**Evidence:**
- KO P0 item 1 (verify plus sample restore) and item 7 (Auto Backup snapshot "about 10 days of rollback").
- Nothing checks whether Contabo's Auto Backup snapshots survive "reinstall OS" (R3; grep finds no source).
- KO L39: "Device encryption, not BitLocker". P13 turns it on later.
- LED inventory: "test restore not yet done". B2 isn't signed up yet.

**Fix:** Before pressing reinstall:
- a second copy of the bundle on another disk (a USB stick, or the free 10 GB on B2 as an encrypted upload);
- confirm with Contabo docs or support whether Auto Backup snapshots survive a reinstall;
- switch on Windows Device encryption now rather than at P13 (it's free; it needs the Microsoft-account sign-in, KO L39).

**Cost:** Free (B2 free tier) or about CA$15 for a USB stick. Later: unrecoverable loss of the only research record.
**Effort:** S
**Decision needed from Tyler?** Yes: "Second copy on a USB stick (about $15, also needed by GP-02) or encrypted to B2's free tier before the wipe?"

### 8. The stray key file will be destroyed without being checked
**Why it matters:** An unidentified key file was found on the old server. If it controls anything of value (for example a wallet), the wipe loses it for good.
**Evidence:** archive/handoffs/2026-10-02-open-items-before-lock.md L41: "Check the stray key file … by its public address only, and don't delete it until it's confirmed empty". There's no hit for "stray" in LED, DL, MD or KO apart from map and P3 wording (R3). P0 item 4's excluded-secrets list doesn't cover it.
**Fix:** Add a P0 line: identify it by its public address (read-only) and confirm it's empty. If it's not empty, copy it into Bitwarden before the wipe.
**Cost:** Free, 10 minutes.
**Effort:** S
**Decision needed from Tyler?** No.

### 9. The reviewer and the signing key: the PC is still the single point of failure for deploys
**Why it matters:**
- A keylogger on the gaming PC (where mods get installed) can catch the release passphrase and sign a malicious release. The server would trust it.
- The red team marked this BROKE.
- The hardware key that fixes it is parked under the $0 rule, and nothing live calls it a residual risk.

**Evidence:**
- KO P2 "Optional … hardware security key … parked until the full build exists".
- LED "Parked until the full build exists: a hardware security key".
- R7: RTD E20 marked BROKE, only partly closed.
- MD L1286: releases deploy "only when its tag is signed with Tyler's release key, which lives on his PC behind a password".

**Fix:**
- Cheap: write it down as an accepted residual risk in LED.
- Better: buy the key (US$30-50) before step 2, the first step where deploys run code that holds API keys and money limits.
- In the meantime: no mod installs on the signing PC on build days, and P2's per-signing passphrase stays.

**Cost:** US$30-50 once. Retrofitting after a compromise means rotating every key.
**Effort:** S
**Decision needed from Tyler?** Yes: "Accept the PC-malware signing risk in writing until the full build, or un-park the hardware key (about US$40) before step 2?"

---

## DESIGN GAPS (fix in the step that owns them)

### 10. GP-03 made the database the truth but left no backup or restore method for it
**Why it matters:** Every backup and restore rule assumes files are the truth and the index can be rebuilt. With SQLite as the only truth:
- a corrupt or half-copied database file is real data loss;
- copying a live SQLite file in the middle of a write gives a broken copy.

This exact lesson cost Cheese before.
**Evidence:**
- MD L1597 (GP-03): "SQLite becomes the single source of truth … memory text files are copies … Step 3's recipe card writes out the details".
- Against GP-03:
  - MD L201 "Text files are the truth";
  - L203 "Everything in the index can be rebuilt";
  - L1107, the restore test "rebuild the index from files and events";
  - L1239.
- grep `VACUUM|backup API|wal` in MD and KO finds no backup method.
- R8: cheese lesson "copy WAL and SHM files with the DB, or stop first".

**Fix:** Write these into the step 3 card as requirements, and into MD §14 now:
1. Back up with SQLite's online backup or `VACUUM INTO` a snapshot file, then restic that file. Never back up the live .db.
2. Keep the text copies flowing to the brain repo, as a second, independent way to restore.
3. Rewrite the monthly restore test as "restore the DB snapshot, check its integrity, compare to the recorded event number".
4. One writer queue, and no model or web call inside an open write.
5. Keep the full event files (MD L213) as a third way to rebuild.

**Cost:** Free now (a few lines in a card). Later: a silent corrupt backup, discovered on the day it's needed.
**Effort:** S (write-up), M (build in step 3)
**Decision needed from Tyler?** Yes: "Keep the text copies going to GitHub as a second restore path (recommended), or DB-only?"

### 11. Friend access puts a public door on a design built on "nothing is public"
**Why it matters:** The Oct 6 decision is sound in outline (Cloudflare Access, roles checked in code, spend caps). But it never reached the design, and the design's guarantees all assume a Tailscale-only world:
- the door table says "There are no other doors";
- "being on his Tailscale network is the login".

Guests also add a new path for untrusted input (rule of two) and a new reader of data labelled INTERNAL. INTERNAL was never defined as "safe for friends".
**Evidence:**
- DL Oct 6 ~11:01 am (three lines).
- MD L732 "There are no other doors".
- MD L995 "Being on his Tailscale network is the login".
- MD L1003 "Nothing is open to the public internet".
- grep "guest" in MD = 0. "Cloudflare" in MD appears only for the chat-plug tunnel and R2.

**Fix (design text, before any guest page is built):**
- Add a door-table row: showroom, guest, read-only.
- The showroom serves only SHAREABLE data, or a new FRIENDS label. Never INTERNAL by default, never PRIVATE.
- The showroom runs as its own service, without the gateway's keys. Guest AI calls go through the gate with a per-guest daily cap that is on the dial board.
- The hub must check Cloudflare Access's signed identity token on every request, not just trust that traffic came through the tunnel. Bind to localhost or to the tunnel only, so nobody can go around the front door.
- Guest text is untrusted input.

**Cost:** Free (Cloudflare Access free to 50 users). Retrofitting audience labels after friends are already inside means re-labelling the whole brain.
**Effort:** M
**Decision needed from Tyler?** Yes: "Should friends see only items marked shareable (safe), or also everyday project notes (INTERNAL)?"

### 12. Voice and cloud-model privacy: the rules disagree, and provider settings aren't set
**Why it matters:**
- MD labels voice transcripts as covered by privacy labels, but the voice plan streams Tyler's speech to Groq's cloud. Anything he says out loud then goes to a third party, whatever its label.
- Provider opt-outs only apply from the moment they're switched on.
- Batch jobs at Anthropic aren't zero-retention.

**Evidence:**
- MD L1074: labels cover "voice transcripts".
- MD L433: "Groq's free Whisper to listen".
- MD L452: Groq allowed for INTERNAL with ZDR on.
- MD L449-450: Anthropic and OpenAI retention.
- R5b: the opt-out checklist is LOST. Anthropic feedback-button retention of 5 years, OpenAI `store` defaults, and the Copilot training opt-out appear nowhere live. I confirmed by grep that `store:false`, feedback and consent have no hits in MD.

**Fix:**
- One line in MD: "Live voice is INTERNAL by default. Saying 'private' switches to laptop-only transcription; no raw audio is kept (transcribe, then delete)."
- A step 2 checklist, done before the first API call: Groq ZDR on; Anthropic org feedback off; OpenAI calls with `store:false`, and no Files or Assistants; GitHub Copilot training opt-out recorded; PRIVATE never sent through any batch API.
- Wake word on the laptop only, push-to-talk on the phone. This also avoids recording other people, which is a Criminal Code s.184 issue when Tyler isn't part of the conversation (R5b and r2_privacy).

**Cost:** Free. Later: data already retained can't be recalled.
**Effort:** S
**Decision needed from Tyler?** Yes: "OK that normal voice chat goes to Groq's cloud (deleted right away with ZDR), and 'private' voice notes stay on the laptop?"

### 13. Laptop watchers record window titles and sites visited, which can carry tokens and private details
**Why it matters:** Tier one is "always on". Window titles and URLs routinely contain email subjects, document names, banking pages, and sometimes login or reset tokens in the URL. The never list blocks typed passwords, not titles or URLs.
**Evidence:** MD L939, tier one: "the app in front … window titles … downloads, sites visited". The runner strips query strings only on its own outbound path (MD L1098-1100). No watcher rule does the same.
**Fix:** In step 8's card:
- the watcher drops URL query strings and fragments, and keeps the domain only for banking, mail and auth domains;
- titles from a never-list of apps (password manager, bank, mail) become "[private app]";
- tier-one events are PRIVATE by default and filed only on the laptop, which matches AN-06.

**Cost:** Free now. Later: scrubbing secrets out of months of events and backups.
**Effort:** S
**Decision needed from Tyler?** No (it tightens an existing rule). Tell him.

### 14. Prompt injection: files, chat exports, mail and logs aren't cleaned the way web pages are
**Why it matters:** The web runner strips hidden text and labels pages "a claim, not an instruction". Other untrusted sources go straight to the filing team:
- downloaded PDFs and cloned repos on the PC;
- chat exports;
- mail (designed as a feed with no door);
- logs.

Mail is the worst case: anyone can email Tyler, and mail is also private, so the rule of two is in play.
**Evidence:**
- MD L1100: the stripping is runner only.
- MD L945: chat translators scrub keys only.
- MD L939: mail, calendar and the money group are tier-one feeds.
- R1 and R8: mail has no entry in the door table or the access table.
- R5a: "instructions inside files tagged quoted-instruction", invisible-Unicode stripping for files, and "logs are untrusted" are all LOST.

**Fix:** One rule in MD §15: every ingested source that Tyler didn't type gets the runner's cleaner (strip invisible Unicode, label it "quoted, not an instruction") and a trust cap by origin. Mail and calendar get a door-table row before any feed is built. A per-source cap in search stops one big file flooding answers.
**Cost:** Free now. Later: a poisoned memory that has already spread through the nightly tidy.
**Effort:** S (rule), M (build)
**Decision needed from Tyler?** No.

### 15. Runaway spend: the guards are good, with three gaps
**Why it matters:**
- The hard ceiling depends on prepaid balances with auto top-up off. OpenAI turns auto-recharge on by default.
- A billing refusal looks like an outage and can silently fail over to the other provider.
- Wrong prices under-book with no alarm until the next day.

**Evidence:**
- MD L1198 "No price, no call".
- MD L1206 hard ceiling "About US$40".
- R7: RTD F11 (billing refusal vs outage) and F08/B12/F47 (wrong prices), both parked to step 2. "Compare dollars, Amber at 25% over" is not in MD.
- R2/R7: OpenAI auto-recharge is on by default (N20).

**Fix:** In the step 2 card:
- screenshot proof that auto-recharge is off on each provider;
- treat "out of credit" errors as a halt, not a failover;
- a daily dollars-versus-booked comparison with an Amber at 25% over;
- away mode (GP-07) wired into the pause table so no paid job runs on after 48 hours.

**Cost:** Free. Later: a surprise bill.
**Effort:** S
**Decision needed from Tyler?** No.

### 16. Silent failure: the phone alert path depends on settings nobody has tested on his actual phone
**Why it matters:** Every alarm ends at the Sonim XP Pro. Android battery optimisation can kill ntfy. Android allows only one VPN, so any other VPN app silently cuts Tailscale and with it the private ntfy, the pause and capture buttons. The passkey (GP-06) is also untested on this phone.
**Evidence:**
- MD L772 (ntfy, Do Not Disturb breakthrough).
- KO L39: phone is a Sonim XP Pro.
- grep "battery" in MD and KO = 0 (R7).
- R5a: the one-VPN rule and battery settings are both LOST.
- GP-06's passkey check is placed "before step 4" (MD L1600).

**Fix:** In P7: set ntfy to "unrestricted" battery; confirm no other VPN app is installed; send a test Red with the phone idle for 1 hour. Check passkey support on the phone now (5 minutes) rather than at step 4. The answer decides whether the PIN design stays.
**Cost:** Free, 15 minutes.
**Effort:** S
**Decision needed from Tyler?** No.

### 17. Lost phone, lost laptop: recovery has gaps that can't be closed on the day
**Why it matters:**
- If the phone, laptop and paper are lost together (fire, theft from a vehicle, a fishing-trip accident), the fix depends on a trusted person who hasn't been chosen.
- GP-06 moves big-tap protection from "a PIN not on the phone" to "a passkey on the phone". A thief with the phone and its unlock code then has both factors. Nobody analysed that change.
- Secrets in URLs (ntfy topics, Healthchecks links) need rotating on device loss, and no list exists.

**Evidence:**
- MD L1116: break-glass sheet, second sealed copy, "Tyler picks the person".
- R7: RTD F34 marked BROKE, the person not chosen.
- MD L995: the PIN "never saved on the phone, so a stolen phone can't use them".
- MD L1600 (GP-06).
- MD L999: "lost phone" action on the PC.
- R4/R5b: URL-secret rotation LOST.

**Fix:**
- Tyler names the trusted person and where the second sealed sheet goes (free).
- Keep a short PIN as well as the passkey for the money and safety taps, so it's something you know and something you have.
- The break-glass sheet gains "rotate these URL secrets" (ntfy topic, Healthchecks ping links) and "sign out all Claude and GitHub sessions".
- Bitwarden emergency access (about US$20 a year) stays parked unless no person is chosen.

**Cost:** Free, plus an optional US$20 a year.
**Effort:** S
**Decision needed from Tyler?** Yes: "Who holds your second sealed recovery sheet? And keep a PIN together with the fingerprint for the biggest taps?"

### 18. Single points of failure that are accepted but not written down
**Why it matters:** Each of these is fine as a choice, but only if it's a choice:
- the judge has no funded backup from steps 5 to 9 (DeepInfra funded only at step 9);
- the laptop is the only PRIVATE reader, "no backup by design";
- the taskmaster "has a backup", but it's plain code and none is defined;
- the GitHub repo is the only route for deploys and rollbacks.

**Evidence:**
- MD L438 (judge backup on DeepInfra; laptop has no backup by design).
- R7: FLR Part D funds DeepInfra "only when the operator arrives (step 9)".
- R1: MD L722 "taskmaster … has a backup", undefined.

**Fix:** One table in LED: "accepted single points of failure", each with what happens when it dies and the manual workaround. Name free Groq as the judge's interim third-maker backup (RTD F42).
**Cost:** Free.
**Effort:** S
**Decision needed from Tyler?** No.

### 19. Backups grow without limit and the weekly USB copy has no drive
**Why it matters:**
- GP-02 turns off automatic clean-up, so B2 storage only grows.
- The weekly unplugged copy needs a USB drive that's on no purchase list. In practice it will never happen.

Cheese's backups grew to 27 GB without anyone noticing.
**Evidence:**
- MD L1596 (GP-02).
- MD L1111 still says 30 days.
- KO P8: "No lifecycle rule".
- LED "Parked": only the hardware key and Bitwarden Premium. No USB.
- R8: cheese backups 27 GB.

**Fix:**
- Buy one USB drive. It covers finding 7's second copy, GP-02's weekly copy and P13's Veeam image.
- Add a monthly sticky reminder for "B2 size and clean-up review", alongside the B2 Caps & Alerts already planned.
- Correct MD L1111.

**Cost:** About CA$15-25 once. Later: no offline copy at all when ransomware or a key leak hits.
**Effort:** S
**Decision needed from Tyler?** Yes: "Buy a USB drive now (about $20)? It's one of the cheapest safety wins in the plan."

### 20. The builder will read stale safety text (PIN, "nothing deleted", 30-day lifecycle)
**Why it matters:** The step 1 builder reads MD §14 and §16. Both still describe pre-GP rules: "nothing on the old server is deleted", the mailbox repo in step 1, the PIN, the 30-day lifecycle. The GP lines "win", but a builder that misses that rule implements the old behaviour.
**Evidence:**
- MD L1293 (step 1 "nothing … deleted").
- MD L1111 (30-day lifecycle).
- MD has 88 "PIN" hits against L1600.
- MD L1593: GP lines "win until the wording pass".
- LED OPEN 24 is still optional.

**Fix:** Do the GP wording pass for §14 and §16 at least (OPEN 24) before the first build session, or add a one-paragraph "GP overrides" box at the top of KO's read-first list. PR #3 must merge first so the repo copy matches.
**Cost:** Chat time on the plan, not credit.
**Effort:** S-M
**Decision needed from Tyler?** Yes: "OK to do the §14/§16 wording pass now (no rule changes, text only)?"

### 21. Records and secrets of record have no backup outside claude.ai
**Why it matters:** The Project docs, decision log and design live in claude.ai, with a GitHub copy only when Tyler merges a pull request. The last full Project zip is from Oct 3. If the account is locked or a doc is overwritten, the record of every decision depends on a lagging repo copy.
**Evidence:**
- LED "Backups": a zip "as they were before the Oct 3 clean-up".
- PR #3 open (rev 626 and Oct 4-6 docs not on GitHub).
- R2: "No scheduled backup of the claude.ai Project docs".

**Fix:** Merge PR #3. Make "docs sync pull request" a weekly habit, or a scheduled task that opens the pull request for Tyler to merge. Request a Claude data export now: it also feeds AN-12, and the download link lasts 24 hours.
**Cost:** Free.
**Effort:** S
**Decision needed from Tyler?** No (merging is his click).

### 22. Published pages: the Map shows the defensive layout and two pages leak private data
**Why it matters:**
- The link-shared Map lists the vendor stack and defence order: Backblaze no-delete keys and hide behaviour, kill script order, door table, PIN lockout counts.
- Tyler accepted this on Oct 6.
- The private playground embeds the Immune View, which must stay private. Sharing that link leaks it, and nothing on the page warns.
- An archived Project doc keeps a personal remark word for word.

**Evidence:**
- DL Oct 6 ~8:50 am "The Anima Map stays link-shared".
- anima-map.html L852, 895, 1110-1114 (defensive details).
- R9: the HUB embeds the immune view.
- archive/research/2026-10-05-chatgpt-anima-hub-review.md L282 (personal remark).

**Fix:** Accepted risk; no reversal asked. Two cheap guards:
- When the Map is next refreshed, remove exact counts and vendor-specific key behaviour (keep the ideas).
- Add a "PRIVATE — do not share" banner on the playground.

Trim the personal line from the archived transcript if the archive ever syncs to GitHub.
**Cost:** Free.
**Effort:** S
**Decision needed from Tyler?** No (already decided). Flag it only.

### 23. Living-brain pages put names into the page as raw HTML
**Why it matters:** Step 8 shows real file and project names from the scanner. That's untrusted text. The mock code inserts it with `innerHTML`, so a file named with HTML or script runs code in Tyler's dashboard session. That session is where big taps happen.
**Evidence:** R9 and the ChatGPT audit F15: MOCK L1052 `L.el.innerHTML=projName(p)+…`. The view tools carry over from the playground (DL Oct 4).
**Fix:** A step 8 rule, plus a REVIEW.md question: "all data shown as text (`textContent`), never `innerHTML`". Add a strict Content-Security-Policy header on the hub pages.
**Cost:** Free now.
**Effort:** S
**Decision needed from Tyler?** No.

---

## Dropped (couldn't confirm, or not mine)
- "Contabo Auto Backup snapshots are deleted by a reinstall": not confirmed either way. Kept only as a "check it" item in finding 7.
- GitHub collaborators, deploy keys, webhooks and Actions permissions: the proxy blocks these API paths (403), so I couldn't verify who else has access. Tyler should glance at Settings → Collaborators and Deploy keys himself.
- Whether the Cheese and Scooby history artifacts are link-shared: the index doesn't record sharing state. Finding 3 says "check".
- The current contents of the Downloads\Claude outputs folder: no folder is connected to this session, so I couldn't list it. I relied on the ledger's Oct 6 8:49 am check, which was made with Tyler's folder grant.
- DNS exfiltration and Tailscale certificate-log machine names (R5b): real but low-impact at step 1. Folded into the step 5 runner card, not listed separately.
- Contabo DPA and PIPEDA: only matter if other people's data or a product arrives. Lower priority than the friend-access labels.


---

# Seat C5: The User: Tyler's everyday experience

# C5 — The User: Tyler's everyday experience

Seat: will Anima be pleasant and useful day to day for a beginner who works mostly from an Android phone (Sonim XP Pro) on unreliable internet, and treats this as a hobby?
Short forms: MD = docs/design/anima-master-design-v2-frozen-2026-10-03.md (rev 626); KO = docs/handoffs/current-kickoff.md; LED = docs/claude/status-ledger.md; DL = docs/decisions/decision-log.md; PMEM = memory/projects/01a0f53a-.../; HUB = artifacts/anima-hub-playground.html; MOCK = artifacts/living-body-mock.html. Every line cited below I opened and checked myself.

## Top line (verdict)

The design is careful about Tyler's safety and honest about cost. It has not been designed around Tyler's actual day. Four gaps stand out:
- **Internet:** nothing in the design or the kickoff plans for a dropped connection. The pages need a live Tailscale link, and the Server window paste blocks have no "safe if the connection drops" rule.
- **Taps and pings:** nobody has added up how many taps, pings and recurring chores he'll face. The design keeps adding "Flagged: more taps" lines, and standing approvals are parked.
- **The wait for the fun part:** the parts he would enjoy (the living brain, Presidency, Academy and voice) arrive at steps 8 and 9. Before that come about 13 hours of his own time for step 1 alone, plus infrastructure for weeks.
- **Too many docs and pages:** the newcomer pages are already wrong. Several of his standing rules never reached the kickoff the builder will read.

Good news I checked: his phone is not weak. It has a Snapdragon 7 Gen 3, 8 GB of memory, a 1080×2408 screen, a fingerprint reader and a hardware push-to-talk key. The 3D brain and the passkey plan are realistic on it, provided the pages are built with phone limits in mind. Most fixes are cheap now and costly later. None need money.

## Findings (ranked by impact)

### 1. No plan for unreliable internet in the build or the pages
- **Why it matters:** Tyler's own words: "a dropped connection never leaves work half-finished." Today a dropped SSH session can stop a pasted Server window block halfway through. Every page also needs a live Tailscale connection, so a bad signal means no cockpit at all, not even a stale one.
- **Evidence:**
  - PMEM/profile.md L27 states the rule.
  - KO has 0 hits for "resum", "tmux" or "dropped". The step-1 rules (KO §6 L60-70) never mention connection loss.
  - MD L995 says pages are reachable "only over Tailscale".
  - MD has 1 hit for "offline", and it's about sandboxes. "Cached answers" (MD L801) is about the AI cache, not an offline view.
  - The playground's offline copy "doesn't update itself" (ideas/2026-10-03-anima-hub-playground-foundation.md L206).
  - LED OPEN 32 says the offline copy errors in the app's file viewer.
- **Fix:**
  - Add a standing rule to KO §6 and AGENTS.md: every Server window block runs inside `tmux` or `systemd-run`, writes its result to a file, and is safe to re-run. The block's last line prints DONE, so Tyler knows it finished. Bring back the old rule "check every file exists before a command uses it" (archive Oct 1 kickoff L30).
  - Add a design line for pages: the dashboard and briefing save a last-known snapshot on the phone. When offline it shows the age in grey (this fits principle 1, "stale shows grey").
  - Phone captures queue and resend themselves (GP-10 already says "saved on phone" first).
  - Stamp offline copies with their version and date on screen.
- **Cost:**
  - Cheap route: the rule text is free now. The phone snapshot is about half a day inside step 4's dashboard v0.
  - Expensive route: retrofitting offline use after step 8 means reworking every page.
  - Now vs later: almost $0 now. Later costs a rework, and a half-applied server part costs a rebuild.
- **Effort:** S for the rules. M for the page snapshot.
- **Decision needed:** Yes. "Should the dashboard keep a read-only copy on your phone that works with no signal (it shows how old it is), or is online-only OK?"

### 2. Nobody has counted daily taps and pings, and the design keeps adding them
- **Why it matters:** A beginner flooded with confirmations starts tapping yes without reading. That quietly defeats every safety tap.
- **Evidence:**
  - The "Flagged: more taps" lines are FL-17, FL-24, FL-25 and SF-08 (MD L1468, L1475, L1476, L1525).
  - GP-04 adds a single-use tap for every outside action (MD L1598).
  - Below A rank, every plan is read back to Tyler, the judge's rulings come as one-tap confirms, and the librarian files as "pending" (MD L573-574).
  - Amber alerts can reach about 3 a day, plus 3 digests (MD L755-756).
  - Standing approvals sit in "Later, when the first project needs it" (MD L1338-1341). The record already "has room" for them (MD L1261).
  - The red team's "watch everyday friction in real use" (DL 592, held) has no measure and no OPEN item (LED has 0 hits for "friction").
- **Fix:**
  - Set a tap budget on the dial board (for example a target of 10 or fewer decision taps a day). Have dashboard v0 (step 4) count taps a week and the median seconds before approve. Approving in under 2 seconds again and again is the rubber-stamp signal, shown to Tyler, never used to punish.
  - Move standing approvals (sandbox-only, budget-capped, with an end date) into step 4 so the approve buttons arrive together with the cure.
  - Add one line to every recipe card: "taps this step adds per day".
- **Cost:**
  - Cheap route: a counter and one dial now (about $0, an hour in step 4).
  - Expensive route: redesigning approvals after Tyler has learned to ignore them.
  - Now vs later: almost free now. Later costs trust in the whole safety model.
- **Effort:** S/M.
- **Decision needed:** Yes. "What's the most decision taps a day you'd put up with: 5, 10 or 20? And should standing approvals for sandbox-only repeat jobs come in step 4, not 'later'?"

### 3. The first fun or useful thing arrives at step 8, so expect a slump in motivation
- **Why it matters:** It's a hobby. Steps 1 to 7 are invisible plumbing, and step 1 alone needs about 13 hours of Tyler's own time.
- **Evidence:**
  - Tyler's time for step 1: KO L253.
  - The pages, Presidency, Academy and living brain are all in step 8, and voice is step 9 (MD L1300-1301).
  - The "one real task end to end" test was dropped (CG-09, DL 830).
  - "Build a spine first" was overridden (MD L1873).
  - The credit calendar does start page code on DEMO data after step 3 (MD L1317). That's the right seed, but it has no milestone or owner.
- **Fix:**
  - Add three visible wins:
    - after step 3: Obsidian's free graph view of the first real brain files (already named at MD L917) as the "first cell" moment;
    - in step 4: dashboard v0 with real spend and needs-you;
    - inside steps 4-5: CG-09's "one real task end to end".
  - Now (see finding 13): a simple build quest log page driven by the results doc's Built, Tested and Live checks.
- **Cost:**
  - Cheap route: all three are already in the design or free. The work is writing them as milestones on the step cards.
  - Expensive route: pulling the Presidency forward (no; keep it in step 8).
  - Now vs later: $0 now. Later the risk is a stalled build.
- **Effort:** S.
- **Decision needed:** Yes. "Do you want a small real win at the end of steps 3, 4 and 5 (first brain view, live spend page, one real task done end to end)?"

### 4. Several of Tyler's standing rules never reached the kickoff and AGENTS.md the builder reads
- **Why it matters:** The step 1 builder reads only the kickoff and parts of the design. Rules missing from those files will be broken in the very first session.
- **Evidence:** KO has 0 hits for each of these:
  - "verify the file was delivered before giving any paste command" (memory/preferences.md L18; it went wrong again Oct 6, LED L179);
  - unreliable internet (PMEM/profile.md L27);
  - "pictures and diagrams help him learn" (PMEM/preferences.md L10; KO has 0 hits for "picture" or "diagram");
  - "lay a set of items out together, not one per message" (PMEM/preferences.md L9). KO L67 says "one step at a time" instead, and that clashes when he walks through the recipe card, AGENTS.md and REVIEW.md;
  - "a failure is flagged and seen through to a verified fix" (PMEM/preferences.md L14). KO says only "finish or roll back";
  - "partner, not yes-man: push back honestly" (memory preferences);
  - "always check GitHub too" is in LED L82 but not in KO;
  - "sometimes answer in his own words" is in MD L985 but not in KO L70.
- **Fix:** Add six short lines to KO §6, the paste message (KO §10) and AGENTS.md step 9:
  - check every file is really in the folder before handing over a paste;
  - every Server window block is safe if the connection drops;
  - walk through a set of items together, then quiz one question at a time;
  - use a picture or diagram for each new idea;
  - a failure gets flagged and followed to a verified fix;
  - push back when Tyler's call looks weak.
- **Cost:**
  - Cheap route: about 15 minutes of text now.
  - Expensive route: none.
  - Now vs later: free now. Later it costs wasted sessions and repeat fixes.
- **Effort:** S.
- **Decision needed:** No. These are his own stated rules. (Only the "together vs one at a time" wording needs a quick look from him.)

### 5. Phone performance: realistic on his phone, but the playground and mock already break phone basics, and the real page has no phone test
- **Why it matters:** The living brain is the showpiece, and Tyler will mostly open it on his phone. Code carried over from the playground brings these problems along.
- **Evidence:**
  - **The phone:** Sonim XP Pro (KO L39). Specs (web-checked): Snapdragon 7 Gen 3, Adreno 720, 8 GB memory, 1080×2408 at 90 Hz, 5,000 mAh battery. Mid-range and capable.
  - **The planned page:** about 140,000 cells (MD L949). The only phone rule is one table row: "the phone shows fewer cells at once" (MD L915), with no number and no test.
  - **What's wrong in the playground today (HUB):**
    - The hidden Organism sim keeps running behind the default Living Body tab, with a 12 ms-per-frame budget (HUB L2470, L2697). That costs battery and heat.
    - Run-bar buttons are .72rem with 4-7 px padding (HUB L179-180), far below a 44 px tap target.
  - **The mock** hides the legend completely under 820 px, with no way to open it (MOCK L122).
  - three.js r128 loads from a CDN (HUB L628; MOCK L254), so it doesn't work offline unless he uses the offline copy.
- **Fix:**
  - Open the current mock on the Sonim now ($0) and record frames per second at 10k, 30k and 60k cells. That sets the real phone cell budget.
  - Write into step 8's done-test: "smooth (about 30 fps) on the Sonim at the phone cell budget, 44 px tap targets, legend reachable, no hidden simulation running".
  - Fix F14 and the tap targets in the playground now, since its view tools carry over (LED OPEN 28).
- **Cost:**
  - Cheap route: a 10-minute phone test now and three lines on the step 8 card.
  - Expensive route: rebuilding the renderer after step 8.
  - Now vs later: almost $0 now. Later it's a rework.
- **Effort:** S (test, card lines). M (playground fixes).
- **Decision needed:** No. (Tyler runs the 10-minute phone test.)

### 6. His phone's hardware PTT key is a natural capture and push-to-talk button, and nobody has noticed
- **Why it matters:** "Capture is instant and frictionless from anywhere" (MD L292). A physical button beats unlocking the phone and finding an icon, especially in the truck (LED L203: decisions made "by voice from the truck").
- **Evidence:**
  - The Sonim XP Pro has a dedicated PTT key plus programmable keys (web-checked spec).
  - The design says only "a free shortcut app" home-screen button (MD L297), with no app named (MD has 1 hit for "shortcut app").
  - Voice is push-to-talk for now (MD L909).
- **Fix:**
  - At step 6, check whether the Sonim's programmable key can launch the capture shortcut (HTTP Shortcuts or similar), and later the operator's push-to-talk.
  - Name the shortcut app in the design.
  - Add "battery: unrestricted" for ntfy and the shortcut app to P7's phone test. MD and KO have 0 hits for "battery". Android's battery saving can quietly kill both.
- **Cost:**
  - Cheap route: $0 and a few minutes of phone setup.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "Want the PTT key on your phone set up as the 'save this idea' button (and later 'talk to Anima')?" The check that the key can be remapped is unverified until it's tried on the phone.

### 7. Until step 6, voice ideas are lost; the Brain Inbox has never been processed
- **Why it matters:** Voice is how Tyler works on the move. Voice sessions can't write files, so decisions made by voice silently go unrecorded.
- **Evidence:**
  - LED L182: "the decisions were made on Oct 5's voice call, which can't write files, and the write-up hadn't happened."
  - artifacts/living-body-brief.md L188: "Ledger: could not be opened from the voice session."
  - The Brain Inbox "Filed" section is empty (artifacts/brain-inbox.md L25-27). The nightly sweep is step 6 (LED L116).
  - "Teach a task by showing it" (brain-inbox.md L23) and the "subscription board" (L22) appear in no live doc.
- **Fix:**
  - Add a standing ritual now:
    - every voice call ends with "add today's decisions to the Brain Inbox" (voice can write to Claude Docs, MD L296);
    - the next text session starts by filing the inbox into the log and ledger, and moves each line to Filed.
  - Add a ledger OPEN item for the two unfiled ideas.
- **Cost:**
  - Cheap route: $0, a rule line in LED standing rules.
  - Expensive route: building the step 6 sweep early (not worth it).
- **Effort:** S.
- **Decision needed:** Yes. "Should every voice call end with Claude reading back today's decisions into the Brain Inbox, and every text chat start by filing it?"

### 8. Alert noise: the daily baseline is already about 8 phone touches before any real work
- **Why it matters:** Pings that aren't about decisions train him to ignore the ones that are. The design says so itself (MD L759).
- **Evidence:**
  - A daily test ping needs a "got it" tap; two days without one is an Amber plus an email (MD L772).
  - Up to 3 Ambers and 3 digests a day (MD L755-756).
  - A morning quest board (MD L957).
  - Sticky alerts are exempt from the cap (MD L765-766).
  - Away mode (GP-07, MD L1601) isn't tied to the test ping, so a weekend away produces an Amber.
- **Fix:**
  - Fold the daily "got it" into the first digest, so one tap confirms the path and opens the digest.
  - Pause the test-ping Amber while away mode is on.
  - Default to 2 digests (morning and evening) with a dial.
  - Add the research's "alerts sent vs acted on" number to the dashboard (all-reports part 2 L1933, r3_gaps §2; MD has none).
- **Cost:**
  - Cheap route: wording and dial changes now, $0.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "Two digests a day or three? And should the daily alarm check ride on the morning digest instead of being its own ping?"

### 9. Tyler's own time per step is estimated only for step 1, and recurring chores were never added up
- **Why it matters:** He needs to know what the hobby costs in hours, not just dollars, especially with the credit expiring on Nov 5.
- **Evidence:**
  - Step 1: about 13 hours (KO L253), including P0's 2 hours on his own screens (KO L47, L145).
  - 108 "Tyler only" tests are spread across the steps (DL 585). 78 of them have no card yet (R7, checked against DL 585).
  - Recurring chores in the design:
    - a weekly USB copy (GP-02, KO L16);
    - contradiction court, up to 5 a week (MD L966);
    - a weekly press conference and a monthly budget day (MD L967-969);
    - the daily test ping (MD L772);
    - the quest board (MD L957).
  - No total exists anywhere.
- **Fix:**
  - Each recipe card gets "Tyler's hours this step" and "recurring minutes a week this step adds".
  - LED keeps a running total of weekly upkeep, with a target he picks.
  - Fun chores (quests, Academy) are counted separately from upkeep.
- **Cost:**
  - Cheap route: $0, two lines per card.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "How much non-fun upkeep a week is OK once it's running: 30 minutes, 1 hour or 2 hours?"

### 10. Releases and the kill switch are PC-only, so building moves at the pace of his desk time; say so plainly
- **Why it matters:** He mostly works from his phone. Every deploy needs him at the PC: a passphrase on every signing, and pasting the reviewer's verdict into the script. That's correct for security, but it's a surprise if nobody tells him.
- **Evidence:**
  - Signed releases are made on his PC (MD L1764).
  - The passphrase is asked on every signing, and the verdict is pasted on the PC (KO L155, L158).
  - The kill script is "never on the server or the phone" (MD L1114).
  - Away from the PC, the phone's only safety tool is pause (MD L790-791).
- **Fix:**
  - Keep it as is (security first), but add to KO §1 and the step cards: "deploys need you at the PC; batch them".
  - Give him a phone list for each step (plan reviews, approvals, learning aids, results reading) so phone time still moves the build.
  - Make sure the pause button and the "lost phone" action are tested from the phone in P7 and P9.
- **Cost:**
  - Cheap route: $0, wording.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** No.

### 11. Too many docs and pages to keep straight; the newcomer pages are wrong
- **Why it matters:** He can't tell which page tells the truth. Wrong friendly pages mislead him and anyone he shares them with.
- **Evidence:**
  - 99 Project docs (list.txt) and 5 living docs: the design is 1,906 lines, plus the log (841), the ledger (359) and the kickoff (386).
  - About 16 Anima pages listed in LED L35-42.
  - "Anima, Explained" says "Tyler's sign-off on every change" (artifacts/anima-explained.md L39), which is wrong under principle 3 and GP-04.
  - The Map footer admits it doesn't show the AN changes (anima-map.html L1275, per R9), and it still says "Text files are the truth" and "PIN".
  - Lock Lines still invites answers that were decided Oct 2 (R9; LOCK L75-76).
  - The ledger's "Start here" is one dense block (LED L5-19).
- **Fix:**
  - One phone-friendly "Anima Today" page as Tyler's single front door: what's next, what needs him, his recurring chores and links. It's written from the ledger's top, with the as-of date shown.
  - Put a top banner on Explained, Map, Lock Lines and Playbook: "Out of date since Oct 3, see the design". Or retire them (his call; never delete without his ask).
  - Fix Explained's "sign-off on every change" line now.
- **Cost:**
  - Cheap route: banners and one small page, about an hour, $0.
  - Expensive route: keeping four explainer pages hand-synced forever.
  - Now vs later: cheap now. Later the drift grows with every decision.
- **Effort:** S/M.
- **Decision needed:** Yes. "Do you want one 'Anima Today' page as your home screen? And for the old explainer pages: banner them as out of date, update them, or retire them?"

### 12. Learning aids: good in sessions; the Academy is far off and has no learning-to-code path for steps 1-7
- **Why it matters:** He's a beginner, and "dummy learning" is his standing ask. The Academy's "Servers and safety" branch teaches step 1 "as it is built", but the Academy itself isn't built until step 8.
- **Evidence:**
  - Academy branches (MD L976-977); built in step 8 (MD L1300).
  - Learning aids per session exist (MD L985; KO L70, L287).
  - The memory lists four ways things click for him: see it, do it, be asked, step-by-step (PMEM/areas/how-tyler-learns.md L36). The kickoff covers only "be asked".
  - The glossary words from each part go into the results doc (KO L250), but nothing turns them into flashcards he can open on his phone.
  - The fair test of how he learns is waiting for his yes (LED OPEN 17).
- **Fix:**
  - Starting at step 1, each session's explain-back (5 lines, glossary words, 3 questions) also goes into one running "Step 1 lessons" page with flip cards, readable on his phone. That's a seed for the Academy at $0.
  - Add "one picture per part" and "one thing he does himself per part" (the "do it" mode) to the explain-back.
- **Cost:**
  - Cheap route: one page updated per session, $0.
  - Expensive route: building the Academy early (no).
- **Effort:** S.
- **Decision needed:** Yes. "Want a running flashcard page of everything learned in each build session, so you can review on your phone?"

### 13. Fun without lies: some current "alive" signals already lie, and one cheap honest motivator is missing
- **Why it matters:** His rule is that animations follow the real rules (PMEM/preferences.md L16). Decoration that lies teaches him the wrong things about his own system.
- **Evidence:**
  - The playground's "Energy books" readout shows balanced even when steering creates energy (audit F01; HUB L403, L522, with steering applied before the ledger counts, R9 L79).
  - It promises "Same seed, same starting cells" while playback speed changes the outcome (HUB L1749 vs L2468, F04).
  - The approved mock opens at 16 hours a day, but his real figure is 10 (MOCK L244 vs MD AN-14 L1584).
  - Good: the blob "flatlines if the server stops checking in" (MD L951). That's the right honesty rule, and it should be kept.
  - Missing: anything fun between now and step 8 (finding 3).
- **Fix:**
  - Put a "can't verify" mark on the Energy books readout until F01 is fixed.
  - Stamp the playback speed and seed on every playground result.
  - Set the mock slider to 10.
  - Build a build quest log now: Campaign "Lay the foundation" from the design's own Presidency (MD L959). Each P-part is a quest that ticks only when the results doc records a real check (CG-06's Built, Tested, Live ladder). Emojis welcome.
- **Cost:**
  - Cheap route: a small page, about $0, and its ticks are honest by construction.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "Want a quest-log page for the build where each part only ticks off when the real check passes?"

### 14. Streaks on the quest board: research said no, and for a hobby they turn into chores
- **Why it matters:** A streak counter makes a hobby feel like an obligation. The research found people make token contributions just to keep counters alive.
- **Evidence:**
  - The quest board has "streak shields so a busy day never breaks a streak" (MD L957).
  - The research says "No streaks, no loss-aversion timers" and gives the GitHub token-contribution data (diffs/all-reports-part1.md AR:3013-3016, AR:3031, per R5a).
  - Scoring research: "No streaks (already decided)" (all-reports part 2 L3827, per R5b).
  - It also conflicts mildly with his "don't push me to wrap up / rest" spirit: no guilt mechanics either way.
- **Fix:** Drop streaks, or make them off by default. Reward totals ("30 quests done") rather than consecutive days.
- **Cost:**
  - Cheap route: one line, $0.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "Keep streaks (with shields), switch them off by default, or drop them for running totals?"

### 15. Interface rules he set (emojis, plain "look only vs changes life" labels, made-up data badged) live only in the playground
- **Why it matters:** The step 8 pages will be built from the design. His rules for how pages feel aren't in it, so the build will drift from what he enjoyed.
- **Evidence:**
  - "Use emojis in the interfaces… polish them so they pop" (PMEM/preferences.md L15). MD has 0 hits for "emoji".
  - Settings say "look only" or "changes life", with a grey one-line explanation (HUB L354, L599, per R9).
  - "Picture first, controls under it" on the phone (HUB L164).
  - None of these are in MD §13.
- **Fix:** Add a short "page feel" rule set to MD §13:
  - emojis;
  - picture first on the phone;
  - every setting labelled look-only or changes-behaviour, with a one-line plain explanation;
  - made-up data always badged;
  - 44 px tap targets;
  - text at least 16 px on the phone, 4.5:1 contrast (R9 measured faint text at 3.3:1 on several pages).
- **Cost:**
  - Cheap route: a design edit, $0 (needs his OK).
  - Expensive route: restyling after step 8.
- **Effort:** S.
- **Decision needed:** Yes. "OK to write these page-feel rules into the design's pages section?"

### 16. Voice will feel slow if Kokoro on the server CPU isn't benchmarked first
- **Why it matters:** Voice is how he works on the move. A 3-second pause before every reply ruins it.
- **Evidence:**
  - Voice is "Kokoro (free, runs on the CPU)" (MD L433).
  - The server has 4 cores and 7.8 GB (KO L34), shared with four stations.
  - The research measured about 3.5 s to the first chunk on an old i7 and asked for a benchmark first (all-reports part 2 L3123, L3201, per R5b). MD has no benchmark gate.
- **Fix:**
  - After step 1, add a 10-minute Kokoro timing test on the reinstalled server to the step 9 card's prerequisites.
  - If it's slow, the fallback is Kokoro on the laptop's GPU when it's on, or the paid voice trial already allowed (MD L433).
- **Cost:**
  - Cheap route: $0, a test.
  - Expensive route: an early paid voice at about US$5-10 a month.
- **Effort:** S.
- **Decision needed:** No.

### 17. Stale memory rule about default models will confuse future sessions
- **Why it matters:** A session that follows the account memory will pick a different builder model from the one the design chose.
- **Evidence:**
  - memory/preferences.md L16: "regularly use Opus 4.8 and Sonnet as the defaults; Fable 5 only when necessary" (Sep 8).
  - MD L1155: Opus 4.8 is "older and pricier than Opus 5.5, so not used". The builder is Opus 5.5 (MD L1309).
- **Fix:** Ask Tyler, then have the main session update the memory line.
- **Cost:**
  - Cheap route: $0.
  - Expensive route: none.
- **Effort:** S.
- **Decision needed:** Yes. "Is your default now Opus 5.5 (with Sonnet 5.5 for routine work), so the old 'Opus 4.8' memory line can be updated?"

## Dropped (couldn't confirm or was wrong)
- **"The Sonim is modest/rugged hardware that may not run the 3D page"** (R4 §4). Dropped. Web-checked specs: Snapdragon 7 Gen 3, Adreno 720, 8 GB memory, 1080×2408, 90 Hz. It's mid-range and capable. The risk is page code, not the phone (finding 5).
- **"Phone level-of-detail is LOST from the design"** (R5b). Partly wrong. MD L915 has a "Phone vs PC" row, "the phone shows fewer cells at once". What's missing is a number and a test (kept as finding 5).
- **"ntfy on Android needs upstream-base-url"**. Resolved in the design (MD L772, L1904). Only the battery setting is missing, and that's folded into finding 6.
- **"Cached answers" as offline support**. MD L801 is about the AI answer cache, not offline pages. It doesn't count as offline support (finding 1 stands).
- **Passkey on the Sonim (GP-06) as a likely failure.** Not kept as a risk. The phone has a fingerprint reader and Android 14, so passkeys are very likely fine. The pre-step-4 check (MD L1600) still stands.
- **Hub page copies leaking the Immune view if shared.** Not my seat (security). Left to the security seat.

Sources (web, for phone specs): [GSMArena: Sonim XP Pro](https://www.gsmarena.com/sonim_xp_pro-13651.php); [Phone Scoop: Sonim XP Pro](https://www.phonescoop.com/phones/phone.php?p=7124).


---

# Seat C6: Chief Architect and devil's advocate

# C6: Chief Architect and devil's advocate

Angle: will this plan actually ship, and will it hold up for years?
Sources checked: MD = docs/design/anima-master-design-v2-frozen-2026-10-03.md (rev 626, 1,906 lines); DL = docs/decisions/decision-log.md; LED = docs/claude/status-ledger.md; KO = docs/handoffs/current-kickoff.md. I opened every line cited below and confirmed it myself.

## Top line (verdict)

The foundations are better than most professional projects. Plain code guards the money. There's a pull-only signed deploy, a fail-closed privacy gate, one re-runnable setup script, and boring storage (SQLite, restic, B2) with almost no vendor lock-in. Keep all of that. But the plan as written is **built wide before it's proven deep**. Eleven steps run in a strict line. The first moment anything feels alive is step 8, which is really four projects in one. The watchdog comes last. "Build a spine first" was formally overruled (MD L1873), and the "one real task end to end" check was dropped (DL L830). On top of that, the single most important storage choice (GP-03, the database as the truth) was bolted on as one line. The design body still describes the opposite in at least eight places. For one beginner builder with 30 days of credit, that is how projects stall: steps 1-7 are invisible plumbing, motivation and credit run out before the showpiece, and the builder trips over contradictory text along the way.

My recommendation doesn't cut the vision. It **re-orders** it. Add a thin "first heartbeat" slice right after the brain core, with a real capture becoming a real memory that lights up a real dot in a basic 3D brain. Split step 8. Pull the cheap watchdog checks forward. Settle GP-03 properly before step 3. Push the game layers (Presidency, Academy, ranks above simple trust, live debate, Citadel, Lab room, guests) behind the first heartbeat, but keep their data hooks from day one so nothing needs a rebuild. The 3D living brain stays 100%. It just gets born earlier and grows up instead of arriving fully formed at step 8.

## Findings (ranked by impact)

### 1. Nothing proves the core loop works until step 8, and "spine first" was overruled
- **Why it matters:** Steps 1-7 are all plumbing Tyler can't see or feel. If something in the chain doesn't fit (event shape, memory shape, search, the page feed), it only shows up at step 8, after weeks of work, and every earlier step has to be reopened. This is the biggest single risk to shipping.
- **Evidence:** MD L1873: "Build a spine first … Overridden: design the whole system, then build most of it at once." DL L830 (CG-09): "one real task end to end … can return later as a test inside the existing steps". It hasn't returned. MD L1293-1303 is a strict list of 11 steps, with the pages at step 8 (L1300).
- **Fix:** Add a **"first heartbeat" milestone** right after step 3. It is not a new step, just a done-test that steps 2-3 must pass together. Tyler types one line on his phone or in chat. It becomes an event (step 2 writer). The librarian files it as a memory (step 3), and search finds it. A bare-bones 3D brain page, playing back from the server, shows a new dot appear with its real title. Total extra work is small, because every piece is already in steps 2-3 plus a thin page. (The full slice is under "Smallest it's-alive version" below.)
- **Cost:** Cheap route: about 1-2 extra builder sessions (estimate) inside steps 2-3. Expensive route: discovering a shape mismatch at step 8 and reworking steps 2-7. Paying now costs hours. Paying later costs weeks.
- **Effort:** M
- **Decision needed from Tyler?** Yes: "Do we add a 'first heartbeat' test after step 3, where one real capture shows up as a real dot in a basic 3D brain, before steps 4-7 continue?"

### 2. GP-03 (the database as the truth) is a one-line change sitting on top of a files-as-truth design
- **Why it matters:** This is the most important structural choice in the whole system: where the brain's real data lives. Right now the design says both things. Several safety features (time travel, the true purge, the restore test, the watchdog's main check, the Obsidian copy) only work if files in git are the truth. A builder who reads section 5 builds the old design. One who reads §17 builds the new one.
- **Evidence:** MD L1597, GP-03: "The database (SQLite) becomes the single source of truth … contract 1's commit order becomes one database transaction. Step 3's recipe card writes out the details, including whether the text copies still go to the brain repo on GitHub." Against it: MD L190 "One text file each"; L201 "Text files are the truth"; L203 "Everything in the index can be rebuilt. Memories come from their files"; L204 "SQLite swaps for Postgres and the files don't change"; L286 "Time travel: view or roll back the whole brain to any date" (built on file history); L809, the watchdog check "the index matches what the files and events say"; L1105, the purge "rewrite git history in the brain repo … rebuild the index"; L1107, the restore test "restore the brain from GitHub … rebuild the index from files and events"; L1243-1249, contract 1's file-first commit order. Nothing in MD says how the database itself is backed up. There are zero hits for VACUUM INTO or the backup API.
- **Fix (architect's call):** Keep GP-03's intent, but make the truth precise. **The append-only event log, stored inside SQLite, is the truth. The memory rows are built from it in the same transaction. Text files and the GitHub copy are exports.** That keeps everything GP-03 wanted (one transaction, no half-written changes, no file and index drift). It also keeps everything the old design relied on: replay to rebuild, time travel by event number, purge by marker plus re-export, and the restore test comparing at a recorded event number. Write the six consequences into the step 3 card *before* step 2's event writer is built, because step 2 decides where events live. Add four SQLite rules: one writer queue; never call a model or website inside an open write; back up only through the online backup API or VACUUM INTO, never by copying the live file; WAL mode with a busy timeout. Decide now that the text export still goes nightly to the private brain repo, so there is always an independent off-server copy.
- **Cost:** Cheap route now: one page in the step 2/3 cards, about one chat session. Expensive route later: migrating stored data after step 3 has written months of memories, or finding out at the first restore that the backups are inconsistent.
- **Effort:** S (writing) / M (building)
- **Decision needed from Tyler?** Yes: "Is it OK that 'the truth' means the event history inside the database, with memory files and GitHub copies made from it every night? That keeps time travel and the restore test working."

### 3. Step 8 is four projects in a trench coat
- **Why it matters:** One step holds the file scanner, the laptop worker, two watchers with a week-long soak, the food log, the filing team, layered snapshots, the chat translators, the dashboard, the Presidency, the Academy, the progression engine, the Model League table, the living brain and the project page. It can't have one meaningful done-test, and it's the step most likely to sprawl on Tyler's subscription after the credit is gone.
- **Evidence:** MD L1300 (the full step 8 text), plus the "Added Oct 3" clause that moved watchers, filing team, food log, snapshots and translators into step 8. MD L1305: "The honest dashboard and the living brain are in the first build".
- **Fix:** Split it into **8a, data in** (file scanner, laptop PRIVATE reader, filing team, tier-one watcher with its one-week soak). **8b, see it** (dashboard core and the living brain on real data, plus the project page). **8c, play** (Presidency, Academy, progression, Model League table). The Citadel stays its own later build (as already decided). Each sub-step gets its own recipe card and done-test. Move the *basic* living brain playback into the first heartbeat (finding 1), so 8b upgrades it instead of creating it.
- **Cost:** No extra money. It actually makes cost easier to forecast. Doing it later means a stalled mega-step nobody can call done.
- **Effort:** S (a planning edit)
- **Decision needed from Tyler?** Yes: "Split step 8 into 8a data-in, 8b see-it, 8c play?"

### 4. Too many moving parts for one beginner builder and one maintainer
- **Why it matters:** Every role, game layer and provider is something to build, test, keep paying for and debug when it breaks at 2 am. Count what v1 commits to. There are 4 server stations. There are roles: operator, generals, builder soldiers, testers, researchers, Sergeant, reviewer, judge, safety officer, librarian, and Watcher/Filer/Checker. There are five ranks with powers attached, live debate, the Presidency, the Academy, the Model League, the Citadel and the Lab. Astra's independent review already said so, and it was never revisited.
- **Evidence:** MD L416-438 (lineup table: 15+ seats across 4 providers plus laptop). L483-488 (rank table D-S with powers). L571-575 (powers by rank). L650-661 (live debate, 3 seats and 4 rounds). L953 (Presidency). L974 (Academy). L1029 (four stations). Astra review, docs/archive/research/2026-10-01-astra-review.md L165: "The operational scope is over-built for one maintainer — §§8, 13, 16 — Medium."
- **Fix:** Keep the full design as the destination. Build a **v1 that needs only**: one general plus builder and tester workers, the reviewer (another company), the librarian, and plain-code safety rules. Store rank, XP and the other game data in the schema from day one, but switch on only two behaviours at first: "new, fully checked" and "trusted, spot-checked". That fits GP-05 (checking by risk, MD L1599 area), which already weakens rank-as-power. **Defer behind the first heartbeat and real missions:** live debate (it's off by default anyway, and the design itself says "a simple vote matches debate in most cases", L661), the judge as a separate seat (Tyler rules until disputes actually happen), the Sergeant, the Presidency, the Academy, the Lab room, the measurement page and guests. None of this deletes an idea. It just stops paying for it before it's needed.
- **Cost:** Cheap: fewer seats means fewer tryouts, fewer qualification tests and smaller bills (the learning pot is already oversubscribed, see finding 13). Expensive: building and maintaining all seats before any mission runs.
- **Effort:** S to decide, and it saves L of building
- **Decision needed from Tyler?** Yes: "OK to build the game layers (Presidency, Academy, debates, the five-rank powers) after the first real missions, with their data saved from day one so nothing needs a rebuild?"

### 5. The watchdog is built last, so the "always true" checks don't exist during steps 2-10
- **Why it matters:** The checks that catch silent breakage (index matches the truth, test event accepted, no secrets in the brain, a fresh backup exists) are cheap plain code. Waiting until step 11 means months of building with no automatic proof the brain is consistent, which is exactly when bugs get introduced.
- **Evidence:** MD L1303: "The watchdog, last". L809 lists the "always true" checks. L815, "Day-one minimum until the watchdog exists", covers only crash restart, backups, budget gate, pause, breaker, "core health" and Healthchecks.
- **Fix:** Move the always-true checks into the step each one protects. The event-probe and backup-age checks go in step 2. The truth-vs-index check (re-defined per finding 2) and the secrets scan of the brain go in step 3. Leave only the recovery ladder and auto-rollback for step 11.
- **Cost:** Cheap now, a few dozen lines each. Expensive later: finding a months-old silent drift.
- **Effort:** S
- **Decision needed from Tyler?** No (it's a build-order improvement inside existing decisions). Tell him in one line.

### 6. The credit will probably be stranded, not overspent. Spend it on code-heavy, Tyler-light work.
- **Why it matters:** There are 30 days left. Step 1 hasn't started. Step 1 alone needs about 13 hours of Tyler's hands-on time. The credit calendar still assumes steps 1-7 get built on it, which isn't realistic. Once the credit is gone, every builder session competes with Tyler's own Claude use on his weekly limits.
- **Evidence:** LED L16: "the $250 credit expires Nov 5 (30 days from today); step 1 is estimated at US$30 to 85 of it and hasn't started." KO L253: "Tyler's time: about 13 hours." KO L254: estimate "not measured on Opus 5.5, with up to 30 times the spread". MD L1317: "Steps 1–7 are built in order. Once step 3 sets the shape of the event data, the page code … starts alongside on DEMO data". KO L77 and DL L644: still unknown whether the Code tab even draws on the credit.
- **Fix:** Start step 1 this week, which also answers the credit question. Don't wait for step 3 to fix the event shape. Write a **minimal event and memory schema now** in the step 2 card (finding 2 needs it anyway). Then run a second, **server-free** credit lane alongside step 1: the 3D living-brain playback renderer on DEMO data, built fresh (finding 8), plus the step 2 safety-core code. Both are pure code that needs little of Tyler's time and no server keys, which is exactly what credit is best at. Do the GP wording pass and the step 2/3 cards in chat on the Max plan, not on the credit.
- **Cost:** Cheap: same credit, used instead of expiring. Expensive: letting most of $250 lapse, then paying for the same work in weekly-limit time.
- **Effort:** M
- **Decision needed from Tyler?** Yes: "While step 1 runs, can a second session start building the 3D brain player on practice data, using the credit before it expires?"

### 7. The design is a 1,906-line document that records every change three times and still contradicts itself
- **Why it matters:** The builder re-reads it every session, which costs credit. Each new decision gets appended to §17 instead of folded into the body, so the body goes stale and the builder can act on old text. It has already happened: step 1's text still says "nothing on it is deleted" and still lists the mailbox repo. This is a shipping problem, not a tidiness problem.
- **Evidence:** MD is 1,906 lines (wc), up from 1,293 when locked (R10, from diffs). §17 holds FL, CF, SF, BD, AN, GP and CG lines (MD L1440-1612). MD L1293 still describes the pre-GP-01 server and "the separate mailbox repo". MD L995 still has the PIN against GP-06 (L1600), with 88 "PIN" hits in MD. LED L13: the wording pass is "optional before step 1 … needs Tyler's go" (OPEN 24).
- **Fix:** (a) Do the GP wording pass before writing the step 2 card. Make it mandatory, not optional. (b) From now on, **a decision edits the body in place** and leaves one line in the decision log. §17 stops growing. (c) Give each step card a short **design digest** (just the paragraphs that step needs, copied in), so the builder never reads the whole 300 KB file.
- **Cost:** Cheap now: one or two chat sessions on the plan. Later: every builder session pays the re-read tax, and every stale line is a possible wrong build.
- **Effort:** M
- **Decision needed from Tyler?** Yes: "Make the wording pass required before step 2, and from now on fold changes into the design body instead of adding them at the end?"

### 8. The 3D brain's path: defend the architecture, but don't port the prototypes
- **Why it matters:** The 3D living brain is the part Tyler cares about most ("we are 100% keeping the main idea … like the 3d model", DL L808). The design's architecture for it is right: growth is worked out once on the server and the phone only plays it back. But the prototypes are pinned to three.js r128, which predates the modern WebGPU path. The playground engine has known bugs (F01 energy not conserved, F04 results change with playback speed) and a 30,000-cell cap. The real brain is specced at about 140,000 cells, and it has to run on a rugged Android phone nobody has tested.
- **Evidence:** MD L917: "The growth is worked out once on the server and saved, and the page only plays it back, so it runs smoothly on a phone." The prototypes load three.js r128 (grep of artifacts/anima-hub-playground.html and living-body-mock.html: `three.js/r128`). There are zero hits for WebGL/WebGPU in MD. Phone: KO L39 "Sonim XP Pro (Android)". LED OPEN 35 tracks audit items F01-F27 (R9 confirmed several in the code; I verified the r128 pin myself).
- **Fix:** Treat the mock and playground as the **visual spec only**. Build the real renderer fresh on current three.js, with a thin "scene adapter" between event data and drawing (so the renderer can change without touching the brain), WebGL2 as the baseline with WebGPU as an upgrade, and level-of-detail (region blobs far away, cells up close). Run a 30-minute check on Tyler's actual phone in the next 7 days: open the existing mock and note smoothness and heat. Escape every real name (no innerHTML) from day one.
- **Cost:** Cheap now: the phone check is free, and the adapter is a small file. Expensive later: discovering at step 8 that the showpiece doesn't run on his phone, or porting r128 code into a modern renderer.
- **Effort:** S (check) / M (renderer)
- **Decision needed from Tyler?** No for the approach. Yes for one small thing: "Can you open the Living Body mock on your Sonim this week and tell me if it's smooth or stutters?"

### 9. Provider and account sprawl is an operations job before it's a feature
- **Why it matters:** Each account needs sign-up, two-step login, a cap, a low-balance alert, top-ups, a renewal date and a line on the break-glass sheet. One beginner managing 15 of them means one will lapse or leak.
- **Evidence:** The lineup and services across MD: Anthropic API, OpenAI API, DeepInfra, Groq (L416-438), laptop model, ChatGPT Plus (L1310), Claude plan, B2, Healthchecks, ntfy, Tailscale (L1293), a Cloudflare tunnel (step 7), a hosted sandbox (step 5, L1086), a search service (L1103), GitHub Pro. Friend access adds Cloudflare Access (DL L839).
- **Fix:** Bring each provider in **only at the step that first calls it**, and add a "provider count" line to the dial board. Start the AI side with two paid providers (Anthropic, OpenAI) plus free Groq. DeepInfra and the third-maker judge wait until a dispute actually needs one. Name the sandbox and search service at step 5, not before.
- **Cost:** Cheap: fewer accounts, fewer prepaid balances sitting idle. Expensive: forgotten balances, lapsed renewals, more secrets to rotate.
- **Effort:** S
- **Decision needed from Tyler?** No (it matches "four places, not twenty", MD L416). Mention it.

### 10. Defend the single server, but name its three real weak spots
- **Why it matters:** One Contabo box (4 cores, 7.8 GB, no swap, KO L34) is the right call for v1. It's cheap and simple, and the re-runnable setup script plus off-server backups make it replaceable. Don't let anyone talk Tyler into Kubernetes or multiple servers. But three things can sink it.
- **Evidence:** KO L34 (specs). MD L1029 (four stations on one box). MD L433 (Kokoro voice on the CPU, with no speed check anywhere). LED and KO P0: Contabo billing is due Oct 26 with no auto-pay (KO P0 item 5).
- **Fix:** (1) Set Contabo auto-pay, or a reminder on the 23rd, now. Losing the box mid-build is the one failure the backups can't make painless. (2) Keep heavy jobs off the box: brain growth precompute and measurement run nightly at low priority, and Lab and evolution runs go on the PC (already the design's lean, make it a rule). (3) Benchmark Kokoro on this CPU before step 9 commits to it. If a second box is ever needed, it's for watching, not for capacity (a tiny outside "second pair of eyes").
- **Cost:** Cheap: $0 apart from the existing $10.50 a month. Expensive: a suspension or overloaded CPU during a build week.
- **Effort:** S
- **Decision needed from Tyler?** Yes: "Turn on Contabo auto-pay (or a calendar reminder for Oct 23)?"

### 11. Lock-in is low. Keep it that way with three cheap guards.
- **Why it matters:** The core stack (SQLite, plain text exports, systemd, restic, B2, GitHub) can be moved in an afternoon, which is genuinely strong. The real lock-ins are elsewhere. Plan-based scheduled tasks and the mailbox repo depend on Claude's consumer features. Code review depends on ChatGPT Plus plus hand-carrying. The Tailscale free plan is "non-commercial".
- **Evidence:** MD L204 ("SQLite swaps for Postgres"). MD L1176 (scheduled tasks on Tyler's plan through the mailbox repo). MD L1310 ("reading the code repos through ChatGPT's GitHub connection … or passed along by Tyler"). The Tailscale non-commercial note is in research (R5a, AR:2169). I didn't re-verify the vendor terms, so treat that one as a lead.
- **Fix:** (1) Standard SQL types only, no SQLite-only tricks in the schema, so the Postgres move stays real. (2) Every job that runs on Tyler's plan also has an API-key fallback written on its job card (the design already says interchangeable models; extend that to the *route*). (3) If Astra review needs Tyler to copy code by hand, switch the default reviewer to the API route (Sol) for pull requests. Tyler's time is the scarcest resource in this project.
- **Cost:** Cheap now. Expensive later: a consumer feature changes and the nightly jobs quietly stop.
- **Effort:** S
- **Decision needed from Tyler?** Yes, one: "If reviewing a pull request means you copy code into ChatGPT by hand, can the reviewer switch to the paid API (a few cents a review) instead?"

### 12. Five overlapping intake pipes turn Tyler's activity into records
- **Why it matters:** Each pipe is code, a schedule, a cost line and a failure mode. Overlap means duplicate memories and confusing provenance.
- **Evidence:** The filing team (MD L436/L941), the librarian nightly plus daytime runs (L220, L1354), the Brain Inbox sweep (step 6), the chat harvest (L301, which itself still needs "First test: confirm a scheduled task can read past chats"), and the chat-export translators (step 8, L1300). Tyler's own merge idea is parked: "The librarian as stacked sieves … maps onto the filing team" (MD L1436).
- **Fix:** Make **one intake queue** (events labelled by source) feeding **one filing pipeline** shaped as Tyler's stacked sieves: plain code at the top, a cheap model in the middle, the librarian at the bottom. Every capture route only drops items into the queue. Adopt the stacked sieves as the design, not a parked idea.
- **Cost:** Cheap: less code and fewer model calls. Expensive: maintaining five pipelines and de-duplicating later.
- **Effort:** M
- **Decision needed from Tyler?** Yes: "Adopt your stacked-sieves idea as the one filing line that every capture route feeds?"

### 13. The money guards are good, but the first-month numbers guarantee an Amber on day one of missions
- **Why it matters:** A guard that trips constantly trains Tyler to ignore it. The expected mission cost alone is about double the month-1 ceiling, and the learning pot is already oversubscribed.
- **Evidence:** MD L1206 "Hard ceiling | About US$40". L1209 "Learning pot | US$5 a month … Instruction Gym, brain A/B check and tryouts". L463: tryouts alone are "around US$5 a month". artifacts/overnight-research-summary.md L216-228: expected about US$121 a month with missions about US$88, and "Real agent loops can cost 3–10× that". These are estimates, not measurements.
- **Fix:** Keep the ceiling as a hard guard, but label month 1 a **measurement month**. Missions run at a small fixed daily count until 20 real missions are measured, then the ceiling is re-set from real numbers. Raise the learning pot to cover tryouts, or defer the Instruction Gym and A/B check until after the first 20 missions (fits finding 4).
- **Cost:** Cheap: dial edits. Expensive: alarm fatigue, or the guard being loosened in a hurry.
- **Effort:** S
- **Decision needed from Tyler?** Yes: "Treat month 1 as a measuring month (a few missions a day, then re-set the budget from real costs)?"

### 14. Approval friction keeps growing, and the cure (standing approvals) is parked
- **Why it matters:** A beginner flooded with taps starts approving without reading. Then the safety design is only as good as a tired thumb.
- **Evidence:** DL L592: friction is "kept for now; watch it in real use", with no measure defined. GP-04 adds a single-use tap per outside action (MD L1598 area). SF-08 adds the PIN or passkey on widening taps. Standing approvals sit in "Later" (MD L1341).
- **Fix:** Build standing approvals (scope, budget, rate, end date) into step 4's approval record, since the record "has room" already. Have dashboard v0 count taps per week, with an Amber if the count goes over a dial.
- **Cost:** Cheap in step 4. Expensive to retrofit once habits form.
- **Effort:** S
- **Decision needed from Tyler?** Yes: "Move standing approvals into step 4 and count your taps per week?"

### 15. Friend access opens a public door in a design built on "no public doors". Defer the door, keep the field.
- **Why it matters:** The whole security model assumes Tailscale-only pages. A guest front door before the core exists adds attack surface, a new spend line and untrusted input, and none of it is in the design.
- **Evidence:** DL L839-841 (Cloudflare Access front door, owner and guest roles, guest spend caps). MD L995 "Being on his Tailscale network is the login". L1003 "Nothing is open to the public internet". L732 "There are no other doors."
- **Fix:** Keep DL L840's cheap part now: every request carries owner or guest, checked in plain code (that's future-proofing and costs almost nothing). **Don't open the Cloudflare front door until after 8b**, and only then add it to the door table and access table, with a guest-cap dial. Write this into the design so it isn't lost.
- **Cost:** Cheap now: one field. Expensive: a public login bolted onto a private design.
- **Effort:** S
- **Decision needed from Tyler?** Yes: "Keep the owner/guest tag from day one, but let friends in only once the dashboard and brain pages exist?"

### 16. Decisions with no build step will silently never get built
- **Why it matters:** If a decision isn't on a step's recipe card, the builder never sees it.
- **Evidence:** GP-07 away mode (MD L1601) and GP-08 licence checks (L1602) appear in no step in §16. The hidden-test bench is needed by steps 3-4 (L1295-1296), but nothing says where it lives or who builds the lock. The 138 parked red-team bends are tied to steps only by a held log line and the ledger (DL L586, LED OPEN 10). The recipe-card definition in MD §16 doesn't say "read your step's scenarios".
- **Fix:** Add one table to §16: **decision → step that builds it**. Seed it with GP-07 (step 2: the pause and dial board), GP-08 (step 1, licence check on installed tools, then the model list in step 2), the hidden-test bench (step 3), CG-11's mission field (step 4), and "read and re-map your step's red-team scenarios" as a line in the recipe-card definition.
- **Cost:** Cheap: about an hour. Expensive: features discovered missing after launch.
- **Effort:** S
- **Decision needed from Tyler?** No (a bookkeeping fix). Fold it into the wording pass.

### 17. One PC holds the keys to the kingdom, and the cheap fix is parked under the $0 rule
- **Why it matters:** For years-long durability, the scariest single failure is malware on the gaming PC signing a release. The red team rated that scenario BROKE. The fix costs less than a game.
- **Evidence:** MD L1135: the PC "holds GitHub Desktop, the PRIVATE-file reader, the kill script … and the PC backups". MD L1286 area (contract 4, release signing). The hardware key at US$30-50 is parked (LED parked list). Red-team E20 (R7, from the data file) shows the break only partly closed.
- **Fix:** Buy a hardware security key and a USB drive (the drive unlocks GP-02's weekly offline copy, the PC image, and a second copy of the old server data before the wipe). Treat them as part of step 1, not as optional extras.
- **Cost:** About US$50-80 once (estimate). Later: a compromised signing key means trusting nothing that was deployed.
- **Effort:** S
- **Decision needed from Tyler?** Yes: "Lift the $0 rule for two items, a hardware key and a USB drive (about $50-80 total)?"

### 18. Step 1's wipe has two gaps that could sink the start
- **Why it matters:** A shipping plan that loses the old data, or leaves a fresh server open on password SSH, starts in a hole.
- **Evidence:** DL L796 (GP-01 wipe, with preconditions). KO L34 lists SSH key-only login, fail2ban and ufw as already done, but the reinstall erases them. R3 found no re-hardening step between the reinstall and P9. I confirmed MD has no sshd or password-login hardening text. The old data's only copy is the PC bundle (DL L699, per R3), and LED L9 says the 7 keys are "Claimed, not checked."
- **Fix:** Add a "lockdown block" straight after the reinstall (key-only SSH, no root password login, ufw, fail2ban) as one reviewed copy-paste block. Make a second copy of the old-data bundle (USB or B2) before pressing reinstall.
- **Cost:** Cheap: 15 minutes. Expensive: an exposed box, or the only copy of the old data lost.
- **Effort:** S
- **Decision needed from Tyler?** No (it's a safety fix inside the existing plan). Other seats will likely cover it in more depth.

## What is genuinely strong (don't let anyone undo it)

- **Plain code for money and safety** (the spending gate books worst-case first, MD L1189; the fail-closed privacy gate, L1074). Never hand these to a model.
- **Pull-only, signed deploys with automatic stay-on-old-version** (MD L1120). This is the single best durability choice in the plan.
- **One re-runnable setup script that doubles as disaster recovery, with a yearly rebuild drill** (MD L1293). It makes the single server safe.
- **Restore tests run from the PC "with the server treated as gone"** (MD L1107). Most pros never do this.
- **Server computes growth, phone only plays it back** (MD L917). This is what makes the 3D brain possible on a phone at all.
- **Event versions plus converters** (MD L213), so years of history keep replaying after code changes. Essential for "holds up for years".
- **Reviewer from a different company than the builder, and models as settings, not hard-wiring** (MD L1310-1312). Cheap independence and low model lock-in.
- **Safety core (step 2) before any paid AI call.** The order of steps 1-2 is right. My changes start after step 3.
- **Idle hub costs $0 in AI** (FL-58) and **the Citadel deferred to its own build** (MD L1305). Already the right instincts.
- **GP-03's instinct** (one transaction, no file and index drift) is correct. It only needs finishing (finding 2), not reversing.

## Smallest end-to-end "it's alive" version (the first heartbeat)

Built from pieces already in steps 1-3, plus one thin page.
1. **Capture:** Tyler sends one line (the phone button or a chat command). Plain code turns it into an event with a source label.
2. **Truth:** the event is written into the SQLite event log (numbered, chained). In the same transaction, a memory row is created, labelled INTERNAL by default, PRIVATE refused at the gate.
3. **File:** the cheapest filing pass (plain-code sieve, a model only if unclear) gives it a project and kind. For the first heartbeat, plain code alone is fine.
4. **Recall:** a search (SQLite FTS5) finds it by a word in it.
5. **See it:** the server re-runs growth for that one new cell. A bare 3D page on current three.js, reached over Tailscale, plays back the snapshot. A new dot appears and pulses once, with its real title on tap and a "measured" badge.
6. **Prove it:** a nightly export writes the text copy to the brain repo. The restore test rebuilds from the event log and gets the same dot count.

Done-test: Tyler adds three real thoughts from his phone, finds each by search, sees three new dots in the brain, and a restore on the PC shows the same three. Everything after this point (agents, ranks, missions, the Academy) grows *into* a brain that already lives.

## What I'd do in the next 7 days

1. **Day 1:** Tyler merges PR #3 and sets Contabo auto-pay or an Oct 23 reminder. Order a USB drive (and, if he agrees, a hardware key).
2. **Day 1-2:** Finish the P0 items (key revocation actually checked, two-step logins, test restore, second copy of the old-data bundle), then start step 1's first session. The first session answers the "does the Code tab use the credit?" question.
3. **Day 2 (chat, plan time):** Do the GP wording pass and adopt "decisions edit the body in place". Add the decision→step table (finding 16).
4. **Day 2-3 (chat):** Write the minimal event and memory schema and the GP-03 rules (finding 2) into a draft step 2/3 card, so page code can start on a fixed shape.
5. **Day 3:** Tyler opens the Living Body mock on his Sonim for 5 minutes and reports smoothness and heat (finding 8).
6. **Day 3-7 (credit, second lane):** While step 1 waits on Tyler's hands, a server-free session builds the fresh 3D brain player on DEMO data with a scene adapter, LOD and escaped names, against the draft schema.
7. **Day 7:** Measure. What did step 1 cost per part, how many Tyler-hours, and is the first heartbeat still on track for right after step 3? Re-plan from real numbers.

## Dropped (couldn't confirm, or not my seat)

- R9's benchmark figure (192 ms per tick at 20,000 cells): machine-dependent, not re-run by me.
- Tailscale "non-commercial" and other vendor terms: research-sourced, not re-checked live (kept only as a lead in finding 11).
- The Self-MoA "mixing models lowers quality by 6.6%" claim against live debate: an unverified research number. I argued deferral from the design's own text (MD L661) instead.
- Kokoro speed on the server CPU: unknown either way, so it's listed as a check, not a finding.
- Memory's "Opus 4.8 and Sonnet as defaults" vs Opus 5.5: real, but a records question for another seat.
- Old-server-data size claims (11 GB backups vs the 792 MB bundle): from R3, not opened by me. Finding 18 rests only on the single-copy point.
