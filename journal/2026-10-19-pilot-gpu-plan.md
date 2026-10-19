# Pilot GPU budget plan — Claude (lead designer, cloud), 2026-10-19

## Goal
Turn "GPU 26–30 ms against a 12 ms budget" into an ordered, measurable plan so the PC session doesn't tune by trial and error. Done = a spec with suspects tied to code, a measurement table using existing switches, and a fix order with risks.

## What was made
`docs/specs/2026-10-19-pilot-gpu-budget-plan.md`. Branch `agent/pilot-gpu-plan`, PR #10.

## Wins
- Suspects in `pilot.gd`: a new ShaderMaterial per rosette (~200, upper bound), per-instance material duplication for ~440 ferns/trees, ~176+ unique tube meshes on trees, near-forest-wide sun shadows at Ultra filter and 145 m, MSAA plus TAA, three shadowed omni lights, little distance culling.
- Second pass (all scene files read): the code-built plants are very finely tessellated (split into far more triangles than needed). Rosette blades are 1,024 triangles each (~1 M across ~1,000 blades, shadow-casting), fronds 1,344 each (~0.45 M), the understory carpet an estimated 1–2 M. Lowering the grid counts is now fix #1: almost free, no randomness touched, switchable.
- `forest_accents.gd` already shares materials and MultiMeshes its carpet, a working in-house pattern to copy.
- The pilot already has ablation switches (switches that turn one feature off to measure its cost: `--native-probe=2/4/5/6`).
- Flagged the random-number order risk before anyone refactors; a code search found no test that looks plant nodes up by name.

## Fails
- Nothing measured. Rankings and triangle totals are from loop bounds (upper bounds), not the engine.
- A full repo clone timed out (295 s); switched to single-file reads.
- First version of the plan missed the tessellation problem because two scene files were unread; caught on the second pass.
- Shaders and imported asset triangle counts still unread.

## What went right (process)
Read every scene builder end to end; counted triangles from grid loops; put measurement before fixes; reused existing switches.

## What went wrong (process)
Published the plan before reading all scene files; the biggest finding came after. Should have read them all first.

## Tools and tricks
- Triangles of a generated grid mesh = (rows − 1) × (columns − 1) × 2 from the SurfaceTool loops; a quick upper bound without running anything.
- `RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)` confirms such estimates in the engine.
- In this repo, read single files over the API; don't clone.

## Lessons
- Count separate meshes × render passes (depth, colour, each shadow cascade), not just triangles, when hunting GPU cost. (promoted)
- Creating a material inside a per-object helper silently defeats batching; cache materials by variant. (promoted)
- Check the tessellation of code-generated meshes against their on-screen size; procedural grids drift far above need. (promote)
- Read every file that builds the scene before publishing a performance plan.

## Numbers
Measured (checkpoint 28 journal): GPU 24.8–26.4 ms axe, 29.7–29.8 ms pick. From code (upper bounds): rosette blades ~1,000 × 1,024 triangles; fronds ≤ ~340 × 1,344; carpet estimate 10–20 k leaves × 96; trail blades ≤ ~10 k × 64; 230 ferns, 190 background + 22 canopy trees, 65 pollen meshes, 3 shadowed omni lights. Everything else is an estimate.

## Untested / open
All of it. Needs a Godot session on the PC, after open question 6 is settled.

## Honest rating
5/10 as progress: a sharper map with a likely cheap first win, but zero milliseconds saved until measured.
