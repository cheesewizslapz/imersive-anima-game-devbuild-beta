# 2026-10-28 (night) — Mannequin round 2, plan steps 2-10

Agent: Claude Code (Opus 5.5). Branch: claude/mannequin-round-2. Master: v5 (PC). Tyler: "Start mannequin", then "do up to 10 then stop", "full permissions until morning", "follow the guidelines".

## For Tyler in the morning (read first)
- **Candidate, not replacing anything.** `assets/characters/mannequin/mannequin_r2_candidate.glb` sits beside the approved `mannequin_grey.glb`, which is unchanged.
- **Look at these two sheets:**
  - `review/bulk_v5_compare.jpg`: today, v4 and v5 in four views.
  - `review/godot_rom_r2_compare.jpg`: Godot bend poses, today vs the candidate.
- **Final council (3 seats) on v4:** FIX-FIRST, 6/10 against today's 5.5. All three found "saddlebags" high on the outer thigh. One fix round (v5) moved the mass to the front quad and the inner-knee teardrop, and the hip outline is back to today's width. v5 was not re-scored by the council (the fix-round limit was used).
- **Honest status:**
  - The knee improved (0.684 -> 0.754) but is still under our own 0.80 line. The two-pass timebox is used up, so "good under armour" is your call, not a result.
  - The waist is unchanged (1.36 H). The obliques were removed because they made a ledge. The arms still read as lumps (council), untouched tonight.
- **Your decision:** approve v5 as the new body, or name what to change. If approved, the candidate replaces `mannequin_grey.glb` (backup first) and the test returns to the default file.

## What was done
1. **References.**
   - I opened an old reference sheet that still held the dropped Star Resonance images. Tyler was right to be angry.
   - The sheet was moved to `_not_used` as `_sheet_with_star_resonance_DROPPED.jpg` and rebuilt Avowed-only.
   - The rule is saved in my memory (`look-references-manly.md`), in LESSONS, and DECISION-LOG lines 31 and 77 are marked superseded.
2. **Bulk** (`source/bulk_mannequin.py`, girth only on a shape key, weights untouched):
   - v1: hip flare.
   - v2: mid-thigh balloon.
   - v3: straight outer taper, from Life Drawing Academy: "The outer outline of the upper leg points towards the knee". Council score 6/10.
   - Then I stopped tuning by eye and ran research plus a 5-seat council (`docs/research/2026-10-28-heroic-leg-shape-council.md`: Proko, Bridgman, Loomis via Proko, Blizzard Artcraft).
   - v4: council spec. The obliques made a ledge and were removed; calf 0.07.
   - v5: final council fix.
3. **Measured** (H = 0.225 m): thigh 0.667 -> 0.779, knee 0.497 -> 0.511, calf 0.571 -> 0.615, forearm 0.60 -> 0.646, knuckle width 0.420 -> 0.457. Hand and foot length unchanged. Hip at its widest 1.62 -> 1.63 H; hip joint +0.002 m.
4. **Helpers** (`source/add_knee_glute_helpers.py`; recipe: Copy Rotation of the calf at 0.5, rotation only):
   - Knee pass 1 (0.5): 0.672 -> 0.721.
   - Knee pass 2 (0.75): 0.739. Kept.
   - Glute: pass 1 0.787 (worse), pass 2 0.844 (no gain vs 0.851). Dropped.
5. **Neck, shoulder, elbow:** neck 0.96-1.04, shoulder 0.863, elbow 0.937, all above 0.80. No change; judge in renders.
6. **Export and Godot:**
   - `source/export_mannequin_candidate.py` (bakes the shape-key mix for export only, refuses to overwrite `mannequin_grey.glb`).
   - `source/make_candidate_import.py` gives game bodies the BoneMap import and range-of-motion files the plain import. A wrong template made the first capture fail 180° on the leg probes; found and fixed.
   - `test_mannequin.gd` now takes `--glb=` and `--bones=`.
   - Suite: compile, boot, mannequin, mannequin_r2 (67 bones, 86 clips), rom_capture_rom_today and rom_capture_rom_r2. **7/7 pass.**
7. **Performance:** triangles unchanged (14,318); +2 bones. Negligible; not measured in a scene.
8. **Also fixed:** `perf_ab.gd` had a doubled night/sweep patch (a hung command finished late). Compile passes again.

## Honest notes
- I tuned by eye three times before stopping to research. Against the rule; corrected mid-way.
- Earlier I wrote "candidate passes"; the council rightly said the tests prove the export works, not that it looks right.
- Not done:
  - edge loops at the joints (house-style step 3);
  - the shoulder clavicle lift and correctives;
  - neck-sink measure;
  - a knee view at better framing in Godot (the deep-squat crop hides the knee);
  - the knee helpers inside real clips have not been looked at frame by frame.

**Rating:** 6/10. The legs and hands are clearly stronger and the pipeline is solid and tested. The shape needed a council to get right, and the knee still fails our own line.

## Approved (2026-10-29)
Tyler: "Approve v5". The candidate is now `mannequin_grey.glb` and `review/mannequin_grey.blend`. The old body is backed up in `C:\LocalStudio\Backups\mannequin-pre-r2-2026-10-29`. The test default is now 67 bones. Core tests 4/4.
