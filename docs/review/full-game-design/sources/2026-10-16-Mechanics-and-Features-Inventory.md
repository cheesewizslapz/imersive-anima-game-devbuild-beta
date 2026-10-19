# Immersive Anima: mechanics and features inventory

Review date: 16 October 2026. This is the planning list to work through before combining mechanics with the campaign. It does not implement systems or change the accepted story. Subsequent approvals and the current discussion bookmark are recorded in [mechanics review decisions](2026-10-16-Mechanics-Review-Decisions.md).

**Later approved starting base:** the [class and skills lock](2026-10-16-Class-and-Skills-Base-Lock.md) supersedes older roster and progression options below. It establishes one class/overall level, a prominent class tile, the selected general skills, Crafting's fabrication/building categories, linked skill requirements, the main HUD XP bar and later optional skill-XP pinning. The prototype's Attack/Strength/Defence/Ranged/Magic tracks and the proposal's separate Building/Outfitting/Woodworking tiles are source history, not the selected panel.

The project has a broad mechanical foundation, but it is spread across spoken decisions, draft locks, research menus, proposals and prototype code. This inventory brings those together without treating every suggestion as a decision. Existing gameplay is a prototype; Tyler may retain abilities or other parts after trying them.

The story remains the accepted working basis through level 100: an unhurried opening, the regional city and Guild investigation around 40, later kingdom arrivals, Asgard as a late destination, Salarn restored, Ashkarath escaping, and the player delivering the killing strike with Salarn and Mother Sentinel's help. Exact fight mechanics remain to be designed and tested.

## Reading this list

| Status | Meaning |
| --- | --- |
| Current direction | Tyler's latest explicit instruction or an accepted story requirement. Details may still need design. |
| Earlier draft | A recorded earlier mechanical decision. Retain as a starting point, check against newer instructions, and review before finalizing the whole game. |
| Proposal | A Claude or assistant design option. A proposal calling itself “locked” is not independent evidence of Tyler's approval. |
| Research menu | An idea collected for consideration, rather than a commitment. |
| Prototype | Data or source exists locally. This does not establish correct runtime behavior, completion or final design. |
| Future NPC system | Part of the intended autonomous NPC work, with integration still ahead. |

Sources in the tables link to the underlying documents. The [research appendix](mechanics-inventory/research-options-appendix.md) preserves 280 extracted menu entries, including overlapping ideas and technical frameworks. They are not 280 approved features. The [source coverage report](mechanics-inventory/source-coverage.md) explains the search boundaries and missing documents.

## 1. Character creation, peoples and classes

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| CH01 | Create a personal character with race, body, face and appearance choices. | Earlier draft. Agree the initial range of sliders, presets, hair, colours and later appearance changes. The orange warrior is a personal character project, not the required identity of every player. | [Draft], [Creation] |
| CH02 | The current seven peoples are humans, elves, dwarves, fish-folk, Dragonites, orcs and Asgardians. | Current story basis. Gnomes remain important in ancestry and the world; their presence does not automatically make them an eighth playable choice. Giant and lizard movement examples belong to an older roster. | [Locks], [Draft] |
| CH03 | Any race can choose any class. | Earlier draft. Define racial identity without silently adding class restrictions. | [Draft] |
| CH04 | Race-specific movement, resistances and trade aptitudes. | Earlier draft. Exact traits and balance are open. Ancestry, personality and allegiance are not interchangeable: an orc can reject cruelty. | [Draft], [Locks] |
| CH05 | A shared equipment skeleton within each race, with male/female fit adjustments. | Earlier draft. This supersedes the research shortcut of one universal skeleton across all races. Wrong clothing cuts can give a soft warning rather than a hard equip ban. | [Draft], [Creation] |
| CH06 | Warrior and Ninja as concrete existing development directions. | Prototype / earlier draft. Review their abilities rather than replacing them because a larger proposal contains another roster. | [Draft], [Abilities] |
| CH07 | Six-class proposal: Warrior, Ninja, Mage, Ranger, Warden and Wildcaller, each with three specializations. | Proposal. The full eighteen-spec commitment has not been selected. See the proposed roster below. | [Deep] §5 |
| CH08 | Talent trees, secondary specializations, late heroic paths and respecialization. | Proposal. Decide whether classes, weapon choice or use-based skills own progression; then choose respec freedom. Point loss, paid memory items and unlock levels are not approved requirements. | [Deep] §§5–6, [Combat] |

The proposed specialization names are: Warrior—Berserker, Bulwark, Warblade; Ninja—Shadow, Storm, Veil; Mage—Ember, Tide, Anima; Ranger—Hawkeye, Trapper, Beastbond; Warden—Oath, Mercy, Judgement; Wildcaller—Grove, Bear, Storm-singer. These are a menu to review, not the finalized class list.

## 2. Combat, abilities and practice

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| CO01 | Frequent fighting, substantial dungeons, minibosses and wilderness threats throughout the journey. | Current direction. Keep exploration, friendship and quieter adventures for contrast. The approved paper-content sweep supplies encounters, not combat rules. | [Locks], [Encounters] |
| CO02 | Targeting and basic attacks. | Open. The prototype mixes action hit checks with target-based abilities; research recommends MMO target locks; proposals also discuss soft aim. Choose the actual feel before locking rotations or encounter numbers. | [Player combat], [Combat], [Chunks] |
| CO03 | Light/heavy attacks, combos, special attacks, blocking, dodging and interrupts. | Prototype / candidates. Review timing, commitment, cancellation, invulnerability, movement and feedback through play. Presence in code is not an instruction to keep the current bindings. | [Player combat], [Abilities], [Combat] |
| CO04 | Combat resources, cooldowns, charges, cast times and channels. | Proposal / research. No movement stamina does not mean no mana, energy or other combat resource. Weapon-owned versus class-owned resources remains unresolved. | [Combat], [Deep] §6, [Draft] |
| CO05 | Status effects, elemental damage, damage-over-time, healing, control and dispels. | Research / proposal. Set stacking, resistance, immunity and readable indicators together. | [Combat], [Deep] §§6–7 |
| CO06 | Threat, tanking, healing and damage roles; taunts and encounter positioning. | Proposal. Decide how strongly group content requires roles and whether companions or NPC allies can fill gaps. | [Combat], [Deep] §§12–15 |
| CO07 | Ten-slot ability bar, spellbook and multiple presets. | Prototype / earlier test plan. Three bars and automatic gathering context are documented; Shift versus Alt preset bindings disagree. Final slots, macros, unlocks and controls are open. | [Chunks], [Abilities], [Deep] §25 |
| CO08 | Impact feedback: animation events, hit effects, sound, knockback, cast bars and optional damage numbers. | Prototype / research. The test arena can expose diagnostic numbers even if normal play uses a different presentation. Include camera comfort controls. | [Player combat], [Combat], [Draft] |
| CO09 | Sparring/practice arena, reset console, damage meter, waves, movement course and range tests. | Earlier draft / test plan. Useful for comparing abilities and tuning encounters before deciding the final public arena feature set. | [Draft] §3, [Chunks] E |
| CO10 | Growing powerful enough to deliver the final strike. | Current story requirement. Mother and Salarn enable the opening; the player earns and delivers it. Exact damage scaling, phases and inputs remain open. | [Ending], [Locks] |

## 3. Movement, traversal and travel

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| MV01 | Free sprinting, dodging and climbing without a movement stamina bar. | Earlier corrected draft. Physical grip, slopes, falls and terrain can still matter. Older stamina proposals do not override this. | [Draft] §6 |
| MV02 | Climb surfaces that look climbable, rather than only marked points. | Earlier draft. Tyler also suggested later elven agility training; whether it improves an existing action or unlocks an advanced form remains open. Do not invent an early skill gate. | [Draft], latest conversation |
| MV03 | Jumping and possible double jump, air dash, glide, wall movement, ledge grab, grapple and slide. | Research / prototype menu. Select each verb for usefulness and feel; the whole list is not automatically included. | [Creation], [Chunks], [Movement] |
| MV04 | Flying mounts as the first flight priority; flying machines, race movement and movement spells as later possibilities. | Earlier draft. Flight's exact unlock, licence, speed, momentum and restricted areas need review. Proposal levels 30 and 50 are not both settled rules. | [Draft], [Deep] §24 |
| MV05 | Buy a basic mount after a level-20 licence, with an upgraded licence around 50. | Earlier draft. No automatic free mount. Price and income still need design; the old investigation-finances-the-mount plan no longer fits the level-40 investigation. | [Draft] §§30–31,41 |
| MV06 | Swimming, underwater travel and possible aquatic mounts. | Current story need / proposal. Breath, visitor protection, navigation, underwater fighting and accessibility need design. Fish-folk biology does not determine every race's underwater travel rules. | [Locks], [Deep] §24 |
| MV07 | Visited waypoints, home return, inn binding and group travel. | Prototype / proposal. Costs, cooldowns, discovery rules, summoning and travel interruptions are open. | [Project], [Deep] §24 |
| MV08 | Roads, caravans and memorable journeys between small towns, regional hubs and capitals. | Current pacing direction. Regional hub at 40; great capitals later, with Asgard a late payoff. Do not turn every destination into a rigid level barrier. | [Locks], [Campaign] |
| MV09 | Tree branches, vines and floating islands as traversable places. | Current world direction / source present. Review collision, footholds, fall recovery, cameras and access together. The recorded vine links are static paths, not proof of a dynamic rope system. | [Tree], [Islands] |
| MV10 | Momentum flying, traversal races and airborne exploration challenges. | Proposal / research. Preserve interesting ground travel without silently adopting blanket no-fly cities, forced first visits on foot or boss exclusion radii. | [Deep] §§23–24, [Activity] |

## 4. Character levels, adventure skills and rewards

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| PR01 | A campaign planned through level 100, with milestones at 40 and the final 80–100 arc. | Current content basis. These are pacing targets. Exact XP curve, time to cap, level scaling and any later cap increase are open. A proposal's level-200 cap is not adopted. | [Campaign], [Finale], [Deep] §2 |
| PR02 | Separate character level, trained skill levels, faction rank, item tier and rarity. | Earlier draft / design requirement. Decide how they interact without collapsing all of them into one XP track. | [Draft], [Chunks], [Deep] |
| PR03 | Use-based adventure skills. | Prototype / earlier test plan. Nine current data entries: Woodcutting, Fishing, Mining, Foraging, Attack, Strength, Defence, Magic and Ranged. Their 1–99 curve and debug XP multiplier are not the final balance. | [Skill data], [Chunks] |
| PR04 | Skill recipes, milestones, trainers and rare skill-specific consumables. | Earlier draft plus proposals. Temporary versus permanent benefits are still per-recipe decisions. Do not turn every skill into a mandatory combat gate. | [Draft] §7, [Deep] §17 |
| PR05 | Quest, combat, exploration and crafting reward balance; rested XP, level sync and catch-up. | Proposal / research. Decide what players can progress through freely and how friends at different levels stay together. | [MMO], [Deep] §§3,22 |
| PR06 | Personal real-world-learning “System.” | Earlier draft: out of the fantasy game for now, possible later owner-interface connection. It is separate from adventure skills and from the future autonomous NPC simulation. | [Draft] §24 |

## 5. Professions, gathering and crafting

The fourteen-profession expansion proposed in Deep Build is: **Mining, Woodcutting, Foraging, Hunting, Fishing, Ruin Hunter, Smithing, Outfitting, Woodworking, Alchemy, Gemcutting, Runecraft, Cooking and Building.** This is a useful review menu, not a settled launch roster. Ruin Hunter is an archaeology-style possibility. The proposal permits learning all professions; that policy also needs approval.

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| CR01 | Resource nodes, gathering actions, tools and resource tiers. | Prototype / earlier draft. Current tools can be selected automatically by skill without an owned item; that conflicts with treating tools as physical possessions. Choose the intended inventory and equipment rule. | [Tools], [Skill data], [Draft] |
| CR02 | Regional materials, rare drops and gatherable resources inside dungeons. | Earlier draft / campaign content. Set ownership, respawns, group credit and whether gathering interrupts danger. | [Draft] §4, [Encounters] |
| CR03 | Hunting, fishing, foraging, farming and weather/time-dependent resources. | Prototype subset / research menu. Seasons, bait, tracking, crop growth and animal husbandry are separate choices. | [Activity], [Town], [Deep] §17 |
| CR04 | Recipes, blueprints, discovery and specialized stations. | Earlier draft / research. Station categories are intended; exact station tiers, access and recipe acquisition remain open. | [Draft] §17, [Craft] |
| CR05 | “Words to item”: describe an item, translate its tags into authored parts and rules, preview, adjust and create it. | Earlier draft. No requirement for live AI to generate a fresh 3D model for every craft. Proposed previews, voice input and creation sharing are additional options. | [Draft], [Creation] |
| CR06 | Crafting quality, rare ingredients, specializations and master stations. | Proposal. Five quality levels and seven race-specific master stations are possible designs, not fixed counts. Do not adopt reputation gates before reviewing them. | [Deep] §17, [Craft] |
| CR07 | Elemental fusion and equipment combination. | Earlier draft: take the stronger matching statistics and add the elemental benefit, with attack element changing. Non-element combinations, compatibility, costs and safeguards remain open. | [Draft] §17 |
| CR08 | Refining chains, salvage, recrafting, upgrading and work orders. | Research / proposal. Consider public orders, personal commissions and NPC patrons; decide whether failed crafts, timers, minigames or quality variance improve this game. | [Craft], [Deep] §17 |
| CR09 | Rare recipes and ingredients from adventure, exploration, bosses and relationships. | Earlier draft / proposals. Keep desirable discoveries without making optional side stories the sole source of campaign essentials. | [Draft], [Campaign] |
| CR10 | Limited wear for core gathering implements. | Earlier corrected draft. Slow and occasional rather than constant replacement. Repair versus replacement, item protection and wear rate are open. Small hand tools should not create nuisance upkeep. | [Draft] §§23a–23b |
| CR11 | The Forge as the creation hub, with saved creations and possible later sharing/export. | Earlier name / research features. Distinguish Tyler's owner tools and personal garage from what an ordinary adventurer can use. Voice creation, live model generation and public editing are not assumed. | [Draft] §5, [Creation], [Ledger] |

## 6. Equipment, loot and inventory

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| EQ01 | Gear rarity and progression tier are different. | Earlier draft. Roughly ten tiers was discussed, not finalized. A rare early item is not automatically stronger than every later tier. | [Draft] §16 |
| EQ02 | Resource-based tier upgrades with regional and boss materials. | Earlier draft. Upgrades should feel worthwhile; exact stat growth, item-level rules and upgrade failure are open. | [Draft], [Deep] §7 |
| EQ03 | Starter drops, a full armour set around 40 and strong trinkets around 70. | Earlier pacing targets. Validate against actual adventure length, crafting and rewards. | [Draft] §9 |
| EQ04 | Higher-tier armour sockets and gems; weapon decorations. | Earlier draft. Start with simple effects if appropriate; elemental/ability gems and whether decorations are cosmetic or functional need decisions. | [Draft] §16 |
| EQ05 | No durability or repair bills on combat gear or buildings. | Earlier corrected draft. Research suggesting general durability is superseded within the draft. Combat damage, destruction and ownership protection are separate issues to decide. | [Draft] §§23a–23b |
| EQ06 | Bag stacks, split/sort, equipment slots, stash and appearance collection. | Prototype / proposal. Set slot capacity, material storage, bank access, encumbrance and search/filter tools. The NPC simulation's cargo physics does not decide player carrying rules. | [Project], [Deep] §25 |
| EQ07 | Boss chests, rare loot, first-clear rewards and repeatable rewards. | Earlier draft / current content direction. Choose personal versus shared loot, group distribution, tradability, duplicate handling and bad-luck protection. | [Draft], [Encounters], [Craft] |
| EQ08 | Transmog, dyes, cosmetic wardrobes, item identification and visible trophies. | Research / proposal, some appearance data present. Decide what changes looks independently of power and whether unlocks are character-wide or account-wide. | [MMO], [Deep] §§7,20–21 |

## 7. Quests, encounters, dungeons and ongoing adventure

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| QU01 | Twenty main arcs, side adventures and regional stories with their own payoffs. | Current working content plan: seven arcs before 40, eight from 40–80 and five finale operations. Full dialogue and every conditional reaction are not written yet. | [Campaign], [Locks] |
| QU02 | Seventy-five earlier side outlines plus eighteen added combat/exploration adventures. | Working content, ninety-three outlines rather than ninety-three finished playable quests. Maintain optional return visits and avoid diverting the player during an urgent rescue. | [Side audit], [Campaign] |
| QU03 | Twelve dungeon briefs, ten optional wilderness bosses and twelve local-contract patterns. | Working encounter catalog accepted in broad walkthrough. These are separate content categories and can support existing quests; do not count every brief as another finished quest chain. | [Encounters], [Locks] |
| QU04 | Repeatable dungeon and wilderness encounters, including threats seen early and challenged later. | Current direction. Define respawn/instance/replay rules and rewards. Permanent Anima changes and Ashkarath's story death still need consistent shared-world presentation. | [Encounters], [Locks] |
| QU05 | Bosses with readable tells, positioning, behavior changes and environmental interaction. | Earlier draft. Wounds and breakable parts can vary by boss. Scripted boss-versus-boss moments are possible; not every fight needs every feature. | [Draft] §13, [Monster plan] |
| QU06 | Branching cave test dungeon with gatherables, loot rooms, subbosses and a final key/chest. | Earlier test plan. This is one prototype dungeon structure, not a rule that every authored dungeon uses a random key carrier. | [Draft] §4 |
| QU07 | Normal/harder modes, challenge keys, raids, small-group vaults, boss rushes and time trials. | Proposal / research. Earlier nine-dungeon and three-raid numbers are superseded as an inventory by the later twelve briefs; difficulty and raid formats remain undecided. | [Deep] §§12–15, [Activity] |
| QU08 | Paid hunting, mob-clearing, escort, recovery, defence and investigation contracts. | Current content direction / contract patterns. Rotate meaningful objectives without turning towns into lists of identical kill counts. | [Encounters] |
| QU09 | Secrets, treasure maps, puzzles, exploration records and discoveries off the main road. | Research / working story support. Decide map hints, journal credit and how optional clues enrich essential information without replacing it. | [Activity], [Campaign] |
| QU10 | Local events, invasions, festivals, races, minigames and community projects. | Research / proposal. Timetables, holiday names, daily caps and seasonal reward tracks are not approved obligations. | [Activity], [Deep] §23 |
| QU11 | Quest journal, chapter recap, markers, progress sharing and return visits. | Research / proposal, with tracker/UI source present. Decide what the journal explains, what discovery leaves unknown, and how co-op credit works. | [Settings], [Deep] §§22,25 |
| QU12 | Story continuity across repeat play and players at different chapters. | Open, essential for the shared world. Decide story instances, world phases, replay access, newcomer presentation and what the world retains after the finale. No duplicate living Ashkarath should be implied accidentally. | [Locks], [Campaign], [Deep] |

## 8. Death, danger and PvP

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| PV01 | PvP killer can choose up to three single items from the defeated player. | Earlier draft. One item means one unit, not an entire stack. Eligible items, quest protection, equipped gear, consent and anti-grief rules need decisions before implementing loss. | [Draft] §15 |
| PV02 | Defeated-player spectator option, exit and killcam. | Earlier draft. Duration, privacy, respawn timing and whether spectating reveals enemy information remain open. | [Draft] §15 |
| PV03 | PvE death, revival, checkpoint and recovery consequences. | Unsettled. Prototype knockout returns to an unlocked waypoint; do not treat that as final. Keep this separate from the PvP loot rule. | [Player combat], [Deep] §6 |
| PV04 | Safe starting zones roughly 300 metres across. | Earlier draft. This is a diameter, consistent with an older 150-metre-radius example. Decide fixed town protection versus a construction-linked expanding dome. | [Draft] §12, [Monster plan], [Chunks] |
| PV05 | World PvP, opt-in/risk regions, duels, arenas, battlegrounds and warfronts. | Proposal / research. Choose forms of PvP rather than assuming every proposed queue and open-world rule launches together. | [MMO], [Deep] §16 |
| PV06 | Honour ranks, PvP rewards, normalization and territory warfare. | Proposal. How equipment power, item loss, faction allegiance and fair matchmaking interact is unresolved. | [Deep] §16, [MMO] |
| PV07 | Player attacks on settlements, theft, law, guards and protection from griefing. | Proposal / future NPC integration. Proposal D's fixed drain caps and guaranteed town survival are not accepted autonomy rules. | [Town], [NPC proposal], [NPC packet] |

## 9. Companions, Echo and living items

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| CP01 | A companion roster obtainable through rare world, dungeon and gathering discoveries. | Earlier draft. Ordinary helpers and rarer capable/talking companions can differ. Exact odds, especially “one in a million” examples, are not final drop rates. | [Draft] §14 |
| CP02 | Companions can gather, fight, help or offer hints according to their design. | Earlier draft. Active count, commands, solo assistance, role balance, progression and later equipment are open. | [Draft], [Combat] |
| CP03 | Origin, backstory, personality traits and authored reactions that develop through play. | Earlier draft. Store meaningful history; decide change rules, conversation frequency and repeated-line protection. No requirement for paid generative dialogue on every interaction. | [Draft], [Living items] |
| CP04 | Echo as the personal companion, distinct from every normal player's collectible roster. | Earlier draft. Playful, warm and cheeky; never mean, needy or guilt-driven. Adjustable presence and chatter. Its precise owner/game boundary remains to be designed. | [Draft], [Ledger] |
| CP05 | Talking weapons or other living items with a voice and an associated ability or exploration use. | User idea / research development. Examples could include a lantern revealing paths or a staff changing terrain. Content, power and chatter budgets need selection. | [Ledger], [Living items] |
| CP06 | Creature collection, taming, breeding, egg hatching, variants and pet battles. | Research menu. These are additional systems, not automatically included by the rare companion decision. | [Activity], [MMO] |

## 10. Relationships, reputation, guilds and player society

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| SO01 | Recurring characters, remembered actions, return visits and changing relationships. | Current story direction. The outlined small moments provide a basis; complete dialogue, reactions and persistence still need authoring. | [Campaign], [Locks] |
| SO02 | Per-faction ranks: Initiate, Sworn, Enforcer, Champion and Exalted. | Earlier draft. Reputation from active work and slow representation through a tabard; define anti-idle rules and what happens when allegiance changes. | [Draft] §20 |
| SO03 | Reputation benefits such as safer access, shops, mounts and equipment. | Earlier draft. Later proposals use a different renown vocabulary; do not silently replace the earlier ladder. Archive trust must serve the story, not become an unexplained mandatory side grind. | [Draft], [Deep] §19, [Locks] |
| SO04 | Groups and guilds with chat, ranks, permissions, shared storage, identity and group activity. | Proposal / intended social direction. Exact member caps, founding costs and unlock levels remain open; the level-40 hub is where wider guild opportunities should feel rewarding. | [Deep] §§21–22, [Locks] |
| SO05 | Late-game player-founded factions, towns or kingdoms. | Earlier draft ambition. Threshold and requirements are not set; a proposal's “factions at 80” is not an approved level gate. Needs economy, land and NPC integration design. | [Draft] §21, [Town], [NPC proposal] |
| SO06 | Secure trade, mail, friends, party finder and chat channels. | Proposal, partial prototype possibilities. Decide first multiplayer scope and moderation/permissions alongside these tools. | [Full], [Deep] §22 |
| SO07 | Shared quest credit, level sync, mentor support and NPC dungeon allies. | Proposal / research. Exact distances, scaling, queue delays and NPC strength are examples, not fixed balance. | [Deep] §22, [MMO] |
| SO08 | Account-wide mounts, looks, collections, banks, exploration and repeat-story skips. | Proposal. Separate what belongs to the player account from character identity, choices and progression. | [Deep] §22 |
| SO09 | Gifts, schedules, support scenes, celebrations, local disputes and town chronicles. | Research / future NPC overlap. Authored story relationships and emergent relationships need a coherent boundary. | [Town], [Activity], [NPC proposal] |

## 11. Economy, shops and trade

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| EC01 | A deliberately valuable economy: restrained income, meaningful purchases and less disposable loot. | Earlier draft direction. Exact income, prices, drop rates, node regeneration and vendor stock require a joined balance pass. | [Draft] §41 |
| EC02 | Gold, upgrade resources and possible separate PvP/event currencies. | Proposal. Current prototype economy uses “shards”; neither the prototype label nor the proposal's seven-currency list is final. | [Economy data], [Deep] §18 |
| EC03 | Vendors, buy/sell values, receipts, item recovery and travelling merchants. | Source present / proposal. Decide whether buyback, limited cash, restocking and rare stock are enjoyable. | [Project], [Economy data], [Town] |
| EC04 | Player markets, commission boards, auction-style sales and direct trade. | Proposal / research. Binding, taxes, posting limits, delivery, currency tradability and market visibility are open. | [Deep] §§17–18, [MMO] |
| EC05 | Regional supply and demand, production chains and caravans. | Proposal / future NPC direction. Transport, escort and raiding could become gameplay. Fixed price formulas and claimed simulated profits are not current validated game balance. | [NPC proposal], [Town] |
| EC06 | Gold sinks from mounts, property, services and optional conveniences. | Proposal. Do not reintroduce combat-gear repair bills. Travel fees, station fees, town contributions and respec costs are individually open. | [Draft], [Deep] §18 |
| EC07 | Shops, workshops and businesses owned by players or NPCs. | Research / long-term town feature. Ownership, income while absent, competition and anti-exploit rules are undecided. | [Town], [Ledger] |
| EC08 | Seasons, reward tracks, weekly chests, monetization and live-service cadence. | Research / proposal. No battle pass, paid power, subscription, real-money trading loop or mandatory weekly schedule has been adopted by this inventory. | [MMO], [Deep] §§14,18,20,23 |

## 12. Building, housing and world interaction

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| BU01 | Build, move, rotate, replace and remove modular structures, with snap and free-placement possibilities. | Earlier ideas / proposal, tree construction source present. Agree ownership, previews, undo, collision and safe edit rules. | [Creation], [Tree code], [Deep] §21 |
| BU02 | Homes, storage, stations, gardens, trophies and decoration. | Research / proposal. Plot sizes, prices, item budgets, utility bonuses and access rules are open. | [MMO], [Deep] §21 |
| BU03 | Buildable World Tree branches and platforms, excluding the elven city interior. | Recorded world direction / prototype source. Floating islands also need playable traversal and building boundaries reviewed. | [Tree], [Islands], [Tree code] |
| BU04 | Plenty of land for later settlements, with possible shared plots and instanced neighborhoods. | Proposal / vision direction. Old map-capacity estimates do not establish current terrain capacity. Choose open-world claims versus instances with player population in mind. | [Deep] §21, [Town] |
| BU05 | Construction-linked settlement growth and protective dome. | Earlier test plan. Its relation to fixed safe towns and late founded factions is unresolved. | [Chunks], [Monster plan], [Draft] |
| BU06 | Siege damage, invasions, repairs and restoration quests. | Candidate gameplay. “Buildings never wear” rules out routine decay, not necessarily authored destruction. Decide whether player homes can ever be attacked before writing upkeep rules. | [Draft], [Monster plan], [NPC proposal] |
| BU07 | Doors, movable objects, destructible obstacles, environmental devices and interactive objectives. | Current interactivity goal / proposal. Determine supported verbs before detailing each quest's implementation. | [Encounters], [Creation] |

## 13. Anima, ecology and the living world

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| WO01 | Anima is primordial; gods master it, while Salarn's tree connects to and circulates existing Anima. | Current lore foundation. It is not a substance invented by the tree, and older personal-learning uses of “Anima” do not define fantasy combat rules. | [Locks], [Timeline] |
| WO02 | Roots, veins, vines, ley lines, islands and waterfalls distribute Anima through land and water. | Current world direction. Low exposure can amplify traits; extreme exposure can permanently alter biology. Flow intensity and control are distinct. | [Locks], [Timeline], [Tree], [Islands] |
| WO03 | Blockages can back up through earlier junctions and leak into environments. | Current lore basis / quest opportunity. Clearing them prevents further abnormal exposure; it does not erase transformations already made. | [Locks], [Timeline] |
| WO04 | Different causes of blockage, repairs spanning a whole line, changed creatures and dangerous concentrated regions. | Agreed world ideas / working content. Exact repair interactions, visual language, hazards and encounters remain to be designed. | [Locks], [Encounters] |
| WO05 | Ancient gateways tap richer dimensions before the tree; overload or broken containment creates tears and escaping Anima. | Current history basis. Do not power that era retroactively with the later tree circulation network. Current portal gameplay and access rules remain separate choices. | [Timeline], [Locks] |
| WO06 | Day/night behavior, weather, migration, habitat and escalating creature danger. | Research / monster plan / future simulation. Prototype behavior and proposals do not prove an integrated ecology. | [Monster plan], [Activity], [NPC goal] |
| WO07 | Roaming bosses, tracks, sounds, nests and creatures interacting with terrain or each other. | Earlier encounter direction / research. Exact respawn timers in the old ring plan are suggestions. Avoid forcing a complete survival simulation onto the player. | [Monster plan], [Draft] |
| WO08 | Other worlds, dimensions, gods and alien civilizations remain within the creative scope. | Current vision. This does not require unlimited travel at level one; destinations and travel systems can have their own conditions. | [Locks], [Timeline] |

## 14. Future autonomous NPCs and settlements

**Tyler explicitly confirmed that the separate simulation is intended for future autonomous NPCs in the game.** It is part of this inventory, not an unrelated project. It is also not integrated or finished just because source exists.

The current WIP packet says normal people runs remain blocked while the replacement individual mind is incomplete. It preserves earlier tests of rejected decision policies as historical evidence. The inventory does not certify those old policies or the proposal's performance, growth or population claims.

| ID | Future system | Intended behavior and current boundary | Sources |
| --- | --- | --- | --- |
| NP01 | Individual perception and private memory. | An NPC knows what they experienced, inferred or learned, rather than reading the complete world state. Keep belief distinct from truth. | [NPC goal], [NPC packet] |
| NP02 | Connected individual mind. | Body condition, feelings, habits, relationships, beliefs, attention and memory should influence a person's own decisions. The production mind remains unfinished. | [NPC goal], [NPC status] |
| NP03 | Learning, discovery and knowledge transfer. | Trial and error, observation and social learning; knowledge can be incomplete, mistaken, transmitted or lost. Do not hardcode outcomes such as bereavement always creating a healer. | [NPC goal], [NPC packet] |
| NP04 | Physical work, movement, materials, food, sleep and resources. | Actions should cost actual time and resources and have consequences. No adopted fixed daily work allowance or mandatory water-first choice policy. These NPC requirements do not impose hunger, thirst or stamina bars on the player. | [NPC packet], [NPC status] |
| NP05 | Independent jobs, trade and invention. | People may choose to gather, make, trade, cooperate or travel. Proposal D's utility scores and timetables are candidate/historical designs, not the final free-will standard. | [NPC goal], [NPC proposal] |
| NP06 | Relationships, families, migration and settlement formation. | Long-term ambition includes communities developing through individual lives and choices. No guaranteed population trajectory, technology deadline or mandatory social outcome is established. | [NPC goal], [NPC proposal] |
| NP07 | Memory of player actions and town history. | Meaningful help, harm, deals and events could affect relationships and stories. Agree how authored quest facts and simulation memories share evidence. | [NPC proposal], [Town] |
| NP08 | Population detail, persistence and performance. | Near/far simulation and persistence are engineering choices still to validate. Claimed microsecond costs and 10,000-year ambitions are not evidence of game-ready performance. | [NPC proposal], [NPC goal], [NPC status] |
| NP09 | Integration with authored quests and multiplayer. | Open: protect reliable access to essential information while allowing people agency; define what death, migration, ownership changes and absent-player time can affect. Do not resolve this by quietly abandoning autonomy or allowing a missing NPC to break the campaign. | [NPC goal], [Campaign] |

## 15. Interface, accessibility, saves and multiplayer foundations

| ID | Feature or decision to carry forward | Status and remaining question | Sources |
| --- | --- | --- | --- |
| UI01 | Health/resource/target frames, ability bars, quest tracker, map and inventory panels. | Source present / proposals. A HUD is being developed separately; review the shared content it needs before treating its current layout as final. | [Project], [Deep] §25 |
| UI02 | Character, abilities, skill book, talents, journal, collections, guild, map and group screens. | Proposal / source subset. Each screen depends on systems selected from this inventory; proposed keys are not final controls. | [Deep] §25, [Settings] |
| UI03 | Search, sorting, area loot, material storage, linked items, clear requirements and tooltips. | Research / proposal, some inventory support present. Approve conveniences individually; huge bag capacities and one-click ranges are placeholders. | [Deep] §25, [Project] |
| UI04 | Stuck/repeated-death hints, with one global off switch. | Earlier draft. Define when a hint is helpful and whether it comes from a companion, interface or journal. | [Draft] §22 |
| UI05 | Rebindable controls, camera settings, text/UI scale, subtitles and motion comfort. | Research / source subset. Controller support, hold/toggle options, colour differentiation, audio balance and visibility need a deliberate accessibility pass. | [Settings], [Player combat] |
| UI06 | Photo mode, screenshots, poses, emotes, music and collectible presentation. | Research / photo source present. Agree which social and creative tools belong in the first playable version. | [Project], [Chunks], [Activity] |
| UI07 | Manual/automatic saves, character roster, backups, versioning and recoverable settings. | Source present / settings research. Test persistence of chosen systems; current autoload names do not prove every edge case is safe. | [Project], [Settings] |
| UI08 | Single-player, friends co-op and eventual MMO-scale sharing. | Open scope decision. Proposals assume small friends servers in some places and mass multiplayer in others. Choose initial authority, hosting, persistence and player count before committing housing and PvP rules. | [Full], [Deep] §26, [MMO] |
| UI09 | Server authority, protected transactions, shared-state saves, permissions and anti-cheat. | Proposal / engineering needs if multiplayer is selected. Existing local prototype behavior is not evidence of a working MMO backend. | [Deep] §26, [Full] |
| UI10 | Whole-game feel testing and iteration. | Current development preference: build workable sections, play them, adjust enjoyment, controls, combat, pacing and progression; investigate bugs as part of that work. No playtesting was performed for this inventory. | [Locks] |

## Conflicts to resolve before combining this with the story

| Priority | Conflict | Working treatment in this inventory |
| --- | --- | --- |
| 1 | Prototype behavior versus final design. | Keep source as a reference and possible reuse. It has no veto over Tyler's decisions. |
| 2 | Class/spec progression versus nine use-based prototype skills. | Select the character progression model first. They can coexist, but their responsibilities must be clear. |
| 3 | Action targeting versus MMO lock-on and autoattack. | Compare a small playable sample; do not balance the full game around an unchosen model. |
| 4 | Investigation at 20 paying for a mount versus accepted investigation at 40. | Preserve the level-40 story. Rework mount affordability through another source or prices; do not delay the investigation backwards. |
| 5 | Flight priority versus assorted level gates, stamina and blanket restrictions. | Keep flight and free movement as the earlier directions; review exact unlocks and limits, rather than adopting proposal numbers. |
| 6 | Six/eighteen classes/specs, fourteen professions, cap 200 and large activity schedules. | Present as expansions to choose from. Campaign through 100 does not approve every progression and live-service proposal. |
| 7 | No gear/building wear versus durability, upkeep and repair suggestions. | Retain the corrected earlier no-wear rule, with only the gathering-tool exception. Separate authored destruction from automatic decay. |
| 8 | Automatic skill-tier tools versus owned, wearing tools. | Decide ownership, equipping and wear before defining recipes and inventory requirements. |
| 9 | Older five-race or giant/lizard examples versus seven current playable peoples. | Use current seven-peoples story basis; revisit traits instead of importing obsolete races. |
| 10 | Proposed renown names and faction founding at 80 versus earlier rank ladder and open founding threshold. | Preserve the earlier ladder as the discussion starting point. Founding requirements remain open. |
| 11 | PvP three-item loss versus unspecified safe inventory, consent and persistent housing. | Set risk boundaries before implementing theft, death rewards or town raids. |
| 12 | Repeatable encounters versus permanent world changes and a dead final villain. | Decide instances/replays, reward rules and shared-world chronology explicitly. |
| 13 | Autonomous future NPCs versus Proposal D's imposed schedules and guaranteed society outcomes. | Follow the latest NPC goal and corrective packet. Do not equate passing old tests with the requested autonomy. |
| 14 | Anima as a personal-learning resource or tree-created energy versus current cosmology. | Keep the fantasy Anima rules and personal learning system distinct; the tree circulates primordial Anima. |
| 15 | Open housing and dense settlements versus unknown multiplayer population and simulation cost. | Choose initial sharing scope, land policy and tested capacity before promising plot totals or town populations. |

## Recommended discussion order

Work through these in small groups, with concrete examples. This is the order I recommend, not a new set of approved mechanics.

1. **What controlling a character feels like:** camera, targeting, basic attacks, block/dodge, movement and resource rules.
2. **How the character develops:** classes, weapons, skills, ability unlocks, talents, equipment progression and respec freedom.
3. **What the player does outside fights:** gathering, professions, crafting, fusion, exploration and interacting with the world.
4. **What rewards and danger mean:** loot, bags, economy, mounts, death, PvP consent and item protection.
5. **Who travels and builds with the player:** companions, social play, reputation, guilds, housing and founded factions.
6. **What repeats and persists:** dungeon formats, bosses, events, replay, campaign consequences, saves and multiplayer authority.
7. **How the future NPC world joins the game:** individual autonomy, towns, trade, quest reliability and a measured integration scope.
8. **Combine the selected systems with the accepted campaign:** assign rewards, interactions, traversal requirements and encounter needs; then finalize map requirements and detailed quest scripts.

Tyler wants a playable basis and changes informed by experience. We do not need to settle every cooldown, price or boss phase in conversation before trying it. At the same time, no unchosen research system should become a mandatory quest or map requirement by accident.

## Supporting files and source key

- [Prototype baseline](mechanics-inventory/prototype-baseline.md): what source/data is present, including the current ability list and entries marked for later.
- [Research options appendix](mechanics-inventory/research-options-appendix.md): the larger menu preserved for later decisions.
- [Source coverage](mechanics-inventory/source-coverage.md), [file manifest](mechanics-inventory/source-inventory.csv), [planning headings](mechanics-inventory/planning-source-headings.md) and [missing index paths](mechanics-inventory/missing-indexed-documents.md).

[Draft]: C:/LocalStudio/Docs/claude-ai-docs/2026-10-13_Draft_Lock_Session.md
[Locks]: C:/LocalStudio/Docs/review/2026-10-16-Story-Draft-Locks.md
[Timeline]: C:/LocalStudio/Docs/review/2026-10-16-World-Timeline.md
[Campaign]: C:/LocalStudio/Docs/review/2026-10-16-Whole-Campaign-Quest-Refinement.md
[Encounters]: C:/LocalStudio/Docs/review/2026-10-16-Dungeons-Bosses-and-Local-Work.md
[Side audit]: C:/LocalStudio/Docs/review/2026-10-16-Side-Quest-Refinement-Audit.md
[Finale]: C:/LocalStudio/Docs/review/2026-10-16-Final-Chapter-Eighty-to-One-Hundred.md
[Ending]: C:/LocalStudio/Docs/review/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md
[Deep]: C:/LocalStudio/Docs/claude-ai-docs/Claudes_Deep_Build_levels_1_to_100.md
[Full]: C:/LocalStudio/Docs/claude-ai-docs/Claudes_Full_Build_Proposal_XP_Economy_Arc_End.md
[NPC proposal]: C:/LocalStudio/Docs/claude-ai-docs/Claude_Proposal_D_Free-Will_NPC_Towns.md
[Ledger]: C:/LocalStudio/Docs/anima-hub/ideas/2026-10-11-game-design-ideas-ledger.md
[Creation]: C:/LocalStudio/Docs/anima-hub/ideas/2026-10-11-characters-and-creation.md
[Chunks]: C:/LocalStudio/Docs/anima-hub/ideas/2026-10-12-mechanics-test-chunks.md
[Monster plan]: C:/LocalStudio/Docs/anima-hub/ideas/2026-10-12-monsters-bosses-dome-plan.md
[MMO]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-game-design-1-mmorpg-systems.md
[Craft]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-game-design-2-crafting-bones.md
[Activity]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-game-design-3-always-something-to-do.md
[Town]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-game-design-5-town-trade-world.md
[Living items]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-game-design-6-roadmap-talking-weapons.md
[Movement]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-movement-abilities-gear-rarity.md
[Settings]: C:/LocalStudio/Docs/anima-hub/research/2026-10-11-menus-settings-saves-keybinds.md
[Combat]: C:/LocalStudio/Docs/anima-hub/research/2026-10-12-mmo-combat-feel-and-plan.md
[Tree]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/journal/2026-10-15-world-tree-gameplay.md
[Islands]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/journal/2026-10-16-island-layout-anima-part2.md
[Project]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/project.godot
[Player combat]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/scripts/combat/player_combat.gd
[Abilities]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/abilities/abilities.json
[Skill data]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/skills/adventure_skills.json
[Tools]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/skills/tools.json
[Economy data]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/economy/economy.json
[Tree code]: C:/LocalStudio/GameEngine/immersive-anima-v4.3/scripts/world/tree_construction.gd
[NPC goal]: C:/LocalStudio/LivingWorldSim-herds-wip/MAIN-GOAL.md
[NPC packet]: C:/LocalStudio/LivingWorldSim-herds-wip/research-packet-2026-10-16/00-START-HERE.md
[NPC status]: C:/LocalStudio/LivingWorldSim-herds-wip/research-packet-2026-10-16/WORK-STATUS.md
