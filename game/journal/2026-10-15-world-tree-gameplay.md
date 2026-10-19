# World Tree gameplay direction — October 15, 2026

## What was made

Recorded Tyler's player-facing World Tree requirements in `../WORLD_TREE_PLAN.md`: lower and tighten the floating islands, make them playable map content and the source of all map water; make the whole tree and every branch climbable and buildable, with no player building inside the elven city.

Tyler also emphasized using the existing LocalStudio catalog to texture the map. Catalog review comes before new texture generation or replacement work, with material choices checked in the engine.

Current repair work is in `scripts/world/world_tree_collision.gd`, `scripts/world/world_tree_v4_prop.gd` and `scripts/tests/wt_flora.gd`. This entry distinguishes requested design from working features.

## Wins

- The water source and island layout now have a gameplay purpose to guide the remaining world work.
- The city exception is explicit: it limits player construction, not developer editing or ordinary access.
- The installed tree already contains an interior chamber and tunnel. New collision and an entrance floor produce ground support in live-world probes. The corrected traversal test now walks a capsule into the chamber and finishes grounded at local Z=280.13.
- Fixed a leaf shader error caused by using instance data in the wrong shader stage; the GPU integration run reported no runtime or shader errors during its checks.

## Flaws

- Island repositioning, map water connections, whole-tree climbing and player construction rules are not implemented by this note.
- The current structural collision only covers the lower tree (600-unit cutoff); islands and upper branches still need collision/traversal work.
- The first walking test assumed 60 physics ticks while the game uses 120 and stopped halfway. Correcting it exposed a small lip at the chamber floor; adding a level landing fixed that obstruction. The final automated traversal passes, but player-controlled traversal and the upper tree still need checking.
- Island art and waterfalls still need live-engine review. Exact island spacing/heights and the city boundary remain unset.
- Engine deprecation and shutdown warnings remain; no broad clean-bill-of-health claim.

## Lessons

Test the player's complete route, not only isolated ground hits, and use the game's actual physics rate in timed tests. Keep design requirements separate from implementation claims. Moving a floating landmass also affects its plants, collision, routes, water outlets and player structures.

## Numbers

31 floating islands. Current base/interior collision has 79,518 structural triangles plus a four-triangle entrance floor. Studio Library contains 16,732 records, including 2,880 texture records with local main files verified. No new representative gameplay FPS measurement. The previous handoff's 70–75% tree rating predates these gameplay requirements.

## Honest rating

No defensible new completion percentage yet. This is progress in design clarity and base functionality, but the expanded climbing, building and water goals remain unverified or unimplemented. Do not increase the earlier art rating based on a written plan or floor probes.

## Next

1. Check the repaired entrance with the actual player and review catalogued materials for terrain and root transitions.
2. Lay out the lower, closer islands with access routes and water connections; confirm them in the engine before final terrain grading.
3. Extend climbing/collision and building support over the whole tree, with the elven city protected from player construction.
