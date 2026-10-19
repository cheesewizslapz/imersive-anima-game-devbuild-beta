# Pilot GPU budget plan — Claude (lead designer, cloud), 2026-10-19

## Goal
Turn "GPU 26–30 ms against a 12 ms budget" into an ordered, measurable plan so the PC session doesn't tune by trial and error. Done = a spec with suspects tied to code lines, a measurement table using existing switches, and a fix order with risks.

## What was made
`docs/specs/2026-10-19-pilot-gpu-budget-plan.md`. Branch `agent/pilot-gpu-plan`.

## Wins
- Found concrete suspects in `pilot.gd`: a new ShaderMaterial per rosette (~200, upper bound), per-instance material duplication for ~440 ferns/trees, ~176+ unique tube meshes on trees, near-forest-wide sun shadows at Ultra filter and 145 m, MSAA plus TAA, three shadowed omni lights, little distance culling.
- Found that the pilot already has ablation switches (`--native-probe=2/4/5/6`), so measurement is mostly ready.
- Flagged the shared-`rng` order risk before anyone refactors.

## Fails
- Nothing measured. Rankings are judgement from reading code.
- A full repo clone timed out (295 s); worked through single-file reads instead.
- Did not read `forest_accents.gd`, `starter_resources.gd`, shaders or asset triangle counts. A big cost could be hiding there.

## What went right (process)
Read the scene builder end to end before guessing; put measurement before fixes; reused existing switches.

## What went wrong (process)
Tried a full clone of a repo with large assets; should have gone file by file from the start.

## Tools and tricks
- `RenderingServer.get_rendering_info(RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)` alongside the GPU timer gives draws per case.
- In this repo, read single files over the API; don't clone.

## Lessons
- Count separate meshes × render passes (depth, colour, each shadow cascade), not just triangles, when hunting GPU cost. (promote)
- Creating a material inside a per-object helper silently defeats batching; cache materials by variant. (promote)

## Numbers
Measured (from checkpoint 28 journal): GPU 24.8–26.4 ms axe, 29.7–29.8 ms pick. Counts from code: up to 230 ferns, 190 background trees, 22 canopy trees, ~200 rosette calls (upper bound, before skips), 65 pollen meshes, 3 shadowed omni lights. Everything else is an estimate.

## Untested / open
All of it. Needs a Godot session on the PC, after open question 6 is settled.

## Honest rating
5/10 as progress: a useful map that should save hours, but zero milliseconds saved until it is measured.
