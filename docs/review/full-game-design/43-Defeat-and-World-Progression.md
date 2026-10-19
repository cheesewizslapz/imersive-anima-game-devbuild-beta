# Defeat, gravesites and regional progression

Tyler approved physical respawn at the nearest gravesite, keeping the body, gear and items, at 25% health. Active combat advantages clear and cooldowns keep counting down. He also specified that the result must not be excessively difficult. Fixed regional progression was already intended and is preserved, not presented as a new decision.

## A failed attempt

Commit defeat once, preserve item-instance identities and account for any already committed reward. Remove temporary buffs, meals/drinks, active auras, shields, summons and unspent combo opportunities associated with the defeated character. Equipment attributes, gem choices, learned abilities and passive tree investments remain. There is no repair charge, item loss, corpse retrieval task or XP penalty in PvE. The separate approved PvP item-selection and killcam rules continue to govern PvP.

Choose a safe physical grave on the reachable return route and spawn at 25% maximum health. Nearby means traversable distance in the same world/instance layer, not the shortest line through a cliff. Exclude hazards, sealed story routes and access needing a mount or skill the player lacks. A still-undiscovered but eligible local grave may be used; reveal it locally, not the rest of the world. No spectral body run is added.

The player can heal using ordinary safe rest. Starting tuning: eight seconds without combat, then ten percent maximum health per second. These values are test defaults. No food, healer, Alchemy level or gold is required. Ordinary class resource recovery applies. Reapply available buffs and toggle an aura deliberately; do not silently restore the previous active combat state. Fresh valid effects from a living ally may apply normally.

Cooldowns use original server-ready timestamps. A thirty-minute ability used ten minutes before death has twenty minutes left at death. Respawning and reconnecting neither restart its full thirty minutes nor clear the remainder. Long abilities create an advantage, while every required boss remains solo-beatable with the regular kit. Defeat must never imply a compulsory half-hour wait.

## Return and encounter persistence

Plan ordinary return runs around 30–90 seconds, remote optional threats around at most two minutes, and instance returns around 20–60 seconds. These are blockout targets, not measured claims. Spread extra graves where real terrain exceeds the target. Grave exits must have no waiting enemy, lethal fall or mandatory bought shortcut. Safe grave space cannot be used as a ranged attack bunker.

An instance contains physical sheltered memorials at the entrance and secured inner routes. Choose the nearest eligible one; do not replace this with a free instant boss retry. Remaining allies can continue an active attempt. On a wipe or full retreat, reset the failed encounter's temporary damage and enemies while preserving rescued people, completed evidence, opened passages and committed deliveries. Boss participants and encounter scaling freeze for the attempt under existing group rules. A combat re-entry never duplicates a boss reward.

Public relays provide a route to island lesson areas before personal flight. A training abort uses its lesson safety recovery; ordinary combat death uses a supported grave with a public route back. Underwater and highland graves need supported air/shelter and an exit usable by every class. Final placements are survey work; [twenty-seven candidate briefs](data/gravesite_candidates.csv) specify eleven regional and sixteen dungeon requirements without fabricating installed positions.

## World levels

Ordinary regions retain their authored level bands and explicit creature levels. Early wilderness threats can be encountered before the player can defeat them and overcome on return. Outleveled ordinary enemies remain easier. Do not silently increase all wildlife to match the character, or change level halfway through a fight. Higher-level threat territories show their risk and have a bypass.

Preserve existing supported ranges for main-story encounters and the already documented participant-count scaling. Optional harder dungeon/hunt variants have a visible selection and reward preview; they do not overwrite the ordinary area's levels. Creature levels, equip requirements and loot bands remain distinct from rarity and upgrade tier. Existing below-level XP rules continue to apply.

## Existing HUD and persistence contract

Use current health, aura/status, cooldown/action-bar, Map, Quest Log and system-message areas. At respawn show 25% health, cleared temporary icons and unchanged cooldown deadlines. The local map identifies the grave and the known route back. Saved fields are death_event_id, character_revision, grave_id, instance_id, respawn_transform, health, original cooldown deadlines, persistent quest flags and committed reward receipts. This is authoritative gameplay state; a local demonstration UI action must not award a revive, item or quest credit.

[Death policy](data/death_recovery_rules.csv), [regional level policy](data/world_level_policy.csv) and [nineteen acceptance cases](data/review_resolution_acceptance.csv) make these decisions testable. Tests include full inventory, pending purchases, disconnect, party survivors, no mount, no consumables, retained rescues and unavailable long cooldowns.

## Reference boundary

Blizzard's [solo adventure overview](https://worldofwarcraft.blizzard.com/en-us/news/24137818/going-solo-in-world-of-warcraft-a-hero-s-journey) demonstrates separating solo access from optional difficulty tiers. Jagex's [Dragonwilds skill guide](https://runescapedragonwilds.help.jagex.com/hc/en-gb/articles/33769638026641-Skills-and-the-Skill-Tree) illustrates an inspectable skill table and progress. Our recovery penalties, fixed ordinary regions, class-level track, seventeen skills and existing HUD remain project rules. Neither reference supplies evidence that our draft cooldowns, run times or economy are balanced.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
