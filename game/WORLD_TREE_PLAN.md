# World Tree: player gameplay and water system

Owner direction: Tyler, October 15, 2026. This records intended in-game behavior; it is not a claim that these systems are implemented.

Latest scope, late October 16: work only on finishing and refining the World Tree and islands, then wait for Tyler's instructions. Reference Avatar/Pandora, Lord of the Rings and Star Wars for living ecology, ancient organic forms and otherworldly light. Preserve the approved Atlas positions. No new city construction or unrelated implementation. Research and the matched aerial-root repair are recorded in [the look-development journal](journal/2026-10-16-tree-island-lookdev.md).

## Player rules

- The entire World Tree must be climbable, including all branches and the upper canopy's branches.
- Players must be able to build on the tree, including its branches.
- The elven city is a protected no-build area: players cannot place buildings inside it. This is a player building restriction, not a restriction on developing or editing the city. It does not by itself prohibit visiting or climbing there.
- Latest placement direction, October 16: use Tyler's saved Island Atlas X/Z positions, away from the World Tree. Every island's rock must clear the tallest mountain. Tyler delegates heights and anima destinations for screenshot review. This supersedes the earlier lower/tighter cluster direction.
- Plant the tree directly in the map ground, without a raised display hill. Grade the old v3 plaza naturally around the roots when editing terrain.
- Falling flow is anima entering the land. Anima changes and amplifies existing characteristics of land, animals and people. Select sensible receiving high ground or existing source heads; downstream water/terrain relationships still need development. Do not turn this general story rule into invented character transformations or progression mechanics.
- Use the existing LocalStudio asset catalog as the first source for map textures and materials. Review available terrain, rock, bark, moss, flora and water assets before creating replacements; check scale, tiling and the result in the live engine.

## Implementation requirements

- Structural collision spans the trunk, branches and connecting wood vines. Hold Z near tagged wood or island rock, W/S to climb, A/D to traverse, Space to push off; release Z to let go. Mantling and real-player ascent have automated checks. Full route and animation review remains.
- Give islands usable landing/walking surfaces and reachable routes. Keep geometry, flora, water outlets, collision and any motion aligned when repositioning islands.
- U opens wooden platform placement; Enter places, Page Up rotates, Delete removes an aimed nearby platform, U finishes. Supported branch/island tops are validated for support, overlap and reach. Platforms persist in v5 saves relative to stable tree/island anchors. Protection rejects overlapping volumes, including their edges, but the actual city footprint is intentionally unset while story planning continues.
- Set the city's actual protection boundary from its final layout after story planning. Do not build a new city while Tyler's story is in progress.
- Design island positions and downstream water routes together before final terrain grading. Changes must fit existing rivers, lakes and gameplay areas.
- Review island drift for moving platforms, construction attachment and waterfall alignment before treating the islands as playable.

## Map art direction — Tyler's screenshot review

Treat this as a thousand-year-old living tree originally planted by a god. Give the tree a broad, irregular silhouette with substantial spreading limbs, varied trunk widths and convincing branch unions. Its current straight, pole-like stretches and abrupt caps do not meet that goal.

Moss and more foliage must grow down the floating islands' faces, not stop at a hard grass/rock rim. Blend rock, soil, moss, roots, vines, branches and leaves into a continuous landscape. Preserve some visible rock and usable routes while breaking up bare faces with rooted growth and hanging plants.

October 16 refinement: moss on the island sides must sit close to the rock face and look alive. Avoid dense dangling moss masses. Foliage should be visibly rooted and integrated with the stone.

October 16 additional direction: make both ordinary and anima vines more bountiful and interweave them throughout the tree/island composition. Add long, tapering spirals hanging below the islands, with visibly rooted starts and varied curls. This applies to vines; retain face-attached moss and small rock foliage rather than suspended moss clumps. Fit this into the map art pass after the current gameplay checks. City construction remains on hold until Tyler finishes story planning.

Anima cracks and vines must look organic. Replace rigid zigzags, straight neon strips and cable-like connections with irregular branching veins and curved, tapering growth that follows and emerges from the surfaces. Avoid geometric patches of moss, disconnected white cards, floating foliage sheets and abrupt transitions at branch junctions. Shape, attachment, shading and material scale all need review; more foliage alone will not fix the underlying geometry.

Reference screenshots (October 15, before this repair pass) are in `%USERPROFILE%/OneDrive/Pictures/Screenshots/`:
- `Screenshot 2026-10-15 184613.png`: hard island rim, exposed rock face, angular hanging pieces.
- `Screenshot 2026-10-15 184559.png`: artificial zigzag glow along the island edge.
- `Screenshot 2026-10-15 184631.png`: straight glow strips and disconnected pieces against rock.
- `Screenshot 2026-10-15 184232.png`: upright trunk/cap and flat foliage sheets.
- `Screenshot 2026-10-15 183954.png`: islands too high and spread out; long cable-like spans.
- `Screenshot 2026-10-15 184227.png`: branch unions, hard moss patches and canopy layering to blend.

This is direction for the map editing pass. Review the complete composition in Godot from player height, island faces, branches and the distant map; do not judge completion from a Blender render alone.

## Current verified state and open work

Pass 22 supersedes the art described below: the live tree has a leaf crown, continuous bark/moss blending and rooted branch ferns, with old solid caps/moss wedges removed from the close view. Island habitats use final rock/ledge contact points, larger leaf masses and fuller attached face growth. The approved plan and all placements/heights are unchanged. Representative planting, layout, anima, climbing, platform save/reload and chamber checks pass. [October 17 journal](journal/2026-10-17-tree-island-lookdev.md) records exact counts, images, source paths and remaining limitations. Work is waiting for Tyler's next instruction at this review checkpoint.

Pass 18 is installed in the live v4.3 layout. All 31 saved X/Z positions are preserved, with centre heights from 1596.7 to 2900.1. The exact stored terrain maximum is 1265.5503 (64 regions, 67,108,864 height samples); the lowest actual island rock vertex is about 1517.48. The tree remains grounded at 293.24 with its usable interior and fitted outer roots. The 237 hanging vine bundles remain, with less regular curls, richer flora, brighter island anima accents and subtle glowing leaf tips. Major canopy/branch composition and local plant coverage remain unfinished.

Live-world downward probes find support across the entrance and chamber, and the automated capsule traversal passes. The gameplay pass adds tagged full-height wood collision, a real-player climbing controller and basic wooden platforms. A real player ascends the live trunk with Z/W and uses a climbing animation with weapons stowed. Platform placement on an actual sloping branch passes; a normal isolated save contains it and reconstruction restores walking collision. These are representative checks, not proof of every branch or island access route.

The leaf shader's invalid fragment-stage use of instance data was fixed. Pass 15 removes hanging island foliage curtains and aligns side leaves tangentially to the actual rock surface, with a shallow fold and existing tip sway. Moss remains a surface material, with small rooted leaves over it. The live-world GPU run passed without runtime/shader errors, and pass 16 replaces the brightest straight veins with thinner, smoothed surface growth and fewer tapered tendrils. Foliage remains sparse in places. Engine deprecation/shutdown warnings remain.

Thirty saved inter-island links are rebuilt with catenary rest shapes, lateral variation and intertwined natural/anima strands; no island-to-tree links are generated. These are static structural meshes with visual leaf movement, not live load-bearing rope simulation. Fifteen anima falls terminate on measured receiving terrain, with tapered endings and small drifting motes instead of flat pool cards. All 31 centre landing rays pass at the new positions. The network graph is connected; actual end-to-end player traversal, more natural attachments, broader coverage and downstream effects still need work. Idle drift remains disabled. No new city layout is built.

## Completion checks

1. A player can reach, climb and stand on representative roots, trunk routes, lower branches and the highest branches without falling through geometry.
2. Valid player construction works on tree branches and persists after reload. Placement inside or overlapping the protected city is rejected with a clear reason.
3. Every island preserves the approved saved placement, stays above the highest mountain, has an intentional purpose and a tested access route.
4. Anima flows terminate convincingly on measured land/source heads, with appropriate downstream relationships; none end in empty air or flat suspended contact cards.
5. Close-up live-engine views and representative gameplay confirm the look, collision and acceptable performance.

See [the October 15 journal](journal/2026-10-15-world-tree-gameplay.md) for the initial context and [October 16 journal](journal/2026-10-16-world-tree-hud.md) for the terrain and face-foliage pass. Waterfall islands retain their export elevation independently of trunk placement; tests now check the actual island transform.

## Material source

The current catalogue is **Studio Library**, at `C:/LocalStudio/Catalogue/data/catalogue.db`, with usage instructions in `C:/LocalStudio/Catalogue/README.md`. Garage Catalogue and Creative Atlas are retired predecessors. The library currently has 16,732 records, including 2,880 texture records; the main file of each texture record resolved locally on October 16 using the actual `Assets/THIRDPARTY/` folder. See [map material candidates](MAP_MATERIALS.md). Keep catalogue tags reusable; record project-specific selections here rather than changing library tags to this world.
