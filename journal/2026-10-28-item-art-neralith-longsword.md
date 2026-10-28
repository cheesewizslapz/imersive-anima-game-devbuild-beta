# Item-art baseline: Neralith Longsword icon — Claude, 2026-10-28

## Goal
The first painted item icon, as the look baseline for all item art (one baseline per asset type). Tyler chose every look decision in tap rounds (DECISION-LOG 2026-10-28). "Done" = Tyler approves the look. **Reached: Tyler approved it as the item-art baseline on 2026-10-28.**

## What was made
`docs/specs/rebuild/item-art/neralith-longsword/`: `build_icon.py` (Blender 5.2 headless: model to the longsword data card, materials, lights, Cycles OptiX render, glint anchors), `finish_icon.py` (per-size finish: painted blade sweep and veins, rim, outline, glints), `neralith_longsword_icon.blend` (true-scale model), icons at 1024/512/256/128/96/64/48, `icon-check.html/.jpg`, `anchors.json`, three council verdicts. The round-4 tooltip shows the icon with `?icon=painted`.

## Wins
- Model measured 0.939 m, guard 0.213 m, inside the data card (docs/research/2026-10-19-weapon-skill-tool-handling-data.md card 1).
- Every Tyler pick is in: blue-grey Neralith with dark veins and no glow, warm key plus cool rim, Teral hilt (fan-leaf guard, teardrop seed pod with sepals, dark wood and fibre cord), transparent background with the UI adding the grade glow, light-use wear.
- Reads as a sword at 64 and 48 px over pilot day and night shots in every grade glow; the finish pass is reproducible byte for byte.
- Council scores rose 6.7 → 7.3 → 7.4.

## Fails
- No council round passed (0/3, 1/3, 0/3). At large sizes the painted veins look like black cracks; the light-to-dark sweep is measurable but hard to see, and at 64/48 it barely shows; the pommel reads only from about 96 px.
- The first fix round made the blade worse (strip light plus smooth shading washed it white), and the glint anchors were wrong until the square render size was set before projecting.
- AgX Punchy look is not available in this Blender, so it is silently skipped.
- Not imported into Godot.

## What went right (process)
- Tap rounds before building settled style, metal, shape, method, framing and light in three quick rounds.
- Headless Blender avoided needing the MCP add-on and never touched Tyler's open files.

## What went wrong (process)
- Research: only one real page was read (Blender manual, Film: "Render the background transparent, for compositing the image over another background after rendering"). The render-then-paint-over method came from search summaries; the forum pages were blocked, so it is not page-verified.
- Paperwork lagged three council rounds behind.

## Lessons
- Icons need their own proportions: a true 1:19 blade is a hairline at 64 px (Tyler approved up to 1.4x widening, OPEN-QUESTIONS 55). (promote)
- Do the finish pass after downscaling, per size; a 1024 px finish disappears at 64. (promote)
- Set the render size before projecting anything to the camera.

## Numbers
Render: Cycles, 160 samples, OptiX GPU, 1024 px, about 20 s per render (estimate from the run log). Councils: three runs of 4 agents, about 360-430k subagent tokens and 3-5.5 min each (measured).

## Untested / open
After the third council Tyler chose slate-blue set-in veins, an obvious sweep at bar size and a true-size pommel; those changes were not re-reviewed by the council before he approved.
Godot import (Filter Linear, Fix Alpha Border, atlas padding); vein style at large sizes; sweep strength at bar size; pommel size on icons. Three questions are with Tyler.

## Honest rating
7.5/10 as an icon: right shape, right materials, readable small, and approved by Tyler as the baseline. Engine import is still untested.
