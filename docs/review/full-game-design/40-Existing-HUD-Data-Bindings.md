# Existing HUD data bindings

Use the HUD/UI that already exists in the game. Fill its current frames, windows, tabs, bars, filters and tooltips with the complete game definitions and real character progress. Preserve Layout A, its void-glass theme, icons, shader treatment, layout editing, window positions and established navigation. The HTML design viewers are references for content and behavior, not replacement game interfaces.

## Inspected foundation

The game has HudService, UiContent, UiState, UiActions, a game bridge, a window/page registry and reusable widgets. Layout A already includes player/target/focus frames, party frames, aura rows, both action bars, stance/pet bars, casts, XP, minimap, quests, bags, chat, loot and tooltips. The [inspection manifest](data/existing_hud_sources.csv) records exact source paths and hashes. The retained capture below is an existing screenshot, not a new runtime test or a proposed redesign.

![Existing in-game HUD capture](references/existing-hud-capture.png)

## What full means

Every supported menu can browse its relevant definitions, display current requirements, follow prerequisites, preview a result and issue the correct action through the game layer. The spellbook shows all techniques with learned/locked state; the skill book shows all hundred levels; Crafting shows exact ingredients, stations, batch quantities and dependencies; Talents shows actual earned/spent points; Character shows real gear, appearance and derived values.

Inventory shows only actual owned items. Collections can preview locked catalog entries but do not mark them acquired. A full catalog is not permission to grant every spell, item, rank or achievement. Offline social panels retain an honest connection state rather than inventing members. Existing toy/heirloom areas display only compatible authored utility/keepsake records; they do not introduce a new mandatory power system. Shop presents ordinary in-world vendors and their access conditions, not a paid store.

## Integration path

Keep UiContent as the definition lookup, UiState as the presentation projection, UiActions as player intent and game_bridge.gd as the connection to actual game authority. The new spell/item/aura projection files are staging data for that integration; they are not installed and must not be copied into a demo path and called functional gameplay.

The inspected content loader overwrites its source marker depending on the folder it reads. UiActions delegates only definitions marked as game to the existing runner; other spell definitions can use the local demonstration landing path. Therefore merely adding hundreds of JSON files would make buttons look populated without establishing real class execution. The build must register the full definitions with the authoritative runner, extend bridge routing for every gameplay action and disable demonstration mutation in real sessions. A tooltip, animation or cooldown is not proof that the actual target, inventory or quest changed correctly.

Map canonical IDs once and retain alias migration for existing saved bindings. Use the same definition in the spellbook, button, tooltip and gameplay runner. A missing runner produces an explicit unavailable result, never simulated campaign damage. Bind actual class resource instead of a zero-valued placeholder mana field, and overall class XP instead of the old fighting-style skill. Preserve UiState narrow update signals and the existing shared timer rather than creating a per-frame poll for every menu row.

## Existing capacity and old draft conflicts

Preserve twelve main slots, twelve secondary slots, four stance slots and six pet-command slots. The former ten-slot limit was an authored design assumption, not a reason to delete the existing controls. Old ten-slot saves retain their assignments and gain empty additional positions; no learned actions or owned objects are fabricated. Command slots operate the two approved helpers and never summon extra followers.

The old Combat skills content must become current class progression; duplicate Melee/Ranged/Spellcasting/Attack/Strength/Defense/Magic training tiles stay removed. The old three-specialization layout can show class/build information and the editable example presets without adding formal specializations. The housing tab presents personal campaign homes while the garage remains the users separate addition. Existing party frames must represent all four other members of a five-player party, plus the independent two-helper display where appropriate.

## Binding every existing window tab

### Character — Gear

Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.

Data: [items](data/items.csv), [class equipment index](data/class_equipment_index.csv), [class level book](data/class_level_book.csv), [equipment affixes](data/equipment_affixes.csv), [enhancements](data/enhancements.csv), [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv). Existing page: `gear`; inspected status: `real`.

### Character — Record

Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.

Data: [items](data/items.csv), [class equipment index](data/class_equipment_index.csv), [class level book](data/class_level_book.csv), [equipment affixes](data/equipment_affixes.csv), [enhancements](data/enhancements.csv), [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv). Existing page: `record`; inspected status: `real`.

### Character — Reputation

Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.

Data: [items](data/items.csv), [class equipment index](data/class_equipment_index.csv), [class level book](data/class_level_book.csv), [equipment affixes](data/equipment_affixes.csv), [enhancements](data/enhancements.csv), [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv). Existing page: `layout`; inspected status: `layout`.

### Character — Currency

Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.

Data: [items](data/items.csv), [class equipment index](data/class_equipment_index.csv), [class level book](data/class_level_book.csv), [equipment affixes](data/equipment_affixes.csv), [enhancements](data/enhancements.csv), [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv). Existing page: `currency`; inspected status: `real`.

### Character — Look & Roster

Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.

Data: [items](data/items.csv), [class equipment index](data/class_equipment_index.csv), [class level book](data/class_level_book.csv), [equipment affixes](data/equipment_affixes.csv), [enhancements](data/enhancements.csv), [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv). Existing page: `old_character`; inspected status: `real`.

### Professions — Gathering

Replace legacy duplicate combat skills with the prominent class tile and seventeen universal skills. Keep the window frame; its obsolete Combat skills label becomes Class. Crafting is a functional recipe list, not a placeholder banner.

Data: [skills](data/skills.csv), [skill level book](data/skill_level_book.csv), [skill utility actions](data/skill_utility_actions.csv), [recipes](data/recipes.csv), [crafting paths](data/crafting_paths.csv). Existing page: `skills`; inspected status: `real`.

### Professions — Combat skills

Replace legacy duplicate combat skills with the prominent class tile and seventeen universal skills. Keep the window frame; its obsolete Combat skills label becomes Class. Crafting is a functional recipe list, not a placeholder banner.

Data: [skills](data/skills.csv), [skill level book](data/skill_level_book.csv), [skill utility actions](data/skill_utility_actions.csv), [recipes](data/recipes.csv), [crafting paths](data/crafting_paths.csv). Existing page: `skills`; inspected status: `real`.

### Professions — Crafting

Replace legacy duplicate combat skills with the prominent class tile and seventeen universal skills. Keep the window frame; its obsolete Combat skills label becomes Class. Crafting is a functional recipe list, not a placeholder banner.

Data: [skills](data/skills.csv), [skill level book](data/skill_level_book.csv), [skill utility actions](data/skill_utility_actions.csv), [recipes](data/recipes.csv), [crafting paths](data/crafting_paths.csv). Existing page: `layout`; inspected status: `layout`.

### Talents & Spellbook — Spellbook

Fill Spellbook/Talents using the active class and earned points. Reuse the specialization card area for class/build overview; do not invent three mandatory specializations.

Data: [classes](data/classes.csv), [class abilities](data/class_abilities.csv), [class tree nodes](data/class_tree_nodes.csv), [class build examples](data/class_build_examples.csv), [class point progression](data/class_point_progression.csv), [ability targeting](data/ability_targeting.csv), [status effects](data/status_effects.csv). Existing page: `spellbook`; inspected status: `real`.

### Talents & Spellbook — Specialization

Fill Spellbook/Talents using the active class and earned points. Reuse the specialization card area for class/build overview; do not invent three mandatory specializations.

Data: [classes](data/classes.csv), [class abilities](data/class_abilities.csv), [class tree nodes](data/class_tree_nodes.csv), [class build examples](data/class_build_examples.csv), [class point progression](data/class_point_progression.csv), [ability targeting](data/ability_targeting.csv), [status effects](data/status_effects.csv). Existing page: `layout`; inspected status: `layout`.

### Talents & Spellbook — Talents

Fill Spellbook/Talents using the active class and earned points. Reuse the specialization card area for class/build overview; do not invent three mandatory specializations.

Data: [classes](data/classes.csv), [class abilities](data/class_abilities.csv), [class tree nodes](data/class_tree_nodes.csv), [class build examples](data/class_build_examples.csv), [class point progression](data/class_point_progression.csv), [ability targeting](data/ability_targeting.csv), [status effects](data/status_effects.csv). Existing page: `layout`; inspected status: `layout`.

### Achievements — Summary

Derive earned progress from real completion receipts. Feats show authored mastery and discovery achievements, not free power or false completions.

Data: [skill mastery rewards](data/skill_mastery_rewards.csv), [main quests](data/main_quests.csv), [special discoveries](data/special_discoveries.csv). Existing page: `achievements`; inspected status: `real`.

### Achievements — Statistics

Derive earned progress from real completion receipts. Feats show authored mastery and discovery achievements, not free power or false completions.

Data: [skill mastery rewards](data/skill_mastery_rewards.csv), [main quests](data/main_quests.csv), [special discoveries](data/special_discoveries.csv). Existing page: `record`; inspected status: `real`.

### Achievements — Feats

Derive earned progress from real completion receipts. Feats show authored mastery and discovery achievements, not free power or false completions.

Data: [skill mastery rewards](data/skill_mastery_rewards.csv), [main quests](data/main_quests.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Map & Quest Log — Quest Log

Use real stage facts, spoiler-safe recaps, witness evidence and discovered map sources. Current garage is not the campaign start.

Data: [main quests](data/main_quests.csv), [main quest stages](data/main_quest_stages.csv), [side quests](data/side_quests.csv), [main conversations](data/main_conversations.csv), [native resource names](data/native_resource_names.csv), [islands](data/islands.csv). Existing page: `quests`; inspected status: `real`.

### Map & Quest Log — Map

Use real stage facts, spoiler-safe recaps, witness evidence and discovered map sources. Current garage is not the campaign start.

Data: [main quests](data/main_quests.csv), [main quest stages](data/main_quest_stages.csv), [side quests](data/side_quests.csv), [main conversations](data/main_conversations.csv), [native resource names](data/native_resource_names.csv), [islands](data/islands.csv). Existing page: `open_map`; inspected status: `real`.

### Map & Quest Log — Lore Book

Use real stage facts, spoiler-safe recaps, witness evidence and discovered map sources. Current garage is not the campaign start.

Data: [main quests](data/main_quests.csv), [main quest stages](data/main_quest_stages.csv), [side quests](data/side_quests.csv), [main conversations](data/main_conversations.csv), [native resource names](data/native_resource_names.csv), [islands](data/islands.csv). Existing page: `lore`; inspected status: `real`.

### Housing — My Garage

Use My Home for normal campaign housing; retain the personal garage as a separate owned addition. Populate recipes/decor and permission controls without rent, decay or upkeep bills.

Data: [recipes](data/recipes.csv), [items](data/items.csv), [settlements](data/settlements.csv), [protected design zones](data/protected_design_zones.csv). Existing page: `layout`; inspected status: `layout`.

### Housing — Decor

Use My Home for normal campaign housing; retain the personal garage as a separate owned addition. Populate recipes/decor and permission controls without rent, decay or upkeep bills.

Data: [recipes](data/recipes.csv), [items](data/items.csv), [settlements](data/settlements.csv), [protected design zones](data/protected_design_zones.csv). Existing page: `layout`; inspected status: `layout`.

### Guild & Communities — Guild

Render real members, configurable roles, invitations and open/private joining. Offline gives an honest connection state, not fabricated people.

Data: [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv), [ui models](data/ui_models.csv). Existing page: `layout`; inspected status: `layout`.

### Guild & Communities — Friends

Render real members, configurable roles, invitations and open/private joining. Offline gives an honest connection state, not fabricated people.

Data: [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv), [ui models](data/ui_models.csv). Existing page: `layout`; inspected status: `layout`.

### Guild & Communities — Guild Finder

Render real members, configurable roles, invitations and open/private joining. Offline gives an honest connection state, not fabricated people.

Data: [factions](data/factions.csv), [faction rewards](data/faction_rewards.csv), [ui models](data/ui_models.csv). Existing page: `layout`; inspected status: `layout`.

### Group Finder — Dungeons

Provide optional group browsing and declared PvP risk. Every campaign/dungeon entry still has solo access; listing is not a compulsory queue gate.

Data: [dungeons](data/dungeons.csv), [wilderness bosses](data/wilderness_bosses.csv), [local contracts](data/local_contracts.csv). Existing page: `dungeon_finder`; inspected status: `real`.

### Group Finder — Premade Groups

Provide optional group browsing and declared PvP risk. Every campaign/dungeon entry still has solo access; listing is not a compulsory queue gate.

Data: [dungeons](data/dungeons.csv), [wilderness bosses](data/wilderness_bosses.csv), [local contracts](data/local_contracts.csv). Existing page: `layout`; inspected status: `layout`.

### Group Finder — Player vs. Player

Provide optional group browsing and declared PvP risk. Every campaign/dungeon entry still has solo access; listing is not a compulsory queue gate.

Data: [dungeons](data/dungeons.csv), [wilderness bosses](data/wilderness_bosses.csv), [local contracts](data/local_contracts.csv). Existing page: `layout`; inspected status: `layout`.

### Collections — Appearances

Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.

Data: [mounts](data/mounts.csv), [companions](data/companions.csv), [items](data/items.csv), [skill mastery rewards](data/skill_mastery_rewards.csv), [special discoveries](data/special_discoveries.csv). Existing page: `appearances`; inspected status: `real`.

### Collections — Mounts

Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.

Data: [mounts](data/mounts.csv), [companions](data/companions.csv), [items](data/items.csv), [skill mastery rewards](data/skill_mastery_rewards.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Collections — Pets

Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.

Data: [mounts](data/mounts.csv), [companions](data/companions.csv), [items](data/items.csv), [skill mastery rewards](data/skill_mastery_rewards.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Collections — Toy Box

Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.

Data: [mounts](data/mounts.csv), [companions](data/companions.csv), [items](data/items.csv), [skill mastery rewards](data/skill_mastery_rewards.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Collections — Heirlooms

Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.

Data: [mounts](data/mounts.csv), [companions](data/companions.csv), [items](data/items.csv), [skill mastery rewards](data/skill_mastery_rewards.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Adventure Guide — Dungeons

Populate encounter journals, known regional journeys and actual discoveries. Gate sensitive lore by known facts; do not reveal Salarns identity before the archive.

Data: [dungeons](data/dungeons.csv), [dungeon rooms](data/dungeon_rooms.csv), [creatures](data/creatures.csv), [main quests](data/main_quests.csv), [campaign routes](data/campaign_routes.csv), [special discoveries](data/special_discoveries.csv). Existing page: `dungeon_journal`; inspected status: `real`.

### Adventure Guide — Journeys

Populate encounter journals, known regional journeys and actual discoveries. Gate sensitive lore by known facts; do not reveal Salarns identity before the archive.

Data: [dungeons](data/dungeons.csv), [dungeon rooms](data/dungeon_rooms.csv), [creatures](data/creatures.csv), [main quests](data/main_quests.csv), [campaign routes](data/campaign_routes.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Adventure Guide — Traveler's Log

Populate encounter journals, known regional journeys and actual discoveries. Gate sensitive lore by known facts; do not reveal Salarns identity before the archive.

Data: [dungeons](data/dungeons.csv), [dungeon rooms](data/dungeon_rooms.csv), [creatures](data/creatures.csv), [main quests](data/main_quests.csv), [campaign routes](data/campaign_routes.csv), [special discoveries](data/special_discoveries.csv). Existing page: `layout`; inspected status: `layout`.

### Shop — Featured

Populate with known in-world vendor goods and ordinary-currency information. No real-money checkout or remote purchase bypass; purchase still requires the actual service/range/eligibility.

Data: [vendors](data/vendors.csv), [vendor stock](data/vendor_stock.csv), [shop experiences](data/shop_experiences.csv). Existing page: `layout`; inspected status: `layout`.

### Game Menu — Menu

Use existing settings, controls, save/recovery and layout editing routes. Preserve user settings and window positions.

Data: [ui models](data/ui_models.csv), [ui screens](data/ui_screens.csv). Existing page: `game_menu`; inspected status: `real`.

### Bags — All

All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.

Data: [items](data/items.csv), [enhancements](data/enhancements.csv), [recipes](data/recipes.csv). Existing page: `bag`; inspected status: `real`.

### Bags — Gear

All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.

Data: [items](data/items.csv), [enhancements](data/enhancements.csv), [recipes](data/recipes.csv). Existing page: `bag`; inspected status: `real`.

### Bags — Weapons

All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.

Data: [items](data/items.csv), [enhancements](data/enhancements.csv), [recipes](data/recipes.csv). Existing page: `bag`; inspected status: `real`.

### Bags — Materials

All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.

Data: [items](data/items.csv), [enhancements](data/enhancements.csv), [recipes](data/recipes.csv). Existing page: `bag`; inspected status: `real`.

### Bags — Keepsakes

All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.

Data: [items](data/items.csv), [enhancements](data/enhancements.csv), [recipes](data/recipes.csv). Existing page: `bag`; inspected status: `real`.

## Handoff and acceptance

Populate definitions, then wire real state and actions, then verify complete interactions within the existing windows. Check a level-one and level-one-hundred character in every class; locked/learned spells; class switching; one recipe from raw inputs through delivery; gear/modifier swaps; real quests and faction ranks; two helpers; optional parties; full inventory; disconnect/retry; and migration of existing bars/settings. Retain the original theme and layout files and compare player-height screenshots before and after. These are implementation instructions for review, not claims that changing this design has populated the running game.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
