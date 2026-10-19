# Immersive Anima: mechanics review decisions

This records decisions made while discussing the [mechanics and features inventory](2026-10-16-Mechanics-and-Features-Inventory.md). It does not turn unreviewed inventory proposals into approvals. No implementation is implied.

## Approved in this review

The newest [class and skills starting base](2026-10-16-Class-and-Skills-Base-Lock.md) governs the selected skill roster and progression display. Tyler approved the spoken skill proposal as the starting game foundation, then clarified that class level is the main overall level and owns the bottom HUD XP bar. Selected general skill XP can be pinned to the HUD later. Earlier references below to an undecided skill roster are historical; they do not reopen these approvals.

- **Character appearance (CH01):** Tyler approved a good preset as a starting point, with options to adjust face, body, hair and colours. His orange warrior remains his personal character rather than the universal starting template. This does not settle the number of presets, slider ranges, later appearance services or the final class roster.
- **Playable peoples (CH02):** Tyler confirmed keeping the previously planned seven: humans, elves, dwarves, fish-folk, Dragonites, orcs and Asgardians. The spoken list containing halflings, goblinoids, dragonborn, tieflings and genie-kin was an assistant error, not an adopted proposal. Gnomes remain part of the established world and ancestry rather than an additional playable race in this roster.
- **Starting class lineup (CH06–CH08):** Tyler liked the seven explained class concepts and said more classes can be added later: Warrior, Ninja, Anima Weaver, Ranger, Warden, Wildcaller and Artificer. Keep their explained roles and example abilities as the working design basis, with ability implementation, balance, class progression and specializations still to refine. This supersedes treating Claude's older six-class/eighteen-spec roster as the selected lineup.
- **Racial specialties and skill panel (CH04, PR03):** Each race should have a few modest, lore-grounded specialties, such as advantages in some skills and suitable resistances. Tyler wants to review the full broad, RuneScape-style skill panel before assigning these. Fish-folk elemental/poison resistance and alchemy aptitude were illustrative possibilities, not finalized bonuses. Do not assign the racial perk lists yet, or assume the prototype's nine skills are the complete roster.
- **Universal general skills (PR02–PR04):** Creation proceeds through race choice and then class choice. Every character has access to every general skill and can train and use any of them. Class choice supplies distinct combat techniques; do not restrict general professions by class. Tyler is considering specializations within skills and possible paired-skill benefits, but has not selected their form, limits or bonuses. Do not treat the speculative class-boost examples as approvals.
- **Initial skill-system scope:** Tyler liked the possibility of deeper individual skills, then explicitly narrowed the first version to the base skills and a RuneScape-inspired level/unlock structure. Establish the complete base-skill roster and then define what becomes available at each level. Do not add mastery branches, paired-skill bonuses or specialization choices to the initial design. Possible later depth is not a current requirement. This instruction does not by itself approve a level cap, XP curve or an unlock at literally every level.
- **Class switching:** Tyler selected a specialized trainer in a city and a substantial in-game currency payment. He explicitly clarified that overall level is preserved: a level-40 Warrior becomes a level-40 Anima Weaver. The old class tree resets, all invested tree points are refunded, and the player receives the chosen class's tree to allocate those points. Old-class special abilities are unavailable after switching. No separate class releveling, lost point percentage or Memory Lens is required. Exact trainer locations, currency price and scaling remain to design. This supersedes the assistant's independently saved class-level suggestion and Claude's older specialization-switch point-loss proposal.

## Class concepts retained for refinement

These are the examples explained before Tyler accepted the lineup. They are a starting design, not proof of existing runtime behavior, exact class ownership of prototype abilities, or approval of an eighteen-specialization commitment.

| Class | Role | Example abilities discussed |
| --- | --- | --- |
| Warrior | Weapon impact, strength, front-line defence | Earthbreaker, Driving Charge, Iron Guard, Anima Surge |
| Ninja | Mobility, precision, openings and evasion | Twin Fang, Smoke Step, Chain Snare, Meteor Dive; review the existing Ninja work before replacing anything |
| Anima Weaver | Elemental spellcasting, raw Anima and battlefield control | Tide Bolt, Ember Lance, Anima Barrier, Convergence |
| Ranger | Bows, tracking, preparation and monster hunting | Marked Quarry, Pinning Shot, Snare Trap, Piercing Volley; beast-bond specialization remains an option to review |
| Warden | Armoured protection and active healing | Interpose, Sanctuary, Restoring Pulse, Oathstrike |
| Wildcaller | Living terrain, recovery and creature cooperation | Briar Snare, Restoring Grove, Predator's Call, Thornburst; shapeshifting remains undecided against transformation rules |
| Artificer | Engineered devices and constructed support | Watchling, Bolt Sentry, Disruption Charge, Overdrive |

## Companion capacity

Tyler approved **up to two active companions at once**. Pairings are flexible: two gatherers, fighter and defender/blocker, fighter and healer, or defender and healer were his examples. This replaces the assistant's one-active-companion recommendation. Collecting a roster remains the earlier direction. Exact commands, swapping, progression, equipment, acquisition odds and interaction with class summons/devices remain to design; no additional automatic home-work system is implied.

## Housing foundation

Tyler approved one construction system supporting personal homes and later shared homes or guild halls. Start with one-player ownership and invited helpers. Shared spaces can later pool materials and support workshops, storage and rooms. Ownership/management, trusted-building and visitor permissions are the working permission model, with storage access controlled separately. Personal homes and shared membership may coexist. Crafting supplies the common building pieces and recipes; the earlier no-building-wear/no-routine-repair rule remains. Exact land claims, costs, plot sizes and placement limits remain open; no old proposal levels or prices are adopted.

## Faction ranks

Tyler reconfirmed the existing five names: Initiate, Sworn, Enforcer, Champion and Exalted. Each faction tracks its own standing. Earlier draft decisions include active faction work and a slow representation trickle, with concrete access, gear and mount benefits. Tyler said he had not reviewed the particular rewards; no rank-to-reward allocation, item, mount species or price is approved yet. Reward mapping remains bookmarked after the conversation moved to PvP; do not present it as completed or settled.

## Equipment customization

Tyler specified that anything added to a weapon, including gems or other additions, should improve gameplay through stats, attributes and/or abilities. Weapon enhancements are functional, not merely cosmetic. His inclusion of gems supersedes treating the older armour-gems/weapon-decorations distinction as a blanket prohibition on weapon gems. He then explicitly said gems and decorations can be interchanged as much as the player wants, and that everything is fully customizable. Installed additions are reusable and are not consumed on replacement. A crafting-station restriction, swap fee, destruction rule or similar added limit is not approved. This does not remove agreed acquisition, crafting-level, equipment-slot or class-switching rules. Exact slot names, effects and balance remain to design; not every addition has to grant every type of benefit.

## PvP

Tyler reconfirmed keeping his existing PvP design: the winner hand-picks up to three single items, not stacks, from the defeated player's death box; the loser may spectate but can exit; PvP deaths have a killcam. Preserve the earlier rule rather than replacing it with an assistant alternative. The suggested no-item-loss/repair-cost alternative was an assistant error and conflicts with the no-combat-gear-repair rule. No new permissions for equipment theft, currencies, quest items or PvP consent are implied beyond the existing design; unresolved details remain to review against the earlier plan.

## Discussion pace

Tyler asked to keep working without stopping after every statement. Explain connected items together; pause for substantial decisions or when he wants to change something. Do not treat the faster pace as approval of unseen proposals.

During skill selection Tyler explicitly asked for discussion rather than drafting another list. The skill panel image is a layout reference, not a request to copy RuneScape's roster. His subsequent explicit request to lock the agreed starting base authorizes recording that decision, not inventing a full unlock plan or changing game code.

## Current place

The active topic is open-world multiplayer and social systems. Tyler explicitly requires all content to be playable solo or with other players; no group-only content is approved. Parties, friends lists, creating guilds and joining player guilds are confirmed. Guild permissions, rewards, group credit, loot and enemy scaling are not yet settled. The assistant's instancing and player-specific story-state recommendations are proposals, not approvals inferred from the open-world decision. PvP remains as previously mapped. Faction gear/mount reward mapping remains open and bookmarked. Earlier character, skills, class-switch, companion, housing and customization approvals retain their recorded scopes. Continue through the remaining mechanics before returning to detailed skill activities, unlocks and pacing. Then map those skills to quests and overall progression and refine the opening; modest racial specialties remain bookmarked. Preserve the accepted campaign and do not implement these notes without an implementation request.

## Open-world and social foundation

Tyler asked to look at World of Warcraft's loot distribution and copy its approach. The [loot reference and adaptation](2026-10-16-WoW-Loot-Reference-and-Adaptation.md) records the resulting modern-WoW-style working baseline: personal allocation for dungeon/public PvE, group Need/appearance/Greed/Pass rolls for organized raid-format group encounters, solo availability, eligible-player trading and the unchanged separate PvP rule. Modern WoW is an explicit working reference assumption; exact current-patch details, public tagging/quest credit and binding/trade limits are not claimed settled. No group-only requirements or weekly lockouts are imported.

Tyler explicitly confirmed an open-world game where everything can be done solo or with other players. Nothing requires a group, including dungeons, bosses, raids or story chapters if those formats are included. Players can party up, maintain a friends list, create guilds and join guilds. These social systems are optional ways to play together, not requirements for the campaign. Server population, raid party size, dynamic scaling formula and instance policy remain open.

Tyler accepted the basic guild features: name/emblem, member roster, chat and ranks. He then set the starting guild capacity to **100 members**. The guild master decides permissions and how the guild is configured. Recruitment can be invite-only or open joining. Guild ranks and permissions should support user customization rather than a mandatory fixed role ladder. No exact guild founding price, guild power bonuses or required member count to create a guild was specified.
