# Tyler's attention list for Oct 9, 2026

Written by Claude (Project chat) on the evening of Oct 8, from GitHub read at about 7:50 pm and Tyler's own steps tonight. Nothing here is urgent. The Code session keeps building drafts meanwhile, and nothing merges until Tyler clicks merge himself.

## Done tonight (Tyler did these himself)
- Backblaze account made, two-factor on, recovery codes saved (Tyler's word, not seen).
- Spending caps set: storage US$1.00 a day, download bandwidth US$1.00 a day, alerts on to his email (screenshot seen). A third "transactions" cap isn't on his page; not a problem for a small nightly backup.
- A card was added when Backblaze asked for it (no card details shared).
- Private bucket made with an unguessable name, no lifecycle rule, Object Lock off (Tyler confirmed Private).
- Long backup password made and saved (Tyler's word; whether the second copy exists is not confirmed).
- Code session environment: option A chosen for Tailscale's package site. The domain was typed into the Name field once by mistake, then fixed; Tyler said it's done. Not re-checked.

## GitHub state (read about 7:50 pm)
- Merged to main: P4 to P9 (#14 to #21). Tyler merged #21 (P9, Tailscale) at about 7:40 pm.
- Open: #22 (draft), P10 part 1: look for newer signed releases. Downloads and checks only; runs nothing.
- Codex's usage limit ran out. #21 got one Codex round (5 minor findings; 3 fixed, 2 partly fixed and deferred); the second review was refused. The last fixes on #21 (commit 72abbb0) were never re-reviewed.
- Not known: whether any release has been signed or any part has run on the real server.

## To do, in order (go through one at a time)
1. **Codex limit decision.** Options: A wait for the reset and keep building drafts without merging (recommended, C$0); B merge without Codex (loosens the rule); C buy more Codex allowance (spends money, ask first). First read the reset time from Codex's usage page. If A, paste to the Code session:
   > Codex has hit its usage limit, so reviews are paused. Decision (Tyler): option A. Keep building drafts, but don't merge anything new until Codex can review it, and don't count a pull request as reviewed without a Codex round on its latest commit. Once the limit resets, request one Codex review of #21's last commit (72abbb0), since the round-1 fixes were never re-checked. P10 especially must get a full Codex review before I merge it. Tell me when the limit resets or if you hit it again.
2. **Healthchecks.io.** Not set up yet. Account, one project with ping keys on, then six checks named exactly: `heartbeat` (5 min, grace 30 min), `disk` (1 hour, grace 2 hours), `page` (longest period allowed; only gets failure signals), `backup` (1 day, grace a few hours), `backup-hourly` (1 hour, grace about 30 min), `status-page` (new from #21; period and grace not in the pull request, ask the Code session). Free tier allows 20 checks.
3. **ntfy phone alerts** with a long random topic name (never in a chat or the repo), plus email; test once that it breaks through Do Not Disturb.
4. **Backblaze keys from the PC** with `pc/backup-keys.sh` (the bucket needs this; the server key must have exactly list buckets, list files, read files, write files on the one bucket, no delete). Save both keys in the password manager and the off-server key on paper.
5. **Why hourly backups:** the nightly run alone leaves a gap of up to a day; the hourly run narrows it to about an hour (covers the inbox and today's events). Keep it unless Tyler wants nightly only (then ask the Code session to drop the hourly part and its check).
6. **Tailscale** (at setup time): an account, and pasting the policy into its admin page with the real PC and phone addresses. Closing public SSH is its own step and needs Tyler's OK.
7. **Two deferred design calls** from #21's review: should the PC restore drill report to its own check, and should the deliberate alarm test get its own row on the heartbeat page. Not urgent.
8. **Later, P10:** which releases switch over without Tyler typing `apply`.
9. **Records:** move the ledger and decision log to the repo (the Code session carries the two current files once), then the twice-a-day read-only PC copy (step 1 of 4: make the read-only deploy key).
10. **Garage:** pick from the 16 proposals in research/2026-10-08-garage-deep-research.md; two one-day proofs on the laptop wait for his yes.

## Also
- Weekly usage limit on the Code tab resets Mon Oct 12, 5:00 pm (it showed "approaching limit").
- Concept art (Echo, batch 3) is in progress in another chat; one design question was raised and is not settled.
- Second copy of the backup password: confirm it exists in a different place.

## Neutrality and leak check
No other-project words; no keys, addresses, topic names, bucket names or secrets in this doc.
