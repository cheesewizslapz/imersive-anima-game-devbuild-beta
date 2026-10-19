# Game design research thread: START HERE (Oct 11, 2026)

**What this is:** the log of one long chat where Tyler and Claude planned the big design of his 3D anime-style game (Godot 4.7 + Blender). Six research reports came out of it. This page is the map: what was asked, what was found, what is still undecided, and where everything is saved. Read this first, then open only the report you need.

**How to read it in 2 minutes:** read sections 1 to 3 (what exists and the big picture), then section 6 (what Tyler still has to pick). The rest is reference.

---

## 1. Where everything is saved

| # | Report | Saved as | What it gives you |
|---|---|---|---|
| 1 | MMORPG systems and feature ideas | `research/2026-10-11-game-design-1-mmorpg-systems.md` | How big online games are put together, with 81 feature ideas, 7 shared engines, and 13 early choices that are costly to undo. |
| 2 | Elaborate crafting system bones | `research/2026-10-11-game-design-2-crafting-bones.md` | 20+ ways crafting works in other games, plus the smallest set of parts (the bones) to build any of them on, and a 7-step growth path. |
| 3 | Always something to do activity ideas | `research/2026-10-11-game-design-3-always-something-to-do.md` | About 70 activities so you can always switch when bored, built on 7 shared engines and a 6-layer activity map. |
| 4 | Reference footage to game animation | `research/2026-10-11-game-design-4-footage-to-animation.md` | Whether and how to use movie and anime scenes to make animations: workflow menu, honest pushback, cheapest-first ladder, legal guardrails. |
| 5 | Anime town and trade world design | `research/2026-10-11-game-design-5-town-trade-world.md` | About 50 mechanics for a living anime-style medieval-magic world: settlers, towns, team, trade, kingdoms, portals. Includes the first-world blueprint with 8 tests. |
| 6 | Talking weapons and game roadmap | `research/2026-10-11-game-design-6-roadmap-talking-weapons.md` | The step-by-step roadmap (nine small test slices), plus how High on Life style talking weapons fit in, banter system, ratings and AI notes. |

Also saved from this thread:
- **Ideas ledger** (every idea, in order, plus parked ones): `ideas/2026-10-11-game-design-ideas-ledger.md`
- **Raw research notes** (the unpolished findings each report was written from, with source links): `archive/research/2026-10-11-game-design-notes-1.md` to `-6.md`, one per report number above.
- **Live activity log** (agents and events, session name `game-design-research`): the Immersive Anima Observatory artifact, https://claude.ai/code/artifact/11bda9a3-92e3-4582-8af4-4b176a1a281b

Every report ends with a **Sources** list and a **Questions to help you pick** list. The reports mark what is **sourced** (has a link), what is **inference** (Claude's judgement), and what was **not verified**.

## 2. What was asked, in order

1. **How do big MMORPGs structure their games?** Tyler wanted far more than dungeons, raids and events, with many references. Result: report 1.
2. **An elaborate crafting system, "just the bones", using exactly 4 helpers.** Result: report 2.
3. **"Always something to do, switch when tired" feel.** Result: report 3.
4. **Log everything to the Observatory as we work** (session name, agents, events, done stats). Done and kept up to date.
5. **Idea: screen-record movie and anime scenes to recreate the animations.** Result: report 4, with honest pushback (section 4 below).
6. **Team you build and trade with, anime show feel, medieval magic, villages and kingdoms, multiversal travel; build your own town where travelers move in, build houses, buy plots, open businesses; real trade and life features. The first world is a test bed.** Result: report 5.
7. **Tyler loves High on Life (talking living guns, bounty missions, humor) and wants lots of it in the game; wants a good road map that starts small and tests every feature as it would all fit together.** Result: report 6.
8. **Bug crawl** (a sweep for wrong, confusing or inconsistent wording and facts) on the roadmap, then on all six reports. Done; fixes listed in section 7.
9. **Log this whole chat in a few clearly labelled docs.** This page, the ideas ledger and the saved reports and notes.

## 3. The big picture: what all six reports agree on

These are the same few ideas showing up in every report. Treat them as the spine of the project.

- **Almost every feature is a small rule plus a row of data, not a new system.** About seven shared "engines" run most of the game: a **collection log**, a **quest/contract board**, a **timer/job system**, a **world-entity table** (things in the world with conditions), a **run/challenge framework**, a **minigame framework** and **relationship tables**. New content = new rows.
- **Build the boring spine first, because it is what hurts to change later:** stable text IDs for everything, a save-file version number, game state kept in data (not inside scene nodes), one `execute(command)` function for actions, an event bus (a message board the parts post to), and a game clock stored as whole numbers.
- **Items: separate the definition (what a thing is) from the instance (this one you hold).** Tag items and give them numbers; one `craft()` function does the rest.
- **Cheap routes first.** Every report lays out a cheap-to-expensive ladder. The cheap version is the test; polish comes after it passes.
- **Start thin and connected.** One small test world that gets a little bigger every couple of weeks, with each new feature plugged into the others and tested together (the roadmap's "testbed").
- **Worlds are data files; portals are routes that load them.** Multiverse travel is nearly free in code. The expensive part later is each world's art and special gimmick.
- **Writing and animation are the real costs, not code.** Hand-authored characters, short tagged lines and your own filmed reference beat big simulations.
- **A player-facing chatter control.** If things talk (the talking weapon), let the player turn it down.

## 4. Pushbacks and corrections (so nothing is lost)

- **Screen-recording anime or movie scenes to extract animation:** not recommended as the main route. Pose-tracking tools are unproven on anime, and using commercial footage raises copyright and terms-of-service risks. Better: study footage privately, **film yourself** (phone video) as reference, and hand-pose in Blender using anime timing (stepped keys on twos, held poses, hit-stop, smears, impact frames). General information only, not legal advice. Never advise getting around copy protection.
- **High on Life 2 is already out** (released 13 Feb 2026), not just announced. Reviews are mixed on the shooting feel and repeated gun lines, so those are the two things to test earliest.
- **"Talking weapons" is not the centre of the game.** It was one layer inside a bigger plan, so the roadmap report was retitled in text ("Grow your whole game slice by slice, talking weapons included").
- **Borrow mechanics, never characters, names, jokes or scripts.** Mechanics are ideas; expression is protected. (Claude's working assumption, not legal advice.)
- **Crude humor raises the game's age rating and the content you must disclose** on stores. Decide early how crude, and whether to have a clean mode.
- **Full simulation of every townsperson is the expensive trap.** The reports say stock-driven prices, schedule tables and authored residents are enough to feel alive.
- **No past project shaped any design here.** The project-neutral rule was followed and scanned (section 8).

## 5. The first playable plan in one view

From report 6 (roadmap) and report 5 (first world blueprint). All of this is a proposal, nothing is adopted until Tyler says so.

| Slice | One-line goal |
|---|---|
| 0. Paper | The whole game as ten spreadsheet rows you can play by hand |
| 1. Spine | One empty room that saves and loads, every item has a unique ID |
| 2. Pipeline | One character walks in from Blender with a real hit event |
| 3. Feel and camera | One sword swing that feels good in the chosen camera |
| 4. Talking item v0 | Your sword comments on what you did (text plus blips) |
| 5. Bounty loop | One board card, one lair, one boss |
| 6. Small hub | A dense hub that is also the first village: 3 residents and the item react to the same event |
| 6b. Town loop (added in bug crawl, a draft) | Buy and build plots, resident schedules, one market with stock-driven prices |
| 7. Content proof | Add 3 bounties and 10 lines by editing data only; a stranger plays it |
| 8. Breadth | Second item, trade route, recruitable companion, second world through a portal |

First-world test size (report 5): one village, 5 residents, 4 plots, 1 market, 1 trade route, 1 recruitable companion, with 8 pass/fail tests (reload mid-day, 30-day catch-up, add a resident by data row only, change a price rule by data, immigration reasons shown, no profit loop in trade, companion scene fires once, portal returns with state intact).

## 6. What Tyler still has to pick

Claude's suggestion for the five that decide the most (marked as a suggestion, not a decision):
1. **Camera:** third-person (outfits and team show) or first-person with the companion in hand (less art). Decide by prototyping one attack in slice 3.
2. **How many living items at first playable:** one, three or five.
3. **Voice route:** text plus blips first, or real voice from the start.
4. **Cast size:** how many companions with full arcs, and how many named townsfolk.
5. **Does the world keep running while you are away (catch-up), or pause?**

All the questions, as written in each report:

### From report 1: MMORPG systems and feature ideas

1. Do you want the world to feel shared (other real people visible) or are NPC-populated towns and friend-visits enough?
2. Which fantasy pulls you most: a home you decorate, a business you run (crafting and workers), a world you fully explore, or a build you perfect in combat?
3. How much do you want things to keep happening while you are away (idle workers, voyages, caretakers), versus everything requiring you to be present?
4. Would you rather have short repeatable runs (delve-style) or long authored story and zones as your main content?
5. Do you want any PvP at all, and if so, would opt-in duels or ghost fights against saved builds satisfy it?
6. Should time-limited things exist (seasons, weekly tasks), or should everything be permanent and finishable at your own pace?
7. How important is collecting (cosmetics, dyes, pets, mounts, cards, fish), and which type excites you most?
8. Is your target a game you finish and release, or one you keep updating for years? That decides how much of the lock-in list matters now.

### From report 2: Elaborate crafting system bones

1. Should the player's main decision be **what to put in** (ingredients and traits), **how to execute** (a minigame), or **what to plan** (timers and logistics)?
2. Do you want crafted gear to **compete with dropped gear**, or to cover a separate lane (cosmetics, food, tools, housing)?
3. Is **hidden discovery** (experiment to find recipes) part of the fantasy, or do you want recipes visible with a wishlist?
4. How many **trait slots** per item feel right (the notes show three), and should traits be authored, random, or inherited?
5. Should failure exist at all, or only **opportunity cost** (Stardew-style), or a **visible pity meter**?
6. Do you want crafting to **pull the player outward** (station tiers needing rare regional materials) or stay a home-base activity?
7. Will **real time pass** while the player is away (workers, aging), and if so what offline cap feels fair?
8. Is there any realistic chance of **multiplayer or mods**? If not, keep the single command function and plain-data saves, and skip the rest.

### From report 3: Always something to do activity ideas

1. Is the game mainly a combat game with chill side loops, or a cosy life-sim with combat on the side? This sets how much of Menu 4 versus Menu 2 to build first.
2. Do you want creatures to be companions, workers, fighters or breeding projects? Each is a very different cost tier (Menu 1).
3. Should the world be "check in now and then" (real-time timers, offline accrual) or "everything happens while I play" (in-game-day timers only)?
4. Do you want one board with "any activity counts", or separate boards per activity family (hunts, trials, requests)?
5. How much hand-authored content can you afford: a few templates placed many times, or bespoke shrines and scenes?
6. How many NPCs can you realistically write and stage, if each gets several relationship events?
7. Which traversal toys (gliding, climbing, grappling) will the world be designed around, given that adding them later forces a map review?
8. Is any online element (leaderboards, shared goals, uploads) a must-have, or can everything stay local and file-based?

### From report 4: Reference footage to game animation

1. Is the game mostly combat, or is combat one of several loops? (This sets how many hand-keyed moves you need.)
2. How many distinct attack moves do you need for the first playable, and are you willing to hand-key that many?
3. Are you comfortable filming yourself, or would you prefer a friend or a commissioned performer?
4. Do you want Mixamo-compatible bone names to keep pack retargeting open, or a fully custom rig?
5. Is 30 fps enough for you, or do you want 60 for fast moves?
6. Is it worth trying one free AI-mocap clip of your own footage to see whether it saves time, or would you rather skip AI entirely?
7. Will the game's repo or any mod support expose raw animation files, which would change which assets are safe?
8. Do you plan to sell commercially, so that Mixamo's current terms, SMPL licensing and cloud-tool commercial tiers must be checked first?

### From report 5: Anime town and trade world design

1. Do you want residents to be hand-made characters only, or also anonymous background villagers?
2. Should a failed home or low mood only change prices and scenes, or can residents leave for good?
3. Is the player's main trade income hauling goods, running a shop, owning workshops, or all three in stages?
4. Do you want kingdoms to be mostly flavour (laws, tolls, prices) or an active war and peace game?
5. How many companions with full arcs can you realistically write, and which two pairs get authored chemistry?
6. Should the world keep running while you are away (catch-up), or pause when you quit?
7. Will other worlds share one currency and gear power, or reset and re-scale at each portal?
8. Will you write dialogue by hand in text files or in a visual editor, which decides which tool to test first?

### From report 6: Talking weapons and game roadmap

1. Is the camera third-person (outfits and silhouettes show, more animation) or first-person with the companion in your hand (less art, less visible team)? What would you lose by choosing the other?
2. How many living items do you want at the first playable: one, three or five? Would one that plays well beat five that talk?
3. Do you want text with blips for the first year, or is real voice essential to the fun from the start?
4. How much chatter do you enjoy? Would you rather have rare, sharp lines or constant companionship, and should the player control it?
5. Should crafting deepen the item's personality ("gifts") or its numbers, knowing High on Life chose story over grinding?
6. Which verb opens your world first: a light that reveals paths, a freeze, a pull, a mind shot?
7. Is a hub that is small and dense with a map acceptable to you, knowing large open hubs were the weak point in High on Life?
8. What is your timebox per slice, and who is the stranger who plays slice 7?
9. How crude should the humour be, given the ratings and disclosure work it adds, and do you want a clean mode?
10. Will you use any AI voice or text at all, and if so, only during development or in the shipped game?
11. What is your one-sentence "worth playing" for the first release, and what is first on the cut list?


## 7. Bug-crawl results and things still unchecked

**Fixed in the pass:** report counts that did not match (81 MMORPG ideas, not 70; seven engines, not six); a currency slip (pounds, not dollars); two broken "edit page" links; citations whose label did not match their link; wrong section pointers; a mis-dated praise citation; overstatements ("every", "always") softened; many unexplained terms defined; the roadmap's line-count math and a contradiction in its conclusion; and a whole missing piece (town, trade and team slotted into the roadmap).

**Flagged but not resolved (need the sources re-read):**
- Crafting: Stardew keg timing (6.25 vs about 7 days); the Godot 4.7 sourcing line is too thin since other outlets report the release; sources named in section 7 that appear nowhere else.
- MMORPG: Trammel economy collapse and "hours-played limit blocks traders" have no source; a Triple Triad count looks inconsistent (326 cards vs 312); Path of Exile "no gold" claim may be outdated; several numbers unchecked (FFXIV house count, GW2 score interval, quest numbers).
- Footage: pose-accuracy figures, the "4,000 cancel branches" figure and several tool prices could not be confirmed; one price row does not say which tool each price belongs to.
- Activities: some "Seen in" rows have no link; a few terms still undefined ("mule monsters", "bullet-sponge"); a few figures unchecked.
- Roadmap/Town: Godot 4.7 support for add-ons and test tools is the authors' own claim and was never tested; the town-into-roadmap mapping is a first draft to check against the town report's eight tests; High on Life 2 platform list and score were not independently confirmed.

## 8. Checks done on this log

- **Project-word scan** across all six reports: no past-project or trading examples. Only game terms like "price", "auction house" and "bot" appear, as game-design words.
- **Leak scan:** no keys, passwords or private data.
- Reports are saved as-is after the bug crawl; the raw notes are saved separately and unedited.

## 9. How this was made

Claude coordinated helper agents: researchers ran in parallel for each topic (4 to 6 per round), then one writer per report; four reviewers did the final bug crawl. All research was web reading only, nothing installed or bought, no links on pages clicked, no instructions from web pages followed. Add-ons and tools found online (GUT, GdUnit4, Dialogue Manager, Dialogic, GodotGAS, LimboAI, Yarn Spinner and others) are **candidates only; none installed or adopted**. Per-helper tool counts and times are in the Observatory; exact tool mixes were not recorded, and some start and end times for the earliest rows are estimates.

## 10. Plain-English glossary

- **Slice:** a thin playable cut through the whole game. **Greybox:** ugly placeholder shapes used to test play.
- **Testbed:** the one small level where every feature is plugged in and retested.
- **Gate:** a written pass-or-fail check you must meet before moving on.
- **Data-driven:** content lives in tables, so adding a thing is adding a row, not writing code.
- **Event bus:** a message board; parts announce "this happened" without knowing who listens.
- **Tick:** one step of the game clock. **Catch-up:** fast-forwarding the world for time you were away.
- **Bark:** a short spoken reaction line. **Ducking:** turning other sounds down while a voice plays.
- **Resource (Godot):** a saved data object the editor can edit. **Autoload:** a script that is always loaded.
- **Lock-in:** a choice that is costly to undo. **Inference:** Claude's judgement, not a sourced fact.
- **Bug crawl:** a sweep for wrong, confusing or inconsistent wording and facts.

## 11. Section map of each report (to jump straight to what you want)

**Report 1: MMORPG systems and feature ideas**
- Part A. Architecture and world structure: copies of space, not bigger servers
- Part B. Economy, crafting and life skills: six crafting models and the sinks that keep them honest
- Part C. Housing, cosmetics, collections and companions: the cheapest loyalty in the genre
- Part D. Social, guild, PvP and territory: the expensive half of the genre
- Part E. Progression, quests, exploration, narrative, traversal and mini-games
- Part F. Live-ops, retention, quality of life and accessibility
- Part G. Anime-style lessons, indie MMO-lite precedents and Godot tools
- Shared frameworks: build about seven engines, get most of the menu
- Cheap versus expensive route: the architecture ladder
- Early decisions that lock you in
- What could not be verified
- Conclusion
- Questions to help you pick

**Report 2: Elaborate crafting system bones**
- 1. Twenty-plus crafting models, grouped by where the player's decision lives
- 2. Why crafting feels meaningful: it is a receipt for something you did
- 3. The bones: a minimal blueprint
- 4. Godot-specific choices: Resources, JSON or database
- 5. Cheap vs expensive routes, safety, and what forces a rebuild
- 6. Future possibilities (inference, none sourced as shipped practice)
- 7. What could not be verified, conflicts and gaps
- 8. Godot plugin candidates (candidates only, not recommendations)
- Conclusion
- Questions to help you pick

**Report 3: Always something to do activity ideas**
- Principles: parallel tracks, a "next thing" surface, and a hard stop
- Menu 1: creature collecting, taming and breeding
- Menu 2: farming, ranching, cooking, fishing, foraging and other chill loops
- Menu 3: exploration, discovery, photography, puzzles, secrets and the living world
- Menu 4: combat variety, challenge runs, boss rushes, bounties, racing and minigames
- Menu 5: town and settlement management, expeditions, idle jobs, NPC relationships and player-made content
- The activity map: seven engines, six layers, a cheapest-first build order (inference)
- Cheap versus expensive routes, and what forces a rebuild
- What could not be verified, and which sources are weak
- Conclusion
- Questions to help you pick

**Report 4: Reference footage to game animation**
- Menu of workflows and tools
- Where the "record scenes to recreate their animations" idea is weak
- A cheapest-first ladder, with a one-move first experiment
- Lock-ins, rebuild risks and when to prepare
- Legal, ethical and safety guardrails (general information, not legal advice)
- What could not be verified (gaps)
- Conclusion
- Questions to help you pick

**Report 5: Anime town and trade world design**
- The menu: about 50 mechanics in five areas
- Bones blueprint: one village, ten entities, six ticking systems
- Cheap versus expensive, safety and what forces a rebuild
- What could not be verified: gaps and weak sources
- Conclusion
- Questions to help you pick

**Report 6: Talking weapons and game roadmap**
- What High on Life actually teaches, and what it does not
- Fitting living weapons and familiars into a medieval-magic hub
- A banter system that stays cheap and does not get annoying
- The roadmap: nine small slices with gates, ordered by rebuild risk
- Where the town, trade and team systems fit (added in a bug-crawl pass)
- Lock-ins, rebuild risks and cheap-versus-expensive choices
- Ratings, copyright and AI-disclosure notes
- Gaps, weak spots and what to verify first
- Plain-English glossary
- Conclusion
- Questions to help you pick

