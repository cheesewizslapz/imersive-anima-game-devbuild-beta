# Canon audit: UI and systems

Area: HUD, controls and key bindings, targeting, gathering interaction, saves and settings, UI catalogues, notifications, start screen.
Date: 2026-10-28. Written by a review council. No game file was edited and nothing was run.
Rule used: canon is `docs/review/full-game-design/` (chapters 00-60, sources dated 2026-10-16 or later, and data/). The newest dated Tyler decision wins. Anything older outside canon counts as history, not a conflict. Each finding was checked by a second reviewer, and their corrections are folded in.

Severity counts: 0 critical, 1 major, 22 minor.
Seventeen of the 23 findings are wording, catalogue or default gaps that an agent can fix without Tyler. The ones that need Tyler each end with one short question.

---

## MAJOR

### 1. The HUD lives only in v4.3, but the rebuild now starts from the pilot, which has no HUD, saves or full input map
Type: build-plan. Severity: major.

What is wrong:
The records disagree on which Godot project is the master. STEP1-REVIEW, STATUS (2026-10-27) and tyler-feedback say the rebuild restarts from the visual pilot and treats v4.3 as a parts bin. START-HERE-NEXT-SESSION still names v4.3 as the game master, and AGENTS.md rule 7 still says to build levels 1-40 into v4.3. DECISION-LOG says the Godot add-ons wait for "the new master project", but no record names it.
Tyler's 2026-10-27 UI decision keeps Layout A, the 12+12 bars, F8 customisation and every ch40 binding. All of that exists only in v4.3 (HudService, with F8 bound in hud_service.gd). The pilot has only a debug CanvasLayer label (pilot.gd lines 910-914) and an F6/F9 position save. It has no gameplay HUD, quest or campaign save, character creation or full input map.
Step 4 of the plan says to "build on the existing WoW-style HUD". The plan has no step that ports the HUD, saves or input map into the pilot. It also has no step that goes the other way. v4.3 already holds the pilot's homestead, forest and gathering (START-HERE line 26), which makes moving work into v4.3 cheaper than it looks. OPEN-QUESTIONS has no entry for this. OQ36 is the older 2026-10-19 v4.3 decision, now superseded.
Steps 0-3 (feel, mannequin, 30 m corner) can go ahead without an answer. This blocks step 4 and every Godot UI build.

Evidence:
- docs/specs/rebuild/STEP1-REVIEW.md line 3: "v4.3 is a parts bin only."
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md line 25: "Game master: ...immersive-anima-v4.3"
- AGENTS.md rule 7: "build the levels 1-40 content into the v4.3 game"
- studio/DECISION-LOG.md line 39: "Keep Layout A, the 12+12 bars ... F8 customisation"
- studio/DECISION-LOG.md line 41: "The Godot ones wait for the new master project."
- v4.3 scripts/hud/hud_service.gd line 65: "_add_input(EDIT_ACTION, KEY_F8)"
- ch60 line 35: "There is no migration of original-game saves in this pass."

Suggested fix:
Choose one master project and record it. Before step 4, add an explicit plan step that does one of two things. Either port the v4.3 HUD stack (HudService, UiContent, UiState, UiActions, game_bridge, windows, keybinds, F8 editor) into the pilot, or move the pilot's work into v4.3. Pick one save format in the same step. Then update START-HERE "What exists now" and line 25, and AGENTS.md rule 7, to match.

Question for Tyler: Which project is the master: (a) the pilot with the v4.3 HUD ported in, (b) v4.3 with the pilot's world brought in, or (c) a fresh project?

---

## MINOR

### 2. Shift is sprint and Ctrl is dodge, so the Shift+number second bar and Ctrl+Tab ally cycling collide with movement
Type: build/default-keymap gap (not a contradiction inside canon). Severity: minor.

What is wrong:
Canon puts the secondary bar on Shift+1..12 (ch60) and ally cycling on Ctrl+Tab (ch39). The v4.3 build walks by default and runs only while Shift is held (player.gd lines 393-395). It also rolls on a Ctrl press (player_combat.gd line 222). The pilot sprints on Shift too. With default keys:
- A running player who presses 1 fires secondary slot 1, because keybinds.gd lines 13-14 strip plain 1 while Shift is down.
- A running player who presses Tab cycles enemies backward.
- Ctrl+Tab is already wired to cycle_friendly (player_skills.gd around line 925), so it will very likely also start a roll and spend one of the two dodge charges. Untested.
Two things soften this: run can already be set to toggle, and every key can be rebound. This is a choice of defaults plus a small code fix. It is related to, but separate from, the inventory note CO07 on Shift-versus-Alt presets.

Evidence:
- ch60 line 10: "Shift plus the corresponding main key"
- ch39 lines 11-13: "Shift+Tab" / "Ctrl+Tab" / "Ctrl+Shift+Tab"
- v4.3 project.godot [input]: run = Shift (4194325), roll = Ctrl (4194326)
- pilot scripts/player.gd line 87: "speed=7.0 if Input.is_physical_key_pressed(KEY_SHIFT)"
- ch01 line 25: "Combat dodges use a distinct two-charge resource"

Suggested fix:
Settle the movement modifiers before the step-2 feel pass, because they decide how movement feels. Recommended: run by default with a walk toggle, as WoW does, which frees Shift. Move dodge off bare Ctrl, or have roll ignore Ctrl while Tab is pressed. Then check ch39 and ch60 against one full default keymap (see finding 4).

Question for Tyler: How should running work: (a) always run with a walk toggle, (b) hold Shift to sprint and move the second bar, or (c) sprint on another key?

### 3. Combat basics: canon gives the global cooldown as both 0.8 s and 1.5 s, and ch13 still describes a light chain and heavy attack
Type: contradiction (mostly settled). Severity: minor.

What is wrong:
ch01 says global action recovery is 0.8 s, and ch55 says all offensive actions share a 1.5 s cadence. OQ11 wrongly says "Canon defines neither", although its provisional 1.5 s default already matches ch55. ch13 still describes a heavy attack (1.6 coefficient, 8 resource, 1 s) and a three-light chain. Newer canon has settled on auto-attack: ch13 line 15, ch39, ch38 line 105, ch60 line 11 and ch55 line 91, which forbids a "legacy light-hit event". The 2026-10-16 inventory (CO03) lists light, heavy and combos only as prototype candidates.

Evidence:
- ch01 line 37: "Global action recovery is 0.8 seconds"
- ch55 line 100: "All offensive actions share the specified 1.5-second cadence"
- ch13 line 13: "A heavy attack is a one-second committed version of the basic attack"
- ch55 line 91: "never alongside a second legacy light-hit event"
- OPEN-QUESTIONS.md item 11: "Canon defines neither"

Suggested fix:
Correct OQ11 so it cites ch01 (0.8 s) against ch55 (1.5 s). Record that ch55 governs: a 1.5 s shared cadence, with at most 0.7 s of lock held as one data value. Mark ch01's 0.8 s and ch13's light chain and heavy attack as superseded. A short confirmation from Tyler before step 2 is enough.

Question for Tyler: Confirm WoW-style auto-attack plus abilities on a 1.5 s shared cooldown, with no light combo chain?

### 4. Hard-coded v4.3 keys block the ch39 targeting preset, and F1 'help' is taken by select-self
Type: build-plan. Severity: minor.

What is wrong:
ch60 already says the old F/T/G/V and help/save bindings conflict with the ch39 preset. It fixes this by applying the preset once through "the existing visible rebinding/conflict mechanism". That mechanism cannot do it as written. In keybinds.gd, RESERVED_KEYS (lines 100-101) holds unshifted T (map) and G (god mode), and reserved_reason() (line 319) refuses them as "(fixed for now)". So T (auto-attack) and G (last hostile) cannot be assigned until T and G are removed from RESERVED_KEYS.
ch60 also leaves out two collisions: F2 is settings_panel and F3 is perf_overlay in project.godot, but ch39 gives F2-F5 to party selection. F1 help goes to select-self, so the new guide has no key. Rebuild step 4 already sends the guide design to Tyler, so its key can be settled there.

Evidence:
- v4.3 scripts/ui/keybinds.gd line 100: "T opens the map" ... "G is god mode"
- v4.3 scripts/settings.gd line 60: "help": [KEY_F1]
- v4.3 project.godot: settings_panel = F2, perf_overlay = F3
- ch39 lines 14-15: "F1: Select self" / "F2–F5: Select party member"
- ch60 line 19: "use the existing visible rebinding/conflict mechanism"

Suggested fix:
Write one default keymap file that covers every action, including debug keys moved behind a dev flag. Remove T and G from RESERVED_KEYS. Move god mode and the perf overlay to dev-only chords. Give help/guide its own key. Add a test that fails when two actions share a default.

Question for Tyler: Which key opens the help/guide panel: (a) a free key such as F11 or '/' plus a '?' HUD button, (b) F1 back to help, or (c) a button only?

### 5. Several actions have no default key: heavy attack, map, focus, the two companions, and the command bar's target
Type: gap-missing. Severity: minor.

What is wrong:
Canon has no single, complete table of default controls. Several things are already covered: loot and interaction use E (ch60 line 15) plus right-click, and dodge, guard and use already exist as v4.3 actions that ch60 says to keep. Leaving focus and companions "Player assigned" was a deliberate choice in ch39. Still missing:
- Heavy attack has no installed action (if it survives finding 3).
- The map loses T to auto-attack and is given no new key.
- The two headline companions and focus have no default, so a first-time player gets nothing.
- Nothing says which helper the six-slot command bar acts on.

Evidence:
- ch39 lines 23-24: "Player assigned: Set/clear focus" / "Select or command either active helper"
- data/existing_hud_modules.csv HUD_MODULE_pet_bar: "slots": 6 ... "keys": "none"
- ch60 line 19: the installed T map key is listed as a conflict

Suggested fix:
Add a "complete default controls" table to ch60 or a spec. Merge the installed roll, guard and use bindings with the ch39 preset. Give provisional defaults: map on M, focus on Shift+F, companions 1 and 2 on Ctrl+F2 and Ctrl+F3, command bar on Ctrl+1..6. This can be done together with finding 4. No Tyler decision is needed.

### 6. Canon never says whether ch60's Alt+1/2/3 'bar sets' are ch13's three loadouts
Type: gap (narrower than a contradiction). Severity: minor.

What is wrong:
ch13 and ch60 do not actually clash over Shift. ch13 retires an old argument about which modifier switches presets. ch60 uses Shift to cast secondary-bar slots, and as the later amendment it stands. The real gap: ch13 promises three saved loadouts, switched outside combat through one visible selector and remappable next/previous controls. ch60 keeps v4.3's Alt+1/2/3 bar-set selection, with bar_next unbound. Canon never says whether a bar set is a whole loadout or only its bars. It also never says whether Alt+1/2/3 works in combat, or whether next/previous gets a default key.

Evidence:
- ch13 line 13: "avoid the older contradictory Shift/Alt binding assumption"
- ch60 line 19: "existing Alt+1/2/3 bar-set selection"
- v4.3 project.godot: bar_set_1..3 = Alt+1/2/3, bar_next unbound

Suggested fix:
Add one line to ch60 or the controls spec. Recommended: Alt+1/2/3 changes bar pages only. Loadouts (tree plus bars) switch from the visible selector outside combat, as ch13 says. Give next/previous a default key.

Question for Tyler: Should Alt+1/2/3 (a) only change bar pages, with loadouts on an on-screen picker, or (b) swap whole loadouts?

### 7. Gathering option A needs a 'work target' and click rules that the canon target model does not have
Type: spec gap under OQ43. Severity: minor.

What is wrong:
On 2026-10-27 Tyler chose option A, which settles click-versus-hold. The step 4 spec for the select-to-interact card (OQ43) still has to fill these gaps:
- UI_MODEL_TargetSelection has only selected, focus, last_hostile and hover. There is no work target and no select or start-gather command.
- ch39 treats right-click as "permitted interaction", so right-click on a node could skip the card.
- ch39's Escape order has no step for the card.
- E does both Use and Gather. Nothing says which wins when a work target and another interactable both exist.
- Tyler's left-drag orbit (STEP1-REVIEW line 7) needs a click-versus-drag threshold so a drag never selects a tree.
- Walk-up is a choice the spec must make. It does not break ch39, whose "never auto-walks" is about auto-attack only.

Evidence:
- studio/DECISION-LOG.md line 32: "Click a tree or ore to make it the work target"
- ch39 line 9: "Left mouse: Select unit/nameplate/frame; no new attack."
- ch39 line 20: "permitted interaction with service/object"
- ch39 line 116: "Escape cancels a placement preview first, then closes the top modal"
- data/ui_models.json UI_MODEL_TargetSelection: no work target field

Suggested fix:
Add work_target_handle to TargetSelection, plus UI_CMD_work_select and UI_CMD_gather_start. Escape closes the card before it clears combat selection. Right-click on a node opens the card. E acts on the work target if it is in reach, otherwise on the nearest interactable, and an on-screen prompt says which. Use a 6 px click/drag threshold. Add all of this to OQ43 rather than a new question.

Question for Tyler: When you press Chop on a tree you are not standing next to: (a) walk over and start, (b) the card says 'Move closer', or (c) the button stays grey?

### 8. '3 swings, one reward each' fits axe and pick nodes only; foraging, hunting, fishing and relics are undefined
Type: data-mismatch / wording gap. Severity: minor.

What is wrong:
The decision says each gather becomes 3 swings with a reward each time, using the starter numbers (10 s, 3 yield, 15 XP). All 192 woodcutting and all 128 mining nodes match (yield 3, 10 s). But XP varies by node (for example 225 at CELL_11_MINING_1), so a fixed 15 XP split is wrong. The other 416 nodes have no swings: foraging (182 nodes, 2 yield, 6 s), hunting (192, 2 yield, 8 s), fishing (36, 1 yield, 8 s, timed tension release) and relic recovery (6, 1 yield, 12 s, finite). The decision does not say how click-to-start and per-hit rewards apply to them.

Evidence:
- studio/DECISION-LOG.md line 32: "Each gather becomes 3 swings with a reward each time"
- data/resource_node_contracts.json: yield 3 x320, yield 2 x374, yield 1 x42
- resource_node_contracts.json CELL_18_RELIC_RECOVERY_1: "Finite contextual discovery"
- data/hud_item_projection.csv M_FISHING_01: "timed tension release"

Suggested fix:
Generalise the rule: one feedback beat per yield unit, with the node's own time and XP split evenly across the beats. That keeps every canon total. Axe and pick stay at 3 swings. Fishing and relic recovery keep their own beats. Record it as PROVISIONAL.

Question for Tyler: For nodes giving 1 or 2 items: (a) one beat per item, keeping canon totals, or (b) always 3 beats?

### 9. What an interrupted gather pays, and when the node depletes, is undefined
Type: systems gap. Severity: minor.

What is wrong:
Per-swing rewards are new (2026-10-27). ch60 still cancels progress on movement, combat, ability use or opening the UI. Nothing says what an interruption after swing 1 or 2 does. Are the swings already paid kept? Is XP paid per swing? Does the node keep its remaining count, reset or deplete? When does the 300 s personal renewal start? The node contract stores only a depletion timestamp. The exploit risk is low, because the rate per swing equals the rate of a full gather unless an interrupted node resets to full.

Evidence:
- studio/DECISION-LOG.md line 32: "one finite yield per start, moving, combat or abilities cancel"
- ch60 line 31: "Starting work pins the node and tool-instance IDs."
- resource_node_contracts.json renewal_condition: "Depletion timestamp persists."

Suggested fix:
Provisional rule: each completed swing commits its item and XP at once. A swing cut off midway pays nothing. The node keeps its remaining count, so a new Chop finishes it. Renewal starts when the count reaches 0. Save remaining_count per node beside the timestamp. Log it as provisional and add a pilot test for an interruption after swing 2. No Tyler decision is needed.

### 10. The installed HUD has no widget for target-of-target, dodge charges, companion cards, skill trackers or the guide box
Type: gap-missing. Severity: minor.

What is wrong:
data/existing_hud_modules.csv has 22 modules, all marked "no redesign". None is a target-of-target frame, the two dodge-charge pips, the two companion status cards, or pinnable skill XP trackers. Canon requires all four (ch38, ch39, ch11, ui_models UiPreferences). ch38 says they fit inside the established interface, but no anchor is designed for them. The guide/hint box from the 2026-10-27 decision has no slot either. Not counted as new: the work card (OQ43), the pending reward tray (a bags view, with loot_alert already covering delivery), and the combo or Field Notes toasts (which can reuse combat_text or loot_alert).

Evidence:
- ch39 line 100: "Add target-of-target and optional focus frames"
- ch38 line 9: "two dodge charges remain readable. Two companion cards"
- data/existing_hud_modules.csv: 22 rows, layout rule "no redesign"
- ch11 line 51: pinnable skill trackers

Suggested fix:
In the next HUD theme round, mark an anchor on Layout A for each of these 5 widgets. Add them to existing_hud_modules as "new widget, same layout" rows and to the F8 editor. No Tyler decision is needed beyond the normal mock-up approval.

### 11. The UI catalogues do not yet include the 2026-10-27 decisions (work card, Field Notes, guide, title screen)
Type: gap-missing. Severity: minor.

What is wrong:
ui_screens.csv still lists 36 screens and ui_commands.csv 45 commands. There is no work card, Field Notes, guide/help panel or title screen, and no work-select, examine or hint-request command. The only hint route is UI04 (stuck and repeated-death hints). ch60 still says "hold Use", which the 2026-10-27 click-to-start decision replaced. Gathering itself does have contracts (ch60, gathering_equipment_contract.json, targeting rules), and loot has UI_CMD_loot_choose and UI_CMD_loot_claim. So the gap is that yesterday's decisions have not reached the canon data yet.

Evidence:
- data/ui_screens.csv: 36 rows, none for Field Notes, guide or title
- data/ui_feature_routes.csv UI04: "Stuck/repeated-death hints, with one global off switch."
- docs/specs/rebuild/tyler-feedback.md: "a help/guide panel (controls, systems, current goal)"
- studio/DECISION-LOG.md line 32: Chop / Examine card, Field Notes

Suggested fix:
Add the screens UI_work_card, UI_field_notes, UI_guide and UI_title. Add the commands UI_CMD_work_select, UI_CMD_gather_start, UI_CMD_examine and UI_CMD_hint_request, each with guard, reject and recovery text and an acceptance case. Link them to ch11's single hints switch. Update ch38's counts and ch60's start-input wording. No Tyler decision is needed.

### 12. Feedback messages have no priority, cap or merge rule, so gathering, XP, Field Notes, level-up and loot pop-ups will pile up
Type: player-experience. Severity: minor.

What is wrong:
Each HUD message stream has its own module: loot_alert, combat_text, error_text, chat, xp_bar and quest_tracker. ch11 adds a level-up popup. Canon sets no order between these streams, no limit on how many show at once, and no merge rule. The only priority order in canon is for speech (ch11 line 69). The gathering decision adds a reward on each swing plus Field Notes, and its research doc proposes (marked INFERRED) a "+1 item" each swing, a "×3" toast and a "New entry" toast. In the first minute, the first gather, first discovery and maybe the first level-up can all fire together. Tyler already called the old v4.3 screen "messy and unorganized".

Evidence:
- ch11 line 51: "A level-up popup names the actual useful unlock"
- ch11 line 69: "Ambient dialogue priority is cinematic → main story → ..."
- data/existing_hud_modules.csv HUD_MODULE_combat_text: "Actual acknowledged damage/heal/absorb event"
- docs/specs/rebuild/tyler-feedback.md: "it was so messy and unorganized"

Suggested fix:
Before the gathering slice is built, define one notification stack. Priority: safety/error, level-up, quest, loot/yield, discovery, XP. Set a maximum number visible and merge repeats ("+1" three times becomes one "×3" toast). Route gathering gains through loot_alert, with their own toggle next to damage numbers. No Tyler decision is needed.

### 13. The family guide must fit canon's no-tutorial opening; which family member, which lines are coaching, and who takes over are still open
Type: design limits for step 4 (not a conflict). Severity: minor.

What is wrong:
Tyler's 2026-10-27 decision makes a family member at the homestead the starter guide, under ch11's one hints switch. A switchable guide giving hints on request does not contradict canon. But several canon lines limit how step 4 can design it, and they are not yet in the step 4 brief. ch32 rules out "a procession of tutorials". ch29 says Sella does not give a tutorial speech. ch44 OPEN_TEST05 requires reaching camp with no gathering or profession XP, so any axe lesson must stay optional. Step 4 must also decide which of ch44's four origin-resolved family roles is the guide, which lines are always-on story and which are coaching hidden by the switch, and who gives hints from the gate through Bartle and Ketta.

Evidence:
- ch32 line 68: "does not send the player straight through a procession of tutorials"
- ch29 line 7: "rather than beginning a tutorial speech"
- ch44 OPEN_TEST05: "Reach camp with no gathering or profession XP"
- ch44 line 43: "Resolve the four family role IDs through the selected origin's saved family cast"
- studio/DECISION-LOG.md line 32: "a family member at the homestead as the starter guide"

Suggested fix:
Add these limits to the step 4 brief beside the ch11 limits already in tyler-feedback.md. Write a guide spec that lists each lesson, its trigger, the NPC who teaches it (family, then Bartle, then Ketta) and whether it is story or coaching. Keep the axe lesson optional. Optionally add a dated note to ch32.

Question for Tyler: Which family member is your guide: (a) the sister who knows the woods, (b) the brother, (c) a parent, or (d) different per lesson?

### 14. Nobody hands the player the first axe at the homestead, and the two-handed axe has no stow rule
Type: gap (story and systems). Severity: minor.

What is wrong:
The canon tool chain itself agrees. ch13 gives a free basic tool roll at the first town plus a loan for a story task. ch44's optional starter axe and ch60's "Veyrite loan implements" are that loan. The level ~10 woodland set is the upgrade, and the keepsake small tool already gives no power. The remaining gaps:
- Tyler's homestead-and-forest start puts gathering before the first town, and nothing says who gives the homestead axe or whether it is owned or a loan.
- It is unclear whether "replacing the catalogue axe and pick" (2026-10-20) removes the level-1 axe or only the higher tier.
- The 2026-10-27 two-handed gathering axe has no swap or stow rule for a one-hand weapon and shield.

Evidence:
- ch13 line 25: "A free basic tool roll is available at the first town"
- ch44 line 111: "An optional permitted timber stand and starter axe"
- ch60 line 23: "with the existing Veyrite loan implements"
- studio/DECISION-LOG.md line 26: "replacing the catalogue axe and pick on the gathering belt"
- studio/DECISION-LOG.md line 33: "The gathering axe is two-handed."

Suggested fix:
Add a short list of tool sources for levels 1-10 to the build plan: homestead axe, first-town free roll, then the level ~10 woodland set. Say that the woodland set replaces only the upgrade tier. Add a stow rule: starting a gather sheathes the weapon and shield, and they come back when the gather ends or combat starts.

Question for Tyler: Your first axe at the homestead: (a) a family member gives you one to keep, (b) a loan you hand back, or (c) none until town?

### 15. The new skin means new icons, and no item or ability has one; there is no icon production step
Type: scope-risk. Severity: minor.

What is wrong:
All 1,145 item rows and all 168 ability rows in the HUD projections have an empty icon field. Each one says "Approved source or production assignment needed." That backlog was there before the skin decision. The 2026-10-27 skin decision adds a second job: restyling or replacing v4.3's roughly 329 void-glass-era icons (268 in art/icons, 61 in ui/icons). Neither the rebuild specs nor STATUS has an icon step, an icon style sheet or a first-slice icon list. Housekeeping: OQ46's note names only ch38. ch40 line 3, ch59 line 21 and the "no redesign" rows in existing_hud_modules also still say to keep the old theme. The newest decision already overrides them, so this is a documentation fix.

Evidence:
- data/hud_item_projection.csv: icon empty in 1145 of 1145 rows
- data/hud_spell_projection.csv: icon empty in 168 of 168 rows
- ch40 line 3: "Preserve Layout A, its void-glass theme, icons, shader treatment"
- OPEN-QUESTIONS.md item 46: "ch38 needs a note when the theme is approved"

Suggested fix:
Extend OQ46 and its note to cover ch40, ch59 and existing_hud_modules. Phase the skin: frames, fonts and panels first. Next, only the roughly 30 icons the first slice shows (starter abilities, Thaelun, Veyrite, tools, food). Everything else comes later from one icon style sheet.

Question for Tyler: Roll out the skin as (a) frames now plus first-area icons only, (b) every icon first, or (c) old icons for now?

### 16. Field Notes has no home window and no rule for per character versus account-wide
Type: gap-missing. Severity: minor.

What is wrong:
The decision adds Field Notes but does not say where it lives among the existing windows. The likely home is Adventure Guide > Traveler's Log, which is still only a layout tab. Nothing says whether it counts as one of ch13's account-wide "discovered collectible records" or belongs to each character. Nothing says whether the hints switch hides the whole book or only the "new entry" toast. ch11 says the switch hides only unsolicited guidance, which points to the toast only. Examine text for every object is already OQ43. On spoilers, follow ch38 line 219 and show only places the player has visited.

Evidence:
- studio/DECISION-LOG.md line 32: "Field Notes (a book that fills in as you examine or gather)"
- ch13 line 65: "account-wide looks, mounts, photographs and discovered collectible records"
- ch38 line 219: "Unvisited areas retain uncertainty."
- data/existing_hud_tabs.csv HUD_TAB_guide_log: "Traveler's Log", page "layout"

Suggested fix:
Put Field Notes in Adventure Guide > Traveler's Log. Show only places the player has visited. The book is always available, and only the "new entry" toast follows the hints switch. Write examine text in phases, starting with homestead and forest objects.

Question for Tyler: Should Field Notes be (a) per character, or (b) shared across all your characters?

### 17. The start-screen confusion came from canon's separate 'campaign test profile' rule; whether the rebuild keeps it, and what happens to old saves, is open
Type: build-plan. Severity: minor.

What is wrong:
Canon still requires cloning the character into a separate "campaign test profile" and leaving the original roster and saves untouched (ch55 line 21, ch45 line 13, ch56 line 17, ch44 OPEN_TASK01). ch59 lists GameSaves as saves to preserve. Now the rebuild restarts from the pilot, and no dated decision says whether this dual-profile rule still applies or whether old v4.3 characters carry over. The Play-versus-Begin confusion was a v4.3 symptom, so it is a lesson, not a live bug. Canon's UI_roster (Create, Continue, Rename preview, Recovery) already gives a single flow, and only a thin boot menu is missing. The appearance and personal-Warrior link is already OQ5. START-HERE still lists a separate campaign profile as built.

Evidence:
- ch55 line 21: "into a separate named campaign test profile"
- docs/specs/rebuild/tyler-feedback.md: "Start screen: "Play" vs "Begin the adventure" is confusing"
- ch59 line 50: "Player saves to preserve"
- data/ui_screens.csv UI_roster: "Create", "Continue", "Rename preview", "Recovery"

Suggested fix:
Add one open question. Recommended: the rebuild drops the separate test profile and uses UI_roster directly. Add a UI_title contract with Continue, New Character, Settings and Quit. Back up old v4.3 saves and leave them unused. If Tyler agrees, add a dated note to ch55.

Question for Tyler: Start screen: (a) just Continue / New Character with old saves backed up, (b) bring your Warrior over, or (c) keep an 'old world' entry?

### 18. Controller support is a release gate with no button layout and no due stage
Type: gap-missing. Severity: minor.

What is wrong:
Canon makes controller and keyboard parity a gate before publication (ch12). It also already blocks the habits that would hurt a controller: no hover-only interaction, visible focus, bar binding by controller selection, and equivalent targeting. The inventory (UI05) puts controller support in a later accessibility pass. What is missing is the actual gamepad layout: how the bars, target cycling, companion commands, dodge, guard and the Use/tool belt map onto a pad. No plan stage says when that layout is due. The build-1-40 watchdog already noted that dialogue choices have no controller support.

Evidence:
- ch12 line 39: "controller/keyboard parity"
- ch11 line 61: "remapping and controller equivalents"
- ch39 line 26: "Controller bindings expose the same selected-target state"

Suggested fix:
Add one line to the rebuild plan: the first slices are keyboard and mouse only, still following ch38's no-hover-only rule. A controller map is written before the accessibility pass.

Question for Tyler: Controller support: (a) later, after the first area plays well on keyboard and mouse, or (b) from the start?

### 19. Canon disagrees on where settings are saved: in the character save or separately
Type: contradiction (one word). Severity: minor.

What is wrong:
ch12's list of what a character save holds ends with "and settings". Every other canon source keeps settings outside the character save: ch11, ch38 (twice), data/ui_models UiPreferences, and the CMD_settings_apply acceptance case. The intent is clear, so ch12 has one stray word.

Evidence:
- ch12 line 7: "map discoveries, owned buildings and settings."
- ch38 line 63: "UI preferences belong to the account"
- ch11 line 61: "Save accessibility settings independently of a character."
- data/ui_models.json UiPreferences: "independent of character save"

Suggested fix:
Add a dated note to ch12 that takes "settings" out of the character save. Settings, bindings and HUD layout are owner preferences. In the local rebuild these live in one profile file beside the saves. Action bars, loadouts and trackers stay per character. No Tyler decision is needed.

### 20. The tool equipment view is loosely named, and the 'utility' slot is never defined
Type: gap-missing. Severity: minor.

What is wrong:
ch60 puts the 12 profession tool slots in the "Professions/Character gear view". The JSON contract says "Professions equipment view". The HUD has a Character > Gear tab, and Professions has only Gathering, Combat skills and Crafting tabs, with no equipment section. So it is unclear which window holds the tool belt. Separately, ch13 lists "one utility tool" as an equipment slot apart from the tool belt, and ch60 calls it the "lantern/utility slot". Canon never says what goes in it.

Evidence:
- data/gathering_equipment_contract.json: "Extend the existing Professions equipment view with owned tool slots"
- data/existing_hud_tabs.csv: professions tabs are gathering, combat, crafting
- ch13 line 29: "two trinkets and one utility tool"
- ch60 line 23: "separate from weapons and the lantern/utility slot"

Suggested fix:
Pick one home for the tool belt, for example a 12-slot Tool Belt strip in Professions > Gathering, and use the same wording in ch60 and the JSON. Rename ch13's slot "lantern/utility" and give it a defined purpose. No Tyler decision is needed.

### 21. No class has a stance, so the kept stance bar stays empty forever
Type: gap-missing. Severity: minor.

What is wrong:
Canon keeps a 4-slot stance bar (ch13, ch38, ch40, ch44) but never says what goes on it. class_abilities.csv has only signature (49) and tree (119) kinds, and no ability is a stance. Under Claude's pending default ("hidden until a stance is learned"), the bar never appears. The obvious content is the class auras: 14 rows are "selected aura toggle", with one selected at a time (ch35). On the command bar, ch38 lists nine roster controls for six slots, and companion cards already carry per-helper commands, so which helper a bar slot acts on is a small binding detail (see finding 5).

Evidence:
- studio/DECISION-LOG.md line 44: "the stance bar hidden until a stance is learned"
- data/class_abilities.csv: kinds signature=49, tree=119
- data/class_abilities.csv: activation_mode "selected aura toggle" in 14 rows
- ch38 line 233: "Follow, Hold, Focus, Assist, Interact, Retreat"

Suggested fix:
Provisionally put the learned class auras on the stance bar, and log it in DECISION-LOG as Claude's default. Command-bar slots act on the selected helper, or on both when none is selected. No Tyler decision is needed.

### 22. The Housing tab still says 'My Garage', and ch40 still reads as keeping the garage
Type: stale label. Severity: minor.

What is wrong:
ch40 already says "Use My Home" for campaign housing, and canon keeps the garage out of the campaign. Two things are left over. First, the HUD still labels the housing tab "My Garage" in v4.3 data/hud/windows.json line 39, in data/existing_hud_tabs.csv/json, and in the ch40 heading (line 135), although Tyler removed the garage hub on 2026-10-19. Second, ch40 line 137 says to "retain the personal garage", which can read as keeping it inside v4.3.

Evidence:
- data/existing_hud_tabs.csv HUD_TAB_housing_home: existing_label "My Garage"
- ch40 line 137: "retain the personal garage as a separate owned addition"
- studio/DECISION-LOG.md line 22: "Remove the garage hub and its 'system' features"

Suggested fix:
Relabel the tab "My Home" in windows.json. Add a dated note to ch40 citing the 2026-10-19 decision. Regenerate existing_hud_tabs from build_existing_hud_mapping.py. No Tyler decision is needed.

### 23. Screen contracts leave out a few ch13 rules: voice, buyback, loan weapon, material pouch
Type: gap-missing. Severity: minor.

What is wrong:
The ch38 screen contracts and ui_screens.csv leave out a few rules that canon defines elsewhere:
- Character creation has no Voice control (ch13 lists voice). Eye colour may fall under "Colors".
- The City class trainer contract does not show the one loan weapon a class switch gives.
- The vendor contract has no Buyback control, though buyback is fully defined in ch13, ch29, vendors.json and COMMERCE_BUYBACK.
- Neither the Inventory contract nor the Bags tabs shows the 60-slot material pouch's capacity.
Quest objects are already covered by ch38's Inventory filter.

Evidence:
- ch38 line 89: "People, Class, Face, Body, Hair, Colors, Markings, Name"
- ch13 line 7: "eye color, skin/scales, markings and voice"
- ch13 line 29: "A class switch supplies one loan weapon"
- ch13 line 39: "retain a ten-item buyback list for sixty real minutes"
- ch13 line 23: "a sixty-slot material pouch"

Suggested fix:
Patch the ui_screens.csv controls: add Voice (and optionally Eyes) to creation, Buyback to vendors, a loan-weapon line to the trainer preview, and a pouch capacity readout to Bags. No Tyler decision is needed.

### 24. HUD round 1 relies on unsaved mock-ups and a theme label that borrows canon names
Type: record-keeping. Severity: minor.

What is wrong:
The HUD round-1 default (DECISION-LOG line 44, by Claude and pending Tyler) names "mockup 2, Teral Concord" as the theme. No mock-up image or HUD-round spec is saved in the repo. Commit 9646acc changed only the log, and rebuild/concepts holds only farm-animal blockouts. A future session cannot see what Tyler picked. The label also borrows canon names. "Concord" is the Ash Refuge Concord faction and the band-10 item tier, so a reader could take it for a faction-themed HUD. Rested XP is not adopted in canon (PR05), so hiding v4.3's rested value is the correct neutral default and no system change is needed.

Evidence:
- studio/DECISION-LOG.md line 44: "mockup 2, Teral Concord, the traveller's kit"
- ch13 line 47: "Ash Refuge Concord"
- sources/2026-10-16-Mechanics-and-Features-Inventory.md line 77: "rested XP, level sync and catch-up" (proposal)

Suggested fix:
Save the round-1 mock-ups in docs/specs/rebuild/concepts/ with a short note. Refer to the theme as "HUD mock-up 2 (traveller's kit)", without canon faction names. Note "rested XP: not in canon, hidden". No Tyler decision is needed.

---

## Questions for Tyler (one line each, in order)
1. Master project: pilot with the HUD ported, v4.3 with the pilot world, or fresh? (finding 1)
2. Running: always run with a walk toggle, Shift sprint, or another key? (finding 2)
3. Confirm auto-attack plus abilities on a 1.5 s shared cooldown? (finding 3)
4. Help/guide key: F11 or '/' plus a button, F1, or button only? (finding 4)
5. Alt+1/2/3: bar pages only, or whole loadouts? (finding 6)
6. Chop on a distant tree: walk over, 'Move closer', or grey button? (finding 7)
7. Nodes giving 1 or 2 items: one beat per item, or always 3? (finding 8)
8. Which family member is the guide? (finding 13)
9. First axe: a family gift to keep, a loan, or none until town? (finding 14)
10. Skin rollout: frames plus first-area icons, all icons, or old icons for now? (finding 15)
11. Field Notes: per character or shared? (finding 16)
12. Start screen: Continue/New only, bring the Warrior over, or keep an old-world entry? (finding 17)
13. Controller support: later or from the start? (finding 18)

## Coverage note
Read in full: canon chapters 11, 12, 13, 38, 39, 40 and 60; studio/DECISION-LOG.md; OPEN-QUESTIONS.md; all four docs/specs/rebuild files (START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW, tyler-feedback); docs/research/2026-10-27-gathering-interaction-and-object-info.md.
Read in part or as targeted lines: ch01 lines 25 and 37; ch32 lines 60-72 and 172-178; ch44 (grep for tools, HUD, saves, family, OPEN03 and OPEN_TEST05); ch55 lines 9-63 and 86-100; ch59 (grep for HUD and saves); ch29 line 7; ch03 and ch33 (Teral).
Data checked directly: ui_screens, ui_commands, ui_models (TargetSelection, UiPreferences, HudLayout, SaveManifest, CompanionRoster), the equip row of ui_command_payloads, targeting_bindings, existing_hud_tabs, existing_hud_modules, the icon fields in hud_item_projection and hud_spell_projection, the first hud_aura_projection row, gathering_equipment_contract.json, resource_node_contracts.json (yield, time and XP tallies), class_abilities.csv (kinds, activation modes, stance search).
Code read: v4.3 project.godot [input] key codes, scripts/ui/keybinds.gd RESERVED_KEYS, settings.gd defaults, hud_service.gd F8; pilot data/input_contract.json, scripts/player.gd and the pilot script list.
Not read: ch00-10, 14-37 and 41-58 beyond the targeted lines; the sources/ decision files except one mechanics-inventory line; ui_acceptance_cases and ui_feature_routes beyond a grep; the Interface-Review.html explorer. Other councils cover story, combat balance and the world.
Nothing in the game was run or tested. Every finding comes from reading files. Behaviour noted as "likely" (for example Ctrl+Tab triggering a roll) is untested. No canon or game file was edited; only this audit file was written.
