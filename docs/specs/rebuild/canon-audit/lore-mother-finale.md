# Canon audit: lore, Mother Sentinel and the finale

Area: lore-mother-finale. Audit date: 2026-10-28. Read-only audit. No canon file was edited.
Canon means `docs/review/full-game-design/` (chapters 00-60, `sources/` files dated 2026-10-16 or later, and `data/`). Below, file paths are relative to that folder unless they start with `studio/`, `docs/` or `OPEN-QUESTIONS.md`.
Findings are ordered by severity: 2 major, then 19 minor. Every finding was checked a second time against the files. Where the check found the first claim went too far, the text below uses the corrected version.

---

## Major

### 1. The two soul halves are anchored in the west and in Fire Country, but the reunion happens in R11, and canon never says how they get there
Type: plot hole. Severity: major.

What is wrong: After MQ17 and MQ18, each soul half is held in "a protected anchored position", one in R08 (about -3096,696) and one in R09 (about -608,-3448). MQ19_01 then links "both protected positions", and MQ20 and SC13 play the reunion in R11 (2930,-3180), several kilometres away. No chapter or data file says whether the giant bodies travel, get restrained and moved, or are linked from a distance. Canon itself says this step still has to be designed. Also missing: what R08 and R09 look like between levels 84 and 97. Does the dragon or demon still roam, sit anchored, or leave? OQ3 covers per-player story phases only for the ending.

Evidence:
- 23-Reveals-and-Finale-Script.md:83 "the soul half is maintained in a protected anchored position"
- data/main_quest_stages MQ19_01 "Bring both protected positions into the coordinated network"
- data/cinematic_scenes.csv SC13 anchor "R11 protected reunion working"
- 23-Reveals-and-Finale-Script.md:125 "The dragon and demon cease as separate manifestations."
- sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:66 "needs its own staged operation, not unexplained off-screen delivery"
- sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md:19 "disposition of their physical forms remain to design"
- data/regions.csv R08 -3096,696; R09 -608,-3448; R11 2930,-3180

Suggested fix: Add a staged step to MQ19 (for example MQ19_01) and one paragraph to ch23 and ch09. Recommended version: the halves stay anchored at home and are linked through Mother's relay network, which pays off the "western relay" line in ch23:47. In MQ20 the curse's final pull drags both manifestations to the basin as the set-piece arrival. Also write down the R08 and R09 world state after MQ17 and MQ18 (for example: dragon quiet and anchored, valley safer).

Question for Tyler: For the finale, do the dragon and demon fly to the broken seal, or reunite remotely while their bodies stay home?

### 2. The finale's escaped-god stages are flagged "local safe pause" in the data
Type: data mismatch. Severity: major.

What is wrong: Canon says that once the finale is committed it runs without interruption. The data gives MQ20_01 (hold the approach while the prison fails) and MQ20_02 (fight the fully escaped Ashkarath) the flag "local safe pause". MQ20_06 puts the killing strike and the death check under the same flag as the homecoming. A quest runner reading the data would let side invitations interrupt the climax. The cause is a hard-coded generator rule: build_campaign.py line 37 marks only stages 3-5 of MQ05, MQ06, MQ17, MQ18 and MQ20 as continuous. The pre-commit pause belongs to MQ19_06 (final ordinary visits), not to MQ20_01. Stages 1-2 and 6 of the other four quests may be mis-flagged the same way and should be checked.

Evidence:
- 23-Reveals-and-Finale-Script.md:109 "No side invitation interrupts an escaped-god emergency."
- 11-Interface-Art-Audio-and-Cinematics.md:86 "no courier detour during emergency"
- sources/2026-10-16-Quest-Sweep-Review.md:19 "the finale run continuously once active"
- data/main_quest_stages.json lines 1491, 1503, 1551: MQ20_01, MQ20_02, MQ20_06 urgency "local safe pause"
- build_campaign.py:37 `if (i in [5,6,17,18,20] and j in [3,4,5]) else 'local safe pause'`

Suggested fix: In the generator, make MQ20_01 to MQ20_05 "continuous rescue/battle; suppress optional invitations". Split MQ20_06 into the strike and death check (continuous) and the homecoming (safe pause). Regenerate the CSV and JSON. Add a data check that every stage after the prison breaks is continuous. Re-check MQ05, MQ06, MQ17 and MQ18 stages 1-2 and 6 against their prose.

---

## Minor

### 3. The three divine fights have no attack or phase data, although ch54 requires tick and hit-limit rules
Type: build plan. Severity: minor (blocks the full-campaign beta, not the 1-40 build).

What is wrong: Dungeon and wilderness bosses get attack timing through their creature family's rows. The western dragon rescue, the Fire Country demon rescue and the escaped-Ashkarath fight (MQ20_02/05/06) have none. Chaos Hold, lattice windows, restraints and the final-strike window exist only as prose. So ch54's POWER04, POWER05, POWER08 and POWER09 have nothing to measure: no tick interval, no hit limits, no meter values, no phase timings. Leaving these fights out of the creature catalogue is deliberate (ch07:3), but no other file holds their numbers either. The opening clash already has its own timeline and is not affected.

Evidence:
- data/creature_attacks.csv: 72 rows, none match dragon, demon, Salarn, Ashkarath or chaos
- 07-Creatures-and-Companions.md:3 "unique story encounters specified in the campaign"
- 54-Beta-Readiness-and-Divine-Power.md:113 "Define tick interval and target hit limits"
- data/divine_power_acceptance.csv POWER08 "reduce Chaos Hold" is the only Chaos Hold definition

Suggested fix: Before late-game building, write a divine_encounters data file. It needs phases, the Chaos Hold meter, lattice-window timing, attacks with tell, active and recovery times, the horn beam (POWER04), and the final-strike input window and checkpoint.

### 4. Planning docs disagree on which project is the game master, and the dragon/demon intake (BETA06) is never scheduled
Type: build plan. Severity: minor (process docs, not a canon conflict).

What is wrong: START-HERE still names v4.3 as the game master. STEP1-REVIEW and STATUS say Tyler restarted from the pilot and v4.3 is a parts bin. AGENTS.md hard rule 7, the 2026-10-19 DECISION-LOG entry and START-HERE plan step 4 ("build on the existing WoW-style HUD") still assume v4.3. No dated Tyler entry records the switch. tyler-feedback.md:4 only says he "leans to restarting from the visual pilot". Ch54 is a dated audit of v4.3 code. Its own rule ("If source hashes change, reinspect") means none of BETA01-07 carries over automatically. Separately, the rebuild plan (steps 0-7) never schedules BETA06, the dragon and demon intake. Ch54 marks it as blocking first_playable, and MQ01_05 needs it.

Evidence:
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:25 "Game master: ...immersive-anima-v4.3"
- docs/specs/rebuild/STEP1-REVIEW.md:3 "v4.3 is a parts bin only"
- STATUS.md:37 "Tyler restarted from the pilot; v4.3 is a parts bin"
- 54-Beta-Readiness-and-Divine-Power.md:3 "Checked 2026-10-17T23:23:33"
- data/main_quest_stages.csv:6 MQ01_05 "Survive the dragon-demon clash"

Suggested fix: Log the master switch as a dated Tyler decision in studio/DECISION-LOG.md. Update START-HERE:25, AGENTS rule 7 and plan step 4 to match. Add one line to the plan saying BETA01-07 will be re-checked on the new base. Put BETA06 into step 6 or 7, before MQ01_05 is built.

Question for Tyler: Is the restarted pilot now the one game master?

### 5. Duplicate scene scripts disagree: ch15 and the scene data on one side, ch23 on the other
Type: data mismatch. Severity: minor.

What is wrong: Shared main-scene beats have different wording. Tilli's date correction differs, and so does Mother's prison-break line. data/main_scene_lines is generated from the ch15 wording by build_dialogue.py, and game/tools/canon_import.py imports it, so the game would ship the ch15 lines. Ch30:7 already names ch23 as the exact central dialogue. The Nimra archive line is a smaller case: ch23:25 gives the same idea as narration rather than speech.

Evidence:
- 15-Quest-Conversations-and-Ambient-Life.md:921 "You held the binding. We are here to help you understand"
- 23-Reveals-and-Finale-Script.md:45 "We have the earlier repair records. We are here to restore"
- data/main_scene_lines.csv SCENE_LINE023 "Protect the working." against ch23:115 "Keep the working alive."
- build_dialogue.py lines 124 and 135 copy the ch15 wording

Suggested fix: Treat ch23 as the script of record, as ch30:7 already does. Update main_exchanges in build_dialogue.py, regenerate main_scene_lines, align the matching ch15 sections, and add a check that compares scene data with ch23. No Tyler decision is needed.

### 6. Ashkarath's death has no earlier proof that a god's pattern can end for good
Type: plot hole. Severity: minor.

What is wrong: The setup for the kill opening exists: the MQ12_05 interruption test, live interruptions in MQ17_04 and MQ18_04, the MQ19_05 disruption prep, and ch09:99's death test. Two pieces are missing. (1) No stage before MQ20 shows a sustained divine pattern ending permanently, and the 2026-10-16 sources require one. (2) Ashkarath's recovery state at the final battle is still open, and no chapter closes it.

Evidence:
- sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md:65 "must be demonstrated before the climax"
- sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md:20 "irreversible means of killing him must be established earlier"
- sources/2026-10-16-World-Timeline.md:24 "final-battle recovery state remain open"
- data/main_quests MQ12 outcome "The kill opening and restoration method gain early evidence"

Suggested fix: Add one evidence beat in MQ19_03 or MQ19_05. For example, a foreign-stone or chaos-carrier sample pattern collapses for good once its sustaining working is cut, and Mother explains the reading that MQ20_06 will use. Add one line in ch16 or ch23 stating Ashkarath's condition when he escapes, and log it as a provisional default.

### 7. The recovered wartime instrument is planned to pay off in the sources, but the payoff never reached ch08 or the stage data
Type: gap or missing content. Severity: minor.

What is wrong: The 2026-10-16 sources give the instrument two later jobs. It aligns the restored network sections at the MQ15 victory. It calibrates the two interruption stations in a synchronization test before the final working. Neither job reached ch08 or main_quest_stages. The last stage that names the instrument is MQ15_02, which only records who holds it. MQ19_02 inspects the restraint stations but never names the instrument. So the custody plot has no payoff in play.

Evidence:
- 16-Lore-Continuity-and-Knowledge.md:37 "The instrument measures surviving network alignment"
- sources/2026-10-16-Whole-Campaign-Quest-Refinement.md:65 "Calibrate the two prepared interruption stations"
- sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:317 "allows the restored network sections to be aligned safely"
- data/main_quest_stages: last instrument mention is MQ15_02

Suggested fix: Add the alignment step to MQ15 (MQ15_02 or MQ15_03). Add an explicit calibration and synchronization test to MQ19_02 or MQ19_03, with the joint human, dwarf and Asgardian custodians present. Do not put it in MQ16_04, which is Mother's low-power test. Reuse OBJ_ALIGNMENT_INSTRUMENT in quest_interactables.csv for these stages. No Tyler decision is needed, because this carries over canon that is already decided.

### 8. Two different curse lines for the same moment
Type: contradiction. Severity: minor.

What is wrong: Ashkarath's curse just before the seal closes has two different wordings in canon. Ch16:25 only says he "whispers a curse". The ch23 archive plays the moment back as a record, so it should match the source. Ch23 marks its lines as editable designer completions (ch23:3), so this is a text fix, not a design conflict.

Evidence:
- 23-Reveals-and-Finale-Script.md:21 "Archived Ashkarath: Then turn against yourself."
- sources/2026-10-16-World-History-to-Game-Opening.md:423 "Stay with them, then. Let them fear what you become."

Suggested fix: Use one line in both files. Recommended merge: "Stay with them, then. Turn against yourself, and let them fear it." "Turn against yourself" explains why the curse turns contact into opposition.

Question for Tyler: Which curse line does Ashkarath whisper: "turn against yourself", "let them fear what you become", or a mix?

### 9. The prison volcano's region is labelled inconsistently: the story says "Fire Region", the data says separate R11, and MQ18 crosses between them
Type: contradiction (labels, not geography). Severity: minor.

What is wrong: In the story sources, "Fire Region" means the broad volcanic landscape. In the data, Fire Country (R09, the orc hold) and the Broken Seal Basin (R11, the volcano) are separate region IDs. They are neighbours on the same north edge, roughly 0.6 to 1 km apart at the edges, and both borders are marked "broad influence, not surveyed". So the orcs living near the demon still holds. Three things are actually wrong. (1) MQ18 is tagged R09, but MQ18_02 and MQ18_03 are bound to D12 (Ashen Spillway, 2210,-2690), which sits in R11. The R09 content contract lists only D15. (2) No chapter says the Broken Seal Basin is part of the story's Fire Region, and ch05 lists the two as unrelated regions. (3) D12's level band (90-96) starts before R11's own band (94-100).

Evidence:
- sources/2026-10-16-Story-Draft-Locks.md:204 "seal Ashkarath in a dormant volcano in the Fire Region"
- sources/2026-10-16-Story-Draft-Locks.md:246 "Fire Region orcs near the demon and sealed volcano"
- data/placements.csv:24 "D12,Ashen Spillway,2210,601.0,-2690 ... R11"
- quest_placement_bindings.csv:105-106 MQ18_02 and MQ18_03 bound to D12
- data/regions.csv R09 -608,-3448; R11 2930,-3180

Suggested fix: Add one line to ch05 and ch16: the Broken Seal Basin is the volcanic eastern part of the greater Fire Region, beside Fire Country. Add R11 to MQ18's region list (or note that MQ18_02 and MQ18_03 cross into R11's outer edge). Align D12's band with R11, or explain the overlap. No coordinates move.

Question for Tyler (confirm only): Should the volcano basin count as Fire Country's eastern edge?

### 10. Each people's origin text gives away the level-60 Salarn reveal, and there is no spoiler-safe version
Type: player experience. Severity: minor.

What is wrong: Canon gives each people only an author-side lore summary. The Dragonite and Asgardian rows contain MQ10-level reveals. Public history only knows the coalition "lost Salarn" (ch16:43). Canon does not say this text is shown at character creation (ch38:87 lists only the controls), and ch40:215 and OR11 already forbid early reveals, so no rule is broken yet. But no player-facing origin or trait text exists, and the only text that does exist is the spoiler version. A builder could drop it straight onto the creation screen or into a tooltip.

Evidence:
- data/peoples.csv PEOPLE05 "transformed by the release around Salarn's dragon manifestation"
- data/peoples.csv PEOPLE07 "settled here before the splitting" / "no intact third divine soul"
- data/opening_continuity_rules.csv OR11 "No Salarn identity reveal before MQ10."
- 38-HUD-Menus-and-Interaction-Design.md:87 "Choose one of seven peoples and any of seven classes"

Suggested fix: Add public_origin and public_trait columns with public-history wording, for example "Western elves changed in the release at the end of the old war". Mark the current text as author-only. Add a data check that no player-facing string before MQ10 contains "Salarn's dragon", "splitting" or "divine soul". No Tyler decision is needed.

### 11. Salarn and Ashkarath have no character or asset records, and Salarn's life after the victory is blank
Type: gap or missing content. Severity: minor (a level-100 concern).

What is wrong: The divine dragon and demon forms already have visual authority from Tyler's mockups and mask (ch11:95, ch36:113, ch44:133, ch48:7). Leaving them out of creatures.csv is deliberate (ch07:3). Three things are still missing. (1) Salarn's reunited person form: only "exhausted, visibly alive and recognizably himself", with no look, scale or rig. (2) Ashkarath's own body, form and scale. Canon gives only his arrival imagery and the foreign stone. (3) Salarn after the victory. The Homecoming never mentions him, and no file says where he lives, whether players can visit him, or how he relates to the Asgardians (ch46:91 says only "Preserve the historical bond").

Evidence:
- data/npcs.csv and data/asset_requirements.csv: no Salarn or Ashkarath rows
- data/cinematic_shots.csv:40 SC13_SHOT03 "Salarn stands exhausted among the working crew"
- 23-Reveals-and-Finale-Script.md:145 "He is alive and whole. Mother still needs care."
- 23-Reveals-and-Finale-Script.md:147-153 Homecoming lists Hal, Maren, Hesta, Jory, Pellow, Nell; no Salarn

Suggested fix: Add an NPC row for Salarn's person form (look, scale, postwar_state, post-game location and dialogue state). Add an encounter-actor or asset row for Ashkarath (form, scale, dead-capital visual language). Add one homecoming beat for Salarn.

Question for Tyler: After the victory, where does Salarn live, and can players visit and talk to him?

### 12. Mother's cradle is about 5 km from the volcano, and canon never says how an 18 m guardian travels
Type: gap or missing content. Severity: minor.

What is wrong: The history says Mother fell at the volcano binding (R11), then later "withdrew into her cradle" at X3098 Z2220, about 5.4 km away. It never says how a collapsed 18 m body got there. Canon also never says how she is present in MQ17 (R08, about 6.4 km from the cradle) or MQ18 (R09, about 6.8 km). She can move on foot in wartime (World-History:287). Ch23:107 has her holding a station relay, and Little Sentinels travel through void-glass apertures, so a relay model is implied but never applied to her own body.

Evidence:
- sources/2026-10-16-World-History-to-Game-Opening.md:431 "Only then did she let the ruined mechanism fall."
- 19-Mother-Sentinel-and-Living-Items.md:9 "Initial blockout target is eighteen metres tall"
- sources/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md:29 "She cannot teleport an unlimited army"
- data/main_quest_stages MQ17_03 "while Mother holds the work boundary"

Suggested fix: Add two lines to ch19. First: postwar crews hauled her to the cradle, and the repair records show it. Second: in the field she walks escorted routes, or her body anchors one site while she acts through relays and Little Sentinel streams. No Tyler decision is needed. Optional idea for MQ19: war-era Littles found surviving in the R11 stations.

### 13. The deep vault in ch19 exists only in prose, and its "thirteenth dungeon" wording is out of date
Type: data mismatch. Severity: minor.

What is wrong: Ch19 describes a deep-vault chamber at X-762 Z418 holding archmage observations, earlier repair results and a regulator plan. No placement, discovery, side quest or main-quest stage uses it, and MQ18-MQ20 never use a regulator plan. The same line calls it "not a thirteenth advertised dungeon", but canon now has 16 dungeons. Small extra point: ch19's three-ring lair layout does not say where the Children's Forge wing (D11, levels 80-84) sits. D11 sharing the X3098 Z2220 entrance is fine, because the level gate covers it.

Evidence:
- 19-Mother-Sentinel-and-Living-Items.md:17 "recovers human archmage observations, earlier repair results and a regulator plan"
- 19-Mother-Sentinel-and-Living-Items.md:17 "not a thirteenth advertised dungeon"
- data/*.csv: no match for "-762", "deep vault" or "regulator plan"
- 00, 57 and 59 (line 9, 9, 20): 16 dungeons

Suggested fix: Either add a placement plus a 70+ discovery or side-quest row for the vault and point MQ19 at its regulator plan, or cut the vault. Remove "thirteenth". Optionally say which lair ring holds the Forge door.

### 14. Sentinel-pattern gear exists only at equip level 70, and those rows carry band-7 stats
Type: data mismatch. Severity: minor.

What is wrong: Ch19 promises Sentinel gear comparable to A-quality gear "of the same equip level" from same-band inputs. All 18 SENTINEL_* rows sit at equip 70, with no 80, 90 or 100 versions, which is where Mother features most. The rows also disagree with themselves. They are labelled equip 70, but their material_band, tier, value and power copy band 7 (equip 60). SENTINEL_LONGSWORD has power 57 and value 5880, the same as EQ_07_LONGSWORD. The real equip-70 row, EQ_08_LONGSWORD, has power 68 and value 7680. The set is optional, and ch12:7 lets an item instance carry its own equip level, so this is a catalogue gap, not a broken rule.

Evidence:
- 19-Mother-Sentinel-and-Living-Items.md:23 "comparable to A-quality gear of the same equip level"
- data/items.csv:879-896 all 18 SENTINEL_* rows at equip_level 70 with band-7 values

Suggested fix: Make Sentinel patterns an appearance or recipe overlay that applies to any band's base item, or add one row per band and fix the 70 row to band-8 numbers (or relabel it as equip 60).

### 15. Canon never says what chaos is, and the reason it can be separated from Salarn but not from the peoples never reaches a chapter or a line of dialogue
Type: gap or missing content. Severity: minor.

What is wrong: The reason is already in a decision file. Chaos is an active curse hold on Salarn that can be interrupted. The peoples' transformation is finished, inherited biology (ch01:81 and ch02:21 make this a general world rule). Ch16 and ch23 only state the limit, not the reason, and no written line says it to the player, although ch06:287 gives Nimra that job. Separately, no file says what chaos physically is: Ashkarath's substance, residue of his dead world, or corrupted Anima.

Evidence:
- sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md:17 "targets the curse, not ordinary Anima or the bodies of their descendants"
- 16-Lore-Continuity-and-Knowledge.md:49 "The method is not a universal cure for biological change."
- 16-Lore-Continuity-and-Knowledge.md:25 "fires chaos-infused Anima into Salarn"

Suggested fix: Copy the decision file's distinction into ch16 near line 49, as a sync rather than new lore. Write one Nimra line for the ch23 archive scene, or one Skarra line at MQ13. Defining what chaos is made of is optional; Tyler may prefer to keep it a mystery. No Tyler decision is needed for the sync.

### 16. Living items have no lore rule, and the awakened lantern sits close to the "nonliving" chaos carriers
Type: gap or missing content. Severity: minor.

What is wrong: Ch19:41 adds an optional awakened survey lantern with "surviving agency", but no chapter says where that agency comes from. Mother shows that made things can think (ch16:23), but nothing ties the lantern to her tradition. The finale's nonliving carrier stones also show "a brief coherent response" (ch08:221). Without one line separating a waking object from a carrier, writers could later have carriers wake up, or add more living weapons (ch19:45) with no rule to follow.

Evidence:
- 19-Mother-Sentinel-and-Living-Items.md:41 "an old awakened survey lantern" / "surviving agency"
- 19-Mother-Sentinel-and-Living-Items.md:45 "Additional living weapons can be considered"
- 16-Lore-Continuity-and-Knowledge.md:49 "Separated chaos enters prepared nonliving stone carriers"
- data/items.csv:898 "ITEM_FIELD_LANTERN,Gale's Field Lantern,living utility item"

Suggested fix: Add one rule to ch16 or ch19. Recommended: long service inside an Anima-rich recording network imprints habits on crafted instruments. Carrier stone holds a displaced pattern, is deliberately non-conductive and unrecorded, and cannot gain agency. Renaming the item is optional.

Question for Tyler: How do objects like the lantern come alive: long use in an Anima network, a person's leftover trace, or an open mystery?

### 17. The tree-to-island feeder proposal and the floating-island explanation are waiting for Tyler but are not tracked
Type: gap or missing content. Severity: minor.

What is wrong: Ch27 proposes three root feeders to ISLAND_06, 09 and 29. That would add the tree-to-island link the 2026-10-16 sources describe ("connected by World Tree vines"), which the installed plan lacks. Ch27:17 also offers a floating-island cause (Anima-rich mineral lattices become buoyant), filling a point the source leaves open. Neither item appears in OPEN-QUESTIONS.md or studio/DECISION-LOG.md, so neither can be settled.

Evidence:
- 27-Tree-Island-Circulation-and-Feeder-Proposal.md:23 "This is a design proposal for Tyler's review."
- 27-Tree-Island-Circulation-and-Feeder-Proposal.md:3 "no exported tree-feed edge"
- sources/2026-10-16-Story-Draft-Locks.md:134 "The cause of island flotation is not established"
- 36 (line 95) "Three tree feeds are explicit proposals"

Suggested fix: Add an open question with three options: approve the feeders, approve them with changes, or keep the islands unlinked and route the vines underground or through cloud. Approve or reject the flotation line in ch16.

Question for Tyler: Do you want three giant visible roots from the World Tree to the sky islands, and does Anima-rich rock make islands float?

### 18. "Personal Echo" is named in two chapters, but its mechanics are not designed and the coverage file says they are
Type: gap or missing content. Severity: minor.

What is wrong: Ch01 and ch07 mention Personal Echo only to keep it out of the default companion roster. The 2026-10-16 inventory (CP04) sketches its character (playful, warm, cheeky, adjustable chatter) but says its owner/game boundary "remains to be designed". mechanics_coverage.csv still marks CP04 as addressed and points to ch07, which has one line. Undecided: how a player gets it, whether it takes one of the two companion slots, what it does, and whether v4.3's cosmetic echo_follower orb spawns in the campaign (left open in scout-maps item 13).

Evidence:
- 01-Game-Rules.md:77 "Personal Echo is not granted to every player by default."
- 07-Creatures-and-Companions.md:3 "Personal Echo remains separate."
- sources/2026-10-16-Mechanics-and-Features-Inventory.md:147 "precise owner/game boundary remains to be designed"
- data/mechanics_coverage.csv:77 CP04 "Addressed by completed baseline rules"

Suggested fix: Move the CP04 sketch into ch07 or ch01. Add how a player gets it and the companion-slot rule. Correct the coverage row. If Tyler drops Echo, remove both mentions and the row instead. A rename is not needed.

Question for Tyler: Do you still want Personal Echo? If yes, how is it earned, and does it use a companion slot?

### 19. Goblins appear in the world but have no origin in the lore
Type: gap or missing content. Severity: minor.

What is wrong: Three 2026-10-16 sources put goblins in the mountain deeps on purpose, as a non-playable people, and the data has Snig, D08 rooms, a "goblin door" road and a goblin rig. Ch16's history never says where they come from: the founding peoples, the gateway lineages, the Dragonite and orc release, and the record-keepers list all leave them out. Turning Snig into a gnome would overturn settled canon, so that is not an option.

Evidence:
- 16-Lore-Continuity-and-Knowledge.md:15 "Humans, elves and gnomes already inhabit the world before Salarn."
- sources/2026-10-16-Story-Levels-Forty-to-Eighty.md:192 "Goblins occupy some passages."
- data/npcs.csv NPC028 "Snig,Goblin,R07"
- data/existing_roads.csv ROAD19 "Mistwood - goblin door"

Suggested fix: Add one goblin origin line to ch16 and the ch06 peoples section, consistent with the exposure-lineage rule (ch16:10). Options: a deep-tunnel lineage shaped by gateway-era exposure, or a people who were always there.

Question for Tyler: Where do goblins come from: a deep-tunnel line changed by gateway exposure, or always there?

### 20. Canon never says how long elves live or why only the king and queen are "eternal"
Type: gap or missing content. Severity: minor.

What is wrong: The elven rulers are "eternal" in Tyler's own wording, but no file gives an ordinary elf's lifespan or the reason the rulers are eternal. Maelin and Thaelor suggest ordinary elves outlive humans by a lot. Writers need a rule so elf dialogue does not imply surviving ordinary veterans of the war 500 years ago by accident. The names King Oren and Queen Saelin are marked as designer choices and are not logged as approved.

Evidence:
- 16-Lore-Continuity-and-Knowledge.md:41 "The eternal elven king and queen remember the old war firsthand."
- 16-Lore-Continuity-and-Knowledge.md:41 "these names are new designer choices"
- 24-Conversation-State-and-Care.md:57 "long-lived family memory"
- sources/2026-10-16-Story-Draft-Locks.md:220 (Tyler's "eternal" wording)

Suggested fix: Provisional default: ordinary elves live about 200-300 years, so no ordinary veterans remain. The rulers are eternal through their bond to the seed Salarn entrusted, with the cause left as a mystery if Tyler prefers. Confirm the names.

Question for Tyler: Do ordinary elves live for centuries, and are only the king and queen undying?

### 21. Dragonite and orc traditions about the dragon and demon are never written, and the origin-family notes say the wrong thing
Type: gap or missing content (not a plot hole). Severity: minor.

What is wrong: Canon already lets the public half-know the link between Salarn and the creatures, as doctrine or a disputed story. The level-60 archive reveals the restricted method, not the identity. That design is fine. Two small gaps remain. First, no line gives the concrete Dragonite folk belief or any orc belief about the demon. Second, the Dragonite and orc origin households share a generic note, "No knowledge of Salarns divided soul". That sits awkwardly with households whose traditions tie them to the dragon.

Evidence:
- 16-Lore-Continuity-and-Knowledge.md:43 "Traditions disagree about the two great creatures."
- 16-Lore-Continuity-and-Knowledge.md:45 "Dragonites and orcs know their own ancestry"
- sources/2026-10-16-World-History-to-Game-Opening.md "sometimes as doctrine, sometimes as a disputed story"
- data/npcs.csv NPC_ORIGIN_DRAGONITE_* "No knowledge of Salarns divided soul."

Suggested fix: Write one public-tradition line per people. For example, Dragonites revere the dragon as the warden born the day the god was lost, but treat "it is him" as heresy or unknowable. Orcs call the demon the binding's punishment. Reword the origin-household note to "knows the people's tradition, not the soul-split mechanism". Give each household one clash-night line that uses the tradition without confirming it.

Question for Tyler (confirm the default): Do Dragonites hold a sacred legend linking the dragon to Salarn before level 60?

### 22. The Dragonite trait is fire resistance, but the dragon's element is never stated and their homeland is glacial
Type: contradiction (flavour mismatch). Severity: minor.

What is wrong: Dragonites live in a cold, glacial setting, but their trait is "Heatwise: 5% fire resistance". Canon never gives Salarn's dragon an element or breath. The only described dragon breath belongs to Orvath, a separate dragon. So neither the trait nor the dragon's breath effects and VFX can be checked.

Evidence:
- data/peoples.csv PEOPLE05 "Heatwise,5% fire resistance."
- sources/2026-10-16-World-History-to-Game-Opening.md:431 "the dragon amid cold and chaotic light"
- data/regions.csv R08 "Dragonite homeland, glacial routes and dragon rescue"
- data/side_quests.csv S64 "What the Ice Kept"

Suggested fix: State the dragon's element in ch16 or ch50. Then either keep Heatwise with a line explaining it, or change it to cold resistance. Not urgent.

Question for Tyler: Is Salarn's dragon a cold/ice-light dragon or a fire dragon?

---

## Coverage note

Read in full: chapters 16, 19, 23, 27, 36, 54 and 59. Also read in full the canon sources Salarn-Returns-and-Ashkarath-Falls, Final-Chapter-Eighty-to-One-Hundred, World-Timeline and Mother-Sentinel-Continuity-Review, plus World-History-to-Game-Opening lines 395-470 (the binding, the split and the aftermath).
Outside canon, read OPEN-QUESTIONS.md, studio/DECISION-LOG.md (to 2026-10-27), and START-HERE-NEXT-SESSION.md and STEP1-REVIEW.md in docs/specs/rebuild. TARGET.md and tyler-feedback.md were only searched.
Data checked: main_quests (all 20), main_quest_stages (MQ10-MQ20 objectives and urgency), regions, placements, dungeons, npcs (key rows), peoples, side_quests S60-S93, special_discoveries, items (Sentinel and lantern rows), rarity_rules, main_scene_lines, cinematic_scenes and cinematic_shots (finale rows), creature_attacks (searched for divine fights), divine_power_acceptance, beta_model_intake, opening_clash_timeline. asset_requirements and design_gap_ledger were searched only.
Partly read: ch05 (region table and spatial intent), ch08 lines 120-250 (MQ10-MQ19), ch09 lines 35-110, ch15 lines 895-990, the ch06 peoples table. Searched only: ch46, ch50, Story-Draft-Locks, Story-Continuity-Audit and History-Draft-Timeline.
Not read: ch30, ch13 and ch17 beyond searches; Story-Levels-Forty-to-Eighty and Whole-Campaign-Quest-Refinement beyond searches; side-quest prose for S01-S59.
Open questions 3 (shared-world ending) and 4 (creature source files) were left alone, except where finding 1 adds the level 84-97 world state. No game or canon files were edited.
