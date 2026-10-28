# Canon audit: extra dialogue and knowledge sweep

Area: who speaks each line, what they know when they say it, and whether the dialogue data matches the chapters and the game.
Date: 2026-10-28. Read-only audit. No canon file was edited.
Severity order: critical, major, minor. No critical findings. One major. The rest are minor data and wording fixes.
Three findings need Tyler (numbers 9, 12 and 16). Each has a one-line question.

---

## 1. The level-60 reveal script and other lines from the chapters are not in any data file, and the game does not load four dialogue files

Type: build-plan. Severity: major.

What is wrong:
- Most of the dialogue written in the chapters was never copied into the data catalogues.
- Ch23's archive testimony is missing from the data: King Oren's and Queen Saelin's lines, Archived Ashkarath's lines, the player's questions and Mother's extra lines. Oren and Saelin each have only a one-line greeting in dialogue_lines.csv (NPC201_greeting, NPC202_greeting).
- main_scene_lines.csv only has a short "Archive reveal" scene: Nimra's SCENE_LINE010, plus SCENE_LINE023/024.
- Also missing: ch19's Lilt unsafe-leap line and Mother's "dents" line (around lines 35-37), and ch24's homecoming and care lines.
- The v4.3 DialogueRunner loads only seven sources. No v4.3 .gd, .tscn, .tres or .json file references dialogue_lines (208 rows), main_scene_lines (29 rows), ambient_exchanges or lake_city_dialogue.
- Step 6 of the rebuild plan says only "Story, characters and NPCs, zone by zone from canon". It does not name either job.

Evidence:
- 23-Reveals-and-Finale-Script.md, archive scene: Archived Ashkarath: "Then turn against yourself." (no hit in data/*.csv)
- 19-Mother-Sentinel-and-Living-Items.md around line 35: "a remarkable collection of dents" (no hit in data)
- 24-Conversation-State-and-Care.md line 57: "You brought the road home on everything you are wearing." (no hit)
- 24-Conversation-State-and-Care.md line 50: "You may choose a better day." (no hit)
- game/scripts/campaign/dialogue_runner.gd lines 26-32: only SRC_OPEN, SRC_STATES, SRC_MAIN, SRC_SIDE, SRC_NPCS, SRC_CAST, SRC_ROLES.
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md step 6: "Story, characters and NPCs, zone by zone from canon"

Suggested fix:
- Add an archive scene catalogue (or extend main_scene_lines) with the full ch23 script, keyed by speaker id and stage (MQ10_06, MQ11_06).
- Add the ch19 and ch24 lines to dialogue_lines.csv with proper states. One lantern line already exists (LANTERN_MARK).
- Add two named tasks to step 6: "copy chapter-authored lines into data" and "wire dialogue_lines, main_scene_lines, ambient_exchanges and lake_city_dialogue into the runner".

---

## 2. Quest speakers are copied from the giver onto every stage, so absent characters give offers

Type: plot-hole. Severity: minor.

What is wrong:
- build_campaign.py line 37 sets dialogue_actor to the quest giver for every stage of every main quest. Only MQ01 is overridden (finalize_design.py line 122).
- main_conversations.csv then uses that giver as the speaker of each offer and completion.
- MQ05: the offer is credited to Nell (NPC007). She is trapped below until MQ05_04. Ketta already says she will send the rescue at the end of MQ04.
- MQ08: the offer is credited to Maren (NPC014). The player first meets her at MQ08_04, after the Guild contract and the witnesses (ch32 line 166).
- Smaller: DIA_MQ01's completion is spoken by the origin parent, who is not at the dawn camp.
- Not problems: the Mother scene (ch23 and ch15 already script Tilli and Mother), Vesk on MQ13, and the MQ02 completion timing.

Evidence:
- main_conversations.csv DIA_MQ05 offer (Nell): "We counted this morning."
- main_quest_stages.csv MQ05_04: "Reach Nell's refuge, count survivors"
- main_quest_stages.csv MQ08_04: "Meet Maren cooperatively"
- main_conversations.csv DIA_MQ08 offer (NPC014): "Establish what happened and which routes remain unsafe."
- main_conversations.csv DIA_MQ01 completion (NPC251): "You still need water, shelter and a road."

Suggested fix:
- Give the MQ05 offer to Ketta (or the rescue lead) and the MQ08 offer to a Guild clerk or Calloway.
- Turn the DIA_MQ01 completion into a journal line or a remembered line.
- Make dialogue_actor a per-stage field, or rename it quest_owner so the build stops treating it as the speaker.

---

## 3. Side quests S25 and S24 have impossible or wrong speakers

Type: plot-hole. Severity: minor.

What is wrong:
- S25 "The Camp Above the Mist" happens on the first day, before the first clash, at levels 1-5. Its giver is Bartle (NPC001). The player first meets Bartle at MQ02_01, after the clash. He cannot offer it in its own window.
- S24 "Work on Their Own Terms" is given by Mila (NPC205), the rescued worker. Her offer and return lines talk about the workers, herself included, from outside. They read like a third party such as Nell.
- Ch15 names no speakers here, so only the data rows are wrong.

Evidence:
- 32-Opening-Campaign-Continuity.md line 435: "When: Before the first clash. Level 1-5."
- side_conversations.csv DIA_S25 (NPC001): "There is an old camp above the mist."
- main_quest_stages.csv MQ02_01: "Find Bartle holding a frightened pack animal"
- side_conversations.csv DIA_S24 (NPC205): "They have picked the work."
- side_conversations.csv DIA_S24 completion: "the surface shop has a mason"

Suggested fix:
- Make S25 a self-found detour with player or journal lines and no giver. Ch08 already lists its prerequisite as "local discovery".
- Give S24 to Nell (NPC007), or rewrite Mila's lines in the first person.

---

## 4. Ambient exchanges have no story gate, use display names, and miss the pair canon asks for

Type: data-mismatch. Severity: minor.

What is wrong:
- All 14 rows in ambient_exchanges.csv have the same condition: both speakers present. None has a quest gate.
- Some lines only make sense after an outcome and would spoil it if played early:
  - AMB14 (Bartle and Maren) needs S34 done.
  - AMB11 (Mazka and Rusk) needs S68 done.
  - AMB12 (Hesta and Breon) most likely needs S42 done.
  - AMB13 (Mother and Tilli) copies Mother's postwar line.
- AMB10 (Vesk's lit windows) is fine without a gate.
- Speakers are stored as display names. dialogue_lines.csv uses NPC ids.
- Ch06 asks for a Pellow and Nimra water exchange. None exists.

Evidence:
- ambient_exchanges.csv AMB14 Maren: "Put it on the map. I am making room for those."
- ambient_exchanges.csv AMB13: "No active retreat on this channel."
- ambient_exchanges.csv speaker_a column: "Old Tobin", "Elder Skarra"
- 06-Peoples-NPCs-and-Dialogue.md line 388: "let Pellow ask Nimra for the downstream reading"

Suggested fix:
- Add speaker_a_id, speaker_b_id and required_flags columns.
- Gate AMB11, AMB12, AMB13 and AMB14.
- Add a Pellow and Nimra row.

---

## 5. Pellow's first line hints at the hidden lake city 35 levels early, and MQ09 forgets the earlier meeting

Type: contradiction. Severity: minor.

What is wrong:
- Pellow (NPC015) gives S09 and S10 in R01 at levels 10-17.
- His only first_meeting line hints at the submerged homes. Nothing gates it on MQ09, so a level-10 player could hear it.
- Ch06 and ch47 say no line should recite a secret before its reveal.
- No MQ09 line remembers the S09/S10 fishing trip. The source says the trader should become "a future waterway contact".
- OQ39 covers only where Pellow stands. The knowledge leak and the missing callback are new.

Evidence:
- dialogue_lines.csv NPC015_first_meeting: "The lake is the roof."
- 47-Fishfolk-Hidden-Lake-Cities.md line 22: "Before discovery the player sees stilt streets"
- side_quests.csv S09: R01, giver NPC015, levels [10, 17]
- sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md line 194: "the trader becoming a future waterway contact"

Suggested fix:
- Give Pellow a surface-only first-meeting line for S09/S10.
- Play "the lake is the roof" only from MQ09_02 onward.
- Add an "S10 done" version of LAKE_LINE01 and the MQ09 offer that remembers the fish.

---

## 6. Every main-quest knowledge gate says "before MQ10", but the reveal is at MQ10_06

Type: data-mismatch. Severity: minor.

What is wrong:
- All 20 rows of main_conversations.csv carry the same gate, worded at quest level.
- MQ10 runs from level 51 to 60. The identity reveal is its last stage.
- A literal build could unlock identity-aware barks, recaps and journal text as soon as MQ10 is accepted.
- Canon has no named reveal flag.
- Side quests have no knowledge_gate field and no identity content, so they are not at risk.

Evidence:
- main_conversations.csv knowledge_gate: "No Salarn split identity before MQ10"
- main_quest_stages.csv MQ10_06: "discover one soul split"
- 16-Lore-Continuity-and-Knowledge.md line 43: "The archive sequence around sixty"

Suggested fix:
- Reword the gate to "before MQ10_06 complete".
- Define one runtime flag set when MQ10_06 completes (for example salarn_identity_known). All dialogue and journal checks read that flag.

---

## 7. The final escaped-god battle offers "return when ready"

Type: player-experience. Severity: minor.

What is wrong:
- All 20 main quests copy the same three placeholder choices.
- The DIA_MQ20 offer comes mid-emergency, after the commit. Offering to leave there breaks ch23 and the row's own urgent_rule.
- MQ05, MQ17, MQ18 and MQ19 open before the action starts, so deferring is fine there.

Evidence:
- main_conversations.csv DIA_MQ20 choices: "Return when ready at a safe pause"
- main_conversations.csv DIA_MQ20 urgent_rule: "Do not offer unrelated work during an active rescue"
- 23-Reveals-and-Finale-Script.md line 109: "Once committed, the operation becomes continuous with checkpoints."

Suggested fix:
- Give DIA_MQ20 a no-defer choice set: continue, plus a recap through the journal.
- Optionally, write choices per quest so the data enforces the urgent rule.

---

## 8. "active_work" and "work_complete" lines describe one quest but are not linked to it

Type: data-mismatch. Severity: minor.

What is wrong:
- Each NPC has one active_work line and one work_complete line, with no quest or stage key (build_people.py lines 48-49).
- Several of these lines describe one event:
  - NPC004 Elda's line fits only MQ06, but she gives 9 other quests.
  - NPC024 Vesk's line fits MQ17, but he gives MQ13 first.
  - NPC018 Tilli's line fits only MQ11_06.
- Canon never says when these states fire. Ch24 routes completions to the per-quest return exchange. That leaves these lines unrouted.

Evidence:
- dialogue_lines.csv NPC004_work_complete: "Iven's contract ends here."
- dialogue_lines.csv NPC024_work_complete: "For a moment it stopped fighting us."
- dialogue_lines.csv NPC018_work_complete: "She knows the date now."
- 24-Conversation-State-and-Care.md: "Unless a character has a specific authored progress line"

Suggested fix:
- Bind each event-specific line to its quest: NPC004 to MQ06, NPC024 to MQ17, NPC018 to MQ11_06. Or fold these lines into the per-quest conversation rows.
- Write the routing rule into ch24.

---

## 9. The renewed kingdom war never comes up in dialogue at levels 1-40

Type: plot-hole. Severity: minor. Needs Tyler.

What is wrong:
- Canon says the renewed kingdom war started shortly before play and stirs the clash at level 1.
- No level 1-40 dialogue or quest data mentions the war. That covers the family, Bartle, the opening states, the side quests and the ambient exchanges.
- Seizures and displacement first appear at MQ11_01.
- The 1-40 source keeps the instrument plot out of the opening on purpose. But nothing says what ordinary people know about the war.
- Withdrawn: canon has no missing ceasefire state. The MQ14 truth says the war "does not vanish overnight". Holt, Varrek and Corin already have lines for after MQ14.

Evidence:
- 16-Lore-Continuity-and-Knowledge.md line 37: "Leaders escalate through deployments, seizures and reprisals."
- sources/2026-10-16-Story-Continuity-Audit.md line 11: "damage to the prison shortly before play"
- main_conversations.csv DIA_MQ01 offer: "You wanted to see what the world has to offer."
- main_quest_stages.csv MQ11_01: "notice seizures and displacement"

Suggested fix:
- Decide how near the war feels at levels 1-40.
- Then add 2-4 low-key references, such as a road warning, a family worry, or a Bartle delivery delayed by a seizure.

Question for Tyler: At level 1, is the war a distant rumour, a family worry, or absent until level 60?

---

## 10. Designer notes and NPC bios are stored as spoken lines

Type: data-mismatch. Severity: minor.

What is wrong:
- Five antagonist postwar lines are third-person design rules, not speech: NPC006, NPC020, NPC021, NPC023 and NPC027. build_people.py line 48 copies postwar_state into the spoken postwar line. Ch06 line 83 prints one as a quote.
- All 7 trainer practice lines (NPC151-157) are the trainer's own third-person bio with "Try it on the target..." added on the end (build_services.py line 84).
- Lower priority: 21 vendors share one identical shop line. All 93 side quests share one repeat_line, which works as a system line but leaves no quest its own repeat line.

Evidence:
- dialogue_lines.csv NPC006_postwar: "he is not a secret final-boss servant"
- dialogue_lines.csv NPC021_postwar: "Disarmed and held for an accountable hearing"
- dialogue_lines.csv NPC152_practice: "Former courier whose careful preparations matter more"
- build_services.py line 84: line=history+' Try it on the target...'
- side_conversations.csv repeat_line, all rows: "The work is recorded in your journal; no reward repeats."

Suggested fix:
- Write first-person postwar lines for the five antagonists. Keep the rules only in npcs.csv postwar_state. Update ch06 to match.
- Write one practice line per trainer.
- Optionally, give vendors and side quests their own lines.

---

## 11. Some characters have more than one first-meeting line, and ch15 and ch23 word the reveal differently

Type: contradiction. Severity: minor.

What is wrong:
- dialogue_lines.csv has NPC001_first_meeting for Bartle and DENA_INTRO tagged first_meeting. Both compete with ch44's authored OPEN10 and OPEN17 first lines.
- The current runner uses the OPEN lines, so there is no double greeting today. But any system reading the first_meeting state could greet a second time.
- ch15 and main_scene_lines.csv do not match ch23 on two reveal lines. The meaning is the same in each pair, but the words differ.

Evidence:
- dialogue_lines.csv NPC001_first_meeting: "I can sell you a map."
- opening_build_dialogue.csv OPEN_LINE_017: "Easy now. We are both still here."
- main_scene_lines.csv SCENE_LINE012: "You held the binding."
- 23-Reveals-and-Finale-Script.md line 45: "We have the earlier repair records."
- ch15 line 965 "Protect the working" vs ch23 line 115 "Keep the working alive"

Suggested fix:
- Retag NPC001_first_meeting and DENA_INTRO to a later state, such as a town greeting or the S26 hook, or mark them superseded by OPEN10 and OPEN17.
- Make ch23 the source for the reveal lines, and update ch15 and main_scene_lines to match.

---

## 12. Opening gaps: some choices have no reaction line, and the new homestead guide has no role or lines

Type: gap-missing. Severity: minor. Needs Tyler.

What is wrong:
- OPEN06 has no "meal:" reaction lines. The runner's labels are marked PROVISIONAL.
- OPEN16 has no Bartle line handing the player to Dena. Only Dena's "Bartle has explained enough" implies it.
- OPEN17 has only toast:accept. A brief acknowledgement is allowed but not written.
- OPEN12 has no cargo:two line. This is optional polish.
- Tyler's 2026-10-27 homestead starter guide has no role in opening_family_roles.csv and no lines.
- The HUD council already flagged the guide's missing open question, and it is rebuild step 4. Only the dialogue-data side is new here.

Evidence:
- dialogue_runner.gd around line 47: OPEN06 prefix "meal:" (no meal: rows in data)
- opening_build_beats.csv OPEN17: "Share or briefly acknowledge the toast"
- opening_build_beats.csv OPEN16: "Bartle directs the player to Dena"
- DECISION-LOG.md 2026-10-27: "a family member at the homestead as the starter guide"

Suggested fix:
- Add the meal, toast:brief, cargo:two and Bartle-to-Dena lines.
- Choose the guide's family role, then write a short hint-line set that follows ch11's single hints switch.

Question for Tyler: Which family member is the homestead starter guide: a parent, the brother or the sister?

---

## 13. Origin family: the NPCs used as "Parent A" are still described as aunts, siblings and elders

Type: contradiction. Severity: minor.

What is wrong:
- npcs.csv gives NPC251-257 the role "origin parent", and opening_family_cast.csv binds them as ROLE_PARENT_A.
- Their history text still calls five of the seven something else: an aunt (Bera), a sibling (Nemi, Orun), an older relative (Thaelor) or a household elder (Ilu). Yval is just "a relative".
- For the orc origin, the parent is described as a sibling and sits beside a separate brother and sister.
- opening_family_roles.csv still says names are unselected and forbids reusing an NPC as a parent. The cast file does both.

Evidence:
- npcs.csv NPC256 history: "A sibling in a roadside diaspora household"
- npcs.csv NPC253 history: "An aunt who keeps a surface workshop"
- opening_family_cast.csv ORIGIN_ORC_P1: ROLE_PARENT_A, NPC256, Nemi
- opening_family_roles.csv names: "do not reuse an unrelated NPC"

Suggested fix:
- Rewrite the NPC251-257 histories as parents, keeping their professions.
- Update the names note in opening_family_roles.csv to point at opening_family_cast.csv.

---

## 14. Opening state lines: every "decline" copies "resume", and Journal lines mix voices

Type: data-mismatch. Severity: minor.

What is wrong:
- In all 17 opening beats, the decline line is a word-for-word copy of resume. Ch55 line 83 promises separate decline text. The copies still work as reminders.
- The JOURNAL speaker tag covers three kinds of line: first-person diary, second-person prompts, and the UI string "Conversation paused."
- OPEN05-07 tag first-person self-talk as PLAYER, so OPEN09's offer and repeat lines are tagged inconsistently.
- The OPEN04 repeat line is spoken by Parent B, but the matching return line belongs to Parent A.

Evidence:
- opening_dialogue_states.csv OPEN08_STATE_DECLINE: "The solid shelter is still there."
- opening_dialogue_states.csv OPEN09_STATE_OFFER (JOURNAL): "My pack is here."
- opening_dialogue_states.csv OPEN08_STATE_OFFER (JOURNAL): "Falling branches. Reach the solid shelter."
- OPEN04_STATE_REPEAT (ROLE_PARENT_B) vs OPEN_LINE_014 (ROLE_PARENT_A)

Suggested fix:
- Split JOURNAL into JOURNAL (diary) and HINT or SYSTEM (prompts and UI strings).
- Retag the OPEN09 offer and repeat lines as PLAYER.
- Write real decline lines, or state in ch55 that decline reuses resume on purpose.
- Use one parent for the OPEN04 return.

---

## 15. Lake-city dialogue: unnamed speakers, an unwritten Ooli introduction, and an unclear host label

Type: gap-missing. Severity: minor.

What is wrong:
- The lake missions say a named quaykeeper or caretaker will be cast, but no Neravel NPC exists. LAKE_LINE05-07 use generic labels.
- LAKE_LINE05 plays during the reveal stage under a label that contains the city name.
- The NQ01_01 Ooli introduction is unwritten. So is the NQ02_03 greeting to Pellow.
- host_contact NPC015 reads as if Pellow hosts in the north. The same row already says southern contacts only send letters, so only the column label is unclear.

Evidence:
- lake_city_dialogue.csv LAKE_LINE05 speaker: "Neravel quaykeeper"
- lake_city_missions.csv NQ01_01: "Read Ooli's optional introduction after MQ09"
- lake_city_missions.csv NQ01 host_contact: NPC015
- 47-Fishfolk-Hidden-Lake-Cities.md line 11: "they do not appear in two cities at once"

Suggested fix:
- Add one or two named Neravel NPC records.
- Give LAKE_LINE05 a speaker tag without the city name.
- Write the Ooli letter and the Pellow greeting and reply.
- Rename host_contact to something like letter_contact.

---

## 16. The player character has spoken lines, but nothing says whether they are voiced

Type: decision-conflict (a deferred gap, not a clash). Severity: minor. Needs Tyler.

What is wrong:
- The player speaks: 7 PLAYER rows in opening_build_dialogue.csv, Player rows in main_scene_lines.csv, and replies in ch23.
- Canon defers voice production, and the rule is subtitles first. It never says whether the player character will ever be voiced, or how to fit 7 peoples and no forced gender.
- The 2026-10-27 note about Tyler's own voice comes from sound-design research about creature calls and foley. It probably does not mean player dialogue, but it is worth confirming.

Evidence:
- opening_build_dialogue.csv OPEN_LINE_039 (PLAYER): "To finding the road less lonely than I expected."
- main_scene_lines.csv SCENE_LINE001 (Player): "I did not expect it to answer back."
- opening_build_beats.csv OPEN04 guard: "no forced gender, race, surname"
- DECISION-LOG.md 2026-10-27: "Tyler will record his own voice and footsteps later."

Suggested fix:
- Add a provisional rule: player lines are text-only for levels 1-40.
- Add an OPEN-QUESTIONS row so Tyler can decide the long-term answer.

Question for Tyler: Should the player's lines stay text-only, or be voiced, and is your recording for effort sounds only?

---

## 17. Ketta's opening line assumes the player has a sword

Type: player-experience. Severity: minor.

What is wrong:
- Ketta's OPEN16 bench line mentions a battered sword.
- Only the Warrior (CL01) starts with a sword. The opening is written for all seven classes.

Evidence:
- opening_build_dialogue.csv OPEN_LINE_036: "We do not charge you for a battered sword."
- opening_build_loadouts.csv: CL03 EQ_01_CHANNEL_STAFF, CL04 EQ_01_BOW, CL07 EQ_01_DEVICE_BRACER

Suggested fix: Change "sword" to "gear" or "kit", or add one line per class.

---

## 18. Some default family names clash with canon characters

Type: contradiction. Severity: minor.

What is wrong:
- The human origin's default other parent, "Vessa Varn", shares a first name with the historical gnome engineer Vessa. The player will read about that Vessa in history and archive content.
- Milder near-matches: Saelith and Queen Saelin, Tovin and Tovren, Lethorin and Leth, Sova and Soven. These are style points, not contradictions.

Evidence:
- opening_family_cast.csv ORIGIN_HUMAN_P2: "Vessa Varn"
- 06-Peoples-NPCs-and-Dialogue.md line 384: "Vessa is a gnome engineer"
- opening_family_cast.csv ORIGIN_ELF_SISTER: "Saelith" vs npcs.csv NPC202 "Queen Saelin"

Suggested fix:
- Rename Vessa Varn, and possibly Saelith.
- Add a soft warning to validate_design.py for exact first-name duplicates.

---

## 19. Many unrelated NPCs share the same dry, ironic joke

Type: player-experience. Severity: minor.

What is wrong:
- The same wry, mock-formal understatement shows up across unrelated speakers' offer and completion lines. That blurs who is talking.
- Many lines are plain and sincere (S17, S21, S41, S73), so it is a recurring tic, not every line.
- npcs.csv and ch06 have a habit field but no speech field, so nothing stops the tic from spreading.

Evidence:
- side_conversations.csv DIA_S13 (Pem): "I shall be issuing the landscape a formal apology."
- side_conversations.csv DIA_S74 (Bartle): "A considerable relief to all concerned."
- side_conversations.csv DIA_S46 (Tilli): "An extraordinary feat of engineering and ordinary courtesy."
- dialogue_lines.csv LILT_INTRO: "I reserve the right to agree."

Suggested fix:
- Add a short speech note for the 33 core NPCs: register, sentence length, verbal tic, and what they never say.
- Keep the ironic voice for a few characters, such as Pem, Bartle and the lantern.

---

## 20. S92 "The Unfinished Swarm" could read as stripping Sentinel young for parts

Type: contradiction (unclear wording only). Severity: minor.

What is wrong:
- Canon means machinery: a salvage work bay, intruders stripping machinery, and Tilli's rule about not using children as parts.
- The quest title and the bare word "salvage", said in the Children's Forge, could be misread as unfinished Little Sentinels being parted out.

Evidence:
- side_conversations.csv DIA_S92 (Tilli): "There is compatible salvage in the other wing."
- side_conversations.csv DIA_S86 (Tilli): "It is not salvage."
- npcs.csv NPC019: "Little Sentinels are coordinated young, not disposable loot"

Suggested fix:
- Name the salvage as parts with no mind, such as shield plates or relay parts.
- Rename the quest, or add one Tilli line saying the unfinished frames are empty.

---

## Coverage note

- Read every row of these data files: dialogue_lines.csv (207), opening_dialogue_states.csv (119), opening_build_dialogue.csv (43), lake_city_dialogue.csv (7), lake_city_missions.csv, main_scene_lines.csv (28) and ambient_exchanges.csv (14). Also read the text columns of main_conversations.csv (20) and side_conversations.csv (93), matched against side_quests givers, levels and regions.
- Cross-checked against: npcs.csv, opening_family_cast and opening_family_roles, opening_build_beats, opening_build_loadouts, main_quest_stages (dialogue_actor), quest_recovery_contracts, canon ch06, 15, 16, 19, 23, 24, 32, 44 and 47, and the 2026-10-16 continuity sources.
- Checked which files the v4.3 dialogue_runner.gd actually loads.
- Not reported: the apparent bad character in OPEN_LINE_017 is a valid UTF-8 em dash.
- Already known, so only new angles are reported: OQ39 (Pellow and Gale outside their home region), and the HUD side of the 2026-10-27 starter guide.
- Not done: no line-by-line voice pass on the cinematic_shots and opening_scenes action text. The 113x7 quest_recovery_contracts rules were only sampled.
- No canon or data file was edited. This report is the only file written.
