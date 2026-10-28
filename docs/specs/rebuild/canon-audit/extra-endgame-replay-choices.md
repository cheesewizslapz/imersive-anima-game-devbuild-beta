# Canon audit: endgame, replay and player choices

Area: extra-endgame-replay-choices. Audit date: 2026-10-28. No files were edited and nothing was run in the engine.

Canon is `docs/review/full-game-design/`: chapters 00-60, the `sources/` files dated 2026-10-16 or later, and `data/`. Paths below are relative to that folder unless they start with `studio/` or `OPEN-QUESTIONS.md`.

There are no critical or major findings here. All 13 findings are minor. Two reasons. Level 100 is only the Arc One cap, and Arc Two will raise it. The current build scope is levels 1-40. Most of these gaps can wait until the level 80-100 content is built. Findings 2, 7, 12 and 13 are cheap data fixes that can be done any time.

Findings are listed by severity. Within "minor", the ones that need a Tyler decision or affect story come first.

---

## Minor

### 1. No designed level-100 endgame loop (gap-missing, minor)

What is wrong: canon has no loop for players at level 100, only pieces that happen to exist. The highest dungeon band is D12 at 90-96. The only harder variant in the catalogue is D15_RECLAIM at 89-94, although ch43 promises harder variants in general. Local contracts stop at R10, and R11 (levels 94-100) has none. Ch41 has a general rule for tougher hunts, but there is no hunt catalogue for the cap band. Ch26 says challenge recollections pay from a "Guild/civic training requisition", but no catalogue or reward band defines it. Ch01 pays full rewards on repeat bosses. So unless the requisition gets its own band, replaying the finale or dragon/demon recollections could become the best gear farm.

What is not wrong: W10 Zharveth (level 100), EVENT_R11, D12 and D15_RECLAIM do exist at the top. Skills to 100, housing, factions and crafting are separate goals. Level 100 ends Arc One. It is not a permanent endgame.

Evidence:
- `data/dungeons.csv` D12 row: "Ashen Spillway [90, 96]" (highest dungeon band).
- `data/dungeons.csv` D15 variants: D15_RECLAIM "levels": [89, 94] (the only variant set).
- `43-Defeat-and-World-Progression.md` line 27: "Optional harder dungeon/hunt variants have a visible selection and reward preview".
- `data/local_contracts.csv`: rows C01-C12 cover R01-R10 only. There is no R11 row.
- `01-Game-Rules.md` line 61: "Repeat bosses grant full baseline rewards".
- `26-Travel-Services-and-Ownership.md` line 13: "declared Guild/civic training requisition".
- `studio/DECISION-LOG.md` 2026-10-19: level cap is 100 for Arc One, and Arc Two raises it.

Suggested fix: before the level 80-100 build, write a one-page endgame spec with the feature-spec skill. Pick 2-3 pillars. (a) A level-100 "Reclaim" variant for each dungeon, reusing the D15 variant pattern: choose it at entry, level frozen, declared reward band. (b) An R11 local contract plus a repeatable post-war job, such as guarding the carriers or running Mother network circuits. (c) A requisition reward table for recollections, so the finale is never the best farm.

Tyler: What should a level-100 player do each session before Arc Two arrives?

### 2. Post-war quests S73-S75 are not gated on finishing the finale (plot-hole, minor)

What is wrong: S73, S74 and S75 are aftermath stories ("Return after victory", a post-war protection contract). Nothing requires MQ20. The data gates them only on local discovery and level 100. This causes two problems. A level-100 character who never finished MQ20 can be offered a quest that talks about the victory. A character who finishes MQ20 at level 97-99 cannot take these quests until level 100. The finale source says they can be played "at the cap or on later visits", and the data drops the "later visits" route.

The low value of the rewards at the cap is not part of this defect. Ch01 makes cap XP lifetime-only for every source, and the finale source leaves exact rewards open. Note it for that reward work.

Evidence:
- `data/side_quests.csv` S73: "[100, 100]", region R01, prerequisite column empty. S74 and S75 are the same.
- `08-Campaign-and-Side-Quests.md` lines 845, 853, 861: "prerequisite: local discovery". S73 also says "Return after victory."
- `data/side_conversations.csv` DIA_S73 entry: "Local discovery and quest prerequisites met".
- `data/main_quests.csv` MQ20 levels: "[97, 100]".
- `sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md` line 99: "Exact rewards, mechanics, and shared-world presentation remain open."

Suggested fix: make S73-S75 require MQ20 complete (MQ20_06). Use MQ20 completion as the unlock, not a hard [100, 100] band. When the reward work is done, give a cap-level reward such as a homecoming keepsake, a title or band-10 materials instead of class XP.

### 3. Player choices are designed in the chapters but not carried into the data; none after MQ11 (player-experience, minor)

What is wrong: ch24 lines 40-53 list the retained state and the acknowledgment for each of the 8 branches (BR_KEEP to BR_JORY). Ch32 line 158 says optional finale guests depend on completed side stories. None of this reaches the data. The conversation rows for the branch quests offer only the generic "I can help / I will come back" choices. No catalogue refers to the BR_ ids. The NPC post-war states do not vary by branch. No table maps side quests to finale guests. Separately, ch08 says choices still matter in MQ15, but `quest_branches.csv` has no branch after MQ11. Interview round three Q10-Q12 (which decisions the player owns, crown or council) has no recorded answer and is not in OPEN-QUESTIONS.md.

What is not wrong: the branches being cosmetic is a deliberate shared-world policy. Each branch has a stated, visible acknowledgment, so they are not "dishonest" choices.

Evidence:
- `24-Conversation-State-and-Care.md` lines 40-53: the designed local branches table, for example "Jory names the specific help".
- `data/quest_branches.csv` BR_FISH: "Both produce verified catch evidence and the same story reward".
- `data/side_conversations.csv` DIA_S24 choices: only "I can help." / "I will come back."
- `08-Campaign-and-Side-Quests.md` MQ15: "player choices still matter within it."
- `data/cinematic_shots.csv` SC15_SHOT02: "side-story outcomes choose the present guests."
- `sources/2026-10-16-Campaign-Player-Review-and-Interview.md` Q11: "What kinds of story decisions do you want the player to own?"

Suggested fix: (1) add the branch options and one completion line per option to the matching conversation rows. (2) Add a branch flag to the post-war state and post-war dialogue rows for 3-5 key NPCs (Jory, Nell, Hesta, Ketta, Lenn/Mila). (3) Add a small finale-guest table that implements the ch32 rule. (4) Either reword MQ15 or add one personal or local choice in MQ12-MQ19 that changes a later scene but not the shared world. Add interview Q10-Q12 to OPEN-QUESTIONS.md.

Tyler: Which decisions should the player own: relationships, local outcomes, or the crown/council question?

### 4. People-specific story beats promised in the 40-80 sources never reached the chapters or data (player-experience, minor)

What is wrong: two 2026-10-16 sources promise people-specific reactions in the middle of the game. A fish-folk player is greeted as familiar on arriving in MQ09, and a fish-folk player recognises the S35 misunderstanding. Ch47 does not repeat either. DIA_S35 and the lake city dialogue are the same for every people. None of the dialogue tables has a player-people condition column. The Human trait "Civic Record" says remembered contacts change introductions, but no dialogue backs it. The Elf trait "Canopy Familiarity" has no defined hook.

What is not wrong: home and family already react to the chosen people (ch24 "Origin acknowledgments", ch32 line 46, origins.csv). Class switching that keeps your level is intended design. The orc-player inheritance line is a proposal bookmark, not a promised feature.

Evidence:
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 76: "a fish-folk player receives acknowledgment of familiarity".
- `sources/2026-10-16-Quest-Order-Forty-to-Eighty.md` line 38: "A fish-folk player can recognize the misunderstanding".
- `data/origins.csv`: all 7 rows "Begin at the woodland family homestead... walk the common forest route."
- `data/peoples.csv` PEOPLE01: "Remembered local contacts alter introductions, never automatic royal authority."

Suggested fix: add a `player_people` condition to the dialogue tables. Write the MQ09 fish-folk arrival line and the S35 fish-folk variant. Then add a few reactive lines at 6-8 homeland beats (lake city, Holt/Varrek hearing, warband scenes, dwarven halls, Dragonite ridge, elven city, Old Crown Ford). Give Civic Record and Canopy Familiarity real hooks, or reword them.

Tyler: Should the story react to your people with a few lines per homeland, or with optional quests per people?

### 5. Family homestead return beats have no trigger, and the finale homecoming skips the family (gap-missing, minor)

What is wrong: the family return content exists but is thin and never scheduled. Ch24 gives each origin parent one later homecoming line, and the keepsake branch says the origin contact notices it "at homecoming". No chapter or data file says when or where that fires. The dialogue data covers only the OPEN01-04 departure beats. The finale homecoming (ch23 lines 147-151, SC15 at P01 Old Crown Ford) lists Hal, Maren, Hesta, Jory, Pellow and Nell, but not the family or the homestead. The siblings' roles (the brother's own adventure, the sister collecting accounts) have no return line. This matters because the homestead is being built as the starting area and Tyler made it the home of the Velluun.

The farm as a repeatable loop is already OPEN-QUESTIONS 42 and is not raised again here.

Evidence:
- `24-Conversation-State-and-Care.md` branch table: "The origin contact notices the same carried choice at homecoming".
- `32-Opening-Campaign-Continuity.md` MQ07: "The player can stay longer, visit family, finish side work".
- `data/cinematic_scenes.csv` SC15: "MQ20,P01 homecoming" (Old Crown Ford, not the homestead).
- `data/opening_family_roles.csv` ROLE_BROTHER: "If you meet something enormous, remember how big it actually was."
- `studio/DECISION-LOG.md` 2026-10-27: "It lives on the family homestead as living scenery."

Suggested fix: give the ch24 acknowledgment a trigger, for example the first homestead visit after MQ07 or a stop during MQ20. Add family dialogue states at 3-4 checkpoints (after the first letter, after MQ07, after the MQ10 reveal, post-war). Give the brother's adventure a small optional payoff.

Tyler: Should the finale homecoming include the family farm, or should the family get its own post-war scene?

### 6. Whether Arc One leaves any hint toward Arc Two is never decided (gap-missing, minor)

What is wrong: Tyler's draft lock asks Arc One to create "interest in Arc Two", and the decision log commits to an Arc Two cap raise. No canon file chooses whether the ending gives any Arc Two hint, or which mystery it would point to. The finale source leaves it open on purpose, and it is not in OPEN-QUESTIONS.md.

What is not wrong: ch16 "Deliberate mysteries" (line 55) already lists what stays open: Anima's origin, the multiverse layout, Ashkarath's first world and the Asgardian homeland. The lack of an enemy-return stinger is deliberate (SC14_SHOT03, ch23 line 145).

Evidence:
- `sources/2026-10-16-Story-Draft-Locks.md` line 76: "a substantial Arc One and interest in Arc Two."
- `sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md` line 75: "No specific answering signal, new villain, resurrection... is selected here."
- `data/cinematic_shots.csv` SC15_SHOT03: "not immediate resurrection of the defeated enemy."
- `16-Lore-Continuity-and-Knowledge.md` line 55: "Deliberate mysteries" section.

Suggested fix: add one open question. Recommend at most a quiet, optional lore beat after SC15 (for example a sky reading or a strange-material record), never an enemy-return stinger.

Tyler: Should Arc One end with a quiet hint toward one ch16 mystery, or with no hint at all?

### 7. XP earned at the cap has no rule for when Arc Two raises the cap (gap-missing, minor)

What is wrong: ch01 keeps XP earned at the cap as a lifetime statistic. The decision log says Arc Two raises the cap and stores XP in 64-bit numbers so no save migration is needed. No canon file says whether that banked XP becomes levels when the cap rises. This is a gap, not a conflict. The 64-bit rule is useful either way. The skill cap is already marked baseline-only (ch01 line 16), and the ch34 crest is for general skills, so neither clashes with the raise.

Evidence:
- `studio/DECISION-LOG.md` 2026-10-19: "Store XP/levels in 64-bit numbers so the later raise needs no save migration."
- `01-Game-Rules.md` line 17: "XP at cap remains visible as lifetime statistics but gives no extra combat levels."

Suggested fix: the one cheap step now is in the save format. Store XP earned at the cap in its own lifetime field, so either rule can be picked later. The question itself can wait for Arc Two planning.

Tyler (at Arc Two planning): Should XP earned while capped turn into levels when the cap rises?

### 8. Faction reputation has amounts but nothing grants it (data-mismatch, minor)

What is wrong: ch01 sets the reputation grants (main civic job 200, substantial chain 150, local contract 30, tabard capped per hour) and Exalted at 12000. No quest, contract, event or mission catalogue has a faction or reputation column. No chapter says which jobs count as "main civic" or "substantial", or states that credit follows the quest's region. Regional events give no standing. The pace to Exalted has never been modelled. This only affects cosmetic and charter rewards, because canon keeps reputation out of all story gates.

A smaller defect: the VENDOR22_MOUNT07 row asks for "Champion faction rank" without naming the faction, repeats the VENDOR_FAC07 role, and breaks VENDOR22's own rule that reputation changes the discount, not access. The elven flight path with no Champion gate is intended (items.csv calls the faction counter an alternate source).

Evidence:
- `01-Game-Rules.md` line 95: "Main civic jobs grant 200, substantial optional chains 150, local contracts 30."
- `data/factions.csv` FAC01: "Exalted": 12000.
- `data/local_contracts.csv` header: id, name, region, objective, quota, proof, reward_silver, repeat (no faction).
- `data/regional_event_contracts.csv` EVENT_R01 reward: currency, materials, class_xp, skill_xp only.
- `data/vendor_stock.csv` VENDOR22_MOUNT07: "matching riding license and Champion faction rank".

Suggested fix: state that credit follows the quest's region faction. Add faction and reputation amounts to main_quests, side_quests, local_contracts, regional_event_contracts and lake_city_missions. Decide whether regional events grant standing. Set a target hours-to-Exalted with the balance-economy skill. Name the faction on VENDOR22 or drop its Champion gate.

### 9. Most skill level-ups past about level 57 add nothing (build-plan, minor)

What is wrong: each skill has 69 rows that add 0.5% action speed, but skill plus tool speed is capped at 30%. With a tool that matches the skill's band, the cap is reached at about level 57, which is only about 20% of total skill XP. Skill speed alone reaches the cap at 86. After that, 29 of the 42 levels from 58 to 99 grant nothing. Many other rows above 57 repeat perks already unlocked. The real rewards in that range are the new material families at 61, 71, 81 and 91, and the cosmetic crest at 100. So high levels are not empty, but most single level-ups there are dead. The ~57 figure is a calculation from the data, untested.

Evidence:
- `data/skill_level_book.csv` SK01 rows: "action speed by 0.5 percentage points; combined skill/tool speed capped at 30%."
- `13-Remaining-Systems-and-Content-Rules.md` line 25: "2% per material band after the first, capped within the global 30%".
- `data/skill_level_book.csv` SK01_BOOK_57 cumulative_xp 132401 against SK01_BOOK_100 659340.
- `data/skill_level_book.csv` SK01 levels 55/65/75/85/95: "A missed tension release no longer makes the school flee" (repeated).
- `data/skill_mastery_rewards.csv`: all 17 rows "cosmetic only", repeat False.

Suggested fix: replace the speed rows above the cap and the duplicate rows with non-power perks: extra yield or rare-find chance, batch size, quality bands, or cosmetic milestones at 75 and 90. Or lower the speed per row so the cap lands near 95-100. Use the balance-economy skill. Untested numbers.

### 10. Achievements and collections have HUD tabs but no catalogue; ch13's optional activities are one sentence (gap-missing, minor)

What is wrong: the Feats, Mounts, Pets, Toy Box and Heirlooms tabs are marked layout only. Their only data sources are the 17 mastery crests, the 20 main quests and the special discoveries. No achievements, toy or heirloom file exists in `data/`. Ch13 names fishing contests, scenic races, target trials, cooking gatherings and relic displays as optional activities. No chapter or data file gives them rules, rewards or places. These are natural repeat activities for the cap and for alts.

Crest ownership is not a conflict. Each character earns the crest, because skill levels are personal, and the look it unlocks is account-wide (ch26 line 9). One sentence stating this split is enough.

Evidence:
- `data/existing_hud_tabs.csv` HUD_TAB_achievements_feats: implementation "layout".
- `data/existing_hud_tabs.csv` HUD_TAB_collections_toys: "Toy Box shows only authored reusable utility objects".
- `13-Remaining-Systems-and-Content-Rules.md` line 65: "Fishing contests, scenic races, target trials, cooking gatherings, relic displays".
- `data/skill_mastery_rewards.csv` claim: "Once per character at level one hundred in this skill".

Suggested fix: write a small achievements and titles catalogue (exploration, clears, rare creatures, faction ranks, housing, per-people and per-class completions). Specify 2-3 of the ch13 activities, or mark them post-release and hide the empty tabs. Add the one sentence on crest ownership.

### 11. Tier-10 upgrade tokens have no explicit source band for most encounters (data-mismatch, minor)

What is wrong: every loot row says "1 band upgrade-component choice token" with no band column. Only the dungeon variant records state a material tier. Equipment bands are not even 10-level steps (band 9 is equip level 85, band 10 is 100). So encounters whose level range crosses two bands have no clear token band: D12 at 90-96, W10 at 88-100 and the D15 base at 71-94. Tier 10 is still reachable through D15_RECLAIM and the BOSS_TOKEN_10 exchange at VENDOR19 and VENDOR23.

Evidence:
- `data/items.csv` BOSS_COMPONENT_10: "Any eligible local boss clear".
- `data/loot_tables.csv`: every row "1 band upgrade-component choice token", no band column.
- `data/dungeons.csv` D15_RECLAIM: "material_tier": 10.

Suggested fix: add an explicit token band (material tier) to each loot row, or copy it from the encounter or variant record. Do not use ceil(level/10), because it does not match the equip-level ladder.

### 12. Four origin "parents" have bios calling them an aunt, sibling or relative (data-mismatch, minor)

What is wrong: in `data/npcs.csv`, NPC252 Thaelor, NPC253 Bera, NPC256 Nemi and NPC257 Orun have the role "Origin parent at the woodland family homestead", and `opening_family_cast.csv` binds them as ROLE_PARENT_A. Their history text still calls them an older relative, an aunt, and two siblings. Nemi and Orun are also placed outside the homestead. Ilu and Yval ("household elder", "relative") are vaguer. Note: every origin, Asgardian included, does have a ch24 homecoming line (Orun's is on line 57).

Evidence:
- `data/opening_family_cast.csv` ORIGIN_ASGARDIAN_P1: "ROLE_PARENT_A,NPC257,Orun".
- `data/npcs.csv` NPC253 Bera Stonewake: "An aunt who keeps a surface workshop".
- `data/npcs.csv` NPC256 Nemi: "A sibling in a roadside diaspora household".
- `data/npcs.csv` NPC257 Orun: "A sibling among the lower settlements".

Suggested fix: rewrite those four history fields, and check Ilu and Yval, so they read as parents living at the woodland homestead. Update the matching npcs.json too.

### 13. Shop greetings are design notes, one shop shows the wrong item, and ch14's vendor count is off by one (data-mismatch, minor)

What is wrong: in `data/shop_experiences.csv`, 33 of 34 greetings are copies of the purpose note, written in the third person, not a spoken line. Only SHOP_VENDOR_FLIGHT_ELVEN has a real greeting. `ordinary_life` repeats one placeholder on 21 rows. SHOP_VENDOR11 sells wood but shows Ilyrith Ore as its example item. Ch14 says there are thirty-three vendors, but `vendors.csv` and `shop_experiences.csv` both have 34.

What is not wrong: shops not reacting to the finale or faction rank is intended. Ch29 line 15 asks for one acknowledgment after a repair, not greetings that recap the player saving the world. Do not add post-war greeting variants.

Evidence:
- `data/shop_experiences.csv` SHOP_VENDOR01 greeting: "Wants visitors to leave with enough food rather than an impressive receipt."
- `data/shop_experiences.csv` SHOP_VENDOR11: purpose "providing usable wood", example_item M_MINING_05.
- `data/items.csv` M_MINING_05: "Ilyrith Ore,ore".
- `14-Vendors-Factions-and-Services.md` line 3: "Thirty-three vendor services have explicit actors".

Suggested fix: write one short spoken greeting per vendor. Set VENDOR11's example item to M_WOODCUTTING_05 (Veshura timber). Change the ch14 count to 34, or remove one vendor row.

---

## Coverage note

Read in data/: skill_mastery_rewards, shop_experiences, origins, opening_family_cast, opening_family_roles, opening_dialogue_states, npcs (family and post-war states), quest_branches, side_quests, main_quests, main_quest_stages, side_conversations, main_conversations, dialogue_lines, local_contracts, regional_event_contracts, wilderness_bosses, dungeons (with variants), creatures at level 90+, loot_tables, items (tier 10, mastery, boss components), upgrade_recipes, rarity_rules, vendors, vendor_stock (mounts), factions, faction_rewards, class_trainers, peoples, skill_level_book (SK01, SK07, SK12), existing_hud_tabs, special_discoveries, cinematic_scenes and shots for SC15, world_level_policy.

Chapters read: 01, 03, 08 (MQ14-15, S35, S70-S75), 13, 14, 23 (finale and homecoming), 24, 26, 32 (MQ07 and family), 42 line 13, and all of 43. Sources read: Campaign-Player-Review-and-Interview (round three), Final-Chapter-Eighty-to-One-Hundred, Arc-One-Story-Recommendation, Story-Draft-Locks, Four-Ending-Options, plus search hits in the other sources.

Checked against OPEN-QUESTIONS 1-46 and the DECISION-LOG. OQ3 (shared-world ending) and OQ42 (homestead as farm) are already known and were not raised again. Ch42 and ch43 do not mention the level-cap raise; it exists only in the DECISION-LOG (2026-10-19) and OPEN-QUESTIONS line 5.

Not covered: PvP "marked conflict areas" (no data found), and housing and player-founded factions as endgame activities (only skimmed). The skill speed-cap level (~57) is a calculation that assumes the tool band matches the skill band. Nothing was run in the engine.
