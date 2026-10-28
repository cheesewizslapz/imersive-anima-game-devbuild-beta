# Canon audit: characters

Area: characters (NPCs, family, cast data, dialogue owners, companions).
Date: 2026-10-28. Read-only audit. No canon file was edited.
Canon is `docs/review/full-game-design/` (chapters 00-60, `sources/` dated 2026-10-16 or later, and `data/`). Paths below are relative to that folder unless they say otherwise.

Every finding here was checked a second time against canon. Where the first claim went too far, the text below keeps only the part that holds up. Known open questions are not repeated. OQ 39 (where Gale and Pellow stand) is only mentioned where this audit adds something new.

Severity count: 0 critical, 1 major, 21 minor.

---

## Major

### 1. After MQ01 the family has no written life, and the finale homecoming leaves them out
Type: gap / missing. Severity: major.

What is wrong. Canon says the family stays alive and can be contacted later. But every family line stops at the opening. Each role has lines in the opening data, plus one "return" line for Parent A. After MQ01 there are no family states, no reply to the letter Parent B asks for, no visits and no family side quests. The finale homecoming lists town NPCs and Nell, but no family. It also happens at Old Crown Ford (P01), not at the homestead. In ch24 only "the origin contact" (the Parent A actors) notices the keepsake. Parent B and the siblings asked the player to come home and tell them stories, and they never get that payoff. Separately, `data/opening_family_roles.csv` still says the names are not chosen yet. That is stale, because `opening_family_cast.csv` already names all 28.

Evidence.
- `32-Opening-Campaign-Continuity.md` line 9: "The family remains alive and available for later contact."
- `data/opening_build_dialogue.csv` OPEN_LINE_014 (ROLE_PARENT_A): "Back for something, or back to tell us?"
- `data/main_quest_stages.csv` MQ20_06: "then return for a real homecoming".
- `23-Reveals-and-Finale-Script.md` lines 147-153: the homecoming names Hal, Maren, Hesta, Jory, Pellow and Nell, and no family.
- `24-Conversation-State-and-Care.md` line 44: "The origin contact notices the same carried choice at homecoming".
- `data/opening_family_roles.csv` (all four rows): "Origin-consistent names remain to be selected".

Suggested fix. Write a few return states for each role (ROLE_PARENT_A, ROLE_PARENT_B, ROLE_BROTHER, ROLE_SISTER): after the first town letter, around level 40, after the archive reveal, and at the homecoming. Write each one once per role and add a small per-origin colouring. Add a family beat to the ch23 Homecoming, to cinematic SC15 and to MQ20_06. Remove the stale names note from `opening_family_roles.csv`.

---

## Minor

### 2. Main quests credit NPCs as dialogue actors before the player has met them
Type: plot hole (data). Severity: minor.

What is wrong. In `data/main_quest_stages.csv` the dialogue_actor column copies the quest giver onto all six stages. The giver_override and dialogue_override columns are empty. So Nell (MQ05), Maren (MQ08) and Hesta (MQ14) are credited for stages that come before the player meets them. They are first met at MQ05_04, MQ08_04 and MQ14_02. The ch15 Offer lines for MQ05 and MQ14 are also spoken by these people, so the offer text assumes the meeting already happened. The canon prose already has the right lead-ins. MQ08 is a Guild posting, and MQ14 is reached through engineering evidence. The data just never picked that up.

Evidence.
- `data/main_quest_stages.csv` line 44: MQ08_01 "Take the Guild contract..." with actor NPC014.
- `data/main_quest_stages.csv` line 47: MQ08_04 "Meet Maren cooperatively".
- `data/main_quest_stages.csv` lines 80-81: MQ14_01 actor NPC022, then MQ14_02 "Meet Hesta".
- `sources/2026-10-16-First-City-and-Guild-Investigation.md`: "The Adventurers Guild posts a paid request".
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md`, Quest Fourteen: "engineering evidence brings the player to Hesta".

Suggested fix. Fill dialogue_override for the early stages. MQ08_01-03: the Guild desk, or Calloway (see finding 10). MQ05_01-03: Ketta or the rescue crew lead. MQ14_01: whoever carries the evidence or the hearing invitation. Hand the quest to the real giver at the meeting stage. Move the ch15 Offer lines to the meeting stage, or give them to a different speaker.

### 3. S28's lamp keeper is timed "after rescue" before the rescue happens, and the data ties the lamp to Eris
Type: contradiction. Severity: minor.

What is wrong. There are two problems.
(1) Timing. Ch32 and the source make S28 a quiet follow-up after the MQ05 rescue. The data puts it at levels 10-24 with no prerequisite. MQ05 runs at levels 24-31. Its sister follow-ups S18, S20 and S23 were moved to levels 31-40, but S28 was not.
(2) Who the keeper is. The prose describes an unnamed memorial keeper with "a present life beyond grief", who tells a ruined-kingdom family history. The interactables data binds the lamp object to Eris, Nell's hopeful mother, who keeps Nell's return lantern. The giver is Elda.

Evidence.
- `32-Opening-Campaign-Continuity.md` line 465: S28 "Quiet interval after rescue or later return. Level 10–24."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 119: "a quiet story after the rescue".
- `data/side_quests.csv` line 29: S28 with levels "[10, 24]" and no prerequisite.
- `data/quest_interactables.csv` line 15: "OBJ_LAMP,Family Lamp,S28,Eris".
- `32-Opening-Campaign-Continuity.md` line 21: "Her mother Eris keeps a place and a return lantern".

Suggested fix. Move S28 to levels 31-40 with an MQ05 completion prerequisite, to match S18, S20 and S23. Then give S28 its own named keeper and point OBJ_LAMP at that person (recommended), and make the lamp look clearly different from Eris's lantern. The other option is to rewrite S28 on purpose as Eris's post-rescue story and drop the grief and memorial framing.

### 4. Bartle gives S25 before the player has met him
Type: plot hole (data). Severity: minor.

What is wrong. S25 "The Camp Above the Mist" (R01, levels 1-5, during MQ01) has Bartle (NPC001) as its giver, and the side-conversation sheet gives him the offer line. But the player first meets Bartle at the stranded wagon in MQ02, around levels 5-10. Everywhere else, canon treats S25 as a detour the player finds on their own. There is also a small timing clash inside canon. Ch32 says S25 comes before the first clash, but the 2026-10-16 source says after reaching safety.

Evidence.
- `data/side_quests.csv` line 26: "S25,The Camp Above the Mist,R01,NPC001".
- `15-Quest-Conversations-and-Ambient-Life.md` S25 offer: "There is an old camp above the mist."
- `32-Opening-Campaign-Continuity.md` line 76: "the player meets Bartle beside a stranded wagon".
- `08-Campaign-and-Side-Quests.md` S25: "prerequisite: local discovery".
- `32-Opening-Campaign-Continuity.md` line 435: "Before the first clash."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` line 31: "After reaching safety".

Suggested fix. Set the S25 giver to none, triggered by discovery at its placement anchor. Turn the ch15 offer line into an inspect line or a bark, or give it to the sister, who wants a story. Use the source's after-the-clash timing and change ch32 line 435 to match.

### 5. Pellow is met at levels 10-24, but his MQ09 introduction treats the level-45 meeting as the first
Type: contradiction. Severity: minor.

What is wrong. Making Pellow the S09/S10 giver fits canon, because he is already a fish-folk trader who visits the surface. Meeting him there does not give away the hidden city. Two smaller things still break. His first_meeting line and the MQ09_01 stage "Meet Pellow" both assume the player first meets him at the lake, but a player who did S09/S10 already knows him. Also, the second witness in S09/S10, the local R01 fisher, has no NPC record. This adds a story point to OQ 39, which only covers where he stands.

Evidence.
- `data/side_quests.csv` line 10: "S09,The Longest Fish,R01,NPC015".
- `data/main_quest_stages.csv` line 50: MQ09_01 "Meet Pellow in the visible Stillwater stilt town".
- `data/dialogue_lines.csv` line 58 (Pellow first_meeting): "The lake is the roof".
- `32-Opening-Campaign-Continuity.md` line 277: "the local fisher knows the bank."
- `sources/2026-10-16-Opening-Quest-Order-and-Side-Stories.md` lines 83-85: the giver is "a visiting fish-folk trader".

Suggested fix. Keep Pellow as the S09/S10 giver. Add a "we met at the ford" recognition variant to MQ09_01. Tie his first_meeting line to the lake only when it really is the first meeting. Add a small R01 fisher NPC. Swapping Pellow for a new visitor is allowed but not needed.

Question for Tyler: Keep Pellow as the S09/S10 giver with a "we met before" line at the lake, or use a new fish-folk visitor?

### 6. Jory and Elda move from Old Crown Ford to Confluence and coalition roles, but the chapters and data never show how
Type: gap / missing. Severity: minor.

What is wrong. A 2026-10-16 source explains the move. Jory takes Confluence work through contacts from the waystation route, set up by letters or an earlier visit, and Elda becomes a town representative. That bridge never reached the chapters (ch06, ch08 MQ11, ch32) or any quest stage. In the data, npcs.csv gives each NPC one fixed region (R01 for both), and placements.csv has no NPC002 or NPC004 rows. A spawner keyed on region would leave them in R01 during their R03, R10 and R11 quests.

Evidence.
- `data/npcs.csv` line 3: "NPC002,Jory Fen,Human,R01".
- `data/main_quests.csv`: MQ11 in region R03 with giver NPC002. `data/side_quests.csv`: S44 and S62 in R03, and S71 in R11, all with giver NPC004.
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 146: "contacts opened by the recovered waystation route".
- The same source, line 146: "he does not teleport from Old Crown Ford".

Suggested fix. Add one bridging beat between MQ06 and MQ11 (a letter, or a short stage in MQ07-MQ10) that carries the source's waystation-contacts line, and point to it from MQ11_01. Name Elda as the free-town delegate once, in the MQ11 or S44 text. Give recurring NPCs a per-phase location (a home_by_phase column in npcs.csv, or per-phase rows in placements.csv).

### 7. Old first-meeting lines compete with the opening scene lines in the data
Type: contradiction (data). Severity: minor.

What is wrong. Canon prose says the ch32 scene records outrank the ch06 sample lines, but the data files do not say so. `dialogue_lines.csv` still has unmarked first_meeting rows for Bartle (NPC001), Ketta (NPC003) and NPC004. `opening_build_dialogue.csv` has its own "first" lines for the same NPCs. The stage schema lets dialogue_ref point to either file, with no rule for which one wins, so a runner could pick the stale line.

Evidence.
- `06-Peoples-NPCs-and-Dialogue.md` line 4: "sample exchanges do not override those decisions".
- `data/dialogue_lines.csv` line 2 (NPC001_first_meeting): "I can sell you a map."
- `data/opening_build_dialogue.csv` OPEN_LINE_017 (NPC001): "Easy now. We are both still here."
- Outside canon, `game/data/campaign/STAGE-SCHEMA.md` line 54 accepts either source for dialogue_ref.

Suggested fix. Add a precedence or superseded flag. Mark the dialogue_lines first_meeting rows for NPC001, NPC003 and NPC004 as replaced by the OPEN lines during the opening, or retag them as later greeting or ambient states. Optional: move Bartle's active_work line ("The animal first...") to the later wagon stretches.

### 8. Locals who drive opening side stories have no NPC rows, so stand-ins hand out their quests
Type: gap / missing. Severity: minor.

What is wrong. Several R01/R02 side stories centre on a local person who has no row in `data/npcs.csv`. A cast member gives the quest instead. The gardener (S11/S12), the lamp keeper (S28) and the herder (S76) are all given by Elda. The former quarry worker (S78, OPN11) goes through Ketta. The local fisher (S09) and the food seller ch32 mentions are not cast at all. Elda gives 7 side quests in total, which works against ch32's rule to bring in optional work through people.

Evidence.
- `data/side_quests.csv`: S11, S12, S28 and S76 all have giver NPC004.
- `15-Quest-Conversations-and-Ambient-Life.md` DIA_S11, Elda: "The gardener would like a monster."
- `data/opening_scenes.csv` OPN11: "Former worker: Tell me whether it is usable."
- `32-Opening-Campaign-Continuity.md` line 98: "The food seller remembers what the player enjoyed".
- `32-Opening-Campaign-Continuity.md` line 104: "Introduce optional work through people".

Suggested fix. Cast 5-6 small R01 locals: gardener, lamp keeper, herder, former quarry worker, food seller and fisher. Give each a name, people, habit and one line. Point the S11, S12, S28, S76 and S78 givers and the OPN11 speaker at them. Elda can stay as the person who refers the player. This also gives Old Crown Ford real residents for the rebuild.

### 9. Talking companions have no recruitment stories, and the ch14 vendor count is wrong
Type: gap / missing. Severity: minor.

What is wrong. Eight companions say they unlock through an "optional care/service chain", but no such chain exists in any quest or discovery data. Only Lilt has one (DISC_LILT). The three talking companions (Mira Venn, Tovren and Selli, NPC212-214) are the clearest case. Each has a backstory and one greeting line, and nothing recruits them. Separately, ch14 says there are 33 vendor services, but `vendors.csv` has 34. The extra one is Talae's canopy aerie, added with the first-flight work, and ch14 never mentions Talae.

Evidence.
- `data/companions.csv` COMP06-08: "Optional care/service chain; never mandatory for main story".
- `24-Conversation-State-and-Care.md` line 63: "Talking companions join by agreement".
- `data/dialogue_lines.csv` lines 201-203: one greeting each for NPC212-214.
- `14-Vendors-Factions-and-Services.md` line 3: "Thirty-three vendor services have explicit actors".
- `data/vendors.csv`: "VENDOR_FLIGHT_ELVEN,Talae's canopy aerie,NPC_FLIGHT01,R05".

Suggested fix. Add a short chain (offer, field trial, agreement) for each talking companion, as side quest or discovery rows, or hook them to existing quests: Mira after MQ08_06, Tovren after MQ14_06, Selli after S83/S84. Add simple care chains for the five creature companions. Change ch14 to 34 and list Talae.

### 10. Reeve Calloway is a written character with no part in the campaign
Type: gap / missing. Severity: minor.

What is wrong. Calloway (NPC009) has a biography, dialogue and asset requirements. He appears in no main quest stage, side quest, ambient exchange or vendor row. The sources leave his role open on purpose ("civic sponsor if retained"), and the data never followed up. The MQ08_01 Guild contract is credited to Maren, and MQ15 is given by Elda. No open question or decision covers him.

Evidence.
- `06-Peoples-NPCs-and-Dialogue.md` line 111: Calloway "Employs the Guild, negotiates with Elda".
- `sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md` line 163: "can be the civic sponsor if retained".
- `sources/2026-10-16-First-City-and-Guild-Investigation.md` line 25: sponsorship "remains an option".
- `data/main_quest_stages.csv` MQ08_01: actor NPC014 (Maren).

Suggested fix. Make Calloway the sponsor voice for MQ08_01 and a pressure voice or co-signer in MQ15. Or mark him an optional ambient NPC and lower his asset priority. (The idea that Oren and Saelin are unused was dropped. They are in SC06, SET05 and ch23.)

### 11. Canon NPC records give no looks, gender or age, which the new stand-in rule needs
Type: build plan. Severity: minor.

What is wrong. Tyler's 2026-10-27 feedback says every stand-in is checked against the player's height and the canon character notes. Height is covered: `asset_requirements.csv` has a scale_m per people (Human 1.8, Elf 1.9, Dwarf 1.4, Gnome 1.1, Orc 2.05, Dragonite 2.0, Asgardian 2.1). Looks are not. The "look" field is a generic template. No file gives gender or pronoun, age, build, hair, face or a specific outfit. For several opening NPCs (the family parents, Dena, Nalo) even gender cannot be worked out. So the "no clashing stand-in" check has almost nothing to check against.

Evidence.
- `docs/specs/rebuild/tyler-feedback.md` line 21: "checked against the player's height and canon character notes".
- `data/asset_requirements.csv` ASSET_NPC323 look: "Old Crown Ford innkeeper costume from R01 material palette".
- `data/npcs.csv` header: id, name, people, region, role, goal, history... (no look fields).

Suggested fix. Take the height check and its failing scale test from `asset_requirements.csv` scale_m. No new peoples.csv columns are needed. Before rebuild step 3, draft a short look sheet for the levels 1-40 cast (age band, gender or pronoun, build, outfit, palette), keyed to the asset rows, for Tyler to approve. Log it as a canon gap.

Question for Tyler: May I draft a look sheet (age, gender, build, outfit) for the levels 1-40 cast for you to approve?

### 12. People in the woodland area never mention the distant war during levels 1-40
Type: plot hole (writing). Severity: minor.

What is wrong. A 2026-10-16 source says the war is already under way when the game opens: troops are moving, goods are being seized and messengers are being detained. It also says news travels unevenly, so a quiet Old Crown Ford fits canon. The gap is in the written lines. No dialogue for levels 1-40 hints at the conflict even once, and ch16 and ch32 never carry over the source's rule about what ordinary people know. So the seizures and displacement in MQ11 at level 60 arrive with no setup.

Evidence.
- `sources/2026-10-16-World-History-to-Game-Opening.md` "The end of the peace": "Goods were seized. Messengers were detained."
- The same source: "News moved unevenly".
- `16-Lore-Continuity-and-Knowledge.md` line 37: "Leaders escalate through deployments, seizures and reprisals."
- `data/main_quest_stages.csv` MQ11_01: "notice seizures and displacement".

Suggested fix. Add one sentence to ch32 on what Old Crown Ford knows: rumours of trouble between distant houses, a courier running late, goods seized somewhere else, and no known cause. Add one or two optional ambient lines, for example Bartle on rerouted cargo or Dena on a missing letter. No ruling is needed, because the source already decides this.

### 13. S56: Corin gives a quest whose lines argue against his own crown plan
Type: contradiction. Severity: minor.

What is wrong. Corin Ashby wants a crown he can control, and he gives S56 "The Empty Throne". His ch15 return line knocks crowns down, which reads like Elda, not Corin. The ch15 offer line ("before it becomes an army") treats the claim as a live threat. The source says S56 is the ruin of a later claimant's court that already failed, so it is history, not a present danger.

Evidence.
- `06-Peoples-NPCs-and-Dialogue.md` line 230: "a crown he imagines he can control".
- `data/side_quests.csv` line 57: "S56,The Empty Throne,R06,NPC020".
- `15-Quest-Conversations-and-Ambient-Life.md` S56 return: "A family account is not a throne."
- `sources/2026-10-16-Quest-Order-Forty-to-Eighty.md` S56: "a later claimant's failed court".

Suggested fix. Either rewrite Corin's offer and return so he reads the failed court as a lesson in how not to do it, or move S56 to Elda or Jory with Corin as the opposing voice. In both cases, make the offer line historical. The claimant does not need an NPC row.

### 14. Five "postwar" dialogue lines are designer notes that would be spoken aloud
Type: data mismatch. Severity: minor.

What is wrong. 5 of the 33 postwar rows in `dialogue_lines.csv` hold third-person design notes instead of lines a character could say. They belong to Iven (NPC006), Corin (NPC020), Holt (NPC021), the House Storn head Varrek (NPC023) and the orc war leader (NPC027). Ch06 quotes them as if they were speech. A runner reading the CSV would show them as barks. This is untested, because no v4.3 code was found that loads this file. Side note: the ch06 heading at line 259 says "Hesta", but the text below it is about the House Storn head.

Evidence.
- `data/dialogue_lines.csv` line 25 (NPC006_postwar): "he is not a secret final-boss servant."
- `data/dialogue_lines.csv` line 81 (NPC020_postwar): "the victory does not crown him".
- `data/dialogue_lines.csv` line 85 (NPC021_postwar): "Disarmed and held for an accountable hearing".
- `06-Peoples-NPCs-and-Dialogue.md` lines 83, 237, 248, 270 and 314 repeat them.

Suggested fix. Move the five notes to a design_note column and write real in-voice lines. Fix the ch06 line 259 heading. Optional: give Iven and Holt a state after their hearing.

### 15. Placeholder text and false "established canon" tags in NPC201-214
Type: data mismatch. Severity: minor.

What is wrong. All 14 rows from NPC201 to NPC214 in `npcs.csv` carry the authority tag meant for the royal witnesses. Only King Oren (NPC201) and Queen Saelin (NPC202) should have it. All 14, the royals included, share the same placeholder habit and relationships text. Each also has only one greeting line, so the data cannot express state changes ch32 needs, such as Eris no longer asking about Nell after the rescue. The relationships do exist in the ch32 prose.

Evidence.
- `data/npcs.csv` line 65 (Eris): "royal witness role is established canon".
- `data/npcs.csv` lines 63-76, habit: "Character-specific conduct follows the stated history and role."
- `data/npcs.csv` lines 63-76, relationships: "Named local families and the associated quest record".
- `32-Opening-Campaign-Continuity.md` line 184: "Eris stops asking where Nell is after rescue".

Suggested fix. Keep the royal tag on NPC201 and NPC202 only. Copy the ch32 facts into real habit and relationships text, starting with Eris, Lenn and Mila (Eris is Nell's mother; Lenn and Mila are Nell's crew). Add active and complete dialogue states for them.

### 16. Ambient exchanges have no story-state check and can spoil or misplace events
Type: player experience. Severity: minor.

What is wrong. Every row in `ambient_exchanges.csv` has the same condition (both speakers present) and no story flag. AMB12 (Hesta and Breon, the invitation) assumes S42 is done. AMB14 (Bartle and Maren) echoes Maren's postwar map change. AMB13 (Mother and Tilli) needs the ch23 "Mother answers" scene, though not MQ16. Ch24 forbids spoiler barks, but nothing in the data enforces that. Ch06 also promises a Pellow and Nimra exchange that has no row.

Evidence.
- `data/ambient_exchanges.csv` condition on every row: "Both speakers present; no higher-priority conversation".
- `data/ambient_exchanges.csv` line 14 (AMB13): "No active retreat on this channel."
- `06-Peoples-NPCs-and-Dialogue.md` line 388: "let Pellow ask Nimra for the downstream reading".

Suggested fix. Add a required_flag column, for example AMB12 = S42_complete, AMB13 = mother_answered and AMB14 = postwar. Write the Pellow and Nimra row, or remove that example from ch06.

### 17. Ch23, ch15 and the generated data disagree on three authored lines
Type: contradiction (text sync). Severity: minor.

What is wrong. (1) Tilli's date-correction line is different in ch23 and in ch15 plus the data. (2) Mother's escape line says "Keep the working alive" in ch23 but "Protect the working" elsewhere. (3) Nimra's archive opener in ch23 repeats, word for word, Leth's first-meeting line, in the same archive where Leth is the custodian. Ch23 says its lines are editable designer completions, so this is a sync problem, not a plot problem.

Evidence.
- `23-Reveals-and-Finale-Script.md` line 45 (Tilli): "We have the earlier repair records."
- `data/main_scene_lines.csv` line 13 (SCENE_LINE012), and ch15 line 921: "You held the binding."
- `23-Reveals-and-Finale-Script.md` line 115 vs `data/main_scene_lines.csv` line 24: "Keep the working alive" vs "Protect the working".
- `23-Reveals-and-Finale-Script.md` line 9 (Nimra) and ch06 line 377 (Leth): "The city was here before the roots."

Suggested fix. Pick one version of each line, using ch23 as the fullest script. Regenerate the data through build_dialogue.py instead of hand-editing the CSV. Give Nimra a new opener, or give the existing line to Leth.

### 18. Per-origin reactions are missing for later reveals the player's own people would already know
Type: gap / missing. Severity: minor.

What is wrong. Canon already explains why the non-human households live in R01, and it limits them to public history, so nobody naming the creatures at the clash is consistent. What is missing is any per-origin variant. A fish-folk player reaches the hidden lake city (MQ09_01) as a stranger. An elf player sees the World Tree at level 40 with no line about their own heritage. The same goes for an Asgardian arriving at Asgard, and for Dragonite or orc reactions to the dragon and demon, given that they know their own ancestry. Small data slip: some "Origin parent" rows in npcs.csv have histories that call the person an aunt (NPC253) or a sibling (NPC256, NPC257).

Evidence.
- `data/origins.csv`, every row: "knows public local history, not the restricted archive truth".
- `16-Lore-Continuity-and-Knowledge.md` line 45: Dragonites and orcs know their own ancestry.
- `32-Opening-Campaign-Continuity.md` line 13: "No one here identifies the dragon and demon as Salarn."
- `data/main_quest_stages.csv` MQ09_01: "residents do not announce the hidden city to every passerby".

Suggested fix. Add a short "you finally see it" variant for each origin at 3-4 beats: the lake city, the World Tree vista, the Asgard arrival, and the dragon and demon. Optionally, add one clash line where a Dragonite or orc parent remembers a family tradition without the Salarn name. Fix the parent labels in NPC253, NPC256 and NPC257.

Question for Tyler: Should a Dragonite or orc family react to the dragon and demon as "our" old legend at the opening clash?

### 19. No lifespans or ages for any people: who could remember a war 500 years ago?
Type: gap / missing. Severity: minor.

What is wrong. Canon gives no lifespan for any of the seven peoples and no NPC ages. Only King Oren and Queen Saelin are called "eternal", and no reason is given. This does not leak the level-60 reveal, because the secret sits in the archive, not in anyone's memory. The risk is in the writing: someone could have an ordinary elf (Maelin, Thaelor's family, Sera) or an old Dragonite like Skarra seem to remember the war firsthand. That would weaken the royals' unique role as witnesses. It also matters a little for the body and scale work for each people.

Evidence.
- `16-Lore-Continuity-and-Knowledge.md` line 41: "The eternal elven king and queen remember the old war firsthand."
- `data/npcs.csv` line 71 (Maelin): "lost a human friend's name across generations".
- `24-Conversation-State-and-Care.md` line 57 (Thaelor): "long-lived family memory".
- `32-Opening-Campaign-Continuity.md` line 9: "Exact family names, ages ... are authoring details".

Suggested fix. Add one rough lifespan band per people. Say that ordinary elves do not reach 500 years, and say what keeps the royals eternal (for example, a tie to the Tree). Add an age_band to npcs.csv for the main cast.

Question for Tyler: How long do elves live, and are Oren and Saelin the only living witnesses of the old war?

### 20. Goblins have no origin and no place in the lore history
Type: gap / missing. Severity: minor.

What is wrong. Canon already says where goblins live (passages in the East Range deeps, some hostile and some neutral) and where gnomes live (workshops in the dwarven capital). The real gap is narrow. Goblins have no origin and no slot in the ch16 history chain, and ch01 does not list them as a non-playable people the way it lists gnomes.

Evidence.
- `data/npcs.csv` line 29: "NPC028,Snig,Goblin,R07".
- `16-Lore-Continuity-and-Knowledge.md` line 15: "Humans, elves and gnomes already inhabit the world before Salarn."
- `01-Game-Rules.md` line 9: "Gnomes are living inhabitants and ancestral relatives of dwarves".
- `18-Dungeon-Rooms-and-Attack-Timelines.md` line 135: "Goblins outside that crew have neutral routes."

Suggested fix. Add one ch16 line on where goblins came from and when they appear, compared with the gateway era. Optionally, list goblins as a non-playable people in ch01 line 9.

Question for Tyler: What are goblins, and where did they come from?

### 21. Names in the cast clash or look nearly the same
Type: data mismatch. Severity: minor.

What is wrong. Several names are close enough to confuse players. Nothing in the data breaks, because links use ids. The worst case: human Parent B "Vessa Varn" shares a first name with the lore gnome engineer Vessa. The elf family defaults Saelith and Lethorin sit close to Queen Saelin and the archivist Leth, which hints at a family link canon never makes. Other near pairs: Orun / Oru Reedwake / King Oren, Tovin / Tovren, Mila / Mira Venn / Miri Ashby, Hal / Hale Bracer, Pellow / Pellit Brass, Iven Rook / Evin Fold, and Tessa Highroad / Tess Ward. validate_design.py does not check NPC names.

Evidence.
- `data/opening_family_cast.csv` ORIGIN_HUMAN_P2: "Vessa Varn".
- `06-Peoples-NPCs-and-Dialogue.md` line 384: "Vessa is a gnome engineer whose work redirects wagons".
- `data/npcs.csv` lines 63-64 vs 91-92: Saelin vs Saelith; NPC033 Leth vs Lethorin.

Suggested fix. Rename the worst defaults. The family names are marked as reviewable defaults, so this is cheap. Start with Vessa Varn, Saelith and Lethorin, then one name from each near pair. Add a warning-level NPC display-name check to validate_design.py (exact match plus the same first four letters).

Question for Tyler: May I rename the default family names that clash with existing characters, starting with Vessa Varn?

### 22. Shared surnames and backstories suggest ties canon never explains (Fen, Vale, Hesta and Breon)
Type: gap / missing. Severity: minor.

What is wrong. Ashby and Storn are already explained in npcs.csv. Some overlaps are not. Iria Fen (R03 materials merchant) shares a surname with Jory and Nalo Fen. Four unrelated Vales exist: Deme, Suri, Ari and Maren Vale (the last in a source). Nothing says outright that Ysel and Sirin Glassmark are related. The biggest open question is Hesta and Breon. Breon's postwar line mentions "my sister", and Hesta's stakes include "family protection", but canon never says whether Hesta is his sister or just a go-between. Also, Breon and Tovren both left house service over a disputed order, and Nimra's colleague and Selli's relative were both changed by flow accidents. These echoes may be deliberate, but nothing marks them as such.

Evidence.
- `data/npcs.csv` line 37: "NPC105,Iria Fen,Human,R03".
- `data/npcs.csv` lines 36, 57, 68: Deme Vale, Suri Vale, Ari Vale.
- `06-Peoples-NPCs-and-Dialogue.md` line 336 (Breon): "My sister has invited me to supper."
- `data/npcs.csv` NPC022 (Hesta): "Breon's family offers a personal connection".
- `data/npcs.csv` line 75 (Tovren): "Left house service after protecting a worker".

Suggested fix. State in ch06 whether Hesta is Breon's sister. Rename Iria Fen and two or three of the Vales, or add a relationships line for each. Optionally, link the echoes on purpose (Tovren served in Breon's unit; Selli's relative is Nimra's colleague), or make them clearly different.

### 23. Ketta's vendor sits in the wrong region, and the NPC region field has no defined meaning
Type: build plan. Severity: minor.

What is wrong. One real mismatch: VENDOR04 (Ketta, materials) is in R02, but Ketta is NPC003 in R01 and her workshop is a block in Old Crown Ford. The smaller gap is that the region column in npcs.csv never says whether it means home region or first-meeting region. Nell is R02, but her home is SET01_BLOCK06. No data links each NPC to a settlement block, which rebuild step 6 (NPCs zone by zone) will need.

Evidence.
- `data/vendors.csv` line 5: "VENDOR04,Ketta,NPC003,R02,materials".
- `data/settlement_blocks.csv` SET01_BLOCK04: "Ketta and Orla workshops".
- `data/npcs.csv` line 8: "NPC007,Nell,Human,R02".

Suggested fix. Move VENDOR04 to R01/SET01, or write down that it is a second counter at the R02 depot. Define the region column, and add optional home_block and work_block columns for the levels 1-40 cast.

---

## Coverage note

Read in full: chapters 06, 14, 16, 23, 24 and 32. Data read in full or nearly in full: npcs.csv (every row), opening_family_cast.csv, opening_family_roles.csv, origins.csv, main_quests.csv, main_quest_stages.csv (objective and dialogue_actor columns), side_quests.csv (id, giver, region, levels), ambient_exchanges.csv, main_scene_lines.csv, opening_scenes.csv, quest_branches.csv, vendors.csv (id, actor, region), class_trainers.csv, companions.csv (named companions) and regions.csv.

Skimmed or searched only: ch08 (the MQ08-MQ15 cards and selected side quests), ch15 (selected S-quest lines and line 921), dialogue_lines.csv (counts per speaker plus selected rows), opening_build_dialogue.csv (about the first 43 lines), ch13 line 7, ch01 line 9, ch18 line 135, ch55/ch44/ch59 (origin and family mentions), ch28/ch30 (Oren and Saelin), design_gap_ledger.csv, OPEN-QUESTIONS.md, studio/DECISION-LOG.md, and docs/specs/rebuild (searched for NPC and family).

Not read: ch07, ch25 and ch29 beyond search hits; opening_dialogue_states.csv; lake_city_dialogue.csv; special_encounter_actors.csv beyond its header. A follow-up should check lake_city_dialogue.csv for Pellow and Ooli consistency, and opening_dialogue_states.csv for what the family claims to know.

Already known and not repeated: OQ 39 (where Gale and Pellow stand; finding 5 adds the story side), and OQ 42 and OQ 44 (the farm, Velluun). Nothing here was run in the engine. Every claim about how a runner would behave is untested. No files were edited apart from this audit section.
