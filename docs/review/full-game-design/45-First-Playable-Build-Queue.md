# First playable build queue

Use this card when queueing the agreed opening with the build chat. The story beats have already been approved. Keep the existing character appearance, HUD and installed world layout. Start the first playable adventure from the family woodland homestead and end after the first safe night at Dena's inn in Old Crown Ford.

## What is ready

The [opening handoff](44-Opening-Adventure-Build-Handoff.md) contains seventeen beats, forty-three dialogue lines, two encounters, seven class starter definitions and twelve stage reward receipts. Its dependencies, actual source hooks, minimal content subset and twenty-four game acceptance cases are linked there. The first user test prioritizes the existing Warrior. Additional classes remain part of the design and need their own executable runner checks.

The [actual-map atlas](Map-Design-Atlas.html) links all 120 main stages and 93 retained side adventures to regional or site anchors across eleven regions. It preserves all 31 installed islands and includes resource and settlement candidates. Those links are the drawing-board map layer. Exact actor, resource, doorway and trigger transforms still require terrain, collision and route fitting.

## Build in this order

1. Preserve the current game and character; create a separate campaign test profile and compatible save version. Prove one real campaign flag survives save and reload.
2. Load the opening item definitions into Inventory/Gear, connect integer-copper rewards and route class abilities through real gameplay. Connect persistent click/Tab targeting and all twelve main action slots.
3. Fit the seven opening site roots onto the real terrain. Place the [three local grave candidates](data/opening_grave_candidates.csv) on safe supported ground outside pursuit and debris. Verify walkable return paths, body/camera clearance, water and the hidden World Tree sightline.
4. Assign the real delivered actor and creature models to the opening roles. Use the approved forest reference and exact dragon/demon visual authority. Record missing production files instead of treating a screenshot or catalog entry as a ready asset.
5. Connect home, camp, clash, Bartle, cargo, two short wagon legs, town introductions and the first inn rest. Use the existing stage IDs, dialogue and receipts. Include the public-bench sample as an optional test; no profession grind gates the story.
6. Run the opening game acceptance cases and record actual results, saves and build evidence. Fix progress blockers, fake HUD-only actions, missing collision, duplicate rewards and failed recovery before the user's first complete session. Tune combat, art and pacing from the resulting playthrough.

## Preserve these decisions

Physical PvE respawn uses the nearest eligible grave at 25% health with items and gear intact. Active advantages clear and existing cooldown deadlines continue. No repair costs or corpse retrieval. Class level drives the overall XP bar. The existing UI is filled with real state. The first camp supplies a non-hunting food route. Bartle's roadside animal is already safe; its later market escape is a separate scene. Family remains alive, keepsakes are optional and no early scene identifies Salarn. First town trees are local giants; the broad World Tree reveal stays later.

The first playable session must be labelled by what actually works: the chosen class and origin, home through first inn rest, supported optional workshop activity and verified save/recovery. The complete level-one-to-one-hundred beta remains a later milestone. [Delivery gates](data/opening_delivery_gates.csv) distinguish design readiness, implementation start, first playable and full beta.

## Timing and next checkpoint

The user's target is to begin the build within the next four to five hours. This is a scheduling target, not a measured completion estimate. The builder's first checkpoint is evidence that one campaign flag, one item reward and one real combat action survive a restart through the existing HUD. Continue the approved sequence from that foundation. Do not replace it with a new story outline or wait for every endgame asset to be polished before proving campaign integration.

The user will queue this work with the build chat. This card does not record a dispatch, an implemented map or a passing game test.

## Final build entry

Use [the finished build card](56-First-Playable-Ready-to-Build.md). The opening design decisions are closed in chapter 55; remaining terrain fitting, asset construction, integration and game tests are build tasks. No complete-campaign beta is implied.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
