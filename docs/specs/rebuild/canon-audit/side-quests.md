# Canon audit: side quests

Area: side quests (S01-S93), their conversations, givers, placement, rewards, plus the side content around them: local contracts, regional events, ambient exchanges, companions, special discoveries and the lake-city missions (NQ01-03).

Canon is `docs/review/full-game-design/` (chapters 00-60, `sources/` files dated 2026-10-16 or later, and `data/`). Paths below are relative to that folder unless they start with `studio/`, `docs/` or `game/`.

Every finding was checked against canon a second time. Where the check found the first claim was too strong, the text below gives the corrected version. Open questions 39 (Gale and Pellow givers) and 41 (S31) are already logged and are not repeated. Nothing was edited during this audit.

Severity counts: 0 critical, 3 major, 22 minor.

---

## Major

### 1. Side quests have no story gates, no stage IDs and no target objects
Type: build plan. Severity: major.

What is wrong: Main quests and the lake-city missions have stage tables. Side quests do not. In `data/side_quests.csv` the prerequisite column only links to the previous side quest. Quests whose premise depends on a story event have no flag for it: S23 (rescued workers), S32 (after outlet safety), S53 and S67 (after evacuation), S73 (return after victory), S74 (postwar). Level bands cannot stand in for the flag, because chapter 08 says bands are not gates. The only gate is the generic line "Local discovery and quest prerequisites met" in `side_conversations`. It never names a flag ID. Every side-quest row in `quest_recovery_contracts` has empty stage IDs, while main quests have 140. Only 32 of 93 side quests have an interactable row. Only 35 have a "When" window, so 58 have no timing data at all. The lake-city NQ rows already show the right shape: stage IDs, anchor, completion event and an explicit main-quest gate.

Evidence:
- `08-Campaign-and-Side-Quests.md` line 1013: "level bands are pacing targets, not hard road gates"
- `08-Campaign-and-Side-Quests.md` line 847 (S73): "Return after victory."
- `data/quest_recovery_contracts.csv` S73_STATE_OFFER: stage_ids "[]"
- `data/side_quests.csv` S73: prerequisite empty, levels [100, 100]
- `data/quest_placement_bindings.csv`: S35, S36, S37, S55 anchored at P14, the concealed lake city

Suggested fix: Add a `side_quest_stages` table in the same shape as `main_quest_stages` (stage ID, objective, anchor, completion event). Add a `story_flag_prerequisite` column to `side_quests` (S23 needs the crew-rescue flag, S32 the MQ08 outlet stage, S35 the MQ09 discovery flag, S73 and S74 need MQ20 complete). Port the "When" windows from `opening_side_details` into it. Give every inspect or compare stage an interactable row. Do the levels 1-40 quests first; the rest can wait for Tyler under rule 7.

### 2. Eight of nine companions have no acquisition quest
Type: missing content. Severity: major.

What is wrong: COMP01-COMP08 in `data/companions.csv` all say they come from an "optional care/service chain", but no such chain exists. Only COMP09 (Lilt) points at a real record, DISC_LILT. `special_discoveries.csv` has only three records. The talking companions (Mira Venn, Tovren, Selli) need a "named consent/service story", and none is written. Mossfoot and Pip could also be read as obtainable through the 0.05% common roll, so the route is ambiguous. Chapter 54's beta gate says companions must work, so this blocks the build plan. Inside levels 1-40 the urgent ones are Mossfoot (R01, after the S12 garden boundary story) and Mira Venn (R03).

Evidence:
- `data/companions.csv` COMP01-COMP08 unlocked_by: "Optional care/service chain; never mandatory for main story"
- `data/companion_acquisition_rules.csv` COMP_RULE_TALKING: "Their named consent/service story"
- `data/companions.csv` COMP01: "a separate care chain follows the garden boundary story"
- `data/special_discoveries.csv` DISC_KEEPER: "not automatic capture of S11's animal"

Suggested fix: Write a short DISC-style record for each of the eight (giver, region, level, steps, prerequisite) in the DISC_LILT format, then point `unlocked_by` at those IDs. Mossfoot follows S12. Mira follows the end of MQ08. Tovren follows MQ14. Selli belongs in R05. For Glasswing, S65 is only a guess (its hunter is a person, not an animal); ISLAND_27 "Glasswing Rest" is an equally good hook. Also state whether the common roll is a second route for Mossfoot and Pip.

### 3. About 20 to 25 side quests need speaking roles that have no NPC record
Type: missing content. Severity: major.

What is wrong: Each side quest has one giver. `side_conversations` gives each quest only an offer, a completion and a repeat line, with no stage dialogue. Many stages need other people who have no record in `npcs.csv`: the three borrowers in S01, the herder in S76, the gardener in S11 and S12, the accuser in S15, the recipients in S17, S19 and S66, the families in S21, S41, S48 and S64, S22's living relative, the organisers in S29 and S43, S65's injured hunter, S71's excluded delegate, S80's dockworker, and the "local public work contact" that every regional event EVENT_R01-R09 starts from. `opening_side_details` gives the opening quests a one-line character direction but no IDs or lines. Some can reuse existing NPCs: S78's former worker line is already spoken by Ketta in OPN11, S82's keeper is plausibly Pellow, and S09's second fisher could be Hal.

Evidence:
- `08-Campaign-and-Side-Quests.md` line 271: "Ask three nearby borrowers about the kettle."
- `08-Campaign-and-Side-Quests.md` lines 867-869 (S76): "Follow the herder's tracks."
- `data/regional_event_contracts.csv` trigger: "Player accepts at local public work contact"

Suggested fix: Add a minor-cast table with ID, quest, stage, role, people, region and whether the role is generic or named. Give each role at least one progress line. Use the table to size the character model and look-approval workload before rebuild step 6 (Story and NPCs). Many roles can be generic walk-ons; they do not all need full biographies.

---

## Minor

### 4. S25 "The Camp Above the Mist" is given by Bartle before the player meets him
Type: plot hole. Severity: minor.

What is wrong: S25 is set on the first-day forest walk, before the first clash, at levels 1-5. Its giver and offer speaker is Bartle (NPC001). The player only meets Bartle at MQ02, around levels 5-10, after the clash. Chapter 08 lists the prerequisite as "local discovery", which points to a self-found detour. The v4.3 generator already solved this quietly the other way: it gates S25 on `bartle_met` and moves it to the road. That contradicts chapter 32 line 68, which puts S25 just past the homestead gate. The generator note cites an open question that was never written. `docs/specs/build-1-40/scout-maps.json` also asked for that entry, and it was never added. This matters now because the homestead and forest are being rebuilt.

Evidence:
- `data/side_quests.csv` S25: "S25,The Camp Above the Mist,R01,NPC001,,"[1, 5]""
- `32-Opening-Campaign-Continuity.md` line 435: "When: Before the first clash. Level 1–5."
- `32-Opening-Campaign-Continuity.md` line 76: "Around levels 5–10, the player meets Bartle"
- `data/side_conversations.json` DIA_S25: "speaker": "NPC001"
- `game/tools/campaign/gen_side_stages.py` lines 352-360 and 480: gate on `bartle_met`, site SITE_OPEN_ROAD

Suggested fix: Make S25 a self-found discovery in the first-day forest. The offer line becomes a player thought (as OPN03 already does), or moves to a sibling at the gate. Update DIA_S25's speaker and the generator gate. Add the question to `OPEN-QUESTIONS.md`.

Question for Tyler: Should the old camp above the mist be found on your own, or hinted by your brother or sister before you leave?

### 5. The starting homestead has no optional tasks, and the livestock exception points at nothing
Type: missing content. Severity: minor.

What is wrong: Most of this is already planned. The family-member guide is decided (DECISION-LOG 2026-10-27) and is rebuild step 4. The Velluun Fleece item record is a known to-do in OQ44. What is still open is narrow. OQ42 makes the livestock interactable only "if a quest uses them", but no opening scene (OPN01, OPN02) and no side quest uses them. Nothing says whether the guide's first lessons, such as the optional gathering chapter 32 allows and the click-to-interact card, happen as optional homestead tasks. Any such task must stay optional and penalty-free, because chapter 32 rules out a farming simulation and "a procession of tutorials".

Evidence:
- `32-Opening-Campaign-Continuity.md` line 66: "optional gathering is a choice."
- `OPEN-QUESTIONS.md` line 68 (OQ42): "not interactable unless a quest uses them"
- `docs/specs/rebuild/tyler-feedback.md`: "there needs to be a guide from the start"
- `data/care_jobs.csv`: only CARE_BREED_BRUSH and CARE_BREED_NEWT

Suggested fix: Offer two or three optional homestead micro-tasks from a sibling or parent, such as shearing one Velluun, gathering kindling for the trip, or fetching water for breakfast. They double as the guide's first lessons and carry no penalty if skipped. Fold this into the step-4 guide design and the OQ42/OQ44 follow-ups.

Question for Tyler: Do you want a few optional chores at the homestead that teach the controls, or should the farm stay scenery?

### 6. S27 and S78 pay twice for the same marker, and S27's steps are corrupted
Type: contradiction. Severity: minor.

What is wrong: Chapter 32 says S27 and S78 are not two copies of the same token retrieval. Yet both reward the same item, the former worker's personal marker (asset OP_OBJ08). Both list Ketta (NPC003) as giver, although chapter 32 names the former worker as the person who claims and identifies it. Two canon texts also disagree on the site: the 2026-10-16 opening source calls S27's site "a separate old site", while chapter 32 says they "share one quarry visit". Chapter 32's S27 step list (lines 459-462) has two steps numbered 2, and its last two steps were pasted from S77 (theft camp, load and route record). C03 Quarry Boundary is a repeatable contract by design and is not part of this problem.

Evidence:
- `32-Opening-Campaign-Continuity.md` line 114: "they are not two copies of the same token retrieval"
- `32-Opening-Campaign-Continuity.md` line 517: "Return the work crate and the S27 marker"
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 99: "a separate old site"
- `data/side_quests.csv` S27 and S78: giver NPC003, region R02

Suggested fix: Pick one site model. Either S27 is its own small workface, or it is the personal-history half of the S78/D01 visit, where S78 pays for the work crate and S27 pays for the marker. Make the former worker the giver of S27. Rewrite S27's steps in chapter 32.

### 7. S26 return line names Old Tobin at Dena's inn
Type: contradiction. Severity: minor.

What is wrong: S26 is given by Dena Marr at Old Crown Ford (R01, levels 5-17). Its return line mentions Tobin. Old Tobin is the R03 Confluence barkeep, met around level 40, and canon says not to merge the two. The line is left over from an old generator draft where Old Tobin gave this quest. If the generator runs again, the bad line comes back.

Evidence:
- `15-Quest-Conversations-and-Ambient-Life.md` line 215: "Tobin would never forgive a completely solved mystery."
- `32-Opening-Campaign-Continuity.md` line 23: "Do not merge them."
- `data/side_quests.csv` S26: giver NPC323 Dena Marr, R01
- `build_campaign.py` line 77 and `build_dialogue.py` line 36: still carry the Old Tobin version

Suggested fix: Replace "Tobin" with an Old Crown Ford regular or "the regulars" in chapter 15, `side_conversations.csv` and `.json`, and in both generator scripts. The Tobin mention in S55 (R04, levels 45-56) is fine.

### 8. Three side-quest lines are spoken by the giver about the giver in third person
Type: data mismatch. Severity: minor.

What is wrong: In `side_conversations` the speaker is the giver, but three scripts talk about that person as someone else. S05's speaker is Ketta, one of the two smiths, and her offer says "Ketta says". S16's speaker is Osk, the accused worker who receives the apology, and his line says "He can accept the apology". S24's speaker is Mila, a rescued worker, and her line says "They have picked the work." OPN11 is not a defect: its `cast` field is not a speaker list.

Evidence:
- `15-Quest-Conversations-and-Ambient-Life.md` line 43: "Ketta says the fitting is wrong."
- `15-Quest-Conversations-and-Ambient-Life.md` line 135: "He can accept the apology or not."
- `15-Quest-Conversations-and-Ambient-Life.md` line 195: "They have picked the work."
- `data/side_quests.csv`: S05 giver NPC003, S16 giver NPC207, S24 giver NPC205

Suggested fix: Either change the speaker to a third party (a neutral villager for S05, whoever brokered the job for S16, Nell for S24), or rewrite the lines in first person. Change chapter 15, `side_conversations.csv/json` and `build_dialogue.py` together.

### 9. Every R01 and R02 side quest sits on one regional point; no file gives giver or objective locations
Type: build plan. Severity: minor.

What is wrong: `quest_placement_bindings.csv` places each side quest only at its region anchor. R01's anchor (-1496/904) is the same point the homestead site was built from. The rows do say objectives follow the quest destination, so this is not a bug that piles quests at the front door. But no file in canon gives per-quest coordinates for the giver or the objective. Old Crown Ford quests (S05, S06, S07, S26) link to P01 only through the giver's role text. The quarry quests S27 and S78 have no link to the D01 entrance. A quest runner would have to guess locations from prose.

Evidence:
- `data/quest_placement_bindings.csv` line 122: "S01,R01,-1496,-14.33,904,local side-adventure circuit"
- `data/opening_build_sites.csv` SITE_OPEN_HOME: "x": -1496, "z": 904
- `data/placements.csv` P01: "Old Crown Ford,-1040,-39.2,1260"

Suggested fix: Before rebuild step 5 (paths and towns), add a giver placement (settlement or placement ID) and an objective site to each side-quest binding: P01 for town quests, the D01 entrance for S27 and S78, P15 or P14 for Stillwater.

### 10. S28 "A Lamp Left Burning" is tied to Nell's mother in data and opens before the rescue
Type: plot hole. Severity: minor.

What is wrong: The 2026-10-16 source already settles that S28 is about a separate family keeping a memorial linked to the ruined human kingdom. Two data points disagree. First, `quest_interactables.csv` names Eris, Nell's mother, as keeper of the S28 Family Lamp, which blends it with Eris's return lantern for Nell (paid off in MQ05/MQ06). Second, the same source puts S28 among the follow-ups after the rescue (levels 24-31), but chapter 32 and `side_quests.csv` give it levels 10-24. The keeper herself is unnamed. S73's "those already established as lost" does have a referent in canon, so that part is fine.

Evidence:
- `data/quest_interactables.csv` line 15: "OBJ_LAMP,Family Lamp,S28,Eris"
- `32-Opening-Campaign-Continuity.md` line 21: "Eris keeps a place and a return lantern for her"
- `32-Opening-Campaign-Continuity.md` line 465: "Quiet interval after rescue or later return. Level 10–24."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 119: "someone maintaining a family memorial"

Suggested fix: Give S28 its own named keeper NPC (Elda can stay as the giver who points you there). Move the custodian field off Eris and fix `build_asset_plan.py` line 46. Change the band to about 24-31, or keep the low floor only if the quest stays locked until MQ05 is complete.

Question for Tyler: Should "A Lamp Left Burning" stay a different family's memorial, or become Nell's mother's lantern after the rescue?

### 11. Opening "When" windows point away from their own level bands (S08, S16, S28)
Type: contradiction. Severity: minor.

What is wrong: Bands are soft pacing targets, so no quest is blocked. But three windows describe moments that sit outside their band. S08 says "Gathering or later shared supper" with band 31-40; the gathering is MQ03 at 10-17. S16 says "or after road opens" with band 10-24; the road opens at MQ07 (38-40). S28 says "after rescue" with band 10-24; the rescue is MQ05 (24-31). Each window also gives an in-band option, so this is an authoring slip, repeated in `side_quests.csv` and `opening_side_details.csv`.

Evidence:
- `32-Opening-Campaign-Continuity.md` line 265: "Gathering or later shared supper. Level 31–40."
- `32-Opening-Campaign-Continuity.md` line 345: "Safe preparation interval or after road opens. Level 10–24."
- `08-Campaign-and-Side-Quests.md` line 59: "MQ05 ... Level 24–31, R02."

Suggested fix: S08: say "later shared supper" only, or widen the band to 10-40. S16: drop "or after road opens", or widen to 10-40. S28: see finding 10. Make the same change in both CSVs and set matching prerequisite flags.

### 12. Pellow's "first meeting" line only works at Stillwater, but players meet him first at the ford
Type: plot hole. Severity: minor. Adds to open question 39.

What is wrong: Canon allows Pellow at the ford as a visiting dry-goods trader, and MQ09's invitation works for someone the player already knows. The gap is in dialogue. Chapter 06 gives Pellow a "first meeting" line that assumes the player is standing in the lake city. In the data, the first meeting is S09 at levels 10-17 in R01, and the S09 offer has no introduction at all.

Evidence:
- `06-Peoples-NPCs-and-Dialogue.md` line 179: "The lake is the roof. People always look surprised by that."
- `data/side_quests.csv` S09: giver NPC015, R01, levels 10-17
- `32-Opening-Campaign-Continuity.md` line 277: "The fish-folk visitor knows the animal"
- `OPEN-QUESTIONS.md` line 63 (OQ39)

Suggested fix: Relabel the chapter 06 line as his MQ09 arrival line and give DIA_S09 a short trader introduction. If Tyler answers OQ39 by keeping Pellow out of the ford, make the S09/S10 visitor a minor trader instead. Fold this into OQ39 rather than opening a new question.

### 13. Old creature names are still in side-quest text (Mauler, Bracken-Tusks, brushrunners, newts)
Type: data mismatch. Severity: minor.

What is wrong: Chapter 33 renamed Quarry Mauler to Khorvask and Bracken-Tusk to Tervuun, and says new dialogue and displays use the new names. Old names remain in canon prose and data. Chapter 08 line 888 and chapter 32 line 520 say "Mauler". Chapter 32 line 118 says "The Mauler's defeat" two lines after line 116 says "Khorvask". Chapter 32 line 527 says "Bracken-Tusks". The data repeats them in `side_quests`, `opening_side_details` (S78, S79), `opening_scenes.json` line 188 and `world_visual_atlas.json`. Chapter 24 line 65 mixes "Ruvashi" with "brushrunners" and "newts". The generator scripts (`build_campaign.py`, `build_opening_continuity.py`, `build_people.py`, `build_spaces.py`, `build_encounters.py`) still produce the old names.

Evidence:
- `08-Campaign-and-Side-Quests.md` line 888: "Overcome its dangerous occupants and Mauler."
- `32-Opening-Campaign-Continuity.md` line 527: "introduces Bracken-Tusks territory"
- `24-Conversation-State-and-Care.md` line 65: "Beastkeeping eleven for brushrunners or twenty-one for newts"
- `data/native_creature_names.csv` NAME_CR003: "Khorvask,Quarry Mauler"

Suggested fix: Replace the display strings with Khorvask, Tervuun, Ruvashi and Ilurin in the chapters, data and generator scripts. Leave the `former_draft_label` fields and the old `sources/` snapshots alone; they are history on purpose.

### 14. Tame and wild Ruvashi share one creature record
Type: data gap. Severity: minor.

What is wrong: This is not a design conflict. Canon already separates domestic Ruvashi (care jobs, DISC_KEEPER, Mossfoot) from the territorial ones (the D13 brood-chamber variant and the roadside encounter variant). Tyler's 2026-10-27 decision gives the tame kind bigger, shaggier wild cousins. But `creatures.csv` still has one CR001 record, and nothing records the wild-cousin look or says which record is which. Canon never says S11's young scavenger is a Ruvashi, so do not assume it.

Evidence:
- `studio/DECISION-LOG.md` line 33: "tame Ruvashi (canon CR001, the garden-raised kind)"
- `data/creatures.csv` CR001: "Raised tail and a short bark before defending its nest."
- `data/dungeons.csv` D13 boss_name: "Rootwarden Ruvashi"

Suggested fix: When the farm animals go into canon with the OQ44 Velluun records, add a domestic-variant record for the farm Ruvashi and mark CR001 and the D13 boss as the wild cousin's look. Default name: "Ruvashi (wild)".

Question for Tyler: Should the wild forest Ruvashi and the D13 boss get their own name, or stay "Ruvashi"?

### 15. The homecoming states optional side-quest results as fact and never visits the family
Type: plot hole. Severity: minor.

What is wrong: MQ07 is fine; it already says missing side quests do not erase the victory. Three smaller gaps remain. (a) The chapter 23 homecoming states the results of optional S34 (Maren's living address) and S72 (Hesta's room) as fact, with no flag or fallback. (b) Chapter 24 writes family homecoming lines, but chapters 23, 15 and 30 stage the homecoming only at P01 with Nell. No scene puts the player back at the homestead, so those family lines have nowhere to play. (c) The parent's request for a letter on reaching town has no follow-up anywhere.

Evidence:
- `23-Reveals-and-Finale-Script.md` line 149: "Maren has a living address on her map."
- `30-Cinematic-Blocking-and-Playable-Scenes.md` line 123: "MQ20; P01 homecoming."
- `24-Conversation-State-and-Care.md` line 44: "The origin contact notices the same carried choice at homecoming"
- `32-Opening-Campaign-Continuity.md` line 64: "the other asks for a letter on reaching town"

Suggested fix: Gate each homecoming detail on its side-quest flag and write neutral fallbacks. Add an optional homestead visit after MQ20 that uses chapter 24's existing lines. Optionally add a tiny "letter home" beat in Old Crown Ford (mail costs 10 copper per chapter 13).

Question for Tyler: After the final battle, should there be an optional trip home to your family?

### 16. Local contracts lost their source detail, and the two repeatable catalogs pay on different scales
Type: data mismatch. Severity: minor.

What is wrong: The source table for the 12 local contracts gives each one a level window, a job and its own recurrence rule. `data/local_contracts.csv` dropped all of it. Every row has the same generic objective sentence, there is no window, giver or board, and the quota just alternates 4 and 6, although the source says its numbers are not kill quotas. Lost rules include C04's "not Iven's guilt being rediscovered". As a separate tuning note, contracts pay 24-68 silver every 30 minutes while regional events pay 125-2,450 copper every 20 minutes, so EVENT_R01 pays about 1/19 of C01. The source marks these numbers as untested placeholders, and regional events are a separate non-combat system, so they should not be merged.

Evidence:
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md` line 84: "C01 Caravan Margin | 5–12"
- `data/local_contracts.csv` C01: "Defeat the specifically reported dangerous animals"
- `data/local_contracts.csv` repeat: "New incident and location after thirty active minutes"
- `data/regional_event_contracts.csv` EVENT_R01: "currency_copper: 125"

Suggested fix: Rebuild `local_contracts.csv` from the source table with window, job, recurrence rule and giver or board. Gate C04 to open after MQ06 (the Iven story). Record one reference pay curve for "local work" when economy tuning happens.

### 17. Every side quest pays the same template; the keepsake clause is never used and level-100 quests pay no XP
Type: player experience. Severity: minor.

What is wrong: All 93 side quests share one reward string: 0.18 of a level in class XP, 15 + 2 x level silver and three local common materials. Its "keepsake where explicitly stated" clause never fires, because no quest states one. The postwar quests S73-S75 are at level 100, so "no grant past cap" gives them no XP; their only reward is silver. The lake-city missions NQ01-03 pay 1,800-3,200 copper and no XP, while an ordinary side quest at the same level pays about 14,500 copper. Not problems: S57's treasure comes through D09's loot, and S52 and S18 deliberately give no object.

Evidence:
- `data/side_quests.csv` reward (all 93): "meaningful personal keepsake where explicitly stated"
- `data/side_quests.csv` S73-S75: levels [100, 100], class XP "no grant past cap"
- `data/lake_city_missions.csv` NQ01 reward: "copper: 1800, class_xp: 0"

Suggested fix: Drop the unused keepsake clause or point it at named quests. Give S73-S75 a non-XP reward such as a title or cosmetic. State why NQ missions pay less, or put them on the side-quest silver formula.

Question for Tyler: Should story side quests sometimes give a keepsake, cosmetic or title instead of the flat reward?

### 18. No side quest covers levels 25-30, and R02 has only five
Type: player experience. Severity: minor.

What is wrong: No side quest band reaches inside levels 25-30: S06 and S28 end at 24, S04 starts at 31. That stretch is MQ05 (24-31), which grants 65% of the XP needed. The other 2.4 levels come from the R02 contracts C03 and C04, D02's optional hall and open-world combat. Part of this is on purpose, since optional work must not delay a rescue. Still, it is the longest gap below level 40, and R02 (levels 14-40) has five side quests against R01's 33. At the other end, eight side quests overlap MQ07 and seven overlap MQ15, so players may arrive over-levelled.

Evidence:
- `20-World-Activities-and-Pacing.md` line 47: "Main arc XP budgets 65% of its recommended interval"
- `08-Campaign-and-Side-Quests.md` line 1013: "never delays a known rescue or active evacuation"
- `data/side_quests.csv`: no row with a band inside 25-30

Suggested fix: Once MQ05's rescue stage is done, open one or two post-rescue R02 jobs inside 28-31, or widen S04 or S80 to start at 28. Check with the chapter 20 three-route economy test before moving anything else.

### 19. Ambient exchanges have no story gates, so later-story lines can play early
Type: data mismatch. Severity: minor.

What is wrong: The only condition on each ambient exchange is that both speakers are present and the cooldown has passed. AMB10-AMB14 refer to the results of MQ17, S68, S42, the postwar state and S34, so they can play before those events. Example: Maren says she is making room for living addresses before S34 is done. Separately, AMB08 and AMB12 pair NPCs from different home regions. Canon says missing actors suppress the exchange, so these may never fire unless a location is given. All of this is above level 40.

Evidence:
- `data/ambient_exchanges.csv` AMB13 condition: "Both speakers present; no higher-priority conversation"
- `data/ambient_exchanges.csv` AMB14: "Put it on the map. I am making room for those."
- `data/npcs.csv` NPC019 postwar_state: "No active retreat."

Suggested fix: Add `required_flags` and `location` columns: AMB10 needs MQ17, AMB11 needs S68, AMB12 needs S42 (and fits at the Asgard meeting), AMB13 needs MQ20, AMB14 needs S34.

### 20. The homestead family has no spoken lines and few places have paired ambient talk
Type: missing content. Severity: minor.

What is wrong: Ambient life has three layers: 14 paired exchanges, 99 single-NPC ambient lines and a daily routine for each of the 11 regions. So most places have something. But the homestead family (NPC251-257 and the NPC_ORIGIN actors) has no rows in `dialogue_lines.csv` and no exchanges. Chapter 32 treats their spoken lines as unwritten detail. Canon already says more barks are still to be written, so this is known future work, but the homestead is being built now.

Evidence:
- `15-Quest-Conversations-and-Ambient-Life.md` line 7: "fourteen ambient exchanges follow"
- `20-World-Activities-and-Pacing.md` line 59: "same research and everyday-life attention for every place"
- `data/ambient_exchanges.csv`: AMB01-AMB14 only

Suggested fix: Write homestead family lines now (first meeting, packing, return visits). Before step 6, add a few paired exchanges per settlement using the routines in `regional_content_contracts.csv`.

Question for Tyler: How chatty should the family and townsfolk be: a couple of overheard lines per visit, or barely any?

### 21. Corin gives "The Empty Throne" (S56) with no stated motive and lines out of his voice
Type: contradiction. Severity: minor.

What is wrong: Corin wants a crown he can control. S56 debunks a different, failed claimant's court, which canon already says, so there is no direct clash. But nothing says why Corin wants that claim examined, and his offer and return lines sound neutral or anti-crown. He also lives in R03, while S56 is in R06, with no reason given for him being there.

Evidence:
- `data/npcs.csv` NPC020: "increasingly through a crown he imagines he can control"
- `15-Quest-Conversations-and-Ambient-Life.md` line 451: "I would like it read before it becomes an army."
- `08-Campaign-and-Side-Quests.md` line 713: "Show why a paper does not grant a throne."
- `sources/2026-10-16-Quest-Order-Forty-to-Eighty.md` line 100: S56 is a later claimant's failed court

Suggested fix: Keep Corin and rewrite the offer and return so he wants a rival's claim buried or studied, letting the player see the parallel to his own. Or give S56 to an R06 local.

Question for Tyler: Should Corin give "The Empty Throne" for his own ends, or should someone who opposes any crown give it?

### 22. Lilt's discovery step mentions the S86 rescue even if the player skipped it
Type: data mismatch. Severity: minor.

What is wrong: Canon agrees in four places that Lilt is a separate volunteer, not the unit rescued in S86. The problem is the wording of DISC_LILT step 4. It names "the rescued S86 unit", but S86 is not a prerequisite (only MQ12 is). A player who skipped S86 hears about a rescue they never did.

Evidence:
- `data/special_discoveries.csv` DISC_LILT: "rather than ownership of the rescued S86 unit"
- `data/companions.csv` COMP09: "distinct from rescued S86 unit"
- `data/special_discoveries.csv` DISC_LILT prerequisite: "MQ12"

Suggested fix: Reword step 4 to "Accept Lilt as a partner in Mother's network, not as owned property." Show the S86 contrast only if S86 is complete. Change the `.json` copy and `world_visual_atlas.json` too.

### 23. The lake-city missions have no northern giver, and NQ02's entry text is copied from NQ03
Type: data mismatch. Severity: minor.

What is wrong: Chapter 47 says northern conversations come from local quaykeepers, and southern hosts only send letters. The NQ rows follow this in their stages, but `host_contact` names Pellow and Ooli (both Stillwater), and the local quaykeeper has no NPC ID. So NQ01-03 have no in-world giver in Neravel. NQ02's entry text also says "NQ03 additionally follows MQ15", which belongs only to NQ03.

Evidence:
- `47-Fishfolk-Hidden-Lake-Cities.md` line 11: "Southern hosts can provide letters; they do not appear in two cities"
- `data/lake_city_missions.csv` NQ01 host_contact: "NPC015"
- `data/lake_city_missions.csv` NQ02 entry: "NQ03 additionally follows MQ15"

Suggested fix: Add a named Neravel quaykeeper NPC. Split the field into `local_giver` and `letter_contact`. Fix NQ02's entry text.

### 24. Most combat side quests end with "recover the marked goods", and a few NPCs give most quests
Type: player experience. Severity: minor.

What is wrong: Ten of the eighteen combat quests (S76-S93) end by getting back marked goods or animals. The other eight already vary (hunts, a timed defence, protection, exploration). Many quiet quests use a "compare" step (S01, S07, S09, S13, S19, S21, S35, S37, S40, S45, S47, S51, S55, S61, S64, S69, S70). Givers are bunched: Elda gives 7, Pellow 6, and Vesk gives 5 of 6 R08 quests plus S89. Six named story NPCs give none: Reeve Calloway, Wenna, Old Tobin, Sera, Elder Skarra and Gorrum.

Evidence:
- `08-Campaign-and-Side-Quests.md` line 873: "Recover the marked sack and see the path used."
- `08-Campaign-and-Side-Quests.md` line 945: "Optionally recover marked wages from the armed camp."
- `data/side_quests.csv`: S51, S52, S57, S64, S65, S89 all giver NPC024 Vesk

Suggested fix: Change the ending of a few recovery quests to an escort, tracking hunt or puzzle. Cut some "compare" steps. Give the Confluence witnesses, Skarra and Gorrum one follow-up each, taking load off Vesk and Pellow.

### 25. S53 and S67 are near-duplicates
Type: missing content. Severity: minor.

What is wrong: Both are R09 quests from Mazka with no prerequisite and the same loop: assess a safe area after the ash evacuation, fetch one named possession, hand it over. S67 only changes the recipient. They also share the same placement anchor, and the only possession interactable is tied to S53. Both are above level 40.

Evidence:
- `08-Campaign-and-Side-Quests.md` line 687: "After evacuation, assess a safe return route."
- `08-Campaign-and-Side-Quests.md` line 799: "After the ash evacuation, assess a reachable area."
- `data/side_quests.csv` S53 and S67: giver NPC026 Mazka, R09

Suggested fix: Give S67 a different giver and verb, such as helping a resident build their new home (crafting or placement), or chain it after S54 as a follow-up.

### 26. S68's "chief" is never named as Gorrum
Type: naming gap. Severity: minor.

What is wrong: S68 and Rusk's lines speak of "the chief", and the NPC links clearly mean Gorrum (Rusk enforces Gorrum's promises and Gorrum signs). But Gorrum's role says "War leader", never chief. The Arc One source also lists an unnamed "Orc chief", so a reader could take the chief to be someone else. The quest still plays, because the player confronts Rusk.

Evidence:
- `15-Quest-Conversations-and-Ambient-Life.md` line 547: "The chief promised a reserve."
- `06-Peoples-NPCs-and-Dialogue.md` line 362: "Turn his chief's public promises into food"
- `data/npcs.csv` R09: Mazka, Gorrum and Rusk only

Suggested fix: Add "chief" to Gorrum's role, for example "War chief and force-first rival", or name Gorrum in S68 and Rusk's lines.

Question for Tyler: Is the orc chief who promised the food reserve Gorrum, or a separate leader?

---

## Coverage note

Read in full: chapter 08 (all 20 main quest cards, S01-S93 and the persistence notes), chapter 15 (all 93 offer and return lines, main scenes, the 14 ambient exchanges), chapter 20, chapter 24, and chapter 32 lines 1-549 (opening continuity, S01-S30 and S76-S80 detail records).

Data read in full or row by row with scripts: side_quests, side_conversations (giver against speaker), npcs (all 108), regions, local_contracts, ambient_exchanges, special_discoveries, care_jobs, quest_branches, zone_content_additions, lake_city_missions, companions, companion_acquisition_rules, wilderness_bosses, creatures (levels and regions), dungeons (bosses, bands), quest_interactables, quest_placement_bindings (side rows), opening_build_sites, main_quests (levels, XP, floors), regional_event_contracts.

Also checked: OPEN-QUESTIONS 1-46, DECISION-LOG (2026-10-19 to 2026-10-27), and the rebuild specs (START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW, tyler-feedback).

Skimmed or searched only: chapter 06 (Gale, Nell, Pellow, Corin profiles), chapter 23 homecoming, chapter 30 homecoming staging, chapter 33 renames, chapter 47 line 11, chapter 55 rewards, chapter 59 counts, the 2026-10-16 Side-Quest-Refinement-Audit and Dungeons-Bosses-and-Local-Work sources, quest_recovery_contracts (S rows), opening_scenes and opening_side_details windows, lake_city_dialogue, and the first row of regional_content_contracts.

Not reviewed: riding_quests (mounts), cinematic data, main-quest stage internals, and sources older than or unrelated to side content.

Known open questions 39 and 41 are not repeated. Finding 12 adds new evidence to OQ39. No canon file was edited.
