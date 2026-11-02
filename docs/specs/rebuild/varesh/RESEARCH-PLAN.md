# Varesh: head/neck reconstruction research plan

2026-10-31, revised after actual-head-review-01. Original Varesh preserved. Four saved images inspected; no new render, Blender, Godot, UI session, model inference, installation or download. Only this plan changed. External evidence below was inspected during the preceding research pass, not reopened for this revision.

## 1. What must be resolved before touching the dense head?

### Takeaway

**Withdraw mouth-only repair as the next step. Recommend broader sparse head/neck reconstruction**, conditional on a coherent shape target. Projecting onto the rejected head would preserve its failure.

### Cited Findings

- **Observed now:** [side](evidence/2026-10-31/actual-head-review-01/along_minus_x.png) shows a tall, near-vertical facial surface, rounded crown and indistinct jaw; [front](evidence/2026-10-31/actual-head-review-01/along_plus_y.png) shows broad cheeks surrounding a long downward face; [oblique](evidence/2026-10-31/actual-head-review-01/oblique.png) confirms the domed crown and abrupt head/neck transition; [underside](evidence/2026-10-31/actual-head-review-01/along_minus_z.png) does not resolve a mandibular body or rear hinge separately from the throat. These are surface observations, not connectivity diagnoses.
- **Parent-reported identity:** `SK_Varesh_ClosedBody`, 205,912 vertices / 205,910 faces; not independently counted. Density alone neither proves nor disproves repairability.
- **Artist diagrams inspected:** Julien Kaspar’s free [Retopology Setup](https://studio.blender.org/training/stylized-character-workflow/5e600b96686f440715b09890/) shows separate sculpt/retopology objects, snapping and modifiers. His [Articulation diagram](https://studio.blender.org/training/stylized-character-workflow/5e5feb0f518a0e0ad4f0b7f8/) demonstrates lip/eye support loops, not animal proportions.
- **Anatomy text reopened:** DigiMorph describes substantial lower-jaw bone below/behind the premolars. Its skull imagery was inspected in the earlier manual research, not re-inspected here. Bone structure informs the jaw/cheek relationship but supplies neither skin transitions nor Varesh’s design. [Primary specimen](https://digimorph.geo.utexas.edu/specimens/Crocuta_crocuta/female/).

### Inferences

The defects cross skull, muzzle, jaw and neck attachment; a mouth patch would add detail inside an unresolved structure. Prepare matched annotations for the complete head and adjoining neck transition against the [forest brief](../../../research/2026-10-30-varesh-forest-look-spec.md). Distinguish cheek bridge from mandibular body/rear branch. Neither generated sheet is approved or a blueprint.

### Gaps

No approved multi-view target, inspected topology map or sound attachment boundary is established. Broader reconstruction is the best-supported scope inference, not an approved design or demonstrated solution. The visible body is not thereby accepted.

## 2. What is the minimum practical construction sequence?

### Takeaway

**Proposed, untested:** reconstruct the actual creature’s head and adjoining neck transition as a sparse editable surface. No practice blocks, transplant, blind coordinates or automatic anatomical displacement.

### Cited Findings

- **Current native documentation, text read directly:** [Poly Build](https://docs.blender.org/manual/en/5.2/modeling/meshes/tools/poly_build.html) supports vertex placement and edge-to-quad extrusion. [Shrinkwrap](https://docs.blender.org/manual/en/5.2/modeling/modifiers/deform/shrinkwrap.html) supports vertex-group restriction, projection direction, distance limits and face culling. These are capabilities, not tests on Varesh.
- **Artist construction, text and actual illustrations 20, 21, 23, 24 inspected:** Thomas Roussel’s free [head-detail lesson](https://docs.daz3d.com/public/software/hexagon/2/userguide/modeling_figures/dinosaur/start#creating_the_head_s_details) shows mouth-edge support, recessed/inset surfaces, exposed interior, and outer-jaw topology refinement. It demonstrates connected dinosaur geometry, not dense-sculpt retopology or a functional mammalian hinge. No video was watched.

### Inferences

1. Preserve the original; use a versioned actual-Varesh copy. Identify a candidate neck attachment boundary from topology and matched views. Do not assume the visible head seam is suitable.
2. Resolve skull, forward muzzle, cheek bridge, deep jaw and neck volumes together in the annotated target before detailed mouth construction. Then author connected sparse strips using native extrusion/Poly Build and symmetry. Keep upper-head and lower-jaw forms distinguishable.
3. Default to no projection onto the rejected head. Restrict any snapping/Shrinkwrap to explicitly retained attachment surfaces; exclude corrected contours and interior. Check opposite-surface hits. No global wrap or coordinate recipe can supply missing artistic decisions.
4. Only after coherent volumes pass review, establish lip rims/corner and extend an oral lining inward without projection. Inspect inside with half hidden. Roussel informs this later operation; the flat-patch proof does not establish its anatomical result.
5. Review with the original head hidden and body context visible. Plan compatible neck boundary topology; never bridge sparse borders blindly into dense triangles. Defer attachment until continuity and silhouette pass.

### Gaps

Loop layout, neck boundary, cavity dimensions and hinge location remain unvalidated. Roussel does not settle them. Software capability is supported; operator judgment remains unproven.

## 3. What rejects the next actual-creature result?

### Takeaway

Tyler subsequently released local work again and the parent supplied the matching grey views inspected above. Wireframe and connectivity inspection remain outstanding. Rendering success cannot substitute for anatomy acceptance.

### Cited Findings

The [existing reviewer record](../../../research/2026-10-31-offscreen-blender-review.md) proves observation only. The cited Shrinkwrap documentation warns that inside/outside classification can become unstable near sharp angles.

### Inferences

Reject a thin jaw strip, inflated cheek substitute, swallowed braincase, feline front, upright neck, floating brow, unresolved shutter clearance, sealed mouth groove, collapsed interior, lip intersections, projection onto the opposite surface, or a visible replacement seam. Require consistent jaw depth across views and a readable rear attachment. Later test modest jaw opening before teeth/detail; an attractive closed-mouth still does not prove articulation.

### Gaps

No construction, deformation or engine acceptance is claimed. The immediate deliverable remains the annotated target and topology-applicability decision; construction starts only when those missing decisions are concrete.
