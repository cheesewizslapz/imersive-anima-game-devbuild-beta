# Varesh build plan — 2026-10-31

## Latest owner direction — 2026-11-02

Tyler approved `evidence/2026-11-02/varesh-fullbody-concept-01.png` as the visual direction; use the pictured head, silhouette, ears and plates as the current art target, while retaining canon gameplay and attack-only glow. It is a single generated concept view, not an approved 3D asset or matched blueprint. Aim for practical, game-ready heroic quality a little above WoW rather than cinematic budgets. The 2026-11-02 handoff `CODEX-TO-CLAUDE-2026-11-02.md` contains the newest working instructions and accurate remaining state, including the newer instruction to show actual pictures whenever Tyler asks.

## Update after the 2026-11-02 overnight work

**Status: no acceptable creature yet.** The first newly constructed head lost its features and pinched at the neck. Correctly evaluating the retained face restored its existing details, but its skull, muzzle, jaw and neck still fail visual review. Pose and Elastic brush trials did not produce usable movement. A different anchored face trial moved the nose but created a bridge kink, failed its seam tolerance and was independently rejected. The mouth close-ups do not reliably identify a movable lower jaw or lip corners. See `journal/2026-11-02-codex-varesh-overnight.md`.

**What is now proved mechanically:** the correct-face working copy has a mapped 311-point head/body boundary. On a separate copy of the rejected anchored-face trial, an explicit 311-pair weld kept the checked body positions/edges and the non-seam head geometry, and the saved result reopened as one connected manifold component. This establishes a joining technique for that geometry, not good anatomy, oral function, UVs, animation or in-game quality. The saved working `.blend` files are local-only; the scripts, measurements and images are in the repository.

**Next in order:**
1. Develop a coherent, reference-supported side/front/oblique target for the bridge, full muzzle, cheek and lower jaw. The existing green point is only an ambiguous surface hit; do not call it a jaw hinge or select a moving mouth from it. Do not repeat the rejected nose-only or already exhausted brush, remesh, primitive, lattice or transplant attempts.
   The older head research contains an arithmetic error in a proposed hinge distance; see its dated warning in `docs/research/2026-10-30-varesh-head-research-notes.md`. Do not use its 0.31 m claim as a target.
2. Choose a workable way to build that whole form on the actual creature while retaining body/source backups. A single Laplacian attempt remains under the two-tries rule, but it is held until its mouth region and seam-safe correction are supported; different tools are not evidence of a better result by themselves.
3. Review a matched grey whole-head/body result against the four-view gates and have an independent reviewer check it. Send Tyler pictures only after a real visual improvement. Then establish a functional mouth, surface topology and materials.
4. Rig and animate, integrate with the S76 encounter in Godot, and verify player-controlled movement, attack/readability and performance. A closed mesh, static render or import is not completion.

The 2026-10-31 sequence below is retained as the original plan; this dated update supersedes its statements that the neck boundary is entirely uninspected or that no construction attempt has been made.

## Current finding
The retained actual-creature checkpoint fails before armor or textures: tall vertical facial mass, rounded crown, unclear lower-jaw silhouette, and poor head/neck continuity. Matching side/front/oblique/underside renders establish this on one saved geometry state. A chin/throat surface and lip-like border exist; neither jaw absence nor cavity absence is established. No model improvement is claimed by these inspection renders.

The researcher recommends broader head/neck reconstruction. The coach initially favored inspecting for a local connectivity repair; its final note also treats broader reconstruction as conditional on target geometry and source inspection. Parent recommendation is to plan coherent head/neck shape while performing that inspection first. A mouth-only repair cannot be advertised as resolving the observed whole-head form problems. Neither reviewer has validated replacement geometry.

## Working source and constraints
Use a versioned copy of `evidence/2026-10-31/face-restored-unapproved.blend`, object `SK_Varesh_ClosedBody`, 205,912 vertices / 205,910 faces. Source hash and camera data are in `evidence/2026-10-31/actual-head-review-01/review.json`. Preserve the source, body, four limbs, scale and retained facial-detail reference. Neither the body nor the facial checkpoint is approved art.

Tyler authorizes offscreen work on actual Varesh, no more practice blocks, free only, pictures after meaningful improvement. His latest instruction releases local work again. One Blender process at a time, exit after each batch; no installs, downloads or background process left running. Next Minecraft handoff takes priority when he asks.

## Build sequence
1. **Define the actual head target in body context.** Use the locked forest brief: low carriage, squared skull and forward muzzle, readable cheek bridge, substantial lower jaw, short swept ears, rooted shovel brow and shuttered lens. Prepare mutually consistent side/front/oblique construction landmarks. These are an artist interpretation to be reviewed, not new canon. Do not recycle coordinates from the rejected blockout as a blueprint. The source images currently establish failure, not the desired replacement contours.
2. **Inspect and choose the neck attachment boundary.** Compare source topology and cross-section against the target. Keep original geometry recoverable. A visible surface seam is not automatically a valid boundary. This inspection is still outstanding.
3. **Author a connected sparse head and adjoining neck surface on the actual creature.** Use deliberately placed edge loops and symmetry, retaining body context. Establish skull/muzzle/cheek/jaw volumes together. Avoid global Shrinkwrap onto the rejected head: projection may be used only for explicitly retained attachment surfaces. The technique is supported by the researcher’s inspected artist diagrams; its application here remains untested.
4. **First meaningful image checkpoint:** matched grey side/front/oblique views with body context and a wireframe close-up. The coach checks volumes and the researcher checks construction and reference fidelity. Reject vertical slab face, domed crown, thin jaw, cheek pads, collapsed muzzle or a seam at the neck. Detail cannot hide failure. After one failure diagnose before correction; after a second switch method.
5. **Functional mouth and brow:** after the primary forms pass, construct separate lip rims, continuous corner, internal lining and substantial jaw attachment. Check a modest opening for intersections. Grow the brow from the skull and establish shutter clearance. Teeth, eyes, ears and hide follow coherent structure.
6. **Production:** body silhouette and joints, deformation topology, UVs/baked materials, rig/weights, walk/run/attack/hit/death, then real Godot gameplay-camera review and performance. Test the attack-only tell and existing behavior before replacing the live stand-in. No import or static render counts as this full acceptance.

## What is ready and what remains unresolved
Ready: source identity, repeatable fixed-scale observation, observed failure regions, literature-backed topology method and rejection criteria. Outstanding: consistent replacement contours, inspected attachment boundary and demonstrated construction. These are substantial artistic work, not routine settings. No credible delivery estimate or professional-quality guarantee follows from the successful renderer.

Read [research findings](RESEARCH-PLAN.md) and [coach plan](COACH-PLAN.md) alongside this plan. The original lesson exercise is not the next asset. The immediate next deliverable is the actual-head construction target and topology map, followed by one integrated geometry candidate; no new tool survey is needed.
