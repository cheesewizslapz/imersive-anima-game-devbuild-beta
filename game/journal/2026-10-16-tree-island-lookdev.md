# Tree and island look development — research and pass 19 repair

## What was made

Repaired the rigid aerial roots shown in Tyler's 22:03 screenshots, with source and recovery metadata in `C:/LocalStudio/Assets/original/props/world_tree_v4/pass19/`. Matched Godot captures are in `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/aerial-before-column.png` and `aerial-after-column.png`.

Latest scope: finish/refine the World Tree and islands, then wait for Tyler's instruction. No new cities or unrelated gameplay implementation. Preserve the saved Atlas layout, the grounded tree and all islands above the terrain peak.

## Wins

- The before camera reproduces the vertical support-post shape. The after camera confirms it is absent at exactly the same view.
- Twenty-five aerial roots now bend, taper and fork. Two obsolete roots previously dropped about 1.7 km to the ground; they now terminate as shorter hanging growth. Eighty-five pod stems curve instead of hanging on rigid rods.
- Pass 19 changed only the installed tree GLB. Island asset data remained unchanged at this checkpoint.

## Reference research and application

These are design inferences for original Immersive Anima art, not a claim to reproduce film assets or their production pipeline.

- [Wētā FX: Pandora in Motion, SIGGRAPH 2023](https://www.wetafx.co.nz/assets/Uploads/PDFs/plantsPaper.pdf) describes plant hierarchies and separates reusable ambient movement from close hero interactions. Application: coherent slow wind plus small independent tip motion; keep rooted bases and structural wood stable. Shader movement is not simulated rope dynamics or Wētā's film solver.
- [Disney Imagineering: Pandora](https://sites.disney.com/waltdisneyimagineering/pandora-the-world-of-avatar/) discusses integrated mountains, greenery, vines, water and a bioluminescent night landscape. Application: compose rock, attached vegetation and flows as one ecology; use selective glow instead of luminous outlines around every rock.
- [Star Wars: Felucia](https://www.starwars.com/databank/felucia) describes large plants and fungi with partial translucency. Application: larger fan/rosette silhouettes, fungal accents and leaf backlighting, with a restricted teal/violet accent palette.
- [John Howe: Into the Wood](https://www.john-howe.com/blog/into-the-wood/) uses ancient woods as a foundation for atmosphere and myth. Application: roots gripping irregular stone, aged trunks and uneven moss growth. The relevant introductory woodland discussion was read; this is not a technical account of the Lord of the Rings film pipeline.
- [Star Wars: Art and Design of Galaxy's Edge](https://www.starwars.com/news/star-wars-galaxys-edge-art-and-design) connects imagined environments to researched geology, history and close/distant views. Application: broader worn rock forms before small surface noise, then verify at player height and from the map. No architecture or city construction is authorized by this reference.

## Flaws

- Island planting uses an ideal spherical cap instead of the generated rock. Some roots can be buried or float. Many tree crowns read as bare twigs at island scale.
- Large tree canopy masses still show faceted caps and repetitive texture. Branch unions and attached foliage need a proper engine review after refinement.
- The island face remains too uniformly bare in places. Small moss/ivy must stay on the face; hanging growth should be distinct tapered vines, not dense suspended moss curtains.
- Godot still reports Jolt/texture allocations at shutdown and a deprecated interpolation call. Runtime capture succeeded, but it is inaccurate to call the entire process error-free.

## Lessons

- Match the camera before and after a repair; otherwise removal can be confused with a viewpoint change.
- Plant against the final mesh, after deformation, rather than the primitive which started it.
- Keep independent random streams for appearance changes so unrelated geometry does not move accidentally.
- A Python variable named `fl` shadowed the foliage scaling helper and broke the first build. Blender exited successfully despite the Python error. Require the generator's final `DONE` marker and inspect stderr.

## Numbers

- Pass 19 tree: 557,928 triangles; far tree: 57,664 triangles.
- Twenty-five repaired aerial roots, maximum new drop about 327 m; two former ground-reaching posts removed. Eighty-five curved pod stems.
- Island base stayed at 847,576 triangles before the new ecology work.
- Engine capture exits 0; known shutdown warnings remain. No usage or whole-map FPS claim is made.

## Honest rating

Tree/island visual target: about **60%**, up roughly **2 percentage points** for removing the obvious post defect. This is local engine evidence, not Tyler's approval. The large canopy and bare island ecology still prevent a finished claim.

## Next

1. Surface-rooted island habitats and fuller curved leaf masses, checked in matched day/night and close views.
2. Replace exposed canopy caps with layered leafy silhouettes; inspect player-height branch contact and the distant crown.
3. Re-run layout, anima contact and representative climbing/building checks after the mesh changes, save the result and wait for Tyler's review.
