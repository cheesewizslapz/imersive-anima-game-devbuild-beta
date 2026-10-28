# Canon audit council: summary

Date: 2026-10-28. Read-only audit of the whole build plan and story. No canon file was edited.
Canon is `docs/review/full-game-design/` (chapters 00-60, `sources/` dated 2026-10-16 or later, and `data/`). The newest dated Tyler decision wins. History outside canon was never counted as a conflict.
23 area reviews ran. Each finding was checked a second time against the files, and 34 were dropped. Evidence (file, line, short quote) for every finding is in the area files linked below.
Questions already in OPEN-QUESTIONS 1-46 are only repeated here when the audit adds something new.

---

## 1. Bottom line

1. The story and world design are rich and mostly hold together, but the rebuild has no agreed base: the pilot, v4.3 and a fresh project are all named as "the game" in different files, and nothing ports the v4.3 systems (HUD, saves, quests, test harness) that the pilot lacks.
2. The biggest design holes are in the 1-40 build itself: almost no wildlife, no route from home to Lantern Depot that skips Confluence, the opening squeezed into about 500 m, XP that leaves story players 3-6 levels behind, money that cannot buy the canon mounts, and no companion before 40.
3. Combat basics must be settled before the feel step: canon has three basic-attack models, two global cooldowns (0.8 s and 1.5 s), sprint and dodge keys that collide with the bar keys, and no threat, damage-type or resource rules for six of seven classes.
4. The story's main gaps are things the player never sees: the kingdom war that causes the crisis is invisible until level 60, the family vanishes after day one and misses the homecoming, seven peoples share one human homestead but some already "know" the level-60 reveal, and the finale never explains how the soul halves reach the volcano.
5. About a third of the findings are data drift (wrong speakers, missing story gates, stale names and counts, template rows), which is cheap to fix in one canon-amendment pass on the PC master, but must be done before step 6 or agents will build from wrong data.

---

## 2. Counts

Total kept findings: 484 (518 found, 34 dropped after re-checking; others were narrowed).
By severity: 0 critical, 63 major, 421 minor.
Findings that need a Tyler answer are merged below into 131 questions.

By area (major / minor):
- Main story ([story-main](./story-main.md)): 3 / 16
- Side quests ([side-quests](./side-quests.md)): 3 / 23
- Characters ([characters](./characters.md)): 1 / 23
- World and geography ([world-geo](./world-geo.md)): 5 / 21
- Creatures and dungeons ([creatures-dungeons](./creatures-dungeons.md)): 6 / 15
- Classes and combat ([classes-combat](./classes-combat.md)): 6 / 18
- Skills and progression ([skills-progression](./skills-progression.md)): 4 / 18
- Items and economy ([items-economy](./items-economy.md)): 3 / 22
- UI and systems ([ui-systems](./ui-systems.md)): 1 / 24
- Art and audio ([art-audio](./art-audio.md)): 4 / 21
- Build plan ([build-plan](./build-plan.md)): 4 / 17
- Lore, Mother and finale ([lore-mother-finale](./lore-mother-finale.md)): 2 / 20
- Timeline cross-check ([x-timeline](./x-timeline.md)): 3 / 17
- Names cross-check ([x-names](./x-names.md)): 1 / 17
- Numbers cross-check ([x-numbers](./x-numbers.md)): 1 / 17
- Decisions cross-check ([x-decisions](./x-decisions.md)): 3 / 22
- Player experience ([x-player](./x-player.md)): 5 / 17
- Source and decision fidelity ([extra-source-decision-fidelity](./extra-source-decision-fidelity.md)): 1 / 15
- Online, social and account ([extra-online-social-account](./extra-online-social-account.md)): 3 / 14
- Dialogue and knowledge ([extra-dialogue-knowledge-sweep](./extra-dialogue-knowledge-sweep.md)): 1 / 19
- Living World sim ([extra-living-world-sim](./extra-living-world-sim.md)): 0 / 12
- Built state and closed gaps ([extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md)): 3 / 20
- Endgame, replay and choices ([extra-endgame-replay-choices](./extra-endgame-replay-choices.md)): 0 / 13


---

## 3. Top 25 problems

Ranked by how much they hurt the game or block the rebuild. Duplicates across areas are merged. Area links point to the full evidence.

**1. No agreed game base, and the rule files still say v4.3 and unattended runs.**
AGENTS.md rule 7 still says to build "the levels 1-40 content into the v4.3 game". START-HERE, STEP1-REVIEW, QUICK-CONTEXT and the decision log disagree on whether the base is the pilot, v4.3 or a new project. The 10-27 restart is not in DECISION-LOG. NONSTOP-RUN and the console prompts still order the unattended process that caused the rollback.
Fix: one decision memo with three costed options, one DECISION-LOG line, then update AGENTS.md rule 7, START-HERE, QUICK-CONTEXT and the sync model in the same change. Mark NONSTOP-RUN as retired (move, not delete).
Areas: [build-plan](./build-plan.md), [x-decisions](./x-decisions.md), [art-audio](./art-audio.md), [lore-mother-finale](./lore-mother-finale.md).

**2. No step ports the v4.3 systems the pilot lacks.**
The pilot has no HUD, save system, quest runner, input map or save-isolating test harness. Canon's HUD bindings (ch40), the "closed" opening contracts and the Godot run rule all point at v4.3 code.
Fix: add step 1b, a parts-bin inventory (keep, port, rebuild or drop, with effort). Port `run_suite.py` with save isolation before any Godot run. Port each other system only when a step first needs it, and mark each DESIGN_CLOSED row "re-verify on the new base".
Areas: [build-plan](./build-plan.md), [ui-systems](./ui-systems.md), [x-decisions](./x-decisions.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md).

**3. The forest v02 detail bar has no performance gate, and the sparser pilot is already over budget.**
STATUS.md line 33 records "26.5 ms GPU; shadows off 13.7 ms" for the pilot. TARGET sets the detail bar with no frame budget.
Fix: add "60 fps at 1080p on the RTX 4060 (GPU under about 12 ms at the 30 m corner)" to TARGET and to the exit criteria of steps 3 and 5. Add a tie-breaker: hold the frame budget before adding density.
Areas: [build-plan](./build-plan.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md), [art-audio](./art-audio.md).

**4. Combat basics contradict each other and must be settled before the feel step.**
Ch01:37 says "Global action recovery is 0.8 seconds". Ch55:91 uses "the same 1.5 s cadence". OQ 11 wrongly says canon defines neither. The basic attack has three definitions (ch13 combo string, auto-repeat of the level-1 move, plain weapon swing). Shift is sprint and Ctrl is dodge, but canon puts the second bar on Shift+N and ally cycling on Ctrl+Tab. Ch13 and ch60 disagree on Alt bar keys.
Fix: correct OQ 11 to cite both values. Ask Tyler one combined round (attack model, cooldown, run/sprint key, bar keys) before step 2. Write one default keymap with a test that fails on duplicate keys.
Areas: [classes-combat](./classes-combat.md), [ui-systems](./ui-systems.md), [x-numbers](./x-numbers.md), [x-decisions](./x-decisions.md).

**5. The World Tree and floating islands cannot stay hidden until level 40.**
The tree is about 2.7 km tall and about 2 km from the homestead. Islands float about 2 km up, nearly overhead at the home and town. Tyler's open alien farm makes it worse.
Fix: run a sightline study from the home, camp, road, town and inn before step 5. Then pick a rule: the tree is always a distant, misty giant and the reveal is the first close view (cheapest), or a canopy and ridges block it.
Areas: [world-geo](./world-geo.md), [art-audio](./art-audio.md), [x-player](./x-player.md).

**6. The 1-40 map does not work as a journey.**
The first camp is 156 m from the family home. Bartle's road is inside the town. The town anchor P01 is 8.6 m under water. The only road to Lantern Depot runs through Confluence (level 40). There are no hamlets in about 4 km of Lantern Uplands. 29 side quests and MQ02_01-03 share the homestead's coordinates. Underford Cistern is 2.4 km from the ford.
Fix: before step 5, re-space the farm and camp 1-1.5 km out, move P01 to dry ground, draw a dedicated 1-40 route south of Confluence, add 2-4 hamlets or work camps, and re-anchor every S01-S30 quest.
Areas: [world-geo](./world-geo.md), [x-player](./x-player.md), [side-quests](./side-quests.md), [x-timeline](./x-timeline.md).

**7. Single-player or online is undecided, but it shapes the code now.**
Ch01:85 says "The world is shared" with 100 players per shard. Ch55 and Tyler's 10-16 decisions point to solo first. This was never an open question. No hosting, cost or moderation plan exists.
Fix: add OQ 47 "Online model". Recommend solo first with player-hosted friend co-op later. Keep game state apart from presentation and keep receipt IDs from day one. Hide social pages until it is decided.
Areas: [extra-online-social-account](./extra-online-social-account.md), [build-plan](./build-plan.md).

**8. The 1-40 world has almost no creatures to fight or hunt.**
R01 has two wildlife species and nothing below level 10. Boss and unique creatures (even the dragon that dies once) spawn in packs of 3-5. There are no open-world enemy levels, so combat XP cannot be worked out. Human enemies and constructs have no data. Four hunting hides name animals that do not exist.
Fix: write an R01/R02 bestiary spec (3-5 new low-level families), a spawn table with level ranges per habitat cell, and an enemy_actors catalogue for the 1-40 crews. Split unique and boss families out of packs.
Areas: [creatures-dungeons](./creatures-dungeons.md), [x-player](./x-player.md), [skills-progression](./skills-progression.md), [x-names](./x-names.md), [x-numbers](./x-numbers.md).

**9. Combat data has no foundations below the class kits.**
Enemies have no damage types, heavy flags or interruptible casts, so about 40 techniques have nothing to act on. There is no threat model, no resource rules for six classes, status rules for only 38 effects, one cloned attack template for all 72 creature moves, and no enemy health formula.
Fix: add those columns and a short threat spec and class_resource table. Tune the Warrior first, as ch55 says, and label the other six classes untested stand-ins.
Areas: [classes-combat](./classes-combat.md), [creatures-dungeons](./creatures-dungeons.md).

**10. The family's farm animals are also the first enemy, food, dungeon boss and a top faction mount.**
Ruvashi is farm animal, first required kill, first hunting meat, D13 boss and a companion. Tharuun is the Champion-rank faction mount. Flagged by nine areas.
Fix: one decision. Either a named wild cousin for the enemy, hunt and boss, or drop Ruvashi from the pens. Swap the work animal to Varushi or explain the Tharuun.
Areas: [creatures-dungeons](./creatures-dungeons.md), [items-economy](./items-economy.md), [x-player](./x-player.md), [x-decisions](./x-decisions.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md).

**11. Levels 1-40 do not add up on XP.**
A main-story player is 3-6 levels under every band. Levels 24-31 have no side content. The level-40 "small shortfall" top-up is really about 35% of the XP. From level 40 on, story players fall 10-13 levels behind.
Fix: write an XP-source budget per band, add 3-5 rescue-route jobs inside MQ05, raise MQ04-MQ06 XP, and re-run the main-only and completionist curves with a script before building content past level 17.
Areas: [x-player](./x-player.md), [skills-progression](./skills-progression.md), [x-timeline](./x-timeline.md), [x-numbers](./x-numbers.md).

**12. The economy does not close.**
Quest gold for the whole game (about 226) is less than the travel licences (270). 325 recipes output less value than their inputs, against "processing may earn a profit". Band 2-3 upgrade components cannot be got in 1-40. Band 2-10 crops and runes are never sold. Licences exist only as prose.
Fix: one income and spend model per 10 levels, folded into OQ 2. Regenerate recipe values with a small labour markup. Add the missing exchange and vendor rows and licence items.
Areas: [items-economy](./items-economy.md), [skills-progression](./skills-progression.md), [x-numbers](./x-numbers.md), [x-player](./x-player.md).

**13. The kingdom war that causes the crisis is invisible until level 60, and the opening mystery goes quiet from level 8 to 40.**
A search of ch32 for war, seizure, refugee and escort finds nothing. Confluence shows no seizures at 40, yet they appear there at MQ11. Ashkarath has no presence between the opening and level 97.
Fix: seed small signs (delayed cargo, travellers at Dena's inn, armed escorts at Confluence), name the person killed in the seizure, and add 4-6 optional clash reminders between 10 and 40 that never reveal Salarn.
Areas: [story-main](./story-main.md), [x-timeline](./x-timeline.md), [x-player](./x-player.md), [extra-dialogue-knowledge-sweep](./extra-dialogue-knowledge-sweep.md).

**14. The finale has logic holes, and its urgent stages are flagged "safe pause".**
Nothing says how the soul halves get from R08 and R09 to the volcano, why the reunion is there, or whether the plan was to re-seal or kill. Ashkarath's death is never set up as possible. MQ20_01-05 and MQ05's rescue are marked "local safe pause" because urgency was set by stage position, not story.
Fix: add an MQ19 staged operation and briefing line, plant the "gods can die" proof, and set urgency per stage from its content with a data check.
Areas: [story-main](./story-main.md), [lore-mother-finale](./lore-mother-finale.md), [extra-source-decision-fidelity](./extra-source-decision-fidelity.md).

**15. The family disappears after day one and the homecoming leaves them out.**
The opening promises "come home and tell us", but there are no letters, no return states and no homestead stop in MQ20. Four origin "parents" are written as an aunt, siblings or elders.
Fix: an optional letter home at Dena's inn, family replies at milestones, a homestead stop in the homecoming, and rewritten parent records.
Areas: [story-main](./story-main.md), [characters](./characters.md), [x-player](./x-player.md), [extra-endgame-replay-choices](./extra-endgame-replay-choices.md).

**16. Seven peoples share one human woodland homestead, and origin text spoils the level-60 reveal.**
peoples.csv and ch06 name Salarn in player-facing origins. Dragonite and orc families would already "know" what the archive reveals. Nothing explains why an orc or Asgardian family farms in R01, and every reveal is written for a human outsider.
Fix: add public_origin text with no Salarn, a per-origin knowledge table, one "why this family lives here" line per people, and origin lines at the key reveals.
Areas: [story-main](./story-main.md), [characters](./characters.md), [lore-mother-finale](./lore-mother-finale.md), [world-geo](./world-geo.md), [x-timeline](./x-timeline.md).

**17. Characters speak before the player has met them.**
S25 is given by Bartle at levels 1-5, before you meet him. MQ05 is given by Nell, the person you go to rescue. Maren gives MQ08 before her introduction. Pellow gives S09/S10 at level 10, breaking his MQ09 first meeting. Tobin is named at Dena's inn. The cause is the giver copied onto every stage.
Fix: add a per-stage dialogue_actor and re-point the speakers.
Areas: [story-main](./story-main.md), [side-quests](./side-quests.md), [characters](./characters.md), [x-timeline](./x-timeline.md), [extra-dialogue-knowledge-sweep](./extra-dialogue-knowledge-sweep.md).

**18. Side quests and ambient lines have no story gates.**
Aftermath quests (S73-S75) and postwar ambient lines can play before victory. Opening windows contradict their bands (S08, S16, S28). Side quests have no stage IDs or target objects.
Fix: add a side_quest_stages table and requires_flags / expires_after_flag columns to side quests and ambient exchanges.
Areas: [side-quests](./side-quests.md), [x-timeline](./x-timeline.md), [extra-source-decision-fidelity](./extra-source-decision-fidelity.md).

**19. No companion before level 40, though the HUD and first-slice plan expect one.**
Eight of nine companions have no way to get them, and the "first Beastkeeping introduction" is never defined.
Fix: write each companion's join chain (Mossfoot after S12 at about 15-20 first), and hide companion cards until the first one joins.
Areas: [side-quests](./side-quests.md), [creatures-dungeons](./creatures-dungeons.md), [x-player](./x-player.md), [x-timeline](./x-timeline.md).

**20. Onboarding has no teach plan, and players have no way to know where to go.**
The family guide (10-27) clashes with canon's short, tutorial-free departure and is left behind at the gate. Canon never says how a player finds quest givers. Four sources disagree on where the first axe comes from.
Fix: write a teach map across OPEN01-OPEN17 (family, then Field Notes, then Bartle), one signal for "this NPC has work", and a tool-source table for levels 1-10.
Areas: [x-player](./x-player.md), [ui-systems](./ui-systems.md), [x-decisions](./x-decisions.md), [build-plan](./build-plan.md).

**21. The scale and looks rule has nothing to check against.**
Canon has no height per people (the test uses one 1.8 m figure), no body design for any people, and NPC records have no gender, age, build or outfit. Gnome and goblin have no look or lore.
Fix: before step 3, a looks sheet: a height band per people, a body brief per people (Human first), and looks for the 1-40 cast.
Areas: [build-plan](./build-plan.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md), [art-audio](./art-audio.md), [characters](./characters.md).

**22. Flight at 65 breaks the late story and has no rules.**
Flyers can reach Asgard (story arrival 74) and late regions early. There are no flight rules (height, attacks, falling), no sky-relay data for 31 islands, island levels follow a repeating pattern, and the "elven" flight islands sit above Confluence.
Fix: an airspace table with in-world limits (storms over Asgard until MQ14), a one-page flight spec, and islands re-levelled by hand.
Areas: [skills-progression](./skills-progression.md), [art-audio](./art-audio.md), [world-geo](./world-geo.md).

**23. The dragon, demon, Ashkarath and Salarn have no actor, asset or fight data.**
Every lesser boss has records; the three divine fights exist only as prose. The opening clash needs the dragon and demon, but the rebuild plan has no intake step and there is no demon asset job. All 30 loot tables are identical.
Fix: add a creature intake item before the story slice (find the files, OQ 4), stand-ins for the clash, and divine encounter records before late-game work.
Areas: [creatures-dungeons](./creatures-dungeons.md), [art-audio](./art-audio.md), [lore-mother-finale](./lore-mother-finale.md), [build-plan](./build-plan.md).

**24. The new gathering rule conflicts with canon data and leaves gaps.**
"3 swings, a reward each" fits only 320 of 736 nodes. Ch60 still says hold Use and one yield per start. Nothing says what an interrupted gather pays. The target model has no "work target". The two-handed axe clashes with the earlier one-hand ruling.
Fix: one dated ch60 amendment: one strike per yield unit, each strike commits its own item and XP, a work_target in the target model, and an axe-grip decision shown on the mannequin.
Areas: [ui-systems](./ui-systems.md), [x-decisions](./x-decisions.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md), [build-plan](./build-plan.md).

**25. Canon housekeeping has drifted, and the next package run would undo new decisions.**
Retired names remain (Mauler, Bracken-Tusk, brushrunner). Two items are both "Zharal Leather". Family defaults clash with canon names (human parent Vessa vs the historical engineer). Counts are stale (12 dungeons, 48 rooms). OPEN-QUESTIONS and DECISION-LOG do not mark what 10-27 replaced. The level-60 reveal script and four dialogue files are not loaded by the game. Running `rebuild_package.py` would re-impose the old build hold, and PC sync can overwrite agent edits.
Fix: one "canon amendments" task on the PC master: a dated `sources/2026-10-27-Rebuild-Decisions.md`, renames, counts, superseded tags, then `validate_design.py` with new name, count and region checks.
Areas: [x-names](./x-names.md), [x-numbers](./x-numbers.md), [x-decisions](./x-decisions.md), [extra-built-state-and-closed-gaps](./extra-built-state-and-closed-gaps.md), [extra-dialogue-knowledge-sweep](./extra-dialogue-knowledge-sweep.md).

Just below the top 25: no level-100 endgame loop and no Arc Two hook ([extra-endgame-replay-choices](./extra-endgame-replay-choices.md)); story choices that never pay off ([extra-endgame-replay-choices](./extra-endgame-replay-choices.md)); the consumable catalogue overwrote potion effects ([x-numbers](./x-numbers.md)); Agility cannot really be levelled ([skills-progression](./skills-progression.md)); no music, voice or effect-colour plan ([art-audio](./art-audio.md)); the Living World sim cannot drive game NPCs ([extra-living-world-sim](./extra-living-world-sim.md)).

---

## 4. Questions for Tyler

Merged from all area questions. Each can be answered by picking a letter. "(rec)" marks the council's recommendation. 131 questions in total.

### A. Build base and process
1. Which project is the real game now? (a) the pilot folder, (b) a fresh copy of the pilot, (c) v4.3 with its look wiped, (d) a brand-new project taking parts from both.
2. v4.3's working code (HUD, saves, quests, combat, tests): (a) port into the new base one system at a time (rec), (b) rebuild from scratch.
3. Make the mannequin and its first animations before tuning movement feel? (a) yes (rec), (b) no, feel first.
4. Build a rough playable story start (home, camp, clash, dawn) before roughing out all of 1-40? (a) yes (rec), (b) no.
5. Test the player guide on the first five story beats in rough play, not as a mockup? (a) yes (rec), (b) mockup first.
6. Where does the 1-40 rebuild end? (a) arrival at Confluence, Guild quest offered only (rec), (b) include Confluence and the Guild quest.
7. Frame target on your RTX 4060: (a) 60 fps at 1080p, checked at every world step (rec), (b) other.
8. Should step 3 also prove one creature fight, one effect, and the world at dawn, day, dusk and night? (a) all (rec), (b) creature and effect only, (c) neither.
9. After the first finished asset is timed, do you want a written 1-40 plan with a cut list? (a) yes (rec), (b) no.
10. Track rebuild progress: (a) rebuild folder only (rec), (b) also canon's asset register and job list.
11. Which licence log is the master? (a) the Assets CSV on the PC, (b) the studio list in the repo, (c) studio list mirrors the CSV (rec).
12. Put the target reference pictures in the repo? (a) yes, after a licence check (rec), (b) keep them PC only.
13. Move the 147 stale sim files into an archive folder in the repo? (a) yes (rec), (b) leave them.
14. Living World sim: (a) separate research, 1-40 NPCs use authored routines (rec), (b) write an integration contract now.
15. May we reshape hills, valleys and paths, as long as towns, islands and the Tree stay at canon positions? (a) yes, everywhere, (b) only around the homestead (rec), (c) no.
16. The old hub area at the world centre: (a) keep empty for your garage, (b) make it normal world.

### B. Online and social
17. How should the game run online? (a) solo first, friend co-op hosted by a player later (rec), (b) 100-player servers, (c) solo only.
18. Party 5, raid 20, 100 per world, 0.65 health scaling: (a) approve, (b) keep provisional (rec).
19. If friends join later, each homestead and family is private, visitors see the host's? (a) yes (rec), (b) no.
20. Story changes like the reopened road: (a) per player (rec), (b) the same for everyone.
21. Launch PvP: (a) agreed duels only, conflict zones and caravan raids later (rec), (b) more.
22. In PvP, can the winner take worn items? (a) bag items only (rec), (b) worn items too.
23. Friends at different levels: (a) higher player scaled down to the content (rec), (b) full power, lower rewards.
24. Guild, friends and group-finder buttons until co-op exists: (a) hidden (rec), (b) shown as "offline".
25. Controller support: (a) after the first area plays well on keyboard and mouse (rec), (b) from the start.

### C. World and geography
26. The World Tree: (a) always faintly visible far away, the reveal is the first close view (rec), (b) fully hidden until 40.
27. Floating islands: (a) visible from level 1 as a mystery, (b) hidden by cloud until the level-40 vista.
28. Farm and first camp: (a) move them 1-1.5 km out, camp a real day's walk from home (rec), (b) keep them close, with a dawn check on the family.
29. Road from the start to Lantern Depot: (a) avoid Confluence completely until 40 (rec), (b) outskirts are fine.
30. Add 2-4 small hamlets or work camps on the 1-40 route, plus a safe camp with a waypoint near the watchtower from about level 18? (a) both (rec), (b) hamlets only, (c) neither.
31. Mother's lair under Lantern Depot: (a) deliberate hint, with sealed doors seen early (rec), (b) move it.
32. Foreign Quarter: (a) near the D07 entrance (rec), (b) next to Lantern Depot.
33. Asgardians and orcs today: (a) tense guarded border, (b) wary neighbours, (c) allies.
34. Stillwater's lake is about 15 m deep: (a) city goes into the lakebed and rock (rec), (b) deepen the lake, (c) use the deep northern lake.
35. Big cities: (a) small detailed core with simple outer districts (rec), (b) full size, built later.
36. Neravel: open only after Asgard (74+), and keep the name? (a) yes and yes (rec), (b) other.
37. The prison volcano: (a) the east edge of the Fire Country (rec), (b) a separate basin far from the orcs.
38. The optional hoard dragon: (a) under the dwarven mountains, as locked on 10-16, (b) in the Dragonite west, gated after you see Salarn's dragon.
39. Add the dwarven kingdom's name, the Asgardians' origin and the Tree feeder roots to OPEN-QUESTIONS? (a) yes (rec), (b) no.
40. Feeder roots from the Tree to the islands: (a) approve, (b) approve with changes, (c) none, and is "Anima-rich rock floats" the right explanation? (yes / no).
41. Name the elven, dwarven, orc and Dragonite cities and the first lake city: (a) now, (b) when we build past 40 (rec).

### D. Flight and travel
42. Can a level-65 flyer reach Asgard and late areas early? (a) no, storms and chaos winds ground them until the story (rec), (b) yes, (c) move flight past 79.
43. When a flying rider is attacked: (a) the mount glides down and lands safely (rec), (b) sky predators ignore mounted flyers.
44. First-flight lessons: (a) new islands near the World Tree, (b) the islands by Confluence, with an elven aerie there.
45. First flying mount: (a) only from the elven flight school, Asgard gets its own Champion mount (rec), (b) also an Asgard reward. And do you want to review all faction rank rewards? (yes / no).
46. The level-20 mount: (a) part of the first 1-40 playthrough (rec), (b) after the vertical slice.

### E. Main story
47. Before level 60, what do Dragonites and orcs believe the dragon and demon are? (a) a great dragon and demon changed their ancestors, not Salarn himself (rec), (b) they secretly know, (c) they know openly.
48. Why must the reunion happen at the volcano? (a) Salarn's power is stored in the prison's locks (rec), (b) only the old stations work, (c) move it.
49. The soul halves in the finale: (a) the curse drags both creatures to the seal (rec), (b) they reunite remotely while their bodies stay home.
50. Before the escape, the coalition's plan was: (a) re-seal Ashkarath with Salarn restored, kill as backup (rec), (b) kill him all along.
51. Is the kingdom war already happening when the game opens? (a) yes, distant from the woodland (rec), (b) it starts during the journey.
52. How visible is the war before 60? (a) background news and signs only (rec), (b) one main-path scene before 40, (c) hidden until MQ11.
53. Who died in the instrument seizure, and where? (a) you name them, (b) we draft options.
54. Small optional reminders of the clash between 10 and 40 (rumours, a scar in the forest), no reveal? (a) yes (rec), (b) no.
55. Hint Nell's disappearance from the first town morning? (a) yes (rec), (b) only at the meal near 17.
56. The family later on: (a) letters, a sibling visit and a homestead stop at the end (rec), (b) homecoming only, (c) a one-time goodbye.
57. The final scene: (a) family homestead, then Nell's table (rec), (b) Nell's table with the family invited, (c) as now.
58. Why do non-human families live on a woodland farm? (a) R01 is a mixed frontier where every people settled (rec), (b) parents moved for work or love, (c) a story per people.
59. How much should the story react to your people? (a) a few lines at each homeland and reveal (rec), (b) separate optional quests per people.
60. Ashkarath's curse line: (a) "Then turn against yourself", (b) "Stay with them... let them fear", (c) a mix (rec).
61. After victory, where does Salarn live, and can you visit him? (a) Asgard, (b) the World Tree, (c) gone; visitable yes / no.
62. Salarn and Ashkarath's looks: (a) you have mockups, (b) we draft options for you to pick.
63. How do objects like the lantern come alive? (a) long use inside an Anima network (rec), (b) a leftover trace of a person, (c) a mystery.
64. Elves: (a) ordinary elves live 200-300 years, only the king and queen are undying through the Tree's seed (rec), (b) all elves live for centuries.
65. Goblins (Snig, deep-tunnel crews): (a) keep, with a one-line origin, (b) turn them into gnomes or another people.
66. Salarn's dragon element: (a) cold or ice-light, Dragonites resist cold, (b) fire.
67. "Personal Echo" (named twice, defined nowhere): (a) define it, (b) drop it (rec).
68. Story choices: (a) personal flavour only, (b) a few lasting per-character outcomes (rec), (c) choices that change the world, like crown versus council.
69. The mystery Arc One leaves open: (a) the foreign stone, (b) Ashkarath's home world, (c) the chaos carriers, (d) other.
70. Racial perks in ch06 were filled in by the designer: (a) approve the seven, (b) you pick.
71. Renamed ability names you liked (Watchling, Pinning Shot): (a) restore them (rec), (b) keep new names. Should the Wildcaller ever shapeshift or the Ranger have a beast partner? (yes / no / later).

### F. Side quests and cast
72. S25, the old camp above the mist: (a) self-found, no giver (rec), (b) a hint from your sibling.
73. "A Lamp Left Burning": (a) Nell's mother's lamp after the rescue, (b) a separate family remembering a real loss.
74. "The Empty Throne": (a) Corin debunking a rival claimant, (b) given by Elda.
75. Lilt: (a) the same little Sentinel you rescue in S86, (b) a different volunteer.
76. S09/S10 fish story: (a) a new travelling fish-folk visitor, Pellow first met at the lake (rec), (b) Pellow, with changed lake dialogue.
77. S68's orc chief: (a) Gorrum, (b) a separate hold leader.
78. Who sends you into Rootshelter Grotto (D13)? (a) a side quest from someone in Old Crown Ford (rec), (b) a road discovery.
79. Side-quest rewards: (a) the same flat reward, (b) story quests sometimes give a keepsake, cosmetic or title (rec).
80. May agents propose renames for clashing names (family defaults, look-alike creatures, the Glasswing companion), for you to approve in one batch? (a) yes (rec), (b) no.
81. Homestead and town chatter: (a) a couple of overheard lines per visit (rec), (b) barely any.
82. Bartle's pack animal: (a) a Tharuun, (b) another species.
83. Agents draft native names and one-line info for woodland plants and animals, for your approval? (a) yes (rec), (b) no.

### G. Characters, scale and look
84. Heights for the seven peoples: (a) we draft a lineup next to a 1.8 m human for you to approve (rec), (b) you give the numbers.
85. Design each people's body look with you before any NPC is placed, Human first? (a) yes (rec), (b) no.
86. A looks sheet (age, build, outfit) for the first-town cast before any model is placed? (a) yes (rec), (b) no.
87. Which people is the first player body built for? (a) Human (rec), (b) other.
88. Character shading: (a) lit like the world, anime faces and hair (rec), (b) toon or cel shader.

### H. Creatures and companions
89. Ruvashi: (a) a named wild cousin for the enemy, hunt and D13 boss, tame Ruvashi stay on the farm, (b) drop Ruvashi from the farm, (c) keep as now.
90. The farm work animal: (a) Varushi instead of Tharuun, (b) keep Tharuun with a line about earning your own at 20, (c) a non-rideable breed.
91. Add 3-5 new low-level forest animals (prey, small predator, wild cousins) for a food chain? (a) yes (rec), (b) no.
92. Hunting hides with no animal: (a) new wildlife species designed with you (rec), (b) rename to existing creatures.
93. First companion: (a) Mossfoot from the garden story around 15-20 (rec), (b) a helper from Nalo Fen, (c) none before 40.
94. Companion gear: (a) fixed stats from your level (rec), (b) their own gear.

### I. Combat and classes
95. Basic attack: (a) WoW-style auto swing, class moves on their own buttons (rec), (b) auto repeats your level-1 move, (c) action combos (light, heavy, dodge).
96. Global cooldown: (a) 0.8 s (ch01), (b) 1.5 s (ch55). Do heals, buffs and guard share it? (yes / no).
97. Running: (a) always run with a walk toggle, freeing Shift (rec), (b) hold Shift to sprint, second bar elsewhere, (c) sprint on another key.
98. Bars and loadouts: (a) Alt+1/2/3 changes bar pages, loadouts use an on-screen picker (rec), (b) Alt+1/2/3 swaps loadouts, (c) no modifier keys.
99. Help and guide key: (a) F11 or "/" plus a "?" button (rec), (b) F1, moving select-self, (c) button only.
100. Class capstones: (a) shared placeholders until playtests (rec), (b) unique per class now.
101. Should Warriors and Wardens be tougher than ranged classes? (a) yes, (b) all equal.
102. Big 15-30-minute cooldown powers: (a) no, they were only an example (rec), (b) yes, one per class.
103. Class switch before 40: (a) one free switch before level 10 (rec), (b) stick until Confluence.
104. Tune the Warrior first, then add the others one at a time? (a) yes (rec), (b) all together.
105. Reset your own class tree: (a) free out of combat (rec), (b) pay at a trainer.
106. Boss loot: (a) each player always gets one piece, (b) personal but not guaranteed.
107. Stance bar (canon has no stances): (a) holds class auras (rec), (b) removed for now.
108. Your battle-axe and chain blades: (a) skins on existing types (Greatblade or Warhammer, Twin Blades) (rec), (b) new weapon types.
109. What do the other five classes get from the first D13 clear? (a) normal band gear (rec), (b) a woodland item each.

### J. Gathering, skills and farming
110. Chop on a tree you are not next to: (a) walk over and start (rec), (b) "Move closer", (c) button greyed out.
111. Right-click on a tree: (a) opens the same card (rec), (b) starts Chop.
112. Most nodes give 1 or 2 items: (a) one swing per item, same totals (rec), (b) always 3 swings, (c) 3-swing feel, items at the end. Do well-timed swings still speed it up? (yes / no).
113. Interrupted after swing 2: keep the 2 items and finish the tree later? (a) yes (rec), (b) no.
114. Two-handed axes: (a) every axe, (b) only your woodland axe, (c) axe and pick. Is your hatchet that two-handed axe? (yes / no).
115. Your first axe: (a) a family gift from the pack, kept (rec), (b) a loan, (c) none until town. Tools packed: (a) axe only, (b) axe, pick, shears and fire kit.
116. Homestead guide: (a) the sister (rec), (b) the brother, (c) a parent, (d) a different one per lesson.
117. Who guides you after the gate until Bartle? (a) Field Notes in a family voice (rec), (b) Bartle earlier, (c) a small travelling companion.
118. Field Notes: (a) per character (rec), (b) shared. As (a) a tab in the existing Lore Book (rec), or (b) its own book?
119. NPCs with work show it by: (a) an icon over the head, (b) a soft glow on the name (rec), (c) a notice board only.
120. Optional goodbye chores at the farm (shear a Velluun, chop firewood, race your sibling) that teach the controls? (a) yes (rec), (b) no.
121. Farming start: (a) one bed and Velluun shearing at the homestead (rec), (b) wait for town beds and player plots. Shearing is Beastkeeping, and fleece works like Teral Fiber? (yes / no).
122. Skills with little early content (Agility, Farming, Beastkeeping, Anima Tending): (a) add early activities (rec), (b) show "unlocks later".
123. Can a crafter reach skill 100 without fighting through level-95 regions? (a) yes, safe high-tier pockets (rec), (b) no, skills follow the story regions.
124. When Arc Two raises the cap: do skills go past 100 (yes / no), and does XP earned at the cap turn into levels (yes / no)?

### K. Economy
125. Fix the money gap by: (a) more income (quest gold, enemy coin drops) (rec), (b) lower prices. Afford the first mount around: (a) 20, (b) 24 (rec), (c) 30.
126. Top gear tier: (a) wearable around level 92-95 for the finale (rec), (b) after-the-ending gear.
127. The family homestead: (a) your first home, (b) family property; housing is a plot bought later.
128. Player market fee: (a) 3% (rec), (b) 2%.

### L. UI, art and audio
129. New skin rollout: (a) frames and panels now, icons only for the first area (rec), (b) redo every icon first, (c) keep old icons. Start screen: (a) Continue and New Character, old saves backed up (rec), (b) bring your Warrior over, (c) keep an "old world" entry.
130. Colour: is teal Anima everywhere (yes / no), and what colour is chaos, given the dragon is cyan? Make approved concept images for the town, uplands, D13 and the World Tree vista (pick from 2-3 views)? (yes / no).
131. Time and sound: (a) story scenes switch the sky just for you (rec), or (b) you rest until the right time; keep canon's 60/30 day (yes / no); fights get their own music (yes / bosses only); the player character is (a) silent with text (rec) or (b) voiced; hollow-wood chimes belong to (a) the starting region (rec) or (b) one people; the farm is (a) shade crops under the canopy or (b) a bigger open clearing, and (a) one farm for all seven peoples with dressing changes (rec) or (b) a look per people; a level-100 player does (a) harder dungeon replays, (b) postwar guardian jobs, (c) faction and housing goals, (d) a mix.

---

## 5. Suggested fix order (fits rebuild steps 1-7)

Before or alongside step 1 (Review), paperwork only:
- Decide the base (Q1-2) and log it. Update AGENTS.md rule 7, START-HERE, QUICK-CONTEXT and the sync note. Retire NONSTOP-RUN (move, not delete).
- Add step 1b, the parts-bin inventory. Port the save-isolating test harness first.
- Decide the online model (Q17) and add OQ 47. Re-sort OPEN-QUESTIONS and tag superseded DECISION-LOG lines.
- Add the performance gate to TARGET (Q7).

Before step 2 (Feel):
- One tap round on combat and controls (Q95-99): attack model, cooldown, run and sprint, bar keys, help key. Correct OQ 11.
- One tap round on gathering (Q110-115). Write the dated ch60 amendment.
- Decide whether the mannequin comes first (Q3). Make base run speed a named data value.

Step 3 (Golden references):
- Heights, body briefs and the looks sheet (Q84-88). Fix the scale test to read heights per people.
- Ruvashi and Tharuun decision (Q89-90) before any farm animal is modelled. Farm layout and per-people dressing (Q131).
- Prove one creature fight and one effect, at four times of day, inside the frame budget (Q8).
- UI skin phases, Anima colour and effect colour grammar (Q129-130). Dragon and demon intake (OQ 4) with stand-ins.

Step 4 (Player guide):
- Teach map across OPEN01-OPEN17, guide owner, "has work" signal, Field Notes as a Lore Book tab, progressive HUD reveal (Q116-121).
- Test it on rough story beats (Q4-5).

Step 5 (Paths and towns):
- Sightline study for the Tree and islands first (Q26-27).
- Re-space the opening, move P01, draw the 1-40 route, add hamlets and the watchtower camp, re-anchor S01-S30 and D03 (Q28-31).
- R01/R02 bestiary, spawn table with levels, and enemy actors (Q91-92). Add town blocks for stable, bank and practice yard.

Step 6 (Story, characters, NPCs):
- One canon-amendments pass on the PC master (item 25): speakers per stage, story gates, renames, counts, the reveal script into data, then validate_design.py.
- Story answers Q47-71: war seeding, family thread, origin knowledge, finale logic, companions (Q93).
- XP budget and economy model, re-run the curves (Q125). Wire faction reputation.

Step 7 (Vertical slice and later):
- Combat foundations for the other six classes, threat model, status rules.
- Flight rules and airspace table, sky relays, island levels (Q42-46).
- Divine encounter data, endgame loop, Arc Two hook, choices that stick (Q68-69, Q131).
- Online-only features only after the co-op checkpoint.
