# What we did, what we found (Oct 14 - Oct 27, 2026)

Short version: we built a simulated prehistoric world and a first person who really decides for themselves. The world part works. The "mind" part has one genuine working loop, and Tyler's rule that nothing may steer people forced us to throw away a whole earlier layer of imposed behaviour. The mind's learning engine is now also the brain of the RuneScape bots.

## The idea (decided by voice, Oct 14)
- One seeded drive only: survive and continue. Children inherit it with drift.
- Born with human faculties (memory, emotion, bounded reason, speech, bonds) but knowing nothing. Knowledge is discovered.
- Seed ingredients, never outcomes. No rule says "farm", "get a leader" or "stay alive".
- Realism is the test: every number tagged SOURCED, ESTIMATE or ASSUMPTION. Real-world "yardsticks" are for checking afterwards, never for tuning.
- Code for the many; an AI mind only later for one person you talk to.
- One exception, a switch: founders start knowing fire and stone tools (`dawn`). A fully blank start froze in its first winter.

## Phase 1 - the thin slice and the world (Oct 14-16)
- Built a 100-year thin slice (people, bands, memory, soul tree) and a generated world: terrain with ice-age glaciers, rifts and basin-and-range mountains, rivers, climate, geology, ecology (Land v2, 220 km region, 12,000 years ago).
- Added moving herds and real hunting (Route A, big game first).
- Results, nothing tuned: 5-year runs, seed 1: 296 to 343 people; seed 5: 280 to 311; seed 9 (far north, midwinter start): 304 to 323, one band lost in year 1.
- Bugs found and fixed: a fixed snowline assumption made seed 9 uninhabitable (45% ice to 0.2% once fixed); straight rift "gutters" were fake V-notches; tests had hard-coded seeds; herd feeding from one cell crashed caribou; phone viewer layout squashed. 129, then 148 tests passed.

## Phase 2 - Tyler's correction (Oct 16)
Reviewing the code, Tyler rejected the fixed work-day allowance, the forced water-first order and any imposed choice, and said labelling them "assumptions" does not make them acceptable. Nature and bodies supply consequences; the person makes the choices.
- Result: the old dispatcher is diagnostic only (`--legacy-diagnostic`). Normal people runs are blocked.
- `MAIN-GOAL.md` was written to record the agreed direction.
- Lesson: helper-agent summaries are leads, not proof. Several were wrong and were re-verified.

## Phase 3 - rebuilding autonomy bottom-up (Oct 16-18, Codex/GPT)
About 60 numbered sections of body and memory plumbing (`research-packet.../13` to `62`): private action records, real material removal, sleep physiology, terrain line of sight, ground motion, carried load, swallowed matter, water, thermal sensation, working and episodic memory. The suite grew to 1,737 passing checks. Finding: lots of careful plumbing, but no person could actually choose anything yet; every test drove the controls with a hand-written script.

## Phase 4 - the first real mind (Oct 19-20, Claude; section 63)
Tyler chose to build the first deciding person now and deepen the senses afterwards.
- Built: a conserved energy body; five felt signals (hunger, fullness, tiredness, want for company, thirst); chosen sleep; sight screened by terrain; a private dead-reckoned map; walking and wandering; speech (saying what you saw); handing food over; a game-neutral learning chooser (`mind_core.py`, instance-based learning, ACT-R style).
- Result: a six-person, 30-day run (seed 21) with everyone alive: 567 sayings, 54 handfuls shared, about 2,900 drinks. Full suite 1,791 passed, 1 optional skip, 0 failed.
- Real findings: matching memories on the full felt situation (not one sum) cut over-eating from about 2.4x to about 1x need with no number tuned; a curiosity prior had quietly made the mind a coin flip and was caught only when someone died of thirst; walking into unseen water, camps placed far from water and a too-steep sweat slope were all found by runs, not planned.
- Not done: no feeling rewards giving; thermal work deferred; no production-ready human mind.

## Where it connects to the RuneScape bots
`mind_core.py` was copied byte-for-byte into the bot project and pinned by hash (`OSRSBotMind/check_pin.py` compares them). If the sim's copy changes, that script says so. The bots' learning engine is this sim's learning engine.

## Where it stands
- Unfinished: the whole autonomy rebuild; normal people runs remain blocked; no full sensation set, social, making or long-history mechanisms.
- Open decision: should the new learning memory stay separate from Codex's older memory system, merge fully, or only borrow its rules about failures and timing? Claude recommended the last.
- Not done: logging this work to the Observatory artifact; Route A herds follow-up; mountain-front step marks.
- Idea parking lot: `research-packet-2026-10-16/RESEARCH-IDEAS-FOR-LATER.md`.

## The cleanup (Oct 27, 2026)
The folder was 1.1 GB and 4,977 files. Now about 38M (425 files). Kept: all code, tests, designs, research packet, chat records, one sample run. Deleted: the older duplicate `LivingWorldSim` folder, the stale zip snapshots, Python caches, v1-v4 code backups and scratch scripts, restore-point backups, about 1 GB of frozen test evidence and old run outputs. Checked afterwards: all 171 remaining code and doc files are byte-identical to before. Not checked: the test suite was not re-run (it needs your PC's Python). Note: older research sections mention `out/autonomy-audit-...` evidence folders; those frozen snapshots were deleted, the written conclusions remain.
