# Engineering and playtest acceptance

The current game is a prototype. These are implementation contracts for the proposed design, not claims that the existing scripts already meet them. User approval of this package is followed by implementation instructions; this document alone does not authorize live map or game edits.

## Authority and state

Use stable catalog IDs and versioned definitions. A character save contains overall class/level/XP, active tree and point allocation, seventeen skill levels/XP, inventory item instances, appearance collection, two active companion references, roster, quest stage flags, faction reputation, map discoveries, owned buildings and settings. An item instance stores definition ID, owner, equip level, rarity, tier, affixes, enhancement references, dye/component choices, provenance and transaction version. The world stores terrain/layout version, shared objects, public encounter state and permitted building records. Personal story presentation is separate from shared terrain geometry.

The server validates combat hits, XP grants, recipes, inventory, trade, loot rolls, class-switch fees and building permissions. Clients request actions and render predictions. Every economic mutation has a unique request ID and an atomic commit; retries return the original result. A disconnect between consumption and reward cannot produce duplication or loss. Reward trays retain undelivered items. Roll history records eligibility, selected category, random value and final recipient. A player cannot change their class to retroactively become eligible for a completed roll.

Save on checkpoint completion, quest reward, trade, class switch, building transaction and clean logout. Use a rolling recovery journal and last-known-good snapshot; validate before replacing it. Migration preserves unknown older fields for recovery and never reinterprets an old skill's XP as a different skill silently. Prototype Melee/Ranged/Spellcasting values need an explicit one-time migration preview into the new overall class track or archived historical stats; no duplicate combat tiles remain. Test migration on copies, never the user's only save.

## Navigation and simulation boundaries

Surface, water, caves, tree branches, platforms and islands use separate connected navigation layers. Public transit links are explicit edges with accessible endpoints. Player buildings update local avoidance and support checks without allowing griefing of public routes. Companions must recover from stairs, lifts, water transitions and narrow doors; if a safe reachable owner position exists after ten seconds stuck, a visible regroup recall moves them there outside combat. Never teleport a hostile boss through a wall as a pathfinding fix.

The future autonomous NPC system reads only permitted observations and private memory, not the entire quest database as in-world knowledge. Its external events identify actor, observed cause, place, time and confidence. A civic role can be handed over with an explicit social event; a unique person's history is not cloned to a replacement. Authored campaign actors may commit to a task while still retaining independent goals. Simulation integration requires separate evidence for physical work, learning, social knowledge transfer, migration and family behavior. The separate simulation's reported tests do not demonstrate those systems in this game.

## Content validation

Require unique IDs and valid cross-references; no orphan recipe input, missing actor, impossible prerequisite cycle or reward referencing an unavailable item family. Validate XP monotonicity, probability sums, no negative prices, capped affix stacking, point budgets and all seventeen skill tracks. Each main objective has a solo route without rare side loot. Each dungeon has an entrance, checkpoint and exit; every island has a reviewed public access plan. Check map bounds and preserve installed island XYZ and connections byte-for-byte in source manifests. Coarse terrain height is insufficient for final collision placement.

Lore checks include: an inhabited world predates Salarn; gnome-to-dwarf ancestry predates the tree; the seed circulates existing Anima; fish-folk follow water exposure; orcs can reject cruelty; Dragonites descend from elves; Asgardians chose to travel with Salarn; Mother is a combat guardian essential to the old victory; Ashkarath's final chaos strike forcibly splits Salarn; modern restoration unites him without reverting transformed peoples; Ashkarath fully escapes and dies to the player's final strike. No main-scene or ambient line may reveal the archive truth before sixty unless the player deliberately enters a clearly labeled replay.

## Playable validation sequence

1. Build departure, one small fight, camp, clash escape, Bartle's staged recovery and the first town. Test orientation, controls, camera, readability, reward clarity and recognition of people on return.
2. Build one complete local chain through D01 or a similarly bounded dungeon, a public crafting loop, a home piece and one companion. Check materials, queues, permissions and useful choices before multiplying content.
3. Complete the rescue and road reopening. Measure whether optional work adds pleasure or merely delays the next meaningful event. Keep the rescue continuous once its lead is actionable.
4. Build the forty city and basin job, including all four distinct witnesses and Maren's cooperative introduction. Test if players understand the rockfall's physical cause without assuming every anomaly is the same event.
5. Validate supported underwater access, old/new tree-city layers, archive reveal and Mother's limited answer. Test whether wonder survives the UI and whether each place has an ordinary reason to revisit.
6. Validate one full high-level operation, then both rescues, rehearsal and the final battle. Run every class solo with ordinary C/A gear; rare drops, companions and a second player cannot be required.
7. Test mixed-progress parties, twenty-player presentation and the 100-player shard target separately. Measure frame time, server step latency, bandwidth, memory, save latency and AI navigation under the actual target hardware. No current performance number is promised.

Tyler's feel review asks whether movement feels good, combat gives satisfying decisions, travel has enough interest, local people matter, skill gains open useful work, the city milestones feel earned and the final strike feels like his own power. Record observed behavior as well as comments. A count of quests or a clean JSON file cannot answer these questions.

## Publication gates

Before publication, require a tested end-to-end build, approved source/runtime art pairs, final dialogue and localization coverage, animation and sound completion, accessibility passes, controller/keyboard parity, save recovery and migration, multiplayer synchronization, anti-duplication tests, permission abuse tests, content moderation/reporting tools, performance on named minimum hardware, settings persistence, crash recovery and provenance/licensing records for shipped assets. These are concrete release requirements, not work that has been performed by writing a design package.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
