# Varesh (Lantern Wolf) model — Claude, 2026-10-30 (in progress)

**Goal:** a new, detailed Varesh model for the S76 pack, replacing the labelled box. Tyler: "dont use any old assets ... lets make new ones as we go".

**Decisions (Tyler, tap answers, in studio/DECISION-LOG.md):**
- S76 pack = canon Varesh (CR002); a small R01 pack of young strays.
- Look = direction A "Brand-Jaw".
- 1.1 m = nose to rump; the tail is extra.
- Strays are level 6-8, about 90% scale, and use only the light attack.
- Big moves: signature = flank split, then the leader's pounce (interruptible); committed = double pounce.

**Research:** a 6-angle workflow (anatomy and light organ, look method, Blender build, fur, rig and clips, local rules), a writer and a critic produced `docs/research/2026-10-30-varesh-model.md`. Claude checked the canon claims against creatures.csv and creature_attacks.csv; they are correct.

**Block-out**
- Built by `source/build_varesh_blockout.py` (v5 game, headless Blender 5.2, nothing on screen, prints DONE). Renders are in `evidence/varesh/`.
- **Try 1 FAILED:** joined spheres read as a balloon animal, round and cute (the same "blobby" lesson as the mannequin). Moved to `evidence/varesh/try1`.
- **Try 2:** lofted cross-sections (the standard creature block-out). Measured 1.12 m nose to rump, 0.60 m shoulder, chest keel at 0.27 m. One fix pass: the leg tops are now buried in the body, paws added, brow narrowed, lens moved under the brow.
- **Try 2 verdict (zoomed review):**
  - The body and leg silhouette pass for a block-out: lean, low, front-heavy stalker, not an Earth wolf.
  - The head FAILS. It reads as a dolphin or opossum: pointed snout, smiling mouth line, thin flat brow strip, round mouse-like ears. It has no menace.
- Tyler, after seeing try 2: "the whole thing needs work", not just the head. Both tries failed review, so under the two-tries rule there is no third blind scripted try.
- What has worked for us (records): every approved visual started from a professional-quality base that we adapted: mannequin v5, the ready-made chop clip, scanned Ford props, stumps cut from the real trunk. Every model built from scratch out of script shapes failed: the Skin mannequin three times, and Varesh tries 1 and 2.
- A head-and-skull research pass (skull ratios, menace vs cute, local references) is running; it feeds any route.
- Next: switch route (Tyler picks), e.g. a high-detail generated or licensed base model adapted to the canon design. Not the old asset library.

**Not done:** sculpt, retopo, UVs, textures, fur, rig, clips, Godot hook-up. Nothing has been tested in the game.

**Honest rating:** 2/10 toward the finished model. Two scripted tries failed review; a route switch is needed.

**Route switch (Tyler):** a professional real-anatomy base. A Sketchfab API search (hyena, thylacine; downloadable; CC-BY or CC0 only, so NonCommercial and NoDerivs are out) gave four candidates. Their thumbnails were reviewed: two were stylised or low quality; the realistic thylacine has a soft, cat-like face. Tyler picked Pigcraft's 'Realistic Spotted Hyena - Sloping Back' (CC-BY, about 1.9M faces), which has the front-heavy build the Varesh needs. Tyler is downloading it into C:\LocalStudio\Assets\incoming\varesh-base\. The head spec (brief section 12) drives the reshape. Sketchfab is blocked in the browser pane, so the review went through API pages and fetched thumbnails.

**Base imported (2026-10-30 evening)**
- Tyler made the free Sketchfab account and put the token into Blender himself.
- AVG's HTTPS scanning blocked Blender's Python (AVG re-signs secure traffic with its own root certificate, which Blender's certifi bundle does not trust). Tyler switched off "Enable HTTPS scanning" in AVG; the import then worked.
- Licence file confirmed CC-BY-4.0; logged in studio/ASSET-LICENCES.md with the credit line. The model is Tripo AI generated.
- Prep (`source/prep_varesh_base.py`, headless) welded the 21 pieces: 422,957 duplicate vertices merged, 2 non-manifold edges left, closed. Oriented and scaled to 1.10 m nose to rump. Measured shoulder 0.73 m against the 0.60 m target. Made a 250k copy. Renders are in `evidence/varesh/base/`.
- The Codex launch was blocked by the session safety check (approvals and sandbox bypass), so Claude did the prep.

**Reshape step 1 (remove ears, mane, AI drips; stiff tail): FAILED, four passes**
1. Deleting the ears, then a voxel remesh: the open hole made the remesh shred the whole mesh into holes.
2. Weighted smoothing only: the mesh stayed closed, but thin fins barely shrink; the tail swing made a paddle.
3. Researched AI-cleanup order (Neural4D/Tripo guides: merge, delete loose, normals, then voxel remesh the closed mesh): the cleanup WORKED (closed, most drips gone). The ears and mane did not shrink, because the high skull crown fell inside the ear zone.
4. Clamp to the skull line plus a new tail: the ears folded into floppy dog ears with lace holes, the mane clamp left a hard step, and an old tail stub remained. It reads as a dog.
- Lesson: scripted region edits on an AI scan-like mesh are blind sculpting. Only the researched cleanup (step 3) is a keeper.
- Stopped per the two-tries rule; the next route needs Tyler.

**Reshape step 1, live sculpt route (Tyler picked "Live sculpt"): PASSED as a cleanup**
- Research: Blender's own sculpt performance test (`tests/performance/tests/sculpt.py`, projects.blender.org) shows scripted strokes: `brush.asset_activate` (ESSENTIALS brushes) plus `sculpt.brush_stroke` with stroke points. Strokes work, but each pass moves only about 4 mm, so they are too slow for big removals.
- What worked is the standard sculptor removal: mask the part, then **Mask Slice** (`sculpt.paint_mask_slice`, fill holes on), which cuts it off and caps the hole so the mesh stays closed. Then a 3 mm voxel remesh, and a **masked Smooth / Surface Smooth mesh filter** (everything else frozen by the mask) to blend the cut. Unlike passes 1-4, nothing was clamped or folded.
- Done in Tyler's open Blender (`SK_Varesh_Sculpt`, checkpoints CK0-CK4 hidden in the scene):
  - Ears sliced off, the two ear-base horns sliced, ear-root rings smoothed.
  - Mane spikes sliced (neck and shoulder ridge), the strip blended.
  - Old bushy tail sliced off in three cuts (tail, slab, stub).
  - New stiff tapered tail (about 0.40 m, carried back and a little down) unioned by remesh.
  - Neck, chest and body drips softened with Surface Smooth.
- Mesh: about 211k faces, 0 non-manifold edges, closed. The cleaned base export (`varesh_clean.ply`) and the stage export (`varesh_sculpt1.ply`, plus `.blend`) are in the Assets incoming folder. The scripts `clean_varesh_base.py` and `render_varesh_review.py` are in the v5 `source/`. Renders: `evidence/varesh/sculpt1/`.
- The Blender link runs in safe mode (no numpy, no .blend loading, no undo through it; one undo jumped back past the import). Checkpoints are object copies, not undo.
- Honest flaws (hawk-eye):
  - The head reads as a blank dog skull with domed temples. Expected until the Brand-Jaw parts go on (the next step).
  - The new tail is too thin and rat-like; it needs a blunter, thicker carry, and fur or plates later.
  - Lumps remain on the flanks and thighs.
  - One bump is left at the front of the shoulder.
  - The shoulder is still 0.73 m against the 0.60 m target.
- Rating: 3/10 toward the finished model. The base is now clean and editable; no Varesh features yet.

**Tyler, evening:**
- "stop asking me two things at once ... remember what i said this morning": go in order, fix every flaw I name, don't hand him choices. Memory updated.
- Then: "hyenas arnt woodland creatures so make it scary and part of the forest like creaturees in pandora from avatar ... naill this in the next couple hours". One tap question on the house-style conflict: "Glow on attack". Logged in DECISION-LOG.

**Body fixes (stage 2)**
- Research workflow 1 (3 researchers, a plan and a critic; 5 agents) produced a corrected head and body build plan. Saved in the scratchpad; to be summarised into the brief.
- Measured again: the withers are already at 0.615 m. The "0.73 m shoulder" was a wrong reading taken on the raised neck. So no body scale. Instead the neck and head were bent down 11 degrees about the neck base (a smooth weight, front legs untouched). The skull top went from 0.75 to 0.675 m, the back is level and the head is carried low.
- Tail rebuilt: the old one had shrunk to a needle (3 mm radius near the tip). The new one is 3.5 cm half-thickness at the root and 2 cm near the end, with a rounded blunt end and a slightly oval section, unioned and blended at the root.
- Flank and thigh lumps: Surface Smooth over the torso, then a stronger Smooth on the mid-flank band.
- **Mistake:** a masked INFLATE at strength 0.5 blew the flank out about 0.9 m. Restored from the CK6 checkpoint and replayed (the steps are scripted). The flank pit (3 cm deep, flat-bottomed) was filled by a direct measured vertex push of up to 2.5 cm instead.
- **Mistake 2:** the look-tool viewport capture showed a round "dent" that was not in the mesh (stale capture). The headless render is the truth.
- Earlier, an undo through the Blender link also removed Tyler's imported Sketchfab hyena from his open scene. The source zip and unpacked files are untouched in the Assets incoming folder.
- Stage file: `varesh_sculpt2.ply`. Renders: v5 `evidence/varesh/sculpt2/`. Closed mesh, about 206k faces.

## Head route switch and handoff to Codex (2026-10-30, late)
- Parametric head (`source/build_varesh_head.py`, renders `evidence/varesh/head1/`) FAILED review: reads as a toy robot (bolted cheek slabs, floating brow plate, jagged mouth gap, boxy nose pad, eye bumps). Fifth scripted-primitive failure; route switched, not tuned.
- Searched Sketchfab for a pro head base. Rejected: MrEragus "Wolf/Dog head" (CC-BY, soft toy-like mask); hyena and alien-hound results (wrong animal / too mechanical); NC-licensed thylacine skull and sculpt.
- Picked and imported (untested as a fit): "Tasmanian wolf - Thylacine" by rt699448, Sketchfab UID 819b8a1029b64c00abd6e2db29fe8878, CC-BY-4.0, about 331k faces in 3 meshes (Object_5/6/7), head turned toward the camera in a walking pose. It is a real forest predator with a long non-hyena skull. Licence still needs a row in `studio/ASSET-LICENCES.md` if it is kept.
- Live scene saved as a copy: `C:\LocalStudio\Assets\incoming\varesh-base\varesh_live_handoff.blend` (SK_Varesh_Sculpt = sculpt5 body, checkpoints CK7-CK10, hidden wolf mask, thylacine import).
- Tyler switched to Codex for the rest (usage limit).

### Next steps for Codex
1. Cut the thylacine head (the head mesh of Object_5/6/7), turn it straight, scale it to the Varesh neck (skull top about 0.55 m, nose about y 0.70), and join it with the Mask Slice + voxel remesh 0.003 + masked smooth method in `studio/LESSONS.md`.
2. Reshape toward Brand-Jaw per `docs/research/2026-10-30-varesh-forest-look-spec.md` and `docs/research/2026-10-30-varesh-head-build-plan.md`: flatter skull with a sagittal ridge, squarer muzzle, deeper jaw. Add the brow plate, lens with shut lids, and cheek/shoulder plates as separate sculpted solids (not boxes).
3. Render headless with `source/render_varesh_review.py`, run the review checklist, then show Tyler one grey baseline.
