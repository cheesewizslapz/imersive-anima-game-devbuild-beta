# Varesh: explicit head-to-body boundary weld

**Mechanical test passed on the rejected candidate; the art is still rejected.** The first background run welded the 311 mapped pairs to the original body boundary, verified 183,905 body positions and 367,654 body edges, verified 22,318 non-seam head vertices and 45,099 mapped head edges, and found one connected component, zero nonmanifold edges or vertices, zero inconsistent manifold edges and zero faces below the area check. The evaluated seam correction was at most 0.01068 mm. Both input files stayed unchanged. Reopening the saved local-only evidence file confirmed 206,223 vertices, 206,221 faces, the topology counts above, and zero nearest-position error for the 183,905 body positions. Reopen nearest-position checks do not independently re-prove edge identity; the first run checked body and mapped head edges before saving. See `weld-failed-head-01/result.json` and `weld-failed-head-reopen-01/verification.json`.

This is a successful joining procedure for that saved geometry, not a better-looking Varesh, a functional jaw, a rigged model, or a Godot test. The working `.blend` is ignored by Git and lives on this PC; its original source files remain necessary.

## Why this is needed

The retained correct working head and body are separate open meshes with 311 coincident boundary vertices. The failed Laplacian face trial displaced the head boundary by at most 0.01068 mm. Its art remains rejected. A future head edit needs a seam-safe route, but joining a rejected face does not improve the art or make a usable creature.

The [Blender BMesh operator reference](https://docs.blender.org/api/5.2/bmesh.ops.html) documents `weld_verts`, which merges explicitly mapped source vertices into target vertices; unlike a global merge-by-distance, an explicit map confines the edit to known pairs. The prior neck inspection established and counted the boundary; it did not establish a functional mouth or suitable face.

## Planned bounded proof on the actual failed candidate

On a separate copy of the failed Laplacian working file, evaluate its head and duplicate both head and body into a separate work scene. Map each of the original head's 311 boundary indices to a unique matching original body-boundary coordinate, require that the evaluated head boundary is no more than 0.1 mm from those known body points, and weld only those explicit head-to-body pairs to the body points. This tolerance is a mechanical stop limit for the test, not a claim of invisible or acceptable artwork.

Verify the original files and source objects, all body vertex positions and edges, non-boundary head positions, head/body face counts and mapped head edges; count boundary/nonmanifold edges and connected components. Save only a separate, clearly labeled **failed-art mechanical evidence** file when the checks support it. A welded mesh may still have bad shape, no usable jaw, no rig and no game acceptance. Visual comparison and engine/deformation tests are still required for any future real asset.

Technical preflight requires comparing the failed file's reference and body geometry with the original source before joining, and checking nonmanifold **vertices** as well as edges. The map is rebuilt from the undeformed boundaries, not guessed from the deformed head. The weld keeps the body target vertices, disables centroid and vertex-data averaging, and checks seam winding, face area and one connected component. This does not establish UV/material or animation correctness.
