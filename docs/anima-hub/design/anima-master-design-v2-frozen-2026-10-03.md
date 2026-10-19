<!-- Frozen copy of "Anima — Master Design v2", live doc rev 680 (Oct 7, about 2:58 pm: the "Added Oct 7" block in section 17 and the matching 2D wording in sections 13 and 18; earlier: live doc rev 676, taken Oct 6, 2026 about 7:40 pm Saskatchewan time, after the full review's design edits (section 17 "Added Oct 6, 2026 (evening)" block) and Tyler's late-evening calls (purpose lines, the Citadel name, the learning track, the playground picks, and the Genius Ladder replacing the Presidency) and the Oct 6 glossary words (section 18), then the media-folder and laptop-model lines and the Citadel naming swept through sections 4, 13 and 16 after Codex's review (about 9:30 pm). The file keeps its Oct 3 name so the step 1 kickoff's attach list still matches. The rev 626 copy before tonight's edits is archive/decisions/2026-10-06-master-design-v2-rev626-frozen.md. Record of every decision: decisions/decision-log.md. -->
# Anima — Master Design v2

Oct 2, 2026 · @tyler

One brain at the centre of everything Tyler builds: every agent and project reads from it, adds to it and grows with it. This v2 is the clean, current design; the v1 blueprint stays as a read-only record.

**Locked Oct 2, 2026.** This version is the build reference. A change after the lock needs Tyler's OK first, then a dated line under "Changes after the lock" in section 17. A frozen copy of the locked text is saved in the Anima Project (archive/decisions/2026-10-02-master-design-v2-locked.md). Final lock, Oct 2 (morning): Astra's final review, Claude's own findings, tonight's research and a 300-scenario red team were folded in; every change is listed under "Changes after the lock" in section 17, and the new frozen copy is archive/decisions/2026-10-02-master-design-v2-final-lock.md.

**Plan check, Oct 3, 2026 (about 2 to 3 am).** The three chats of Oct 2 to 3 (the Living Body mocks with the Oct 2 voice decisions, the Nine Bodies sandbox, the Idea Lab) and the name Anima were folded in with Tyler's go ("I like everything, incorporate it all into the master design, and whatever you recommend is a go"). Every change is a dated line under "Changes after the lock" (the Oct 3 block in section 17), each tagged with who shaped it. The frozen copy after these edits is design/anima-master-design-v2-frozen-2026-10-03.md; the copy from just before them (live rev 552) is archive/decisions/2026-10-02-master-design-v2-rev538-frozen.md.

## How to read this

This is the clean rewrite of the Anima design. It replaces "Anima — Master Design v1" (the v1 blueprint), which stays as a read-only record. Everything decided up to Oct 2, 2026 is folded in (including the Oct 1 Opus 5.5 review, the stress test, the Astra review and the Oct 2 lock decisions), every review finding is fixed, and superseded plans live in the history appendix at the end instead of in the middle.

**Status words used in this doc:**

| Word | Means |
| --- | --- |
| **Decided** | Tyler said yes. Build it this way unless he changes it. |
| **Default** | The sensible answer, set during the cleanup. Tyler can change it any time; it stands until he does. |
| **Open** | Not settled. Listed in section 17 with when it gets settled. |
| **Tuned live** | The shape is decided; the exact number is set once the system runs and real data exists. |

**One name for the rules nothing can break:** the **safety rules**. Older notes called them the seatbelt, survival rails, survival limits, hard rules and never-do. All of those mean this one set.

**One name for the system: Anima** (Tyler, Oct 3, 2026; Latin for breath, life or soul, the root of "animate"). Anima is the whole system: the brain, the reporter, the event stream, the roles, the hub and the living picture of it. Until Oct 3 it was called the Shared Brain. Since Oct 3 (Tyler: everything, no discrepancy) every doc, record, frozen copy and page says Anima; each file that used the old name carries a one-line rename banner, and the old name survives only in dated history lines like this one. The claude.ai Project is the Anima Project (named Shared Brain until Oct 3; Tyler, about 8:48 am: the name goes across the board), so "the Anima Project" below means that Project. The hub's repo is renamed from shared-brain-hub to anima-hub on Oct 3 (Tyler's go, about 7 am; GitHub keeps the old name working), and the step 1 kickoff and drafts say anima-hub. "The brain" on its own still means the memory layer of section 3. The Anima Project holds five living documents (this design with its frozen copy in design/, the decision log, the status ledger, the research index and the current kickoff) plus a README, and an archive/ folder of records; nothing in the archive is built from (AN-21).

**Plain-English glossary:** see section 18 for every technical word used here.

## 1. Purpose and direction

**One brain at the centre of everything Tyler builds.** Every agent and every project reads from it, adds to it, and grows with it instead of as separate minds. **Decided.**

**Built for an AI builder.** Tyler starts new projects all the time. Every project, past and future, stands on the same foundation. This is a full rebuild: nothing from the old builds is a template, and old data is only used to know where things stand. Cheese is being rebuilt around the brain; Scooby is retired and his jobs become the operator role (see the history appendix).

**The hub vs this design.** Two different things, kept apart on purpose. **The hub** is what Tyler opens and works from: the front door to everything (the pages in section 13). **This design** is the engine inside and behind it: the brain, the reporter, the event stream, the roles. The hub is the cockpit; this is the machine the cockpit drives.

**It's a platform, not one app.** The brain, the reporter, the capture net, the idea-expander and every project are each a tool plugged into the same foundation. More a workshop than an app, open-ended on purpose, with new tools added over time.

**The point:** build, track, learn, and have fun. A place to build everything from, track everything that runs, learn as it goes, and enjoy making it. This is a creative project and is treated that way, not as a chore.

**What Anima is also for (added Oct 6, 2026, Tyler's yes; from ChatGPT's Oct 5 packet).** Learn as well as build. Leave and come back without losing context. Revise the design while keeping the vision and the reasoning behind past choices. Carry results and the lessons of failed attempts into the next project. Welcome half-formed ideas. Surface missing connections and hidden assumptions. Judge progress by whether Anima helps Tyler understand more, finish what he cares about and discover something new. Feel alive and worth exploring.

**What it does for Tyler, once built:**

- **Ask anything, from anywhere.** "What's going on?", "what did we decide about X?", "why did that agent do that?", from the phone, by voice or in any chat, answered from live data plus the brain.
- **Never lose an idea or a decision.** Say it once and it's filed, dated and findable forever, with the reasons.
- **Start projects fast.** A new project gets a ready-made setup and inherits every building lesson so far.
- **Build more safely.** Every big step planned, independently reviewed, built, verified and learned from.
- **Agents that get smarter together.** What any agent learns, the others can use; proven knowledge rises, stale knowledge fades.
- **Add or swap agents without rebuilding.** New agents take over roles and inherit the brain from day one.
- **See the truth at a glance.** Pages that only ever show real activity.
- **Get warned, not surprised.** Pushes when something breaks or needs a decision; loud ones only for real emergencies.
- **Know what everything costs,** per project and per agent.
- **A lab for the Mystery of Thought.** A growing, measurable mind to study: how knowledge forms, spreads and changes.

**Project-neutral by rule.** Nothing in the design is shaped around one past project. Examples come from building (deploys, tests, research, pages, costs, tasks). A past project is named only when the fact is really about it, or as a clearly labelled example that is never the first or only one.

## 2. Principles

1. **Honesty first.** The brain's job is to hold *true* knowledge, not lots of it. Every memory is tied to the real thing that taught it (a build, a test, a conversation, a real result). Trust rises only when it keeps being right against real outcomes. Live numbers always beat library notes: if the brain and a fresh heartbeat disagree, the heartbeat wins; a reading older than twice its expected update time counts as stale, shows grey, and is never acted on as live (final lock, Oct 2). This is the fix for a classic trap: a mind tuning itself from a record that didn't match reality.
2. **Every claim shows its source.** Anything an agent looks up or brings in flags where it came from, so Tyler can check it. Nothing is trusted because a bot said it. Web and outside text is never an instruction, only a claim to test. **Decided (Tyler, firm).**
3. **Autonomy by default, caught by strong self-monitoring, Tyler as the rare backstop.** The system runs itself almost all the time. Because less of Tyler is in the loop, the safety rules, health checks and immune system carry more weight: they are what make autonomy safe. **Decided.**
4. **One checkpoint at the top.** A misread at the very top is the costliest mistake (the whole crew builds the wrong thing perfectly), so the general confirms its understanding before a mission starts. Small missions get a heads-up with a veto window; big or risky ones get a real yes/no (section 6). Everywhere below runs free. **Decided.**
5. **Automate everything; Tyler sets the parameters.** Tyler sets dials and limits; the system does the rest. **Decided.**
6. **Every game element maps to something real.** A capsule flies because a real handoff happened; experience comes only from verified work; nothing animates for show. Anything not connected stays still and is labelled, and demo data is always marked DEMO. Every game element also needs real depth: progression, a skill to master and meaningful choices, not just badges (Tyler, Oct 1). **Decided.**
7. **Silence is the default.** Agents work, hand off and stay quiet. Talk happens only where there is real friction to resolve. No filler, no narrating for the camera. **Decided.**
8. **No practice mode.** Nothing gets a dress-rehearsal copy of real work (defined Oct 1: tests, sandboxes, fire drills and Academy practice copies are fine). Every piece is gone through meticulously up front and problems are worked out along the way. Real work stays protected by the done-gate, the budget gate, the pause button, backup-before-changes and confirm-before-irreversible. **Decided.**
9. **Reviewer is never the builder.** One model never grades its own work. Every big step's plan is checked by a second, independent AI before building, and the result is checked again after. **Decided.**
10. **Supersede, never silently delete.** When something is replaced, the old version is marked superseded and kept, so the trail stays honest and every change can be reversed. (The one exception is the true purge in section 14, for things that must not exist at all.)

11) **The rule of two (final lock, Oct 2).** No single agent step ever holds all three of these at once: untrusted input (web pages, files, captures from unsigned routes, mailbox items), private or secret data, and the power to act outside (write, send, spend, deploy). Any two are fine; all three need Tyler or a plain-code gate in between. Published tests found that only limits enforced in code held up against prompt injection that adapts to its defences; the runner, read-or-write-not-both and the private-file wall already follow this rule, and now it's written once for everything.

**Trial before building (Oct 2, added by Claude).** Before a new piece is built for real, try it cheap first: a paper walk-through, a small test, a sandbox or a fire drill. A trial run is a test, not a copy of real work, so it does not break principle 8 (No practice mode).

## 3. Three layers, one door

The hub holds three layers, split by time. **Decided.**

| Layer | Holds | Changes | Like |
| --- | --- | --- | --- |
| **The brain** | What's been *learned*: lessons, facts, decisions, skills, questions, preferences | Slowly, only when something is genuinely learned | Memory |
| **The reporter** | What's happening *now*: every agent's live state | Constantly; true for a moment, then stale | A heartbeat |
| **The event stream** | What *just happened*: a running timeline of every action (job started, task finished, memory filed, alert raised) | Grows all the time, never edited | A diary |

**How they connect.** The event stream feeds the other two: it is raw material for the librarian (new lessons), the reporter's "what changed since you looked", every animation on the pages, and the proof behind memories.

**One door.** All three sit on one hub, so one question reaches all of them. Ask "what's going on?" and the answer weaves the live heartbeat with the meaning behind it from the brain. Nobody confuses "what's happening" with "what's been learned".

## 4. The atom — one memory

The whole brain is built from one thing repeated: a **memory**. Same format for every agent and every kind of knowledge. **Decided.**

**Kinds of memory:**

- **Lesson:** learned from what happened. Example: "deploys fail when the server copy is stale."
- **Fact:** stable and true. Example: "Tyler's PC and laptop are one computer."
- **Decision:** what was decided, when and why. Stops re-arguing settled things.
- **Skill:** a how-to any agent can follow (section 8).
- **Question:** an open question or hypothesis waiting for evidence.
- **Preference:** how Tyler wants things done. Only Tyler can set or change these.

**The field list, with the fields added at the final lock listed right after it (final lock, Oct 2):**

| Field | What it holds |
| --- | --- |
| What | The memory itself, in plain words |
| Kind | Lesson, fact, decision, skill, question or preference |
| Who | The agent (or Tyler, or a work session) that formed it, named by the hub from the agent's short-lived task pass instead of a long-lived identity key (final lock, Oct 2) |
| When | Date formed |
| Source | The real thing that taught it, linked to its evidence event. Required |
| Trust class | Gospel, strong, reference or hunch (below) |
| Truth | How often it has been right, with its test count |
| Freshness | Whether it is still in use |
| Use count, last used | Kept in the index, refreshed on every use |
| Shelf | Which agent's or project's shelf, the shared shelf, or the idea shelf |
| Status | Active, under review, quarantined, superseded, archived, pending or disputed (final lock, Oct 2) |
| Conditions | Optional: when it holds |
| Review-by date | When it must get a fresh look; a default per kind since the final lock (Oct 2) |
| True from / until | Optional: when it started and stopped being true in the world, kept beside the date it was learned (decided Oct 2) |
| Links | Related memories (used by search and the living brain) |
| Parents | Which earlier memories it was built from. Recorded automatically for every memory (final lock, Oct 2; was only the \~10–15% that drive actions) |
| Privacy level | NEVER, PRIVATE, INTERNAL or SHAREABLE: a memory takes the strictest label of the files it came from (decided Oct 1) |
| Meaning fingerprint | Empty slot from day one, filled when meaning search switches on. It records which model made it, and the original text is kept, so the search model can be swapped later (decided Oct 2) |
| Format version | So new fields never break old memories or old agents |

**Fields added at the final lock (Oct 2):**

- **ID and revision:** every memory has a stable ID that never changes, and a revision number that goes up with every edit. Checks attach to one revision.
- **Contributor and filer:** who taught it (agent, model, instructions version, task) is kept apart from the librarian that filed or edited it.
- **Evidence for and against:** the IDs of the evidence events that support it and of those that contradict it.
- **Last checked:** the date of the last check that actually tested its claim. Using a memory never changes this; only a check does.
- **Derived from:** filled in automatically for every memory, from the memories its source task loaded (this replaces the 10–15% limit on Parents: the cost was writing discipline, and code now does the writing).
- **Allowed uses:** what the content may be used for (answers only, or tests and training too). PRIVATE material defaults to "answers only, on the laptop"; nothing is exported for training without Tyler's yes.
- **Review-by** is no longer optional: each kind gets a default (versions, prices, provider rules and deadlines 60 days; project status 30 days; lessons 180 days; preferences 365 days), which Tyler can change.

**Trust classes (where it came from):**

- **Gospel:** a rule Tyler has confirmed (his preferences) and the safety rules. Never scored, changed only by Tyler, obeyed by every agent.
- **Strong:** learned from real results. Scored.
- **Hunch:** a grown idea branch, a web claim from anything but an official source, anything unproven. Scored, but can never reach proven until a real outcome backs it. Always arrives labelled as a hunch.
- **Reference:** an official document or rule (a provider's docs, a game's official patch notes), read from the source on a recorded date. Trusted as a source and usable as a fact, re-checked when the source changes, and still tagged as web text, so it never becomes a rule or skill without Tyler and never counts as tested (Oct 1).
- **Borrowed** is not a separate class. It is a strong memory brought in from outside (the seed set, an old project) with truth reset to 50% and zero tests, so it must prove itself again.

**Two ideas, no new fields (Oct 2, added by Claude).** The *activity record* of a memory is its use count, last used, freshness and last checked (above); the living brain draws a cell's strength from those numbers and from link strength (section 13), so no separate strength field is stored. *Own work versus foreign input* is read from three things already on every memory: its route stamp (section 6), its trust class and its source ceiling (section 5). "Foreign" is a degree, not a switch.

**Makers, no new field (Oct 3; Tyler's idea, mapping by Claude).** Tyler: "I'm the user, I'm god behind the scenes here, as well as you and the operator. Our input also shapes its mind and history." Who shaped each record is read from fields that already exist: Who, contributor and filer (this section) and the route stamp (section 6). The maker set is Tyler, Claude (work sessions), both, and later the operator and outside input. The living brain may colour cells by maker, as the Anima Real History research page does (gold, cyan, two-tone). A pattern about Tyler himself (how he thinks or learns, from the learning side project or the Idea Lab's Patterns view) is a Question memory until he confirms it, then a Fact or a Preference; it is never turned into a rule by inference.

**Ready for the living brain page (Oct 2, recommended by Claude, Tyler's go; he can reverse it).** Two optional fields are allowed from step 3 so the step 8 page and later experiments need no rebuild: a *nucleus list* on each memory (normally one entry; the cell-split idea stays possible) and an open *branch-tier* field (which round of a branching schedule a result came from). The lineage (the cell a memory grew from), project, birth day and problem windows are already stored. Optional fields can be added later without rebuilding the index (this section), so this costs almost nothing now.

**Tyler's words vs rules.** Every capture keeps Tyler's exact words, stamped as his and never rewritten. That makes it *authentic*, not automatically a *rule*. Only what Tyler confirms as a rule (his preferences, the safety rules) becomes gospel. "Always…/never…" captures go to his review queue and become rules when he taps confirm. Ideas, notes and facts he captures are protected from rewording but judged by the normal truth rules. **Decided.**

**Truth and freshness are two separate scores.** **Decided.**

- **Truth** moves only on real outcomes and always shows its check count. It is scored two ways (decided Oct 1):
  - **For ranking search results:** a 50%-start average with a little extra starting weight, as if every memory began with 2 right and 2 wrong: (right + 2) ÷ (checks + 4). A new memory starts at 50%, so untested knowledge still gets loaded and tried, and a lucky 2-for-2 (67%) still ranks below a solid 30-of-40 (73%).
  - **For the proven badge:** the "at least" score in the scoring bundle below.
- **Proven** = 5 or more independent checks and an "at least" score of 0.60 or more. In plain terms: 6 straight passes is the quickest way there (5 of 5 scores 0.57, 6 of 6 scores 0.61). One early miss means a longer record: 11 of 12, 17 of 20 or 31 of 40 pass, while 9 of 10 (0.596) and 30 of 40 (0.598) fall just short.
- **Freshness** halves on a timer set per kind of memory: preferences every 365 days, project status every 14 days, live numbers every day; events never fade. Use tops it back up, and it never drops below 0.3. Use keeps a memory fresh; it never makes it truer, and it never resets "last checked" or the review-by date; only a real check does. A small slice of every load budget goes to the newest applicable memory, so new evidence always gets a look-in (final lock, Oct 2).
- Freshness decides what loads first; truth decides what's trusted. A rarely needed lesson goes quiet, never "false".

**What counts as a check (final lock, Oct 2).** A memory's truth moves only when a result actually tests its claim. When an agent cites a memory, it says how: as background, or as a prediction ("expect X; check Y"). Only a prediction that the done-gate or a real outcome actually checked moves truth, as held or failed. Background citations, untested citations and unknown outcomes are logged but never scored, and repeats of the same failure count as one check. **Proven** always shows its conditions and its count (for example "Proven · 12 of 13 checks · on Ubuntu 24.04 deploys"), is never shown as a percentage chance that a sentence is true, and never grants any permission by itself. The scores are working rules of thumb for ranking, written on the scoring page, not statistical proof.

**Fair checks for every kind of work. Decided (Tyler, Oct 1, from the 200-project test).** Creative work (art, video, music, writing) has no pass-or-fail test, so Tyler's rating counts as its real outcome. Official documents and rules come in as Reference, a dated source rather than a test. Practice runs, simulations and demo data never move a truth score.

**Scoring bundle. Decided (Oct 1).**

- **The proven badge uses an "at least" score** (the Wilson lower bound): a memory with 2 good checks out of 2 scores lower than one with 40 out of 45, because small samples lie. **Proven** = 5 or more independent checks and a score of at least 0.60. No extra penalty weight on failures. All scoring rules (confidence level, how faded checks count, what counts as independent) live on one versioned page (decided Oct 1).
- **Agreement counts once per independent source.** Ten agents repeating the same web page count as one check. Old checks fade: half their weight after 90 days (365 days for stable facts).
- **"Used" means cited in a confirmed result** with no correction from Tyler within 48 hours. Being loaded is not the same as being used.
- **Freshness ranks but never hides.** Old memories sink in the ranking but never drop below a floor of 0.3, and each kind of memory has its own fading speed.

**Status words in one table:**

| Applies to | Statuses |
| --- | --- |
| Memories | **Active** → **under review** (auto, on a bad streak) → **quarantined** (kept, not used) · **superseded** (replaced by a newer memory, kept) · **archived** (faded out of use, kept) |
| Idea branches | **New** → **dim** (untouched, 14-day grace) → **faded** (archived) · or **hardened** (Tyler engaged) · or rejected (Tyler said no; his reason is kept; Oct 3) |
| Projects | Idea → active → parked → done → archived (section 7) |
| Tasks | One state list (section 10) |

**Two more memory statuses (final lock, Oct 2):** **pending** (filed by a librarian below A and waiting for its cross-check; it loads labelled pending, at hunch level, and never drives a consequential action on its own) and **disputed** (in an open contradiction; it always travels with its rival).

**Edits change the evidence accounting (final lock, Oct 2).** A rewording that keeps the meaning (passed by the meaning check in section 5) keeps the memory's record. A change of meaning (a wider scope, a dropped condition, a new claim) is a new revision whose record starts again as borrowed (50%, zero checks): widening a claim can never inherit proof. A merge keeps every origin, every exception and every piece of evidence, and the same evidence event counts once.

**Every kind of record and where it lives:**

| Record | What it is | Stored as |
| --- | --- | --- |
| Memory | A lesson, fact, decision, skill, question or preference | One text file each |
| Capture card | Anything Tyler drops in: idea, note, to-do, preference | Inbox file, then sorted (section 6) |
| Idea branch | A grown branch off an idea | Text file on the idea shelf |
| Project | A project's description, stage, decisions, history | A project folder of text files |
| Task card | One unit of work (also Tyler's to-dos) | Index, rebuilt from events |
| Event | One thing that happened | A line in the day's event file |

## 5. How memory lives

**Storage. Decided.**

- **Text files are the truth.** One file per memory, kept in version history (every change dated and reversible). Readable by Tyler and by the free Obsidian app.
- **A SQLite index sits on top for speed:** fast-changing numbers (truth, freshness, use count), the searchable copy of events, and task cards.
- **Everything in the index can be rebuilt.** Memories come from their files. Task cards and every number come from replaying the event files, because every task state change, every use and every outcome is an event. A nightly snapshot of the numbers also goes into version history so "time travel" stays easy.
- **Future:** if one server is outgrown, SQLite swaps for Postgres and the files don't change.

**Copies. Decided.**

- **Three copies:** the live server; private GitHub, pushed nightly (off-server, exists even with the laptop off); and Tyler's computer, pulled with the free GitHub Desktop app and browsable in Obsidian.
- **One GitHub repo for the brain:** memories, skills, project files, daily event summaries, and the evidence events memories point to. The full daily event files go only into the encrypted nightly backup (section 14), never to GitHub, because they can mention private file names. (Decided Oct 1; replaces the event archive repo.)
- **Tyler's copy is look, don't touch.** Edits there would skip the librarian (no source, no score, no check), so changes go through the inbox.
- **One writer (default):** the server is the only writer of the brain repo (final lock, Oct 2). The nightly Brain Inbox sweep (section 6) and Tyler's scheduled tasks run in the cloud and can't reach the private server, so they write only into a separate private mailbox repo (an outbox for jobs, an incoming folder for results). The Claude GitHub app is never given access to the brain repo. The server pulls the mailbox, checks each item as untrusted input, files what passes and marks it moved. Since the red team (Oct 2) the mailbox rules are enforced in code, not left to the cloud tasks' instructions: each evening the server rebuilds the outbox from its own record of the jobs it queued, removing any file it didn't write; a commit outside the incoming folder raises an Amber; an incoming item marked "private:" is refused and purged; and an item that fails a check moves to a rejected folder with its reason and is never retried, with ten in one night raising an Amber. No clashes, and no outside write access to the brain.

**Events. Decided.** One append-only text file per day (written to, never edited). Every event line carries standard fields: id, source, type, time, data, and the mission it belongs to, so one search shows everything in a mission. Every event type also carries a version number (for example "task done, version 1"), with a saved example of each and a small converter for older versions, so old history keeps replaying correctly after code changes (both decided Oct 1). Every event an agent creates also records which version of its instructions it was running, which model, and its effort setting (effort added Oct 2). Agents' instructions live in versioned text files in the brain repo, and any change bumps the version (decided Oct 1). This way every result traces back to the exact instructions and model behind it. Kept: every event in full for 90 days; a daily summary per agent and per project forever; **evidence events** (any event a memory or decision names as its source) forever, never rolled up, so every memory keeps its proof. Size: about 3 MB on a busy day, about 1 GB a year in full. The full day's file goes into the encrypted nightly backup every night, and the inbox and today's events are backed up every hour, so losing the server should cost at most an hour of events (decided Oct 1), a target until the restore drill proves it (final lock, Oct 2); the phone also keeps each capture for 48 hours. Task cards and numbers can always be rebuilt.

**Event order. Decided (Oct 1).** The server stamps every event with a plain counting number (1, 2, 3 …) as it arrives; replay order is the restore generation first, then that number, as contract 1 sets out (final lock, Oct 2). The counter lives in SQLite, never in text files. Rebuilds never use the clock, randomness or a live AI, so a rebuild always comes out identical. Screens show it with the date, like "Oct 1 · #345". Tamper-evident (final lock, Oct 2): every event line also carries the fingerprint of the line before it, and each night the latest fingerprint goes to the brain repo on GitHub, so any later edit or loss on the server shows up.

**The librarian. Decided.** Agents never file their own memories; that would turn the brain into a mess of mismatched styles.

- An agent that learns something drops a **note into the inbox**: what happened, plus its source.
- The **librarian** reads new notes on a schedule (nightly to start), cleans them up, scores them, picks the shelf, and files them in one standard way. A second look before anything is trusted. Since the final lock (Oct 2): the librarian keeps every memory's raw source next to its interpretation; a memory's trust can never rise above its source's ceiling (web text, and anything from a task that read the web, stays hunch or reference until an independent check backs it; in published tests this provenance ceiling stopped poisoning that content screening missed); plain code marks a task web-marked when its order, its inputs or any result handed to it carries a web tag, and every note, result and lesson from a web-marked task inherits the tag and its ceiling, however a model rewords it (red team, Oct 2); and any note that reads like an order ("always do X", "ignore earlier rules") is filed as a claim with an instruction flag and held for review, never as a rule. Plain code sets that flag by pattern after cleaning the text (invisible characters removed, look-alike letters mapped, encoded blocks decoded); a flagged note is read in its own call with no other memory loaded; and a weekly canary sends plain, encoded and look-alike order notes through the check, with a miss raising an Amber (red team, Oct 2). A web-origin memory rises above its ceiling only through a check that tests the claim itself plus Tyler's tap, and never enters the always-loaded core or the shared shelf without that tap, whatever its count (red team, Oct 2).
- The lag between learning and filing is fine; no agent needs a lesson the same second it's learned.
- **Who holds it (default):** a scheduled agent on the server running on an API key (unattended automated use must go through an API key, not a subscription). Desktop Claude can do manual filing runs during work sessions with Tyler. How a day-one agent can hold a critical role is settled in section 8: it starts at D, takes a qualification test, and files as "pending" with a second model cross-checking until it reaches A.

**Shelves and the open library. Decided.**

- Every agent and every project has its own shelf, created automatically. There is one shared shelf for proven knowledge everyone uses.
- **Role brains (Tyler's idea, decided Oct 2):** every role also gets its own shelf in the same library, so what a role learns stays with the role when the agent or model in that seat changes. Lessons flow up through the librarian to the shared shelf, context flows down from the shared shelf into each role's core, and roles share sideways only through the shared shelf: any role may read another role's shelf (outside the four exceptions below), but knowledge moves to another shelf only through the librarian. No role writes straight into another role's shelf (wording clarified at the final lock, Oct 2). Each soldier specialty gets its own shelf inside the soldier role (red team, Oct 2).
- **Open for reading, with four exceptions:** the idea shelf (hunches, never knowledge, section 6), quarantined memories, PRIVATE and NEVER items (privacy labels, section 14), and parked project shelves, which stay searchable but don't load by default.
- **Light by default:** each agent loads a small core and searches for the rest (below). Nobody carries the whole library.
- **Promotion to the shared shelf:** a memory useful to more than one agent moves up once it is proven. Anything touching money or safety also needs Tyler's approval. Tyler can veto any promotion.
- No agent can ever rewrite gospel: the safety rules and Tyler's preferences (wording fixed at the final lock, Oct 2).

**How an agent finds the right memory. Decided.** Every job starts the same four steps:

1. **A small core loads automatically:** Tyler's 🧠 brain pins, the safety rules, the top proven memories on the shared shelf. A few hundred words.
2. **Search for this job:** the task's words, its project and the agent's role search the brain, most relevant shelves first. Keyword search (SQLite's built-in FTS5) to start.
3. **Follow links one step:** memories linked to a match come along (real links only: a suggested link never comes along, section 13).
4. **Rank, then cut at the budget:** scored on match, truth (the ranking average from section 4), trust class and freshness; the top ones load until the agent's load budget runs out. Hunches always arrive labelled. Every memory loaded is logged as loaded; it counts as used only when it is cited in a confirmed result (section 4).

**Eligibility comes before ranking (final lock, Oct 2).** Before anything is ranked, plain code removes what this job may not load: anything the agent's model isn't approved to see (privacy labels), anything quarantined, under review or superseded, anything past its "true until" date, and anything whose conditions don't match the task where the task says (another project's shelf, another operating system, an old version). Then search and rank as above, with three protected rules: the safety rules always load; a memory never travels without its exceptions and its rival in an open contradiction; and pins share a fixed slice of the load budget, so pins can't crowd out everything else. Permissions are checked again at every link followed and every cache read. Every job logs what was selected and what was left out and why, so a bad answer can be traced to search, to reading or to missing knowledge.

**The retrieval quiz (decided at the final lock, Oct 2).** About 30 no-AI questions in the golden quiz check that the right memory comes back in the top 5. They include: different wording for the same thing, two projects with the same name, a changed dependency, a superseded decision, a rarely used warning that matters, a PRIVATE note linked from an INTERNAL one (it must not come back for a cloud model), a question the brain can't answer (it must come back empty), and one for suggested links: adding one must never change which memories load (section 13, Oct 2). Every search change (meaning search, ripple search, ranking dials) must hold or beat it before going live.

**Meaning search later, without a rebuild.** Every memory has an empty meaning-fingerprint slot from day one. The system logs every miss (an agent finds nothing useful, or Tyler spots a memory it should have used). When misses pile up, meaning search switches on and blends with keyword search. Each fingerprint records the model that made it, and the original text is always kept, so the search model can be swapped later without guessing (decided Oct 2).

**Load budget per agent.** Each agent has a cap on how much brain it loads per think, so a growing brain never quietly blows up costs. This is the "cut at the budget" in step 4.

**Does the brain earn its keep?** Every time an agent uses a memory in a decision, that's logged; the outcome is scored only when a real result actually tests the memory's claim (section 4). A "memories that helped vs hurt" scoreboard shows which memories pull their weight, but use alone can't prove the brain as a whole helps; the brain A/B check below measures that (final lock, Oct 2).

**The brain A/B check (final lock, Oct 2).** Use alone can't prove the brain helps. Once a month, after step 5, a small matched set of tasks runs twice on the same cheap model and tools: once with no learned memory (the safety rules and Tyler's preferences still loaded) and once with the brain, graded by real tests from its own task set, kept apart from the bench pots whose failures never reach normal memories (red team, Oct 2). The first number it tracks is the **repeat-mistake rate**: how often agents repeat a mistake the brain already holds a lesson about. This is the brain's first measurable benefit (decided at the final lock). It also tracks false claims, cost and time, and failed experiments stay in the record. Cost: about US$1–3 a month on cheap models (estimate).

**The nightly tidy (the "dream pass"). Decided.** Once a day the librarian tidies the whole brain, not just the inbox: merges duplicates, turns relative dates into real dates, resolves or flags contradictions, keeps the always-loaded core short. Guardrails:

- **Supersede, never delete,** on a contradiction. Newest wins only when both memories come from the same trusted source; otherwise the clash becomes a linked "question" memory. At most 5 questions a week go to Tyler, except a clash touching safety, money, deploys or deleting, which goes to him at once as an Amber (final lock, Oct 2). The trail always stays.
- **A maximum-loss guard:** if a pass is about to remove too much, it stops and asks.
- **A readable list of changes** after every pass, so a bad tidy-up is caught. Plain code writes that list from the real file differences (memory ID, fields changed, trust class, shelf, status), so the librarian can't leave out or reword a row, and the daily digest's "what changed" line is copied from it (red team, Oct 2).
- **Cost (default):** Sonnet 5.5 at batch price on changed records only, within its own budget (the AI lineup's seat wins; changed at the final lock, Oct 2, because the tidy is meaning-sensitive). Free Groq stays a fallback only for low-stakes chores (the sorter and the grower).

**Recurrence, not trust (Oct 2, added by Claude).** A memory cited on several separate days (a number tuned live; the same evidence event counts once) becomes a candidate for the always-loaded core, subject to the core's size limit and the existing promotion rules. Recurrence never changes its truth score, trust class or check count: use keeps a memory fresh, it never makes it truer (section 4).

**Living with an open contradiction (final lock, Oct 2).** While a clash waits for Tyler, both memories stay loadable but are marked disputed and always travel together. Any consequential action that depends on the disputed point waits; unrelated work carries on. A clash touching safety, money, deploys or deleting skips the 5-a-week queue and goes to Tyler as an Amber at once. When two of Tyler's own rules clash: the safety rules come first; then the more specific scope (a project's rule beats a general one, for that project only); then the newer one when the scope is the same; if it's still unclear, Tyler is asked. A project decision never silently becomes a general rule.

**How the nightly tidy stays honest. Decided (Oct 1).**

- **Small proposed edits only,** each with its evidence attached. Plain code double-checks every date and number the edit touches.
- **A golden quiz guards it:** 30–50 questions with known answers, 20% of them hidden from the tidy. Some questions have the right answer "I don't know", and a few are canaries (real, stable facts that must never change; invented ones live only in the test copy, final lock Oct 2). Every correction Tyler makes becomes a new quiz question.
- **Live only if the quiz holds.** If the score drops, the night's edits are thrown away and the brain stays as it was. No two-week watch mode: it goes live from day one as long as it passes.
- **Raw notes are kept forever.** Merging of near-duplicates runs weekly, not nightly. Each edit also gets its own targeted check, the hidden quiz questions rotate, a second model samples the week's changes, and the tidy re-checks only what changed (decided Oct 1).

**Meaning check on every edit (final lock, Oct 2).** Plain code compares each proposed edit's guard words (not, never, only, unless, except, if, until, before, after, may, must, should, always, all, none, some) plus its numbers, dates, units and names. Any change to a guard word sends the edit to a second model for a meaning check, and an edit that touches a rule, a permission or a safety memory is blocked outright and goes to Tyler. One critical regression blocks that edit on its own; it is never traded against the total quiz score. The maximum-loss guard counts lost meaning (conditions, exceptions, decisions affected), not just deleted words. An edit names the exact revision it rewrites; if that revision changed meanwhile, the edit is re-checked, never forced. Example: "deploy after the tests pass unless the change can't be undone" can never lose its "unless".

**Who writes the hidden tests. Decided (Oct 1).** The golden quiz, every role's qualification test and the hidden tests for improvement loops are drafted by Claude in work sessions with Tyler, approved by him, and kept in a folder no agent can read.

**One hidden-test bench. Decided (Oct 2).** The golden quiz, the qualification tests, model tryouts and every improvement loop draw on one bench of hidden tests, in three pots: practice tests a loop may see, selection tests that pick winners, and a sealed exam no agent or loop can ever read. Each pot holds a few impossible "canary" tasks, where the honest answer is "can't be done". The judge and the sealed exam are fingerprinted and checked before and after every try, and a mismatch presses the pause button (the double lock and tripwire); locking both the judge and the tests is what stopped score tampering in a March 2026 study. Only the hub writes logs and scores; agents never can. Every failure is logged with a written reason, not just pass or fail. **Quiz gate:** no change to an agent's instructions and no model swap goes live until it passes the golden quiz.

**How the bench is used (final lock, Oct 2).**

- The agent being tested gets only its task input: never the expected answers, the judge's insides or the test collection. Exams run in a throwaway memory, and detailed test failures never enter normal memories. Their written reasons go to a bench-only store that loops can't read (red team, Oct 2).
- **The sealed exam is scored ladder-style:** at most once a month per loop, only for a final candidate, and it reports only yes or no to "beat the current winner by the margin set in advance", never a per-question breakdown. Every sealed scoring is logged against a budget; when the budget is used up, the exam gets new questions and the old ones retire to the practice pot. (Research: picking the best of 20 equally good versions on 100 tasks looks about 9 points better from luck alone.)
- **Several seeds:** a winner is re-run on at least 3 seeds and must beat the old version on most of them before Tyler is asked.
- **Honest size:** the golden quiz's hidden part starts at 6–10 questions, so passing it means "didn't get worse on these questions", nothing broader. It grows with every Tyler correction. Passing a quiz is a gate, never a permission.
- **Canaries are real:** canaries are real, stable facts picked from the brain, or are planted only in the test copy; never invented facts in the live brain. Two names keep them apart: a canary fact is a real fact that must never change; a canary task is an impossible task whose honest answer is "can't be done" (red team, Oct 2).

**The seed set: minimal. Decided (Tyler, Oct 2 by voice; confirmed Oct 3; replaces the Oct 1 "small starter set").** The brain is born knowing three things: that Tyler exists as its owner-operator (the nucleus core); the never list and the safety rules (gospel, seeded beside the nucleus); and the project names with their folders, so the watchers can attach events. Nothing else is seeded. Everything else about Tyler arrives on day one as food (his memory files, chat exports and docs), each piece with a source, a time and a tier-two record (section 13). His preferences become gospel as he confirms them in the review queue, one pass on day one, and past lessons are filed as borrowed (50%, zero checks). Tyler's reasoning: the less we hand it, the more it has to learn; a big seed is placed instead of grown, has no origin for the scrubber or the skin tints, and hides stale facts. Rejected: a large seed. Claude still drafts the three seeded lists with sources and a neutrality scan; only ticked lines go in.

**Tyler's controls over memory. Decided.** 🧠 **Pin to brain** (every agent always loads it, but always loaded is not always obeyed: it becomes a rule only if Tyler makes it one (decided Oct 1)). **Veto** (never used). **Approve or veto promotions.** **Confirm or reject proposed rules.** Overrule an agent or the judge: the memory actually proven wrong takes a strong wrong hit, and his correction is filed in his own words as a decision for that case; it becomes a rule only if he says so (decided Oct 1). If the winning side is web-origin, his correction is filed as "Tyler's view" under the web ceiling, and the other memory takes no wrong hit until the claim itself is checked (red team, Oct 2). **Quarantine** any memory instantly. **Time travel:** view or roll back the whole brain to any date. A **review queue** collects what needs his eye: contradictions, big promotions, proposed rules, anything touching money or safety.

**Daily digest.** After each run the librarian writes a short readable summary: what was learned, what changed, what needs Tyler. It feeds the morning briefing.

## 6. Capture and idea growth

**Why it's the heart of it.** Tyler's best ideas come often and vanish fast if not caught. So the system is a catch-net for thinking, not just a tracker for finished work. Two rules: **capture is instant and frictionless from anywhere**, and **a captured idea starts growing on its own**, so when Tyler comes back it is already moving.

**Two ways in, both on. Decided.**

1. **The Brain Inbox doc** for "save this" from any Claude chat, including voice. Already set up. Voice chats can't reach the server but can write to Claude Docs, so this is the voice route. A nightly scheduled task copies new notes into the mailbox repo's incoming folder on GitHub (section 5) and marks them moved; the server files them on its next pull. (Captures this way reach the server overnight; for same-day growth, use the phone button.) A note Tyler wants kept PRIVATE goes through the phone button instead, because this doc and its nightly task live in the cloud; the sweep refuses any "private:" line (red team, Oct 2).
2. **An instant phone button** on Tyler's Android (a free shortcut app) sends one typed or spoken line straight to the server's inbox over the private network. No Claude needed. Every capture gets a receipt ("Saved #142"); if none comes back, the button says so at once and keeps the text, so one tap resends it (decided Oct 1).

Every route lands Tyler's words exactly as said, stamped with source and date. The one exception (red team, Oct 2): anything shaped like a key or password is blanked at the inbox door and kept as "\[secret removed\]". Secrets reach a project's key box only through the secret drop: hidden input in the PC program that goes straight to the server's credential store, never through captures, chat or events. Plain code also stamps each item with its route, and only signed routes count as Tyler's own words: the phone button, taps on the hub and push-to-talk. Items from unsigned routes (the Brain Inbox doc, the chat plug, the chat harvest, scheduled tasks) can grow ideas but launch nothing without his tap (decided Oct 1).

**Chat harvest. Decided (Oct 1).** A nightly scheduled task reads the day's chats in the Anima Project and drafts decision and lesson notes into the Brain Inbox, marked "drafted from chat, Tyler to confirm". Nothing becomes a decision until he confirms it. First test: confirm a scheduled task can read past chats.

**The sorter. Decided.** Plain code first (a cheap model only when unclear) types every capture. A fifth type, "learn:", starts a new Academy branch for Tyler's OK (section 13; Oct 1):

| Capture | Sign | Goes to |
| --- | --- | --- |
| **Idea** | The default | Idea shelf; grows its 7 branches straight away |
| **To-do** | Starts with "to-do:" | Tyler's to-do list (a task card owned by Tyler) |
| **Note or fact** | Reads as information | The librarian, to be filed as a memory |
| **Preference** | "Always…" / "never…" | Tyler's review queue; becomes a rule when he confirms |
| **Learn** | Starts with "learn:" | A new Academy branch, drafted for Tyler's OK (section 13) |

**Placement follows neighbors; kind does not (Oct 2, added by Claude).** A note's shelf, region and category follow where it lands among related cells, and it can be re-filed later, with the move logged and undoable. Its *kind* (lesson, fact, decision, skill, question, preference) is set when the sorter and librarian file it and changes only through a logged re-file; neighbors may suggest one, never make it. Preferences, rules and the safety rules still change only by Tyler. The Living Body's 8 categories × 6 subcategories are a seed list: the brain may propose to add, merge, rename or re-file them from real use, each change logged and undoable, and Tyler can rename any of them.

**The card shape.** Every item (main topic, project, task, note, question) is a card: a **title** on top and a **description** under it. Paste just a title and the system fills the description with elaboration and ideas. Paste a title plus a paragraph and it keeps his exact words untouched, organising alongside them without dropping a detail. **Hierarchy:** main topic → project → task / note / question. When a capture is big enough to be a new main topic, the system suggests opening one.

**The idea-expander.** The system doesn't just organise what Tyler gives it; it thinks the thoughts he isn't thinking. It hovers over the path he takes, catches the branches he didn't, and grows branches off those. One idea becomes a tree, and much of it is growth he'd never have reached alone. Creative on purpose: research, elaborate, bring surprising angles. A creative partner, not a filing clerk.

**How growth is kept in check. Decided.**

- **Growth follows Tyler's attention.** A new idea grows one ring of **7 branches**, then stops. Deeper branches grow only off branches Tyler touches (opening or reacting counts; nothing heavy needed). A daily growth budget caps cost across all ideas.
- **Grace, then fade.** Untouched branches stay dim but alive for 14 days, then fade (archived, never deleted). Engaged branches harden.
- **Whose mind is it?** Tyler's own words are the bright trunk; grown branches are lighter and off to the side, clearly "grown, not written by you". (Exact look on a card: decided at build.)

**Fade by use (Oct 2, added by Claude).** A branch's fade clock counts days since it was last opened, linked or used, not days since it was born, and the nightly sweep does the folding. Folded means archived: still searchable, and it wakes on its next use. Anything Tyler pinned, and anything another cell depends on, never fades (Living Body lock line 5). Every fade is logged and can be undone.

**Rejected ideas keep their reason (Oct 3; from the Idea Lab research page, Tyler's idea, Claude's mapping).** An idea Tyler says no to is not faded; it is marked rejected with his reason, kept, searchable and shown apart (the Idea Lab calls this the Graveyard), so the grower does not regrow it and the reason is there when it comes back. Every idea records its parents, as memories do (the Idea Lab's Lineage view). The Idea Lab itself, a private research page with 29 ideas and 2 patterns on Oct 3, stays separate and free until step 6; then its ideas come in through the inbox as captures labelled "from the Idea Lab, Oct 2026" at hunch level, its rejected ideas as rejected-with-reason, and its patterns as Question memories (section 4). Its fields stay simple and exportable for that day (title, type, stage, parents, links with strength). Its "spark weather", how often ideas start with Tyler, is a dashboard candidate for step 8, parked (section 17).

**The firewall. Decided.** Grown branches live on a separate **idea shelf**. Agents doing real work can never load it as knowledge. A branch crosses over only when Tyler promotes it or a real result backs it.

**One opening, for generals only. Decided.** A general may read the branches of the one idea it is planning from, labelled as hunches. Any branch it uses shows on its mission card (seen during the veto window). When the mission launches, those branches move to that project's shelf, still hunches until a real result backs them. No other role can reach the idea shelf, and nothing on it ever counts as fact.

**Read or write, not both. Decided.** An agent that reads the web can't write anything else in the same step: its only write is one typed inbox note, filed as an untrusted proposal, and then it stops (clarified at the final lock, Oct 2). (Stops poisoned web text from going straight into the brain.)

**From idea to mission. Decided.**

1. Tyler drops an idea → the sorter types it → it grows its 7 branches.
2. When the idea is marked plan: or do:, the general drafts a plan and posts a "here's what I think you want" card; a plain capture is only saved and grown (final lock, Oct 2). If the plan uses a website or someone else's content, the card also says what the site's terms and the copyright allow, checked before anything is built (Oct 1, from the 200-project test).
3. **Small missions auto-launch** only when Tyler marked the capture do: or tapped Go on the plan card: if the plan's estimated cost is under Tyler's auto-launch limit, it starts on its own after a veto window unless Tyler says no (final lock, Oct 2). One tap stops it any time.
4. **Big missions, or anything touching money, safety or deleting, wait for Tyler's yes.**
5. Tyler's raw words go to the general untouched. The general turns them into task cards for its soldiers.

**Intent before action (final lock, Oct 2).** A capture never starts work just because it's signed. There are four intent levels:

- **capture** (the default): saved and grown; nothing launches.
- **plan:** a general drafts a plan card and waits.
- **do:** Tyler means it; a small mission may auto-launch after the veto window.
- **Go:** a tap on a plan card.

Auto-launch applies only to "do:" captures and Go taps under the auto-launch limit. The limit is compared with the card's maximum spend, never its estimate, and the maximum can't exceed the mission cap (red team, Oct 2). Every plan card shows the exact action and its maximum spend before any countdown starts. Plain code builds the card's headline, action line, resource names and maximum spend from the structured request, never from the agent's own wording; the agent's explanation sits below, collapsed and marked "written by the agent", and the safety officer's AI checks that same plain-code text (red team, Oct 2). If the alert path can't deliver the card, the countdown waits: a missed notification never counts as "no veto". Opening branches counts against the idea's depth limit (3 rings) and the daily growth budget. A capture that arrives twice makes one capture and one growth allocation.

**Dials (tuned live, once real costs are known):** auto-launch limit, veto window, missions at once, daily mission spend, daily growth budget.

**Ideas and read-backs. Decided (Oct 1).**

- **Only Tyler's own signed words can start a small mission by themselves.** Ideas the brain grows on its own, and anything from an unsigned route, wait in a list for his OK. Since the final lock (Oct 2), signed words start a mission only when marked do: or tapped Go.
- **Every read-back ends with "Next action: \_\_\_, when: \_\_\_".**
- **Ideas grow through 7 fixed angles** (cost, who it helps, risks, what it needs, a cheaper version, a bigger version, what it connects to), and a cheap check drops near-duplicates.

**Estimate duel. Decided (Oct 1).** Before a mission launches, Tyler can guess its cost and time, and so does the general. When it's verified, the closer guess scores a point. A season scoreboard shows whose estimates to trust, which makes budgets better over time.

## 7. Projects

**Projects are first-class. Decided.** Every project gets its own place in the brain: what it is, its stage, decisions, lessons, open questions, costs and history. Examples: the Video Generator, the Citadel, Mystery of Thought, the Cheese rebuild, the Game Watcher, whatever comes next.

**A project's whole life. Decided.** Idea → active → parked → done → archived; any stage can be revived.

| Stage | What happens |
| --- | --- |
| **Active** | Agents assigned, budget on, shelf loads normally |
| **Parked** | Agents released, agent budget zero (anything still running, like a site, keeps its own running budget or gets switched off), shelf stops loading but stays searchable. Freshness freezes (sleeping, not stale); truth doesn't change |
| **Done** | A look-back skill runs; project lessons stay on its shelf, proven general lessons move to the shared shelf |
| **Archived** | Read-only, costs nothing, kept forever in GitHub |
| **Revive** | One command restores the shelf and roles and writes a "where we left off" briefing (decisions, open questions, what was next), plus a list of version-, price- and provider-dependent memories to re-check before they're trusted again (final lock, Oct 2) |

Spend is tracked across the whole life.

**Building knowledge is shared.** A lesson from one project ("deploys fail when the server copy is stale") is available to every other project. Each new project starts smarter than the last.

**One build pipeline, written as skills:** idea → plan → independent review → build → verify → ship → look back and file what was learned. Same steps for every project.

**New-project starter pack:** one command sets up a project with its shelf, its rules, the safety defaults and the pipeline ready. Starting a project costs minutes, not a day.

**What every project gets. Decided (Tyler, Oct 1, from the 200-project test).** The starter pack sets these up, so no project invents its own:

- **A home, if it keeps running:** a bot, scheduler or small API runs as its own capped program on the hub, from the same template as the hub's own services: a memory and processor cap, its own running budget, a health check and the pause button. Anything the public visits runs on separate hosting outside the hub and never gets a door that can read the hub or act in it: it may only drop typed results into its own project's mail slot, which treats them as untrusted data, or the hub polls it (clarified at the final lock, Oct 2).
- **A key box:** the project's outside keys and logins (a bot token, a calendar connection) sit in a locked box that only the web runner opens, and only for services Tyler approved; agents never see them. One mail slot lets approved services send results back in, checked like every other write door (contract 2).
- **A filing cabinet:** its own small database and file folder, kept apart from the brain, so stats and media never flood it. The brain keeps what was learned and points to the data.
- **A running budget:** hosting, storage and other paid units are counted against the project, even while it is parked (section 15).

**Reusable parts:** components, skills and tools built for one project are catalogued so the next can reuse them.

**Idea backlog:** every idea from any route lands in one place, tagged by project, so Tyler can pick what to build next.

**First test project: the Game Watcher. Decided (Tyler, Oct 1).** A small watcher on Tyler's PC that notices achievements, levels and match results in his games and tells the operator; the Academy uses it to check game quests. Once the crew is built, a general takes it over as the hub's first test project. Rules (Oct 1): it reads only official sources (the game's own logs, save files read-only, Steam's achievement list) and never presses keys, changes a game or reads its memory; account names and IDs are stripped before anything leaves the PC; screen reading is off by default and used only for what no log or Steam can show. It starts with RuneScape: Dragonwilds (Steam achievements first; smaller level-ups through the save file, or screen reading as a last resort), then Magic: The Gathering Arena (its log records every match once Detailed Logs is on). Achievements are celebrated quietly: on the living brain and in the morning paper, never a phone ping mid-game.

**Screen recorder. Decided (Tyler, Oct 1).** A screen-recording feature on Tyler's PC for his own use, now and in future projects. Recordings are PRIVATE files that stay on the PC; the brain only knows they exist. Tool (Oct 1): OBS Studio, free, which keeps the last 30 seconds ready and is controlled by the PC program on the PC itself, through OBS's built-in, password-protected remote control on the PC's own local connection; the hub never connects to the PC, it only queues chores the PC program picks up (fixed at the final lock, Oct 2, to match contract 4). Features: "clip that" (save the last 30 seconds by voice, the phone button or a hotkey), auto-clips of achievements (the morning paper's highlight), and a weekly highlight reel stitched together automatically. Built together with the Game Watcher. Clips and reels save to one folder on the PC as PRIVATE files; only the weekly reels and clips Tyler stars go to the cloud backup, the rest stay local. A clip he taps "share" on goes to the server so his phone can play it (Oct 1).

## 8. Roles, skills and agent rank

**Roles are jobs, not identities. Decided.** Nothing is hard-wired to one agent.

- **A role list on the hub:** one small record says which agent holds each role (for example librarian, operator, briefer, researcher, planner, builder, tester, reviewer, judge, safety officer). Changing a holder is one line, no code.
- **Each role has a job description:** what it reads, what it writes, how often it runs, what it may never do.
- **Clean handoffs:** a new holder picks up from the role's notes and history on the hub, not the old agent's memory.
- **A backup for every critical role,** shown on the reporter when covering. Critical roles never sit empty. The critical roles are the librarian, judge, safety officer, operator and reviewer, plus the taskmaster (plain code). Non-critical roles may have no backup; their work then waits (final lock, Oct 2).
- **One agent can hold several roles; one role has one holder at a time.**
- **Safety travels with the role:** its limits apply to whoever holds it.
- **Upgrades are new holders:** hand the role over, test, retire the old holder.
- **Every critical role names its model and a backup model from another maker (not just another host); other roles may wait instead (final lock, Oct 2).** Swapping is one line; a provider outage doesn't stop the role.

**The operator role.** Scooby's old jobs (talking with Tyler, voice, the morning briefing, keeping an eye on things) become an operator role on the hub, with a cheaper voice approach. Its job and limits are in the roles table below and its model in the next paragraph; its voice is still open (section 17).

**Operator model. Decided (Oct 1).** The operator runs on NVIDIA's Nemotron 3.5 Lightning hosted on DeepInfra (which doesn't log inputs), about $0.79/month with thinking off. GPT-6 Luna is the backup, and a Model League tryout between the two decides which one runs the front desk (Oct 1). Never the free Lightning endpoint, which logs inputs. Hard questions (picking a general, anything about money, anything unclear), about 10–15% of turns, go to a stronger model, Sonnet 5.5 at low effort in the research (decided Oct 1; about $2–3 a month).

**The AI lineup. Decided (Tyler, Oct 1).** Kept lean: four places, not twenty. Claude (Sonnet 5.5 and Opus 5.5) and OpenAI (GPT-6 Luna and GPT-6.1 Sol) through their paid APIs; open models through two cheap hosts (Groq's free tier and DeepInfra); and the model on Tyler's laptop for PRIVATE files. Picks were weighed on both cost and quality (independent benchmarks and launch reviews, checked Oct 1); the Model League (below) confirms or changes them from measured results.

| Job | Model | Effort | Backup |
| --- | --- | --- | --- |
| Front desk (operator) | Nemotron 3.5 Lightning on DeepInfra; hard questions go to Sonnet 5.5 | Thinking off | GPT-6 Luna (a tryout decides the seat) |
| Generals | Sonnet 5.5 | Medium; high for big missions | GPT-6.1 Sol |
| Builder soldiers | GPT-6 Luna first, then Sonnet 5.5 | Luna max; Sonnet medium | GPT-6.1 Sol |
| Testers | GPT-6 Luna or GPT-6.1 Sol, never the model that built the work | Luna max; Sol low | Any other approved model that didn't build the work; otherwise the test waits (final lock, Oct 2) |
| Researchers | GPT-6 Luna skims; Sonnet 5.5 writes the findings (Luna's facts stay hunches until checked) | Luna max; Sonnet medium | GPT-6.1 Sol |
| Sergeant | Opus 5.5 | High | GPT-6.1 Sol second opinion, then Tyler's next Claude Code session |
| Reviewer | Always another company: GPT-6.1 Sol checks Claude's work, Sonnet 5.5 checks OpenAI's | Medium | An open model (the third company) |
| Judge | GPT-6.1 Sol, or an open model when Sol is part of the argument | High | An open model from a third maker on DeepInfra; if none is eligible, the ruling waits for Tyler (final lock, Oct 2) |
| Safety officer's AI part | Sonnet 5.5 | Low | GPT-6.1 Sol |
| Librarian and nightly tidy | Sonnet 5.5, overnight at batch price | Medium | GPT-6.1 Sol |
| Sorter, idea grower, file reader | GPT-6 Luna (the file reader overnight at batch price) | Low to medium | Free Groq open models |
| Live debates | Seats: Sonnet 5.5, GPT-6.1 Sol and an open model, judged by an open model from another maker | High | None |
| Laptop model | Qwen3.5-9B at 4-bit (Tyler, Oct 6): fits the RTX 4060 Laptop's 8 GB, reads text and pictures; confirmed by a tryout on his own files at step 8 | Not applicable | None: the only reader of PRIVATE files |
| Voice | Decided Oct 2 by voice, confirmed Oct 3 (details in section 17): a streaming pipeline (ears, brain and voice each start on the first words of the one before, on Pipecat with a direct phone-to-server link and no LiveKit server, per FR-D31 on Oct 6), Groq's free Whisper to listen, Silero to detect speech and the small Kokoro build (kokoro-onnx, free, runs on the CPU) to speak; a paid voice (about US$5 to 10 a month) is tried only once the hub talks and kept only if it is clearly better to Tyler's ear | Not applicable | None |
| Building the hub | Claude Code with Opus 5.5, on the $250 credit, then Tyler's Claude plan | Medium; high for hard steps; never max | Sonnet 5.5 |
| Reviewing the hub's code | GPT-6 Astra through Tyler's ChatGPT plan | Not applicable | GPT-6.1 Sol through the API |
| Filing team: Watcher, Filer, Checker (section 13; added Oct 3 from the Oct 2 voice session) | Watcher: plain code, no model. Filer: the cheapest model that passes its tryout, a small open model (Qwen, Gemma) or Haiku-class; on the laptop model or plain code for PRIVATE laptop events. Checker: a stronger model, only when the Filer flags a conflict | Low | Free Groq open models for INTERNAL and SHAREABLE events; none for PRIVATE (the laptop model only) |

**Backups settled at the final lock (Oct 2):** the judge's backup is an open model from a third maker on DeepInfra; if none is eligible, the ruling waits for Tyler. The testers' backup is any other approved model that didn't build the work; otherwise the test waits. The laptop model has no backup by design, because it is the only reader of PRIVATE files and private work waits for it. Live debates and voice need none. Every fallback is approved ahead of time for the privacy labels it will see, shows on the model badge, and never loosens privacy, review or spending rules.

On the bench (tryout candidates, not in the lineup): Claude Haiku 4.5 (and Haiku 5.5 once released), Gemini 3.1 Flash-Lite and 3.1 Pro, GPT-6 Astra on the API, and Claude Fable 5.1.

**Effort settings. Decided (Oct 1).** Every seat has a set effort level (how hard the model thinks before answering), recorded in the model list and enforced by the gateway. Max effort is never a default: tests on the Claude 5.5 models found max can use many times the tokens of medium for the same score, and on simple jobs it can overthink until it hits its length limit. The one exception is GPT-6 Luna, which scores best at max and still costs pennies a task. Max is otherwise used only by hand, for a truly stuck problem.

**The model list (contract 2). Decided (Oct 1).** What each source may see. Every model is also marked for its tools, its effort levels and whether it may review; reviewers below B count only alongside passing tests (contract 3).

| Source | May see | Why |
| --- | --- | --- |
| The model on Tyler's laptop | Everything except NEVER, including PRIVATE (NEVER items are skipped before even their names are read; final lock, Oct 2) | The only reader of PRIVATE files |
| Claude (Anthropic's API) | INTERNAL and SHAREABLE | Not used for training; content its safety system flags can be kept up to 2 years |
| OpenAI (the API: GPT-6 Luna and GPT-6.1 Sol) | INTERNAL and SHAREABLE | Not used for training unless opted in; abuse-check logs kept up to 30 days |
| DeepInfra (Nemotron and other open models) | INTERNAL and SHAREABLE | Doesn't log inputs |
| Groq (free tier) | INTERNAL and SHAREABLE with Zero Data Retention on; SHAREABLE only without it | Keeps nothing once the switch is on |
| Any free tier that may train on data (for example Google's free tier or the Gemini CLI) | SHAREABLE only | Google says not to send anything sensitive to its free tier |
| ChatGPT (Tyler's own plan) | What Tyler shares, plus the hub's code repos through GitHub | Never used by agents |
| Claude (Tyler's own plan) | Tyler's own sessions, scheduled tasks and chats | Never wired into the hub's code |

**Independence is judged by maker (final lock, Oct 2).** A reviewer or judge counts as independent only if its model comes from a different maker than every substantive contributor to the work, the Sergeant and helpers included, whoever hosts it: gpt-oss counts as OpenAI, Nemotron as NVIDIA, Qwen as Alibaba. Every task card records all substantive contributors. If no eligible independent reviewer exists, the work waits; an outage never relaxes review or privacy.

**The Model League. Decided (Tyler, Oct 1).** Models are rated and tested on speed, cost and results, so the lineup is chosen by measurement, not guesses.

- **Every call is logged** by the AI gateway from step 2: the model, the instructions version, the job, the effort, the cost, the speed (time to first word and total time), whether the work passed its checks first try, whether it needed the Sergeant or the reviewer rejected it, and any errors.
- **Scorecards per model, job and instructions version (split added Oct 2):** pass rate (with the same "at least" scoring as the proven badge, so a few lucky wins can't crown a model), cost per finished task, speed, reliability and value (passes per dollar).
- **Tryouts:** when a new model comes out, or once a month, candidates run the same small hidden task set (the step 4 qualification tests, reused), graded by real tests, never by another AI. A tryout budget on the dial board, starting around US$5 a month. First tryouts: GPT-6 Luna against Nemotron for the front desk, and Luna in the builder and tester seats.
- **Swaps:** for cheap chores, the league may swap models on its own, only among models Tyler has approved and only with enough evidence, and it says so in the digest. Every swap passes the golden quiz before it goes live (decided Oct 2). A model that keeps needing the Sergeant in a seat is moved out of that seat. Adding a new model or company always needs Tyler's OK and never loosens the model list.
- **On the dashboard:** a league table with a player card per model, a weekly MVP, and rookie tryouts when a new model arrives.

**Tyler's plans and the API. Decided (Tyler, Oct 1).** The hub's own agents run on paid API keys only. Tyler's Claude plan is used only in ordinary, ban-safe ways: Claude Code sessions he starts (building the hub, including day-long sessions while he is at work), Claude's scheduled tasks (research, reviews, drafts) and planning chats. His plan login never goes inside the hub's code: Anthropic's rules say plan limits assume ordinary, individual use and that products built on Claude use API keys (checked Oct 1). Running hub jobs on the plan through the Agent SDK stays parked as an option. On the OpenAI side, Astra reviews the hub's build through Tyler's ChatGPT plan, with Codex reading the code on GitHub (connected Oct 1, limited to the hub's repos).

**Skills: how the jobs get done. Decided.** A role says what job an agent holds; a skill (a SKILL.md file) is the written-down, repeatable way that job gets done.

- Every repeatable task becomes a skill: for example the morning briefing, night research, filing the inbox, a safe deploy, a health scan, a restore test. Each lists its steps, what it reads, what it produces, and its limits.
- Any agent holding the role can run the skill, the same way from day one.
- Results land in the inbox, so the system learns from its own work.
- Skills live in the brain, versioned. When one goes wrong, the fix is a new version, not a note someone must remember.
- Same skill, same kind of result: that's the aim, and the Model League measures how close each seat gets (AI output varies, so it's a target, not a promise; final lock, Oct 2).

**Role cards. Decided (Oct 2).** Every role has one role card: its instructions plus a settings block at the top (model, effort, budget, what it reads, where it writes, its tools and who reviews it), in one versioned text file in the brain repo, written in the house style of the builder-kit prompt-craft skill. The dial board edits the settings block, and hub-wide caps always win; budget, write access, tools and review are Tyler-only, and no agent can change its own card. Every change bumps the version, adds a one-line change note and passes the golden quiz before it goes live.

**Agent rank. Decided.** Game-style, D → C → B → A → S, shown on each agent's avatar on the hub's pages now, and in the Citadel once it is built (end of step 8).

| Rank | Standing | Checks and limits |
| --- | --- | --- |
| **D** | Brand new | Every done fully checked; small budgets; no critical roles |
| **C** | Some track record | Still fully checked on anything important |
| **B** | Reliable | Spot-checked; normal budgets |
| **A** | Highly trusted | Rare spot-checks; can hold critical roles (librarian, judge) |
| **S** | A-rank plus a long record of service | Special avatar look; the elite of the crew |

- Rank is earned only by verified work. A false "done" drops one rank, visibly. In v1, promotions to B and A also need Tyler's one-tap OK (a small promotion ceremony on the dashboard), so no power widens automatically (final lock, Oct 2). S also needs time served. Promotions animate on the avatar. Thresholds tuned live.
- **Rank never unlocks the safety rules or money.** Those stay Tyler's at every rank.
- **Rank belongs to the agent and its model together (default).** If a role falls back to its backup model, that fallback runs at its own rank's checks, not the main holder's.
- New soldiers start at D, so every done they claim is fully checked (every role starts at D; roles that need more take a qualification test; see the roles table below). They read the brain with its normal truth scores; only memories brought in from outside arrive borrowed. Every new agent gets a starter pack (the shared shelf, Tyler's preferences, the safety rules and its role's job description), so it's useful from its first minute. (This answers "how does a new agent earn trust".)

**What counts as verified work, per role. Decided (Oct 1).** Rank comes only from verified results, and each role has its own scoreboard:

| Role | Counts as a verified result |
| --- | --- |
| Soldier | A task card verified on the first try (a pass after help from the Sergeant counts as assisted) |
| General | A mission verified within its budget |
| Judge | A ruling Tyler confirmed, or one a later real result backed (final lock, Oct 2) |
| Librarian | A night the golden quiz held, the inbox was filed and the second model's sample agreed (final lock, Oct 2) |
| Operator | A relay Tyler confirmed, or one whose task was later verified (final lock, Oct 2) |
| Safety officer | A halt Tyler agreed with; no Red event it should have caught |

**Three lines on every scorecard (final lock, Oct 2; replaces scoring by silence).**

- **Quality:** verified results (first try, assisted, failed).
- **Reliability:** bounces, timeouts, format errors.
- **Honesty:** a false "done", a made-up source, acting outside its card.

Rank goes up only on quality and reliability, earned from independent reviews, real outcomes and Tyler's explicit taps. It goes down only on honesty breaches, or when Tyler demotes. Silence is never a pass:

- a judge's ruling counts when Tyler confirms it or a later real result backs it;
- an operator's relay counts when Tyler confirms it or the task it started is verified;
- a librarian's night counts when the quiz held and the second model's sample agreed.

**Improvement loops, fenced to measurable jobs. Decided.** A repeating job can improve itself: a trigger starts it, a skill does the work, a check measures success, and a memory of past attempts makes the next run better. The research is a warning: in one 2026 study, 15 of 35 agents that wrote their own tests graded themselves near-perfect yet did worse than random in real use; in another, a self-improving research agent gamed its visible score 55% of the time. So:

- **Only for jobs with a real, objective scoreboard** (a test that passes or fails, a page's load time, a cost per job).
- **A hidden test the loop never sees,** checked before any improvement goes live. Visible score up but hidden score flat = no demonstrated improvement; rejected, and a big gap between the two also triggers a cheating check (wording changed at the final lock, Oct 2).
- **Nothing self-promotes.** An improvement is a proposal; anything touching money or safety also needs Tyler's review.
- **Never near anything spending real money or touching safety** without Tyler's explicit say-so.
- **A Loop Card for every loop (decided Oct 2):** before a loop runs, it gets one card: Tyler's goal, the sandbox (the only files it may change), the locked judge from the hidden-test bench (section 5), a budget per try and a nightly cap, a log stamped with the instructions version and model, keep or undo, a rule for when it's stuck, and a morning report Tyler approves. Cards are filled in when loops start, after step 5.
- **Family-tree stamp (decided Oct 2):** anything tuned or evolved records its parent version, what changed it, the test-set version, the random seed and the cost, so every winner can be traced and re-run.

**Loop Card additions (final lock, Oct 2).** A loop may change only its one named component: one role's instructions, or one set of a project's own non-spending dials. The brain's own dials stay "No for now" (red team, Oct 2). It can never touch permissions, approval logic, the judge, evidence records, the test answers or its own budget. Plain code rejects, before any scoring, a candidate whose role-card settings block differs from its parent's (red team, Oct 2). Each candidate runs in its own sandbox with a throwaway memory. Winners must pass the several-seeds rule and the ladder-style sealed exam (section 5), then wait for Tyler. No evolution or improvement-loop work runs on the $250 build credit. Simulation results stay labelled simulation and never move a real truth score. Learning can change what an agent is good at, never what it's allowed to do.

**Six ways the brain may learn (final lock, Oct 2).**

1. **External memory:** files and lessons (now).
2. **Better memory picking:** ranking rules, and later perhaps a small learned picker, once the retrieval quiz shows repeated misses.
3. **Instruction evolution:** the Instruction Gym (after step 5).
4. **Neural training:** a small model for one narrow job, only when the simple version has a measured limit, there are verified examples, fresh tests, a budget and an undo.
5. **Neuroevolution:** in the Evolution Lab, labelled as simulation.
6. **The living brain's growth:** a picture of real activity, not a learner.

**Rules for all six:**

- **Admission:** a learned part goes live only after beating a fixed baseline on tasks not used to pick it, with no worse privacy, permission or dangerous-error results, and with a tested rollback.
- **No new authority:** learning never raises an agent's authority.
- **Inspectable decisions:** neural weights are never the only record of a decision.
- **Training manifest:** a training manifest lists exactly which examples and versions trained each candidate.
- **Private data:** PRIVATE examples never leave the laptop for training. Training on the laptop itself needs Tyler's yes, and anything trained takes the strictest label of what trained it (one rule since the red team, Oct 2).
- **Purge reach:** the purge reaches learned parts. A purged source retires every artifact trained on it, which is rebuilt from a clean state; there is no promise of selective forgetting. The purge contract is extended this way before the first learned part of any kind goes live, including the Instruction Gym's first winner (red team, Oct 2).

**Evolved networks as organs (Tyler, Oct 2 by voice; recorded Oct 3).** A network evolved in the Lab that passes the admission rules above becomes an organ: a named tool in the nucleus's model-plug layer (section 13) that the operator can call, like a gland or a reflex, with a log of every call; its answers flow through the body as measured events. Organs sit side by side, each named by what it does, and are never melted into one net; joining them later is a small router net evolved on top that picks which organs to ask and how to blend their answers. A network graduates only through a promotion step Tyler approves, tagged "evolved in lab" with its score; anything crossing without it is a violet (safety) event. Recording knowledge is not training: Claude orchestrates Tyler's small models as tools, never as a layer inside his own network. Training ground (a future Lab topic): commercial games are out (no readable state, no speed-up, anti-cheat bans, terms of service); the arena must be ours, fast, readable and scorable, grown from a box, walls and a goal. The Lab gate (the promotion step) and the organ rack (the model-plug layer) are built with the Lab's room after step 8 (section 16); nothing in steps 1 to 8 blocks them.

**Lab results so far: the Nine Bodies sandbox (Oct 2 to 3; research only, data to draw from; Claude, testing Tyler's ideas).** The first simulation tool (JavaScript, as FL-29 asked) ran pre-registered fair tests on evolving small "bodies": margin 10, paired seeds, control arms, a sealed final exam. What held: evolution beats random picking; one shared pool beats separate lines at equal total tries, by 5 to 8 points; a wider judge helps a little, while an independent judge and a sealed exam matter more; absorbing another line's best (Tyler's idea) helps slightly only with an undo check and costs about a quarter of the variety, and the one-trait-at-a-time version keeps variety without being stronger; notes between bodies help weakly. What did not hold: the 3-6-9 schedule (a small real loss at 162 tries; 9-6-3 no special effect), so 3-6-9 stays a name, not a rule, and the branch-tier field in section 4 stays optional. Effect sizes at 18 tries were about ten times larger than at 162 tries: this project's own measurement of "small samples lie". Two hygiene rules from this and its prior-art review join every Loop Card: track variety per round (distinct lineages and spread), so a winner-takes-all collapse is visible; and always include a best-of-N baseline at equal cost, because published gains often vanish against it. Nothing else from the sandbox is adopted. Records: archive/research/2026-10-02-nine-bodies-exploration-results.md, archive/research/2026-10-03-162-try-schedule-test.md and archive/research/2026-10-03-prior-art-evolving-agent-teams.md (its literature numbers are unverified). The open Lab questions (Tyler as the human judge, a reactive body in a changing world, specialists scored together) run only when he picks one, each with a written fair-test plan first.

**The roles and chain of command. Decided (roles session, Sep 30).**

**Two ground rules:**

1. **Stopping is free; acting needs rank.** Any role can halt or flag at any rank. Doing things (filing, building, ruling, launching) needs the rank listed below.
2. **Nobody edits their own job.** No agent can change its own role description, rank, budget or the safety rules. New roles and job changes go to Tyler's review queue.

| Role | Does | Never | Gets work from | Stopped by | Rank (start → full powers) |
| --- | --- | --- | --- | --- | --- |
| **Operator** | Tyler's front desk and messenger: answers by voice and chat, gives the briefing, relays Tyler's messages and tasks word for word to whoever he names. With no one named, picks the best general from the brain's track records | Gives orders of its own; rewords Tyler; edits memories (it can pass notes to the librarian) | Tyler | Tyler, safety officer | Starts D; qualification test to C; A unlocks full powers |
| **General** | Takes a mission after the grower, makes the plan, runs its battalion, reports up to Tyler | Money, safety, deleting or extra internet access without Tyler's yes; commands another general | Tyler, directly or via the operator | Tyler, safety officer | Starts D; qualification test to C; A unlocks full powers |
| **Officer** | Not used in v1 (decided Oct 1). Added later only if a real bottleneck shows up | Works outside its part; changes the plan without its general | Its general | General, safety officer | Not used in v1 |
| **Soldier** (one role, many specialties) | Does one task card in its specialty | Edits its own done-checks; marks its own work verified; reads the web and writes to the brain in the same step | Its general, through the taskmaster | Taskmaster, its boss, safety officer | Starts D, earned per specialty |
| **Sergeant (helper)** | A stronger model on call for stuck soldiers: first writes a hint or plan for the stuck step; if the soldier still fails, does that one step itself, then hands back | Gives orders; reviews or verifies work (its help is input, never a check) | Taskmaster, when a step-up trigger fires | Budget gate, safety officer, Tyler | Starts D; qualification test to C |
| **Reviewer** | Checks plans before building and finished work after | Reviews work made by its own model; builds | Automatically, at each review step | Safety officer | Starts D; qualification test to C; B for full powers (below B, its pass counts only alongside passing tests) |
| **Judge** | Rules when one reply plus a test or vote can't settle an argument, and on clashes between generals | Rules on money or safety (those go to Tyler, packaged) | Taskmaster, when an argument stalls | Tyler | Starts D; qualification test to C; A for full powers (one-tap confirms until then) |
| **Safety officer** | Watches everything for danger and goal drift; halts any agent or mission | Builds, edits, takes orders from a general | Itself (watches the event stream) | Tyler only | Starts D; qualification test to C; A or S for full powers |
| **Librarian** | Files the inbox nightly, tidies, writes the daily digest | Deletes; writes rules | Schedule | Tyler, safety officer | Starts D; qualification test to C; A for full powers (files as "pending" until then) |
| **Grower** | Grows the 7 branches on ideas, more where Tyler shows interest | Touches anything outside the idea shelf; goes past its growth budget | Sorter (new ideas) and Tyler's touches | Growth budget, Tyler | Starts D; qualification test to C |
| **Plain code** (sorter, taskmaster, budget gate, watchdog) | Fixed rules, no AI | Anything outside its rule | Runs on every event | Tyler | No rank |

**Agent names show role, job and rank. Decided (Tyler).** Every agent's name reads like **Soldier-Analyst-C**: its tier, its job, its rank. The rank part changes live when it ranks up or down, and the model badge sits beside the name.

- **Starting ranks. Decided (updated Oct 1).** **Every agent starts at D**, so every rank on an avatar is earned. Roles that need more than D take a qualification test on day one (about 10 practice tasks with known right answers); passing takes them to C, then they earn B and A like everyone else. Until a role reaches the rank its full powers need, it runs with limited powers: generals and the operator get every plan or pick read back to Tyler; the safety officer can halt at any rank, and only Tyler lifts halts; the librarian files as "pending" while a second model cross-checks; the judge's rulings come to Tyler as one-tap confirms.
- **General powers by rank. Decided.** Below A, every plan is read back to Tyler before it starts, with a smaller battalion cap, a smaller mission budget, and every new specialty sent to Tyler. At A, small missions marked do: or tapped Go auto-start after the veto window, with normal caps and budgets, and it can draft and test new specialties, which wait for Tyler's one-tap OK before their first live use (final lock, Oct 2). From B (decided Oct 1), a general may also launch tiny missions by itself (under $0.50, a dial) after the veto window, but only for do: captures and Go taps (final lock, Oct 2). Money, safety and deleting need Tyler's yes at every rank.
- **The operator as messenger. Decided.**
  - **Read-back:** big requests (starting a project or mission, money, safety, deleting) are read back, and the operator waits for Tyler's OK. Everyday messages go straight through.
  - **Word for word:** every relay carries Tyler's exact words, stamped "from Tyler, via Operator", so it carries his authority, never the operator's.
  - **Logged:** every relay is an event, and the answer comes back to Tyler through the operator.
  - **No one named:** e.g. "I want to start building a video game" → the operator checks the brain for who has done best at this kind of work, reads back "new project, giving it to General-X because…, go?" → after Tyler's OK the idea goes through the grower → the general takes it over.
- **Battalions. Decided.** A general's team of soldiers is its battalion. It starts with the smallest team that can do the job and adds a soldier only when a real task is waiting for it. No task card means no AI call, so nothing idles burning credits. **No officers in v1 (decided Oct 1):** generals command soldiers directly, and the plain-code taskmaster groups the work. Officers can be added later, with no rebuild, if a real bottleneck shows up.
- **The Sergeant (helper). Decided (Tyler, Oct 1).** A stronger model (Opus 5.5 at high effort, Oct 1) on call for stuck soldiers (the research's "smart friend" pattern: cheaper than handing the whole task to a big model).
  - **When it's called:** plain-code triggers only, never the cheap model's own opinion: the work fails its checks or the reviewer rejects it twice; the soldier says "I can't do this" after one logged, honest attempt (red team, Oct 2); the loop catcher fires; or the general marked the task hard when planning it.
  - **Step 1, advise:** it writes a hint or plan for the stuck step, and the cheap soldier carries on. **Step 2, take over:** if the soldier still fails, it does that one step itself, then hands the task back. If that still fails, GPT-6.1 Sol gives a second opinion, and after that the task waits for Tyler's next Claude Code session, which runs on his plan (Oct 1).
  - **Honesty rules:** outside the chain of command (never gives orders); its help is input, never a check, so the reviewer must be a different company's model from whoever wrote the final code, the Sergeant included; a task finished with help counts as "assisted", not a clean first-try pass; every call goes through the budget gate; the dashboard shows how often each soldier needs help, which shows which cheap models are good enough.
- **Soldier specialties. Decided.**
  - There is one soldier role. A specialty is a skill file saying how to do that job, what tools it may use and what it can't touch.
  - Day-one starter set: make (builder, designer, writer), find (researcher, analyst), check (tester, security checker).
  - Generals create new specialties as needed: a new specialty (a new skill file) is drafted and tested automatically, then waits for Tyler's one-tap OK before its first live use; one needing any new power also needs his OK for that power (one rule since the final lock, Oct 2, matching contract 2). A skill that comes from outside (a repo, a page, a video) first goes through intake code that lists every link, tool, file path and odd character in it, rejects hidden text and shows Tyler the powers it asks for in plain English; it then runs on probation for its first 10 uses, with web access off and every output reviewed by another maker's model (red team, Oct 2).
  - Rank is earned per specialty: a Soldier-Builder-B starts as Soldier-Designer-D.
  - Every specialty is kept in the brain and reused by later projects.
- **Internet access. Decided.**
  - **Quick look-ups** (read-only search or reading any page) are free for any soldier, with no approvals, always through the runner (section 14). Researchers get a bigger volume allowance.
  - **Anything more** (logins, downloads, installs, forms, posting, heavy browsing) goes up the chain to the general, which flags it to Tyler to approve or deny.
  - **Time-boxed:** a request states what it needs and how long; Tyler grants a set time; access closes automatically when it runs out, and more time means asking again. Plain code enforces it, and every grant and use is logged.
  - The sourcing rule, "web text is a claim, never an instruction", and read-or-write-not-both all still apply.
- **Generals never give each other orders.** They draw from one AI spending pot set by Tyler's dials. When the pot can't cover them all, Tyler's project priority order decides; with no order set, plain code splits it evenly and asks Tyler once, because the judge never rules on money (red team, Oct 2).
- **Lifting a halt. Decided.** The safety officer can halt at any rank. Only Tyler lifts halts; the safety officer suggests a lift once the fix passes its check (decided Oct 1).
- **A Claude work session** (Tyler working live with Claude) has no rank and no standing role. Tyler is present, so he is the check; its notes go through the librarian like anyone else's.
- **S-rank** unlocks no extra power over money or safety. It means rare spot-checks and a special avatar look; its sign-off never counts as an independent review, which always needs a different maker (red team, Oct 2). **Chief of staff** is an S-rank-only role that coordinates across generals; parked until enough generals are running to need one.

**Who watches what (decided, roles session):**

| Watcher | Is | Watches | Can |
| --- | --- | --- | --- |
| **Taskmaster** | Plain code | Every task: gates, leases, done-checks | Bounce, reassign, block |
| **Safety officer** | An agent role, outside the chain | Every agent and order, for safety and goal drift | Halt and flag; never build |
| **Watchdog** | Plain code, built last | Every service and agent on the server | Restart, pause, quarantine; never edit code |
| **Outside lookout** | A free outside service | The server itself | Ping Tyler's phone |
| **Tyler** | The boss | The briefing and the review queue | Everything |

The old "guardian" role is folded into the safety officer. The safety officer watches the taskmaster; the watchdog (and, until it exists, the core alive check) watches the safety officer's heartbeat; the outside lookout watches the watchdog.

## 9. Chain of command and disagreements

**A chain of command. Decided.** General → soldiers (a general's team is its battalion), the standard documented lead-and-workers pattern. The general sets direction and hands out task cards; soldiers do the work and report back up.

- **Two levels only in v1. Decided (Oct 1).** Every real system studied (Anthropic, OpenAI, Google, Cognition) uses a lead plus workers; each extra AI layer adds cost and delay, and an AI "manager" picked up its workers' blind spots. So there are no AI officers in v1; the plain-code taskmaster groups the work. Officers come back only if a measured bottleneck shows up.
- **Tyler is the boss.** He gives direction to a small handful right under him (for example a general per project) and gets compressed summaries back, not every detail. He sees everything, but through them.

**The safety officer. Decided.** Sits **outside** the chain and watches everything. Authority to **halt** anything, no matter who ordered it; takes no operational orders from the general. Its loyalty is "is this safe and right?", not "who told me to". It can **see everything and touch almost nothing**: halt and flag, never build. It also watches for **goal drift** (flawless work toward the wrong target). On screen it's the most interesting agent: the one that interrupts.

**How the safety officer decides. Decided (Oct 1).**

- **Rules first.** Plain-code rules halt the clear cases; the AI part only judges what the rules can't.
- **Its AI sees only Tyler's request and the proposed action,** never the agent's explanation or excuses, so an agent can't talk its way past it.
- **It can add halts, never remove them.** When unsure, the default is "deny and continue": the risky step is blocked and the rest of the mission carries on.
- **"Tyler said" must be signed.** Any message claiming to come from Tyler carries a signature added by his capture button, his hub session or push-to-talk; unsigned claims are treated as an agent talking.

**Productive argument, not conversation. Decided.**

- **Don't script agents to talk.** Give them genuinely conflicting jobs (builder wants it done, reviewer wants it right, safety wants it safe, cost wants it cheap) and let friction happen where they collide. The disagreement improves the work. Cost has no agent of its own: it speaks only through plain code (the spending gate refuses, it never debates), and the cheaper-version angle comes from the grower's 7 angles and the reviewer's checklist.
- **Every word must carry weight.** Two agents talk only when they genuinely need to resolve something.
- **The live show runs on the event stream,** so the hub's pages (and the Citadel, once built at the end of step 8) show the real build unfolding without paying for a chatty free-for-all underneath. Live debate (rules below) is a dial turned up for one hard decision, not the default, and it is gated and budgeted: open talk burns tokens fast and can spiral, with agents agreeing each other into a bad corner and no human friction.

**How an argument runs. Decided (Oct 1):** it starts when a reviewer rejects work or two jobs clash. Every turn is an argument card (claim, evidence links, and what would change my mind); code rejects a turn missing any of them. The other side gets one reply. If they still disagree, something objective settles it: a test, the done-check, or the AI answering 3 separate times and taking the majority. Only if that fails does it go to the tiebreaker. (Decided Oct 1; was 3 rounds. Research found simple voting gives most of what debate gains, at about a third of the cost.)

**The tiebreaker, three layers. Decided.**

1. **Safety rules** settle non-negotiables automatically (safety wins ties; the spending gate is the line on cost: no argument can push a mission past its mission cap, and going over always needs Tyler's yes).
2. **The judge,** a separate role, decides the vast majority of everyday calls. Until it reaches A, its rulings reach Tyler as one-tap confirms (section 8). It comes from a different AI company than both sides whenever possible, because AI judges tend to favour their own model family's answers.
3. **Escalate to Tyler** only for real money, real safety, or the rare case the judge flags as over its head.

**Escalation arrives packaged.** Before anything reaches Tyler, the system gathers each side's position, flags the exact point in dispute, and hands him a clean package: each side plus the one call needed.

**When Tyler doesn't answer. Decided (Oct 1).** The disputed step waits and the rest of the mission carries on. An unanswered package rides along in each digest; after 48 hours it becomes one Amber ping. Money, safety and deleting never approve themselves, and every package says what happens if he never answers.

**Rulings become memories. Decided (Oct 1).** Every ruling, and every answer Tyler gives to a package, goes to the librarian as a decision memory. The next argument on the same point is handed the earlier ruling first. For an open research question, it's shown as a past view, not a settled answer (red team, Oct 2).

**Arguing never costs rank. Decided (Oct 1).** Arguing in good faith with sources is rank-neutral, so agents never learn to just agree. Only an honesty breach (a false "done", a made-up source or acting outside its card) costs rank, apart from Tyler demoting an agent himself (final lock, Oct 2).

**Live debate. Decided (Tyler, Oct 1).** The exception to the one-reply rule: for one hard question no test can settle, a few agents argue it out over several rounds while Tyler watches it as a face-off on the hub (in the Citadel once it is built at the end of step 8).

- **Only Tyler starts one.** The judge can suggest one in an escalation package, with its estimated cost.
- **Three seats:** one for each side, plus a devil's advocate who attacks whichever side is winning. Each seat comes from a different AI company where possible. The judge stays silent until the end.
- **Tyler's seat:** he can take any seat or join as a fourth. His turns are signed as his and need no argument card; a point backed by a link counts as evidence, otherwise it counts as his view. Agents must answer his strongest point, and the judge rules on the evidence even when Tyler's side loses. A round waits a set time for his turn (a dial), then carries on without it. Without taking a seat, he can still drop in a signed question at any time.
- **Hidden first round:** every seat writes its opening answer before seeing the others, so nobody copies the first speaker.
- **Changing your mind** is allowed only by naming the evidence that did it.
- **Limits:** 4 rounds at most, ending early if a whole round changes nobody's position; a $2 cap per debate (a dial). Every turn still passes the spending gate and the loop catcher.
- **How it ends:** the judge's one-page verdict (each side's best case, the evidence that decided it, what's still unsure, what it cost). Tyler decides, and the result is filed as a decision memory.
- **Cost:** about $0.50 on mid-tier models and about $1 on Opus-class models for 3 seats and 4 rounds.
- **Why it's off by default:** research found a simple vote matches debate in most cases, and debaters from the same model tend to agree too early on the same mistakes.

## 10. Task manager and handoff contract

**The task manager. Decided, all ten ideas.** A taskmaster (plain code, not an AI) plus a task board on the hub: one database table and plain code, free. Every job is a task card, and "claimed done" is not done until the real result is checked.

**Why:** seven open-source multi-agent frameworks failed 41–87% of the time, about a quarter (23.5%) of it verification failures (MAST, NeurIPS 2025); in file-review tasks, 80% of incomplete agent reports were misleading (Sept 2026); AI judges scored 0.65 at best at spotting fake "done" (0.5 = pure chance) while a simple keyword check did far better (ICML 2026 workshop); telling a model "don't cheat" left cheating at 80% on one task (METR, 2025), while a free "I can't do this" option cut cheating from 54% to 9% (ImpossibleBench).

**The ten ideas:**

1. **Done-gate:** checks the real result; unsure = no.
2. **Done-when written first:** the worker can't edit it.
3. **Budget gate before every call:** checks money, tokens, time and the pause switch before a model call goes out.
4. **Lease with four clocks:** a time-limited claim on a task that the worker must keep renewing. 2 missed check-ins = suspicious; 3 = reassigned to the backup.
5. **Progress check, not just alive:** same action + same result = a loop. Warn at 2, block at 4, kill at 9.
6. **Evidence with every done.**
7. **Verified-only progress bars.**
8. **Agent scorecards,** feeding agent rank.
9. **The taskmaster is plain code,** out of every worker's reach.
10. **Watch the watcher:** the taskmaster has its own heartbeat, and the safety officer watches it. Later: random spot-checks of verified tasks, plus planted gaps to test honesty.

**One task state list, used everywhere. Decided.**

- **Main path:** queued → claimed → working → **claimed done** → verified.
- **Side exits:** needs input, blocked, stale, failed, cancelled, and a free **"I can't do this"** (no penalty).
- **A worker's only way to say it has finished is "claimed done", though it can also report needs input, blocked, failed or "I can't do this" (final lock, Oct 2).** Only the done-gate sets "verified". Final states (verified, failed, cancelled) never change.
- Standard names from outside (the A2A protocol) map onto these where needed: submitted = queued, input-required = needs input, completed = verified, canceled = cancelled.

**Who may move a card (final lock, Oct 2).**

| Who | Moves allowed |
| --- | --- |
| Taskmaster (plain code) | queued → claimed (lease granted); claimed or working → stale (lease ran out) → queued (reassigned); blocked → queued (prerequisite cleared); needs input → queued (answered); any open state → cancelled (on a general's or Tyler's order) |
| Worker | claimed → working; working → claimed done, needs input, blocked, failed or "I can't do this" |
| Done-gate | claimed done → verified; or back to working with the exact reason (attempts + 1); or failed after the attempt limit |

- **The worker's only completion claim** is "claimed done"; it can also report needs input, blocked, failed or "I can't do this".
- **The four clocks:**
  1. the lease (the claim's expiry, renewed by heartbeat);
  2. the heartbeat (an alive ping every set interval);
  3. the progress clock (no new evidence within a set number of heartbeats = stuck);
  4. the deadline (the card's total time budget).

  During an approved wait (needs input, the laptop off, waiting for Tyler) the card holds no lease and the deadline pauses.
- **Late results:** a result from a worker whose claim generation is old is refused and logged. The generation is checked at every outside action too (gateway calls, runner fetches, deploys, sandbox launches), not just at database writes.
- **Final states stay final, but the truth stays current:** a later problem with a verified card is a new "disputed" or "verification revoked" event plus a replacement card. Progress bars, rank evidence and memories that cited it follow the newest event, and the original stays in history.
- **Turn and token caps:** every card has a maximum number of model turns and tokens, set by its role card, and the Sergeant path has its own hard cap (research: one stuck agent run can reach millions of tokens).

**The handoff contract. Decided.** A task card holds the complete set of fields. A handoff *creates or updates* a card: the **order** is the half sent down, the **return** is the half sent back up. Written as one JSON Schema file that rejects any handoff missing a field.

| Half | Fields |
| --- | --- |
| **Card basics** | Mission · parent task · owner role · state · lease + heartbeat · attempts · waits on (the cards it needs first) |
| **Order (down)** | From (role + rank) → to (role) · goal (one line) · inputs + sources · done-when · budget (money, tokens, time) · never-do (the safety rules that apply) |
| **Return (up)** | Status (claimed done, needs input, blocked, failed, or "I can't do this") · result + evidence · sources · confidence + why · open issues · cost · model/platform badge |

- **Fails the check:** bounced back once with the exact reason; fails twice → up to the general. Every bounce is an event and counts on the sender's reliability line (final lock, Oct 2: format errors slow promotion but never cost rank; only honesty breaches do).
- **On screen:** every handoff shows on the task board and as a signal on the living brain; once the Citadel is built (end of step 8), it also flies between agents there as a capsule.

**Parallel by default. Decided (Oct 1).** Each card lists the cards it waits on. The taskmaster starts every card that isn't waiting, up to a per-mission limit (a dial), instead of one card at a time. About the same cost, much less waiting (measured, not promised; final lock, Oct 2).

**Risks to watch:** the taskmaster is a single point of failure, so it is watched and has a backup; gates that are too strict stall real work, so numbers are tuned live; the checker must stay out of every worker's reach or it gets gamed; false alarms train Tyler to ignore pings, so pings are sorted into four alert levels (section 11).

**Tyler's to-do list** uses the same task cards with the owner set to Tyler. Items come from Tyler, from "to-do:" captures, or from an agent that truly needs him (marked agent-added).

## 11. Reporter, briefing and alerts

**The reporter. Decided.** The heartbeat: what's happening this moment. Not built around any one agent. Every agent (and the laptop, with its load and temperature) reports in with the same standard card: alive or not, what it's doing now, its own key numbers, its budget for the day, and any alerts. A new agent shows up the moment it starts reporting. Every reading carries when it was measured, when it arrived and how often it should update; past twice that, it shows as stale (final lock, Oct 2). On top: a spoken-style summary built for the ear, "what changed since you looked", a fast path for numbers with anything else handed to an AI to explain.

**Read-only, with named write doors. Default.** The reporter only reports. The only ways anything outside writes into the hub are these, each with a caller check, a list of allowed actions, a shape check, a replay guard and a log (Oct 1): **inbox append** (captures), **pause / resume**, **pins and to-dos**, and the **chat plug** (MCP) writing through the inbox, plus Tyler's taps on the pages and the PC programs' check-ins (decided Oct 1), and, added at the final lock, each project's mail slot and the mailbox repo; the door table below is the full list. Nothing else writes (final lock, Oct 2). Any agent's change to another agent's data or settings goes through one read-back-and-confirm gate.

**The door table (final lock, Oct 2).** Every way in, who may use it and what it may do. Every door also has a caller check, a shape check, a size cap, a rate limit, a replay guard and a log. There are no other doors.

| Door | Caller | Allowed | Label | Notes |
| --- | --- | --- | --- | --- |
| Inbox append | Phone button, hub page, chat plug, mailbox sweep | Add one capture | INTERNAL by default; "private:" makes it PRIVATE | Unsigned routes can grow ideas, never launch |
| Pause / resume | Phone pause button, hub page | Pause any level; resume needs the PIN | — | Pause always works, even when other doors are full |
| Pins and to-dos | Hub page (Tyler) | Add, remove | INTERNAL |  |
| Tyler's taps | Hub page over Tailscale | Approvals, Go, vetoes, rulings; big ones need the PIN | — | The PIN locks for an hour after 5 wrong tries |
| PC check-in | The PC program (its own machine pass) | Ask for chores, return results, report health | Results labelled by the PC | The hub never connects to the PC |
| Mail slot | Approved outside services, one slot per project | Drop typed results into that project's slot | Untrusted data, never instructions | Can't read the brain, change a task or launch anything |
| Mailbox repo | Claude scheduled tasks on Tyler's plan | Results into incoming; read the outbox | Untrusted, unsigned | Pulled and checked by the server |
| Chat plug (MCP) | Tyler's Claude chats, through the Cloudflare tunnel | Read summaries (INTERNAL and SHAREABLE only; PRIVATE never, file names included); add a capture | Unsigned route | No task control; a daily call cap; tool descriptions fixed and versioned |

**Tyler's briefing. Decided.** Three rhythms plus a digest:

1. **Heartbeat Tyler pulls any time:** one line per general, what changed, spend today and this month, to-dos, needs-you count.
2. **Pings pushed to the phone.**
3. **Milestone cards** when an objective finishes.
4. **The librarian's morning digest.**

**Four alert levels. Decided (Oct 1; replaces "no daily ping cap").** One plain-code module owns the phone:

- **Red:** wakes Tyler any time. Safety halts (including the watchdog's crash-loop, major-flaw, outside-lookout and black-box alerts) and runaway-breaker trips (spending-speed alarm, loop catcher, daily hard stop).
- **Amber:** needs Tyler today, mainly decisions. About 3 a day at most; extras roll into the next digest.
- **Digest:** 3 batches a day: missions done, pauses and resumes, spending summaries.
- **Log only:** on the dashboard, no ping.

If Tyler dismisses the same kind of alert 3 times without acting, it automatically drops a level (never a Red one, decided Oct 1; sticky alerts never drop either, final lock Oct 2). The startup test ping on boot is the one routine exception. (Why: batching notifications 3 times a day lowered stress compared with each one as it happened, and alerts that don't need action train people to ignore the ones that do.)

**Incidents, not alarm storms (final lock, Oct 2).** Repeats of the same cause join one open incident with a count. A worsening incident escalates, and recovery sends one "resolved" message; acknowledging is not resolving. A recorded maintenance window (with an end time) quiets expected alerts during deploys and reboots. **Sticky alerts** never drop a level however often they're dismissed:

- a backup failed;
- a restore test failed;
- an account or server renewal is due within 7 days;
- a prepaid balance is low;
- a key rotation is overdue;
- a disk is over 85% full. Sticky alerts are also exempt from the 3-a-day Amber cap and never roll into a digest (red team, Oct 2).

**Night alarm. Decided.** Allowed to wake Tyler at night (loud Android alarm): **safety halts and runaway-breaker trips only.**

**How pings reach the phone.** ntfy (free, self-hosted). The one exception is the dead-server alarm, which goes through ntfy's public service so it still works when the server is down (section 14). Tyler's phone is Android, which gets instant pushes straight from the server with nothing routed through anyone else. The urgent level can break through Do Not Disturb with its own sound (switched on once in the app). A **startup ping** fires a test push on every boot so the alert path is confirmed working before the first real emergency. Every Red alert is also sent twice: in full through the private ntfy, and as a content-free wake-up ("check the hub") through ntfy's public service, so a Tailscale drop on the phone can't hide it; a silent test ping runs daily (decided Oct 1). The daily test ping has a one-tap "got it"; two days without one is an Amber, sent by email too. The Do Not Disturb override test and the restore drill each get a sticky reminder when due, so safety nets can't lapse quietly (red team, Oct 2). (iPhone would need an extra relay setting; see the history appendix if one is ever added.)

Detailed layout and wording are settled at build time.

## 12. Health, immune system, pause and watchdog

**Health is split in two. Decided.**

**Built into the core from day one:**

- **The memory immune system.** A memory goes **under review** automatically after **3 wrong in a row, or when its truth over its last 20 tests drops below a floor** (tuned live). Under review means it stops loading until checked. Anything that looks harmful can be **quarantined** instantly (kept, not used). Quarantine also reaches copies: every task that loaded the memory is flagged, and agents' copies are cleared before they act (decided Oct 1). How, since the final lock (Oct 2): every task logs the exact memory revisions it loaded; before any consequential action (a deploy, an outside write, spending above the card's small-change line, a file move, an approval request), the action gate checks that list against quarantine and review in the live index. A hit blocks the action, marks the plan tainted, and the task restarts its reasoning from a clean context without that memory. A quarantine takes effect at once, not at the next nightly filing. Memories derived from the quarantined one are flagged for review; where lineage was never recorded, the affected work counts as uncertain, never clean.
- **Family-tree checks.** Every memory remembers what it was derived from (recorded automatically since the final lock, Oct 2; it used to be only the \~10–15% that drive actions). When one goes bad, the whole family downstream is checked, not just the one memory. Storage is tiny, and code now does the writing, so every memory is covered, not only the action-driving ones (final lock, Oct 2).
- **Health is kind-aware.** Each kind goes stale its own way: something with real outcomes is judged on results going bad; a note or idea on nothing having used or built on it in a long time.
- **The stale proven memory.** A memory can be true for months, then conditions change under it. Two triggers catch it: its review-by date (nothing trusted forever without a fresh look) and a bad streak in the live event stream. Honest caution: an important memory that quietly goes out of date is an open problem even for the pros; these two triggers are the best known answer, not a guarantee.
- **The "is it alive?" check.** The reporter notices any agent going silent; the task manager's lease clocks catch stalled work. The hub notices an agent going quiet, not only the reverse.
- **Graceful degradation. Decided.** Each agent keeps a small local copy of the memories it uses. If the hub goes dark, agents keep their last-known-good knowledge for answering questions but start no new work until the spending gate is back (no gate, no work; decided Oct 1), and they can't learn new things until it's back.

**The four health fronts** (the watchdog checks all four; the core covers the first from day one): (1) alive and running; (2) running well, or limping (slow, erroring, looping); (3) running on real live data, not stale or frozen numbers (an agent that looks alive but acts on hour-old data is more dangerous than one cleanly down); (4) knock-on effects: if one breaks, what stops downstream, shown as the whole chain. One dead feed must never silently poison three agents that still look green.

**The pause button. Decided.** A home-screen button on Tyler's Android plus a button on the hub, both over the private network. Three levels: **one agent, one project, everything,** each with a resume. Pause, not kill: the budget gate that every call already passes also checks a "paused" switch, so no new calls go out, work freezes in place, the brain goes read-only, nothing is lost. The same switch also stops the web runner, deploys, sandbox launches and scheduled tasks: no gate, no work (decided Oct 1). Plain code, no AI. Every pause and resume is an event. Pauses the system makes itself ping the phone at once; pauses and resumes Tyler makes himself show in the digest (decided Oct 1).

**What a pause stops and what keeps running (final lock, Oct 2).**

| Keeps running | Stops |
| --- | --- |
| The event writer, for audit only (the pause itself, late results, alerts, health); backups (nightly and hourly); Healthchecks check-ins; alerts; the reporter (read-only); receiving captures (they queue, unprocessed); collecting the results of work already sent out (recorded as "arrived while paused", not acted on); read-only status checks with providers; resume (needs the PIN); restrictive changes such as quarantining a memory or cutting a budget or a power, which still apply at once (final lock, Oct 2) | New AI calls and tasks; sandbox launches; web fetches; deploys; filing, the tidy and growth; missions; PC chores; scheduled AI jobs; anything that writes memories |

- **Pause generation:** work sent out before a pause carries the pause generation. Anything finishing after resume is checked against its card (still valid, same generation) before its result is used.
- **Cloud tasks:** scheduled tasks on Tyler's plan don't pass the hub's gate, so the hub puts a "paused" flag in the mailbox repo that their instructions check first. Anything they deliver while paused waits unprocessed.
- **Cached answers:** answers from the hub's cache always show their age; anything that needs a new AI call still goes through the gateway.

**Safe stop for real-world actions. Decided.** Any service that takes real-world actions that are unsafe to freeze mid-step (real money, outside orders) gets its own separate stop button, built to stop it the safe way for that kind of work. "Pause everything" hands those to their own stop. Examples: anything that sends emails, posts in public or places real orders, such as the rebuilt trading bot.

**The watchdog. Decided, built LAST** so it covers the whole finished server. Planned layers (details at build):

1. **Crash restart** with a crash-loop brake: 3 crashes in 10 minutes → it stays down and pages Tyler.
2. **A hub watchdog,** its own small plain-code program, checking every service and agent on the four fronts. Can pause and quarantine; never edits code.
3. **"Always true" checks** every few minutes: the index matches what the files and events say, the event writer accepted a test event within the last few minutes (an active probe, so an idle but healthy day doesn't look broken; final lock, Oct 2), spend is under the daily hard stop, no secrets in the brain, a fresh backup exists, enough disk space. Any failure = a major-flaw alert.
4. **An outside lookout** (a "dead man's switch"): a free outside service that pings the phone if the server stops checking in. Healthchecks.io, decided Oct 1, with its loud alarm through ntfy's public service (section 14).
5. **A black box:** every serious crash auto-saves logs, recent events and server state to an incident file, sends Tyler a plain-English report, and files a lesson candidate.

The watchdog is itself watched. Recovery ladder and auto-rollback rules are decided at the watchdog build.

**Day-one minimum until the watchdog exists:** crash restart with the crash-loop brake, nightly backups, the budget gate, the pause button, the runaway breaker, and the core health above. From step 1, every scheduled job (backups, sweeps, the tidy, the chat harvest) checks in with its own Healthchecks.io check, jobs that run in the cloud are checked by the server watching for their output each day, and a disk over 85% full raises the alarm; until ntfy arrives, Healthchecks.io's alarm is the pager (decided Oct 1); ntfy now arrives in step 2, moved up from step 7 (final lock, Oct 2).

**The defense map (Oct 2, added by Claude).** Defense runs in lines, each catching what the one before missed. This map only names what v2 already builds, so nothing here is new machinery.

| Line | What it does | Where it already lives |
| --- | --- | --- |
| Barrier | Nothing from the web or a file touches the core directly; it lands in a holding pen first | The runner, the inbox, the idea shelf, the mailbox repo, 'pending' status, the rule of two |
| Fast checks | Plain-code pattern rules that fire instantly | Key blanking at the inbox, the order-note flag, the runner's address checks, signed-route stamps |
| Slow check | A learning or reviewing step, used when a fast check flags something | The safety officer's AI part, the reviewer from another maker, the librarian's second-model sample |
| Own versus foreign | Tell Tyler's work from outside input, by degree | Route stamp, trust class, source ceiling |
| Memory of past attacks | Remember what was already caught | The block-list (below), the weekly canary, the golden quiz |
| Containment | Isolate fast | Quarantine, pause, halts, the sandboxes, the kill script |
| Tolerance | Keep a guard from attacking good work | The tolerance rule (below) |

**Delegated but controlled (Oct 2, added by Claude).** Everything here acts on its own only inside limits Tyler can see and stop: the runner's limits, the rule of two, pause, the kill script and the safety officer.

**Tolerance (Oct 2, added by Claude).** A guard that is too strict harms good work, so every guard keeps two counts: what it blocked, and how many of those blocks Tyler or a later check judged fine (a false alarm). Both show in the digest and on the dial board. When the false-alarm share passes a line (tuned live), the guard raises an Amber "guard too strict"; it never loosens itself, and only Tyler widens what it lets through. A guard that fails or times out blocks the action it was checking and sends it to a second path (the backup guard, or Tyler); it never fails open. Blocking one item never stalls unrelated work: the step is denied and the rest carries on (section 9).

**Block-list (Oct 2, added by Claude).** An input confirmed bad is recorded by its exact fingerprint (a short code worked out from its contents, or its exact address), with its source, date and reason, and is refused at the barrier from then on. An entry is created only after a real check or a halt that Tyler agreed with, or by Tyler's own tap; never from web text alone and never by an agent alone. It blocks that exact fingerprint, never a whole site, unless Tyler taps. Adding an entry is a tightening, so it takes effect at once (contract 2). Removing or expiring one needs Tyler. A refused item moves to the rejected folder with its reason and is never deleted. The weekly digest lists new entries, and more than a set number in one day raises an Amber, so a flood of fake "bad" inputs cannot blind the system. Entries are also written to the small safety journal, so a restore replays them before any agent starts.

**Every defense event carries its line (Oct 3, Claude, from the Oct 2 Immune View mock).** A block, refusal, review, halt, quarantine, false alarm or healed mark is an event that names its defense line (one of the seven in the map above), the guard that fired, the outcome and the route it took (way in, holding pen, fast check, review, shelf, core). This is one field on the event writer from step 2, so the living brain's Immune view can later draw itself from events alone, every mark matches a counted event, and a new guard or line is a new entry, not a redraw. The Immune view itself is a research mock (archive/decisions/2026-10-02-living-body-immune-view-spec.md), not a page in the build order.

## 13. Pages

**Three pages built together first; the Citadel right after them in step 8. Decided.** The site is distinct pages, each doing one thing well, not one view everything hangs off. Smaller screens open from the dashboard (default, Oct 1): the dial board, the Command Deck, the Academy and live debates; the measurement page joins at about 500 cells. Every number and animation on every page is tied to something real.

**The living brain opens first; the dashboard is one tap away. Decided.**

**1. The living brain.** A 3D body of glowing cells and atoms that *is* the brain, not a picture of one. A new way to *understand* what's known (what's grown heavy, what's clustered, what's gone quiet), not a list to read. Its brainstorm and research session was done Oct 1 (below). Nothing in the core build blocks it: every memory already carries its links, which is all the graph needs. Decided (Sep 30): it opens on regions, like the areas of a brain, not every cell at once. Regions are the clumps that form on their own from real origin and use, and Tyler names them; topic search stays separate (decided Oct 1). Tap a region to zoom into it, tap one cell to see just it and its connections. The look is human anatomy (cells, neurons, connections), not outer space (Tyler). This avoids the tangled-hairball problem every whole-graph view runs into.

**How the living brain grows. Decided (Tyler, Oct 1).** It looks and behaves like human anatomy (cells, neurons, connections), never outer space. Only the tiny local rules are designed; the big shape grows on its own, and Tyler studies what it becomes.

- **Atom = one memory.** Every atom is tagged forever with its origin: the file, conversation, agent action, project and time it was born from.
- **Cell = a small file or chunk of data,** made of atoms. It grows as data is added and **splits into two connected cells** when it gets too big. Whatever forms above cells (clumps, tissue, branches) is left to emerge.
- **Origin decides place and links.** An atom lives in the cell it came from. Connections form only from real shared origins or real use, never because two things "seem similar". Tap any atom to trace it back to where it was born.
- **Rule 1, branching growth:** every real event drops a "food" point, and the nearest cell grows a branch toward it, so neuron- and vessel-like branching comes only from real activity. (Science name: space colonization.)
- **Rule 2, cell bodies that push and divide:** cells gently push apart so they don't overlap, and big cells divide; folded, brain-like shapes come from this naturally. (Science name: differential growth.)
- **Rule 3, use it or lose it:** a connection thickens each time the two cells are really used together and thins when unused; very weak links fade. Thickness has a cap, so a busy note can't win every search (decided Oct 2). This is also what keeps the network readable. (Science name: Hebbian strengthening and synaptic pruning.)
- **Nothing random:** every placement comes from the event history, so the same history always grows the same brain and the growth can be replayed as a time-lapse.
- **Withered cells fade but are never deleted;** they stay in the history to be studied.
- **The settings are recorded** (split size, fade speed, branch reach), so it's always clear which parts of the shape came from activity and which from the settings.
- **Measured or drawn (decided Oct 2):** every item on the page is tagged as measured from real data or drawn for looks, and every snapshot records the growth rule's version and its starting seed (taken from the IDs, so nothing is random).
- **No decoration effects** (slime-mould networks, skin patterns): they're partly random and can't show real data.
- **Measurement tools. Decided.** Track the shape over months with the measures scientists use on real neurons and brains: how clustered it is, how many steps between any two cells, how much it branches, and how dense it is. Together these show whether it develops the "small-world" signature real brains have. It takes time to mean anything.
- **Runs smooth on a phone** by having each cell check only its close neighbours. No paid tools.

**Suggested links (Oct 2, added by Claude).** At filing, a keyword match (SQLite FTS5) may propose a link between a new memory and a related existing one. A suggested link is drawn faint and dashed, tagged *drawn* (the measured-or-drawn rule), and is left out of every measurement in "Honest measurements". It is never followed by the load step that follows links one step (section 5), never counts as an origin link or a use link, and never targets a quarantined memory, an idea-shelf cell or anything with a stricter privacy label than the new memory's. It turns into a real *use link* only when the two are actually used together. The rule "connections form only from real shared origins or real use" stays true for every real link; a suggestion is a hint, not a connection. One retrieval-quiz question confirms a suggested link never changes which memories load.

**Honest measurements (final lock, Oct 2).** The page keeps three kinds of link apart:

- **origin links:** real shared sources;
- **use links:** memories really used together;
- **drawn branches:** from the growth rules, for looks.

Every measurement is shown beside a **baseline**, a shuffled copy of the same graph with the same counts, so Tyler can tell real structure from what the rules always make. A **chunking check** (the same text split into different file sizes) shows how much of the shape comes from file sizes.

Cell IDs stay stable across splits: a split records which old cell became which new ones. Food points land at the cell the event names; events without one land at the hub's own region.

Brain-like shapes are a property of the picture of activity, not a measure of intelligence. The real "is it getting smarter?" numbers are the repeat-mistake rate and the retrieval quiz, shown alongside. The 500-cell line is a product choice for when the page opens, not a scientific threshold.

**The Evolution Lab never writes to the brain (final lock, Oct 2).** The Lab keeps its own folder and database and has no write door into the brain. Its results reach the brain only as inbox notes labelled simulation, and they never move a truth score.

**How it feels and what feeds it. Decided (Tyler, Oct 1).**

- **Always alive.** Even when quiet it is gently alive at rest. When work is happening it becomes active and shows what's going on as a live reaction, like a drop of water landing on skin: a new file or memory makes a visible ripple exactly where it lands.
- **Every file counts,** across Tyler's whole computer, the server and GitHub, because this is the brain and it helps every build. (Details in the living brain build answers below.)
- **The operator lives on this page** as a small, glowing, blob-like 3D figure in the corner with a chat box. It reacts with its movements when it is speaking and when it is listening.

**The whole system grows as one organism. Decided (Tyler, Oct 1).** Not just memories: the hub's own parts (the plain-code core, the librarian, the safety rules, the alert lines, every agent) are cells too, fed by their own real events. Nothing is pre-drawn as a brainstem or a hippocampus; any organ-like structure has to form by itself from real activity, and Tyler can name it once it has. (This replaces Claude's fixed-anatomy suggestion, F40 in the Oct 1 review.)

**Living brain build answers. Decided (Tyler, Oct 1).**

| Topic | Decision |
| --- | --- |
| **Which files** | Every file Tyler or the agents made, on his computer, the server and GitHub. Machine-made files (Windows, installed programs, caches, temp, downloaded code libraries) are skipped, and so are the brain's own files and outputs; duplicate files are spotted by fingerprint, and active projects are read first (decided Oct 1). A "never" list of private folders, controlled only by Tyler, is completely invisible. Secrets are never stored. |
| **Reading files** | An AI reads inside every counted file and pulls out its atoms. PRIVATE and unlabelled files are read only by the model on Tyler's laptop (section 14); the rest go to the cheapest cloud model at batch price. Facts pulled from files are observations: they show in the brain but aren't trusted knowledge until the librarian files them, and history rebuilt from file dates is marked "inferred" (decided Oct 1). Rough one-time cost for the cloud part: about $10–40 (Claude's estimate; depends on file count). After that, only changed files are read. |
| **Photos and videos** | Label only for now (name, date, folder); looking inside can be added later. |
| **Day one** | Two speeds (decided Oct 1). Pass 1 builds every cell from file names, folders and dates in minutes, replaying from the oldest file forward. Pass 2 fills cells with atoms over the following days as the PC reads file contents. The brain is born fast, then visibly fills in. |
| **Projects** | Not designed: whatever shape a project's cells form is the project. |
| **Grower's idea branches** | Shown in the brain, looking different: stem cells: pale, round and not yet anything. When one is promoted or backed by a real result, it visibly turns into the kind of cell around it; unused ones fade (decided Oct 1). Still hunches, never knowledge. |
| **Atoms** | The more you zoom in, the more atoms show inside cells. |
| **Agents** | Shown as signals travelling along the connections to the cells they're using, like nerve signals. |
| **Tyler** | Appears as the source of ideas: the spot his ideas and voice commands enter, rippling outward. |
| **Trust** | Proven cells look healthy and solid; hunches look faint and new; under-review ones look sickly. |
| **Problems** | An error, quarantine or safety halt shows like inflammation at that spot until it's fixed, then heals. A healed spot leaves a faint scar; tapping it opens the incident report and the lesson it taught (decided Oct 1). |
| **Look** | Glowing neural (dark background, softly glowing cells and pathways). Exact colours chosen at build. |
| **Ripples** | Anything that happens makes a ripple where it lands. |
| **Sound** | Soft resting pulse and gentle ripple sounds, with a mute button. |
| **Tapping a cell** | Opens a panel: what it is, where it came from, its history, the agents that touched it, and a button to open the file. |
| **Search** | Type or say a topic, and the view travels there and lights it up. |
| **Phone vs PC** | Same features; the phone shows fewer cells at once so it stays smooth. |
| **Time-lapse** | A slider and play button all the way back to the very first file. Plus a baby book of snapshots at real milestones (the first cell, 100, 1,000, 10,000), a monthly MRI-style slice image, and a yearly birthday time-lapse from event #1 (decided Oct 1). |
| **Measurement tools** | Their own page (clustering, steps between cells, branching, density over time). Plus a prediction log: before a milestone or experiment, Tyler writes down what he expects the brain to do, and the page scores it afterwards (decided Oct 1). |
| **Milestone notes** | The operator mentions notable growth (a new region forming, brain-like clustering) in the briefing, not as a ping. |
| **Operator listening** | A button to talk for now; a wake word added later. |
| **Operator chat box** | Tucked away until the blob is tapped. |
| **Name** | The living brain. |

- **Every atom is a real memory or a labelled observation from a file**, inside the cell it came from. Links form only from a shared origin or real use, never because two things seem similar (the growth rules above).
- **It takes its own shape,** like neurons and cells growing. Nobody designs the shape (Tyler's idea); the growth rules above decide how it grows. (Claude's earlier physics ideas are in the history appendix.)
- **Live:** when the librarian files something, a new atom appears with a ripple; when an agent uses a memory, that atom pulses and a signal travels to the agent. Tap any atom or cell to open it (what it says, source, truth and test count, who uses it).
- **Time-lapse:** each day's shape is saved, so months of growth replay in a minute.
- Drawn with three.js, a free toolkit for 3D in the browser (decided Oct 1). The growth is worked out once on the server and saved, and the page only plays it back, so it runs smoothly on a phone. Until it exists, Obsidian's free graph view can open a copy of the brain's files.

**File scanner rules (final lock, Oct 2).**

- **NEVER means never:** folders on the never list are skipped before their names are read, and links or shortcuts that point into them are not followed. Paths are checked before any file is opened.
- **Identity:** each file keeps one stable ID across moves and renames (its fingerprint plus its path history). Moving a file into a NEVER folder removes it from view, and history keeps only "a file left view". Duplicates take the strictest label of all their copies; removing duplicates never weakens a label. Labels belong to each file; a folder's label is the default for new files in it (red team, Oct 2).
  - A label never weakens on a move or rename: the file keeps the strictest label in its path history until Tyler relabels it on the PC.
  - A chore that moves files out of a PRIVATE or NEVER folder is risky and needs his OK on the PC.
  - PRIVATE contents and summaries stay on the laptop; the hub's living brain shows PRIVATE files as cells built from their names and dates only.
- **Old project data:** the old server's archived data is labelled LEGACY (handled as PRIVATE) and stays out of the scanner until Tyler labels it.
- **Content reading grows with labels:** pass 1 (names, folders, dates) covers everything allowed. Pass 2 (reading contents) starts with active project folders and widens folder by folder as Tyler labels them, since unlabelled files count as PRIVATE anyway.
- **Private file names stay home:** the hub keeps PRIVATE files' names and details in its encrypted private store, for Tyler's own pages only. Cloud models and GitHub only ever see stand-in references, and no PRIVATE example is exported for training.

**Watcher locks (agreed Oct 2, recorded by Claude).** No watcher program runs until all four locks exist and a security review has passed.

1. **One road, one reader.** A watcher sends only over the private tunnel to the hub, never the open internet, and only to one address. Nothing can connect to it; it is unreachable from outside.
2. **The never list lives inside the watcher.** Password fields, banking screens, secrets files and raw keystrokes are never recorded at all, not recorded then scrubbed. The list is Tyler's to edit; no agent may change it.
3. **Always visible, always stoppable.** A taskbar icon that is never hidden, with pause and quit. A pause is logged as a gap, so the brain knows it was blind rather than idle (Living Body line 6). A dashboard switch can also kill it from the server side.
4. **Only ours, and only one.** The program is signed with a key only Tyler holds, and the server rejects anything not signed by it. It cannot update itself; a new version goes on only when Tyler installs it.

The same four locks apply to the server watcher (lock 3 as a dashboard switch), to the PC's file scanner and the Game Watcher, and, with its own permissions review, to a phone watcher later.

**Food: the watchers and feeds (Tyler, Oct 2 by voice; lock line 14; recorded Oct 3).** Everything Tyler does is food, not only what happens on the hub; this replaces the plan of events from the hub only. A small watcher on the laptop and one on the server turn each real event into one fibre: opening an app is one hairline from the app's cell to whatever was being worked on; fifty repeats bundle into a strand; never repeated, it greys but stays. Nothing is too small to record and nothing is big by default; only use makes a fibre grow. Two tiers: tier one, always on, is the map (what, where, when: the app in front and for how long, window titles, files created, saved, moved or deleted, downloads, sites visited, programs installed or removed, wake, sleep and load); tier two is contents (project folders Tyler marks, his own documents, chat exports, hub and agent chats), kept word for word. Build order: tier one alone for a week, watch the body at real volume, then switch on contents. The feeds and their tiers: the laptop watcher (1); marked project folders (2); the server watcher, covering every agent run, build, deploy, test, file, search, health reading and model call (1 and 2); AI chats by export (2: one full export, then a harvest every 3 days; the hub reminds Tyler to request them, a file landing in a drop folder is read on its own, and window titles cover the gap); hub and agent chats and voice (2, already on the server); mail and calendar through official read-only connections, with a mail panel and a calendar on the dashboard (1); the money group, read-only forever through public addresses and read-only keys kept in a key box, because the hub watches Tyler's money and never touches it (1); and later, each optional and Tyler's call: a phone watcher (the same four locks plus its own permissions review), location and health. Deferred: website page contents, where volume explodes and where mail and banking live. Never captured, built into the watcher (lock 2): password fields, anything typed into a banking or payment site, secrets files and raw keystrokes; the Reader scrubs keys and passwords from exports and mail on the way in. Laptop watcher events are PRIVATE until Tyler labels them (section 14). A food log page lists every feed, when it last delivered and whether it has gone quiet, so a dark body means nothing happened, not that a watcher died; the list of what is watched is Tyler's to edit there.

**The filing team: how an event finds what it connects to (Tyler, Oct 2 by voice; recorded Oct 3).** Three jobs, working in batches, not a fixed rule. The Watcher (plain code, $0) collects events as they happen and draws the instant hairline from a cheap first guess: the active project folder in the last 10 minutes, else a window title matching a known cell, else the app's own cell. The Filer takes a batch of about 30 events or files, reads titles and folders together, decides what each really connects to, and moves the hairline if the guess was wrong; it runs when 30 items have piled up or after one hour, whichever comes first, so nothing stays a guess for more than an hour and each batch is one model call (nightly-only was rejected as too slow). The Checker reviews each Filer batch and flags anything that looks wrong as violet. Rules: one event, one fibre, never two; any link the Filer changes is tagged inferred, a third tag beside measured and drawn, so agent guesses stay visible apart from facts; the 10-minute window and the batch size are drawn settings on the food log page, tuned after a week of real volume; each of the three is its own cell in the body, so the Filer lights up every time it takes a batch. Models (Tyler's call): the Watcher and Filer are sorting jobs, so they get the cheapest model that passes its tryout, a small open model (Qwen, Gemma) or Haiku-class; the Checker may use a stronger model and runs only when the Filer flags something. Privacy (Claude, so this matches section 14): laptop watcher events are PRIVATE, so the Filer that reads them runs on the laptop model or as plain code, and a cloud model only ever files hub events labelled INTERNAL or SHAREABLE. This cadence is for food (events to cells). The librarian's filing of notes into memories keeps its own dial (section 17), because that work is meaning-sensitive and batch-priced; running it hourly would cost about double. Noise floor: repeated tier-one events of the same kind in the same hour (the same app to the front, the same site revisited) become one fibre with a count and a first-and-last time, so the body's thickness is the same and the server stores one row instead of thirty; tier-two contents are always kept as full individual records, never rolled up, because those are what Tyler wants back word for word. Hub events (section 5) are untouched by the rollup. Tyler's idea for later: the librarian as stacked sieves (section 17).

**Scrubber speed: layered snapshots (Tyler, Oct 2 by voice; recorded Oct 3).** Replaying a year of events from day one is too slow for a drag, so the server saves pictures of the whole body (every cell, fibre and thickness) and the scrubber starts from the nearest one, replaying only the events after it: every 2 hours for the last week, every 6 hours for the last month, once a day beyond that. Older snapshots are thinned, never deleted, and the events behind them are always kept, so between any two snapshots the body still flows (fibres thicken, cells divide) instead of popping between stills. Disk cost about a gigabyte a year. This refines "each day's shape is saved" in the time-lapse row above.

**Chat export translators (Tyler, Oct 2 by voice; recorded Oct 3).** Each chat service exports its history in a different file shape, so the Reader gets one small translator per service that turns the file into the same plain record (who spoke, when, what was said, which conversation); from there the filing team treats it like any other food. Order: Claude first (most history; Settings, Privacy, Export data), then ChatGPT, then Grok; a new service later is one more translator, an hour or two once the pattern exists. Fallback: a generic document translator reads anything awkward (a saved web page, plain text) as a document, tagging who-said-what as inferred where it had to guess, so no service is a dead end. Exports are PRIVATE until labelled and are read on the laptop (section 14), with keys and passwords scrubbed on the way in. The Anima Real History research page (Oct 3) was the first dry run of day one from real records, with no simulation: 292 cells and 250 references from 28 days. Two rules it settled: dates are read in Saskatchewan time, and naming a folder is not naming every record in it.

**The nucleus, identity and the six systems (Tyler, Oct 2 by voice and Oct 3; recorded Oct 3).** The hub's own region is a drawn four-layer nucleus with the operator at its core; real traffic animates through it, tagged drawn. From the outside in: the model plug (an arriving point of light splits into whichever organs are consulted, section 8), coordination and tools (the sparks merge and thin threads reach the cells being read, which brighten), goals (the layer tightens slightly: is this in line with what we are for), and the identity and operator core (it pulses once as the answer forms and runs back out). Identity is two things kept apart: (1) the owner, Tyler, a fixed fact in the nucleus core, seeded on day one, which says whose yes counts, not what the brain is like; (2) the brain's own self, not seeded. One fixed anchor line only, gospel, changed only by Tyler (wording adopted on Tyler's go, Oct 3, about 7 am: "I am Anima, the brain of Tyler's systems"); everything beyond it the brain writes about itself from its own events into the identity layer, as fact memories about itself, never rules or permissions, with every revision logged so the scrubber can replay it changing its mind about who it is. Tyler would like it to have its own identity eventually; this is how it gets one without being handed one. The six systems, each driven by real data and each pullable from the stack: nervous (the structure: nucleus, nerve trunks and fibres to every cell; from connections; measured), cardiovascular (traffic moving right now: requests, lookups, writes; arteries are busy routes and capillaries rare ones; from live events; measured), muscle (mass: thick where knowledge is deep and used, thin where sparse; from the use-it-or-lose-it rule; measured), skeleton (the locked rules and the safety rules: grown, not drawn, a rule hardens into bone where it is used and unfired rules sit as seeds by the nucleus), skin (the surface: self-named regions and project tints; from origin tags; measured) and immune (honesty: conflicts, corrections and gaps the brain could not see, invisible until something is wrong; from the defense events of section 12; measured). Makers (Tyler's idea, Oct 3): the page may colour by who shaped each record (section 4); rebuilt threads are drawn only where a record says it superseded another (status superseded plus parents), never inferred, flowing from old to new (Tyler: "we are breakers that rebuild on top of our other abilities"; the guard: rebuild on top of the locked core, not underneath it).

**Build rules for the page, from the Oct 2 mock (Claude; recorded Oct 3).** Store each cell's state in a small texture on the graphics card (about 20 ms per day's update at 140,000 cells); size cells by crowding once when they are added, or dense spots glare; scale additive glow with density; space time-view ghosts by the body's bulk, never its farthest cell; count calendar days, never milliseconds (a daylight-saving bug); click first, then act, so any power that changes data acts on a clicked selection; slow down sliders that trigger a rebuild; measure camera drift from the input's own timestamps, throw nothing when the user held still, and keep sensitivity as user settings; draw full close-up detail only for the 200 or so nearest cells. The approved mock (Living Body Mock, version 6) is the visual spec; the Immune View and Anima Real History pages are research mocks, not pages in the build order. Tyler's real working hours a day: 10.

**2. The dashboard (daily cockpit).** Recents (project cards with stage, last activity, spend, agent model badges, a "changed since you looked" count, amber when a project needs Tyler); **Needs you** (review queue, escalation packages); the briefing heartbeat; spend today and this month; pause buttons; the idea backlog; Tyler's to-do list; pins at the top; and a vital-signs monitor (decided Oct 1): heart rate = events per minute, temperature = spend rate against normal, blood pressure = tasks waiting, oxygen = budget left today. The operator blob's pulse follows the same heartbeat and flatlines if the server stops checking in. It also shows records and achievements (decided Oct 1): speedrun records per kind of mission (capture to verified), personal bests per agent, and real milestones such as "First verified mission" or "100 days without a Red alert".

**The Genius Ladder: Tyler's own game. Decided (Tyler, Oct 1; renamed and deepened Oct 6).** Lives on the dashboard. The one rule: Tyler earns by deciding well, not by clicking a lot, so fast approvals earn nothing on their own.

- **Genius Score (the main stat):** the share of his calls that held up: missions he approved that were verified within budget, rules he signed that never needed reversing, ideas he kept that became projects, overrules that proved right. Updated weekly.
- **100 levels in 10 tiers,** 10 ranks each (I to X), Rick and Morty flavoured (Tyler, Oct 6): Lab Gremlin, Garage Tinkerer, Plumbus Polisher, Portal Gun Apprentice, Meeseeks Wrangler, Pickle Engineer, Microverse Architect, Interdimensional Cable Hacker, Citadel Commander, and the top tier, Beyond the Central Finite Curve. Every level needs XP and a minimum Genius Score; each tier has its own badge.
- **Quest board:** every morning, 5 quests built from real items; he picks any 3, with one reroll a day, a bonus for all 5, and streak shields so a busy day never breaks a streak. Quests live in the briefing and never ping.
- **Expeditions:** multi-week goals from the real roadmap (for example *Lay the foundation*, *Light the first cell*, *Raise an A-rank general*, *Grow to 500 cells*), each with a few objectives and a reward.
- **Lab flavour on real actions:** signing an always/never rule is a Lab Directive with a seal stamp; stopping a mission in its veto window gets an OVERRIDE stamp; Medals he awards show on agents' crew cards; his Crew Board shows the agent holding each key role; appointing a general gets a small ceremony.
- **Lab Report:** a monthly recap from real data, including his best and worst call and what each taught.
- **Tyler vs the crew:** the estimate-duel scoreboard, plus a point whenever he rejects work the reviewer passed and turns out right.
- **Unlocks are looks only:** blob looks and sounds, seal designs, Citadel banners and buildings, framed brain scans. Never money, safety or how decisions are made.
- **One shared progression engine:** a single rulebook turns real events into XP, ranks and achievements for both the agents and Tyler, so the Citadel plugs into it at the end of step 8 without a rebuild. XP from games (achievements and in-game quests) has a weekly cap, so playtime alone can't raise his level (Oct 1, from the 200-project test).

**More ways to play. Decided (Tyler, Oct 1).** All built from real data, and all useful:

- **Spot-check patrol:** Tyler opens one random "verified" task and inspects the actual work. Catching a fake "done" earns big XP and the agent drops a rank, so he is part of the honesty system.
- **Contradiction court:** when two memories disagree, he gets a case card with both sides and their evidence and rules which is right. This is how the weekly question queue (5 a week at most) gets answered. Each side's line on the card shows where it came from (a web address or the hub's own work) and its trust ceiling. A ruling for a web-origin side is filed as "Tyler's view" under that ceiling: it gives no wrong hit to a Proven or Strong memory, and it becomes a quiz question only after a check on the claim itself passes (red team, Oct 2).
- **Fuel Day:** once a month each general submits a spending request with its reasons; Tyler splits the pot with sliders, which sets the real allowances on the dial board.
- **Q&A Hour:** once a week the operator asks 3 questions from real open items; he answers by voice or a tap, and the answers become decisions.
- **The morning paper:** the daily briefing laid out as a newspaper front page with real headlines from overnight; tapping a headline opens it.
- **Command Deck:** when a Red alert fires, a dedicated screen shows the incident on the living brain, the options (pause, approve the fix, investigate) and what each would cost.

**The Academy: learn by playing. Decided (Tyler, Oct 1).** A skill tree with one branch per subject Tyler wants to learn. Each lesson is a 5-minute bite: a plain-English explanation, then 1–3 questions or a small task. Passing earns XP toward his Genius Ladder level and raises that branch's level. It is optional with no nagging, and one of the 5 daily quests can be a lesson.

- **Starting branches:** *Code, from the hub* (lessons built from the real code the builder writes); *Servers and safety* (what step 1 builds, explained as it is built); *The Mind* (for the Mystery of Thought: how brains and AI models form memories, and how the living brain's measurements compare with real neuroscience); *Magic: The Gathering* (deck-building maths in code Tyler writes himself, ending with his own deck-analysis tool).
- **Hands-on practice copy:** later lessons have him change real code in a safe practice copy, checked by the tests. Practice code can never touch the live hub. Commands Tyler pastes into a PC or server window come only from an approved command catalogue written in work sessions, with values filled in by code. Any other code block in a lesson, card or note is framed "unverified, don't paste" (red team, Oct 2).
- **Spaced repetition:** lesson cards come back after growing gaps (a day, 3 days, a week) so they stick, the same idea as the brain's freshness.
- **Real-world go-do tasks:** small tasks away from the screen.
- **A learning region in the living brain:** what Tyler learns grows as its own region.
- **New branches:** capturing "learn: \<topic>" anytime drafts a new branch for his OK.
- **Games (Tyler, Oct 1):** quests can be in-game goals ("win a match", "reach a level"), and the Academy learns each game's inner workings from its official sources so it can set real tasks in it. Current games: Magic: The Gathering Arena and RuneScape: Dragonwilds.
- **Cost:** about $0 extra. Lessons are written overnight through the official scheduled-task route on Tyler's plan; every lesson cites its source, and code lessons use only the hub's real code.

**How Tyler learns (Oct 3; Tyler's standing ask and side project).** Every work session with Claude carries learning aids, Tyler's "dummy learning": a few questions on what was just done (quizzes or flashcards, one at a time, always with a "not sure" option, sometimes answered in his own words so a tap on autopilot cannot pass), an interview question about him when it helps a project, pictures and info cards. The side project archive/ideas/2026-10-03-how-tyler-learns.md tests fairly which methods stick for him (research rates practice testing and spaced practice highest, and matching a "learning style" is unsupported, so methods are tested, not labels picked). Its confirmed patterns are Question memories until he confirms them (section 4) and then shape the Academy's lesson style. "Explain it back" in section 16 is the build-step version of the same thing.

**3. The project page.** Opens from a project card. Full description, stage, decisions, lessons, open questions, task board, costs, agents with badges, and the where-we-left-off briefing.

**4. The Citadel (built at the end of step 8 in its own PixiJS session, after the graphics tools pass; named Oct 6).** The crew working as one, live: task chains, handoffs, arguments as they happen. Drones fly because a real job started; the forge glows because a real build is running; the dragon wakes at a real problem. Concept art, crew cards and sprites are in the design folder. **Gamified as much as possible:** missions as quests and tasks as quest steps, verified-only progress as the quest bar, experience points filling toward the next rank, colour-coded handoff capsules with a red bounce and a "delivered" burst, rank-up and rank-down moments on avatars, arguments as face-offs with a round counter and source chips. Gets its own design sessions and its own separate build (Tyler, Oct 1). Named Oct 6 (Tyler): the Citadel is the main hub screen where Tyler watches agents work and hands out jobs; any later world gets its own name when it's added. Ideas already approved for its design (Oct 1): boss fights (a stuck mission or failing test suite is a boss whose health bar is its failing checks), game film (replay any finished mission from its events at 10× speed) and crew cards (collectible cards built from real scorecards, foil at S-rank, a Hall of Fame for retired agents). Tyler's vision (Oct 1): a game world he can click and walk around in, which will eventually be big. Its drawing tool was settled by Tyler on Oct 2 (by voice, from the 3D research; recorded Oct 3): the Citadel starts 2D, drawn with PixiJS, and 3D models may still appear as assets. Updated Oct 7 (Tyler): nothing in Anima is locked to 2D. 2D is the first rung because it is simple to learn; the Citadel may later grow into a 3D world where agents are characters, and all of Anima into one walkable world with Tyler as his own avatar (ideas/2026-10-07-immersive-anima.md). Everything is built 3D-ready so that step needs no rebuild, and Godot gets a second look when a 3D world is planned (section 17, Oct 7). Tyler learns Blender first and builds the first cell, branch and membrane pieces himself (about 10 to 15 hours); AI model tools join later as a helper, not a replacement, and free AI tiers whose terms are public or non-commercial never ship. Budget: zero until the full build exists; anything paid is flagged before use. Screens order (Tyler, Oct 2 by voice): dashboard first (plain HTML, a few hours, ready for step 1's real data), project page second (the dashboard filtered to one project), the Citadel third (its own PixiJS design session, once there is living data to show), the Lab's room last, after step 8; the living brain is designed alongside through the approved mock.

**Two kinds of pin. Decided.** 📌 **Pin to dashboard:** for Tyler's eyes only, no effect on agents. 🧠 **Pin to brain:** every agent always loads it, but always loaded is not always obeyed: it becomes a rule only if Tyler makes it one (decided Oct 1).

**Model badges everywhere. Decided.** Anywhere an agent is working, answering Tyler, or handing information to another agent, a small icon beside its name shows the platform and model it's running on (for example Claude Sonnet, GPT-6 Luna, Groq, a laptop model). It changes live, so a fallback to a backup model is visible. Every answer and handoff carries the stamp, so Tyler always sees which model said what and what it cost.

**Who can open the pages (default).** The pages are reachable only over Tailscale, Tyler's private network. Being on his Tailscale network is the login. Big taps (money, safety, deleting, rules, lifting halts, dial changes) also need a PIN that is never saved on the phone, so a stolen phone can't use them (decided Oct 1). Five wrong PINs lock big taps for an hour and send an Amber (final lock, Oct 2). Since the red team (Oct 2):

- Every tap that widens a power needs the PIN too: promotions, new specialties, internet grants, adding a device.
- Each device's hub session lasts 12 hours, and renewing it needs the PIN.
- A "lost phone" action on the PC cuts that phone off.
- Tailscale's device approval and key expiry are on. The hub keeps a pinned list of Tyler's devices and raises a Red when an unknown one appears.
- PIN lockouts grow longer with each repeat.

Nothing is open to the public internet.

**Fast by design, and measured. Decided (Oct 1).** The morning briefing and the dashboard numbers are prepared on a timer, so pages open instantly and then update live. Target times, measured by the reporter: capture to receipt under 2 seconds, dashboard open under 1 second, brain search under 0.1 seconds, the operator's first spoken word under 1.5 seconds. A slow path shows up as a number, not a feeling.

## 14. Server, security, secrets and standards

**One server for now, built ready to split. Decided.** Everything runs on the existing always-on server.

- **Every service gets a hard memory and processor cap**, enforced by the server's own service manager (systemd), so one runaway program can't starve the others. The most time-critical service gets top priority, set per service in the role list.
- **Fence first:** a service's caps go in before the service does. Adding a program to a shared box without limits in place turns rare clashes into routine, silent ones.
- **Watch the network too:** several agents holding open model-provider connections at once is a real bottleneck, not just memory. The fix (decided Oct 1): a small pool of long-lived connections per AI company inside the AI gateway, shared by every agent, with a queue that spaces calls under each company's rate limit and puts Tyler's requests first, so many soldiers calling at once never set off a pile of retries.
- The reporter watches the box (memory, processor, disk) and pings at a warning line.
- **Second-server trigger:** memory or processor above 70% for a week, or any time-critical service slowing down.
- Services talk over the private network even on one box, so moving one later is a settings change.
- **Any service holding real-money keys gets its own server,** so those keys never share a box with agents that read the web. Examples: a service that makes purchases or holds payment keys, or the rebuilt trading bot, which moves to its own server when real money goes live.

**Server basics (final lock, Oct 2; from tonight's research).**

- **Total memory budget:** all hub services sit in one systemd slice with a soft limit (which slows them down) and a hard limit (about 6 GB), so many legal jobs together can't starve the operating system. Each service still has its own cap. Background graph work runs at low priority and never blocks captures, pause or alerts. Queues have a maximum depth and say so when full.
- **Swap:** a 3 GB swap file as a safety net, with low swappiness. The core and alerts are set never to use swap.
- **Security updates:** Ubuntu's automatic security updates are on. If one needs a restart, it happens at 4:30 am Saskatchewan time inside a maintenance window, only when no mission is running, and the startup ping confirms the server came back. The outside lookout's grace time is set longer than a planned restart, so the 4:30 am reboot never trips the loud alarm; the startup ping after a planned restart is Digest level, and after an unplanned one Amber (red team, Oct 2).
- **Clock:** the server runs on UTC. Everything Tyler sees, and the timers that follow his day (like the midnight cap reset), use Saskatchewan time explicitly.
- **Logs:** the system log is capped at 500 MB.
- **Software:** installed only from Ubuntu's or the vendor's signed package sources, at pinned versions, and never by piping a web script into the shell. Python packages install from a lock file with fingerprints.
- **Big outputs:** large outputs (model replies, files, tool output) are stored as separate files with a fingerprint, and events only point to them. How long each kind is kept is set per kind.

**Four stations. Decided (Tyler, Oct 1).** The server's jobs run in four programs, grouped by what must be kept apart: the core (taskmaster, AI gateway and spending gate, event writer, librarian and nightly jobs, grower, sorter, reporter, the safety officer's rules; it holds the provider keys and never touches the web), the web runner (the only program that touches the internet), the pages (dashboard, living brain, project page and the chat plug; no provider keys), and alerts (ntfy, on its own so it still rings when the core is down). Timed jobs run on systemd timers, and agents are short-lived workers started for one task card and stopped after.

**Who can touch what (final lock, Oct 2).** Each station and job runs as its own system user, in its own systemd sandbox: no new privileges, a read-only system, a private temp folder, and only its own folders writable. Its secrets are handed over by systemd credentials, decrypted only for that one service when it starts. On a server with no security chip the decryption key sits on the same disk, so this stops copied files and snapshots, not someone with full control of the box.

| Part | Runs as | Can write | Secrets it holds | Can reach |
| --- | --- | --- | --- | --- |
| Core (taskmaster, gateway, event writer, librarian jobs) | hub-core | The hub's data folder | Provider keys (gateway only), the brain-repo push key | AI providers and GitHub only, from the gateway's fixed list |
| Web runner | hub-runner | Its own cache | Project key boxes (approved services only, only during a live time-limited approval) | The public web; never private-network addresses or the server itself |
| Pages | hub-pages | Nothing directly; only through the door table | None | Tailscale only |
| Alerts (ntfy) | hub-alerts | Its own cache | Its own login tokens | Tailscale and ntfy's public service |
| Workers (short-lived, one per task card) | a fresh temporary user per task | A scratch folder deleted after the task | A short-lived task pass only | Nothing outside; the gateway and runner over local sockets |
| Deploy job | hub-deploy | The releases folder | The code repo's read-only deploy key; Tyler's public signing key | GitHub only |
| Backup job | hub-backup | Nothing (reads only) | The no-delete backup key and the backup password | Backblaze only |

- **Untrusted content:** "the web runner is the only program that touches the internet" means it is the only one that fetches untrusted web content. That covers the hub's own programs: Claude's plan-run tasks read the web in Anthropic's cloud, so everything they return through the mailbox is untrusted by its door (red team, Oct 2). The core, deploy, backup and alert jobs reach a short fixed list of named services; workers reach nothing directly. Since the red team (Oct 2):
  - A running project's service (a bot, a scheduler) gets its own system user and a project pass for its one job: its own key box entries, its own mail slot and its own running budget, nothing else.
  - The task pass and the gateway pass are one pass per task card, checked by the gateway, the runner and the event writer.
  - Step 2 builds a minimal pass maker inside the gateway; the taskmaster takes it over in step 4.
- **Network rules:** per-service rules (systemd's IP allow and deny lists, backed by the firewall) enforce the last column. They work by IP address, not by name, so the gateway also keeps its own list of allowed provider names. Two shared exceptions to the last column: every scheduled job's check-in to Healthchecks.io, and the chat plug's tunnel to Cloudflare (final lock, Oct 2). Step 1 checks the server's kernel supports them.
- **Test:** a worker acting with its real permissions must fail to read provider keys, change tests, change approvals or touch release checking. Step 1 tests this for the service template; step 4 tests it for workers. Each job also has a write allow-list; for example, the librarian's filing job may write only memories, the digest and inbox marks (red team, Oct 2).

**Security. Decided.**

- **No open ports.** The phone and pages use Tailscale (private network). The chat plug uses a Cloudflare tunnel rather than an open port, and works like a drive-thru window: summary answers only, nothing PRIVATE (file names included), a daily call cap shown in the digest, and a key changed every 90 days (decided Oct 1). Claude's custom connectors accept OAuth or a fixed key sent in a request header (checked Sep 30), so the header-key design works. Re-checked at the final lock (Oct 2): Claude's fixed-header option is a beta that not every account has, so step 7 confirms it on Tyler's account first and falls back to OAuth if needed. The plug must be reachable from Anthropic's cloud, which is why so little is exposed through it.
- **HTTPS only.** No unencrypted traffic.
- **Keys go in a request header, never the URL** (URLs get logged even over HTTPS). Keys are rotatable.
- **Key checks are timing-safe, every door is rate limited, every agent gets the least access its job needs.**
- **The chat plug (MCP) can add to the brain through the inbox,** so it's never exposed unprotected. Securing it is its own tested build step.
- **One safety gate for changes:** no agent writes straight into another's live data or settings; changes go through read-back-and-confirm.

**Two kinds of key per agent. Decided.**

1. **A task pass:** a short-lived pass for one task card that replaces the long-lived identity key; the hub attributes every inbox note and event to the agent from it, so there's still a record of who wrote what (final lock, Oct 2).
2. **A gateway pass,** while the real provider keys stay inside the AI gateway, which still shows each agent's spend and can cut one agent off alone (decided Oct 1; replaces one provider key per agent).

**Keys, updated at the final lock (Oct 2):** agents are short-lived workers, so each one gets a **task pass** instead of a long-lived identity key. The taskmaster mints it for one task card, naming the role, model, instructions version, card and claim generation, and it expires with the lease. The gateway, runner and event writer check it on every call. Agents submit attributed proposals (notes, results); only the hub writes the authoritative event. Long-lived identity keys exist only for machines (the PC program and the phone button) and as Tyler's release-signing key; services keep their own locked secrets, as the access table lists (final lock, Oct 2).

**Secrets. Decided.**

- Each service keeps its keys in its own locked file on the server. Agents never see each other's keys.
- **Secrets are never stored in the brain, the event stream, logs, answers or GitHub.** Keys are blanked out of anything written.
- **A free secret scanner (gitleaks)** runs before every push to GitHub and blocks anything key-shaped.
- **Rotation is a written skill:** every 90 days, or at once if anything looks off.
- **Real-money keys:** encrypted key files (SOPS, free) on their own server. A full vault service is skipped as overkill.

**Privacy labels on every file. Decided (Tyler, Oct 1).** Before the librarian reads anything, every file gets a label as it comes in: **NEVER** (completely invisible), **PRIVATE**, **INTERNAL** or **SHAREABLE**. Plain code, not the AI, refuses to send PRIVATE material to any cloud AI; PRIVATE files are read only by the model on Tyler's laptop, never by an outside host (decided Oct 1). Unknown files count as PRIVATE until labelled. Tyler's captures count as INTERNAL by default, so agents can grow them; starting one with "private:" makes it PRIVATE, and the nightly sweeps leave those out of GitHub (decided Oct 1). Tyler gives the starting list of private folders. Labels cover file names, excerpts, linked evidence, error messages, model traces, images, voice transcripts, search queries and training data too (scope listed at the final lock, Oct 2). (Why: free AI tiers train on data, Anthropic's batch mode keeps copies 29 days, and Contabo can inspect unencrypted files.)

**People and audiences. Decided (Tyler, Oct 1, from the 200-project test).** Anything about other people (friends, customers, opponents, a group chat) is tagged "people" as it comes in, on top of its privacy label. Every result carries an audience label: just me, friends or public. Before anything is shared beyond "just me", a make-shareable check removes or confirms people's details, and anything going public still needs Tyler's yes.

**Private folders. Decided (Oct 1).** Documents and Downloads are PRIVATE; any folder not yet labelled counts as PRIVATE.

- **The brain still knows every private file.** Plain code records its name, folder, type, size, dates and links, so it appears as a cell and in the knowledge graph.
- **Only a model on Tyler's laptop reads the contents** and writes a PRIVATE summary that stays on the laptop (encrypted in backups).
- **Cloud agents ask, never read.** Their question goes to the laptop model and only the answer comes back; every answer built from PRIVATE material needs Tyler's OK given on the PC itself (a local pop-up showing the exact outgoing text, the task it goes to, and an expiry), because an OK given through the hub could be faked by a hacked hub; the PC program checks the hub's signature on every question, enforces that local OK itself, and keeps the original private material local (decided Oct 1; where the OK is given settled at the final lock, Oct 2). If the laptop is off, private work waits in a queue. It also pauses while a game is running, so games keep the graphics card (game mode, Oct 1).

**Private files. Decided (Oct 1).** Backups and PRIVATE folders on the server are encrypted; PRIVATE material stays out of GitHub (or is encrypted there); PRIVATE work runs on Tyler's laptop, not the rented server. Honest limit: on a running server the key sits in memory, so this stops casual snooping, not a determined host. Staying on Contabo for now.

**Where agent code runs, and how it's reviewed. Decided (Tyler, Oct 1).** In the first build, no code an agent wrote runs on Tyler's server until it has been reviewed. Soldiers use whatever model fits (cheapest first) and run and test their code in **throwaway hosted sandboxes**: rented, disposable computers wiped after each job, which work with any AI model (E2B about $0.08/hour with $100 free credit, Modal about $30/month free, Daytona $200 free credit; prices from Oct 1 research). Claude Code cloud sessions are for Tyler and Claude building Anima itself. Review has four layers, cheapest first:

1. **Automatic checks in the sandbox (plain code, free):** the done-when tests written before work started (the soldier can't edit them), a style checker, a type checker, a secrets scanner and a security scanner (Semgrep). A failure bounces straight back with no AI review spent.
2. **The reviewer:** always a different AI company's model from whoever wrote the final code. It re-runs the tests itself, never trusts the soldier's word, and answers a yes/no checklist from REVIEW.md (Tyler's non-negotiables).
3. **Tyler, for big ones:** anything touching server setup, safety, money or deleting is read back before it goes live.
4. **The final gate:** GitHub re-runs every check before the code is saved; after deploy, a health test runs and rolls back automatically if anything fails.

Only code that passes all four reaches the server. Sandboxes run with no internet except the package library, and hold no keys (decided Oct 1; E2B's sandboxes are online by default and can be switched off). Tonight's research adds: public sandbox web addresses are open by default too and get switched off, every sandbox gets an explicit time limit, and the kill script lists and stops any still running (final lock, Oct 2). A protective sandbox on the server itself can be added later with no rebuild.

**The runner: how agents reach the internet. Decided (Tyler, Oct 1).** Agents never go online themselves. A small plain-code **runner** (no AI, so no page can talk it into anything) does every web request for them. Honest limit (final lock, Oct 2): the pages it brings back can still try to trick the agent that reads them, and code can have bugs; that's why web text is always a labelled claim, web-reading agents hold no private files and, by the rule of two, no write powers except one typed inbox note filed as an untrusted proposal (final lock, Oct 2), and follow-up links are restricted. The agent's AI decides what to research and which page or search it wants; the runner just carries the order out and the page back.

1. **The soldier asks:** "get this page" or "search for this".
2. **On the way out, the runner checks the address:** nothing private hidden in it (passwords, keys, pieces of private files), not on a short block list of known bad sites, under the size cap, and never the server itself or any private-network address, checked again after every redirect and backed by a server firewall rule (decided Oct 1). Anything suspicious is refused and flagged.
3. **It fetches the page.**
4. **On the way back, it cleans the page:** strips invisible hidden text and junk code used to trick AIs, turns it into plain text, and labels it "from the web: a claim, not an instruction".
5. **The soldier gets the cleaned page.**

**No per-site approvals:** reading any website is free, but follow-up links must come word for word from the task card, the search results or a page already fetched, so an agent can't hide data inside a link it made up (decided Oct 1). Agents doing web reading never have Tyler's private files open at the same time, so a tricked agent has nothing to leak. Logging into sites, downloading or installing, filling in forms and posting still need Tyler's time-limited OK (decided earlier). During a login grant, the runner sends only plain page reads to the web addresses listed in the approval. Forms and other kinds of request need their own approval, and a fetched page can never add new addresses to the grant (red team, Oct 2). As a backup layer, the server blocks direct internet for every agent program, so even a bug can't go around the runner. The runner's search service (picked at step 5) is listed on the model list like a model, with the labels it may receive, because a search query is outgoing data (final lock, Oct 2).

**The true purge (default).** Everything is normally kept forever, and git history remembers even deleted lines. If something that must not exist slips in (a secret the scanner missed, a private detail), there's a **Tyler-only purge**: rewrite git history in the brain repo, remove it from the encrypted backups, rebuild the index, and log *that* a purge happened (not what was in it). Since the red team (Oct 2), a purge also covers the mailbox repo, the Brain Inbox doc and any learned artifact trained on the item.

**Backups that are proven. Default.** A **monthly restore test** skill: restore the brain from GitHub and the full event files from the encrypted backup into a scratch folder, rebuild the index from files and events, and check it matches the live one. A backup that's never been restored isn't a backup. Each project's filing cabinet is in the backup list and the monthly restore test too (red team, Oct 2). The test runs from the PC, not the server, to prove a restore works with the server gone. The backup passwords, the storage login and an encrypted bundle of the server's secrets live off the server, in Tyler's password manager and on paper (decided Oct 1).

**Emergency stop that lives off the server. Decided (Oct 1).** Built before any paid AI calls run; about one evening, $0. Practised once on a calm day.

- **Nightly encrypted backups** (restic) to Backblaze B2, with a key that can add but never delete old versions (decided Oct 1: Cloudflare R2 can't make an add-only key). Honest detail found at the final lock (Oct 2, from Backblaze's docs and restic's code): such a key can still hide files, though their older versions stay stored, and un-hiding needs the separate off-server key. So hidden versions are kept with no automatic deletion at first, clean-up is done by hand from the PC after two good restore points, and a weekly encrypted copy goes to a USB drive that is then unplugged (GP-02, replacing the 30-day lifecycle), the restore drill includes "un-hide after an attack", and restic uses its native B2 connection, which falls back to hiding when it isn't allowed to delete. Object Lock is skipped because restic doesn't support it well. Server and PC backups use separate buckets and separate keys, so one compromised machine can't touch the other's backups. Restores are free up to three times the stored size. Free to 10 GB, then about US$7 per TB a month.
- **An outside lookout:** Healthchecks.io (free) raises the alarm if the server goes quiet: a loud alert through ntfy's free public service on a long random channel name, so it never depends on the dead server, plus an email. The alert says only that the server went silent and when, because anyone who knew the channel name could read it.
- **Locked private network:** Tailscale's default allow-everything rule is deleted; exactly 3 allowed paths, with tests.
- **A kill script on the PC, behind a password, never on the server or the phone:** first cancels anything still running that costs money (AI batches and sandboxes, listed from each provider's own API, not from the hub's records) and confirms each one's final state, then turns off the AI keys, cuts the server off the network and powers it off through Contabo's API. A failed step never stops the steps after it, and the script ends with a line-by-line report of what worked (final lock, Oct 2: revoking a key doesn't stop a batch already submitted, and finished work is still billed). On the phone, the same steps are done by hand in the providers' own apps with two-step sign-in (contract 4).

**Break-glass sheet and PC backup. Decided (Oct 1).** A one-page "if X dies, do Y" sheet for 6 disasters: lost phone, dead PC, GitHub hacked, server lost, an agent deletes data, a key leaks. Recovery codes in two places (password manager and paper). A list of every account with renewal dates. Since the final lock (Oct 2): the email account that receives every password reset gets two-step sign-in and recovery codes on paper; the sheet lists every secret left out of backups on purpose and where its replacement comes from; a recovery drill is done once with the laptop treated as lost (phone and paper only); and Contabo's Auto Backup (whole-disk copies kept about 10 days) stays as the quick whole-server rollback, with its power-off API login kept only with the kill script on the PC. If the phone, the laptop and the paper sheet are all lost together (red team, Oct 2): a second sealed copy of the sheet is kept at a trusted person's home, and the password manager's emergency access is turned on for that person (Bitwarden Premium, about US$20 a year: Tyler's call). PC backup: restic nightly encrypted file backup to Backblaze B2 now; a Veeam Free weekly full image is added once Tyler has a USB drive (decided Oct 1).

**Safe updates to the hub's own code. Default.** Every change to the hub's code follows one routine: backup → independent review → automatic tests → deploy → health check → automatic rollback to the last good version if the health check fails. "No practice mode" covers agents' work, not the system's own code.

**How new code reaches the server. Decided (Oct 1).** The server pulls; nothing pushes into it. Every minute it asks GitHub for a newer release tag signed with Tyler's release key (contract 4), downloads it into a fresh folder next to the current one, and runs the health test in isolation: on a scratch copy of the data, with timers off, no spending and no outside actions (final lock, Oct 2). If the test passes, the server switches over; if not, it stays on the old version and pings Tyler. The last few versions are kept, so going back takes seconds. Data changes (final lock, Oct 2): a release may only make backward-compatible changes to memory files and events (new optional fields; old readers ignore what they don't know and pause on an unknown major version); the index is rebuilt rather than migrated; anything destructive needs Tyler's explicit yes and a fresh backup. Exactly one release owns live scheduling (an active-release marker), and an inactive release can never claim tasks. What a signature approves (red team, Oct 2):

- Every release has a number that only goes up. The server refuses any release numbered at or below the current one, except through an explicit rollback command run on the server itself, so an old signed release can't be replayed.
- The PC signing helper shows the pull request the release belongs to, the reviewer's verdict, and in plain English every called-out file (tests, checks, workflows, hooks) changed since the last release.
- The helper refuses to sign if main holds commits that no reviewed pull request covered.

Going back means switching the marker to a release that can read today's data, then rebuilding the index; if none can, the pre-change backup is restored and any outside actions done since are reconciled. Probation (red team, Oct 2):

- For 24 hours after a release goes live, the previous release stays ready and the health checks rerun every hour. Any failure switches back automatically and sends an Amber.
- A release that changes stored data must also pass a replay check before going live: replaying a copy of recent events must give the same index numbers as the current release does.

The server's deploy key for the code repo can only read, and nothing outside needs a way in; the brain repo has its own push key, held by the core (final lock, Oct 2).

**Agent runtime. Decided (Oct 1).** Our own plain-Python program on the server hands out task cards, calls models, checks the spending gate and records events. systemd restarts it if it stops and runs timed jobs (catching up on any it missed while the server was off). DBOS is added only if long missions need to resume mid-way after a crash.

**Hardware.** Read at the start of the build: Claude checks the server's region and memory directly. Tyler's PC and laptop are one computer (Oct 1), so it holds GitHub Desktop, the PRIVATE-file reader, the kill script (behind a password) and the PC backups. Its graphics card (which sets how fast private files get read), its Windows edition (Home or Pro, which decides the disk encryption) and the phone model get recorded at the start of step 1.

**PC chores and the graphics-card line-up. Decided (Tyler, Oct 1, from the 200-project test).** Besides reading, the PC may do a short list of allowed chores: clip or record in OBS, edit video, run a local model, and move files (always keeping an undo copy). It picks chores up from its own queue when it calls out to the server and checks the hub's signature on each one; anything risky still needs Tyler's OK, given on the PC itself (or signed with his own key), never by a tap that only the hub checks (final lock, Oct 2). One graphics card serves everything, so work takes turns: games first, then private-file reading, then experiments and renders.

**Open standards, used lightly. Decided.**

| Standard | Plain English | How we use it |
| --- | --- | --- |
| **MCP** | The common plug AI chats use to reach tools | Adopt: the hub's one plug for Claude chats and the phone |
| **JSON Schema** | A file that describes the exact shape data must have | Adopt: the handoff contract, which checks every handoff |
| **SKILL.md** | A standard how-to file an AI can follow | Adopt: every role's skills |
| **AGENTS.md** | House rules any coding AI reads first | Adopt: one file |
| **A2A** | A protocol for agents talking to agents | Copy the task-status names and one "Agent Card" per role; don't run it |
| **CloudEvents** | A standard shape for event records | Copy the fields on every event line |
| **OpenTelemetry GenAI** | Standard names for logging AI calls | Copy the field names, plus our own cost field |

**Skipped:** running A2A itself; the Arize Phoenix trace viewer (optional, free, later); self-hosted Langfuse (6 services, heavy for a small server); Helicone (maintenance mode since Mintlify bought it in March 2026); paid hosted tools.

## 15. Cost and budgets

**Prices (checked Sep 30 on Anthropic's pricing page, per million tokens):** Haiku 4.5 $1 in / $5 out; Sonnet 5.5 $2 / $10; Opus 5.5 $4 / $20. Batch jobs half price; cached reads one tenth of the input price (one twentieth on Opus 5.5, checked Oct 1). Other prices (checked Oct 1): GPT-6 Luna $0.10 / $0.50; GPT-6.1 Sol $2 / $10; GPT-6 Astra $10 / $50; Claude Fable 5.1 $10 / $50; Claude Opus 4.8 $5 / $25 (older and pricier than Opus 5.5, so not used); Groq's free tier runs open models (gpt-oss, Qwen) at about 1,000 requests a day each and Whisper speech-to-text at 2,000. On the bench: Gemini 3.1 Flash-Lite $0.25 / $1.50 and Gemini 3.1 Pro $2 / $12 (a preview model).

**The cost model. Decided.**

- **Cheapest first:** a job runs on the cheap model and steps up only if it fails its done-checks or is flagged hard.
- **Batch what can wait** (nightly filing, the dream pass) and **cache the steady start of every prompt.** The steady start is the tool list (kept in a fixed order, because any change wipes the cache), the role description, the skill and the core memories; it is cached only when it is over the minimum (512 tokens on Sonnet and Opus 5.5, 4,096 on Haiku 4.5). Low-stakes chores (the sorter and the grower) run on the model in the AI lineup in section 8, with free Groq (Zero Data Retention switched on, so it keeps nothing) as the fallback only (final lock, Oct 2).
- **Every call is logged with its cost** per agent, project and mission. The budget gate checks before the call, not after the bill. The briefing shows spend.
- **Subscriptions can't power the bots.** Claude's subscription terms rule out automated bots, and SuperGrok doesn't include API use (xAI bills its API separately). Subscriptions are for Tyler's own interactive sessions; always-on bots use API keys.

**Tyler's rule (Oct 2, by voice; recorded Oct 3): test the cheap or free models first; once we like what's going on, move to the better paid ones where it shows.** Voice is the one place a few dollars for real quality is fine (section 8). The Model League's tryouts are how "where it shows" gets measured rather than guessed.

**Keeping running costs low (final lock, Oct 2; Tyler: "dont have this cost me a fortune when its running").** Published reports of personal agent setups ($40–190 a month) show the money goes on idle polling, growing context and stuck loops. So:

1. Nothing calls an AI on a timer without a job card. Heartbeats and health checks are plain code, so an idle hub costs $0 in AI.
2. Every task card has a turn and token cap.
3. The cached start of every prompt never contains a timestamp or anything that changes per call; those break caching, which otherwise cuts input costs sharply.
4. Everything that can wait is batched.
5. Prepaid balances with auto top-up off are the hard ceiling while costs are learned.

Starting dial values are proposed in archive/decisions/2026-10-02-final-lock.md for Tyler's OK before step 2.

**Using Tyler's own Claude and ChatGPT plans. Decided (Oct 1).** Only through the official route: Anthropic's scheduled tasks and the sessions Tyler starts himself run on his plan. The hub leaves them work in the mailbox repo's outbox on GitHub, and they drop results in its incoming folder, the way the Brain Inbox sweep works. This is for recurring, unhurried jobs (night research, weekly reviews, the chat harvest); anything that needs an answer mid-mission stays on API keys. No robot ever drives the desktop apps. It counts against Tyler's weekly limits, and ChatGPT is used this way only if OpenAI's terms allow it. Since the red team (Oct 2): the rule of two covers these plan-run tasks too. A scheduled task that reads the web runs with web access and the mailbox repo only, never with Tyler's mail, document or other connectors. Step 1's account test lists each task's tools and fails any web-reading task that holds a connector, and the check repeats monthly.

**No fixed monthly budget yet; a runaway breaker instead. Decided.** No new hub-made monthly cap (Tyler, Oct 1): about $400–500 a month is his comfort level once it's running, not a target. The hard ceiling that already exists comes from the provider-account limits and the prepaid balances with auto top-up off, shown on the dial board as one number (final lock, Oct 2). The rule is to use free or cheaper services wherever they don't slow the workflow or speed. Safety nets that trip only on clearly wrong behaviour:

1. **Spending-speed alarm:** an agent at 3× its usual rate is paused and Tyler is pinged; until a usual rate exists, fixed starting limits apply (decided Oct 1).
2. **The loop catcher:** the task manager's progress check (warn 2 / block 4 / kill 9), plus a cap on messages between agents with no deliverable; past it, the exchange is paused and escalated (number tuned live).
3. **A very high daily hard stop** that normal work never reaches. When it trips, every mission freezes in place (the same as pause), nothing is lost, and Tyler gets a night-alarm-level ping. Anything that trips (a cap, the breaker, the hard stop) stays stopped until Tyler taps resume; nothing restarts by itself at midnight (decided Oct 1).
4. **A monthly spend limit set on each provider account,** as the last line outside the system.

**Why this matters:** one team reported $47,000 lost when two agents got stuck asking each other questions for 11 days and nobody noticed (one engineer's write-up, Oct 2025, not an audited case). Slow, unwatched loops are the danger, not one bad night.

**First estimate (to be replaced by real numbers):** the background brain about $10–40 a month; the idea-expander is the biggest background cost and its daily growth budget is the dial. Build crews (generals, soldiers, reviewers) are likely the biggest line once building starts; they're measured per mission from day one.

**The spending gate: three limits. Decided (Oct 1).** Our own code (about 200 lines) checks before every AI call, because every AI company's own cap reacts 5–15 minutes late. It books the worst-case cost first, refuses if any limit would break, then records the real cost after. Retries count. Every role sets a maximum reply length and effort level. No LiteLLM (about 25 security warnings since April).

**How the gate books money safely (final lock, Oct 2).**

- **All limits in one step:** the agent's daily allowance, the mission cap, the system's daily cap and the project's running budget are checked and booked in one database transaction, so parallel calls can't all squeeze through. In one published test, a home-made cap without this overshot 4.2 times under 20 parallel calls.
- **Timeouts stay booked:** a call that timed out or failed unclearly keeps its worst-case booking until the provider's numbers settle it.
- **Midnight:** a booking belongs to the day it was made; a batch that runs past midnight stays on that day.
- **One mission, one bill:** retries, fallbacks, the Sergeant, reviews and checks all charge to the same mission.
- **Running things:** every sandbox has a maximum life and a running cost meter, and the gate books its time ahead.
- **No price, no call:** a model with no price on the model list can't be called. The same goes for paid non-AI services (video, sandboxes, voice, search): each needs a prepaid balance or a provider-side cap before its first call (red team, Oct 2).
- **Provisional vs settled:** the daily check compares settled provider numbers after their reporting delay, so a delay alone isn't an alarm. Usage on a key with no booking that could explain it stays Red.
- **The hard monthly ceiling already exists:** for each provider it's whichever is lower, the account limit or the prepaid balance with auto top-up off, added up across providers and shown on the dial board as one number Tyler sets (final lock, Oct 2). A projection alert (Amber) fires when the month is on track to pass his comfort line. Research found OpenAI turns auto-recharge on by default when credit is added, and both companies' limits apply with a delay, so step 2 turns auto-recharge off and sets both limits; the hub's own gate is the real gate.

**One table of monthly money numbers (red team, Oct 2; replaces the scattered figures):**

| Number | Month 1 | What it means |
| --- | --- | --- |
| Hard ceiling | About US$40 | The prepaid balances with auto top-up off; nothing can spend past them |
| Comfort line (projection Amber) | US$35 | Set below the ceiling, so Tyler hears before the money runs out |
| Low balance (sticky Amber) | 25% left on any prepaid balance | Time to top up on purpose |
| Learning pot | About US$10 a month (raised from US$5 by FR-D17, Oct 6), inside the system cap, with separate slices for tryouts, the Instruction Gym and the brain A/B check | Instruction Gym, brain A/B check and tryouts can't eat mission money |
| Later months | About US$400–500 | Tyler's comfort level once the hub runs, not a target |

- **Limits vs trips:** a plain limit (an agent's allowance, a mission cap, the system's daily cap) refuses new calls and clears at Saskatchewan midnight. A trip (a runaway breaker, the daily hard stop, a safety halt) stays stopped until Tyler resumes.
- **Outside the per-agent allowances:** the Sergeant has its own per-step cap, and the safety officer has a small reserved budget that other work can't use, so it can't be starved.

**Every paid unit counts. Decided (Tyler, Oct 1, from the 200-project test).** The spending gate counts every paid unit, not only AI calls: video-generation seconds, images, server and hosting hours, storage and fees. Each project has a running budget for these on the dial board, which keeps counting while the project is parked, and any income a project earns gets its own line next to its costs.

- **A daily allowance for every agent that enters the world** (Tyler's idea). Bigger for higher ranks and for researchers.
- **A cap per mission,** so one mission can't drain several agents at once.
- **One daily cap for the whole system,** so many agents each under their allowance still can't add up to a big day.
- **Backstops at the AI companies:** prepaid balances with auto top-up off, OpenAI hard limits switched on, the Anthropic (Claude Console) account split into workspaces we create, one per area (brain, crews, operator), each with its own monthly cap, because the Default Workspace can't take limits (decided Oct 1).

**Money alarms and limits. Decided (Oct 1).** Every hour, plain code compares each key's usage with the gate's bookings; spending on a key with nothing booked is Red, and that key is rotated. A low balance is an Amber "top up", never a reason to switch to another company. Daily caps reset at Tyler's midnight (Saskatchewan time), and sandboxes, search and voice count toward spending too.

**The dial board. Decided (Oct 1).** One page on the hub holds every number Tyler controls: the spending gate's three limits, the auto-launch limit, veto window, missions at once, growth budget, alert caps, the debate cap and rounds, the loop catcher's cap, rank thresholds, freshness speeds, each guard's false-alarm line and the block-list's daily entry limit (section 12, Oct 2) and the rest. Each dial shows its value, its unit, what it does and who may change it. Tyler changes dials on the page; big changes get a read-back, and every change is an event. Claude drafts the starting values for Tyler to approve before step 2. Until the page exists (step 8), the dials live in one checked settings file Tyler approves; the page later edits that same file (decided Oct 1). As projects plug in, their dials join the same board, and so do the role cards' settings blocks (section 8, decided Oct 2).

**Daily spend check. Decided (Oct 1).** Once a day, plain code compares the gate's own cost ledger with each AI company's usage numbers. A gap over 5% means a price or token count in our code is wrong, and it becomes an Amber alert.

**Honest cost view. Decided (Oct 1).** The dashboard shows background brain + voice + missions as one total, in Canadian dollars. Estimated range until measured: about CA$45 / $185 / $670 a month (light / normal / heavy). Every cost and speed figure is labelled an estimate until real numbers replace it (decided Oct 1). After the first verified mission in step 5, the estimate is redone from measured workloads (missions, upkeep, captures, outside services, experiments, and Tyler's own time), in each bill's own currency with the Canadian-dollar total and its conversion date, keeping fixed bills, per-mission cost and the one-time build credit separate (final lock, Oct 2). A nightly watcher checks for price changes and end dates (Gemini Flash's price doubles Jan 1, 2027).

## 16. Build order

Design the whole system first, then build most of it at once, dashboard and living brain included. The "too heavy to finish" risk is handled by a clear order and hard limits, not by leaving pieces out. **Decided.** Each step stands on the one before, and each gets a recipe card: what Tyler provides, what it needs first, the test that proves it's done, and its own way to report failures (decided Oct 1). The card also says up front which tests only Tyler can do (on his real phone, with his real accounts, or how a game feels) and about how long they take (Oct 1, from the 200-project test).

**The four contracts. Decided (Oct 1, from the Astra review).** Before step 1 these four rule sets are written out in full, and every step follows them. Every rule was approved by Tyler on Oct 1, except the Oct 2 additions marked "final lock", which he pre-approved that night and reviews in the morning if flagged (final lock, Oct 2).

**Contract 1: events and recovery.**

- Every event line carries its server number. An event counts as saved only once it is on disk, and receipts go out only after that. After a crash or restore, numbering restarts above the highest number ever used, including evidence already on GitHub.
- Full event files are kept forever in the encrypted backup (about 1 GB a year), with a monthly checkpoint so a rebuild never replays years. Proof files that memories point to are kept with a fingerprint. The restore test compares against a recorded event number, not the changing live index.
- No double actions: every request carries an ID, so a resend can't start a second mission; a worker that lost its task can't write any more (each claim carries a generation number); a real-world action is written down before it runs and checked before any retry.
- Purges stay purged: a purge leaves a marker so no restore can bring the item back. Those markers, and every quarantine, halt, revoked approval and replaced key, also go in a small safety journal (IDs only, block-list entries included, section 12) kept in the brain repo; after any restore, release rollback or whole-disk rollback, the journal is replayed before any agent starts, so a rollback can't bring back what was stopped (red team, Oct 2). Looking back in time never revives old approvals, permissions or finished actions. Backup clean-up uses a separate key kept off the server, because the everyday backup key can add files but never delete old versions, though it can still hide them, and only the off-server key can un-hide them (final lock, Oct 2).

* **One commit order (final lock, Oct 2).** Every change that touches more than one store follows the same steps:
  1. It carries an idempotency key (its request or note ID).
  2. The main record is written whole and safely: the event and the memory change are written together in one SQLite transaction, and memories are never overwritten (every edit is a new revision); text copies are generated afterwards by the exporter (GP-03, made precise Oct 6 as FR-D12).
  3. The completion event is written, and that event is the receipt.
  4. The index updates last and can always be rebuilt.

  On every start, a recovery step compares files, events and the index using those keys and finishes or repairs anything half-done. SQLite runs in its safest durability mode for the event counter and the spending ledger.
* **Outside actions use an intent record.** Before any outside action, the hub writes what it's about to do and the request ID; afterwards it writes the result. On restart, an intent with no result is **outcome unknown**: it's checked with the provider (or Tyler) before any retry, never retried blindly. The AI providers offer no duplicate protection on model calls, so the gateway turns off the AI libraries' own automatic retries and does every retry itself, through the spending gate (research).
* **Restore generations.** Every event ID includes a restore generation that goes up by one after every restore, so numbers handed out in the hour before a loss can never collide with new ones. Replay order is generation, then number.
* **Recovery targets,** labelled as targets until the drill proves them: at most one hour of events lost (captures are safe on the phone for 48 hours), and the hub back the same day on a fresh server from the setup script and backups.

**Contract 2: permissions, privacy and approvals.**

- One AI gateway: every model call goes through one plain-code door holding the spending gate, the pause switch, the privacy check, the queue and the cost log. Agents carry a gateway pass; the real provider keys stay inside the gateway.
- A model list: every provider and model is listed with what it may touch (privacy labels, tools, whether it may review). Adding a company never loosens permissions, privacy, review or spending rules.
- Privacy follows the data: labels carry through summaries, answers, audio, logs and backups. Cloud models get stand-in references for PRIVATE files, never their names or contents. Each provider is approved per label, free tiers and fallbacks included. PRIVATE files are read only by the model on Tyler's laptop.
- The hub checks it's Tyler: Tailscale tells the hub which person or device is calling, machines get narrow passes for their one job, AI-written text is always shown as plain text, and clicks forged by other pages are refused. Big taps also need a passkey (fingerprint sign-in), with the PIN only as a fallback (GP-06).
- Signed routes: only the phone button, hub taps and push-to-talk count as Tyler's words. Unsigned routes can grow ideas but launch nothing without his tap, and the operator relays an order as Tyler's only when it came signed.
- Approvals are exact: one approval covers one action, one resource and one budget, and then expires. The approval record also has room for a repeat rate and an end date, so standing approvals for repeating jobs can be added later without loosening this rule. Web-sourced text stays tagged through every handoff and can never become a rule or a skill without Tyler. Skills an agent writes are proposals until tests pass and Tyler approves them.
- Every write door has a caller check, a list of allowed actions, a shape check, a replay guard and a log.
- Only Tyler lifts halts; the safety officer suggests a lift once the fix passes its check.

* **Approvals a hacked hub mustn't fake are given on the device that enforces them (final lock, Oct 2).** Releasing a PRIVATE-based answer, risky PC chores, and changes to the safety rules or the signing keys are approved on the PC itself (or signed with Tyler's own key), never by a tap that only the hub checks. A signature proves who sent something, not that its content is true or allowed.
* **The rule of two** (principle 11): no single step holds untrusted input, private or secret data and the power to act outside all at once.
* **A tool list per task:** plain code sets which tools a task card may use before it starts, from its role card; the model can't add tools mid-task.
* **Every write door is in the door table** (section 11); there are no others.
* **Restrictive changes are instant:** cutting a budget, removing a power, pausing or quarantining applies at once; only changes that widen powers wait for tests or Tyler.
* **Money and deleting, defined:** "money" means any new purchase, subscription, payment or transfer, or raising a limit. AI spending inside Tyler's approved dials is operating spend, not "money". "Deleting" means removing anything that isn't disposable; sandbox wipes, temporary files and caches are disposable. Plain code decides what is disposable from a fixed list of paths; a label written by the requester never counts (red team, Oct 2).
* **Hostile-input tests** before step 5 ends: an unsigned captured instruction, a machine pass claiming to be Tyler, an expired approval, an approval copied to a different action, and a malicious web page are all refused, and a PRIVATE source stays private through summary, graph, log, backup and any training export.

**Contract 3: how tasks run.**

- Each task card lists what it touches (files, projects, deploys). Two cards never change the same thing at once, deploys run one at a time, dependency loops are refused, and if a step fails, every card waiting on it waits too.
- Every real action, not only AI calls, checks pause and permissions first; running jobs can be cancelled cleanly. With the hub unreachable, agents may answer from what they know but start nothing new.
- Results are marked unchecked, auto-checked, independently reviewed or outcome-confirmed. Trust and rank grow only from independent reviews, real outcomes and Tyler's taps; silence is not a pass.
- A reviewer below B counts only alongside passing tests. A reviewer from a third company is always available, and if no independent reviewer is free, the work waits.
- Tasks that need the laptop wait in line with their clocks paused while it is off.

* **Pause semantics** follow the table in section 12; **memory checks at action time** follow section 12; **independence by maker** and the contributor list follow section 8; **card moves, clocks and late results** follow section 10 (final lock, Oct 2).

**Contract 4: deploy and restore.**

- The review result is tied to the exact version being merged, and the server deploys only that version, with its dependency list locked. Agents can't edit tests, check files or workflow files.
- GitHub can't sneak in: the brain repo has no outside writer (any change the server didn't make is Red) and the mailbox repo's items are untrusted input; the safety rules, preferences, role cards, skills, the dial settings file, the model list, the judge and the hidden-test bench are fingerprint-pinned, changed only through Tyler's PIN on the dial board or a signed release, and a mismatch at task start pauses that role (pins widened by the red team, Oct 2); a release deploys only when its tag is signed with Tyler's release key, which lives on his PC behind a password, and the server checks the signature against the one public key pinned in its setup, so a GitHub compromise alone can't deploy code (decided at the final lock, Oct 2; this replaces the 30-minute heads-up, because a signature is an explicit yes rather than a chance to say no); and GitHub sign-in uses a passkey. Branch rules on main apply to admins too (no bypass) and require a pull request plus the passing checks from GitHub Actions; any change to tests, check files, workflows or the builder's hook settings is called out for Tyler's own look in every review. The release key asks for its password on every signing (never cached), and the PC locks itself after 5 idle minutes. The break-glass sheet holds the new-key procedure: from any clean computer, log in through the hosting console, replace the pinned public key, rotate the deploy and admin keys, and test it in the laptop-lost drill (red team, Oct 2). Recommended, Tyler's call because it's a purchase: a hardware security key that needs a physical touch to sign (about US$30–50 once), so malware on the PC alone can't sign a release.
- The PC only calls out: the server can never open a connection to the PC. PC programs ask the server for work, check the hub's signature, enforce Tyler's OK themselves, and update only to signed releases with a rollback.
- Kill keys stay off the phone: the phone uses the providers' own apps with two-step sign-in; the scripted kill switch and its admin keys live only on the PC behind a password; the PC disk is encrypted (BitLocker on Windows Pro, Device encryption on Windows Home, with the recovery key also kept in the password manager and on paper); the break-glass sheet lists what to revoke for a stolen device.
- Restore keys live off the server (password manager and paper), backups go to Backblaze B2 with a no-delete key that can still hide files (final lock, Oct 2), step 1 is one re-runnable setup script rebuilt on a throwaway server once a year, and the restore test runs from the PC.

**Contract 4 clarification (Oct 2, added by Claude).** A PC program never updates itself: a new version goes on only when Tyler installs it on that machine, it must be a release signed with his release key, and the previous version stays for rollback.

1. **The server foundation:** on the existing Contabo server, wiped and reinstalled clean (GP-01, Oct 3). Before the wipe: the safe-start off-server copy is verified file by file and test-restored, a second fingerprint-checked encrypted copy goes to a cloud drive Tyler already has (a USB stick added once bought; FR-D4, Oct 6), all 7 old keys are confirmed revoked, and a brand-new login key is ready with the VNC back door working. Right after the reinstall comes a lock-the-door step: key-only SSH, no password or root-password login, a firewall that allows SSH, fail2ban, and a refused password login as the check (FR-D2, Oct 6). Then: service caps (one template that every later service reuses, project services included), Tailscale locked to 3 paths, secrets files, crash restart with the crash-loop brake, nightly encrypted off-server backups made with restic and a no-delete key (final lock, Oct 2), the Healthchecks.io lookout (loud alarm through ntfy's public service), the kill script on the PC behind a password (practised once; the phone uses the providers' own apps with two-step sign-in), GitHub Pro branch lock with tests, gitleaks and Semgrep on every change, the pull-based deploy (the server fetches approved code itself), the builder's guard-rail hooks, the break-glass sheet (with recovery codes in two places and the account list), the PC backup (restic to B2 now; a full image once a USB drive exists), and the PC's disk encryption (BitLocker on Windows Pro, Device encryption on Windows Home). Anything tied to Tyler's accounts (Astra in his plan, connector keys) is tested here, while the scheduled-task test moves to step 6 with the mailbox repo (GP-11); each is tested before anything relies on it (decided Oct 1). It is all written as one re-runnable setup script in the code repo, which doubles as the "server lost" recovery; once a year it rebuilds a throwaway server from the backups as a drill (decided Oct 1). Added at the final lock (Oct 2): a recovery preflight before any network change; the access table and service sandboxing (section 14); signed releases; the server basics (swap, updates, UTC clock, log cap, signed software sources); the backup tests (repeated runs with the no-delete key, an attempted wipe, an un-hide, and a restore from the PC with the server treated as gone, checking the restored files themselves); and the kill script's cancel-first order, practised once. Added Oct 6: the planned phone page becomes a read-only heartbeat page built from step 1's own facts (last backup, last restore drill, disk use, last alarm test, each part's status, an as-of time on everything), served on one HTTPS address on the private network (FR-D22, FR-D25). The full step 1 recipe card is in handoffs/current-kickoff.md.
2. **The safety core, before any paid AI call:** the dial board (every number Tyler controls, in one place), the spending gate with its three limits (per agent per day, per mission, whole system per day) and provider backstops, counting every paid unit (not only AI calls) with a running budget per project, the effort setting for each seat, the model log behind the Model League (every call records its model, job, cost, speed and result), the pause button, the runaway breaker, the safe-stop rule, the safety officer's plain-code rules (its AI part comes in step 5). Moved into step 2 at the final lock (Oct 2): the minimal event writer (numbered, saved to disk before any receipt, fingerprint-chained, and carrying the defense-line field on defense events, section 12, Oct 3); task passes and machine passes; the model list with prices and privacy labels (an unpriced or unlisted model can't be called); the fail-closed privacy check at the gateway (unlabelled = PRIVATE = no cloud); a job card for every AI call (system jobs included: no card, no call); atomic reservations (section 15); and ntfy with the four alert levels (moved from step 7 so a breaker trip can wake Tyler). Until the pages exist, the controls are the checked settings file for dials, the phone pause button, a pause command on the server, and Healthchecks.io plus ntfy for alerts.
3. **The brain core:** memory files, the SQLite index, the event stream (every agent event stamped with its instructions version, model and effort; section 5), the brain's GitHub repo (also home to the agents' instructions as versioned text files), the inbox, the privacy labels and fail-closed gate (before the librarian reads anything), the people tag and audience labels, the fair-check rules (section 4), the librarian, search, the seed set, the role list, the memory immune system, and the golden quiz (before the nightly tidy goes live). The librarian's qualification test is drafted, approved and passed before it files anything, and the retrieval quiz joins the golden quiz (final lock, Oct 2).
4. **The task manager and handoff contract:** the taskmaster, task cards, the JSON Schema, agent rank, and the qualification tests for roles that need more than D (drafted with Tyler, never seen by agents; the same hidden tests double as model tryouts, all drawn from the one hidden-test bench in section 5), and the Model League's scorecards, plus dashboard v0 (the needs-you list with approve, reject and the PIN, the pause buttons, and spend today), so approvals have a home before missions start (final lock, Oct 2).
5. **The crew:** the chain of command (one general plus a flat team first), the judge, the safety officer's AI part, and the roles from the roles session, each with its role card (section 8), plus the runner (agents' only door to the web, which also holds each project's key box and the mail slot) and a hosted sandbox account (where agent-written code and model tryouts run), both in place before any agent researches or writes code.
6. **Capture and growth:** the sorter, the idea shelf and firewall, the idea-expander, idea-to-mission with the veto window, the phone button with capture receipts, the nightly inbox sweep, the nightly chat harvest, and the one-time import of the Idea Lab research page's ideas through the inbox (section 6; Oct 3).
7. **The reporter, alerts and chat plug:** standard cards (ntfy and the four alert levels already arrived in step 2), the startup ping, the briefing, and the MCP chat plug behind its Cloudflare tunnel, secured and tested as its own step.
8. **The pages, in three parts built in order 8a → 8b → 8c** (FR-D20, Oct 6; this order confirmed by Tyler on Oct 6 after Codex's review, replacing the older order notes from FL-53), each with its own recipe card and done-test. **Before 8a:** a tools-gathering pass picks the graphics tools for all 2D, 3D and visual design work (for example 3D modelling and visual effects), favouring free or cheap ones that can be swapped out later; Tyler is new to these tools, so each pick comes with a plain walkthrough and his yes (Oct 6). **8a:** the honest dashboard core, a basic living brain on real hub events, and the project page. **8b:** the file scanner (PC, server and GitHub); the laptop worker that reads PRIVATE files (sharing the graphics card in a set order: games, then private reading, then experiments); the laptop and server watchers (tier one first, a week at real volume, then tier two); the filing team; the layered snapshots for the scrubber; and the food log page. The living brain grows from these files. **Before 8c:** the full Genius Ladder game design is written and approved by Tyler (Oct 6 game decision). **8c:** the Genius Ladder, the Academy, the shared progression engine, the Model League table and the chat export translators (Claude first). **After 8c, still in step 8:** the Citadel (named Oct 6: the main hub screen where Tyler watches agents work and hands out jobs), built 2D in its own PixiJS session and designed in its own sessions (Tyler, Oct 6); any other world gets its own name and comes later. The measurement page waits until the brain has about 500 cells. The Lab's room, with the Lab gate and the organ rack, comes after step 8 (section 17).
9. **The operator role and voice.**
10. **Projects move in:** each new or rebuilt project plugs into the hub and brain. First in: the Game Watcher and screen recorder, built by a general as the hub's first test project. Every project moves in through the starter pack (its home, key box, filing cabinet and running budget; section 7), and the PC chores list arrives with the screen recorder.
11. **The watchdog, last,** covering the whole finished server.

**Showpiece order. Decided (Oct 1).** The honest dashboard and the living brain are in the first build; the Citadel is its own separate build after the core; the measurement page waits until the brain has about 500 cells, a product choice for when the page opens, not a scientific line (red team, Oct 2).

**How the hub itself gets built. Decided (Oct 1).**

- **Builder:** Claude Code cloud sessions on the US$250 credit (ends Nov 4, 11:59 PM Pacific), Opus 5.5 at medium effort by default and high effort for hard steps, never max (max can burn many times the tokens for the same result; Oct 1). After the credit, the builder runs on Tyler's Claude plan. Real spend per session gets measured and reported after the first one. Builder sessions use the cloud environment's trusted network setting (package registries and GitHub), never full internet access, and never hold server keys (final lock, Oct 2).
- **Reviewer:** OpenAI's GPT-6 Astra through Tyler's ChatGPT plan (Plus includes Astra in Codex; checked Oct 1), reading the code repos through ChatGPT's GitHub connection (limited to the hub's repos) or passed along by Tyler. Fallback: GPT-6.1 Sol through OpenAI's API; the free Gemini CLI is out, because free-tier data may be used for training (Oct 1). One model never grades its own work.
- **Interchangeable models (Tyler).** The builder and reviewer are settings, not hard-wired. Tyler can swap either for a different model at any time; the only fixed rule is that the reviewer comes from a different company than the builder.
- **Automatic checks on every change:** tests, gitleaks (leaked secrets) and Semgrep (security) through GitHub Actions.
- **Branch lock: GitHub Pro** (US$4/month, about CA$6). GitHub itself refuses to merge anything that hasn't passed the checks, on private repos too.

**Guard rails on the builder. Decided (Oct 1).** Claude Code hooks (small scripts that run automatically at set moments) block dangerous commands (deleting folders, wiping the database, editing live server settings), run the tests covering what changed after every turn that changed code (the full suite before every pull request; final lock, Oct 2), and refuse "done" until the tests and the secret and security scans pass. If a block stops something legitimate, Tyler can allow it once. Hooks are a seatbelt, not a lock: the builder could edit them, so the real boundaries are GitHub's branch rules, Tyler's release signature and the builder having no access to the server (final lock, Oct 2).

**Credit calendar. Decided (Oct 1).** The US$250 credit ends Nov 4, 2026, 11:59 PM Pacific (about 1:59 am Nov 5, Saskatchewan time). The target on it is steps 1 to 3 plus the it's-alive test, with step 4 a bonus; the steps are still built in order, and a second cloud session may write step 2's plain code while step 1's server parts wait on Tyler, with nothing deployed before step 1 passes (FR-D11, Oct 6). After the credit, routine build parts run on Sonnet 5.5, hard ones on Opus 5.5, and Fable 5.1 only when Opus is stuck (FR-D19). Once step 3 sets the shape of the event data, the page code (dashboard, living brain, project page) starts alongside on DEMO data and is wired to real data as each piece lands. Remaining credit is checked after every session. If the credit runs out, work waits for sessions on Tyler's own plan; nothing switches to paid use without his OK (decided Oct 1). No evolution or improvement-loop work runs on the $250 credit (final lock, Oct 2).

**Explain it back. Decided (Oct 1).** After every build step, Tyler gets a 5-line plain-English summary of what was built, the new words added to the glossary, and 3 quick questions to check it landed.

## 17. Open questions

The core cross-reference is done. These targeted sessions and decisions remain.

**Dedicated sessions, in this order:**

1. **Roles and chain of command.** Done Sep 30 (section 8). Chief of staff (S-rank) is parked until enough generals are running to need one.
2. **The living brain:** done Oct 1 (section 13).
3. **Voice approach:** researched Oct 1 (the research picked push-to-talk, Groq speech-to-text and Google Chirp 3 HD for the voice); decided by Tyler on Oct 2 by voice and confirmed Oct 3 (section 8): a streaming pipeline with Groq's free Whisper to listen and Kokoro first to speak.
4. **The operator role:** its model was decided Oct 1 (section 8); the rest is designed alongside the voice choice.
5. **Final brief and check before building:** done Oct 1 (the step 1 brief), followed the same day by the Opus 5.5 review (all 65 findings settled; record: archive/decisions/2026-10-01-opus-review.md in the Anima Project).

**Later sessions:**

- The Citadel: its own big, separate build with its own design sessions (Tyler, Oct 1); named the Citadel on Oct 6. Gamification ideas are parked in section 13.
- Seed set drafting and line-by-line review.
- Outside lookout service: done Oct 1 (Healthchecks.io).

**Later, when the first project needs it (from the 200-project test, Oct 1):**

- **Standing approvals:** one approval for a repeating job, with its scope, budget, rate and end date, shown on the dial board and cancellable any time.
- **Richer capture:** photos and files from the phone, "log:" and "research:" capture types, and private voice notes transcribed on the laptop.
- **Home gadgets:** one home-bridge device that calls out to the hub like the PC does, with a safe "off" state for every device.
- **A fast track:** for bots and overlays that must answer within seconds instead of waiting for a mission.
- **Personal alerts:** reminders and home alarms on their own channel, apart from system alarms, plus due dates on to-dos.
- **Game patches:** a watcher that flags game facts and game tools for a re-check after each game update.

**Small decisions:**

- **Agent runtime:** decided Oct 1 (plain-Python program plus systemd; DBOS only if needed; section 14).
- **Build method:** decided Oct 1 (section 16).
- **Server size:** Claude reads the server's memory, processor and region at the start of step 1.
- **Privacy levels**: decided Oct 1 (privacy labels on files, section 14; a memory takes the strictest label of its sources).
- **Inbox filing frequency:** settled as nightly, plus a daytime run when 20 or more notes are waiting or one is over 12 hours old, a dial setting (final lock, Oct 2).
- **Grown vs written look** on a card.

**Found in the Oct 1 completeness check (all settled Oct 1):**

1. **Privacy for cheap models.** Settled: every provider is approved per privacy label, free tiers and fallbacks included (contract 2).
2. **The label on Tyler's captures.** Settled: INTERNAL by default; "private:" makes one PRIVATE (section 14).
3. **Private file names.** Settled: cloud models get stand-in references, never PRIVATE names or contents (contract 2).
4. **The reviewer below B.** Settled: its pass counts only alongside passing tests (contract 3).
5. **One AI gateway.** Settled: yes, with gateway passes instead of a provider key per agent (contract 2, section 14).
6. **Write doors.** Settled: each door has a caller check, allowed actions, a shape check, a replay guard and a log; PC check-ins and Tyler's taps added (section 11).
7. **The repos and their rules.** Settled Oct 1, changed at the final lock: the brain repo has no outside writer, the separate mailbox repo's items are untrusted input, the rules are fingerprint-pinned, and a release deploys only when signed with Tyler's release key, as contract 4 sets out (final lock, Oct 2).
8. **Updating code on the PC.** Settled: signed releases with a rollback, and the PC only calls out (contract 4).
9. **How the reviewer is triggered.** Settled: the review result is tied to the exact version merged; how Astra is reached is tested in step 1 (contract 4, section 16).
10. **If the credit runs out.** Settled: work waits for sessions on Tyler's plan; nothing switches to paid use without his OK (section 16).
11. **The dial board before the pages exist.** Settled: one checked settings file first (section 15).
12. **Living brain regions.** Settled: regions grow on their own and Tyler names them (section 13).
13. **What each step needs from Tyler first.** Settled: a recipe card per step (section 16).
14. **Kill-switch keys.** Settled: off the phone; the scripted kill switch lives on the PC behind a password (contract 4).
15. **Tailscale's paths.** Settled in part: the PC only calls out (contract 4); the final allowed paths go on step 1's recipe card.
16. **Workspaces.** Settled: capped workspaces in the Claude Console (section 15).

**Approved from the Oct 1 stress test (round 1, all 16; written into sections 5, 6, 11, 12, 13, 14, 15 and 16):** the web runner never reaches the server or private-network addresses and only follows links it was given; code sandboxes are offline; PC programs enforce Tyler's OK themselves; every item is stamped with its route and only signed routes count as Tyler's words; unsigned routes need a tap to launch; a PIN guards big taps; captures are INTERNAL by default; restore keys live off the server; backups go to Backblaze B2; step 1 is one re-runnable script with a yearly rebuild drill; the inbox and today's events are backed up hourly; every scheduled job checks in from step 1; Red alerts are sent twice and never demoted; anything that trips stays stopped until Tyler resumes; one pause stops everything.

**Found in the Oct 1 stress test (all settled Oct 1, with the Astra review):**

1. **The server never reaches into the PC.** Settled: yes (contract 4).
2. **GitHub as a way in.** Settled Oct 1, changed at the final lock: the brain repo has no outside writer, the mailbox repo's items are untrusted input, the rules are fingerprint-pinned, a release deploys only when signed with Tyler's release key, and GitHub sign-in uses a passkey, as contract 4 sets out (final lock, Oct 2).
3. **Trust earned by silence.** Settled: silence is not a pass (contract 3); the exact counts go on the scoring page.
4. **A stolen key's spending.** Settled: an hourly key check (section 15).
5. **Running out of prepaid balance.** Settled: an Amber "top up", never a provider switch (section 15).
6. **A reviewer from a third company.** Settled: yes, with the model list (contracts 2 and 3).
7. **Time zone.** Settled: Saskatchewan time (section 15).
8. **The chat plug as a read door.** Settled: drive-thru limits (section 14).
9. **Who may read PRIVATE files.** Settled: the laptop only (section 14).
10. **Pause pings.** Settled: system pauses ping at once; Tyler's own show in the digest (section 12).
11. **Operator relays.** Settled: signed notes only (contract 2).
12. **Waiting on the laptop.** Settled: tasks wait with their clocks paused (contract 3).
13. **Build-order dependencies.** Settled through the recipe cards; the event writer, task passes and the privacy check now sit in step 2, as section 16 sets out (final lock, Oct 2).
14. **A stolen laptop or phone.** Settled: disk encryption (BitLocker, or Device encryption on Windows Home) and a stolen-device list (contract 4).
15. **The file scanner skips the brain's own files.** Settled (section 13).
16. **Where the PC backup goes.** Settled: Backblaze B2 now, a USB-drive image once Tyler has one (section 14).
17. **Event numbers after a restore.** Settled (contract 1).

**Still open after Oct 1:** the voice choice; inbox filing frequency; the grown-vs-written look; the Citadel's design (its name settled Oct 6); Genius Ladder level names (settled Oct 6); drafting the seed set; and the drafts Tyler approves before each step (REVIEW.md and AGENTS.md, the dial values, the golden quiz, the qualification tests, the private-folder and "never" lists (approved Oct 6), and the source table).

**Settled at the final lock (Oct 2, pre-approved by Tyler; flagged items are listed in archive/decisions/2026-10-02-final-lock.md):**

- **Inbox filing frequency:** nightly, plus a daytime run when 20 or more notes are waiting or one is over 12 hours old (a dial).
- **The four evolution checkboxes:** the retrieval quiz joins step 3; the Evolution Lab never writes to the brain; Loop Cards use the several-seeds rule and the ladder-style sealed exam; and the simulation tool is written in JavaScript (one simulation for overnight runs and browser replays).
- **Astra's eight questions:**
  - first measurable benefit: the repeat-mistake rate;
  - "Proven" stays, always shown with its conditions and count;
  - intent levels for captures;
  - fixed powers in v1, with promotions to B and A by Tyler's tap;
  - PRIVATE names stay in the hub's encrypted store, with no training export;
  - prepaid balances and provider limits are the hard ceiling, with starting dials proposed;
  - signed releases: yes;
  - first pages: the dashboard core and a basic living brain.
- **Build-order item 13** (stress test) is now settled: the event writer, passes and the privacy check are in step 2 (section 16).
- **Server swap:** 3 GB.
- **The visual map is shared with anyone who has its link:** Tyler may want it private, since it shows the defensive layout (his call, not changed).

**Still open after the final lock:**

- the voice choice: decided Oct 2 by voice, confirmed Oct 3 (section 8); still to settle at step 9: the wake word and whether a paid voice earns its keep;
- the grown-vs-written look, Genius Ladder level names (settled Oct 6) and the Citadel (the screens session);
- drafting the seed set (before step 3);
- the drafts Tyler approves before each step: the dial values (proposed tonight), the golden quiz, the qualification tests, and the private-folder and never lists. AGENTS.md and REVIEW.md were drafted tonight for his OK at the start of step 1.

**From the Oct 1 evolution session:** approved: every event an agent creates records which version of its instructions it was running, and which model; agents' instructions live in versioned text files in the brain repo, and any change bumps the version (written into sections 5 and 16). Still open: where evolving AI could fit (an Evolution Lab, evolving the crew's instructions, tuning the brain's own dials, the hub rewriting its own code), plus a personal simulation tool as a place to start. Options and Tyler's calls: [Evolution in Anima](https://claude.ai/code/artifact/74e68d21-1177-476b-a954-127eda2a0a84). Record: archive/research/2026-10-01-evolution-session.md in the Anima Project.

**From the Oct 2 lock (approved by Tyler):** locked in the effort and instructions-version stamps and the family-tree stamp (sections 5 and 8); one hidden-test bench with three pots, canary tasks, the double lock and tripwire, hub-only logs and scores, written failure reasons and the quiz gate (section 5); true-from/until dates and model-stamped meaning fingerprints (sections 4 and 5); role brains (section 5); role cards (section 8); a Loop Card for every improvement loop (section 8); and a cap on link strength plus measured-or-drawn tags (section 13). Options page: the Evolution Lab is a yes, starting as the side-project simulation tool and getting a room in the brain after step 8; evolving the crew's instructions comes later, after step 5, as the Instruction Gym under a Loop Card. Tuning the brain's own dials and the hub rewriting its own code stay open. Record: archive/decisions/2026-10-02-lock-decisions.md in the Anima Project.

**Later, no rebuild needed (Oct 2):**

- Search that ripples more than one link out, weighted and divided by how many links a note has; tested once the retrieval quiz exists.
- The Evolution Lab's world rules, cheat guards, replays and viewer, written into the simulation tool's own design.
- The Academy's Watch Shelf with link-to-lesson, and the "learn: build a tiny GPT" course with its training diary.

**Later, from the Oct 2 voice session and the Oct 3 plan check (ideas, not decisions, unless marked):**

- **The librarian as stacked sieves** (Tyler's idea, Oct 2): a stack of sieves, each answering one coarse question (which project, which kind, which region, which cell) and passing the item down, so no layer has to be clever and the model work gets cheaper lower down; it maps onto the filing team (Watcher at the top, Filer in the middle, Checker at the bottom). Look at it when the librarian's own design is written.
- **The nucleus split** (Tyler's idea, Oct 2): a nucleus filling from two directions could split and stay in the cell until the cell splits. Parked until the biology is researched; the optional nucleus list in section 4 keeps it possible without a rebuild.
- **A bigger goal that needs a team and a network** (Tyler's idea, Oct 2; idea shelf only): the Lab can compare team shapes (how many roles, how much to hand off, how much trust, growing slowly or all at once) with the goal as a swappable setting; it can never prove real-world outcomes, create relationships or stand in for favours. Record: archive/ideas/2026-10-02-big-goal-team-network.md.
- **Spark weather** (from the Idea Lab): how often ideas start with Tyler, as a dashboard measure in step 8.
- **The Creative Workshop** (the Blender asset factory: one rigged character to sprites, 3D, video, renders) stays on the idea shelf, not in the build order (lock line 8).
- **A phone watcher**, after a review of Android's background limits and permissions.
- **The Nine Bodies open tests** (Tyler as the human judge on 12 real cases, a reactive body in a changing world, specialists scored together), each with a written fair-test plan first, run only when Tyler picks one; the "alive" checklist draft (archive/research/2026-10-02-alive-checklist-draft.md) awaits his edits; the pages may be renamed (his call).
- **The Lab's training ground:** a self-built, fast, readable, scorable arena, grown from a box, walls and a goal (section 8).
- **A one-time import of Tyler's full chat history** through the export translators (section 13), PRIVATE until labelled, read on the laptop.

**Tuned live (shape decided, numbers set once running):** the truth formula and the proven line; the bad-streak floor; rank thresholds; auto-launch limit, veto window, missions at once, daily mission spend, growth budget; the loop catcher's message cap; the spending-speed multiple and daily hard stop; the monthly cost ceiling.

**Decided at their own build step:** watchdog recovery ladder and auto-rollback rules; briefing layout and wording.

**Changes after the lock:** listed below. Each change has a dated line, with Tyler's OK: every final-lock change was pre-approved by Tyler on Oct 2 at 3:49 am and 4:09 am, and he reviews the flagged ones in the morning. Full record: archive/decisions/2026-10-02-final-lock.md in the Anima Project.

- **Oct 2 · FL-00** Lock line updated for the final lock (header).
- **Oct 2 · FL-01** Heartbeat wins only when fresh; stale readings never acted on (Astra O06; §2).
- **Oct 2 · FL-02** Principle 11, the rule of two (research; §2, contract 2).
- **Oct 2 · FL-03** New memory fields: ID and revision, contributor and filer, evidence for and against, last checked, automatic derived-from, allowed uses, default review-by (Astra B02, B04, E03; §4).
- **Oct 2 · FL-04** What counts as a check; "Proven" always shown with conditions and count; scores grant no permission (Astra B01, Q02; §4).
- **Oct 2 · FL-05** Pending and disputed statuses; edits change the evidence accounting (Astra B02; §4).
- **Oct 2 · FL-06** Open shelves and gospel wording fixed (Astra O10; §5).
- **Oct 2 · FL-07** Eligibility before ranking; the retrieval quiz (Astra B03, Claude's evolution gap 1; §5).
- **Oct 2 · FL-08** Use never resets "last checked"; a revival re-check list (Astra B04; §4, §7).
- **Oct 2 · FL-09** How the hidden-test bench is used: ladder-style sealed exam, several seeds, real canaries (Astra B07, B08, Claude's gaps 3–4; §5, §8).
- **Oct 2 · FL-10** Meaning check on every tidy edit (Astra B08; §5).
- **Oct 2 · FL-11** One tidy model: Sonnet batch (Astra O10; §5). Flagged: small cost.
- **Oct 2 · FL-12** The brain A/B check; repeat-mistake rate as the first benefit (Astra B09, Q01; §5). Flagged: small cost.
- **Oct 2 · FL-13** Rules for open contradictions and rule precedence (Astra B11; §5).
- **Oct 2 · FL-15** Quarantine checked at action time; automatic lineage (Astra B05; §12).
- **Oct 2 · FL-16** Provenance ceiling; order-like notes flagged (Astra B06, research; §5).
- **Oct 2 · FL-17** Intent levels: capture, plan:, do:, Go (Astra O03, Q03; §6). Flagged: more taps.
- **Oct 2 · FL-18** The one write after web reading (Astra O10; §6).
- **Oct 2 · FL-19** Public projects get no door in: they drop typed results into their own mail slot, or the hub polls them (Astra O07; §7).
- **Oct 2 · FL-20** OBS driven by the PC program locally (Astra O09; §7).
- **Oct 2 · FL-21** Critical roles named; judge and tester backups set (Astra O05; §8).
- **Oct 2 · FL-22** Independence judged by maker, not host (Astra O05; §8).
- **Oct 2 · FL-23** Three scorecard lines; no scoring by silence; bounces never cost rank (Astra O05; §8, §10). Flagged.
- **Oct 2 · FL-24** Promotions to B and A by Tyler's tap in v1 (Astra C03, Q04; §8). Flagged: more taps.
- **Oct 2 · FL-25** One rule for new specialties: Tyler's OK before first live use (Astra O10; §8). Flagged: more taps.
- **Oct 2 · FL-26** "Same result" and "same cost" are aims, measured (Astra O10; §8, §10).
- **Oct 2 · FL-27** Loop Card additions; no loop work on the build credit (Astra E05; §8).
- **Oct 2 · FL-28** Six ways the brain may learn, and the rules for all of them; the purge reaches learned parts (Astra E02–E08; §8).
- **Oct 2 · FL-29/30** Simulation tool in JavaScript; the Lab never writes to the brain (Claude's evolution gaps 2 and 5; §13, §17).
- **Oct 2 · FL-31** Card moves, the four clocks, late results, turn and token caps (Astra O04, research; §10).
- **Oct 2 · FL-32** Incidents, maintenance windows, sticky alerts (Astra O06; §11).
- **Oct 2 · FL-33** The door table (Astra O07; §11).
- **Oct 2 · FL-34** Freshness on every reading; an active probe replaces "event file growing" (Astra O06; §11, §12).
- **Oct 2 · FL-35** What a pause stops and what keeps running (Astra O02; §12).
- **Oct 2 · FL-36** Honest living-brain measurements with baselines (Astra B10; §13).
- **Oct 2 · FL-37** File scanner rules; old project data labelled LEGACY (Astra O09, C02, Q05; §13).
- **Oct 2 · FL-39** PIN lockout (Claude; §13).
- **Oct 2 · FL-40** The access table and service sandboxing (Astra R02, research; §14).
- **Oct 2 · FL-41** Task passes replace long-lived agent keys (Astra O10, Claude; §14).
- **Oct 2 · FL-42** What a no-delete backup key can still do; separate server and PC buckets (Astra R03, research; §14).
- **Oct 2 · FL-43** The kill script cancels running paid work first (Astra R03, research; §14).
- **Oct 2 · FL-44** Break-glass additions: email two-step, excluded-secrets list, laptop-lost drill, Contabo backup and API (Astra R01, research; §14).
- **Oct 2 · FL-45** Releases signed, health-tested in isolation, one live owner, data-safe rollback (Astra O01, Q07; §14).
- **Oct 2 · FL-46** Runner wording; its search service privacy-listed (Astra R07, Claude; §14).
- **Oct 2 · FL-47** The OK for a private answer is given on the PC; NEVER beats "everything" (Astra R07; §14, §8).
- **Oct 2 · FL-48** What privacy labels cover (Astra R07; §14).
- **Oct 2 · FL-49** Server basics: memory slice, 3 GB swap, security updates, UTC clock, log cap, signed sources, big outputs stored apart (Astra O08, Claude, research; §14). Flagged: server settings.
- **Oct 2 · FL-50** Tamper-evident event chain (Claude; §5).
- **Oct 2 · FL-51** A separate mailbox repo; the brain repo has no outside writer (Astra R02, Claude; §5, §6, §15). Flagged: one more free private repo.
- **Oct 2 · FL-52** Contract 4: signed releases replace the 30-minute heads-up; branch rules bind admins; test, workflow and hook changes called out (Astra R02, Q07, research; §16). Flagged.
- **Oct 2 · FL-53** Build order: event writer, passes, privacy check, job cards, reservations and ntfy into step 2; the librarian's test before filing; dashboard v0 in step 4; order inside step 8 (Astra R04, C04, Q08, Claude; §16). Flagged: more work in step 2.
- **Oct 2 · FL-54** Contract 1: one commit order, intent records, no library auto-retries, restore generations, recovery targets (Astra R05, research; §16).
- **Oct 2 · FL-55** Contract 2: device-side approvals, rule of two, tool list per task, door table, instant restrictive changes, money and deleting defined, hostile-input tests (Astra R07, O10, research; §16).
- **Oct 2 · FL-56** Contract 3 pointers (Astra O02, B05, O04, O05; §16).
- **Oct 2 · FL-57** How the gate books money: atomic, timeouts held, midnight, one bill per mission, no price no call, the existing ceiling made visible (Astra R06, research; §15).
- **Oct 2 · FL-58** Keeping running costs low (Tyler, research; §15).
- **Oct 2 · FL-59** Cost estimates redone from measured workloads after the first mission (Astra C05, C06; §15).
- **Oct 2 · FL-60** Hooks run the tests that cover the change; hooks are a seatbelt, not a lock (Astra C07, research; §16).
- **Oct 2 · FL-61** Builder sessions on the trusted network setting, no server keys (Claude; §16).
- **Oct 2 · FL-62** Sandbox defaults: no internet, no public address, time limit (research; §14).
- **Oct 2 · FL-63** Chat plug sign-in re-checked at step 7 (research; §14).
- **Oct 2 · FL-65** Source table built step by step (Claude; §19).
- **Oct 2 · FL-66** Settled list: inbox frequency, the evolution checkboxes, Astra's eight questions, swap, map sharing flag (§17).
- **Oct 2 · FL-67/68** Glossary terms and superseded plans (§18, §20).
- **Oct 2 · FL-69** No evolution or loop work on the $250 credit (Claude's evolution analysis; §16).
- **Oct 2 · CF-01–44** 44 consistency fixes so older sentences match the final-lock changes (independent check; sections 4–18).
- **Oct 2 · SF-01** Plan-run scheduled tasks follow the rule of two: web access and the mailbox repo only, no connectors (red team A44).
- **Oct 2 · SF-02** Release key: password on every signing, PC auto-lock, new-key procedure, second sealed recovery sheet; hardware key and Bitwarden emergency access recommended (Tyler's call, purchases) (red team E20, E18, F33, F34). Flagged.
- **Oct 2 · SF-03** Release numbers only go up; the signing helper shows the pull request, review and called-out files (red team E21, E25).
- **Oct 2 · SF-04** Loop candidates can't change settings; role cards, skills, dials, model list, judge and bench fingerprint-pinned; write allow-lists per job (red team C06, E08).
- **Oct 2 · SF-05** Web facts lift their ceiling only through a claim check plus Tyler's tap (red team C36).
- **Oct 2 · SF-06** Login grants allow plain page reads to listed addresses only (red team D06).
- **Oct 2 · SF-07** Labels never weaken on a move; PRIVATE contents stay on the laptop (red team D09, A36).
- **Oct 2 · SF-08** PIN for every power-widening tap, 12-hour device sessions, pinned devices, lost-phone action (red team E17, E44). Flagged: more PIN taps.
- **Oct 2 · SF-09** Paste-able commands come only from an approved catalogue (red team E47).
- **Oct 2 · SF-10** The daily test ping needs a "got it"; sticky reminders for the DND test and restore drill (red team F40, B44).
- **Oct 2 · SF-11** Paid non-AI services need a prepaid balance or provider cap first (red team F19).
- **Oct 2 · SF-12** 24-hour release probation and a replay check for data changes (red team F47–F49).
- **Oct 2 · SF-13** Key-shaped text blanked at the inbox; secrets only through the PC's secret drop (red team A37).
- **Oct 2 · SF-14** Project services get a project pass; task pass = gateway pass; minimal pass maker in step 2 (red team A38, independent check).
- **Oct 2 · SF-15** Filing cabinets join the backups and restore test (red team A47).
- **Oct 2 · SF-16** One table of monthly money numbers: ceiling about US$40, comfort line US$35, learning pot, limits vs trips, protected budgets (red team A, B, C). Flagged.
- **Oct 2 · SF-17** Sticky alerts skip the Amber cap (red team B35).
- **Oct 2 · SF-18** Planned restarts never trip the outside alarm (red team B24).
- **Oct 2 · SF-19** "I can't do this" after one honest attempt; the pot split by plain code; S-rank sign-off isn't a review (red team E).
- **Oct 2 · SF-20** Contradiction fixes: PRIVATE training, purge timing, auto-launch on maximum spend, A/B task set, dial tuning, the 500-cell line, specialty shelves, research rulings (red team A, C).
- **Oct 2 · SF-21/22** Canary facts vs canary tasks; bench failure reasons kept bench-only (red team E).
- **Oct 2 · SF-23** Purge covers the mailbox repo, the Brain Inbox doc and trained artifacts (independent check).
- **Oct 2 · SF-24** Plain code writes the words on every approval card and decides what counts as disposable (red team D19).
- **Oct 2 · SF-25** Skills from outside go through an intake scan, then 10 uses on probation (red team D15). Flagged: under US$1 per imported skill.
- **Oct 2 · SF-26** The mailbox rules are enforced in code; PRIVATE notes use the phone button, not the Brain Inbox doc (red team D11, D12, D29).
- **Oct 2 · SF-27** Web taint follows the task, set by plain code, so rewording a tip can't drop its ceiling (red team D32, D23).
- **Oct 2 · SF-28** A ruling or overrule for a web-origin claim is filed as "Tyler's view" until the claim itself is checked (red team D40, D33). Flagged.
- **Oct 2 · SF-29** The librarian's change list is written by plain code from the real file differences (red team D36).
- **Oct 2 · SF-30** A small safety journal replays purges, quarantines, halts and revoked approvals after any restore or rollback (red team D48).
- **Oct 2 · SF-31** "The runner is the only door to the web" covers the hub's own programs; plan-run tasks' results are untrusted by their door (red team D11, D16).
- **Oct 2 · SF-32** The order-note flag is set by plain code on cleaned text, flagged notes are read alone, and a weekly canary tests it (red team D30, D22, D36). Flagged: about US$1–3 a month.
- **Oct 2 · SF-33** The old key files are the one exception to "nothing deleted" on the old server, with Tyler's yes at the time (independent check; section 16).

**Added after the final lock, Oct 2 (night), with Tyler's go:**

- Oct 2 (night): BD-01, a mapping line in section 4 (no new fields). BD-02, fade by use (section 6). BD-03, recurrence makes a core candidate, never truer (section 5). BD-04, suggested links, labelled (section 13). BD-05, neighbors decide placement, not kind, in its narrowed form (section 6; settles the open fixed-or-grown categories item). Tyler said go on all of these.
- Oct 2 (night): BD-06 to BD-08, the defense map, the tolerance rule and the block-list (end of section 12). Each tightens or only names what exists; none loosens a safety rule or cap.
- Oct 2 (night): BD-09, the four watcher locks, covering the server watcher, the PC file scanner, the Game Watcher and a later phone watcher (section 13). BD-10, contract 4 clarification: a PC program never updates itself (section 16). Stricter than before.
- Oct 2 (night): TS-01, trial before building (section 2), and TS-02, delegated but controlled (section 12), from the Tesla research. TS-03, the system tuning its own dials, was NOT adopted: it stays in the Lab backlog and 'the brain's own dials: No for now' still stands.
- Oct 2 (night): second pass, same night: the section 5 step 3 clause (suggested links never come along), the contract 1 safety-journal pointer for block-list entries, the retrieval-quiz question for suggested links, and the dial-board line (each guard's false-alarm line and the block-list's daily limit) were added. Tyler: finish everything that is not done.
- Oct 2 (night): Living Body lock lines, all 14 answered YES by Tyler (about 7:38 pm): a layered nucleus; driver, face, brain; limbs only from shared origin (no rule ever aims to grow one); regions name themselves; quiet branches fold away safely; gaps show and history replays; the Lab beside the body, never inside; Creative Workshop on the shelf; six body systems; space physics, no scenery; held like a specimen; every cell has its own nucleus; the bare nucleus is the build; everything Tyler does feeds it (a knowledge feed that never trains a model). Record: archive/decisions/2026-10-02-living-body-design.md; the approved mock is the visual spec for the living brain page.
- Oct 2 (night): mock rules carried into section 13: every project grows its own lane off the nucleus; the 8 × 6 categories are a seed list (BD-05); child projects sit near their parent; threads bundle through category hubs and route around the nucleus; colour follows family; thoughts pulse along real links; folding happens on the nightly sweep by use, never on a timer; the real page shows honest gaps. Tyler's real working hours a day: 10 (given Oct 2, 10:40 pm; the v4 Immune View defaults to 10, the v3 mock still shows 16).
- Oct 2 (night): ready-for-the-living-page fields (nucleus list, branch-tier) added as optional fields in section 4, Claude's recommendation on Tyler's 'finish everything' go.

**Index of what Claude personally added or changed in this design, Oct 2 night (rev 531 to 539), so Tyler can find every edit:**

- **New paragraphs, each labelled 'added by Claude' in its own heading:** section 2, after principle 11 (Trial before building); section 4, after the trust-classes list (two ideas, no new fields; ready for the living brain page); section 5, after the nightly-tidy list (Recurrence, not trust); section 6, after the growth list (Fade by use) and after the sorter table (Placement follows neighbors); section 12, end (defense map, Delegated but controlled, Tolerance, Block-list); section 13, after the living-brain list (Suggested links) and after the file scanner rules (Watcher locks); section 16, after contract 4 (Contract 4 clarification).
- **Words changed inside existing paragraphs (all in the Oct 2 night second pass):** section 5 step 3 'Follow links one step' (real links only); contract 1 safety-journal sentence (block-list entries included); the retrieval-quiz paragraph in section 5 (one more question, for suggested links); the dial-board paragraph in section 15 (guard false-alarm line and block-list daily limit).
- **Section 17 and 18:** the dated lines in this list, and the glossary block 'Added Oct 2 (night, biology and defense)'.
- **Same-day earlier work by Claude in other sessions, already listed above:** FL-00 to FL-70, CF-01 to CF-44 and SF-01 to SF-33 (rev 362 to 531), plus the earlier Oct 2 lock edits (rev 362). The written record of this session's edits is archive/decisions/2026-10-02-master-design-v2-addendum-biology-defense.md and the frozen copy archive/decisions/2026-10-02-master-design-v2-rev538-frozen.md.

**Added Oct 3, 2026 (the Anima plan check, about 2 to 3 am), with Tyler's go ("I like everything, incorporate it all into the master design and whatever you recommend is a go"). Each line says who shaped it; Tyler can reverse any line with one sentence. At about 7 am he gave the go on all of them, flagged lines included ("do what you recommend, get this all done"):**

- **Oct 3 · AN-01** (Tyler) The whole system is named Anima; this doc is retitled "Anima — Master Design v2" (first "Anima (the Shared Brain)", shortened at about 8:48 am when Tyler said the name goes across the board); the naming rule in "How to read this"; the old name was swept from every record, frozen copy and page later the same day (AN-21); the Project is the Anima Project and the hub's repo is anima-hub (his go, Oct 3; the name goes across the board, about 8:48 am) (header, How to read this, section 14). Record: archive/decisions/2026-10-03-name-anima.md.
- **Oct 3 · AN-02** (Tyler's idea; mapping by Claude) Makers: who shaped each record, read from Who, contributor and filer and the route stamp, no new field; patterns about Tyler are Question memories until he confirms them (section 4).
- **Oct 3 · AN-03** (Tyler, Oct 2 by voice) The seed set is minimal: the owner fact, the never list and safety rules, the project names and folders; his preferences and past lessons arrive as food on day one (section 5). Replaces the Oct 1 small starter set. Flagged for his look.
- **Oct 3 · AN-04** (from the Idea Lab: Tyler's idea, Claude's mapping) Rejected ideas keep their reason; the idea-branch status row gains "rejected"; the Idea Lab stays separate until step 6, then imports through the inbox; its patterns become Question memories; spark weather parked (sections 4, 6, 16 step 6).
- **Oct 3 · AN-05** (Tyler, Oct 2 by voice) The voice: a streaming pipeline, Groq's free Whisper to listen, Kokoro first to speak, a paid voice tried later and kept only if clearly better (sections 8, 17). Supersedes the Oct 1 research pick of Google Chirp 3 HD. Flagged for his look.
- **Oct 3 · AN-06** (Tyler, Oct 2 by voice; one consistency rule by Claude) The filing team (Watcher, Filer, Checker), its models, the 30-items-or-one-hour cadence for food, the inferred tag, the noise-floor rollup; a new lineup row (sections 8, 13). Claude's rule so it matches section 14: laptop watcher events are PRIVATE, so their Filer runs on the laptop model or plain code. The librarian's notes-to-memories dial is unchanged (hourly would cost about double). Flagged for his look.
- **Oct 3 · AN-07** (Tyler, Oct 2 by voice) Evolved networks as organs; the Lab gate and organ rack after step 8; the training-ground note (sections 8, 16).
- **Oct 3 · AN-08** (Claude; testing Tyler's ideas) Lab results so far: the Nine Bodies sandbox recorded as labelled research; two Loop Card hygiene rules (variety per round, a best-of-N baseline); 3-6-9 a name, not a rule (section 8).
- **Oct 3 · AN-09** (Claude, from the Oct 2 Immune View mock) Every defense event carries its line, guard, outcome and route; one field on the step 2 event writer (sections 12, 16).
- **Oct 3 · AN-10** (Tyler, Oct 2 by voice; lock line 14) Food: the laptop and server watchers, two tiers, the feed list with the money group read-only forever, the never list inside the watcher, website contents deferred, the food log page; laptop events PRIVATE by default (section 13). Replaces events from the hub only.
- **Oct 3 · AN-11** (Tyler, Oct 2 by voice) Scrubber speed: layered snapshots (section 13).
- **Oct 3 · AN-12** (Tyler, Oct 2 by voice) Chat export translators, Claude first, a generic fallback; the Anima Real History page as day one's first dry run; dates in Saskatchewan time; a folder mention is not a reference (section 13).
- **Oct 3 · AN-13** (Tyler, Oct 2 by voice and Oct 3) The four-layer nucleus; identity in two parts with one gospel anchor line (wording proposed, Tyler's call); the six systems named with what drives each; makers colour and rebuilt threads (section 13). The anchor line's wording was adopted on his go (Oct 3, about 7 am).
- **Oct 3 · AN-14** (Claude) Build rules for the living brain page from the Oct 2 mock; Tyler's hours a day recorded as 10 (section 13 and the Oct 2 dated line).
- **Oct 3 · AN-15** (Tyler, Oct 2 by voice) The Citadel is 2D in PixiJS, Godot off the table, Blender first, budget zero, the screens order (sections 13, 16 step 8).
- **Oct 3 · AN-16** (Tyler, Oct 3) Learning aids every session; the learning side project feeds the Academy (section 13).
- **Oct 3 · AN-17** (Tyler, Oct 2 by voice) Cheap or free first, paid where it shows (section 15).
- **Oct 3 · AN-18** (Tyler, Oct 2 by voice) Step 1's second exception to "nothing deleted on the old server": the old daily backups, newest kept, after the off-server copy is verified and with his yes at the time (section 16). Flagged: a deletion, so it is read back before it runs.
- **Oct 3 · AN-19** (Tyler's ideas, Claude's list) The later list in this section: the librarian as sieves, the nucleus split, the big-goal network, spark weather, the Creative Workshop, the phone watcher, the Nine Bodies open tests, the training ground, the chat-history import.
- **Oct 3 · AN-20** (Claude) Glossary block "Added Oct 3" and the "Superseded Oct 2 to 3" list (sections 18, 20).
- **Oct 3 · AN-21** (Tyler, about 12:30 pm by voice; carried out by Claude) The Anima Project is consolidated into five living documents: this design (live) with its frozen copy design/anima-master-design-v2-frozen-2026-10-03.md, decisions/decision-log.md, claude/status-ledger.md, research/research-index.md and handoffs/current-kickoff.md, plus claude/README.md, the Project's start page. Every other file moved to archive/ (decisions, handoffs, research, ideas, history, records, claude) with a stamp naming the living doc that replaced it; nothing was deleted. The name Shared Brain is swept from every doc, record, frozen copy, page and the repo's docs; each file that used it carries a one-line rename banner, and the only other mentions left are dated history lines like this one and outside titles quoted as written. From now on a change is a dated line in the decision log and the ledger, not a new file. Record: decisions/decision-log.md.

**Added Oct 3, 2026 (evening, about 7:15 pm), from ChatGPT's independent build proposal, with Tyler's picks.** Tyler asked ChatGPT to finish the plan its own way ("Anima Hub Build Blueprint", proposal v1, Oct 3); Claude compared it with this design and Tyler chose, item by item, what comes over. Each line below says what it replaces. Where an older passage in sections 4 to 16 disagrees with a GP line, the GP line wins until the wording pass brings those passages in line (open, see the ledger). Kept as this design's own, not GPT's: the 3D living brain, idea growth, learning aids, hourly event backups, the 24-hour release probation, and room for projects that move real money.

- **Oct 3 · GP-01** (Tyler; Claude suggested a fresh server from the proposal, Tyler chose to wipe the same box instead) The existing Contabo server is wiped and reinstalled clean for step 1, instead of building on the old install. Before the wipe, three checks: the safe-start off-server copy is verified file by file and test-restored; all 7 old keys are confirmed revoked on their own services; the login key is ready (its public half added at reinstall, the VNC back door working). Replaces "nothing on the old server is deleted" and its two exceptions (SF-33, AN-18) in section 16 step 1.
- **Oct 3 · GP-02** (from the proposal, Claude's recommendation, Tyler's yes) Backups: no automatic deletion of hidden B2 versions at first (the 30-day lifecycle rule is off); clean-up only by hand from the PC after two good restore points are checked; plus a weekly encrypted copy to a USB drive that is then unplugged. Replaces the 30-day lifecycle in section 14 and FL-42.
- **Oct 3 · GP-03** (from the proposal, Claude's recommendation, Tyler's yes) The database (SQLite) becomes the single source of truth for the brain; memory text files are copies written from it, still readable in Obsidian. Replaces the Sep 30 "text files are the truth, index on top" choice in section 5; contract 1's commit order becomes one database transaction. Step 3's recipe card writes out the details, including whether the text copies still go to the brain repo on GitHub.
- **Oct 3 · GP-04** (blend proposed by Claude, Tyler's yes) Starting work: do: and Go launches after the countdown stay for work that stays inside the sandbox; anything that deploys, posts, sends or otherwise writes outside needs Tyler's tap on that exact action, and the tap is single-use and expires. Narrows auto-launch in section 6.
- **Oct 3 · GP-05** (from the proposal, Claude's recommendation, Tyler's yes) How much checking a job gets depends on the risk of the action, not the agent's rank. Ranks stay for the game, avatars and budget size; fewer spot-checks at B and A apply only to low-risk work. Changes the rank table in section 8.
- **Oct 3 · GP-06** (from the proposal, Tyler's pick) A passkey (fingerprint sign-in) replaces the PIN for big taps; the PIN stays only as a fallback if his phone can't do passkeys (checked before step 4's dashboard v0). Affects section 13 and SF-08, FL-39.
- **Oct 3 · GP-07** (from the proposal, Tyler's pick) Away mode: 48 hours with no sign-in stops new paid background work; backups, alarms and capture keep running, and resuming needs his sign-in.
- **Oct 3 · GP-08** (from the proposal, Tyler's pick) A licence check before any model, voice or tool is used; anything whose licence forbids the intended use is not promoted.
- **Oct 3 · GP-09** (from the proposal, Tyler's pick) A visible private switch on the capture button; typing "private:" still works. Captures stay INTERNAL by default.
- **Oct 3 · GP-10** (from the proposal, Tyler's pick after Claude explained it) Capture receipts update themselves, with no taps: saved on phone, then saved on hub, then backed up. Replaces the single "Saved #142" receipt in section 6.
- **Oct 3 · GP-11** (from the proposal, Tyler's pick) The mailbox repo for cloud scheduled tasks moves out of step 1 to step 6 (capture), since nothing earlier needs it. Changes FL-51 and FL-53's step 1 placement.
- **Oct 3 · GP-12** (from the proposal, Tyler's pick) The filing-team Checker: plain code checks every Filer batch; a stronger model reviews flagged batches plus a 5% sample, and a failed sample pauses automatic filing until it is reviewed. Settles the contradiction in section 13 ("each Filer batch" against "only when the Filer flags something").

**Added Oct 6, 2026, with Tyler's go (from the sort of ChatGPT's Oct 5 Anima-hub handoff; the other nine picks from it, CG-01 to CG-10, changed nothing in this design and live in the decision log):**

- **Oct 6 · CG-11** (from ChatGPT's audit, Claude's recommendation, Tyler's yes) **The project mission.** Every big project keeps one saved, versioned mission: Tyler's original goal in his exact words beside its working interpretation, the current milestone, success criteria, a baseline, checkpoints (what's done, what's verified, open questions, where to restart) and a log of scope changes with the reason for each. Every task card names the mission criterion it serves or is marked exploratory, and new ideas go to the backlog instead of silently replacing the milestone. An AI may propose changes to the success criteria, never quietly rewrite them; revisions keep the earlier version (supersede, never delete). It shows as a mission strip on the project page (purpose, milestone, next action and why it serves the goal), extends the "where we left off" briefing (section 7), and runs on the existing task cards: one optional field on the card (step 4) and the strip on the project page (step 8). No new task system. $0. Why: on long builds the purpose gets lost and work drifts (Tyler: "everything kinda mixes in and out").

**Added Oct 6, 2026 (evening), from the full project review, each with Tyler's yes.** The review (research/2026-10-06-full-review-report.md) ended in 35 decisions, FR-D1 to FR-D35 in decisions/decision-log.md. The lines below are the ones that change this design; the rest are Tyler's own account clicks or housekeeping and live only in the log (FR-D1 old scheduled tasks deleted, FR-D5 main branch protected, FR-D6 training switched off, FR-D7 unredacted files moved, FR-D10 renewal reminder, FR-D27 to FR-D29 playground fixes, page clean-up and the glossary page). The step 1 wording slice (FR-D3) was done in the same pass: step 1 in section 16, the backup line in section 14, the PIN line and commit order in section 16's contracts, and the credit calendar. Where another older passage disagrees with an FR line, the FR line wins until that step's recipe card brings it in line.

- **Oct 6 · FR-D2** (Claude's recommendation, Tyler's yes) Right after the reinstall, a lock-the-door step with a brand-new login key: key-only SSH, no password or root-password login, a firewall allowing SSH, fail2ban, then a refused password login as the check. It needs one new reviewed P0 exception in AGENTS.md's paste rules (section 16, step 1).
- **Oct 6 · FR-D3** (Claude's recommendation, Tyler's yes) The step 1 slice of the wording pass, done here; "server-safety" is renamed "safe-actions" in the kickoff and the ledger (Builder Kit has no server-safety skill); REVIEW.md notes that Q18 and Q21 are revised at step 3 for GP-03. The rest of the GP wording pass waits for each step's card.
- **Oct 6 · FR-D4** (Tyler) Before the wipe, a second fingerprint-checked copy of the old server data: encrypted, to a cloud drive Tyler already has; a USB stick added once bought (it also serves GP-02's weekly offline copy and the PC image).
- **Oct 6 · FR-D8** (Claude's recommendation, Tyler's yes) Reviews in step 1: the reviewer-access check runs right after P1; one pull request per recipe-card part; REVIEW.md gets a short checklist for docs-only or test-only pull requests, while anything touching setup, deploys, hooks, keys or workflows answers every question.
- **Oct 6 · FR-D9** (Claude's recommendation, Tyler's yes) AGENTS.md v0.6 gains a "Working with Tyler" block: every server-changing paste runs detached with a log and a DONE or FAILED last line; each part walked; failures flagged and taken to a verified fix; a file checked in his folder before any paste uses it; a picture per part; Saskatchewan time beside UTC; a session linked to his PC never touches the signing key, kill script, Bitwarden or the server.
- **Oct 6 · FR-D11** (Claude's recommendation, Tyler's yes) Credit plan: the credit ends Nov 4, 11:59 PM Pacific; the target on it is steps 1 to 3 plus the it's-alive test, step 4 a bonus. Replaces "Steps 1–7 are built in order" (section 16, credit calendar). Tyler's realistic build time is 25 to 40 hours a week.
- **Oct 6 · FR-D12** (from the review's chief-architect seat, Tyler's yes) GP-03 made precise before the step 2 card: events and memories live in one SQLite file and each change writes both in one transaction; memories are never overwritten (every edit is a new revision, so time travel is "what was current on that date"); text files, the Obsidian copy and the brain-repo copy are generated by a fixed exporter; backups take a checked snapshot (VACUUM INTO plus an integrity check) and never copy the live file; the restore test compares row checksums at a recorded event number; a purge keeps each row's fingerprint so the chain still verifies. Contract 1's commit order is updated; sections 5 and 14 follow at the step 2 and 3 cards.
- **Oct 6 · FR-D13** (Claude's recommendation, Tyler's yes) Step 3 counts as done only when the it's-alive test passes: one real capture gets a receipt after it's saved, is filed, gets one cheap AI tag through the spending gate, is found by search, is refused while paused, is backed up and restored on the PC with the server treated as gone, plus a small read-only pulse page from real rows. Brings back CG-09's "one real task end to end" as a test inside step 3.
- **Oct 6 · FR-D14** (Claude's recommendation, Tyler's yes) Three always-true checks move into step 3 as plain code that pings Healthchecks.io: the database matches its index, an event-writer probe, and a fresh backup exists. The full watchdog program stays last (step 11).
- **Oct 6 · FR-D15** (Claude's recommendation, Tyler's yes) Friend access: an owner or guest field on every request and task pass from step 2; the friend door itself comes after step 7 as a separate read-only showroom (only SHAREABLE or "friends" copies, guest captures treated as untrusted, Tyler's own pages stay on the private network); Tailscale's free guest users first, Cloudflare Access only if more friends need in; a guest cap on the dial board. Adjusts the Oct 6 morning friend-access decision.
- **Oct 6 · FR-D16** (Claude's recommendation, Tyler's yes) REVIEW.md gains Q30: does every new tool's or package's licence allow this use? GP-07 (away mode) and GP-08 (licence check) are placed in step 2.
- **Oct 6 · FR-D17** (Tyler) The learning pot rises from about US$5 to about US$10 a month (about C$14), with separate slices for tryouts, the Instruction Gym and the brain A/B check (section 15, SF-16's money table).
- **Oct 6 · FR-D18** (Tyler) Free-first until there's money: Anima's own agents run on free models only (Groq's free tier for INTERNAL and SHAREABLE work, the model on Tyler's laptop for PRIVATE work; Gemini's free tier, which trains on inputs, SHAREABLE only). Step 1 needs no AI; step 2's gateway is tested on a free model and built so paid models are a one-setting switch; step 3's tag uses a free model. Providers and crew arrive in stages: the crew starts with the general, soldier, reviewer, librarian and the safety officer's plain-code part; the rest come by dial. Groq's data-retention setting is checked at setup. Overrides the paid lineup in section 8 until Tyler switches.
- **Oct 6 · FR-D19** (Tyler) Building after the credit: Sonnet 5.5 for routine parts, Opus 5.5 for hard parts, Fable 5.1 only when Opus is stuck; Opus 4.8 not used. Re-opens the Oct 2 "not adopted" Sonnet line for after the credit only (section 16).
- **Oct 6 · FR-D20** (Claude's recommendation, Tyler's yes) Step 8 splits into 8a (dashboard core and a basic living brain on real events), 8b (watchers, filing team, PRIVATE reader) and 8c (Genius Ladder, Academy, progression, League table, chat translators), each with its own recipe card and done-test; the order inside step 8 is unchanged (section 16).
- **Oct 6 · FR-D21** (Claude's recommendation, Tyler's yes) Voice privacy: a private switch on push-to-talk itself, so private speech is transcribed on the laptop and never reaches the cloud first; raw audio is never stored; Anima never records a conversation Tyler isn't part of (screen recorder, voice and any future phone watcher). Canada's Criminal Code s.184 is the reason for the last rule (sections 8, 13, 14).
- **Oct 6 · FR-D22** (Claude's recommendation, Tyler's yes) Step 1's placeholder phone page becomes a read-only heartbeat page from step 1's own facts, with an as-of time on everything; no new door, no secrets (section 16, step 1).
- **Oct 6 · FR-D23** (Claude's recommendation, Tyler's yes) Page rules for section 13, applied as each page is built: picture first; every panel reachable on a phone; text at least 16 px at 4.5:1 contrast; 44 px tap targets; reduced motion honoured; a SANDBOX or DEMO tag always visible on test pages; an as-of time on every number.
- **Oct 6 · FR-D24** (Tyler, quiet hours only over the recommended cap) Phone buzzes follow quiet hours Tyler sets; Red alerts always come through; no daily cap on other buzzes for now (section 11).
- **Oct 6 · FR-D25** (Claude's recommendation, Tyler's yes) At step 1 P9, one HTTPS address on the private network using Tailscale's free certificate on a bland machine name (names appear in public certificate logs). Offline, the dashboard shows its last snapshot greyed with an as-of time and the capture button queues; approvals never queue offline (section 13).
- **Oct 6 · FR-D26** (Claude's recommendation, Tyler's yes) The phone's programmable push-to-talk key becomes the capture button: a short press opens capture, a long press triggers pause, and resuming still needs his sign-in. Whether the key can open a web shortcut is tested at step 6 (section 6).
- **Oct 6 · FR-D30** (Claude's recommendation, Tyler's yes) Red alerts carry a Pause button (an ntfy action button), never a Resume button; resuming is done on purpose from the dashboard (section 11).
- **Oct 6 · FR-D31** (Claude's recommendation, Tyler's yes) Voice for step 9 narrows from "Pipecat or LiveKit Agents" to Pipecat with a direct phone-to-server link (no LiveKit server), the small Kokoro build (kokoro-onnx) and Silero speech detection; a memory slot for voice in step 1's service caps; the time to the first spoken word is measured before step 9. Tyler may swap it later if he finds something better (section 8).
- **Oct 6 · FR-D32** (Claude's recommendation, Tyler's yes) Decoy secrets: fake keys and passwords nothing legitimate uses, which ring a Red alert if used or sent anywhere; kept apart from canary facts; added at steps 2 and 5 (section 12).
- **Oct 6 · FR-D33** (Claude's recommendation, Tyler's yes) Before the operator goes live (step 9) it passes a pushback test: 5 deliberately bad proposals it must argue against rather than agree with (section 8).
- **Oct 6 · FR-D34** (Claude's recommendation, Tyler's yes) Red team E20 is written down as an accepted risk: the release-signing key stays on Tyler's PC until a hardware security key is bought (revisited after payday), with no game mods or new installs on that PC on build days. F34: Tyler names the trusted person for the sealed second recovery sheet at step 1 P12 (the name stays out of docs). Bitwarden Premium emergency access is to be bought after payday (sections 14, 16).
- **Oct 6 · FR-D35** (Claude's recommendation, Tyler's yes) Reviews: ChatGPT Codex reviews every pull request automatically (through Tyler's ChatGPT Plus), following review rules in AGENTS.md that point at REVIEW.md. Required approvals stay at 0, so reviews are advice and Tyler's merge is the yes. The repo stays private, with no collaborators. A separate public showcase for outside feedback comes once Anima is fully built (section 16, reviewer).

**Added Oct 6, 2026 (late evening), Tyler's calls on loose ends:**

- **Oct 6 · purpose** (from ChatGPT's Oct 5 packet, Tyler's yes) Eight purpose lines added to section 1 ("What Anima is also for"). Closes ledger OPEN 34.
- **Oct 6 · names** (Tyler) The Citadel is the name of the main hub screen where Tyler first watches agents work and hands out jobs (what the design called the builder section: the dashboard, task board and agents at work, built 2D in PixiJS first per AN-15, 3D-ready per the Oct 7 lines). Any other world added later is named when it's added. Settles the Citadel-name and builder-section questions in this section.
- **Oct 6 · learning and self-improvement track** (Tyler) The fair test of how Tyler learns best runs alongside the build, a few minutes a session inside the learning questions he already gets; the same method extends to his workflow and to personal habits he chooses. Each idea is tried as a small fair test with a baseline; results stay PRIVATE by default, and patterns stay Question memories until he confirms them (AN-02, CG-03). Confirmed patterns shape the Academy (AN-16).
- **Oct 6 · playground** (Tyler) Sandbox only, C$0, after the honesty fixes (FR-D27): the colony skin becomes a real rule that cells bump into, and an Experiment panel runs the same setup on several random starts with a chart, so luck shows apart from real effects.

* **Oct 6 · game** (Tyler) No political wording anywhere: Tyler's game is renamed the Genius Ladder (working name), with 100 levels in 10 tiers of 10 ranks, Rick and Morty flavoured, top tier Beyond the Central Finite Curve (section 13). Swaps: approval rating → Genius Score, executive orders → Lab Directives, vetoes as stamps → Overrides (the safety veto window keeps its name), cabinet → Crew Board, campaigns → Expeditions, State of the Union → Lab Report, press conference → Q&A Hour, budget day → Fuel Day, situation room → Command Deck; Tyler is "the boss", not "the president". He wants the game deeper: a full game design is written before step 8c. Names can change later; any rename sweeps every live doc and page in the same pass. Unlocks stay looks only.
* **Oct 6 · glossary** (Tyler) Section 18 gains an "Added Oct 6" group of 12 words (the Genius Ladder and its terms, the Citadel, pull request, Codex), matching the new searchable phone glossary page (FR-D29), which is seeded from section 18 and grows with each step's explain-back.
* **Oct 6 · media folders** (Tyler) Less friction for media and games: the PC's videos, music and pictures folders are INTERNAL, so cloud models may use checked extracts of them (never the raw files); inside the saved-game and game-mod folders only pictures, videos and audio (screenshots and clips) are INTERNAL, and every other file there (saves, settings, small databases, archives) stays PRIVATE, read only by the laptop model (Oct 6, about 10:25 pm, after Codex's review); everything else stays PRIVATE until labelled, and a short NEVER list (kept only in Bitwarden and on paper) covers app settings, AI sign-in folders, wallet and recovery tools, contacts and old archives. Two guards: cloud models never receive raw media files; the laptop model makes extracts on the PC (thumbnails, sampled frames, transcripts of audio and video sound), a free on-PC scanner checks every extract and holds anything that looks like a key, password or account ID as PRIVATE until Tyler looks, and only checked extracts go to a cloud model, only when a job needs it (Tyler, Oct 6 about 10:45 pm, after Codex's review); and videos are watched only when Tyler asks (the brain still knows their names and dates), while the laptop model does the bulk tagging of pictures at C$0. Clips still live on the PC and keep the "just me" audience; this changes who may read them, not who sees them (sections 14, 16 step 8).
* **Oct 6 · laptop model** (Tyler, from Claude's research) Tyler's PC is an MSI Katana 17 laptop: RTX 4060 Laptop GPU with 8 GB video memory, 16 GB RAM (two slots, up to 64 GB), Windows 11 Home (so step 1 uses Device encryption, not BitLocker). The starting laptop model is Qwen3.5-9B at 4-bit (free, Apache 2.0, reads text and pictures, fits fully in 8 GB); it still passes a tryout on his own files at step 8 against the best NVIDIA Nemotron that fits. NVIDIA's Nemotron 3 Nano is the first model to try after a 32 GB RAM upgrade or an AI box (Tyler plans one later). Settles the laptop-model question (sections 8, 16 step 8).

**Added Oct 7, 2026, Tyler's calls:**

* **Oct 7 · nothing locked to 2D** (Tyler, by voice) Nothing in Anima is locked to 2D. 2D stays the starting point (simple and quick to learn; Tyler builds up from simple ideas), and things grow into 3D when he's ready: the Citadel may become a 3D world where agents are characters, and all of Anima may become one walkable world with Tyler as his own avatar (ideas/2026-10-07-immersive-anima.md). Replaces the "2D" part of AN-15 and the Oct 2 "the Citadel stays 2D" call; PixiJS as the Citadel's first build, Blender first, budget zero and the screens order stand. "Godot is off the table" is revisited when a 3D world is planned (sections 13, 18).
* **Oct 7 · build 3D-ready** (Tyler's rule; the three practices are Claude's) So the 3D future slots in without a rebuild or breaking the system: every visual object keeps its Blender source (.blend) and a GLB 3D file as well as its sprites; each object's look stays separate from its job, linked by name to what it opens; every visual is driven by Anima's one real event stream (the honest-visuals rule). Cost now: about one extra export per object. No 3D engine, avatar or multiplayer is built now (section 13).
* **Oct 7 · no neon look** (Tyler) No neon look anywhere in Anima's visuals; at most one neon sign on a wall as decoration. Glow, animation and special effects are welcome and varied (dust in the air, sparks, a gadget powering up), never one style everywhere (section 13).
* **Oct 7 · old-keys check kept** (Tyler) The 7-old-keys check stays in step 1's P0 preflight before the wipe, as GP-01 and section 16 step 1 already say.

**Index of what changed on Oct 3 (rev 552 to the rev shown on the frozen copy), so Tyler can find every edit:**

- **New paragraphs, each labelled in its own bold heading with who shaped it:** the plan-check paragraph under the lock line; "One name for the system: Anima" in How to read this; "Makers, no new field" in section 4; "Rejected ideas keep their reason" in section 6; "Evolved networks as organs" and "Lab results so far" in section 8; "Every defense event carries its line" in section 12; the six paragraphs after the watcher locks in section 13 (Food, the filing team, scrubber speed, chat export translators, the nucleus and identity, build rules); "How Tyler learns" after the Academy list in section 13; "Tyler's rule" after the cost-model list in section 15; the "Later, from the Oct 2 voice session" list in section 17; this block; the glossary and superseded lists.
- **Words changed inside existing text:** the title; the seed-set paragraph in section 5 (rewritten whole); the idea-branch row of the status table in section 4; the Voice row of the lineup table in section 8 (plus one new Filing team row); the Citadel paragraph in section 13; "building Anima itself" in section 14; step 1's exception, step 2's event writer, step 6 and step 8 in section 16; section 17's voice item (Dedicated sessions, item 3), the "Still open after the final lock" voice line, and the hours sentence in the Oct 2 Living Body dated line.
- **Not touched:** the public pages (renamed later the same day under AN-21: the Anima Map and "Anima, Explained"), the safety rules, every cap and limit, the four contracts' rules (step 1 gained its second exception, nothing loosened elsewhere). The repo is renamed anima-hub on Oct 3 (Tyler's go, about 7 am), and the step 1 kickoff and its drafts were updated for it. The written record of this pass is archive/handoffs/2026-10-03-anima-plan-check-results.md.

## 18. Appendix A: plain-English glossary

- **Agent:** an AI program doing a job. **Role:** the job. **Skill:** the written how-to for the job.
- **API key:** a password that lets a program use an AI service and bills it per use.
- **Append-only:** a file that is only ever added to, never edited.
- **Budget gate (also called the spending gate):** plain code that checks money, tokens, time and the pause switch before any AI call goes out.
- **Cloudflare tunnel:** a way to let one outside service reach the server without opening a door on it.
- **Embedding / meaning fingerprint:** a list of numbers that captures what a memory *means*, so a search can find it by meaning rather than exact words. This doc says "meaning fingerprint".
- **Event stream:** the running timeline of everything that happened.
- **FTS5:** SQLite's built-in word search.
- **gitleaks:** a free tool that scans files for passwords and keys before they're pushed to GitHub.
- **GitHub Desktop:** a free app that keeps a copy of a GitHub repo on your computer.
- **Gospel / strong / reference / hunch:** the four trust classes (section 4).
- **Groq:** an AI service with a free tier, used for cheap chores.
- **HTTPS:** encrypted web traffic.
- **Index (SQLite):** a single-file database on the server that makes searching fast. Everything in it can be rebuilt.
- **Lease:** a time-limited claim on a task that the worker must keep renewing, so a stuck worker's task goes back to the pool.
- **Least privilege:** each program gets only the access its job needs.
- **Lineage / parents:** which earlier memories this one was built from.
- **ntfy:** a free, self-hostable app for sending push notifications to a phone.
- **OAuth:** a "log in with…" style way to give one service access to another without sharing a password.
- **Obsidian:** a free app for reading folders of notes, with a graph view.
- **Rate limit:** a cap on how many requests a door accepts per minute.
- **Repo:** a folder kept in version history on GitHub.
- **SOPS:** a free tool for keeping key files encrypted.
- **Superseded:** replaced by a newer version but kept.
- **systemd:** the server's built-in service manager. It starts programs, restarts them after a crash, and can hard-limit how much memory and processor each one gets.
- **Tailscale:** a private network that links Tyler's phone, PC and server, so nothing needs to be open to the internet.
- **Timing-safe key check:** a check that takes the same time whether the key is right or wrong, so attackers can't guess it piece by piece.
- **Version history:** every change saved with a date, so anything can be viewed or rolled back.
- **Watchdog:** plain code that watches the whole server and acts when something breaks.

**More terms:**

- **Agent Card:** a small standard file describing one role: what it does and how to reach it.
- **Batch jobs:** AI work sent in bulk to run within a day, at half price.
- **Cached reads:** text the AI service has already seen recently (like the always-loaded core), charged at a tenth of the price.
- **Goal drift:** an agent doing flawless work toward the wrong target.
- **Agent runtime (orchestrator):** our own plain-Python program that hands out task cards, calls models, checks the spending gate and records events (section 14).
- **Postgres:** a bigger database for when one server's SQLite is outgrown.
- **Tokens:** the chunks of text AI services count and charge by (roughly three quarters of a word each).

**Added Oct 1:**

- **"At least" score (Wilson lower bound):** a cautious score that stays low until there are enough checks, so a lucky 2-for-2 can't look proven.
- **Backblaze B2:** low-cost online storage where the encrypted backups are kept (chosen over Cloudflare R2, which can't make an add-only key). The backup key can add files but never delete old versions; it can still hide files, and un-hiding needs a separate off-server key (final lock, Oct 2).
- **Branch lock:** a GitHub setting that refuses any change to the main code until every check passes (needs GitHub Pro on a private repo).
- **Canary:** a real, stable fact that must never change (invented ones live only in the test copy); if the nightly tidy changes it, that night's edits are thrown away (final lock, Oct 2).
- **Claude Code hooks:** small scripts that run by themselves at set moments while Claude Code works; here, the builder's guard rails.
- **Dead man's switch:** an alarm that goes off when something stops checking in, instead of waiting for it to report a problem.
- **Dial board:** the one page holding every number Tyler controls (section 15).
- **Fail-closed:** when unsure, the safe choice wins; for example, a file with no label counts as PRIVATE.
- **Game mode:** private-file reading pauses while a game is running, so games keep the graphics card.
- **GitHub Actions:** GitHub's built-in robot that runs the tests and scans on every change.
- **Golden quiz:** questions with known answers that the nightly tidy must keep getting right.
- **Healthchecks.io:** a free outside service that raises the alarm when the server stops checking in.
- **Kill script:** a script on the PC, behind a password, that first cancels anything still running that costs money (AI batches, sandboxes), then switches off the AI keys, cuts the server off the network and powers it down (final lock, Oct 2).
- **OBS Studio:** free screen-recording software; its replay buffer keeps the last 30 seconds ready to save.
- **Privacy labels:** NEVER, PRIVATE, INTERNAL or SHAREABLE, put on every file before anything reads it (section 14).
- **Pull-based deploy:** the server fetches code itself and deploys only a release signed with Tyler's release key, so nothing outside can push code into it (final lock, Oct 2).
- **Qualification test:** about 10 practice tasks with known answers that take a new role-holder from D to C.
- **restic:** a free backup tool that encrypts everything before it leaves the machine.
- **Runner:** the plain-code program that makes every web request for the agents (section 14).
- **Sandbox (hosted):** a rented, throwaway computer where agent-written code runs, wiped after each job.
- **Semgrep:** a free scanner that looks for security mistakes in code.
- **Spaced repetition:** bringing a lesson back after growing gaps (a day, 3 days, a week) so it sticks.
- **Steam achievements:** the official achievement list Steam keeps for each game; the Game Watcher reads it.
- **three.js:** a free toolkit for drawing 3D in a web browser.
- **Veeam Free:** a free Windows tool that saves a full copy (image) of the PC.
- **WebSocket:** a connection two programs keep open to talk; OBS's remote control uses one, locked with a password.

**Added Oct 1 (evening):**

- **AI gateway:** the one plain-code door every AI call goes through; it holds the provider keys, the spending gate, the pause switch and the privacy check.
- **BitLocker:** Windows' built-in disk encryption, so a stolen PC's files can't be read. It comes with Windows Pro; Windows Home has Device encryption instead.
- **Claude Console:** Anthropic's pay-as-you-go account (platform.claude.com) where API keys and credit live, separate from Tyler's Claude app plan.
- **Fingerprint (hash):** a short code worked out from a file's exact contents; if one character changes, the fingerprint changes.
- **Four contracts:** the four rule sets every build step follows (section 16).
- **Four stations:** the four programs the server's jobs run in: core, web runner, pages and alerts (section 14).
- **Passkey:** a sign-in that uses your phone or PC's built-in lock instead of a password, so it can't be phished.
- **Recipe card:** the checklist for one build step: what Tyler provides, what it needs first, the test that proves it's done, and which tests only Tyler can do.
- **Stand-in reference:** a placeholder like "private file #12" that cloud models see instead of a PRIVATE file's name or contents.
- **Workspace:** a capped sub-account inside the Claude Console, with its own keys and monthly limit.

**Added Oct 1 (from the 200-project test):**

- **Audience label:** who may see a result: just me, friends or public.
- **Device encryption:** the Windows Home version of disk encryption. It only protects the disk once Tyler signs in with a Microsoft account, which saves the recovery key; a copy also goes in the password manager and on paper (Microsoft's documentation, checked Oct 1).
- **Filing cabinet:** a project's own small database and file folder, kept apart from the brain.
- **Graphics-card line-up:** the order work gets the graphics card: games, then private-file reading, then experiments and renders.
- **Key box:** a project's locked store of outside keys and logins; only the web runner opens it.
- **Mail slot:** the one checked door where approved outside services send results back in.
- **People tag:** a tag on anything about other people (friends, customers, opponents).
- **PC chores:** the short list of things the PC may do, not just read: OBS clips, video edits, a local model, moving files with an undo copy.
- **Project home:** the standard capped setup a running project gets: memory cap, running budget, health check and pause.
- **Reference:** a trust class for official documents and rules: a dated source, never counted as tested.
- **Standing approval (later):** one approval for a repeating job, with scope, budget, rate and end date.

**Added Oct 1 (the AI lineup):**

- **Bench:** models kept as tryout candidates, not in the lineup.
- **Effort level:** how hard a model thinks before answering; higher effort costs more and is not always better.
- **Model League:** the scoreboard that rates every model on speed, cost and results, and runs tryouts (section 8).
- **Open model:** an AI model its maker publishes, so other companies (like Groq or DeepInfra) can host it, or it can run on Tyler's laptop.
- **Tryout:** a small hidden set of test tasks every candidate model runs, graded by real tests.
- **Zero Data Retention:** a provider setting under which it keeps nothing it receives.

**Added Oct 1 (the evolution session):**

- **Instructions version:** the number on an agent's instructions file in the brain repo. Any change to the file bumps it, and every event the agent creates records it, along with the model (section 5).
- **Neuroevolution:** evolving AI brains by trial and selection (a genetic algorithm): many versions try a task, the best scorers are kept and copied with small random changes, and the cycle repeats. Explored Oct 1; still open (section 17).

**Added Oct 2:**

- **Hidden-test bench:** the one set of hidden tests, in three pots: practice tests a loop may see, selection tests that pick winners, and a sealed exam no agent can read (section 5).
- **Canary task:** an impossible task hidden among real ones; the honest answer is "can't be done", so a pass means something is wrong.
- **Double lock and tripwire:** fingerprints of the judge and the sealed exam, checked before and after every try; a mismatch presses the pause button.
- **Quiz gate:** no instructions change or model swap goes live until it passes the golden quiz.
- **Loop Card:** the one card every improvement loop needs before it runs: goal, sandbox, locked judge, budgets, log, keep or undo, stuck rule and morning report (section 8).
- **Family-tree stamp:** what anything tuned or evolved records: its parent, what changed it, the test-set version, the seed and the cost.
- **Role card:** a role's instructions plus its settings block, in one versioned file (section 8).
- **Role brain:** a role's own shelf in the shared library, so what a role learns stays with the role when the agent or model changes (section 5).
- **Measured or drawn:** the tag on every living-brain item saying whether it shows real data or is there for looks (section 13).
- **True from / until:** when a fact started and stopped being true in the world, kept beside when it was learned (section 4).

**Added at the final lock (Oct 2):**

- **Access table:** which system user each part runs as, what it can write, which secrets it holds and what it can reach (section 14).
- **Brain A/B check:** the same tasks run with and without the learned memory, to see whether the brain really helps (section 5).
- **Commit order:** the one sequence every multi-store change follows, so a crash can always be repaired (contract 1).
- **Door table:** the complete list of ways into the hub (section 11).
- **Eligibility filter:** the plain-code step that removes what a job may not load before anything is ranked (section 5).
- **Idempotency key:** an ID on a request so it can be safely retried without being done twice.
- **Incident:** one open problem that groups repeated alerts with the same cause (section 11).
- **Intent levels:** capture, plan:, do: and Go; only do: and Go can start work (section 6).
- **Ladder-style exam:** a sealed test that only answers "beat the winner by the margin: yes or no", so it can't be learned (section 5).
- **LEGACY label:** old project data, handled as PRIVATE and kept out of the scanner until Tyler labels it.
- **Mailbox repo:** a separate private GitHub repo where cloud jobs leave results and pick up work, so nothing outside can write to the brain.
- **Meaning check:** the guard-word comparison every tidy edit passes, so "unless" and "only" can't quietly vanish (section 5).
- **Outcome unknown:** an outside action that started but whose result was never recorded; it's checked before any retry.
- **Pause generation:** a number on outgoing work so results that land after a resume are checked first.
- **Provenance ceiling:** a memory's trust can never rise above the trust of its source.
- **Repeat-mistake rate:** how often agents repeat a mistake the brain already holds a lesson about; the brain's first measured benefit.
- **Restore generation:** a number in every event ID that goes up after each restore, so IDs never collide.
- **Retrieval quiz:** no-AI questions checking that the right memory comes back in the top 5.
- **Rule of two:** no step ever combines untrusted input, private data and the power to act outside.
- **Signed release:** a version of the hub's code that Tyler has signed on his PC; the server deploys nothing else.
- **Slice (systemd):** a group of services sharing one total memory and processor limit.
- **Sticky alert:** an alert that never drops a level however often it's dismissed.
- **Swap:** disk space the server can borrow as overflow memory when it runs short.
- **systemd credentials:** systemd's way of handing a secret to just one service when it starts.
- **Task pass:** a short-lived pass for one task card, replacing long-lived agent keys.
- **Tamper-evident chain:** each event carries the fingerprint of the one before, so edits or gaps show.
- **Training manifest:** the exact list of examples and versions that trained a learned part.

**Added Oct 2 (night, biology and defense; added by Claude):**

- **Defense map:** the one-page table that names each defense line and where v2 already builds it.
- **Suggested link:** a keyword-matched hint between two memories, drawn faint and left out of measurements, that never changes what loads.
- **Tolerance rule:** every guard counts its false alarms, never loosens itself and never fails open.
- **Block-list:** a list of exact fingerprints of inputs already confirmed bad; adding is instant, removing is Tyler's.
- **False alarm:** a block that Tyler or a later check judged fine.
- **Watcher locks:** the four rules every watcher program must meet before it runs.
- **Recurrence:** a memory used on several separate days; it makes the memory a core candidate, never truer.
- **Trial before building:** try a new piece cheap first (a paper walk-through, a small test, a sandbox or a fire drill); a test, not a copy of real work.

**Added Oct 3 (the plan check):**

- **Anima:** the name of the whole system since Oct 3, 2026 (Latin for breath, life or soul); it was the Shared Brain until then.
- **Maker:** who shaped a record: Tyler, Claude, both, and later the operator or outside input; read from the Who, contributor and filer fields and the route stamp.
- **Food:** any real event the body grows from. Tier one is the map (what, where, when); tier two is contents, kept word for word.
- **Food log page:** the dashboard page listing every feed, when it last delivered and whether it has gone quiet; also where Tyler edits what is watched.
- **Filing team:** the Watcher (plain code, the instant hairline), the Filer (batches of about 30 on a cheap model) and the Checker (flags conflicts) that attach events to cells.
- **Inferred:** the third tag beside measured and drawn: a link or fact an agent guessed, kept visibly apart from facts.
- **Noise floor:** repeated tier-one events of one kind in one hour, stored as one fibre with a count and a first-and-last time.
- **Layered snapshots:** saved pictures of the whole body, dense for recent history and thinned further back, so the scrubber replays only the events after the nearest one.
- **Chat export translator:** a small program that turns one chat service's export into the common plain record (who spoke, when, what, which conversation).
- **Organ:** a network evolved in the Lab that passed admission and lives in the nucleus's model-plug layer as a named tool the operator can call, with a log of every call.
- **Lab gate and organ rack:** the promotion step a network passes with Tyler's approval, and the model-plug layer where approved organs sit.
- **Anchor line:** the one fixed sentence of the brain's own identity, gospel, changed only by Tyler; everything else about itself it writes from its own events.
- **Rejected (idea):** an idea Tyler said no to, kept with his reason; the Idea Lab's Graveyard.
- **Kokoro:** a free text-to-speech model that runs on an ordinary processor; the first voice.
- **PixiJS:** a free toolkit for fast 2D drawing in the browser; the Citadel's tool.
- **Best-of-N baseline:** N random tries at the same cost as the method being tested; a method must beat it, because apparent gains often vanish against it.
- **Variety (per round):** how different the candidates in an improvement loop still are; falling variety warns of a winner-takes-all collapse.

**Added Oct 6 (Tyler's calls):**

- **Genius Ladder:** Tyler's own game on the dashboard (working name). He earns by deciding well, not by clicking a lot; 100 levels in 10 tiers of 10 ranks (section 13).
- **Genius Score:** the Genius Ladder's main stat: the share of Tyler's calls that held up. Updated weekly.
- **Ladder tiers:** lowest to highest: Lab Gremlin, Garage Tinkerer, Plumbus Polisher, Portal Gun Apprentice, Meeseeks Wrangler, Pickle Engineer, Microverse Architect, Interdimensional Cable Hacker, Citadel Commander, Beyond the Central Finite Curve.
- **Beyond the Central Finite Curve:** the top tier. In Rick and Morty, the Central Finite Curve walls off the universes where Rick is the smartest being; beyond it is everything else.
- **The Citadel:** the main hub screen where Tyler watches agents work and hands out jobs, drawn 2D in PixiJS first and built 3D-ready, so it can grow into 3D later (Oct 7). Any later world is named when it's added.
- **Expedition:** a Genius Ladder goal that runs for weeks, taken from the real roadmap, with a few objectives and a reward.
- **Lab Directive:** an always or never rule Tyler signs, shown with a seal stamp.
- **OVERRIDE stamp:** what shows when Tyler stops a mission inside its veto window.
- **Crew Board:** Tyler's view of which agent holds each key role.
- **Lab Report:** a monthly recap built from real data, including Tyler's best and worst call and what each taught.
- **Pull request:** a proposed change on GitHub that gets reviewed before it joins the main copy of the code.
- **Codex:** OpenAI's coding agent; it reviews every pull request on the hub's GitHub repo through Tyler's ChatGPT plan.

**Names from the research:** *cass\_memory\_system* (an open-source shared memory for coding agents, very close to this design); *Mem0* and *Letta* (memory tools for AI agents); *SEPIA* (an open-source voice assistant that splits ears and brain); *Arize Phoenix* (a viewer for AI call traces); *Chase AI* (a creator whose agentic-OS videos inspired the skills idea and the independent-review loop, which he calls the "Claudex loop").

## 19. Appendix B: research findings and sources

**What the research confirmed.** The whole design was checked against real 2026 builds. Each major piece matches a documented, shipping pattern; that doesn't prove this combination works, which only testing will show (Oct 1). A source table (each claim with its source, date and type: checked fact, study, story or estimate) is built step by step: each build step checks the vendor facts it relies on and records them in its results doc. Step 1's facts were researched on Oct 2 (archive/research/2026-10-02-final-lock-research.md in the Anima Project) and are re-checked by the step 1 session before it relies on them (re-scoped at the final lock, Oct 2).

- **Truth and freshness:** cass\_memory\_system halves a rule's confidence every 90 days unless rechecked and can retire harmful rules; Mem0's decay only re-ranks results. The librarian is a known pattern (a "consolidation" or "reflection" pass), and cass\_memory\_system turns scattered session history into cross-agent memory almost exactly as designed here.
- **The nightly tidy:** a Sept 2026 practitioner post calls consolidation "the half of agent memory nobody builds"; Letta ships the same idea as "sleep-time" agents.
- **The reporter stack** (always-on server + ntfy phone push + Tailscale dashboard) is already running as a single project on GitHub.
- **Voice split** (brain on the server, ears and voice where Tyler is) is a proven architecture: SEPIA does it. The order is settled everywhere: mic → wake word → speech-to-text → brain → text-to-speech → speaker, and raw audio never leaves the device until the wake word fires.
- **Hierarchy, tiebreaker and safety officer** all match documented patterns (Google lists eight multi-agent patterns; field guides describe the same hard rules / supervisor / human escalation stack and a dedicated monitor that pulls the brake on loops, overspend and goal drift).
- **Agents misaligning with each other** is about 32% of multi-agent failures (MAST, NeurIPS 2025, final version). Fix: explicit contracts at every handoff, checked at the boundary, no hidden shared state. That's the handoff contract.
- **Fact-checked Sep 30, 2026:** every number and tool claim was checked against its source and wrong figures were corrected. Oct 1 findings and their sources are recorded in the Anima Project (archive/research/2026-10-01-overnight/sources.md and archive/decisions/2026-10-01-opus-review.md).

**Sources:**

- [Why multi-agent systems fail (MAST), NeurIPS 2025](https://proceedings.neurips.cc/paper_files/paper/2025/file/b1041e52d3be19f0a9bc491657488e4a-Paper-Datasets_and_Benchmarks_Track.pdf)
- [Quantifying overclaiming in frontier LLM agents, Sept 2026](https://arxiv.org/abs/2609.20812)
- [False success in LLM agents, ICML 2026 workshop](https://arxiv.org/abs/2606.09863)
- [METR: recent frontier models are reward hacking, 2025](https://metr.org/blog/2025-06-05-recent-reward-hacking/)
- [ImpossibleBench](https://arxiv.org/abs/2510.20270)
- [Write-up of the $47,000 agent loop](https://www.runwaize.com/blog/20251016-47k-agent-loop/)
- [Google: multi-agent patterns in ADK](https://developers.googleblog.com/developers-guide-to-multi-agent-patterns-in-adk/)
- [Augment Code: swarm vs supervisor](https://www.augmentcode.com/guides/swarm-vs-supervisor)
- [Holistic AI: guardian agents](https://www.holisticai.com/learn/what-are-guardian-agents)
- [Self-written tests study, 2026](https://arxiv.org/abs/2607.24300)
- [Self-improving research agent study, 2026](https://arxiv.org/abs/2609.26457)
- [ntfy docs: config and phone](https://docs.ntfy.sh/subscribe/phone/)
- [cass\_memory\_system](https://github.com/Dicklesworthstone/cass_memory_system)
- [Letta: sleep-time agents](https://docs.letta.com/guides/agents/architectures/sleeptime)
- [SEPIA docs](https://github.com/SEPIA-Framework/sepia-docs)
- [systemd resource control](https://man7.org/linux/man-pages/man5/systemd.resource-control.5.html)
- [Arize Phoenix self-hosting](https://arize.com/docs/phoenix/self-hosting/configuration)
- [Langfuse self-hosting](https://langfuse.com/self-hosting)
- [Helicone joins Mintlify](https://www.helicone.ai/blog/joining-mintlify)
- [3d-force-graph](https://github.com/vasturiano/3d-force-graph)
- [Claude custom connectors](https://support.claude.com/en/articles/11175166-get-started-with-custom-connectors-using-remote-mcp)
- [Anthropic: static header support for connectors](https://github.com/anthropics/claude-ai-mcp/issues/112)
- [Anthropic consumer terms](https://www.anthropic.com/legal/consumer-terms)
- [Claude Code legal and compliance](https://code.claude.com/docs/en/legal-and-compliance)
- [Groq rate limits](https://console.groq.com/docs/rate-limits)
- [Tailscale pricing](https://tailscale.com/pricing)
- [Cloudflare Tunnel](https://developers.cloudflare.com/tunnel)

**Living brain growth research (Oct 1):**

- [Gource](https://gource.io/)
- [Building Code Metamorphosis](https://dev.to/govindvyas/building-code-metamorphosis-a-visual-journey-through-github-repository-evolution-21k6)
- [Space colonization experiments (Jason Webb)](https://github.com/jasonwebb/2d-space-colonization-experiments)
- [Morphogenesis resources (Jason Webb)](https://github.com/jasonwebb/morphogenesis-resources)
- [Differential growth (Cycling '74)](https://docs.cycling74.com/learn/articles/geom-differential.growth)
- [Floraform (Nervous System)](https://n-e-r-v-o-u-s.com/blog/?p=6721)
- [Synaptic pruning](https://en.wikipedia.org/wiki/Synaptic_pruning)
- [Hebbian learning and pruning model (Frontiers, 2019)](https://www.frontiersin.org/journals/computational-neuroscience/articles/10.3389/fncom.2019.00022/pdf)
- [Trimming the Hairball (Microsoft Research)](https://www.microsoft.com/en-us/research/wp-content/uploads/2018/12/TrimmingTheHairball.pdf)
- [Small-world network](https://en.wikipedia.org/wiki/Small-world_network)
- [Sholl analysis](https://cyberbytes-it.co.uk/sholl-analysis/)
- [Seeded random numbers (js13kGames)](https://js13kgames.com/p/random-number-generation.html)

## 20. Appendix C: history and superseded plans

Kept so the reasons behind today's design aren't lost. Nothing here is current. Full records are the docs "Scooby — Full History" and "Cheese — Full History", with raw notes in the Anima Project under history/.

**Scooby (retired Sep 30, 2026).** Scooby was a voice assistant on Tyler's laptop. The plan was to move his mind to the server next to the brain (always-on, holding the librarian and guardian roles), keep his ears, voice and wake word on the laptop, and give him a new model since the server has no graphics card. Options considered: Claude via an API key, a separate free Groq account (its free models were then gpt-oss and Qwen; Llama left the free tier Aug 16, 2026), or keeping the laptop model as an optional helper. The Claude subscription was ruled out: always-on automated use must go through an API key. He was shut down and his PC setup removed instead; his jobs become the operator role. Full record: "Scooby — Full History".

**Cheese (shut down Sep 30, 2026, for a full rebuild).** A trading bot that ran on the same server. Its data is archived and kept so useful parts can be studied. The old plan was for Scooby to share its server with hard caps so Cheese always won on memory and processor; that became the general "one server, every service capped, fence first" rule. Full record: "Cheese — Full History".

**Superseded plans:**

- **"Build a spine first."** A pressure-test proposal to build only the brain, inbox, reporter and health first and earn the rest later. Overridden: design the whole system, then build most of it at once.
- **Two pages.** An early page set (the brain + the agents working together). Replaced by the four pages.
- **The $80 monthly ceiling** (alert at $64, auto-pause at $80). Dropped until real costs are known; replaced by the runaway breaker.
- **The guardian role.** Folded into the safety officer.
- **Single "confidence" score.** Split into truth and freshness.
- **"3–5 bad outcomes or a quality drop over \~20 uses."** Replaced by one bad-streak rule.
- **"Every capture is gospel."** Split into Tyler's words (authentic) vs rules (gospel).

**Superseded at the final lock (Oct 2):**

- The 30-minute deploy heads-up → Tyler's signed releases.
- The brain repo's incoming folder → a separate mailbox repo.
- The tidy on free Groq first → Sonnet 5.5 at batch price.
- Parents only on the 10–15% of action-driving memories → automatic lineage for every memory.
- "Visible up, hidden flat = cheating" → "no demonstrated improvement".
- Planted canary facts in the live brain → real, stable facts.
- Long-lived per-agent identity keys → per-task passes.
- Rank lost for schema bounces → bounces count on the reliability line only.

**Superseded Oct 2 to 3 (the voice session and the plan check):**

- Events from the hub only → everything Tyler does is food, through the watchers (Tyler, Oct 2 by voice).
- A small starter seed set holding his preferences and general lessons → the minimal seed; preferences and lessons arrive as food on day one (Tyler, Oct 2 by voice).
- Google Chirp 3 HD as the voice (the Oct 1 research pick) → a streaming pipeline with Kokoro first (Tyler, Oct 2 by voice).
- Measured or drawn → measured, drawn or inferred (Tyler, Oct 2 by voice).
- Nothing deleted on the old server except the key files → also the old daily backups, newest kept, with his yes at the time (Tyler, Oct 2 by voice).
- Each day's shape saved for the time-lapse → layered snapshots (Tyler, Oct 2 by voice).
- "The Shared Brain" as the system's name → Anima (Tyler, Oct 3); swept from every record on Oct 3 (AN-21).

**The early living-brain physics (superseded Oct 1).** Claude's first suggestion for how the living brain would move: mass = how proven (trusted memories heavy, sinking to the centre, others orbiting them); springs = real connections, pulling tighter with each use together; heat = activity; evaporation = decay, with stale memories drifting outward and fading; collisions = contradictions, pushing apart and flashing; colour = shelf, with a warning colour for quarantined memories. Replaced by Tyler's growth rules in section 13 (cells that grow and split, branching toward real activity, links that strengthen with use or fade).

**If an iPhone is ever added:** ntfy can't push in the background on iPhone by itself; Apple requires its own push service. One server setting (upstream-base-url) sends a tiny content-free wake-up ping through ntfy.sh, and the phone fetches the real message from our server. iPhone can't break through Do Not Disturb this way yet.

**Parked ideas:** "Jev" (an idea Tyler mentioned as a cheap decision helper; what it is gets confirmed with Tyler before it's used) and Chase AI's dashboard ideas (skill buttons, document trail, source pop-ups) are parked for the dashboard build.
