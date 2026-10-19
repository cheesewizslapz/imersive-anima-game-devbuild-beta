# Mother Sentinel v1: paste message

Paste this as the first message of a new Code session. Date: Oct 11, 2026. It points at `2026-10-11-mother-sentinel-build-handoff.md`.

```
This is the Mother Sentinel v1 build for Tyler (Immersive Anima project). First read the handoff: Project doc handoffs/2026-10-11-mother-sentinel-build-handoff.md (copy on his PC: C:\LocalStudio\Docs\handoffs\), then its Read-first list. If you can't open them, stop and ask Tyler to attach them. If you are a cloud session that can't reach his PC folders, stop and say so: this build needs a local session.

Goal: a read-only watcher on his PC that sweeps two folders for conflicting or stale facts, duplicate files, broken references and exposed secrets, writes every finding to one shared log, and pops a notice only for what an AI can't safely decide alone.

Do it in the handoff's section 4 order: show Tyler the short brief and take his go; ask which second folder to watch; build test-first in C:\LocalStudio\Tools\mother-sentinel with her data in C:\LocalStudio\Sentinel-Data; the first real run is manual and read-only; the 6-hour schedule is built OFF until Tyler says on.

Hard limits: standard library only, zero network calls, no installs or downloads. Read only the allow-listed folders; write only to her data folder; never delete, move or edit his files. One thread, below-normal priority, 5-minute cap per sweep. Never print a secret (file and line number only). The ping list lives in a Tyler-owned config she can never edit. The kill switch is a file outside her reach.

Stop and ask Tyler before: any package, download or network call; any schedule or always-on job; any write outside the two new folders; any push to GitHub; any spend; any change to Anima, Garage or game files (planning on those is paused until she works); anything not in the handoff.

Budget: 3 hours, $0 beyond plan usage, Opus 5.5, at most 2 helpers (one independent code read near the end).

Style: short plain English; explain any technical word the moment you use it; tell him in one line whether he needs to do anything with each popup or prompt. You run approved commands yourself and show the result.

Results: Project doc handoffs/2026-10-11-mother-sentinel-v1-results.md (done with how checked, not done, what went differently, questions for Tyler, rough usage) plus one dated line in the status ledger (re-read it right before writing).
```

Tip for Tyler: paste into a new Code tab session in the desktop app, opened on `C:\LocalStudio`. You should see Claude reply with a short plain-English brief and ask for your go. You don't need to click anything else until then.
