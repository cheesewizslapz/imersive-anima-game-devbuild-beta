# Varesh model: handoff from Claude to Codex (2026-10-30)

Everything Claude knew that was not yet in the repo is in this file. Read it before touching the Varesh.

## 1. Task
Board item: a new detailed model of the S76 pack hunter, canon **Varesh CR002**, direction A "Brand-Jaw". The S26 tree lizard follows it on `studio/PROGRESS-BOARD.md`.

Tyler's direction (2026-10-30 evening, verbatim): "hyenas arnt woodland creatures so make it scary and part of the forest like creaturees in pandora from avatar. this needs lots of work."

Tyler's look decision ("Glow on attack", logged in `studio/DECISION-LOG.md`):
- The hide is dark bark and moss that camouflages in the trees.
- Glowing seams and the brow lens light up **only** on the leader's pounce tell.
- Follow Pandora's design *principles*, but never copy a Pandora animal. Not allowed: six legs, a split or distensible jaw, breath slits, quills or a crest, cyan, black teeth, eyeshine.

## 2. Read these (all in the repo)
- `docs/research/2026-10-30-varesh-forest-look-spec.md`: the forest look spec v1.1. It covers silhouette steps, head, hide zones, palette, glow, the must-avoid list and references.
- `docs/research/2026-10-30-varesh-head-build-plan.md`: the head and body plan. The critic-corrected version is `docs/research/2026-10-30-varesh-head-critique.md`; where they differ, it wins.
- `docs/research/2026-10-30-varesh-head-research-notes.md` and `docs/research/2026-10-30-varesh-forest-research-notes.md`: the raw research with sources.
- `docs/research/2026-10-30-varesh-model.md`: the original research brief.
- `journal/2026-10-30-claude-varesh-model.md`: the full log of every pass, including the failures.
- `studio/LESSONS.md`: read the newest entries on Mask Slice, INFLATE and the stale look capture.

## 3. Files outside the repo (on Tyler's PC)
- Scripts are in `C:\LocalStudio\GameEngine\immersive-anima-v5\source\`:
  - `render_varesh_review.py`: the **review renderer**. Run `blender -b --factory-startup --python source/render_varesh_review.py -- <in.ply> <out_dir> <prefix>`. It renders grey Workbench views: side, 3/4, head, back-top, front, plus close-ups of the head side, front and top.
  - `clean_varesh_base.py`, `prep_varesh_base.py`, `probe_varesh_base.py`: base prep.
  - `build_varesh_head.py`: the FAILED parametric head. Keep it for reference only.
  - `reshape_varesh_step1.py`: FAILED scripted reshape.
  - `build_varesh_blockout.py`: early block-out.
- Evidence renders are in `C:\LocalStudio\GameEngine\immersive-anima-v5\evidence\varesh\`, in folders sculpt1 to sculpt5 and head1.
- Stage meshes are in `C:\LocalStudio\Assets\incoming\varesh-base\`:
  - `varesh_clean.ply`: the cleaned AI hyena base.
  - `varesh_sculpt1.ply` to `varesh_sculpt5.ply`: the stages. **sculpt5 is current**: body done, head still a blank bulb.
  - `varesh_live_handoff.blend`: a copy of the live scene. It holds:
    - `SK_Varesh_Sculpt`: the sculpt5 state.
    - Hidden checkpoints: `CK7_body`, `CK8_prebody`, `CK9_body2`, `CK10_neck`, `FAIL_head_try1`.
    - A hidden wolf-mask import, which was rejected.
    - The thylacine import: `Object_5`, `Object_6`, `Object_7`.
  - `head\`: PLYs from the failed parametric head.
- The Blender executable is `C:\Program Files\Blender Foundation\Blender 5.2\blender.exe`. Headless scripts print `DONE` at the end; check for it, because Blender exits 0 even after a Python error.

## 4. Assets and licences
- **Body base:** "Realistic Spotted Hyena - Sloping Back" by Pigcraft, CC-BY-4.0, generated with Tripo AI. It is already logged in `studio/ASSET-LICENCES.md`.
- **Head base (picked, not yet fitted):** "Tasmanian wolf - Thylacine" by rt699448, Sketchfab UID `819b8a1029b64c00abd6e2db29fe8878`, CC-BY-4.0, about 331k faces in 3 meshes, with the head turned in a walking pose. **Not yet logged in `ASSET-LICENCES.md`; log it if it is kept.**
- **Rejected:**
  - "Wolf/Dog head" by MrEragus: a soft, toy-like mask.
  - Other hyena models: wrong animal.
  - "Alien Hound": too mechanical, and too close to the Alien films.
  - The NC-licensed thylacine skull and sculpt: the licence does not allow commercial use.

## 5. Coordinate frame and current measurements (sculpt5)
- Nose points +Y, up is +Z, and the origin is at the feet.
- Nose-to-rump is about 1.098 m (rump y -0.42, nose about y 0.70).
- Withers 0.615 m, with the back about level at 0.61.
- Skull top about 0.53-0.56 m. The head is a featureless deep bulb: crown about 0.565, chin about 0.33.
- About 205,910 faces, no non-manifold edges.

## 6. Transform chain already applied to the body
Every step is scripted, so it can be replayed from a checkpoint. `ss` is smoothstep.
1. Neck bend 11 degrees about (y 0.16, z 0.47), weight ss(y, 0.12, 0.34) x ss(z, 0.33, 0.45).
2. Lower legs thinned 12% about per-leg, per-z centres, for z 0.04-0.24.
3. Hip lift 0.015 x (1 - ss(y, -0.25, -0.08)) x ss(z, 0.05, 0.16). Belly tuck 0.03.
4. Neck bend 18 degrees about (0.20, 0.50), weight ss(y, 0.18, 0.42) x ss(z, 0.36, 0.46).
5. Neck stretch y += 0.045 x ss(y, 0.24, 0.42) x ss(z, 0.34, 0.44).
6. Head rotated 22 degrees nose-up about (0.52, 0.48), weight ss(y, 0.46, 0.56), for z > 0.27. Then z -= 0.03 x ss(y, 0.34, 0.50).

## 7. Methods that worked and methods that failed
**Worked: Mask Slice join and cleanup.**
1. Write the `.sculpt_mask` POINT float attribute (1 = slice).
2. Run `bpy.ops.sculpt.paint_mask_slice(mask_threshold=0.5, fill_holes=True, new_object=False)` inside a VIEW_3D `temp_override`.
3. Run `object.voxel_remesh` at 0.003.
4. Blend with masked `sculpt.mesh_filter(type='SMOOTH' or 'SURFACE_SMOOTH', strength=1.0)` in several passes.
5. Remove the mask attribute afterwards.

**Worked: shape changes.** Push vertices directly with `foreach_get` / `foreach_set` and a smoothstep falloff. Bend by rotating about a pivot with angle x smoothstep weight.

**Failed:**
- The INFLATE filter: 0.5 strength moved the surface about 0.9 m.
- Per-bin pushes: they leave terraces.
- Scripted brush strokes: about 4 mm per pass, too weak.
- Building a head from scripted primitives: five failures, all reading as a balloon, a dolphin or a toy robot. **Do not try primitives again.**

**Verification:** headless renders are the truth. The Blender MCP `look` viewport capture can be stale.

**Blender MCP safe mode** (if Codex drives the live Blender through MCP):
- Allowed: bpy, bmesh, mathutils and the standard library, plus import, export, render and save operators.
- Blocked: numpy, eval/exec, `dir()`, computed `getattr`, lambdas, loading .blend libraries.
- Undo through MCP is unreliable: one undo deleted objects. Make object-copy checkpoints instead.

## 8. Next steps (in order)
1. Cut the thylacine head off at the neck. Turn it straight, scale it so the skull top is about 0.55 m and the nose about y 0.70, and join it to `SK_Varesh_Sculpt` with the Mask Slice method. Taper the Varesh neck into it.
2. Reshape toward Brand-Jaw following the spec: a flatter skull with a sagittal ridge, a squarer muzzle with a convex profile, a deeper jaw and a mouth slot, small sunk slit eyes, and swept-back blade ears.
3. Add separate sculpted solids, not boxes:
   - a downward-V bark brow plate;
   - the lens, with its lids shut at rest;
   - cheek plates and static jaw-angle spurs;
   - shoulder plates;
   - 5 dorsal bark shingles (7 at most);
   - claws and carpal spurs (four toes, no thumb).
   Lichen tassels come later. The tail stays plain.
4. Render with `render_varesh_review.py` and run `studio/REVIEW-CHECKLIST.md` at close-up zoom. Then show Tyler **one** grey picture and ask one question: "Does this grey Varesh pass as the baseline?"
5. Later: retopo to about 10k triangles, UVs and bake, hide texture, rig, Godot hook-up.
6. Open question for Tyler, still to be added to `OPEN-QUESTIONS.md`: glow colour, amber (recommended) or sulphur.

## 9. How Tyler wants agents to work
These are Claude's saved notes on Tyler, beyond `AGENTS.md`.
- **Report, don't ask.** Go in board order and finish each item fully, fixing every flaw you name in your own review. Never end with an either/or or a "start X now?" question. Ask only real design decisions, one at a time, as short tap-style choices. Tyler: "stop asking me two things at once."
- **Research before building.** Open and quote real pages; search summaries don't count. After a failure, stop and research the cause instead of tuning blind. Two tries, then switch route.
- **Hawk-eye review.** Zoom in on every picture and build and check it before Tyler sees it. Show one picture, not many.
- **Look references:** grown-up, manly styles only: DBZ, Solo Leveling, Naruto, JJK, Slime, WoW, Diablo, Avatar, LOTR. Never cute anime. Star Resonance is dropped; don't open it.
- **No old assets.** Never pull from the old asset library (Quaternius, the purple wild kit). Build new detailed models in Blender. Licensed CC-BY or CC0 bases are fine; log them.
- **Baseline first:** one approved look per asset type before any build-out.
- **E is dialogue only.** Never bind E for world things or gathering; the player clicks a target, then clicks the action.
- **Merge your own PRs.** Branch, open the PR, merge it yourself. Never hand Tyler git chores or push to main directly.
- **Keep it short:** cheapest fix, gates once, one picture, stop.
- **Keep progress visible:** short status lines saying what is happening; avoid markdown tables in chat.
- Re-read `studio/DECISIONS-DIGEST.md` before each step.
- Test windows must not pop up; run Blender and Godot headless.
- Never create accounts or handle API keys. Ask before anything paid; for example, `generate_3d` may use a credit.
