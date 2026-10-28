# Canon audit: built state and "closed" gaps

Area: extra-built-state-and-closed-gaps. Date: 2026-10-28. Read-only audit. No files were edited and Godot was not run.

This area checks three things. First, whether the built data (v4.3 and the pilot) still matches canon. Second, whether canon's own self-audit records ("closed", "reviewed", "passed") are still true. Third, whether the 2026-10-19 specs and the 2026-10-27 rebuild decisions agree with each other.

Findings run from most to least severe. Each one was checked a second time, and anything overstated was cut back. Open questions 1-46 are mentioned only where this audit adds something new.

---

## Major

### 1. The base moved to the pilot, but the plan, the safety rule and the opening contracts still point at v4.3
Type: build-plan. Severity: major.

**What is wrong.** The rebuild made the visual pilot the base, and v4.3 is now only a parts bin. The rest of the plan was not updated:
- START-HERE still says every Godot run must go through `tests/run_suite.py` for save isolation and one Godot at a time. The pilot has no `tests/` folder and no runner.
- START-HERE still names v4.3 as the game master.
- Step 4 and tyler-feedback both say to build on "the existing WoW-style HUD". That HUD exists only in v4.3. The pilot has a text label and an input contract that only reserves keys.
- AGENTS.md rule 7 still sends the levels 1-40 build into v4.3.
- The canon opening design closures name v4.3 parts directly: SaveManager save_slot, SafeFile, autosave_soon, HUD Layout A, and cloning the existing roster and gear. They are design closures (runtime_status implementation_and_test_required), so they are still valid as design. They now name systems the new base does not have.
- No step says which v4.3 systems (HUD, save manager and campaign profile, quest runner, test harness) get ported. No step names the new master project. DECISION-LOG says the Godot add-ons "wait for the new master project", so that is not settled either.

One correction: the pilot does have a basic F6/F9 position checkpoint (pilot.gd lines 914 and 1037). It has no campaign save system.

**Evidence.**
- docs/specs/rebuild/STEP1-REVIEW.md line 3: "v4.3 is a parts bin only"
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md line 17: "Godot runs only through python -I tests/run_suite.py"
- START-HERE-NEXT-SESSION.md line 25: game master is still the v4.3 folder
- START-HERE-NEXT-SESSION.md line 37 (step 4): "build on the existing WoW-style HUD"
- anima-visual-pilot data/input_contract.json line 33: "only reserves these keys"
- data/opening_design_closures.csv DESIGN_CLOSED_OPEN_SAVE_CRITICAL: "using SaveManager save_slot"
- DESIGN_CLOSED_OPEN_PROFILE: "Preserve the original roster/save/gear unchanged"

**Suggested fix.** Before step 2 or step 4, add a step called "new master project and parts-bin port". It should name the new master folder and list each v4.3 system to port or rebuild (HUD Layout A, save manager, campaign runner, test suite with save isolation). Bring a save-isolating test runner into the pilot before the first Godot run. Update START-HERE lines 17, 25 and 37 and AGENTS.md rule 7. In each DESIGN_CLOSED_* row that names a v4.3 API, add a note that the name is a target to port or rebuild.

**Question for Tyler.** Should the v4.3 HUD, save system and test harness be ported into the pilot as one early step?

### 2. The new character-scale rule has no canon heights to test against
Type: gap-missing. Severity: major.

**What is wrong.** The 2026-10-27 rule says every character and asset must pass a scale check against the player's height and the canon character notes. Canon gives a tolerance but no target. Chapter 13 says body height must stay within ten percent of "the race's animation standard". No canon chapter or data file gives that standard for any of the 7 peoples. There is also no child or elder ratio and no door or furniture clearance. The only absolute figure is Mother Sentinel's 18 m blockout target in chapter 19. The leftover v4.3 data is not canon, and it disagrees with itself (one character at 8.0 m, another at 2.2 m, weapon grips made for a 2.05 m user). Without targets, the scale test cannot fail on anything.

**Evidence.**
- 13-Remaining-Systems-and-Content-Rules.md line 7: "within ten percent of the race's animation standard"
- docs/specs/rebuild/tyler-feedback.md line 21: "checked against the player's height and canon character notes"
- data/peoples.csv columns id,name,origin,aptitude,aptitude_effect,trait,trait_effect (no height). origins.csv, opening_family_cast.csv and npcs.csv have none either.
- v4.3 data/characters/gorran.json: height_m 8.0. s11_orra.json: 2.2.
- v4.3 data/campaign/catalog/woodland_set.json: "made_for_height_m": 2.05

**Suggested fix.** Before step 3 (the NPC look with a scale check), ask Tyler for one standard height per people. The test then applies chapter 13's plus or minus 10% band automatically. Add child and elder ratios and door and furniture clearances. Keep all of it in one data file that the scale test reads, and log the gap in OPEN-QUESTIONS.

**Question for Tyler.** What standard height should each of the 7 peoples have (for example human 1.75 m)?

### 3. Forest v02 is the detail bar, but no rebuild step checks GPU cost, and the simpler pilot already runs at about twice the budget
Type: scope-risk. Severity: major.

**What is wrong.** Tyler made forest v02 the detail level the finished in-game woodland must reach, and the world-depth rules add food chains and wild animal cousins. The only scene ever measured, the pilot gather area on 2026-10-19, ran at 26.5 ms of GPU time. The project budget is 12 ms, so that is about 2.2 times over, and shadows were about 13 ms of it. The pilot-perf-1 fixes were drafted but never run in Godot, so the real headroom is unknown. The project budget (PLAYBOOK section 9) and the performance-check skill exist, but none of the rebuild steps 0-7 names them as an exit check. START-HERE itself says there has been no performance check since the build. The HUD round-2 council raised a performance budget, but only for the HUD.

**Evidence.**
- STATUS.md line 33: "26.5 ms GPU; shadows off 13.7 ms"
- docs/specs/2026-10-19-pilot-gpu-budget-plan.md line 5: "GPU under 12 ms in busy scenes"
- studio/PLAYBOOK.md line 60: same 12 ms budget
- docs/specs/rebuild/TARGET.md line 21: the level "the finished in-game woodland must reach"
- START-HERE-NEXT-SESSION.md line 28: "no performance check since the build"

**Suggested fix.** Add "GPU under 12 ms at the 30 x 30 m corner, fixed camera, measured with the pilot-perf-1 switches" to the exit checks for step 3 (golden references and shaders) and step 5 (paths and towns). Run performance-check before every world expansion. Decide early whether v02 density will be reached with LODs and impostors, or whether a lower in-game density is acceptable.

**Question for Tyler.** Should every world step have to pass the 12 ms (60 fps) check on your machine before it is accepted?

---

## Minor

### 4. D15 has two different level bands in canon
Type: data-mismatch. Severity: minor.

**What is wrong.** D15 Ashbound Foundry is levels 71-94 in the dungeon catalogue and the placements. It is 89-94 in zone_content_additions, and that row says it was closed "in the authoritative dungeon catalog". D13, D14 and D16 match in both files, so only D15 drifted. Every other dungeon spans 4 to 9 levels, so 24 levels stands out. 71 is the bottom of the R09 region band (71-96) and the Ash Refuge band, so the catalogue probably copied a region band. 89-94 matches MQ18, S67 and S68. No open question or decision covers this.

**Evidence.**
- data/dungeons.json and data/dungeons.csv line 16: D15 levels [71, 94]
- data/placements.csv line 54: same band
- data/zone_content_additions.json and .csv line 4: D15 "levels": [89, 94]
- data/regions.csv line 10: R09 band [71, 96]

**Suggested fix.** Set D15 to 89-94 in dungeons.json, dungeons.csv and placements.csv. Add a cross-file level-band check (catalogue against additions against placements) to validate_design.py. No Tyler decision is needed.

### 5. D13-D16 have no story hook and no chapter text
Type: gap-missing (writing). Severity: minor.

**What is wrong.** D13 Rootshelter Grotto, D14 Countercurrent Vault, D15 Ashbound Foundry and D16 Severed Service Conduit have full data: dungeon rows, rooms, loot, placements and entry rules. They have no chapter prose. Chapter 18 stops at D12, and chapter 57 has one line on D16. No quest, NPC or rumour points to them. Every dungeon from D01 to D12 has a main-quest binding or a side quest. The entry rules and map entrances do define access, and canon keeps them optional on purpose (main_story_gate False). So players can find them by exploring, but nothing in the story sends them there. This matters most for D13, because Tyler's 2026-10-20 decision makes it the drop source for his woodland battle-axe and chain blades.

**Evidence.**
- Grep for "Rootshelter", "Countercurrent" or "Ashbound" finds no chapter .md or quest CSV.
- data/dungeons.csv D13: main_story_gate False. Entry: "Available after first-town arrival".
- data/regional_content_contracts.csv REGION_CONTENT_R01 lists ["D13"] with no quest.
- data/side_quests.csv S78: "Enter Lantern Quarry" (D01 has a hook; D13 has none).
- docs/specs/build-1-40/tyler-woodland-weapons.md line 21: D13 is the drop source.

**Suggested fix.** Write a short hook for each one: a giver, a side quest or a rumour line, plus a map discovery marker. For D13, attach it to an existing R01 side quest in the level 8-15 range or to an Old Crown Ford NPC. Add D13-D16 sections to chapter 18.

**Question for Tyler.** Who sends the player into Rootshelter Grotto: someone in Old Crown Ford, or a find on the road?

### 6. The 3-swing gather has no canon amendment, and the per-skill timing layers are unmapped
Type: decision-follow-up. Severity: minor.

**What is wrong.** The yield itself does not conflict. A canon node gives 3 items over 10 s. Under chapter 60's hold model, one hold already gave all 3. The 2026-10-27 decision only splits that into 3 swings of 1 item each, with the 10 s, 3 yield, 15 XP and 300 s numbers unchanged. Three follow-ups are missing:
- Chapter 60 still says "hold Use". The change is recorded only in studio/DECISION-LOG.md. No dated sources/ amendment exists.
- The per-skill active layers in chapter 02 and skills.csv were never mapped to swings. Examples: Mining weak-point hits shorten extraction, Woodcutting follows the grain, Fishing uses timed tension release. Nobody has said whether they shorten the swings or only change the feedback. The old hold model never spelled this out either.
- The pilot's input_contract.json still says hold_for_resource true. Its source hashes for v4.3 action_bar.gd, keybinds.gd and project.godot no longer match the files on disk, so chapter 60's "verified installed" control evidence is out of date.

OQ43 covers only the select menu.

**Evidence.**
- studio/DECISION-LOG.md line 32: "Each gather becomes 3 swings with a reward each time"
- 60-Gathering-Tool-Belt-and-Input-Ownership.md line 15: "One finite yield per deliberate hold"
- data/skills.csv SK03: "weak-point hits shorten extraction"
- 02 chapter line 14: Woodcutting "follow grain"
- anima-visual-pilot data/input_contract.json line 70: "hold_for_resource": true
- input_contract.json lines 85-94: sha256 values for the three v4.3 sources do not match the files now

**Suggested fix.** Write a short dated sources/ amendment to chapter 60: click or E starts the gather, 3 swings, 1 item each. Add one line making weak-point and grain timing an optional speed bonus inside the swings, or cut it. Regenerate input_contract.json with fresh hashes when the pilot input is rebuilt.

**Question for Tyler.** Should well-timed swings (weak point, grain) still make gathering faster?

### 7. Woodland weapon drop rule: no fallback for 5 classes, no axe weapon form, and a false "logged" note
Type: contradiction / unlogged decision. Severity: minor.

**What is wrong.** The D13 first-clear rule says "other classes get the one their weapon forms allow". The battle-axe is Warrior-only (Greatblade) and the chain blades are Ninja-only (Twin Blades). That leaves Anima Weaver, Ranger, Warden, Wildcaller and Artificer with no woodland drop. They still get the normal LOOT_D13 band roll, so canon's every-class loot rule holds, but the woodland rule needs a stated fallback. Three related points were never logged, even though woodland_set.json says they were logged in OPEN-QUESTIONS:
- (a) the D13 drop rule for the other 5 classes;
- (b) tools made with Crafting 10 at the family bench, while canon makes them with Smithing (SK04) at the forge;
- (c) the battle-axe mapped to Greatblade, because canon has no axe weapon form.

Small naming point: "Woodland Hatchet" does not fit the 2026-10-27 decision that the gathering axe is two-handed.

**Evidence.**
- docs/specs/build-1-40/tyler-woodland-weapons.md line 22: "other classes get the one their weapon forms allow"
- data/loot_tables.csv LOOT_D13: "at least one usable weapon/armor option for every class"
- data/weapon_profiles.csv: no axe form. FORM_GREATBLADE classes ["Warrior"].
- data/recipes.csv REC_TOOL_01_AXE: skill SK04, station forge
- v4.3 woodland_set.json lines 145 and 164: "logged in OPEN-QUESTIONS" (it is not)

**Suggested fix.** Add one open question covering (a), (b) and (c) with provisional defaults: the other classes get normal band gear only, tools stay Smithing at the forge as in canon, and the axe is a Greatblade variant. Correct the false "logged" note in the data on the PC copy. Rename the hatchet if it stays two-handed.

**Question for Tyler.** Your battle-axe has no weapon type in canon. Should it count as a Greatblade, a Warhammer, or a new Axe type?

### 8. Canon has no base run speed, and the OPEN14 escort depends on one
Type: gap-missing. Severity: minor.

**What is wrong.** Canon never sets the player's walk or run speed, and step 2 is about to retune movement. Most related numbers are safe. Mount speeds are already multiples of "ordinary running". The terrain route times are openly based on 5 m/s. The Warrior charge (12 m/s) and the class dashes (fixed metres) are absolute values. The one real exposure is the OPEN14 wagon escort, fixed at 2.2 m/s with an 18 m wait distance. If run speed goes up from v4.3's 6.8 m/s, the escort turns into stop-and-wait. The v4.3 speed is history, not canon.

**Evidence.**
- 55-First-Playable-Design-Completion.md line 76: "Follow at 2.2 m/s; wait if player is more than 18 m"
- data/licenses.csv LICENSE_GROUND: "1.6 times ordinary running"
- 58-Installed-Terrain-Fitting.md line 35: "a stated 5m/s assumption, not measured player speed"
- v4.3 data/characters/warrior_orange.json: run 6.8, sprint 9.0

**Suggested fix.** When step 2 picks the run speed, store it as one named data value and record it as a dated canon decision. Re-check the OPEN14 escort speed and wait distance against it, and re-run the route-time estimates. The mount speeds need no rewrite.

**Question for Tyler.** When we set the new run speed, should the wagon escort scale with it automatically?

### 9. The stance bar's "show when a stance is learned" default can never trigger
Type: gap-missing. Severity: minor.

**What is wrong.** Canon keeps a four-slot stance bar in several places. No canon class technique is a stance. The closest is Firm Footing, which is an ordinary tree utility. The canon data binding treats the bar as a small general bar ("Learned actions and actual owned consumables"), so it can still be used. But the 2026-10-27 provisional HUD default (by Claude, pending Tyler) hides the bar "until a stance is learned", and canon never defines that trigger. The round-1 mockups also label it "Stance · Guard", which suggests stances that do not exist. Not in OPEN-QUESTIONS.

**Evidence.**
- 38-HUD-Menus-and-Interaction-Design.md line 9: "four-slot stance bar and six-slot pet-command bar"
- studio/DECISION-LOG.md line 44: "the stance bar hidden until a stance is learned"
- data/existing_hud_modules.csv HUD_MODULE_stance_bar: "Learned actions and actual owned consumables"
- data/classes.csv: active_class_aura_limit 1

**Suggested fix.** Change the default to something canon defines. Either show the bar once the player binds anything to it, or use it for the one active class aura. Fix the mockup label.

**Question for Tyler.** Canon has no stances. Should the stance bar hold your class aura instead, or be hidden for now?

### 10. OQ42 calls BU02 a research proposal, but canon already has farming and animal stations; Velluun shearing has no skill
Type: gap-missing. Severity: minor.

**What is wrong.** OQ42 and STEP1-REVIEW call canon BU02 "still a research proposal". mechanics_coverage marks BU02 as addressed. Canon already has SK12 Farming and SK17 Beastkeeping, a public cultivated bed and animal shelter in Old Crown Ford, crop and care-kit recipes, and a level-1 crop called Nerali. OQ42's actual decision still stands: homestead livestock and crops are scenery for now, and canon's housing plot sizes are still "proposed". Only the stated reason is wrong. Separately, no canon skill or tool covers shearing an animal. Forage Shears are a plant tool, and Teral Fiber comes from foraging stems. OQ44 already lists the missing Velluun creature and item records, but not which skill shears it or whether the fleece can stand in for Teral Fiber in cloth recipes.

**Evidence.**
- OPEN-QUESTIONS.md line 68: "canon BU02, still a research proposal"
- data/mechanics_coverage.csv line 98: BU02 "Addressed by completed baseline rules"
- data/station_contracts.csv STATION_CULTIVATED_BED: "Basic public workshop in Old Crown Ford"
- data/native_resource_names.csv line 62: M_FARMING_01 "Nerali"
- data/items.csv line 899: MAT_01_FIBER "Foraging stem harvest"

**Suggested fix.** Correct OQ42 and STEP1-REVIEW to name the canon town stations, and use Nerali for the home crops. Add two points to OQ44: shearing is a Beastkeeping action, and Velluun Fleece joins the MAT_01_FIBER cloth recipes or not.

**Question for Tyler.** Should shearing Velluun be a Beastkeeping action, with fleece usable like Teral Fiber?

### 11. Canon text has fallen behind the newest decisions, and the generator scripts would stamp the old build hold back in
Type: decision-conflict (latent). Severity: minor.

**What is wrong.** Nothing is blocked today, but four things could cause trouble.
- Chapter 56, the chapter 57 header and WORK-STATUS line 5 still carry the old build hold. The release (2026-10-19) lives in AGENTS.md rule 7, DECISION-LOG and OQ36, all outside the canon folder.
- rebuild_package.py calls publish_consolidated.py. That script rewrites WORK-STATUS wholesale with "Game implementation remains on user hold" and re-injects the hold banner and recap. The rebuild plan never runs it, so the danger is dormant.
- validate_design.py hard-codes catalogue counts, for example 25 native creatures and 20 review rows. Any future catalogue addition fails validation.
- By the written definition (chapters plus sources/ files dated 2026-10-16 or later), the 10-19 and 10-27 Tyler decisions in DECISION-LOG are not canon, and no sources/ file is dated after 10-16. Their precedence over older canon text (for example the 10-27 click gather against chapter 60's "hold Use") is not written down anywhere. The gather clash itself was already raised in HUD council round 2.

**Evidence.**
- docs/review/full-game-design/publish_consolidated.py line 142: "Game implementation remains on user hold"
- 56-First-Playable-Ready-to-Build.md line 3: "implementation remains on Tyler's hold"
- validate_design.py line 154: len(native_creatures)==25
- AGENTS.md: "sources/ decision files dated 2026-10-16 or later"

**Suggested fix.** Add one line to AGENTS.md and START-HERE: dated Tyler entries in DECISION-LOG count as the newest canon decisions. Or write a dated sources/2026-10-27-Rebuild-Decisions.md. Remove the hold text from publish_consolidated.py, or add a "do not run" note. Replace hard-coded counts with checks against the live catalogues.

### 12. Canon's pipeline gate (a creature in combat, an effect in motion, a reimport check) is not named in the rebuild
Type: gap-missing. Severity: minor.

**What is wrong.** Canon's GATE_PILOT asks for one creature in combat, one environment corner in gameplay, one effect in motion and a source/export reimport check. Its status is not_run. Step 2 already plans a greybox fight with hit-stop and gather particles, so combat feel is covered. But no rebuild doc mentions GATE_PILOT or a reimport check. The 2026-10-27 first golden assets are the mannequin and the 30 m corner, with no creature. So no arted canon creature and no finished effect goes through the Blender-to-Godot pipeline before the vertical slice. The gate says to pass it "before large batches", and those batches come after the slice, so this is a timing gap, not a conflict.

**Evidence.**
- data/build_readiness_gates.csv line 3, GATE_PILOT: "One creature in combat", "One effect in motion", status not_run
- START-HERE-NEXT-SESSION.md step 3: "Character and world shaders, a style room, the UI theme, a reference sound set"
- studio/DECISION-LOG.md lines 35 and 37: mannequin and corner are the first golden assets

**Suggested fix.** When Tyler approves step 3, add the reimport check, one canon creature blockout (Ruvashi or Velluun) fighting the mannequin, and one hit or gather effect. Mark GATE_PILOT when they pass. Otherwise, state that GATE_PILOT is signed off at the vertical slice.

**Question for Tyler.** Should the golden-reference step also prove one creature fight and one effect?

### 13. Homestead terrain edits need a re-export step and a World Tree skyline check
Type: build-plan. Severity: minor.

**What is wrong.** Canon does not ban terrain changes. Chapter 58 line 11 describes what the survey preserved, and line 50 expects later edits ("Rerun the export before fitting if installed terrain or water changes"). Two process steps are missing from the rebuild plan:
- Step 5 places things at canon positions from terrain_fit.json. Neither the plan nor the 2026-10-27 world-corner decision says that sculpting the hill path or adding the stream bend means rerunning the terrain export and refitting SITE_OPEN_HOME and its routes first.
- SITE_OPEN_HOME's construction rule is "conceal late World Tree skyline". Crop fields, pens and a stream clearing open up the canopy, and the deferred World Tree reveal must still hold. Nothing makes that a checklist item.

The farm itself is already OQ42.

**Evidence.**
- 58-Installed-Terrain-Fitting.md line 50: "Rerun the export before fitting if installed terrain or water changes"
- data/terrain_fit.json line 37, SITE_OPEN_HOME: "conceal late World Tree skyline"
- studio/DECISION-LOG.md line 37: "one winding hill path, a stream bend, forest edge"

**Suggested fix.** Add to step 5: after any terrain or water edit near the opening sites, rerun the export and refit before trusting canon positions. Add a "World Tree hidden from the homestead" check to the corner layout review. No Tyler decision is needed.

### 14. The family starter guide stays home after OPEN04; nothing says who guides the player next
Type: player-experience. Severity: minor.

**What is wrong.** The 2026-10-27 decision names a family member at the homestead as the starter guide. In canon the player leaves home at OPEN04 (beat 4 of 17), and the family stays behind. tyler-feedback already asks for a first-hour flow, a quest tracker and a help panel. What is missing is a hand-off map: the family guide at home, then Field Notes, the tracker and the hints switch (chapter 11) from the camp to Bartle (OPEN05-OPEN10), then Bartle. Any gathering lesson at home should stay optional so the departure stays short, as chapter 32 requires.

**Evidence.**
- 32-Opening-Campaign-Continuity.md line 62: "a pacing target, not a gate on the garden exit"
- data/opening_build_beats.csv OPEN04: "Say goodbye and leave"
- studio/DECISION-LOG.md line 32: "a family member at the homestead as the starter guide"

**Suggested fix.** In the step 4 mockup, map guidance across OPEN01-OPEN17 as described above. Keep home gathering tips optional.

**Question for Tyler.** After the player leaves home, should Field Notes and the tracker guide them until Bartle?

### 15. The farm's Tharuun is a faction mount in canon
Type: player-experience (flavour). Severity: minor.

**What is wrong.** The 2026-10-27 farm pick uses MOUNT01 Tharuun as the family's work animal. In canon Tharuun is a faction mount: level-20 licence, 60 gold like every faction mount (the ordinary Varushi costs 18), sourced by "Faction Champion purchase". Farm use fits canon's description ("calm around wagons", other name Hearthhorn), so this is not a contradiction. But nothing explains how a farming family owns a faction-rank animal (for example an untrained work herd), and nothing ties it to the later riding path. Affordability is already OQ2 and OQ40, and Bartle's pack animal is already noted in stage-a-records.md line 74.

**Evidence.**
- data/mounts.csv MOUNT01 Tharuun: license_level 20, price_gold 60
- data/items.csv line 872: "Faction Champion purchase"
- studio/DECISION-LOG.md line 33: "used here as the farm's work animal"

**Suggested fix.** Add one family line about it being a work beast, not a trained riding mount, or a hint about earning your own at level 20. Decide whether it leads into the riding quest.

**Question for Tyler.** Should the family's Tharuun hint at earning your own mount at level 20?

### 16. "Wild cousin" for Ruvashi is redundant: CR001 is already the wild animal
Type: decision-clarification. Severity: minor.

**What is wrong.** The 2026-10-27 decision says tame Velluun and Ruvashi get "bigger, shaggier wild cousins". For Ruvashi that is redundant. Canon CR001 is already the wild, territorial animal. It is the OPEN11 roadside group, the source of Ruvashi Hide, and the D13 boss. Canon also has a domestic line: willing adults bred through Beastkeeping, and the Mossfoot companion. So tame and wild already sit side by side, like pigs and wild boar. For Velluun, a new domestic animal with no wild form, a wild cousin really is new design work. Small flavour gap: no family line mentions keeping tame Ruvashi while the player hunts wild ones.

**Evidence.**
- studio/DECISION-LOG.md line 33: "tame Ruvashi (canon CR001, the garden-raised kind)"
- studio/DECISION-LOG.md line 37: "tame Velluun and Ruvashi get bigger, shaggier wild cousins"
- data/opening_build_encounters.csv OPEN_ENCOUNTER_SCAVENGERS: CR001 "Dangerous roadside Ruvashi group"
- data/care_jobs.csv CARE_BREED_BRUSH: "willing domestic adult instance records"
- data/dungeons.csv D13 boss: "Rootwarden Ruvashi"

**Suggested fix.** Write down that the Ruvashi wild cousin is CR001 and needs no new creature row. Only Velluun needs a new wild design. Optionally add one family line about wild versus garden Ruvashi in the narrative pass.

**Question for Tyler.** Do wild and farm Ruvashi need a different look, or is CR001 enough?

### 17. Field Notes has no canon page, and the question is not in OPEN-QUESTIONS
Type: tracking gap. Severity: minor.

**What is wrong.** Tyler's 2026-10-27 decision adds Field Notes, a book that fills in as you examine or gather. Canon chapter 40 and existing_hud_tabs.csv give it no page, key or slot. The nearest page is the Lore Book tab of the Map & Quest Log, which is about story recaps. HUD councils in rounds 1 and 2 both asked where Field Notes should live. Tyler has not answered, and the question never reached OPEN-QUESTIONS.md, so it can get lost.

**Evidence.**
- studio/DECISION-LOG.md line 32: "Adds Field Notes (a book that fills in as you examine or gather)"
- 40-Existing-HUD-Data-Bindings.md line 129: "Map & Quest Log — Lore Book"
- OPEN-QUESTIONS.md: no match for "Field Notes"

**Suggested fix.** Add it to OPEN-QUESTIONS with the provisional default "a Field Notes tab beside the Lore Book in the Map & Quest Log".

**Question for Tyler.** Should Field Notes be a tab beside the Lore Book, or its own key?

### 18. Several 2026-10-19 specs and decisions contradict the rebuild but are not marked superseded
Type: build-plan (stale docs). Severity: minor.

**What is wrong.**
- The play plan to level 40 still gives the old order: Tyler accepts the pilot, then integrate into v4.3.
- The hold-validator spec says "The pilot is one-handed". The gathering axe is now two-handed.
- The jungle-ambience spec is the sound work that STEP1-REVIEW ruled "cut and redo". TASK-MAP still sends sound work to it.
- DECISION-LOG lines 11 and 14 ("code only; no new Blender clips") were replaced by the 10-27 Rigify and mocap route, with no superseded note.
- The OQ 1-11 decision memo still says "awaiting Tyler", although those questions are closed.

OQ 6, 23, 32 and 35 should be re-checked with Tyler, not parked automatically. The pilot is still the base, and the validator thresholds still apply to real clips.

**Evidence.**
- docs/specs/2026-10-19-play-plan-to-level-40.md line 6: accept the pilot or call it "good enough"
- docs/specs/2026-10-19-hold-validator.md line 135: "The pilot is one-handed"
- studio/TASK-MAP.md line 16: points to 2026-10-19-pilot-jungle-ambience.md
- studio/DECISION-LOG.md line 11: "code only; no new Blender clips"
- docs/decisions/2026-10-19-open-questions-1-to-11.md line 3: "Status: awaiting Tyler"

**Suggested fix.** Add a one-line "SUPERSEDED 2026-10-27 by the rebuild" banner to each spec. Add superseded lines to DECISION-LOG. Mark the memo closed. Point the TASK-MAP sound and gathering rows at the 10-27 research.

### 19. whole_design_review counts are an old snapshot
Type: data-mismatch (bookkeeping). Severity: minor.

**What is wrong.** The count fields in whole_design_review.csv are from around 16 October. The live catalogues are bigger: dungeons 12 against 16, items 955 against 1145, recipes 818 against 968, vendor stock 992 against 1252, native names 110 against 300. The new content was reviewed. Chapter 36 says the old counts are historical, and chapter 57's crafting/world review passed 59 checks, including D13-D16. But the CSV rows were never updated to say so, and the validator checks only the row count, so drift like this goes unnoticed.

**Evidence.**
- data/whole_design_review.csv REVIEW09: "dungeons": 12
- REVIEW05: "items": 955. REVIEW06: "recipes": 818.
- 36 chapter line 154: "Earlier counts...are historical where those catalogs supersede them"
- validate_design.py line 197: checks only that there are 20 rows

**Suggested fix.** Add a "superseded by ch57 crafting/world review" note to the rows, or refresh the counts. Optionally, make the validator compare the recorded counts with the live catalogues. No full re-review is needed.

### 20. The retired name "Mauler" is still in canon text, generators and the built game
Type: contradiction. Severity: minor.

**What is wrong.** Chapter 33 renamed CR003 to Khorvask, and canon's naming rule says former draft labels are history. "Mauler" is still in:
- canon text: ch08 line 888, ch32 lines 118, 517 and 520, side_quests S78, opening_side_details DETAIL_S78, opening_scenes OPN11 and world_visual_atlas.json;
- the generators: build_campaign.py, build_opening_continuity.py, build_encounters.py, build_spaces.py and build_people.py;
- the v4.3 copies: game/data/canon, stage_scripts_side.json and gen_side_stages.py.

The same drift exists for "Cistern Maw" and "Lantern Maw" in the 2026-10-16 Dungeons source, and for "Vent Strider" in ch18 and dungeon_rooms.json. stage-a-records.md lines 51 and 54 already noted this, but it never reached OPEN-QUESTIONS and was never fixed.

**Evidence.**
- data/side_quests.csv S78: "overcome its dangerous occupants and Mauler"
- data/native_naming_rules.csv NAME_RULE03: "former draft labels are history"
- docs/specs/build-1-40/stage-a-records.md line 51: rename "in the next canon pass"

**Suggested fix.** Do one renaming pass over canon text, the generators and the game copies. Then rerun the text checker, because stage_scripts_side.json is checked word for word against canon. No Tyler decision is needed.

### 21. The v4.3 campaign README describes the wrong boss rule
Type: data-mismatch (stale note). Severity: minor.

**What is wrong.** The README says dungeon bosses use the dungeon multipliers (12 HP, 1.4 damage). The built data follows OQ37 and the rule in dungeon_encounters.json. D01 and D02 use the boss-class species row at 8 / 1.2. D13 uses 10 / 1.3 and D03 uses 12 / 1.4. Boss level is the catalogue level clamped to the dungeon band. The data is consistent; only the README is wrong. tyler-woodland-weapons.md line 27 also calls canon "ambiguous between x12 and x8" for D13, but dungeons.csv gives 10 / 1.3 outright. The 3,400 HP figure there is still correct. This matters because parts taken from the parts bin carry this README with them.

**Evidence.**
- v4.3 data/campaign/README.md line 58: "Dungeon bosses use the dungeon multipliers (12 HP / 1.4 damage"
- v4.3 creatures_campaign.json d01_boss_khorvask: hp 4448 (the species row)
- dungeon_encounters.json line 21: "clamped to [ordinary level, band top]"
- OPEN-QUESTIONS.md OQ37: "D01, D02 = 8 / 1.2"

**Suggested fix.** Rewrite README line 58 to point at OQ37 and dungeon_encounters.json. Correct the woodland-spec remark. Both files are PC-owned, so make the change on the PC copy.

### 22. The origin keep-free zone still describes the removed hub
Type: housekeeping. Severity: minor.

**What is wrong.** PROTECT_HOME is a 250 m keep-free circle at the world origin, and chapters 13 and 21 call it "existing". Tyler's 2026-10-19 wipe removed the garage hub there and made the area ordinary world. The two rules do not conflict: keep-free only bars new cave mouths, big features and housing claims. No canon site sits inside the circle (the homestead is at -1496, 904), and canon never places the garage. What is left is a stale label, and a 250 m stretch of plain land that no file fills.

**Evidence.**
- data/protected_design_zones.csv PROTECT_HOME: "Existing keep-free area: no new cave mouths or big features."
- 13-Remaining-Systems-and-Content-Rules.md line 57: "The public keep-free area around origin remains intact"
- studio/DECISION-LOG.md line 22: "Remove the garage hub ... wipe that area"

**Suggested fix.** Re-label PROTECT_HOME as a plain-wilderness buffer. Only ask Tyler if he wants that spot kept for his future garage.

**Question for Tyler.** Keep the world centre empty for your future garage, or let it be normal land?

### 23. TARGET's reference images are not in the repo
Type: gap-missing. Severity: minor.

**What is wrong.** TARGET.md says the reference images are in docs/review/full-game-design/references/. In git, that folder holds only three JSON files (dragonite-ridge-match, forest-visual-target-v01 and v02). None of the five listed images is there. They exist only on the PC master, and they are not gitignored; they were just never synced. Cloud agents and council reviewers working from the repo cannot open the lookdev targets that TARGET names.

**Evidence.**
- docs/specs/rebuild/TARGET.md line 14: "Files are in docs/review/full-game-design/references/"
- Repo references/ folder: three .json files, no images

**Suggested fix.** Say in TARGET that the images are on the PC only. Keep the third-party Avatar and Aion stills out of git. Add the studio-made forest-visual-target-v02.png (3.2 MB) to the repo if Tyler agrees.

---

## Coverage note

**Part 1: built data against canon.** The 117 canon JSON copies in v4.3 data/canon match their manifest and current canon. Item names in items_campaign.json match canon (554 records, 0 mismatches). Class and general-skill XP curves match the canon formulas. MQ01-MQ08 reward budgets match. I diffed the woodland set overlay, creatures_campaign boss numbers, pilot starter_resources, input_contract and gathering_equipment. The pilot's source hashes match for the canon files but not for the three v4.3 HUD and input sources (finding 6). I did not re-derive vendor stock prices, every recipe line or every stage objective line by line; the generator and its tests are trusted there.

**Part 2: self-audit records.** Read in full: design_gap_ledger, whole_design_review (counts checked against the live catalogues), beta_blockers, opening_design_closures, opening_continuity_rules, protected_design_zones, review_resolution_acceptance, review_runtime_contracts and build_readiness_gates. rebuild_package.py, publish_consolidated.py and validate_design.py were read for hard-coded counts and injected text. The package build was not run.

**Part 3: 2026-10-19 specs.** Read: the play plan, hold-validator, jungle-ambience, gpu-budget-plan, the skill-to-motion map header and the OQ 1-11 memo. The skill-motion --check reports STALE, but only on a rules-file hash line (probably line endings), so it is not reported.

**Limits.** No Godot runs and no file edits; one scratch script was written in the scratchpad. Known OQ 1-46 items appear only where new evidence was added. Likely overlap with other reviewers: the stale START-HERE and AGENTS.md rule 7 wording is folded into finding 1.
