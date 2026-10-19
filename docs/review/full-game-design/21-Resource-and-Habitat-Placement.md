# Resource and habitat placement

The surface plan now samples the actual 2048-pixel biome-class image, not the colored overview by eye. Each square-kilometre cell records its biome shares. Candidate resource patches use compatible sampled ground and exclude the origin keep-free area and proposed city core. The output is a placement design, not verified slope, collision or water level.

[Biome-backed resource candidates](data/resource_patches.csv), [cell composition and intent](data/surface_coverage.csv), [habitat candidates](data/habitat_plan.csv), [installed islands](data/islands.csv).

Water activities are placed only on sampled river, lake, pool or basin classes. Mining uses rock/scree/summit/tepui classes; managed timber uses wooded classes; forage uses living ground; hunting uses habitat; ordinary relic surveying uses permitted work/ruin approaches. A cell lacking a suitable class does not receive a fake resource merely to fill a checklist. Farming and processing occur at licensed beds and stations. Current material-band coverage reaches ten through the late Fire Country and seal regions.

Three candidates per compatible activity per cell form an inspectable initial list. Final placement should cluster resources along readable local terrain and preserve the sixty-percent quiet/habitat share. Do not spawn them at uniform intervals simply because a survey sampled a grid. Each approved patch later records its final height, footprint, route visibility and screenshot.

## October 18: skill and every-zone audit

The [skills and whole-world plan](Crafting-World-Plan.html) distinguishes the existing 742 patch candidates from finished resource nodes. There are 119 candidates south of Z2300; an empty-looking atlas did not establish an empty gathering plan. Use **Show gathering** in the [interactive atlas](World-Visual-Atlas.html) to see patches at world zoom, then select one for its existing native material identities and proposed collection thresholds.

The earlier statement that coverage reaches band ten applies to the combined catalog, not every activity: Fishing currently stops at band nine and explicit Relic Recovery patches cover only bands one, nine and ten. Required intermediate and expert sources must be reconciled, including quest/commission alternatives, before claiming a complete self-production route. Seeds and rough gems also need reliable ordinary alternatives where required; bonus drops alone do not prove access.

See [regional resource tiers](data/regional_resource_tiers.json), [actual audit](data/crafting_world_audit.json) and [revision plan](data/crafting_world_plan.json). Their proposed gates, optional dungeon additions and coarse anchors are review data. They do not certify node counts, transforms, water depth, collision, boundaries or engine access.

## October 18: natural layout correction

Tyler rejected the visible straight rows and grid. Inspection confirmed that the old sampler selected the first three valid entries from a regular 48-pixel scan inside each survey square. That produced a real placement bias, in addition to the visible square overlay. The atlas no longer draws survey-cell outlines or treats cell centers as habitats. Resource selection now uses the parent region, so it cannot turn the old grid back on.

The [terrain-led revision](data/natural_wilderness_layout.json) proposes uneven groups across those former cell boundaries: mineral-bearing rock and scree, native woodland groves, living ground and wet edges, shoreline fishing, and appropriate wildlife habitats. Actual biome pixels, a coarse height-image slope filter, protected footprints and public-lane exclusions constrain the choices. The 64 survey cells remain diagnostic provenance; they are not a per-square population or resource quota. Original source catalogs remain intact for traceability.

The current proposal resolves 736 gathering candidates and 137 habitat candidates. Six old fishing records assigned to R06/R08 lack compatible water within the newer regional envelopes; they remain searchable and explicitly unresolved, with no valid-placement marker. Reconcile their source/region relationship rather than inserting artificial water or keeping a wrong old pin. The broad footprint of an underwater city does not exclude all surface water ecology, while protected routes and actual occupied structures still require clearance checks.

This rule applies throughout the world: growth, geology, waterways, shelter, erosion, sightlines and settlement purpose determine placement. Roads and paths must fit traversable contours and useful crossings; dwellings follow buildable ground, terraces and local work. Use varied density, quiet stretches and occasional isolated discoveries. Randomly offsetting a grid is not sufficient. Deliberate constructed forms may follow their architecture, but a square survey, ring template or repeated spacing must never define the natural landscape. Existing road geometry remains an optional legacy reference, not an approved final road treatment.

These are revised 2D design candidates. Exact heights, reachable banks, walking routes, actor clearance and collision still require engine fitting; no game implementation or map geography change was performed by this correction.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
