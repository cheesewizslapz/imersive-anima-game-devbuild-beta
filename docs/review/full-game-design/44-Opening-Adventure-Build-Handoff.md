# Opening adventure build handoff

The first playable adventure runs from the family homestead through camp, the dragon–demon clash, helping Bartle and the first night in Old Crown Ford. It ends in a saved ordinary town morning with the next adventure available. This is the implementation checklist for that milestone; the full campaign remains in the wider package. Review here precedes sending implementation instructions to the build chat.

## What the first session contains

Use the current chosen character and existing HUD. Give control at home, establish the family and departure motive, support optional exploration and a supplied meal, then make the clash an active escape. The roadside encounter teaches targeting and reading an enemy. Cargo recovery and short wagon stages earn a welcome in town. Ketta, Elda and Dena make that welcome practical. The quiet bed closes a complete session with working saves, rewards and recovery.

The first user session prioritizes the current Warrior. All seven class starter definitions are retained; only classes with implemented, tested action runners may be advertised as playable in that build. The entire one-to-one-hundred campaign is not the acceptance scope for this first session. The later escaped market animal, quarry, gathering, waystation rescue and level-forty city retain their saved order.

## Findings in the existing game

Read-only source inspection found a save, inventory, combat and HUD foundation. The inspected save gather method writes an empty quests section and its load route does not restore campaign quest state. Defeat still wakes the character at full health at a waypoint/fallback. The HUD action bridge executes source-tagged game abilities, while other definitions can use a local demonstration path. Its main bar bridge currently covers only ten slots even though the installed interface has twelve. These are concrete integration tasks below, not reasons to redesign the interface.

The [source inspection manifest](data/opening_build_sources.csv) records paths and hashes. Recheck those hooks if the builder changes them. No runtime functionality is established by reading their source.

## Playable sequence

| Beat | Main stage | Player action and completion |
| --- | --- | --- |
| OPEN01 Family morning | MQ01_01 | Speak at breakfast or choose Ready to pack. Optional family conversations remain available; never require exhausting every dialogue branch. |
| OPEN02 Pack for departure | MQ01_01 | Interact with the half-ready pack. Grant the selected class starter kit and common supplies once by receipt. |
| OPEN03 Choose a keepsake | MQ01_01 | Choose the family letter, small tool or token, or explicitly leave them here. All four outcomes satisfy the same non-power decision. |
| OPEN04 Say goodbye and leave | MQ01_01 | Say goodbye or use the brief farewell, then cross the garden gate. Commit the first main stage after the actual crossing. |
| OPEN05 Find a usable camp | MQ01_02 | Inspect both the water and dry shelter markers. Optional discoveries do not block the usable path. |
| OPEN06 Choose the evening meal | MQ01_03 | Set aside supplied food, cook from supplied ingredients, or resolve a local optional food activity. Supplied food always provides a non-hunt route. |
| OPEN07 Settle into camp | MQ01_04 | Use the prepared camp and choose Rest until evening when ready. Allow a quiet moment with firelight and forest sound before the event. |
| OPEN08 Reach shelter during the clash | MQ01_05 | React to readable falling debris, reach solid shelter, and remain safe through the final visible impact. |
| OPEN09 Recover at dawn | MQ01_06 | Inspect the damaged camp and recover the visible personal pack, then take the road. Its inventory is retained ownership, not another starter grant. |
| OPEN10 Meet Bartle | MQ02_01 | Approach the wagon and speak to Bartle while he holds the already-safe frightened animal. |
| OPEN11 Secure the wagon approach | MQ02_02 | Resolve all three members of the local dangerous scavenger group. Use the specified first encounter; defeat or a completed retreat resolves an individual once. |
| OPEN12 Recover marked cargo | MQ02_03 | Recover the three uniquely identified cargo props beside the road. Record each identity in quest escrow, independent of bag capacity. |
| OPEN13 Choose the first load | MQ02_04 | Choose lamp stock, food parcel or workshop fittings first. Bartle acknowledges that choice and all three are loaded. |
| OPEN14 Share the road | MQ02_05 | Complete two short active stretches. Wagon waits at each visible bay, catches up safely after path interruption and never traps a player behind it. |
| OPEN15 Arrive beneath the town trees | MQ02_06 | Enter the trading yard. Frame giant local trees first, then bring in market sounds. Bartle introduces the help he received. |
| OPEN16 Meet Ketta and reach the inn | MQ02_06 | Ketta checks the damaged wheel, Elda hears the useful road account and Bartle directs the player to Dena. Explain the public bench if inspected. |
| OPEN17 Supper and first safe night | MQ02_06 | Share or briefly acknowledge the toast, optionally talk with travelers, then use the bed. Save a safe town morning with the next story hook available. |

Every beat has one authoritative completion event, explicit prerequisites, persistent flags, an autosave boundary and a retry contract in [the machine-readable sequence](data/opening_build_beats.csv). Intermediate home/town beats do not separately award the main stage. The twelve existing stage IDs remain unchanged.

## Actors and dialogue

Resolve the four family role IDs through the selected origin's saved family cast. Do not always instantiate the human parent from an older MQ01 shorthand. Bartle is NPC001, Ketta NPC003, Elda NPC004 and Dena NPC323. Old Tobin belongs to the later Confluence investigation. Keep family affection, curiosity, Bartle's practical concern and the inn's welcome rather than granting an unexplained chosen-one status.

| When | Speaker | Line |
| --- | --- | --- |
| OPEN01 / first | ROLE_BROTHER | How far are you actually going? |
| OPEN01 / first | PLAYER | Far enough to meet people we have only heard about. |
| OPEN01 / first | ROLE_SISTER | Then remember their names. You always forget the best part. |
| OPEN01 / first | ROLE_PARENT_A | Eat before you decide how enormous your adventure is. |
| OPEN01 / first | ROLE_PARENT_B | Find out for yourself. Come home and tell us. |
| OPEN02 / first | ROLE_PARENT_A | You can buy another shirt. Take the food. |
| OPEN02 / repeat | ROLE_BROTHER | The pack is ready. You have checked it three times. |
| OPEN03 / keepsake:letter | ROLE_SISTER | That one folds small. Read it when the road feels too quiet. |
| OPEN03 / keepsake:tool | ROLE_SISTER | Try to bring it back with a better story than a broken handle. |
| OPEN03 / keepsake:token | ROLE_SISTER | Keep it somewhere you will actually find it. |
| OPEN03 / keepsake:none | ROLE_SISTER | Then leave room for something you find yourself. |
| OPEN04 / first | ROLE_PARENT_B | Write when you reach town. |
| OPEN04 / first | PLAYER | I will. And I will come back with stories. |
| OPEN04 / return | ROLE_PARENT_A | Back for something, or back to tell us? Either way, come in. |
| OPEN07 / optional | PLAYER | I wonder how far the road goes. |
| OPEN09 / first | JOURNAL | Two enormous creatures collided above the camp. I reached shelter. I do not know what they were. |
| OPEN10 / first | NPC001 | Easy now. We are both still here. You there—mind the bend. Something is after the spilled food. |
| OPEN10 / first | PLAYER | Is the animal hurt? |
| OPEN10 / first | NPC001 | Frightened. I have it. Clear that approach and I can see to the wagon. |
| OPEN11 / approach_safe | NPC001 | That gives us room. Thank you. The marked loads are close; leave the loose scraps. |
| OPEN12 / cargo:one | NPC001 | That is one. The mark on the side tells me who is waiting for it. |
| OPEN12 / cargo:three | NPC001 | All three. Nothing important left under the wheels, then. |
| OPEN13 / load:lamps | NPC001 | Lamps first. Sensible. Someone is expecting to finish work after sunset. |
| OPEN13 / load:food | NPC001 | Food first. You will get along with the people waiting for that parcel. |
| OPEN13 / load:fittings | NPC001 | Fittings first. Ketta would approve, then tell us we stacked them badly. |
| OPEN14 / leg_a | NPC001 | We will stop at the broad patch ahead. No use rushing a wheel I do not trust. |
| OPEN14 / leg_b | NPC001 | Listen. Hammers. We are close enough for someone else to complain about this wheel. |
| OPEN15 / first | NPC003 | Bartle! Is that wheel leaning, or have you improved the road again? |
| OPEN15 / first | NPC001 | Neither. This is the one who got us moving again. |
| OPEN16 / first | NPC003 | Good work getting the load off it. Leave it here while I look underneath. |
| OPEN16 / first | NPC004 | Tell me where it happened when you have had a breath. We can warn the next cart. |
| OPEN16 / clash:describe | PLAYER | There were two creatures above my camp. Bigger than anything I have seen. They struck each other. |
| OPEN16 / clash:describe | NPC004 | I will write down what you saw. I will not pretend I know what it means. |
| OPEN16 / clash:brief | PLAYER | The road was dangerous. I would rather talk after I have eaten. |
| OPEN16 / clash:brief | NPC004 | Then eat. The warning can start with the bend and the wagon. |
| OPEN16 / bench:inspect | NPC003 | Those benches are for shared work. Make something useful if you like. We do not charge you for a battered sword. |
| OPEN17 / first | NPC323 | Wanted to see the world? You picked a decent place to start. Sit down. |
| OPEN17 / toast | NPC001 | To someone who stopped when they could have kept walking. |
| OPEN17 / toast:accept | PLAYER | To finding the road less lonely than I expected. |
| OPEN17 / bed | NPC323 | There is a bed upstairs. No account to settle tonight; Bartle has explained enough. |
| OPEN17 / rest | JOURNAL | I reached Old Crown Ford. They made room for me. I still cannot explain what happened above the camp. |
| OPEN17 / morning | NPC323 | Morning. There is food left, and Bartle has already started arguing with a basket. |
| OPEN17 / repeat | NPC323 | Welcome back. Your usual corner is free. |

Subtitles and readable text are sufficient for the first session; voice production remains a separate assignment. Offers, optional replies, repeated visits and interruptions must use the saved branch/line cursor, not restart a reward-bearing scene. Brief acknowledgements let the player keep moving.

## Encounter instructions

The clash gives six seconds of warning, then three debris passes over twelve seconds. After the passes, it waits without further damaging debris for the player to reach shelter, then runs the four-second shelter beat. Ground warnings last two seconds, damaging patches have a two-metre footprint, and the safe shelter is within sixteen metres after terrain fitting. Each hit is ten percent maximum health with a 0.75-second repeat-hit interval. Normal movement alone must reach safety. These are first blockout values. Neither manifestation is a damage target; the scene reveals no divine identity or World Tree panorama.

Bartle's fight uses three roadside Ruvashi at authored level three, introduced as one then two. This is an explicit encounter variant, not the catalog's level-ten specimen silently reduced everywhere. Each starts at 89 health before party scaling, deals ten base damage, waits 2.8 seconds between attacks and gives a 0.95-second lunge tell with 1.2 seconds of recovery. A completed retreat below twenty percent health can resolve an individual. Keep the animal safe and keep combat off the road bypass. These ordinary enemies use ordinary loot, not boss guarantees. The [encounter records](data/opening_build_encounters.csv) define retries and attribution.

The player can physically respawn at a safe nearby grave with 25% health, intact gear/items, cleared active advantages and continuing cooldown deadlines. Follow chapter 43; do not let the current full-health waypoint code override it. Keep the failed encounter's reset separate from already completed story facts. A grave must provide a normal way back without a purchased mount or profession shortcut.

## Items and progression

Packing gives one selected class kit: appropriate family-one D/T1 weapon equipment, coat and boots, plus the modest shared supplies in [the seven loadouts](data/opening_build_loadouts.csv). Grant it once to the campaign owner. Preserve the current character appearance and existing saves through a separate named test profile; do not wipe a roster to start the campaign.

The three cargo pieces have separate quest identities and live in escrow, so a full bag cannot block Bartle's recovery. The keepsake is optional personal memory. Recovering the pack at dawn restores access to the already-owned inventory rather than issuing another kit.

The existing MQ01 budget is 774 class XP and 12,000 copper; MQ02 is 2,044 class XP and 16,000 copper. Twelve stage receipts distribute those exact totals. Do not award the aggregate quest XP again. Each final stage retains its existing C-quality family-one equipment choice. Pending equipment survives a full bag; currency and XP entitlements still commit once. Current level bands are pacing targets, so the road is accessible even if main-only XP has not reached the next suggested band.

Load [the opening content subset](data/opening_content_subset.csv) into the actual Inventory/Gear definition paths before granting it. Inventory currently rejects unknown item IDs, regardless of what the HUD displays. Map slot semantics and supported model paths explicitly. The existing Economy service uses placeholder shards; use versioned campaign copper handling, with 100 copper per silver and 100 silver per gold. The new test profile starts with zero campaign copper. Preserve original shard records and original saves instead of silently converting their value.

The optional public-bench sample uses REC_ASSEMBLY_01: two Thaelun and one Veyrite stock produce one Teral assembly kit in eight seconds for fifteen Crafting XP. Supplied starter materials allow trying it without training every gathering skill. An optional permitted timber stand and starter axe can demonstrate Woodcutting. The personal workbench still requires Crafting nine and its actual ingredients; show that requirement instead of pretending it is a level-one recipe. Cancel before craft commitment returns inputs. No crafting objective gates the opening story.

## Existing HUD and saves

Fill existing bars and windows through their current state hooks: health/resource to the player frame, real class XP to set_xp, owned inventory to set_bags, and campaign objectives to set_quests. Use the existing targeting, aura and cooldown displays. Keep the current twelve main and twelve secondary slots, four stance slots and six companion-command slots; six commands do not mean six companions. No locally simulated HUD attack or demo quest action can count as campaign progress.

Persist campaign run ID, character UID, quest and beat flags, origin/keepsake/load choices, cargo identities, scene cursors, encounter resolution, original cooldown deadlines, death recovery, owned item instances, pending reward choices and receipt IDs. Use an atomic save snapshot compatible with the existing inventory/economy records. Loading must restore one consistent revision rather than merging future inventory with earlier quest state. Old saves with an empty quests section stay usable and do not silently start a campaign. Online co-op uses authoritative personal progress; client save rollback cannot mint shared rewards.

## Map and asset blockout

| Site | Existing anchor | Candidate local offset metres |
| --- | --- | --- |
| SITE_OPEN_HOME Family homestead | R01 | [0, 0, 0] |
| SITE_OPEN_TRAIL Covered woodland path | R01 | [55, 0, 45] |
| SITE_OPEN_CAMP First camp | R01 | [120, 0, 100] |
| SITE_OPEN_ROAD Bartle wagon bend | R01 | [260, 0, 210] |
| SITE_OPEN_ESCORT Road between wagon and town | R01 | [355, 0, 285] |
| SITE_OPEN_TOWN Old Crown Ford trading yard | P01 | [0, 0, 0] |
| SITE_OPEN_INN Dena inn and bed | P01 | [55, -1.0, 55] |

These offsets are drawing-board candidates. Survey terrain height, water, slopes, bodies of different sizes and camera clearance before committing the seven roots. Use the installed world as the board and preserve tree/island positions. Place the camp shelter and physical graves on supported reachable surfaces. The opening contains no broad World Tree reveal; the later woodland exit owns that moment.

Forest concept v02 controls foliage coverage, material presence, light and scale. The new dragon follows the user's exact mockup; the demon follows the supplied mask-based redesign. Production model paths are not assigned by guessing. Use [the asset list](data/opening_build_assets.csv) to bind delivered creature work to these roles and record visual review. A temporary labelled model may support an internal mechanics test, but does not pass an exact-reference visual review.

## Build order and acceptance

| Order | Task | Completion condition |
| --- | --- | --- |
| OPEN_TASK01 | Confirm a non-destructive campaign test profile | Old saves still open; campaign start chooses the woodland home rather than the existing garage spawn. |
| OPEN_TASK02 | Add persistent campaign state | Saving after each opening beat and reloading resumes that beat; no empty quest dictionary or repeated grants. |
| OPEN_TASK03A | Load real item definitions and campaign currency | Inventory.item resolves every granted ID, item additions are checked for success, 12,000 copper displays as one gold twenty silver, and no existing shard save is silently revalued. |
| OPEN_TASK03 | Route real class actions and XP | A working display cannot pass if only the UI model takes damage. First user session certifies the existing Warrior; each additional class is tested independently. |
| OPEN_TASK04 | Connect persistent WoW targeting | A clicked hostile stays selected while the camera turns; friendly selection does not attack; Tab cycles eligible targets. |
| OPEN_TASK05 | Fit opening blockout and safe graves | No water/cliff/hostile spawn, reasonable run back, full inventory survives and an unavailable long ability does not prevent a retry. |
| OPEN_TASK06 | Build home, trail and camp interactions | All selected origins cast their four relatives correctly; declining a keepsake and using supplied food still progress. |
| OPEN_TASK07 | Stage clash and dawn | The event is survivable through movement alone, retries retain prior state, and dawn restores access without duplicating the pack. |
| OPEN_TASK08 | Build Bartle road encounter and cargo | No animal escort timer, no generic-material cargo substitution, no required bag slot and no rewards from repeated resolved events. |
| OPEN_TASK09 | Stage town arrival and first inn night | Canopy comes before market sound, both main arcs complete, pending gear remains claimable and loading reaches an ordinary town morning. |
| OPEN_TASK10 | Populate the existing HUD and sample workshop | Final two main slots execute real actions, all tooltips show real requirements, the level-nine personal bench stays locked at Crafting one, and one assembly grants one output/15 Crafting XP. |
| OPEN_TASK11 | Run the opening acceptance session | Only executed passing cases count as verified; the milestone is a playable opening, not the whole-campaign beta. |

[The task dependency graph](data/opening_build_tasks.csv) names current hooks and future integration work. The builder should first prove a persistent quest flag and a real action through the existing HUD, then fit the blockout, connect the sequence and run the acceptance session. This avoids producing a complete-looking quest tracker while the real campaign still has no saved state.

| Case | Test | Expected result |
| --- | --- | --- |
| OPEN_TEST01 | Start a new campaign test with the current character | Homestead start preserves appearance and original saves; no garage campaign opening. |
| OPEN_TEST02 | Select each of the seven origin families | Exactly the corresponding parents, brother and sister appear; no forced human identity. |
| OPEN_TEST03 | Choose each keepsake and then decline on a fresh run | All four branches progress; one or zero non-power keepsake instances are saved. |
| OPEN_TEST04 | Reload immediately after packing and interact again | One selected class kit, not another kit or all seven. Inventory and campaign receipt agree. |
| OPEN_TEST05 | Reach camp with no gathering or profession XP | Supplied food completes preparation; optional discovery or hunt never blocks the clash. |
| OPEN_TEST06 | Walk the clash route without using an ability | Warning, movement corridor and shelter provide a viable route for every body size. |
| OPEN_TEST07 | Die during the clash and reload after recovery | Physical safe grave, 25% health, unchanged possessions, cleared active effects and original cooldown deadlines. |
| OPEN_TEST08 | Turn the camera and move through home, camp and town | World Tree remains concealed; no late-capital reveal. Approved forest reference guides representative views. |
| OPEN_TEST09 | Click, Tab, turn the camera, then attack beyond range | Persistent actual selection; clear range failure; no UI-only damage or automatic unrelated target swap. |
| OPEN_TEST10 | Use an implemented action in main slots 11 and 12 | Both execute through authority rather than the local demonstration path. |
| OPEN_TEST11 | Resolve the roadside group solo in ordinary starting gear | One enemy then two with clear tells; route viable without a companion, rare gear or long cooldown. |
| OPEN_TEST12 | Retry the roadside group after defeating one member | Committed resolution persists and unresolved individuals reset coherently; no repeated first-clear receipt. |
| OPEN_TEST13 | Fill all ordinary bag slots before collecting cargo | All three distinct quest cargo identities enter escrow and continue the quest; nothing is discarded. |
| OPEN_TEST14 | Try the same cargo interaction/event twice | Counter increments only once and remains between zero and three. |
| OPEN_TEST15 | Try every load-order choice in fresh runs | The chosen short response plays, all loads travel and no hidden food punishment occurs. |
| OPEN_TEST16 | Leave and reload during each wagon leg | Wagon returns to its safe leg state without blocking the player or replaying the completed leg. |
| OPEN_TEST17 | Accept equipment with a full bag and reload | Pending choice survives; gold and XP are each granted once; claim completes when space is available. |
| OPEN_TEST18 | Finish both main quests and compare XP | Their stage grants total exactly 774 and 2044; no duplicate whole-quest XP is added. Combat XP stays separate. |
| OPEN_TEST19 | Craft and cancel a Teral assembly at the public bench | Successful commit consumes two Thaelun and one Veyrite stock for one kit and 15 Crafting XP; pre-commit cancellation returns inputs. |
| OPEN_TEST20 | Inspect the personal workbench at Crafting one | Level nine and actual missing inputs are shown; the public bench is usable without owning one. |
| OPEN_TEST21 | Sleep, save, restart and revisit Dena | Ordinary morning loads, first toast does not loop and MQ03 remains the next hook, not a completed quest. |
| OPEN_TEST22 | Interrupt dialogue with a menu, exit and return | Controls/focus recover; branch and reward state remain consistent; subtitles can be read without voice assets. |
| OPEN_TEST23 | Exercise unreadable save, disk failure and backup recovery on disposable test copies | Visible failure or verified backup recovery; no silent fresh campaign, empty quest overwrite or lost item receipt. |
| OPEN_TEST24 | Run a party with different opening progress when co-op is implemented | Credit is personal and opt-in for eligible stages; friends cannot consume each other's keepsake/cargo or overwrite later progress. |

All [twenty-four game acceptance cases](data/opening_build_acceptance.csv) start as not_run. Each executed result needs a build ID, chosen class, reproduction steps and evidence. Structural catalog checks do not change these statuses. Record missing actors, collision faults, fake UI-only effects, lost saves and blocked mandatory steps as release blockers for this milestone. Record balance, animation and aesthetic improvements separately when the adventure remains playable.

## Review and delivery

Review the sequence, forest sample, first encounter and source-asset assignments here. Then send this chapter, its linked records and the agreed package to the build chat. A first playable session passes when the user can finish home through the first inn night, use real combat and rewards, recover from death and resume after restarting. Expand toward forty and then the complete campaign using the retained IDs and playtest findings. No fixed completion date is established until the builder has checked the integration tasks against the current build.

## Final opening design decisions

The [final opening specification](55-First-Playable-Design-Completion.md) resolves interrupted scenes, critical save durability, the shelter wait, wagon recovery, food fallback, exact Warrior behavior and reward menus. Its more specific contracts govern those edge cases. [The build card](56-First-Playable-Ready-to-Build.md) is the single entry for queueing. The original seventeen beats and twelve stage budgets remain unchanged.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
