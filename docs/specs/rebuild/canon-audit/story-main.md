# Canon audit: main story (story-main)

Date: 2026-10-28. Read-only audit. No canon file was edited.
Canon is `docs/review/full-game-design/` (chapters 00-60, `sources/` dated 2026-10-16 or later, and `data/`). The newest dated Tyler decision wins.
Every finding below was checked a second time against the files. Where that check showed a claim was overstated, the finding was narrowed to what really holds.
Findings already in OPEN-QUESTIONS 1-46 are not repeated, unless something new is added.

Severity count: 0 critical, 3 major, 15 minor.

---

## Major

### 1. The finale never shows how the two soul halves reach the volcano, or why the reunion is staged there
Type: plot hole. Severity: major.

What is wrong. MQ17 and MQ18 leave each soul half in a "protected anchored position" at R08 and R09. MQ19_01 then has only one bare objective. Canon's own refinement asks for a staged operation to restrain, move or link the fragments. No chapter or data row says whether the halves are carried to R11 or linked from where they are through Mother's network. No chapter shows what that step looks like. Ch30 still places the reunion at R11.
Canon also never says outright why the working must happen at the volcano. It is only implied: old restraint stations survive there, and the coalition has to hold the damaged prison anyway.
This is not a "player caused the escape" problem. Canon already says the prison was failing from earlier damage, and that the player did not cause the fracture.

Evidence.
- `08-Campaign-and-Side-Quests.md:243`: "Bring both protected positions into the coordinated network"
- `sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:66`: "Restraining, moving, or linking the fragments needs its own staged operation"
- `23-Reveals-and-Finale-Script.md:83`: "the soul half is maintained in a protected anchored position"
- `30-Cinematic-Blocking-and-Playable-Scenes.md:107`: "R11 protected reunion working"
- `sources/2026-10-16-World-History-to-Game-Opening.md:359`: "Salarn's lent power would remain within it"

Suggested fix. Expand MQ19_01 into a short staged operation that moves or links the anchored halves through Mother's restored network to the old binding stations. Add one briefing line that says why R11. One option uses the history hook at World-History:359: Salarn's lent power is stored in the prison's locks. Drawing it back restores him, and that is also why the prison's last strength fails. The coalition planned a contingency for exactly that.

Question for Tyler: Why must the reunion happen at the volcano: (a) Salarn's power is in the locks; (b) only working stations; (c) move it?

### 2. The renewed kingdom war, the cause of the whole crisis, is invisible on the main path from level 1 to 60
Type: gap or missing content. Severity: major.

What is wrong. An approved lock puts the recovery-dispute killing and the slide into organised kingdom fighting "shortly before the player's departure". Yet the opening chapter (ch32) and MQ01-MQ10 never show it. A search of ch32 for war, troop, seizure, refugee, displacement, detained and escort finds nothing. MQ08-MQ10 mention only an old war memorial. The first sign is MQ11 at level 60 ("notice seizures and displacement"). The cause and the seizure order are dealt with at MQ14 (level 74).
Canon partly wants uneven visibility. World-History:575 says the world was not one battlefield and news moved unevenly. So a quiet homestead is fine. What does not fit is zero signs at the level-40 Confluence hub. That is the same town where seizures suddenly appear at MQ11.
The house is already named (House Storn, ch16:37). The casualty's identity and the exact timing are still open (Draft-Locks:224).
Side note to check separately: Draft-Locks:226 marks the "named modern antagonist" as unadopted, but ch06 and ch08 already use Varrek.

Evidence.
- `sources/2026-10-16-Story-Draft-Locks.md:224`: "This happens shortly before the player's departure"
- `sources/2026-10-16-Story-Draft-Locks.md:224`: "casualty identity ... remain open"
- `sources/2026-10-16-World-History-to-Game-Opening.md:567`: "More troops entered disputed places. Goods were seized."
- `08-Campaign-and-Side-Quests.md:139` (MQ11): "notice seizures and displacement"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:348`: "Around 60 ... renewed warfare matters"

Suggested fix. Seed the war lightly on the main path:
- a parent's worried remark at breakfast;
- a detained messenger or delayed cargo in MQ02 and MQ03;
- displaced travellers at Dena's inn;
- armed house escorts and a seizure notice when the player reaches Confluence (MQ07_06 and MQ08);
- fish-folk and elven complaints about the fighting in MQ09 and MQ10.
Name the killed expedition member and give them a family the player can meet before MQ14. The light seeds in `sources/2026-10-16-Arc-One-Story-Recommendation.md:37` (delayed traveller, abandoned roadside camp) can be adopted without its unadopted occupation plot.

Question for Tyler: How visible is the war before 60: (a) background signs only; (b) one main scene before 40; (c) hidden until MQ11?

### 3. Quest-giver and offer data put NPCs on stages where the player cannot reach them yet (MQ05, MQ08, MQ07, SC03, MQ11)
Type: data mismatch. Severity: major (the runtime may read the giver and speaker columns directly).

What is wrong.
- MQ05. `data/main_quests.csv` names NPC007 Nell as the giver, and DIA_MQ05 gives her the offer line. But Nell is trapped until MQ05_04 ("Reach Nell's refuge", ch08:61).
- MQ08. Giver and speaker are NPC014 Maren, who speaks the Guild contract offer. Ch08:101 has the player take the Guild contract at stage 1, and ch08:104 has them meet Maren at stage 4.
- MQ07. The completion speaker is NPC001 Bartle, but the line is the Guild recommendation, which ch32:160 gives to Elda.
- SC03 "Confluence arrival" is tagged MQ08 in `data/cinematic_scenes.csv` and in ch30:27. Ch08:92 places entering Confluence at MQ07_06. So two canon chapters disagree.
- MQ11 (soft). Jory's offer line reacts to an unnamed "he" before Holt is first shown at MQ11_02. It works as foreshadowing, but it is better after stage 2.

Evidence.
- `data/main_conversations.csv` DIA_MQ05, speaker NPC007: "We counted this morning."
- `data/main_conversations.csv` DIA_MQ08, speaker NPC014: "Establish what happened..."
- `08-Campaign-and-Side-Quests.md:103-104` MQ08_04: "Meet Maren cooperatively"
- `data/main_conversations.csv` DIA_MQ07, speaker NPC001: "This recommendation names work you did."
- `data/cinematic_scenes.csv` SC03 quest MQ08, against `08-Campaign-and-Side-Quests.md:92` MQ07_06 "Enter Confluence"

Suggested fix.
- Set the MQ05 giver to the rescue dispatcher (Elda or Ketta). Move Nell's line to the stage-4 refuge.
- Set the MQ08 giver to the Guild contact (Calloway or a Guild clerk).
- Split the MQ07 completion line so that Elda speaks the recommendation.
- Retag SC03 to MQ07 (MQ07_06) in both ch30 and the data.
- Optionally move Jory's MQ11 offer line to after stage 2.
No Tyler decision is needed.

---

## Minor

### 4. The level-1 origin text names Salarn, and canon never says what Dragonites and orcs believe before the archive
Type: gap plus spoiler leak. Severity: minor.

What is wrong. Canon does not say that Dragonites or orcs already know the level-60 truth. It says they know their ancestry, that "traditions disagree", and that some revere the dragon while others fear it. So nothing in the story spoils the reveal. Two real problems remain.
(a) A leak in player-facing text. The character-creation origin rows say Dragonites were "transformed by the release around Salarn's dragon manifestation". Ch50 and the Dragonite homeland data say "Salarn's dragon half". If this text shows at race select, it gives the reveal away at level 1. That breaks ch12:23 and OR11 ("No Salarn identity reveal before MQ10").
(b) A gap. Canon never states what these peoples believe the dragon and demon are. Writers need one stated belief so that Vesk, Skarra, Mazka and both homelands stay consistent. Each of these origins also needs its own reaction line at the archive.

Evidence.
- `06-Peoples-NPCs-and-Dialogue.md:15` and `data/peoples.csv` PEOPLE05: "transformed by the release around Salarn's dragon manifestation"
- `16-Lore-Continuity-and-Knowledge.md:43`: "Traditions disagree about the two great creatures"
- `16-Lore-Continuity-and-Knowledge.md:45`: "Dragonites and orcs know their own ancestry"
- `sources/2026-10-16-World-History-to-Game-Opening.md:515`: "a being some revered as ancestral power and others feared"
- `08-Campaign-and-Side-Quests.md:133`: "The identity reveal occurs around sixty"

Suggested fix. Change the player-facing origin line to something like "transformed by the release around the western dragon". Keep the Salarn wording only in designer and data notes. Then write down the pre-archive belief and add one Dragonite and one orc archive reaction line (for example "our elders were wrong about what he is").

Question for Tyler: Before 60, do Dragonites and orcs believe: (a) wrath or killers, not Salarn; (b) secret knowledge; (c) open knowledge?

### 5. The homecoming leaves out the player's own family, even though the opening says "come home and tell us"
Type: gap or missing content. Severity: minor.

What is wrong. The family homecoming material exists. Ch24 writes a homecoming line for every origin household, and its branch table has the origin contact notice the keepsake at homecoming. But the canonical MQ20 homecoming names only Hal, Maren, Hesta, Jory, Pellow and Nell's table. It is missing from the ch23 script, SC15, `main_scene_lines` (SCENE_LINE028 is Nell only), `cinematic_shots` and MQ20_06. As written, a player can finish the game without the homestead ever being a required or signposted stop. Tyler's "leave it as is until I've played it" covers the finale direction, not this staging.

Evidence.
- `44-Opening-Adventure-Build-Handoff.md:51`: "Find out for yourself. Come home and tell us."
- `24-Conversation-State-and-Care.md:44`: "The origin contact notices the same carried choice at homecoming"
- `24-Conversation-State-and-Care.md:57`: origin acknowledgment lines, for example Anel's "You brought the road home..."
- `23-Reveals-and-Finale-Script.md:149`: homecoming list with no family
- `30-Cinematic-Blocking-and-Playable-Scenes.md:123`: "MQ20; P01 homecoming"

Suggested fix. Add a homestead beat to MQ20_06 (breakfast table mirroring OPEN01, siblings asking for the story, keepsake noticed) using the ch24 lines. Make it required or clearly signposted. Add it to `main_scene_lines` and add a shot to SC15 / `cinematic_shots`.

Question for Tyler: Final scene: (a) homestead, then Nell's table; (b) family invited to Nell's table; (c) family optional?

### 6. No line tells the player the coalition's plan changed from "repair the prison" to "kill him"
Type: missing dialogue. Severity: minor.

What is wrong. The design answer is settled: kill Ashkarath, no reseal. The Last Working restores Salarn while crews hold the failing prison, with a battle plan in case it opens. The old war could only bind him. But around levels 40-80 the player hears "repair the prison using a credible source of divine-scale power", and no later line closes that thread. The refinement asks Mother to explain the difference between the old containment plan and the present contingency. The ch15 MQ19 entry has only an Offer and a Completion line. `main_scene_lines` has no MQ18/MQ19 briefing.

Evidence.
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:246`: "repair the prison using a credible source of divine-scale power"
- `sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:67`: "Let Mother explain the difference between the first war's containment plan"
- `16-Lore-Continuity-and-Knowledge.md:53`: "not another reseal"
- `sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md:18`: "a credible contingency if the failing prison opens"

Suggested fix. Write one Mother briefing line for MQ18_06 or MQ19 from canon content. For example: the old war could only bind him; now we restore Salarn while crews hold the prison; the disruption teams exist because he will likely break out, and this time he must die. Put it in the ch15 MQ19 conversation and in `main_scene_lines`. No Tyler question is needed, because canon already answers it.

### 7. Canon requires permanent death to be "demonstrated before the climax", but the player never sees the test
Type: gap or missing content. Severity: minor.

What is wrong. How the kill becomes possible is planted (MQ12 "kill opening ... early evidence", MQ19 "observed defense-rebuilding limits", ch16:53). The death criteria are written in ch09:99. But no stage before MQ20 shows the player those criteria, or that a god's sustaining pattern can end for good. Ch23:67 says the MQ12 test "is not proof the coalition can kill a god". So the MQ20 confirmation rests on a test the player has never seen.

Evidence.
- `sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md:65`: "the means of establishing permanent death must be demonstrated before the climax"
- `23-Reveals-and-Finale-Script.md:67`: "is not proof the coalition can kill a god"
- `23-Reveals-and-Finale-Script.md:141`: "Mother records no coherent enemy shaping"

Suggested fix. In MQ19, have Mother state the death reading ahead of time (the sustaining pattern ends, the crossing collapses, no coherent shaping), drawing on the MQ12 readings. Optionally, in the MQ09 or MQ11 archive scenes, link Ashkarath's dead world (already canon at ch06:384 and ch16:21) to the idea that a god's pattern can end. Script and stage text only. No Tyler decision.

### 8. Maren, the "recurring partner", drops off the main path after MQ08
Type: gap or missing content. Severity: minor.

What is wrong. Maren is billed as the recurring partner, but she has no main-quest stage or script line after MQ08_04. The sources give her later main-path beats that never reached ch08, ch23 or the stage data: questioning the elven rulers at MQ10, pressing for action after MQ13, and an emotional action in the 80-100 finale. Her personal arc lives only in optional side quests S33, S34 and S81 and two ambient lines. Her challenge at the archive was given to the player instead (ch23:31). Sharper problem: the main-path homecoming line "Maren has a living address on her map" depends on optional S34, and canon has no fallback if it was skipped.

Evidence.
- `06-Peoples-NPCs-and-Dialogue.md:164`: "Bold, impatient investigator and recurring partner"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:132`: "Maren asks why people downstream were left with warnings"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:248`: "Maren presses to turn findings into action"
- `23-Reveals-and-Finale-Script.md:149`: "Maren has a living address on her map."

Suggested fix. Add Maren to the MQ10_06 archive script, the MQ13_06 comparison and an MQ19 station or MQ20 job. Give the ch23 homecoming a version for when S34 was not done. Her lost village is already in S33 (floods), so no new backstory is needed. Linking it to the war-soul rampages would be a new story choice for Tyler.

### 9. Jory's turn from revenge is set up only in optional quests
Type: gap or missing content. Severity: minor.

What is wrong. Corin does get a main-path end state, and the uprising does act on the main path (MQ11 hearing, MQ14 delegation, MQ15 council). The gap is narrower. MQ12 and MQ13 happen away from Confluence. Nothing on the main path between MQ11 and MQ14 shows Corin pushing reprisal or Jory being tempted. That happens only in optional S43 and S44. So the MQ14 beat "Jory chooses protection over revenge" pays off something most players never saw. Canon's own recommendation already warned about this.

Evidence.
- `08-Campaign-and-Side-Quests.md:182`: "Jory chooses protection over revenge"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:154`: "Corin increasingly favors retaliation and a restored crown"
- `sources/2026-10-16-Quest-Order-Forty-to-Eighty.md:62` (S43): "Jory is forced to think beyond the relief"
- `sources/2026-10-16-Immersive-Anima-Narrative-Recommendations.md:87`: "Jory's evacuation payoff needs setup"

Suggested fix. Add one main-path stage, late in MQ11 or as a short return beat before MQ14. Corin's followers plan a reprisal raid (for example on an Asgardian depot), and Jory leans toward it before seeing that workers would die. Keep S43 and S44 as the deeper version.

### 10. Family NPC records contradict ch32's parent roles
Type: data mismatch. Severity: minor.

What is wrong. NPC251-257 are all tagged "Origin parent at the woodland family homestead", and ch32 casts them in the first-parent column. But six of the seven histories describe someone else: an older relative, an aunt, a household elder, a relative and two siblings. NPC257 Orun also lives "among the lower settlements", away from the R01 homestead. Only NPC251 Anel is written as a parent. The second-parent, brother and sister rows already exist and are fine.

Evidence.
- `32-Opening-Campaign-Continuity.md:46`: family roles table (first parent column)
- `data/npcs.csv` NPC253 Bera Stonewake: "An aunt who keeps a surface workshop"
- `data/npcs.csv` NPC257 Orun: "A sibling among the lower settlements"
- `data/npcs.csv` NPC251 Anel Varn: "A parent who repairs ferry awnings"

Suggested fix. Rewrite the six history lines as parents living at the woodland homestead, each with one line on why a family of that people lives there. Do this before rebuild story step 6 casts these NPCs. If OPEN-QUESTIONS 42 settles the homestead as a farm, add farm work to all seven (Velluun flock, Tharuun ploughing, crops; DECISION-LOG 33-34). Otherwise leave the farm out, because ch32:62 warns against a farming simulation.

### 11. No beat between the archive and MQ20 makes Ashkarath's threat felt
Type: player experience. Severity: minor.

What is wrong. Keeping Ashkarath silent until the prison breaks is a deliberate rule, and the archive plays his recorded curse at about level 60. The gap is narrower. From the archive to MQ20, no stage puts his threat in front of the player through objects or readings. The finale relies on defense-rebuilding workings "already demonstrated in the campaign" (09:97, 16:53), but the main quests only point to "observed defense-rebuilding limits" in MQ19 and never say where they were shown.

Evidence.
- `sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md:59`: "Ashkarath can act through that actual breach"
- `08-Campaign-and-Side-Quests.md:248`: "observed defense-rebuilding limits"
- `15-Quest-Conversations-and-Ambient-Life.md:967`: "Ashkarath claims again"

Suggested fix. Add indirect beats only, no voice and no influence:
- in MQ12, the prison readings show his restrained but rebuilding pattern behind the intact seal;
- in MQ16 or MQ18, foreign stone reacts as the prison weakens;
- in MQ19, name the exact demonstration of his workings that the finale reuses.
Do not add whispers or faction manipulation. Canon forbids that before the breach (Final-Chapter:59, Story-Levels-40-80:44, 194, 238).

### 12. The final battle gives the recurring cast no jobs, and Mother's "costs" are never shown
Type: player experience. Severity: minor.

What is wrong. The rescues give Vesk, Mazka, Gorrum, Skarra, Brannoch and Tilli clear jobs, but the MQ20 battle script names only Mother, Salarn, Ashkarath and generic crews. No regional hero holds a station or speaks during the climax, though the source asks for distinct jobs at the Broken Seal. Mother "survives with costs", but those costs are only hinted at ("commits her surviving connections", "still needs care"). Nothing concrete is shown.

Evidence.
- `sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md:57`: "Regional heroes have distinct jobs"
- `23-Reveals-and-Finale-Script.md:111-145`: battle names Mother, Salarn and workers only
- `08-Campaign-and-Side-Quests.md:263`: "Mother survives with costs"

Suggested fix. Add a station roster to MQ19_04 and one call-out per hero in MQ20. For example: Brannoch on a lock station, Nimra on the channel feed, Gorrum on the approach, Vesk and Mazka at the soul positions, Pellow on discharge water, Hesta and Jory on crew dispatch, Maren on the scouting relay. Show one concrete Mother cost (lost Little Sentinels or a dark relay) in the after-death or homecoming scene.

### 13. After the night clash there is no family follow-up, and "write when you reach town" is never paid off
Type: continuity gap. Severity: minor.

What is wrong. The clash is in the distant sky, a full day's walk from home, so there is no real plot hole. The 156 m map offsets in ch44 are draft candidates at game scale. Canon keeps the family reachable, but the only home-return line is generic and ignores the clash. Ch32 promises optional family contact later that acknowledges the night, but no beat, line or quest delivers it. The parent's "Write when you reach town" (OPEN04) is never paid off in the town and inn beats (OPEN15-17).

Evidence.
- `32-Opening-Campaign-Continuity.md:72`: "Optional family contact later can acknowledge the frightening night"
- `44-Opening-Adventure-Build-Handoff.md:60`: "Back for something, or back to tell us?"
- `44-Opening-Adventure-Build-Handoff.md:123-127`: home [0,0,0], camp [120,0,100], "drawing-board candidates"
- `sources/2026-10-16-World-History-to-Game-Opening.md:597`: "Roughly a day into the journey"

Suggested fix. Add a post-clash version of the home-return line. Add an optional "write home" action at the inn or at Elda's, using the keepsake letter if the player took it. Add a short family reply letter early in MQ03. When the map offsets are surveyed, put a ridge or tree cover between home and camp. This fills in what canon already intends, so no Tyler decision is needed.

### 14. Brannoch's "earlier introduction" is paid off but never staged
Type: gap or missing content. Severity: minor.

What is wrong. The 40-80 source says Brannoch's earlier introduction pays off at MQ12. The only earlier introduction is an optional late visit in the opening sources ("If used..."). The governing chapters never place it: there is no Brannoch in ch32, in ch08 MQ07 or in the ch15 opening conversations. As written, the player first meets him at level 65, and the payoff points at nothing. Ketta's respect for him needs no scene, because she is a dwarf who knows her own clan's leader.

Evidence.
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:182`: "Brannoch's earlier introduction now pays off"
- `sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md:155`: "If used, Brannoch ... visits to inspect the renewed trade connection"
- `08-Campaign-and-Side-Quests.md:83-94`: MQ07 stages with no Brannoch

Suggested fix. Either add his optional inspection visit to MQ07_03 or MQ07_04 (one scene plus a saved introduction flag for MQ12), or reword MQ12 so Ketta makes the introduction.

### 15. Two key scene lines exist in two versions (Tilli at MQ11, the prison break at MQ20)
Type: contradiction (text drift). Severity: minor.

What is wrong. Tilli's date-correction line in ch23 ends "We have the earlier repair records. We are here to restore a safe connection." In ch15, `main_scene_lines` (csv and json, SCENE_LINE012) and `build_dialogue.py` it ends "You held the binding. We are here to help you understand what remains." The MQ20 line also drifts: ch23 says "Keep the working alive", the others say "Protect the working" (SCENE_LINE023).
"The war is over" is not itself wrong. Mother is speaking from inside her own Sealing War evacuation. Adding a note that a new conflict has started is an optional writing improvement.

Evidence.
- `23-Reveals-and-Finale-Script.md:45`: "We have the earlier repair records."
- `data/main_scene_lines.csv` SCENE_LINE012: "You held the binding. We are here to help you understand"
- `23-Reveals-and-Finale-Script.md:115`: "Keep the working alive"
- `15-Quest-Conversations-and-Ambient-Life.md:965`: "Protect the working"

Suggested fix. Pick one wording per line and sync ch23, ch15, `main_scene_lines.csv/.json` and `build_dialogue.py`. The ch15/data wording is already in three places, so it is the cheaper choice. Optionally add "Another has started" to Tilli's line.

### 16. Hesta's "independent office" appears when the player arrives in Asgard, before she earns it
Type: contradiction (timing). Severity: minor.

What is wrong. Hesta's independent role is the payoff at the end of MQ14. Her own room with a window comes after the war. But the MQ14 arrival shot has her opening "the independent office", and ch28 lists it as a fixed room in the Asgard blockout.

Evidence.
- `30-Cinematic-Blocking-and-Playable-Scenes.md:71`: "Hesta opens the independent office"
- `28-Settlements-and-Service-Blockouts.md:135`: "Hesta independent office" in the Asgard terrace blockout
- `08-Campaign-and-Side-Quests.md:183-184`: "establish Hesta's independent role"
- `06-Peoples-NPCs-and-Dialogue.md:259`: "I found a room with a window."

Suggested fix. Rename the arrival room in ch30 shot 3 and ch28 to Hesta's archive or copy room. Treat "independent office" as a later state of that room, unlocked at the end of MQ14, or as the separate postwar room from ch23 and S72.

### 17. The calibration instrument and the reason to go to Asgard are missing from the builder-facing quest cards
Type: cross-reference gap. Severity: minor (levels 60-79, outside the current 1-40 build).

What is wrong. The story sources give the reason to go to Asgard: the instrument is held under disputed Asgardian-house custody. But ch08's MQ12 and MQ13 cards, `main_quest_stages` (MQ12_06, MQ13_06), `main_quests` and `main_conversations` never mention it. The first mention on the cards is MQ14_06. A builder working only from the cards has no reason to go to Asgard.

Evidence.
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:250`: "held under disputed Asgardian-house custody"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:28`: "securing the old instrument now requires confronting its custodians"
- `08-Campaign-and-Side-Quests.md:172`: MQ13 lasting result, no Asgard hook
- `08-Campaign-and-Side-Quests.md:184`: first mention, "Record joint instrument custody"

Suggested fix. Add the instrument to the MQ12_06 return stage (the readings show the plan needs it). Add it to MQ13_06 or the MQ13 completion line (it is under disputed house custody, and settling that openly means going to Asgard). Mirror both in the csv and json data. Keep "House Storn" marked provisional, as the source does (:367).

### 18. The MQ12 test sample and the MQ13 "controlled signal" have no named source
Type: plot hole (clarity). Severity: minor.

What is wrong. The three descriptions of the MQ12 test agree: a damaged nonliving sample carrying an imposed pattern. Mother can already communicate from MQ11. Two small gaps remain. Canon never says where the sample came from or how its pattern compares to Ashkarath's curse. MQ13_05's "controlled signal" has no named device. It is presumably the MQ12 method carried west by the crew Skarra watched, but no file says so. The refinement openly leaves these as playable-design details.

Evidence.
- `08-Campaign-and-Side-Quests.md:156`: "small isolated interruption test on hostile shaping"
- `sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:63`: "comparable imposed Anima pattern"
- `08-Campaign-and-Side-Quests.md:169`: "Observe the demon's response to a controlled signal"

Suggested fix. In the MQ12_05 stage text, name the sample's origin (for example an old-war bound relic or foreign-stone shard kept in the seal-works archive). In MQ13_05, name the signal as the MQ12 interruption rig or record, run by the dwarven crew with Mother on Tilli's channel. Flavour fix only.

### 19. Homeland familiarity lines exist only for fish-folk and elf players
Type: gap (authoring detail). Severity: minor.

What is wrong. Canon sets a general rule: a native player gets familiarity acknowledged plus optional detail, not a separate campaign. Ch05:31 applies it to Asgardians. But `main_conversations` and `main_scene_lines` have no per-origin rows. The fish-folk (MQ09) and elf (MQ10) notes appear only in the story text. No lines exist for a dwarf at the Great Gate (MQ12), Dragonite or orc players in MQ13, MQ17 and MQ18, an Asgardian at the House Storn hearing and cliff-city arrival (MQ11, MQ14), or a human in the uprising (MQ11).
Separate check: ch05:31 says start markers are family homes or lower settlements, while `data/origins.csv` starts all seven origins at the R01 woodland homestead.

Evidence.
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:76`: "a fish-folk player receives acknowledgment of familiarity"
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:112`: "including an elf whose familiarity is acknowledged"
- `05-World-and-Map-Placement.md:31`: "Their familiarity changes dialogue without spoiling the tour."

Suggested fix. Add one optional familiarity line or choice per homeland arc to `main_conversations`, following the existing rule. Start with Asgardian-player lines for the House Storn hearing.

---

## Coverage note
Read in full: ch08 lines 1-340 (all 20 main quest cards and S01-S10), ch16, ch23, ch32, ch30, ch44, ch06 lines 20-397 (core cast), ch15 lines 753-987 (all main scenes and story lines).
Sources read in full: Story-Draft-Locks, Story-Levels-Forty-to-Eighty, First-City-and-Guild-Investigation, Final-Chapter-Eighty-to-One-Hundred, Story-Working-Lock-Through-Eighty, Story-Continuity-Review.
Partly read: World-History-to-Game-Opening (lines 540-628, plus a search of the binding and lock lines), Whole-Campaign-Quest-Refinement (lines 45-80), Quest-Order-Forty-to-Eighty (lines 55-70, plus a search), Opening-Story-Levels-One-to-Forty (search only).
Data checked: main_quests, main_quest_stages, main_conversations, main_scene_lines, cinematic_scenes, regions, npcs (givers and family rows), side_quests (selected rows), native_creature_names (search), design_gap_ledger and whole_design_review (search).
Checked OPEN-QUESTIONS 1-46 and the DECISION-LOG 2026-10-27 entries to avoid repeats. Of the shared-world ending, only OQ3 overlaps, and it is not repeated. OQ42 (homestead as a farm) is referenced in finding 10, not repeated.
Not read: the side-quest body of ch08 past line 340, ch15 side-quest conversations, Arc-One-Story-Recommendation (cited from the verifier only), Four-Ending-Options (superseded), Story-Continuity-Audit, the MMORPG research handbook.
Findings 1-19 were each checked a second time. Overstated parts were cut, and the verdicts are reflected in the text above. No canon file was edited.
