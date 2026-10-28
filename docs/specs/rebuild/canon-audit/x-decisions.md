# Canon audit: decisions, open questions and rebuild records (area x-decisions)

Date: 2026-10-28. Read-only audit. No file was edited.

Scope: studio/DECISION-LOG.md, OPEN-QUESTIONS.md (OQ 1-46), the rebuild plan in docs/specs/rebuild/, and the canon chapters and data those records touch. The finder raised each finding and a second pass checked it. Where the check found a finding overstated, the text below uses the corrected version.

Rule used: inside canon, the newest dated Tyler decision wins. History is never a conflict. Known open questions only count when this audit adds something new.

Severity order: 3 major, then 21 minor.

---

## Major

### 1. The "restart from the pilot" decision is missing from the decision log, and the rule files still say to build into v4.3
Type: decision-conflict. Severity: major.

What is wrong: On 2026-10-27 Tyler chose to restart from the visual pilot and keep v4.3 only as a parts bin. That choice is recorded in STATUS, STEP1-REVIEW, tyler-feedback and the 10-27 journal, but not in the decision log. The files a new session reads first still send work to v4.3. The "new master project" is mentioned but never named: it could be the pilot folder itself, a copy of it, or a fresh project. Nothing says whether the new master has the isolated test runner that START-HERE needs. This is a records and onboarding conflict, not a story conflict. It is still the most likely way for a fresh session to build in the wrong place.

Evidence:
- STATUS.md:37 "Tyler restarted from the pilot; v4.3 is a parts bin"
- docs/specs/rebuild/STEP1-REVIEW.md:3 "v4.3 is a parts bin only."
- AGENTS.md rule 7 "build the levels 1-40 content into the v4.3 game"
- studio/QUICK-CONTEXT.md:9 "game/ — main game v4.3 (canonical)"
- studio/QUICK-CONTEXT.md:18 "Settled: v4.3 is the current game"
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:25 "Game master: ...immersive-anima-v4.3"
- START-HERE-NEXT-SESSION.md:17 runs Godot only through the game folder's tests/run_suite.py
- studio/DECISION-LOG.md:41 "The Godot ones wait for the new master project."
- studio/ASSET-LICENCES.md:28 also points at the unnamed new master.

Suggested fix: Add a dated DECISION-LOG line for the pilot restart that names the master project path. In the same change, update AGENTS.md rule 7 and its "Where things go" table, QUICK-CONTEXT lines 9, 10 and 18, and START-HERE lines 17 and 24-30. Say whether the new master has a headless test runner.

Question for Tyler: Is the new master the pilot folder itself, a fresh copy of it, or a brand-new project?

### 2. Canon's HUD rules point at v4.3's HUD code, which the pilot restart left behind
Type: build-plan. Severity: major.

What is wrong: Canon (ch40, ch55, ch59) and the 2026-10-27 UI-look decision all assume the installed v4.3 HUD stack: HudService, UiContent, UiState, UiActions, the game bridge and layout_a.json. Since the restart, the base is the pilot, which has no autoloads and only a label for a HUD. No decision, open question or rebuild step says whether that HUD stack (code, widgets, bindings, tests) gets ported or rebuilt. START-HERE step 4 still says to "build on the existing WoW-style HUD". The HUD reskin rounds are mockups with no build target. The 2026-10-20 "no parallel UI" decision was written while v4.3 was master, so it does not settle this.

Evidence:
- 40-Existing-HUD-Data-Bindings.md:7 "The game has HudService, UiContent, UiState, UiActions, a game bridge"
- 59-Claude-Continuation-and-Visual-Pilot.md:21 "Preserve the HUD design and 12+12 slots, populate and connect it"
- studio/DECISION-LOG.md:39 "Keep Layout A ... and every ch40 data binding"
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:37 "then build on the existing WoW-style HUD"
- STEP1-REVIEW.md:3 "v4.3 is a parts bin only."

Suggested fix: Make an explicit port-or-rebuild decision. Porting is recommended because the ch40 bindings and file hashes already exist. Log it, and add the port as a named task before the step 3 UI theme and step 4. Fix the stale "Game master" line in START-HERE as part of finding 1.

Question for Tyler: Port the v4.3 HUD code into the new game, or rebuild the HUD from scratch?

### 3. Canon gives two global cooldowns (0.8 s in ch01, 1.5 s in ch55), and OQ 11 says canon gives none
Type: contradiction. Severity: major.

What is wrong: OQ 11 says canon defines no global cooldown. That is wrong, and canon actually gives two values that disagree. Chapter 1 sets 0.8 s "global action recovery". Chapter 55 adopts data/opening_warrior_action_contracts.csv, and every row of that file says the offensive GCD is 1.5 s from commit, with a 0.15 s input queue. Auto-attack also runs on the same 1.5 s cadence. These may be two separate timers (a short recovery inside a longer offensive cooldown) or a real clash. Canon does not say which. OQ 11's provisional 1.5 s matches ch55, so it does not go against canon. Closing OQ 11 at 0.8 s would quietly settle the clash the wrong way.

OQ 14 (move while casting) is partly answered. Ch01 says movement continues during most actions, and the ch55 data says movement and dodge remain available. The heavy-channel exception is only a provisional default, not canon. OQ 13 (cancel) can cite ch01's "authored commitments" line as context, but cancel timing stays open.

Evidence:
- OPEN-QUESTIONS.md:23 "Canon defines neither ... provisional default 1.5 s global cooldown"
- 01-Game-Rules.md:37 "Global action recovery is 0.8 seconds"
- 55-First-Playable-Design-Completion.md:87-91 adopts the Warrior action contracts, "same 1.5 s cadence"
- data/opening_warrior_action_contracts.csv every row "Offensive GCD is 1.5 s starting at commit"
- 01-Game-Rules.md:37 "Signature attacks have authored commitments rather than animation cancellation"

Suggested fix: Rewrite OQ 11 so it cites both chapters and asks whether these are two timers or one conflict. Cite ch01 and the ch55 data in OQ 14 as partial answers. Add ch01 as context to OQ 13. The step 2 Feel measurement sheet should record both values until Tyler decides.

Question for Tyler: Is 0.8 s recovery a separate timer inside the 1.5 s attack cooldown, or should one value win?

---

## Minor

### 4. The HUD default "stance bar hidden until a stance is learned" would hide it forever
Type: data-mismatch. Severity: minor.

What is wrong: Decision 44's provisional default ties the 4-slot stance bar to learning a stance. Canon defines that bar as a general small bar for learned actions and owned consumables. No ability in the class data is a stance. Firm Footing's "plant a stance" is a 5-second self-buff. Under this default, the bar canon says to keep never shows. Separately, "rested XP hidden" assumes a system canon never defines. Rested XP appears only as the PR05 line in mechanics_coverage and ui_feature_routes, which wrongly claims it is "Addressed by completed baseline rules".

Evidence:
- studio/DECISION-LOG.md:44 "the stance bar hidden until a stance is learned"
- data/existing_hud_modules.csv HUD_MODULE_stance_bar "Learned actions and actual owned consumables"
- data/hud_spell_projection.csv CL01_A12 "Plant a stance for five seconds"
- 38-HUD-Menus-and-Interaction-Design.md:9 "four-slot stance bar and six-slot pet-command bar"

Suggested fix: Change the default to "hidden while empty, shown once any action or consumable is placed in it". Record that rested XP is not in canon, so the XP bar has no rested segment until a system exists. Both defaults are marked pending Tyler, so put the change to him for a quick yes; do not apply it silently.

### 5. OPEN-QUESTIONS was not re-sorted after the 10-27 restart
Type: other. Severity: minor.

What is wrong: Several rows are stale.
- OQ 31 (fishing as the first showcase loop) is replaced by decisions 32 and 35 (gathering, and the two-handed chop as the first clip).
- OQ 36 is marked DECIDED but still sits under "Still open".
- OQ 6, 32 and 35 concern the pilot's code-driven arms and checkpoint numbering, which STEP1-REVIEW rejects.
- OQ 1 (v4.3 nine-skill save) and OQ 24 (runtime IK for the v4.3 hold route) need a note that v4.3 is now a parts bin.
- OQ 43 is partly settled. The tree and ore card is decided; the NPC part is still open (see finding 11).
- OQ 37-41 are still valid canon questions. Only their "Applied" notes refer to the rolled-back v4.3 build.
- OQ 44 and OQ 5 are not stale. The grey test mannequin does not settle the canon representative character.
DECISION-LOG lines 16 (triangle budget), 18 (pick wrist 25 deg) and 19 (Kenney audio verdict) are still "pending Tyler" with no matching OQ row. Line 19 is answered by "Sound: cut and redo". Line 18 belongs to the rejected code-arm route. Line 16 may be replaced by PLAYBOOK section 17.

Evidence:
- OPEN-QUESTIONS.md:47 "First life-skill showcase loop = fishing? | Yes"
- studio/DECISION-LOG.md:35 "The first clip is the two-handed chop."
- docs/specs/rebuild/STEP1-REVIEW.md:11 "code-solved arms, not real animation"
- STEP1-REVIEW.md:12 "Sound: cut and redo"
- studio/DECISION-LOG.md:16 "which applies to the player body is open. — Claude (pending Tyler)"

Suggested fix: Re-sort the file into three groups: decided, obsolete after the restart, and still open. Move OQ 37-41 to "apply when that content is rebuilt". Close or carry over DECISION-LOG lines 16, 18 and 19.

### 6. START-HERE says the step order is not approved and step 0 is next; both are out of date
Type: build-plan. Severity: minor.

What is wrong: START-HERE-NEXT-SESSION.md line 41 says steps 3 and 4 are "not approved yet", and lines 43-49 make step 0 the first thing to do. TARGET.md and STATUS.md say Tyler confirmed the full order on 2026-10-27, step 0 is done and step 1 is done. A fresh session would redo step 0 and ask Tyler again. Putting the mannequin and chop before movement and camera tuning is not drift, because Tyler chose it in decision 35. What is still missing is one line saying the mannequin baseline counts as step 2 (Feel) work, and when the STEP1-REVIEW movement and camera fixes follow it. This overlaps finding 1 (same file, stale "Game master" and test command).

Evidence:
- START-HERE-NEXT-SESSION.md:41 "step 3 and step 4's position, which he has not approved yet"
- docs/specs/rebuild/TARGET.md:36 "Tyler confirmed the full order on 2026-10-27"
- STATUS.md:37 "Next: add-on inventory review, then the mannequin baseline."
- STEP1-REVIEW.md:6 "Movement: fix. Too slow, floaty with no weight"

Suggested fix: Update START-HERE: order confirmed, steps 0 and 1 done, next is the add-on review then the mannequin baseline. Add one line placing the mannequin under step 2 and naming when movement and camera get fixed.

Question for Tyler: Do the movement and camera fixes come right after the mannequin chop, or later?

### 7. The canon edits the 10-27 decisions need have no owner
Type: build-plan. Severity: minor.

What is wrong: Two 2026-10-27 decisions change canon text, but no task writes them into the chapters and data. Click-to-gather replaces ch60's "hold Use". The Velluun needs creature and item records (OQ 44). Today these changes live only in the decision log and OPEN-QUESTIONS, so anyone reading ch60 or the catalogues finds the old rules. The ch38 theme note is waiting on purpose until the theme is approved. The PC-sync overwrite risk is already covered by the AGENTS.md sync rule.

Evidence:
- studio/DECISION-LOG.md:32 "replaces ch60's 'hold Use' with click to start"
- OPEN-QUESTIONS.md:70 "Still to do: canon creature record and item record."
- OPEN-QUESTIONS.md:72 "ch38 needs a note when the theme is approved."
- docs/specs/rebuild/TARGET.md:14 names the PC master design folder

Suggested fix: Add one small "canon amendments" task to the rebuild plan. Apply the ch60 note and the Velluun creature and item records in the PC master copy, then sync, then run the design validator. Add the ch38, ch40 and ch59 notes when the theme is approved (see finding 22).

### 8. Two competing licence registers, and the CMU mocap is logged in neither
Type: gap-missing. Severity: minor.

What is wrong: Canon says provenance goes in the existing Assets\ASSET_LICENSES.csv and the production asset register, with no competing tracker. The studio rules (AGENTS rule 6, PLAYBOOK section 17, the asset-licence, audio-pass, blender-asset and pull-request skills) log only in studio/ASSET-LICENCES.md and never mention the canon registers. Rows are already split. The Kenney packs are in the CSV, while the pilot's Kenney clip uses are only in the .md. The CMU mocap clips adopted on 2026-10-27 (79-1, 80-71, 79-4, 80-5) are in neither. Nothing has been downloaded yet, so this is a to-do before first use, not a breach.

Evidence:
- 59-Claude-Continuation-and-Visual-Pilot.md:86 "Use Assets\ASSET_LICENSES.csv and the catalogue's records."
- 59-Claude-Continuation-and-Visual-Pilot.md:101 "do not replace them with a competing tracking system"
- AGENTS.md rule 6 "Log every outside asset in studio/ASSET-LICENCES.md"
- studio/DECISION-LOG.md:35 "CMU allows use in sold products but not resale of the data"

Suggested fix: Name one master register, or state that the studio .md is a per-use log pointing at CSV rows. Add the CMU row, with a saved copy of the terms page, at download time.

Question for Tyler: Which licence log is the master: the Assets CSV on the PC, or the studio list?

### 9. The decision log never marks the 10-19 and 10-20 decisions that 10-27 replaced
Type: decision-conflict. Severity: minor.

What is wrong: The decision log has no "superseded" markers. Line 21 ("do not stop Tyler for routine fixes") and line 23 ("build all night with a reviewer per task") are clearly replaced by line 29 (one small step, then Tyler checks) and line 42 (the build council). Lines 11 and 14 (pilot code-only grip and hip weight, no new clips) are replaced by implication through decision 35 and PLAYBOOK section 17. Line 19's pending audio trial already has its verdict. The "newest at the bottom" rule limits the risk, but a reader can still pick up the wrong working style. Do not tag lines 18, 22 or 24 without evidence.

Evidence:
- studio/DECISION-LOG.md:23 "build all night with a reviewer per task"
- studio/DECISION-LOG.md:29 "Pace: one small step, then Tyler checks."
- studio/DECISION-LOG.md:11 "cheap route (code only; no new Blender clips...)"
- studio/PLAYBOOK.md:124 "Animation: real clips ... Code only places the player"

Suggested fix: Append "Superseded by 2026-10-27 (#29, #42)" to lines 21 and 23, and "pilot only; rebuild uses #35 and PLAYBOOK section 17" to lines 11 and 14. Delete nothing.

### 10. OQ 2, 3 and 8 are already answered by canon; OQ 7 should be narrowed
Type: other. Severity: minor.

What is wrong: OQ 2 (mount cost) is answered: the mount is not free, local work can pay for it, and qualification persists. Only price tuning stays open, as a playtest note. OQ 3 (per-character story completion) is answered directly by ch01, with support from ch17 and ch13. OQ 8 (Anima Tending) is clear in canon 02; only a research report pushes against it. OQ 7 should not be closed. Ch25 settles that the Longsword is one-handed, but its length and proportions are a real gap. The OQ section header also says every row is inside canon or a real gap, and rows 2, 3 and 8 break that.

Evidence:
- 20-World-Activities-and-Pacing.md:49 "not automatically affordable or free; useful local work can finance it"
- 42-Riding-and-First-Flight.md:7 "Qualification persists even if the player needs to save longer."
- 01-Game-Rules.md:87 "One player's victory does not make a newcomer unable to fight Ashkarath"
- 17-Launch-Scope-and-Implementation-Order.md:9 "Private/party story instances handle unique outcomes."
- OPEN-QUESTIONS.md:20 "Anima Tending. Canon 02 defines it as pressure, bypass..."

Suggested fix: Close OQ 2, 3 and 8 with these citations, keeping a mount-price playtest note. Narrow OQ 7 to "Longsword proportions (gap), provisional about 0.95 m".

### 11. Click-to-gather has loose ends: OQ 43 not updated, ch60 and the contract unannotated, right-click and Escape undefined
Type: gap-missing. Severity: minor.

What is wrong: Tyler's 2026-10-27 option A replaces ch60's hold rule, and as the newest decision it wins. No new OQ row is needed for the hold change. What is left:
(1) OQ 43 still says "Design it in step 4". The decision covers only "a tree or ore", so NPC select-and-menu is still open.
(2) Ch60 and gathering_equipment_contract.json have no note, so a canon-only reader builds a hold.
(3) Ch39 does not say what right-clicking a gatherable does. It covers only attackable units and friendly services.
(4) Ch39's Escape order does not place the new action card or the work target.

Evidence:
- 60-Gathering-Tool-Belt-and-Input-Ownership.md:15 "One finite yield per deliberate hold"
- data/gathering_equipment_contract.json intent "E starts one finite yield; release/repress"
- 39-WoW-Style-Targeting.md:20 "permitted interaction with service/object"
- OPEN-QUESTIONS.md:69 "select a world object (tree, ore, NPC)... Design it in step 4"

Suggested fix: Mark OQ 43 decided for trees and ore, open for NPCs. Note the change in ch60 and the contract (finding 7). Default right-click on a gatherable to "select and open card", the same as left-click. In the Escape order, close the card first, then clear the work target, then the enemy target.

Question for Tyler: Should right-clicking a tree start Chop straight away, or open the same card?

### 12. "3 swings, a reward each time" has no rule for interruption partway
Type: gap-missing. Severity: minor.

What is wrong: Decision 32 splits a gather into 3 swings, each paying 1 item and part of the XP. Ch60 still cancels progress when you move, fight, use an ability or open UI. Nothing says whether paid swings are kept, whether the node keeps its remaining units or is used up (ch03 gives 3 units per extraction and a 5-minute regrowth), or whether a new press resumes the same node. Council round 2 only noticed this as a wording clash and suggested "Moving stops it; press E to carry on". That was never decided.

Evidence:
- studio/DECISION-LOG.md:32 "Each gather becomes 3 swings with a reward each time"
- 60-Gathering-Tool-Belt-and-Input-Ownership.md:31 cancels progress on moving or entering combat
- 03-Items-Crafting-and-Economy.md:33 "yield three units per extraction, regrowing after five active-world minutes"
- docs/specs/rebuild/hud/round-2 council-round2.json:48-49 suggests "press E to carry on"

Suggested fix: Set a labelled provisional default in the gathering spec. Each swing is its own committed payout (1 item plus its XP). The node keeps its remaining count and can be resumed until it regrows. Use the wording "Moving stops it; press E to carry on". Confirm with Tyler at the next gathering check.

Question for Tyler: If interrupted after swing 2, do you keep 2 items and finish the third later?

### 13. Tyler's woodland battle-axe and chain blades have no canon weapon form, and the D13 boss-drop ruling is not logged
Type: gap-missing. Severity: minor.

What is wrong: Tyler's 2026-10-20 ruling makes the woodland battle-axe and chain blades a D13 Rootshelter Grotto boss drop: a class-matched one guaranteed on the first clear, 15% after, level 10. It lives only in the weapons spec and one START-HERE line. DECISION-LOG still has the earlier, vaguer wording. The spec asked for an OQ row that was never written. Canon has no Axe form. The spec only provisionally maps the battle-axe to Greatblade and the chain blades to Twin Blades (Ninja). DECISION-LOG:26 rules out new abilities or combat changes, so a new Axe form would go against Tyler's own ruling. These weapons are parked until after Feel and world steps, so this is not urgent.

Evidence:
- data/weapon_profiles.csv lists 12 forms, none an axe
- 13-Remaining-Systems-and-Content-Rules.md:29 "Warrior uses swords, greatblades, glaives, hammers and shields"
- studio/DECISION-LOG.md:27 "come from a start-area drop or a quest reward"
- docs/specs/build-1-40/tyler-woodland-weapons.md:21 "the weapons are a BOSS DROP from D13 Rootshelter Grotto"
- tyler-woodland-weapons.md:25 "record the rule in OPEN-QUESTIONS"

Suggested fix: Log the D13 ruling in DECISION-LOG. Add one OQ row confirming battle-axe = Greatblade stats, hitbox and clips, and chain blades = Twin Blades (Ninja). List a new Axe form only as the costly alternative.

Question for Tyler: Should your battle-axe count as a Greatblade, or do you want a new Axe type?

### 14. Woodland tools at "Crafting 10" on the bench: the promised OQ entry is missing, and they arrive one level early
Type: data-mismatch. Severity: minor.

What is wrong: Tyler's 2026-10-20 decision makes the woodland hatchet and pickaxe on the family bench at provisional Crafting 10. They are new items (TOOL_WL_AXE and TOOL_WL_PICK) with band-2 stats copied from TOOL_02. The decision is newer than the canon data, so it stands. Two small problems remain. woodland_set.json says the difference from canon's Smithing-at-forge recipes is "logged in OPEN-QUESTIONS", but no such row exists. The tools also give band-2 speed at Crafting 10 on a bench, one level before canon's band-2 tools (Smithing 11 at a forge). The items.csv "Crafting" source column is a general "crafted" label used on hundreds of items, so it is not a tool-specific mismatch.

Evidence:
- studio/DECISION-LOG.md:27 "provisional: Crafting 10"
- data/recipes.csv REC_TOOL_02_AXE "TOOL_02_AXE,1,SK04,11,forge"
- data/skills.csv "SK04,Smithing" and "SK05,Crafting"
- game/data/campaign/catalog/woodland_set.json:145 and :164 say the difference is "logged in OPEN-QUESTIONS"

Suggested fix: Add the missing OQ row (Crafting 10 on the bench versus Smithing 11 at the forge, for band-2 woodland tools) for Tyler to confirm. Optionally note that the items.csv source column means "crafted", not the skill.

### 15. Which axe the player holds at levels 1-9 is not stated
Type: contradiction. Severity: minor.

What is wrong: This is mostly not a real three-way clash. Canon is consistent: the first axe comes from the class starter pack (TOOL_01_AXE, granted on starter_pack_committed), and ch44 assumes a "starter axe". Ch13's free tool roll at the first town covers the rest of the belt. Ch60 describes only the pilot's current loan tools. The "mentor hands over the first axe" idea is an INFERRED research proposal, and could simply present the same starter-pack grant. One gap is real. DECISION-LOG:26 brings Tyler's woodland axe at "level ~10" while "replacing the catalogue axe" on the belt. It does not say which axe model and item the player uses at levels 1-9 in the homestead and forest, or whether the woodland axe is the level-1 art or a level-10 upgrade.

Evidence:
- data/opening_build_loadouts.csv OPEN_LOADOUT_CL01 "TOOL_01_AXE": 1, starter_pack
- 13-Remaining-Systems-and-Content-Rules.md:25 "A free basic tool roll is available at the first town"
- 60-Gathering-Tool-Belt-and-Input-Ownership.md:23 "with the existing Veyrite loan implements"
- studio/DECISION-LOG.md:26 "replacing the catalogue axe and pick on the gathering belt"

Suggested fix: Keep the starter pack as the source; the family member can hand it over in that beat. Reword DECISION-LOG:26 so the woodland axe is clearly either the level-1 starter art or a level-10 upgrade.

Question for Tyler: Is your woodland axe the look of the level-1 starter axe, or a level-10 upgrade?

### 16. The two-handed gathering axe decision does not say which tools it covers
Type: decision-conflict. Severity: minor.

What is wrong: This is a scope gap, not a conflict. Decision 33 makes "the gathering axe" two-handed. It is Tyler's deliberate answer to the question the animation research raised, so the pilot's checkpoint-23 one-hand swing is replaced on purpose. Ch60 already hides the combat weapon while gathering, so shields are not a problem. Not recorded: whether the pickaxe (which has its own "digging" reference) is also two-handed, and whether the rule covers every axe tier (TOOL_01-10) or only Tyler's woodland axe, which the spec calls a "hatchet". A later agent could also "restore" the one-hand swing from WORK-STATUS.

Evidence:
- studio/DECISION-LOG.md:33 "The gathering axe is two-handed."
- WORK-STATUS.md:174 "free left hand replace the rejected two-hand motion"
- docs/specs/build-1-40/tyler-woodland-weapons.md:4 "this IS the hatchet for chopping trees."
- docs/research/2026-10-27-animation-rigging-gathering.md:139 says Tyler should pick before animating

Suggested fix: Extend decision 33 to say it replaces the checkpoint-23 ruling and which tools it covers. Recommended: all gathering axes and picks are two-handed, so each skill has one clip family. Add a short note to WORK-STATUS.

Question for Tyler: Are all gathering axes two-handed, only your woodland axe, or the pickaxe too?

### 17. The Tharuun farm animal is canon's Champion-rank faction mount
Type: contradiction. Severity: minor.

What is wrong: Decision 33 makes the Tharuun the family farm's work animal. In canon, the Tharuun exists only as MOUNT01, the FAC01 Champion faction purchase (60 gold, level 20). The ordinary no-faction animal is the Varushi (MOUNT08). The farm animal is not ridden, so this does not hand out an early mount. What is missing is any canon for a common working Tharuun, and that weakens the Champion reward. MOUNT01's description ("calm around wagons") does fit a draft animal.

Evidence:
- studio/DECISION-LOG.md:33 "Tharuun (canon MOUNT01 grazer, used here as the farm's work animal)"
- data/faction_rewards.csv FAC01_Champion "MOUNT01 plus regional home ornament catalog"
- 13-Remaining-Systems-and-Content-Rules.md:51 "Faction mounts are Tharuun (ground), Orushai..."
- data/mounts.csv MOUNT08 "An ordinary sure-footed riding animal; no faction rank required."

Suggested fix: Either swap the farm animal to the Varushi (one decision edit), or add one line saying working Tharuun are common draft grazers and the Champion reward is a trained, saddle-fitted riding Tharuun. Update decision 33 and OQ 42.

Question for Tyler: Should the farm animal be the ordinary Varushi instead of the Champion-reward Tharuun?

### 18. Velluun Fleece has no source, the wild cousins have no records, and the name sits close to Vaelun and Velani
Type: gap-missing. Severity: minor.

What is wrong: The missing Velluun creature and item records are already in OQ 44. New points:
(1) How the player gets Velluun Fleece is undefined: no vendor, quest or shearing source, skill or recipe. OQ 42 makes livestock non-interactable unless a quest uses it, so shearing it yourself is ruled out for now.
(2) Decision 37 adds "bigger, shaggier wild cousins" of the Velluun and Ruvashi with no record and no combat status. A combat Velluun cousin would be a new family beyond ch07's count. The Ruvashi cousin may only be a CR001 variant.
(3) "Velluun" is close to the tier-10 crafting family Vaelun and the first forage Velani, which could confuse players in item lists.

Evidence:
- studio/DECISION-LOG.md:34 "Its fleece is sheared (Velluun Fleece)."
- OPEN-QUESTIONS.md:68 "livestock and crops are living scenery and not interactable"
- 07-Creatures-and-Companions.md:3 "Twenty-four combat/wildlife families plus the peaceful domestic Ilurin"
- 03-Items-Crafting-and-Economy.md:13 "Teral, ..., Eshvar, Vaelun"

Suggested fix: Pick a fleece source (recommended: a family vendor item or quest reward until farming exists). When writing the OQ 44 records, give the cousins a status and check the name against Vaelun and Velani.

Question for Tyler: How does the player get Velluun Fleece: buy it, earn it from a quest, or shear?

### 19. Field Notes overlaps canon's discoveries journal, observation log and collectible records
Type: gap-missing. Severity: minor.

What is wrong: Decision 32 adds Field Notes, a book that fills in as you examine or gather. Canon already has three related records: the journal's "discoveries" category and the map's resources layer (ch11), the rare-creature observation log (ch13), and account-wide collectible records (ch13). Nothing says whether Field Notes is one of these or a fourth system, or whether it is per character or per account. The HUD councils only asked where its button goes. The card currently covers only trees and ore, so ch33's "unidentified" rule for creatures is not broken yet. It must hold if Field Notes or the card ever cover creatures. Field Notes art must also keep the World Tree hidden early (ch38).

Evidence:
- 11-Interface-Art-Audio-and-Cinematics.md:57 "separates main chapters, personal adventures, local work and discoveries"
- 13-Remaining-Systems-and-Content-Rules.md:63 "their observation log explains it"
- 13-Remaining-Systems-and-Content-Rules.md:65 "account-wide looks, mounts, photographs and discovered collectible records"
- 33-Native-Names-and-Materials.md:21 "the journal can say unidentified large excavator"

Suggested fix: Define Field Notes as the canon discoveries and observation-log view (one system, not a fourth). Decide per character or per account. Write the "unidentified" state into the spec for any later creature or NPC entries.

Question for Tyler: Should Field Notes be shared across all your characters, or kept per character?

### 20. The family-member guide must stay optional, and the decision does not say which family member it is
Type: player-experience. Severity: minor.

What is wrong: Decision 32 names "a family member at the homestead" as the starter guide but not which of ch32's four roles (first parent, other parent, brother, sister). All seven peoples already have names for each role in ch32's cast table, so no new casting is needed. The risk is that the step 4 spec turns the research's INFERRED "asks you to cut one Thaelun" into a required step. Ch32 forbids a procession of tutorials, and the LIFE_HOME profile forbids a chore gate. Guidance after the gate is already planned (hints box, quest tracker and help panel in tyler-feedback item 1, and Bartle's targeting fight in ch44). The HUD round-2 council already noticed the guide was missing from the mockups.

Evidence:
- 32-Opening-Campaign-Continuity.md:68 "It does not send the player straight through a procession of tutorials."
- 32-Opening-Campaign-Continuity.md:66 "optional gathering is a choice"
- data/living_world_profiles.json LIFE_HOME "no added chore gate"
- docs/research/2026-10-27-gathering-interaction-and-object-info.md:166 "asks you to cut one Thaelun"

Suggested fix: In the step 4 spec, keep the guide's woodcutting lesson optional and never a condition for leaving. Name the role (it works the same in all seven casts). Check the spec against ch32 and ch44.

Question for Tyler: Which family member is the guide: a parent, the brother or the sister?

### 21. The homeland chimes: one region or one people?
Type: gap-missing. Severity: minor.

What is wrong: OQ 45 and decision 38 give hollow-wood chimes to "the family's woodland homeland". Canon uses "homeland" to mean a people's home (ch05, ch46, ch50), and TARGET.md says sound sets are "per people". But all seven origins start at the same woodland homestead, with the family matched to whichever people the player picks. So it is unclear whether the chimes are the R01 region's sound for everyone, or one people's sound. That also decides whether the reward figure, played "on the homeland's instrument", changes by people. The worry that the "good thing near" cue is sound-only is wrong. The research pairs it with a visual glow and requires a visual twin for every audio state. OQ 45's one-line summary just does not say so.

Evidence:
- 11-Interface-Art-Audio-and-Cinematics.md:65 "Give each homeland a small instrument and environmental vocabulary"
- OPEN-QUESTIONS.md:71 "hollow-wood chimes for the family's woodland homeland"
- data/origins.csv every origin "Begin at the woodland family homestead in the opening region"
- docs/research/2026-10-27-alien-world-sound-design.md:116 pairs the cue with "a visual glow or shimmer"

Suggested fix: Have Tyler say region or people, and write the answer into OQ 45. Copy the visual-twin rule into OQ 45's wording.

Question for Tyler: Are the chimes the sound of the starting woodland for everyone, or of one people?

### 22. The UI theme note covers only ch38; ch40 and ch59 also say to keep void-glass
Type: decision-conflict. Severity: minor.

What is wrong: OQ 46 and decision 39 say only ch38 needs a note about the new UI theme. Ch40 and ch59 contain the same keep-the-look rule. Tyler's 10-27 decision wins anyway, so this is a missing note, not a conflict. Without notes in all three chapters, a future agent reading ch40 or ch59 could put void-glass back. Teal Anima accent and "Teral Concord" are already logged Tyler choices, and "Teral Concord" is only a mockup label. One small visual check for the HUD rounds: the teal accent sits near the cyan dragon and the cyan forest fronds.

Evidence:
- 40-Existing-HUD-Data-Bindings.md:3 "Preserve Layout A, its void-glass theme, icons, shader treatment"
- 59-Claude-Continuation-and-Visual-Pilot.md:21 "Preserve the HUD design ... rather than redesigning it"
- OPEN-QUESTIONS.md:72 "ch38 needs a note when the theme is approved."
- 55-First-Playable-Design-Completion.md:166 "Use current cyan dragon source and exact mockup."

Suggested fix: Extend OQ 46 to cover ch40 and ch59, and add all three notes in the canon amendments task (finding 7). In the next HUD round, check that the teal accent stays distinct from the cyan dragon.

Question for Tyler: The dragon is cyan. Is teal still right for Anima's glow?

### 23. The scale check names one 1.8 m reference; canon gives each people its own height
Type: contradiction. Severity: minor.

What is wrong: This is a clarity gap, not a real contradiction. The 10-27 scale rule checks against the 1.8 m reference "and its canon description", but never says where each character's target height comes from or what tolerance applies. Canon data has it: asset_requirements.csv scale_m gives Human 1.8, Dwarf 1.4, Elf 1.9, Gnome 1.1, Goblin 1.2, Dragonite 2.0, Orc 2.05 and Asgardian 2.1, and ch13 allows plus or minus 10%. "The player's height" is undefined because the player can be any people. Some character rows (Brannoch, Maren, Mother Sentinel) have broken or shifted scale_m fields, which an automated test would choke on.

Evidence:
- studio/PLAYBOOK.md:126 "Every asset passes a height and scale check against the 1.8 m reference"
- docs/specs/rebuild/tyler-feedback.md:21 "checked against the player's height and canon character notes"
- data/asset_requirements.csv ASSET_NPC003 Ketta, Dwarf rig, scale 1.4
- 13-Remaining-Systems-and-Content-Rules.md:7 "within ten percent of the race's animation standard"

Suggested fix: State in PLAYBOOK section 17 that the height test reads scale_m per character from asset_requirements.csv with plus or minus 10%, and keep 1.8 m as the human reference only. Fix the malformed CSV rows before any test depends on them.

### 24. Old "on hold" and "ask only for real conflicts" wording still steers agents away from the 10-27 way of working
Type: decision-conflict. Severity: minor.

What is wrong: This is a doc-hygiene issue. Three canon pages still say the adventure is on hold (00-START-HERE, COMPLETION-AUDIT) or that agents should ask Tyler only for real conflicts (ch59). The 2026-10-19 release (DECISION-LOG:21, OQ 36) already overrides the hold, and 00-START-HERE:83 partly qualifies it. The part that matters is in agent-owned files. QUICK-CONTEXT:12 still says "On hold for building". AGENTS.md rule 7 still says "stop Tyler only for a real design conflict". AGENTS.md read-order item 6 and QUICK-CONTEXT:31 still point at NONSTOP-RUN.md. These go against the 10-27 build-together method: no long unattended runs, many tap-to-answer questions, one small step and then Tyler checks. "No unattended runs" is not logged in the decision log at all. It lives only in START-HERE and memory. This overlaps finding 1, since both need AGENTS.md rule 7 rewritten.

Evidence:
- 00-START-HERE.md:3 "Adventure/map implementation remains on hold."
- 59-Claude-Continuation-and-Visual-Pilot.md:107 "Ask Tyler only for a real design conflict"
- AGENTS.md read-order item 6 "Running unattended? Also read studio/NONSTOP-RUN.md."
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:15 "Ask lots of questions, always as tap-to-answer choices"
- studio/DECISION-LOG.md:29 "Pace: one small step, then Tyler checks."

Suggested fix: Log "no unattended runs; build together" as a dated decision. In the same change as finding 1, update AGENTS.md rule 7 and item 6 and the two QUICK-CONTEXT lines, and mark NONSTOP-RUN.md as paused. Optionally add dated notes to 00-START-HERE, COMPLETION-AUDIT and ch59 in the PC master.

### 25. "Long dusk and night" reads like it could change the 90-minute day
Type: contradiction. Severity: minor.

What is wrong: This is a wording ambiguity, not a contradiction. Decision 33 lists "long dusk and night" as an alien world fact. It came from the world-depth research, which treats these facts as ecology that plants and creatures adapt to (night pollinators, glowing lures). Canon fixes the day at 90 real minutes: 60 daylight and 30 dusk or night. The decision gives no new timing, so canon's cycle most likely stands.

Evidence:
- studio/DECISION-LOG.md:33 "deep shaded floor, long dusk and night, wet air, big pollinators"
- 13-Remaining-Systems-and-Content-Rules.md:63 "sixty daylight and thirty dusk/night."
- docs/research/2026-10-27-world-depth-terrain-alien-ecology.md:175 frames the facts as ecology

Suggested fix: Add one line to the decision: the world facts are ecology and art direction inside canon's 60/30 day. Any longer night would be a separate, dated canon change.

---

## Coverage note

Read in full: studio/DECISION-LOG.md (all 44 lines), OPEN-QUESTIONS.md (OQ 1-46), the four docs/specs/rebuild files (START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW, tyler-feedback), ch59, ch60, ch31, studio/QUICK-CONTEXT.md, docs/specs/build-1-40/tyler-woodland-weapons.md, and the 2026-10-27 journal continuation.

Read in targeted sections: ch01, ch03, ch07, ch11, ch13, ch17, ch19, ch20, ch24, ch26, ch32, ch33, ch38, ch39, ch40, ch42, ch44, ch55, 00-START-HERE, COMPLETION-AUDIT, WORK-STATUS (checkpoint 23), validate_design.py.

Data queried: creatures, mounts, companions, faction_rewards, items, recipes, skills, resource_node_contracts, gathering_equipment_contract.json, opening_family_cast, opening_build_beats, opening_build_loadouts, opening_warrior_action_contracts, origins, peoples, regions, asset_requirements, weapon_profiles, existing_hud_modules, hud_spell_projection, living_world_profiles, side_quests S01 and S09-S12, dungeons D13, habitat_plan, licenses, native_naming_rules, production_budgets.

Skimmed: STATUS.md, studio/PLAYBOOK.md sections 17-18, studio/NONSTOP-RUN.md (top), studio/ASSET-LICENCES.md, and the gathering research report's options section.

Not read: the 2026-10-16+ decision files in sources/; most of chapters 02, 04-06, 08-10, 12, 14-16, 18, 21-23, 25, 27-30, 34-37, 41, 43, 45-54, 56-58; and the other 10-27 research reports beyond what the decisions quote. Conflicts that live only inside those files are not covered here.

Nothing was edited apart from writing this file.
