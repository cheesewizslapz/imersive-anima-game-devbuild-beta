# Varesh replacement validation gates

**2026-11-02 update:** a 311-pair head/body seam weld has passed protected-coordinate/edge and reopened manifold/component checks on a *rejected* face candidate; see [weld evidence](evidence/2026-11-02/weld-failed-head-01/result.json) and [reopen check](evidence/2026-11-02/weld-failed-head-reopen-01/verification.json). This does not pass the visual, oral, self-intersection, rig or engine gates below. The saved `.blend` is local-only, and the exact proof applies only to the tested geometry. The current build order is in [the updated plan](BUILD-PLAN.md).

2026-10-31. Checks proposed, not rerun. Read [reviewer](review_saved_mesh.py), [inspector](inspect_actual_structure.py) and [plan](RESEARCH-PLAN.md). Only this file changed; no applications/renders launched.

**Recorded baseline:** [structure.json](evidence/2026-10-31/actual-structure-01/structure.json) reports one 205,912-vertex component, 205,910 faces, zero boundary/nonmanifold edges, one enabled Shrinkwrap and matching source hashes. Its 1,298 diagnostic cut edges are not production holes. Recorded runtime: 4.343 seconds; peak process RAM: 732,696,576 bytes, not GPU/whole-PC usage.

**Personally inspected:** [midline](evidence/2026-10-31/actual-structure-01/midline.png) and [inside oblique](evidence/2026-10-31/actual-structure-01/inside_oblique.png). Red section contours follow the outer head/throat with shallow mouth-region indentation; no discernible inward return establishes an oral roof/floor. Shaded facial relief is not interior evidence. Verdict: **no usable midline oral cavity demonstrated**. This uncapped half-shell is not proof of solid volume; off-centre, touching or collapsed interior surfaces remain unresolved. Closed connectivity alone cannot distinguish an inward-folded cavity from a surface groove.

1. **Identity/protection:** Preserve original; record transforms, units, modifiers and base/evaluated counts. Declare replacement/transition/protected regions. Compare protected base coordinates/connectivity through persistent IDs, requiring unchanged stored values. Check evaluated positions separately with preregistered scale-aware tolerance, maximum/RMS errors. Original-file hashes do not prove preservation within an edited copy.

2. **Attachment:** Record ordered boundary loops, winding and explicit correspondence or transition topology. Reject duplicate/missing mappings, crossed bridges, unintended holes and overlapping retained faces. Coincident vertices are not welded. Verify seam incidence; mouth rims must continue into lining, not span the opening.

3. **Topology/intersections:** Check loose/degenerate/duplicate elements, winding, edge incidence, vertex fans and components against declared expectations. Two faces per edge is insufficient. Test triangulated self-intersections and replacement-versus-retained surfaces; confirm broad-phase candidates geometrically. Exempt only intended shared contacts, not all adjacent faces. Review coplanar/near-contact cases; disclose tolerances and unresolved cases.

4. **Visual:** Freeze camera matrices, clipping, lighting, resolution and framing. Current reviewer auto-fits; even fixed center/scale leaves radius-dependent camera/clipping changes. Require cavity-off grey, wireframe, underside and cutaways with traceable lip-to-interior continuity. Reject flat vertical face, dome, undefined jaw, neck seam or collapsed lining. Check later jaw opening. Automation cannot approve anatomy or the unapproved artistic target.

5. **Benchmark/learning:** Record identical fixtures/settings, time, process RAM, failed gates and correction rationale. Coordinator journals results. Parent reports output-path resolution fixed before file opening; not independently rerun here.
