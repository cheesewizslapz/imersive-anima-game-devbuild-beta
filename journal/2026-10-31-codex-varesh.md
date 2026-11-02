# Varesh continuation — Codex, 2026-10-31

## Goal
Continue the approved Varesh asset with visual checkpoints and eventual game validation. Tyler is remote, requests pictures and no leftover application windows. Preserve originals, world layout and player saves.

## Sources
Read studio quick context, STATUS, OPEN-QUESTIONS, LESSONS, RESEARCH-INDEX, TASK-MAP, REVIEW-CHECKLIST, NONSTOP-RUN, DECISIONS-DIGEST and relevant DECISION-LOG entries. Read the Varesh handoff, forest-look spec, head plan and critique, guided-sculpt and head-isolation failure records; asset playbook sections 16–18 and MMORPG Asset & Animation Playbook. Applied blender-asset, lookdev-review, research, journal-entry, creative-work-journal and reflect workflows. Mother Sentinel tools are not exposed in this session; direct file/process checks substitute.

## What was made
Branch codex/studio-audit, PR 48. Source-alignment, restricted Shrinkwrap and two plate/cage experiments; final assembled model rejected by Tyler. Scripts and evidence live in `docs/specs/rebuild/varesh/`, with preserved intermediate and failed .blend copies under `evidence/2026-10-31/`. No model was imported into the game. No Blender or Godot processes were found at start or final check.

## Wins
Surface projection recovered eyes, nose and lip detail without modifying the protected body vertices. The second projection removed the first projection's unwanted ear remnant. An independent review judged this a conditional technical intermediate, not a quality creature. Originals remain available. Task-owned background render processes exited after completion.

## Fails
First projection recovered an ear-root crater and failed. Two plate/cage assemblies failed: first had body intersections and flat panels; second had a detached forehead cap, a pinched head/neck transition, thin lower jaw and rounded attached scutes. Tyler explicitly rejected the result as nowhere near finished. The body anatomy and new pieces do not reach the intended art quality. One second-assembly run also stopped on an empty surface query because lattice point coordinates span count-minus-one; that implementation error was diagnosed with a disposable lattice probe before the corrected second render.

## Process
Read Blender's actual Shrinkwrap and Lattice documentation via direct HTTP after the web reader failed. Used separate outputs, completion markers, matching face cameras and a three-reviewer council. The face-recovery result was overemphasized relative to the poor whole-creature outcome. Procedural adjustments were used where skilled anatomy and cohesive sculpting were needed. Do not present small tool successes as meaningful progress toward production art.

## Council
Method/surface seat: conditional recovery, rough eyelids/lip corner and transition remain. Art seat: whole assembly FAIL, 3/10; detached hardware, broken head/neck anatomy, pasted-on plates. Tech/canon seat: retain complete source-projection checkpoint only; no rig/topology/animation/game acceptance. Protection checks were tightened to the specific group, nonmanifold counts made a rejection condition; these code changes were syntax-checked only, not claimed as another visual result. The rejected assembly script is disabled by default.

## Tools and tricks
Background Blender launches with hidden process windows and explicit process IDs; original PLY/.blend sources only read. The face checkpoint retains its Shrinkwrap reference object. No new model, addon or tool was downloaded or installed. Potential alternative model metadata was read only, and no source was selected or adopted.

## Lessons
The source mesh's detailed surface is not evidence of usable anatomy or deformation topology. A closed mesh can still be visually unusable. Surface samples at polygon corners do not prove clearance across the polygon interior. Test lattice coordinate extents instead of assuming a unit box.

## Numbers
Measured second projection: 205,912 vertices, 205,910 faces, 11,488 vertices moved, maximum 0.008341 m, protected movement 0, nonmanifold edges 0. Those counts are not self-intersection or animation tests. Retained .blend about 8.06 MB; failed assembly about 8.13 MB. No engine or GPU measurements. Assembly has 14 added parts and is rejected regardless of counts.

## Untested / open
No accepted grey silhouette, functional jaw, retopology, rig, animation set, forest material, engine integration or play test. Do not continue the failed plate/cage route. Future work needs a demonstrably stronger art method or a reviewed production-quality source; no new download or spend is authorized here. World map, Tree and islands remain unchanged.

## Honest rating
3/10 for the rejected assembly against the written form target (art reviewer); still not a viable production creature. Limited surface recovery is the only retained technical gain. The user's art rejection overrides all intermediate positive labels.
