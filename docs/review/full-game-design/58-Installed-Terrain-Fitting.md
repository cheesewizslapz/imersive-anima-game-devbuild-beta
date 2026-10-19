# Installed terrain fitting — design placement handoff

Revision: `terrain-fit-installed-2026-10-18-v1`.

Use [Terrain-Fit-Review.html](Terrain-Fit-Review.html) for the searchable review and [World-Visual-Atlas.html](World-Visual-Atlas.html) for clickable map positions. This is a completed installed-resource survey with fitted design transforms and explicit construction requirements. It is not completed world construction or game-navigation acceptance.

## Authority and preserved work

`data/terrain_fit.json` overrides matching placement IDs for the survey revision. Read it after the base catalogs; do not replay old placement generators. `surface_fit` gives measured ground, `proposed_finished_floor_y` gives a level building/site floor above the highest footprint sample, and `engineered_floor_fit` gives a floor requiring the stated deck, terrace or sealed chamber. `authored_floor` keeps indoor props on their parent floor/storey. A `layered_structure` or `preserved_landmark` retains a reference position and is not a certified floor.

The 8km geography, regional and settlement outlines, installed terrain, installed water, World Tree and islands are preserved. No game scenes, creature sources, player saves or runtime acceptance files were edited. The family opening, deferred World Tree reveal, Bartle story, existing HUD and death rules remain unchanged. No build chat was dispatched by this survey.

Installed Terrain3D heights already use game-world Y. The older 4m image stores sea-level height and needs a 60m subtraction; **do not subtract 60 from the installed `.res` heights again**. Row zero is north; X/Z origin is -4096 metres. Terrain vertex spacing is 1m. Water surfaces were read from the installed water meshes and rasterized at 4m; tiny shores and final contact still need engine checks.

## Corrections made

- All seven opening sites have measured dry footprints. The inn's old position was below the installed lake surface; it now shares a dry position with its town building record. The trading yard and second wagon bay follow the corrected town approach.
- Six sequential opening corridors and all three opening grave-return corridors pass the conservative heightfield route search. These are ground profiles, not a navmesh. The routes use installed heights, terrain-hole flags, water exclusion, width margin and grade checks; they do not certify structures, vegetation collision or camera clearance.
- Building placement checks use complete rectangular footprints, not only centre samples. Ordinary buildings use local dry relocation within their settlement envelope and avoid overlapping fitted buildings. Difficult mountain sites receive supported floor requirements rather than silently flattening mountains.
- Both Fish-folk cities use their own measured lake elevations. Stilt decks stand above water. Sealed chambers have a floor above the highest bed sample, their authored room height, and at least three metres of water above the roof. Shallow candidate chambers move within the retained city outline. These volumes still need watertight meshes, lock transitions and navigation.
- Cave and mountain rooms preserve their designed room height with eight metres of terrain roof cover. This is a volume reservation, not evidence that the cavern exists. World Tree attachment floors stay separately gated on the installed tree geometry.
- Active resource candidates retain their material and skill identities. Twenty rejected redundant patches consolidate onto fitted sources of the exact same output, skill and minimum level. Their former positions must not spawn nodes or duplicate yields. Every one of the 130 material-source contracts retains a fitted node or its existing public-service method.
- Remaining street, grave and vertical-route exceptions carry measured profiles and explicit bridge, stair, deck or public-lift construction contracts. The straight exception chords are relationship markers, never approved walking paths.

## Coverage and remaining gates

The survey includes 1,098 records, 70 landscape/settlement/district envelopes and 109 route connections. Check the JSON summary for current status counts. It includes the opening, 104 building blocks, 16 dungeon approaches, 30 graves, 736 resource contracts, 137 habitat records, 30 opening objects and retained landmarks. Region, quest and NPC association pins are not all distinct physical spawn points; final local staging follows the parent scene.

Thirty-seven route connections have dry grade-limited terrain corridors. Fifty-five need a built crossing or vertical connection, and seventeen belong to layered interior/stilt/tree circulation. Their required structures are specified, but their final engineering is not declared complete by this survey. Ten layered reference records and the preserved landmark anchors remain separate from certified floors. Do not market those counts as all-world navigability.

Before an opening candidate is playable:

1. Apply the fitted site roots and floor offsets, then place their scene objects consistently. The trail water observation uses a filled vessel; it does not invent a new natural river or resource node.
2. Build foundations and the inn's ground/upstairs circulation; validate doors and actor/camera clearance. Keep the main path and wagon bays clear of collision.
3. Test every opening corridor in both directions with the actual player and wagon. Verify the three grave returns, aggro exclusion, respawn at 25% health, cleared buffs and continuing cooldowns. The report's time estimates use a stated 5m/s assumption, not measured player speed.
4. Inspect the canopy and skyline in gameplay. Terrain alone does not prove the World Tree remains hidden.
5. Check actual physics and navigation, save/reload and the existing release contract. Do not reset the original 24 plus 18 acceptance cases or mistake survey assertions for game tests.

For later cities, first build the bridge/lift/deck and interior connections described in `routes[].construction_contract`, then test the complete route graph. Flight or a bought mount must never be required to recover from death or use an ordinary public connection.

## Reproduction and evidence

- `terrain_export_readonly.gd`: headless read-only Godot resource export, outside the game directories.
- `production/terrain-fit/installed/manifest.json`: hashes of 64 installed terrain regions and 168 installed water meshes.
- `fit_world_terrain.py`: reproducible geometry survey, fitting and construction contracts.
- `review_terrain_fit.py`: independent checks for coverage, dry footprints, datum, opening routes, chamber clearance, overlapping envelopes, retained material sources and unchanged installed inputs.
- `production/terrain-fit/validation.json`: actual survey check results.
- `production/terrain-fit/opening-survey.png`: measured opening map, including original wet placements and corrected positions.

Rerun the export before fitting if installed terrain or water changes. Do not use cached source geometry after a terrain edit. A successful survey check never sets `physics_verified`, `navigation_verified` or player acceptance to true.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
