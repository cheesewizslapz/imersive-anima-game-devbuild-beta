# Canon audit: extra source-decision fidelity

Area: whether the 2026-10-16 source decisions and Tyler's later decisions reached the chapters and data files intact.
Date: 2026-10-28. Read-only audit. No file was edited and no game build was run.
Paths are relative to `docs/review/full-game-design/` unless they start with `studio/`, `docs/` or `OPEN-QUESTIONS.md`.

Severity count: 0 critical, 1 major, 15 minor.

---

## Major

### 1. Urgent story beats are marked "local safe pause" in the data
Type: data-mismatch. Severity: major. Tyler needed: no.

What is wrong:
In `data/main_quest_stages.csv`, the urgency flag follows stage position, not the story. Only stages 03-05 of MQ05, MQ06, MQ17, MQ18 and MQ20 are marked continuous. Every other stage is "local safe pause".
That clashes with dated canon in two places.
- The finale. MQ20_01 (the prison fails) and MQ20_02 (fight the escaped Ashkarath) are safe pauses. Canon says the finale runs without a break once it starts.
- Nell's rescue. MQ05_02 (hostile passages on the way to Nell) is a safe pause. Canon says finding, reaching and freeing the crew is one continuous job.
MQ20_06 mixes the killing strike with the homecoming. The strike should be continuous, but the homecoming can stay a pause, so that stage needs a split or a mid-stage flag.
MQ05_01 (secure a return point) can fairly stay a safe pause as the entry point.

Evidence:
- `sources/2026-10-16-Quest-Sweep-Review.md` line 19: "Nell's rescue, the endangered district's intervention, and the finale run continuously once active."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 107: "one continuous main-story undertaking".
- `23-Reveals-and-Finale-Script.md` line 109: "Once committed, the operation becomes continuous with checkpoints."
- `12-Engineering-and-Playtest-Acceptance.md` line 29: "Keep the rescue continuous once its lead is actionable."
- `data/main_quest_stages.csv` MQ20_01, MQ20_02, MQ20_06 and MQ05_02 all read "local safe pause".

Not errors, only suggestions: MQ01_05 (the dragon-demon clash), MQ09_05 and MQ11_02. No dated source calls these continuous. Chapter 55 handles MQ01_05 as a scripted run to shelter with checkpoints.

Suggested fix:
- Set MQ05_02, MQ20_01 and MQ20_02 to continuous.
- Split MQ20_06, or flag the strike part as continuous and keep the homecoming as a pause.
- Work out which quest "the endangered district" means (MQ06 or MQ09) and make sure its intervention stages are continuous.
- Add a data check that warns when a stage says fight, escape, rescue or "prison fails" but is marked safe.

---

## Minor

### 2. MQ05 "Beneath the Watchtower" is given and voiced by Nell, the worker it rescues
Type: data-mismatch (data against chapter prose). Severity: minor. Tyler needed: no.

What is wrong:
The data makes Nell (NPC007) the giver of MQ05 and the speaker for every stage, including 01-03. She is trapped underground until the player reaches her at MQ05_04. Her offer line "We counted this morning" also sits in the offer column.
Chapter 32 already has it right. The rescue is sent out through the expedition runner after MQ04_06, and Nell's line comes at her refuge. Only a build that reads the CSV would get this wrong.

Evidence:
- `data/main_quests.csv` MQ05 giver = NPC007, giver_override empty.
- `data/main_quest_stages.csv` MQ05_04 "Reach Nell's refuge, count survivors"; dialogue_actor NPC007 on MQ05_01-06.
- `data/main_conversations.csv` DIA_MQ05 offer: "We counted this morning."
- `32-Opening-Campaign-Continuity.md` line 128: "Send word through the supplied expedition runner".

Suggested fix: make Ketta (NPC003) or the runner the MQ05 giver and the speaker for stages 01-03. Keep NPC007 for 04-06. Move "We counted this morning" to a stage-04 conversation.

### 3. S25 "The Camp Above the Mist" is offered by Bartle before the player meets him
Type: contradiction. Severity: minor. Tyler needed: no (default given below).

What is wrong:
S25 is given by Bartle (NPC001) at levels 1-5, during MQ01. The player first meets Bartle in MQ02, after MQ01_06 is complete.
The timing is also split. Chapter 32 (twice) and the opening data put S25 on the first-day walk before the clash. Only the 10-16 source says after reaching safety.

Evidence:
- `data/side_quests.csv` S25 giver NPC001, levels [1, 5].
- `data/side_conversations.csv` DIA_S25 offer (NPC001): "There is an old camp above the mist."
- `data/opening_build_beats.csv` OPEN10 "Meet Bartle" needs MQ01_06_complete.
- `32-Opening-Campaign-Continuity.md` line 435: "When: Before the first clash. Level 1–5."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 31: "After reaching safety, an optional, plainly reachable rise".

Suggested fix: make S25 a discovery with no giver (a trigger area plus a journal line). Rewrite the offer and return lines in ch15 and DIA_S25 to suit. For timing, follow the majority (before the clash) unless Tyler prefers the quiet-dawn version. Change `side_quests.csv`, `side_conversations.csv`, ch15 and ch32 together.

### 4. Opening side-quest bands break the approved order
Type: data-mismatch. Severity: minor. Tyler needed: no.

What is wrong:
The approved order puts S04 and S08 in MQ03 (levels 10-17), and S16, S18, S20, S23 and S28 after the MQ05 rescue. Chapter 32 and the data drift from this.
- S16 and S28 are set to 10-24, which is before the rescue at 24-31. S28's own text says "Quiet interval after rescue", so its band contradicts its text.
- S04 and S08 are set to 31-40 instead of 10-17.
- S23 has "After crew_rescued" only in text; its prerequisite field is empty.
Canon says bands guide pacing and are not gates, so nothing breaks. But the default bands offer after-rescue scenes before the rescue.

Evidence:
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 109: "Only after those workers are safe do the following follow-ups fit."
- Same source line 15: MQ3 10-17 holds "S02, S04, S05, S06, S07, S08, S12, S29".
- `32-Opening-Campaign-Continuity.md` line 465 (S28): "Quiet interval after rescue or later return. Level 10–24."
- `32-Opening-Campaign-Continuity.md` line 265 (S08): "Gathering or later shared supper. Level 31–40."

Suggested fix: move S16 and S28 to 24-40 and give the after-rescue quests a crew_rescued story flag. Move S04 and S08 back to 10-17 and keep S08's later-supper fallback.

### 5. S26 return line names Old Tobin inside Dena's Old Crown Ford inn
Type: contradiction. Severity: minor. Tyler needed: no.

What is wrong:
Dena (NPC323) gives S26 at her R01 inn at levels 5-17. Its return line names Old Tobin (NPC012, R03), whom the player first meets at Confluence around level 40. Canon says the two must stay separate.
The line is left over from when S26 was Tobin's quest (`build_campaign.py` line 77, giver "Old Tobin").

Evidence:
- `15-Quest-Conversations-and-Ambient-Life.md` line 215: "Tobin would never forgive a completely solved mystery."
- `data/side_conversations.csv` DIA_S26 (NPC323) has the same line.
- `32-Opening-Campaign-Continuity.md` line 23: "Do not merge them."

Suggested fix: rewrite it around Dena or her regulars (for example "My regulars would never forgive..."). Change ch15, `side_conversations.csv` and `.json`, and `build_dialogue.py` line 36, so a rebuild does not bring the old line back. Separately check the giver's region for S38's "Do not tell Tobin..." at ch15 line 447.

### 6. Racial perks were set even though Tyler said not to set them yet
Type: decision-conflict. Severity: minor. Tyler needed: yes.

What is wrong:
Chapter 06 and `data/peoples.csv` give all seven peoples final-looking perks. On 2026-10-16 Tyler said to wait until the skill panel was reviewed. The fish-folk example bonuses, which he called illustrative, became the real numbers. No later Tyler approval exists in DECISION-LOG, OPEN-QUESTIONS or ch59.
A smaller point: Human and Elf get no resistance, and fish-folk get underwater breathing. That is a loose reading of "skill advantages plus suitable resistances", not a hard breach.

Evidence:
- `sources/2026-10-16-Mechanics-Review-Decisions.md` line 12: "Do not assign the racial perk lists yet".
- Same line: the fish-folk bonuses "were illustrative possibilities, not finalized bonuses".
- `06-Peoples-NPCs-and-Dialogue.md` line 14: "5% poison resistance and 3% faster Alchemy preparation".
- `sources/2026-10-16-Class-and-Skills-Base-Lock.md` line 74: "Determine modest racial specialties against the chosen skills".

Suggested fix: mark the ch06 table and `peoples.csv` as PROVISIONAL. Add an open question listing the seven perk pairs. No current build step depends on them.

Question for Tyler: The seven racial perks were filled in by the designer. Approve them as they are, or pick them yourself?

### 7. The faction rank reward map is shown as settled, though Tyler never reviewed it
Type: contradiction. Severity: minor. Tyler needed: yes.

What is wrong:
Tyler's 10-16 record says no rank-to-reward plan, mount species or price is approved. Ch01, ch13 and ch26 still present a fixed map: Sworn 20g cosmetics, Champion a cultural mount for 60g and an ornament for 30g, Exalted a title, and discounts of 2/4/6/8%. No open question or decision covers it.
The Eshavorn flying mount is not a real conflict. Canon makes the elven aerie the first-flight route at level 65, and the Asgard counter is an alternate source. The 160g in ch42 is the 100g licence plus the 60g mount.
One small data slip: `mounts.csv` puts MOUNT07 in R10, but its vendor is in R05.

Evidence:
- `sources/2026-10-16-Mechanics-Review-Decisions.md` line 41: "no rank-to-reward allocation, item, mount species or price is approved yet".
- `13-Remaining-Systems-and-Content-Rules.md` line 49: "Champion offers that culture's mount for sixty gold".
- `26-...` line 5: "Seven separate cultural mounts are optional sixty-gold Champion purchases".
- `data/mounts.csv` MOUNT07 region R10, vendor VENDOR_FLIGHT_ELVEN.

Suggested fix: mark the reward map PROVISIONAL in ch01, ch13 and ch26 and add it to OPEN-QUESTIONS. Fix the MOUNT07 region. Optionally add a line to ch13 saying the flight licence still comes from Talae.

Question for Tyler: Do you want to review the rewards for each faction rank? They were set aside as not yet approved.

### 8. Tyler's battle-axe and chain blades have no weapon form, and the first-clear rule breaks
Type: decision-conflict. Severity: minor. Tyler needed: yes.

What is wrong:
On 2026-10-20 Tyler added a battle-axe and rogue chain blades as level-10 gear. Canon's 12 weapon forms have no axe or chain form.
The build spec already maps them provisionally: axe to Greatblade family, chain blades to Twin Blades. Both still say "check", and the spec's instruction to log them in OPEN-QUESTIONS was never done.
The D13 first-clear rule says other classes get "the one their weapon forms allow". Greatblade is Warrior-only and Twin Blades is Ninja-only, so five of seven classes have no valid drop. The axe's hands, power and range are also not fixed.

Evidence:
- `studio/DECISION-LOG.md` line 26 (2026-10-20): battle-axe and rogue chain blades as "level ~10 start-area gear".
- `data/weapon_profiles.csv`: 12 forms, no axe or chain.
- `docs/specs/build-1-40/tyler-woodland-weapons.md` line 3: "two-hand or Greatblade-family form" plus "check".
- Same spec line 22: "other classes get the one their weapon forms allow".

Suggested fix: log one open question. Recommend the axe as a Greatblade-profile skin and the chain blades as a Twin Blades skin, which adds no rules. Decide what the other five classes get on first clear (for example a standard class item from LOOT_D13).

Question for Tyler: Use existing weapon types for these (axe = greatblade, chain blades = twin blades), and what do other classes get from the first clear?

### 9. PvP item loss does not say plainly whether worn gear can be taken
Type: gap-missing. Severity: minor. Tyler needed: yes.

What is wrong:
Ch25 lets the winner take a sword frame, which implies equipped gear counts. Ch01 says "carried eligible equipment". But no line states whether worn slots count the same as bag items.
The 10-16 record says no new theft permissions are implied, and the 10-16 inventory lists equipped gear as undecided. Ch01 and ch25 include it without a dated Tyler confirmation.

Evidence:
- `01-Game-Rules.md` line 97: "All other carried eligible equipment/materials may be selected one unit".
- `sources/2026-10-16-Mechanics-and-Features-Inventory.md` line 132: "Eligible items, quest protection, equipped gear, consent".
- `sources/2026-10-16-Mechanics-Review-Decisions.md` line 49: "No new permissions for equipment theft".

Suggested fix: after Tyler answers, add one sentence to ch01 and to the PvP entry panel text.

Question for Tyler: In PvP, can the winner take what the loser is wearing, or only bag items?

### 10. Goblins appear in the story but have no origin in canon lore
Type: gap-missing. Severity: minor. Tyler needed: yes.

What is wrong:
Goblins appear as a non-playable people: in the dwarven deeps, in side quests S45-S49 at 65-70, as Snig (NPC028), in a D08 room note, at a "goblin door" site, and as a required rig. Ch16 gives origins for the other peoples but never mentions goblins. The 10-16 narrative review asks for every people's origin or arrival.

Evidence:
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 192: "Goblins occupy some passages."
- `data/npcs.csv` NPC028 Snig, people "Goblin".
- `sources/2026-10-16-Narrative-Research-Review-and-Next-Steps.md` line 74: "Establish each people's predecessors or arrival".
- `16-Lore-Continuity-and-Knowledge.md`: no goblin mention.

Suggested fix: add a short goblin origin paragraph to ch16, and a goblin line to the knowledge-holders paragraph at line 45, before the 65-70 content is written. Recasting them as an existing people costs more (the door site, D08 room and rig would change).

Question for Tyler: Keep goblins and give them an origin, or replace them with an existing people?

### 11. Mixed-level play: character XP rule for helpers is unwritten, and rested XP is not logged
Type: gap-missing. Severity: minor. Tyler needed: yes (rested XP only).

What is wrong:
Canon chose no level sync on purpose, and Tyler confirmed it. `world_level_policy.csv` sets authored regional levels, scaling frozen when a fight starts, and "existing below-level XP adjustments". Do not add party sync; it would go against that.
Two small gaps remain.
- The "existing below-level XP adjustments" for character and kill XP, and what a low-level friend gets when a high-level friend carries them, are never written as numbers. Only the skill-XP cut exists (ch01 line 21).
- Rested XP is not designed (mechanics_coverage PR05). The HUD council hid it and asked Tyler on 10-27, but it is not in OPEN-QUESTIONS.md, so it may get lost.

Evidence:
- `data/world_level_policy.csv`: "Authored regional levels; no automatic world-wide level matching."
- `sources/2026-10-16-Mechanics-and-Features-Inventory.md` line 78: "how friends at different levels stay together".
- `studio/DECISION-LOG.md` 2026-10-27 HUD round 1: "rested XP hidden".

Suggested fix: write a short below-level character-XP and mixed-party loot rule next to `world_level_policy`. Log rested XP as an open question.

Question for Tyler: Should the game have rested XP at all, or drop it from the HUD for good?

### 12. Ranger beast-bond and Wildcaller shapeshifting were left out without a record
Type: decision-conflict. Severity: minor. Tyler needed: yes.

What is wrong:
The renamed and dropped 10-16 example abilities (Pinning Shot, Watchling and others) are not a conflict. The source called them a starting design, and dropping Watchling fits the two-companion cap.
The real gap: the 10-16 record left Ranger beast-bond "an option to review" and Wildcaller shapeshifting "undecided". Ch04 builds neither. No chapter, decision or open question records that this was on purpose.

Evidence:
- `sources/2026-10-16-Mechanics-Review-Decisions.md` line 28: "shapeshifting remains undecided against transformation rules".
- Same source line 19: "a starting design, not proof of ... exact class ownership".
- `04-...` line 152: Wildcaller is "renewal without transformation reversal".

Suggested fix: add one line to DECISION-LOG or OPEN-QUESTIONS marking both "not at launch, revisit later". Optionally note in ch04 that the 10-16 names were refined.

Question for Tyler: Should the Wildcaller ever shapeshift, or the Ranger have a beast partner, or both stay out?

### 13. Ch10 credits Tyler with the guaranteed boss gear rule, but no Tyler record backs it
Type: decision-conflict (credit). Severity: minor. Tyler needed: yes.

What is wrong:
Ch10 says the boss guarantees and probabilities come from Tyler. No dated Tyler record says this. Ch01 calls the percentages designer values. Canon is consistent elsewhere (ch01, ch09, ch36, ch38, ch41): each boss gives materials plus one guaranteed item, then a bonus roll.
The 10-16 WoW reference is an agent's working view, not a Tyler decision, so it does not overrule this. It also makes group rolls the raid default, while ch01 makes them an option the leader picks for parties of 6 or more.

Evidence:
- `10-Research-and-Design-Choices.md` line 20: "The new boss guarantees and probabilities come from Tyler's instruction".
- `01-Game-Rules.md` line 55: "always grants useful materials and one equipment result".
- `sources/2026-10-16-WoW-Loot-Reference-and-Adaptation.md` line 16: "does not mean a guaranteed gear item for every player".

Suggested fix: ask Tyler and log the answer. Until then, reword ch10 to "design default" and "designer values".

Question for Tyler: Should every boss always give each player one piece of gear, as the design has it now?

### 14. The human movement's political future is undecided and not logged
Type: player-experience. Severity: minor. Tyler needed: yes (before levels 60-100).

What is wrong:
The single shared ending and the eight rejoining branches are deliberate canon, not a hole. Tyler made the campaign interview optional on purpose.
What is left: canon says whether the humans become a restored kingdom is a separate decision. Corin's crown and Elda's council are left unresolved. This is not in OPEN-QUESTIONS, and canon never says whether the player gets a lasting say.

Evidence:
- `sources/2026-10-16-Final-Chapter-...` line 71: "Whether they become a restored kingdom remains a separate political decision".
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 296: "Their disagreement can remain".
- `sources/2026-10-16-Campaign-Player-Review-and-Interview.md` line 94: "A restored crown, a council of free towns, or a contested mix?"
- `sources/2026-10-16-Story-Working-Lock-Through-Eighty.md` line 23: "not a compulsory questionnaire".

Suggested fix: add one open question with options: (a) a fixed outcome Tyler picks; (b) a per-character choice shown only in private or party story instances, which ch12 and ch17 already support; (c) leave it as an Arc Two thread. Recommend (b) or (c). Not needed for the 1-40 build.

Question for Tyler: Crown, free-town council, or a player choice for the humans' future?

### 15. The farm Tharuun has no rule separating it from the faction mount, and the wild-cousin rule is not in the data
Type: contradiction (small). Severity: minor. Tyler needed: no.

What is wrong:
Tame Ruvashi on the farm fit canon, which already has domestic, breedable Ruvashi. Tyler's 10-27 decision gives them wild cousins in the forest. Two paperwork gaps remain.
- Canon has Tharuun only as MOUNT01, a level-20 Faction Champion mount. Nothing says the family's work Tharuun does not give the player that mount or a riding licence.
- The 10-27 wild-cousin rule is not written into `creatures.csv` or the opening encounter data, so the MQ02 and D13 Ruvashi are not marked as the wild form.

Evidence:
- `studio/DECISION-LOG.md` 2026-10-27: "tame Ruvashi (canon CR001 ...) and Tharuun (canon MOUNT01 ...)".
- `13-Remaining-Systems-and-Content-Rules.md` line 51: faction mounts "Tharuun (ground)".
- `44-Opening-Adventure-Build-Handoff.md` line 97: "Bartle's fight uses three roadside Ruvashi".

Suggested fix: add one line saying the farm Tharuun is a draft animal the player cannot ride and that it grants no mount or licence. Add the wild-cousin note to CR001 and the opening encounter rows.

### 16. `mechanics_coverage.csv` "Addressed" claims are unreliable
Type: data-mismatch. Severity: minor. Tyler needed: no.

What is wrong:
111 of 129 rows share one hedged line ("Addressed by completed baseline rules"). The chapter column follows the inventory section, not where the feature is defined.
Missing from every chapter: rested XP and catch-up (PR05), level sync and mentor (SO07), harder modes, boss rush, time trials and small vaults (QU07; raids are covered), and the branching cave test dungeon (QU06).
Wrong links: CO09 points to ch04 but the practice yard is ch13 line 17. CR05 and CR07 point to ch03 but are ch13 lines 33-35. EC08 points to ch14 but is settled in ch13 line 41 and ch01 line 61.

Evidence:
- `data/mechanics_coverage.csv` PR05 points to ch02; "rested", "sync" and "catch-up" have no hits there.
- `data/mechanics_coverage.csv` SO07 "level sync, mentor support" points to ch13; no hits.
- `13-Remaining-Systems-and-Content-Rules.md` line 41: "Real-money monetization is outside this baseline".

Suggested fix: give each row a real chapter and line. Mark PR05, the SO07 sync and mentor parts, QU06 and the QU07 modes as "not designed". Add a check that searches the cited chapter for the feature's key word.

---

## Coverage note

Read in full: the 10-16 sources Mechanics-Review-Decisions, Class-and-Skills-Base-Lock, Mechanics-and-Features-Inventory, Campaign-Player-Review-and-Interview, Quest-Sweep-Review, Combat-and-Interaction-Story-Pass, Opening-Quest-Order-and-Side-Stories, Quest-Design-Research-and-Application, Narrative-Recommendations, Narrative-Research-Review-and-Next-Steps, Story-Working-Lock-Through-Eighty, Salarn-Returns-and-Ashkarath-Falls and WoW-Loot-Reference. Chapters 02, 10, 13 and 41.
Read in part: Story-Draft-Locks; chapters 01 (lines 1-110), 06, 08, 15, 32, 38, 42 and 43.
Data checked: mechanics_coverage, main_quests, main_quest_stages, side_quests, side_conversations, npcs, peoples, classes, skills, class_abilities, dungeons, wilderness_bosses, creatures, companions, mounts, mount_acquisition_rules, weapon_profiles, quest_branches, world_level_policy and skill_mastery_rewards.
Decisions traced into chapters and data: companion cap, guild size and permissions, faction ranks, enhancement swapping, class switch, PvP, everything soloable, no mastery branches, racial perks, skill panel, and loot. Most are carried faithfully.
Skipped as already open (OPEN-QUESTIONS 1-46): mount affordability, the shared-world ending, Gale and Pellow givers, Vharok's level, the riding licence, the farm and Velluun, UI theme, Anima Tending and Longsword.
Not covered in depth: chapters 18-31, 33-37, 39-40 and 44-60, and the 10-16 sources World-History, Timeline, Story-Levels-40-80, Final-Chapter, Whole-Campaign-Refinement and Side-Quest-Audit, beyond targeted searches.
All findings come from reading documents. No game build or test was run.
