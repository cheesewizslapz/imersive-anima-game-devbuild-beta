# Varesh head and body build plan (corrected), 2026-10-30

Research workflow 1: three researchers (parts, menace, Blender tools), a synthesis and an adversarial critic. This is the critic's corrected plan. Untested until each step passes in Blender. The body section is partly superseded: the withers were measured at 0.615 m, so no body scale was needed.

**Critique of the Varesh Brand-Jaw build plan, with a corrected plan**

Scope: this is a review only. Nothing was run on the mesh, the live Blender was not touched and no repo files were changed.

Files read:
- `docs/research/2026-10-30-varesh-model.md`, sections 1, 4, 5, 9, 11 and 12
- `studio/LESSONS.md`, last 15 lines
- `journal/2026-10-30-claude-varesh-model.md`
- `studio/DECISION-LOG.md`, the 2026-10-30 entries

Pages opened today and quoted:
- **Blender API, Sculpt Operators** (`bpy.ops.sculpt`):
  - mesh_filter "Strength … (in [-10, 10], optional)". The types include SCALE, INFLATE, SURFACE_SMOOTH and SHARPEN.
  - The signature is "paint_mask_slice(*, mask_threshold=0.5, fill_holes=True, new_object=True)".
  - new_object: "Create a new object from the sliced mask".
- **Blender manual, Simple Deform.** Lock (Twist, Taper and Stretch only) "controls whether the coordinates along the two other axes are allowed to change or not". Origin is "usually an empty".
- **Wikipedia, Thylacine.** "about 60 cm (24 in) in shoulder height and 1–1.3 m (3.3–4.3 ft) in body length", tail "around 50 to 65 cm".
- **Wikipedia, Wolf communication** (table entries):
  - eyes: aggressive "Direct stare", fearful "Closed to slits"
  - lips: fearful "Horizontal retraction ("submissive grin")"
  - ears: aggressive "Erect and forward", fearful "Flattened and turned down to side"
- **Wikipedia, Baby schema.** "large [skull], small face", "a higher forehead", "chubby cheeks", "a smaller jaw", "a wider face, a flatter face", and "a large head shape increased perceived cuteness".

# Part 1: Problems found

## 1. Tyler's two messages

**"Stop asking me two things at once."** Section E queues five questions for Tyler. Most of them he has already answered.

**"Remember what I said this morning."** The closest match in the records is the DECISION-LOG entry at about 05:05 on 2026-10-30: "either just auto approve everything till im back or wait on it and go to the next thing ... follow all guidelines and refs and canon." The same day's Varesh decisions already settle these:
- "low arrowhead body, hyena-heavy shoulders": the old E1 (shape of the shoulder drop)
- "~0.6 m shoulder": the shoulder target
- "short swept-back ears": the old E5 (ear angle)
- "bakes it to about 10k triangles": the triangle budget

So there should be no questions during the build. Use the defaults that follow canon, spec 12 and those decisions. Ask Tyler one question only, at the grey-head review, in a message by itself. The orchestrator should still confirm that the 05:05 entry is what he meant, because the records cannot prove it.

## 2. Steps that rely on failed or untested tools

- **H6 (mouth line by scripted strokes).** Strokes are proven weak, about 4 mm per pass. The "stroke-strength fix" has no quoted source. The crease is also the wrong design: the jaw has to open 80 degrees (check d4), and a sealed head with no mouth opening will stretch, not open. **Fix:** cut a slot along the mouth line with mask slice. The 7-degree angle is then just the angle of the slicing plane, so it can be measured exactly.
- **B1 (Simple Deform stretch on a forequarter group).**
  - Squashing only in z with x and y locked keeps the legs as thick as before while they get shorter. That gives stubby, dog-like legs, which is the exact risk the plan names.
  - It also squashes the head 18% vertically, or, if the head is left out, makes a giraffe neck.
  - If the hip stays high, the back slopes up toward the rump, which reverses the hyena arrowhead.
- **Lattice (B1 fallback, H1) and Warp.** Never tested on this mesh, and applying modifiers to the sculpt object through the link is also untested.
- **Mesh paint_mask_extract (H10) and PLY import in the live session.** Both are untested. PLY import gates every part in phase 6, but the plan only tests it implicitly.
- **Negative INFLATE (H3, H8) and the SCALE filter.** The API allows them (strength -10 to 10), but they are unproven on this mesh.
- **B2 (masked INFLATE on the tail).** The tool is proven, but uniform inflation of a thin tube gives a round sausage with a club end. That is the same "rat" read plus a cute rounding. Rebuilding the tail headless and union-remeshing it is the route that actually worked here.

## 3. Numbers that do not match the base or spec 12

- **Spec 12 contradicts itself on mouth height.** The hinge is at z 0.40 "level with the tooth row", but the mouth corner is at z 0.430, a 3 cm gap. The plan's anchor H mixes the two (it says "mouth corner and tooth-row height", then uses 0.40). H is also the landmark the plan admits it cannot find on the vertices.
  - **Fix:** anchor z on two landmarks a script can find. One is the skull top on the midline at the brow station (spec skin about 0.530, INFERRED as the plate top 0.555 minus the 2.5 cm front thickness, and consistent with the 0.535 ear root). The other is the chin bottom under the hinge (spec 0.395). Read the hinge from the render only as a cross-check.
- **The H2 slice plane.** It is tilted 8-12 degrees nose-down, but the spec's 8-12 degree tilt applies to the plate top, not the crown. A crown tilted 10 degrees over the 0.135 m from brow to occiput rises 2.4 cm toward the back, which conflicts with the 0.535 ear root. Also, "brow-top z" does not exist on a blank skull. **Fix:** a crown plane within 3 degrees of level, set at the mapped 0.535.
- **The dome-rise chord** text "O + 0.38 × L from the nose" is garbled. The brow station is y_N − 0.38 L.
- **B1 after scaling.** The measured head is about 0.23 m (y 0.45 to 0.68). A uniform 0.82 scale (0.60 / 0.73) would bring it to about 0.19 m, just inside the 0.189-0.231 tolerance. So H1 may be unnecessary, or need only about 2 cm, and must be measured before doing it.
- **Skull top.** It is at z 0.75 now and moves to about 0.615 after B1. Every head z value must come after B1, as the plan says.
- **Proportions are now sourced.** The Thylacine page gives about 0.60 m shoulder on a 1.0-1.3 m body. That backs "shoulder 0.60, nose to rump 1.10" without stubby legs. The tail on that page is about 0.45-0.55 of body length, so 0.40-0.50 m is defensible.
- **Midline assumption.** The |x| < 0.01 midline filter assumes the AI mesh is centred and symmetric. Check the mean x of the nose tip and the occiput first.

## 4. Cute or dog-like risks the plan misses or causes

- **Wide, flat face.** Baby schema lists "a wider face, a flatter face". The spec's "cheeks widest, width at least 0.9 × depth" must come from hard masseter planes plus a deep, long jaw. It must not come from inflating the cheeks, and the muzzle must not get flatter. "A smaller jaw" is a cute cue, so the jaw depth targets are a pass condition, not decoration.
- **Ears.** Wolf communication lists "Flattened and turned down to side" as fearful. Tyler's swept-back ears must lie back along the skull-top plane, not droop down the sides. The plan's E5 option "10-20° with a forward cock" contradicts Tyler's settled "short swept-back ears", so it is removed.
- **Round dimples.** Negative INFLATE eye sockets make round pits. Use an elongated mask, run SHARPEN after and check the result.
- **Rounded temples.** Narrowing the temples by deflating rounds them into an hourglass. Use tilted plane slices first, because they keep hard planes.
- **No teeth.** The do list asks for "triangles for … teeth", and an 80-degree gape shows the inside of the mouth. Without teeth and a mouth interior, the open mouth reads as an empty toy.

## 5. What will not survive a roughly 10k-triangle retopo

- **No retopo step.** The plan has none, and no triangle budget per part. Tyler set about 10k. The brief gives LOD0 body 9-12k plus about 2k of cards.
- **Small detail.** Anything under about 1.5 cm (the 0.6-1.0 cm sagittal ridge, the 2-3 mm collars, 3 mm bevels on the joined masseters, the mouth crease) will exist only in the baked normal map. That is fine, but the silhouette checks must then run on the low-poly mesh, not on the 211k sculpt.
- **Mouth loops.** The jaw needs edge loops at the mouth slot and the hinge. Quadriflow needs those features as real geometry (a slot) to keep them.
- **Too many objects.** Keeping 10 or more separate skinned objects per wolf costs about 40 draw calls for three wolves. Keep them separate for modelling and baking, then join them into one skinned mesh with two or three materials before export.
- **Remesh rounding.** The 3 mm voxel remesh in H5 rounds the masseter bevels. Accept that and put the hard edge back with masked SHARPEN, or bake it.

## 6. Missing verification

- **No tool test before use.** Nothing tests the untested tools on a copy first.
- **No defined head-drop or jaw-open test.** No rig exists yet, so these need temporary rotations of copied parts about stated pivots.
- **No triangle check.** No triangle count per part and in total.
- **No low-poly review.** No silhouette comparison of the low-poly against the high-poly.
- **No midline or symmetry check.** Masks and parts should be mirrored in x.
- **Checkpoint memory.** Ten or more hidden 211k copies use a lot of memory. Export each checkpoint to PLY and keep only the last three in the scene.
- **Field of view.** The 70-75 degree, 1080p figure is INFERRED. Read the real camera from the game code before the pixel tests.

## 7. Claims with no quoted source

- **Quotes not re-opened today.** These come from notes that are not in the repo: the "tools note", "menace note" and "parts note", the Lattice manual quote, the 80.lv and ZBrushCentral quotes, Marmoset, Domestication syndrome ("shorter muzzle"), Masseter ("angle of the mandible"), the Bevel and Boolean manual quotes and PMC6097630.
  - Treat these as carried over from earlier passes and not re-verified.
  - The "Lock" quote and the Baby schema and Wolf communication cues have now been verified (see the list at the top).
  - Baby schema does not say "large skull, small face" as plain text. The page reads "large [skull], small face" (the brackets are the page's own).
- **Inferred numbers.** Tail diameters, the triangle split per part, tooth sizes, the 11 px at 15 m figure and the 4-6 mm bevel are all INFERRED.

## 8. Scope gap

Tyler's base decision also lists "back plates, own hide". This plan does not cover them. They are not dropped; they are the next plan.

# Part 2: Corrected final plan

Status: research only. Every number is an untested target. Every tool not proven on this mesh is marked UNTESTED and is tried on a copy first.

## Questions and defaults

**No questions during the build.** These are already settled, by Tyler's 2026-10-30 decisions or by spec 12:
- shoulder about 0.60 m with the hyena slope kept
- head L = 0.21 m
- short swept-back ears with 10 degrees of lift at most
- the spec's far-back mouth corner
- about 10k triangles

**Provisional technical defaults.** Record these in `studio/DECISION-LOG.md` and show them to Tyler at the review; do not ask about them first:
- plate bevel 4 mm (a 2 mm bevel is below one pixel in game, and it gets baked anyway)
- the mouth slot cut described in step 9

**At most one question to Tyler, at step 17.** Ask it in its own message. If a real design conflict comes up earlier, stop and ask that single question alone.

## Step 0. Ground rules

1. **Checkpoints.** Before each step, make an object copy (`obj.copy()` plus `data.copy()`, hidden) named CKn, and export CKn to PLY in the Assets incoming folder. Keep only the last three copies in the scene. Never rely on undo.
2. **Two tries per step,** then that step's fallback. If the fallback also fails, ask Tyler that one question. The head review in step 17 decides the whole route; failing it means asking Tyler, not tuning again.
3. **Phase order is one-way:** body, measure, volume edits with remesh, **one final remesh**, cuts and masked filters, hard parts, retopo. No voxel remesh after step 8 on anything.
4. **Masks.** Every mask fades over at least 5 mm (smoothstep) and is mirrored in x about the measured midline. Rebuild masks and vertex groups after every remesh ("All data layers will be lost").
5. **Tool split.**
   - Live Blender (safe mode): mask writes, `paint_mask_slice` (always pass `new_object` explicitly; the default is True), `mesh_filter`, `voxel_remesh`, vertex coordinate writes.
   - Headless runs: parts, measuring renders, retopo.
   - Transfer between them as PLY.

## Step 1. Tool smoke tests (on a CK copy or a test cube, never on the working mesh)

Each test passes or fails on a printed check:
1. `bpy.ops.wm.ply_import` in the live session: vertex and face counts match the file.
2. Vertex coordinate writes in object mode on a sculpt object, followed by a return to sculpt mode: the mesh stays closed with 0 non-manifold edges.
3. Negative INFLATE and SCALE (deform_axis Z) on a masked area: the displacement goes the expected way.
4. `paint_mask_slice(fill_holes=True, new_object=False)` on a thin slab mask that runs right through a test cylinder: two closed caps, still manifold.
5. `paint_mask_slice(new_object=True)` on a duplicate: confirm whether the original keeps or loses the masked part.
6. `mesh.paint_mask_extract` (optional).

Any failure moves that step to its fallback before it is needed.

## Step 2. Measure (script; run here and after every step)

Work in local coordinates (feet origin, +Y nose, +Z up) with 1 cm y bins. Print:
1. **Midline.** The x of the nose tip and the mean x of the occiput band. All later "|x| < 0.01" filters are relative to this measured midline.
2. **Dorsal profile** (max z near the midline). From it take the withers (forequarter band max), the hip (rear band max) and the occiput O. O is the first local minimum behind the skull. Fallback: the y where the head-depth profile drops by 30% behind the cheeks, confirmed on the side render.
3. **Nose tip N** (max y), and its z.
4. **Half-width profile** from O to N: cheek width, temple width, muzzle-tip width and the y of the widest point.
5. **Head depth profile.**
6. **z anchors.**
   - z_T: skull top on the midline at the brow station (y_N − 0.38 L).
   - z_C: chin bottom on the midline under the hinge station (y_N − 0.72 L).
   - The hinge and mouth corner are read from `head_side_grid` (orthographic, 1 cm grid) only as a cross-check.
7. **Dome rise:** the highest point of the dorsal profile above the straight line from (y_N − 0.38 L, z_T) to O.
8. **Paw floor** min z (must be 0.000), plus the total triangle count and the count per object.

**Mapping into spec 12 coordinates:**
- s = (y_N − y_O) / 0.21
- y = y_N − (0.575 − y_spec) · s
- x = x_spec · s
- z = z_C + (z_spec − 0.395) · s
- s_z = (z_T − z_C) / 0.135 is a check on head depth. If s_z differs from s by more than 10%, report it.

Thickness, bevels and gaps never scale.

**Tolerance:** ±10% on every landmark.

## Step 3. B1: body height to 0.60 m, keeping the leg proportions and the arrowhead

- **Goal.** Withers 0.60 ±0.02 m, nose to rump 1.10 ±0.02 m, the hip lower than the withers by at least what it is now, paws at z 0.
- **Source.** Thylacine: "about 60 cm … shoulder height and 1–1.3 m … body length".
- **Method.**
  1. Uniform scale k = 0.60 / measured withers (about 0.82) about the feet origin, on all three axes. This keeps the leg thickness-to-length ratio and the head proportions.
  2. Restore 1.10 m with a smooth one-dimensional y remap written to the vertex coordinates (plain bpy loop, object mode):
     - y' = f(y), where f stretches only the belly band between the elbow station and the stifle station (no legs pass through it). The front of the band shifts forward rigidly by d1, the back shifts rearward by d2, and the transitions use smoothstep.
     - So the legs, shoulders, neck and head move rigidly and nothing gets thicker or thinner.
     - This uses the coordinate-write path tested in step 1, item 2.
- **Verify.**
  - Withers, hip and nose-to-rump printed.
  - The hip-to-withers slope is still at least what it was before.
  - Each leg's length-to-thickness ratio matches before and after within 3%.
  - Head L printed.
  - Renders: `body_side_ortho`, `body_three_quarter`.
- **Fallback.** A lattice whose middle rows move in y only, with the same targets (UNTESTED).

## Step 4. B2: tail rebuild

- **Goal.**
  - Length 0.40-0.50 m from the rump (the Thylacine tail is "around 50 to 65 cm" on a 1.0-1.3 m body).
  - Root about 6-7 cm deep, blunt tip 2.5-3 cm (INFERRED).
  - Cross-section a superellipse (exponent about 2.5, top slightly flattened), not round.
  - Carried straight back with 5-10 degrees of droop, stiff, no curl.
- **Method.** This is the route that worked here. Build a 12-station loft headless and export it as PLY. In the live session, mask-slice the current tail with a 1 cm fade into the rump, import the new tail, join it, voxel remesh at 3 mm and run a masked SURFACE_SMOOTH on a 2 cm ring at the root.
- **Verify.** Depth and width per 2 cm bin within ±10%, no ridge at the root. Renders: `body_side_ortho`, `body_top`.
- **Fallback.** A masked INFLATE graded 1.0 at the root to 0.4 at the tip, then masked SCALE in z to flatten the top.

## Step 5. Re-measure (step 2) and record N, O, z_T, z_C, s and L before any head work

If L is between 0.20 and 0.22 m, skip step 6.

## Step 6. H1: head length to 0.21 m (only if needed)

- **Method.** The same one-dimensional y remap as step 3, but only on the cranium band, from O to y_N − 0.38 L. Stretch or compress the cranium only.
  - The muzzle stays at least 0.40 L. Shortening the muzzle would be a domestication cue (carried-over source, not re-opened today).
  - No slicing at the occiput.
- **Verify.** y_N − y_O = 0.21 ±0.01 m. Renders: `head_side_grid`, `head_top_ortho`.
- **Fallback.** A cranium lattice (UNTESTED).

## Step 7. Volume edits that need a remesh

All targets are spec 12 values mapped through step 2.

**H2. Flatten the dome.**
- **Target.** Crown skin at most the mapped 0.535 (within 3 degrees of level). Dome rise at most 1 cm before the ridge goes on. Baby schema lists "a higher forehead" and a "large [skull]".
- **Method.** Mask everything above that plane (5 mm fade), run `paint_mask_slice(fill_holes=True, new_object=False)`, then a masked SMOOTH (2 iterations) on a 1 cm ring at the rim of the cap.
- **Verify.** Dome-rise print, no step at the edge of the cap. Renders: `head_side_grid`, `head_front_ortho`.
- **Fallback.** A masked SCALE filter in z with negative strength.

**H3. Temples.**
- **Target.** Half-width at the plate rear (y_N − 0.155) at most 0.061 m × s. The widest point stays at the cheek station (y_N − 0.12 to −0.145).
- **Method.** Two tilted plane slices per side with `fill_holes`. Planes keep hard surfaces, unlike deflating.
- **Verify.** Half-width profile. Render: `head_top_ortho`, which must show a wedge narrowing both forward and back.
- **Fallback.** Masked negative INFLATE passes, then SHARPEN.

**H4. Square muzzle.**
- **Targets:** tip half-width 0.039 × s, corner radius at most 5 mm, nose pad at most 3 mm proud, muzzle at least 0.40 L, profile convex with no stop dip.
- **Method.** Plane slices: 3-6 mm off the front, two 45-degree slices on the upper corners, and the nose bulb.
- **Verify.** Front cross-section at y_N − 1 cm. Renders: `head_front_ortho`, `head_side_grid`.
- **Fallback.** Taper Simple Deform in y on a muzzle vertex group (UNTESTED).

**H5. Added masses.** Build each one headless, import it as PLY and join it.
- **Masseter blocks.** Flattened boxes, faces flat (not domed), from eye height down to the jaw angle, at y_N − 0.12 to −0.155. They bring the flesh half-width to 0.078 × s.
- **Sagittal ridge.** 0.6-1.0 cm high and 0.5-1 cm wide, from the plate rear to O.
- **Nose pad.** 0.060 × 0.035 m with 2-3 mm corners.
- **Chin wedge.** Lower-jaw depth 5.0 cm at the hinge, 4.2 cm at y_N − 0.105, 2.2 cm at the chin. The chin line is level or hooks down. A deep jaw is the anti-cute cue, since "a smaller jaw" is a baby-schema cue.

## Step 8. The one final remesh (3 mm)

1. Rebuild the masks.
2. Run masked SHARPEN on the masseter, chin and muzzle planes to bring back the hard edges the remesh rounded, then a masked SURFACE_SMOOTH (2 iterations) on the join rings only.
3. **Verify.**
   - The cheeks are the widest point.
   - Width over depth at the cheek station is at least 0.9.
   - The chin slope is 0 degrees or less.
   - The face is not flat: the muzzle sticks out at least 0.40 L ahead of the plate front.
   - Renders: `head_front_ortho`, `head_top_ortho`, `head_side_grid`.
4. **Fallback.** Masked INFLATE at the cheek station, then SHARPEN.

**No voxel remesh after this step.**

## Step 9. H6: mouth slot

- **Method.** Mask a slab 6 mm thick along a plane from (y_N, z 0.445 mapped) to the corner at (y_N − 0.120, z 0.430 mapped). That slope is 7 degrees down toward the back, as spec 12 gives it.
  - The slab runs right through the muzzle width from the tip back to the corner only.
  - Run `paint_mask_slice(fill_holes=True, new_object=False)`. The upper and lower muzzle split in front and stay joined behind the corner. The caps become the inner lip surfaces.
  - Run a masked SMOOTH (1 iteration) on a 5 mm lip ring.
  - The upper lip overhangs the lower jaw by 5 mm and droops at the corner.
- **Spec 12 conflict.** The hinge is at 0.40 "level with the tooth row", but the corner is at 0.430. Use the corner value for the slot and put the hinge pivot at the mapped (y 0.424, z 0.40). Note this in `OPEN-QUESTIONS.md` as a spec inconsistency, not a question for Tyler now.
- **Verify.** Line angle 7 ±1 degrees on `head_side_grid`. Still manifold.
- **Fallback.** Duplicate the head and slice the whole lower jaw off to its own object (behaviour checked in step 1, item 5). The seam then sits under the jaw plates from step 15.

## Step 10. H8: eye sockets

- **Method.** One elongated elliptical mask per eye, 1.5 × the slit size.
  - Centre at x ±0.052 × s, y_N − 0.080, z at the mapped 0.495.
  - Front end tilted 10-15 degrees down, facing about 30 degrees outward.
  - Run masked negative INFLATE passes until the floor is 6-10 mm into the skin (so 1-1.5 cm under the future plate underside), then masked SHARPEN so it is not a round pit.
- **Verify.** Depth printed along the normal. Render: `head_three_quarter`.
- **Fallback.** Mask-slice a shallow lens shape, then a rim smooth.

## Step 11. Export the final sculpt to PLY (headless parts are fitted to this)

## Step 12. H10 and H11: brow plate as a separate solid (headless)

- **Method.**
  - Sample the skull-top height under the V outline from the PLY: front half-width 0.068 × s at y_N − 0.075, rear 0.045 × s at y_N − 0.155.
  - The underside sits 1-2 mm above the skin over the crown and rises clear over the sockets.
  - The top is one flat plane tilted 10 degrees nose-down.
  - Thickness 2.5 cm at the front and 1.2 cm at the rear.
  - The front midline sits 1.0-1.5 cm below the corners (the downward V).
  - It overhangs 1.5-2.0 cm past the skin over the eyes.
  - Bevel 4 mm with 2 segments (provisional default, shown to Tyler at review).
  - Cut the lens notch with an exact Boolean on the plate only: a 2.6 cm cylinder tilted 20 degrees down. Never run a Boolean on the body.
  - Spec 12(c)5: the plate "must not conform to the skin".
- **Verify.**
  - Thickness at the front and rear, V depth and overhang all printed.
  - Under a key light at least 30 degrees above, the slits are fully in shadow.
  - Renders: `head_front_ortho`, `head_side_grid`, `head_key30_shadow`.
- **Fallback.** `paint_mask_extract` or the duplicate-and-slice shell for the underside.

## Step 13. H12: lens and shutter

- **Lens.** A 2.2 cm disc (16-24 sides), 8 mm deep, set 3-4 mm inside the notch at the mapped (y 0.51, z 0.515). It has its own emissive material.
- **Lids.** Two half-disc lids, 3 mm thick with a 1 mm gap, closed at rest.
- **Verify.** Rotate copies of all head parts 25 degrees down about the occiput point O. On `head_drop_2m_front` the lens is visible and the eyes stay in shadow.
- **Fallback.** One sliding lid.

## Step 14. H13: eyes

- **Shape.** Dark, glossy half-capsules, 1.6 × 0.5 cm, seated on the socket floor.
- **Opening.** Keep the opening height at least 0.4 of its length. Menace comes from the shadow over an open stare: "Direct stare" is aggressive, while "Closed to slits" is fearful.
- **Size check.** Each eye is under 1/8 of head width.

## Step 15. H14: jaw plates (two per side, split at the hinge) and the mouth interior

- **Jaw plates.**
  - The upper cheek plate stays on the head; the lower mandible plate rides the jaw.
  - 4-5 mm gap around the mapped hinge.
  - Thickness 1.2-1.8 cm, outer face in 2-3 flat planes, 4 mm bevel, mirrored.
  - The bottom edge follows the 7-degree line, level or hooking down.
- **Mouth interior** (new): a palate and gum wedge, a tongue block, and teeth as triangular prisms (canines 1.5-2 cm, a carnassial row, INFERRED sizes). The spec asks for triangle teeth.
- **Verify.** Rotate copies of the lower muzzle, lower plates and lower teeth 80 degrees about the hinge axis. On `jaw_open_80_side`: no clipping, the hinge sits behind the eye, and the interior reads as mouth.
- **Fallback.** One plate per side on the jaw only, with a 45-degree gape check, then ask Tyler.

## Step 16. H15: ears

- **Size.** Blades 7-8 cm long, at most 1.5 cm wide, 4 mm thick, 2 mm tip radius.
- **Placement.** Roots sunk 1 cm at x ±0.045 × s, y_N − 0.175, z at the mapped 0.535.
- **Angle.** Swept back 15-25 degrees off the head axis, lying along the skull-top plane, with 10 degrees of lift at most. Tyler's "short swept-back ears" and spec 12 agree on this.
- **Never:** below the skull-top plane, turned down to the side ("Flattened and turned down to side" is fearful), cocked forward, or round.
- **Verify.** Angles printed. Silhouettes `sil64_front`, `side`, `three_quarter` and `top`.
- **Fallback.** 6 cm blades with a thicker root.

**H9 seating collars.** After all the parts are placed, run masked +2-3 mm INFLATE rings around the plate outline, ear roots and hinge gap. These are normal-map scale.

## Step 17. Retopo, budget and review

1. **Retopo.**
   - Body: quadriflow headless (`use_mesh_symmetry`, `use_preserve_sharp`) to about 4,000 quads (about 8k triangles).
   - Loops checked at the mouth slot, hinge, eyes, shoulder, elbow, knee and hock (brief section 5.4).
   - Low-poly parts about 2k triangles in total, split roughly as: plate 300, lens and lids 150, jaw plates 600, ears 120, eyes 80, mouth interior 700.
   - Total about 10k ±10%, printed.
2. **Silhouette comparison.** Overlay the low-poly and high-poly 64 px silhouettes from the front, side, 3/4 and top. A difference of more than 2 px on the plate, cheeks, jaw or ears means adding loops there.
3. **Review on the low-poly.**
   - Silhouettes at 64 px and at the real 15 m size. Read the field of view from the game camera code first; do not assume 70-75 degrees.
   - Reject any dome, point, upturned mouth, round or drooping ear, eye wider than 1/8 of head width, wide flat face, or wolf, dog or dolphin read.
   - Landmark print within ±10%.
   - `head_drop_2m_front` and `jaw_open_80_side`.
   - `studio/REVIEW-CHECKLIST.md`, the hawk-eye zoom and the council.
4. **Export note.** Keep the parts separate for baking (Marmoset-style bake groups, a carried-over source). Join them into one skinned mesh with body, lens-emissive and eye materials before the GLB export.
5. **The single question to Tyler**, in its own message, with front, side, 3/4 and 15 m views of the grey low-poly head and body: "Does this grey Varesh pass as the baseline?" Buttons: Yes, or No plus what is wrong.
   - The bevel default and the mouth slot are shown in the images, not asked about.
   - If it fails, switch route or take Tyler's direction. No third tuning pass.

## Step 18. Records

Journal entry, one STATUS line, the provisional defaults and the spec-12 hinge and corner inconsistency in the DECISION-LOG and OPEN-QUESTIONS, and an update to PROGRESS-BOARD. Back plates and hide are the next plan.

# Part 3: What changed

1. **Section E removed.** Its five queued questions are replaced by one review question in its own message. E1, E2 and E5 were already answered by Tyler's 2026-10-30 decisions; E3 and E4 become recorded defaults. The orchestrator is pointed to the about-05:05 DECISION-LOG entry ("auto approve … follow all guidelines and refs and canon") as the most likely "this morning".
2. **B1 rebuilt.** The z-only Simple Deform squash (stubby legs, squashed head or giraffe neck, reversed slope) is replaced by a uniform 0.82 scale plus a smooth y remap of the belly band only. It is backed by the Thylacine page (60 cm shoulder on a 1-1.3 m body) and verified with a leg-ratio check.
3. **H1 made conditional.** After B1 the head is about 0.19 m, so H1 runs only if L is outside 0.20-0.22. It uses the same y remap instead of an untested lattice.
4. **B2 swapped.** The tail rebuild-and-union (the route that worked here) is now primary. Masked INFLATE (round sausage, club end) is the fallback. The cross-section is a superellipse and the length is sourced to the Thylacine page.
5. **New step 1** smoke-tests every untested tool on a copy: PLY import, coordinate writes, negative INFLATE and SCALE, the through-slot slice, slicing to a new object, mask extract.
6. **z anchor changed.** The hard-to-find H (which mixed the 0.40 hinge with the 0.43 mouth corner) is replaced by z_T (skull top at the brow) and z_C (chin under the hinge), plus an s_z depth check. The spec 12 hinge and corner inconsistency is flagged.
7. **H2 slice plane fixed.** Now within 3 degrees of level at the mapped 0.535 crown (the 8-12 degree tilt belongs to the plate). The undefined "brow-top z" and the garbled dome chord are fixed.
8. **H3 reordered.** Plane slices first, because deflating rounds the temples; negative INFLATE is the fallback.
9. **H6 replaced.** Scripted strokes are out, because the tool is weak and a sealed head cannot open 80 degrees. A 7-degree mask-slice slot along the mouth line goes in after the final remesh, with a slice-the-jaw-off fallback.
10. **Mouth interior and teeth added,** for the 80-degree gape and the spec's "triangles for teeth".
11. **Ears corrected.** The forward-cock and 10-20 degree option is removed (it contradicts Tyler's swept-back decision). "Turned down to the side" is added as a reject, from the Wolf communication table.
12. **Eye sockets.** Elongated masks plus SHARPEN, so the sockets are not round pits. The depth reference is now absolute (6-10 mm into the skin), not "the future plate".
13. **Brow plate route swapped.** Built headless from the skull height sampled off the PLY (spec says "must not conform"). The untested mask extract is now the fallback.
14. **Wide, flat face guard added** (Baby schema "a wider face, a flatter face", "a smaller jaw"): flat masseter planes, a muzzle-projection check and jaw depth as a pass condition. A SHARPEN step after the final remesh brings back the hard planes.
15. **Retopo step added,** with a split per part for about 10k triangles (Tyler's figure), loop checks, a low-poly against high-poly silhouette comparison, and review on the low-poly mesh.
16. **Export changed.** The parts are joined into one skinned mesh with two or three materials before export, to save draw calls. They stay separate only for baking.
17. **Pre-rig poses defined.** Head-drop and jaw-open tests are temporary rotations of copies about O and the hinge.
18. **Checkpoints.** Exported to PLY, with only three kept in the scene. Midline and symmetry check and x-mirrored masks added. The triangle count is printed every step.
19. **Sources marked.** Quotes re-verified today are kept. Quotes from the tools, menace and parts notes and the other carried-over pages are labelled as not re-opened. The field of view is to be read from the game camera.
20. **Scope noted.** Back plates and hide (from Tyler's base decision) are next, not dropped.