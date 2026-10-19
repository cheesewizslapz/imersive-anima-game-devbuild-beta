# Research read-through and implementation gaps — October 16

## What was made

Read all three local documents behind Tyler's two screenshots: the Anime 3D Art Production Research, Anima Visual Production Method, and Production-Ready 3D Asset Build Guide. Compared their proposed process with the current tree/island assets and authorized layout pass. No creature or city work substituted for the island task.

## Wins

The documents cover the major asset families, geometry/material relationships, deformation and timing, export, collision, LOD, provenance and engine review. They correctly separate technical success from Tyler's visual acceptance, and identify the creature-plus-environment benchmark as unproven work. The existing island pipeline already preserves Blender sources, catalogue provenance, wrapper scenes, repeated exports and representative Godot checks.

## Flaws / what is still missing in this project

1. **A visually accepted benchmark and coherent material rules.** Bark/rock photographs, faceted canopy masses and toon characters are not yet a proven shared look. A family-wide style must be demonstrated before propagating it. No completed benchmark has been shown by this research.
2. **Measured runtime budgets and distance treatments.** No adopted frame-time budget, population budget, transparency coverage or reviewed island/vine LOD transitions. Triangle counts and still-image FPS do not settle performance.
3. **A concrete vine physics contract.** This pass should solve gravity-shaped rest geometry, stable rooted endpoints and static structural collision first. Small leaf/tip movement can be visual. Full dynamic ropes, player loads, breakage and collision-following deformation need separate tests; no claim of live rope simulation is justified by a curved mesh.
4. **Terrain-aware anima contact and flow.** Source/destination, receiving slope, local catchment/downhill direction, terrain penetration, fall termination and bright/dark readability need implementation evidence. General water/VFX instructions do not determine those for the newly moved islands.
5. **Traversal at actual scale.** Full routes, recovery after a fall, camera clearance and saved player-platform compatibility after islands move remain. Island rocks are enormous beside a player; connectivity alone does not establish a usable route.
6. **Repeatable acceptance evidence.** Need matched close/gameplay views, an in-motion sequence, several lighting conditions, clean reimport and eventually an exported-game run. Existing tests cover portions, not this complete packet.

Anima's changes to characters, creatures and land are story direction here. No mutation/progression system or new lore outcomes are implemented merely by adding glow to a fall.

## Lessons

Treat the guides as researched procedures awaiting proof. Specify what a simulation must affect before choosing an expensive solver. Judge placement, structural form, material response and motion separately, then together. Keep failure evidence alongside attractive captures.

## Numbers

Three documents read in full; sampled research audit covered five GLBs, not the whole catalogue. Current layout has 31 islands and 30 proposed links. No new visual/performance acceptance percentage follows from reading the guides.

## Honest rating

Research coverage is strong; production validation remains incomplete. Against the current implementation checklist, the accepted benchmark and full motion/performance packet are 0% demonstrated by this read-through, unchanged from the documents' stated status. This is a clearer gap assessment, not an art-quality improvement claim.

## Next

1. Finish Tyler's saved island layout with measured peak clearance and terrain-aware anima destinations.
2. Test organic gravity-shaped vine links and attached growth in Godot, keeping visual movement separate from stable traversal collision.
3. Review matched stills/motion and frame costs; preserve the accepted result as the environment benchmark before expanding its style.
