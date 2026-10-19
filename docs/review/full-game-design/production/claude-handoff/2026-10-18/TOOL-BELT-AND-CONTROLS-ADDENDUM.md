# Gathering equipment and input ownership

Tyler's latest direction replaces the pilot's temporary 1/2 tool selector. Gathering tools belong in profession equipment slots and the resource chooses the corresponding equipped implement. This amendment preserves the approved world, story, material tiers, combat weapons and 12 main +12 secondary HUD slots.

## Controls to build against

| Action | Default | Evidence / status |
|---|---|---|
| Main ability slots 1–12 | 1 2 3 4 5 6 7 8 9 0 - = | Verified installed `action_bar.gd`: `skill_1`–`skill_10`, `hud_slot_11`/`12`. |
| Secondary ability slots 1–12 | Shift plus the corresponding main key | New build defaults in this amendment. Existing second bar is present but not bound by its widget. Keep existing player rebinds. Integrate with the existing chord blocker to avoid double casts. |
| Basic auto-attack | T or deliberate right-click on an enemy | Approved chapter 39. Mouse drag remains steering, not an attack click. |
| Select / cycle enemy | Left click / Tab, Shift+Tab reverse | Approved chapter 39. Gathering never replaces selected enemy/focus. |
| Self / party | F1 / F2–F5 | Approved chapter 39. |
| Target's target | F | Approved chapter 39. |
| Use / resource gathering | Hold the remappable Use action; E default | Existing game already uses E for Use. One finite yield per deliberate hold; release before another action. No unattended harvesting. |
| Pilot-only position save/load | F6 / F9 | Save moved off F5, which is reserved for party selection in the planned game. |
| Open tool equipment | Existing Professions/Character gear view in game; Tools button in pilot | No new number/letter binding competes with the ability bar. |

The pilot implements gathering and its equipment/input separation. It does **not** implement combat actions, secondary casts or party targeting. The installed main game still has older F attack, T map, G debug, V bolt and help/save bindings that conflict with the approved targeting preset. During main-game integration, use the existing visible rebinding/conflict mechanism and apply the approved preset once; do not leave two consumers active. Preserve valid player overrides and existing Alt+1/2/3 bar-set selection. The runtime bridge must execute each cast only once.

## Tool slots and selection

Each profession implement family has a dedicated slot, separate from weapons and the lantern/utility slot. The current pilot exposes Woodcutting/AXE and Mining/PICK, with the existing Veyrite loan implements. Every item definition does not imply the player owns it. The catalogue's remaining families—fishing rod, forage shears, field knife, farming trowel, cooking kit, fire kit, lapidary kit, inscription kit, survey brush and tending gauge—are recorded with their actual skill routes in `data/gathering_equipment_contract.json` for later integration.

At a permitted resource, inspect `tool_rule.required_family`. Resolve that slot's owned item instance, verify its canonical definition/family/equip requirements, then apply node skill and minimum-band requirements. Select the **equipped** implement automatically; never silently equip the highest item in a bag. Empty, wrong-family or ineligible equipment explains what is missing and prevents payout. Higher tools improve work speed under the existing 30% cap and never bypass resource skill unlocks. There is no tool auto-purchase or auto-crafting.

Use the existing `UI_CMD_equip` ownership/revision transaction with `profession_tool:<family>` slot identity in the main game. A replacement returns the old implement intact. Invalid requests preserve old equipment. The Professions/Character interface shows the equipped item, eligible owned replacements, Empty and unmet requirements without changing the combat HUD layout. The pilot's small panel is a local test adapter, not that completed main-game UI.

## Cancellation and persistence

Starting work pins the node and tool-instance IDs. Moving, changing nodes or tools, losing range/sight, entering combat, requesting an ability/attack, or opening equipment/text UI cancels progress. The Use hold must be released before restarting after interruption or a completed yield. Automatic implement choice must never imply automatic gathering. Forward the ability event to combat authority without consuming it in tool selection, and call the same cancellation hook from actual cast/attack dispatch (including mouse/controller/rebound inputs).

A temporary animated hand/tool representation must restore the combat weapon's appearance afterward without changing its equipped instance, stats or cooldowns. Checkpoint 22 adds original tool meshes and a procedural two-arm work-motion study on the existing reference body. Exact finger/wrist grip, final character animation, impact sounds, weapon restoration animation and the main combat bridge remain future asset/integration work. The isolated pilot has no combat weapon asset with which to validate visual restoration.

Pilot save schema 2 persists owned tool instances and equipped slots alongside inventory, XP and node depletion. Existing schema 1 saves retain their counts, XP and timestamps, gaining only the same two previously supplied loan tools in dedicated slots. Preserve the old snapshot before the first migrated write, and commit via a temporary file. Intentionally empty slots remain empty on reload. There is no migration of original-game saves in this pass.

## Review evidence

Use `source/input-binding-audit.json`, `data/input_contract.json` and `data/gathering_equipment.json` in `C:\LocalStudio\GameEngine\anima-visual-pilot`. Tests cover missing/wrong/unowned implements, simultaneous axe/pick equipment, no fallback to unequipped higher tools, interruption, one-yield intent, reserved-key pass-through, Use action lookup and legacy save migration. Forward+ evidence must show real-time gathering with automatic tool routing; source tests alone are not visual acceptance or proof of main-game combat.

The canonical gathering times, yields, XP, renewable-node rules and original map placements remain unchanged. Starter gathering and the full game are distinct acceptance scopes.
