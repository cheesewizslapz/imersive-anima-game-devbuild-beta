<!-- Research record. Saved Oct 6, 2026 (evening, Saskatchewan time) by Claude from the full-review chat. A proposal list for Tyler's decisions, not decisions. Nothing here changes the design, kickoff or any account until Tyler says yes to that exact item. Leak-scanned: no addresses, key names or account IDs. -->

# Anima full review: checked and ranked report (Oct 6, 2026)

**What this is.** The merged, checked result of Tyler's full review of Anima. The council's six seats were rerun this afternoon with the revamped Builder Kit (Tyler, 3:26 pm: "redo the whole audit … use the new stuff"; he chose to reuse the readers' raw notes and rerun every seat fresh). The earlier council reports in research/2026-10-06-full-review.md are superseded by this one and were not used.

**How it was built.** Tag: Claude (the review), Tyler (the ask and every decision).
1. **Catch-up and live checks (lead, ~3:20 pm):** GitHub's API and a read-only clone, the scheduled-task list, Anthropic's help page for the credit, and the design, decision log and kickoff checked line by line.
2. **Six seats, each loading its Builder Kit skills first:**
   - C1 Auditor: rick-mode, catchup, change-checklist, debug-and-verify.
   - C2 Money: rick-mode, plan-and-decide, research-toolkit, experiment-judge.
   - C3 Guardian: rick-mode, security-review, safe-actions.
   - C4 Inventor (features and tools, the seat that was missing): rick-mode, research-toolkit, project-scout, plan-and-decide.
   - C5 Tyler's daily use: rick-mode, health-scan, design-critique, accessibility-review.
   - C6 Chief architect: rick-mode, plan-and-decide, health-scan, experiment-judge.
3. **Merge:** duplicates folded together, ranked by impact, anything already settled cut, and the key claims re-checked by the lead against the file or GitHub.
4. **Independent knock-down check:** see the last section.

Short forms: D = Master Design v2 rev 626 (frozen copy, line numbers); DL = decision log; KO = current kickoff; LED = status ledger (live Project copy). Seat tags in brackets show who raised each item.

## Checked live today (the facts everything below rests on)
- **GitHub:** main is at 106e323 (pull request #2 merged Oct 6, 8:49 am). Pull request #3 (branch docs-oct4-6-sync, head aedd332) is **open and mergeable, not merged**. main has **no branch protection** (API: "Branch not protected"; no rulesets).
- **The credit (Anthropic help page):** claim by Oct 7, 11:59 PM PT; it **expires Nov 4, 11:59 PM PT** (about 1:59 am Nov 5, Saskatchewan time). It covers cloud sessions only, not Projects, scheduled tasks, Chat or Cowork. While credit is left, cloud sessions don't count toward the plan's limits. Every Anima doc says "Nov 5". Tyler confirmed the credit is claimed and in use.
- **Scheduled tasks:** the normal list shows three, all **disabled, none deleted**, all from the retired project. Two of them hold the old server's address and SSH key path in their prompts, run in auto-approve mode and have a folder grant on the Claude outputs folder. Including finished one-off tasks there are **59** (56 have already fired and can't fire again); 13 of the 59 still carry the old server's address or key path in their text. None is enabled.
- **Builder Kit today:** 14 skills. There is no "server-safety" skill; KO L62 and the ledger's standing rule still name it.
- **Design lines:** D L201/203/204 still say "text files are the truth"; GP-03 (D L1597) makes SQLite the truth; 0 hits for a safe database backup method. Friend access (DL L839–841) has 0 hits in D and KO, while D L732, L995 and L1003 say there are no other doors and nothing is public. GP-07 and GP-08 appear only as §17 lines. KO has no SSH re-hardening after the reinstall. "PIN" is on 14 lines of D.

## Bottom line
- **The safety design is strong; keep it.** Signed pull-only deploys, the off-server kill switch, the PC restore drill, the rule of two, fail-closed privacy and the step 2 safety core are professional-grade. No seat asked to loosen any of it.
- **The danger is drift and leftovers, not the design.** The Oct 3–6 decisions landed as dated lines, but the text the step 1 builder actually reads (KO, D §14 and §16, REVIEW.md) still describes the old plan, and names a skill that no longer exists.
- **Four things should happen before the server is wiped:** the leftover auto-approved tasks deleted; a lock-the-door step right after the reinstall; a second copy of the old data (and the stray key file checked); two-step sign-in on every account that can destroy the server.
- **One design gap needs a decision before the step 2 recipe card:** what GP-03 ("the database is the truth") precisely means, including how the database is backed up.
- **The money worry has flipped.** The limit is Tyler's hours, not the credit. Realistic target on the credit: step 1 done, step 2 built, step 3 started. "Steps 1–7 on the credit" won't happen.
- **Everyday use is the thin part.** No phone, offline, battery or readability rules; nothing alive to look at for weeks.

---

## Tier A: before or at the start of step 1 (cheap, mostly Tyler's clicks)

### A1. Delete the three leftover scheduled tasks [C3, C1, C6]
- **Why:** two of the three listed tasks hold the server's address, the old key path and SSH-as-admin instructions, in auto-approve mode with a folder grant. One accidental re-enable sends an unattended session at the box that becomes the hub. The 56 finished one-off tasks can't fire again, but 11 of them still keep the address of that same box sitting in the account.
- **Evidence:** live scheduled-task list, with and without finished tasks (checked today, values not copied anywhere).
- **Fix:** Tyler deletes the three listed tasks (can't be undone; no future use) and, his call, the finished one-offs that carry server details. While at it, a read-only leak check of the retired project's ~70 published pages before the reinstall (knock-down check), since the same box becomes the hub.
- **Cheap vs expensive:** delete (2 min) vs editing out the details (leaves dead tasks to misfire).
- **Cost now vs later:** $0 now; later, a possible auto-approved login to the new hub.
- **Decision:** **D1** below.

### A2. Lock the door right after the reinstall, with a new login key [C1, C3, C6]
- **Why:** the reinstall (KO L143) sets a new root password on stock Ubuntu with public SSH open. KO L34/L36 list "password logins off, fail2ban, ufw" as done, but those describe the old install, which the wipe erases. Nothing restores them before P9 closes public SSH, days or weeks later.
- **Evidence:** KO L34, L36, L143, P4 (L172); 0 hits for SSH hardening in D.
- **Fix:** P0 item 9: one reviewed one-off block for key-only login, no password SSH, ufw allowing SSH, fail2ban; then a refused password login from the PC proves it. Use a **new** login key for the reinstall. Move KO L34/L36 under "before the wipe". The setup script re-applies the same settings later.
- **Cheap vs expensive:** a 3-line block and a new key (15 min) vs pulling Tailscale (P9) to the front.
- **Cost now vs later:** $0; later, a brute-forced fresh box and a second wipe.
- **Note (knock-down check):** AGENTS.md step 8 today allows only P0's read-only checks and P3's bootstrap block, so this needs one new reviewed P0 exception. That is a change to a safety rule's wording, so it's Tyler's yes.
- **Decision:** **D2** (the lock-down block's exception and a new login key).

### A3. Fix what the builder reads: the step 1 slice of the wording pass [C1, C2, C6]
- **Why:** KO's read-first list and paste message (L57, L93) point only at the AN block; the GP lines that change step 1 are summarised only in KO's top block (L14–18). D §14/§16 still say: the old server keeps its data (L1293), a mailbox repo in step 1 (L1293), scheduled tasks tested in step 1 (L1176), a 30-day lifecycle (L1111), the PIN (L1286), "Steps 1–7 in order" (L1317). KO L62 tells the builder to load "server-safety", which doesn't exist; the ledger's standing rule says the same. REVIEW.md Q18/Q21 bake in the pre-GP-03 commit order. The ledger calls the wording pass "optional before step 1": for these lines it isn't.
- **Fix:** about 10 lines: those D lines, KO's pointers (add "GP-01 to GP-12 and CG-11"), KO's rev numbers (624/625 → 626) and AGENTS version (v0.4 → v0.5), "server-safety" → "safe-actions" (plus "rick-mode first, finish-check before handover") in KO and the ledger, and a REVIEW.md note that Q18/Q21 are revised at step 3. The rest of OPEN 24 waits for each step's card, as already allowed.
- **Cheap vs expensive:** the 10-line slice (~1 h, chat, $0) vs the full GP pass across seven sections (half a day).
- **Cost now vs later:** ~1 h now; later, a builder acting on "mailbox repo in P1" or a missing skill.
- **Decision:** **D3** (it edits the design and kickoff).

### A4. A second copy of the old data, the stray key file, and encryption before the wipe [C1, C3]
- **Why:** after the wipe the only copy of the old data is the 792 MB bundle on an unencrypted laptop with no backup (B2 doesn't exist until P8; Device encryption waits until P13). Nothing confirms Contabo's Auto Backup survives a reinstall. An Oct 2 follow-up ("check the stray key file by its public address only, don't delete it until confirmed empty") reached no live doc; the wipe destroys it.
- **Evidence:** KO P0 items 1, 7, 8; KO L39; archive/handoffs/2026-10-02-open-items-before-lock.md; 0 relevant hits for "stray" in D, KO, DL, LED.
- **Fix:** before P0 item 8: (a) a second copy of the bundle on another device, fingerprint-checked; (b) Device encryption on now (free); (c) the stray key checked read-only and saved to Bitwarden if it isn't empty; (d) re-check whether Auto Backup survives a reinstall.
- **Cheap vs expensive:** a USB stick (about CA$15, which GP-02's weekly copy and the PC image also need) or an encrypted copy to a cloud drive Tyler already has ($0) vs signing up for B2 early.
- **Cost now vs later:** ~30–45 min; later, an unrecoverable loss.
- **Decision:** **D4**.

### A5. Two-step sign-in on every account that can destroy the hub [C3]
- **Why:** P0 item 2 covers only Bitwarden and email; P1 adds a GitHub passkey. Contabo's panel can reinstall or cancel the server and opens the VNC back door; the Tailscale sign-in account controls the network that is the pages' login (D L995); Claude and ChatGPT are the builder and reviewer seats.
- **Fix:** widen P0 item 2 to Contabo, Claude, ChatGPT and the Tailscale sign-in account (Backblaze at P8, Cloudflare if friend access starts); every recovery code on the paper sheet, sealed copy included.
- **Cheap vs expensive:** authenticator app, free, ~30 min vs a hardware key (parked purchase).
- **Decision:** none needed (it tightens P0); Tyler does the clicks.

### A6. Protect main now, after merging pull request #3 [C3, C2, C6]
- **Why:** main is unprotected while the kickoff and design the builder reads live there; GitHub Pro was bought for exactly this. Merging #3 first avoids it hitting checks that didn't exist when it opened.
- **Fix:** Tyler merges #3, then turns on: pull request required, no bypass for admins, no force-push, no deletion. P1 adds the required checks later. Tyler also glances at what the API couldn't show here: collaborators, deploy keys, webhooks, Actions permissions, the Claude app's repo list.
- **Cost:** $0, ~10 min.
- **Decision:** **D5**.

### A7. Turn off model training on the reviewer's account [C3]
- **Why:** the reviewer is GPT-6 Astra on Tyler's ChatGPT plan reading the hub repos (D L450, L1310). OpenAI's help page says personal-plan chats, Codex tasks included, are used for training unless "Improve the model for everyone" is off. The model list has no line for it. Opt-outs only work going forward.
- **Fix:** Tyler switches it off and checks Claude's own privacy setting; P15 records "training off, checked on date".
- **Cost:** $0, 1 min.
- **Decision:** **D6**.

### A8. Only the redacted inventory gets attached [C1, C3]
- **Why:** KO §10 (L86) says attach four files from the Claude outputs folder, which (per the ledger, Oct 6, 8:49 am) also holds the unredacted inventory, the key-names list and old Oct 2 copies. Not confirmed today (no folder connected). Three of the four files are already in the repo on main; #3 brings the design copy to rev 626.
- **Fix:** Tyler moves the unredacted files out of that folder (Bitwarden or an encrypted zip); KO §10 says "attach only the redacted inventory; read the rest from the repo".
- **Cost:** $0, 5 min.
- **Decision:** **D7**.

### A9. Correct the credit facts [C1, C2, C6]
- **Fix:** "Nov 4, 11:59 pm Pacific (about 2 am Nov 5, Saskatchewan)" in D L1309/L1317, KO L80/L109/L262, AGENTS.md and the ledger; close OPEN 11 from the help page (confirm with the first session's usage menu); note that chats, Projects and scheduled tasks never use the credit.
- **Decision:** none for the date (a fact). The credit target is **D11**.

### A10. Test the reviewer first, and lighten the review relay [C1, C2]
- **Why:** every pull request needs a reviewer verdict Tyler pastes into the signing script (KO L158), but P15, which checks the reviewer can even read the repo ("likely needs Codex; check"), comes last. The relay isn't in the 13-hour estimate: 15–45 pull requests × 5–15 min is roughly 1.25–11 extra hours (low-confidence estimate).
- **Fix:** run P15's reviewer check right after P1; one pull request per recipe-card part; a short checklist for docs-only or test-only changes, the full 29 questions for setup, deploys, hooks, keys and workflows (mirrors GP-05); time one round trip in P15.
- **Decision:** **D8** (REVIEW.md is safety-adjacent).

### A11. Dropped connections, and Tyler's rules in AGENTS.md [C5]
- **Why:** a drop mid-paste kills the running server command and can leave a firewall or SSH change half-applied, the lockout case. KO and D have 0 hits for detached runs. Several of Tyler's standing rules live only in KO §6 or memory, not in AGENTS.md, the file every later session re-reads: walk everything, a failure taken to a verified fix, check a file is in his folder before any paste that uses it, a picture per part, Saskatchewan time beside UTC. AGENTS.md also doesn't say what a builder linked to his PC may run there (the PC holds the signing key and kill script).
- **Fix:** AGENTS.md v0.6 "Working with Tyler" block: those rules; every server-changing block runs detached (e.g. `systemd-run` or `tmux`), logs to a file and ends with DONE or FAILED, with a re-attach block given alongside; a linked session never runs anything touching the signing key, kill script, Bitwarden or the server (read-only checks only if Tyler says so).
- **Cost:** $0, minutes.
- **Decision:** **D9**.

### A12. Contabo renews Oct 26 with no auto-pay [C2, C6]
- P0 item 5 already asks "auto-pay or a reminder on the 23rd"; it's still unanswered and the date now falls mid-build. **Decision:** **D10** (just the answer).

### A13. Records out of sync with each other and GitHub [C1] (housekeeping, no decision)
- DL L821 says pull request #2 is still open, with no later line recording the merge (append a fact line).
- Ledger OPEN 25 says both "merged" and "still open"; OPEN 13 says ChatGPT's review is pending (the Oct 3 proposal was sorted into GP-01..12; whether a separate design review is still wanted is Tyler's call); OPEN 15 says the Project is still named "Shared Brain" (it's "Anima-hub"); "Last verified" still leads with Oct 3 (an Oct 6 check sits under it); OPEN 8 dropped "draft the seed set before step 3".
- The repo README says rev 624 (main holds 625). Pull request #3's ledger copy is already older than the live one.
- D L1415 (map sharing "his call") and L1450 (flags "reviewed in the morning") predate Oct 6.
- The ledger's "Where things live" misses the Anima Hub Playground (it's only in the inventory table), the Bodies Playground and the Lake Floor Viewer.
- Merging #3 won't fix the repo README's rev line or the repo kickoff; whoever does D3 adds them to #3 before merge, or opens a fourth pull request.

### A14. Phone alerts depend on battery settings nobody has tested [C3, C5] (no decision)
- **Why:** ntfy's instant delivery needs its permanent notification on; Android battery saving can delay alerts by minutes or hours. D and KO have 0 hits for "battery".
- **Fix:** P7's Tyler-only list adds: ntfy's permanent notification on, ntfy and Tailscale on unrestricted battery, an Amber test with the phone idle for 30–60 minutes.

### A15. The link-shared Anima Map is stale [knock-down check]
Map v23 still shows "text files are the truth", 30-day hidden versions, the mailbox repo in step 1 and the PIN. It's link-shared (decided Oct 6), so outsiders see an out-of-date picture. Cheap: a one-line "may be out of date; the design is the source" banner now; a redraw after the wording pass. Folds into **D28** (pages clean-up).

---

## Tier B: before the step 2 and step 3 recipe cards

### B1. Pin down GP-03, and back up the database safely [C6, C3, C1, C4]
- **Why:** GP-03 was adopted in one line. The restore test (D L1107), replay check (L1129), time travel (L286), purge (L1105), watchdog check (L809) and contract 1's commit order (L1243–1249) are all written for "files are the truth". Step 2 builds the event writer before step 3 decides. Copying a live SQLite file mid-write can give a corrupt copy (SQLite's own docs).
- **Proposed meaning (C6, with the backup method all seats agreed on):**
  1. Events and memories live in one SQLite file. Each change writes its event row and memory row in one transaction.
  2. Memories are never overwritten: every edit is a new revision row, so time travel is "what was current on that date".
  3. Text files and the brain-repo copy are generated by a fixed exporter (Obsidian keeps working; editing them does nothing).
  4. Backup: an hourly and nightly `VACUUM INTO` snapshot, checked with `PRAGMA integrity_check`, then restic uploads the snapshot, never the live file. (The backup job then needs one scratch folder it may write.)
  5. Restore test: restore the snapshot on the PC, check integrity, compare row checksums at a recorded event number.
  6. Purge: replace content with a marker but keep each row's fingerprint so the chain still verifies; VACUUM; rewrite the text-copy history; forget it in the backups.
- **Rejected:** Litestream (live streaming to B2) — its B2 guide asks to keep only the latest file version, which clashes with GP-02's no-delete backups (C4).
- **Cost:** ~1 h of design talk now; later, rewriting the step 2 event writer.
- **Decision:** **D12**.

### B2. Draft the step 2 and step 3 cards together [C6] (no decision)
The event shape and store are set in step 2 and used by everything after; settle B1 first, then write both cards in one session (on the plan, not the credit). Add a 5-line "lock-ins" box (data model hard; Tailscale-as-login medium; systemd, restic/B2, Contabo low).

### B3. The credit target and "code ahead" [C2, C6]
- **Why:** step 1 is ~13 hours of Tyler's own time but only ~US$30–85 of credit (KO L253–254). With 29 days left, strict order leaves credit to expire.
- **Fix:** retarget D L1317 to "steps 1–3 plus the it's-alive slice, step 4 a bonus". Allow a second cloud session to write and test step 2's server-free code (spending gate, model list, privacy check, event writer) while step 1's server parts wait on Tyler; nothing deploys before step 1 passes.
- **Estimate (C2, low to moderate confidence):** US$85–240 of credit used by Nov 4; 17–32 Tyler-hours; kill signals: P1 over US$10 → re-estimate; any week over US$80 → re-plan; relay over 20 min per pull request → tiered review.
- **Decision:** **D11** (plus Tyler's hours a week, which drives the whole plan).

### B4. An "it's alive" slice at the end of step 3 [C6]
- **Why:** nothing proves the parts work together until the first verified mission in step 5 (the point D L1228 names for re-estimating costs; D L1295–1297 put missions in step 5). CG-09 (DL L830) dropped "one real task end to end" but said it "can return later as a test inside the existing steps".
- **Fix:** step 3 counts as done only when one real capture travels: inbox → receipt after it's on disk → filed (pending) → one job-carded AI tag call through the gate → found by search → refused while paused → backed up → restored on the PC with the server treated as gone, hash chain intact. Plus a ~40-line read-only pulse page (last events, spend today, backup age). Nine pass/fail lines; about US$2–6 and an hour of Tyler's testing (estimate).
- **Decision:** **D13**.

### B5. The watchdog's three "always true" checks move to step 3 [C6]
Index matches the truth, the event writer accepted a test event, a fresh backup exists (D L808–810), as plain code pinging Healthchecks.io. The watchdog program itself stays last. **Decision:** **D14**.

### B6. Friend access: write it down, place it, and pick the door [C1, C3, C6, C4]
- **Why:** three Tyler-approved lines (DL L839–841) contradict the design's security model and have no step, no dial and no OPEN item. Passkeys (GP-06) are tied to one web address, so the owner's address and any friends' address need deciding before step 4 (C4).
- **Options raised:**
  - (a) write a §17 line now; the owner/guest field rides on every request and task pass from step 2 (near-zero cost); the guest cap joins the dial board;
  - (b) friends reach a separate read-only showroom service (its own system user, SHAREABLE or "friends" copies only, guest captures untrusted); Tyler's own pages stay Tailscale-only (C3);
  - (c) build the door after step 7; try Tailscale's free guest users first (the free Personal plan allows up to 6 users; whether one device can be shared outside the account wasn't confirmed), Cloudflare Access only if more friends need in (C6).
- **Decision:** **D15** (pushback on the Oct 6 placement, not on the two-rooms idea).

### B7. Decided items with no build step [C1, C6]
GP-07 away mode → step 2 (spending gate and pause; 48 h as a dial). GP-08 licence check → step 2's model list ("no licence, no call") and a new REVIEW.md Q30 now, because step 1 installs restic, Tailscale, gitleaks, Semgrep, Veeam Free and the Backblaze tool. GP-06's passkey check ("before step 4") and CG-11's field and strip are already placed in their own §17 lines; they only need copying into §16's step list and ledger inventory rows. Veeam Free is installed only once a USB drive exists. **Decision:** **D16** (only Q30 is new).

### B8. Money numbers that clash [C2, C6]
- Learning pot US$5 (D L1209) must cover tryouts, the Instruction Gym and the A/B check, but tryouts alone are "around US$5" (D L463).
- The month-1 ceiling (~US$40, about CA$55, AI only) sits just above the design's own "light" estimate (CA$45, D L1228); "normal" (CA$185) is over 3×. Say up front that hitting it in month 1 is an expected pause and a deliberate top-up, not a fault.
- Fixed bills (Contabo, GitHub Pro, ChatGPT Plus, the Claude plan) sit outside the ceiling; show them beside AI spend on the dial board.
- A recipe-evolver run (OPEN 30, US$10–30) has no pot; if picked, it gets its own prepaid balance with top-up off.
- OpenAI's prices disagree between its own page and recent third-party pages today; re-read the official page before step 2's model list ("no price, no call").
- **Decision:** **D17** (the pot).

### B9. Stage the providers and start with a v1 crew [C2, C6]
Anthropic and OpenAI at step 2 (two makers is all the reviewer and judge independence needs); Groq when the sorter needs it; DeepInfra when step 9 or a judge backup does. Start live with general, soldier (three starter specialties), reviewer, librarian and the safety officer's plain-code part; judge, grower, Sergeant and operator switched on later by dial. Nothing is deleted from the design. **Decision:** **D18**.

### B10. After Nov 4, routine build parts on Sonnet 5.5 [C2]
Cloud sessions then share Tyler's plan limits with his own chats and reviews. Opus 5.5 stays for high-effort parts. **Note:** on Oct 2 this lever was "available, not adopted" (DL); this re-opens that call for after the credit only. **Decision:** **D19**.

### B11. Split step 8 into three [C6]
FL-53 already orders the work inside step 8 (dashboard core and a basic living brain first, then the rest). The new part is separate recipe cards and done-tests: 8a dashboard core and a basic living brain on real events; 8b watchers, filing team, PRIVATE reader; 8c Presidency, Academy, progression, League table, chat translators. **Decision:** **D20**.

### B12. Voice privacy and recording others [C3]
Speech goes to Groq's cloud before its "private:" label exists (D L433, L1074). Canada's Criminal Code s.184 makes recording conversations you're not part of a crime; the screen recorder, voice and a future phone watcher could catch others. Already decided: private voice notes transcribed on the laptop (D L1342, "later") and Groq with Zero Data Retention (D L452). New: a private switch on push-to-talk itself, so private speech never reaches the cloud first; raw audio never stored; never record conversations Tyler isn't part of. **Decision:** **D21**.

### B13. Feeds that read outside text need table rows [C3] (no decision)
Mail, calendar and the money feed (D L939) have no row in the access or door tables. Before step 8: tokens live in the runner's key box or on the laptop, never the core; mail is untrusted plus PRIVATE until labelled; other people's details get the people tag; the mail panel renders text only.

### B14. Carried-forward red-team questions and the seed set [C1] (no decision)
One ledger OPEN item listing what Oct 2 deferred to later cards: "proven by luck" (C32–C34) before step 5; A/B validity (C28–C31) before step 10; predictions, quiz rerun, two lineages (D31, D37, D49) and two open questions for step 3; chat-plug fields, the 300-character order rule and cleaner fail-closed (D18, D13, D28) for steps 2, 6, 7. Put "draft the seed set" back in OPEN 8.

### B15. Label the monthly brain A/B check honestly [C6] (no decision)
At its size it can only show "no worse with the brain on", not "the brain helps". Call it a regression gate; pool months for any improvement claim.

### B16. Two accepted risks with no owner: a signing key on the gaming PC, and the second recovery sheet [knock-down check, C3]
Red team E20 (malware on the PC can sign a release; the hardware key that fixes it is parked) and F34 (phone, laptop and paper lost together; the sealed second sheet needs a trusted person nobody has named) were raised before and never carried. Fix: write E20 down as an accepted risk until the key is bought, with "no mod installs on the signing PC on build days" meanwhile; name the trusted person at P12; Bitwarden emergency access (about US$20 a year) is the only route that doesn't depend on paper surviving. **Decision:** **D34**.

### B17. The reviewer reads REVIEW.md from the last signed release [knock-down check] (no decision)
Red team E46, partly carried: a pull request that edits REVIEW.md must not change the questions it's judged by. One line in KO P2 and Appendix C.

---

## Tier C: Tyler's everyday experience

### C1. A real heartbeat page in step 1 [C5]
P9 already plans "phone to server web (a placeholder page)". Make it a read-only page built from step 1's own facts: last backup time and size, last restore drill, disk use, last alarm test, each part's status, an "as of" time on everything. No new door, no secrets. Estimate US$2–6 of credit. **Decision:** **D22**.

### C2. Phone and readability rules for pages [C5, C4]
D has 0 hits for contrast, tap size or battery, and "offline" only for code sandboxes (L1376). Checked in the pages treated as the spec: the Mock's faint labels ~3.4:1 contrast (needs 4.5:1); its legend hidden under 820 px with no button; its hours slider defaults to 16 (design says 10); the Playground's phone buttons ~26 px tall (guideline 44). Fix: a 7-line rule block in §13 (picture first, every panel reachable on phone, 16 px and 4.5:1 text, 44 px taps, reduced motion honoured, a SANDBOX or DEMO pill always visible, an "as of" time on every number). **Decision:** **D23**.

### C3. An attention budget [C5]
About 10+ phone touches a day add up (3 digests, up to 3 Ambers plus sticky ones, the daily "got it", session renewals, quests, Academy cards), with no total cap and no quiet hours. Fix: one dial (e.g. at most 8 non-Red touches a day), quiet hours he sets, the "got it" folded into the first digest, touches per day shown on the dashboard. **Decision:** **D24**.

### C4. Working offline, and one HTTPS address [C5, C4]
Pages go dark when the internet drops; passkeys, an offline phone page and the browser microphone all need HTTPS. Fix: at P9, Tailscale's free certificate on a bland machine name (names appear in public certificate logs) and that address written into the design; the dashboard keeps its last snapshot stamped "as of" and greyed when stale; the capture button queues offline; approvals never queue offline. **Decision:** **D25**.

### C5. The phone's programmable key [C5]
The Sonim XP Pro (Snapdragon 7 Gen 3, 8 GB, Android 14, fingerprint sensor) has a programmable push-to-talk key: a free capture button, long-press for pause. Not yet confirmed it can launch a shortcut. **Decision:** **D26**.

### C6. Playground honesty fixes [C5] (already OPEN 35)
Confirmed in the live code: "Energy books" passes while Steer mode creates energy (audit F01) and the guide says total energy stays the same; speeds of 10× and up take bigger steps (F04). On phones the page hides its only sandbox label. Fix: weight the steering by income, compare totals before and after, stamp speed on results, keep a SANDBOX pill visible. Sandbox only, $0. **Decision:** **D27** (which of OPEN 35 first).

### C7. Fewer pages to keep straight [C5]
108 pages in the gallery; the two pinned ones are the Map and an old-name "Evolution in the Shared Brain" page; the Playground, used most, is in the ledger's inventory but not its "Where things live" list. Fix: re-pin the four daily pages (design, Playground, Map, Brain Inbox), add a "superseded, use X" line to old-name duplicates, list the missing pages. **Decision:** **D28**.

### C8. A phone glossary page [C5]
Tyler asked for a clickable glossary; today it's §18 of a 303 KB doc. One searchable phone page seeded from §18, growing with each part's explain-back; the Academy imports it later. **Decision:** **D29**.

---

## C4: features and tools (the Inventor seat)
All proposals; nothing adopted. Labels: **now** = add now; **slot** = prepare a slot now, build later; **later** = later or maybe.

| # | Pick | Label | Step | Cost | Why / notes | Decision |
|---|---|---|---|---|---|---|
| 1 | `VACUUM INTO` hourly snapshot + integrity check, then restic | now | P8 → 3 | $0 | Folded into B1 | D12 |
| 2 | One HTTPS address (Tailscale certificate) | slot | P9 | $0 | Folded into C4 | D25 |
| 3 | Smarter keyword search: trigram index, field weights, at most 2 of the top 5 from one source, a plain-code header line per memory | now | 3 | $0 | Scored by the retrieval quiz before switching on | none |
| 4 | Meaning fingerprints in a plain table; sqlite-vec (pre-version-1) built from it later | slot | 3 | $0 | Avoids lock-in to one extension | none |
| 5 | Model log: pin the OpenTelemetry GenAI version (still "Development") and add cache-read/cache-write token fields; browse with Datasette read-only or the dashboard | now | 2 | $0 | Without cache fields the 5% daily spend check drifts; Phoenix stays later (Elastic-2.0, one more service) | none |
| 6 | A Pause button inside Red alerts (never a Resume button) | now | 2 | $0 | ntfy supports action buttons; none on the public dead-server alarm | **D30** |
| 7 | Offline phone snapshot page | slot | 4, 8 | $0 | Folded into C4 | D25 |
| 8 | Voice: narrow D L433's "Pipecat or LiveKit Agents" to Pipecat with its peer-to-peer link (no LiveKit server), kokoro-onnx, Silero; a memory slot for voice in P5's caps; measure first-word time before step 9 | slot | P5, 9 | $0 | Avoid the ~5 GB Kokoro-FastAPI container | **D31** |
| 9 | Moonshine as the laptop's private transcriber and backup ears | later | 9 | $0 | Fits B12's private voice | none |
| 10 | Spotlighting: a random marker around untrusted text (pages, mail, mailbox, files) before any AI reads it; a fake-closing-marker hostile test | now | 5 | $0 | Helps, doesn't solve; the rule of two stays the wall | none |
| 11 | Decoy secrets that ring a Red alert if used or sent | now | 2, 5 | $0 | Kept apart from "canary facts" | **D32** |
| 12 | Plain-code quote checker for research and harvested decisions | now | 5, 6 | $0 | A failed quote keeps the memory a hunch | none |
| 13 | Prompt-injection classifier (Llama Prompt Guard 2) as a signal only | later | 5 | $0 | Old, own licence (GP-08 check first) | none |
| 14 | Operator pushback test (5 bad proposals it must push back on) and page readability rules | now | 9; 4, 8 | $0 | Lost from the Oct 1 research; readability folded into C2 | **D33** |

Looked at and rejected for now: Litestream (clashes with GP-02), self-hosted Langfuse or Phoenix now (heavy, licence), a LiveKit media server (extra service), the Kokoro-FastAPI container (~5 GB), Claude Code "http" hooks posting to the hub (a new door; D L732).

---

## Decisions waiting for Tyler (walked one topic at a time)
Nothing changes until he says yes to the exact item. A yes becomes one dated decision-log line; design or kickoff edits then follow with their own §17 lines.

- **Before the wipe:** D1 delete the leftover tasks (and the finished ones holding server details) · D2 the lock-down block's exception and a new login key · D4 second copy of the old data and the USB drive (USB stick or cloud copy) · D5 protect main now, after merging #3 · D6 training off on ChatGPT · D7 only the redacted inventory attached · D10 Contabo auto-pay or reminder.
- **How the builder works:** D3 the step 1 wording slice · D8 reviewer first and a tiered review · D9 AGENTS.md "Working with Tyler" block, detached runs, linked-PC rule.
- **Plan and money:** D11 credit target and code-ahead (plus hours a week) · D13 it's-alive slice · D14 always-true checks in step 3 · D17 learning pot · D18 staged providers and v1 crew · D19 Sonnet after Nov 4 · D20 split step 8.
- **Design gaps:** D12 GP-03's meaning · D15 friend access · D16 REVIEW.md licence question · D21 private voice and never recording others.
- **Risks:** D34 trusted person, signing-PC risk and Bitwarden emergency access.
- **Daily use:** D22 heartbeat page · D23 page rules · D24 attention budget · D25 one address and offline pages · D26 the programmable key · D27 which playground fixes first · D28 re-pin pages · D29 glossary page.
- **Tools:** D30 Pause button in alerts · D31 Pipecat peer-to-peer voice · D32 decoy secrets · D33 operator pushback test.
- **Also open (from the ledger):** OPEN 24 rest of the wording pass, 28, 30–35; "What is Jev?" and CF-20 from the first council were not re-raised by this run and stay as ledger items if still wanted.

## Dropped or not confirmed
- "Is the credit claimed?" — settled (Tyler, in use).
- "88 PIN hits" (first council) — 14 lines.
- "First visible thing is step 8" — step 4 ships dashboard v0 (D L1296); the "nothing alive early" point stands.
- "The phone is modest hardware" — it's a capable 2024 phone; the risk is page code.
- The bundle missing an 883 MB folder — unconfirmed; worth one P0 question ("does the bundle hold everything you want to dissect?").
- Whether Contabo's image allows password SSH by default, and whether Auto Backup survives a reinstall — not stated by Contabo; A2 and A4 assume the safe side.
- Claude's consumer training-setting wording, the Cloudflare Access seat count, Tailscale device sharing to outside accounts — not re-verified.
- The contents of the Claude outputs folder — no folder connected; ledger lead only.

## Not checked
GitHub collaborators, deploy keys, webhooks and Actions permissions (API refused here); the live server (read-only rule); the PC folders; Kokoro's speed on the server; the OpenAI official price list.

## Independent knock-down check
A separate helper that didn't write this report (rick-mode, debug-and-verify, catchup) re-opened every cited line and tried to knock down each item. All "Checked live today" facts held except the scheduled-task count. Results, all now applied above:
- **Wrong, corrected:** "exactly three scheduled tasks" (59 including finished one-offs; 13 carry server details); A2's claim that AGENTS.md already allows the lock-down block (it needs a new reviewed exception, now D2).
- **Overstated or mis-worded, corrected:** A3 (KO's top block does summarise the GP lines), A8, A10 (1.25 h low end), A13, B4 (cite), B8 (CA$55 vs CA$45), C2, C7, C4 table #8.
- **Already settled or re-opened, now said so:** A12 (P0 item 5 asks already), B7 (only REVIEW Q30 is new), B10 (re-opens an Oct 2 "not adopted"), B11 (FL-53 already orders inside step 8), B12 (laptop private notes and Groq ZDR already decided).
- **Missed, now added:** the finished one-off tasks and a leak check of old published pages (A1), the stale Map (A15), E20 and F34 (B16), E46 (B17), the USB drive as a decision (D4), the pull request #3 scope gap (A13).
- **Couldn't check (proposals or unmeasured numbers):** B3's estimate, B9, C2's measurements, C6's code claim (checked by C5, not re-run), and C4 table rows 3, 4, 9, 12, 13 and 14.
- **Leak and neutrality scan:** clean.

## Sources (web, read Oct 6, 2026)
- Anthropic help, cloud sessions bonus credit: https://support.claude.com/en/articles/17152539-cloud-sessions-bonus-credit-promotion
- Claude API pricing: https://platform.claude.com/docs/en/about-claude/pricing
- Claude Code costs: https://code.claude.com/docs/en/costs
- SQLite VACUUM INTO, backup API, WAL, FTS5, how to corrupt: https://www.sqlite.org/lang_vacuum.html · https://www.sqlite.org/backup.html · https://www.sqlite.org/wal.html · https://www.sqlite.org/fts5.html · https://www.sqlite.org/howtocorrupt.html
- Litestream with Backblaze: https://litestream.io/guides/backblaze/
- OpenTelemetry GenAI conventions: https://github.com/open-telemetry/semantic-conventions-genai
- ntfy publish and phone: https://docs.ntfy.sh/publish/ · https://docs.ntfy.sh/subscribe/phone/
- Tailscale HTTPS and pricing: https://tailscale.com/kb/1153/enabling-https · https://tailscale.com/pricing
- MDN service workers and passkeys: https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API · https://developer.mozilla.org/en-US/docs/Web/API/PublicKeyCredentialCreationOptions
- Pipecat: https://docs.pipecat.ai/llms.txt · Kokoro model: https://huggingface.co/hexgrad/Kokoro-82M · Groq rate limits: https://console.groq.com/docs/rate-limits · Moonshine: https://github.com/moonshine-ai/moonshine
- Spotlighting: https://arxiv.org/abs/2403.14720 · Prompt Guard 2: https://huggingface.co/meta-llama/Llama-Prompt-Guard-2-86M
- OpenAI data controls: https://help.openai.com/en/articles/7730893-data-controls-faq
- Contabo two-step and Auto Backup: https://contabo.com/blog/kb/103000305452-how-do-i-change-my-2-factor-authentication-settings/ · https://contabo.com/blog/kb/103000331764-how-long-are-auto-backups-stored-for
- Recording law (s.184): https://www.torontodefencelawyers.com/crime-record-conversation
- Sonim XP Pro: https://www.gsmarena.com/sonim_xp_pro-13651.php · https://www.staples.ca/products/3152475-en-sonim-xp-pro-5g-ultra-rugged-android-14-phone-8-gb-black-unlocked
- GitHub plans: https://docs.github.com/en/get-started/learning-about-github/githubs-plans · Backblaze pricing: https://www.backblaze.com/cloud-storage/pricing
