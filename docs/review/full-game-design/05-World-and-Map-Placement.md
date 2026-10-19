# World and map placement

[Open the interactive atlas](Map-Design-Atlas.html). [Overview](Map-Design-Overview.png). These overlays use the existing 8192 metre world with north at negative Z. The installed island plan is authoritative for height and position. The older Atlas scene supplies coarse terrain and relative footprints only; its old island centres are not reused.

| Region | Level window | Existing anchor | Role |
| --- | --- | --- | --- |
| First Hearth Country | [1, 17] | start_human | home, Bartle route, gathering and community |
| Lantern Uplands | [14, 40] | tower_outpost | quarry, watchtower rescue and depot reopening |
| Confluence | [40, 45] | hub | regional city, guild, witnesses and basin expedition |
| Stillwater Reaches | [45, 51] | fish_town | wetlands and submerged homeland, regulated water |
| World Tree Canopy | [51, 60] | world_tree | old city, living canopy and archive |
| Foreign Quarter and Cradle | [60, 65] | sentinel_lair_entrance | human civic struggle, wartime ruins and limited Mother contact |
| East Range Underways | [65, 70] | dwarf_great_gate | mountain capital, engineering archive and deep descent |
| Western Scars | [70, 89] | dragonite_hold | Dragonite homeland, glacial routes and dragon rescue |
| Fire Country | [71, 96] | orc_hold | orc choices, refuge defense and demon rescue |
| Asgard Heights | [74, 90] | asgard_citadel | late city arrival, political authority, storm galleries |
| Broken Seal Basin | [94, 100] | volcano_seal | restraint stations, rehearsals and final battle |

## Complete spatial intent

All 64 surface kilometre cells have a land-use record in [coverage](data/surface_coverage.csv). All 31 islands have named activities, access intent and skill roles in [islands](data/islands.csv). All 30 installed island links and 15 actual waterfall receivers are preserved in that data. The installed links remain untouched. Three separately labeled source-derived tree-feeder proposals are available in the additional atlas layer; they are not installed geometry. Waterfalls carry mixed Anima and water into actual measured receivers; downstream channels must be traced on terrain before claiming which household receives a particular fall.

Every inch used means continuous ecosystems, useful journeys, views, building space and discoveries, not a quest marker every ten metres. Sixty percent of each cell is reserved for breathing room, habitat and travel before detailed dressing. Resource groups follow surveyed biome patches and do not fill every grid centre. Proposed entrances and encounter circles remain candidates until a collision and water survey confirms them. Straight route lines are relationships between destinations, not buildable roads across cliffs. Existing landmark coordinates are retained.

## Vertical layers

Surface paths, underwater routes, cave interiors, tree branches, island tops and aerial transit use separate navigation layers. At every layer transition, provide an arrival platform, visible return and public access alternative. The underwater homeland uses visitor capsules and dry enclosure paths; Fish-folk may use open-water shortcuts. Dwarven interiors are not literal geometry carved from the coarse terrain sample. The elven city protection now follows the revised asymmetric inhabited footprint candidate and its vertical volumes; final survey still governs, and platforms outside inhabited protection remain possible. The existing 250 metre origin keep-free area is preserved.

## Starting peoples and late arrivals

The seven existing start markers represent family homes or lower settlements, not unrestricted first access to each capital. Asgardian characters begin among the lower communities and still earn the full cliff-city arrival later. Their familiarity changes dialogue without spoiling the tour. All origins join the same departure/camp/clash sequence through local travel, then Bartle and Old Crown Ford. The old start_orc marker is geographically separate from the moved hold; retain it as a diaspora roadside origin rather than silently moving the approved hold. User review may choose a new origin later.

## Placement acceptance

Before implementing a candidate: sample live collision height, inspect the slope, verify local water plane, walk the solo approach and escape, check skyline and protected routes, confirm no player-platform conflict, then record final XYZ and an overview screenshot. Existing anchors with stale Y values must be reconciled against live terrain instead of teleporting a marker blindly. The atlas provides design coverage, not those runtime confirmations.

## Superseding settlement scale

The [settlement revision](46-Settlement-Scale-and-Asgard-Revision.md) replaces the rejected small circular service arrangements across the world. Current overview images show larger inhabited districts and distinct street plans.


## Additional drawing-board layers

The atlas has optional tree-feeder curves and settlement footprints. Choose a settlement for its local blockout plan and useful-space key. These candidates preserve installed island XYZ and known landmarks; they are not a claim that every building, entrance or curved growth has passed collision inspection. Tree feeders show plan position only; select one for the complete Godot XYZ route and source datum.

## Screenshot-selected Fish-folk lakes

The source R04 landmark remains provenance. Inhabited city placement, MQ09 and local service access follow the revised P14/P15 and northern P13/P16 anchors in [Chapter 47](47-Fishfolk-Hidden-Lake-Cities.md). Do not build the old southern city pin or old northwestern land candidate.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
