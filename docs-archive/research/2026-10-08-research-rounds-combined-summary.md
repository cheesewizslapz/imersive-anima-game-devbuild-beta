# Anima research, rounds 1–3 combined (Oct 8, 2026)

**What this is.** One summary of three research rounds, sorted by topic instead of by round. Nothing new was researched and nothing is adopted; every finding waits for Tyler's yes. Cost so far: C$0.

**How to read the marks.** Each bullet ends with a tag for where it came from (R1 = round 1, R2 = round 2, R3 = round 3, plus the lane or job) and a status against the foundation doc (v3.22): **[decided]** = already in the foundation, **[conflicts]** = goes against a decided rule (named), **[open]** = not settled. Games, films and books named here are inspiration only, never a style to copy.

---

## The coolest findings first

1. **You can breed real language models on a gaming laptop, in minutes, for free.** A free tool called mergekit blends two small AI models into a child. One example merge took about 10 minutes on the plain processor, no big graphics card needed. Tyler could chat with parent A, parent B and the child side by side on the same 10 questions. (R2·Job B)
2. **The snap-together build mode can be made from free built-in parts.** Point the mouse, the piece snaps to a grid, a ghost shows green if the spot is free and red if it is taken, and Ctrl+Z undoes it. That is C$0, and building it is itself a learning quest. The only ready-made plugin costs US$40+ (more than C$40) and would fight our own save format. (R3·Job B)
3. **The companion can remember everything and still stay fast, and it can learn from being corrected.** Keep every raw event forever in one small database file, and put summaries on top as extra indexes, never as replacements. Squashing history into facts alone made recall worse, and stuffing the whole history into a model made it much worse (one top model fell from 0.870 to 0.606). When Tyler corrects a mood guess, the correction becomes a lesson that points back to its raw events. (R3·Job D and addendum)
4. **The three seeds can each have a real look, and one lights up as he climbs.** The "Lantern Seed" is a dark cracked shell with a real small lamp inside. Light leaks only through the cracks, the banner projects the seed's name onto the wall as it spins, and in the grown tree only finished nodes hold lamps. The "Rot-Bloom Pod" cleans one branch per finished quest. (R3·Job A)
5. **Boredom, not frustration, is the thing to watch for.** In three learning programs, boredom stuck around longest and went with clicking through without trying. Confusion was healthy if help was close and it got resolved, which matches Tyler's "foggy start, then it clicks". (R2·Job C1)

---

## AI Forge and the breeding tank

- Two tiny evolving brains can be bred like parents. NEAT (a way to breed small networks) lines up matching "genes" so the child is not scrambled. It is a free Python tool and runs on any laptop. (R2·Job B) **[decided]** (rung 1 of the breeding tank)
- Merging two small language models is free and CPU-friendly. Parents must share the same base model, for example two fine-tunes of Qwen2.5-0.5B. (R2·Job B) **[decided]** (rung 3)
- The "blend slider" experiment shows why merges break when parents started from different places. (R2·Job B) **[decided]** (rung 2)
- The merge menu: linear "soup" (a weighted average), SLERP (a smooth curved blend, two parents only), task arithmetic (add or subtract what fine-tuning taught), TIES (keep only the biggest changes), DARE (randomly drop changes, scale the rest). (R2·Job B) **[open]**
- Small models that fit a gaming laptop: Qwen2.5 at 0.5B (398 MB), 1.5B (986 MB) and 3B (1.9 GB). The 0.5B and 1.5B are Apache-2.0; 3B has its own licence. The realistic range is 0.5B to 3B, an estimate not tested on Tyler's machine. (R2·Job B) **[open]**
- Safety: merging in even one model that lost its safety training can spoil the child. Treat every child as untested, keep it offline, use test prompts only. (R2·Job B) **[open]**
- Fake gains: public leaderboard tests can leak into training, so a merge can look better than it is. Test on our own hidden prompts. (R2·Job B) **[open]**
- Licences carry over from both parents; mixed licences need a check first. (R2·Job B) **[open]**
- Downloads come only from official pages, each with Tyler's yes; the two ~1 GB fine-tunes are asked about when rung 3 arrives. (R2·Job B) **[decided]**
- Later options: evolutionary model merging (a computer tries many mixing recipes and keeps the best; heavy, only realistic with 0.5B models on a laptop), EvoTorch for evolving bigger brains, and layer-stacking "frankenmerges" (very experimental). (R2·Job B) **[open]**
- Game ideas for showing two-into-one: a fuel item to start the tank (Palworld), a compatibility check and one "universal donor" base model (Pokémon), a recipe chart plus a small surprise chance (fusion games), a lead parent with catalyst items (Monster Rancher), a hatch moment and a gallery of children (Spore). (R2·Job B) **[open]**
- Disk and heat: each parent and child is a full model copy, and a merge is sustained processor load, so stay at 0.5B–1.5B parents. (R2·Job B) **[open]**

## Garage build: modular kit, build mode, lighting and performance, open world

- Professional kit rules (from a Skyrim level-design talk): every piece fits a grid box, box sizes are multiples of each other, the pivot (the point a piece is placed and turned by) sits at floor-centre, one door size everywhere, and floors have fixed thickness so stacked faces never flicker (called z-fighting). Stairs are not covered by the sources. (R3·Job B) **[open]**
- Make each kit piece its own small Godot scene instead of using GridMap (Godot's built-in grid tool), because GridMap only accepts plain meshes and ignores doors, lights and markers. (R3·Job B) **[open]**
- The researcher's proposed numbers, unsourced: 1 unit = 1 m, 2 m cell, 4×4 m bay, 3 m storey, 0.2 m floors and walls, stair bay takes one footprint and one storey, basements as negative floors. (R3·Job B) **[open]**
- Save the garage as a recipe of whole numbers only (grid cell, floor, number of quarter-turns, a permanent piece ID). Whole numbers cannot drift, so "rebuild exactly" is guaranteed, and a load-save-compare test proves it. (R3·Job B) **[decided]** (recipe-based scene kit; the whole-number detail is new)
- Build mode from built-ins: a camera ray (an invisible line from the mouse) finds the spot, it rounds to the grid, a see-through ghost shows green or red, and Godot's UndoRedo gives Ctrl+Z. Free add-ons only work in the editor; the one in-game plugin costs US$40+ (more than C$40) and keeps data in GridMap. (R3·Job B) **[decided]** (move-and-place mode; making it ourselves is the C$0 route)
- Build-and-tinker inspirations: a ghost outline plus parts-from-junk (Fallout 4 workshop), jams visible on a belt without a number (Satisfactory), drop a found object in a slot and the lab slowly studies it (Astroneer), skill corners with hand-written signs (a hackerspace), and how little space a start needs (a one-car garage). (R2·Job A) **[open]**
- Lighting: baked lightmaps (light worked out ahead of time) cannot change while playing, so they are "not viable" for a garage that is edited. Godot's advice is SDFGI (automatic live bounce lighting), which needs the Forward+ desktop renderer. Its real cost on the RTX 4060 is untested. This reverses round 1's plan of two baked moods and changes the earlier test corner. (R3·Job B, replaces R1·Lane 9) **[open]**
- Indoor lighting recipe: turn "Read Sky Light" off, add real lamps per fixture, one interior reflection probe per room set, and VoxelGI can be re-baked in a few seconds after leaving build mode. Lightmaps stay an option only for a frozen, finished version. (R3·Job B) **[open]**
- Godot has no built-in world streaming (loading chunks as you move); its own team called it "the most important missing feature". Useful pieces exist: automatic LOD (simpler copies of distant objects), visibility ranges, occlusion culling, MultiMesh (draws millions of identical plants) and the free MIT-licensed Terrain3D. A free chunk-loading add-on warns it may delete nodes. (R3·Job B) **[open]**
- Solo and small-team open worlds took years and grew outward from one small core: Kenshi about 12 years, Outer Wilds about 6.5, Tunic about 7, Valheim 2017 to its 2021 early access. Danger signs are realistic art, building every tool from scratch, and endless redesign. (R3·Job B) **[decided]** (garage first, world grows outward)
- First five build steps, easiest first: lock the kit numbers, one room from a hand-written recipe, a save round-trip test, ghost placement, then grow (side bay, floors, stair bay, door sockets last). They wait behind the file merge and the full interior mockup. (R3·Job B) **[decided]**
- No measured numbers exist yet for what fits in 8 GB on a 4060; that needs a frame-time test on Tyler's laptop. (R3·Job B) **[open]**

## The look: references, seed looks, mood braid, panels

- The reference sheet holds 63 titles (52 new plus 11 known) in six strands: grimy genius-lab, light calm futuristic, both-intertwined, System panels, companion creature, build-and-tinker. Anime is lighter than asked (8 rows). (R2·Job A) **[open]**
- The strongest "both moods in one space" models were a polished front over a raw service layer, with one door flipping the mood. This goes against the braid: (R2·Job A) **[conflicts]** (mood is a continuous braid, never a split or separate rooms).
- Other both-moods ideas that fit a braid: calm countryside with huge broken machines sitting in it, a garage cluttered on purpose that is tidy in one time and wrecked in another, a sunny garden over a sealed powerful core, old cold tech with green life growing through, and a lab stacked by kind of work floor by floor. (R2·Job A) **[open]**
- Grime reads best as human clutter and materials, not glow: switchable dirt layers, grate shadows, posters and stickers, rusty machines against bright skies so grime reads charming. (R1·Lane 9, R2·Job A) **[decided]** (glow only on things that truly give off light)
- Grime works best as one spreading signature substance set against a healthy state you can still recognise, with light as a healed patch inside the rot rather than a wall. Light does not need glow: white stone, polished metal and clean water carry it. (R3·Job A) **[decided]** (glow rule)
- Blended zones work best when the grime is useful, which suits an evil-genius lab. Two references make the grime itself helpful: a toxic fungal forest that quietly cleans poisoned land, and "rot" shown as lovable helper creatures. (R3·Job A) **[decided]** (blended zones, never a muddy middle)
- "Same bones, two skins": day and night share one layout; only light, palette, a switchable grime layer and a few night-only props change. (R1·Lane 9) **[decided]** (day and night as a mood dial)
- Proposed day: sun about 5500K (noon-sun colour) through the glass roof, matte off-white panels, one accent colour, dust in sunbeams. Proposed night: warm work lamps at 2700–3200K, orange sodium light over the forge, the hologram pit as the only cool light, a wet floor, steam. Evidence is weak; the kelvin values are general knowledge. (R1·Lane 9) **[open]**
- Light-side ideas: nearly all white with one bold accent colour marking useful things, rounded glass and sky colours, tech hidden behind warm touchable materials, solarpunk plants climbing walls, clear no-column domes. Which day accent colour (teal, sunflower yellow, other) is open. (R2·Job A, R1·Lane 9) **[open]**
- Four seed directions, all on the decided turntable with a banner spinning the opposite way: A "Orrery" (precise instrument, tarnish creeping into engraved grooves), B "Rot-Bloom Pod" (bark and iron patches, cleans branch by branch, most work), C "Braided Seed" (porcelain and bark strands twisting, a two-trunk tree), D "Lantern Seed" (real lamp inside a cracked shell). (R3·Job A) **[open]**
- Suggested split: skill seed = A in a modern finish, quest seed = B, progress seed = C or D. D shows progress best at a glance; C is the most on-theme. (R3·Job A) **[open]**
- The brass version of the Orrery would feel retro; titanium or ceramic fits "never retro". (R3·Job A) **[open]**
- To keep three different looks from reading as random, share the same turntable base, banner lettering and lamp light, and reuse the "lamps only where earned" signal across all three trees. (R3·Job A) **[decided]** (turntable and opposite-spinning banner)
- Pick one signature grime colour or substance for everywhere (moss-green ooze, rust-amber, other). (R3·Job A) **[open]**
- Skills as small objects you slot in and pick from a ring, not lines on a chart. (R3·Job A) **[open]**
- System panels: light 3D panels that sit in the room's light instead of flat on the screen, projected by something in the world, one graphic language across every device. (R2·Job A) **[decided]** (see-through floating panels)
- More panel ideas: the panel's own look changes at big turning points, move panels with your hands, a scan lays labels on the world and the marks stay, a guide line on the floor beat a floating 3D map. (R2·Job A) **[open]**
- Evidence caveat: no images were viewed in round 3; every visual claim comes from page text, so it is moderate at best and weak where marked "not confirmed". (R3·Job A) **[open]**

## The System mechanics: skills, XP math, quests, pacing, creative skill tracks

**Skills and XP**
- One XP bar per real skill plus a total level, with the formula published so Tyler can predict "how far to go". (R1·Lane 1) **[decided]** (skill board, main level; the numbers stay open)
- A shared curve: level L costs 50 × 1.08^(L−1) XP, so about 8% more per level. Totals: L5 225, L10 624, L20 2,072, L30 5,198, L40 11,947, L50 about 26,500. One curve for every skill, with per-skill speed set by how much XP each quest pays. (R2·Job C3) **[open]**
- A level cap of about 50, and a "soft-cap" main level where levels past 25 count 40%, so one runaway skill cannot inflate it. Round 1 sketched a similar cap near 50. (R1·Lane 1, R2·Job C3) **[conflicts]** (no level cap, ever; main level is a plain uncapped sum)
- Geometric mean as a main level breaks if any skill is 0, so it fits poorly. (R2·Job C3) **[open]**
- Checked milestones (a test passed, a thing shipped) should pay more than time spent; repeats of the same quest type in a day should pay less so no bar is farmed. Hours logged are a weak stand-in for skill. (R2·Job C3) **[decided]** (XP only for checked work; farming limits are new)
- Never take levels or XP away. (R1·Lane 1, R2·Job C3) **[decided]**
- Always show the true XP number; one big game hid a slowdown while the screen still showed full gains. (R1·Lane 1) **[open]**
- A "fresh mind" bonus on return, never a penalty. (R1·Lane 1) **[open]**
- Hard tasks pay about 2× easy ones, and tasks you keep avoiding pay more. (R1·Lane 1) **[open]**
- Rank gates what you can take, not your stats ("prove it" gates). (R1·Lane 1) **[open]**
- Re-tune pacing every few months from Tyler's own logged data. (R2·Job C3) **[decided]** (tuned live as he plays)

**Quests**
- A batch of 4 matches two big games, but no developer says why 4. The "simple" quests should be self-testing (rebuild from memory), not re-reading. (R1·Lane 2) **[open]** (the foundation prefers a big active set, batch size open)
- Batches could last about 3 days instead of 1, and an optional pick-one slot could sit in each batch. (R1·Lane 2) **[open]**
- A stretch quest that is optional, opens after the easy ones, pays clearly more, and costs nothing to fail. (R1·Lane 2) **[open]**
- Difficulty follows his recent results (aim near 85% success over a week), visibly and with a stated reason. The thresholds are guesses and the 85% finding comes from simple lab tasks. (R1·Lane 2) **[open]**
- A "stuck" button splits a quest into a smaller first step with a worked example instead of failing it. (R1·Lane 2) **[decided]** (on a real wall, offer a hint or easier step)
- Three-step help ladder with earn-back: a walkthrough pays less now, a solo redo later pays the missing XP. Clicking straight through hints leads to learning less. The 100/60/30 split is a guess. (R1·Lane 1 and 10) **[decided]**
- A hand-made backbone (areas × tiers, free order inside a tier) plus adaptive picks, copied at a much smaller size. (R1·Lane 2) **[decided]**
- Treat the starting profile as a first guess and let about 2 weeks of results override it. (R1·Foundation check) **[open]** (the foundation has Tyler and Claude talk disagreements out)
- Nothing ever expires; unfinished quests go back to a pool. At milestones, pick one of about three perks. (R1·Lane 3) **[decided]**
- Seasons themed by skill area, 30–50 tiers each, started when Tyler chooses, with the season track resetting. (R1·Lane 3) **[conflicts]** (progress track is a no-timer roadmap tied one to one to the main level)
- A graded task board from Easy to Master. (R1·Lane 3) **[open]**
- Treats: mostly project upgrades plus some unannounced surprises, not a fixed "level 20 = X" list. Announced "do X, get Y" rewards hurt motivation. Round 1 flagged that choosing treats in advance as goals conflicts with this. (R1·Lane 3 and 10) **[decided]** (surprise treats; hardware milestones on the track are the gentler case, watch it)
- No streaks (people do less after a broken streak shows) and no money payouts. (R1·Lane 10) **[decided]**
- Who checks a quest is the biggest risk, because quietly making quests easier is the likely failure. (R1·Bottom line) **[decided]** (tests where testable, otherwise the companion)

**Creative skill tracks** (six rungs each; every rung ends in a done-test that leaves proof; all tools free)
- Four tracks: Godot game-building, video (Kdenlive and free DaVinci Resolve), local AI images (ComfyUI), and hand-made art (Drawabox, Proko, Krita). (R2·Job C2) **[open]**
- XP only on proof: a file, link, recording or critique, and a check unlocks it. (R2·Job C2) **[decided]**
- Rung 6 judged by outside people, plus rungs that need a public release, a game jam rating, three outside players finishing it, a Blackmagic exam or a blind reviewer. (R2·Job C2) **[conflicts]** (no outside judges, ever, on any track)
- A combo bonus for one piece across tracks, and a "half-play" rule where each rung also asks for one free-choice piece so drills never kill the fun. (R2·Job C2) **[open]**
- A 5-minute hardware test before the AI-image rungs that need more memory. On 8 GB (one blog, untested): the SDXL image model works one at a time, the Flux image model only in shrunk form, SDXL add-on training is borderline, Flux add-on training needs 16 GB+. (R2·Job C2) **[open]**

## Knowing Tyler: mood reading, check-ins, energy, boredom

- Boredom is the state to watch: focus took about 60% of time and confusion about 13%, while boredom was very persistent and linked to clicking through without trying. Frustration was shorter-lived. A later study found boredom and frustration similarly bad, with focus sliding into frustration the worst pattern, though its detectors were weak. (R2·Job C1) **[open]**
- Confusion helps when it is about the content, help is available and errors are corrected before the session ends. This matches the foggy start. (R2·Job C1) **[decided]** (foggy start, then it clicks)
- Mood from activity logs alone (no camera): confusion = a long pause after two wrong answers, frustration = a run of recent failures, boredom = slow responses, focus = fast, low-error, few help requests. Agreement with human observers was only moderate (kappa 0.30, where 0 is chance), so show guesses as guesses. (R2·Job C1) **[decided]** (mood guesses recorded as Echo's training data)
- Flow swings moment to moment (about 37% of its variation is between moments), so quick in-the-moment check-ins measure it best. (R2·Job C1) **[decided]** (twice-daily check-ins, never mid-task)
- Energy rises when acting by your own choice and drains under pressure, so pushing hard can backfire. (R2·Job C1) **[decided]** (micro-learn, never micromanage)
- Energizing vs draining: a one-week "loved it / loathed it" log, then test strengths by four signs (feel effective, look forward to it, curious, fulfilled afterwards). Secondary source. (R2·Job C1) **[open]**
- Check-ins: the proposed one-tap, 1–2 a day, was replaced by about two short natural questions a day about what he actually did, timed to when he is around. (R2·Job C1) **[decided]**
- Push hardest where work is both energizing and successful. (R2·Job C1) **[decided]**
- Step in on a boredom or frustration run with one hint, not a rescue. Confusion in the foggy start is left alone. (R2·Job C1) **[open]**
- A "What The System thinks of me" page: every belief shows its evidence with Agree / Disagree / Not sure. Edits without evidence inflate self-ratings. (R2·Job C1) **[open]**
- Suggestions feel like spying when they fit well but can't be explained. Give a one-line reason and a free "not now"; back off if declines rise. A nudge must be easy and cheap to avoid. (R2·Job C1) **[decided]** (honest nudges only, no guilt)
- A privacy panel with behaviour, words and mood guesses each switchable. (R2·Job C1) **[open]**
- Raw emotional notes expire by default. (R2·Job C1) **[conflicts]** (raw mood notes follow memory compaction, no separate expiry)
- Calibration: "80% sure" should be right about 8 times in 10. Neural networks are often over-confident, and one adjustment dial (temperature scaling) fixes much of it. (R3·Job D addendum) **[open]**
- A real example, EmoKey (2019), guessed mood from keystrokes with one model per person and pop-up self-reports as labels: about 75% accuracy, at least 40 labels per person, lopsided labels (52% "relaxed", 9% "sad"). (R3·Job D addendum) **[open]**

## Echo (companion): memory, mood data compaction, personality, guardrails

**Memory**
- Keep the full raw record and put summaries and facts on top as extra indexes. Facts-only lowered accuracy; tagging each raw exchange with fact keys raised recall by 9.4%. (R3·Job D; R2·Job C4 on memory streams) **[decided]** (remembers everything; memory is real history)
- Scored memory with reflection: each memory scored on recency, importance (1–10) and relevance; when recent importance passes a threshold the agent writes reflections, about 2–3 a day. Also a small always-present core block, fact merging that updates old facts, and linked index cards. (R2·Job C4) **[decided]** (scoring and reflection approach chosen)
- When a fact changes, mark the old fact "no longer true" instead of deleting it. (R3·Job D) **[open]**
- Repeated summarising can bend meaning slowly ("semantic drift"), so rebuild summaries from raw events, never from older summaries. (R3·Job D) **[open]**
- Forgetting-curve systems should only demote things in search, never erase them. (R3·Job D) **[decided]** (remembers everything)
- Tight retrieval beats a huge context, especially for small local models: GPT-4o fell from 0.870 to 0.606 and two small models lost 36% and 48% when given the whole history. A vendor reports 1.6k tokens and about 3 s versus 115k tokens and about 30 s; vendor rankings contradict each other and are not trusted. (R3·Job D) **[open]**
- Made-up memories happen even when the right memory is in front of the model, so better search alone will not fix them. Wrong answers come in four kinds: missing, wrong, distorted, made-up. (R3·Job D) **[open]**
- Storage is small: sqlite-vec (free, pre-1.0) searched 100k items in under 75 ms on the author's test, and 1M items in about 124 ms with shrunk embeddings. Our rough calculation: 100 events a day for 10 years is about 0.7 GB (0.6 GB of embeddings plus 0.1 GB of text). The AI calls are the real cost. (R3·Job D) **[open]**
- Proposed layout: one SQLite file (a single-file database) with a never-edited raw event table, keyword search, small embeddings, a facts table (true from / true until / source events) and a reflections table that points back to its evidence. The only real delete is a "forget this" request. Cheapest proof: load 100k fake events and time the searches. (R3·Job D) **[open]**
- A nightly job does all the heavy AI work on the local GPU, so daytime chat only logs and retrieves; low-value old events move to cold storage that stays reachable by date. A paid fallback would be flagged first. (R3·Job D; R2·Job C4 had a cheap-model reflection) **[decided]** (reflection approach; the local-GPU job is the how)
- A monthly memory exam with fixed questions about real history, including ones where the right answer is "I don't remember", tracking the four error types. A drop blocks changes to the summariser. (R3·Job D) **[open]**
- Tyler can see, edit and delete any memory on a "What I remember" page. (R1·Lane 7, R2·Job C4) **[open]**

**Mood data compaction** (what happens to Echo's mood guesses once Tyler confirms or corrects them)
- Do not keep only the mistakes: typical, varied examples worked best for small replay piles, and re-studying important ones more often helped. (R3·Job D addendum) **[open]**
- A correction can itself be wrong: wrong labels get memorised, and hard-but-correct examples look like wrong labels. Flag a correction that conflicts with many confirmed ones and re-check it later. (R3·Job D addendum) **[open]**
- Proposed flow: confirmed guesses leave the search index (about one typical example per mood per week stays), corrected ones stay with extra weight, a repeated correction in the same situation becomes a lesson pointing back to raw events, and the raw log is never edited. "Fading" means moving to cold archive. (R3·Job D addendum) **[decided]** (lesson folded into Echo, then the raw note fades; the mechanics are new)
- An "honesty table" of running counts by mood, confidence and situation lets confirmed guesses fade without losing what they taught, tones down over-confident guesses, and adds a mood section to the monthly exam. (R3·Job D addendum) **[open]**
- Privacy: the EU AI Act bans emotion inference from biometric data at work and school and treats it as high-risk elsewhere; inference from written text is outside that ban. No retention period was found, only purpose limitation. Canadian and Saskatchewan rules are not confirmed. Mood data stays local. (R3·Job D addendum) **[open]**

**Personality and speaking**
- A small fixed core (warm, honest, on his side) that only Tyler edits and that is re-inserted every turn, because models started drifting from their instructions within about 8 rounds. Growth lives in a separate versioned experience file that can roll back, with a monthly drift test. (R2·Job C4) **[decided]** (small fixed core; versioning and drift test are new)
- Every personality or model change comes with a changelog and the old version kept available. Players grieved when an update changed a companion's personality. (R2·Job C4) **[open]**
- A "speak or stay quiet" gate: a cheap rules layer decides when Echo talks (priority, cooldown, focus mode) and the AI only words the line, which also saves cost. Line pools with play-once and conditions, and parking a story during focus then resuming it with a recap. (R1·Lane 7) **[open]**
- Teasing on a dial Tyler sets (off / light / spicy). (R1·Lane 7) **[decided]** (tuned live in both directions)
- Trash talk should aim at situations or at the companion itself, since constant cruelty was softened in one game. (R1·Lane 7) **[conflicts]** (affectionate ribbing that challenges his pride is welcome; soft conflict, Tyler already chose this)
- Familiarity grows with shared history, so Echo should not start abrasive. What happens out in the world changes what it says back home. (R1·Lane 7, R2·Job A) **[decided]** (raised from a baby)
- No timed "come back" pings and no guilt at goodbye; companion apps that guilt-trip raise engagement but leave users angry. (R1·Lane 7 and 10) **[decided]** (honest nudges, no guilt)
- Guardrails: never claims to suffer, never guilts about leaving, points toward real people and activities, sends a crisis to human help, never presented as therapy. Heavy daily use was linked (not proven) to loneliness, and harm showed up when a bot claimed its own needs. (R2·Job C4, R1·Lane 7) **[decided]** (never claims to suffer, never guilts, a partner beside real friendships; the crisis and not-therapy lines are new)
- Flag heavy daily use. (R2·Job C4, R2 question 10) **[conflicts]** (no usage flagging, ever)
- Creature-companion inspirations: fixed life stages (Tamagotchi), a hidden care score steering growth, loyalty from how it was raised, learning from praise and scolding, a real learning brain inside the pet, identical starts that grow different personalities, one purpose giving a gentle personality, raised creatures taking jobs on their own. (R2·Job A) **[open]**

## Gear, character card, interface and level-up moments

- The garage gains visible tools and stations as he levels, like a workbench that levels with each extension. (R1·Lane 4) **[decided]** (the hub grows with him)
- The "sealed rack": a piece he builds sits on display, sealed, until he reaches its level, then unveils. No game found does exactly this. (R1·Lane 4) **[decided]** (gear he builds, then earns the level to wear)
- Crafting itself earns skill XP ("making things is the training"). (R1·Lane 4) **[decided]**
- A visible upgrade tree with hidden "???" branches, refunds on downgrades so experimenting is safe, craft tiers set by technique, and "first attempt" versions kept beside improved ones. (R1·Lane 4) **[open]**
- Zero randomness in gear, since random top gear breaks "earned by skill", and every look collected stays forever. (R1·Lane 4) **[open]**
- Character card: avatar and companion at the centre, slots filled only with gear he built (empty ones show what unlocks them), 4–6 headline numbers, skill level from logged work, a read-only "record book" page, and a help-ladder trend line per skill. The streak stat is dropped. (R1·Lane 5) **[open]**
- "The room holds the state, the card holds the moment": quest board, gear wall and terminal are objects in the garage, and pop-up cards only announce changes. (R1·Lane 6) **[open]**
- Hold small cards until a natural pause, keep them up at least 6 seconds, never make them the only home of important info, and roll several into one summary card. Use one card system. (R1·Lane 6) **[open]**
- The System can speak in overlay cards because the fiction frames it as a presence only Tyler perceives. (R1·Lane 6) **[decided]** (see-through floating panels)
- A ladder of celebration sizes (small / unlock / tier / mastery) with a lasting trophy at mastery. Medium juice beat extreme juice, so small levels stay small (1–2 seconds, a soft tone). With no level cap, "mastery" needs a different trigger. (R1·Lane 8) **[open]**
- Big milestones wait for a natural pause and can be skipped; one signature sound of Anima's own. (R1·Lane 8) **[open]**

## The philosopher lane

Sources here are mostly secondary (reviews, quote collections), so treat these as solid ideas, not checked quotations.

- **Respected "Stuck" state (Pirsig).** The seed goes quiet like winter ground, the companion logs what he tried, and the breakthrough earns a bigger sprout. It helps tell a real wall from a frustration drop. (R3·Job C) **[open]**
- **"Proof on the bench" (Crawford, Sennett).** A level-up needs a real artifact in the garage, and hands-on craft skills count the same as code. (R3·Job C) **[open]** (extends XP only for checked work)
- **Love the plateau (Leonard).** Draw the progress track as a trail where flat stretches are good places to be. The proposal also has Echo notice grinding and suggest a new angle, plus a "days practiced" tally. (R3·Job C) **[conflicts]** (no usage flagging, ever; no streaks). The trail drawing alone is safe.
- **Self-chosen house rules (Suits, Nguyen)**, like "no tutorial" or "only parts already in the garage". They belong on quests, not seeds, and would need to be an optional modifier The System offers. (R3·Job C) **[open]**
- **Mastered branches "harden" into structure in the garage (Koster).** Soft tension with "no level cap": safe only if the skill keeps climbing through new branches. (R3·Job C) **[open]**
- **Kintsugi (mending with gold).** Fixed failures leave visible seams, and places brighten only through repairs. Make seams gold metal that catches lamp light, not glowing lines. It clashes with the Rot-Bloom seed's branches that "clean up" into pale wood. (R3·Job C) **[open]**
- **"Teach the companion" quests (Sennett's apprentice idea)** where his explanation grows a lit pathway in Echo and it can quote him back months later. The proposal also has Echo comment if a garage ritual is skipped. (R3·Job C) **[conflicts]** (never flags usage, never guilts). Safe version: say nothing when a ritual is skipped.
- **Value capture warning (Nguyen).** A thin score can slowly replace the richer thing you cared about; likely failures are farming easy quests, levelling a skill just to fill its bar, and Echo's approval becoming a score to please. This is reasoned risk, not measured. (R3·Job C) **[decided]** (support for the existing no-streaks, no-decay rules)
- **Guard 1: a monthly "is this still the game you want to be playing?"** with an offer to retire or rewrite any quest line. (R3·Job C) **[conflicts]** (a frustration drop takes gear until a redemption quest; a monthly retirement would need to be cost-free)
- **Guard 3: a "points off" mode** that hides XP and levels. (R3·Job C) **[conflicts]** (skill board shows his whole self at a glance; progress track tied to the main level; The System grades every quest). Survives only as a look-only toggle.

## Healthy hooks and motivation

- Informing praise raised motivation (+0.33); a pressuring tone lowered it (−0.44). So every XP award gets a "why it counted" line naming the skill shown. (R1·Lane 10) **[open]**
- Expected "do X, get Y" rewards lowered motivation (−0.36); surprise rewards showed no harm (0.01). (R1·Lane 10) **[decided]** (treats come as surprises)
- Competence and autonomy each predicted enjoyment and wanting to play again: say what skill improved and give real choice. (R1·Lane 10) **[open]**
- Self-testing and spaced practice are rated high utility, re-reading low. So "echo quests" come back around 3 days, 2 weeks and 2 months later and ask him to rebuild something from memory. (R1·Lane 2 and 10) **[open]**
- Named game dark patterns to avoid: playing by appointment, grinding, pay-to-skip, and timed "come back" pings. (R1·Lane 10) **[decided]** (no streaks, no guilt, honest nudges)
- Any random pull-to-win reward is out; loot boxes showed a steady link with problem gambling. (R1·Lane 10) **[open]**
- A leaderboard plus badges lowered motivation and exam scores in one classroom study, so no bolted-on badges or comparison. (R1·Lane 10) **[open]**
- Game layers help learning a bit (knowledge effect g = 0.49, held up in the stronger studies); the motivation effect (g = 0.36) was less stable. So "almost addicting" is the shakier promise. (R1·Lane 10) **[open]**
- Gaming the system (clicking through to the answer) predicts less learning, which is why XP is tied to proof. (R1·Lane 10) **[decided]**
- Solo-user guards against quietly easing quests: Tyler writes a quest's done-condition before starting and it locks (a "grade-lock"); a second checker confirms; a "drift alarm" flags when stretch quests have become easy; a monthly "would I do this without XP?" check. (R1·Lane 10) **[conflicts]** for the grade-lock (The System sets and grades quests; Tyler does not write his own). The other three are **[open]**.

---

## Still open after three rounds

- Seeds: progress seed Braided or Lantern; modern finish on the Orrery; the one grime signature colour; the kintsugi rule; shared base, banner and lamp light.
- Lighting: drop baked lightmaps for SDFGI in the garage, and whether the real cost on the 4060 is acceptable.
- Kit numbers: keep the researcher's 2 m cell, 4×4 m bay, 3 m storey and 0.2 m floors, or tune them in the interior mockup first.
- XP curve numbers: cost per level, one curve or several, how long the first big milestone takes. The soft-cap main level and level cap 50 conflict with decided rules, so the plain-sum shape stands unless Tyler changes it.
- Quest shape: batch size and length (1 day or about 3), a pick-one slot, whether difficulty changes tell him or ask first, a visible success target, and the optional stretch quest.
- Mastery with no level cap: what the lasting trophy marks and what form it takes (plaque, skill object, hologram that turns solid).
- Breeding tank: which experiment first, the OK to download the two small models, and Tyler's real graphics card and memory (the 4060 with 8 GB is assumed in round 3).
- Echo: which questions go to Echo and which to the main brain, whether Echo ever starts a conversation, voice or text, the translucent skin's look, and whether it remembers everything or only what he marks.
- Memory and mood data: approve the 100k-event laptop speed test, the monthly memory exam, the "What I remember" page, and a changelog for personality changes.
- Philosopher ideas: the Stuck state, monthly "is this still the game?" with a cost-free retirement, a look-only "points off" view, "teach the companion" quests, and house rules as optional modifiers.
- Check-ins and privacy: the privacy panel's switches, the "What The System thinks of me" page, and Canadian rules for mood data.
- Gear and card: whether gear only shows skill or also does something, previewing a sealed piece, a flat character card or a garage spot, private or shareable, the day accent colour, and instant switch versus slow dusk.
- Unverified in the reports: Godot bake swap while running, per-device performance, several art references, the philosopher quotes (secondary sources), and storage and event-rate figures (our own estimates).

---

## Sources

All pages are as listed in the three reports. Pages repeated across reports appear once.


### Round 1

**XP, quests and seasons**

- https://oldschool.runescape.wiki/w/Experience
- https://oldschool.runescape.wiki/w/Cape_of_Accomplishment
- https://oldschool.runescape.wiki/w/Achievement_Diary
- https://oldschool.runescape.wiki/w/Quest_point_cape
- https://oldschool.runescape.wiki/w/League
- https://oldschool.runescape.wiki/w/Skill_mastery
- https://oldschool.runescape.wiki/w/Jingles
- https://runescape.wiki/w/Experience
- https://runescape.wiki/w/Level_99
- https://secure.runescape.com/m=news/what-is-leagues
- https://warcraft.wiki.gg/wiki/Rest
- https://warcraft.wiki.gg/wiki/Level_squish
- https://warcraft.wiki.gg/wiki/Chromie_Time
- https://warcraft.wiki.gg/wiki/Transmogrification
- https://warcraft.wiki.gg/wiki/Armory_updates
- https://wowpedia.fandom.com/wiki/Character_info
- https://wowpedia.fandom.com/wiki/Ding
- https://rpgsite.net/feature/6697-monster-hunter-world-hunter-rank-guide-how-hunter-rank-works-and-what-it-means-to-you
- https://www.mmogah.com/news/poe/path-of-exile-will-dying-influence-your-losses-in-experience-points
- https://www.pathofexile.com/forum/view-thread/1217342
- https://www.gamerevolution.com/news/357717-destiny-2-xp-throttled-bungie-youd-buy-bright-engrams
- https://kotaku.com/destiny-2-final-shape-bounty-changes-1851470573
- https://www.sportskeeda.com/mmo/news-destiny-2-the-final-shape-replace-bounties-new-system-called-pathfinder
- https://gamingbolt.com/destiny-2-seasonal-challenges-replacing-weekly-bounties-in-season-13
- https://vip-develop.destructoid.com/?p=263720
- https://www.gfinityesports.com/article/destiny-2-drops-seasonal-paywalls-starting-with-the-edge-of-fate
- https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals/
- https://blog.duolingo.com/how-duolingo-streak-builds-habit
- https://habitica.fandom.com/wiki/Experience_Points
- https://habitica.fandom.com/wiki/Death_Mechanics
- https://habitica.fandom.com/wiki/Establishing_Your_Goals
- https://deeprockgalactic.wiki.gg/wiki/Deep_Dive
- https://www.ludo.guide/guide/deep-rock-galactic/getting-started/hazard-levels-difficulty-scaling
- https://www.deeprockgalactic.com/season01-faq
- https://www.gamingonlinux.com/2024/06/deep-rock-galactic-has-a-huge-new-season-coming-and-you-can-replay-old-seasons/page=1/
- https://blizzardwatch.com/2016/04/13/legion-world-quest-details/
- https://genshin-impact.fandom.com/wiki/Commissions
- https://news.codashop.com/sg/?p=15563
- https://egmnow.com/halo-infinites-multiplayer-battle-passes-never-expire-can-be-purchased-any-time/
- https://www.halowaypoint.com/news/battle-pass-operations-season-5
- https://esports.gg/guides/fortnite/how-fortnite-battle-pass-works/
- https://dotesports.com/general/guides/why-battle-passes-are-so-successful
- https://aisel.aisnet.org/wi2024/49

**Gear, character card, interface and level-up**

- https://www.rpgsite.net/feature/6641-monster-hunter-world-armor-guide-every-armor-set-armor-skills-list-forging-upgrading-and-more
- https://www.accelerated-ideas.com/news/monster-hunter-world-weapon-and-armour-upgrade-guide.aspx
- https://twinfinite.net/guides/monster-hunter-world-iceborne-how-to-forge-layered-armor/
- https://shacknews.com/article/123510/how-to-upgrade-the-workbench-valheim
- https://valheim.fandom.com/wiki/Crafting
- https://dragonwilds.runescape.wiki/w/Skills
- https://dragonwilds.runescape.wiki/w/Artisan
- https://dragonwilds.runescape.wiki/w/Artisan/Level_up_table
- https://gamever.io/knowledge-base/rune-or-dragon-the-two-gear-tiers-arriving-with-dragonwilds-10
- https://xgamingserver.com/blog/?p=23234
- https://esports.gg/guides/diablo-4/how-the-transmogrification-system-works-in-diablo-4
- https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained
- https://www.purediablo.com/diablo4/Inventory
- https://www.gamespot.com/articles/diablo-4-is-getting-a-new-endgame-progression-system-in-the-paragon-board/1100-6499141/
- https://Gamespot.Com/articles/diablo-4-paragon-board-glyphs-guide/1100-6514819/
- https://techraptor.net/gaming/news/first-diablo-4-quarterly-update-details-ui-changes-controller-support-and-more
- https://www.ofzenandcomputing.com/the-forge-roblox-weapons-guide
- https://en.uesp.net/wiki/Skyrim:Skills
- https://www.slashgear.com/blizzard-updates-wow-armory-2824548/
- https://dotesports.com/wow/news/best-sites-to-look-up-your-world-of-warcraft-character
- https://www.pcgamesn.com/destiny-2/guardian-ranks
- https://www.destinypedia.com/Triumph
- https://www.cyberpunk.net/en/news/48958/build-planner-craft-your-cyberpunk-2077-and-phantom-liberty-builds
- https://www.gamerguides.com/cyberpunk-2077/guide/introduction/guide-information/perk-changes-in-cyberpunk-2-0-how-perks-work-in-patch-2-0
- https://www.ludo.guide/guide/path-of-exile/characters-builds/the-passive-skill-tree
- https://bg3.wiki/wiki/Equipment
- https://www.gamedeveloper.com/design/what-to-steal-from-destiny-s-ui
- https://publications.lib.chalmers.se/records/fulltext/111921.pdf
- https://www.gamedeveloper.com/design/game-ui-discoveries-what-players-want
- https://gamedeveloper.com/design/video-designing-i-dead-space-i-s-immersive-user-interface
- https://www.hudsandguis.com/home/2012/08/22/dead-space-2-diegetic-interface-design
- https://www.hudsandguis.com/home/2013/07/24/watchdogs-hacking-ui
- https://www.hudsandguis.com/home/2019/cyberpunk-2077
- https://watchdogs.fandom.com/wiki/Smartphone
- https://www.pushsquare.com/news/2024/10/making-metaphor-refantazio-personas-immaculate-menus-is-really-annoying-says-director
- https://segabits.com/?p=54918
- https://www.shacknews.com/article/114845/how-to-use-the-odradek-in-death-stranding
- https://www.interruptions.net/literature/Iqbal-CHI08.pdf
- https://dialtone.dialpad.com/components/toast.html
- https://tvtropes.org/pmwiki/pmwiki.php/Main/LitRpg
- https://www.gameuidatabase.com/
- https://en.wikipedia.org/wiki/Peggle
- https://megamitensei.fandom.com/wiki/Confidant
- https://arxiv.org/pdf/2011.09201
- https://gamedeveloper.com/design/video-is-your-game-juicy-enough-
- https://gamedeveloper.com/design/juicy-a-useful-game-design-term-
- https://dkliao.itch.io/the-art-of-screenshake-recreation/devlog/451576/quick-breakdown-of-all-the-effects
- https://lizengland.com/blog/review-game-feel-by-steve-swink/
- https://www.wayline.io/learn/game-feel/1

**Companion, art direction and motivation research**

- https://gdcvault.com/play/1026975/Breathing-Life-into-Greek-Myth
- https://gamedeveloper.com/audio/dive-into-the-dialogue-of-i-hades-i-at-gdc-2021
- https://dtf.ru/gamedev/280662
- https://gamespot.com/articles/hades-writer-explains-script-philosophy-after-player-discovers-incredible-detail/1100-6482650/
- https://www.screenhub.com.au/news-article/features/digital/jini-maxwell/hades-greg-kasavin-breaks-down-supergiants-unique-approach-to-narrative-262459
- https://vice.com/en/article/god-of-war-smartly-fixes-the-very-bad-way-most-games-handle-dialogue
- https://www.dualshockers.com/god-of-war-boat-750-lines-dialogue/
- https://primagames.com/news/portal-2-lets-make-caddyshack-1352805
- https://80.lv/articles/cdpr-deliberately-made-johnny-silverhand-horrible-to-prevent-player-bias/
- https://waypoint.vice.com/en/article/qvvqkb/actually-peter-dinklage-was-good-in-destiny
- https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/
- https://gdcvault.com/play/1015317/AI-driven-Dynamic-Dialog-through
- https://nerdbot.com/2026/09/25/a-good-game-hint-knows-when-to-stop-talking/
- https://arxiv.org/pdf/2304.03442
- https://preview.aclanthology.org/naacl24-info/2023.inlg-main.17
- https://news.harvard.edu/gazette/story/2025/09/i-exist-solely-for-you-remember/
- https://arxiv.org/pdf/2508.19258
- https://engadget.com/ai/joint-studies-from-openai-and-mit-found-links-between-loneliness-and-chatgpt-use-193537421.html
- https://theasc.com/articles/deakins-blade-runner-2049
- https://theasc.com/article/roger-deakins-asc-bsc-blade-runner-2049-discussion/
- https://80.lv/articles/deus-ex-mankind-divided-building-prague-city-hub/
- https://80.lv/articles/creating-lighting-and-environments-for-cyberpunk-2077/
- https://www.dandad.org/work/annual-2021/behind-the-work/inside-the-visual-effects-that-created-a-dystopian-near-future-london
- https://room8group.com/cases/runescape-dragonwilds-bringing-ashenfall-to-life/
- https://www.jagex.com/news/jagex-announces-new-open-world-survival-game-runescape-dragonwilds
- https://www.cookandbecker.com/en/artwork/313/normandy-mass-effect-bioware.html
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/volumetric_fog.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/using_lightmap_gi.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/environment_and_post_processing.rst
- https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf
- https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf
- https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056
- https://gamification-research.org/2019/08/does-gamification-of-learning-work/
- https://scholars.duke.edu/publication/954654
- https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf
- https://structural-learning.com/post/desirable-difficulties
- https://gup.ub.gu.se/file/101018
- https://www.deceptive.design/articles/dark-patterns-in-the-design-of-games
- https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb/full
- https://www.gov.uk/government/calls-for-evidence/loot-boxes-in-video-games-call-for-evidence/outcome/government-response-to-the-call-for-evidence-on-loot-boxes-in-video-games
- https://committees.parliament.uk/writtenevidence/98535/html/
- https://osu.academia.edu/MichaelHanus
- https://www.cs.cmu.edu/~rsbaker/gaming.html
- https://users.cs.northwestern.edu/~hunicke/pubs/Hamlet.pdf
- https://news.arizona.edu/news/learning-optimized-when-we-fail-15-time
- https://ideas.repec.org/a/nat/natcom/v10y2019i1d10.1038_s41467-019-12552-4.html
- https://blog.linkingyourthinking.com/notes/conditions-of-flow

**Other pages listed in the round 1 text (catalogue pointers and citations)**

- https://oldschool.runescape.wiki/w/Skills
- https://www.halopedia.org/Operation_(Halo_Infinite)
- https://takeoffstudios.com/portfolio/watch-dogs-legion-key-art-and-packaging/
- https://www.pushsquare.com/news/2016/07/these_alternate_no_mans_sky_ps4_covers_look_just_like_classic_sci-fi_books
- https://unknownworlds.com/subnautica/?p=106
- https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html
- https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html


**Round 1, other cited pages (kept for the record):**
- https://neonsect.com/path-of-exile/path-of-exile-league-challenges/
- https://www.ledgerealms.com/ (Ledger Realms, still waiting on Tyler's link)
- https://www.fxempire.com/crypto/ledger-realms/profile

### Round 2

**The look: reference sheet (Job A)**

- https://www.cookandbecker.com/en/article/122/the-neo-deco-future-of-prey.html
- https://developer.valvesoftware.com/wiki/Behind_the_Scenes_(Portal_2)
- https://backtothefuture.fandom.com/wiki/Doc%27s_garage
- https://en.wikipedia.org/wiki/Castle_in_the_Sky
- https://www.brightwalldarkroom.com/2020/10/15/nausicaa-of-the-valley-of-the-wind/
- https://gavinrothery.com/making-of-moon-blog/
- https://www.cookandbecker.com/en/artwork/2272/ruins-of-the-old-ones-horizon-zero-dawn-guerrilla.html
- https://subnautica.fandom.com/wiki/Seabases_(Subnautica)
- https://home.cern/science/computing/data-centre/
- https://njmonthly.com/articles/jersey-living/where-the-wizard-worked
- https://amp.cnn.com/cnn/style/article/simon-stalenhag-sci-fi-art
- https://combineoverwiki.net/wiki/Russell's_Lab
- https://combineoverwiki.net/wiki/Kleiner's_Lab
- https://scienceadventure.wiki.gg/wiki/Future_Gadget_Lab
- https://reactormag.com/cowboy-bebop-re-watch-toys-in-the-attic/
- https://www.collater.al/en/sketches-tokyo-akira-art/
- https://bioshock.fandom.com/wiki/BioShock_Infinite_Locations
- https://www.nps.gov/places/wardenclyffe-laboratory.htm
- https://reactormag.com/concept-artists-weatherbeaten-ships-ply-oceans-of-air/
- https://outerwilds.fandom.com/wiki/Museum
- https://sabukaru.online/articles/mirrors-edge-an-ecstasy-ride-on-rooftops
- https://www.houzz.in/magazine/glimpse-design-s-imagined-future-in-oblivion-stsetivw-vs~8394300
- https://www.motionpictures.org/2013/12/production-designer-k-k-barrett-on-creating-hers-beautiful-future/
- https://locusmag.com/2020/01/syd-mead-1933-2019
- https://mymodernmet.com/what-is-solarpunk/
- https://www.archiweb.cz/en/b/eden-project-the-biodomes
- https://gameinformer.com/preview/2019/09/14/how-private-rooms-work
- https://fallout.fandom.com/wiki/Workshop_(Fallout_4)
- https://satisfactory.wiki.gg/wiki/Conveyor_Belts
- https://astroneer.wiki.gg/wiki/Research_Chamber
- https://en.wikipedia.org/wiki/HP_Garage
- https://missionlocal.org/2023/04/noisebridge-the-last-free-space-in-san-francisco/
- https://en.wikipedia.org/wiki/Palworld
- https://www.gamepro.de/artikel/solo-leveling-veraendert-ui,3426403.html
- https://creativebloq.com/3d/cinema-4d-secrets-iron-mans-interface-61515419
- https://motionographer.com/2013/04/19/bradley-g-munkowitz-oblivion-screen-graphics
- https://gfxspeak.com/archives/a-brief-history-of-the-minority-report-user-interface/
- https://www.siliconera.com/what-makes-the-ui-and-menus-in-persona-games-so-good/
- https://twinfinite.net/guides/horizon-zero-dawn-focus-how-to-what-does/
- https://www.akqa.com/work/activision/destiny/ghost
- https://en.wikipedia.org/wiki/Hades_(video_game)
- https://en.wikipedia.org/wiki/Tamagotchi
- https://en.wikipedia.org/wiki/Digital_Monster
- https://en.wikipedia.org/wiki/Monster_Rancher
- https://en.wikipedia.org/wiki/Black_%26_White_(video_game)
- https://en.wikipedia.org/wiki/Creatures_(1996_video_game)
- https://en.wikipedia.org/wiki/Spore_(2008_video_game)
- https://en.wikipedia.org/wiki/Tachikoma
- https://en.wikipedia.org/wiki/Baymax

**Breeding tank (Job B)**

- https://palworld.wiki.gg/wiki/Breeding
- https://bulbapedia.bulbagarden.net/wiki/Pok%C3%A9mon_breeding
- https://megamitensei.fandom.com/wiki/Fusion
- https://legendcup.com/faqmr2combining.php
- https://github.com/arcee-ai/mergekit
- https://sakana.ai/evolutionary-model-merge/
- https://huggingface.co/blog/mlabonne/merge-models
- https://arxiv.org/abs/2212.04089
- https://arxiv.org/abs/2203.05482
- https://ollama.com/library/qwen2.5
- https://github.com/ggml-org/llama.cpp
- https://en.wikipedia.org/wiki/Neuroevolution_of_augmenting_topologies
- https://github.com/CodeReclaimers/neat-python
- https://neat-python.readthedocs.io/en/latest/neat_overview.html
- https://github.com/nnaisense/evotorch
- https://ar5iv.labs.arxiv.org/html/2406.14563

**Knowing Tyler (Job C1)**

- https://alls.ateneo.edu/wp-content/uploads/2011/07/pre-print-final.pdf
- https://learninganalytics.upenn.edu/ryanbaker/paper_196a.pdf
- https://learninganalytics.upenn.edu/ryanbaker/EDM%20Affect%20Detection%20V22%20final.pdf
- https://sciencedaily.com/releases/2012/06/120620103233.htm
- https://www.uni-trier.de/fileadmin/fb1/prof/PSY/PGA/unterlagen/EngeserBaumannd_2014_Fluctuation_of_Flow.pdf
- https://acuresearchbank.acu.edu.au/item/9094w/the-energy-behind-human-flourishing-theory-and-research-on-subjective-vitality
- https://hrzone.com/unleash-your-strengths-with-marcus-buckingham/
- https://edutechwiki.unige.ch/en/Open_learner_model
- https://positivepsychology.com/experience-sampling-method/
- https://nachrichten.idw-online.de/2019/08/19/creepy-recommendations-online-how-does-it-know
- https://misq.org/the-personalization-privacy-paradox-an-empirical-evaluation-of-information-transparency-and-the-willingness-to-be-profiled-online-for-personalization.html
- https://www.behavioraleconomics.com/?p=1674

**Creative skill tracks (Job C2)**

- https://docs.godotengine.org/en/stable/getting_started/first_2d_game/index.html
- https://itch.io
- https://itch.io/jam/gmtk-2027
- https://docs.kdenlive.org/en/getting_started/quickstart.html
- https://www.blackmagicdesign.com/products/davinciresolve/training
- https://docs.comfy.org/tutorials/basic/text-to-image
- https://eastondev.com/blog/en/posts/ai/20260721-comfyui-low-vram-acceleration/
- https://sanj.dev/post/lora-training-2025-ultimate-guide/
- https://drawabox.com
- https://www.drawabox.com/lesson/250cylinders
- https://proko.com/course-lesson/how-to-draw-gesture
- https://www.ctrlpaint.com/library
- https://docs.krita.org/en/user_manual/getting_started.html
- https://nofilmschool.com/level-up-your-editing-skills-with-blackmagics-beginners-guide-to-davinci-resolve-19
- https://www.cined.com/free-444-page-davinci-resolve-16-beginners-guide-certification-released/

**XP and pacing math (Job C3)**

- https://pt.uesp.net/wiki/Skyrim:Leveling
- https://classic.runescape.wiki/w/Experience
- https://bulbapedia.bulbagarden.net/wiki/Experience
- https://www.vhpg.com/poe-level-100/
- https://en.wikipedia.org/wiki/Power_law_of_practice
- https://en.wikipedia.org/wiki/K._Anders_Ericsson
- https://www.sciencedaily.com/releases/2014/07/140716123835.htm

**Companion memory and personality (Job C4)**

- https://ar5iv.org/html/2310.08560
- https://arxiv.org/abs/2504.19413
- https://arxiv.org/abs/2502.12110
- https://arxiv.org/abs/2402.10962v3
- https://openai.com/index/affective-use-study
- https://iacp.ie/files/UserFiles/Laestadius%20Too-human-and-not-human-enough-a-grounded-theory-analysis-of-mental-health-harms-from-emotional%20dependence%20Replika%20NMS%202022.pdf
- https://www.news-medical.net/news/20251113/APA-urges-safeguards-for-using-AI-in-mental-health.aspx


### Round 3

**Seed looks (Job A)**

- https://warcraft.wiki.gg/wiki/Felwood
- https://warcraft.wiki.gg/wiki/Corruption_(human)
- https://warcraft.wiki.gg/wiki/Stormwind_City
- https://en.wikipedia.org/wiki/Ori_and_the_Will_of_the_Wisps
- https://hollowknight.wiki/w/Infection
- https://en.wikipedia.org/wiki/Nausica%C3%A4_of_the_Valley_of_the_Wind_(manga)
- https://ghibli.fandom.com/wiki/Miasma
- https://horizonzerodawn.wiki.fextralife.com/Corruptor
- https://en.wikipedia.org/wiki/Kena:_Bridge_of_Spirits
- https://magazine.artstation.com/2024/06/bungie-destiny-2-the-final-shape/
- https://eldenring.wiki.fextralife.com/Minor+Erdtree+(Caelid)
- https://godofwar.fandom.com/wiki/Yggdrasil_Realm_Seeds
- https://www.pushsquare.com/guides/ghost-of-tsushima-all-techniques-and-best-techniques-to-learn
- https://www.poewiki.net/wiki/Passive_skill
- https://en.wikipedia.org/wiki/Unisphere

**Garage kit, build mode, lighting, open world (Job B)**

- https://gamedeveloper.com/design/skyrim-s-modular-approach-to-level-design
- https://www.slideshare.net/slideshow/gdc2013-kit-buildingfinal/17728576
- https://book.leveldesignbook.com/process/blockout/metrics/modular
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/using_gridmaps.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/io/runtime_file_loading_and_saving.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/io/saving_games.rst
- https://github.com/godotengine/godot/blob/master/doc/classes/JSON.xml
- https://github.com/godotengine/godot-docs/blob/master/tutorials/physics/ray-casting.rst
- https://github.com/godotengine/godot/blob/master/doc/classes/UndoRedo.xml
- https://godotengine.org/asset-library/asset/1357
- https://github.com/misoe92/AssetSnap-Godot
- https://forum.godotengine.org/t/how-to-move-and-snap-3d-objects-in-a-3d-scene/92244
- https://chris-tutorials.itch.io/grid-building-godot
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/introduction_to_global_illumination.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/using_sdfgi.rst
- https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/reflection_probes.rst
- https://godotengine.org/article/whats-missing-in-godot-for-aaa/
- https://forum.godotengine.org/t/handling-data-streaming-chunk-loading-for-large-3d-maps-in-godot/138774?page=2
- https://github.com/DigitallyTailored/Godot-Open-World-Database
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/mesh_lod.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/visibility_ranges.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/occlusion_culling.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/performance/using_multimesh.rst
- https://github.com/TokisanGames/Terrain3D
- https://github.com/TokisanGames/Terrain3D/releases
- https://80.lv/articles/terrain3d-1-0-released-with-full-support-for-godot-engine-4-4
- https://github.com/Zylann/godot_heightmap_plugin
- https://www.pcgamesn.com/road-to-vostok/demo-steam
- https://en.wikipedia.org/wiki/Kenshi_(video_game)
- https://en.wikipedia.org/wiki/Valheim
- https://automaton-media.com/en/interviews/valheim-developers-continue-to-work-with-only-8-team-members-we-ask-them-why-they-stick-to-small-scale-development-amid-growing-competition/
- https://unity.com/en/resources/shedworks-sable-modular-design-approach
- https://en.wikipedia.org/wiki/Outer_Wilds
- https://en.wikipedia.org/wiki/Tunic_(video_game)
- https://en.wikipedia.org/wiki/Eastward_(video_game)

**Philosopher lane (Job C)**

- https://www.antoinebuteau.com/lessons-from-robert-m-pirsig/
- https://thetech.com/2009/06/05/crawford-interview-v129-n27
- https://theamericanscholar.org/the-art-of-doing/
- https://sive.rs/book/Mastery
- https://en.wikipedia.org/wiki/Lusory_attitude
- https://newbooksnetwork.com/games-2
- https://www.raphkoster.com/wp-content/uploads/2026/07/Theory-of-Fun-10-Years-Later.pdf
- https://noma.org/kintsugi-reflects-beauty-in-flaws-strength-in-healing/
- https://tanner.utah.edu/news/thi-nguyen-the-score-value-capture/
- https://3quarksdaily.com/?p=295671

**Companion memory (Job D)**

- https://arxiv.org/abs/2304.03442
- https://arxiv.org/abs/2401.18059
- https://arxiv.org/html/2410.10813
- https://www.letta.com/blog/sleep-time-compute
- https://arxiv.org/abs/2305.10250
- https://arxiv.org/abs/2603.11768
- https://arxiv.org/html/2501.13956
- https://arxiv.org/html/2504.19413
- https://arxiv.org/abs/2310.08560
- https://alexgarcia.xyz/sqlite-vec/
- https://alexgarcia.xyz/blog/2024/sqlite-vec-stable-release/index.html
- https://docs.lancedb.com/indexing
- https://arxiv.org/abs/2402.17753
- https://icml.cc/virtual/2026/77881

Addendum papers named by arXiv number only (the report gave no URL): 2407.00673, 1511.05952, 2408.14284, 1706.04599. No links were added for them.
