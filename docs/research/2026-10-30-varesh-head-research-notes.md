=== parts ===
**2026-11-02 arithmetic warning for later builders:** Section C below says the hinge is "0.31 m ... behind the nose tip" but also says it comes from `0.16 × 1.095`, which equals **0.1752 m**, not 0.31 m. The forest look spec separately proposes `0.72 × 0.21 m = 0.1512 m` before any scaling, or approximately 0.1656 m if that same provisional 1.095 factor were applied. These different historical estimates do not establish a real hinge on the current mesh, an approved target, or whether 0.31 was intended as some coordinate. Do not use the 0.31 m statement for modelling; establish the mouth/jaw region and target in matched views. This warning does not change canon or pick a new size.

Short answer: build the Varesh's brow plate, lens, shutter, jaw plates and ears as separate meshes that sit on the sculpt. Do not merge them into it with the 3 mm voxel remesh. All numbers below are untested; the build method in section D is my own reasoning on top of what the pages say.

**A. What the pages say (opened today; quotes from the page text)**

1. Armour gets its own retopo, and the body stays one light mesh.
   - https://www.zbrushcentral.com/t/predator-wip/292180 (antisymmetry): "retopo the armor as separate pieces", and "delete the polys under the armor and other accessories to lighten the poly count".
   - Same thread (system/Jake): "each armor peace separate and then the whole body as one peace so you can keep it light and simple for rigging".
2. A professional armour sequence is: place the shape on the surface, then thicken it, then do a light retopo per piece.
   - https://80.lv/articles/sculpting-character-armor-with-human-face-motifs: "I projected each element onto its target surface without thickness first, and then applied thickness afterward."
   - Same page: "Each element was then assigned separate polygroups." And: "Each piece was then ZRemeshed with relatively low topology."
3. Blender has the same placing tool, Mask Extract. https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/editing/mask.html:
   - Project to Sculpt: "Project the extracted mesh on to the original sculpt object."
   - Extract as Solid: "Adds a Solidify Modifier to the newly created mesh object."
   - Add Boundary Loop: "Creates and extra boundary loop on the edges of the geometry".
   - Mask Slice, Fill Holes: "Fills concave holes with geometry that might have resulted from the Mask Slice operation."
4. Thickness comes from the Solidify modifier. https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/solidify.html:
   - Even Thickness: "Maintain thickness by adjusting for sharp corners."
   - Complex mode: "can handle every geometric situation to guarantee a manifold output geometry".
5. Booleans are only for small, clean meshes. https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/booleans.html:
   - "Only Manifold meshes are guaranteed to give proper results."
   - The Exact solver "has full support for overlapping geometry, but is much slower."
   - Difference: "Cut the source meshes out of the modified mesh."
6. Voxel remesh trades detail for density. https://docs.blender.org/manual/en/latest/modeling/meshes/retopology.html: "Use a low value to get a detailed but dense mesh, or a high value for a light but coarse one."
   - My reasoning: a 3 mm voxel cannot hold a 2 mm bevel or a 4 mm-thick ear blade. A union would round or eat them.
   - A Blender commit about artefacts on sharp edges after voxel remesh turned up in search, but its page returned 403, so I have no quote from it.
7. Separate pieces bake more cleanly. https://marmoset.co/posts/toolbag-baking-tutorial/: bake groups "isolate different elements of your model to prevent errors at intersection points"; and "If you need more control over a specific object or element, separate it into a new group."
8. One counter-view: a single surface. https://www.zbrushcentral.com/t/i-need-some-suggestions-on-retopo/314408 (MichaelMaehring): "the only parts that could be separate pieces would be the horns, but I would include them in the mesh." He gives no reason.
   - I would not follow it here. Canon asks for "Organic armor/flesh separation" (asset_requirements.csv:111), and the jaw, shutter and ears each get their own bone.
9. Readability at distance comes from big shapes, not small bevels. https://kotaku.com/why-the-world-of-warcraft-has-such-bright-cartoony-gra-5935242: "It's nothing but big shapes and bright, bright colours."
10. Pages that blocked me, so nothing is quoted from them:
    - polycount.com (403), with threads on eye sockets and floating parts.
    - The tripo3d guide on plates and flesh bulges (403).
    - The polycount wiki (connection refused).

**B. Bevels and readability at game distance (my maths; the camera is assumed)**

- Assumed camera: 75° vertical field of view at 1080p. Our real camera field of view was not checked.
- At that setting, one pixel is about 2.1 cm at 15 m and about 0.7 cm at 5 m.
- At 15 m the brow plate is about 6-7 px wide. It reads by silhouette and by being darker or lighter than the skin.
- The 2.2 cm lens is about 1 px at 15 m. It reads only by its glow when open, which matches "one tell".
- The spec's 2 mm bevel is about 0.1-0.3 px. It cannot show as shape at any game distance, only as a baked highlight.
- Recommendation for the detailed sculpt: bevel plate edges 4-6 mm (front brow edge 6 mm). The game mesh gets one chamfer segment, or hard edges plus the baked highlight.
- This changes spec 12's "2 mm bevels", so it goes to Tyler as a flag. I have not resolved it.
- Plate thickness: keep 2.5 cm at the brow front and 1.2 cm at the rear, as in the spec. Jaw plates 1.2-1.8 cm. Below 1 cm the edge disappears at 5 m.

**C. Rescaling spec 12 to this base**

- Spec 12 frame: nose tip at y 0.575, head length 0.21 m, plate top at z 0.555, hinge at z 0.40.
- This base: nose about y 0.68, head about y 0.45-0.68 (0.23 m), skull top about z 0.75.
- So y shifts by about +0.105 and z by about +0.20, with a scale of about 1.095. The base is taller overall: shoulder 0.73 m against the 0.60 m target.
- Do not trust these estimates. A script should measure the real nose tip, occiput, tooth row or mouth corner and skull top on the base. Then map each landmark:
  - y_base = y_nose − (0.575 − y_spec) × s
  - z_base = z_toothrow + (z_spec − 0.40) × s
  - s = L_base / 0.21
- Scaled values at s about 1.095:
  - plate front half-width 0.074, rear half-width 0.049
  - cheek flesh width about 0.170
  - lens about 2.4 cm
  - eye slits about 1.75 × 0.55 cm at x about 0.057
  - ears 7.7-8.8 cm
  - hinge about 0.31 m (scaled 0.16 × 1.095) behind the nose tip, at tooth-row height
- Decision for Tyler: scale all sizes by s, or keep the spec's absolute sizes. Keeping them makes the plate and eyes smaller relative to the big hyena head, which reads more menacing, but the head itself stays big, which the spec links to "cute".
- Plate thickness and bevel do not scale; they are readability minimums.

**D. Method for Varesh (fits the proven tools; untested on this mesh)**

0. Make a checkpoint copy (object copy, not undo) before each step. Each part counts as attempt 1 of 2 under the two-tries rule.

1. **Measure and rescale.** Run the script from section C and print the landmark table. The cheek bulk and the dome flattening must be finished first, because the plate undersides copy the skin under them.

2. **Brow plate: underside.**
   - Write a mask for the scaled V-shaped outline: front half-width 0.074, rear 0.049, front edge at spec y 0.50 mapped.
   - Use a smooth falloff of about 5 mm on the mask edge (LESSONS: hard weight edges make ledges).
   - Run Mask Extract with Project to Sculpt on, Add Boundary Loop on, Smooth Iterations 2, and Extract as Solid off.
   - Result: a zero-thickness shell that fits the skull exactly.
   - Untested whether `sculpt` / `mesh.paint_mask_extract` runs through the safe-mode link. Fallback: Mask Slice with "Slice to New Object" on a duplicate of the head.

3. **Brow plate: hard top.** Do this in a headless run with full Python (export the shell as PLY, re-import it; PLY import in the live session is untested).
   - Solidify outward, Complex mode, Even Thickness on: 2.5 cm at the front fading to 1.2 cm at the rear, using a vertex-group thickness factor.
   - Flatten the top vertices onto one plane tilted 10° nose-down. That turns the top flat instead of following the skin, as spec 12 requires.
   - Drop the midline of the front edge 1.0-1.5 cm (scaled) for the downward V.
   - Let the front overhang 1.5-2.0 cm past the skin.
   - Bevel modifier, 4-6 mm, 2 segments, angle limit 30°.
   - Then cut the lens notch: Exact boolean Difference with a 2.6 cm cylinder tilted 20° down, at the scaled lens position. It is safe because the plate is a small closed mesh. Never run a boolean on the 211k body.

4. **Seat the plate** so it does not float.
   - Hide or delete the body faces under the plate (ZBrushCentral). For the sculpt render, a thin ring mask around the outline plus a masked INFLATE of +2-3 mm gives a flesh collar.
   - Keep the plate as its own object: no voxel union.

5. **Eye sockets: sculpt, not boolean.**
   - For each slit (scaled 1.75 × 0.55 cm, front end tilted 10-15° down, facing 30° outward), write a soft elliptical mask about 1.5× the slit size with a smooth falloff.
   - Run a masked INFLATE filter with negative strength, repeated until the socket sits 1-1.5 cm under the plate edge.
   - Then add the slit eye: a small, flattened half-capsule as a separate object, dark and glossy, at the socket surface.

6. **Lens and shutter: three separate objects.**
   - Lens: a 24-sided disc, about 2.4 cm across and 8 mm deep. Set it 3-4 mm back inside the notch. Give it its own emissive material slot, which matches the brief's separate emissive mask.
   - Shutter: two half-disc lids, 3 mm thick, matching the plate's material, with a 1 mm gap. Hinge them at the top and bottom edges of the notch, closed at rest.
   - Parent both lids to the `lens lid` bone (rig in brief section 7).
   - Game mesh: about 100 triangles for the lens, about 60 per lid.

7. **Jaw plates: two parts per side, split at the hinge.**
   - Upper cheek plate: covers the masseter and stays with the head bone. Lower mandible plate: runs from the hinge to the carnassial area and goes with the jaw bone.
   - Leave a 4-5 mm gap around the hinge (scaled hinge position from step 1) so the 80° gape clears.
   - Run the lower plate's bottom edge along the 7°-down mouth line, level or hooking down at the chin, never rising.
   - Build them like steps 2-3: masked extract with Project to Sculpt, solidify 1.2-1.8 cm, flatten the outer face into 2-3 flat planes (square masses), bevel 4-6 mm.
   - Mirror left to right in the headless run.
   - Do the cheek bulk (masked INFLATE to about 0.170 m flesh width) before extracting.

8. **Blade ears: separate meshes, built headless.**
   - A tapered blade, scaled 7.7-8.8 cm long, at most 1.6 cm wide, 4 mm thick, 2 mm tip radius, about 60-100 triangles in the game mesh.
   - Sink the root 1 cm into the skull at scaled spec (y 0.40, x ±0.045, z 0.535).
   - Angle each 15-25° off the head axis with at most 10° of lift.
   - Never voxel-union them: 4 mm is barely more than one 3 mm voxel, so the blade would be eaten. Each gets an ear bone.
   - Add a masked +2 mm INFLATE collar at the root.

9. **Game mesh retopo.**
   - Body 9-12k triangles. Remove body faces hidden under the plates.
   - Separate parts add about 1.5-2k: brow 300-500, four jaw plates at 150-250 each, ears, lens and lids about 350.
   - Plates get one chamfer segment on the silhouette edges only, plus a bake.
   - Bake each plate in its own bake group (Marmoset) so it does not leak dark shading onto the skin.

10. **Review before Tyler sees it.**
    - Silhouettes at 64 px from the front, side, 3/4 and top.
    - Head-drop pose at 2 m: the lens is visible and the eyes stay in shadow.
    - A view at 15 m.
    - Jaw at 80°: the plates do not clip.
    - Spec 12 (d) checks, the review checklist and the council.

**E. Flags for Tyler (open questions, not resolved here)**

1. The spec's 2 mm bevels are too small to show in game. I recommend 4-6 mm.
2. Spec 12's coordinates do not match this base: about +0.105 in y, about +0.20 in z, and a head 0.23 m long instead of 0.21 m. He needs to choose between scaling every size by about 1.095 and keeping the absolute sizes.
3. The base is still taller than the target: shoulder 0.73 m against 0.60 m.
4. Two tool steps are unverified through the safe-mode link: Mask Extract and PLY import.

No repo files were edited and the live Blender was not touched.

=== menace ===
Varesh head (direction A "Brand-Jaw"): what makes a canine or hyena head read as menacing, turned into measurable targets on the cleaned sculpt base

Nothing here was run in Blender or measured on the mesh. Every number below is a target to check after the next sculpt pass. I edited no repo files.

## 0. Sources (pages opened this pass, short quotes)

- https://en.wikipedia.org/wiki/Spotted_hyena: "The head is wide and flat with a blunt muzzle and broad rhinarium." Also "one of the most powerfully built skulls among the Carnivora", "large jaw muscles", "ears ... rounded rather than pointed", "strong and well-developed neck and forequarters". In an assertive attack, "the head is held high with the ears cocked".
- https://en.wikipedia.org/wiki/Hyena: skulls are "much larger and heavier, with shorter facial portions". Also "necks are thick and short", "backs slope noticeably downward towards their rumps".
- https://en.wikipedia.org/wiki/Dhole: "wide and massive skull with a well-developed sagittal crest". Also "masseter muscles are highly developed compared to other canid species" and "convex rather than concave in profile".
- https://en.wikipedia.org/wiki/Sagittal_crest: it "serves primarily for attachment of the temporalis muscle". Its presence "indicates that there are exceptionally strong jaw muscles".
- https://en.wikipedia.org/wiki/Masseter_muscle: it arises "from the anterior two-thirds of the inferior border of the zygomatic arch" and is inserted "into the angle of the mandible". It is "the most superficial and one of the strongest".
- https://en.wikipedia.org/wiki/Zygomatic_arch: "the lower border and medial surface give origin to the masseter".
- https://en.wikipedia.org/wiki/Baby_schema: the cute cues include "large skull, small face", "a higher forehead", "bigger eyes", "chubby cheeks" and "a rounder face". Also, "the faces of ... dogs ... can be made to appear cuter".
- https://en.wikipedia.org/wiki/Neoteny: dogs were bred for "short snouts and wide-set eyes". Domesticated traits include "rounded forehead, large ears, and shortened muzzle".
- https://en.wikipedia.org/wiki/Domestication_syndrome: "floppy ears", "a shorter muzzle", "smaller jaws". Also "A dog's cranium is 15% smaller than an equally heavy wolf's".
- https://en.wikipedia.org/wiki/Wolf_communication (posture table):
  - Threat: head "Held high", ears "Erect and forward", lips "Horizontal contraction" ("agonistic pucker"), eyes "Direct stare", hair "Erect (bristled)".
  - Fearful: head "Lowered", ears "Flattened and turned down to side", lips "Horizontal retraction" ("submissive grin"), eyes "Closed to slits".
- https://en.wikipedia.org/wiki/Dog_communication: "Ears pulled back flat against the head, teeth not bared – signals submission". Also "Direct eye-to-eye stare – a threat".
- https://en.wikipedia.org/wiki/Cat_behavior: stalking "with their head low to the ground", "extremely tense before springing". Pinned ears go with defence: "their ears pin flat to their heads or turn back".
- Valve, "Illustrative Rendering in Team Fortress 2" (NPAR 2007), https://cdn.akamai.steamstatic.com/apps/valve/2007/NPAR07_IllustrativeRenderingInTeamFortress2.pdf: players must "identify other players very quickly at a variety of distances". Reading a character "even with no internal detail was used to validate the character design".
- https://blogs.ulster.ac.uk/scottmoore/?p=2002: "sharp, triangular shape language". Also "wrapped the skin tightly around the body to emphasise the underlying exaggerated structure".
- Could not open:
  - PMC6097630 (reCAPTCHA wall, and Europe PMC gave 403). The brow-V quote in spec 12 comes from the earlier pass and was not re-checked today.
  - The Creative Bloq "fearsome creatures" page (truncated).
  - Search summaries are not counted.

## 1. A key finding that changes spec 12

Real canid signals partly contradict the "lowered head, swept-back ears, slit eyes, long mouth" recipe. In wolves and dogs:
- a lowered head, flattened ears turned to the side, eyes "closed to slits" and lip corners drawn back are FEAR or SUBMISSION signals;
- threat is the head high, ears erect and forward, a direct stare, an "agonistic pucker" (lip corner pushed forward and short) and bristled hair.

Canon still requires "the leader lowers its head". The low head has to read as a cat-style stalk (tension), not as a cringe. Measurable consequences:

- **Ears.** Spec: 15-25° off axis, at most 10° lift.
  - Raise the lift to 10-20°, and never let the ears go below the skull-top plane.
  - Keep the splay 20° or less from the midline seen from above. No downward or sideways droop.
  - Rig the ears to cock forward 20-30° during the tell. That is the documented wolf threat cue.
  - Swept-back blades at rest are fine as a stylised shape. Flat, drooping blades read as fearful.
- **Eyes.** Spec slits of 1.6 × 0.5 cm stay. The menace comes from the brow shadow over an open eye aimed forward, not from a squint.
  - Keep the eye opening's height at least 0.4 of its length.
  - Keep the facing angle at 30° or less (spec). A forward stare is the threat cue.
- **Mouth corner.** Spec puts the corner far back (y 0.455, about 0.57 L from the nose).
  - A long, drawn-back line is the wolf's "submissive grin".
  - Keep the bony gape long, so the 80° jaw still works.
  - Model the visible closed-mouth corner as a short, bunched fold with a 3-5 mm droop below the 7° line, so it reads as a pucker, not a grin. INFERRED from the wolf table.
  - This conflicts with spec 12's "far-back corner".
- **Head-drop tell.** The head drops about 25° (spec, for the lens) while the withers and hackles rise and the neck stays tense. The body must not lower with it, because a body that is "crouched, low" with sleeked hair is the fearful posture.

## 2. Rescaling spec 12 to this base (needs measuring first)

Spec 12 frame: nose tip at y 0.575, head L = 0.21, occiput at y 0.365, hinge at z 0.40, brow top at z 0.555. The block-out had a 0.60 m shoulder.

This base: nose at about y 0.68, head about y 0.45-0.68 (so about 0.23 m), skull top at about z 0.75, shoulder 0.73 m. Offsets are roughly +0.105 in y and +0.2 in z, with a scale of about 1.1, so none of the spec's absolute coordinates can be used directly.

Measure three landmarks on the mesh: nose tip N, occiput O and jaw hinge H. Then:
- s = (y_N − y_O) / 0.21
- y = y_N − (0.575 − y_spec) · s
- x = x_spec · s
- z = z_H + (z_spec − 0.40) · s

Head-size flag:
- 0.23 m on a 1.10 m body is a ratio of 0.21. The spec's ratio is 0.1875, so the head is about 12% too large relative to the body. A "large skull" is a baby-schema cue.
- Target head length 0.20-0.21 m. Remove the length from the cranium (move the occiput forward), not from the muzzle, because a "shorter muzzle" is the domestic-dog cue.
- If the shoulder is later cut from 0.73 m to 0.60 m, check the ratio again.

## 3. Measurable menace targets (ratios relative to head length L)

1. **Width order, top view.** The cheeks (masseter) are the widest point.
   - Flesh width 0.74 L (spec 0.155/0.21), placed at 0.60-0.69 L behind the nose tip.
   - Muzzle tip width 0.37 L, so the cheek-to-tip ratio is at least 2:1.
   - Braincase width at the back of the brow plate 0.58 L or less.
   - The top-view outline is a wedge that narrows both forward and back. Currently, a dog skull's temples are as wide as or wider than its cheeks. That has to be inverted.
2. **Width over depth.** At least 0.9 (spec 0.97), measured at the cheek station from the brow top to the chin under the hinge.
3. **Cranium dome.** Over the chord from the back of the brow plate to the occiput:
   - the crown rises no more than 0.05 L (about 1 cm), which is the sagittal ridge only (0.6-1.0 cm high, 0.5-1 cm wide);
   - the top cross-section is flat (superellipse exponent about 3).
   - Measure the base's current rise. A domed dog skull probably runs at 0.10-0.15 L (INFERRED, check it).
4. **Profile stop.** Forehead line to muzzle-top line at 165° or more, nearly straight and convex.
   - The only break is the brow plate's hard 1.5-2 cm overhang, never a rounded forehead step. A "higher forehead" is cute; a "rounded forehead" is the domestic trait.
5. **Brow over eye.**
   - Plate overhang at least 3× the eye-opening height: 1.5-2.0 cm against 0.5 cm.
   - Eyes sunk 1-1.5 cm.
   - Check: with the key light at 30° elevation or higher, the whole eye slit sits in the plate's shadow.
   - Eye length 1/8 of head width or less (1.6/15.5 = 0.10, passes).
   - The front of the plate dips into a downward V 1.0-1.5 cm deep, with an angle at the centre under 180°.
6. **Muzzle tip.**
   - Square end: a front-view cross-section with corner radius 5 mm or less, exponent at least 3.
   - Depth at the tip 0.33 L, at the stop 0.43 L.
   - Muzzle length at least 0.40 L. Do not shorten it.
7. **Nose pad.**
   - A flat, squared plate standing 3 mm or less proud, width 0.060 × s or less (0.77 of tip width at most), corners of 2-3 mm.
   - The hyena's "broad rhinarium" is real, but on the base it is a soft rounded bulb that reads as a dog. Cut the bulb, keep the width, harden the corners.
8. **Jaw and lip line.**
   - The mouth line slopes 7° down toward the back (spec).
   - The chin line is level or hooks slightly down, never rising.
   - The lower jaw is 0.24 L deep at the hinge, 0.20 L under the carnassial and 0.10 L at the chin.
   - The upper lip overhangs by 0.5 cm and droops at the corner (see section 1).
9. **Masseter.**
   - A planar, box-like bulk from under the zygomatic line (eye height) down to the jaw angle at the hinge.
   - Planes meet at hard-ish edges with 3 mm bevels. No round "chubby cheeks", which is a baby-schema cue.
   - The spec station is y 0.42-0.46 (rescaled), standing out 1.0-1.5 cm from the skull wall on each side (INFERRED).
10. **Resting head carriage.**
    - Skull top at or below the withers. Now 0.75 against a 0.73 shoulder, so the head is above the withers: the alert-dog read.
    - Muzzle axis 10-15° below horizontal.
    - Neck 20-30° above horizontal, not a dog's upright carriage (INFERRED; hyena "necks are thick and short").
11. **Silhouette at game distance.** This assumes a 1080p screen and a 70° vertical field of view. That is an assumption: check the real game camera.
    - Pixels per metre ≈ 1080 / (2 · d · tan 35°): about 51 at 15 m, about 154 at 5 m.
    - At 15 m the head is about 11 px long, the brow plate front about 1.3 px, an eye about 0.8 px, an ear about 4 px.
    - So at 15 m only these features carry: the wedge head block, the cheek width, the dark brow-shadow band, the ear blades, and head height against the withers.
    - The V, the slits and the lip shapes only read inside about 5 m.
    - Check: a black silhouette at 64 px (spec check d1) and at 11 px, from the side and 3/4. It must not read as a dog in either.

## 4. Features of the blank domed hyena/dog skull to reduce, and how (proven tools only)

**Cut volume** (mask, then `sculpt.paint_mask_slice(fill_holes=True)`, 3 mm remesh, masked SMOOTH or SURFACE_SMOOTH at the cut rim only):
- **Crown and temple dome.** Slice above a plane at the brow-top height + 1 cm (rescaled), tilted 8-12° nose-down. The capped slice gives the flat top for free.
- **Temple bulge.** Slice the side walls behind the brow down to the 0.58 L braincase width.
- **Round muzzle tip.** Slice the front 3-6 mm with a vertical plane, plus two small 45° plane slices on the upper corners. The result is a square end.
- **Nose bulb.** Slice down to 3 mm of protrusion. Re-add a squared pad later if needed.
- **Occiput.** Move it forward until L is 0.20-0.21 m. Slice, then blend into the neck with a masked smooth.
- **Existing eye bulges or exposed eyeballs on the base.** Slice or flatten them before the sockets are cut.

**Add volume** (separate meshes, joined, then a 3 mm voxel remesh unions them):
- the two masseter blocks;
- the sagittal ridge strip;
- the nose pad;
- the lower-jaw underline (a wedge under the chin to stop the chin line rising).

**Add last, without remeshing:**
- the brow plate, lens notch and ear blades.
- Reason: a 3 mm voxel remesh rounds away the spec's 2 mm bevels and the plate's 1.2-2.5 cm hard edge. Spec 12(c) step 8 already says to add the head parts after remesh. Keep them as separate parented objects, or join them with no remesh.

**Avoid:**
- unmasked smoothing (failed on this mesh);
- scripted brush strokes for big moves (about 4 mm per pass is too weak);
- clamping (failed, made folds).

## 5. Flags for the orchestrator

- **Rescaling.** Every absolute coordinate in spec 12 is in the block-out frame. Measure N, O and H on this base and apply section 2 before cutting anything.
- **Changes to spec 12 that need Tyler's yes, not a silent change:**
  1. ear lift 10-20° with a forward cock in the tell (spec: at most 10°);
  2. the visible mouth corner as a short drooping pucker (spec: far-back corner);
  3. a head length of 0.20-0.21 m, cut from the cranium.
  All three are from our own research spec, not canon, so this is not an OPEN-QUESTIONS item unless Tyler wants one.
- **Head carriage.** The head sits above the withers now. That partly comes from the 0.73 m shoulder, which is already a known flaw.
- **Unverified quote.** The PMC6097630 brow-V quote was not re-verified this pass (captcha wall).
- **Field of view.** The game-distance pixel figures rest on an assumed 70° field of view.

=== tools ===
**Varesh: Blender 5.2 scripting methods for big reshapes and adding parts (research only)**

I changed nothing. No repo files were edited, and I did not touch the live Blender. Every quote below comes from a docs.blender.org page I opened today, all marked Blender 5.2 or 5.2 LTS. Items marked INFERRED are my reasoning, not from a page, and nothing here has been tested on our mesh.

## 0. Spec 12 numbers do not fit this base (rescale first)
- **Spec 12 frame:** nose tip at y 0.575, back of the skull at y 0.365, so the head is 0.21 m long. The brow-plate top is at z 0.555 and the jaw hinge at z 0.40.
- **This base:** head at y about 0.45–0.68 (about 0.23 m long). Skull top at z about 0.75, with the shoulder at 0.73 m.
- **The gap:** the head is about 1.10 times longer, about 0.105 m further forward, and about 0.19 m higher. Every landmark (brow plate, lens, eye slits, hinge, mouth line, ear roots) is in the wrong place if used as written.
- **Order matters:** if the shoulder is lowered to 0.60 m first, the head drops too. So do the body reshape first, then re-measure, then map the spec. (INFERRED)
- **How to map, anchored on the measured nose tip (INFERRED):**
  - s = measured head length / 0.21
  - x_new = s·x
  - y_new = nose_y − s·(0.575 − y)
  - z_new = z_brow_measured + s·(z − 0.555)
- **Scale call:** either shorten the base head to 0.21 m, or accept s ≈ 1.10. The spec's small-head rule ("a small head") favours shortening. That is a design call for Tyler.

## 1. Big organic reshapes (all plain bpy, so they work in safe mode)

### Lattice modifier: best for "lengthen and flatten the skull" and "lower the withers"
- Quotes:
  - "The Lattice modifier deforms the base object according to the shape of a Lattice object."
  - Vertex Group: "lets you limit the modifier's effect to a part of the base mesh."
  - Strength: "blending between original and deformed vertex positions."
  - "The smooth deformation you get from a Lattice modifier can be hard to achieve manually."
- Source: https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/lattice.html
- API (bpy.types.Lattice / LatticePoint pages):
  - `points_u/v/w` are 1–64, "cannot be changed when there are shape keys".
  - `interpolation_type_u/v/w` takes `'KEY_LINEAR'|'KEY_CARDINAL'|'KEY_CATMULL_ROM'|'KEY_BSPLINE'`, default `'KEY_BSPLINE'`.
  - Move points through `lattice.points[i].co_deform`. `co` is the "Original undeformed location".
- Recipe (INFERRED):
  1. `lat = bpy.data.lattices.new("L")`, then set points to 4×5×4 and keep KEY_BSPLINE so the falloff stays smooth.
  2. Make the object, scale and place it to box the head (or the forequarters).
  3. `m = obj.modifiers.new("Lat", 'LATTICE')`, then set `m.object = lat_obj` and `m.vertex_group = "VG"`.
  4. Move the `co_deform` rows. For the skull: pull the front rows +y, push the crown row −z.
  5. Apply with `bpy.ops.object.modifier_apply(modifier="Lat")` in Object Mode with the mesh active.
- Rule: build the vertex group after any voxel remesh, because remesh deletes groups ("All data layers will be lost", bpy.ops.object page; the sculpt Remesh page says "will lose all mesh object data layers"). Give the group a smooth fade, never a hard edge (LESSONS: a weight that ends sharply makes a ledge).

### Lowering the shoulder from 0.73 to 0.60 m without wrecking the legs (INFERRED plan)
- Make a group "withers": weight 1 for the dorsal mass above about elbow height in the forequarters. Fade to 0 toward the elbow and toward mid-back, so the slope of the back stays.
- Use a lattice over the forequarters with its top row moved −0.13 m, or SimpleDeform below.
- Legs have weight 0, so their length is kept.
- Risk: a 13 cm squash at 18% can read as a short-legged dachshund. The other option is a uniform scale of 0.82 plus re-setting body length. That is a design choice for Tyler, not a script fix.

### SimpleDeform
- API names:
  - `deform_method` 'TWIST'|'BEND'|'TAPER'|'STRETCH'
  - `deform_axis`, `factor`, `angle`
  - `limits` (two values in [0, 1])
  - `lock_x/lock_y/lock_z`
  - `origin` (an Empty)
  - `vertex_group`, `invert_vertex_group`
- Manual quotes:
  - Taper "Linearly scales along the specified Axis"
  - Stretch "Stretches the object along the specified Axis"
  - Lock "controls whether the coordinates along the two other axes are allowed to change"
  - Source: https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/simple_deform.html
- Uses:
  - STRETCH on Z with a negative factor, `lock_x=lock_y=True`, the origin Empty at elbow height and the "withers" group. This squashes height only.
  - TAPER on Y for a squarer muzzle end.

### Warp: a soft "grab" between two Empties
- API names:
  - `object_from`, `object_to`
  - `falloff_type` 'NONE'|'CURVE'|'SMOOTH'|'SPHERE'|'ROOT'|'INVERSE_SQUARE'|'SHARP'|'LINEAR'|'CONSTANT'
  - `falloff_radius`, `strength`, `use_volume_preserve`, `vertex_group`
- Manual: Radius "Sets the distance from the transforms that can be warped by the transform handles." Source: https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/warp.html
- Use: one controlled push, such as dropping the brow line or pulling the cheek out to the 0.155 m flesh width.

### Cast: it rounds things, so mostly avoid it
- API names: `cast_type` 'SPHERE'|'CYLINDER'|'CUBOID', `factor`, `radius`, `size`, `use_radius_as_size`, `use_x/y/z`, `object`, `vertex_group`.
- Manual: it "shifts the shape ... towards any of a few predefined shapes". Source: https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/cast.html
- SPHERE goes against the spec ("don't: a round dome"). CUBOID at a low factor (0.2–0.4) on a cranium group could help the flat-top, boxy head. (INFERRED)

### Proportional transform with smooth falloff
- `bpy.ops.transform.resize/translate` accept `use_proportional_edit`, `proportional_edit_falloff` (default 'SMOOTH'), `proportional_size`, `use_proportional_connected`. `resize` also has `center_override`. Source: https://docs.blender.org/api/current/bpy.ops.transform.html
- Catch (INFERRED): these need an Edit Mode or 3D-view context.
- Safer in safe mode: loop over `mesh.vertices` or bmesh yourself, with `w = smoothstep(1 − d/R)` and `co += w·delta`. It is pure Python plus mathutils, needs no context, and is deterministic. The smoothstep formula is my choice; I did not take it from a page.

## 2. Sculpt mesh filters with masks (already proven on this mesh)
- Signature:
  ```
  bpy.ops.sculpt.mesh_filter(type='INFLATE', strength=1.0, iteration_count=1, deform_axis={'X','Y','Z'}, orientation='LOCAL', surface_smooth_shape_preservation=0.5, surface_smooth_current_vertex=0.5, sharpen_smooth_ratio=0.35, sharpen_intensify_detail_strength=0.0, sharpen_curvature_smooth_iterations=0)
  ```
- Types and their descriptions:
  - SMOOTH, SCALE, INFLATE
  - SPHERE: "Morph into sphere"
  - RANDOM, RELAX, RELAX_FACE_SETS
  - SURFACE_SMOOTH: "preserving the volume"
  - SHARPEN: "Sharpen the cavities of the mesh"
  - ENHANCE_DETAILS, ERASE_DISPLACEMENT
- strength range is [−10, 10]. Source: https://docs.blender.org/api/current/bpy.ops.sculpt.html (API 5.2)
- Manual: "Masking, auto-masking and visibility will be taken into account." Sharpen "pinch[es] hard edges and polish[es] flat surfaces". Source: https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/tools/mesh_filter.html
- How to use each one (INFERRED):
  - INFLATE: masked, negative strength, to deflate the domed temples.
  - SCALE: with `deform_axis={'Z'}`, to flatten the cranium.
  - SHARPEN: masked to the cheek and jaw planes, for "tight skin" hard planes.
  - SPHERE: never on the head.
- Related operators:
  - `bpy.ops.sculpt.mask_filter(filter_type='SMOOTH', iterations=…)` softens mask edges before deforming.
  - `bpy.ops.sculpt.paint_mask_slice(mask_threshold=0.5, fill_holes=True, new_object=True)`.

## 3. Why scripted `brush_stroke` moves only about 4 mm, and the fix
- `bpy.ops.sculpt.brush_stroke(stroke=[…], mode='NORMAL', …)`.
- The stroke element `size` is "Brush size in screen space". `pressure` is "Tablet pressure (in [0,1], default 0.0)". `location` and `mouse` have no description. Source: the OperatorStrokeElement page.
- Likely causes (INFERRED, from these pages):
  1. **Size is in pixels by default.** Brush `size` is "Diameter of the brush in pixels". UnifiedPaintSettings `use_locked_size` defaults to 'VIEW'. With a zoomed-out view, a pixel diameter covers very little of the mesh.
  2. **Pressure defaults to 0.0** if it is not set in each element.
  3. **Spacing attenuation.** `use_space_attenuation`: "Automatically adjust strength to give consistent results for different spacings". `spacing` is a "percentage of brush diameter". With dense points, each dab is weakened.
  4. **Projection.** `mouse` coordinates must match the `location` projected through the current view. A mismatch, or `use_frontface`, drops dabs.
  5. **Strength.** It defaults to 0.5. The UnifiedPaintSettings `strength` range is 0–10, but `use_unified_strength` defaults to False, so set the brush's own strength.
- Fix to try:
  - `ts.unified_paint_settings.use_locked_size='SCENE'` with `unprojected_size` in metres (the page calls it "Diameter of brush in Blender units").
  - The UnifiedPaintSettings page shows `use_unified_size` on by default. If the brush is not using unified size, set `brush.use_locked_size` / `brush.unprojected_size` on the brush itself.
  - `pressure=1.0` in every element, `brush.use_space_attenuation=False`, and strength 1.0 or higher.
  - Mouse positions from `region_3d.perspective_matrix` with plain mathutils, because bpy_extras may be blocked in safe mode.
  - The manual's Spacing Distance "Scene … keeps the spacing much more consistent" (https://docs.blender.org/manual/en/latest/sculpt_paint/brush/stroke.html).
- Brushes (5.2 Essentials):
  - "Clay Strips": "A common standard for building rough volumes."
  - "Crease Sharp": "Great for creating thin and deep pinches."
  - "Draw Sharp", "Flatten/Contrast", "Plateau" ("consistently flat surface").
  - Brushes manual page: https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/brushes/brushes.html
- Verdict: strokes are for detail (the mouth crease, the eye sockets). Big moves belong to the lattice and masked filters.

## 4. Adding a hard plate (brow plate, lens notch)
- **Voxel remesh blurs it.** "Lower values preserve finer details" (sculpt Remesh manual). A 2 mm bevel is below the 3 mm voxel, so it will round off. That is INFERRED; the page does not state it directly. Do not remesh after the plate goes on.
- **Boolean UNION with the Exact solver.**
  - Manual: Exact "offers the best results and has full support for overlapping geometry, but is much slower"; Manifold "only works on Manifold meshes".
  - API: `solver` 'FLOAT'|'EXACT'|'MANIFOLD' (default EXACT), `operation='UNION'`, `use_self`, `use_hole_tolerant`.
  - Source: https://docs.blender.org/manual/en/latest/modeling/modifiers/generate/booleans.html
  - Both meshes are closed, so EXACT, or the faster MANIFOLD, keeps the plate's edges crisp.
- **Recommended: keep the plate as a separate object, skinned 100% to the head bone.** Spec 12(c) already says the plate is "a separate solid … must not conform to the skin", and the lens notch is cut by boolean on the plate only.
  - Union only for the bake or retopology, with Boolean EXACT, then `quadriflow_remesh(use_preserve_sharp=True)`.
  - Do the plate (and cut the lens notch with Boolean DIFFERENCE) in a headless run, since it needs no live sculpt context.

**Suggested order:** body or shoulder reshape (lattice plus group) → re-measure the head → map the spec 12 numbers → head reshape (lattice, then masked SCALE / INFLATE / SHARPEN) → plate, lens, ears and eyes as separate parts. The two-tries rule applies to each step.

Pages opened (all docs.blender.org):
- Manual:
  - modifiers/deform/lattice.html, simple_deform.html, warp.html, cast.html
  - modifiers/generate/booleans.html, remesh.html
  - sculpt_paint/sculpting/tools/mesh_filter.html
  - sculpt_paint/sculpting/tool_settings/remesh.html
  - sculpt_paint/brush/stroke.html
  - sculpt_paint/sculpting/brushes/brushes.html
- API (bpy.types unless noted):
  - bpy.ops.sculpt, bpy.ops.transform
  - OperatorStrokeElement, UnifiedPaintSettings, Brush
  - Lattice, LatticePoint
  - BooleanModifier, SimpleDeformModifier, WarpModifier, CastModifier

Files read:
- C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\docs\research\2026-10-30-varesh-model.md
- C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\studio\LESSONS.md
- C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\journal\2026-10-30-claude-varesh-model.md
