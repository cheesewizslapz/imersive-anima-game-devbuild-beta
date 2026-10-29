# Heroic male leg shape: research and council decision (2026-10-28)

Why: mannequin round 2, bulk v1-v3 kept failing by eye (hip flare, mid-thigh bulge, bottom-heavy). Rule 9: stop and research.
Method: 3 research agents (anatomy; Blizzard WoW/Diablo; manly anime DBZ/Solo Leveling/JJK/Naruto, cute anime excluded), 5-seat council, chair decision. Quotes came through a page-reading helper; check the page before quoting in canon.
Result used: bulk v4 in v5 `source/bulk_mannequin.py` (obliques removed after a ledge artifact; calf 0.07).

## Chair decision (verbatim)

**Mannequin leg bulk: council decision (2026-10-28, chair)**

I checked the v3 compare sheet myself. In the front view the upper-thigh outline sits outside the waist and hip line, and the flank runs straight into the thigh with no notch. The inner thighs touch at the crotch, the calves are thin, and the knee step is abrupt. In the back view the glute runs into a flat hamstring. No side view was rendered. Nothing below has been run yet.

**1. Scores (median of 5 seats, /10)**
- TODAY: 3 (seat scores 4, 3, 3, 3, 4)
- v1, hip flare: 4 (5, 4, 4, 4, 4)
- v2, mid bulge: 4 (4, 5, 5, 4, 3)
- v3, straight outer taper: 6 (6, 6, 6, 6, 6)

**2. v4 spec for `C:\LocalStudio\GameEngine\immersive-anima-v5\source\bulk_mannequin.py`**

Step 0 is the gauge, and it must be fixed before any tuning. The numbers disagree: v3 measures 0.415 m across the full upper-thigh slice, but each leg is listed at 0.701 H, and two legs at 0.701 H would only be 0.316 m. Changes:
- Add a per-leg width: the x-extent of the slice's vertices on that side only (x>0 for the left leg), printed in metres and H at every slice.
- Add a `trochanter` slice: scan from the hip joint down to the crotch in 1 cm steps and take the widest full-body x-extent. This is the true hip width.
- Re-measure "hips 1.49 H" at the trochanter. Today's figure came from the hip-joint slice.
- Add a `waist` slice at the `spine_01` head, and print the above-knee/thigh ratio and the calf/thigh ratio.

Changes to `region_specs`:
1. Thigh amplitude `A["thigh"]` 0.16 → 0.19. Run once and measure. If any leg comes out over 0.76 H, run once at 0.17, then stop and report. No blind tuning.
2. Thigh profile: `(0.35 + 0.65*smooth(0.0, 0.18, t)) * (1 - 0.78*clamp((t-0.30)/0.67, 0, 1))`. The fall is linear, not smoothstep, so the outer line stays straight down to the knee.
3. `thigh_bias` (start `b = 1.0`):
   - outer: `+0.40*(0.25 + 0.75*smooth(0.08, 0.22, t))*max(0, rh·outer)`
   - front: `+(0.30 + 0.25*bump(t, 0.2, 0.4, 0.6, 0.85))*max(0, rh·FRONT)`
   - inner: `tear = bump(t, 0.62, 0.76, 0.86, 0.96)`, then `+(1.0*tear - 0.3*(1-tear))*max(0, rh·inner)`
   - glute: `+0.7*max(0, rh·BACK)*(1 - smooth(0.10, 0.28, t))`
   - hamstring: `+0.25*max(0, rh·BACK)*bump(t, 0.25, 0.45, 0.70, 0.90)`. The small gap between the end of the glute term and the start of the hamstring term makes the glute fold.
   - floor stays at 0.15.
4. Calf: amplitude 0.06 → 0.10, profile `bump(t, 0.02, 0.15, 0.32, 0.65)`. Bias: back 0.8, outer 0.3, front −0.4 (unchanged), plus a new inner term of +0.25.
5. Knee: no push.
6. Forearm 0.06 → 0.08. Hand 0.12 and finger 0.14 stay.
7. New `foot_l` / `foot_r`: parameter `foot=0.05`, width only. Bias is `max(0, |rh.x|)` and every other direction is 0. Profile 1. It has its own toggle.
8. New obliques on `spine_01`:
   - amplitude `oblique=0.05`
   - bias `1.0*max(0, |rh.x|) + 0.3*max(0, rh·FRONT) + 0.3*max(0, rh·BACK)`
   - profile `bump(t, 0.0, 0.15, 0.55, 0.85)`
   - pelvis is left untouched, so the flank overhangs the crest and a notch forms above the trochanter
   - the script already prints SKIP when a bone is missing, so confirm the bone name in that output first
9. Renders: front, side, back and three-quarter, plus one shot at game-camera distance.

**3. Pass targets (H = 0.225 m)**
- Widest point per leg: 0.73–0.75 H (0.164–0.169 m), at t 0.18–0.30.
- The outer contour per leg only narrows from t 0.30 to the knee.
- Upper thigh per leg is wider than mid thigh, and mid thigh is wider than above knee.
- Above knee is at least 0.62 × the widest thigh. Knee stays 0.497 H (0.112 m), within ±0.01 H.
- Calf 0.58–0.62 H (0.131–0.140 m), and at most 0.83 × thigh.
- Hip joint (full body): no more than today + 0.010 m (today is 0.325 m, so 0.335 m or less).
- Upper thigh (full body): no more than trochanter × 1.02. This is the "capped by the hips" rule.
- Waist 1.45–1.55 H (0.326–0.349 m), and wider than the hip-joint slice. This shows the oblique overhang.
- The glute curve must not show in the front view.
- Full-body metre targets for the mid-thigh and above-knee slices are set only after Step 0 makes the two gauges agree.

**4. Disagreements**
- **Profile curve:** anatomy and techart want a linear fall; three seats used smoothstep. The chair picked linear because Life Drawing Academy says the outer line "points towards the knee".
- **Where the thigh peaks:** the anime seat wanted t 0.25–0.45 and an upper thigh no wider than mid thigh. The other four, and Report 1, put it at t 0.15–0.30. The majority was adopted.
- **Thigh amplitude:** proposals ran from 0.17 to 0.20. The median, 0.19, was adopted with a single fallback run at 0.17.
- **Hands and fingers:** the anime and director seats wanted 0.16. Three seats wanted no change, citing the Tauren "consistent size" cap. Kept for now and to be judged on the v4 sheet.
- **Inner dip:** anatomy wanted the dip only at t 0.3–0.6. The others wanted it everywhere outside the teardrop, so the crotch keeps a gap. The majority was adopted.
- **Feet:** 4 of 5 seats asked for them, so they are in, behind their own toggle.
- **Outer line:** the director wanted outer 0.30 and front held at 0.55. The median values were adopted.

**5. Key quotes**
- deWit, quote supplied with the task (not re-found online): "The Thigh, at its thickest, is 3 parts wide"
- Life Drawing Academy, quote supplied with the task: "The outer outline of the upper leg points towards the knee"
- Proko: "The leg is widest at the hip and tapers down toward the foot." https://proko.com/course-lesson/8-minutes-to-better-leg-drawings-hamstring-muscles/notes
- Proko: "vastus lateralis looks like a large football high on the leg"; "The rectus femoris bulges out in the middle"; "The vastus medialis is the lowest of the bunch." https://proko.com/course-lesson/how-to-draw-legs-the-quad-muscles/notes
- Bridgman: the inner thigh "bulges only in the lower third of the thigh". https://chestofbooks.com/arts/drawing/Anatomy/The-Thigh-Anatomy-Mass-Below-The-Knee-Below-The-Knee-The-Knee.html
- Proko, obliques: "you will almost always see a bulge at the flanks". https://proko.com/course-lesson/how-to-draw-obliques-form/notes
- Proko on Loomis: "He keeps the hips at 1.5 heads". https://proko.com/course-lesson/human-proportions-idealistic-figures/notes
- Blizzard Artcraft (mirror): "stylized long arms, large hands, and big feet". https://warcraft.blizzplanet.com/?p=42244
- Didier: "bigger and bulkier so they read from that top-down camera". https://www.gameinformer.com/index.php/2018/11/14/explore-warcraft-iiis-origins-in-this-rare-concept-art-gallery
- Blizzard forum, a player post: "laughably small and bent legs". https://us.forums.blizzard.com/en/wow/t/worgen-better-customization-options/2187206
- Shintani, reporting Toriyama: "didn't want him to be overly macho". https://www.kanzenshuu.com/2019/02/13/new-translations-dragon-ball-super-broly-theatrical-program-interviews-nagamine-shintani

These are my own conclusions, not quotes: all the bias weights, the oblique and foot amounts, the high calf, and the cap rule.

**Where Tyler's style rule is and isn't written down**
- `studio/DECISION-LOG.md` line 78 already records it.
- Line 77 still says "Avowed / Star Resonance screenshots" and needs correcting.
- Line 31 (the 2026-10-27 target) still says "Blue Protocol-like" and is superseded by line 78.
- `studio/LESSONS.md` has no entry for the rule yet.
- The journal entry and the research save to `docs/research/` (plus a row in `studio/RESEARCH-INDEX.md`) are still to be done.

This step wrote no files.
