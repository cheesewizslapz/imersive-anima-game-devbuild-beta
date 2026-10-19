# First playable ready to build

> DESIGN HANDOFF — implementation remains on Tyler’s hold. Review chapter 57 and release the hold explicitly before dispatch. Current asset versions must be coordinated with their maker; old recorded hashes are provenance, not permission to revert refinements.

Build the approved first adventure: family woodland homestead, departure, forest and camp, dragon/demon clash survival, dawn recovery, Bartle's wagon and three scavengers, cargo, two road legs, Old Crown Ford welcome and first night at Dena's inn. Finish at a saved ordinary town morning with MQ03 available.

## Read first

1. [Opening sequence and dialogue](44-Opening-Adventure-Build-Handoff.md).
2. [Final decisions and edge cases](55-First-Playable-Design-Completion.md), which governs the detailed behavior.
3. [Existing HUD bindings](40-Existing-HUD-Data-Bindings.md), [WoW targeting](39-WoW-Style-Targeting.md) and [recovery](43-Defeat-and-World-Progression.md).

All opening design decisions needed to begin are supplied. Fitting candidate transforms, constructing assets and implementing/testing those contracts are the build work. Preserve current character/model work, the original saves, existing HUD layout and installed tree/island geometry. Current dragon and demon source versions are located in data/opening_build_assets.json with hashes; coordinate their intake with the existing maker rather than rebuilding or overwriting them.

## Implementation order

1. Create a separate campaign test profile using the selected appearance. Add versioned campaign state and a critical atomic save path. Prove one quest fact, one reward and one real combat action survive restart. The existing sixty-second autosave throttle must not drop quest checkpoint saves.
2. Import the minimal item/recipe definitions, exact reward pools and integer-copper adapter. Implement Warrior opening actions through real combat authority and persistent click/Tab/Shift+Tab/focus targeting. Preserve 12 main +12 secondary slots; eliminate demonstration-only success for supported actions.
3. Fit the seven site roots, thirty local markers and three safe graves. Survey water, floors, stairs, body/camera clearance and sightlines. Keep World Tree concealed and the wagon bay safe. No region rings, terrain/tree relocation or compulsory profession/party/mount gate.
4. Implement the seventeen beat events, state-specific dialogue, supplied-food fallback, bounded clash impacts/shelter hold, persistent individual scavenger outcomes, cargo escrow, wagon regroup, welcome and inn rest. Preserve twelve reward receipts and their exact budgets.
5. Integrate the current approved creature designs with the minimum required opening motion, materials, effects/audio and native Ruvashi. Prove the forest look and warnings from the gameplay camera. Track production omissions honestly; no screenshot or attachment marker counts as an executed ability.
6. Export an identified candidate and run the original opening cases plus the closure cases. Deliver a complete home-to-inn playthrough with save/reload/death evidence and a short known-issues list. Certify chosen Warrior/origin first, then additional runners and co-op independently.

## What to report back

At the first integration checkpoint: edited file list, build/source revision, save schema migration, one persisted quest/reward/action result, and blockers. At the first-playable delivery: executable path, content revision, supported class/origin/mode, save location, case results and captures, frame-time/hardware notes and remaining issues. Stop to resolve actual scope/canon conflicts or destructive migrations; routine implementation choices within these contracts need no new design interview.

This is the ready-to-queue design handoff. It does not record a dispatch or certify an already playable beta. Full campaign design remains in the main package; full campaign integration is a later milestone.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->

<!-- TERRAIN_FIT_START -->
## Installed terrain survey

Read [chapter 58](58-Installed-Terrain-Fitting.md) and the [interactive terrain review](Terrain-Fit-Review.html) before using placement coordinates. `data/terrain_fit.json` supplies measured design transforms, replacement resource references and construction requirements. The opening has seven dry sites, six terrain corridors and three grave returns. The world survey retains explicit bridge, stair, lift and layered-interior construction gates. Physics, final navigation and player acceptance remain unverified; game implementation has not been dispatched.
<!-- TERRAIN_FIT_END -->
